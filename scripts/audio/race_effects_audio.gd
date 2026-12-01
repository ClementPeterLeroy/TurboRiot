class_name RaceEffectsAudio
extends Node
## Bounded presentation of authoritative contacts/actions; never changes gameplay.
@export var profile: RaceAudioProfile = preload("res://resources/audio/race_effects_audio.tres")
var output_enabled := DisplayServer.get_name() != "headless"
var projectiles := ProjectileAudio.new()
var impact := AudioStreamPlayer.new()
var contact := AudioStreamPlayer.new()
var reaction := AudioStreamPlayer.new()
var recovery := AudioStreamPlayer.new()
var boost := AudioStreamPlayer.new()
var spatial: Array[AudioStreamPlayer3D] = []
var _slots: Array[Dictionary] = []
var race: RaceManager
var system: ItemSystem
var local: KartController
var active := false
var paused := false
var clock := 0.0
var counts := {}
var history: Array[Dictionary] = [] # Bounded local inspection, not saved gameplay stats.
var _connections: Array[Dictionary] = []
var _cooldowns := {}
var _spinning := false
var _impact_until := 0.0
var _contact_until := 0.0
var _impact_rank := 9

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	process_physics_priority = 31
	for voice in [impact,contact,reaction,recovery,boost]:
		voice.bus = "Effects"
		add_child(voice)
	for index in 4:
		var voice := AudioStreamPlayer3D.new()
		voice.bus = "Effects"
		voice.unit_size = 9
		voice.max_distance = 45
		add_child(voice)
		spatial.append(voice)
		_slots.append({"until":0.0,"score":INF})
	var issues := profile.issues()
	if not issues.is_empty(): push_error("Race audio: "+"; ".join(issues));return
	add_child(projectiles)
	projectiles.configure(profile)

func _connect_event(source: Signal, callback: Callable) -> void:
	source.connect(callback)
	_connections.append({"signal":source,"callback":callback})

func bind(value: RaceManager, items: ItemSystem) -> void:
	unbind()
	race = value
	system = items
	local = race.kart
	_connect_event(items.item_activated, _on_item)
	_connect_event(items.item_impacted, _on_hit)
	_connect_event(race.get_node("KartContacts").contact_impact, _on_contact)
	_connect_event(local.reset_performed, _on_kart_reset)
	_connect_event(local.get_node("Recovery").recovered, _on_recovered)
	_spinning = local.effects.spinning() # No replay when binding an already affected kart.

func unbind() -> void:
	for entry in _connections:
		var source: Signal = entry.signal
		if is_instance_valid(source.get_object()) and source.is_connected(entry.callback): source.disconnect(entry.callback)
	_connections.clear()
	reset_audio()
	active = false
	paused = false
	for voice in [impact,contact,reaction,recovery,boost]+spatial: voice.stream_paused = false
	projectiles.pause_audio(false)
	race = null
	system = null
	local = null

func reset_audio() -> void:
	for voice in [impact,contact,reaction,recovery,boost]+spatial: voice.stop()
	projectiles.clear()
	_cooldowns.clear()
	_spinning = false
	_impact_until = 0
	_contact_until = 0
	_impact_rank = 9
	for slot in _slots: slot.until = 0;slot.score = INF

func set_active(value: bool) -> void:
	active = value
	if not active: reset_audio()

func pause_audio(value: bool) -> void:
	paused = value
	for voice in [impact,contact,reaction,recovery,boost]+spatial: voice.stream_paused = value
	projectiles.pause_audio(value)

func _available() -> bool:
	return active and not paused and is_instance_valid(local) and not get_tree().paused

func _note(event: StringName, gain: float, pitch := 1.0, duration := 0.0) -> void:
	counts[event] = int(counts.get(event,0))+1
	history.append({"event":event,"gain_db":gain,"pitch":pitch,"duration":duration,"physics_frame":Engine.get_physics_frames(),"clock":clock})
	if history.size() > 64: history.pop_front()

func _play(voice: Node, stream: AudioStream, gain: float, pitch := 1.0, start_seconds := 0.0) -> void:
	voice.stop()
	voice.stream = stream
	voice.volume_db = gain
	voice.pitch_scale = pitch
	if output_enabled: voice.play(start_seconds)

func _world(event: StringName, stream: AudioStream, at: Vector3, gain: float, rank: int, pitch := 1.0, duration := 0.0, start_seconds := 0.0) -> void:
	if stream == null: return
	var distance := at.distance_to(local.global_position)
	if distance > 45: return
	var score := float(rank)*100+distance
	var selected := -1
	for index in spatial.size():
		if _slots[index].until <= clock: selected = index;break
	if selected < 0:
		for index in spatial.size():
			if _slots[index].score > score and (selected < 0 or _slots[index].score > _slots[selected].score): selected = index
	if selected < 0: return
	var length := duration if duration > 0 else stream.get_length()/pitch
	_slots[selected] = {"until":clock+length,"score":score}
	spatial[selected].global_position = at
	_play(spatial[selected],stream,gain-6,pitch,start_seconds)
	_note(event,gain-6,pitch,length)

