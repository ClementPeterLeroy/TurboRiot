"""Consolidate compatible render objects on export; preserve authoring sources,
vertex positions/topology, skin weights, materials and independent moving pivots.
No remodelling or gameplay geometry changes.
"""
from pathlib import Path
import bpy,json
ROOT=Path(__file__).resolve().parents[1]
reports={}
for kind,name in [('characters','rivet'),('karts','vandal')]:
 folder=ROOT/'assets'/kind/name
 bpy.ops.wm.open_mainfile(filepath=str(folder/'sources'/f'{name}.blend'))
 meshes=[o for o in bpy.context.scene.objects if o.type=='MESH' and not o.name.startswith('REFERENCE_')]
 triangles=sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in meshes)
 groups={}
 for o in meshes:groups.setdefault(o.parent,[]).append(o)
 for parent,objects in groups.items():
  if len(objects)<2:continue
  bpy.ops.object.select_all(action='DESELECT')
  for o in objects:o.select_set(True)
  bpy.context.view_layer.objects.active=objects[0];bpy.ops.object.join()
  objects[0].name='Render_'+('Body' if parent is None else parent.name)
 exported=[o for o in bpy.context.scene.objects if not o.name.startswith('REFERENCE_')]
 after=[o for o in exported if o.type=='MESH']
 # Bake neutral swatches into vertex colours so skin/steel/rubber retain their
 # appearance in one shared material. Purple remains a separate tintable slot.
 neutral=bpy.data.materials.new('NeutralVertexColours');neutral.use_nodes=True
 vertex=neutral.node_tree.nodes.new('ShaderNodeVertexColor');vertex.layer_name='NeutralColour'
 shader=neutral.node_tree.nodes.get('Principled BSDF');shader.inputs['Roughness'].default_value=.55
 neutral.node_tree.links.new(vertex.outputs['Color'],shader.inputs['Base Color'])
 tint_name='MechanicPurple' if kind=='characters' else 'TubularPurple'
 for o in after:
  colours=o.data.color_attributes.new(name='NeutralColour',type='FLOAT_COLOR',domain='CORNER')
  for polygon in o.data.polygons:
   material=o.data.materials[polygon.material_index]
   colour=(1,1,1,1) if material.name==tint_name else tuple(material.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value)
   for index in polygon.loop_indices:colours.data[index].color=colour
  for slot in range(len(o.data.materials)):
   if o.data.materials[slot].name!=tint_name:o.data.materials[slot]=neutral
 # Consolidate repeated material slots left by join.
 for o in after:
  materials=list(o.data.materials);unique=[];mapping=[]
  for m in materials:
   if m not in unique:unique.append(m)
   mapping.append(unique.index(m))
  indices=[mapping[p.material_index] for p in o.data.polygons]
  o.data.materials.clear()
  for m in unique:o.data.materials.append(m)
  for p,i in zip(o.data.polygons,indices):p.material_index=i
 total=sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in after)
 assert total==triangles
 bpy.ops.object.select_all(action='DESELECT')
 for o in exported:o.hide_set(False);o.select_set(True)
 bpy.ops.export_scene.gltf(filepath=str(folder/f'{name}.glb'),export_format='GLB',use_selection=True,export_yup=True,export_animations=True,export_animation_mode='ACTIONS',export_force_sampling=True,export_extras=True,export_cameras=False,export_lights=False)
 reports[name]={'triangles_before':triangles,'triangles_after':total,'objects_before':len(meshes),'render_objects_after':len(after),'material_surfaces':sum(len(o.data.materials) for o in after),'source_modified':False}
(ROOT/'artifacts/roster_integration_export.json').write_text(json.dumps(reports,indent=2));print('ROSTER_EXPORT',reports)
