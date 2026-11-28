class_name RosterAsset
extends Resource
## Visual-only contract. IDs never select gameplay behaviour.
@export var id: StringName
@export var display_name: String
@export_enum('character','kart') var kind := 'character'
@export var scene: PackedScene
@export var contract_version := 1

@export var tint_materials: PackedStringArray=PackedStringArray()
