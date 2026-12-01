extends RefCounted
func frames(s: SceneTree,n: int) -> void:
	for i in n:await s.physics_frame
func finish(record: CompetitorState) -> void:
	for gate in range(1,record.session.checkpoint_count):record.session.cross_checkpoint(gate)
	record.session.cross_checkpoint(0)
func run(s: SceneTree,captures:=false) -> void:
	var first: int=s.checks;var failed: int=s.failures
	var measured: Array[Dictionary]=[]
	for id in TrackRegistry.IDS:
		var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
		app.settings.path="res://.godot/v075_race_sequence/test_settings.cfg";app.auto_pause_on_focus_loss=false
		s.root.add_child(app)
		var setup:=RaceSetup.new();setup.circuit_id=id;setup.opponents=6;setup.laps=1
		await app.start_session(setup)
		var race:=app.game.get_node("RaceManager") as RaceManager
		var hud:=app.game.get_node("HUD") as RaceHUD
		var audio:=app.audio.presentation_audio
		s.check(race.phase==RaceSession.State.INTRODUCTION and race.intro_shot.valid(),"Automatic authored flyover: "+str(id))
		s.check(race.introduction_camera.camera.current and not hud.visible,"Cinematic owns camera and hides all racing HUD")
		s.check(audio.counts.fanfare==1 and audio.counts.countdown==0,"One fanfare at introduction, no early countdown")
		await frames(s,15) # Physical grid support settles without horizontal driving.
		var positions: Array[Vector3]=[]
		for record in race.competitors:positions.append(record.kart.global_position)
		var tick:=15
		var stages:={}
		var locked:=true;var stationary:=true
		while tick<664:
			await s.physics_frame;tick+=1
			var seconds:=tick/60.0
			if tick<599:
				for record in race.competitors:
					locked=locked and not record.kart.driving_enabled and record.session.race_time==0
					stationary=stationary and record.kart.global_position.distance_to(positions[record.id])<0.002
			if tick in [90,285,330,450,510,570,615,659]:
				hud._refresh()
				stages[str(tick)]={"seconds":seconds,"phase":race.phase,"indicator":hud.indicator.text,"hud":hud.visible,"clock":race.session.race_time}
				if tick==90:s.check(not hud.visible and not hud.card.visible,"No READY or debug/HUD during flyover")
				if tick==330:s.check(race.phase==RaceSession.State.GRID_SETTLING and hud.visible and not hud.card.visible,"Two-second chase/HUD settling without a READY card")
				if tick in [450,510,570]:s.check(hud.indicator.text=={450:"3",510:"2",570:"1"}[tick],"Authoritative 3,2,1 visual: "+str(id))
				if tick==615:
					s.check(race.phase==RaceSession.State.RACING and hud.indicator.text=="START","Controls/timing start at final horn, not file end")
					for record in race.competitors:s.check(record.kart.driving_enabled,"Human and AI released together")
				if captures:
					await RenderingServer.frame_post_draw
					s.root.get_texture().get_image().save_png("res://artifacts/v075_race_%s_%d.png"%[id,tick])
		s.check(locked and stationary,"All racers stay locked/stationary with no premature race time")
		hud._refresh()
		s.check(hud.indicator.text=="" and audio.counts.countdown==1,"Single continuous countdown and START cleared at four seconds")
		var player:=race.competitors[0]
		var original:=player.kart.input_provider
		player.kart.velocity=-player.kart.global_basis.z*12;player.kart.signed_speed=12
		var velocity:=player.kart.velocity;var pose:=player.kart.global_transform;var instance_id:=player.kart.get_instance_id()
		finish(player)
		s.check(player.kart.input_provider is PostRaceInput and player.kart.driving_enabled,"Finished player hands existing kart to shared AI")
		s.check(player.kart.velocity==velocity and player.kart.global_transform==pose and player.kart.get_instance_id()==instance_id,"Finish preserves velocity, transform and identity")
		s.check(player.kart.collision_layer==0 and player.kart.collision_mask==1,"Result ghost cannot block competitors")
		var official:=[player.session.final_time,player.session.lap_times.duplicate(),player.finish_order]
		var items:=app.game.get_node("Items") as ItemSystem
		var box:=items.rows[0].boxes[0]
		s.check(not box.try_collect(player.kart) and box.available,"Post-race kart cannot consume a loot box")
		var inventory:=player.kart.get_node("Inventory") as KartInventory
		inventory.pickup(ItemCatalog.ITEMS[0]);inventory.cancel_reveal()
		s.check(not items.activate(player.kart,inventory),"Post-race kart cannot activate items")
		inventory.clear()
		s.check(not race.race_complete and race.competitors[1].session.state==RaceSession.State.RACING,"Unfinished opponents continue competition")
		await frames(s,180)
		hud._refresh()
		s.check(not s.paused and hud.card.visible and player.kart.global_position.distance_to(pose.origin)>5,"Results overlay continuous physical driving")
		s.check([player.session.final_time,player.session.lap_times,player.finish_order]==official,"Post-race driving cannot alter official results")
		for record in race.competitors:
			if record.session.state==RaceSession.State.RACING:finish(record)
		await frames(s,3)
		s.check(race.race_complete and race.is_physics_processing() and player.kart.driving_enabled,"Full classification retains post-race simulation")
		race.restart_race()
		s.check(player.kart.input_provider==original and race._original_inputs.is_empty(),"Restart releases post-race drivers and restores original ownership")
		measured.append({"circuit":str(id),"stages":stages})
		app.return_home();app.queue_free();await frames(s,3)
	# Missing path/audio use fallback, not a separate race controller.
	var fallback:=TrackRegistry.get_definition(&"reference").instantiate_race()
	fallback.managed=true
	var manager:=fallback.get_node("RaceManager") as RaceManager
	manager.intro_shot=null;manager.opponent_count=0
	s.root.add_child(fallback);manager.begin_introduction()
	manager.introduction_camera.update_shot(0.5)
	s.check(manager.introduction_camera.camera.global_position.is_finite(),"Missing authored shot gives safe grid establishing view")
	fallback.queue_free();await frames(s,3)
	FileAccess.open("res://artifacts/v075_race_sequence_"+("native" if captures else "headless")+".json",FileAccess.WRITE).store_string(JSON.stringify({"checks":s.checks-first,"failures":s.failures-failed,"circuits":measured},"\t"))
