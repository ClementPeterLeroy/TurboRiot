extends SceneTree
var checks := 0
var failures := 0
func _initialize() -> void: run.call_deferred()
func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)
func near(a: float, b: float, message: String, tolerance := 0.0001) -> void:
	check(absf(a-b) <= tolerance,message)
func run() -> void:
	await preload("res://tests/race_interface_tests.gd").new().run(self)
	await root.get_node("MusicManager").shutdown()
	print("Race Interface: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
