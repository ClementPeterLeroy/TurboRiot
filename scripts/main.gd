extends Node3D
var managed := false
var _race_audio: AudioDirector
var _music_session: RaceSession

func _enter_tree() -> void:
	if not managed: $Items.external_audio = true

func _ready() -> void:
	if managed: return
	_race_audio = AudioDirector.new()
	add_child(_race_audio)
	_race_audio.bind_race($RaceManager, $Items)
	if not $RaceManager.ai_only:
		var definition := TrackRegistry.get_definition(get_meta("circuit_id",&"reference"))
		_music().bind_session($RaceManager.session,definition.racing_music,definition.final_lap_music)
		_music_session=$RaceManager.session
	$RaceManager.begin_introduction()

func _process(_delta: float) -> void:
	if managed: return
	if Input.is_action_just_pressed("exit_game"):
		set_process(false)
		_race_audio.unbind_race()
		await _music().shutdown()
		get_tree().quit()
	if Input.is_action_just_pressed("reset_kart") and $RaceManager.session.state==RaceSession.State.RACING:
		$Kart/Recovery.recover()
	if Input.is_action_just_pressed("restart_race"):
		$RaceManager.begin_introduction()

func _exit_tree() -> void:
	if is_instance_valid(_race_audio): _race_audio.unbind_race()
	if _music_session:_music().release_session(_music_session)

func _music() -> MusicController:
	return get_node("/root/MusicManager") as MusicController
