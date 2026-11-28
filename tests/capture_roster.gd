extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
 var scene = load('res://scenes/roster/asset_preview.tscn').instantiate()
 root.add_child(scene)
 for i in 15:await process_frame
 for view in [{'name':'front','angle':PI},{'name':'rear','angle':0.},{'name':'side','angle':PI/2},{'name':'seated','angle':.65}]:
  scene.angle=view.angle
  for i in 5:await process_frame
  await RenderingServer.frame_post_draw
  get_root().get_texture().get_image().save_png('res://artifacts/roster_'+view.name+'.png')
 scene.queue_free()
 await root.get_node('MusicManager').shutdown()
 quit()

