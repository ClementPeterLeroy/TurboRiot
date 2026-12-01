@tool
class_name RaceIntroCamera
extends Node3D
var race: RaceManager
@export var shot: RaceIntroShot:
	set(value):
		shot=value
		if is_node_ready():_assign_paths()
@onready var camera: Camera3D=$Camera
@onready var movement: Path3D=$CameraPath
@onready var targets: Path3D=$LookAtPath
func _ready() -> void:
	name="RaceIntroductionCamera"
	physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	_assign_paths()
func _assign_paths() -> void:
	if shot:
		movement.curve=shot.camera_path;targets.curve=shot.target_path
		camera.fov=shot.field_of_view
func begin(value: RaceIntroShot) -> void:
	shot=value
	if shot and shot.valid():
		movement.curve=shot.camera_path;targets.curve=shot.target_path
		camera.fov=shot.field_of_view
	else:camera.fov=58
	update_shot(0)
	camera.make_current()
func update_shot(progress: float) -> void:
	var t:=smoothstep(0.0,1.0,clampf(progress,0,1))
	var at: Vector3
	if shot and shot.valid():
		camera.global_position=race.track.to_global(movement.curve.sample_baked(t*movement.curve.get_baked_length(),true))
		at=race.track.to_global(targets.curve.sample_baked(t*targets.curve.get_baked_length(),true))
	else:
		var grid:=race.competitors[0].grid
		camera.global_position=grid.origin+grid.basis.z*lerpf(35,22,t)+Vector3.UP*lerpf(32,22,t)
		at=grid.origin+Vector3.UP
	if camera.global_position.distance_squared_to(at)>0.01:camera.look_at(at,Vector3.UP)
func _process(_delta: float) -> void:
	if Engine.is_editor_hint() or not is_instance_valid(race) or race.phase!=RaceSession.State.INTRODUCTION:return
	var interpolated:=race.presentation_elapsed
	if not get_tree().paused:interpolated+=Engine.get_physics_interpolation_fraction()/float(Engine.physics_ticks_per_second)
	update_shot(interpolated/race.introduction_seconds())
