class_name RaceDayConfig
extends Resource
## Shared presentation timing only; never changes handling or competition rules.
@export_range(0.1,15.0) var flyover_seconds := 5.0
@export_range(0.0,10.0) var settling_seconds := 2.0
@export var confirmation: AudioStream
@export var fanfare: AudioStream
@export var countdown: AudioStream
@export var post_race_profile: AIDriverProfile
