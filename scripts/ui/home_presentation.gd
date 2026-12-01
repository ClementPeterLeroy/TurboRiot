class_name HomePresentation
extends Control
var background := MenuArtwork.new()
var buttons := VBoxContainer.new()
var showcase: MenuShowcase
var version := Label.new()
var logo := TextureRect.new()
var _margin := MarginContainer.new()
var _left := VBoxContainer.new()
var _row := HBoxContainer.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.texture = MenuArtwork.HOME
	add_child(background)
	add_child(_margin)
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin.add_child(_row)
	_row.add_theme_constant_override("separation", 24)
	_row.add_child(_left)
	_left.add_theme_constant_override("separation", 20)
	logo.texture = preload("res://assets/brand/turbo_riot_logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left.add_child(logo)
	_left.add_child(buttons)
	buttons.size_flags_vertical = Control.SIZE_EXPAND_FILL
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	showcase = preload("res://scenes/ui/menu_showcase.tscn").instantiate() as MenuShowcase
	showcase.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_row.add_child(showcase)
	version.text = ProjectVersion.display()
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	version.modulate = Color("eef4ff")
	version.add_theme_color_override("font_outline_color",Color("07142b"))
	version.add_theme_constant_override("outline_size",3)
	version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(version)
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	version.offset_top = -36
	version.offset_right = -28
	resized.connect(_layout)
	_layout()

func _layout() -> void:
	var compact := size.y < 600
	var margin := 20 if compact else 36
	for side in ["left", "right", "top", "bottom"]: _margin.add_theme_constant_override("margin_" + side, margin)
	_margin.add_theme_constant_override("margin_top",roundi(size.y*0.13))
	_margin.add_theme_constant_override("margin_bottom",maxi(48,roundi(size.y*0.13)))
	_left.custom_minimum_size.x = clampf(size.x * 0.34, 240, 470)
	logo.custom_minimum_size.y = minf(80 if compact else 150, size.y * 0.23)
	_left.add_theme_constant_override("separation", 8 if compact else 20)
	buttons.add_theme_constant_override("separation", 5 if compact else 10)
	for button in buttons.get_children():
		button.custom_minimum_size.y = 34 if compact else 48
		button.add_theme_font_size_override("font_size", 18 if compact else 23)

		for state in ["normal", "hover", "pressed", "focus"]:
			var style := button.get_theme_stylebox(state).duplicate() as StyleBoxFlat
			style.content_margin_top = 3 if compact else 9
			style.content_margin_bottom = 3 if compact else 9
			button.add_theme_stylebox_override(state, style)
