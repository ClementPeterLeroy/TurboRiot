extends RefCounted
func frames(s:SceneTree,n:=5) -> void:
	for i in n:await s.physics_frame
func run(s:SceneTree) -> void:
	var first:int=s.checks;var failed:int=s.failures
	var world:=TrackRegistry.get_definition(&"reference").instantiate_race()
	world.managed=true;world.get_node("RaceManager").opponent_count=1
	s.root.add_child(world)
	var race:=world.get_node("RaceManager") as RaceManager
	race.start_race();race.session.advance(3);race.set_physics_process(false)
	var system:=world.get_node("Items") as ItemSystem
	var box:=system.rows[0].boxes[0] as LootBox
	var awards:=[0]
	system.box_collected.connect(func(_kart:KartController,_at:Vector3)->void:awards[0]+=1)
	for record in race.competitors:
		record.kart.set_physics_process(false);record.kart.get_node("Recovery").set_physics_process(false)
		if record.kart.input_provider is AIInput:record.kart.input_provider.set_physics_process(false)
		record.kart.global_position=box.global_position+Vector3(20,1,0)
	await frames(s)
	for record in race.competitors:
		var kart:=record.kart;var inventory:=kart.get_node("Inventory") as KartInventory
		box.reset_box();inventory.clear();var before:int=awards[0]
		kart.global_position=box.global_position;await frames(s)
		s.check(awards[0]==before+1 and inventory.held!=null,"Stationary initial overlap awards once to "+record.display_name)
		inventory.clear();await frames(s,310)
		s.check(box.available and awards[0]==before+1,"Respawn preserves contact latch without duplicate stationary awards")
		kart.global_position+=Vector3.RIGHT*20;await frames(s)
		box.reset_box();inventory.pickup(ItemCatalog.ITEMS[0]);kart.global_position=box.global_position
		await frames(s)
		s.check(box.available and awards[0]==before+1,"Full inventory cannot consume the box")
		inventory.clear();await frames(s)
		s.check(awards[0]==before+2 and not box.available,"Rejected stationary overlap becomes eligible when inventory is empty")
		kart.global_position+=Vector3.RIGHT*20;inventory.clear();await frames(s)
	box.reset_box();var before:int=awards[0]
	for record in race.competitors:record.kart.global_position=box.global_position
	await frames(s)
	s.check(awards[0]==before+1,"Simultaneous human/AI overlap awards exactly one inventory")
	s.check(not box._visual.visible and box.remaining>4.5,"Successful overlap retains existing destruction feedback/respawn timer")
	world.queue_free();await frames(s)
	FileAccess.open("res://artifacts/v075_contacts_items.json",FileAccess.WRITE).store_string(JSON.stringify({"checks":s.checks-first,"failures":s.failures-failed},"\t"))
