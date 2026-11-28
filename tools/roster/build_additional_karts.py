"""Alleycat/Sovereign authoring; rebuilds only these two generated asset sets.
No character work. Shared mechanics/exports from the established kart pipeline.
"""
from pathlib import Path
import importlib.util,bpy,math,json
ROOT=Path(__file__).resolve().parents[2]
spec=importlib.util.spec_from_file_location('kart_tools',ROOT/'tools/roster/build_kart_collection.py');g=importlib.util.module_from_spec(spec);spec.loader.exec_module(g)
g.PALETTES.update(alleycat=['F28ACB','C34C96','F7BDE0'],sovereign=['25252A','111216','E6CC82'])
def arches(paint,trim=None):
 # Hollow-volume shell, concentric with the standard wheel. Front arch steers
 # with its axle but remains independent of tyre rotation.
 for axle,y in [('Front',.65),('Rear',-.65)]:
  for side,s in [('Left',-1),('Right',1)]:
   pivot=bpy.data.objects[axle+side];width=.17 if axle=='Front' else .20
   vs=[];steps=16
   for x,r in [(-width,.335),(width,.335),(-width,.38),(width,.38)]:
    for i in range(steps+1):
     a=i*math.pi/steps;vs.append((x,r*math.cos(a),r*math.sin(a)))
   n=steps+1;faces=[]
   for i in range(steps):
    for a,b in [(0,1),(2,0),(1,3),(3,2)]:faces.append((a*n+i,b*n+i,b*n+i+1,a*n+i+1))
   faces.extend([(0,n,3*n,2*n),(steps,2*n-1,4*n-1,3*n-1)])
   o=g.mesh('CoachFender'+axle+side,vs,faces,paint);o.parent=pivot
   if axle=='Rear':
    bpy.context.view_layer.update();matrix=o.matrix_world.copy();o.parent=None;o.matrix_world=matrix
   if trim:
    # Trim on the outside edge, below the arch crown.
    x=s*(width+.002)
    points=[(x,.382*math.cos(i*math.pi/steps),.382*math.sin(i*math.pi/steps)) for i in range(steps+1)]
    o=g.tube('FenderTrim'+axle+side,points,.012,trim,6);o.parent=pivot
    if axle=='Rear':
     bpy.context.view_layer.update();matrix=o.matrix_world.copy();o.parent=None;o.matrix_world=matrix

def alleycat():
 g.foundation('alleycat');p=g.paint;dark=g.dark
 body=g.loft('CompactStreetBody',[(1.02,.10,.07,.12),(.89,.23,.08,.17),(.63,.31,.09,.18),(.35,.37,.08,.19),(-.1,.38,.08,.2),(-.45,.36,.10,.22),(-.75,.32,.12,.23),(-.99,.19,.12,.16)],p,20);g.open_cockpit(body)
 arches(p)
 g.bevelbox('CompactBumper',(0,1.01,-.035),(.77,.115,.12),g.secondary,.035)
 for s in [-1,1]:
  panel=g.bevelbox('StreetSidePanel'+str(s),(s*.405,0,.055),(.14,.76,.17),p,.035)
  for i,y in enumerate([-.17,0,.17]):
   cutter=g.box('TEMP_ClawCut',(0,0,0),(.075,.034,.14),dark);cutter.location=(s*.469,y,.075);cutter.rotation_euler.x=.4;g.outward(cutter);g.outward(panel)
   bpy.context.view_layer.objects.active=panel;mod=panel.modifiers.new('RecessedClaw'+str(i),'BOOLEAN');mod.solver='EXACT';mod.operation='DIFFERENCE';mod.object=cutter;bpy.ops.object.modifier_apply(modifier=mod.name);bpy.data.objects.remove(cutter,do_unlink=True)
   inset=g.box('ClawInset'+str(s)+str(i),(0,0,0),(.006,.025,.125),dark);inset.location=(s*.435,y,.075);inset.rotation_euler.x=.4
  g.prism('SweptRearQuarter'+str(s),[(s*.31,-.37,.12),(s*.47,-.64,.17),(s*.40,-.98,.34),(s*.22,-.92,.27)],.045,g.secondary)
  g.prism('EyeHousing'+str(s),[(s*.15,.92,.20),(s*.34,.81,.21),(s*.28,.82,.28),(s*.13,.91,.25)],.025,dark)
  g.prism('EyeLight'+str(s),[(s*.17,.924,.218),(s*.30,.834,.229),(s*.26,.841,.255)],.01,g.light)
  g.ring('RearOutlet'+str(s),(s*.23,-.99,.23),.065,.018,g.accent,'XZ',12)
  g.egg('RearOutletDark'+str(s),(s*.23,-1.005,.23),(.047,.012,.047),dark)
 g.bevelbox('RearAxleCover',(0,-.80,-.035),(.56,.25,.14),dark,.025)
 # Original abstract three-slash emblem, not a real marque or literal cat face.
 for x in [-.035,0,.035]:g.prism('NoseSlash'+str(x),[(x-.01,.77,.265),(x+.01,.77,.265),(x+.015,.69,.279),(x-.005,.69,.279)],.006,g.accent)

