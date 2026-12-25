# etape 3, 2026-12-24T11:57:01.526Z
import bpy,bmesh
from mathutils import Vector,Matrix
O=bpy.data.objects;MT=bpy.data.materials
def boite(bm,M,c,d,mi):
    v=[bm.verts.new(M@Vector((c[0]+x*d[0]/2,c[1]+y*d[1]/2,c[2]+z*d[2]/2))) for x in(-1,1) for y in(-1,1) for z in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)):
        f=bm.faces.new([v[i] for i in q]);f.material_index=mi
for s,g in(("G",1),("D",-1)):
    o=O["DETECTEUR_VENTRE_"+s];me=o.data;k=[i for i,m in enumerate(me.materials) if m.name=="GE_PHARE"][0];kb=[i for i,m in enumerate(me.materials) if m.name=="GE_BLANC"][0]
    A=set();B=set()
    for f in me.polygons:
        for i in f.vertices:
            if f.material_index==k: A.add(i)
            if f.material_index==kb: B.add(i)
    pa=[me.vertices[i].co for i in A];pb=[me.vertices[i].co for i in B]
    ca=sum(pa,Vector())/len(pa);cb=sum(pb,Vector())/len(pb);N=(ca-cb).normalized()
    h=max([(q-ca).dot(N) for q in pa]);r=max([((q-ca)-N*(q-ca).dot(N)).length for q in pa]);print(s,[round(x,2) for x in N],round(r,3),round(h,3))
    b=(Vector((0,0,1))-N*N.z).normalized();a=b.cross(N);M=Matrix((a,b,N)).transposed().to_4x4();M.translation=o.matrix_world@ca
    e=r*1.5;bm=bmesh.new();boite(bm,M,(0,0,h+.002),(e,e,.012),0)
    for x in(-1,1):
        for y in(-1,1): boite(bm,M,(x*e*.235,y*e*.235,h+.009),(e*.38,e*.38,.004),1)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);t=O["DETECTEUR_RADAR_"+s].data;bm.to_mesh(t);bm.free()
bpy.ops.wm.save_mainfile()
for c in("COCKPIT_0","CABINE_0"):
    for q in bpy.data.collections[c].children: print(c,q.name,len(q.objects),[o.name for o in q.objects if not o.name.startswith(("CK_","PTR_"))][:40])
