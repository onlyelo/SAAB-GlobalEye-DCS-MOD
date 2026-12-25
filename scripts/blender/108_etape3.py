# etape 3, 2026-12-24T11:32:20.236Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
bpy.context.view_layer.update()
o=O["PLANCHE_BORD"];bm=bmesh.new();bm.from_mesh(o.data);bm.transform(o.matrix_world);bm.normal_update()
vu=set();I=[]
for v in bm.verts:
    if v in vu: continue
    L=[v];vu.add(v)
    for w in L:
        for e in w.link_edges:
            x=e.other_vert(w)
            if x not in vu: vu.add(x);L.append(x)
    c=sum([w.co for w in L],Vector())/len(L)
    if abs(c.y)>.62 and c.x>11.6:
        fs={f for w in L for f in w.link_faces};g=max(fs,key=None) if False else sorted([(f.calc_area(),i) for i,f in enumerate(fs)])[-1][1];f=list(fs)[g]
        I.append((c.y>0,len(L),[(round(min(w.co[i] for w in L),3),round(max(w.co[i] for w in L),3)) for i in range(3)],[round(k,3) for k in f.normal],round(f.normal.dot(f.calc_center_median()),4),o.data.materials[f.material_index].name))
for i in sorted(I): print(i)
for n in("1","4","ECLAIRAGE_PLANCHE","MICRO_MASQUE"):
    for l in "GD": q=O["CK_LAT_%s_%s"%(l,n)];M=q.matrix_world;print(q.name,q.parent.name if q.parent else None,[round(k,4) for k in M.translation],[tuple(round(k,3) for k in M.to_3x3().col[i]) for i in range(3)])
print([p.name for p in O if p.name.startswith(("ECRAN_LAT","AFF_RADIO","CK_LAT","CK_HORLOGE"))])
