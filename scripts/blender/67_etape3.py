# etape 3, 2026-12-24T10:51:14.723Z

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
    tz=[-.859,-1.084,-1.309,-1.533,-1.758,-1.983,-2.19] if n=="ESCALIER_HAUT" else [-2.551,-2.326]
    for C in isl:
        if len(C)>16: continue
        P=[W@v.co for v in C];xs=[p.x for p in P]
        if max(xs)-min(xs)<.5: continue
        zh=max(p.z for p in P);zb=min(p.z for p in P)
        k=sorted((abs(zh-t),i) for i,t in enumerate(tz))[0][1]
        dy,dz=DEP[n][k];ech=.92 if zh-zb>.12 else 1
        for v,p in zip(C,P): v.co=Wi@Vector((p.x,p.y+dy,zh+(p.z-zh)*ech+dz))
        print(n,k,len(C),round(zh,3),round(zh-zb,3),"->",round(zh+dz,3))
    bm.to_mesh(o.data);bm.free();o.data.update()
def key(c,t):
    if t<=c[0]: return c[1]
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
L=[o for o in bpy.data.collections["LOD_0_300"].all_objects if o.get("cmd")=="porte"]
def tree(n): o=O[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
INT=[o.name for c in("CABINE_0","COCKPIT_0") for o in bpy.data.collections[c].all_objects if o.type=='MESH']
for t in(0,.15,.3,.4,.6,.8,1):
    for o in L: o.rotation_quaternion=Quaternion(Vector(o["axe"]),math.radians(o["deg"]*(key(list(o["cles"]),t) if "cles" in o else t)))
    bpy.context.view_layer.update();r=[]
    for a in[o.name for o in L]+["ESCALIER_HAUT"]:
        T=tree(a)
        for c in["FUSELAGE_AV","CADRE_PORTE"]+(INT if t in(0,.15,.4) else []):
            k=len(T.overlap(tree(c)))
            if k: r.append((a,c,k))
    k=len(tree("ESCALIER_HAUT").overlap(tree("ESCALIER_BAS")));print(t,r,"h/b",k)

