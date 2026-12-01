extends RefCounted
class Driver extends DrivingInput:
	var command := DrivingCommand.new()
	func get_command() -> DrivingCommand: return command

func place(kart: KartController, at: Vector3) -> void:
	kart.clear_temporary_states()
	kart.global_transform = Transform3D(Basis.IDENTITY,at)
	kart.velocity = Vector3.ZERO
	kart.reset_physics_interpolation()

func count(audio: RaceEffectsAudio,event: StringName) -> int:
	return int(audio.counts.get(event,0))

func use(system: ItemSystem, kart: KartController,index: int) -> bool:
	var inventory:=kart.get_node("Inventory") as KartInventory
	inventory.clear();inventory.reveal_duration=0
	if not inventory.pickup(ItemCatalog.ITEMS[index]): return false
	return system.activate(kart,inventory)

func frames(s: SceneTree,n: int) -> void:
	for i in n:await s.physics_frame

func run(s: SceneTree) -> void:
	var start: int=s.checks;var failed: int=s.failures
	var scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/consolidated_audio_scope.json"))
	var menu_scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_day_menu_scope.json")).approved_code_hashes
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/startup_cinematic_scope.json")).approved_code_hashes,true)
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_sequence_scope.json")).approved_code_hashes,true)
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/settings_page_scope.json")).approved_code_hashes,true)
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/contact_corrections_scope.json")).approved_code_hashes,true)
	menu_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/shell_menu_scope.json")).approved_code_hashes,true)
	for path in scope.unchanged_runtime:s.check(FileAccess.get_sha256("res://"+path)==menu_scope.get(path,scope.unchanged_runtime[path]),"Consolidated audio preserves "+path)
	for path in scope.approved_code_hashes:s.check(FileAccess.get_sha256("res://"+path)==menu_scope.get(path,scope.approved_code_hashes[path]),"Explicit audio/observer scope "+path)
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path="res://.godot/v074_full_audio/settings.cfg";app.auto_pause_on_focus_loss=false;s.root.add_child(app)
	var setup:=RaceSetup.new();setup.opponents=6
	await app.start_session(setup,true)
	var race:=app.game.get_node("RaceManager") as RaceManager
	var system:=app.game.get_node("Items") as ItemSystem
	var audio: RaceEffectsAudio=app.audio.race_audio
	audio.output_enabled=false
	var local:=race.kart;var ai: KartController=race.competitors[1].kart
	s.check(audio.profile.issues().is_empty(),"Every required consolidated race recording is available")
	s.check(audio.profile.banana_deploy.resource_path.ends_with("banana_drop.wav"),"Newly supplied banana deployment recording")
	s.check(audio.get_child_count()==10 and audio.projectiles.voices.size()==3,"Fixed five local/four world/three flight voices")
	s.check(count(audio,&"respawn")==0,"Initial grid placement does not play recovery sound")
	var profile:=audio.profile
	s.check((audio.projectiles.voices[0].stream as AudioStreamWAV).data==profile.shell_flight.data and profile.shell_flight.loop_mode==AudioStreamWAV.LOOP_DISABLED,"Flight loop metadata preserves original PCM/imported resource")
	race.session.advance(3);race.set_physics_process(false);system.set_physics_process(false)
	for record in race.competitors:
		record.kart.set_physics_process(false);record.kart.get_node("Recovery").set_physics_process(false)
		place(record.kart,Vector3(600+record.id*5,0.6,600))
	var world:=StaticBody3D.new();var collider:=CollisionShape3D.new();var ground:=BoxShape3D.new()
	ground.size=Vector3(4000,1,4000);collider.shape=ground;world.position.y=-0.5;world.add_child(collider);app.game.add_child(world)
	SurfaceDetector.tag_collision(world,preload("res://resources/surfaces/asphalt.tres"))
	place(local,Vector3(500,0.6,500));place(ai,Vector3(500,0.6,510))
	var before: int=count(audio,&"mushroom")
	s.check(use(system,local,0),"Existing inventory successfully consumes mushroom")
	s.check(count(audio,&"mushroom")==before+1 and local.boost.mushroom_remaining>0,"One recorded mushroom cue for successful consumption")
	s.check(not system.activate(local,local.get_node("Inventory")) and count(audio,&"mushroom")==before+1,"Empty/rejected item use cannot trigger sound")
	app.audio.kart_audio.observe_events()
	s.check(app.audio.kart_audio.boost_accent>0,"Existing engine boost accent is reused")
	local.boost.clear()
	local.activate_directional_boost(Vector3.FORWARD,1.4,1)
	app.audio.kart_audio.observe_events()
	s.check(not audio.counts.has(&"boost_pad") and app.audio.events.get(&"boost_pad",0)>0,"Speed-pad cue is preserved; Super Mushroom recording remains reserved")
	local.boost.clear()
	var hits:=count(audio,&"shell_hit");var reactions:=count(audio,&"spinout")
	s.check(use(system,ai,2),"Actual AI green-shell launch through ItemSystem")
	s.check(count(audio,&"shell_launch")==1 and audio.projectiles.assignments.any(func(a:Variant)->bool:return is_instance_valid(a)),"AI spatial launch and active flight are connected")
	for i in 45:
		await s.physics_frame
		if local.effects.spinning():break
	s.check(local.effects.spinning() and count(audio,&"shell_hit")==hits+1,"Physical swept shell hit plays dedicated accepted impact")
	s.check(count(audio,&"spinout")==reactions+1,"Actual local spin entry plays one complete supplied vocal")
	for i in 12:audio.observe_spin()
	s.check(count(audio,&"spinout")==reactions+1,"Prolonged spin cannot replay/stack vocal")
	s.check(audio.projectiles.assignments.all(func(a:Variant)->bool:return a==null),"Hit synchronously releases shell flight voice")
	var recovery:=local.get_node("Recovery") as KartRecovery;recovery.cooldown_remaining=0
	var engine_starts: int=app.audio.kart_audio.counts[&"engine_start"]
	s.check(recovery.recover() and count(audio,&"respawn")==1,"Actual successful recovery plays once after reappearance")
	s.check(not recovery.recover() and count(audio,&"respawn")==1,"Rejected cooldown recovery is silent")
	s.check(not audio.reaction.playing and not app.audio.kart_audio.sliding_running and app.audio.kart_audio.counts[&"engine_start"]==engine_starts,"Recovery clears reactions/drift without restarting engine")
	local.reset_to_spawn();s.check(count(audio,&"respawn")==1,"Generic grid/reset transform does not masquerade as recovery")
	place(local,Vector3(500,0.6,510));place(ai,Vector3(510,0.6,515))
	var banana_hits:=count(audio,&"banana_hit")
	s.check(use(system,local,3) and count(audio,&"banana_drop")==1,"Banana recording follows successful actual deployment")
	var banana: ItemActor=system.actors[-1]
	await frames(s,25)
	s.check(is_instance_valid(banana) and banana.settled,"Existing banana settles normally")
	place(ai,banana.global_position+Vector3.UP*0.2)
	await frames(s,3)
	s.check(count(audio,&"banana_hit")==banana_hits+1 and ai.effects.spinning(),"Actual banana contact has a playful dedicated impact")
	s.check(count(audio,&"spinout")==reactions+1,"AI spin never triggers local reaction")
	# Directly exercise spent/immunity guards in the real actor hit path.
	place(local,Vector3(500,0.6,500));place(ai,Vector3(500,0.6,510))
	s.check(use(system,ai,1),"Actual red-shell launch")
	var red: ItemActor=system.actors[-1]
	red.set_physics_process(false)
	hits=count(audio,&"shell_hit")
	red._hit(local);red._hit(local)
	s.check(count(audio,&"shell_hit")==hits+1,"Spent shell cannot duplicate one accepted hit")
	s.check(use(system,ai,2),"Second incoming shell during immunity")
	var blocked: ItemActor=system.actors[-1];blocked._hit(local)
	s.check(count(audio,&"shell_hit")==hits+1,"Rejected immune hit cannot play a second impact")
	local.clear_temporary_states();audio.observe_spin()
	# Nearest flight selection remains bounded and does not restart retained voices.
	var shells: Array[ItemActor]=[]
	for i in 5:
		place(ai,local.global_position+Vector3(5+i*4,0,0));use(system,ai,2)
		var actor: ItemActor=system.actors[-1];actor.set_physics_process(false);shells.append(actor)
	audio.projectiles.update(system.actors,local)
	s.check(audio.projectiles.assignments.filter(func(a:Variant)->bool:return is_instance_valid(a)).size()==3,"At most three nearest shell loops from a busy grid")
	var starts:=audio.projectiles.starts
	for i in 10:audio.projectiles.update(system.actors,local)
	s.check(audio.projectiles.starts==starts,"Retained shell loops never restart on ordinary updates")
	var clock:=audio.clock
	app.pause_session();await frames(s,3)
	s.check(audio.paused and audio.clock==clock and audio.projectiles.starts==starts,"Pause freezes race effects clock and flight assignments")
	app.resume_session()
	for actor in shells:actor.expire()
	s.check(audio.projectiles.assignments.all(func(a:Variant)->bool:return a==null),"Expiration immediately stops every assigned flight")
	await frames(s,60) # Let the protected shell-impact tail finish before measuring ordinary contacts.
	# Exercise adaptive categories/cooldown and player-priority protection.
	audio.collision(local,ai,local.global_position,3,false)
	var soft: Dictionary=audio.history[-1].duplicate()
	var contacts:=count(audio,&"kart_collision")
	for i in 10:audio.collision(local,ai,local.global_position,20,false)
	s.check(count(audio,&"kart_collision")==contacts,"Continuous pair contacts respect cooldown")
	await frames(s,16)
	audio.collision(local,ai,local.global_position,20,false)
	var heavy: Dictionary=audio.history[-1]
	s.check(heavy.gain_db>soft.gain_db and heavy.duration>soft.duration and heavy.pitch==1,"Heavy kart impact is louder/longer without pitch change")
	audio.collision(local,null,local.global_position,20,true)
	s.check(audio.history[-1].event=="wall" and audio.history[-1].pitch<1,"Wall impact shifts spectrum lower via pitch and retains decay")
	# Actual CharacterBody pair collision through the unchanged momentum solver.
	place(local,Vector3(500,0.6,510));place(ai,Vector3(500,0.6,506))
	var driver:=Driver.new();local.add_child(driver);local.input_provider=driver
	var ai_driver:=Driver.new();ai.add_child(ai_driver);ai.input_provider=ai_driver
	local.set_physics_process(true);ai.set_physics_process(true)
	await frames(s,20);await frames(s,16)
	contacts=count(audio,&"kart_collision");local.velocity=Vector3.FORWARD*20;ai.velocity=Vector3.FORWARD*8
	await frames(s,30)
	s.check(count(audio,&"kart_collision")>contacts,"Real kart contact publishes relative closing speed to audio")
	local.set_physics_process(false);ai.set_physics_process(false)
	# Actual wall detection observes cached physical normals, including softer contacts.
	var wall:=StaticBody3D.new();var shape:=BoxShape3D.new();shape.size=Vector3(8,3,1)
	var wall_collision:=CollisionShape3D.new();wall_collision.shape=shape;wall.add_child(wall_collision);wall.position=Vector3(5000,1,5000);app.game.add_child(wall)
	place(local,Vector3(500,0.6,502));place(ai,Vector3(520,0.6,500))
	local.set_physics_process(true);driver.command=DrivingCommand.new(1);await frames(s,16)
	wall.global_position=Vector3(local.global_position.x,1,local.global_position.z-3)
	await frames(s,2)
	var walls:=count(audio,&"wall");local.velocity=Vector3.FORWARD*20
	await frames(s,30)
	s.check(count(audio,&"wall")>walls,"Actual wall collision uses cached approach velocity and normal")
	local.set_physics_process(false)
	local.clear_temporary_states();audio.observe_spin()
	race.ai_only=true
	var ai_reactions:=count(audio,&"spinout")
	local.receive_item_hit(Vector3.RIGHT,1,0.5,0.5,0.6,360)
	audio.observe_spin()
	s.check(count(audio,&"spinout")==ai_reactions,"AI-only camera target cannot trigger a player-specific vocal")
	local.clear_temporary_states();race.ai_only=false
	var respawns:=count(audio,&"respawn")
	race.restart_race()
	s.check(count(audio,&"respawn")==respawns,"Race restart never plays recovery audio")
	s.check(not audio.active and audio.projectiles.assignments.all(func(a:Variant)->bool:return a==null),"Countdown clears obsolete combat/projectile playback")
	race.session.advance(3);race.session._set_state(RaceSession.State.FINISHED)
	s.check(not audio.active and not audio.reaction.playing,"Race finish stops reaction and spatial effects")
	app.return_home()
	s.check(audio._connections.is_empty() and audio.local==null and audio.system==null,"Exit disconnects old item/contact/recovery signals")
	FileAccess.open("res://artifacts/v074_consolidated_audio_tests.json",FileAccess.WRITE).store_string(JSON.stringify({"checks":s.checks-start,"failures":s.failures-failed,"counts":audio.counts,"history":audio.history},"\t"))
	app.queue_free();for i in 3:await s.process_frame
