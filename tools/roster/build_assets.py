"""Blender authoring seed. Explicit opt-in rebuild; never runs during Godot import.
Units metres, +Y forward, +Z up; glTF converts to Godot -Z forward/+Y up.
"""
from pathlib import Path
import bpy, math, json
from mathutils import Vector, Matrix
ROOT=Path(__file__).resolve().parents[2]
PURPLE=(.47,.21,.72,1);DARK=(.16,.145,.18,1)
materials={}
def mat(name,color):
 if name not in materials:
  color=tuple((v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4) for v in color[:3])+(1,)
  m=bpy.data.materials.new(name);m.diffuse_color=color;m.use_nodes=True
  m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=color
  m.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.55
  materials[name]=m
 return materials[name]
def reset():
 bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False);materials.clear()
 for group in [bpy.data.actions,bpy.data.meshes,bpy.data.armatures,bpy.data.materials]:
  for block in list(group):group.remove(block)
 bpy.context.scene.unit_settings.system='METRIC';bpy.context.scene.unit_settings.scale_length=1
 bpy.context.scene.render.fps=30
 bpy.context.scene['asset_contract']='Turbo Riot humanoid/kart v1; see docs/asset-contract.md'
def mesh(name,verts,faces,material):
 d=bpy.data.meshes.new(name);d.from_pydata(verts,[],faces);d.update();o=bpy.data.objects.new(name,d);bpy.context.collection.objects.link(o);o.data.materials.append(material);return o
def box(name,p,size,m):
 x,y,z=p;a,b,c=[v/2 for v in size]
 return mesh(name,[(x+i*a,y+j*b,z+k*c) for i,j,k in [(-1,-1,-1),(-1,-1,1),(-1,1,-1),(-1,1,1),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1)]],[(0,4,6,2),(1,3,7,5),(0,1,5,4),(2,6,7,3),(0,2,3,1),(4,5,7,6)],m)
def ribbon(name,points,radius,m,n=8):
 vs=[]
 for i,p in enumerate(points):
  tangent=Vector(points[min(i+1,len(points)-1)])-Vector(points[max(0,i-1)])
  tangent.normalize();u=tangent.cross(Vector((0,0,1)))
  if u.length<.01:u=tangent.cross(Vector((0,1,0)))
  u.normalize();v=tangent.cross(u).normalized()
  for k in range(n):vs.append(Vector(p)+radius*(math.cos(k*math.tau/n)*u+math.sin(k*math.tau/n)*v))
 faces=[tuple(range(n-1,-1,-1)),tuple(range((len(points)-1)*n,len(points)*n))]
 faces +=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(points)-1) for j in range(n)]
 return mesh(name,vs,faces,m)
def ellipsoid(name,p,size,m):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=12,ring_count=8,location=p);o=bpy.context.object;o.name=name;o.scale=size;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True);o.data.materials.append(m);return o
def empty(name,p,parent=None):
 o=bpy.data.objects.new(name,None);bpy.context.collection.objects.link(o);o.location=p;o.empty_display_size=.08;o.parent=parent;return o
def export(folder,name):
 folder=ROOT/folder;folder.mkdir(parents=True,exist_ok=True)
 for obj in bpy.context.scene.objects:
  if obj.type=='MESH' and not obj.name.startswith('REFERENCE_'):obj.name='Mesh_'+obj.name
 meshes=[o for o in bpy.context.scene.objects if o.type=='MESH' and not o.hide_render]
 report={'triangles':sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in meshes),'materials':len({m.name for o in meshes for m in o.data.materials}),'bones':sum(len(o.data.bones) for o in bpy.context.scene.objects if o.type=='ARMATURE'),'animations':[a.name for a in bpy.data.actions if a.users>0]}
 (folder/(name+'_metrics.json')).write_text(json.dumps(report,indent=2))
 sources=folder/'sources';sources.mkdir(exist_ok=True);(sources/'.gdignore').write_text('')
 bpy.context.preferences.filepaths.save_version=0
 bpy.ops.wm.save_as_mainfile(filepath=str(sources/(name+'.blend')))
 bpy.ops.object.select_all(action='DESELECT')
 for o in bpy.context.scene.objects:
  if not o.name.startswith('REFERENCE_'):o.hide_set(False);o.select_set(True)
 bpy.ops.export_scene.gltf(use_selection=True,filepath=str(folder/(name+'.glb')),export_format='GLB',export_yup=True,export_animations=True,export_animation_mode='ACTIONS',export_force_sampling=True,export_extras=True,export_cameras=False,export_lights=False)
 return report
