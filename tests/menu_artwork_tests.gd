extends RefCounted
func frames(s: SceneTree,n:=5) -> void:
	for i in n:await s.process_frame
func run(s: SceneTree,captures:=false) -> void:
	var initial: int=s.checks;var failed: int=s.failures
	var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_day_menu_scope.json"))
	var attack_scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/collision_attack_scope.json")).approved_code_hashes
	attack_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/startup_cinematic_scope.json")).approved_code_hashes,true)
	attack_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_sequence_scope.json")).approved_code_hashes,true)
	attack_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/settings_page_scope.json")).approved_code_hashes,true)
	attack_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/contact_corrections_scope.json")).approved_code_hashes,true)
	attack_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/shell_menu_scope.json")).approved_code_hashes,true)
	for path in fixture.unchanged_runtime:s.check(FileAccess.get_sha256("res://"+path)==attack_scope.get(path,fixture.unchanged_runtime[path]),"Menu task preserves "+path)
	for path in fixture.approved_code_hashes:s.check(FileAccess.get_sha256("res://"+path)==attack_scope.get(path,fixture.approved_code_hashes[path]),"Explicit menu/version scope "+path)
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path="res://.godot/v075_menu/settings.cfg";app.auto_pause_on_focus_loss=false;s.root.add_child(app)
	var old_size:=s.root.size;var old_scale:=s.root.content_scale_factor
	var music:=s.root.get_node("MusicManager") as MusicController
	await frames(s,20)
	var starts: int=music.starts[&"menu"]
	var metrics: Array[Dictionary]=[]
	var resolutions: Array[Vector2i]=[Vector2i(1920,1080),Vector2i(1600,900),Vector2i(1280,720),Vector2i(960,540),Vector2i(1024,768)]
	for resolution in resolutions:
		for scale in [0.85,1.0,1.25]:
			s.root.size=resolution;s.root.content_scale_factor=scale
			app.show_home();await frames(s)
			var home:=app.menu.home_view
			s.check(home.background.texture==MenuArtwork.HOME and home.background.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_COVERED,"Actual aspect-covered home artwork "+str(resolution)+"/"+str(scale))
			s.check(home.background.modulate==Color.WHITE and home.background.mouse_filter==Control.MOUSE_FILTER_IGNORE,"Home artwork appearance/input preserved")
			var page:=home.get_global_rect()
			for button in app.menu.focusables:s.check(page.encloses(button.get_global_rect()),"Existing home button fits "+str(resolution)+"/"+str(scale))
			s.check(app.menu.focusables.size()==6 and home.showcase.CATALOG.entries.size()==6,"Six original destinations/showcases retained")
			if captures and resolution==Vector2i(1920,1080) and scale==1.0:
				await RenderingServer.frame_post_draw
				s.root.get_texture().get_image().save_png("res://artifacts/v075_home_1920x1080.png")
			# Use the actual Credits button callback, preserving the existing navigation route.
			(app.menu.focusables[4] as Button).pressed.emit();await frames(s)
			var view:=app.menu.credits_view
			s.check(app.screen=="credits" and is_instance_valid(view),"Existing Credits destination opens focused layout")
			s.check(view.background.texture==MenuArtwork.CREDITS and view.background.texture!=MenuArtwork.HOME,"Credits use their distinct supplied image")
			s.check(view.creation_text.text==fixture.creation_text and view.software_text.text==fixture.software_text,"Every supplied credit entry/word preserved")
			s.check(view.creation_heading.text=="Creation" and view.software_heading.text=="Third-Party Software","Original section categories preserved")
			page=view.get_global_rect()
			for box in [view.creation,view.software]:s.check(page.encloses(box.get_global_rect()),"Both credit columns fit "+str(resolution)+"/"+str(scale))
			s.check(not view.creation.get_global_rect().intersects(view.software.get_global_rect()),"Two distinct balanced credit columns")
			for body in [view.creation_text,view.software_text]:
				s.check(body.paragraphs.all(func(p:RichTextLabel)->bool:return not p.scroll_active) and body.get_content_height()<=body.size.y+1,"Full unscrolled credits fit "+str(resolution)+"/"+str(scale)+" content="+str(body.get_content_height())+" available="+str(body.size.y))
				s.check(body.get_theme_font_size("normal_font_size")>=16,"Comfortable base type without wholesale text shrinking")
				var displayed: PackedStringArray=[]
				for paragraph in body.paragraphs:
					displayed.append(paragraph.text)
					s.check(body.get_global_rect().encloses(paragraph.get_global_rect()),"Every rendered credit paragraph fits its column")
				s.check("\n\n".join(displayed)==body.text,"Rendered paragraphs preserve all original content")
			s.check(app.menu.focusables.size()==1 and s.root.gui_get_focus_owner()==app.menu.focusables[0],"Existing Back button has visible keyboard/controller focus")
			s.check(page.encloses(app.menu.focusables[0].get_global_rect()) and not view.columns.get_global_rect().intersects(app.menu.focusables[0].get_global_rect()),"Back button fits outside credits content")
			metrics.append({"resolution":str(resolution),"ui_scale":scale,"logical_page":str(view.size),"creation_height":view.creation_text.get_content_height(),"creation_available":view.creation_text.size.y,"software_height":view.software_text.get_content_height(),"software_available":view.software_text.size.y,"font_size":view.software_text.get_theme_font_size("normal_font_size")})
			if captures and scale==1.0 and resolution in [Vector2i(1920,1080),Vector2i(1280,720)]:
				await RenderingServer.frame_post_draw
				s.root.get_texture().get_image().save_png("res://artifacts/v075_credits_%dx%d.png"%[resolution.x,resolution.y])
			(app.menu.focusables[0] as Button).pressed.emit();await frames(s)
			s.check(app.screen=="home" and app.menu.credits_view==null,"Existing Back callback returns and disposes credit page")
	if captures:
		app.settings.fullscreen=true;app.settings.apply_display(s.root)
		app.show_credits();await frames(s,8)
		s.check(s.root.mode==Window.MODE_FULLSCREEN,"Existing fullscreen display setting applies")
		for body in [app.menu.credits_view.creation_text,app.menu.credits_view.software_text]:
			s.check(body.get_content_height()<=body.size.y+1,"Both full credits columns fit native fullscreen")
		app.settings.fullscreen=false;app.settings.apply_display(s.root);await frames(s)
	s.check(int(music.starts[&"menu"])==starts,"Background/credits navigation never restarts menu music")
	s.check("resources/credit.txt" in FileAccess.get_file_as_string("res://export_presets.cfg"),"Plain-text credits are explicitly included in export")
	s.check(ProjectVersion.display()=="v0.7.5 - Race Day","Current authorized version title")
	FileAccess.open("res://artifacts/v075_menu_"+("native" if captures else "headless")+".json",FileAccess.WRITE).store_string(JSON.stringify({"checks":s.checks-initial,"failures":s.failures-failed,"metrics":metrics},"\t"))
	app.queue_free();await frames(s,3)
	s.root.size=old_size;s.root.content_scale_factor=old_scale
