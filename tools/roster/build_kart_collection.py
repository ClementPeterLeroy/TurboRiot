"""Five original kart authoring seeds. Explicit rebuild of NEW assets only.
Uses the shared template mechanics; no edits to Vandal or production pairing.
Blender +Y forward/+Z up, metres. Read docs/kart-collection.md before rebuilding.
"""
from pathlib import Path
import bpy,math,json,sys,importlib.util,hashlib
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[2]
spec=importlib.util.spec_from_file_location('asset_helpers',ROOT/'tools/roster/build_assets.py');h=importlib.util.module_from_spec(spec);spec.loader.exec_module(h)
mesh,box,tube,egg,empty=h.mesh,h.box,h.ribbon,h.ellipsoid,h.empty
IDS=['stardust','grand_prix','deep_sea','spark','wildfire']
PALETTES={'stardust':['6ADCF2','279BC5','EDF9FF'],'grand_prix':['193D85','142448','EFE4C9'],'deep_sea':['174C35','168F89','80DCD5'],'spark':['FFCF00','292B30','64E8F7'],'wildfire':['D91F32','FF6820','FFAC35']}
def colour(code):return tuple(int(code[i:i+2],16)/255 for i in (0,2,4))+(1,)
def material(name,code,emission=False,alpha=1):
 m=h.mat(name,colour(code));bs=m.node_tree.nodes['Principled BSDF']
 if emission:bs.inputs['Emission Color'].default_value=bs.inputs['Base Color'].default_value;bs.inputs['Emission Strength'].default_value=.8
 if alpha<1:bs.inputs['Alpha'].default_value=alpha;m.surface_render_method='DITHERED'
 return m
# Polygonal lofts/panels are authored volumes, with real open cockpit cutouts.
def loft(name,sections,m,n=20):
 vs=[(width*math.cos(j*math.tau/n),y,centre+height*math.sin(j*math.tau/n)) for y,width,centre,height in sections for j in range(n)]
 fs=[tuple(range(n-1,-1,-1)),tuple(range((len(sections)-1)*n,len(sections)*n))]
 fs +=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(sections)-1) for j in range(n)]
 o=mesh(name,vs,fs,m);return o
def prism(name,outline,depth,m,axis=2):
 vs=[]
 for delta in [-depth/2,depth/2]:
  for point in outline:
   v=list(point);v[axis]+=delta;vs.append(tuple(v))
 n=len(outline)
 return mesh(name,vs,[tuple(range(n-1,-1,-1)),tuple(range(n,2*n))]+[(j,(j+1)%n,(j+1)%n+n,j+n) for j in range(n)],m)
def bevelbox(name,p,size,m,amount=.04):
 o=box(name,p,size,m);mod=o.modifiers.new('ManufacturedChamfer','BEVEL');mod.width=amount;mod.segments=2
 bpy.context.view_layer.objects.active=o;mod2=o.modifiers.new('WeightedNormals','WEIGHTED_NORMAL');bpy.ops.object.modifier_apply(modifier=mod.name);bpy.ops.object.modifier_apply(modifier=mod2.name);return o
def outward(o):
 import bmesh
 bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(o.data);bm.free()
def open_cockpit(o):
 cutter=box('TEMP_Cockpit', (0,-.025,.75),(.61,1.0,1.2),dark)
 mod=cutter.modifiers.new('RoundedOpening','BEVEL');mod.width=.09;mod.segments=3;bpy.context.view_layer.objects.active=cutter;bpy.ops.object.modifier_apply(modifier=mod.name)
 outward(cutter);outward(o)
 bpy.context.view_layer.objects.active=o;mod=o.modifiers.new('DriverWell','BOOLEAN');mod.operation='DIFFERENCE';mod.solver='EXACT';mod.object=cutter;bpy.ops.object.modifier_apply(modifier=mod.name);bpy.data.objects.remove(cutter,do_unlink=True)
 cutter=box('TEMP_Footwell',(0,.19,-.14),(.48,1.30,.46),dark)
 outward(cutter)
 bpy.context.view_layer.objects.active=o;mod=o.modifiers.new('LowFootwell','BOOLEAN');mod.operation='DIFFERENCE';mod.solver='EXACT';mod.object=cutter;bpy.ops.object.modifier_apply(modifier=mod.name);bpy.data.objects.remove(cutter,do_unlink=True)
