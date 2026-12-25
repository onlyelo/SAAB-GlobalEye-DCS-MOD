# etape 3, 2026-12-24T12:51:10.809Z
import bpy,bmesh
from mathutils import Vector
O=bpy.data.objects
o=O["CONSOLE_LAT_G"];bm=bmesh.new();bm.from_mesh(o.data);vu=set()
for v0 in bm.verts:
    if v0 in vu: continue
    L=[v0];vu.add(v0);C=[]
    while L:
        v=L.pop();C.append(v)
        for e in v.link_edges:
            w=e.other_vert(v)
            if w not in vu: vu.add(w);L.append(w)
    P=[o.matrix_world@v.co for v in C]
    print(len(C),[(round(min(p[i] for p in P),3),round(max(p[i] for p in P),3)) for i in range(3)],sorted({f.material_index for v in C for f in v.link_faces}))
bm.free()
for n in O:
    if n.type=="MESH" and n.users_collection and n.users_collection[0].name.startswith("CK"):
        b=[n.matrix_world@Vector(k) for k in n.bound_box]
        if max(p.x for p in b)>11.1 and min(p.x for p in b)<11.75 and max(p.y for p in b)>.8 and min(p.y for p in b)>.7 and max(p.z for p in b)<.15: print(n.name,[(round(min(p[i] for p in b),3),round(max(p[i] for p in b),3)) for i in range(3)])
