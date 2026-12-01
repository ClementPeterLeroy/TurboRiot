class_name ProjectileAudio
extends Node
## Three reusable spatial loops, selected from the existing actor registry.
var output_enabled := DisplayServer.get_name() != "headless"
var voices: Array[AudioStreamPlayer3D] = []
var assignments: Array = [null,null,null]
var _callbacks: Array[Callable] = []
var starts := 0
var profile: RaceAudioProfile

func configure(value: RaceAudioProfile) -> void:
	profile = value
	var stream := profile.shell_flight.duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = profile.flight_loop_begin
	stream.loop_end = profile.flight_loop_end
	for index in 3:
		var voice := AudioStreamPlayer3D.new()
		voice.bus = "Effects"
		voice.stream = stream
		voice.volume_db = profile.flight_gain_db
		voice.unit_size = profile.flight_unit_size
		voice.max_distance = profile.flight_max_distance
		voice.max_db = 0
		add_child(voice)
		voices.append(voice)
		_callbacks.append(_release.bind(index))

func _release(index: int) -> void:
	var actor: Variant = assignments[index]
	if is_instance_valid(actor):
		if actor.expired.is_connected(_callbacks[index]): actor.expired.disconnect(_callbacks[index])
		if actor.tree_exiting.is_connected(_callbacks[index]): actor.tree_exiting.disconnect(_callbacks[index])
	assignments[index] = null
	voices[index].stop()

func clear() -> void:
	for index in voices.size(): _release(index)

func pause_audio(value: bool) -> void:
	for voice in voices: voice.stream_paused = value

func update(actors: Array[ItemActor], listener: KartController, delta := 0.0) -> void:
	if not is_instance_valid(listener): clear();return
	var candidates: Array[ItemActor] = []
	for actor in actors:
		if is_instance_valid(actor) and not actor.is_queued_for_deletion() and not actor.spent and actor.definition.identifier in [&"5B",&"5C"] and actor.global_position.distance_to(listener.global_position) < (profile.threat_flight_max_distance if is_threat(actor,listener) else profile.flight_max_distance):
			candidates.append(actor)
	candidates.sort_custom(func(a: ItemActor,b: ItemActor)->bool:
		return score(a,listener) < score(b,listener))
	if candidates.size() > 3: candidates.resize(3)
	for index in voices.size():
		if is_instance_valid(assignments[index]) and candidates.has(assignments[index]):
			voices[index].global_position = assignments[index].global_position
			_tune(index,assignments[index],listener,delta)
		else: _release(index)
	for actor in candidates:
		if assignments.has(actor): continue
		var index := assignments.find(null)
		assignments[index] = actor
		actor.expired.connect(_callbacks[index])
		actor.tree_exiting.connect(_callbacks[index])
		voices[index].global_position = actor.global_position
		_tune(index,actor,listener,0)
		starts += 1
		if output_enabled: voices[index].play(float(profile.flight_loop_begin)/profile.shell_flight.mix_rate)

func is_threat(actor: ItemActor, listener: KartController) -> bool:
	return actor.definition.identifier == &"5B" and actor.target == listener and actor.source != listener and listener.driving_enabled

func _tune(index: int, actor: ItemActor, listener: KartController, delta: float) -> void:
	var threat := is_threat(actor,listener)
	var target_gain := profile.threat_flight_gain_db if threat else profile.flight_gain_db
	var voice := voices[index]
	voice.volume_db = lerpf(voice.volume_db,target_gain,1-exp(-12*delta)) if delta > 0 else target_gain
	voice.unit_size = profile.threat_flight_unit_size if threat else profile.flight_unit_size
	voice.max_distance = profile.threat_flight_max_distance if threat else profile.flight_max_distance
	voice.pitch_scale = profile.threat_flight_pitch if threat else 1.0

func score(actor: ItemActor, listener: KartController) -> float:
	var distance := actor.global_position.distance_to(listener.global_position)
	if is_threat(actor,listener): return -1000+distance
	return distance - (8.0 if actor.source == listener else 0.0)

func _exit_tree() -> void:
	clear()
	for voice in voices: voice.stream = null