def ring(name,centre,radius,thickness,m,plane='YZ',n=24):
 points=[]
 for j in range(n+1):
  a=j*math.tau/n;v=(0,radius*math.cos(a),radius*math.sin(a)) if plane=='YZ' else (radius*math.cos(a),0,radius*math.sin(a))
  points.append(tuple(Vector(centre)+Vector(v)))
 return tube(name,points,thickness,m,8)
def foundation(id):
 bpy.ops.wm.open_mainfile(filepath=str(ROOT/'assets/karts/shared/sources/kart_template.blend'));h.materials.clear()
 # Keep only common mechanical interfaces; no Vandal frame/body is reused.
 for o in list(bpy.context.scene.objects):
  keep=o.type=='EMPTY' or o.name.startswith('REFERENCE_') or o.parent is not None or any(t in o.name for t in ['Floor','SeatBase','SeatBack','SteeringColumn','Dashboard','Pedal'])
  if not keep:bpy.data.objects.remove(o,do_unlink=True)
 global paint,secondary,accent,dark,steel,light
 paint=material('BodyPaint',PALETTES[id][0]);secondary=material('Secondary',PALETTES[id][1]);accent=material('Accent',PALETTES[id][2]);dark=material('SharedCharcoal','292B30');steel=material('SharedMetal','BFC4CA');light=material('LampEmission','EDF9FF',True)
 for o in bpy.context.scene.objects:
  if o.type!='MESH':continue
  for i,m in enumerate(o.data.materials):
   if m and m.name.startswith('TubularPurple'):o.data.materials[i]=paint if 'Floor' not in o.name else dark
 for o in bpy.context.scene.objects:
  if o.type=='MESH' and 'Floor' in o.name:
   for vertex in o.data.vertices:vertex.co.z-=.21
  if o.type=='MESH' and 'Pedal' in o.name:
   for vertex in o.data.vertices:vertex.co.z-=.16
 # Compact axle supports sit inside the common wheels; they do not add physics.
 for y in [-.65,.65]:tube('AxleSupport'+str(y),[(-.68,y,-.12),(.68,y,-.12)],.035,steel,8)
 for o in bpy.context.scene.objects:
  if o.name.startswith('Exhaust') and o.type=='EMPTY':o.location=( -.23 if o.name=='ExhaustLeft' else .23,-1.03,.24)
def stardust():
 body=loft('TeardropHull',[(1.04,.035,.07,.10),(.94,.22,.08,.16),(.72,.40,.08,.19),(.4,.51,.10,.21),(0,.56,.10,.23),(-.4,.53,.12,.25),(-.75,.42,.13,.20),(-.98,.18,.14,.12)],paint,24);open_cockpit(body)
 for s in [-1,1]:
  # Broad swept surfaces, not Wildfire's jagged teeth.
  prism('SweptSide'+str(s),[(s*.35,.7,.12),(s*.56,.22,.14),(s*.59,-.37,.20),(s*.44,-.91,.37),(s*.3,-.98,.40),(s*.39,-.4,.27)],.055,secondary)
  prism('CometFin'+str(s),[(s*.38,-.48,.25),(s*.49,-.78,.35),(s*.43,-1.02,.61),(s*.34,-.91,.41)],.065,paint)
  egg('IntegratedHeadlight'+str(s),(s*.20,.84,.22),(.085,.026,.035),light)
  ring('ThrusterRing'+str(s),(s*.22,-.94,.22),.10,.025,accent,'XZ',16)
  egg('ThrusterRecess'+str(s),(s*.22,-.945,.22),(.073,.012,.073),dark)
def grand_prix():
 body=loft('TorpedoCoachwork',[(1.04,.17,.09,.13),(.96,.25,.09,.19),(.72,.35,.10,.24),(.42,.38,.10,.25),(0,.4,.11,.25),(-.45,.41,.15,.29),(-.76,.36,.16,.30),(-1.0,.14,.15,.18)],paint,24);open_cockpit(body)
 # Inlaid cream bonnet stripe follows the measured hood crown, not a decal/logo.
 stripe=[(1.04,.23),(.96,.29),(.72,.35),(.49,.363)]
 for i in range(len(stripe)-1):
  y,z=stripe[i];yy,zz=stripe[i+1]
  prism('BonnetStripe'+str(i),[(-.04,y,z),(.04,y,z),(.04,yy,zz),(-.04,yy,zz)],.008,accent)
 grille=egg('RadiatorRecess',(0,1.044,.12),(.145,.02,.078),dark)
 points=[(.16*math.cos(j*math.tau/24),1.05,.12+.09*math.sin(j*math.tau/24)) for j in range(25)];tube('OvalRadiatorSurround',points,.016,steel)
 for x in [-.1,-.05,0,.05,.1]:tube('GrilleSlat'+str(x),[(x,1.065,.065),(x,1.065,.17)],.007,steel,5)
 for s in [-1,1]:
  tube('SideExhaust'+str(s),[(s*.43,.48,.02),(s*.48,.10,.03),(s*.49,-.65,.11),(s*.34,-1.0,.24)],.035,steel,10)
  for y in [-.65,.65]:tube('Wishbone'+str(s)+str(y),[(s*.3,y+.12,.0),(s*.67,y,-.12),(s*.3,y-.12,0)],.018,steel,6)
  egg('Mirror'+str(s),(s*.4,.41,.42),(.045,.035,.045),steel)
 # Low windscreen leaves hands and head above the body; pale cyan opaque visor.
 prism('VintageWindscreen',[(-.25,.49,.30),(.25,.49,.30),(.2,.48,.44),(-.2,.48,.44)],.015,material('Windscreen','80DCD5',alpha=.32))
