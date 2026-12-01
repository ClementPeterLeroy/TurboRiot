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
		voice.unit_size = 8
		voice.max_distance = 45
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

func update(actors: Array[ItemActor], listener: KartController) -> void:
	if not is_instance_valid(listener): clear();return
	var candidates: Array[ItemActor] = []
	for actor in actors:
		if is_instance_valid(actor) and not actor.is_queued_for_deletion() and not actor.spent and actor.definition.identifier in [&"5B",&"5C"] and actor.global_position.distance_squared_to(listener.global_position) < 45*45:
			candidates.append(actor)
	candidates.sort_custom(func(a: ItemActor,b: ItemActor)->bool:
		return score(a,listener) < score(b,listener))
	if candidates.size() > 3: candidates.resize(3)
	for index in voices.size():
		if is_instance_valid(assignments[index]) and candidates.has(assignments[index]):
			voices[index].global_position = assignments[index].global_position
		else: _release(index)
	for actor in candidates:
		if assignments.has(actor): continue
		var index := assignments.find(null)
		assignments[index] = actor
		actor.expired.connect(_callbacks[index])
		actor.tree_exiting.connect(_callbacks[index])
		voices[index].global_position = actor.global_position
		starts += 1
		if output_enabled: voices[index].play(float(profile.flight_loop_begin)/profile.shell_flight.mix_rate)

func score(actor: ItemActor, listener: KartController) -> float:
	return actor.global_position.distance_to(listener.global_position) - (8.0 if actor.source == listener else 0.0)

func _exit_tree() -> void:
	clear()
	for voice in voices: voice.stream = null
