class_name RacerEvent
extends RefCounted
## Event identity snapshot. Copies cross circuit boundaries; no RNG on restart.
var ids: Array[StringName]=[]
static func create(player: StringName,count: int,rng: RandomNumberGenerator=null) -> RacerEvent:
 var result := RacerEvent.new()
 var selected := RacerRegistry.get_racer(player).id
 result.ids.append(selected)
 var available: Array[StringName]=[]
 for entry in RacerRegistry.entries():
  if entry.id!=selected:available.append(entry.id)
 if rng==null:rng=RandomNumberGenerator.new();rng.randomize()
 for i in range(available.size()-1,0,-1):
  var j := rng.randi_range(0,i);var swap := available[i];available[i]=available[j];available[j]=swap
 for i in clampi(count,0,6):result.ids.append(available[i])
 return result
func valid(count: int) -> bool:
 if ids.size()!=clampi(count,0,6)+1:return false
 var seen := {}
 for id in ids:
  if not RacerRegistry.valid(id) or seen.has(id):return false
  seen[id]=true
 return true
func snapshot() -> RacerEvent:
 var result := RacerEvent.new();result.ids.assign(ids);return result
