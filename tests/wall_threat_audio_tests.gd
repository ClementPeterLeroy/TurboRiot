extends RefCounted
class Driver extends DrivingInput:
	func get_command() -> DrivingCommand:return DrivingCommand.new(1)

func run(s: SceneTree) -> void:
	var initial: int=s.checks;var failed: int=s.failures
	var scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/wall_threat_audio_scope.json"))
	var menu_scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_day_menu_scope.json")).approved_code_hashes
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/startup_cinematic_scope.json")).approved_code_hashes,true)
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_sequence_scope.json")).approved_code_hashes,true)
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/settings_page_scope.json")).approved_code_hashes,true)
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/contact_corrections_scope.json")).approved_code_hashes,true)
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/shell_menu_scope.json")).approved_code_hashes,true)
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/collision_attack_scope.json")).approved_code_hashes,true)
	for path in scope.unchanged_runtime:s.check(FileAccess.get_sha256("res://"+path)==menu_scope.get(path,scope.unchanged_runtime[path]),"Wall/threat correction preserves "+path)
	for path in scope.approved_code_hashes:s.check(FileAccess.get_sha256("res://"+path)==menu_scope.get(path,scope.approved_code_hashes[path]),"Explicit wall/threat audio scope "+path)
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path="res://.godot/v074_wall_threat/test_settings.cfg";app.auto_pause_on_focus_loss=false;s.root.add_child(app)
	var setup:=RaceSetup.new();setup.opponents=6
	await app.start_session(setup,true)
	var race:=app.game.get_node("RaceManager") as RaceManager
	var system:=app.game.get_node("Items") as ItemSystem
	var audio: RaceEffectsAudio=app.audio.race_audio;audio.output_enabled=false
	var local:=race.kart;var ai: KartController=race.competitors[1].kart
	race.session.advance(3);race.set_physics_process(false);system.set_physics_process(false)
	for record in race.competitors:
		record.kart.set_physics_process(false);record.kart.get_node("Recovery").set_physics_process(false)
		record.kart.global_transform=Transform3D(Basis.IDENTITY,Vector3(600+record.id*5,0.6,600))
	local.global_transform=Transform3D(Basis.IDENTITY,Vector3(500,0.6,500));ai.global_transform=Transform3D(Basis.IDENTITY,Vector3(500,0.6,530))
	# Demonstrate the old shared-priority gate, then verify the independent path.
	audio._critical(&"shell_hit",audio.profile.shell_hit,-9,1,0.73,0)
	var before:=audio.history.size()
	audio._critical(&"wall",audio.profile.collision,-8,0.82,0.58,1)
	s.check(audio.history.size()==before,"Prior item tail reproduces old ordinary-impact suppression")
	audio.collision(local,null,local.global_position,20,true)
	s.check(audio.history.size()==before+1 and audio.history[-1].event=="wall" and audio.history[-1].physics_frame==Engine.get_physics_frames(),"Wall starts in the requesting frame despite active item-hit tail")
	s.check(audio.contact.stream==audio.profile.collision and audio.impact.stream==audio.profile.shell_hit,"Separate collision/item voices preserve both cues")
	for i in 12:audio.collision(local,null,local.global_position,20,true)
	s.check(audio.history.size()==before+1,"Continuous contact cooldown still prevents spam")
	# Real accepted AI red-shell activation supplies its authoritative target.
	var inventory:=ai.get_node("Inventory") as KartInventory
	inventory.reveal_duration=0;inventory.pickup(ItemCatalog.ITEMS[1])
	s.check(system.activate(ai,inventory),"AI actually launches red shell")
	var red: ItemActor=system.actors[-1];red.set_physics_process(false)
	s.check(red.target==local,"Existing targeting acquires human; audio does not choose target")
	for i in 3:
		inventory.clear();inventory.pickup(ItemCatalog.ITEMS[2]);system.activate(ai,inventory)
		var actor: ItemActor=system.actors[-1];actor.set_physics_process(false)
		actor.global_position=local.global_position+Vector3(4+i*3,0,0)
	var pool:=audio.projectiles
	pool.update(system.actors,local)
	s.check(pool.assignments.has(red) and pool.assignments.filter(func(a:Variant)->bool:return is_instance_valid(a)).size()==3,"Pursuing red wins a bounded voice ahead of three closer green shells")
	var index:=pool.assignments.find(red);var voice:=pool.voices[index]
	s.check(voice.volume_db>=0 and voice.unit_size>=40 and voice.max_distance>=70,"Targeted red has foreground gain and gentler distance attenuation")
	s.check(voice.pitch_scale>1 and pool.score(red,local)<-900,"Threat has a distinctive pitch and first selection priority")
	red.global_position=local.global_position+Vector3(0,0,60)
	pool.update(system.actors,local)
	s.check(pool.assignments.has(red),"Real targeted threat is audible beyond the general 45 m cutoff")
	var starts:=pool.starts
	for i in 20:pool.update(system.actors,local,1.0/60)
	s.check(pool.starts==starts,"Following/retuning red does not restart flight transport")
	red.global_position=local.global_position+Vector3(0,0,25)
	red.target=ai
	var only: Array[ItemActor]=[red]
	pool.update(only,local,1.0/60)
	for i in 120:pool.update(only,local,1.0/60)
	s.check(not pool.is_threat(red,local) and absf(voice.volume_db-audio.profile.flight_gain_db)<0.01,"Retargeted red returns to ordinary mix without false human warning")
	red.source=local;red.target=local
	s.check(not pool.is_threat(red,local),"Own shell is not an incoming threat")
	red.source=ai;red.target=local;pool.update(only,local)
	var old_starts:=pool.starts;var old_clock:=audio.clock
	app.pause_session();for i in 3:await s.physics_frame
	s.check(audio.clock==old_clock and pool.starts==old_starts,"Pause retains threat/collision timing")
	app.resume_session()
	red.expire()
	s.check(not pool.assignments.has(red),"Hit/expiration immediately removes threat voice")
	for actor in system.actors:
		if is_instance_valid(actor):actor.expire()
	# Correlate actual cached wall contacts to audio frame, under an item tail.
	audio.reset_audio()
	var ground:=StaticBody3D.new();var ground_shape:=BoxShape3D.new();ground_shape.size=Vector3(4000,1,4000)
	var gc:=CollisionShape3D.new();gc.shape=ground_shape;ground.add_child(gc);ground.position.y=-0.5;app.game.add_child(ground)
	SurfaceDetector.tag_collision(ground,preload("res://resources/surfaces/asphalt.tres"))
	local.clear_temporary_states();local.global_position=Vector3(500,0.6,500);ai.global_position=Vector3(600,0.6,600)
	var driver:=Driver.new();local.add_child(driver);local.input_provider=driver;local.set_physics_process(true)
	for i in 12:await s.physics_frame
	var wall:=StaticBody3D.new();var shape:=BoxShape3D.new();shape.size=Vector3(8,3,1)
	var wc:=CollisionShape3D.new();wc.shape=shape;wall.add_child(wc);app.game.add_child(wall)
	wall.global_position=Vector3(local.global_position.x,1,local.global_position.z-3)
	for i in 2:await s.physics_frame
	audio._critical(&"shell_hit",audio.profile.shell_hit,-9,1,0.73,0)
	local.velocity=Vector3.FORWARD*20
	var contact_frame:=-1;var audio_frame:=-1
	for i in 30:
		await s.physics_frame
		if not local.environment_contacts.is_empty():
			contact_frame=local.contact_frame
			for event in audio.history:
				if event.event=="wall":audio_frame=int(event.physics_frame)
			break
	s.check(contact_frame>=0 and audio_frame==contact_frame,"Real first wall contact and sound request share the same physics frame")
	local.set_physics_process(false)
	app.return_home()
	s.check(not audio.contact.playing and pool.assignments.all(func(a:Variant)->bool:return a==null),"Exit clears independent collision and threat voices")
	FileAccess.open("res://artifacts/v074_wall_threat_tests.json",FileAccess.WRITE).store_string(JSON.stringify({"checks":s.checks-initial,"failures":s.failures-failed,"wall_contact_frame":contact_frame,"wall_audio_frame":audio_frame},"\t"))
	app.queue_free();for i in 3:await s.process_frame