BONES=[]
def bone(name,parent,h,t):BONES.append((name,parent,Vector(h),Vector(t)))
def character(styled):
 reset();BONES.clear();skin=mat('Skin' if styled else 'TemplateNeutral',(.65,.39,.26,1) if styled else (.45,.49,.54,1));cloth=mat('MechanicPurple' if styled else 'TemplateCloth',PURPLE if styled else (.35,.38,.42,1));dark=mat('Charcoal',DARK);silver=mat('Steel',(.48,.5,.55,1));accent=mat('Accent',(.72,.3,.94,1))
 bone('Root',None,(0,0,0),(0,0,.15));bone('Pelvis','Root',(0,0,.92),(0,0,1.08));bone('Spine','Pelvis',(0,0,1.08),(0,0,1.25));bone('Chest','Spine',(0,0,1.25),(0,0,1.43));bone('Neck','Chest',(0,0,1.43),(0,0,1.51));bone('Head','Neck',(0,0,1.51),(0,0,1.78))
 for side,s in [('L',-1),('R',1)]:
  bone('Shoulder.'+side,'Chest',(0,0,1.4),(s*.2,0,1.4));bone('UpperArm.'+side,'Shoulder.'+side,(s*.2,0,1.4),(s*.4,0,1.15));bone('Forearm.'+side,'UpperArm.'+side,(s*.4,0,1.15),(s*.53,0,.94));bone('Hand.'+side,'Forearm.'+side,(s*.53,0,.94),(s*.58,0,.84));bone('Thigh.'+side,'Pelvis',(s*.135,0,.94),(s*.14,0,.53));bone('Shin.'+side,'Thigh.'+side,(s*.14,0,.53),(s*.14,0,.14));bone('Foot.'+side,'Shin.'+side,(s*.14,0,.14),(s*.14,.19,.07))
 d=bpy.data.armatures.new('Humanoid');rig=bpy.data.objects.new('Humanoid',d);bpy.context.collection.objects.link(rig);bpy.context.view_layer.objects.active=rig;rig.select_set(True);bpy.ops.object.mode_set(mode='EDIT')
 for name,parent,h,t in BONES:
  b=d.edit_bones.new(name);b.head=h;b.tail=t
  if parent:b.parent=d.edit_bones[parent]
 bpy.ops.object.mode_set(mode='OBJECT');rig.show_in_front=True
 def bind(o,b):
  o.vertex_groups.new(name=b).add(list(range(len(o.data.vertices))),1,'REPLACE');o.modifiers.new('HumanoidSkin','ARMATURE').object=rig;o.parent=rig
 def part(name,p,size,m,b):o=ellipsoid(name,p,size,m);bind(o,b);return o
 part('JacketTorso',(0,0,1.25),(.23,.125,.24),cloth,'Chest');part('PelvisCloth',(0,0,.98),(.19,.13,.14),dark,'Pelvis');part('Head',(0,.005,1.635),(.145,.13,.185),skin,'Head');part('Neck',(0,0,1.47),(.065,.065,.08),skin,'Neck')
 for side,s in [('L',-1),('R',1)]:
  for b,r,m in [('UpperArm',.085,cloth),('Forearm',.065,skin),('Thigh',.1,dark),('Shin',.08,dark)]:
   name=b+'.'+side;spec=next(v for v in BONES if v[0]==name);o=ribbon(b+side,[spec[2],spec[2].lerp(spec[3],.5),spec[3]],r,m,10);bind(o,name)
   # Blend the joint rings to the adjacent deform bone; leave middle rings rigid.
   neighbor={'UpperArm':'Forearm','Forearm':'Hand','Thigh':'Shin','Shin':'Foot'}[b]+'.'+side
   group=o.vertex_groups.new(name=neighbor)
   for v in o.data.vertices:
    distance=(v.co-spec[3]).length
    weight=max(0,min(.5,(r*1.5-distance)/(r*1.5)*.5))
    if weight>0:group.add([v.index],weight,'REPLACE');o.vertex_groups[name].add([v.index],1-weight,'REPLACE')
  part('Glove'+side,(s*.555,0,.89),(.065,.055,.09),dark,'Hand.'+side)
  for j in range(4):part('Finger'+side+str(j),(s*(.54+j*.018),.025,.82),(.012,.025,.045),skin,'Hand.'+side)
  part('Boot'+side,(s*.14,.065,.105),(.105,.19,.11),dark,'Foot.'+side)
  if styled:
   part('ShoulderPad'+side,(s*.22,0,1.38),(.11,.13,.09),dark,'UpperArm.'+side);part('KneeGuard'+side,(s*.14,.08,.53),(.09,.04,.11),silver,'Shin.'+side)
   part('Eye'+side,(s*.052,.125,1.665),(.032,.014,.018),accent,'Head');part('Brow'+side,(s*.052,.126,1.705),(.04,.017,.012),dark,'Head')
 if styled:
  part('DarkUndershirt',(0,.108,1.24),(.115,.025,.18),dark,'Chest')
  for side in [-1,1]:part('RolledCuff'+str(side),(side*.4,0,1.15),(.09,.09,.055),cloth,'Forearm.'+('L' if side<0 else 'R'))
  bind(ribbon('WrenchJaw',[(-.25,-.08,1.04),(-.26,-.08,1.09),(-.22,-.08,1.12),(-.18,-.08,1.09),(-.19,-.08,1.04)],.014,silver,6),'Pelvis')
  part('Nose',(0,.137,1.645),(.025,.035,.045),skin,'Head');part('Mouth',(0,.127,1.58),(.045,.015,.009),dark,'Head')
  for i in range(5):
   # Solid tapered swept hair wedges rather than hair cards.
   x=-.13+i*.055;o=mesh('SweptHair'+str(i),[(x-.05,-.07,1.76),(x+.05,-.07,1.76),(x+.06,.08,1.76),(x-.05,.10,1.76),(x+.04,-.04,1.91+i*.008),(x+.06,.19,1.73-i*.015)],[(0,1,4),(1,2,5,4),(2,3,5),(3,0,4,5),(0,3,2,1)],cloth if i%2 else dark);bind(o,'Head')
  for name,p,size,m,b in [('Collar',(0,-.07,1.45),(.2,.07,.07),cloth,'Chest'),('ToolPouch',(.22,-.06,.95),(.08,.065,.12),dark,'Pelvis'),('Belt',(0,0,1.02),(.2,.14,.035),silver,'Pelvis'),('CheekMark',(-.09,.114,1.61),(.02,.01,.027),cloth,'Head')]:part(name,p,size,m,b)
  bind(box('WrenchStem',(-.22,-.08,.95),(.025,.025,.18),silver),'Pelvis')
 # Shared action library; driving targets are defined in pelvis-local coordinates.
 rest={name:(h,t) for name,parent,h,t in BONES}
 for action in ['Standing_Idle','Driving_Idle','Driving_Left','Driving_Right']:
  for pb in rig.pose.bones:pb.rotation_mode='QUATERNION';pb.matrix_basis=Matrix.Identity(4)
  a=bpy.data.actions.new(action);rig.animation_data_create();rig.animation_data.action=a
  for frame in [1,16,31]:
   desired={n:(h.copy(),t.copy()) for n,(h,t) in rest.items()}
   if action.startswith('Driving'):
    off=Vector((0,0,-.92));desired={n:(h+off,t+off) for n,(h,t) in rest.items()};desired['Root']=(Vector((0,0,0)),Vector((0,0,.15)))
    for side,s in [('L',-1),('R',1)]:
     shoulder=Vector((s*.2,0,.48));elbow=Vector((s*.26,.23,.26));hand=Vector((s*.17,.48,.29));hip=Vector((s*.135,0,.02));knee=Vector((s*.15,.39,-.08));ankle=Vector((s*.15,.66,-.32))
     for n,h,t in [('UpperArm',shoulder,elbow),('Forearm',elbow,hand),('Hand',hand,hand+Vector((0,.08,0))),('Thigh',hip,knee),('Shin',knee,ankle),('Foot',ankle,ankle+Vector((0,.14,-.025)))]:desired[n+'.'+side]=(h,t)
   pose_matrices={}
   for name,parent,h,t in BONES:
    head,tail=desired[name];q=(t-h).rotation_difference(tail-head);matrix=Matrix.Translation(head)@q.to_matrix().to_4x4()@d.bones[name].matrix_local.to_quaternion().to_matrix().to_4x4();pose_matrices[name]=matrix
    basis=d.bones[name].matrix_local.inverted()@matrix if parent is None else d.bones[name].matrix_local.inverted()@d.bones[parent].matrix_local@pose_matrices[parent].inverted()@matrix
    rig.pose.bones[name].matrix_basis=basis
   lean=0 if action in ['Standing_Idle','Driving_Idle'] else (.08 if action=='Driving_Left' else -.08)
   rig.pose.bones['Chest'].rotation_quaternion.rotate(__import__('mathutils').Quaternion((0,1,0),lean))
   if frame==16:rig.pose.bones['Chest'].scale=(1.008,1.008,1.008)
   else:rig.pose.bones['Chest'].scale=(1,1,1)
   for pb in rig.pose.bones:
    pb.keyframe_insert('location',frame=frame);pb.keyframe_insert('rotation_quaternion',frame=frame);pb.keyframe_insert('scale',frame=frame)
  a.use_fake_user=True
 rig.animation_data.action=None
 for pb in rig.pose.bones:pb.matrix_basis=Matrix.Identity(4)
 text=bpy.data.texts.new('README_ASSET_CONTRACT');text.write('A-pose; metre units; +Y forward/+Z up. Driving actions place pelvis at origin. See docs/asset-contract.md. Export GLB +Y Up, animations Actions, skins on, no cameras/lights. Reference guides are viewport-only and must not export.')
 guide=box('REFERENCE_Seat',(0,-.08,.32),(.5,.4,.08),dark);guide.hide_render=True;guide.hide_set(True)
 folder='assets/characters/rivet' if styled else 'assets/characters/shared';name='rivet' if styled else 'character_template';return export(folder,name)
