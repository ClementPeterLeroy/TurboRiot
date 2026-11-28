"""Read-only Blender steering-envelope audit of the five new sources.
Checks actual triangle intersections, excluding intentional axle/hub connections.
"""
from pathlib import Path
import bpy,json,math
from mathutils.bvhtree import BVHTree
ROOT=Path(__file__).resolve().parents[1]
IDS=['stardust','grand_prix','deep_sea','spark','wildfire','alleycat','sovereign']
def tree(objects):
 vertices=[];triangles=[]
 for obj in objects:
  obj.data.calc_loop_triangles();offset=len(vertices)
  vertices.extend(obj.matrix_world@v.co for v in obj.data.vertices)
  triangles.extend(tuple(offset+i for i in t.vertices) for t in obj.data.loop_triangles)
 return BVHTree.FromPolygons(vertices,triangles,all_triangles=True)
checks=[];cases=[]
for id in IDS:
 bpy.ops.wm.open_mainfile(filepath=str(ROOT/'assets/karts'/id/'sources'/f'{id}.blend'))
 wheel_names=['FrontLeft','FrontRight','RearLeft','RearRight']
 meshes=[o for o in bpy.context.scene.objects if o.type=='MESH' and not o.name.startswith('REFERENCE_')]
 wheel_meshes=[o for o in meshes if o.parent and o.parent.name.endswith('Spin')]
 body=[o for o in meshes if o not in wheel_meshes and 'AxleSupport' not in o.name and 'Wishbone' not in o.name]
 body_tree=tree(body)
 for name in wheel_names:
  pivot=bpy.data.objects[name];spin=bpy.data.objects[name+'Spin'];parts=[o for o in wheel_meshes if o.parent==spin]
  for degrees in [-28,0,28] if name.startswith('Front') else [0]:
   pivot.rotation_euler.z=math.radians(degrees);bpy.context.view_layer.update()
   overlaps=tree(parts).overlap(tree(body))
   cases.append({'kart':id,'wheel':name,'degrees':degrees,'triangle_contacts':len(overlaps)})
   checks.append({'passed':not overlaps,'message':f'{id} {name} {degrees} wheel clears static body'})
  pivot.rotation_euler.z=0;bpy.context.view_layer.update()
report={'checks':len(checks),'failures':sum(not c['passed'] for c in checks),'results':checks,'cases':cases,'intentional_axle_and_wishbone_hub_connections_excluded':True}
(ROOT/'artifacts/eight_kart_clearance.json').write_text(json.dumps(report,indent=2));print('KART_CLEARANCE',report['checks'],report['failures'])
for case in cases:
 if case['triangle_contacts']:print('CONTACT',case)
if report['failures']:raise RuntimeError('Wheel/body intersections need correction')
