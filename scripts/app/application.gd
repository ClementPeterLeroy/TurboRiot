class_name TurboApplication
extends Node
const MENU := preload("res://scenes/ui/alpha_menu.tscn")
var settings := AppSettings.new()
var prepared_settings: AppSettings
var setup := RaceSetup.new()
var quick_setup := RaceSetup.new()
var trial_setup := RaceSetup.new()
var audio := AudioDirector.new()
var menu: AlphaMenu
var game: Node3D
var screen := "home"
var transitioning := false
var auto_pause_on_focus_loss := true
var _world := Node.new()
var _generation := 0
var _settings_back := "home"
var _draft: AppSettings
var _controller_ids: Array[int] = []
var _circuit_mode := RaceSetup.Mode.QUICK_RACE
var _music_session: RaceSession

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	get_window().min_size = Vector2i(960, 540)
	add_child(audio)
	if prepared_settings != null:
		settings = prepared_settings
	else:
		settings.load_settings()
		settings.apply_audio()
		settings.apply_display(get_window())
	add_child(_world)
	var canvas := CanvasLayer.new()
	canvas.layer = 10
	add_child(canvas)
	menu = MENU.instantiate()
	canvas.add_child(menu)
	menu.cue_requested.connect(audio.play)
	_bind_pause()
	Input.joy_connection_changed.connect(_on_controller_connection)
	show_home()

func _bind_pause() -> void:
	for pair in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var navigation := InputEventJoypadButton.new()
		navigation.device = -1
		navigation.button_index = pair[1]
		if not InputMap.action_has_event(pair[0], navigation): InputMap.action_add_event(pair[0], navigation)
	for pair in [["ui_left", JOY_BUTTON_DPAD_LEFT], ["ui_right", JOY_BUTTON_DPAD_RIGHT], ["ui_up", JOY_BUTTON_DPAD_UP], ["ui_down", JOY_BUTTON_DPAD_DOWN]]:
		var direction := InputEventJoypadButton.new()
		direction.device = -1
		direction.button_index = pair[1]
		if not InputMap.action_has_event(pair[0], direction): InputMap.action_add_event(pair[0], direction)
	for pair in [["ui_left", JOY_AXIS_LEFT_X, -1.0], ["ui_right", JOY_AXIS_LEFT_X, 1.0], ["ui_up", JOY_AXIS_LEFT_Y, -1.0], ["ui_down", JOY_AXIS_LEFT_Y, 1.0]]:
		var stick := InputEventJoypadMotion.new()
		stick.device = -1
		stick.axis = pair[1]
		stick.axis_value = pair[2]
		if not InputMap.action_has_event(pair[0], stick): InputMap.action_add_event(pair[0], stick)
	if InputMap.has_action("pause_race"): return
	InputMap.add_action("pause_race")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_ESCAPE
	InputMap.action_add_event("pause_race", key)
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_START
	InputMap.action_add_event("pause_race", pad)

func show_home() -> void:
	_music().play_menu()
	screen = "home"
	menu.page("TURBO RIOT", "v%s  /  %s" % [ProjectSettings.get_setting("application/config/version"),RacerRegistry.get_racer(settings.selected_character).display_name])
	menu.show_home()
	menu.button("Quick Race", func() -> void: show_configuration(RaceSetup.Mode.QUICK_RACE))
	menu.button("Time Trial", func() -> void: show_configuration(RaceSetup.Mode.TIME_TRIAL))
	menu.button("Choose Racer", show_racers)
	menu.button("Settings", func() -> void: show_settings("home"))
	menu.button("Credits", show_credits)
	menu.button("Exit Game", quit_game)
	menu.finish()

