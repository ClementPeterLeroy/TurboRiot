class_name MenuArtwork
extends TextureRect
## Supplied artwork, aspect-preserving cover; no tint or input interception.
const HOME := preload("res://resources/px/main_UI_Background.png")
const CREDITS := preload("res://resources/px/credit_UI_background.png")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
