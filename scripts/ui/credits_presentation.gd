class_name CreditsPresentation
extends Control
## Existing source text, verbatim, in two simultaneously visible columns.
const SOURCE := "res://resources/credit.txt"
var background := MenuArtwork.new()
var title := Label.new()
var columns := HBoxContainer.new()
var creation := VBoxContainer.new()
var software := VBoxContainer.new()
var creation_heading := Label.new()
var software_heading := Label.new()
var creation_text := CreditsCopy.new()
var software_text := CreditsCopy.new()
var footer := HBoxContainer.new()
var sections: PackedStringArray

static func read_sections() -> PackedStringArray:
	var text := FileAccess.get_file_as_string(SOURCE).replace("\r\n","\n")
	var split := text.split("\nThird-Party Software\n",true,1)
	if split.size()!=2 or not split[0].begins_with("Creation\n"):
		push_error("Credits require the existing Creation and Third-Party Software sections: "+SOURCE)
		return PackedStringArray(["",""])
	return PackedStringArray([split[0].trim_prefix("Creation\n").strip_edges(),split[1].strip_edges()])

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.texture = MenuArtwork.CREDITS
	add_child(background)
	title.text = "CREDITS"
	title.modulate = Color("ffdc56")
	add_child(title)
	add_child(columns)
	columns.add_child(creation)
	columns.add_child(software)
	creation.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	software.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	creation.size_flags_stretch_ratio = 0.43
	software.size_flags_stretch_ratio = 0.57
	creation_heading.text = "Creation"
	software_heading.text = "Third-Party Software"
	creation.add_child(creation_heading)
	creation.add_child(creation_text)
	software.add_child(software_heading)
	software.add_child(software_text)
	sections = read_sections()
	creation_text.text = sections[0]
	software_text.text = sections[1]
	add_child(footer)
	resized.connect(_layout)
	_layout()

func _layout() -> void:
	var compact := size.y < 620
	var margin := clampf(size.x*0.04,24,64)
	var top := 16.0 if compact else 24.0
	var gap := 10.0 if compact else 18.0
	var title_height := 36.0 if compact else 46.0
	title.position = Vector2(margin,top)
	title.size = Vector2(size.x-2*margin,title_height)
	title.add_theme_font_size_override("font_size",30 if compact else 40)
	footer.position = Vector2(margin,size.y-(52 if compact else 60))
	footer.size = Vector2(size.x-2*margin,44)
	columns.position = Vector2(margin,top+title_height+gap)
	columns.size = Vector2(size.x-2*margin,footer.position.y-columns.position.y-gap)
	columns.add_theme_constant_override("separation",roundi(clampf(size.x*0.035,24,56)))
	for box in [creation,software]: box.add_theme_constant_override("separation",8 if compact else 12)
	for heading in [creation_heading,software_heading]:
		heading.add_theme_font_size_override("font_size",22 if compact else 28)
		heading.modulate = Color("bce9ff")
	for label in [creation_text,software_text]:
		label.typography(16 if compact else 18,6 if compact else 10)
