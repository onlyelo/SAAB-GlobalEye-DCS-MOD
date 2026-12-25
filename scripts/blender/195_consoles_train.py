# consoles et train avant, 2026-12-24T15:41:19.629Z
import bpy,bmesh
from mathutils import Vector
D=bpy.data
for o in sorted(D.collections["CB_CONSOLES"].objects,key=lambda o:o.name):
    b=[o.matrix_world@Vector(v) for v in o.bound_box]
    print(o.name,o.type,o.data.name if o.data else "",o.data.users if o.data else "",len(o.data.polygons) if o.type=="MESH" else "",[round(min(v[k] for v in b),2) for k in range(3)],[round(max(v[k] for v in b),2) for k in range(3)],{k:(o[k] if k!="cles" else "..") for k in o.keys()},[m.name for m in o.data.materials] if o.type=="MESH" and o.name.endswith("1") else "")
o=D.objects["CONSOLE_1"];me=o.data
print(o.matrix_world,D.objects["CONSOLE_2"].matrix_world.translation)
# ilots du maillage de console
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
    I.append((len(il),[round(x,3) for x in lo],[round(hi[k]-lo[k],3) for k in range(3)],sorted({me.materials[q.material_index].name for q in il})))
print(len(I),"ilots")
for i in I: print(*i)
