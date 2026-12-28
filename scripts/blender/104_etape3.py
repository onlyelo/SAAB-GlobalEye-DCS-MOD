# etape 3, 2026-12-24T11:29:37.443Z
import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects;X=Vector((1,0,0))
bpy.context.view_layer.update()
# orientation du joint
o=O["JOINT_VITRES"];r=O["REF_FUSELAGE_LISSE"];T=BVHTree.FromPolygons([r.matrix_world@v.co for v in r.data.vertices],[p.vertices for p in r.data.polygons])
bm=bmesh.new();bm.from_mesh(o.data);bm.normal_update();vu=set();k=0
for f in bm.faces:
    if f in vu: continue
    I=[f];vu.add(f)
    for g in I:
        for e in g.edges:
            for h in e.link_faces:
                if h not in vu: vu.add(h);I.append(h)
    s=0
    for g in I:
        c=g.calc_center_median();h=T.find_nearest(c);n=h[1].normalized()
        if n.dot(h[0]-Vector((h[0].x,0,-.05)))<0: n=-n
        if h[3]<.0033: s+=g.normal.dot(n)
    if s<0: bmesh.ops.reverse_faces(bm,faces=I);k+=1
print("retournes",k);bm.to_mesh(o.data);bm.free();o.data.update()
# detecteurs arriere : embase epousant la coque
P=[];F=[]
for n in("FUSELAGE_AR","KARMAN"):
    q=O[n];b=len(P);P+=[q.matrix_world@v.co for v in q.data.vertices];F+=[[b+i for i in f.vertices] for f in q.data.polygons]
B=BVHTree.FromPolygons(P,F)
def rings(bm,R,mi,cap=True):
    V=[[bm.verts.new(p) for p in z] for z in R];n=len(V[0]);Q=[]
    for a,b in zip(V,V[1:]):
        for i in range(n): Q.append(bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i])))
    if cap: Q+=[bm.faces.new(V[0]),bm.faces.new(V[-1])]
    for f in Q: f.material_index=mi
for s,l in((1,"G"),(-1,"D")):
    a=math.radians(-36);d=Vector((0,math.cos(a)*s,math.sin(a)))
    for i,x in enumerate((-5.05,-5.52)):
        h=B.ray_cast(Vector((x,0,-.05))+d*4,-d);p=h[0];n=h[1] if h[1].dot(d)>0 else -h[1];ax=(n*.62-X*.78).normalized();u=ax.orthogonal().normalized();v=ax.cross(u)
        nb=36;bm=bmesh.new()
        def lathe(prof,mi): rings(bm,[[p+ax*q+u*(z*math.cos(2*math.pi*j/nb))+v*(z*math.sin(2*math.pi*j/nb)) for j in range(nb)] for q,z in prof],mi)
        lathe([(.02,.055),(.165,.055),(.170,.062),(.190,.062),(.195,.055),(.185,.047)],0);lathe([(.145,.046),(.185,.045),(.197,.028),(.200,.005)],2)
        R=[[] for _ in range(9)]
        for j in range(nb):
            e=u*math.cos(2*math.pi*j/nb)+v*math.sin(2*math.pi*j/nb);z0=-e.dot(n)*.0555/ax.dot(n);A=p+e*.0555+ax*(z0+.045);C=p+e*.0555+ax*z0
            g=(e-n*e.dot(n));g=g.normalized() if g.length>.05 else e;E=C+g*.045;q=B.find_nearest(E);E=q[0]-n*.001;q=B.find_nearest(C);C=q[0]+n*.002
            for k in range(8): t=k/7;R[k+1].append(E*(1-t)**2+C*(2*t*(1-t))+A*t*t)
            R[0].append(E-n*.02)
        rings(bm,R,1,False)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        # embase : normales vers l'exterieur
        K=[f for f in bm.faces if f.material_index==1]
        if sum(f.normal.dot(f.calc_center_median()-p-ax*.05)*f.calc_area() for f in K)<0: bmesh.ops.reverse_faces(bm,faces=K)
        for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.6
        for f in bm.faces: f.smooth=True
        o=O["DETECTEUR_AR_%s%d"%(l,i+1)];w=o.matrix_world.inverted()
        for t in bm.verts: t.co=w@t.co
        bm.to_mesh(o.data);bm.free();o.data.update()
# contremarche entre les deux planchers
bm=bmesh.new();V=[bm.verts.new(q) for q in((-.52,-1.03,-.862),(-.52,1.03,-.862),(-.52,1.03,-.744),(-.52,-1.03,-.744))];bm.faces.new(V);bm.normal_update()
if bm.faces[:][0].normal.x<0: bmesh.ops.reverse_faces(bm,faces=bm.faces[:])
m=D.meshes.new("CONTREMARCHE");bm.to_mesh(m);bm.free();m.materials.append(O["PLANCHER_ARRIERE"].data.materials[0]);o=O.get("CONTREMARCHE") or D.objects.new("CONTREMARCHE",m);o.data=m
if not o.users_collection: O["PLANCHER_ARRIERE"].users_collection[0].objects.link(o)
S=D.scenes["RENDU"];c=O["R_test"]
e0=S.view_settings.exposure;cam=S.camera;rx,ry,sm=S.render.resolution_x,S.render.resolution_y,S.cycles.samples
S.render.resolution_x=1000;S.render.resolution_y=700;S.cycles.samples=24
for f,a,b,ln,ex in(("t1",(10.75,.1,.6),(11.3,1.0,.5),18,.75),("t2",(-5.9,1.9,-.9),(-5.3,1.02,-.79),35,.6),("t3",(11.1,-.1,.6),(11.5,1.0,.45),18,.75),("t4",(12.3,2.6,.7),(11.4,1.0,.5),35,.4)):
    a=Vector(a);b=Vector(b);c.location=a;c.rotation_quaternion=(b-a).to_track_quat('-Z','Y');c.data.lens=ln;S.camera=c;S.view_settings.exposure=ex
    S.render.filepath="C:\\Users\\JOUEUR\\AppData\\Local\\Temp\\claude\\s\\752409464844\\scratchpad\\"+f+".png";bpy.ops.render.render(write_still=True,scene="RENDU")
S.view_settings.exposure=e0;S.camera=cam;S.render.resolution_x,S.render.resolution_y,S.cycles.samples=rx,ry,sm
