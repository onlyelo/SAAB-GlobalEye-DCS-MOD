# etape 3, 2026-12-24T12:35:22.929Z
import bpy,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
print([ (o.name,len(o.data.polygons)) for o in D.collections["_CONSTRUCTION"].objects if o.type=="MESH"])
o=O["AILE_G_INT"];b=bmesh.new();b.from_mesh(o.data)
bo=[e for e in b.edges if e.is_boundary];print("bords",len(bo))
# boucles de bord
vu=set();B=[]
for e in bo:
    if e in vu: continue
    L=[e];vu.add(e)
    for q in L:
        for v in q.verts:
            for x in v.link_edges:
                if x.is_boundary and x not in vu: vu.add(x);L.append(x)
    P=[v.co for q in L for v in q.verts];B.append((len(L),[(round(min(p[i] for p in P),3),round(max(p[i] for p in P),3)) for i in range(3)]))
for q in sorted(B,reverse=True)[:14]: print(q)
T=BVHTree.FromBMesh(b);b.free()
for y in(1.76,1.85,1.95,2.03):
    r=[]
    for z in(-.95,-1.0,-1.05,-1.08,-1.1,-1.13,-1.16,-1.2,-1.25,-1.3):
        h=T.ray_cast(Vector((12,y,z)),Vector((-1,0,0)));r.append((z,round(h[0].x,3),round(h[1].z,2)) if h[0] else (z,None))
    print(y,r)
K=O["KARMAN"];T2=BVHTree.FromPolygons([v.co for v in K.data.vertices],[p.vertices for p in K.data.polygons])
print("karman",[(y,z,(lambda_h[0] and round(lambda_h[0].x,2))) for y in(1.7,1.76,1.85) for z in(-1.05,-1.15,-1.25) for lambda_h in[T2.ray_cast(Vector((12,y,z)),Vector((-1,0,0)))]])
for n in("SPOILER_G1","SPOILER_G2","SPOILER_G4","AILERON_G","VOLET_G1","VOLET_G2"):
    q=O[n];print(n,[m.name for m in q.data.materials],{k:(v if isinstance(v,(str,int,float)) else [round(float(x),3) for x in v]) for k,v in q.items()},[tuple(round(c,3) for c in q.matrix_world@v.co) for v in q.data.vertices][:0])
