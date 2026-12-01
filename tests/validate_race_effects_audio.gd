extends SceneTree
var checks:=0
var failures:=0
func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures+=1;push_error("FAIL: "+label)
func run() -> void:
	await preload("res://tests/race_effects_audio_tests.gd").new().run(self)
	await root.get_node("MusicManager").shutdown()
	print("Consolidated audio: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
