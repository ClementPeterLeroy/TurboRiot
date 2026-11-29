extends RefCounted
func frames(s: SceneTree,count := 4) -> void:
 for i in count:await s.process_frame
func run(s: SceneTree) -> void:
 var checks_before: int=s.checks;var failures_before: int=s.failures
 var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/v071_scope.json'))
 for path in fixture.approved_code_hashes:s.check(FileAccess.get_sha256('res://'+path)==preload('res://tests/selection_scope.gd').expected_hash(path,fixture.approved_code_hashes[path]),'Reviewed selection scope '+path)
 for path in fixture.unchanged_runtime:s.check(FileAccess.get_sha256('res://'+path)==preload('res://tests/selection_scope.gd').expected_hash(path,fixture.unchanged_runtime[path]),'Selection preserves existing physics/AI/items/audio/circuit/asset '+path)
 var entries := RacerRegistry.entries();s.check(entries.size()==8,'Eight authoritative characters')
 var unique := {};var karts := {}
 for entry in entries:
  s.check(not unique.has(entry.id),'Unique character ID');unique[entry.id]=true
  s.check(not karts.has(entry.kart_id),'Fixed unique signature kart ID');karts[entry.kart_id]=true
  s.check(not entry.display_name.is_empty() and not entry.kart_name.is_empty(),'Exact names supplied by resource')
  for count in range(7):
   var rng := RandomNumberGenerator.new();rng.seed=7101+count
   var event := RacerEvent.create(entry.id,count,rng)
   s.check(event.valid(count) and event.ids[0]==entry.id,'Correct unique lineup for every selected player/opponent count')
   s.check(event.ids.count(entry.id)==1,'Selected racer excluded from AI pool')
  var copy := RacerEvent.create(entry.id,6).snapshot();var original := copy.snapshot();copy.ids.clear()
  s.check(original.valid(6),'Snapshot does not alias mutable source arrays')
 s.check(RacerRegistry.get_racer(&'kat').kart.id==&'alleycat' and RacerRegistry.get_racer(&'baron').kart.id==&'sovereign','Completed signature assets are registered without identity changes')
 s.check(RacerRegistry.get_racer(&'echo').kart_id==&'deep_sea','Echo has correct signature identity')
 var seen := {}
 var rng := RandomNumberGenerator.new();rng.seed=7111
 for i in 30:
  var event := RacerEvent.create(&'rivet',6,rng);seen[str(event.ids)]=true
 s.check(seen.size()>1,'New events perform a fresh random draw')
 var invalid := RacerEvent.new();invalid.ids.assign([&'rivet',&'rivet'])
 s.check(not invalid.valid(1),'Duplicate imported event rejected')
 invalid.ids.assign([&'missing']);s.check(not invalid.valid(0),'Unknown imported event rejected')
 var settings := AppSettings.new();settings.path='res://.godot/v071_settings_fixture.cfg';settings.selected_character=&'baron';settings.save_settings()
 var restored := AppSettings.new();restored.path=settings.path;restored.load_settings()
 s.check(restored.selected_character==&'baron' and restored.copy().selected_character==&'baron','Selection survives reload and display-settings draft copy')
 var config := ConfigFile.new();config.set_value('racer','selected_character',42);config.save(settings.path);restored.load_settings()
 s.check(restored.selected_character==&'rivet','Malformed saved ID safely defaults to Rivet')
 config.set_value('racer','selected_character','deleted_character');config.save(settings.path);restored.load_settings()
 s.check(restored.selected_character==&'rivet','Missing saved ID safely defaults to Rivet')
 var app := load('res://scenes/app.tscn').instantiate() as TurboApplication
 app.settings.path='res://.godot/v071_application_fixture.cfg';app.auto_pause_on_focus_loss=false;s.root.add_child(app)
 app.settings.selected_character=&'rivet';app.show_home()
 s.check(app.menu.focusables.size()==6,'Choose Racer is the only new main menu entry')
 app.show_racers();await frames(s)
 var view: RacerSelection=app.menu.racer_selection
 s.check(view.cards.size()==8 and view._grid.columns==4,'All eight choices share a four-column/two-row page')
 s.check(RosterContract.find(view,'ScrollContainer')==null,'Selection has no scrolling/pagination')
 var previous_size := s.root.size
 for size in [Vector2i(960,540),Vector2i(1024,768),Vector2i(1920,1080)]:
  s.root.size=size;await frames(s)
  for card in view.cards:s.check(view.get_global_rect().encloses(card.get_global_rect()),'Eight visible cards at '+str(size))
 s.root.size=previous_size;await frames(s)
 view.cards[0].grab_focus()
 for pressed in [true,false]:
  var key := InputEventKey.new();key.keycode=KEY_RIGHT;key.physical_keycode=KEY_RIGHT;key.pressed=pressed;s.root.push_input(key)
 await frames(s)
 s.check(s.root.gui_get_focus_owner()==view.cards[1],'Keyboard right navigates the grid')
 for pressed in [true,false]:
  var key := InputEventKey.new();key.keycode=KEY_ENTER;key.physical_keycode=KEY_ENTER;key.pressed=pressed;s.root.push_input(key)
 await frames(s)
 s.check(view.selected_id==&'comet' and app.settings.selected_character==&'rivet','Keyboard card activation selects draft only')
 for pressed in [true,false]:
  var pad := InputEventJoypadButton.new();pad.device=0;pad.button_index=JOY_BUTTON_DPAD_DOWN;pad.pressed=pressed;s.root.push_input(pad)
 await frames(s)
 s.check(s.root.gui_get_focus_owner()==view.cards[5],'Controller D-pad navigates rows')
 for pressed in [true,false]:
  var pad := InputEventJoypadButton.new();pad.device=0;pad.button_index=JOY_BUTTON_A;pad.pressed=pressed;s.root.push_input(pad)
 await frames(s)
 s.check(view.selected_id==&'blaze','Controller A activates a card')
 var motion := InputEventMouseMotion.new();motion.position=view.cards[6].get_global_rect().get_center();s.root.push_input(motion,true)
 for pressed in [true,false]:
  var click := InputEventMouseButton.new();click.position=view.cards[6].get_global_rect().get_center();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=pressed;s.root.push_input(click,true)
 await frames(s)
 s.check(view.selected_id==&'kat','Mouse selects card through actual GUI routing')
 for i in entries.size():s.check(view.cards[i].name==entries[i].id,'Each card binds to authoritative identity')
 view.choose(&'echo');s.check(view.cards.filter(func(card: Button) -> bool:return card.button_pressed).size()==1,'Exactly one selected highlight')
 s.check(app.settings.selected_character==&'rivet' and app.game==null,'Draft card selection neither saves nor launches')
 view.back_button.pressed.emit();s.check(app.settings.selected_character==&'rivet' and app.screen=='home','Back cancels without saving')
 app.show_racers();view=app.menu.racer_selection;view.choose(&'baron');view.confirm_button.pressed.emit()
 s.check(app.settings.selected_character==&'baron' and app.screen=='home','Confirm commits selection and returns home')
 restored.path=app.settings.path;restored.load_settings();s.check(restored.selected_character==&'baron','UI confirmation persists through existing settings file')
 var reloaded := load('res://scenes/app.tscn').instantiate() as TurboApplication
 reloaded.settings.path=app.settings.path;reloaded.auto_pause_on_focus_loss=false;s.root.add_child(reloaded)
 s.check(reloaded.settings.selected_character==&'baron','New application loads saved selection')
 reloaded.show_racers();s.check(reloaded.menu.racer_selection.selected_id==&'baron','Selection UI restores saved choice after application restart')
 reloaded.queue_free();await frames(s)
 app.show_settings('home');app._draft.resolution=Vector2i(960,540);app.apply_settings();s.check(app.settings.selected_character==&'baron','Display settings do not lose selection')
 for player in entries:
  app.settings.selected_character=player.id
  var request := RaceSetup.new();request.opponents=6
  await app.start_session(request)
  var race := app.game.get_node('RaceManager') as RaceManager
  s.check(race.competitors.size()==7 and race.event_roster.valid(6),'Seven unique racers')
  s.check(race.competitors[0].character_id==player.id,'Selected player owns slot zero')
  for record in race.competitors:
   s.check(record.display_name==record.identity.display_name and record.kart_id==record.identity.kart_id,'Participant name and signature mapping are consistent')
   s.check(record.primary_colour==record.identity.primary_colour,'Authoritative participant colour')
   var presentation: RacerPresentation=record.kart.get_node('Visual').presentation
   s.check(presentation.profile==record.visual_profile and presentation.profile.kart==(record.identity.kart if record.identity.kart else RacerRegistry.fallback_kart()),'Correct actual kart or explicit temporary visual')
   s.check(not presentation._tints.is_empty() and presentation._tints.all(func(tint: Dictionary) -> bool:return tint.paint.albedo_color==record.primary_colour),'Racer-specific materials without shared mutation')
  var ids := race.event_roster.ids.duplicate()
  app.restart_session()
  while app.transitioning:await s.process_frame
  race=app.game.get_node('RaceManager') as RaceManager
  s.check(race.event_roster.ids==ids,'Application restart preserves exact player/AI order')
  app.pause_session();s.check(s.paused,'Pause supported');app.resume_session();s.check(not s.paused,'Resume supported')
  app.return_home()
 # Championship/event caller holds one snapshot across all existing circuit scenes.
 app.settings.selected_character=&'comet'
 var event := RacerEvent.create(&'comet',6);var fixed_ids := event.ids.duplicate()
 for circuit in TrackRegistry.IDS:
  var request := RaceSetup.new();request.circuit_id=circuit
  await app.start_session(request,false,event)
  var race := app.game.get_node('RaceManager') as RaceManager
  s.check(race.event_roster.ids==fixed_ids,'Persistent event identity across circuit '+str(circuit))
  s.check(race.competitors[0].display_name=='Comet','Cross-circuit player identity')
 event.ids.clear()
 s.check(app.game.get_node('RaceManager').event_roster.ids==fixed_ids,'Caller mutation cannot rewrite active participants')
 app.return_home()
 for count in [0,2,4]:
  var request := RaceSetup.new();request.opponents=count
  await app.start_session(request)
  s.check(app.game.get_node('RaceManager').competitors.size()==count+1,'Smaller unique fields supported')
 app.return_home();app.queue_free();await frames(s)
 var report := {'checks':s.checks-checks_before,'failures':s.failures-failures_before,'passed':s.failures==failures_before,'roster_ids':unique.keys(),'championship_lineup_api':true,'grand_prix_ui_present':false}
 FileAccess.open('res://artifacts/v071_selection_tests.json',FileAccess.WRITE).store_string(JSON.stringify(report,'\t'))
