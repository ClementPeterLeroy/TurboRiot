extends RefCounted

func run(s: SceneTree) -> void:
	var start: int=s.checks
	var failed: int=s.failures
	var scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/item_box_audio_scope.json"))
	var feedback_scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/audio_feedback_scope.json")).approved_code_hashes
	feedback_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/consolidated_audio_scope.json")).approved_code_hashes,true)
	feedback_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_day_menu_scope.json")).approved_code_hashes,true)
	feedback_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/startup_cinematic_scope.json")).approved_code_hashes,true)
	feedback_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_sequence_scope.json")).approved_code_hashes,true)
	feedback_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/settings_page_scope.json")).approved_code_hashes,true)
	feedback_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/contact_corrections_scope.json")).approved_code_hashes,true)
	feedback_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/shell_menu_scope.json")).approved_code_hashes,true)
	for path in scope.unchanged_runtime:
		s.check(FileAccess.get_sha256("res://"+path)==feedback_scope.get(path,scope.unchanged_runtime[path]),"Item audio preserves "+path)
	for path in scope.approved_code_hashes:
		s.check(FileAccess.get_sha256("res://"+path)==feedback_scope.get(path,scope.approved_code_hashes[path]),"Explicit item presentation/audio scope "+path)
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path="res://.godot/v074_items/test_settings.cfg"
	app.auto_pause_on_focus_loss=false
	s.root.add_child(app)
	var setup:=RaceSetup.new();setup.opponents=6
	await app.start_session(setup,true)
	var race:=app.game.get_node("RaceManager") as RaceManager
	var system:=app.game.get_node("Items") as ItemSystem
	var slot: ItemSlot=app.game.get_node("HUD").item_slot
	var inventory:=race.kart.get_node("Inventory") as KartInventory
	var audio: ItemBoxAudio=app.audio.item_box_audio
	audio.output_enabled=false
	race.session.advance(3)
	race.set_physics_process(false);system.set_physics_process(false);slot.set_process(false)
	for record in race.competitors:
		record.kart.set_physics_process(false);record.kart.get_node("Recovery").set_physics_process(false)
	s.check(race.competitors.size()==7,"Full human/six-AI field exercises local audio isolation")
	s.check(audio.get_child_count()==3 and audio.tick.bus==&"Effects" and audio.destruction.bus==&"Effects","Three reusable players on existing Effects bus")
	s.check(audio.destruction is AudioStreamPlayer3D,"Collection burst supports spatial box position")
	s.check(audio.break_recording.resource_path.ends_with("item_box_break.wav") and audio.tick_recording.resource_path.ends_with("scrolling_item_box.wav") and audio.confirmation_recording.resource_path.ends_with("item_box_confirmation.wav"),"Three supplied recordings selected exactly")
	var clock: Array[float]=[0.0]
	var changes: Array[float]=[]
	var reveals: Array[ItemDefinition]=[]
	slot.displayed_item_changed.connect(func(_item: ItemDefinition,_collection: int)->void: changes.append(clock[0]))
	slot.reward_revealed.connect(func(item: ItemDefinition,_collection: int)->void: reveals.append(item))
	var box: LootBox=system.rows[0].boxes[0]
	var other: LootBox=system.rows[0].boxes[1]
	slot.refresh()
	s.check(audio.counts=={"break":0,"tick":0,"confirmation":0},"No pickup/roulette sounds merely from existing nearby boxes")
	s.check(box.try_collect(race.kart),"Real successful box collection")
	s.check(audio.counts["break"]==1 and audio.destruction.global_position.is_equal_approx(box.global_position),"One crystalline burst at actual collection position")
	var reward:=inventory.held
	var collected:=inventory.collected
	s.check(not box.try_collect(race.kart) and not other.try_collect(race.kart),"Unavailable/held-item repeated collisions stay ineligible")
	s.check(audio.counts["break"]==1,"Repeated collision does not duplicate the burst")
	for record in race.competitors:
		if not record.is_player:
			var ai_box: LootBox=system.rows[1].boxes[0]
			ai_box.reset_box()
			s.check(ai_box.try_collect(record.kart),"AI keeps existing reward acquisition")
			s.check(record.kart.get_node("Inventory").reveal_duration==0,"AI usage/reveal timing unchanged")
	s.check(audio.counts["break"]==1 and audio.counts["tick"]==0,"All six AI pickups cannot start local roulette audio")
	var random_state:=system.rng.state
	for i in 240:
		clock[0]=float(i)/120
		inventory.request(false,1.0/120)
		slot.refresh(1.0/120)
		slot.refresh() # Multiple refresh calls cannot produce duplicate ticks/reveals.
	s.check(audio.counts["tick"]==changes.size(),"Exactly one tick per actual displayed scrolling change")
	s.check(audio.counts["confirmation"]==1 and reveals.size()==1 and reveals[0]==reward,"One confirmation for the predetermined actual item")
	s.check(slot.icon.texture==reward.icon and inventory.held==reward,"Icon/inventory/confirmation share the same reward")
	s.check(inventory.collected==collected and system.rng.state==random_state,"Presentation never grants or rerolls rewards")
	var early: Array[float]=[];var middle: Array[float]=[];var late: Array[float]=[]
	for i in range(1,changes.size()):
		var interval:=changes[i]-changes[i-1]
		if changes[i]<1.18:early.append(interval)
		elif changes[i-1]>=1.3 and changes[i]<1.65:middle.append(interval)
		elif changes[i-1]>=1.55:late.append(interval)
	s.check(not early.is_empty() and not middle.is_empty() and not late.is_empty(),"All visual cadence phases observed")
	s.check(early[-1]>=0.08 and early[-1]<=0.10 and middle[-1]>=0.13 and middle[-1]<=0.18 and late[-1]>=0.25 and late[-1]<=0.35,"Observed tick intervals follow 90/150/300 ms visual tuning")
	s.check(audio.tick.pitch_scale>=0.985 and audio.tick.pitch_scale<=1.015,"Subtle bounded tick pitch variation")
	s.check(audio.get_child_count()==3 and audio.confirmation_gain_db>audio.tick_gain_db,"No player allocation growth; confirmation more prominent than ticks")
	# Pause freezes the existing inventory/visual clocks; no synthetic catch-up ticks.
	inventory.clear();box.reset_box();box.try_collect(race.kart);slot.refresh()
	var saved:=audio.counts.duplicate();var remaining:=inventory.reveal_remaining
	app.pause_session()
	for i in 5:await s.process_frame
	s.check(audio.paused and audio.counts==saved and inventory.reveal_remaining==remaining,"Pause freezes sequence without additional cues")
	app.resume_session();slot.refresh()
	s.check(not audio.paused and audio.counts==saved,"Resume cannot replay the same displayed icon")
	# Cancellation must not be mistaken for a natural clock reaching the held state.
	var confirmed: int=audio.counts["confirmation"]
	inventory.cancel_reveal();slot.refresh()
	s.check(audio.counts["confirmation"]==confirmed and not audio._armed,"Explicit reveal cancellation cannot sound successful")
	for kind in ["clear","recover","finish"]:
		inventory.clear();box.reset_box();box.try_collect(race.kart);slot.refresh()
		match kind:
			"clear": inventory.clear()
			"recover": race.kart.reset_to_spawn()
			"finish": race.session._set_state(RaceSession.State.FINISHED)
		slot.refresh()
		s.check(audio.counts["confirmation"]==confirmed and not audio._armed,"Interrupted roulette has no confirmation: "+kind)
		s.check(not audio.tick.playing and not audio.confirmation.playing,"Interrupted playback stops: "+kind)
	race.restart_race();race.session.advance(3)
	inventory.clear();box.reset_box();box.try_collect(race.kart)
	# A render stall skips images, not rewards. Only the image actually shown gets a tick.
	var ticks: int=audio.counts["tick"]
	inventory.request(false,0.6);slot.refresh()
	s.check(audio.counts["tick"]==ticks+1,"Skipped render updates do not create catch-up ticks")
	app.return_home()
	s.check(audio.inventory==null and audio._connections.is_empty() and not audio._armed,"Leaving race disconnects all presentation/audio state")
	await app.start_session(setup,true)
	s.check(app.audio.item_box_audio==audio and audio.get_child_count()==3,"New race reuses fixed audio players")
	app.return_home();app.queue_free()
	for i in 3:await s.process_frame
	var result:={"checks":s.checks-start,"failures":s.failures-failed,"visual_change_times":changes,"cadence_seconds":{"rapid":early,"intermediate":middle,"late":late}}
	FileAccess.open("res://artifacts/v074_item_box_audio_tests.json",FileAccess.WRITE).store_string(JSON.stringify(result,"\t"))