def deep_sea():
 body=loft('SubmarinePressureHull',[(1.02,.08,.19,.14),(.94,.26,.2,.25),(.74,.39,.22,.32),(.48,.50,.25,.38),(.17,.55,.26,.41),(-.17,.55,.26,.41),(-.48,.48,.25,.37),(-.74,.35,.24,.30),(-.96,.13,.23,.17)],paint,28);open_cockpit(body)
 for s in [-1,1]:
  tube('HullSeam'+str(s),[(s*x,y,.18) for y,x in [(.96,.20),(.75,.38),(.45,.49),(0,.55),(-.45,.47),(-.75,.32),(-.95,.12)]],.014,secondary)
  for y in [-.25,.22]:
   centre=(s*.528,y,.4);ring('PortholeFrame'+str(s)+str(y),centre,.115,.025,secondary)
   # Glass discs are recessed into thick circular rims and do not cross the cockpit.
   egg('PortholeGlass'+str(s)+str(y),(s*.53,y,.4),(.014,.096,.096),accent)
  for i in range(11):
   y=-.72+i*.145;x=.53*math.sqrt(max(.1,1-(y/.98)**2))
   bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=.016,location=(s*x,y,.20));bpy.context.object.name='SeamRivet';bpy.context.object.data.materials.append(steel)
  prism('Stabilizer'+str(s),[(s*.43,.08,.05),(s*.64,-.1,.05),(s*.54,-.43,.05),(s*.4,-.38,.05)],.045,secondary)
  ring('FrontLightRim'+str(s),(s*.28,.91,.23),.055,.013,material('Cream','EFE4C9'),'XZ',16)
  egg('FrontLightRecess'+str(s),(s*.28,.915,.23),(.043,.012,.043),dark)
 # Forward observation glass is partial/open-topped so the driver stays visible.
 frame=[(-.31,.51,.35),(-.29,.59,.51),(-.18,.65,.59),(0,.67,.62),(.18,.65,.59),(.29,.59,.51),(.31,.51,.35)]
 tube('ObservationFrame',frame,.021,secondary)
 glass=mesh('CurvedObservationGlass',[(x,y,z) for x,y,z in frame]+[(x,y,.28) for x,y,z in frame],[(i,i+1,i+1+len(frame),i+len(frame)) for i in range(len(frame)-1)],material('ObservationGlass','80DCD5',alpha=.25))
 tube('AnglerStalk',[(-.34,-.46,.59),(-.34,-.42,.83),(-.32,-.25,.99),(-.29,.01,1.05),(-.25,.24,1.0),(-.22,.38,.89)],.026,secondary,10)
 egg('AnglerLamp',(-.22,.4,.86),(.075,.075,.075),light)
 prop=empty('PropellerPivot',(0,-1.025,.31))
 hub=egg('PropellerHub',(0,0,0),(.08,.07,.08),material('Brass','E8CD43'));hub.parent=prop
 for i in range(3):
  a=i*math.tau/3
  outline=[]
  for r,offset in [(.045,-.28),(.22,-.26),(.26,.03),(.20,.28),(.09,.34)]:outline.append((r*math.cos(a+offset),-.025,r*math.sin(a+offset)))
  blade=prism('PropellerBlade'+str(i),outline,.025,h.materials['Brass'],axis=1);blade.parent=prop
 egg('FrontFixture',(0,1.02,.18),(.065,.05,.045),secondary)
