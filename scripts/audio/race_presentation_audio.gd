class_name RacePresentationAudio
extends Node
## Dedicated bounded transports owned by AudioDirector, never by scene loading.
var config: RaceDayConfig = preload("res://resources/race_day.tres")
var race: RaceManager
var confirmation:=AudioStreamPlayer.new()
var fanfare:=AudioStreamPlayer.new()
var countdown:=AudioStreamPlayer.new()
var counts:={"confirmation":0,"fanfare":0,"countdown":0}
func _ready() -> void:
	for player in [confirmation,fanfare,countdown]:
		player.bus=&"Effects";player.volume_db=-5;add_child(player)
func _play(player: AudioStreamPlayer,stream: AudioStream,key: String) -> void:
	if stream==null:return
	player.stream=stream
	counts[key]+=1
	player.play()
func confirm_race() -> void:
	if not confirmation.playing:_play(confirmation,config.confirmation,"confirmation")
func bind(value: RaceManager) -> void:
	unbind()
	race=value;config=race.presentation
	race.introduction_started.connect(_introduction)
	race.countdown_started.connect(_countdown)
func _introduction() -> void:
	countdown.stop();fanfare.stop()
	_play(fanfare,config.fanfare,"fanfare")
func _countdown() -> void:
	# The authoritative grid clock has already allowed the full fanfare tail.
	fanfare.stop()
	_play(countdown,config.countdown,"countdown")
func pause_audio(value: bool) -> void:
	for player in [confirmation,fanfare,countdown]:player.stream_paused=value
func unbind() -> void:
	if is_instance_valid(race):
		if race.introduction_started.is_connected(_introduction):race.introduction_started.disconnect(_introduction)
		if race.countdown_started.is_connected(_countdown):race.countdown_started.disconnect(_countdown)
	race=null
	# Confirmation deliberately survives loading/rebinding.
	for player in [fanfare,countdown]:
		player.stop();player.stream=null;player.stream_paused=false
func _exit_tree() -> void:
	unbind()
	for player in [confirmation,fanfare,countdown]:player.stop();player.stream=null
