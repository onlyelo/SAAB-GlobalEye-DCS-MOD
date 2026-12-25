# etape 3, 2026-12-24T11:25:38.377Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
D=bpy.data;O=D.objects
bpy.context.view_layer.update()
r=O["REF_FUSELAGE_LISSE"];T=BVHTree.FromPolygons([r.matrix_world@v.co for v in r.data.vertices],[p.vertices for p in r.data.polygons])
W=BVHTree.FromPolygons([O["PAROI_CABINE"].matrix_world@v.co for v in O["PAROI_CABINE"].data.vertices],[p.vertices for p in O["PAROI_CABINE"].data.polygons])
def prof(p):
    h=T.find_nearest(p);c=Vector((p.x,0,-.05));return h[3] if (p-c).length<(h[0]-c).length else -h[3]
for n in("KARMAN","AILE_G_INT","AILE_D_INT"):
    o=O[n];m=o.data;bm=bmesh.new();bm.from_mesh(m);nb=len(bm.faces)
    for tour in range(6):
        P={}
        for v in bm.verts:
            if -4<v.co.x<7 and abs(v.co.y)<1.6 and v.co.z>-1.05: P[v]=prof(v.co)
        E=set()
        for f in bm.faces:
            q=[P.get(v,-9) for v in f.verts]
            if max(q)>.018 and min(q)<.010: E|={e for e in f.edges if e.calc_length()>.022}
        if not E or len(E)>12000: break
        bmesh.ops.subdivide_edges(bm,edges=list(E),cuts=1,use_grid_fill=True)
    P={v:prof(v.co) for v in bm.verts if -4<v.co.x<7 and abs(v.co.y)<1.6 and v.co.z>-1.05}
    K=[f for f in bm.faces if sum(P.get(v,-9) for v in f.verts)/len(f.verts)>.010]
    bmesh.ops.delete(bm,geom=K,context='FACES');bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
    print(n,nb,len(bm.faces),"reste",round(max([P[v] for v in bm.verts if v in P]+[0]),3),"tours",tour)
    bm.to_mesh(m);bm.free();m.update()
for l in "GD":
    a=O["SAUV3_AILE_%s_INT"%l].data;m=O["AILE_%s_INT"%l].data
    t=BVHTree.FromPolygons([v.co for v in a.vertices],[p.vertices for p in a.polygons]);cn=[Vector(n.vector) for n in a.corner_normals];N=[None]*len(m.loops)
    for p in m.polygons:
        p.use_smooth=True
        for li in p.loop_indices:
            q=m.vertices[m.loops[li].vertex_index].co.lerp(p.center,.02);best=None
            for h in t.find_nearest_range(q,.01):
                if h[1].dot(p.normal)>.8 and (best is None or h[3]<best[3]): best=h
            if best is None: N[li]=p.normal.copy();continue
            Q=a.polygons[best[2]];w=poly_3d_calc([a.vertices[i].co for i in Q.vertices],best[0]);n=Vector()
            for k,x in zip(Q.loop_indices,w): n+=cn[k]*x
            N[li]=n.normalized()
    m.normals_split_custom_set(N)
# caisson du puits avant, vu depuis le poste
bm=bmesh.new()
def caisson(x0,x1,y,z0,z1,arr):
    v=[bm.verts.new(p) for p in((x0,-y,z0),(x0,y,z0),(x0,y,z1),(x0,-y,z1),(x1,-y,z0),(x1,y,z0),(x1,y,z1),(x1,-y,z1))]
    for q in((0,3,2,1),(3,7,6,2),(0,4,7,3),(1,2,6,5)): bm.faces.new([v[i] for i in q])
caisson(12.143,12.72,.2545,-.702,-.463,1);caisson(12.713,12.93,.3745,-.702,-.463,1)
for f in bm.faces:
    f.normal_update()
E=[e for e in bm.edges if len(e.link_faces)==2];bmesh.ops.bevel(bm,geom=E,offset=.008,segments=3,affect='EDGES',profile=.5)
for f in bm.faces: f.smooth=True
for e in bm.edges: e.smooth=not(len(e.link_faces)==2 and e.calc_face_angle(0)>.6)
m=D.meshes.new("CAISSON_PUITS_AV");bm.to_mesh(m);bm.free();m.materials.append(D.materials["INT_PANNEAU"])
o=O.get("CAISSON_PUITS_AV") or D.objects.new("CAISSON_PUITS_AV",m);o.data=m
if not o.users_collection: O["DESSOUS_PLANCHE"].users_collection[0].objects.link(o)
print([tuple(round(k,1) for k in p.normal) for p in m.polygons if p.area>.02],O["DESSOUS_PLANCHE"].users_collection[0].name)