def spark():
 # Squared chamfered nose is deliberately unlike Wildfire's long arrowhead.
 bevelbox('SquaredNose',(0,.75,.12),(.91,.55,.27),paint,.08)
 bevelbox('IndustrialBumper',(0,1.015,-.015),(1.10,.16,.13),dark,.035)
 for s in [-1,1]:
  bevelbox('FrontLampHousing'+str(s),(s*.32,.99,.14),(.26,.12,.17),paint,.025)
  box('RectangularLamp'+str(s),(s*.32,1.054,.15),(.17,.008,.075),light)
  tube('ElectricPowerCell'+str(s),[(s*.46,-.30,.13),(s*.46,.36,.13)],.11,dark,16)
  for y in [-.3,.02,.34]:ring('CellCollar'+str(s)+str(y),(s*.46,y,.13),.112,.025,steel,'XZ',16)
  for x in [-.055,.055]:box('PowerIndicator'+str(s)+str(x),(s*(.46+x),.02,.242),(.03,.30,.014),material('CyanPowerEmission','64E8F7',True))
  bevelbox('SideSill'+str(s),(s*.48,0,-.04),(.18,.80,.12),paint,.025)
  tube('PowerCable'+str(s),[(s*.46,-.3,.16),(s*.5,-.52,.18),(s*.35,-.73,.31)],.022,secondary)
 bevelbox('RearBattery',(0,-.79,.30),(.78,.34,.47),dark,.06)
 for s in [-1,1]:bevelbox('BatteryClamp'+str(s),(s*.25,-.79,.30),(.075,.39,.5),paint,.025)
 for z in [.20,.32,.44]:box('BatteryStatus'+str(z),(0,-.966,z),(.29,.012,.035),h.materials['CyanPowerEmission'])
 for x in [-.2,0,.2]:box('NoseVent'+str(x),(x,.75,.262),(.09,.17,.01),dark)
def wildfire():
 # Sculpted wedge panels with actual flame-shaped fins; no permanent particles.
 prism('ArrowheadBonnet',[(0,1.07,-.01),(-.42,.63,.12),(-.28,.46,.32),(0,.56,.39),(.28,.46,.32),(.42,.63,.12)],.07,paint)
 for s in [-1,1]:
  prism('FrontSplitter'+str(s),[(0,1.08,-.08),(s*.46,.84,-.08),(s*.43,.63,-.04),(s*.30,.67,-.025)],.04,dark)
  prism('AngularHeadlight'+str(s),[(s*.13,.87,.13),(s*.40,.68,.16),(s*.24,.67,.25)],.012,light)
  prism('JaggedSide'+str(s),[(s*.34,.52,.09),(s*.55,.18,.11),(s*.47,-.10,.22),(s*.57,-.38,.28),(s*.42,-.86,.35),(s*.34,-.84,.16)],.065,paint)
  prism('FlameFin'+str(s),[(s*.44,-.15,.16),(s*.48,-.46,.35),(s*.43,-.56,.48),(s*.47,-.87,.76),(s*.35,-.78,.68),(s*.34,-.57,.41),(s*.38,-.35,.42)],.065,paint)
  prism('FlameInlay'+str(s),[(s*.475,-.31,.21),(s*.493,-.49,.37),(s*.455,-.57,.48),(s*.48,-.83,.70),(s*.42,-.65,.48),(s*.44,-.50,.29)],.02,secondary)
 bevelbox('RearExhaustHousing',(0,-.86,.15),(.63,.29,.29),dark,.025)
 for s in [-1,1]:
  ring('ExhaustHex'+str(s),(s*.22,-1.015,.22),.095,.025,secondary,'XZ',6)
  egg('DarkExhaustBore'+str(s),(s*.22,-1.02,.22),(.065,.01,.06),dark)
  prism('BonnetFlare'+str(s),[(0,1.03,.045),(s*.20,.71,.25),(s*.10,.75,.28),(s*.09,.61,.36),(0,.76,.27)],.012,secondary)