func _critical(event: StringName, stream: AudioStream, gain: float, pitch: float, duration: float, rank: int) -> void:
	if _impact_until > clock and _impact_rank < rank: return
	_impact_until = clock+duration
	_impact_rank = rank
	_play(impact,stream,gain,pitch)
	_note(event,gain,pitch,duration)

func collision(a: KartController, b: KartController, at: Vector3, strength: float, wall: bool) -> void:
	if not _available() or strength < 2 or not is_instance_valid(a): return
	var key := "w:%d"%a.get_instance_id() if wall else "%d:%d"%[mini(a.get_instance_id(),b.get_instance_id()),maxi(a.get_instance_id(),b.get_instance_id())]
	if float(_cooldowns.get(key,0)) > clock: return
	_cooldowns[key] = clock+0.25
	var intensity := clampf((strength-2)/18,0,1)
	var pitch := lerpf(0.92,0.82,intensity) if wall else 1.0
	var gain := lerpf(-17,-9,intensity)+(1.0 if wall else 0.0)
	var duration := lerpf(0.20,0.58,intensity) # Heavy contacts retain more of the original decay.
	var event := &"wall" if wall else &"kart_collision"
	if not race.ai_only and (a == local or b == local):
		# A collision starts now, independently of a still-playing item-hit tail.
		var mix_gain := gain-4.0 if _impact_until > clock else gain
		_contact_until = clock+duration
		_play(contact,profile.collision,mix_gain,pitch,profile.collision_start_seconds)
		_note(event,mix_gain,pitch,duration)
	else: _world(event,profile.collision,at,gain,4,pitch,duration,profile.collision_start_seconds)

func _on_contact(a: KartController,b: KartController,at: Vector3,strength: float) -> void:
	collision(a,b,at,strength,false)

func _on_item(kart: KartController, item: ItemDefinition, actor: ItemActor) -> void:
	if not _available(): return
	if item.identifier == &"5A":
		if kart == local and not race.ai_only:
			_play(boost,profile.mushroom,profile.boost_gain_db)
			_note(&"mushroom",profile.boost_gain_db)
		else: _world(&"mushroom",profile.mushroom,kart.global_position,profile.boost_gain_db,3)
	else:
		var banana := item.identifier == &"5D"
		_world(&"banana_drop" if banana else &"shell_launch",profile.banana_deploy if banana else profile.shell_launch,actor.global_position,-11,2 if kart == local else 3)
	projectiles.output_enabled = output_enabled
	projectiles.update(system.actors,local)

func _on_hit(actor: ItemActor, kart: KartController) -> void:
	if not _available(): return
	var banana := actor.definition.identifier == &"5D"
	var stream := profile.banana_hit if banana else profile.shell_hit
	var event := &"banana_hit" if banana else &"shell_hit"
	if kart == local and not race.ai_only: _critical(event,stream,profile.impact_gain_db,1,stream.get_length(),0)
	else: _world(event,stream,kart.global_position,profile.impact_gain_db,2)
	observe_spin()

func observe_spin() -> void:
	if not _available() or race.ai_only: return
	var spinning := local.effects.spinning()
	if spinning and not _spinning:
		_play(reaction,profile.spinout,profile.spinout_gain_db)
		_note(&"spinout",profile.spinout_gain_db)
	_spinning = spinning

func _on_kart_reset() -> void:
	for voice in [impact,contact,reaction,recovery,boost]: voice.stop()
	_spinning = false
	_impact_until = 0
	_contact_until = 0
	_impact_rank = 9

func _on_recovered() -> void:
	if not _available() or race.ai_only: return
	reaction.stop()
	boost.stop()
	_play(recovery,profile.respawn,profile.respawn_gain_db)
	_note(&"respawn",profile.respawn_gain_db)

func _physics_process(delta: float) -> void:
	if not _available(): return
	clock += delta
	observe_spin()
	for record in race.competitors:
		var kart: KartController = record.kart
		if kart.contact_frame != Engine.get_physics_frames(): continue
		var strength := 0.0
		for normal in kart.environment_contacts: strength = maxf(strength,-kart.contact_velocity.dot(normal))
		if strength > 2: collision(kart,null,kart.global_position,strength,true)
	if _impact_until <= clock: impact.stop()
	if _contact_until <= clock: contact.stop()
	for index in spatial.size():
		if _slots[index].until <= clock: spatial[index].stop()
	projectiles.output_enabled = output_enabled
	projectiles.update(system.actors,local,delta)

func _exit_tree() -> void:
	unbind()
	for voice in [impact,contact,reaction,recovery,boost]+spatial: voice.stream = null
