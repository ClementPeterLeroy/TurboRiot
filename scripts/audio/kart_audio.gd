class_name KartAudio
extends Node
## Local, non-spatial kart mix. Observe gameplay; never write its state.
signal cue_triggered(event: StringName)
@export var profile: KartAudioProfile = preload("res://resources/audio/local_kart_audio.tres")
var output_enabled := DisplayServer.get_name() != "headless"
var kart: KartController
var engine := AudioStreamPlayer.new()
var sliding := AudioStreamPlayer.new()
var ignition := AudioStreamPlayer.new()
var release := AudioStreamPlayer.new()
var sparkles: Array[AudioStreamPlayer] = []
var rng := RandomNumberGenerator.new()
var counts := {&"engine_start":0, &"sliding_start":0, &"drift":0, &"mini_turbo":0, &"sparkle":0}
var last_sparkle := -1
var sparkle_history: Array[int] = [] # Bounded transient inspection, not saved statistics.
var engine_running := false
var sliding_running := false
var active := false
var paused := false
var boost_accent := 0.0
var sparkle_remaining := 0.0
var _drifting := false
var _boost_serial := 0
var _previous_speed := 0.0
var _sliding_gain := 0.0
var _spark_voice := 0
var asset_issues := PackedStringArray()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	process_physics_priority = 30 # Observe movement/race/items after their existing updates.
	rng.randomize()
	for player in [engine, sliding, ignition, release]:
		player.bus = "Effects"
		add_child(player)
	for index in 2:
		var player := AudioStreamPlayer.new()
		player.bus = "Effects"
		add_child(player)
		sparkles.append(player)
	_configure_recordings()

func _loop_copy(stream: AudioStreamWAV, begin: int, end: int) -> AudioStreamWAV:
	var copy := stream.duplicate() as AudioStreamWAV
	copy.loop_mode = AudioStreamWAV.LOOP_FORWARD
	copy.loop_begin = begin
	copy.loop_end = end
	return copy

func _configure_recordings() -> void:
	asset_issues = profile.issues() if profile else PackedStringArray(["A KartAudioProfile is required."])
	if not asset_issues.is_empty():
		push_error("Kart audio: " + "; ".join(asset_issues))
		return
	# Duplicate playback metadata only; never alter source PCM or imported resources.
	engine.stream = _loop_copy(profile.engine, profile.engine_loop_begin, profile.engine_loop_end)
	sliding.stream = _loop_copy(profile.sliding, profile.sliding_loop_begin, profile.sliding_loop_end)
	ignition.stream = profile.ignition
	release.stream = profile.release
	engine.pitch_scale = profile.idle_pitch
	engine.volume_db = -70
	sliding.volume_db = -70

func bind(value: KartController) -> void:
	unbind()
	kart = value
	if not is_instance_valid(kart) or not asset_issues.is_empty(): return
	kart.reset_performed.connect(reset_audio)
	_boost_serial = kart.boost.activation_serial
	active = true
	_start_engine()

func unbind() -> void:
	if is_instance_valid(kart) and kart.reset_performed.is_connected(reset_audio):
		kart.reset_performed.disconnect(reset_audio)
	reset_audio()
	engine.stop()
	engine_running = false
	active = false
	paused = false
	for player in [engine, sliding]: player.stream_paused = false
	kart = null

func set_active(value: bool) -> void:
	active = value and is_instance_valid(kart) and asset_issues.is_empty()
	if active: _start_engine()
	else:
		reset_audio()
		engine.stop()
		engine_running = false

func _start_engine() -> void:
	if engine_running or not active or paused: return
	engine_running = true
	counts[&"engine_start"] += 1
	if output_enabled: engine.play(float(profile.engine_loop_begin) / profile.engine.mix_rate)

func reset_audio() -> void:
	_drifting = false
	_previous_speed = 0
	boost_accent = 0
	sparkle_remaining = 0
	_sliding_gain = 0
	sliding_running = false
	sliding.stop()
	sliding.volume_db = -70
	ignition.stop()
	release.stop()
	for player in sparkles: player.stop()
	if is_instance_valid(kart): _boost_serial = kart.boost.activation_serial

func pause_audio(value: bool) -> void:
	paused = value
	engine.stream_paused = value
	sliding.stream_paused = value
	ignition.stop()
	release.stop()
	for player in sparkles: player.stop()
	if not value and active: _start_engine()

func _play_one(player: AudioStreamPlayer, event: StringName, gain: float, start_seconds := 0.0) -> void:
	player.volume_db = gain
	player.pitch_scale = 1.0
	counts[event] = int(counts.get(event, 0)) + 1
	if output_enabled:
		player.stop()
		player.play(start_seconds)
	cue_triggered.emit(event)

