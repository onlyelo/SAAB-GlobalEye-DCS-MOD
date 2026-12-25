# etape 3, 2026-12-24T12:24:11.376Z
import bpy
from math import pi
from mathutils import Vector,Matrix
D=bpy.data;O=D.objects
n=Vector((-0.335452,0,-0.942057)).normalized();R=Matrix.Rotation(pi,4,n)
if D.scenes[0].get("plafond_retourne"): print("deja fait")
else:
    L=[o for o in D.collections["COCKPIT_0"].all_objects if o.type=="MESH" and "clic" in o.keys() and "PLAFOND" in o.data.name]
    M={o.data.name for o in L};print(len(L),M)
    autres=[o.name for o in O if o.type=="MESH" and o.data.name in M and o not in L];print("autres utilisateurs",autres)
    for m in M: D.meshes[m].transform(R);D.meshes[m].update()
    for o in L:
        if o.get("cache"):
            c=O[o["cache"]];c.location=o.location*2-c.location
        if o.get("genre") in("TOG","GARDE"): o["axe"]=[-float(x) for x in o["axe"]]
    D.scenes[0]["plafond_retourne"]=1
bpy.ops.wm.save_mainfile()
