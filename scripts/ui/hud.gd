class_name RaceHUD
extends CanvasLayer
signal restart_requested
signal menu_requested
var managed := false
var time_trial := false
var _card_was_visible := false

@export var kart: KartController
@export var race: RaceManager
@onready var speed_label: Label = $Margin/Stack/Speed
@onready var direction_label: Label = $Margin/Stack/Direction
@onready var debug_label: Label = $DebugPanel/Scroll/Debug
@onready var race_label: Label = $Margin/Stack/RaceTimes
@onready var indicator: Label = $Overlay/Countdown
@onready var card: PanelContainer = $Overlay/Center/Card
@onready var card_title: Label = $Overlay/Center/Card/Stack/Title
@onready var card_text: Label = $Overlay/Center/Card/Stack/Scroll/Text
@onready var primary: Button = $Overlay/Center/Card/Stack/Primary
@onready var ready_button: Button = $Overlay/Center/Card/Stack/Ready
var debug_visible := false
var testing_visible := false
var player_layer := Control.new()
var item_slot: ItemSlot
var item_icon: TextureRect
var timer_label := Label.new()
var lap_label := Label.new()
var position_number := Label.new()
var position_suffix := Label.new()
var position_box := HBoxContainer.new()
var timer_box := VBoxContainer.new()
var minimap: CircuitMap
var _inventory: KartInventory
var _presentation_debug: Node
var _last_velocity := Vector3.ZERO
const POSITION_COLOURS := ["52F536", "9BEB35", "D2E63B", "F4DD38", "F4AD36", "F0792C", "DF392B", "A81828"]

func _ready() -> void:
	var speed_lines := preload("res://scenes/ui/boost_speed_lines.tscn").instantiate() as BoostSpeedLines
	speed_lines.kart = kart
	add_child(speed_lines)
	move_child(speed_lines, 0) # Streaks remain behind the HUD and result panels.
	_build_player_hud()
	if not race: return
	_inventory = kart.get_node("Inventory") as KartInventory
	_inventory.reveal_duration = 2.0 if not time_trial and not race.ai_only else 0.0
	item_slot.inventory = _inventory
	_presentation_debug = get_parent().get_node_or_null("PresentationDebug")
	minimap = CircuitMap.new()
	minimap.name = "CircuitMap"
	minimap.track = race.track
	minimap.race = race
	var branches: Array[Curve3D] = []
	for branch in race.track.route_branches: branches.append(branch.curve)
	minimap.configure(race.track.curve, branches)
	add_child(minimap) # Preserve HUD/CircuitMap for existing authoring/validation tools.
	move_child(minimap, 2)
	_layout_player_hud()
	get_viewport().size_changed.connect(_layout_player_hud)
	primary.pressed.connect(_on_primary)
	ready_button.pressed.connect(func() -> void:
		if managed: menu_requested.emit()
		else: race.return_to_ready())
	if managed:
		ready_button.text = "Main Menu"
		$Overlay/Center/Card/Stack/Exit.visible = false
		$Margin/Stack/Controls.text = "WASD / arrows / Pad stick + triggers: drive\nShift / LB: drift   Space / B: item   R / Y: recover\nF5 / X: restart   Esc / Start: pause   F2: testing   F3: debug"
		var scroll := $Overlay/Center/Card/Stack/Scroll as ScrollContainer
		scroll.gui_input.connect(_scroll_results)
		scroll.focus_neighbor_bottom = primary.get_path()
		scroll.focus_neighbor_right = primary.get_path()
	$Overlay/Center/Card/Stack/Exit.pressed.connect(func() -> void: get_tree().quit())
	_refresh()

