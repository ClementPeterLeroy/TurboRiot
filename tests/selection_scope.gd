extends RefCounted
static var approved: Dictionary={}
static func expected_hash(path: String,previous: String) -> String:
 if approved.is_empty():
  approved=JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/v071_scope.json')).approved_code_hashes
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/version_maintenance.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/race_interface_scope.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/sound_of_speed_scope.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/item_box_audio_scope.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/audio_feedback_scope.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/consolidated_audio_scope.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/race_day_menu_scope.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/startup_cinematic_scope.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/race_sequence_scope.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/settings_page_scope.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/contact_corrections_scope.json')).approved_code_hashes,true)
  approved.merge(JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/shell_menu_scope.json')).approved_code_hashes,true)
 return approved.get(path,previous)
