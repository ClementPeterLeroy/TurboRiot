extends RefCounted
func frames(s:SceneTree,n:=5)->void:
	for i in n:await s.process_frame
func run(s:SceneTree,captures:=false)->void:
	var first:int=s.checks;var failed:int=s.failures
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.auto_pause_on_focus_loss=false;app.settings.path="res://.godot/v075_shell_menu/settings.cfg";s.root.add_child(app)
	var old_size:=s.root.size;var old_scale:=s.root.content_scale_factor
	var sizes:Array[Vector2i]=[];sizes.assign(AppSettings.RESOLUTIONS)
	for size in sizes:
		for scale in [.85,1.0,1.25]:
			s.root.size=size;s.root.content_scale_factor=scale;app.show_home();await frames(s)
			var home:=app.menu.home_view;var area:=home.get_global_rect()
			s.check(app.menu.focusables.size()==6 and app.menu.focusables.all(func(c:Control)->bool:return area.encloses(c.get_global_rect())),"Six buttons fit "+str(size)+"/"+str(scale))
			s.check(home.version.horizontal_alignment==HORIZONTAL_ALIGNMENT_LEFT and home.version.position.x==home._margin.get_theme_constant("margin_left"),"Version aligns with left footer margin")
			var last:=app.menu.focusables[5].get_global_rect()
			s.check(last.end.y<home.size.y*.83,"Buttons stay above lower decorative/footer area")
			if captures and scale==1 and size in [Vector2i(1280,720),Vector2i(1920,1080)]:
				await RenderingServer.frame_post_draw
				s.root.get_texture().get_image().save_png("res://artifacts/v075_menu_after_%dx%d.png"%[size.x,size.y])
	s.root.size=old_size;s.root.content_scale_factor=old_scale
	var setup:=RaceSetup.new();setup.opponents=1
	await app.start_session(setup,true)
	var race:=app.game.get_node("RaceManager") as RaceManager;race.session.advance(3);race.set_physics_process(false)
	var system:=app.game.get_node("Items") as ItemSystem
	var kart:=race.kart;var other:=race.competitors[1]
	for r in race.competitors:r.kart.set_physics_process(false);r.kart.get_node("Recovery").set_physics_process(false)
	var inventory:=kart.get_node("Inventory") as KartInventory;inventory.reveal_duration=0
	var provider=kart.input_provider
	for item in [ItemCatalog.ITEMS[1],ItemCatalog.ITEMS[2]]:
		inventory.clear();inventory.pickup(item)
		kart.effects.clear();kart.effects.apply(1.35,.55,.24,360)
		Input.action_press("use_item")
		var count:=system.actors.size()
		s.check(not provider.get_command().use_item and inventory.held==item and system.actors.size()==count,"Spin rejects shell without consuming or spawning")
		kart.effects.advance(2);kart.effects.advance(1)
		s.check(not provider.get_command().use_item,"Held rejected press never queues after recovery")
		Input.action_release("use_item");provider.get_command();Input.action_press("use_item")
		s.check(provider.get_command().use_item,"Fresh post-recovery press is immediately responsive")
		Input.action_release("use_item");provider.get_command()
	kart.effects.clear();inventory.clear();inventory.pickup(ItemCatalog.ITEMS[1])
	other.session._set_state(RaceSession.State.RACING);other.kart.driving_enabled=true;other.kart.collision_layer=2
	kart.basis=Basis.IDENTITY;kart.global_position=Vector3(500,1,510);other.kart.global_position=Vector3(500,1,498)
	s.check(system.eligible_target(other.kart,kart),"Active opponent is eligible")
	s.check(system.activate(kart,inventory),"Existing shell launch succeeds")
	var actor:=system.actors.back() as ItemActor
	s.check(actor.target==other.kart and not actor.green_fallback,"Launch locks selected target")
	other.session._set_state(RaceSession.State.FINISHED)
	s.check(not actor.spent and actor.green_fallback and actor.target==null and actor.movement_definition()==ItemCatalog.ITEMS[2],"Finished target switches shared green motion instead of destroying or retargeting")
	inventory.clear();inventory.pickup(ItemCatalog.ITEMS[1]);system.activate(kart,inventory)
	actor=system.actors.back()
	s.check(actor.green_fallback and actor.target==null,"No eligible opponent launches straight green-style fallback")
	var wall:=StaticBody3D.new();var collision:=CollisionShape3D.new();var shape:=BoxShape3D.new()
	shape.size=Vector3(20,5,1);collision.shape=shape;wall.add_child(collision);app.game.add_child(wall);wall.global_position=Vector3(503,1,490)
	var pair:Array[ItemActor]=[]
	for index in [1,2]:
		var projectile:=ItemActor.new();projectile.system=system;projectile.source=kart;projectile.definition=ItemCatalog.ITEMS[index]
		system.add_child(projectile);projectile.set_physics_process(false);projectile.global_position=Vector3(500+(index-1)*6,2,500);pair.append(projectile)
	await s.physics_frame
	for tick in 25:
		for projectile in pair:projectile._physics_process(1.0/60)
		if pair[0].bounces>0 and pair[1].bounces>0:break
	s.check(pair[0].bounces==1 and pair[1].bounces==1 and pair[0].direction.is_equal_approx(pair[1].direction),"Red fallback and green share actual wall reflection")
	s.check(pair[0].global_position.is_equal_approx(pair[1].global_position-Vector3(6,0,0)),"Fallback has identical swept trajectory and speed")
	for projectile in pair:projectile.expire()
	kart.drift.active=true;kart.activate_boost(&"mushroom",1.4,1)
	inventory.clear();inventory.pickup(ItemCatalog.ITEMS[2]);Input.action_press("use_item")
	s.check(provider.get_command().use_item,"Normal shell input remains available while drifting and boosting")
	Input.action_release("use_item");provider.get_command()
	app.return_home();app.queue_free();await frames(s)
	FileAccess.open("res://artifacts/v075_shell_menu_"+("native" if captures else "headless")+".json",FileAccess.WRITE).store_string(JSON.stringify({"checks":s.checks-first,"failures":s.failures-failed},"\t"))
