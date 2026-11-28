extends RefCounted
func meshes(root: Node,result: Array[MeshInstance3D]) -> void:
 if root is MeshInstance3D:result.append(root)
 for child in root.get_children():meshes(child,result)
func run(s: SceneTree) -> void:
 var start_checks: int=s.checks;var start_failures: int=s.failures
 var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/roster_integration.json'))
 s.check(fixture.approved_code_hashes.size()==3,'Only visual scene/adapter wiring and colour dispatch supersede old runtime hashes')
 for path in fixture.approved_code_hashes:s.check(FileAccess.get_sha256('res://'+path)==preload("res://tests/selection_scope.gd").expected_hash(path,fixture.approved_code_hashes[path]),'Reviewed integration file '+path)
 for path in fixture.unchanged_runtime:s.check(FileAccess.get_sha256('res://'+path)==preload("res://tests/selection_scope.gd").expected_hash(path,fixture.unchanged_runtime[path]),'Unchanged physics/AI/items/camera/audio/track '+path)
 var scene := load('res://scenes/kart.tscn') as PackedScene
 var a := scene.instantiate() as KartController;var b := scene.instantiate() as KartController
 s.root.add_child(a);s.root.add_child(b);a.set_physics_process(false);b.set_physics_process(false)
 var av=a.get_node('Visual');var bv=b.get_node('Visual')
 av.set_process(false);bv.set_process(false)
 var first: RacerPresentation=av.presentation;var second: RacerPresentation=bv.presentation
 s.check(first.driver.get_parent()==first.vehicle.find_child('DriverAnchor',true,false),'Driver parent is designated pelvis anchor')
 s.check(first.driver.transform==Transform3D.IDENTITY,'No corrective character root scale/orientation')
 s.check(first.animator!=second.animator,'Independent animation controllers')
 s.check(a.has_node('Inventory'),'Gameplay inventory retained')
 s.check(a.get_node('Collision').shape.size==Vector3(1.25,.375,2.1),'Body collision envelope unchanged')
 s.check(RosterContract.find(first,'CollisionObject3D')==null,'No visual asset collisions')
 var am: Array[MeshInstance3D]=[];var bm: Array[MeshInstance3D]=[];meshes(first,am);meshes(second,bm)
 s.check(am.size()==bm.size() and am.size()>0,'Same geometry configuration on each racer')
 for i in am.size():s.check(am[i].mesh==bm[i].mesh,'Shared mesh resources across instances')
 s.check(not first._tints.is_empty(),'Configured materials found for racer tinting')
 first.set_colour(Color.RED);second.set_colour(Color.BLUE)
 for entry in first._tints:s.check(entry.paint.albedo_color==Color.RED,'Racer A material colour')
 for entry in second._tints:s.check(entry.paint.albedo_color==Color.BLUE,'Racer B independent material colour')
 first.set_colour(Color.WHITE,true)
 for entry in first._tints:s.check(entry.paint.albedo_color==entry.canonical,'Canonical appearance restored')
 var original := a.global_transform;var velocity := a.velocity
 first.update_visual(.4,0,-1);second.update_visual(.4,0,1)
 first.update_visual(.01,12,-1);second.update_visual(.01,-6,1)
 s.check(first.animator.current_animation=='Driving_Left' and second.animator.current_animation=='Driving_Right','Independent steering animations use real steering sign')
 s.check(first.wheels[0].rotation.y>0 and second.wheels[0].rotation.y<0,'Opposite front steering poses')
 s.check(first.spins[0].rotation.x<0 and second.spins[0].rotation.x>0,'Forward/reverse wheel rotation')
 s.check(a.global_transform==original and a.velocity==velocity,'Visual update never alters driving body')
 first.reset_visual()
 s.check(first.animator.current_animation=='Driving_Idle' and first.wheels[0].rotation.y==0,'Reset clears steering pose')
 s.check(second.animator.current_animation=='Driving_Right','Reset does not affect another driver')
 s.check(first.exhausts.size()==2,'Exhaust markers available to existing effect')
 a.queue_free();b.queue_free();await s.process_frame
 var app := load('res://scenes/app.tscn').instantiate() as TurboApplication
 app.settings.path='res://.godot/integration_tests.cfg';app.auto_pause_on_focus_loss=false;s.root.add_child(app)
 for id in TrackRegistry.IDS:
  for mode in [RaceSetup.Mode.QUICK_RACE,RaceSetup.Mode.TIME_TRIAL]:
   var setup := RaceSetup.new();setup.circuit_id=id;setup.mode=mode
   await app.start_session(setup)
   var race := app.game.get_node('RaceManager') as RaceManager
   s.check(race.competitors.size()==(7 if mode==RaceSetup.Mode.QUICK_RACE else 1),'Complete visual field '+str(id))
   for record in race.competitors:
    var presentation: RacerPresentation=record.kart.get_node('Visual').presentation
    s.check(presentation.driver!=null and presentation.vehicle!=null,'Configured human/AI visuals '+str(id))
    s.check(not presentation._tints.is_empty() and presentation._tints.all(func(entry: Dictionary) -> bool:return entry.paint.albedo_color==record.primary_colour),'Authoritative racer palette applied independently')
   app.pause_session();s.check(s.paused,'Pause freezes race');app.resume_session();s.check(not s.paused,'Resume restores race')
 app.restart_session()
 while app.transitioning:await s.process_frame
 s.check(app.game.get_node('Kart/Visual').presentation.driver!=null,'Restart rebuilds independent presentation')
 app.return_home();app.queue_free();await s.process_frame
 var report := {'checks':s.checks-start_checks,'failures':s.failures-start_failures,'passed':s.failures==start_failures}
 FileAccess.open('res://artifacts/v071_integration_regressions.json',FileAccess.WRITE).store_string(JSON.stringify(report,'\t'))
