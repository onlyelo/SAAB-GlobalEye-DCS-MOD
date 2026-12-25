# etape 3, 2026-12-24T11:29:10.522Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
r=O["REF_FUSELAGE_LISSE"];T=BVHTree.FromPolygons([r.matrix_world@v.co for v in r.data.vertices],[p.vertices for p in r.data.polygons])
def dep(p):
    h=T.find_nearest(p);c=Vector((p.x,0,-.05));return h[3] if (p-c).length<(h[0]-c).length else -h[3]
# 1. retirer l'ancien joint du garnissage
o=O["PAROI_POSTE"];bm=bmesh.new();bm.from_mesh(o.data)
K=[f for f in bm.faces if min(dep(v.co) for v in f.verts)<.044 and all(10.5<v.co.x<12.85 and v.co.z>.3 for v in f.verts)]
print("retire",len(K),{o.data.materials[f.material_index].name for f in K})
bmesh.ops.delete(bm,geom=K,context='FACES');bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS');bm.to_mesh(o.data);bm.free();o.data.update()
# 2. joint continu
bm=bmesh.new();bm.from_mesh(O["CABINE_PILOTAGE"].data)
def boucle(x0,x1,s):
    N={}
    for e in bm.edges:
        if e.is_boundary and all(x0<v.co.x<x1 and v.co.y*s>0 and .35<v.co.z<.8 for v in e.verts):
            a,b=e.verts;N.setdefault(a,[]).append(b);N.setdefault(b,[]).append(a)
    L=[next(iter(N))];p=None
    while len(L)<300:
        q=[k for k in N[L[-1]] if k is not p];p=L[-1]
        if not q or q[0] is L[0]: break
        L.append(q[0])
    return [v.co.copy() for v in L]
out=bmesh.new()
for x0,x1 in((10.6,11.6),(11.5,12.8)):
    for s in(1,-1):
        L=boucle(x0,x1,s)
        # points trop proches retires, puis reechantillonnage regulier
        P=[]
        for p in L:
            if not P or (p-P[-1]).length>.004: P.append(p)
        while (P[0]-P[-1]).length<.004: P.pop()
        Q=[]
        for a,b in zip(P,P[1:]+P[:1]):
            n=max(1,round((b-a).length/.03));Q+=[a.lerp(b,i/n) for i in range(n)]
        n=len(Q);C=sum(Q,Vector())/n;R=[]
        for i in range(n):
            h=T.find_nearest(Q[i]);S=h[0];N=h[1].normalized()
            if N.dot(S-Vector((S.x,0,-.05)))<0: N=-N
            t1=(Q[i]-Q[i-1]).normalized();t2=(Q[(i+1)%n]-Q[i]).normalized();t=(t1+t2).normalized();d=t.cross(N).normalized()
            if d.dot(C-S)<0: d=-d
            k=1/max(.6,t.dot(t2))
            R.append([out.verts.new(S+d*u*k-N*z) for u,z in((-.002,.003),(.0055,.003),(.007,.0045),(.007,.0525),(.0055,.054),(-.010,.054),(-.0115,.0525),(-.0115,.048))])
        for i in range(n):
            a,b=R[i],R[(i+1)%n]
            for j in range(7): out.faces.new((a[j],b[j],b[j+1],a[j+1]))
        print(x0,s,"points",len(L),n)
bm.free()
bmesh.ops.recalc_face_normals(out,faces=out.faces)
for f in out.faces: f.smooth=True
for e in out.edges: e.smooth=not(len(e.link_faces)==2 and e.calc_face_angle(0)>.9)
m=D.meshes.new("JOINT_VITRES");out.to_mesh(m);out.free();m.materials.append(D.materials["INT_NOIR"])
# orientation : le flanc interieur doit regarder le centre de la baie
o=O.get("JOINT_VITRES") or D.objects.new("JOINT_VITRES",m);o.data=m
if not o.users_collection: O["VITRE_LAT_G"].users_collection[0].objects.link(o)
def vol(m): return sum(p.normal.dot(p.center-Vector((11.6,0,.55)))*p.area for p in m.polygons)
print("volume",vol(m),"faces",len(m.polygons))
