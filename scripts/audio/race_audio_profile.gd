class_name RaceAudioProfile
extends Resource
## Presentation assets/tuning only; no gameplay parameters.
@export var collision: AudioStream
@export var spinout: AudioStream
@export var respawn: AudioStream
@export var shell_launch: AudioStream
@export var shell_flight: AudioStreamWAV
@export var shell_hit: AudioStream
@export var banana_deploy: AudioStream
@export var banana_hit: AudioStream
@export var mushroom: AudioStream
@export var flight_loop_begin := 6649
@export var flight_loop_end := 82524
@export var flight_gain_db := -18.0
@export var impact_gain_db := -9.0
@export var spinout_gain_db := -14.0
@export var respawn_gain_db := -11.0
@export var boost_gain_db := -12.0

func issues() -> PackedStringArray:
	var result := PackedStringArray()
	for key in ["collision","spinout","respawn","shell_launch","shell_flight","shell_hit","banana_deploy","banana_hit","mushroom"]:
		if get(key) == null: result.append("Missing race audio recording: " + key)
	if shell_flight and (flight_loop_begin < 0 or flight_loop_end <= flight_loop_begin or flight_loop_end > roundi(shell_flight.get_length()*shell_flight.mix_rate)):
		result.append("Shell flight loop must stay within its source recording.")
	return result
