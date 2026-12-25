# etape 3, 2026-12-24T10:54:09.736Z

import bpy,math
from mathutils import Matrix,Vector
D=bpy.data;O=D.objects
o=O["CK_LEVIER_TRAIN"]
if o["deg"]<0:
    R=Matrix.Rotation(math.radians(22),4,'Y');n0=(o.data.vertices[0].co.z)
    o.data.transform(R);o.data.update()
    o["deg"]=44.
P=[v.co for v in o.data.vertices];print("bout bas (train sorti)",round(min(p.z for p in P),3),round(max(p.z for p in P),3))
Q=[Matrix.Rotation(math.radians(o["deg"]),4,Vector(o["axe"]))@p for p in P];print("train rentre",round(min(p.z for p in Q),3),round(max(p.z for p in Q),3))
S=D.scenes["RENDU"];print([c.name for c in S.collection.children],[x.name for x in S.objects if x.type in('CAMERA','LIGHT')],S.render.engine,S.cycles.samples,S.render.resolution_x,S.render.resolution_y,S.view_settings.view_transform,S.view_settings.exposure,S.world.name if S.world else None)
# tableau des commandes
L=[]
for c in("COCKPIT_0","CABINE_0"):
    for x in D.collections[c].all_objects:
        if "arg" in x: L.append((x["arg"],x.name,x.get("clic",""),x.get("genre",x.get("cmd","")),x.get("pos",""),x.get("cmd","")))
L.sort()
for l in L: print("@@"+"|".join(str(k) for k in l))
a=[l[0] for l in L];print("doublons",len(a)-len(set(a)),len(L))

