# etape 3, 2026-12-24T12:40:25.687Z
import bpy,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
K=O["KARMAN"];M=K.matrix_world;b=bmesh.new();b.from_mesh(K.data)
R=O["REF_FUSELAGE_LISSE"];TR=BVHTree.FromPolygons([R.matrix_world@v.co for v in R.data.vertices],[p.vertices for p in R.data.polygons])
TK=BVHTree.FromBMesh(b)
for x in(-3,-3.8,-4.5,-5,-5.4,-5.8,-6,-6.1,-6.15,-6.19):
    r=[]
    for y in(0,.2,.4,.6,.8,1.0,1.2):
        h=TK.ray_cast(Vector((x,y,-4)),Vector((0,0,1)));g=TR.ray_cast(Vector((x,y,-4)),Vector((0,0,1)));r.append((y,h[0] and round(h[0].z,3),g[0] and round(g[0].z,3)))
    print(x,r)
vu=set()
for e in [e for e in b.edges if e.is_boundary]:
    if e in vu: continue
    I=[e];vu.add(e)
    for q in I:
        for v in q.verts:
            for w in v.link_edges:
                if w.is_boundary and w not in vu: vu.add(w);I.append(w)
    P=[M@v.co for q in I for v in q.verts]
    if min(p.x for p in P)<-5: print("boucle",len(I),[(round(min(p[i] for p in P),2),round(max(p[i] for p in P),2)) for i in range(3)]);last=[M@v.co for q in I for v in q.verts if (M@v.co).x<-6.1]
S=sorted({(round((M@v.co).y,3),round((M@v.co).z,3),round((M@v.co).x,3)) for v in b.verts if (M@v.co).x<-6.02});print(len(S),S[:80])
# relief carenage a l'arriere des ailes
for g in(1,):
    for x in(-3.6,-3.8,-3.9,-4.0,-4.1,-4.2,-4.3,-4.5):
        r=[]
        for z in(-1.7,-1.6,-1.5,-1.42,-1.34,-1.25,-1.15,-1.0):
            h=TK.ray_cast(Vector((x,3,z)),Vector((0,-1,0)));r.append((z,h[0] and round(h[0].y,3),h[0] and tuple(round(k,2) for k in h[1])))
        print("x",x,r)
