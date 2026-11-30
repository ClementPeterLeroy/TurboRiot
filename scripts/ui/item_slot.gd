class_name ItemSlot
extends PanelContainer
## Cosmetic projection of KartInventory's predetermined reward and reveal clock.
signal displayed_item_changed(item: ItemDefinition, collection: int)
signal reward_revealed(item: ItemDefinition, collection: int)
signal roulette_cancelled
var inventory: KartInventory:
	set(value):
		if inventory == value: return
		if is_instance_valid(inventory) and inventory.presentation_cancelled.is_connected(_cancel_presentation):
			inventory.presentation_cancelled.disconnect(_cancel_presentation)
		_cancel_presentation()
		inventory = value
		_seen_collection = -1
		if is_instance_valid(inventory): inventory.presentation_cancelled.connect(_cancel_presentation)
var _displayed_item: ItemDefinition
var _reveal_emitted := false
var _cancelled := false
var icon := TextureRect.new()
var empty := Label.new()
var state: KartInventory.PresentationState = KartInventory.PresentationState.EMPTY
var _seen_collection := -1
var _flash := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color("111e2ee6")
	style.border_color = Color("90b7c9")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	for side in ["left", "right", "top", "bottom"]: style.set("content_margin_" + side, 12)
	add_theme_stylebox_override("panel", style)
	icon.name = "Icon"
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(icon)
	empty.text = "-"
	empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	empty.add_theme_font_size_override("font_size", 30)
	empty.modulate = Color("7392a7")
	empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(empty)

static func cycle_index(elapsed: float) -> int:
	# Only the visual advances this sequence; sound follows the changes it actually displays.
	var turns := minf(maxf(elapsed,0),1.2)/0.09
	turns += clampf(elapsed-1.2,0,0.45)/0.15 + clampf(elapsed-1.65,0,0.25)/0.30
	return maxi(0,floori(turns)) % ItemCatalog.ITEMS.size()

func _cancel_presentation() -> void:
	_cancelled = true
	_reveal_emitted = true
	_displayed_item = null
	if is_instance_valid(inventory): _seen_collection = inventory.collected
	roulette_cancelled.emit()

func _exit_tree() -> void:
	_cancel_presentation()
	if is_instance_valid(inventory) and inventory.presentation_cancelled.is_connected(_cancel_presentation):
		inventory.presentation_cancelled.disconnect(_cancel_presentation)

func _process(delta: float) -> void:
	refresh(delta)

func refresh(delta: float = 0.0) -> void:
	var next := inventory.presentation_state() if is_instance_valid(inventory) else KartInventory.PresentationState.EMPTY
	if next == KartInventory.PresentationState.HELD and state == KartInventory.PresentationState.ROLLING:
		_flash = 0.18
	if next == KartInventory.PresentationState.EMPTY or (is_instance_valid(inventory) and inventory.collected != _seen_collection):
		_flash = 0.0
	if is_instance_valid(inventory) and inventory.collected != _seen_collection:
		_seen_collection = inventory.collected
		_displayed_item = null
		_reveal_emitted = false
		_cancelled = false
	state = next
	empty.visible = state == KartInventory.PresentationState.EMPTY
	icon.texture = null
	if empty.visible and _displayed_item != null: _cancel_presentation()
	if not empty.visible:
		var elapsed := inventory.reveal_duration - inventory.reveal_remaining
		var scrolling := state == KartInventory.PresentationState.ROLLING and elapsed < 1.9
		var displayed: ItemDefinition = ItemCatalog.ITEMS[cycle_index(elapsed)] if scrolling else inventory.held
		icon.texture = displayed.icon # Update the image before notifying audio.
		if not _cancelled:
			if scrolling and displayed != _displayed_item:
				displayed_item_changed.emit(displayed,inventory.collected)
			elif not scrolling and not _reveal_emitted:
				_reveal_emitted = true
				reward_revealed.emit(displayed,inventory.collected)
		_displayed_item = displayed
	_flash = maxf(0, _flash - delta)
	modulate = Color(1.25, 1.22, 1.05) if _flash > 0 else Color.WHITE
