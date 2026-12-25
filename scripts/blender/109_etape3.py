# etape 3, 2026-12-24T11:32:31.704Z
import bpy,bmesh
from mathutils import Vector
D=bpy.data;O=D.objects
o=O["PLANCHE_BORD"];bm=bmesh.new();bm.from_mesh(o.data);bm.normal_update();W=o.matrix_world;print(W.translation[:])
vu=set()
for v in bm.verts:
    if v in vu: continue
    L=[v];vu.add(v)
    for w in L:
        for e in w.link_edges:
            x=e.other_vert(w)
            if x not in vu: vu.add(x);L.append(x)
    P=[W@w.co for w in L]
    if len(L)in(56,24) and max(abs(p.y) for p in P)>.9 and max(p.z for p in P)-min(p.z for p in P)>.2:
        s=1 if P[0].y>0 else -1;n=Vector((-.7865,-.5927*s,.1736)).normalized()
        d=sorted([(round(n.dot(p),4),round(p.y,3),round(p.z,3)) for p in P]);print(s,len(L),d[::max(1,len(d)//20)],d[-1])
        fs={f for w in L for f in w.link_faces};big=sorted(fs,key=None) if False else [f for f in fs if f.calc_area()>.02]
        for f in big: print("   face",len(f.verts),round(f.calc_area(),4),[round(k,3) for k in f.normal],[round(n.dot(W@w.co),4) for w in f.verts])
bm.free()