func _process(_delta: float) -> void:
	if not kart or not race:
		return
	if race.session.state == RaceSession.State.FINISHED: _inventory.cancel_reveal()
	if Input.is_action_just_pressed("testing_hud"): testing_visible = not testing_visible
	speed_label.text = "%03d  km/h" % roundi(Vector2(kart.velocity.x, kart.velocity.z).length() * 3.6)
	direction_label.text = "REVERSE" if kart.signed_speed < -0.1 else ("FORWARD" if kart.signed_speed > 0.1 else "STOPPED")
	if Input.is_action_just_pressed("debug_hud"):
		debug_visible = not debug_visible
		race.set_debug_visible(debug_visible)
	if InputMap.has_action("debug_ai") and Input.is_action_just_pressed("debug_ai"):
		race.debug_ai_index += 1
	$DebugPanel.visible = debug_visible
	if debug_visible:
		debug_label.text = "FPS %d | Ground %s\nPosition %.1f, %.1f, %.1f\nThrottle %.2f  Brake %.2f  Steering %.2f\nValidated gate %d | Next %d" % [
			Engine.get_frames_per_second(), kart.is_on_floor(), kart.position.x, kart.position.y,
			kart.position.z, kart.current_command.throttle, kart.current_command.brake, kart.current_command.steering,
			race.session.latest_checkpoint, race.session.next_checkpoint % race.session.checkpoint_count]
		debug_label.text += "\nSurface %s | %s | %.1f km/h\nDrift %s | Level %d | Charge %.2fs\nBoost %s | %.2fs" % [
			kart.surface_detector.current.identifier, "GROUNDED" if kart.is_on_floor() else "AIRBORNE",
			Vector2(kart.velocity.x, kart.velocity.z).length() * 3.6, kart.drift.active,
			kart.drift.level(kart.config), kart.drift.charge, kart.boost.source if kart.boost.active() else &"none", kart.boost.remaining]
		debug_label.text += "\nMushroom terrain %.2fs\nSpin %.0f/%.0f deg | Control %.0f%%" % [kart.boost.mushroom_remaining,
			rad_to_deg(kart.effects.spin_angle), rad_to_deg(kart.effects.total_rotation), kart.effects.control_authority() * 100]
		var presentation := _presentation_debug
		if presentation:
			debug_label.text += "\n%s\nF4 mode | F6 CSV | F7 FPS cap\nRender %.0f / Physics %.0f Hz | Cap %s" % [
				presentation.LABELS[presentation.mode], presentation.rendered_fps, presentation.physics_fps,
				str(Engine.max_fps) if Engine.max_fps > 0 else "uncapped"]
			if not presentation.latest.is_empty():
				debug_label.text += "\nCamera pitch %.3f | Screen Y %.2f\nCSV %s" % [presentation.latest.relative_pitch,
					presentation.latest.helmet_y, "ON" if presentation.capture_path != "" and presentation._file else "off"]
		debug_label.text += race.ai_debug_summary()
	$Margin/Stack/Charge.value = kart.drift.charge / maxf(0.01, kart.config.drift_charge_thresholds.z)
	$Margin/Stack/Charge.visible = kart.drift.active
	$Margin/Stack/Handling.text = "BOOST  %.1fs" % kart.boost.remaining if kart.boost.active() else \
		("DRIFT  Level %d" % kart.drift.level(kart.config) if kart.drift.active else "Shift / LB: drift + steer to charge")
	$Margin/Stack/Handling.modulate = Color(1, 0.85, 0.25) if kart.boost.active() else Color(0.6, 0.85, 1)
	if kart.effects.active() and kart.effects.total_rotation != 0:
		$Margin/Stack/Handling.text = "SPIN-OUT" if kart.effects.spinning() else "RECOVERING CONTROL"
		$Margin/Stack/Handling.modulate = Color(1, 0.65, 0.4)
	if testing_visible:
		var acceleration := (kart.velocity - _last_velocity).length() / maxf(_delta, 0.001)
		direction_label.text += "  |  Accel %.1f m/s?  |  Steer %.2f" % [acceleration, kart.current_command.steering]
	_last_velocity = kart.velocity
	_refresh()

