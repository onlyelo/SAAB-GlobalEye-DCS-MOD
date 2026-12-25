# etape 2, 2026-12-24T10:02:27.241Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
D=bpy.data;CT=D.collections["TRAIN"]
for o in list(CT.objects): D.objects.remove(o)
def mat(n,col,met,rou):
    m=D.materials.get(n) or D.materials.new(n);m.use_nodes=True;b=next(k for k in m.node_tree.nodes if k.type=="BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value=(*col,1);b.inputs["Metallic"].default_value=met;b.inputs["Roughness"].default_value=rou
mat("GE_PHARE",(.85,.88,.9),0,.05);mat("GE_REFLECTEUR",(.9,.9,.9),1,.12)
W={}
def put(name,bm,mats,loc,parent=None,ang=35,**k):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m)
    for x in mats: m.materials.append(D.materials[x])
    loc=Vector(loc)
    for v in m.vertices: v.co-=loc
    W[name]=loc;o.location=loc
    if parent: o.parent=D.objects[parent];o.location=loc-W[parent]
    CT.objects.link(o)
    for a,b in k.items(): o[a]=b
    return o
def rings(bm,R,mi=0,cap=True,closed=False):
    V=[[bm.verts.new(p) for p in r] for r in R];n=len(V[0]);F=[]
    for a,b in list(zip(V,V[1:]))+([(V[-1],V[0])] if closed else []):
        for i in range(n): F.append(bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i])))
    if cap and not closed: F+=[bm.faces.new(V[0]),bm.faces.new(V[-1])]
    for f in F: f.material_index=mi
def lathe(bm,a,d,prof,mi=0,n=32,cap=True):
    d=Vector(d).normalized();u=d.orthogonal().normalized();v=d.cross(u);a=Vector(a)
    rings(bm,[[a+d*h+u*(r*math.cos(2*math.pi*i/n))+v*(r*math.sin(2*math.pi*i/n)) for i in range(n)] for h,r in prof],mi,cap)
def cyl(bm,a,b,r,mi=0,n=24,ch=.006):
    a=Vector(a);b=Vector(b);L=(b-a).length;ch=min(ch,r*.3,L*.2);lathe(bm,a,b-a,[(0,r-ch),(ch,r),(L-ch,r),(L,r-ch)],mi,n)
def box(bm,c,u,v,w,mi=0):
    c=Vector(c);u=Vector(u);v=Vector(v);w=Vector(w);P=[bm.verts.new(c+u*a+v*b+w*d) for a in(-1,1) for b in(-1,1) for d in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)): bm.faces.new([P[i] for i in q]).material_index=mi
def pipe(bm,P,r,mi=0,n=8):
    P=[Vector(p) for p in P];Q=[]
    for i in range(len(P)-1):
        a=P[max(i-1,0)];b=P[i];c=P[i+1];d=P[min(i+2,len(P)-1)]
        for k in range(6):
            t=k/6;Q.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    Q.append(P[-1]);R=[];u=None
    for i,p in enumerate(Q):
        d=(Q[min(i+1,len(Q)-1)]-Q[max(i-1,0)]).normalized();u=(u-d*u.dot(d)).normalized() if u else d.orthogonal().normalized();v=d.cross(u)
        R.append([p+u*(r*math.cos(2*math.pi*j/n))+v*(r*math.sin(2*math.pi*j/n)) for j in range(n)])
    rings(bm,R,mi)
def link(bm,a,b,w0,w1,t,mi=0):
    # biellette plate en A : largeur (Y) w0->w1, evidee
    a=Vector(a);b=Vector(b);d=(b-a).normalized();n=d.cross(Vector((0,1,0))).normalized()
    for s in(1,-1):
        p=a+Vector((0,s*w0,0));q=b+Vector((0,s*w1,0));e=(q-p).normalized();sd=n.cross(e)
        box(bm,(p+q)/2,(q-p)/2,n*t,sd*t*1.3,mi)
    m=a.lerp(b,.55);box(bm,m,Vector((0,w0*.45+w1*.55,0)),n*t*.8,d*t*1.2,mi)
    cyl(bm,a-Vector((0,w0+t*1.6,0)),a+Vector((0,w0+t*1.6,0)),t*1.5,mi,16);cyl(bm,b-Vector((0,w1+t*1.6,0)),b+Vector((0,w1+t*1.6,0)),t*1.4,mi,16)
