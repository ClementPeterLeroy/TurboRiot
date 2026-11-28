extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
 var phase := 'before'
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with('--phase='):phase=arg.get_slice('=',1)
 var app := load('res://scenes/app.tscn').instantiate() as TurboApplication
 app.settings.path='res://.godot/roster_perf_settings.cfg';app.auto_pause_on_focus_loss=false
 root.add_child(app)
 app.settings.resolution=Vector2i(1920,1080);app.settings.vsync=false;app.settings.apply_display(root)
 var setup := RaceSetup.new();setup.laps=3
 await app.start_session(setup)
 var race := app.game.get_node('RaceManager') as RaceManager
 var input := AIInput.new();input.kart=race.kart;input.line=race._driver_line(0);input.profile=RaceManager.PROFILES[2];input.recovery_requested.connect(race._on_ai_recovery.bind(race.competitors[0]));race.kart.add_child(input);race.kart.input_provider=input;race._update_driver_gates(race.competitors[0])
 if '--legacy' in OS.get_cmdline_user_args():
  var legacy_scene := load('res://.godot/legacy_roster_kart.tscn') as PackedScene
  for record in race.competitors:
   var container := legacy_scene.instantiate()
   var visual := container.get_node('Visual')
   container.remove_child(visual);container.free()
   var current := record.kart.get_node('Visual')
   record.kart.remove_child(current);current.free();record.kart.add_child(visual)
   if record.id>0:
    for mesh_name in ['Chassis','Nose']:
     var mesh := visual.get_node(mesh_name) as MeshInstance3D
     var paint := mesh.material_override.duplicate() as StandardMaterial3D
     paint.albedo_color=RaceManager.COLOURS[record.id];mesh.material_override=paint
 app.game.get_node('Items').rng.seed=7102
 race.start_race()
 for i in 240:await physics_frame
 var times: Array[float]=[];var draws: Array[float]=[];var previous := Time.get_ticks_usec()
 var stop := Time.get_ticks_usec()+12000000
 while Time.get_ticks_usec()<stop:
  await process_frame
  var now := Time.get_ticks_usec();times.append((now-previous)/1000.);previous=now
  draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://artifacts/roster_integration_'+phase+'.png')
 times.sort();var mean := 0.;var calls := 0.
 for value in times:mean+=value/times.size()
 for value in draws:calls+=value/draws.size()
 var report := {'phase':phase,'resolution':[1920,1080],'frames':times.size(),'mean_ms':mean,'fps':1000/mean,'p95_ms':times[int(times.size()*.95)],'p99_ms':times[int(times.size()*.99)],'draw_calls':calls,'racers':race.competitors.size(),'duration_s':12,'item_seed':7102,'warmup_physics_ticks':240,'legacy_visuals':'--legacy' in OS.get_cmdline_user_args()}
 FileAccess.open('res://artifacts/roster_integration_perf_'+phase+'.json',FileAccess.WRITE).store_string(JSON.stringify(report,'\t'));print('ROSTER_PERF ',JSON.stringify(report))
 app.return_home();await root.get_node('MusicManager').shutdown();app.queue_free();await process_frame;quit()
