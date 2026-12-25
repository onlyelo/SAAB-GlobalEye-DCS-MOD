# etape 3, 2026-12-24T11:28:38.375Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
r=O["REF_FUSELAGE_LISSE"];T=BVHTree.FromPolygons([r.matrix_world@v.co for v in r.data.vertices],[p.vertices for p in r.data.polygons])
def pr(p):
    h=T.find_nearest(p);c=Vector((p.x,0,-.05));return round(1000*(h[3] if (p-c).length<(h[0]-c).length else -h[3]),1)
def boucle(bm,x0,x1,s):
    E=[e for e in bm.edges if e.is_boundary and all(x0<v.co.x<x1 and v.co.y*s>0 and .35<v.co.z<.8 for v in e.verts)]
    N={}
    for e in E:
        a,b=e.verts;N.setdefault(a,[]).append(b);N.setdefault(b,[]).append(a)
    v=next(iter(N));L=[v];p=None
    while True:
        q=[k for k in N[L[-1]] if k is not p];p=L[-1]
        if not q or q[0] is L[0]: break
        L.append(q[0])
        if len(L)>300: break
    return L
for n in("CABINE_PILOTAGE","PAROI_POSTE"):
    o=O[n];print(n,o.matrix_world.translation[:]);bm=bmesh.new();bm.from_mesh(o.data)
    for x0,x1 in((10.6,11.6),(11.5,12.8)):
        L=boucle(bm,x0,x1,1);print(" loop",len(L))
        for v in L[::max(1,len(L)//10)]:
            ch=[v];S=[tuple(round(k,3) for k in v.co)+(pr(v.co),)]
            for k in range(4):
                w=[e.other_vert(ch[-1]) for e in ch[-1].link_edges if e.other_vert(ch[-1]) not in ch and e.other_vert(ch[-1]) not in L]
                if not w: break
                w=min(w,key=lambda_k) if False else w[0];ch.append(w);S.append((round((w.co-v.co).length*1000,1),pr(w.co)))
            print("   ",S)
    bm.free()
for n in("PAREBRISE_G","VITRE_LAT_G"):
    o=O[n];P=[pr(o.matrix_world@v.co) for v in o.data.vertices];print(n,min(P),max(P),len(P))
