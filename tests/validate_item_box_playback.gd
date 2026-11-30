extends SceneTree
## Native wall-clock mixer/visual probe; never use --fixed-fps.
var checks:=0
var failures:=0
var inventory: KartInventory
var slot: ItemSlot
var capture:=AudioEffectCapture.new()
var capture_ready:=false
var pcm_frames:=0
var peak:=0.0
var energy:=0.0
func _initialize() -> void: run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures+=1;push_error("FAIL: "+label)
func wait_wall(seconds: float,advance:=false) -> void:
	var last:=Time.get_ticks_usec()
	var end:=last+roundi(seconds*1000000)
	while Time.get_ticks_usec()<end:
		await process_frame
		var now:=Time.get_ticks_usec()
		if advance and not paused:
			inventory.request(false,float(now-last)/1000000)
			slot.refresh()
		last=now
		if not capture_ready: continue
		var frames:=capture.get_buffer(capture.get_frames_available())
		for frame in frames:
			peak=maxf(peak,maxf(absf(frame.x),absf(frame.y)))
			energy+=(frame.x*frame.x+frame.y*frame.y)*0.5
		pcm_frames+=frames.size()
func screenshot(label: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://artifacts/v074_item_box_"+label+".png")
func run() -> void:
	Engine.max_fps=120
	var app:=load("res://scenes/app.tscn").instantiate() as TurboApplication
	app.settings.path="res://.godot/v074_items/native_settings.cfg";app.auto_pause_on_focus_loss=false
	root.add_child(app)
	app.settings.resolution=Vector2i(1280,720);app.settings.vsync=false;app.settings.apply_display(root)
	var setup:=RaceSetup.new();setup.opponents=6
	await app.start_session(setup,true)
	var race:=app.game.get_node("RaceManager") as RaceManager
	var system:=app.game.get_node("Items") as ItemSystem
	slot=app.game.get_node("HUD").item_slot
	inventory=slot.inventory
	var audio: ItemBoxAudio=app.audio.item_box_audio
	race.session.advance(3)
	race.set_physics_process(false);system.set_physics_process(false)
	for record in race.competitors:
		record.kart.set_physics_process(false);record.kart.get_node("Recovery").set_physics_process(false)
	var music:=root.get_node("MusicManager") as MusicController
	# Full-grid first-frame uploads can outlast a fixed delay; wait for the actual transport.
	for attempt in 60:
		if music.race_player.playing: break
		await wait_wall(0.05)
	var engine_decoder:=app.audio.engine.get_stream_playback()
	var music_decoder:=music.race_player.get_stream_playback()
	capture.buffer_length=0.5
	var effect_slot:=AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,capture)
	await wait_wall(0.08)
	capture_ready=true
	var box: LootBox=system.rows[0].boxes[0]
	box.global_position=race.kart.global_position+Vector3(0,0.4,0) # Local scripted collection fixture.
	check(box.try_collect(race.kart),"Native full-grid local pickup")
	slot.refresh()
	check(audio.destruction.playing and audio.tick.playing,"Existing break and tick recordings actually decode")
	check(audio.destruction.get_world_3d()==race.kart.get_world_3d(),"Spatial burst shares kart/camera world")
	await wait_wall(0.25,true)
	await screenshot("collected")
	var remaining:=inventory.reveal_remaining
	var saved:=audio.counts.duplicate()
	var tick_decoder:=audio.tick.get_stream_playback()
	app.pause_session()
	var position:=tick_decoder.get_playback_position()
	await wait_wall(0.2,true)
	check(audio.tick.stream_paused and absf(tick_decoder.get_playback_position()-position)<0.035,"Paused tick decoder retains position")
	check(audio.counts==saved and inventory.reveal_remaining==remaining,"Pause freezes visual and sound sequence")
	app.resume_session()
	check(audio.tick.get_stream_playback()==tick_decoder and audio.counts==saved,"Resume keeps active tick without retrigger")
	await wait_wall(0.85,true)
	await screenshot("scrolling")
	await wait_wall(0.85,true)
	check(audio.counts["confirmation"]==1 and audio.confirmation.playing,"One original confirmation plays at final visual reveal")
	check(slot.icon.texture==inventory.held.icon and not audio.tick.playing,"Final actual reward is visible and ticks stop")
	await screenshot("revealed")
	check(audio.tick.max_polyphony==1 and audio.get_child_count()==3,"One tick voice prevents overlapping tick playback")
	check(peak<0.95 and pcm_frames>0 and energy>0.0001,"Nonzero combined engine/music/item PCM without sampled clipping")
	check(app.audio.engine.get_stream_playback()==engine_decoder and music.race_player.get_stream_playback()==music_decoder,"Item sequence leaves existing engine/music transports intact")
	race.session._set_state(RaceSession.State.FINISHED)
	check(not audio.confirmation.playing and not audio.tick.playing and not audio.destruction.playing,"Finish stops remaining item audio tails")
	await app.start_session(setup,true)
	await wait_wall(0.2)
	check(audio.counts["confirmation"]==1 and not audio.tick.playing,"Restart cannot replay previous roulette")
	app.return_home();await wait_wall(0.15)
	check(audio.inventory==null and not audio.destruction.playing,"Menu return clears old spatial/roulette voices")
	var result:={"checks":checks,"failures":failures,"real_time_mixer":true,"sampled_master_peak":peak,"sampled_master_rms":sqrt(energy/maxi(1,pcm_frames)),"decoded_frames":pcm_frames,"counts":audio.counts,"manual_listening_accepted":false}
	FileAccess.open("res://artifacts/v074_item_box_playback.json",FileAccess.WRITE).store_string(JSON.stringify(result,"\t"))
	await music.shutdown()
	engine_decoder=null;music_decoder=null;tick_decoder=null
	AudioServer.remove_bus_effect(0,effect_slot)
	app.queue_free()
	for i in 5:await process_frame
	print("Item box native: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
