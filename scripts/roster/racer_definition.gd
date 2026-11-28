class_name RacerDefinition
extends Resource
@export var id: StringName
@export var display_name: String
@export var kart_id: StringName
@export var kart_name: String
@export var primary_colour: Color
@export var character: RosterAsset
@export var kart: RosterAsset
@export var portrait: Texture2D
@export var description: String
func visual_profile(fallback: RosterAsset,character_fallback: RosterAsset=null) -> RacerVisualProfile:
 var profile := RacerVisualProfile.new()
 profile.character=character if character and character.scene else character_fallback
 profile.kart=kart if kart and kart.scene else fallback
 return profile
