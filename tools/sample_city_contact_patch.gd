extends SceneTree
## Offline migration sampler. Never runs during normal gameplay.
const ENVIRONMENT := "res://scenes/environment/city_square/environment.tscn"
func _initialize()->void:run.call_deferred()
func run()->void:
	# Preserve the original embedded authoring collision as the bake input,
	# rather than recursively sampling the already repaired collision.
	var text:=FileAccess.get_file_as_string(ENVIRONMENT)
	var marker:="[sub_resource type=\"ConcavePolygonShape3D\" id=\"ConcavePolygonShape3D_wnpdu\"]"
	assert(text.contains(marker),"Regenerate the original native collider from the authored road before rebaking if its source resource was removed.")
	var source:=text.get_slice(marker,1).get_slice("[sub_resource",0)
	var numbers:=source.get_slice("PackedVector3Array(",1).get_slice(")",0).split(",")
	var faces:=PackedVector3Array()
	for i in range(0,numbers.size(),3):faces.append(Vector3(numbers[i].to_float(),numbers[i+1].to_float(),numbers[i+2].to_float()))
	var world:=TrackRegistry.get_definition(&"delfino_square_ds").instantiate_race()
	world.managed=true;world.get_node("RaceManager").opponent_count=0;world.get_node("Items").enabled=false
	root.add_child(world)
	var body:=world.get_node("Track/Ground/PavedStreetsCollision") as StaticBody3D
	var patch:=body.get_node_or_null("GardenAvenueContact") as CollisionShape3D
	if patch:patch.disabled=true
	var original:=ConcavePolygonShape3D.new();original.set_faces(faces)
	(body.get_child(0) as CollisionShape3D).shape=original
	for i in 2:await physics_frame
	var values:Array=[];var width:=143;var depth:=129;var step:=.5
	for z in depth:
		for x in width:
			var at:=Vector3(-146+x*step,20,80+z*step)
			var hit:=world.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at,at-Vector3.UP*25,1))
			values.append(float(hit.position.y) if not hit.is_empty() and hit.collider==body else null)
	var maximum_error:=0.0
	var valid_cells:Array=[]
	var retained_error:=0.0
	for z in range(depth-1):
		for x in range(width-1):
			var ids:=[z*width+x,z*width+x+1,(z+1)*width+x+1,(z+1)*width+x]
			if not ids.all(func(i:int)->bool:return values[i]!=null):
				valid_cells.append(false);continue
			var at:=Vector3(-146+(x+.5)*step,20,80+(z+.5)*step)
			var hit:=world.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at,at-Vector3.UP*25,1))
			if not hit.is_empty() and hit.collider==body:
				var error:=absf(float(hit.position.y)-(float(values[ids[0]])+float(values[ids[2]]))*.5)
				maximum_error=maxf(maximum_error,error)
				valid_cells.append(error<0.005)
				if error<0.005:retained_error=maxf(retained_error,error)
			else:valid_cells.append(false)
	var raw:Array=[]
	for v in faces:raw.append([v.x,v.y,v.z])
	FileAccess.open("res://.godot/v075_contacts/bake_input.json",FileAccess.WRITE).store_string(JSON.stringify({"faces":raw,"heights":values,"width":width,"depth":depth,"step":step,"x0":-146,"z0":80,"maximum_center_height_error":maximum_error,"maximum_retained_center_height_error":retained_error,"valid_cells":valid_cells}))
	print("CITY_CONTACT_SAMPLE maximum center height error: ",maximum_error)
	world.queue_free();await process_frame
	quit()
