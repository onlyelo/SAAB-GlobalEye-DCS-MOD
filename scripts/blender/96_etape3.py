# etape 3, 2026-12-24T11:24:59.680Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
def ilots(o,zmax):
    bm=bmesh.new();bm.from_mesh(o.data);vu=set();R=[]
    for v in bm.verts:
        if v in vu: continue
        I=[v];vu.add(v)
        for w in I:
            for e in w.link_edges:
                x=e.other_vert(w)
                if x not in vu: vu.add(x);I.append(x)
        w=[o.matrix_world@k.co for k in I]
        if min(p.z for p in w)<zmax: R.append([(round(min(p[i] for p in w),3),round(max(p[i] for p in w),3)) for i in range(3)]+[len(I)])
    bm.free();return R
for n,z in(("SIEGE_PILOTE_G",-.5),("CB_FAUTEUIL_1",-.55),("SOCLE_OP_1",0),("FAUTEUIL_REPOS_1",-.6)):
    print(n);[print("  ",r) for r in ilots(O[n],z)]
for n in("SIEGE_PILOTE_G","FAUTEUIL_OP"):
    m=D.meshes[n];print(n,[(i,k.name) for i,k in enumerate(m.materials)][:14])