def finish(id):
 folder=ROOT/'assets/karts'/id;source=folder/'sources';source.mkdir(parents=True,exist_ok=True);(source/'.gdignore').write_text('')
 # Repair normals from authored face winding, including Boolean boundaries.
 for o in bpy.context.scene.objects:
  if o.type=='MESH':
   import bmesh
   bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.triangulate(bm,faces=list(bm.faces));tiny=[face for face in bm.faces if face.calc_area()<1e-8]
   if tiny:bmesh.ops.delete(bm,geom=tiny,context='FACES_ONLY')
   bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(o.data);bm.free()
 text=bpy.data.texts.new('KART_AUTHORING_NOTES');text.write(f'{id}: metre scale +Y forward +Z up. Common wheelbase 1.3m, radius .3m. Preserve DriverAnchor and all named interfaces. Export selected non-REFERENCE objects GLB +Y Up; no cameras/lights; extras on. Source editable; generator overwrites only this new source. See docs/kart-collection.md')
 bpy.context.preferences.filepaths.save_version=0;bpy.ops.wm.save_as_mainfile(filepath=str(source/(id+'.blend')))
 meshes=[o for o in bpy.context.scene.objects if o.type=='MESH' and not o.name.startswith('REFERENCE_')]
 triangles=sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in meshes);groups={}
 for o in meshes:groups.setdefault(o.parent,[]).append(o)
 for parent,parts in groups.items():
  if len(parts)<2:continue
  bpy.ops.object.select_all(action='DESELECT')
  for o in parts:o.select_set(True)
  bpy.context.view_layer.objects.active=parts[0];bpy.ops.object.join();parts[0].name='Render_'+('Body' if parent is None else parent.name)
 after=[o for o in bpy.context.scene.objects if o.type=='MESH' and not o.name.startswith('REFERENCE_')]
 # Keep emissive/window materials separate; bake other colours into shared neutral vertices.
 neutral=material('NeutralVertexColours','FFFFFF');node=neutral.node_tree.nodes.new('ShaderNodeVertexColor');node.layer_name='NeutralColour';neutral.node_tree.links.new(node.outputs['Color'],neutral.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
 for o in after:
  colors=o.data.color_attributes.new(name='NeutralColour',type='FLOAT_COLOR',domain='CORNER')
  for p in o.data.polygons:
   m=o.data.materials[p.material_index];bs=m.node_tree.nodes['Principled BSDF'];keep=m==paint or bs.inputs['Metallic'].default_value>.1 or bs.inputs['Emission Strength'].default_value>0 or bs.inputs['Alpha'].default_value<1
   for idx in p.loop_indices:colors.data[idx].color=(1,1,1,1) if keep else bs.inputs['Base Color'].default_value
  for i,m in enumerate(o.data.materials):
   bs=m.node_tree.nodes['Principled BSDF']
   if m!=paint and bs.inputs['Metallic'].default_value<=.1 and bs.inputs['Emission Strength'].default_value==0 and bs.inputs['Alpha'].default_value==1:o.data.materials[i]=neutral
  old=list(o.data.materials);unique=[];mapping=[]
  for m in old:
   if m not in unique:unique.append(m)
   mapping.append(unique.index(m))
  indices=[mapping[p.material_index] for p in o.data.polygons];o.data.materials.clear()
  for m in unique:o.data.materials.append(m)
  for p,i in zip(o.data.polygons,indices):p.material_index=i
 # Identical front/rear wheel pairs share mesh data while pivots remain separate.
 shared={}
 for o in after:
  data=o.data;data.update()
  payload={'vertices':[list(v.co) for v in data.vertices],'faces':[list(p.vertices) for p in data.polygons],'smooth':[p.use_smooth for p in data.polygons],'materials':[m.name for m in data.materials],'normals':[list(n.vector) for n in data.corner_normals],'colours':[list(c.color) for c in data.color_attributes['NeutralColour'].data],'uv':[[list(c.uv) for c in layer.data] for layer in data.uv_layers]}
  key=hashlib.sha256(json.dumps(payload,sort_keys=True).encode()).hexdigest()
  if key in shared:o.data=shared[key]
  else:shared[key]=data
 exported=[o for o in bpy.context.scene.objects if not o.name.startswith('REFERENCE_')]
 bpy.ops.object.select_all(action='DESELECT')
 for o in exported:o.hide_set(False);o.select_set(True)
 bpy.ops.export_scene.gltf(filepath=str(folder/(id+'.glb')),export_format='GLB',use_selection=True,export_yup=True,export_extras=True,export_animations=False,export_cameras=False,export_lights=False)
 return {'triangles':triangles,'render_objects':len(after),'unique_mesh_resources':len({o.data.as_pointer() for o in after}),'materials':len({m.name for o in after for m in o.data.materials}),'material_surfaces':sum(len(o.data.materials) for o in after),'source':str((source/(id+'.blend')).relative_to(ROOT)).replace('\\','/'),'glb':str((folder/(id+'.glb')).relative_to(ROOT)).replace('\\','/')}
if __name__=='__main__':
 report={}
 for id in IDS:foundation(id);globals()[id]();report[id]=finish(id)
 (ROOT/'artifacts/kart_collection_metrics.json').write_text(json.dumps(report,indent=2));print('KART_COLLECTION',report)
