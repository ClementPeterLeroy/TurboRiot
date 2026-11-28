extends Node3D
@export var catalog: Resource
var camera: Camera3D
var driver: Node3D
var standing: Node3D
var kart: Node3D
var angle := .65
var elevation := .32
var distance := 5.2
var animation_index := 0
var clock := 0.0
var animate_parts := false
var parts: Array[Node3D]=[]
func _ready() -> void:
 var character_asset: RosterAsset
 var kart_asset: RosterAsset
 for asset: RosterAsset in catalog.entries:
  var errors := RosterContract.validate(asset)
  for error in errors:push_error(error)
  if not errors.is_empty():return
  if asset.kind=='character' and character_asset==null:character_asset=asset
  if asset.kind=='kart' and kart_asset==null:kart_asset=asset
 if character_asset==null or kart_asset==null:push_error('Preview requires a character and kart resource');return
 standing=character_asset.scene.instantiate();add_child(standing);standing.position.x=-1.8
 var animator := RosterContract.find(standing,'AnimationPlayer') as AnimationPlayer
 animator.play('Standing_Idle')
 var empty_kart := kart_asset.scene.instantiate();add_child(empty_kart);empty_kart.position.x=1.8
 kart=kart_asset.scene.instantiate();add_child(kart);kart.position.z=-2.3
 driver=character_asset.scene.instantiate()
 kart.find_child('DriverAnchor',true,false).add_child(driver)
 _animation()
 for name in ['FrontLeft','FrontRight','RearLeft','RearRight','SteeringWheel']:parts.append(kart.find_child(name,true,false))
 camera=Camera3D.new();add_child(camera);camera.current=true
 var light := DirectionalLight3D.new();light.rotation_degrees=Vector3(-45,-35,0);light.light_energy=1.4;add_child(light)
 var env := WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color('#303440');env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.environment.ambient_light_color=Color.WHITE;env.environment.ambient_light_energy=.65;add_child(env)
 var label := Label.new();label.text='ROSTER WORKSHOP — visual prototype\nDrag: orbit   Wheel: zoom   1–4: views   Space: driving animation   W: wheel/pivot test\nLeft: standing     Right: empty kart     Back: seated pairing';label.position=Vector2(20,20)
 var canvas := CanvasLayer.new();add_child(canvas);canvas.add_child(label)
func _animation() -> void:
 var player := RosterContract.find(driver,'AnimationPlayer') as AnimationPlayer
 player.play(['Driving_Idle','Driving_Left','Driving_Right'][animation_index])
func _unhandled_input(event: InputEvent) -> void:
 if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):angle-=event.relative.x*.008;elevation=clampf(elevation+event.relative.y*.005,.05,1.1)
 if event is InputEventMouseButton and event.pressed:
  if event.button_index==MOUSE_BUTTON_WHEEL_UP:distance=maxf(2,distance-.3)
  if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:distance=minf(12,distance+.3)
 if event is InputEventKey and event.pressed:
  if event.keycode==KEY_SPACE:animation_index=(animation_index+1)%3;_animation()
  if event.keycode==KEY_W:animate_parts=not animate_parts
  if event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:angle={KEY_1:PI,KEY_2:0.,KEY_3:PI/2,KEY_4:.65}[event.keycode]
func _process(delta: float) -> void:
 if camera==null:return
 clock+=delta
 var target := Vector3(0,.6,-.9)
 camera.position=target+Vector3(sin(angle)*cos(elevation),sin(elevation),cos(angle)*cos(elevation))*distance
 camera.look_at(target)
 if animate_parts:
  for i in parts.size():
   if i<4:
    if i<2:parts[i].rotation.y=sin(clock)*.35
    var spin := parts[i].find_child(str(parts[i].name)+'Spin',false,false) as Node3D
    spin.rotation.x+=delta*3
   else:parts[i].rotation.z=sin(clock)*.4
