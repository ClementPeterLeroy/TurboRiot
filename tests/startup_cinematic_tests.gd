extends RefCounted
func frames(s: SceneTree,n:=4) -> void:
	for i in n:await s.process_frame
func run(s: SceneTree) -> void:
	var first: int=s.checks;var failed: int=s.failures
	var scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/startup_cinematic_scope.json"))
	var later: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_sequence_scope.json")).approved_code_hashes
	later.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/settings_page_scope.json")).approved_code_hashes,true)
	later.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/contact_corrections_scope.json")).approved_code_hashes,true)
	later.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/shell_menu_scope.json")).approved_code_hashes,true)
	for path in scope.unchanged_runtime:s.check(FileAccess.get_sha256("res://"+path)==later.get(path,scope.unchanged_runtime[path]),"Startup preserves "+path)
	for path in scope.approved_code_hashes:s.check(FileAccess.get_sha256("res://"+path)==later.get(path,scope.approved_code_hashes[path]),"Explicit startup scope "+path)
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://resources/px/intro_turbo_riot.json"))
	s.check(data.frames==190 and data.width==1280 and data.height==720 and data.frame_rate=="24/1","Original dimensions, frame count and rate retained")
	s.check(data.has_audio and absf(data.duration_seconds-7.93)<0.001,"Measured duration and original audio retained")
	s.check(FileAccess.get_sha256(data.source)==data.source_sha256 and FileAccess.get_sha256(data.runtime)==data.runtime_sha256,"Both conversion assets match validated metadata")
	for pos in [0.0,1.0,5.0,5.93]:s.check(StartupCinematic.logo_alpha(pos,7.93)<0.00001,"No early logo at "+str(pos))
	s.check(absf(StartupCinematic.logo_alpha(6.18,7.93)-0.5)<0.00001,"Half-second smooth midpoint uses actual playback")
	for pos in [6.43,7.0,7.93]:s.check(StartupCinematic.logo_alpha(pos,7.93)==1,"Logo stays fully visible until end")
	var music:=s.root.get_node("MusicManager") as MusicController
	for kind in ["missing","invalid","stalled"]:
		StartupCinematic.consumed_in_session=false
		music.stop_all()
		var flow:=load("res://scenes/ui/startup_cinematic.tscn").instantiate() as StartupCinematic
		flow.settings.path="res://.godot/v075_startup/failure_settings.cfg"
		if kind=="missing":flow.video_path="res://.godot/v075_startup/not_present.ogv"
		if kind=="invalid":flow.video_path="res://resources/default_kart.tres"
		s.root.add_child(flow)
		if kind=="stalled":
			flow.video.paused=true
			flow._last_progress_msec=Time.get_ticks_msec()-3100
		var retained:={"app":null,"failure":"","stream_released":false}
		flow.menu_revealed.connect(func(value: TurboApplication)->void:
			retained.app=value;retained.failure=flow.failure_reason
			retained.stream_released=flow.video.stream==null)
		for i in 150:
			await s.process_frame
			if not is_instance_valid(flow):break
		s.check(not is_instance_valid(flow),kind+" video cannot block startup")
		s.check(not str(retained.failure).is_empty() and retained.stream_released,kind+" reports failure and retires stream")
		var app:=retained.app as TurboApplication
		s.check(is_instance_valid(app) and app.screen=="home" and app.game==null,kind+" safely reaches existing menu")
		if is_instance_valid(app):app.queue_free()
		await frames(s)
	StartupCinematic.consumed_in_session=false
	FileAccess.open("res://artifacts/v075_startup_headless.json",FileAccess.WRITE).store_string(JSON.stringify({"checks":s.checks-first,"failures":s.failures-failed},"\t"))
