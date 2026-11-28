extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
 root.size=Vector2i(512,320)
 var world := Node3D.new();root.add_child(world)
 var env := WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color('#14293e');env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.environment.ambient_light_color=Color.WHITE;env.environment.ambient_light_energy=.65;world.add_child(env)
 var sun := DirectionalLight3D.new();sun.rotation_degrees=Vector3(-45,-35,0);sun.light_energy=1.3;world.add_child(sun)
 var camera := Camera3D.new();camera.position=Vector3(2,1.6,-2.8);camera.look_at_from_position(camera.position,Vector3(0,.22,0));camera.fov=48;world.add_child(camera);camera.current=true
 var ids := PackedStringArray()
 for argument in OS.get_cmdline_user_args():
  if argument.begins_with('--ids='):ids=argument.get_slice('=',1).split(',')
 for entry in RacerRegistry.entries():
  if not ids.is_empty() and str(entry.id) not in ids:continue
  if entry.kart==null:continue
  var model := entry.kart.scene.instantiate();world.add_child(model)
  for i in 8:await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png('res://assets/ui/racers/'+str(entry.id)+'.png')
  model.free()
 if not ids.is_empty():
  world.free();await root.get_node("MusicManager").shutdown();quit();return
 var placeholder := RacerRegistry.fallback_kart().scene.instantiate();world.add_child(placeholder)
 for i in 8:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://assets/ui/racers/temporary.png')
 world.free();await root.get_node('MusicManager').shutdown();quit()
