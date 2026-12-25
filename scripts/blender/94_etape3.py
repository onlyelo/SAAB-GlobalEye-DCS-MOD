# etape 3, 2026-12-24T11:24:34.875Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
bpy.context.view_layer.update()
r=O["REF_FUSELAGE_LISSE"];T=BVHTree.FromPolygons([r.matrix_world@v.co for v in r.data.vertices],[p.vertices for p in r.data.polygons])
def prof(p):
    h=T.find_nearest(p);d=(p-h[0]).dot(h[1]);c=Vector((p.x,0,-.05))
    return h[3] if (p-c).length<(h[0]-c).length else -h[3]   # >0 : a l'interieur de la peau
L=["KARMAN","AILE_G_INT","AILE_D_INT","PYLONE_G","PYLONE_D","SATCOM"]+[o.name for o in D.collections["LOD_0_300"].all_objects if o.name.startswith(("MAT_A","CARENAGE_MAT","CONTREFICHE_G","CONTREFICHE_D"))]
for n in L:
    o=O.get(n)
    if not o: print("absent",n);continue
    m=o.data;cn=m.has_custom_normals;bm=bmesh.new();bm.from_mesh(m);M=o.matrix_world;nb=len(bm.faces)
    for tour in range(3):
        P={v:prof(M@v.co) for v in bm.verts if -9<(M@v.co).x<13};E=set()
        for f in bm.faces:
            q=[P.get(v,-9) for v in f.verts]
            if min(q)<.004 and max(q)>.03 and f.calc_area()>.00015:
                E|={e for e in f.edges if e.calc_length()>.035}
        if not E or len(E)>9000: break
        bmesh.ops.subdivide_edges(bm,edges=list(E),cuts=1,use_grid_fill=True)
    P={v:prof(M@v.co) for v in bm.verts}
    K=[f for f in bm.faces if min(P[v] for v in f.verts)>.010]
    bmesh.ops.delete(bm,geom=K,context='FACES');bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
    reste=max([prof(M@v.co) for v in bm.verts]+[0]);print(n,nb,"->",len(bm.faces),"retirees",len(K),"penetration restante",round(reste,3),"norm perso",cn)
    if K: bm.to_mesh(m);m.update()
    bm.free()
