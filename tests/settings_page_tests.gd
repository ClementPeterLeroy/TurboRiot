extends RefCounted
func frames(s: SceneTree,n:=4) -> void:
	for i in n:await s.process_frame
func run(s: SceneTree,captures:=false) -> void:
	var start: int=s.checks;var failed: int=s.failures
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path="res://.godot/v075_settings/settings_test.cfg";app.auto_pause_on_focus_loss=false
	s.root.add_child(app)
	var original_size:=s.root.size;var original_scale:=s.root.content_scale_factor
	var sizes: Array[Vector2i]=[Vector2i(1920,1080),Vector2i(1600,900),Vector2i(1280,720),Vector2i(960,540),Vector2i(1024,768)]
	for size in sizes:
		for scale in [0.85,1.0,1.25]:
			s.root.size=size;s.root.content_scale_factor=scale
			app.show_settings("home");await frames(s)
			var view:=app.menu.settings_view
			var page:=view.get_global_rect()
			var fit:=true
			for control in view.focusables:fit=fit and page.encloses(control.get_global_rect())
			s.check(fit,"Every settings control fits "+str(size)+"/"+str(scale))
			s.check(is_equal_approx(view.panels[0].size.x,view.panels[1].size.x) and not view.panels[0].get_global_rect().intersects(view.panels[1].get_global_rect()),"Equal nonoverlapping columns")
			s.check(view.find_children("*","ScrollContainer",true,false).all(func(c:Node)->bool:return c.get_window()!=view.get_window()),"No scrolling in settings component")
			if captures and scale==1 and size in [Vector2i(1920,1080),Vector2i(960,540)]:
				await RenderingServer.frame_post_draw
				s.root.get_texture().get_image().save_png("res://artifacts/v075_settings_%dx%d.png"%[size.x,size.y])
	s.root.size=original_size;s.root.content_scale_factor=original_scale
	app.show_settings("home");await frames(s)
	var view:=app.menu.settings_view
	view.volumes.Music.value=0.23;view.mutes.Music.button_pressed=true
	s.check(app._draft.volumes.Music==0.23 and app._draft.muted.Music and not app._draft.muted.Master,"Mute preserves slider and channel independence")
	s.check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")),"Music preview uses existing bus")
	view.mutes.Music.button_pressed=false
	s.check(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))),0.23),"Unmute restores selected volume")
	app.close_settings();s.check(app.screen=="settings" and app._discard_dialog.visible,"Dirty Back asks before leaving")
	app._discard_dialog.hide();app._discard_dialog.canceled.emit();s.check(app.screen=="settings","Cancel discard retains editor")
	app._discard_dialog.confirmed.emit();await frames(s)
	s.check(app.screen=="home" and not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")),"Discard restores saved audio and returns")
	app.show_settings("home");app.menu.settings_view.volumes.Effects.value=0.41
	app.apply_settings()
	var restored:=AppSettings.new();restored.path=app.settings.path;restored.load_settings()
	s.check(app.screen=="settings" and restored.volumes.Effects==0.41,"Apply persists through existing save and stays on page")
	app.menu.settings_view.display_mode.select(1);app._draft.fullscreen=not app.settings.fullscreen
	app.apply_settings()
	s.check(app._pending_display and app._display_timer.time_left>9,"Display preview starts ten-second safety timer")
	if captures:await s.create_timer(10.2).timeout
	else:app._display_timer.timeout.emit()
	await frames(s)
	s.check(not app._pending_display and app._draft.fullscreen==app.settings.fullscreen,"Timeout restores working display without persisting preview")
	app._draft.resolution=Vector2i(1600,900) if app.settings.resolution!=Vector2i(1600,900) else Vector2i(1280,720)
	var desired:=app._draft.resolution
	app.apply_settings();app._display_dialog.confirmed.emit();app._display_dialog.hide()
	restored.load_settings()
	s.check(restored.resolution==desired and not app._pending_display,"Keep confirms and saves display settings")
	app.settings.fullscreen=false;app.settings.resolution=original_size;app.settings.ui_scale=original_scale;app.settings.apply_display(s.root)
	app.settings.apply_audio();app.queue_free();await frames(s,6)
	FileAccess.open("res://artifacts/v075_settings_"+("native" if captures else "headless")+".json",FileAccess.WRITE).store_string(JSON.stringify({"checks":s.checks-start,"failures":s.failures-failed},"\t"))