func show_configuration(mode: RaceSetup.Mode) -> void:
	screen = "config"
	var draft := quick_setup.validated() if mode == RaceSetup.Mode.QUICK_RACE else trial_setup.validated()
	draft.mode = mode
	menu.page("TIME TRIAL" if mode == RaceSetup.Mode.TIME_TRIAL else "QUICK RACE", "Single player / Race configuration")
	var opponents: OptionButton
	var difficulty: OptionButton
	if mode == RaceSetup.Mode.QUICK_RACE:
		opponents = menu.option("AI opponents", [0, 1, 2, 3, 4, 5, 6], draft.opponents)
		difficulty = menu.option("AI difficulty", ["Casual", "Standard", "Challenging"], draft.difficulty)
	else: menu.text("No AI or competitive items. Complete ordered laps against the clock.")
	var lap_options: Array = []
	for count in range(1, 21): lap_options.append(count)
	var laps := menu.option("Laps", lap_options, draft.laps - 1)
	_controller_ids.assign([-2, -1])
	var devices: Array = ["Keyboard + any controller", "Keyboard only"]
	for device in Input.get_connected_joypads():
		_controller_ids.append(device)
		devices.append("Controller %d: %s" % [device + 1, Input.get_joy_name(device)])
	var selected := _controller_ids.find(draft.controller)
	var controller := menu.option("Player controls", devices, maxi(0, selected))
	menu.button("Choose Circuit", func() -> void:
		draft.opponents = opponents.selected if is_instance_valid(opponents) else 0
		draft.difficulty = difficulty.selected if is_instance_valid(difficulty) else draft.difficulty
		draft.laps = laps.selected + 1
		draft.controller = _controller_ids[controller.selected]
		show_circuits(draft))
	menu.button("Back", show_home, true)
	menu.finish()

func show_circuits(request: RaceSetup) -> void:
	var draft := request.validated()
	_circuit_mode = draft.mode
	if draft.mode == RaceSetup.Mode.QUICK_RACE: quick_setup = draft
	else: trial_setup = draft
	screen = "circuits"
	menu.page("", "")
	var gallery := CircuitGallery.new()
	gallery.configure(TrackRegistry.entries(), draft.circuit_id)
	gallery.selected.connect(func(identifier: StringName) -> void: draft.circuit_id = identifier)
	gallery.launch_requested.connect(func() -> void:
		if transitioning:return
		audio.presentation_audio.confirm_race()
		start_session(draft))
	gallery.back_requested.connect(func() -> void: show_configuration(draft.mode))
	menu.show_gallery(gallery)

func start_session(request: RaceSetup, countdown := false, event: RacerEvent=null) -> void:
	if transitioning: return
	if event and not event.valid(request.validated().opponents):
		push_warning("Invalid event roster; refusing to replace an event lineup.");return
	transitioning = true
	_generation += 1
	var generation := _generation
	_dispose_game()
	setup = request.validated()
	setup.event_roster=event.snapshot() if event and event.valid(setup.opponents) else RacerEvent.create(settings.selected_character,setup.opponents)
	if setup.controller >= 0 and setup.controller not in Input.get_connected_joypads(): setup.controller = -2
	if setup.mode == RaceSetup.Mode.QUICK_RACE: quick_setup = setup.validated()
	else: trial_setup = setup.validated()
	screen = "loading"
	menu.page("PREPARING THE GRID", "Loading the circuit and racers...")
	menu.button("Cancel", return_home, true)
	menu.finish()
	await get_tree().process_frame
	await get_tree().process_frame # Present loading before procedural initialization.
	if generation != _generation: return
	var definition := TrackRegistry.get_definition(setup.circuit_id)
	var instance := definition.instantiate_race()
	instance.managed = true
	instance.process_mode = Node.PROCESS_MODE_PAUSABLE
	var race := instance.get_node("RaceManager") as RaceManager
	race.event_roster=setup.event_roster.snapshot()
	race.opponent_count = setup.opponents
	race.difficulty = setup.difficulty
	race.lap_count = setup.laps
	race.ai_only = false
	race.driver_profile_override = null
	race.race_timeout_seconds = maxf(480, setup.laps * 120)
	race.use_command_line_configuration = false
	var items := instance.get_node("Items") as ItemSystem
	items.enabled = setup.items_enabled()
	items.external_audio = true
	instance.get_node("Kart/PlayerInput").assigned_device = setup.controller
	var hud := instance.get_node("HUD") as RaceHUD
	hud.managed = true
	hud.time_trial = setup.mode == RaceSetup.Mode.TIME_TRIAL
	hud.restart_requested.connect(restart_session)
	hud.menu_requested.connect(return_home)
	_world.add_child(instance)
	game = instance
	if not countdown:
		# Complete normal gravity/floor initialization behind the loading page.
		# The presentation clock begins only after the whole field is at rest.
		for tick in 15:
			await get_tree().physics_frame
			if generation != _generation:return
	for button: Button in [hud.primary, hud.ready_button]:
		button.theme = menu.theme
		button.custom_minimum_size.y = 44
	audio.bind_race(race, items)
	_music().bind_session(race.session,definition.racing_music,definition.final_lap_music)
	_music_session=race.session
	race.field_completed.connect(_seal_results)
	menu.visible = false
	screen = "race"
	transitioning = false
	# countdown=true remains an explicit tooling API for isolated legacy regressions.
	# Every normal menu launch/restart uses the complete automatic introduction.
	if countdown:race.start_race()
	else:race.begin_introduction()

