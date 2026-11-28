extends SceneTree
var checks := 0
var failures := 0
func _initialize() -> void:run.call_deferred()
func check(ok: bool,message: String) -> void:
 checks+=1
 if not ok:failures+=1;push_error(message)
func run() -> void:
 var catalog := load('res://resources/roster/catalog.tres')
 check(catalog.entries.size()==2,'Only two roster entries')
 var ids := {}
 for asset: RosterAsset in catalog.entries:
  check(not ids.has(asset.id),'Unique stable asset ID');ids[asset.id]=true
  var issues := RosterContract.validate(asset)
  check(issues.is_empty(),'Valid exported asset: '+str(issues))
  var instance := asset.scene.instantiate()
  root.add_child(instance)
  check(instance.find_child('REFERENCE_*',true,false)==null,'No export of reference collision/seating guides')
  if asset.kind=='character':
   var rig := RosterContract.find(instance,'Skeleton3D') as Skeleton3D
   var player := RosterContract.find(instance,'AnimationPlayer') as AnimationPlayer
   check(rig.get_bone_count()==20,'20-bone shared skeleton')
   for animation in RosterContract.ANIMATIONS:
    var clip := player.get_animation(animation)
    check(clip.get_length()>0,'Nonempty '+animation)
    check(clip.loop_mode==Animation.LOOP_LINEAR,'Loops '+animation)
    player.play(animation);player.advance(.5)
    for i in rig.get_bone_count():check(rig.get_bone_global_pose(i).is_finite(),'Finite animated bone transform')
  else:
   for name in ['FrontLeft','FrontRight','RearLeft','RearRight']:
    var pivot := instance.find_child(name,true,false) as Node3D
    check(pivot.find_child(name+'Spin',false,false)!=null,'Independent axle spin '+name)
    check(absf(pivot.position.y+.12)<.0001,'Existing wheel centre height')
  instance.free()
 var missing := RosterAsset.new()
 check(not RosterContract.validate(missing).is_empty(),'Missing scene reports error')
 missing.id=&'bad';missing.scene=PackedScene.new();var bare := Node3D.new();missing.scene.pack(bare);bare.free()
 check(RosterContract.validate(missing).size()>=2,'Missing rig/animation reports errors')
 missing.kind='kart';check(RosterContract.validate(missing).size()==16,'Missing kart attachments reported')
 var preview = load('res://scenes/roster/asset_preview.tscn').instantiate();root.add_child(preview)
 var rig := RosterContract.find(preview.driver,'Skeleton3D') as Skeleton3D
 var player := RosterContract.find(preview.driver,'AnimationPlayer') as AnimationPlayer
 player.play('Driving_Idle');player.advance(0)
 rig.force_update_all_bone_transforms()
 var distances := {}
 for side in ['L','R']:
  var name := 'LeftHandTarget' if side=='L' else 'RightHandTarget'
  var target := preview.kart.find_child(name,true,false) as Node3D
  var hand := rig.global_transform*rig.get_bone_global_pose(rig.find_bone('Hand.'+side)).origin
  var distance := hand.distance_to(target.global_position)
  distances[name]=distance;check(distance<.04,'Driving hand matches grip: '+name+' '+str(distance))
 preview.animate_parts=true
 for i in 60:await process_frame
 for part: Node3D in preview.parts:check(part.transform.is_finite(),'Animated pivot remains finite')
 preview.queue_free()
 var report := {'checks':checks,'failures':failures,'hand_distances':distances,'passed':failures==0}
 FileAccess.open('res://artifacts/roster_validation.json',FileAccess.WRITE).store_string(JSON.stringify(report,'\t'))
 print('ROSTER_VALIDATION ',JSON.stringify(report))
 await root.get_node('MusicManager').shutdown()
 quit(1 if failures else 0)