func observe_events() -> void:
	if not active or paused or not is_instance_valid(kart): return
	if is_inside_tree() and get_tree().paused: return
	var drifting := kart.driving_enabled and kart.drift.active
	if drifting and not _drifting:
		_play_one(ignition, &"drift", profile.ignition_gain_db, profile.ignition_start_seconds)
		sparkle_remaining = profile.sparkle_intervals.x
		if not sliding_running:
			sliding_running = true
			counts[&"sliding_start"] += 1
			if output_enabled: sliding.play(float(profile.sliding_loop_begin) / profile.sliding.mix_rate)
	if not drifting:
		sparkle_remaining = 0
		for player in sparkles: player.stop()
	_drifting = drifting
	if kart.boost.activation_serial != _boost_serial:
		_boost_serial = kart.boost.activation_serial
		if kart.boost.active():
			boost_accent = profile.boost_accent_seconds
			if kart.boost.source == &"mini_turbo":
				for player in sparkles: player.stop()
				sliding.stop()
				sliding_running = false
				_sliding_gain = 0
				_play_one(release, &"mini_turbo", profile.release_gain_db)
			elif kart.boost.source in [&"boost_pad", &"mushroom"]:
				cue_triggered.emit(kart.boost.source)

func sparkle_interval() -> float:
	return profile.sparkle_intervals[clampi(kart.drift.level(kart.config), 0, 3)]

func _sparkle() -> void:
	var variation := rng.randi_range(0, 2) if last_sparkle < 0 else (last_sparkle + rng.randi_range(1, 2)) % 3
	last_sparkle = variation
	sparkle_history.append(variation)
	if sparkle_history.size() > 32: sparkle_history.pop_front()
	var voice := sparkles[_spark_voice % sparkles.size()]
	_spark_voice += 1
	voice.stop()
	voice.stream = profile.sparkles[variation]
	voice.pitch_scale = rng.randf_range(0.97, 1.03)
	voice.volume_db = profile.sparkle_gain_db + rng.randf_range(-0.8, 0.8)
	counts[&"sparkle"] += 1
	if output_enabled: voice.play()

func _physics_process(delta: float) -> void:
	advance_audio(delta)

func advance_audio(delta: float) -> void:
	if not active or paused or not is_instance_valid(kart) or delta <= 0: return
	if is_inside_tree() and get_tree().paused: return
	observe_events()
	var speed := Vector2(kart.velocity.x, kart.velocity.z).length()
	var normalized_speed := clampf(speed / maxf(kart.config.max_forward_speed, 0.01), 0, 1)
	var acceleration := clampf((speed - _previous_speed) / delta / maxf(kart.config.acceleration, 0.01), -1, 1)
	_previous_speed = speed
	var pulse := clampf(boost_accent / maxf(profile.boost_accent_seconds, 0.01), 0, 1)
	var target_pitch := profile.idle_pitch + normalized_speed * profile.speed_pitch_range
	target_pitch += kart.current_command.throttle * profile.throttle_pitch_range + maxf(0, acceleration) * profile.acceleration_pitch_range + pulse * profile.boost_pitch_range
	engine.pitch_scale = lerpf(engine.pitch_scale, target_pitch, 1.0 - exp(-profile.pitch_response * delta))
	var gain := lerpf(profile.idle_gain_db, profile.cruising_gain_db, normalized_speed) + pulse * profile.boost_gain_db
	engine.volume_db = lerpf(engine.volume_db, gain, 1.0 - exp(-profile.gain_response * delta))
	boost_accent = maxf(0, boost_accent - delta)
	var lateral := absf(kart.velocity.dot(kart.global_basis.x))
	var friction := lerpf(0.75, 1.0, clampf(lateral / 6.0, 0, 1)) if _drifting else 0.0
	_sliding_gain = lerpf(_sliding_gain, friction, 1.0 - exp(-profile.sliding_response * delta))
	sliding.volume_db = profile.sliding_gain_db + linear_to_db(maxf(_sliding_gain, 0.0001))
	if not _drifting and _sliding_gain < 0.001:
		sliding.stop()
		sliding_running = false
	if _drifting:
		var interval := sparkle_interval()
		sparkle_remaining = minf(sparkle_remaining, interval) - delta
		if sparkle_remaining <= 0:
			_sparkle()
			sparkle_remaining = maxf(0.01, sparkle_remaining + interval)

func _exit_tree() -> void:
	unbind()
	for player in [engine, sliding, ignition, release] + sparkles:
		player.stop()
		player.stream = null
