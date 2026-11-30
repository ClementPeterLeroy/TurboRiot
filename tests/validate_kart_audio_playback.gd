extends SceneTree
## Real-time decoder/mixer probe. Do not use --fixed-fps.
var checks:=0
var failures:=0
var master_capture:=AudioEffectCapture.new()
var effects_capture:=AudioEffectCapture.new()
var metrics: Array[Dictionary]=[]
var stage_peak:=0.0
var stage_energy:=0.0
var stage_frames:=0
func _initialize() -> void: run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures+=1;push_error("FAIL: "+label)
func collect() -> void:
	var frames:=master_capture.get_buffer(master_capture.get_frames_available())
	for frame in frames:
		stage_peak=maxf(stage_peak,maxf(absf(frame.x),absf(frame.y)))
		stage_energy+=(frame.x*frame.x+frame.y*frame.y)*0.5
	stage_frames+=frames.size()
func wait_wall(seconds: float) -> void:
	var until:=Time.get_ticks_usec()+roundi(seconds*1000000)
	while Time.get_ticks_usec()<until:
		await process_frame
		collect()
func start_measure() -> void:
	master_capture.clear_buffer();effects_capture.clear_buffer()
	stage_peak=0;stage_energy=0;stage_frames=0
func measure(label: String) -> float:
	collect()
	var rms:=sqrt(stage_energy/maxi(1,stage_frames))
	metrics.append({"stage":label,"frames":stage_frames,"master_peak":stage_peak,"master_rms":rms})
	check(stage_frames>0,"Native mixer produced frames: "+label)
	check(stage_peak<0.95,"No clipped master mix: "+label)
	return rms
