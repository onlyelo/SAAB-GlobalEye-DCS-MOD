# etape 2, 2026-12-24T10:22:46.416Z

import bpy,bmesh,math
from mathutils import Vector
D=bpy.data;O=D.objects
def contour(P,n=8):
    Q=[]
    for i in range(len(P)-1):
        p0=P[max(0,i-1)] if i else (P[1][0],-P[1][1]);p1,p2=P[i],P[i+1];p3=P[min(len(P)-1,i+2)]
        for k in range(n):
            t=k/n;Q.append(tuple(.5*(2*p1[c]+(p2[c]-p0[c])*t+(2*p0[c]-5*p1[c]+4*p2[c]-p3[c])*t*t+(3*p1[c]-p0[c]-3*p2[c]+p3[c])*t**3) for c in(0,1)))
    Q.append(P[-1]);return Q
BAS=contour([(10.79,0),(10.785,.10),(10.745,.185),(10.62,.236),(10.40,.281),(10.22,.303),(10.05,.300),(9.62,.215)])
HT=contour([(10.925,0),(10.915,.13),(10.86,.225),(10.69,.292),(10.42,.316),(10.22,.322),(10.05,.309),(9.62,.215)])
ZE=-1.443;bm=bmesh.new();rows=[]
for f,z in((0,ZE),(.33,ZE+.055),(.66,ZE+.11),(1,ZE+.165),(1.6,ZE+.29)):
    r=[]
    for sg in(1,-1):
        K=list(zip(BAS,HT));K=K if sg>0 else K[:0:-1]
        for a,b in K: r.append(bm.verts.new((a[0]+(b[0]-a[0])*min(f,1.25),(a[1]+(b[1]-a[1])*min(f,1.25))*sg,z)))
    rows.append(r)
n=len(rows[0])
for a,b in zip(rows,rows[1:]):
    for j in range(n): bm.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
bm.faces.new(rows[0]);S=set(rows[0])
bmesh.ops.bevel(bm,geom=[e for e in bm.edges if all(v in S for v in e.verts)],offset=.006,segments=2,profile=.5,affect='EDGES')
bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.5
for f in bm.faces: f.smooth=True
m=D.meshes.new("EMBASE_EO");bm.to_mesh(m);bm.free();m.materials.append(D.materials["GE_PEINTURE"]);O["EMBASE_EO"].data=m
# diagnostic optiques
bm=bmesh.new();bm.from_mesh(O["EO_BOULE"].data)
print("bords",sum(e.is_boundary for e in bm.edges),"nonmanifold",sum(len(e.link_faces)>2 for e in bm.edges),"fils",sum(e.is_wire for e in bm.edges))
for f in bm.faces:
    if len(f.verts)>20: print(len(f.verts),[round(k,3) for k in f.calc_center_median()],round(f.calc_area()*1e4,1),f.material_index)
bm.free()
for i in range(1,6):
    o=O["EO_OPTIQUE_%d"%i];c=sum([v.co for v in o.data.vertices],Vector())/len(o.data.vertices);print(o.name,[round(k,3) for k in c],[round(k,2) for k in o.data.polygons[0].normal],o.location,o.scale)

