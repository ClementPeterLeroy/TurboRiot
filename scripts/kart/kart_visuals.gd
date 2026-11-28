extends Node3D
## Cosmetic only: wheel pivots, body lean, procedural dust and boost exhaust.
@onready var kart: KartController = get_parent() as KartController
var _dust: CPUParticles3D
var _flames: Array[MeshInstance3D]=[]
var _flame: MeshInstance3D
var cosmetics_enabled := true
@export var visual_profile: RacerVisualProfile
var presentation: RacerPresentation

func _ready() -> void:
	# The parent body is physics-interpolated. Cosmetics are already evaluated
	# per render frame: do not interpolate their local transforms a second time.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	presentation=RacerPresentation.new()
	presentation.name="Presentation"
	add_child(presentation)
	presentation.configure(visual_profile)
	kart.reset_performed.connect(_reset_visual)
	_dust = CPUParticles3D.new()
	_dust.name = "TyreDust"
	_dust.amount = 32
	_dust.lifetime = 0.45
	_dust.emitting = false
	_dust.local_coords = false
	_dust.position = Vector3(0, -0.2, 0.7)
	_dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_dust.emission_box_extents = Vector3(0.65, 0.03, 0.08)
	_dust.direction = Vector3.UP
	_dust.spread = 35
	_dust.initial_velocity_min = 0.3
	_dust.initial_velocity_max = 0.7
	_dust.gravity = Vector3(0, 0.4, 0)
	_dust.scale_amount_min = 0.4
	_dust.scale_amount_max = 1.2
	var puff := SphereMesh.new()
	puff.radius = 0.09
	puff.height = 0.18
	puff.radial_segments = 6
	puff.rings = 3
	var paint := RiotGeometry.material(Color.WHITE)
	paint.vertex_color_use_as_albedo = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material = paint
	_dust.mesh = puff
	add_child(_dust)
	var flame := CylinderMesh.new()
	flame.top_radius = 0
	flame.bottom_radius = 0.18
	flame.height = 0.8
	flame.radial_segments = 7
	_flame = MeshInstance3D.new()
	_flame.name = "BoostExhaust"
	_flame.mesh = flame
	_flame.position = Vector3(0, 0.05, 1.25)
	_flame.rotation.x = PI * 0.5
	var fire := RiotGeometry.material(Color("68e9ff"))
	fire.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flame.material_override = fire
	add_child(_flame)
	_flames.append(_flame)
	if presentation.exhausts.size()==2:
		_flame.position=to_local(presentation.exhausts[0].global_position)+Vector3(0,0,.4)
		var second := _flame.duplicate() as MeshInstance3D
		second.name="BoostExhaustRight"
		add_child(second)
		second.position=to_local(presentation.exhausts[1].global_position)+Vector3(0,0,.4)
		_flames.append(second)

func _process(delta: float) -> void:
	var blend := 1.0 - exp(-10.0 * delta)
	var level := kart.drift.level(kart.config)
	var steering := kart.current_command.steering
	if not cosmetics_enabled:
		rotation = Vector3.ZERO
		presentation.update_visual(delta,kart.signed_speed,steering,false)
		_dust.emitting = false
		for flame in _flames:flame.visible=false
		return
	rotation.z = lerpf(rotation.z, -steering * (0.14 if kart.drift.active else 0.045), blend)
	var normal := kart.surface_detector.normal
	var pitch := -atan2(normal.dot(-kart.global_basis.z), maxf(0.1, normal.y)) if kart.is_on_floor() \
		else atan2(kart.velocity.y, maxf(1.0, Vector2(kart.velocity.x, kart.velocity.z).length())) * 0.45
	rotation.x = lerpf(rotation.x, pitch, blend)
	presentation.update_visual(delta,kart.signed_speed,steering)
	var dusty := kart.surface_detector.current.particle_identifier == &"dust"
	_dust.emitting = kart.is_on_floor() and absf(kart.signed_speed) > 3 and (kart.drift.active or dusty)
	var colors := [Color(0.8, 0.8, 0.8, 0.45), Color(0.25, 0.7, 1, 0.65), Color(1, 0.75, 0.2, 0.65), Color(0.95, 0.35, 1, 0.7)]
	_dust.color = colors[level] if kart.drift.active else Color(0.85, 0.7, 0.45, 0.45)
	for flame in _flames:
		flame.visible=kart.boost.active()
		flame.scale.y=0.8+0.15*sin(Time.get_ticks_msec()*0.05)

func set_racer_colour(colour: Color) -> void:
	if presentation:presentation.set_colour(colour)

func _reset_visual() -> void:
	rotation=Vector3.ZERO
	if presentation:presentation.reset_visual()

func assign_profile(profile: RacerVisualProfile,colour: Color) -> void:
	visual_profile=profile
	if not is_node_ready():
		ready.connect(func() -> void: set_racer_colour(colour),CONNECT_ONE_SHOT)
		return
	if presentation:
		remove_child(presentation);presentation.free()
	presentation=RacerPresentation.new();presentation.name="Presentation";add_child(presentation)
	if presentation.configure(profile):presentation.set_colour(colour)
	for i in mini(_flames.size(),presentation.exhausts.size()):
		_flames[i].position=to_local(presentation.exhausts[i].global_position)+Vector3(0,0,.4)
