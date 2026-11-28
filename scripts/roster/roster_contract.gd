class_name RosterContract
extends RefCounted
const ANIMATIONS := ['Standing_Idle','Driving_Idle','Driving_Left','Driving_Right']
static func find(root: Node, type: String) -> Node:
 if root.is_class(type):return root
 for child in root.get_children():
  var found := find(child,type)
  if found:return found
 return null
static func validate(asset: RosterAsset) -> PackedStringArray:
 var errors := PackedStringArray()
 if asset.id.is_empty():errors.append('Asset ID is empty')
 if asset.contract_version!=1:errors.append('Unsupported asset contract version')
 if asset.scene==null:
  errors.append('%s: missing wrapper scene'%asset.id)
  return errors
 var root := asset.scene.instantiate()
 if asset.kind=='character':
  var rig := find(root,'Skeleton3D') as Skeleton3D
  var player := find(root,'AnimationPlayer') as AnimationPlayer
  if not rig:errors.append('%s: missing Skeleton3D'%asset.id)
  else:
   var hierarchy := {'Root':'','Pelvis':'Root','Spine':'Pelvis','Chest':'Spine','Neck':'Chest','Head':'Neck'}
   for side in ['L','R']:
    for chain in [['Shoulder','Chest'],['UpperArm','Shoulder'],['Forearm','UpperArm'],['Hand','Forearm'],['Thigh','Pelvis'],['Shin','Thigh'],['Foot','Shin']]:
     hierarchy[chain[0]+'.'+side]=chain[1] if chain[1] in ['Chest','Pelvis'] else chain[1]+'.'+side
   for bone in hierarchy:
    var index := rig.find_bone(bone)
    if index<0:errors.append('%s: missing bone %s'%[asset.id,bone]);continue
    var parent := rig.get_bone_parent(index)
    var actual := '' if parent<0 else rig.get_bone_name(parent)
    if actual!=hierarchy[bone]:errors.append('%s: wrong parent for %s, expected %s'%[asset.id,bone,hierarchy[bone]])
  if not player:errors.append('%s: missing AnimationPlayer'%asset.id)
  else:
   for animation in ANIMATIONS:
    if not player.has_animation(animation):errors.append('%s: missing animation %s'%[asset.id,animation])
 elif asset.kind=='kart':
  for name in ['DriverAnchor','LeftHandTarget','RightHandTarget','LeftFootTarget','RightFootTarget','ExhaustLeft','ExhaustRight','FrontLeft','FrontRight','RearLeft','RearRight','SteeringWheel','FrontLeftSpin','FrontRightSpin','RearLeftSpin','RearRightSpin']:
   if not root.find_child(name,true,false):errors.append('%s: missing attachment/pivot %s'%[asset.id,name])
  for wheel_name in ['FrontLeft','FrontRight','RearLeft','RearRight']:
   var wheel := root.find_child(wheel_name,true,false)
   var spin := root.find_child(wheel_name+'Spin',true,false)
   if wheel and spin and spin.get_parent()!=wheel:errors.append('%s: %sSpin must be a direct child of %s'%[asset.id,wheel_name,wheel_name])
 else:errors.append('%s: unsupported asset kind %s'%[asset.id,asset.kind])
 root.free()
 return errors
