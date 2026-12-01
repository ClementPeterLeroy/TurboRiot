class_name RaceIntroShot
extends Resource
## Paths are in the track's local coordinates; targets can move independently.
@export var camera_path: Curve3D
@export var target_path: Curve3D
@export_range(30.0,90.0) var field_of_view := 58.0
## Zero uses the central RaceDayConfig duration.
@export_range(0.0,15.0) var duration_override := 0.0
func valid() -> bool:
	return camera_path != null and target_path != null and camera_path.point_count>=2 and target_path.point_count>=2 and camera_path.get_baked_length()>0.1 and target_path.get_baked_length()>0.1
