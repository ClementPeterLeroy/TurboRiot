extends Node3D
## Development-only collection. Never changes the production roster/profile.
@export var catalog: Resource
var presentations: Array[RacerPresentation]=[]
var names: Array[String]=[]
var marker_gizmos: Array[Node3D]=[]
var camera: Camera3D
var label: Label
var selected := -1
var angle := .65
var elevation := .45
var distance := 9.0
var motion := false
var show_markers := false
var show_driver := true
var steering := 0.0
func _ready() -> void:
 var character: RosterAsset
 for asset: RosterAsset in catalog.entries:
  if asset.kind=='character':character=asset;break
 if character==null:push_error('Collection needs a compatible preview driver');return
 for asset: RosterAsset in catalog.entries:
  if asset.kind!='kart':continue
  var profile := RacerVisualProfile.new();profile.character=character;profile.kart=asset
  var visual := RacerPresentation.new();visual.name=asset.id;add_child(visual)
  if not visual.configure(profile):continue
  presentations.append(visual);names.append(asset.display_name)
  for target_name in ['DriverAnchor','LeftHandTarget','RightHandTarget','LeftFootTarget','RightFootTarget','ExhaustLeft','ExhaustRight','FrontLeft','FrontRight','RearLeft','RearRight']:
   var target := visual.vehicle.find_child(target_name,true,false) as Node3D
   var marker := MeshInstance3D.new();var sphere := SphereMesh.new();sphere.radius=.025;sphere.height=.05;marker.mesh=sphere
   var colour := StandardMaterial3D.new();colour.albedo_color=Color.CYAN;colour.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;colour.no_depth_test=true;marker.material_override=colour;target.add_child(marker);marker.visible=false;marker_gizmos.append(marker)
 var floor_mesh := PlaneMesh.new();floor_mesh.size=Vector2(20,20)
 var floor_node := MeshInstance3D.new();floor_node.mesh=floor_mesh;var floor_material := StandardMaterial3D.new();floor_material.albedo_color=Color('#3a3e48');floor_material.roughness=.8;floor_node.material_override=floor_material;add_child(floor_node)
 var env := WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color('#242a35');env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.environment.ambient_light_color=Color.WHITE;env.environment.ambient_light_energy=.6;add_child(env)
 var sun := DirectionalLight3D.new();sun.rotation_degrees=Vector3(-50,-30,0);sun.light_energy=1.3;sun.shadow_enabled=true;add_child(sun)
 camera=Camera3D.new();camera.fov=55;add_child(camera);camera.current=true
 var canvas := CanvasLayer.new();add_child(canvas);label=Label.new();label.position=Vector2(20,20);canvas.add_child(label)
 select(-1)
func select(index: int) -> void:
 selected=clampi(index,-1,presentations.size()-1);distance=10.5 if selected<0 else 3.8
 var columns := 4 if presentations.size()>6 else 3
 for i in presentations.size():
  presentations[i].visible=selected<0 or selected==i
  presentations[i].position=Vector3((i%columns-(columns-1)*.5)*3.2,.42,(i/columns-.5)*3.4) if selected<0 else Vector3(0,.42,0)
 _caption()
func _caption() -> void:
 if label:label.text='KART COLLECTION / '+(('ALL %d'%presentations.size()) if selected<0 else names[selected])+'\n0: all   1-8: select   Left/right: cycle   Drag: orbit   Wheel: zoom\nF1/F2/F3/F4: front/rear/side/three-quarter   W: motion   Space: steering pose\nD: driver   M: attachment markers   Canonical palettes / development preview'
func _unhandled_input(event: InputEvent) -> void:
 if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):angle-=event.relative.x*.008;elevation=clampf(elevation+event.relative.y*.005,.08,1.1)
 if event is InputEventMouseButton and event.pressed:
  if event.button_index==MOUSE_BUTTON_WHEEL_UP:distance=maxf(2,distance-.3)
  if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:distance=minf(15,distance+.3)
 if event is InputEventKey and event.pressed:
  if event.keycode>=KEY_0 and event.keycode<=KEY_8:select(event.keycode-KEY_1)
  if event.keycode==KEY_RIGHT:select((selected+1)%presentations.size())
  if event.keycode==KEY_LEFT:select(posmod(selected-1,presentations.size()))
  if event.keycode==KEY_W:motion=not motion
  if event.keycode==KEY_SPACE:steering={0.0:-1.0,-1.0:1.0,1.0:0.0}[steering]
  if event.keycode==KEY_D:
   show_driver=not show_driver
   for visual in presentations:visual.driver.visible=show_driver
  if event.keycode==KEY_M:
   show_markers=not show_markers
   for marker in marker_gizmos:marker.visible=show_markers
  if event.keycode in [KEY_F1,KEY_F2,KEY_F3,KEY_F4]:angle={KEY_F1:PI,KEY_F2:0.,KEY_F3:PI/2,KEY_F4:.65}[event.keycode]
func _process(delta: float) -> void:
 if camera==null:return
 var target := Vector3(0,.7,0)
 camera.position=target+Vector3(sin(angle)*cos(elevation),sin(elevation),cos(angle)*cos(elevation))*distance;camera.look_at(target)
 for visual in presentations:
  if not visual.visible:continue
  visual.update_visual(delta,8 if motion else 0,steering)
  var propeller := visual.vehicle.find_child('PropellerPivot',true,false) as Node3D
  if propeller and motion:propeller.rotate_z(delta*4)
