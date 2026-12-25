# etape 3, 2026-12-24T12:42:14.198Z
import bpy,bmesh,math
from math import sin,cos,pi
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
R=O["REF_FUSELAGE_LISSE"];TR=BVHTree.FromPolygons([R.matrix_world@v.co for v in R.data.vertices],[p.vertices for p in R.data.polygons])
b=bmesh.new();b.from_mesh(O["KARMAN"].data);x0=-5.9
bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],dist=1e-5,plane_co=(x0,0,0),plane_no=(1,0,0),clear_inner=True)
E=[e for e in b.edges if e.is_boundary and all(abs(v.co.x-x0)<1e-4 for v in e.verts)];ES=set(E);vu=set()
def ae(p):
    q=p-Vector((p.x,0,-.2));a=math.atan2(q.y,-q.z);d=Vector((0,sin(a),-cos(a)));h=TR.ray_cast(Vector((p.x,0,-.2))+d*3,-d);return a,q.length-(h[0]-Vector((p.x,0,-.2))).length
for e in E:
    if e in vu: continue
    # chaine
    C=[e];vu.add(e)
    for q in C:
        for v in q.verts:
            for w in v.link_edges:
                if w in ES and w not in vu: vu.add(w);C.append(w)
    V={v for q in C for v in q.verts};deg=[v for v in V if sum(1 for w in v.link_edges if w in ES)==1]
    print("chaine",len(C),len(V),"bouts",[tuple(round(k,3) for k in v.co) for v in deg])
    v=deg[0] if deg else list(V)[0];L=[v];av=None
    while True:
        nx=[w.other_vert(L[-1]) for w in L[-1].link_edges if w in ES and w.other_vert(L[-1]) not in L]
        if not nx: break
        L.append(nx[0])
    print([(round(v.co.y,3),round(v.co.z,3),round(ae(v.co)[1],3)) for v in L])
b.free()
sc=bpy.context.scene;dg=bpy.context.evaluated_depsgraph_get()
for p in((-4.0,1.6,-1.45),(-4.1,1.3,-1.8),(-3.9,1.35,-1.8)):
    d=Vector((0,-1,0)) if p[1]>1.5 else Vector((0,0,1));q=Vector(p)
    for i in range(4):
        h=sc.ray_cast(dg,q,d)
        if not h[0]: break
        print(p,h[4].name,[round(k,3) for k in h[1]],[round(k,2) for k in h[2]]);q=h[1]+d*1e-3
