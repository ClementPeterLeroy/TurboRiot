extends RefCounted
class Driver extends DrivingInput:
	var command := DrivingCommand.new()
	func get_command() -> DrivingCommand: return command

func run(s: SceneTree) -> void:
	var start: int=s.checks
	var failed: int=s.failures
	var scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/sound_of_speed_scope.json"))
	var item_scope: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/item_box_audio_scope.json")).approved_code_hashes
	item_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/audio_feedback_scope.json")).approved_code_hashes,true)
	item_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/consolidated_audio_scope.json")).approved_code_hashes,true)
	item_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_day_menu_scope.json")).approved_code_hashes,true)
	item_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/startup_cinematic_scope.json")).approved_code_hashes,true)
	item_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/race_sequence_scope.json")).approved_code_hashes,true)
	item_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/settings_page_scope.json")).approved_code_hashes,true)
	item_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/contact_corrections_scope.json")).approved_code_hashes,true)
	item_scope.merge(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/shell_menu_scope.json")).approved_code_hashes,true)
	for path in scope.unchanged_runtime:
		s.check(FileAccess.get_sha256("res://"+path)==item_scope.get(path,scope.unchanged_runtime[path]),"Audio patch preserves "+path)
	for path in scope.approved_code_hashes:
		s.check(FileAccess.get_sha256("res://"+path)==item_scope.get(path,scope.approved_code_hashes[path]),"Explicit audio/version scope "+path)
	var invalid := KartAudioProfile.new()
	s.check(not invalid.issues().is_empty(),"Missing recordings produce compatibility diagnostics")
	var profile := preload("res://resources/audio/local_kart_audio.tres") as KartAudioProfile
	s.check(profile.issues().is_empty(), "Complete valid recording profile")
	s.check(profile.engine.resource_path.ends_with("Engine 5.wav") and profile.sliding.resource_path.ends_with("sliding 2.wav"), "Prepared loop recordings selected")
	s.check(profile.release.resource_path.ends_with("drift_exit_brust.wav"), "Original release filename retained")
	for index in 3: s.check(profile.sparkles[index].resource_path.ends_with("Spark %d.wav" % (index+1)), "All original sparkle variants selected")
	var world := Node3D.new();s.root.add_child(world)
	var kart := load("res://scenes/kart.tscn").instantiate() as KartController
	world.add_child(kart);kart.set_physics_process(false);kart.get_node("Recovery").set_physics_process(false)
	var audio := KartAudio.new();audio.output_enabled=false;world.add_child(audio);audio.set_physics_process(false);audio.bind(kart)
	s.check(audio.get_child_count()==6, "Exactly six reusable audio players")
	s.check(audio.engine.stream!=profile.engine and audio.sliding.stream!=profile.sliding, "Loop metadata is local to the audio instance")
	s.check(profile.engine.loop_mode==AudioStreamWAV.LOOP_DISABLED and profile.sliding.loop_mode==AudioStreamWAV.LOOP_DISABLED, "Original imported recordings unchanged")
	s.check((audio.engine.stream as AudioStreamWAV).data==profile.engine.data, "Engine PCM untouched")
	s.check((audio.sliding.stream as AudioStreamWAV).data==profile.sliding.data, "Sliding PCM untouched")
	for player in audio.get_children(): s.check(player.bus==&"Effects", "Existing Effects bus reused")
	for i in 240: audio.advance_audio(1.0/60)
	s.check(audio.engine_running and audio.counts[&"engine_start"]==1, "One continuous idle engine transport")
	s.near(audio.engine.pitch_scale,profile.idle_pitch,"Stable idle pitch",0.001)
	var max_step := 0.0
	var previous := audio.engine.pitch_scale
	kart.current_command=DrivingCommand.new(1)
	for i in 240:
		kart.velocity=Vector3(0,0,-minf(22,float(i)/6))
		audio.advance_audio(1.0/60)
		max_step=maxf(max_step,absf(audio.engine.pitch_scale-previous));previous=audio.engine.pitch_scale
	s.check(max_step<0.04 and audio.engine.pitch_scale>1.15 and audio.engine.pitch_scale<1.3, "Conservative smooth acceleration pitch")
	s.check(audio.counts[&"engine_start"]==1, "Speed changes never restart the recording")
	for i in 120: audio.advance_audio(1.0/60)
	var cruise := audio.engine.pitch_scale
	for i in 120: audio.advance_audio(1.0/60)
	s.near(audio.engine.pitch_scale,cruise,"Cruising pitch remains stable",0.0001)
	kart.drift.active=true;kart.drift.charge=0
	audio.observe_events()
	for i in 60: audio.advance_audio(1.0/60)
	s.check(audio.counts[&"drift"]==1 and audio.counts[&"sliding_start"]==1, "One ignition and one friction loop per entry")
	var rates: Array[int]=[]
	for stage in [0,1,2,3]:
		kart.drift.charge=[0.0,1.0,2.0,3.5][stage]
		s.near(audio.sparkle_interval(),[0.4,0.25,0.18,0.14][stage],"Authoritative charge tier interval")
		audio.sparkle_remaining=audio.sparkle_interval()
		var count: int=audio.counts[&"sparkle"]
		for i in 120: audio.advance_audio(1.0/60)
		rates.append(audio.counts[&"sparkle"]-count)
	s.check(rates[0]<rates[1] and rates[1]<rates[2] and rates[2]<rates[3], "Sparkle cadence increases across four charge stages")
	var all := {}
	for index in audio.sparkle_history.size():
		all[audio.sparkle_history[index]]=true
		if index>0:s.check(audio.sparkle_history[index]!=audio.sparkle_history[index-1],"No consecutive repeated sparkle recording")
	s.check(all.size()==3, "All three variations used by private audio RNG")
	for voice in audio.sparkles:
		s.check(voice.pitch_scale>=0.97 and voice.pitch_scale<=1.03, "Small sparkle pitch variation")
		s.check(absf(voice.volume_db-profile.sparkle_gain_db)<=0.81, "Small bounded sparkle gain variation")
	s.check(audio.sparkles.size()==2 and audio.get_child_count()==6, "Sparkles retain a bounded two-voice pool")
	var spark_count: int=audio.counts[&"sparkle"]
	kart.drift.clear();audio.observe_events()
	s.check(audio.sparkle_remaining==0 and audio.sparkles.all(func(p: AudioStreamPlayer) -> bool:return not p.playing), "Drift end immediately cancels sparkle playback")
	for i in 30:audio.advance_audio(1.0/60)
	s.check(audio.counts[&"sparkle"]==spark_count and not audio.sliding_running, "Aborted drift fades friction without success audio")
	s.check(audio.counts[&"mini_turbo"]==0, "Uncharged/aborted drift has no release cue")
	s.check(kart.activate_boost(&"mini_turbo",1.3,1.0), "Existing boost interface accepts a reward")
	audio.observe_events()
	s.check(audio.counts[&"mini_turbo"]==1 and audio.boost_accent>0, "Accepted activation serial triggers release and engine accent")
	for i in 20:audio.observe_events()
	s.check(audio.counts[&"mini_turbo"]==1, "Repeated observation cannot replay one activation")
	s.check(not kart.activate_boost(&"mini_turbo",1.1,1.0), "Weaker existing boost request remains rejected")
	audio.observe_events();s.check(audio.counts[&"mini_turbo"]==1,"Rejected boost has no success cue")
	kart.activate_boost(&"mini_turbo",1.4,1.0);audio.observe_events()
	s.check(audio.counts[&"mini_turbo"]==2,"Same-source accepted refresh is not lost")
	var state := [audio.engine.pitch_scale,audio.boost_accent,audio.sparkle_remaining,audio.counts.duplicate()]
	audio.pause_audio(true);audio.advance_audio(2);audio.observe_events()
	s.check(state==[audio.engine.pitch_scale,audio.boost_accent,audio.sparkle_remaining,audio.counts.duplicate()], "Manual pause freezes feedback clocks")
	s.check(audio.paused,"Headless pause gate is active; native probe checks actual decoder positions")
	audio.pause_audio(false)
	s.check(audio.counts[&"engine_start"]==1 and not audio.engine.stream_paused, "Resume retains engine transport")
	for i in 120:audio.advance_audio(1.0/60)
	s.check(audio.boost_accent==0 and absf(audio.engine.pitch_scale-cruise)<0.001,"Boost pitch accent expires smoothly")
	kart.drift.active=true;audio.observe_events();audio.advance_audio(0.05)
	kart.reset_to_spawn()
	s.check(audio.sparkle_remaining==0 and audio.boost_accent==0 and not audio.sliding_running,"Respawn immediately clears drift/release feedback")
	s.check(audio.engine_running and audio.counts[&"engine_start"]==1,"Respawn does not restart engine recording")
	var entries: int=audio.counts[&"drift"]
	var rewards: int=audio.counts[&"mini_turbo"]
	for i in 12:
		kart.drift.active=true;audio.observe_events();audio.advance_audio(0.03)
		kart.drift.clear();audio.observe_events();audio.advance_audio(0.03)
	s.check(audio.counts[&"drift"]==entries+12 and audio.counts[&"mini_turbo"]==rewards,"Rapid consecutive aborted drifts have one entry each and no false rewards")
	s.check(audio.get_child_count()==6,"Rapid drift changes do not allocate audio nodes")
	audio.set_active(false)
	s.check(not audio.engine_running and not audio.sliding_running,"Finish stops both loops")
	audio.unbind();s.check(audio.kart==null and not kart.reset_performed.is_connected(audio.reset_audio),"Unbind disconnects old kart and clears voices")
	world.queue_free();await s.process_frame
	await _live_drift(s)
	FileAccess.open("res://artifacts/v074_kart_audio_tests.json",FileAccess.WRITE).store_string(JSON.stringify({"checks":s.checks-start,"failures":s.failures-failed,"cadence_counts_over_2s":rates},"\t"))

func _live_drift(s: SceneTree) -> void:
	var world := Node3D.new();s.root.add_child(world)
	var ground := StaticBody3D.new();ground.position.y=-0.5
	var collider := CollisionShape3D.new();var shape := BoxShape3D.new();shape.size=Vector3(4000,1,4000);collider.shape=shape;ground.add_child(collider);world.add_child(ground)
	SurfaceDetector.tag_collision(ground,preload("res://resources/surfaces/asphalt.tres"))
	var kart := load("res://scenes/kart.tscn").instantiate() as KartController;kart.position=Vector3(0,0.6,0);world.add_child(kart)
	kart.get_node("Recovery").set_physics_process(false)
	var driver := Driver.new();kart.add_child(driver);kart.input_provider=driver
	var audio := KartAudio.new();audio.output_enabled=false;world.add_child(audio);audio.bind(kart)
	driver.command=DrivingCommand.new(1)
	for i in 120:await s.physics_frame
	driver.command=DrivingCommand.new(1,0,0.65,true)
	for i in 360:
		await s.physics_frame
		if kart.drift.level(kart.config)==3:break
	s.check(kart.drift.active and kart.drift.level(kart.config)==3,"Actual kart physics reaches maximum drift charge")
	s.check(audio.counts[&"drift"]==1 and audio.counts[&"sparkle"]>3,"Live authoritative drift produces one ignition and progressive sparkles")
	driver.command=DrivingCommand.new(1,0,0.65,false)
	for i in 3:await s.physics_frame
	s.check(kart.boost.source==&"mini_turbo" and audio.counts[&"mini_turbo"]==1,"Actual successful release produces one matching cue")
	s.check(not audio.sliding_running and audio.sparkle_remaining==0,"Successful release stops friction and spark sequence")
	kart.boost.clear();driver.command=DrivingCommand.new(1,0,0.65,true)
	for i in 30:await s.physics_frame
	var release_before: int=audio.counts[&"mini_turbo"]
	kart.receive_item_hit(Vector3.RIGHT,1.35,0.55,0.24,0.55,360)
	for i in 2:await s.physics_frame
	s.check(not kart.drift.active and audio.counts[&"mini_turbo"]==release_before,"Real collision/hit interruption cannot grant a release sound")
	kart.reset_to_spawn();driver.command=DrivingCommand.new()
	for i in 2:await s.physics_frame
	s.check(not audio.sliding_running and audio.boost_accent==0,"Live recovery clears transient audio")
	driver.command=DrivingCommand.new(1)
	for i in 120:await s.physics_frame
	driver.command=DrivingCommand.new(1,0,0.65,true)
	for i in 30:await s.physics_frame
	s.check(kart.drift.active,"Real drift begins again after recovery")
	var before_fall: int=audio.counts[&"mini_turbo"]
	kart.global_position.y+=20
	for i in 4:await s.physics_frame
	s.check(not kart.is_on_floor() and not kart.drift.active and audio.sparkle_remaining==0,"Airborne interruption immediately ends drift spark sequence")
	s.check(audio.counts[&"mini_turbo"]==before_fall,"Falling cannot produce success audio")
	audio.unbind();world.queue_free();await s.process_frame
