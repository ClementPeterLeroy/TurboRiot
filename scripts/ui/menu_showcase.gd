class_name MenuShowcase
extends Control
## One world, one camera, one rendered vehicle. PackedScene resources stay cached.
const CATALOG = preload("res://resources/menu_showcase.tres")
var viewport := SubViewport.new()
var image := TextureRect.new()
var pivot := Node3D.new()
var vehicle: Node3D
var selected := -1
var requested := -1
var caption := Label.new()
var _transition := 0.28 # Initial vehicle appears fully lit; fades begin only on a change.
var replacements := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.size = Vector2i(960, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(viewport)
	image.texture = viewport.get_texture()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(image)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.offset_bottom = -44
	viewport.add_child(pivot)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(0.025, 0.055, 0.09, 0)
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color("dce9f2")
	environment.environment.ambient_light_energy = 0.65
	viewport.add_child(environment)
	for index in 2:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-45, -35 if index == 0 else 130, 0)
		light.light_energy = 1.4 if index == 0 else 0.65
		viewport.add_child(light)
	var camera := Camera3D.new()
	camera.position = Vector3(3.1, 2.1, -3.7)
	camera.fov = 39
	viewport.add_child(camera)
	camera.look_at(Vector3(0, 0.35, 0))
	camera.current = true
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.modulate = Color("9fb9c8")
	caption.add_theme_font_size_override("font_size", 21)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	caption.offset_top = -36
	show_kart(0, true)

func show_kart(index: int, immediate := false) -> void:
	requested = clampi(index, 0, CATALOG.entries.size() - 1)
	if requested == selected: return
	if immediate or DisplayServer.get_name() == "headless":
		_replace()
	else:
		_transition = 0.0

func _replace() -> void:
	if requested == selected: return
	if is_instance_valid(vehicle):
		pivot.remove_child(vehicle)
		vehicle.queue_free()
	var asset: RosterAsset = CATALOG.entries[requested]
	vehicle = asset.scene.instantiate()
	pivot.add_child(vehicle)
	caption.text = asset.display_name.to_upper()
	selected = requested
	replacements += 1

func _process(delta: float) -> void:
	# Hide drawing in headless simulations and when menus are absent.
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if is_visible_in_tree() and DisplayServer.get_name() != "headless" else SubViewport.UPDATE_DISABLED
	if not is_visible_in_tree(): return
	_transition = minf(0.28, _transition + delta)
	if requested != selected and _transition >= 0.12: _replace()
	image.modulate.a = absf(_transition - 0.12) / 0.12 if _transition < 0.24 else 1.0
	pivot.rotation.y = sin(Time.get_ticks_msec() * 0.00015) * 0.12
