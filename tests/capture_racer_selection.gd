extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
 var app := load('res://scenes/app.tscn').instantiate() as TurboApplication
 app.settings.path='res://.godot/racer_capture_settings.cfg';app.auto_pause_on_focus_loss=false;root.add_child(app)
 app.settings.resolution=Vector2i(1920,1080);app.settings.vsync=false;app.settings.apply_display(root)
 app.show_racers()
 for i in 14:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://artifacts/v071_racer_selection_1080.png')
 root.size=Vector2i(960,540)
 for i in 12:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://artifacts/v071_racer_selection_540.png')
 root.size=Vector2i(1920,1080)
 var rng := RandomNumberGenerator.new();rng.seed=7101
 var event := RacerEvent.create(&'rivet',6,rng)
 while not (&'kat' in event.ids and &'baron' in event.ids):event=RacerEvent.create(&'rivet',6,rng)
 await app.start_session(RaceSetup.new(),true,event)
 var race := app.game.get_node('RaceManager') as RaceManager
 for i in 210:await physics_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://artifacts/v071_gameplay.png')
 app.game.get_node('HUD').visible=false
 var camera := Camera3D.new();app.game.add_child(camera)
 var centre := Vector3.ZERO
 for record in race.competitors:centre+=record.kart.global_position/race.competitors.size()
 camera.position=centre+Vector3(10,15,18);camera.look_at(centre);camera.current=true
 var canvas := CanvasLayer.new();app.game.add_child(canvas)
 var panel := PanelContainer.new();panel.position=Vector2(20,20);canvas.add_child(panel)
 var style := StyleBoxFlat.new();style.bg_color=Color(.02,.04,.07,.9);style.content_margin_left=16;style.content_margin_right=16;style.content_margin_top=12;style.content_margin_bottom=12;panel.add_theme_stylebox_override('panel',style)
 var label := Label.new();label.add_theme_font_size_override('font_size',18);label.text='EVENT ROSTER\n'
 for record in race.competitors:label.text+='%s / %s / %s\n'%[record.display_name,record.identity.kart_name,'Player' if record.is_player else 'AI']
 panel.add_child(label)
 for i in 8:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://artifacts/v071_seven_racers.png')
 FileAccess.open('res://artifacts/v071_capture_lineup.json',FileAccess.WRITE).store_string(JSON.stringify({'identities':event.ids,'capture':'actual racing grid with validation-only roster overlay'},'\t'))
 app.return_home();await root.get_node('MusicManager').shutdown();app.queue_free();await process_frame;quit()
