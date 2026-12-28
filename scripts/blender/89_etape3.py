# etape 3, 2026-12-24T11:22:14.207Z
import bpy,bmesh,math
from mathutils import Vector
D=bpy.data;O=D.objects
Y=Vector((0,1,0));X=Vector((1,0,0))
bpy.context.view_layer.update()
def rings(bm,R,mi):
    V=[[bm.verts.new(p) for p in r] for r in R];n=len(V[0]);F=[]
    for a,b in zip(V,V[1:]):
        for i in range(n): F.append(bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i])))
    F+=[bm.faces.new(V[0]),bm.faces.new(V[-1])]
    for f in F: f.material_index=mi;f.smooth=True
def pipe(bm,P,r,mi,n=8):
    Q=[]
    for i in range(len(P)-1):
        a=P[max(i-1,0)];b=P[i];c=P[i+1];d=P[min(i+2,len(P)-1)]
        for k in range(6): t=k/6;Q.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    Q.append(P[-1]);R=[];u=None
    for i,p in enumerate(Q):
        d=(Q[min(i+1,len(Q)-1)]-Q[max(i-1,0)]).normalized();u=(u-d*u.dot(d)).normalized() if u else d.orthogonal().normalized();v=d.cross(u);R.append([p+u*(r*math.cos(2*math.pi*j/n))+v*(r*math.sin(2*math.pi*j/n)) for j in range(n)])
    rings(bm,R,mi)
def box(bm,c,u,v,w,mi):
    P=[bm.verts.new(c+u*a+v*b+w*d) for a in(-1,1) for b in(-1,1) for d in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)): bm.faces.new([P[i] for i in q]).material_index=mi
def cyl(bm,a,b,r,mi,n=12):
    d=(b-a).normalized();u=d.orthogonal().normalized();v=d.cross(u);rings(bm,[[p+u*(r*math.cos(2*math.pi*j/n))+v*(r*math.sin(2*math.pi*j/n)) for j in range(n)] for p in(a,b)],mi)
def debut(n,vire=(),fin=0):
    o=O[n];mm=[m.name for m in o.data.materials]
    bm=bmesh.new();bm.from_mesh(o.data)
    if vire: bmesh.ops.delete(bm,geom=[q for q in bm.faces if mm[q.material_index] in vire],context='FACES');bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
    if fin: bm.verts.ensure_lookup_table();bmesh.ops.delete(bm,geom=bm.verts[-fin:],context='VERTS')
    bm.to_mesh(o.data);bm.free();return bmesh.new(),mm.index("GE_NOIR"),mm.index("GE_METAL_BRUT")
def finit(n,T):
    o=O[n];bmesh.ops.transform(T,matrix=o.matrix_world.inverted(),verts=T.verts);bmesh.ops.recalc_face_normals(T,faces=T.faces)
    for e in T.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.7
    for q in T.faces: q.smooth=True
    m=D.meshes.new("_t");T.to_mesh(m);T.free();bm=bmesh.new();bm.from_mesh(o.data);bm.from_mesh(m);D.meshes.remove(m);bm.to_mesh(o.data);bm.free();o.data.update()
def ik(B,A,l,side):
    d=A-B;q=min(d.length,2*l-1e-5);u=d.normalized();h=math.sqrt(max(0,l*l-q*q/4));return B+u*(q/2)+Vector((-u.y,u.x))*(h*side)
