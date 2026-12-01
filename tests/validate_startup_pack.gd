extends SceneTree
## Run from an isolated directory against --main-pack, not the source project.
var checks:=0
var failures:=0
func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func run() -> void:
	Engine.max_fps=120
	check(not FileAccess.file_exists("res://resources/px/intro_turbo_riot.mp4"),"Source MP4 excluded from exported pack")
	check(ResourceLoader.exists("res://resources/px/intro_turbo_riot.ogv"),"Native OGV included")
	check(FileAccess.file_exists("res://resources/px/intro_turbo_riot.json"),"Duration metadata included")
	check(FileAccess.file_exists("res://resources/credit.txt"),"Existing plain-text credits retained")
	check(str(ProjectSettings.get_setting("application/run/main_scene"))=="res://scenes/ui/startup_cinematic.tscn","Export starts with cinematic")
	var flow:=load("res://scenes/ui/startup_cinematic.tscn").instantiate() as StartupCinematic
	root.add_child(flow);current_scene=flow
	check(flow.video.is_playing(),"Pack video plays without source-folder fallback")
	var saved:={"app":null,"finished":false,"failure":""}
	flow.menu_revealed.connect(func(value:TurboApplication)->void:
		saved.app=value;saved.finished=flow.finished_signal_seen;saved.failure=flow.failure_reason)
	var deadline:=Time.get_ticks_msec()+15000
	while is_instance_valid(flow) and Time.get_ticks_msec()<deadline:await process_frame
	check(not is_instance_valid(flow) and saved.finished and saved.failure=="","Actual packed movie finishes and releases normally")
	var app:=saved.app as TurboApplication
	check(is_instance_valid(app) and app.screen=="home","Pack reaches existing home menu")
	check(root.get_node("MusicManager").menu_player.playing,"Pack menu music starts")
	if is_instance_valid(app):app.queue_free()
	await root.get_node("MusicManager").shutdown()
	for i in 4:await process_frame
	print("Startup pack: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