def wheel(name,c,r,w,rr,s,parent,slots,grooves):
    bm=bmesh.new();h=w/2;N=64;c=Vector(c)
    tp=[(rr,-h*.70),(rr+.018,-h*.84),(rr+.2*(r-rr),-h*.95),(rr+.42*(r-rr),-h),(rr+.68*(r-rr),-h*.96),(r-.035,-h*.80),(r-.012,-h*.6),(r-.002,-h*.46)]
    mid=[];g=grooves;span=h*.80
    for i in range(g):
        y=-span/2+span*i/(g-1);q=.009;mid+=[(r,y-q),(r-.010,y-q*.7),(r-.010,y+q*.7),(r,y+q)]
    P=tp+mid+[(a,-b) for a,b in reversed(tp)]
    def rv(Q,mi):
        V=[[bm.verts.new(c+Vector((a*math.cos(2*math.pi*i/N),b,a*math.sin(2*math.pi*i/N)))) if a>0 else None for a,b in Q] for i in range(N)]
        ce={j:bm.verts.new(c+Vector((0,b,0))) for j,(a,b) in enumerate(Q) if a==0}
        for i in range(N):
            for j in range(len(Q)-1):
                q=[V[i][j] or ce[j],V[i][j+1] or ce[j+1],V[(i+1)%N][j+1],V[(i+1)%N][j]];q=[x for x in q if x]
                bm.faces.new(q).material_index=mi
    rv(P,0)
    rv([(rr+.003,h*.70*s),(rr-.004,h*.80*s),(rr-.016,h*.80*s),(rr-.024,h*.66*s),(rr*.86,h*.34*s),(rr*.50,h*.26*s),(rr*.44,h*.50*s),(rr*.40,h*.58*s),(rr*.20,h*.60*s),(rr*.17,h*.54*s),(0,h*.54*s)],1)
    rv([(rr+.003,-h*.70*s),(rr-.016,-h*.76*s),(rr*.90,-h*.2*s),(rr*.3,-h*.1*s),(0,-h*.1*s)],1)
    ri,ro=rr*.55,rr*.83
    for k in range(slots):
        a=2*math.pi*k/slots;u=Vector((math.cos(a),0,math.sin(a)));v=Vector((-math.sin(a),0,math.cos(a)));Y=Vector((0,s,0));f=min(.36*2*math.pi/slots*rr*.68,.05)
        p=[u*ri-v*f*.62,u*ri+v*f*.62,u*ro+v*f,u*ro-v*f];z=[.275,.275,.335,.335]
        q=[bm.verts.new(c+x+Y*(h*zz+.003)) for x,zz in zip(p,z)];bm.faces.new(q).material_index=2
    for k in range(8):
        a=2*math.pi*k/8;b=c+Vector((math.cos(a)*rr*.32,h*.59*s,math.sin(a)*rr*.32));cyl(bm,b,b+Vector((0,.012*s,0)),.009,3,6,.002)
    bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.00004)
    put(name,bm,["GE_PNEU","GE_BLANC","GE_NOIR","GE_METAL_BRUT"],c,parent,32,axe=[0.0,1.0,0.0],cmd="roues",deg=360.0)
KL=[0.,0.,.2,0.,.8,1.,1.,1.]
def leg(t): return min(1,max(0,(t-.2)/.6))
def ik(B,A,l1,l2,side):
    d=A-B;L=d.length;L=min(max(L,abs(l1-l2)+1e-5),l1+l2-1e-5);u=d.normalized();a=(l1*l1-l2*l2+L*L)/(2*L);h=math.sqrt(max(0,l1*l1-a*a));return B+u*a+Vector((-u.y,u.x))*h*side
def unwrap(L):
    o=[L[0]]
    for a in L[1:]:
        while a-o[-1]>180:a-=360
        while a-o[-1]<-180:a+=360
        o.append(a)
    return o
def brace(plane,P,A,B,l1,l2,side,deg,sg):
    # plan 2D ; renvoie genou au repos et les cles en degres (sg : sens axe)
    ts=[0]+[.2+.6*k/20 for k in range(21)]+[1];U=[];V=[];K0=None;KP=[]
    for t in ts:
        a=math.radians(deg*leg(t)*sg);c,s=math.cos(a),math.sin(a);d=A-P;At=P+Vector((d.x*c-d.y*s,d.x*s+d.y*c));K=ik(B,At,l1,l2,side);K0=K0 or K;KP.append(K)
        q=K-B;U.append(math.degrees(math.atan2(q.y,q.x)));q=K-At;V.append(math.degrees(math.atan2(q.y,q.x))-math.degrees(a))
    U=unwrap(U);V=unwrap(V);ku=[];kv=[]
    for t,u,v in zip(ts,U,V): ku+=[t,(u-U[0])*sg];kv+=[t,(v-V[0])*sg]
    return K0,ku,kv,KP