for s,l in((1,'G'),(-1,'D')):
    P=Vector((-.916,1.86*s,-1.115));A=Vector((-1.187,1.847*s,-2.305));d=(A-P).normalized()
    fw=(X-d*X.dot(d)).normalized();E=-Y*s
    def at(h): return P+d*h
    n1=(fw*.10+E).normalized();n2=(fw*.34+E*.94).normalized();nm=(n1+n2).normalized();tg=(n1-n2).normalized()
    u3=at(.70)+fw*.118;v3=A-d*.10+fw*.118;u3.y=A.y;v3.y=A.y;U=Vector((u3.x,u3.z));V=Vector((v3.x,v3.z));dd=Vector((d.x,d.z));side=1
    if ik(U,V,.297,1).x<U.x: side=-1
    ts=(-.4,-.2,0,.25,.5,.75,1);a1=[];a2=[]
    for t in ts:
        w=V+dd*.16*t;k=ik(U,w,.297,side);q=k-U;a1.append(math.degrees(math.atan2(q.y,q.x)));q=k-w;a2.append(math.degrees(math.atan2(q.y,q.x)))
        if t==0: k3=Vector((k.x,A.y,k.y))
    for A_ in(a1,a2):
        for i in range(1,7):
            while A_[i]-A_[i-1]>180: A_[i]-=360
            while A_[i]-A_[i-1]<-180: A_[i]+=360
    for n,A_ in(("COMPAS_HAUT_",a1),("COMPAS_BAS_",a2)):
        c=[]
        for t,x in zip(ts,A_): c+=[float(t),-(x-A_[2])]
        O[n+l]["cles"]=c
    if s>0: print("cles",[round(k,1) for k in O["COMPAS_HAUT_G"]["cles"]],"origine",(O["COMPAS_HAUT_G"].matrix_world.translation-u3).length,(O["COMPAS_BAS_G"].matrix_world.translation-v3).length)
    bm,N,M=debut("JAMBE_PRINC_"+l,("GE_NOIR","GE_METAL_BRUT"))
    for i,n in enumerate((n1,n2)):
        pipe(bm,[at(.0)+n*.095,at(.20)+n*.102,at(.40)+n*.104,at(.465)+n*.112,at(.54)+n*.105,at(.66)+n*.108],.0065,N);cyl(bm,at(.645)+n*.107,at(.672)+n*.107,.010,M)
        pipe(bm,[at(.697)+n*.108,at(.722)+fw*.075+E*(.105-.012*i),u3+E*(.082-.013*i)],.0055,N)
    for h in(.12,.32,.60): box(bm,at(h)+nm*.099,tg*.024,nm*.012,d*.011,M)
    box(bm,at(.685)+nm*.104,tg*.026,nm*.012,d*.014,M);finit("JAMBE_PRINC_"+l,bm)
    for nom,a,b in(("COMPAS_HAUT_",u3,k3),("COMPAS_BAS_",v3,k3)):
        t=(b-a).normalized();g=t.cross(Y).normalized();g=g if g.dot(fw)>0 else -g;bm,N,M=debut(nom+l,(),312)
        for i in(0,1): pipe(bm,[a+E*(.082-.013*i),a.lerp(b,.18)+E*(.062-.013*i)+g*.023,a.lerp(b,.6)+E*(.048-.013*i)+g*.023,b+E*(.060-.013*i)],.0055,N)
        box(bm,a.lerp(b,.42)+E*.048+g*.020,t*.010,E*.018,g*.009,M);finit(nom+l,bm)
    bm,N,M=debut("TIGE_PRINC_"+l,(),216);aft=-fw
    for k in(1,-1):
        i=0 if k*E.y>0 else 1;pipe(bm,[v3+E*(.082-.013*i),A-d*.115+fw*.06+E*(.098-.012*i),A-d*.112+aft*.02+E*(.102-.012*i),A-d*.105+aft*.062+Y*.05*k],.0055,N)
    finit("TIGE_PRINC_"+l,bm)
S=D.scenes["RENDU"];c=O["R_test"];e0=S.view_settings.exposure;cam=S.camera;rx,ry,sm=S.render.resolution_x,S.render.resolution_y,S.cycles.samples
S.view_settings.exposure=1.3;S.render.resolution_x=1000;S.render.resolution_y=700;S.cycles.samples=24
for f,a,b,ln in(("t1",(.9,.3,-2.5),(-.9,1.6,-1.6),30),("t2",(-2.6,3.6,-2.35),(-.9,1.9,-1.6),34),("t3",(13.6,.7,-2.5),(12.2,0,-1.3),30),("t4",(11.0,.9,-2.35),(12.0,0,-1.5),30)):
    a=Vector(a);b=Vector(b);c.location=a;c.rotation_quaternion=(b-a).to_track_quat('-Z','Y');c.data.lens=ln;S.camera=c
    S.render.filepath="C:\\Users\\JOUEUR\\AppData\\Local\\Temp\\claude\\s\\752409464844\\scratchpad\\"+f+".png";bpy.ops.render.render(write_still=True,scene="RENDU")
S.view_settings.exposure=e0;S.camera=cam;S.render.resolution_x,S.render.resolution_y,S.cycles.samples=rx,ry,sm
