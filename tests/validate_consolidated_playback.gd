extends SceneTree
## Real-time native mixer/transport checks; do not use fixed FPS.
var checks:=0
var failures:=0
var capture:=AudioEffectCapture.new()
var capture_ready:=false
var metrics: Array[Dictionary]=[]
var peak:=0.0
var energy:=0.0
var frames:=0
func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures+=1;push_error("FAIL: "+label)
func wait_wall(seconds: float) -> void:
	var end:=Time.get_ticks_usec()+roundi(seconds*1000000)
	while Time.get_ticks_usec()<end:
		await process_frame
		if not capture_ready:continue
		var data:=capture.get_buffer(capture.get_frames_available())
		for sample in data:
			peak=maxf(peak,maxf(absf(sample.x),absf(sample.y)))
			energy+=(sample.x*sample.x+sample.y*sample.y)*0.5
		frames+=data.size()
func measure(label: String) -> void:
	metrics.append({"stage":label,"frames":frames,"peak":peak,"rms":sqrt(energy/maxi(1,frames))})
	check(frames>0 and energy>0,"Decoded PCM: "+label)
	check(peak<0.95,"Sampled mix headroom: "+label)
	peak=0;energy=0;frames=0
func use(system: ItemSystem,kart: KartController,index: int) -> ItemActor:
	var inventory:=kart.get_node("Inventory") as KartInventory
	inventory.clear();inventory.reveal_duration=0;inventory.pickup(ItemCatalog.ITEMS[index])
	check(system.activate(kart,inventory),"Native accepted item "+str(index))
	if index==0:return null
	var actor: ItemActor=system.actors[-1];actor.set_physics_process(false);return actor
