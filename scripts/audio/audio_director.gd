class_name AudioDirector
extends Node
const EVENTS := [&"navigate", &"confirm", &"back", &"countdown", &"go", &"engine", &"drift", &"drift_loop",
	&"mini_turbo", &"boost_pad", &"mushroom", &"collision", &"pickup", &"item_use", &"item_hit", &"lap", &"finish"]
var race: RaceManager
var kart_audio := KartAudio.new()
var item_box_audio := ItemBoxAudio.new()
var race_audio := RaceEffectsAudio.new()
var presentation_audio := RacePresentationAudio.new()
var engine: AudioStreamPlayer = kart_audio.engine
var drift_loop: AudioStreamPlayer = kart_audio.sliding
var events := {} # Transient diagnostics, never persisted.
var _voices: Array[AudioStreamPlayer] = []
var _ui_voices: Array[AudioStreamPlayer] = []
var _connections: Array[Dictionary] = []
var _cooldowns := {}
var _clock := 0.0
var _voice := 0
var _ui_voice := 0
var _countdown := -1
var _paused := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	MusicController.ensure_buses()
	add_child(presentation_audio)
	add_child(kart_audio)
	add_child(item_box_audio)
	add_child(race_audio)
	kart_audio.cue_triggered.connect(_on_kart_cue)
	for i in 12:
		var player := AudioStreamPlayer.new()
		player.bus = "Effects"
		player.volume_db = -12
		add_child(player)
		_voices.append(player)
	for i in 3:
		var player := AudioStreamPlayer.new()
		player.bus = "Effects"
		add_child(player)
		_ui_voices.append(player)

func play(event: StringName, at: Variant = null) -> void:
	if event in [&"engine", &"drift_loop", &"drift", &"mini_turbo"]: return # Owned by authoritative kart audio.
	if _clock < float(_cooldowns.get(event, -1)): return
	var gain := 1.0
	if at is Vector3 and is_instance_valid(race):
		gain = clampf(1 - at.distance_to(race.kart.global_position) / 50, 0, 1)
	if gain == 0: return
	_cooldowns[event] = _clock + (0.16 if event == &"collision" else 0.06)
	events[event] = int(events.get(event, 0)) + 1
	if DisplayServer.get_name() == "headless": return
	var ui_event := event in [&"navigate", &"confirm", &"back"]
	var player := _ui_voices[_ui_voice % _ui_voices.size()] if ui_event else _voices[_voice % _voices.size()]
	if ui_event: _ui_voice += 1
	else: _voice += 1
	player.stop()
	player.stream = RiotSounds.sound(event)
	player.volume_db = -12 + linear_to_db(maxf(0.01, gain))
	player.play()

func _connect_event(source: Signal, callback: Callable) -> void:
	source.connect(callback)
	_connections.append({"signal": source, "callback": callback})

func bind_race(value: RaceManager, items: ItemSystem) -> void:
	unbind_race()
	race = value
	presentation_audio.bind(race)
	_countdown = -1
	_connect_event(race.session.state_changed, _on_state)
	_connect_event(race.session.lap_completed, func(_lap: int, _time: float) -> void: play(&"lap"))
	_connect_event(items.sound_requested, func(event: StringName, at: Vector3) -> void:
		if event not in [&"pickup",&"item_use",&"item_hit",&"collision"]: play(event, at))
	var hud := race.get_parent().get_node("HUD") as RaceHUD
	if not race.ai_only: item_box_audio.bind(race.kart, hud.item_slot)
	_connect_event(items.box_collected, item_box_audio.collected)
	item_box_audio.set_active(race.session.state == RaceSession.State.RACING)
	race_audio.bind(race,items)
	race_audio.set_active(race.session.state == RaceSession.State.RACING)
	kart_audio.bind(race.kart)
	kart_audio.set_active(race.session.state != RaceSession.State.FINISHED)

func unbind_race() -> void:
	for connection in _connections:
		var source: Signal = connection.signal
		if is_instance_valid(source.get_object()) and source.is_connected(connection.callback): source.disconnect(connection.callback)
	_connections.clear()
	presentation_audio.unbind()
	race = null
	_paused = false
	kart_audio.unbind()
	item_box_audio.unbind()
	race_audio.unbind()
	for voice in _voices: voice.stop()
	_cooldowns.clear()

func pause_audio(value: bool) -> void:
	_paused = value
	presentation_audio.pause_audio(value)
	kart_audio.pause_audio(value)
	item_box_audio.pause_audio(value)
	race_audio.pause_audio(value)
	for voice in _voices: voice.stop()

func _on_state(state: RaceSession.State) -> void:
	item_box_audio.set_active(state == RaceSession.State.RACING)
	race_audio.set_active(state == RaceSession.State.RACING)
	kart_audio.set_active(state != RaceSession.State.FINISHED or race.kart.driving_enabled)
	if state == RaceSession.State.RACING: events[&"go"]=int(events.get(&"go",0))+1
	if state == RaceSession.State.FINISHED:
		play(&"finish")

func _process(delta: float) -> void:
	_clock += delta
	if not is_instance_valid(race) or _paused: return
	if race.session.state == RaceSession.State.COUNTDOWN:
		var count := ceili(race.session.countdown_remaining)
		if count > 0 and count != _countdown:
			_countdown = count
			events[&"countdown"]=int(events.get(&"countdown",0))+1
	kart_audio.observe_events()

func _exit_tree() -> void:
	unbind_race()
	for player in _voices + _ui_voices:
		player.stop()
		player.stream = null

func _on_kart_cue(event: StringName) -> void:
	if event in [&"drift", &"mini_turbo", &"mushroom"]:
		events[event] = int(events.get(event, 0)) + 1
	else: play(event)
