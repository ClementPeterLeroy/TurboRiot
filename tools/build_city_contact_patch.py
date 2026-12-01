"""Bake the sampled City Square contact patch without changing visual meshes.

Input: .godot/v075_contacts/bake_input.json from sample_city_contact_patch.gd.
The original scene's embedded collision resource remains the authoring baseline.
"""
import json
import math
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def clip(poly, axis, value, sign):
    result = []
    for a, b in zip(poly, poly[1:] + poly[:1]):
        da, db = (a[axis]-value)*sign, (b[axis]-value)*sign
        if da >= 0:
            result.append(a)
        if (da >= 0) != (db >= 0):
            t = da/(da-db)
            result.append([a[j]+(b[j]-a[j])*t for j in range(3)])
    return result

def triangles(poly):
    for j in range(1,len(poly)-1):
        a,b,c = [[struct.unpack("f",struct.pack("f",float(x)))[0] for x in v] for v in [poly[0],poly[j],poly[j+1]]]
        u=[b[k]-a[k] for k in range(3)];v=[c[k]-a[k] for k in range(3)]
        cross=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]]
        if sum(x*x for x in cross)>=1e-12:
            yield a,b,c

def write_shape(path, faces):
    numbers=', '.join(format(v,'.17g') for p in faces for v in p)
    path.write_text('[gd_resource type="ConcavePolygonShape3D" format=3]\n\n[resource]\ndata = PackedVector3Array('+numbers+')\n')

def main():
    data=json.loads((ROOT/'.godot/v075_contacts/bake_input.json').read_text())
    width,depth,step=data['width'],data['depth'],data['step']
    heights=data['heights'];mask=[];grid=[]
    origin=[-110.5,2.0,112.0]
    for z in range(depth-1):
        row=[]
        for x in range(width-1):
            ids=[z*width+x,z*width+x+1,(z+1)*width+x+1,(z+1)*width+x]
            valid=all(heights[i] is not None for i in ids) and data.get("valid_cells",[True]*((width-1)*(depth-1)))[z*(width-1)+x];row.append(valid)
            if valid:
                quad=[[data['x0']+(i%width)*step,heights[i],data['z0']+(i//width)*step] for i in ids]
                grid.extend([[quad[j][k]-origin[k] for k in range(3)] for j in [0,1,2,0,2,3]])
        mask.append(row)
    # Disjoint rectangles exactly cover valid cells; no footprint erosion or
    # new pavement is introduced. Original collision remains in their complement.
    rectangles=[];active={}
    for z,row in enumerate(mask):
        runs=[];x=0
        while x<len(row):
            if not row[x]:x+=1;continue
            start=x
            while x<len(row) and row[x]:x+=1
            runs.append((start,x))
        following={}
        for run in runs:
            if run in active:
                index=active[run];rectangles[index][3]=z+1
            else:
                index=len(rectangles);rectangles.append([run[0],run[1],z,z+1])
            following[run]=index
        active=following
    rectangles=[[data['x0']+a*step,data['x0']+b*step,data['z0']+c*step,data['z0']+d*step] for a,b,c,d in rectangles]
    outside=[];raw=data['faces']
    for i in range(0,len(raw),3):
        parts=[raw[i:i+3]]
        for x0,x1,z0,z1 in rectangles:
            remaining=[]
            for part in parts:
                if max(v[0] for v in part)<=x0 or min(v[0] for v in part)>=x1 or max(v[2] for v in part)<=z0 or min(v[2] for v in part)>=z1:
                    remaining.append(part);continue
                inner=part
                for axis,value,sign in [(0,x0,1),(0,x1,-1),(2,z0,1),(2,z1,-1)]:
                    if not inner:break
                    outer=clip(inner,axis,value,-sign)
                    if len(outer)>=3:remaining.append(outer)
                    inner=clip(inner,axis,value,sign)
            parts=remaining
        for part in parts:
            for tri in triangles(part):outside.extend(tri)
    directory=ROOT/'resources/tracks/city_square'
    write_shape(directory/'paved_contact_outside.tres',outside)
    write_shape(directory/'garden_avenue_contact.tres',grid)
    report={'bounds_xz':[-146,-75,80,144],'step':step,'origin':origin,'valid_cells':sum(sum(r) for r in mask),'rectangles':rectangles,'maximum_retained_center_height_error':data.get('maximum_retained_center_height_error'), 'original_triangles':len(raw)//3,'outside_triangles':len(outside)//3,'patch_triangles':len(grid)//3}
    (ROOT/'artifacts/v075_city_contact_bake.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps({k:v for k,v in report.items() if k!='rectangles'},indent=2))

if __name__=='__main__':main()
