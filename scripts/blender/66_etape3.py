# etape 3, 2026-12-24T10:51:04.155Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
O=bpy.data.objects
DEP={"ESCALIER_HAUT":[(0,0)]+[(-.862*d,d) for d in(.016,.034,.051,.068,.085)]+[(-.097,.084)],"ESCALIER_BAS":[(-.005,.030),(.010,.013)]}
for n in DEP:
    o=O[n];W=o.matrix_world.copy();Wi=W.inverted();bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table();vu=set();isl=[]
    for v0 in bm.verts:
        if v0 in vu: continue
        L=[v0];vu.add(v0);C=[]
        while L:
            v=L.pop();C.append(v)
            for e in v.link_edges:
                w=e.other_vert(v)
                if w not in vu: vu.add(w);L.append(w)
        isl.append(C)
    res=[]
    for C in isl:
        if len(C)>16: continue
        P=[W@v.co for v in C];xs=[p.x for p in P]
        if max(xs)-min(xs)<.5: continue
        res.append((C,P,max(p.z for p in P),min(p.z for p in P),sum(p.y for p in P)/len(P)))
    tz=[-.859,-1.084,-1.309,-1.533,-1.758,-1.983,-2.19] if n=="ESCALIER_HAUT" else [-2.551,-2.326]
    for C,P,zh,zb,ym in res:
        k=min(range(len(tz)),key=[abs(zh-t) for t in tz].__getitem__) if False else sorted((abs(zh-t),i) for i,t in enumerate(tz))[0][1]
        dy,dz=DEP[n][k];ech=.92 if zh-zb>.12 else 1
        for v,p in zip(C,P): v.co=Wi@Vector((p.x,p.y+dy,zh+(p.z-zh)*ech+dz))
        print(n,k,round(zh,3),round(zh-zb,3),round(ym,3),"->",round(zh+dz,3))
    bm.to_mesh(o.data);bm.free();o.data.update()

