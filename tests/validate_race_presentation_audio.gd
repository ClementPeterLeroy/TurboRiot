extends SceneTree
## Native real-time decoder/timeline validation; never use --fixed-fps.
var checks:=0
var failures:=0
var metrics:={}
func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func wait_seconds(seconds: float) -> void:
	var until:=Time.get_ticks_msec()+int(seconds*1000)
	while Time.get_ticks_msec()<until:await process_frame
func run() -> void:
	Engine.max_fps=120
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path="res://.godot/v075_race_sequence/mixer_settings.cfg";app.auto_pause_on_focus_loss=false
	root.add_child(app)
	var sound:=app.audio.presentation_audio
	var resolved:={"finished":false}
	sound.confirmation.finished.connect(func()->void:resolved.finished=true)
	var setup:=RaceSetup.new();setup.opponents=6;setup.laps=3
	app.show_circuits(setup)
	var launch:=app.menu.gallery._start
	launch.pressed.emit()
	var confirmation_decoder:=sound.confirmation.get_stream_playback()
	launch.pressed.emit()
	check(sound.counts.confirmation==1 and sound.confirmation.bus==&"Effects","Repeated launch confirmation produces one race and one recorded cue")
	while app.transitioning:await process_frame
	var race:=app.game.get_node("RaceManager") as RaceManager
	check(sound.confirmation.get_stream_playback()==confirmation_decoder if sound.confirmation.playing else resolved.finished,"Loading preserves confirmation decoder or permits its natural completion")
	check(sound.fanfare.playing and not sound.countdown.playing,"Fanfare starts with loaded-grid introduction")
	var capture:=AudioEffectCapture.new();capture.buffer_length=0.5
	var bus:=AudioServer.get_bus_index("Master");var index:=AudioServer.get_bus_effect_count(bus)
	AudioServer.add_bus_effect(bus,capture)
	await wait_seconds(0.6)
	var samples:=capture.get_buffer(capture.get_frames_available());var peak:=0.0
	for sample in samples:peak=maxf(peak,maxf(absf(sample.x),absf(sample.y)))
	check(peak>0.001,"Recorded presentation produces actual decoded PCM")
	app.pause_session();await wait_seconds(0.1)
	var fanfare_at:=sound.fanfare.get_playback_position();var intro_at:=race.presentation_elapsed
	await wait_seconds(0.2)
	check(absf(sound.fanfare.get_playback_position()-fanfare_at)<0.001 and race.presentation_elapsed==intro_at,"Pause holds fanfare decoder and authoritative intro clock")
	app.resume_session()
	var deadline:=Time.get_ticks_msec()+15000
	var countdown_at:=0
	var sampled_mute:=false
	while Time.get_ticks_msec()<deadline and race.session.state!=RaceSession.State.RACING:
		await process_frame
		if sound.countdown.playing and countdown_at==0:
			countdown_at=Time.get_ticks_msec()
			check(not sound.fanfare.playing,"Fanfare resolves before continuous countdown begins")
		if countdown_at>0 and Time.get_ticks_msec()-countdown_at>900 and not sampled_mute:
			sampled_mute=true
			app.settings.muted.Effects=true;app.settings.apply_audio()
			await wait_seconds(0.15);capture.clear_buffer();await wait_seconds(0.12)
			samples=capture.get_buffer(capture.get_frames_available());var muted_peak:=0.0
			for sample in samples:muted_peak=maxf(muted_peak,maxf(absf(sample.x),absf(sample.y)))
			check(samples.size()>0 and muted_peak<0.00001,"Effects mute silences countdown/engine at actual Master output")
			app.settings.muted.Effects=false;app.settings.apply_audio()
	var position:=sound.countdown.get_playback_position()
	check(race.session.state==RaceSession.State.RACING and absf(position-3.0)<0.08,"Race release and official timer synchronize with the fourth horn")
	check(sound.countdown.playing and sound.counts.countdown==1,"Final horn continues naturally after controls release")
	check(app.get_node("/root/MusicManager").race_player.playing,"Existing race music begins at START")
	metrics={"go_audio_position":position,"countdown_to_go_ms":Time.get_ticks_msec()-countdown_at,"intro_pcm_peak":peak}
	await wait_seconds(1.1)
	check(not sound.countdown.playing and race.session.indicator()=="","Countdown naturally ends, START clears without replay")
	app.return_home();app.queue_free()
	AudioServer.remove_bus_effect(bus,index)
	await root.get_node("MusicManager").shutdown()
	for i in 8:await process_frame
	FileAccess.open("res://artifacts/v075_race_presentation_audio.json",FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"metrics":metrics},"\t"))
	print("Race presentation audio: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