func _dispose_game() -> void:
	if _music_session:_music().release_session(_music_session)
	_music_session=null
	audio.unbind_race()
	get_tree().paused = false
	Engine.max_fps = 0
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if settings.vsync else DisplayServer.VSYNC_DISABLED)
	if is_instance_valid(game):
		game.process_mode = Node.PROCESS_MODE_DISABLED
		_world.remove_child(game)
		game.queue_free()
	game = null

func restart_session() -> void:
	await start_session(setup, false, setup.event_roster)

func _seal_results() -> void:
	if not is_instance_valid(game): return
	var items := game.get_node("Items") as ItemSystem
	items.reset_items()
	items.process_mode = Node.PROCESS_MODE_DISABLED
	# Keep the manager/recovery and result ghosts simulated after classification.

func return_home() -> void:
	_generation += 1
	transitioning = false
	_dispose_game()
	settings.apply_audio()
	show_home()

func pause_session() -> void:
	if not is_instance_valid(game) or transitioning: return
	get_tree().paused = true
	game.get_node("HUD").visible = false
	audio.pause_audio(true)
	_music().pause_race()
	screen = "pause"
	menu.page("PAUSED", "The race, AI, items and effect timers are stopped.", true)
	menu.button("Resume", resume_session)
	menu.button("Restart Race", restart_session)
	menu.button("Settings", func() -> void: show_settings("pause"))
	menu.button("Main Menu", return_home, true)
	menu.finish()

func resume_session() -> void:
	if not is_instance_valid(game):
		return_home()
		return
	game.get_node("Kart/PlayerInput").suppress_item_until_release = true
	game.get_node("HUD").visible = game.get_node("RaceManager").phase!=RaceSession.State.INTRODUCTION
	menu.visible = false
	screen = "race"
	audio.pause_audio(false)
	_music().resume_race()
	get_tree().paused = false

var _display_dialog: ConfirmationDialog
var _discard_dialog: ConfirmationDialog
var _display_timer: Timer
var _pending_display := false

func show_settings(back: String) -> void:
	_settings_back=back
	_draft=settings.copy()
	_render_settings()

func _render_settings() -> void:
	screen="settings"
	menu.page("", "", _settings_back=="pause")
	var view:=SettingsPresentation.new();view.draft=_draft
	view.apply_requested.connect(apply_settings);view.back_requested.connect(close_settings)
	menu.show_settings(view)

func _settings_dirty() -> bool:
	return settings.fullscreen!=_draft.fullscreen or settings.resolution!=_draft.resolution or settings.vsync!=_draft.vsync or not is_equal_approx(settings.ui_scale,_draft.ui_scale) or settings.volumes!=_draft.volumes or settings.muted!=_draft.muted

func apply_settings() -> void:
	if _pending_display:return
	if settings.fullscreen!=_draft.fullscreen or settings.resolution!=_draft.resolution:
		_pending_display=true
		_draft.apply_display(get_window())
		if not is_instance_valid(_display_dialog):
			_display_dialog=ConfirmationDialog.new();add_child(_display_dialog)
			_display_dialog.title="Keep display settings?"
			_display_dialog.dialog_text="Keep this display mode and resolution? Reverting automatically in 10 seconds."
			_display_dialog.get_ok_button().text="Keep"
			_display_dialog.get_cancel_button().text="Revert"
			_display_dialog.confirmed.connect(_confirm_display)
			_display_dialog.canceled.connect(_reject_display)
			_display_timer=Timer.new();_display_timer.one_shot=true;add_child(_display_timer)
			_display_timer.timeout.connect(_reject_display)
		_display_dialog.popup_centered(Vector2i(440,150));_display_timer.start(10)
	else:_save_draft()

func _confirm_display() -> void:
	if not _pending_display:return
	_pending_display=false;_display_timer.stop()
	_save_draft()

