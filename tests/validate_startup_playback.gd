extends SceneTree
## Actual video/audio/finished-signal validation. Never use --fixed-fps.
var checks:=0
var failures:=0
var capture:=AudioEffectCapture.new()
var captured_frames:=0
var captured_peak:=0.0
var position_samples: Array[Dictionary]=[]
func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures+=1;push_error("FAIL: "+label)
func run() -> void:
	Engine.max_fps=120
	StartupCinematic.consumed_in_session=false
	var music:=root.get_node("MusicManager") as MusicController
	music.stop_all()
	var starts: int=music.starts[&"menu"]
	var flow:=load("res://scenes/ui/startup_cinematic.tscn").instantiate() as StartupCinematic
	flow.settings.path="res://.godot/v075_startup/native_settings.cfg"
	root.add_child(flow);current_scene=flow
	var weak_stream: WeakRef=weakref(flow.video.stream)
	check(flow.phase==StartupCinematic.Phase.PLAYING and flow.video.is_playing(),"Automatic native startup video")
	check(flow.logo.modulate.a==0 and flow.app==null,"Initially invisible independent logo; no underlying app")
	check(flow.video.bus==&"Music" and flow.settings.volumes.Music==0.35,"Existing settings and Music/Master control cinematic audio")
	check(flow.video.get_stream_length()>7.9 and flow.duration_seconds<8.0,"Measured actual duration rather than assumed eight seconds")
	var bus:=AudioServer.get_bus_index("Music");var effect_index:=AudioServer.get_bus_effect_count(bus)
	capture.buffer_length=0.5;AudioServer.add_bus_effect(bus,capture)
	var app: TurboApplication
	var saved:={"finished":false,"duration":flow.duration_seconds,"transition_ms":0.0,"failure":""}
	flow.menu_revealed.connect(func(value:TurboApplication)->void:
		saved["app"]=value
		saved.finished=flow.finished_signal_seen
		saved.transition_ms=float(flow.menu_revealed_usec-flow.transition_started_usec)/1000
		saved.failure=flow.failure_reason
		check(flow.video.stream==null and not flow.video.is_playing(),"Video decoder/audio released before revealed menu")
		check(flow.phase==StartupCinematic.Phase.WAIT_RELEASE,"Held cinematic input is still gated at menu reveal"))
	var deadline:=Time.get_ticks_msec()+18000
	var flags:={"input":false,"wide":false,"full":false,"early":false,"logo":false,"gate":false}
	var last_recorded:=-1.0
	while is_instance_valid(flow) and Time.get_ticks_msec()<deadline:
		await process_frame
		if not is_instance_valid(flow):break
		var pos:=flow.video.stream_position
		if flow.phase==StartupCinematic.Phase.PLAYING:
			check(not music.menu_player.playing and int(music.starts[&"menu"])==starts,"No menu music during cinematic")
			if pos>0.2:
				var samples:=capture.get_buffer(capture.get_frames_available())
				captured_frames+=samples.size()
				for sample in samples:captured_peak=maxf(captured_peak,maxf(absf(sample.x),absf(sample.y)))
			if pos-last_recorded>0.2:
				position_samples.append({"position":pos,"logo_alpha":flow.logo.modulate.a,"video_rect":str(flow.video.get_global_rect()),"viewport":str(flow.surface.size)})
				last_recorded=pos
			if pos<flow.duration_seconds-2.05:check(flow.logo.modulate.a==0,"Logo hidden before final two seconds")
			check(flow.logo.position.is_equal_approx((flow.surface.size-flow.logo.size)*0.5),"Logo stays exactly centred")
			check(absf(flow.video.size.x/flow.video.size.y-16.0/9)<0.001,"Native video preserves 16:9")
			if pos>1 and not flags.input:
				flags.input=true
				Input.action_press("ui_accept")
				var key:=InputEventKey.new();key.keycode=KEY_ENTER;key.physical_keycode=KEY_ENTER;key.pressed=true;Input.parse_input_event(key)
				var cancel:=InputEventJoypadButton.new();cancel.device=0;cancel.button_index=JOY_BUTTON_B;cancel.pressed=true;Input.parse_input_event(cancel);var released:=cancel.duplicate() as InputEventJoypadButton;released.pressed=false;Input.parse_input_event(released)
				check(flow.app==null and flow.phase==StartupCinematic.Phase.PLAYING,"Keyboard/controller events neither skip nor activate a hidden menu")
			if pos>2 and not flags.wide:
				flags.wide=true;root.size=Vector2i(1024,768)
			if pos>2.5 and not flags.early:
				flags.early=true
				check(flow.video.position.y>0,"4:3 video receives black letterboxing")
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://artifacts/v075_startup_letterbox.png")
			if pos>3.1 and not flags.full:
				flags.full=true;flow.settings.fullscreen=true;flow.settings.apply_display(root)
			if pos>flow.duration_seconds-1.3 and not flags.logo:
				flags.logo=true
				check(flow.logo.modulate.a>0.99,"Logo completes half-second fade and remains visible")
				check(root.mode==Window.MODE_FULLSCREEN,"Video plays in native fullscreen")
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://artifacts/v075_startup_logo.png")
		elif flow.phase==StartupCinematic.Phase.WAIT_RELEASE:
			flags.gate=true;app=flow.app
			Input.action_release("ui_accept")
			check(is_instance_valid(app) and app.screen=="home" and app.game==null,"Held Enter cannot accidentally start a race")
			var key:=InputEventKey.new();key.keycode=KEY_ENTER;key.physical_keycode=KEY_ENTER;key.pressed=false;Input.parse_input_event(key)
	app=saved.get("app") as TurboApplication
	check(not is_instance_valid(flow) and is_instance_valid(app),"Startup presentation frees itself and hands off application")
	check(flags.gate and app.screen=="home","Held input is released before menu navigation resumes")
	check(saved.finished and saved.failure=="","Actual player finished signal triggers normal transition")
	check(float(saved.transition_ms)>=550 and float(saved.transition_ms)<1200,"Short fade-to-black and menu reveal")
	check(captured_frames>0 and captured_peak>0.0001,"Converted cinematic audio decodes on existing Music bus")
	check(weak_stream.get_ref()==null,"Cinematic stream resource released")
	check(int(music.starts[&"menu"])==starts+1,"Existing menu music starts once during reveal")
	if is_instance_valid(app):
		for i in 3:app.show_credits();app.show_home();await process_frame
		check(root.find_children("*","VideoStreamPlayer",true,false).is_empty(),"Returning to menu/credits never recreates cinematic")
		var duplicate:=load("res://scenes/ui/startup_cinematic.tscn").instantiate() as StartupCinematic
		duplicate.settings.path="res://.godot/v075_startup/native_settings.cfg";root.add_child(duplicate)
		await process_frame
		check(not is_instance_valid(duplicate) and int(music.starts[&"menu"])==starts+1,"Session guard prevents replay and duplicate music/app")
		app.settings.fullscreen=false;app.settings.apply_display(root)
	await music.shutdown()
	AudioServer.remove_bus_effect(bus,effect_index)
	var result:={"checks":checks,"failures":failures,"finished_signal":saved.finished,"duration":saved.duration,"transition_ms":saved.transition_ms,"cinematic_pcm_peak":captured_peak,"cinematic_pcm_frames":captured_frames,"samples":position_samples}
	FileAccess.open("res://artifacts/v075_startup_native.json",FileAccess.WRITE).store_string(JSON.stringify(result,"\t"))
	if is_instance_valid(app):app.queue_free()
	for i in 4:await process_frame
	print("Startup native: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
