extends SceneTree
var checks := 0
var failures := 0
func _initialize() -> void:run.call_deferred()
func check(ok: bool,message: String) -> void:
 checks+=1
 if not ok:failures+=1;push_error(message)
func run() -> void:
 await load('res://tests/racer_selection_tests.gd').new().run(self)
 print('RACER_SELECTION ',checks,' checks ',failures,' failures')
 await root.get_node('MusicManager').shutdown();quit(1 if failures else 0)
