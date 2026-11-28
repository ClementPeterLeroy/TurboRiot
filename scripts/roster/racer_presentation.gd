class_name RacerPresentation
extends Node3D
## Visual-only adapter. No race, item, physics or asset-ID branches.
var profile: RacerVisualProfile
var vehicle: Node3D
var driver: Node3D
var animator: AnimationPlayer
var wheels: Array[Node3D]=[]
var spins: Array[Node3D]=[]
var steering_wheel: Node3D
var exhausts: Array[Node3D]=[]
var _clip := ''
var _steer := 0.0
var _tints: Array[Dictionary]=[]
func configure(value: RacerVisualProfile) -> bool:
 profile=value
 if profile==null or profile.character==null or profile.kart==null:
  push_error('Racer visual profile requires character and kart resources');return false
 if profile.character.kind!='character' or profile.kart.kind!='kart':
  push_error('Racer visual profile has reversed or unsupported asset kinds');return false
 for asset in [profile.character,profile.kart]:
  var errors := RosterContract.validate(asset)
  if not errors.is_empty():
   for error in errors:push_error(error)
   return false
 vehicle=profile.kart.scene.instantiate();add_child(vehicle)
 driver=profile.character.scene.instantiate();vehicle.find_child('DriverAnchor',true,false).add_child(driver)
 animator=RosterContract.find(driver,'AnimationPlayer') as AnimationPlayer
 # Cosmetic animation is evaluated once in the render update, alongside lean.
 animator.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 animator.play('Driving_Idle');animator.advance(0);_clip='Driving_Idle'
 for name in ['FrontLeft','FrontRight','RearLeft','RearRight']:
  var wheel := vehicle.find_child(name,true,false) as Node3D
  wheels.append(wheel);spins.append(wheel.find_child(name+'Spin',false,false))
 steering_wheel=vehicle.find_child('SteeringWheel',true,false)
 for name in ['ExhaustLeft','ExhaustRight']:exhausts.append(vehicle.find_child(name,true,false))
 _collect_tints(vehicle,profile.kart.tint_materials)
 _collect_tints(driver,profile.character.tint_materials)
 return true
func _collect_tints(root: Node,names: PackedStringArray) -> void:
 if root is MeshInstance3D:
  var mesh := root as MeshInstance3D
  for surface in mesh.mesh.get_surface_count():
   var material := mesh.get_active_material(surface) as StandardMaterial3D
   if material and material.resource_name in names:
    var paint := material.duplicate() as StandardMaterial3D
    mesh.set_surface_override_material(surface,paint)
    _tints.append({'paint':paint,'canonical':paint.albedo_color})
 for child in root.get_children():_collect_tints(child,names)
func set_colour(colour: Color,canonical := false) -> void:
 for entry in _tints:entry.paint.albedo_color=entry.canonical if canonical else colour
func update_visual(delta: float,speed: float,steering: float,cosmetics := true) -> void:
 if not is_instance_valid(vehicle):return
 var blend := 1.0-exp(-10.0*delta)
 _steer=lerpf(_steer,clampf(steering,-1,1),blend)
 for i in wheels.size():
  if i<2:wheels[i].rotation.y=-_steer*deg_to_rad(profile.wheel_steer_degrees)
  if cosmetics:spins[i].rotate_x(-speed*delta/maxf(.01,profile.wheel_radius))
 steering_wheel.rotation.z=_steer*deg_to_rad(profile.steering_wheel_degrees)
 var clip := 'Driving_Idle'
 if cosmetics and _steer<-.12:clip='Driving_Left'
 elif cosmetics and _steer>.12:clip='Driving_Right'
 if clip!=_clip:
  animator.play(clip,profile.animation_blend_seconds);_clip=clip
 animator.advance(maxf(0,delta))
func reset_visual() -> void:
 _steer=0
 if animator:
  animator.play('Driving_Idle');animator.advance(0);_clip='Driving_Idle'
 for pivot in wheels:pivot.rotation.y=0
 for spin in spins:spin.rotation.x=0
 if steering_wheel:steering_wheel.rotation.z=0
