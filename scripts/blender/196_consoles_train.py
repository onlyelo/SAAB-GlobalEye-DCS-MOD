# consoles et train avant, 2026-12-24T15:41:34.703Z
import bpy,bmesh
from mathutils import Vector
D=bpy.data
for n in sorted([o.name for o in D.collections["CB_CONSOLES"].objects]):
    o=D.objects[n]
    if o.type!="MESH": print(n,o.type);continue
    b=[o.matrix_world@Vector(v) for v in o.bound_box]
    print(n,o.data.name,o.data.users,len(o.data.polygons),[round(min(v[k] for v in b),2) for k in range(3)],[round(max(v[k] for v in b),2) for k in range(3)],{k:o[k] for k in o.keys() if k not in("cles","edm_type")} if n.endswith("1") else "",[m.name for m in o.data.materials] if n.endswith("1") else "")
o=D.objects["CONSOLE_1"];me=o.data
print([tuple(round(x,3) for x in r) for r in o.matrix_world],D.objects["CONSOLE_2"].matrix_world.translation)
bm=bmesh.new();bm.from_mesh(me);bm.faces.ensure_lookup_table();vu=set();I=[]
for f in bm.faces:
    if f.index in vu: continue
    pile=[f];vu.add(f.index);il=[]
    while pile:
        a=pile.pop();il.append(a)
        for e in a.edges:
            for g in e.link_faces:
                if g.index not in vu: vu.add(g.index);pile.append(g)
    vs=[v.co for q in il for v in q.verts];lo=[min(v[k] for v in vs) for k in range(3)];hi=[max(v[k] for v in vs) for k in range(3)]
    I.append((len(il),[round(x,3) for x in lo],[round(hi[k]-lo[k],3) for k in range(3)]," ".join(sorted({me.materials[q.material_index].name for q in il}))))
print(len(I),"ilots")
for i in I: print(*i)