def compas(U,V,dirn,a,b,side,e,sg):
    ts=[0,.25,.5,.75,1];x=[];y=[];K0=None
    for t in ts:
        v=V+dirn*e*t;K=ik(U,v,a,b,side);K0=K0 or K;q=K-U;x.append(math.degrees(math.atan2(q.y,q.x)));q=K-v;y.append(math.degrees(math.atan2(q.y,q.x)))
    x=unwrap(x);y=unwrap(y);k1=[];k2=[]
    for t,p,q in zip(ts,x,y): k1+=[t,(p-x[0])*sg];k2+=[t,(q-y[0])*sg]
    return K0,k1,k2
Y=Vector((0,1,0));X=Vector((1,0,0))
# ================= TRAIN PRINCIPAL
for s,l in((1,'G'),(-1,'D')):
    P=Vector((-.916,1.86*s,-1.115));A=Vector((-1.187,1.847*s,-2.305));d=(A-P).normalized();LL=(A-P).length
    def at(h): return P+d*h
    aft=(-X-d*(-X).dot(d)).normalized()
    bm=bmesh.new()
    lathe(bm,at(-.06),d,[(0,.075),(.02,.092),(.42,.092),(.43,.102),(.50,.102),(.51,.092),(.70,.092),(.71,.108),(.775,.108),(.79,.085)],0,36)
    cyl(bm,P+X*.30,P-X*.21,.052,0,28);cyl(bm,P+X*.31,P+X*.27,.066,0,24);cyl(bm,P-X*.215,P-X*.18,.066,0,24)
    a0=at(.42);lug=Vector((-.67,a0.y,a0.z));cyl(bm,a0,lug+X*.02,.036,0,20);box(bm,at(.36)+X*.10,X*.09,Vector((0,.018,0)),d*.05)
    u0=at(.70)+aft*.115;box(bm,at(.70)+aft*.09,aft*.03,Y*.05,d*.03)
    pipe(bm,[at(.02)+Y*.097*s+aft*.03,at(.3)+Y*.105*s+aft*.03,at(.6)+Y*.107*s+aft*.04,at(.76)+Y*.12*s+aft*.05],.007,1)
    pipe(bm,[at(.02)+Y*.095*s+aft*.05,at(.3)+Y*.10*s+aft*.05,at(.6)+Y*.102*s+aft*.06,at(.76)+Y*.115*s+aft*.07],.006,1)
    for h in(.15,.35,.6): box(bm,at(h)+Y*.10*s+aft*.04,aft*.03,Y*.012,d*.012,2)
    dg=-79.0*s
    put("JAMBE_PRINC_"+l,bm,["GE_BLANC","GE_NOIR","GE_METAL_BRUT"],P,None,axe=[1.,0.,0.],cmd="train",deg=dg,cles=KL)
    e=.16;bm=bmesh.new()
    cyl(bm,at(.55),A-d*.05,.066,1,32);lathe(bm,A-d*.17,d,[(0,.068),(.03,.082),(.20,.09),(.24,.07),(.255,.04)],0,28)
    cyl(bm,A-Y*.40,A+Y*.40,.045,1,24);cyl(bm,A-Y*.14,A+Y*.14,.078,0,28)
    for k in(1,-1):
        lathe(bm,A+Y*.115*k,Y*k,[(0,.10),(0,.175),(.018,.185),(.03,.185),(.031,.17),(.04,.17),(.041,.185),(.053,.185),(.054,.17),(.063,.17),(.064,.185),(.12,.185)],2,36)
        for j in range(5):
            q=2*math.pi*j/5;b=A+Y*.118*k+Vector((math.cos(q)*.135,0,math.sin(q)*.135));cyl(bm,b,b-Y*.028*k,.022,0,12)
        pipe(bm,[A-d*.10+aft*.06+Y*.05*k,A-d*.16+aft*.12+Y*.09*k,A-d*.13+aft*.13+Y*.12*k],.007,3)
    v0=A-d*.10+aft*.115;box(bm,A-d*.10+aft*.09,aft*.03,Y*.05,d*.028,0)
    put("TIGE_PRINC_"+l,bm,["GE_BLANC","GE_METAL_BRUT","GE_REFLECTEUR","GE_NOIR"],A,"JAMBE_PRINC_"+l,cmd="amortisseurs",glisse=[float(x) for x in d*e])
    def c2(p): return Vector((p.x,p.z))
    def c3(q): return Vector((q.x,A.y,q.y))
    K,k1,k2=compas(c2(u0),c2(v0),c2(d),.30,.30,-1,e,-1)
    if K.x>c2(u0).x: K,k1,k2=compas(c2(u0),c2(v0),c2(d),.30,.30,1,e,-1)
    u3=c3(c2(u0));v3=c3(c2(v0));k3=c3(K)
    bm=bmesh.new();link(bm,u3,k3,.055,.022,.012);put("COMPAS_HAUT_"+l,bm,["GE_BLANC"],u3,"JAMBE_PRINC_"+l,axe=[0.,1.,0.],cmd="amortisseurs",deg=1.,cles=k1)
    bm=bmesh.new();link(bm,v3,k3,.055,.022,.012);put("COMPAS_BAS_"+l,bm,["GE_BLANC"],v3,"TIGE_PRINC_"+l,axe=[0.,1.,0.],cmd="amortisseurs",deg=1.,cles=k2)
    for k,y in(("INT",1.5551),("EXT",2.1396)): wheel("ROUE_PRINC_%s_%s"%(l,k),(A.x,y*s,A.z),.43,.24,.235,s if k=="EXT" else -s,"TIGE_PRINC_"+l,18,4)
    # contrefiche laterale (plan y,z a x=-.67)
    B=Vector((1.25*s,-1.02));Q=Vector((lug.y,lug.z));PP=Vector((P.y,P.z));side=1*s
    K,ku,kv,KP=brace('yz',PP,Q,B,.402,.402,side,dg,1)
    if KP[-1].y>-1.2: K,ku,kv,KP=brace('yz',PP,Q,B,.402,.402,-side,dg,1)
    b3=Vector((-.67,B.x,B.y));k3=Vector((-.67,K.x,K.y));print(l,"genou",[tuple(round(x,2) for x in q) for q in KP[::5]])
    bm=bmesh.new();cyl(bm,b3,k3,.030,0,20);cyl(bm,b3-X*.045,b3+X*.06,.036,0,20);cyl(bm,k3-X*.04,k3+X*.04,.034,0,20);put("CONTREFICHE_HAUT_"+l,bm,["GE_BLANC"],b3,None,axe=[1.,0.,0.],cmd="train",deg=1.,cles=ku)
    bm=bmesh.new();cyl(bm,lug,k3,.027,0,20);cyl(bm,lug-X*.035,lug+X*.035,.036,0,20);put("CONTREFICHE_BAS_"+l,bm,["GE_BLANC"],lug,"JAMBE_PRINC_"+l,axe=[1.,0.,0.],cmd="train",deg=1.,cles=kv)
