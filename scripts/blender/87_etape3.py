# etape 3, 2026-12-24T11:21:06.516Z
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
def edite(n,f,vire=()):
    o=O[n];need=["GE_NOIR","GE_METAL_BRUT"];mm=[m.name for m in o.data.materials]
    for k in need:
        if k not in mm: o.data.materials.append(D.materials[k]);mm.append(k)
    bm=bmesh.new();bm.from_mesh(o.data);
    if vire: bmesh.ops.delete(bm,geom=[q for q in bm.faces if mm[q.material_index] in vire],context='FACES');bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
    T=bmesh.new();f(T,mm.index("GE_NOIR"),mm.index("GE_METAL_BRUT"));w=o.matrix_world.inverted();bmesh.ops.transform(T,matrix=w,verts=T.verts);bmesh.ops.recalc_face_normals(T,faces=T.faces)
    for e in T.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.7
    for q in T.faces: q.smooth=True
    m=D.meshes.new("_t");T.to_mesh(m);T.free();bm.from_mesh(m);D.meshes.remove(m);bm.to_mesh(o.data);bm.free();o.data.update()
for s,l in((1,'G'),(-1,'D')):
    P=Vector((-.916,1.86*s,-1.115));A=Vector((-1.187,1.847*s,-2.305));d=(A-P).normalized()
    aft=(-X-d*(-X).dot(d)).normalized();E=-Y*s
    def at(h): return P+d*h
    n1=(aft*.62+E*.78).normalized();n2=(aft*.80+E*.60).normalized()
    u3=at(.70)+aft*.115;v3=A-d*.10+aft*.115;L=(v3-u3).length;k3=(u3+v3)/2+aft*math.sqrt(.09-L*L/4)
    fx=[at(.685)+n*.118 for n in(n1,n2)]
    def fj(bm,N,M):
        for i,n in enumerate((n1,n2)): pipe(bm,[at(.0)+n*.095,at(.20)+n*.102,at(.40)+n*.104,at(.465)+n*.112,at(.54)+n*.105,at(.66)+n*.108],.0065,N);cyl(bm,at(.645)+n*.107,at(.672)+n*.107,.010,M)
        for h in(.12,.32,.60): box(bm,at(h)+(n1+n2).normalized()*.099,(n1-n2).normalized()*.030,(n1+n2).normalized()*.012,d*.011,M)
        box(bm,at(.685)+(n1+n2).normalized()*.100,(n1-n2).normalized()*.030,(n1+n2).normalized()*.016,d*.014,M)
        for i in(0,1): pipe(bm,[fx[i]-(n1 if i==0 else n2)*.010+d*.012,at(.725)+aft*.10+E*(.10-.012*i),u3+E*(.078-.013*i)],.0055,N)
    edite("JAMBE_PRINC_"+l,fj,("GE_NOIR","GE_METAL_BRUT"))
    def bras(a,b):
        t=(b-a).normalized();g=t.cross(Y).normalized();g=g if g.dot(aft)>0 else -g
        def f(bm,N,M):
            for i in(0,1): pipe(bm,[a+E*(.078-.013*i),a.lerp(b,.18)+E*(.062-.013*i)+g*.020,a.lerp(b,.6)+E*(.042-.013*i)+g*.020,b+E*(.050-.013*i)],.0055,N)
            q=a.lerp(b,.45);box(bm,q+E*.045+g*.018,t*.010,E*.018,g*.009,M)
        return f
    edite("COMPAS_HAUT_"+l,bras(u3,k3));edite("COMPAS_BAS_"+l,bras(v3,k3))
    def ft(bm,N,M):
        for k in(1,-1):
            i=0 if k*E.y>0 else 1;pipe(bm,[v3+E*(.078-.013*i),v3+E*.06-aft*.030+d*.02,A-d*.10+aft*.06+Y*.05*k],.0055,N)
        box(bm,A-d*.10+aft*.068,aft*.012,Y*.062,d*.012,M)
    edite("TIGE_PRINC_"+l,ft)
