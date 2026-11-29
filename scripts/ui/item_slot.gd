class_name ItemSlot
extends PanelContainer
## Cosmetic projection of KartInventory's predetermined reward and reveal clock.
var inventory: KartInventory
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
	empty.text = "—"
	empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	empty.add_theme_font_size_override("font_size", 30)
	empty.modulate = Color("7392a7")
	empty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(empty)

static func cycle_index(elapsed: float) -> int:
	var slow := clampf(elapsed - 1.2, 0.0, 0.7)
	var turns := minf(elapsed, 1.2) * 14.0 + 14.0 * slow - 12.0 * slow * slow / 1.4
	return maxi(0, floori(turns)) % ItemCatalog.ITEMS.size()

func _process(delta: float) -> void:
	refresh(delta)

func refresh(delta: float = 0.0) -> void:
	var next := inventory.presentation_state() if is_instance_valid(inventory) else KartInventory.PresentationState.EMPTY
	if next == KartInventory.PresentationState.HELD and state == KartInventory.PresentationState.ROLLING:
		_flash = 0.18
	if next == KartInventory.PresentationState.EMPTY or (is_instance_valid(inventory) and inventory.collected != _seen_collection):
		_flash = 0.0
	if is_instance_valid(inventory): _seen_collection = inventory.collected
	state = next
	empty.visible = state == KartInventory.PresentationState.EMPTY
	icon.texture = null
	if not empty.visible:
		var elapsed := inventory.reveal_duration - inventory.reveal_remaining
		icon.texture = ItemCatalog.ITEMS[cycle_index(elapsed)].icon if state == KartInventory.PresentationState.ROLLING and elapsed < 1.9 else inventory.held.icon
	_flash = maxf(0, _flash - delta)
	modulate = Color(1.25, 1.22, 1.05) if _flash > 0 else Color.WHITE
