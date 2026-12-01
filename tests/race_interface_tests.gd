extends RefCounted

func frames(s: SceneTree, count := 3) -> void:
	for i in count: await s.process_frame

func run(s: SceneTree) -> void:
	var start: int = s.checks
	var failed: int = s.failures
	var scope: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_interface_scope.json"))
	var audio_scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/sound_of_speed_scope.json")).approved_code_hashes
	audio_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/item_box_audio_scope.json")).approved_code_hashes,true)
	audio_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/audio_feedback_scope.json")).approved_code_hashes,true)
	audio_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/consolidated_audio_scope.json")).approved_code_hashes,true)
	audio_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_day_menu_scope.json")).approved_code_hashes,true)
	audio_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/startup_cinematic_scope.json")).approved_code_hashes,true)
	audio_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_sequence_scope.json")).approved_code_hashes,true)
	audio_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/settings_page_scope.json")).approved_code_hashes,true)
	audio_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/contact_corrections_scope.json")).approved_code_hashes,true)
	audio_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/shell_menu_scope.json")).approved_code_hashes,true)
	for path in scope.unchanged_runtime:
		s.check(FileAccess.get_sha256("res://" + path) == audio_scope.get(path,scope.unchanged_runtime[path]), "Race interface preserves " + path)
	for path in scope.approved_code_hashes:
		s.check(FileAccess.get_sha256("res://" + path) == audio_scope.get(path,scope.approved_code_hashes[path]), "Explicit UI/inventory scope " + path)
	for pair in [[1,"st"],[2,"nd"],[3,"rd"],[4,"th"],[5,"th"],[6,"th"],[7,"th"],[8,"th"],[11,"th"],[12,"th"],[13,"th"],[21,"st"]]:
		s.check(RaceHUD.ordinal_suffix(pair[0]) == pair[1], "Ordinal " + str(pair[0]))
	s.check(RaceHUD.format_time(84.386) == "01:24.386", "Three-digit official timer presentation")
	s.check(RaceHUD.format_time(0) == "00:00.000" and RaceHUD.format_time(59.999) == "00:59.999", "Timer boundaries and padding")
	s.check(RaceHUD.POSITION_COLOURS == ["52F536","9BEB35","D2E63B","F4DD38","F4AD36","F0792C","DF392B","A81828"], "Exact eight-position palette")
	s.check(CircuitMap.PLAYER_MARKER_RADIUS / CircuitMap.AI_MARKER_RADIUS >= 1.5 and CircuitMap.PLAYER_MARKER_RADIUS / CircuitMap.AI_MARKER_RADIUS <= 1.8, "Player marker size distinct from AI")
	var app := load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path = "res://.godot/v073_test_settings.cfg"
	app.auto_pause_on_focus_loss = false
	s.root.add_child(app)
	app.settings.selected_character = &"baron"
	await frames(s)
	var entries := ["Quick Race","Time Trial","Choose Racer","Settings","Credits","Exit Game"]
	var kart_ids := [&"vandal",&"stardust",&"grand_prix",&"deep_sea",&"spark",&"wildfire"]
	var showcase := app.menu.home_view.showcase
	s.check(app.menu.focusables.size() == 6, "Six existing menu destinations preserved")
	s.check(app.menu.home_view.logo.texture == load("res://assets/brand/turbo_riot_logo.png"), "Official unmodified logo")
	s.check(app.menu.home_view.version.text == ProjectVersion.display(), "Centralized public version and exact title")
	for index in 6:
		s.check((app.menu.focusables[index] as Button).text == entries[index], "Existing menu label " + entries[index])
		app.menu.focusables[index].grab_focus()
		showcase.show_kart(index, true)
		await frames(s)
		s.check(showcase.CATALOG.entries[showcase.selected].id == kart_ids[index], "Decorative menu mapping " + entries[index])
		s.check(showcase.pivot.get_child_count() == 1, "Only one kart in shared preview world")
		s.check(RosterContract.find(showcase.vehicle, "Skeleton3D") == null, "No prototype driver in showcase")
	s.check(app.settings.selected_character == &"baron", "Decorative preview never changes saved racer")
	var replacements := showcase.replacements
	showcase.show_kart(5, true)
	s.check(showcase.replacements == replacements, "Repeated hover retains current instance")
	var old_size := s.root.size
	var old_scale := s.root.content_scale_factor
	for resolution in [Vector2i(960,540),Vector2i(1024,768),Vector2i(1920,1080)]:
		for ui_scale in [0.85,1.0,1.25]:
			s.root.size = resolution
			s.root.content_scale_factor = ui_scale
			await frames(s)
			var bounds := app.menu.home_view.get_global_rect()
			for button in app.menu.focusables:
				s.check(bounds.encloses(button.get_global_rect()), "Home buttons fit " + str(resolution) + "/" + str(ui_scale))
	s.root.size = old_size
	s.root.content_scale_factor = old_scale
	var setup := RaceSetup.new()
	setup.opponents = 6
	setup.laps = 1
	await app.start_session(setup, true)
	var hud := app.game.get_node("HUD") as RaceHUD
	var race := app.game.get_node("RaceManager") as RaceManager
	var items := app.game.get_node("Items") as ItemSystem
	var inventory := race.kart.get_node("Inventory") as KartInventory
	race.set_physics_process(false)
	items.set_physics_process(false) # Advance inventory deterministically below.
	race.session.advance(3)
	await frames(s)
	s.check(not hud.testing_visible and not hud.debug_visible and not hud.get_node("Margin").visible, "Player HUD only by default")
	s.check(hud.player_layer.visible and hud.item_slot.state == KartInventory.PresentationState.EMPTY, "Square neutral inventory visible by default")
	s.check(inventory.reveal_duration == 2.0, "Human reveal delay configured once")
	for record in race.competitors:
		if not record.is_player: s.check(record.kart.get_node("Inventory").reveal_duration == 0, "AI item timing unchanged")
	var toggles := ["testing_hud","debug_hud","testing_hud","debug_hud"]
	var states := [[true,false],[true,true],[false,true],[false,false]]
	for index in toggles.size():
		Input.action_press(toggles[index])
		await frames(s, 1)
		Input.action_release(toggles[index])
		await frames(s, 1)
		s.check(hud.testing_visible == states[index][0] and hud.debug_visible == states[index][1], "Independent F2/F3 presentation")
	# Explicitly verify each named action controls only its own layer.
	hud.testing_visible = true
	hud.debug_visible = false
	hud._refresh()
	s.check(hud.get_node("Margin").visible, "Testing telemetry includes player HUD")
	s.check(hud.race_label.text.contains("GATE"), "Testing telemetry retains checkpoint information")
	hud.testing_visible = false
	hud.debug_visible = true
	hud._refresh()
	s.check(not hud.get_node("Margin").visible and hud.player_layer.visible, "Debug independently preserves player HUD")
	hud.debug_visible = false
	for resolution in [Vector2i(960,540),Vector2i(1024,768),Vector2i(1920,1080)]:
		for ui_scale in [0.85,1.0,1.25]:
			s.root.size = resolution
			s.root.content_scale_factor = ui_scale
			await frames(s)
			var bounds := hud.player_layer.get_global_rect()
			for control in [hud.item_slot,hud.timer_box,hud.position_box,hud.minimap]:
				s.check(bounds.encloses(control.get_global_rect()), "Corner HUD fits " + str(resolution) + "/" + str(ui_scale))
			s.check(not hud.item_slot.get_global_rect().intersects(hud.timer_box.get_global_rect()) and not hud.position_box.get_global_rect().intersects(hud.minimap.get_global_rect()), "HUD corners do not overlap")
	s.root.size = old_size
	s.root.content_scale_factor = old_scale
	# Exercise a successful existing loot-box pickup, not a parallel reward source.
	var box: LootBox = items.rows[0].boxes[0]
	box.reset_box()
	inventory.clear()
	s.check(box.try_collect(race.kart), "Existing pickup starts local roulette")
	var reward := inventory.held
	var random_state := items.rng.state
	var count := inventory.collected
	hud.item_slot.refresh()
	s.check(hud.item_slot.state == KartInventory.PresentationState.ROLLING, "Rolling inventory presentation")
	s.check(not items.rows[0].boxes[1].try_collect(race.kart) and inventory.held == reward, "Rolling ownership rejects a second pickup")
	s.check(not items.activate(race.kart, inventory), "Direct activation cannot bypass reveal gate")
	s.check(not inventory.request(true,0.1), "Premature press blocked")
	var remaining := inventory.reveal_remaining
	app.pause_session()
	await frames(s, 10)
	s.near(inventory.reveal_remaining, remaining, "Paused roulette keeps exact remaining time")
	app.resume_session()
	inventory.request(false,0.0)
	inventory.request(false,1.8)
	hud.item_slot.refresh()
	s.check(inventory.is_revealing() and inventory.held == reward, "Reward remains predetermined through deceleration")
	inventory.request(false,0.11)
	hud.item_slot.refresh()
	s.check(hud.item_slot.state == KartInventory.PresentationState.HELD and hud.item_icon.texture == reward.icon, "Reveals exactly the owned item")
	s.check(items.rng.state == random_state and inventory.collected == count, "Roulette never rerolls or duplicates grants")
	s.check(inventory.request(true,0.0) and items.activate(race.kart,inventory), "Fresh post-reveal press consumes through original system")
	hud.item_slot.refresh()
	s.check(hud.item_slot.state == KartInventory.PresentationState.EMPTY and hud.item_icon.texture == null, "Consumption clears icon")
	for definition: ItemDefinition in ItemCatalog.ITEMS:
		inventory.clear()
		inventory.pickup(definition)
		inventory.request(false,2.01)
		hud.item_slot.refresh()
		s.check(hud.item_icon.texture == definition.icon and inventory.held == definition, "Actual item artwork " + definition.display_name)
	inventory.clear()
	inventory.pickup(reward)
	inventory.clear()
	hud.item_slot.refresh()
	s.check(hud.item_icon.texture == null and not inventory.is_revealing(), "Loss/reset cancels obsolete roulette")
	inventory.pickup(reward)
	race.session.race_time = 84.386
	hud._refresh()
	s.check(hud.timer_label.text == "01:24.386" and hud.lap_label.text == "LAP 1 / 1", "HUD reads official time and configured single lap")
	race.session.final_time = 84.386
	race.session._set_state(RaceSession.State.FINISHED)
	hud._process(0.01)
	s.check(not inventory.is_revealing() and hud.timer_label.text == "01:24.386", "Finish cancels roulette and freezes official timer")
	# All registered routes use cached world-coordinate projections and roster identities.
	for definition in TrackRegistry.entries():
		if not definition.available: continue
		var map := CircuitMap.new()
		map.size = Vector2(248,176)
		var route: Curve3D = definition.preview_curve()
		map.configure(route, definition.preview_branches())
		s.check(map.samples.size() > 4 and map._line.size() == map.samples.size(), "Cached actual route " + str(definition.identifier))
		var first := route.sample_baked(0)
		s.near(map.project(Vector2(first.x,first.z)).distance_to(map._line[0]),0,"Consistent minimap projection")
		s.check(map.branch_lines.size() == definition.preview_branches().size(), "All authorized circuit branches represented")
		if definition.identifier == &"figure_8": s.check(not map.elevated.is_empty(), "Raised crossing retains an upper-road band")
		map.free()
	for record in race.competitors:
		s.check(record.primary_colour == record.identity.primary_colour, "Minimap receives centralized roster colour")
		s.check(hud.minimap.marker_position(record).is_finite(), "World-position marker projection")
	app.restart_session()
	await frames(s, 6)
	s.check(app.game.get_node("Kart/Inventory").held == null and app.game.get_node("Kart/Inventory").reveal_remaining == 0, "Restart cancels stale ownership and reveal")
	app.return_home()
	await frames(s)
	s.check(app.game == null and app.menu.home_view != null, "Leaving race disposes HUD and restores showcase")
	app.queue_free()
	await frames(s)
	var report := {"checks":s.checks-start,"failures":s.failures-failed,"manual_acceptance":false}
	FileAccess.open("res://artifacts/v073_interface_tests.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
