class_name PostRaceInput
extends AIInput
## Same pursuit/physics, with no traffic competition, items or validated laps.
func _physics_process(delta: float) -> void:
	var projection:=line.project(kart.global_position,_hint)
	validated_offset=projection.x
	expected_offset=fposmod(projection.x+line.length*0.25,line.length)
	super._physics_process(delta)
	_command.use_item=false
	_command.drift=false
