extends SceneTree
var samples: Dictionary = {}
func _initialize() -> void: run.call_deferred()
func frames(count: int) -> void:
	for i in count: await process_frame
func capture(filename: String) -> void:
	await frames(5)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://artifacts/v073_" + filename + ".png")
func measure(label: String, count := 120) -> void:
	await frames(15)
	var durations: Array[float] = []
	var previous := Time.get_ticks_usec()
	for i in count:
		await process_frame
		var now := Time.get_ticks_usec()
		durations.append((now-previous)/1000.0)
		previous = now
	var sum := 0.0
	for duration in durations: sum += duration
	durations.sort()
	samples[label] = {"frames":count,"mean_ms":sum/count,"p95_ms":durations[floori(count*0.95)],"mean_fps":1000.0/(sum/count)}
func run() -> void:
	var app := load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path = "res://.godot/v073_capture_settings.cfg"
	app.auto_pause_on_focus_loss = false
	root.add_child(app)
	app.settings.resolution = Vector2i(1920,1080)
	app.settings.ui_scale = 1.0
	app.settings.vsync = false
	app.settings.apply_display(root)
	Engine.max_fps = 0
	await frames(25)
	await capture("main_menu_1080")
	await measure("home_one_showcase")
	app.menu.home_view.showcase.image.visible = false
	await measure("home_preview_hidden")
	app.menu.home_view.showcase.image.visible = true
	app.menu.focusables[3].grab_focus()
	await frames(30)
	await capture("main_menu_deep_sea")
	root.size = Vector2i(960,540)
	await capture("main_menu_540")
	root.size = Vector2i(1920,1080)
	var setup := RaceSetup.new()
	setup.opponents = 6
	setup.laps = 3
	var rng := RandomNumberGenerator.new()
	rng.seed = 7300
	await app.start_session(setup, true, RacerEvent.create(&"baron",6,rng))
	var race := app.game.get_node("RaceManager") as RaceManager
	var hud := app.game.get_node("HUD") as RaceHUD
	for i in 230: await physics_frame
	await capture("player_hud_1080")
	await measure("seven_racers_player_hud")
	hud.testing_visible = true
	await capture("testing_hud")
	await measure("seven_racers_testing_hud")
	hud.debug_visible = true
	race.set_debug_visible(true)
	await capture("testing_and_debug")
	await measure("seven_racers_testing_and_debug")
	hud.testing_visible = false
	await capture("debug_only")
	hud.debug_visible = false
	race.set_debug_visible(false)
	var inventory := race.kart.get_node("Inventory") as KartInventory
	inventory.clear()
	inventory.pickup(ItemCatalog.ITEMS[0])
	await capture("roulette_fast")
	while inventory.reveal_remaining > 0.7: await physics_frame
	await capture("roulette_slow")
	while inventory.is_revealing(): await physics_frame
	await capture("item_held")
	root.size = Vector2i(960,540)
	await capture("player_hud_540")
	hud.testing_visible = true
	hud.debug_visible = true
	await capture("overlays_540")
	root.size = Vector2i(1920,1080)
	for id in [&"figure_8", &"yoshi_ds", &"delfino_square_ds"]:
		setup.circuit_id = id
		await app.start_session(setup, true)
		var session: RaceSession = app.game.get_node("RaceManager").session
		session.advance(3.0)
		await frames(12)
		await capture("hud_" + str(id))
	var report := {"resolution":[1920,1080],"vsync":false,"fixed_fps":false,"renderer":RenderingServer.get_video_adapter_name(),"cpu":OS.get_processor_name(),"samples":samples,"limitation":"Sequential native samples; active seven-racer races are not a matched-lap benchmark or a frame-rate guarantee."}
	FileAccess.open("res://artifacts/v073_interface_performance.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	app.return_home()
	await root.get_node("MusicManager").shutdown()
	app.queue_free()
	await frames(6)
	quit()
