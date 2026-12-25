# etape 3, 2026-12-24T11:11:23.184Z
import bpy,bmesh,math
from mathutils import Vector,Matrix,Quaternion
from mathutils.bvhtree import BVHTree
O=bpy.data.objects
m=O["VERRE_VISEUR"].data;bm=bmesh.new();bm.from_mesh(m)
for e in bm.edges:
    if e.calc_face_angle(0)>.5: e.smooth=False
bm.to_mesh(m);bm.free()
dg=bpy.context.evaluated_depsgraph_get()
b=O["CK_VISEUR_BRAS"];piv=b.matrix_world.translation
def tr(o,M): return BVHTree.FromPolygons([M@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
near=[o for o in O if o.type=="MESH" and o not in(b,O["VERRE_VISEUR"]) and not o.hide_get() and o.visible_get() and any(c.name in("CK_PLAFOND","CK_COMMANDES","CK_ECRANS","LOD_0_300") or 1 for c in o.users_collection) and min((o.matrix_world@Vector(c)-piv).length for c in o.bound_box)<1.6]
T={o.name:tr(o,o.matrix_world) for o in near if len(o.data.polygons)}
for a in(0,16,32,48,64):
    M=b.matrix_world@Quaternion(Vector(b["axe"]),math.radians(a)).to_matrix().to_4x4();R=[]
    for q in(b,O["VERRE_VISEUR"]):
        t=tr(q,M);R+=[(n,len(t.overlap(k))) for n,k in T.items() if t.overlap(k)]
    print(a,R)
cam=bpy.data.scenes["RENDU"].camera;print(cam and cam.name)
