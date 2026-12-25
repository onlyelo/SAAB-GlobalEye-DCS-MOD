# etape 2, 2026-12-24T09:55:44.914Z

import bpy,math
from mathutils import Vector,Quaternion
O=bpy.data.objects
def cen(o):
    s=Vector()
    for v in o.data.vertices: s+=v.co
    return s/len(o.data.vertices)
def cmd(n,c,deg,want):
    o=O[n];a=Vector(o["axe"]);c0=cen(o);d=(Quaternion(a,.05)@c0-c0).dot(Vector(want))
    o["cmd"]=c;o["deg"]=float(deg if d>0 else -deg);return round(d,4)
r={}
for l in "GD":
    for i in(1,2): r["V"+l+str(i)]=cmd("VOLET_%s%d"%(l,i),"volets",30,(0,0,-1))
    for i in range(1,5): r["B"+l+str(i)]=cmd("BEC_%s%d"%(l,i),"becs",20,(0,0,-1))
    for i in range(1,7): r["S"+l+str(i)]=cmd("SPOILER_%s%d"%(l,i),"spoilers",45,(0,0,1))
    r["A"+l]=cmd("AILERON_"+l,"ailerons",22,(0,0,1 if l=="G" else -1))
    r["P"+l]=cmd("PROFONDEUR_"+l,"profondeur",22,(0,0,1))
    O["SOUFFLANTE_"+l]["cmd"]="soufflantes";O["SOUFFLANTE_"+l]["deg"]=360.0
r["R"]=cmd("GOUVERNE_DIRECTION","direction",28,(0,1,0))
def par(c,p):
    c=O[c];p=O[p];w=c.location.copy() if not c.parent else None
    if w is not None: c.parent=p;c.location=w-p.location
print([(n,O[n].parent and O[n].parent.name,[round(x,3) for x in O[n].location],"axe" in O[n] and [round(x,2) for x in O[n]["axe"]]) for n in("EO_AZIMUT","EO_BOULE","EO_OPTIQUE_1")])
if not O["EO_BOULE"].parent:
    for i in(1,2,3): par("EO_OPTIQUE_%d"%i,"EO_BOULE")
    par("EO_BOULE","EO_AZIMUT")
O["EO_AZIMUT"]["axe"]=(0.0,0.0,1.0);O["EO_AZIMUT"]["cmd"]="boule_azimut";O["EO_AZIMUT"]["deg"]=180.0
O["EO_BOULE"]["cmd"]="boule_site";O["EO_BOULE"]["deg"]=90.0
print(r)
bpy.ops.wm.save_mainfile()
bpy.ops.object.select_all(action='DESELECT')
for o in bpy.data.collections["LOD_0_300"].all_objects: o.select_set(True)
bpy.ops.export_scene.gltf(filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\export\\globaleye.glb",export_format='GLB',use_selection=True,export_extras=True,export_animations=False,export_texcoords=False)

