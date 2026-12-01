extends SceneTree
var checks:=0
var failures:=0
func _initialize()->void:run.call_deferred()
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(label)
func run()->void:
	await preload("res://tests/contact_corrections_tests.gd").new().run(self)
	await preload("res://tests/city_contact_tests.gd").new().run(self)
	await root.get_node("MusicManager").shutdown()
	print("Contact corrections: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