func run() -> void:
	Engine.max_fps=120
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path="res://.godot/v074/native_audio_settings.cfg";app.auto_pause_on_focus_loss=false;root.add_child(app)
	app.settings.resolution=Vector2i(960,540);app.settings.vsync=false;app.settings.apply_display(root)
	var setup:=RaceSetup.new();setup.opponents=0
	await app.start_session(setup,true)
	var race:=app.game.get_node("RaceManager") as RaceManager
	race.session.advance(3)
	var kart:=race.kart
	kart.set_physics_process(false);kart.get_node("Recovery").set_physics_process(false)
	var audio:=app.audio.kart_audio
	var music:=root.get_node("MusicManager") as MusicController
	master_capture.buffer_length=0.6;effects_capture.buffer_length=0.6
	var effects_bus:=AudioServer.get_bus_index("Effects")
	var master_slot:=AudioServer.get_bus_effect_count(0)
	var effects_slot:=AudioServer.get_bus_effect_count(effects_bus)
	AudioServer.add_bus_effect(0,master_capture);AudioServer.add_bus_effect(effects_bus,effects_capture)
	await wait_wall(0.3)
	check(audio.engine.playing,"Existing recording plays as persistent native engine")
	var decoder:=audio.engine.get_stream_playback()
	var starts: int=audio.counts[&"engine_start"]
	start_measure();await wait_wall(0.3);check(measure("idle with racing music")>0.0001,"Idle/music mix is audible")
	var effect_frames:=effects_capture.get_buffer(effects_capture.get_frames_available())
	var effect_peak:=0.0
	for frame in effect_frames:effect_peak=maxf(effect_peak,maxf(absf(frame.x),absf(frame.y)))
	check(effect_peak>0.0001,"Engine decoded PCM reaches existing Effects bus")
	audio.engine.seek(float(audio.profile.engine_loop_end)/audio.profile.engine.mix_rate-0.08)
	await wait_wall(0.3)
	check(audio.engine.playing and audio.engine.get_playback_position()<1,"Engine passes measured loop seam without stopping")
	check(audio.counts[&"engine_start"]==starts,"Loop seam does not retrigger play")
	# seek() intentionally replaces Godot's transport; compare subsequent updates to this decoder.
	decoder=audio.engine.get_stream_playback()
	kart.velocity=Vector3(0,0,-22);kart.current_command=DrivingCommand.new(1)
	start_measure();await wait_wall(0.6);measure("maximum cruising speed with music")
	check(audio.engine.pitch_scale>1.15 and audio.engine.pitch_scale<1.3,"Conservative speed-based native pitch")
	check(audio.engine.get_stream_playback()==decoder,"Acceleration preserves recording transport")
	kart.drift.active=true;kart.drift.charge=0;audio.observe_events()
	start_measure();await wait_wall(0.15);measure("drift ignition")
	check(audio.ignition.playing and audio.sliding.playing and audio.counts[&"drift"]==1,"Actual ignition and friction play once on entry")
	audio.sliding.seek(float(audio.profile.sliding_loop_end)/audio.profile.sliding.mix_rate-0.04)
	await wait_wall(0.2)
	check(audio.sliding.playing and audio.sliding.get_playback_position()<1,"Sliding loops continuously through its seam")
	for charge in [0.0,1.0,2.0,3.5]:
		kart.drift.charge=charge
		start_measure();await wait_wall(0.65);measure("drift charge "+str(charge))
	check(audio.sparkle_history.size()>6,"Live sparkle sequence decoded during sustained drift")
	for index in range(1,audio.sparkle_history.size()):check(audio.sparkle_history[index]!=audio.sparkle_history[index-1],"Native sparkle variation avoids immediate repetition")
	var ignition_count: int=audio.counts[&"drift"]
	var saved_engine:=audio.engine.get_stream_playback().get_playback_position()
	var slide_decoder:=audio.sliding.get_stream_playback()
	app.pause_session()
	var held_engine:=audio.engine.get_stream_playback().get_playback_position()
	var held_slide:=slide_decoder.get_playback_position()
	var clock:=audio.sparkle_remaining
	await wait_wall(0.25)
	check(audio.engine.stream_paused and audio.sliding.stream_paused,"Both native loops suspended during application pause")
	check(absf(audio.engine.get_stream_playback().get_playback_position()-held_engine)<0.035,"Paused engine decoder retains position")
	check(absf(slide_decoder.get_playback_position()-held_slide)<0.035,"Paused friction decoder retains position")
	check(audio.sparkle_remaining==clock,"Paused sparkle clock does not advance")
	app.resume_session();await wait_wall(0.15)
	check(audio.engine.get_stream_playback()==decoder and audio.sliding.get_stream_playback()==slide_decoder,"Resume retains both decoder identities")
	check(audio.counts[&"drift"]==ignition_count and audio.counts[&"engine_start"]==starts,"Resume does not replay entry or engine start")
	metrics.append({"pause_engine_saved":saved_engine,"held":held_engine,"same_decoder":audio.engine.get_stream_playback()==decoder})
	kart.drift.clear();audio.observe_events()
	check(audio.sparkles.all(func(p:AudioStreamPlayer)->bool:return not p.playing),"Actual spark voices stop immediately on abort")
	await wait_wall(0.35)
	check(not audio.sliding.playing and audio.counts[&"mini_turbo"]==0,"Abort fades friction with no success sound")
	var pitch:=audio.engine.pitch_scale
	kart.activate_boost(&"mini_turbo",1.3,1);audio.observe_events()
	start_measure();await wait_wall(0.16);measure("accepted mini-turbo with music")
	check(audio.release.playing and audio.counts[&"mini_turbo"]==1,"Accepted mini-turbo plays original release burst once")
	check(audio.engine.pitch_scale>pitch+0.002,"Mini-turbo briefly accents native engine pitch")
	await wait_wall(0.5)
	check(audio.boost_accent==0 and absf(audio.engine.pitch_scale-pitch)<0.003,"Native engine returns smoothly to cruising pitch")
	var music_bus:=AudioServer.get_bus_index("Music")
	AudioServer.set_bus_mute(music_bus,true)
	AudioServer.set_bus_volume_db(effects_bus,linear_to_db(0.15));await wait_wall(0.15)
	start_measure();await wait_wall(0.25);var quiet:=measure("effects volume 0.15")
	AudioServer.set_bus_volume_db(effects_bus,linear_to_db(0.7));await wait_wall(0.15)
	start_measure();await wait_wall(0.25);var loud:=measure("effects volume 0.7")
	check(loud>quiet*2,"Existing Effects setting controls recorded kart audio")
	AudioServer.set_bus_mute(effects_bus,true);await wait_wall(0.15)
	start_measure();await wait_wall(0.2);check(measure("muted effects and music")<0.00001,"Effects mute actually silences decoded output")
	AudioServer.set_bus_mute(effects_bus,false);AudioServer.set_bus_mute(music_bus,false);app.settings.apply_audio()
	race.session._set_state(RaceSession.State.FINISHED)
	check(not audio.engine.playing and not audio.sliding.playing and audio.sparkles.all(func(p:AudioStreamPlayer)->bool:return not p.playing),"Race finish stops every kart loop/sequence")
	await app.start_session(app.setup,true,app.setup.event_roster)
	await wait_wall(0.2) # Let the restarted viewport complete a rendered frame before disposal.
	check(audio.engine.playing and audio.counts[&"engine_start"]==starts+1,"Restart creates one fresh countdown engine")
	app.return_home();await wait_wall(0.15)
	check(not audio.engine.playing and not audio.sliding.playing and audio.kart==null,"Returning home leaves no stale kart playback")
	var report:={"checks":checks,"failures":failures,"real_time_mixer":true,"metrics":metrics,"manual_listening_accepted":false}
	FileAccess.open("res://artifacts/v074_kart_audio_playback.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	await music.shutdown()
	decoder=null;slide_decoder=null
	AudioServer.remove_bus_effect(effects_bus,effects_slot);AudioServer.remove_bus_effect(0,master_slot)
	app.queue_free();for i in 5:await process_frame
	print("Kart audio native: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
