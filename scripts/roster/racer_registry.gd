class_name RacerRegistry
extends RefCounted
const CATALOG := preload('res://resources/racers/roster.tres')
static func entries() -> Array[RacerDefinition]:
 var result: Array[RacerDefinition]=[]
 for entry in CATALOG.entries:result.append(entry)
 return result
static func get_racer(id: StringName) -> RacerDefinition:
 for entry in CATALOG.entries:
  if entry.id==id:return entry
 for entry in CATALOG.entries:
  if entry.id==&'rivet':return entry
 push_error('Roster configuration is missing the required Rivet fallback')
 return null
static func valid(id: Variant) -> bool:
 if not (id is String or id is StringName):return false
 for entry in CATALOG.entries:
  if entry.id==StringName(id):return true
 return false
static func fallback_kart() -> RosterAsset:return CATALOG.fallback_kart

static func fallback_character() -> RosterAsset:return CATALOG.fallback_character
