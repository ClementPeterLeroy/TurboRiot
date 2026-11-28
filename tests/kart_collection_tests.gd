extends RefCounted
var measurements: Dictionary={}
func collect_meshes(root: Node,result: Array[MeshInstance3D]) -> void:
 if root.get_parent()!=null and root.get_parent().name==&'DriverAnchor':return # Exclude the separately skinned preview driver.
 if root is MeshInstance3D:result.append(root)
 for child in root.get_children():collect_meshes(child,result)
func hit_above_seat(vehicle: Node3D) -> bool:
 var meshes: Array[MeshInstance3D]=[];collect_meshes(vehicle,meshes)
 var start := Vector3(0,1.2,.14);var finish := Vector3(0,.24,.14)
 for instance in meshes:
  var transform := vehicle.global_transform.affine_inverse()*instance.global_transform
  var faces := instance.mesh.get_faces()
  for i in range(0,faces.size(),3):
   if Geometry3D.segment_intersects_triangle(start,finish,transform*faces[i],transform*faces[i+1],transform*faces[i+2])!=null:return true
 return false
func run(s: SceneTree) -> void:
 var initial_checks: int=s.checks;var initial_failures: int=s.failures
 var frozen: Dictionary=JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/kart_collection_frozen.json'))
 for path in frozen:s.check(FileAccess.get_sha256('res://'+path)==preload("res://tests/selection_scope.gd").expected_hash(path,frozen[path]),'Collection leaves existing runtime/lineup/model unchanged: '+path)
 var catalog := load('res://resources/roster/kart_collection.tres')
 var karts: Array[RosterAsset]=[];var ids := {}
 for asset: RosterAsset in catalog.entries:
  if asset.kind=='kart':karts.append(asset);s.check(not ids.has(asset.id),'Unique kart registration');ids[asset.id]=true
 s.check(karts.size()==8,'All eight karts registered in independent development catalog')
 var reference_profile := load('res://resources/roster/default_racer.tres') as RacerVisualProfile
 s.check(reference_profile.kart.id==&'vandal','Production pairing remains unchanged')
 var metadata: Dictionary=JSON.parse_string(FileAccess.get_file_as_string('res://artifacts/kart_collection_metrics.json'))
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://artifacts/additional_karts_metrics.json')))
 for asset in karts:
  var issues := RosterContract.validate(asset);s.check(issues.is_empty(),'Contract '+str(asset.id)+str(issues))
  var profile := RacerVisualProfile.new();profile.character=reference_profile.character;profile.kart=asset
  var visual := RacerPresentation.new();s.root.add_child(visual);s.check(visual.configure(profile),'Common visual adapter configures '+str(asset.id))
  var driver_rig := RosterContract.find(visual.driver,'Skeleton3D') as Skeleton3D
  visual.animator.play('Driving_Idle');visual.animator.advance(0);driver_rig.force_update_all_bone_transforms()
  s.check(visual.driver.transform==Transform3D.IDENTITY,'Pelvis root convention '+str(asset.id))
  s.check(RosterContract.find(visual.vehicle,'CollisionObject3D')==null,'No decorative physics '+str(asset.id))
  s.check(visual.vehicle.find_child('REFERENCE_*',true,false)==null,'No source guides exported '+str(asset.id))
  var targets := {'Hand.L':'LeftHandTarget','Hand.R':'RightHandTarget','Foot.L':'LeftFootTarget','Foot.R':'RightFootTarget'}
  var distances := {}
  for bone in targets:
   var point := driver_rig.global_transform*driver_rig.get_bone_global_pose(driver_rig.find_bone(bone)).origin
   var target := visual.vehicle.find_child(targets[bone],true,false) as Node3D
   var distance := target.global_position.distance_to(point);distances[bone]=distance
   s.check(distance<.035,'Driver joint reaches attachment '+str(asset.id)+' '+bone+' '+str(distance))
  for i in visual.wheels.size():
   var position := visual.vehicle.to_local(visual.wheels[i].global_position)
   var expected := Vector3(-.76 if i%2==0 else .76,-.12,-.65 if i<2 else .65)
   s.check(position.distance_to(expected)<.0001,'Standard wheel centres '+str(asset.id))
   s.check(visual.spins[i].position.length()<.0001,'Axle spin stays centred '+str(asset.id))
  var seat_clear := not hit_above_seat(visual.vehicle)
  # Legacy Vandal is preserved, and has no enclosed hull to cut.
  s.check(seat_clear,'Actual exported geometry has open seated torso volume '+str(asset.id))
  var meshes: Array[MeshInstance3D]=[];collect_meshes(visual.vehicle,meshes)
  var triangles := 0;var degenerate := 0;var finite := true;var materials := {};var low := INF;var high := -INF
  for instance in meshes:
   s.check(instance.scale.distance_to(Vector3.ONE)<.0001,'Applied mesh scale '+str(asset.id))
   var faces := instance.mesh.get_faces();triangles+=faces.size()/3
   for i in range(0,faces.size(),3):
    finite=finite and faces[i].is_finite() and faces[i+1].is_finite() and faces[i+2].is_finite()
    if (faces[i+1]-faces[i]).cross(faces[i+2]-faces[i]).length_squared()<1e-16:degenerate+=1
   for surface in instance.mesh.get_surface_count():
    var mat := instance.get_active_material(surface)
    if mat:materials[mat.resource_name]=true
   for point in faces:
    var local := visual.vehicle.to_local(instance.to_global(point));low=minf(low,local.y);high=maxf(high,local.y)
  s.check(finite,'Finite geometry '+str(asset.id));s.check(degenerate==0,'No degenerate exported triangles '+str(asset.id)+' '+str(degenerate))
  s.check(triangles>1500 and triangles<8500,'Efficient geometry '+str(asset.id))
  s.check(materials.size()<=4,'Bounded material palette '+str(asset.id))
  s.check(low>=-.43,'Preserved ground clearance '+str(asset.id))
  if metadata.has(asset.id):s.check(triangles==int(metadata[asset.id].triangles),'Measured imported/source triangle count '+str(asset.id))
  for amount in [-1.,0.,1.]:visual.update_visual(.2,0,amount)
  for i in 40:visual.update_visual(1./60,8,1)
  s.check(visual.wheels[0].rotation.y<0 and visual.steering_wheel.rotation.z>0,'Front and steering wheel pivots respond '+str(asset.id))
  s.check(visual.spins[0].rotation!=Vector3.ZERO,'Independent tyre spin '+str(asset.id))
  visual.reset_visual();s.check(visual.wheels[0].rotation.y==0,'Common reset clears steering '+str(asset.id))
  if asset.id==&'deep_sea':
   var prop := visual.vehicle.find_child('PropellerPivot',true,false) as Node3D
   s.check(prop!=null and prop.get_child_count()>0,'Propeller has an independent populated pivot')
   s.check(high<1.15,'Controlled overhead lamp height')
  measurements[asset.id]={'triangles':triangles,'materials':materials.size(),'render_objects':meshes.size(),'hand_foot_joint_distances':distances,'open_torso_volume':seat_clear,'minimum_y':low,'maximum_y':high,'degenerate_triangles':degenerate}
  visual.free()
 var workshop = load('res://scenes/roster/kart_collection.tscn').instantiate();s.root.add_child(workshop)
 s.check(workshop.presentations.size()==8,'Preview creates all eight compatible seated pairings')
 workshop.select(3);s.check(workshop.presentations[3].visible and not workshop.presentations[0].visible,'Individual selection')
 var propeller := workshop.presentations[3].vehicle.find_child('PropellerPivot',true,false) as Node3D
 var prior := propeller.transform
 workshop.motion=true;workshop._process(.1)
 s.check(propeller.transform!=prior,'Optional propeller moves in development preview')
 workshop.select(-1)
 for item in workshop.presentations:s.check(item.visible,'All-six comparison visibility')
 var key := InputEventKey.new();key.pressed=true
 key.keycode=KEY_SPACE;workshop._unhandled_input(key);s.check(workshop.steering==-1,'Preview left pose')
 workshop._unhandled_input(key);s.check(workshop.steering==1,'Preview right pose')
 workshop._unhandled_input(key);s.check(workshop.steering==0,'Preview neutral pose')
 key.keycode=KEY_M;workshop._unhandled_input(key)
 for marker in workshop.marker_gizmos:s.check(marker.visible,'Attachment marker inspection')
 workshop.free()
 var report := {'checks':s.checks-initial_checks,'failures':s.failures-initial_failures,'passed':s.failures==initial_failures,'karts':measurements}
 FileAccess.open('res://artifacts/eight_kart_validation.json',FileAccess.WRITE).store_string(JSON.stringify(report,'\t'))
