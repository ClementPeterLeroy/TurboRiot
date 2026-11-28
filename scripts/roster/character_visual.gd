extends Node3D
## Every contract animation is a looping visual validation clip.
func _ready() -> void:
 var player := RosterContract.find(self,'AnimationPlayer') as AnimationPlayer
 if player:
  for animation in RosterContract.ANIMATIONS:
   if player.has_animation(animation):player.get_animation(animation).loop_mode=Animation.LOOP_LINEAR