func run() -> void:
	Engine.max_fps=120
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path="res://.godot/v074_full_audio/native_settings.cfg";app.auto_pause_on_focus_loss=false;root.add_child(app)
	app.settings.resolution=Vector2i(960,540);app.settings.vsync=false;app.settings.apply_display(root)
	var setup:=RaceSetup.new();setup.opponents=6
	await app.start_session(setup,true)
	var race:=app.game.get_node("RaceManager") as RaceManager
	var system:=app.game.get_node("Items") as ItemSystem
	var audio: RaceEffectsAudio=app.audio.race_audio
	var local:=race.kart
	race.session.advance(3);race.set_physics_process(false);system.set_physics_process(false)
	for record in race.competitors:
		record.kart.set_physics_process(false);record.kart.get_node("Recovery").set_physics_process(false)
	var music:=root.get_node("MusicManager") as MusicController
	for i in 60:
		if music.race_player.playing:break
		await wait_wall(0.05)
	capture.buffer_length=0.5;var capture_slot:=AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,capture);await wait_wall(0.08);capture_ready=true
	var engine:=app.audio.engine.get_stream_playback()
	var soundtrack:=music.race_player.get_stream_playback()
	local.velocity=Vector3.FORWARD*22
	use(system,local,0);await wait_wall(0.2)
	check(audio.boost.playing and audio.boost.stream==audio.profile.mushroom,"Mushroom recording actually plays at consumption")
	measure("mushroom with engine/music")
	local.boost.clear();local.activate_directional_boost(Vector3.FORWARD,1.4,1);app.audio.kart_audio.observe_events();await wait_wall(0.1)
	check(app.audio.events.get(&"boost_pad",0)>0 and not audio.counts.has(&"boost_pad"),"Existing speed-pad cue is preserved; reserved recording is not used")
	measure("speed pad")
	var actors: Array[ItemActor]=[]
	for i in 4:
		var ai: KartController=race.competitors[i+1].kart
		ai.global_position=local.global_position+Vector3(4+i*3,0,0)
		actors.append(use(system,ai,1 if i%2==0 else 2))
	await wait_wall(0.2)
	check(audio.projectiles.voices.filter(func(v:AudioStreamPlayer3D)->bool:return v.playing).size()==3,"Busy grid has exactly three native spatial flight loops")
	check(audio.spatial.any(func(v:AudioStreamPlayer3D)->bool:return v.playing and v.stream==audio.profile.shell_launch),"AI shell launches use spatial recording")
	measure("four AI shells, three flight voices")
	var flight:=audio.projectiles.voices[0]
	flight.seek(float(audio.profile.flight_loop_end)/audio.profile.shell_flight.mix_rate-0.05)
	await wait_wall(0.2)
	check(flight.playing and flight.get_playback_position()<0.6,"Supplied flight recording crosses its loop seam")
	var decoder:=flight.get_stream_playback();var clock:=audio.clock
	app.pause_session();var position:=decoder.get_playback_position();await wait_wall(0.2)
	check(flight.stream_paused and absf(decoder.get_playback_position()-position)<0.035 and audio.clock==clock,"Pause suspends flight decoder and audio clock")
	app.resume_session()
	check(flight.get_stream_playback()==decoder,"Resume retains flight transport")
	actors[0]._hit(local);await wait_wall(0.15)
	check(audio.impact.playing and audio.impact.stream==audio.profile.shell_hit,"Accepted shell impact uses dedicated recording")
	check(audio.reaction.playing and audio.reaction.stream==audio.profile.spinout,"Genuine spin starts supplied complete vocal once")
	check(not audio.projectiles.assignments.has(actors[0]),"Hit removes that projectile's flight assignment")
	measure("shell impact and spinout")
	for actor in actors:
		if is_instance_valid(actor):actor.expire()
	check(audio.projectiles.voices.all(func(v:AudioStreamPlayer3D)->bool:return not v.playing),"Expiration immediately stops remaining native loops")
	local.clear_temporary_states();audio.observe_spin()
	var banana:=use(system,local,3);await wait_wall(0.1)
	check(audio.spatial.any(func(v:AudioStreamPlayer3D)->bool:return v.playing and v.stream==audio.profile.banana_deploy),"Banana drop recording actually plays")
	banana._hit(local);await wait_wall(0.15)
	check(audio.impact.playing and audio.impact.stream==audio.profile.banana_hit,"Banana impact is distinct from shell/collision")
	measure("banana deployment and slip")
	local.clear_temporary_states();audio.reset_audio()
	audio.collision(local,race.competitors[1].kart,local.global_position,4,false);await wait_wall(0.1)
	var soft_gain:=audio.contact.volume_db
	check(audio.contact.playing and audio.contact.pitch_scale==1,"Normal collision recording is short and standard pitch")
	await wait_wall(0.2)
	audio.collision(local,null,local.global_position,20,true);await wait_wall(0.1)
	check(audio.contact.playing and audio.contact.pitch_scale<1 and audio.contact.volume_db>soft_gain,"Heavy wall collision is lower/louder with retained decay")
	measure("adaptive collisions")
	var respawns: int=audio.counts.get(&"respawn",0)
	local.global_position.y=-30;await wait_wall(0.1)
	check(int(audio.counts.get(&"respawn",0))==respawns,"Falling itself has no reappearance cue")
	var recovery:=local.get_node("Recovery") as KartRecovery;recovery.cooldown_remaining=0
	check(recovery.recover(),"Native actual recovery completes")
	await wait_wall(0.15)
	check(audio.recovery.playing and audio.recovery.stream==audio.profile.respawn and not audio.reaction.playing,"Reappearance plays respawn and stops vocal")
	measure("recovery")
	check(app.audio.engine.get_stream_playback()==engine and music.race_player.get_stream_playback()==soundtrack,"New cues preserve existing engine/music transports")
	race.session._set_state(RaceSession.State.FINISHED)
	check(not audio.recovery.playing and audio.projectiles.voices.all(func(v:AudioStreamPlayer3D)->bool:return not v.playing),"Finish cleans all consolidated voices")
	await app.start_session(setup,true);await wait_wall(0.2)
	check(not audio.active and not audio.reaction.playing,"Restart cannot replay old effects")
	app.return_home();await wait_wall(0.15)
	check(audio._connections.is_empty() and audio.system==null,"Exit clears callbacks and actor registry reference")
	var report:={"checks":checks,"failures":failures,"real_time_mixer":true,"metrics":metrics,"counts":audio.counts,"manual_listening_accepted":false}
	FileAccess.open("res://artifacts/v074_consolidated_playback.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	await music.shutdown()
	engine=null;soundtrack=null;decoder=null
	AudioServer.remove_bus_effect(0,capture_slot);app.queue_free();for i in 5:await process_frame
	print("Consolidated native: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
