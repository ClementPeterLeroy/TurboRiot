extends RefCounted
## Explicit later visual scope; historical fixtures and all other hashes retained.
static func expected_hash(path: String,previous: String) -> String:
 var fixture: Dictionary=JSON.parse_string(FileAccess.get_file_as_string('res://tests/fixtures/roster_integration.json'))
 return preload("res://tests/selection_scope.gd").expected_hash(path,fixture.approved_code_hashes.get(path,previous))