func _reject_display() -> void:
	if not _pending_display:return
	_pending_display=false;_display_timer.stop();_display_dialog.hide()
	settings.apply_display(get_window())
	_draft.fullscreen=settings.fullscreen;_draft.resolution=settings.resolution
	_render_settings();menu.settings_view.status.text="Display change reverted."

func _save_draft() -> void:
	var candidate:=_draft.copy()
	if candidate.save_settings()!=OK:
		settings.apply_display(get_window())
		menu.settings_view.status.text="Could not save settings. Try again."
		return
	settings=candidate
	settings.apply_audio();settings.apply_display(get_window())
	menu.settings_view.status.text="Settings applied."

func close_settings() -> void:
	if _pending_display:return
	if _settings_dirty():
		if not is_instance_valid(_discard_dialog):
			_discard_dialog=ConfirmationDialog.new();add_child(_discard_dialog)
			_discard_dialog.title="Discard changes?"
			_discard_dialog.dialog_text="Discard unapplied settings and return?"
			_discard_dialog.get_ok_button().text="Discard"
			_discard_dialog.confirmed.connect(_leave_settings)
		_discard_dialog.popup_centered(Vector2i(400,140))
		return
	_leave_settings()

func _leave_settings() -> void:
	if is_instance_valid(_discard_dialog):_discard_dialog.hide()
	settings.apply_audio()
	if _settings_back=="pause":pause_session()
	else:show_home()

func show_credits() -> void:
	screen = "credits"
	menu.page("CREDITS", "")
	menu.show_credits()
	menu.button("Back", show_home, true)
	menu.finish()

func quit_game() -> void:
	_dispose_game()
	await _music().shutdown()
	get_tree().quit()

func _exit_tree() -> void:
	if _music_session:_music().release_session(_music_session)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo: return
	if event.is_action_pressed("pause_race") or event.is_action_pressed("ui_cancel"):
		if screen == "race":
			# B is an item button during gameplay, never pause/back.
			if is_instance_valid(game) and game.get_node("RaceManager").session.state == RaceSession.State.FINISHED: return_home()
			elif event.is_action_pressed("pause_race"): pause_session()
			elif is_instance_valid(game) and game.get_node("RaceManager").session.state == RaceSession.State.READY: return_home()
			else: return
		elif screen == "pause": resume_session()
		elif screen == "settings": close_settings()
		elif screen == "circuits": show_configuration(_circuit_mode)
		elif screen in ["config","credits","racers"]: show_home()
		elif screen == "loading": return_home()
		get_viewport().set_input_as_handled()
		return
	if screen == "pause" and event.is_action_pressed("restart_race"):
		restart_session()
		get_viewport().set_input_as_handled()
		return
	if screen != "race" or not is_instance_valid(game) or get_tree().paused: return
	if event is InputEventJoypadButton and setup.controller >= -1 and event.device != setup.controller: return
	if event.is_action_pressed("restart_race"): restart_session()
	elif event.is_action_pressed("reset_kart") and game.get_node("RaceManager").session.state==RaceSession.State.RACING: game.get_node("Kart/Recovery").recover()

func _notification(what: int) -> void:
	if not is_node_ready(): return
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and auto_pause_on_focus_loss and screen == "race": pause_session()
	if what == NOTIFICATION_WM_CLOSE_REQUEST: quit_game()

func _on_controller_connection(device: int, connected: bool) -> void:
	if not connected and setup.controller == device and is_instance_valid(game):
		settings.apply_audio()
		pause_session()
		menu.message.text = "Selected controller disconnected. Reconnect to resume, or return to Main Menu to choose controls."

func _music() -> MusicController:
	return get_node("/root/MusicManager") as MusicController

func show_racers() -> void:
	screen="racers";menu.page("","")
	var view := RacerSelection.new();view.configure(RacerRegistry.entries(),settings.selected_character)
	view.confirmed.connect(_confirm_racer);view.cancelled.connect(show_home)
	menu.show_racers(view)
func _confirm_racer(id: StringName) -> void:
	var previous := settings.selected_character
	settings.selected_character=RacerRegistry.get_racer(id).id
	var error := settings.save_settings()
	if error!=OK:
		settings.selected_character=previous;menu.racer_selection.status.text="Could not save racer selection. Please try again.";push_warning("Racer settings save failed: "+str(error));return
	show_home()
