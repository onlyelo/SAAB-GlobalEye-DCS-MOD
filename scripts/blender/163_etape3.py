# etape 3, 2026-12-24T12:52:23.780Z
import bpy,bmesh,math
from mathutils import Vector,Matrix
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
        P=[o.matrix_world@v.co for v in C];R.append((len(C),[(round(min(p[i] for p in P),3),round(max(p[i] for p in P),3)) for i in range(3)],sorted({f.material_index for v in C for f in v.link_faces})))
    bm.free();return R
for n in("SIEGE_PILOTE_G","CK_VOLANT_G","CK_PARE_SOLEIL_G","CB_FAUTEUIL_1","CB_CASQUE_1","CB_CEINTURE_1"):
    print(n,[m.name for m in O[n].data.materials])
    for r in isl(O[n]): print("   ",r)
P=O["PAROI_POSTE"];T=BVHTree.FromPolygons([P.matrix_world@v.co for v in P.data.vertices],[p.vertices for p in P.data.polygons])
for x in(10.99,11.10,11.20,11.30,11.40,11.48):
    r=[]
    for y in(.42,.53,.64,.70,.80,.90,.96):
        h=T.ray_cast(Vector((x,y,.45)),Vector((0,0,1)));r.append((y,round(h[0].z,3) if h[0] else None))
    print("plafond",x,r)
h=T.ray_cast(Vector((10.47,.3,.26)),Vector((0,1,0)));print("mur casque",h[0])
for z in(-.01,.05,.10,.2,.3): 
    h=T.ray_cast(Vector((10.42,.9,z)),Vector((0,1,0)));print("mur",z,h[0])
print([ (o.name,[round(k,3) for k in o.matrix_world.translation]) for o in O if o.name.startswith(("POIGNEE","LISEUSE","MONTANT"))])