# ================= TRAIN AVANT
P=Vector((11.90,0,-1.20));A=Vector((12.007,0,-2.4802));d=(A-P).normalized();fw=(X-d*X.dot(d)).normalized()
def nt(h): return P+d*h
bm=bmesh.new()
lathe(bm,nt(-.05),d,[(0,.055),(.015,.070),(.50,.070),(.51,.082),(.60,.082),(.61,.070),(.80,.070)],0,32)
cyl(bm,P-Y*.235,P+Y*.235,.042,0,24)
for k in(1,-1): cyl(bm,P+Y*.225*k,P+Y*.19*k,.056,0,20);box(bm,nt(.13)+Y*.10*k,d*.13,Y*.012,fw*.03)
q0=nt(.58)+fw*.05;cyl(bm,q0-Y*.125,q0+Y*.125,.028,0,16);box(bm,nt(.58)+fw*.03,fw*.03,Y*.03,d*.04)
cyl(bm,nt(.745)-Y*.13+fw*.02,nt(.745)+Y*.13+fw*.02,.02,0,14)
pipe(bm,[nt(.03)-fw*.075+Y*.03,nt(.35)-fw*.08+Y*.035,nt(.7)-fw*.085+Y*.04,nt(.84)-fw*.10+Y*.04],.007,1);pipe(bm,[nt(.03)-fw*.075-Y*.03,nt(.35)-fw*.08-Y*.035,nt(.7)-fw*.085-Y*.04,nt(.84)-fw*.10-Y*.04],.006,1)
put("JAMBE_AV",bm,["GE_BLANC","GE_NOIR"],P,None,axe=[0.,1.,0.],cmd="train",deg=-105.2,cles=KL)
o=D.objects["TRAPPE_JAMBE_AV"];o.parent=D.objects["JAMBE_AV"];o.location=(0,0,0)
for k,l in((1,'G'),(-1,'D')):
    c=nt(.745)+Y*.115*k+fw*.03
    bm=bmesh.new();lathe(bm,c,X,[(-.055,.02),(-.045,.045),(0,.062),(.028,.066),(.034,.062),(.026,.057),(-.01,.05),(-.03,.02)],0,32);lathe(bm,c,X,[(.018,.056),(.026,.045),(.030,.02)],1,32);put("PHARE_TRAIN_"+l,bm,["GE_BLANC","GE_PHARE"],c,"JAMBE_AV")
