class_name CreditsCopy
extends Control
## Preserve source wording; render blank-line paragraphs with deliberate spacing.
var paragraphs: Array[RichTextLabel] = []
var _font_size := 18
var _layout_frames := 0
var text := "":
	set(value):
		text = value
		if is_node_ready(): _rebuild()

func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	resized.connect(_request_layout)
	_rebuild()

func _rebuild() -> void:
	for child in get_children(): remove_child(child);child.queue_free()
	paragraphs.clear()
	for paragraph in text.split("\n\n",false):
		if paragraph.strip_edges().is_empty(): continue
		var label := RichTextLabel.new()
		label.text = paragraph
		label.bbcode_enabled = false
		label.fit_content = false
		label.scroll_active = false
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_color_override("default_color",Color("f1f5ff"))
		label.add_theme_font_size_override("normal_font_size",_font_size)
		label.add_theme_constant_override("line_separation",0)
		add_child(label)
		paragraphs.append(label)
	_request_layout()

func typography(font_size: int, paragraph_gap: int) -> void:
	_font_size = font_size
	add_theme_font_size_override("normal_font_size",font_size)
	add_theme_constant_override("separation",paragraph_gap)
	for label in paragraphs: label.add_theme_font_size_override("normal_font_size",font_size)
	_request_layout()

func get_content_height() -> float:
	var height := 0.0
	for label in paragraphs: height += label.get_content_height()
	return height+maxi(0,paragraphs.size()-1)*get_theme_constant("separation")

func _request_layout() -> void:
	_layout_frames = 3
	set_process(true)

func _process(_delta: float) -> void:
	var y := 0.0
	for label in paragraphs:
		label.position = Vector2(0,y)
		label.size = Vector2(size.x,maxf(1,label.get_content_height()))
		y += label.get_content_height()+get_theme_constant("separation")
	_layout_frames -= 1
	if _layout_frames <= 0: set_process(false)