func _refresh() -> void:
	if not race:
		return
	var session := race.session
	# Fit the default seven-name table at 720p; longer fields/lap details still scroll.
	$Overlay/Center/Card/Stack/Scroll.custom_minimum_size.y = 330 if session.state == RaceSession.State.FINISHED and race.competitors.size() > 1 else 200
	$Margin.visible = testing_visible
	$Footer.visible = testing_visible or debug_visible
	$Footer.text = ProjectVersion.display() + " / Development build"
	race_label.text = "POSITION %d / %d    LAP %d / %d\nTOTAL %s     LAP %s\nLAST %s     BEST %s" % [
		race.player_position(), race.competitors.size(), session.current_lap(), session.lap_count, format_time(session.race_time),
		format_time(session.current_lap_time()), optional_time(session.last_lap_time()), optional_time(session.best_lap_time())]
	timer_label.text = format_time(session.final_time if session.state == RaceSession.State.FINISHED else session.race_time)
	lap_label.text = "LAP %d / %d" % [session.current_lap(), session.lap_count]
	lap_label.modulate = Color("ffdc56") if session.current_lap() == session.lap_count else Color.WHITE
	var place := clampi(race.player_position(), 1, 8)
	position_number.text = str(place)
	position_suffix.text = ordinal_suffix(place)
	position_box.modulate = Color(POSITION_COLOURS[place - 1])
	race_label.text=_identity_label() + "\n" + race_label.text
	race_label.text += "\nGATE %d / %d  |  %s" % [session.latest_checkpoint, session.checkpoint_count, kart.surface_detector.current.identifier]
	indicator.text = session.indicator()
	indicator.visible = not indicator.text.is_empty()
	card.visible = session.state == RaceSession.State.READY or session.state == RaceSession.State.FINISHED
	if managed and card.visible and not _card_was_visible: focus_primary.call_deferred()
	_card_was_visible = card.visible
	ready_button.visible = session.state == RaceSession.State.FINISHED
	if managed:
		$Overlay/Center/Card/Stack/Scroll.focus_mode = Control.FOCUS_ALL if ready_button.visible else Control.FOCUS_NONE
		primary.focus_neighbor_top = $Overlay/Center/Card/Stack/Scroll.get_path() if ready_button.visible else primary.get_path()
	if session.state == RaceSession.State.READY:
		card_title.text = "READY TO RACE"
		card_text.text = "%d racers, %d laps. Follow the circuit in order.\n\nEnter / Space / Pad A starts the countdown.\nR recovers your kart; the clock keeps running.\nF5 / Pad X restarts every racer." % [race.competitors.size(), session.lap_count]
		primary.text = "Start Race"
	elif session.state == RaceSession.State.FINISHED:
		card_title.text = "TIME TRIAL RESULTS" if time_trial else "RACE RESULTS"
		var player := race.competitors[0]
		card_text.text = "POSITION %s / %d\nFINAL TIME   %s\nBEST LAP      %s\n\n" % [
			"DNF" if player.dnf else str(player.finish_order), race.competitors.size(),
			"DNF" if player.dnf else format_time(session.final_time), format_time(session.best_lap_time())]
		for record in race.standings():
			var status := format_time(record.session.final_time) if record.finish_order > 0 else ("DNF" if record.dnf else "RACING")
			card_text.text += "%s  %s   %s\n" % [str(record.finish_order) if record.finish_order > 0 else "—", record.display_name + (" (Player)" if record.is_player else " (AI)"), status]
		if not race.race_complete:
			card_text.text += "\nOther racers are still finishing.\n"
		card_text.text += "\nYOUR LAPS\n"
		for i in session.lap_times.size():
			card_text.text += "Lap %d     %s\n" % [i + 1, format_time(session.lap_times[i])]
		primary.text = "Restart Race"

func _on_primary() -> void:
	if race.session.state == RaceSession.State.READY:
		race.start_race()
	else:
		if managed: restart_requested.emit()
		else: race.restart_race()

func focus_primary() -> void:
	if is_inside_tree() and is_instance_valid(primary) and card.is_visible_in_tree() and not get_tree().paused:
		primary.grab_focus()

func _scroll_results(event: InputEvent) -> void:
	var scroll := $Overlay/Center/Card/Stack/Scroll as ScrollContainer
	var bar := scroll.get_v_scroll_bar()
	if event.is_action_pressed("ui_down"):
		if bar.value < bar.max_value - bar.page: scroll.scroll_vertical += 40
		else: primary.grab_focus()
	elif event.is_action_pressed("ui_up"):
		if scroll.scroll_vertical > 0: scroll.scroll_vertical -= 40
		else: ready_button.grab_focus()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_right") or event.is_action_pressed("ui_left"): primary.grab_focus()
	else: return
	scroll.accept_event()

