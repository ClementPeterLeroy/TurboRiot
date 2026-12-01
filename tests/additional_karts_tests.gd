extends RefCounted
func run(s: SceneTree) -> void:
 var initial: int=s.checks;var failed: int=s.failures
 var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/additional_karts_scope.json'))
 var metadata: Dictionary=JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/version_maintenance.json')).approved_code_hashes
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/race_interface_scope.json')).approved_code_hashes,true)
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/sound_of_speed_scope.json')).approved_code_hashes,true)
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/item_box_audio_scope.json')).approved_code_hashes,true)
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/consolidated_audio_scope.json')).approved_code_hashes,true)
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/race_day_menu_scope.json')).approved_code_hashes,true)
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/startup_cinematic_scope.json')).approved_code_hashes,true)
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/race_sequence_scope.json')).approved_code_hashes,true)
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/settings_page_scope.json')).approved_code_hashes,true)
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/contact_corrections_scope.json')).approved_code_hashes,true)
 metadata.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/shell_menu_scope.json')).approved_code_hashes,true)
 for path in fixture.unchanged_runtime:s.check(FileAccess.get_sha256('res://'+path)==metadata.get(path,fixture.unchanged_runtime[path]),'Kart-only patch preserves '+path+' (later metadata maintenance allowed)')
 for path in fixture.approved_data_hashes:s.check(FileAccess.get_sha256('res://'+path)==fixture.approved_data_hashes[path],'Reviewed asset registration '+path)
 for pair in [[&'kat',&'alleycat'],[&'baron',&'sovereign']]:
  var entry := RacerRegistry.get_racer(pair[0])
  s.check(entry.kart!=null and entry.kart.id==pair[1],'Finished kart replaces temporary visual through data only')
  s.check(entry.character==RacerRegistry.fallback_character(),'No new character model/rig/animations')
  var root := entry.kart.scene.instantiate();s.root.add_child(root)
  var meshes: Array[MeshInstance3D]=[];preload('res://tests/kart_collection_tests.gd').new().collect_meshes(root,meshes)
  var gold := false;var satin := false
  for mesh in meshes:
   for surface in mesh.mesh.get_surface_count():
    var material := mesh.get_active_material(surface) as StandardMaterial3D
    if material.resource_name=='BrushedGold':gold=material.metallic>.7 and material.roughness>=.25 and material.roughness<=.5
    if material.resource_name=='BodyPaint':satin=material.roughness<.35
  if pair[1]==&'sovereign':s.check(gold and satin,'Gold remains metallic, black body retains controlled satin finish')
  var front := root.find_child('FrontLeft',true,false) as Node3D
  s.check(front.get_children().any(func(child: Node) -> bool:return child is MeshInstance3D),'Front arch attached to steering, not tyre spin')
  root.free()
 var report := {'checks':s.checks-initial,'failures':s.failures-failed,'passed':s.failures==failed}
 FileAccess.open('res://artifacts/additional_karts_validation.json',FileAccess.WRITE).store_string(JSON.stringify(report,'\t'))
