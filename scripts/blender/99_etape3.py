# etape 3, 2026-12-24T11:26:51.721Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
bpy.context.view_layer.update()
r=O["REF_FUSELAGE_LISSE"];T=BVHTree.FromPolygons([r.matrix_world@v.co for v in r.data.vertices],[p.vertices for p in r.data.polygons])
def prof(p):
    h=T.find_nearest(p);c=Vector((p.x,0,-.05));return h[3] if (p-c).length<(h[0]-c).length else -h[3]
print([(o.name,tuple(round(k,3) for k in o.matrix_world.translation)) for o in(O["KARMAN"],O["AILE_G_INT"])])
s=O["SAUV3_KARMAN"].data;S=BVHTree.FromPolygons([v.co for v in s.vertices],[p.vertices for p in s.polygons])
o=O["KARMAN"];bm=bmesh.new();bm.from_mesh(o.data);bm.normal_update()
B={}
for e in bm.edges:
    if not e.is_boundary: continue
    a,b=e.verts;m=(a.co+b.co)/2
    # seulement les bords crees par la decoupe : la source continue au dela
    f=e.link_faces[0];d=(b.co-a.co).cross(f.normal).normalized()
    if d.dot(m-f.calc_center_median())<0: d=-d
    pm=prof(m)
    if not -.12<pm<.05: continue
    q=m+d*.012;h=S.find_nearest(q)
    if h[3]>.004: continue
    B[e]=(d,f)
print("aretes de coupe",len(B))
bords={v for e in B for v in e.verts};pr={v:prof(v.co) for v in bords}
print("profondeurs",round(min(pr.values()),3),round(max(pr.values()),3),"hors peau",sum(1 for v in pr if pr[v]<.008))
N={};mx=0
for v in bords:
    dd=Vector()
    for e in v.link_edges:
        if e in B: dd+=B[e][0]
    dd.normalize();p=v.co.copy();k=0
    while prof(p)<.014 and k<40:
        p=p+dd*.004;h=S.find_nearest(p)
        if h[3]<.01: p=h[0]
        k+=1
    N[v]=bm.verts.new(p);mx=max(mx,(p-v.co).length)
n=0
for e in B:
    a,b=e.verts;f=B[e][1]
    if (N[a].co-a.co).length<.0005 and (N[b].co-b.co).length<.0005: continue
    l=[x for x in f.loops if x.edge==e][0];a,b=l.vert,l.link_loop_next.vert
    g=bm.faces.new((b,a,N[a],N[b]));g.material_index=f.material_index;g.smooth=True;n+=1
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
bm.to_mesh(o.data);bm.free();o.data.update();print("lisiere",n,"allongement max",round(mx,3))
