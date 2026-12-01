class_name StartupCinematic
extends CanvasLayer
## One startup presentation; gameplay/menu scenes and the music manager stay reusable.
signal menu_revealed(app: TurboApplication)
signal completed(app: TurboApplication)
enum Phase { INITIAL, PLAYING, FADING_OUT, FADING_IN, WAIT_RELEASE, DONE }
const APP := preload("res://scenes/app.tscn")
static var consumed_in_session := false
@export_file("*.ogv") var video_path := "res://resources/px/intro_turbo_riot.ogv"
@export_file("*.json") var metadata_path := "res://resources/px/intro_turbo_riot.json"
@onready var surface: Control = $Surface
@onready var content: Control = $Surface/Content
@onready var video: VideoStreamPlayer = $Surface/Content/VideoContainer/Video
@onready var logo: TextureRect = $Surface/Content/LogoOverlay
@onready var overlay: ColorRect = $Surface/TransitionOverlay
var settings := AppSettings.new()
var phase := Phase.INITIAL
var duration_seconds := 0.0
var last_position := 0.0
var finished_signal_seen := false
var failure_reason := ""
var app: TurboApplication
var transition_started_usec := 0
var menu_revealed_usec := 0
var _last_progress_msec := 0
var _started_msec := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	get_window().min_size = Vector2i(960,540)
	if consumed_in_session:
		for node in get_tree().root.get_children():
			if node is TurboApplication:
				app = node
				_finish()
				return
	MusicController.ensure_buses()
	settings.load_settings()
	settings.apply_audio()
	settings.apply_display(get_window())
	surface.resized.connect(_layout_logo)
	_layout_logo()
	logo.modulate.a = 0
	video.finished.connect(_on_finished)
	if consumed_in_session:
		_begin_transition()
		return
	consumed_in_session = true
	# The existing autoload does not auto-play; clear any unusual stale transport.
	get_node("/root/MusicManager").stop_all()
	if not ResourceLoader.exists(video_path):
		_fail("Startup video missing: "+video_path)
		return
	var stream := load(video_path) as VideoStream
	if stream == null:
		_fail("Startup video could not be loaded: "+video_path)
		return
	video.stream = stream
	duration_seconds = video.get_stream_length()
	if duration_seconds <= 0 and FileAccess.file_exists(metadata_path):
		var metadata: Variant = JSON.parse_string(FileAccess.get_file_as_string(metadata_path))
		if metadata is Dictionary: duration_seconds = float(metadata.get("duration_seconds",0))
	if not is_finite(duration_seconds) or duration_seconds <= 0:
		_fail("Startup video has no valid measured duration.")
		return
	phase = Phase.PLAYING
	_started_msec = Time.get_ticks_msec()
	_last_progress_msec = _started_msec
	video.play()

static func logo_alpha(position: float, length: float) -> float:
	var t := clampf((position-maxf(0,length-2.0))/0.5,0,1)
	return t*t*(3-2*t)

func _layout_logo() -> void:
	if not is_instance_valid(logo): return
	var area := surface.size
	var video_width := minf(area.x,area.y*16.0/9.0)
	var width := minf(area.x*0.45,video_width*0.55)
	var ratio := float(logo.texture.get_width())/logo.texture.get_height()
	logo.size = Vector2(width,width/ratio)
	logo.position = (area-logo.size)*0.5

func _process(_delta: float) -> void:
	if phase == Phase.PLAYING:
		var position := video.stream_position
		logo.modulate.a = logo_alpha(position,duration_seconds)
		if position > last_position+0.001:
			last_position = position
			_last_progress_msec = Time.get_ticks_msec()
		if Time.get_ticks_msec()-_started_msec > int((duration_seconds+5.0)*1000):
			_fail("Startup video exceeded its measured playback window.")
		elif Time.get_ticks_msec()-_last_progress_msec > 3000:
			_fail("Startup video made no playback progress.")
		elif not video.is_playing() and Time.get_ticks_msec()-_started_msec > 500:
			_fail("Startup video stopped before its finished signal.")
	elif phase == Phase.WAIT_RELEASE and _inputs_released():
		_finish()

func _on_finished() -> void:
	if phase != Phase.PLAYING: return
	finished_signal_seen = true
	_begin_transition()

func _fail(reason: String) -> void:
	failure_reason = reason
	push_warning(reason)
	_begin_transition()

func _begin_transition() -> void:
	if phase in [Phase.FADING_OUT,Phase.FADING_IN,Phase.WAIT_RELEASE,Phase.DONE]: return
	phase = Phase.FADING_OUT
	transition_started_usec = Time.get_ticks_usec()
	var fade := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_property(overlay,"color:a",1.0,0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await fade.finished
	# Stop/release cinematic sound before the application starts menu music.
	video.stop()
	video.stream = null
	content.hide()
	app = APP.instantiate() as TurboApplication
	app.prepared_settings = settings
	get_tree().root.add_child(app)
	get_tree().current_scene = app
	phase = Phase.FADING_IN
	fade = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_property(overlay,"color:a",0.0,0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await fade.finished
	menu_revealed_usec = Time.get_ticks_usec()
	phase = Phase.WAIT_RELEASE
	menu_revealed.emit(app)
	if _inputs_released(): _finish()

func _inputs_released() -> bool:
	if Input.is_anything_pressed(): return false
	for device in Input.get_connected_joypads():
		for axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y,JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y]:
			if absf(Input.get_joy_axis(device,axis))>0.25: return false
	return true

func _input(_event: InputEvent) -> void:
	if phase != Phase.DONE: get_viewport().set_input_as_handled()

func _finish() -> void:
	if is_instance_valid(app): get_tree().current_scene = app
	phase = Phase.DONE
	completed.emit(app)
	queue_free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		get_tree().quit()

func _exit_tree() -> void:
	if is_instance_valid(video):
		video.stop()
		video.stream = null
