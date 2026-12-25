# etape 3, 2026-12-24T15:03:24.285Z
import bpy
from mathutils import Vector
from collections import defaultdict
D=bpy.data
E=("GE_FEU_ROUGE","GE_FEU_VERT","GE_FEU_BLANC","GE_ANTICOLLISION","GE_ECLAT","GE_PHARE","GE_VERRE_PHARE","GE_REFLECTEUR","GE_FORMATION","GE_LUEUR_VERTE","INT_LUMIERE")
for c in("LOD_0_300","COCKPIT_0","CABINE_0"):
    for o in D.collections[c].all_objects:
        if o.type!="MESH": continue
        nm=[m.name if m else "" for m in o.data.materials]
        for i,n in enumerate(nm):
            if n not in E: continue
            P=[p for p in o.data.polygons if p.material_index==i]
            if not P: continue
            M=o.matrix_world;A=sum(p.area for p in P);C=sum((M@p.center*p.area for p in P),Vector())/A
            V=[M@o.data.vertices[v].co for p in P for v in p.vertices];lo=[round(min(v[k] for v in V),2) for k in range(3)];hi=[round(max(v[k] for v in V),2) for k in range(3)]
            print(c[:3],o.name,"<",o.parent.name if o.parent else "-",n,len(P),round(A,4),[round(x,2) for x in C],lo,hi)
print([o.name for o in D.objects if o.type=="LIGHT"])
