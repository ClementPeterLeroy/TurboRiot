extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
 var workshop = load('res://scenes/roster/kart_collection.tscn').instantiate();root.add_child(workshop);workshop.set_process_unhandled_input(false)
 for i in 12:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://artifacts/eight_kart_all.png')
 for i in workshop.presentations.size():
  workshop.select(i)
  for view in [{'name':'front','angle':PI},{'name':'rear','angle':0.},{'name':'side','angle':PI/2},{'name':'seated','angle':.65}]:
   workshop.angle=view.angle;workshop.elevation=.45;workshop.distance=3.8
   for frame in 5:await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png('res://artifacts/eight_kart_'+str(workshop.presentations[i].name)+'_'+view.name+'.png')
  workshop.presentations[i].driver.visible=false
  for frame in 4:await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png('res://artifacts/eight_kart_'+str(workshop.presentations[i].name)+'_empty.png')
  workshop.presentations[i].driver.visible=true
 workshop.queue_free();await root.get_node('MusicManager').shutdown();quit()