def sovereign():
 g.foundation('sovereign');p=g.paint;p.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.27
 gold=g.material('BrushedGold','C6A34A');gold.node_tree.nodes['Principled BSDF'].inputs['Metallic'].default_value=.78;gold.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.34
 body=g.loft('SculptedCoachwork',[(1.01,.23,.14,.20),(.89,.35,.13,.25),(.64,.40,.12,.27),(.4,.43,.10,.27),(0,.43,.10,.26),(-.4,.43,.12,.29),(-.72,.39,.15,.30),(-.99,.25,.15,.24)],p,24);g.open_cockpit(body)
 arches(p,gold)
 g.bevelbox('GrilleRecess',(0,1.02,.22),(.43,.028,.36),g.secondary,.006)
 contour=[(-.23,1.044,.04),(.23,1.044,.04),(.26,1.044,.09),(.26,1.044,.34),(.18,1.044,.425),(-.18,1.044,.425),(-.26,1.044,.34),(-.26,1.044,.09),(-.23,1.044,.04)]
 g.tube('ArtDecoGrilleSurround',contour,.016,gold,8)
 for x in [-.16,-.08,0,.08,.16]:g.tube('GrilleVertical'+str(x),[(x,1.044,.07),(x,1.044,.37)],.008,gold,6)
 for z in [.12,.21,.30]:g.tube('GrilleHorizontal'+str(z),[(-.22,1.047,z),(.22,1.047,z)],.006,gold,6)
 g.prism('OriginalDiamondCrest',[(0,1.06,.335),(-.035,1.06,.285),(0,1.06,.235),(.035,1.06,.285)],.012,gold,axis=1)
 for s in [-1,1]:
  g.tube('BonnetGoldLine'+str(s),[(s*.14,.94,.35),(s*.17,.69,.377),(s*.19,.49,.37)],.009,gold,6)
  g.bevelbox('SculptedRunningBoard'+str(s),(s*.43,-.03,-.06),(.17,.88,.12),p,.035)
  g.tube('RunningBoardEdge'+str(s),[(s*.51,.38,-.02),(s*.51,-.4,-.02)],.012,gold,6)
  g.ring('HeadlampRim'+str(s),(s*.30,.92,.27),.06,.015,gold,'XZ',16)
  g.egg('Headlamp'+str(s),(s*.30,.927,.27),(.043,.018,.043),g.light)
  g.tube('GoldExhaust'+str(s),[(s*.40,-.2,.02),(s*.44,-.65,.08),(s*.23,-1.0,.24)],.027,gold,10)
  g.ring('ExhaustTip'+str(s),(s*.23,-1.025,.24),.055,.012,gold,'XZ',12)
  g.egg('ExhaustBore'+str(s),(s*.23,-1.03,.24),(.039,.008,.039),g.dark)
 g.bevelbox('RearMechanicalHousing',(0,-.8,.19),(.57,.30,.25),p,.045)
 for x in [-.16,-.08,0,.08,.16]:g.box('RearVent'+str(x),(x,-.958,.21),(.025,.012,.12),g.secondary)
if __name__=='__main__':
 report={}
 for id,fn in [('alleycat',alleycat),('sovereign',sovereign)]:fn();report[id]=g.finish(id)
 (ROOT/'artifacts/additional_karts_metrics.json').write_text(json.dumps(report,indent=2));print('ADDITIONAL_KARTS',report)
