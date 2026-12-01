extends RefCounted
class HumanCommand extends DrivingInput:
	var command:=DrivingCommand.new(1,0,0)
	func get_command()->DrivingCommand:return command
class LaneDriver extends AIInput:
	var fixed_lane:=0.0
	func _traffic_decision(_delta:float,_speed:float,_curvature:float)->float:
		lane_target=fixed_lane
		return -1
func run(s:SceneTree)->void:
	var first:int=s.checks;var failed:int=s.failures
	var world:=TrackRegistry.get_definition(&"delfino_square_ds").instantiate_race()
	world.managed=true;world.get_node("RaceManager").opponent_count=0;world.get_node("Items").enabled=false
	s.root.add_child(world)
	var race:=world.get_node("RaceManager") as RaceManager;var kart:=race.kart
	race.start_race();race.session.advance(3);race.set_physics_process(false)
	kart.get_node("Recovery").set_physics_process(false)
	var line:=RacingLine.new();line.build(race.track,0,false)
	var human:=HumanCommand.new();kart.add_child(human)
	var observations: Array[Dictionary]=[]
	for speed in [4.0,12.0,22.0]:
		kart.input_provider=human;human.command.throttle=0
		var forward:=race.track.sample_forward(1050);forward.y=0;forward=forward.normalized()
		kart.safe_spawn=Transform3D(Basis.looking_at(forward),race.track.sample_center(1050)+Vector3.UP*.7)
		kart.reset_to_spawn()
		for i in 40:await s.physics_frame
		kart.velocity=forward*speed;kart.signed_speed=speed;human.command.throttle=1
		var minimum:float=speed;var completed:=false;var false_ceiling:=false
		for tick in 650:
			await s.physics_frame
			minimum=minf(minimum,kart.signed_speed)
			for i in kart.get_slide_collision_count():false_ceiling=false_ceiling or kart.get_slide_collision(i).get_normal().y<-.8
			if line.project(kart.global_position).x>=1080:completed=true;break
		s.check(completed and minimum>=speed*.8 and not false_ceiling,"Human transition preserves momentum from "+str(speed)+" m/s")
		observations.append({"human_initial_speed":speed,"minimum_speed":minimum,"completed":completed})
	var driver:=LaneDriver.new();driver.kart=kart;driver.line=line
	driver.profile=RaceManager.PROFILES[2].duplicate();driver.profile.imperfection=0;driver.profile.drift_enabled=false
	kart.add_child(driver);kart.input_provider=driver
	for lane in [-6.0,0.0,6.0]:
		for fraction in [.3,.7,1.0]:
			driver.set_physics_process(false);driver.fixed_lane=lane;driver.profile.speed_fraction=fraction
			var forward:=race.track.sample_forward(1030);forward.y=0
			kart.safe_spawn=Transform3D(Basis.looking_at(forward.normalized()),race.track.sample_center(1030)+race.track.road_right(1030)*lane+Vector3.UP*.7)
			kart.reset_to_spawn();driver.reset_navigation();driver.validated_offset=1000;driver.expected_offset=1150
			driver.set_physics_process(true)
			var minimum:=INF;var completed:=false;var false_ceiling:=false
			for tick in 1800:
				await s.physics_frame
				if driver.current_offset>1050 and driver.current_offset<1130:
					minimum=minf(minimum,kart.signed_speed)
					for i in kart.get_slide_collision_count():false_ceiling=false_ceiling or kart.get_slide_collision(i).get_normal().y<-.8
				if driver.current_offset>1135 and driver.current_offset<1180:completed=true;break
			s.check(completed and minimum>3 and not false_ceiling,"AI transition stays continuous: lane "+str(lane)+" speed fraction "+str(fraction))
			observations.append({"ai_lane":lane,"fraction":fraction,"minimum_speed":minimum,"completed":completed})
	world.queue_free();await s.process_frame
	FileAccess.open("res://artifacts/v075_city_contact_tests.json",FileAccess.WRITE).store_string(JSON.stringify({"checks":s.checks-first,"failures":s.failures-failed,"observations":observations},"\t"))