def kart(styled):
 reset();purple=mat('TubularPurple',PURPLE if styled else (.35,.4,.45,1));rubber=mat('Rubber',DARK);steel=mat('Steel',(.45,.48,.52,1));black=mat('Engine',(.07,.07,.08,1))
 for s in [-1,1]:
  ribbon('SideFrame'+str(s),[(s*.5,-.8,-.02),(s*.6,-.5,-.02),(s*.6,.6,-.02),(s*.48,.92,.05)],.055,purple)
 ribbon('FrontBumper',[(-.5,.8,.06),(-.53,1,.12),(-.42,1.08,.2),(.42,1.08,.2),(.53,1,.12),(.5,.8,.06)],.065,purple)
 ribbon('FrontBar',[(-.48,1.02,.02),(.48,1.02,.02)],.04,purple)
 ribbon('RearFrame',[(-.45,-.55,.02),(-.45,-.64,.64),(-.33,-.68,.73),(.33,-.68,.73),(.45,-.64,.64),(.45,-.55,.02)],.065,purple)
 box('Floor',(0,.15,-.04),(.85,1.45,.07),purple);box('SeatBase',(0,-.28,.12),(.48,.46,.13),rubber);box('SeatBack',(0,-.48,.39),(.48,.12,.5),rubber);box('RearEngine',(0,-.82,.16),(.65,.3,.35),black)
 for axle,y in [('Front',.65),('Rear',-.65)]:
  for side,s in [('Left',-1),('Right',1)]:
   pivot=empty(axle+side,(s*.76,y,-.12));spin=empty(axle+side+'Spin',(0,0,0),pivot)
   # Lathed tyre cross-section, axle local X; geometry local to spin pivot.
   width=.125 if axle=='Front' else .16;vs=[];profile=[(-width,.18),(-width,.25),(-width*.8,.3),(width*.8,.3),(width,.25),(width,.18)]
   for x,r in profile:
    for j in range(20):vs.append((x,r*math.cos(j*math.tau/20),r*math.sin(j*math.tau/20)))
   faces=[(k*20+j,k*20+(j+1)%20,((k+1)%len(profile))*20+(j+1)%20,((k+1)%len(profile))*20+j) for k in range(len(profile)) for j in range(20)]
   o=mesh('Tyre_'+axle+side,vs,faces,rubber);o.parent=spin
   hub=ribbon('Hub_'+axle+side,[(-width,0,0),(width,0,0)],.12,purple,12);hub.parent=spin
 for s,label in [(-1,'Left'),(1,'Right')]:
  # Open lip + recessed dark bore, not a capped coloured cylinder.
  pts=[(s*.23,-.91,.24),(s*.23,-1.02,.24)]
  ribbon('ExhaustHousing'+label,pts,.105,purple,12);o=ellipsoid('ExhaustBore'+label,(s*.23,-1.026,.24),(.078,.006,.078),rubber)
  empty('Exhaust'+label,(s*.23,-1.04,.24))
 steering=empty('SteeringWheel',(0,.34,.51));points=[(.19*math.cos(j*math.tau/24),0,.19*math.sin(j*math.tau/24)) for j in range(25)];o=ribbon('SteeringRim',points,.025,purple);o.parent=steering
 for s in [-1,1]:o=ribbon('SteeringSpoke'+str(s),[(0,0,0),(s*.17,0,0)],.017,steel);o.parent=steering
 ribbon('SteeringColumn',[(0,.34,.51),(0,.64,.03)],.028,steel);box('Dashboard',(0,.45,.55),(.25,.1,.12),black)
 for s in [-1,1]:box('Pedal'+str(s),(s*.15,.66,-.03),(.09,.15,.035),rubber)
 for name,p in {'DriverAnchor':(0,-.14,.22),'LeftHandTarget':(-.17,.34,.51),'RightHandTarget':(.17,.34,.51),'LeftFootTarget':(-.15,.52,-.1),'RightFootTarget':(.15,.52,-.1)}.items():empty(name,p)
 guide=box('REFERENCE_CollisionEnvelope',(0,0,.1875),(1.25,2.1,.375),steel);guide.hide_render=True;guide.hide_set(True)
 text=bpy.data.texts.new('README_EXPORT');text.write('Metres +Y forward +Z up. Wheel centres x +/-0.76 y +/-0.65 z -0.12, radius .3. GLB +Y Up. Guides must not export. DriverAnchor is animated pelvis location, not standing feet. See docs/asset-contract.md')
 return export('assets/karts/vandal' if styled else 'assets/karts/shared','vandal' if styled else 'kart_template')
if __name__=='__main__':
 report={'character_template':character(False),'rivet':character(True),'kart_template':kart(False),'vandal':kart(True)}
 (ROOT/'artifacts/roster_asset_metrics.json').write_text(json.dumps(report,indent=2));print('ROSTER_ASSETS',report)
