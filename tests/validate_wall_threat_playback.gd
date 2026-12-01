extends SceneTree
## Wall-clock PCM onset/audibility probe; never run with fixed FPS.
var checks:=0
var failures:=0
var capture:=AudioEffectCapture.new()
var capture_ready:=false
var peak:=0.0
var energy:=0.0
var sample_frames:=0
var onset_started:=0
var first_pcm_ms:=-1.0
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
			var amplitude:=maxf(absf(sample.x),absf(sample.y))
			peak=maxf(peak,amplitude)
			energy+=(sample.x*sample.x+sample.y*sample.y)*0.5
			if onset_started>0 and first_pcm_ms<0 and amplitude>0.0005:
				first_pcm_ms=float(Time.get_ticks_usec()-onset_started)/1000
		sample_frames+=data.size()
func reset_meter() -> void:
	capture.clear_buffer();peak=0;energy=0;sample_frames=0
func rms() -> float:return sqrt(energy/maxi(1,sample_frames))
func actor(system: ItemSystem,source: KartController,definition: ItemDefinition,at: Vector3,target: KartController=null) -> ItemActor:
	var node:=ItemActor.new();node.system=system;node.source=source;node.definition=definition;node.target=target
	system.add_child(node);node.global_position=at;node.set_physics_process(false);system.actors.append(node)
	return node
func run() -> void:
	Engine.max_fps=120
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path="res://.godot/v074_wall_threat/native_settings.cfg";app.auto_pause_on_focus_loss=false;root.add_child(app)
	app.settings.resolution=Vector2i(960,540);app.settings.vsync=false;app.settings.apply_display(root)
	var setup:=RaceSetup.new();setup.opponents=6
	await app.start_session(setup,true)
	var race:=app.game.get_node("RaceManager") as RaceManager
	var system:=app.game.get_node("Items") as ItemSystem
	var audio: RaceEffectsAudio=app.audio.race_audio
	var local:=race.kart;var ai: KartController=race.competitors[1].kart
	race.session.advance(3);race.set_physics_process(false);system.set_physics_process(false)
	for record in race.competitors:
		record.kart.set_physics_process(false);record.kart.get_node("Recovery").set_physics_process(false)
	var music:=root.get_node("MusicManager") as MusicController
	for i in 60:
		if music.race_player.playing:break
		await wait_wall(0.05)
	var music_bus:=AudioServer.get_bus_index("Music")
	AudioServer.set_bus_mute(music_bus,true);app.audio.engine.stream_paused=true
	capture.buffer_length=0.5;var capture_slot:=AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,capture);await wait_wall(0.25);capture_ready=true
	# Retain a genuine higher-priority playback while isolating collision PCM.
	audio._critical(&"shell_hit",audio.profile.shell_hit,-9,1,0.73,0)
	audio.impact.volume_db=-80
	await wait_wall(0.06);reset_meter()
	onset_started=Time.get_ticks_usec()
	audio.collision(local,null,local.global_position,20,true)
	check(audio.contact.playing and audio.impact.playing,"Wall and prior item impact start/continue independently")
	await wait_wall(0.20)
	check(first_pcm_ms>=0 and first_pcm_ms<150,"Decoded collision onset is prompt, not half a second late")
	check(peak>0.01,"Immediate collision PCM is audible")
	var onset_peak:=peak
	onset_started=0;audio.reset_audio();await wait_wall(0.15)
	var red:=actor(system,ai,ItemCatalog.ITEMS[1],local.global_position+Vector3(0,0,30),ai)
	await wait_wall(0.15);reset_meter();await wait_wall(0.55)
	var normal_rms:=rms()
	check(normal_rms>0.0001,"General shell flight is present")
	var index:=audio.projectiles.assignments.find(red)
	var voice:=audio.projectiles.voices[index];var decoder:=voice.get_stream_playback();var starts:=audio.projectiles.starts
	red.target=local
	await wait_wall(0.35);reset_meter();await wait_wall(0.55)
	var threat_rms:=rms()
	check(threat_rms>normal_rms*3 and threat_rms>0.006,"Incoming red has materially stronger decoded PCM at 30 m")
	check(voice.get_stream_playback()==decoder and audio.projectiles.starts==starts,"Threat transition changes mix without restarting flight")
	# Competing close shells must not silence the red hunting the player.
	for i in 3:actor(system,ai,ItemCatalog.ITEMS[2],local.global_position+Vector3(3+i*3,0,0))
	red.global_position=local.global_position+Vector3(0,0,60)
	await wait_wall(0.1)
	check(audio.projectiles.assignments.has(red) and audio.projectiles.voices.filter(func(v:AudioStreamPlayer3D)->bool:return v.playing).size()==3,"Incoming red stays in bounded pool despite closer greens")
	var held:=voice.get_stream_playback()
	app.pause_session();var held_position:=held.get_playback_position();await wait_wall(0.2)
	check(absf(held.get_playback_position()-held_position)<0.035,"Threat decoder freezes on pause")
	app.resume_session()
	check(voice.get_stream_playback()==held,"Threat resumes same decoder")
	AudioServer.set_bus_mute(music_bus,false);app.audio.engine.stream_paused=false
	reset_meter();await wait_wall(0.4)
	var combined_peak:=peak
	check(combined_peak<0.95 and sample_frames>0,"Busy flight/engine/music mix has sampled headroom")
	red.expire()
	check(not audio.projectiles.assignments.has(red),"Expiration immediately stops foreground warning")
	app.return_home();await wait_wall(0.15)
	check(not audio.contact.playing and audio.projectiles.assignments.all(func(a:Variant)->bool:return a==null),"Exit clears collision and threat sounds")
	var result:={"checks":checks,"failures":failures,"real_time_mixer":true,"wall_request_to_pcm_ms":first_pcm_ms,"wall_peak":onset_peak,"normal_flight_rms_30m":normal_rms,"threat_flight_rms_30m":threat_rms,"threat_normal_ratio":threat_rms/maxf(normal_rms,0.000001),"combined_peak":combined_peak,"manual_listening_accepted":false,"driver_output_latency_seconds":AudioServer.get_output_latency()}
	FileAccess.open("res://artifacts/v074_wall_threat_playback.json",FileAccess.WRITE).store_string(JSON.stringify(result,"\t"))
	await music.shutdown();decoder=null;held=null
	AudioServer.remove_bus_effect(0,capture_slot);app.queue_free();for i in 5:await process_frame
	print("Wall/threat native: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
