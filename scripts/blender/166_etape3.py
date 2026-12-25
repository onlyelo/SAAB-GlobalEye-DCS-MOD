# etape 3, 2026-12-24T14:04:32.565Z
import bpy,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
O=bpy.data.objects
def isl(o):
    bm=bmesh.new();bm.from_mesh(o.data);vu=set();R=[]
    for v0 in bm.verts:
        if v0 in vu: continue
        L=[v0];vu.add(v0);C=[]
        while L:
            v=L.pop();C.append(v)
            for e in v.link_edges:
                w=e.other_vert(v)
                if w not in vu: vu.add(w);L.append(w)
        P=[o.matrix_world@v.co for v in C];R.append((len(C),[(round(min([p[i] for p in P]),3),round(max([p[i] for p in P]),3)) for i in range(3)],sorted({f.material_index for v in C for f in v.link_faces})))
    bm.free();return R
for r in isl(O["CK_VISEUR_BRAS"]): print(r)
print([m.name for m in O["CK_VISEUR_BRAS"].data.materials],[round(k,3) for k in O["CK_VISEUR_BRAS"]["axe"]],[round(k,3) for k in O["CK_PARE_SOLEIL_G"]["axe"]],O["CK_PARE_SOLEIL_G"]["deg"],O["CK_PARE_SOLEIL_D"]["deg"])
print([m.name for m in bpy.data.materials if m.name.startswith("INT")])
for o in O:
    if o.type!="MESH" or not o.data.vertices or not o.users_collection[0].name.startswith("CB"): continue
    w=[o.matrix_world@v.co for v in o.data.vertices]
    q=[p for p in w if 3.6<p.x<4.2 and .30<p.y<1.0 and -.25<p.z<.15]
    if q: print(o.name,o.data.users,len(q),[(round(min([p[i] for p in q]),3),round(max([p[i] for p in q]),3)) for i in range(3)])
dg=bpy.context.evaluated_depsgraph_get();sc=bpy.context.scene
for x in(3.70,3.80,3.90,4.0):
    a=sc.ray_cast(dg,Vector((x,.60,-.115)),Vector((0,1,0)));b=sc.ray_cast(dg,Vector((x,.56,0)),Vector((0,0,-1)));print(x,a[0] and (a[4].name,round(a[1].y,3)),b[0] and (b[4].name,round(b[1].z,3)))