bm=bmesh.new();c=nt(.90);lathe(bm,nt(.80),d,[(0,.075),(.01,.088),(.15,.088),(.165,.07)],0,32)
for k in(1,-1):
    lathe(bm,c+fw*.085+Y*.02*k,Y*k,[(0,.030),(.10,.030),(.102,.040),(.15,.040),(.152,.030),(.165,.030)],0,20);box(bm,c+fw*.07+Y*.05*k,fw*.03,Y*.015,d*.03)
u0=c-fw*.095;box(bm,c-fw*.08,fw*.025,Y*.035,d*.022)
put("DIRECTION_AV",bm,["GE_BLANC"],c,"JAMBE_AV",axe=[float(x) for x in d],cmd="orientation_roue",deg=65.0)
e=.13;bm=bmesh.new();cyl(bm,nt(.70),A-d*.04,.047,1,28);lathe(bm,A-d*.13,d,[(0,.05),(.02,.06),(.14,.064),(.18,.05),(.19,.03)],0,24)
cyl(bm,A-Y*.25,A+Y*.25,.030,1,20);cyl(bm,A-Y*.115,A+Y*.115,.048,0,24)
v0=A-d*.09-fw*.085;box(bm,A-d*.09-fw*.06,fw*.03,Y*.035,d*.02);box(bm,A+fw*.075,fw*.035,Y*.022,d*.014);cyl(bm,A+fw*.105-Y*.04,A+fw*.105+Y*.04,.012,1,12)
put("TIGE_AV",bm,["GE_BLANC","GE_METAL_BRUT"],A,"DIRECTION_AV",cmd="amortisseurs",glisse=[float(x) for x in d*e])
def n2(p): return Vector((p.x,p.z))
def n3(q): return Vector((q.x,0,q.y))
K,k1,k2=compas(n2(u0),n2(v0),n2(d),.20,.20,-1,e,-1)
if K.x>n2(u0).x: K,k1,k2=compas(n2(u0),n2(v0),n2(d),.20,.20,1,e,-1)
bm=bmesh.new();link(bm,u0,n3(K),.038,.016,.009);put("COMPAS_HAUT_AV",bm,["GE_BLANC"],u0,"DIRECTION_AV",axe=[0.,1.,0.],cmd="amortisseurs",deg=1.,cles=k1)
bm=bmesh.new();link(bm,v0,n3(K),.038,.016,.009);put("COMPAS_BAS_AV",bm,["GE_BLANC"],v0,"TIGE_AV",axe=[0.,1.,0.],cmd="amortisseurs",deg=1.,cles=k2)
for k,l in((1,'G'),(-1,'D')): wheel("ROUE_AV_"+l,(A.x,.2244*k,A.z),.2548,.164,.137,k,"TIGE_AV",10,3)
B=Vector((12.30,-.88));Q=n2(q0)
K,ku,kv,KP=brace('xz',n2(P),Q,B,.476,.476,1,-105.2,-1)
if KP[-1].y<-.9: K,ku,kv,KP=brace('xz',n2(P),Q,B,.476,.476,-1,-105.2,-1)
print("genou av",[tuple(round(x,2) for x in q) for q in KP[::3]])
b3=n3(B);k3=n3(K);bm=bmesh.new()
for k in(1,-1): cyl(bm,b3+Y*.10*k,k3+Y*.10*k,.024,0,18)
cyl(bm,b3-Y*.245,b3+Y*.245,.028,0,18);cyl(bm,k3-Y*.125,k3+Y*.125,.027,0,18);put("CONTREFICHE_HAUT_AV",bm,["GE_BLANC"],b3,None,axe=[0.,1.,0.],cmd="train",deg=1.,cles=ku)
bm=bmesh.new()
for k in(1,-1): cyl(bm,q0+Y*.10*k,k3+Y*.10*k,.021,0,18)
put("CONTREFICHE_BAS_AV",bm,["GE_BLANC"],q0,"JAMBE_AV",axe=[0.,1.,0.],cmd="train",deg=1.,cles=kv)
bpy.context.view_layer.update()
bpy.ops.wm.save_mainfile()
print(len(CT.objects),sum(len(p.vertices)-2 for o in CT.objects for p in o.data.polygons))
print([(o.name,round(min((o.matrix_world@v.co).z for v in o.data.vertices),3)) for o in CT.objects if o.name.startswith("ROUE")])

