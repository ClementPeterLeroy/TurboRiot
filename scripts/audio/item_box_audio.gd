class_name ItemBoxAudio
extends Node
## Observes local collection and actual ItemSlot changes. Owns no reward/timing logic.
@export var break_recording: AudioStream = preload("res://resources/sfx/item_box_break.wav")
@export var tick_recording: AudioStream = preload("res://resources/sfx/scrolling_item_box.wav")
@export var confirmation_recording: AudioStream = preload("res://resources/sfx/item_box_confirmation.wav")
@export var break_gain_db := -7.0
@export var break_start_seconds := 0.0148 # Skip quiet lead-in, near a stereo zero crossing.
@export var tick_gain_db := -16.0
@export var confirmation_gain_db := -4.0
var output_enabled := DisplayServer.get_name() != "headless"
var destruction := AudioStreamPlayer3D.new()
var tick := AudioStreamPlayer.new()
var confirmation := AudioStreamPlayer.new()
var kart: KartController
var slot: ItemSlot
var inventory: KartInventory
var active := false
var paused := false
var counts := {"break":0,"tick":0,"confirmation":0}
var rng := RandomNumberGenerator.new()
var _connections: Array[Dictionary] = []
var _collection := -1
var _reward: ItemDefinition
var _armed := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	rng.randomize()
	destruction.stream = break_recording
	destruction.volume_db = break_gain_db
	destruction.unit_size = 12
	destruction.max_distance = 64
	destruction.panning_strength = 0.35
	tick.stream = tick_recording
	confirmation.stream = confirmation_recording
	for voice in [destruction, tick, confirmation]:
		voice.bus = "Effects"
		add_child(voice)

func _connect_event(source: Signal, callback: Callable) -> void:
	source.connect(callback)
	_connections.append({"signal":source,"callback":callback})

func bind(value: KartController, view: ItemSlot) -> void:
	unbind()
	if not is_instance_valid(value) or not is_instance_valid(view): return
	kart = value
	slot = view
	inventory = slot.inventory
	_collection = inventory.collected
	_connect_event(slot.displayed_item_changed, _on_tick)
	_connect_event(slot.reward_revealed, _on_reveal)
	_connect_event(slot.roulette_cancelled, cancel)
	_connect_event(inventory.presentation_cancelled, cancel)
	_connect_event(kart.reset_performed, cancel)

func unbind() -> void:
	cancel()
	for connection in _connections:
		var source: Signal = connection.signal
		if is_instance_valid(source.get_object()) and source.is_connected(connection.callback): source.disconnect(connection.callback)
	_connections.clear()
	for voice in [destruction,tick,confirmation]: voice.stream_paused = false
	kart = null
	slot = null
	inventory = null
	active = false
	paused = false

func set_active(value: bool) -> void:
	active = value
	if not active: cancel()

func pause_audio(value: bool) -> void:
	paused = value
	for voice in [destruction,tick,confirmation]: voice.stream_paused = value

func _can_play() -> bool:
	return active and not paused and is_instance_valid(kart) and is_instance_valid(inventory) and not get_tree().paused

func collected(driver: KartController, at: Vector3) -> void:
	if not _can_play() or driver != kart or inventory.held == null or inventory.reveal_duration <= 0: return
	if inventory.collected == _collection: return
	cancel()
	_collection = inventory.collected
	_reward = inventory.held
	_armed = true
	destruction.global_position = at
	counts["break"] += 1
	if output_enabled: destruction.play(break_start_seconds)

func _matches(collection: int) -> bool:
	return _can_play() and _armed and collection == _collection and inventory.held == _reward

func _on_tick(_item: ItemDefinition, collection: int) -> void:
	if not _matches(collection): return
	tick.stop() # The 404 ms source is longer than a fast icon interval; one voice only.
	tick.pitch_scale = rng.randf_range(0.985,1.015)
	tick.volume_db = tick_gain_db
	counts["tick"] += 1
	if output_enabled: tick.play()

func _on_reveal(item: ItemDefinition, collection: int) -> void:
	if not _matches(collection) or item != _reward or slot.icon.texture != item.icon: return
	_armed = false
	tick.stop()
	confirmation.stop()
	confirmation.volume_db = confirmation_gain_db
	counts["confirmation"] += 1
	if output_enabled: confirmation.play()

func cancel() -> void:
	_armed = false
	_reward = null
	for voice in [destruction,tick,confirmation]: voice.stop()

func _exit_tree() -> void:
	unbind()
	for voice in [destruction,tick,confirmation]: voice.stream = null
