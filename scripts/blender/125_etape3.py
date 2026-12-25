# etape 3, 2026-12-24T11:59:30.799Z
import bpy,bmesh
from mathutils import Vector
O=bpy.data.objects
def iles(o):
    bm=bmesh.new();bm.from_mesh(o.data);seen=set();R=[]
    for v in bm.verts:
        if v.index in seen: continue
        pile=[v];il=[];seen.add(v.index)
        while pile:
            a=pile.pop();il.append(a)
            for e in a.link_edges:
                b=e.other_vert(a)
                if b.index not in seen: seen.add(b.index);pile.append(b)
        w=[o.matrix_world@q.co for q in il];ms={o.data.materials[f.material_index].name for q in il for f in q.link_faces}
        R.append((len(il),[(round(min([q[i] for q in w]),3),round(max([q[i] for q in w]),3)) for i in range(3)],sorted(ms)))
    bm.free();return R
for n in("CB_FAUTEUIL_1","SIEGE_PILOTE_G"):
    print(n)
    for i,r in enumerate(iles(O[n])): print(i,r)
