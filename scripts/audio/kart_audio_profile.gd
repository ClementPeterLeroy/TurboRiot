class_name KartAudioProfile
extends Resource
## Read-only recording references and presentation tuning, never handling/RPM state.
@export var engine: AudioStreamWAV
@export var sliding: AudioStreamWAV
@export var ignition: AudioStream
@export var release: AudioStream
@export var sparkles: Array[AudioStream] = []
@export var engine_loop_begin := 4809
@export var engine_loop_end := 474293
@export var sliding_loop_begin := 5059
@export var sliding_loop_end := 234522
@export var idle_pitch := 0.9
@export var speed_pitch_range := 0.28
@export var throttle_pitch_range := 0.035
@export var acceleration_pitch_range := 0.02
@export var boost_pitch_range := 0.045
@export var pitch_response := 5.5
@export var gain_response := 8.0
@export var idle_gain_db := -21.0
@export var cruising_gain_db := -14.0
@export var boost_gain_db := 1.25
@export var boost_accent_seconds := 0.35
@export var sliding_gain_db := -17.5
@export var sliding_response := 28.0
@export var ignition_gain_db := -3.0
@export var ignition_start_seconds := 0.0093 # Skip quiet lead-in, near a stereo zero crossing.
@export var release_gain_db := -5.0
@export var sparkle_gain_db := -7.0
@export var sparkle_intervals := Vector4(0.4, 0.25, 0.18, 0.14)

func issues() -> PackedStringArray:
	var result := PackedStringArray()
	if not engine or not sliding: result.append("Engine and sliding WAV recordings are required.")
	if not ignition or not release: result.append("Drift ignition and release recordings are required.")
	if sparkles.size() != 3 or sparkles.has(null): result.append("Exactly three sparkle recordings are required.")
	for pair in [[engine, engine_loop_begin, engine_loop_end], [sliding, sliding_loop_begin, sliding_loop_end]]:
		var stream := pair[0] as AudioStreamWAV
		if stream and (pair[1] < 0 or pair[2] <= pair[1] or pair[2] > roundi(stream.get_length() * stream.mix_rate)):
			result.append("Loop bounds must lie within the original recording.")
	if minf(minf(sparkle_intervals.x, sparkle_intervals.y), minf(sparkle_intervals.z, sparkle_intervals.w)) <= 0:
		result.append("Sparkle intervals must be positive.")
	return result