static func format_time(seconds: float) -> String:
	var milliseconds := maxi(0, floori(seconds * 1000.0 + 0.000001))
	return "%02d:%02d.%03d" % [milliseconds / 60000, (milliseconds / 1000) % 60, milliseconds % 1000]

static func optional_time(seconds: float) -> String:
	return format_time(seconds) if seconds > 0.0 else "--:--.---"

func _identity_label() -> String:
	if race.competitors.is_empty():return ""
	var player: CompetitorState=race.competitors[0]
	return "%s / %s (Player)" % [player.display_name,player.identity.kart_name]

static func ordinal_suffix(place: int) -> String:
	if place % 100 in [11, 12, 13]: return "th"
	return {1: "st", 2: "nd", 3: "rd"}.get(place % 10, "th")

func _label_style(label: Label, font_size: int) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", Color("081320"))
	label.add_theme_constant_override("outline_size", 6)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _build_player_hud() -> void:
	player_layer.name = "PlayerHUD"
	player_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(player_layer)
	player_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_child(player_layer, 1)
	item_slot = preload("res://scenes/ui/item_slot.tscn").instantiate() as ItemSlot
	player_layer.add_child(item_slot)
	item_icon = item_slot.icon
	player_layer.add_child(timer_box)
	timer_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var mono := SystemFont.new()
	mono.font_names = PackedStringArray(["Consolas", "DejaVu Sans Mono", "monospace"])
	timer_label.add_theme_font_override("font", mono)
	timer_box.add_child(timer_label)
	lap_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	timer_box.add_child(lap_label)
	player_layer.add_child(position_box)
	position_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	position_box.add_theme_constant_override("separation", 0)
	position_box.add_child(position_number)
	position_box.add_child(position_suffix)
	position_suffix.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _layout_player_hud() -> void:
	if not is_instance_valid(player_layer): return
	var area := get_viewport().get_visible_rect().size
	var factor := clampf(minf(area.x / 1280.0, area.y / 720.0), 0.62, 1.2)
	var margin := 24.0 * factor
	item_slot.position = Vector2(margin, margin)
	item_slot.size = Vector2.ONE * 96 * factor
	timer_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	timer_box.offset_left = -330 * factor - margin
	timer_box.offset_right = -margin
	timer_box.offset_top = margin
	timer_box.offset_bottom = 116 * factor
	_label_style(timer_label, roundi(38 * factor))
	_label_style(lap_label, roundi(24 * factor))
	position_box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	position_box.offset_left = margin
	position_box.offset_top = -132 * factor - margin
	position_box.offset_right = 240 * factor
	position_box.offset_bottom = -margin
	_label_style(position_number, roundi(104 * factor))
	_label_style(position_suffix, roundi(35 * factor))
	if is_instance_valid(minimap):
		minimap.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		minimap.offset_left = -248 * factor - margin
		minimap.offset_top = -176 * factor - margin
		minimap.offset_right = -margin
		minimap.offset_bottom = -margin
	$Margin.offset_left = margin
	$Margin.offset_top = 134 * factor
	$Margin.offset_right = 430 * factor
	$Margin.offset_bottom = 134 * factor
	# Development telemetry is compact at the minimum logical viewport size.
	speed_label.add_theme_font_size_override("font_size", roundi(26 * factor))
	for label in [direction_label, race_label, $Margin/Stack/Controls, $Margin/Stack/Handling]:
		label.add_theme_font_size_override("font_size", roundi(13 * factor))
	$DebugPanel.offset_left = -minf(area.x * 0.43, 520 * factor)
	$DebugPanel.offset_right = -margin
	$DebugPanel.offset_top = 134 * factor
	$DebugPanel.offset_bottom = -204 * factor
	debug_label.add_theme_font_size_override("font_size", roundi(13 * factor))