P=Vector((11.90,0,-1.20));A=Vector((12.007,0,-2.4802));d=(A-P).normalized();fw=(X-d*X.dot(d)).normalized()
def nt(h): return P+d*h
def fa(bm,N,M):
    for k in(1,-1):
        for i in(0,1):
            n=(-fw*(.80-.25*i)+Y*k*(.60+.24*i)).normalized();pipe(bm,[nt(.0)+n*.073,nt(.22)+n*.079,nt(.44)+n*.079,nt(.50)+n*.089,nt(.61)+n*.089,nt(.67)+n*.079,nt(.735)+n*.080],.0055,N);cyl(bm,nt(.715)+n*.079,nt(.742)+n*.079,.009,M)
        n=(-fw*.68+Y*k*.73).normalized();t=n.cross(d)
        for h in(.24,.42,.665): box(bm,nt(h)+n*.076,t*.024,n*.010,d*.009,M)
        box(bm,nt(.752)+n*.074,t*.026,n*.014,d*.012,M)
edite("JAMBE_AV",fa,("GE_NOIR","GE_METAL_BRUT"))
# ---- amortisseurs : course de -0.4 (enfonce 6 cm sous le statique) a 1 (detendu)
def ik(B,A,l1,l2,side):
    d=A-B;L=d.length;L=min(max(L,abs(l1-l2)+1e-5),l1+l2-1e-5);u=d.normalized();a=(l1*l1-l2*l2+L*L)/(2*L);h=math.sqrt(max(0,l1*l1-a*a));return B+u*a+Vector((-u.y,u.x))*h*side
def cl(U,V,dr,a,e,arr):
    best=max((1,-1),key=lambda_side_dummy) if False else None
    K=[ik(U,V,a,a,q) for q in(1,-1)];side=1 if (K[0]-U).dot(arr)>(K[1]-U).dot(arr) else -1
    ts=[-.4,-.2,0,.25,.5,.75,1];x=[];y=[]
    for t in ts:
        v=V+dr*e*t;K=ik(U,v,a,a,side);q=K-U;x.append(math.degrees(math.atan2(q.y,q.x)));q=K-v;y.append(math.degrees(math.atan2(q.y,q.x)))
    for z in(x,y):
        for i in range(1,len(z)):
            while z[i]-z[i-1]>180: z[i]-=360
            while z[i]-z[i-1]<-180: z[i]+=360
    k1=[];k2=[]
    for t,p,q in zip(ts,x,y): k1+=[t,-(p-x[2])];k2+=[t,-(q-y[2])]
    return k1,k2
def c2(p): return Vector((p.x,p.z))
for l in "GD":
    P=Vector((-.916,1.86,-1.115));A=Vector((-1.187,1.847,-2.305));d=(A-P).normalized();aft=(-X-d*(-X).dot(d)).normalized()
    k1,k2=cl(c2(P+d*.70+aft*.115),c2(A-d*.10+aft*.115),c2(d),.30,.16,c2(aft));print(l,"avant",[round(k,1) for k in O["COMPAS_HAUT_"+l]["cles"]],"apres",[round(k,1) for k in k1]);O["COMPAS_HAUT_"+l]["cles"]=k1;O["COMPAS_BAS_"+l]["cles"]=k2
P=Vector((11.90,0,-1.20));A=Vector((12.007,0,-2.4802));d=(A-P).normalized();fw=(X-d*X.dot(d)).normalized()
k1,k2=cl(c2(P+d*.90-fw*.095),c2(A-d*.09-fw*.085),c2(d),.20,.13,c2(-fw));print("av",[round(k,1) for k in O["COMPAS_BAS_AV"]["cles"]],[round(k,1) for k in k2]);O["COMPAS_HAUT_AV"]["cles"]=k1;O["COMPAS_BAS_AV"]["cles"]=k2
