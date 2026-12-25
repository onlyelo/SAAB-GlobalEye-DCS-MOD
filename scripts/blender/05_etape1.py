import bpy,bmesh,math
from mathutils import Vector,Matrix
SX,OX,SY,OZ=1.0405,14.4,1.0437,-.665
def T(p): return Vector((SX*p[0]+OX,SY*p[1],p[2]+OZ))
lod=bpy.data.collections["LOD_0_300"]
def coll(n):
    c=bpy.data.collections.get(n)
    if not c: c=bpy.data.collections.new(n);lod.children.link(c)
    for o in list(c.objects): bpy.data.objects.remove(o)
    return c
CE=coll("EMPENNAGE");CM=coll("MOTEURS");CC=coll("CARENAGES")
def smooth(tab,k,x,key=0):
    t=[tab[i] for _,i in sorted((r[key],i) for i,r in enumerate(tab))];n=len(t);h=[t[i+1][key]-t[i][key] for i in range(n-1)];d=[(t[i+1][k]-t[i][k])/h[i] for i in range(n-1)];m=[d[0]]
    for i in range(1,n-1):
        if d[i-1]*d[i]<=0:m.append(0)
        else:
            a=2*h[i]+h[i-1];b=h[i]+2*h[i-1];m.append((a+b)/(a/d[i-1]+b/d[i]))
    m.append(d[-1]);x=min(max(x,t[0][key]),t[-1][key]);i=0
    while i<n-2 and t[i+1][key]<x:i+=1
    u=(x-t[i][key])/h[i]
    return (1+2*u)*(1-u)**2*t[i][k]+u*(1-u)**2*h[i]*m[i]+u*u*(3-2*u)*t[i+1][k]+u*u*(u-1)*h[i]*m[i+1]
def yt(x,tc):
    x=min(max(x,0),1);return 5*tc*(.2969*math.sqrt(x)-.126*x-.3516*x*x+.2843*x**3-.1036*x**4)+.0015*x
def cs(a,b,n):
    u=math.sqrt(a);v=math.sqrt(b);return [(u+(v-u)*i/n)**2 for i in range(n+1)]
def bez(a,b,c,n): return [a*(1-i/n)**2+b*2*(i/n)*(1-i/n)+c*(i/n)**2 for i in range(n+1)]
def prof(kind,tc,h=.7):
    e=.004
    if kind=='full': return [Vector((x,yt(x,tc))) for x in reversed(cs(0,1,26))]+[Vector((x,-yt(x,tc))) for x in cs(0,1,26)][1:]
    if kind=='box':
        return [Vector((x,yt(x,tc))) for x in reversed(cs(0,h-e,22))]+[Vector((x,-yt(x,tc))) for x in cs(0,h-e,22)][1:]+bez(Vector((h-e,-yt(h,tc))),Vector((h-.045,0)),Vector((h-e,yt(h,tc))),8)[1:-1]
    n=10;k=(1-h)/n
    return [Vector((1-k*i,yt(1-k*i,tc))) for i in range(n+1)]+bez(Vector((h,yt(h,tc))),Vector((h-.035,0)),Vector((h,-yt(h,tc))),8)[1:-1]+[Vector((h+k*i,-yt(h+k*i,tc))) for i in range(n+1)]
def loft(bm,secs,cap=True):
    V=[[bm.verts.new(p) for p in s] for s in secs];n=len(V[0])
    for a,b in zip(V,V[1:]):
        for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
    if cap:
        f=[bm.faces.new(V[0]),bm.faces.new(V[-1])];bmesh.ops.triangulate(bm,faces=f,ngon_method='EAR_CLIP')
def fini(name,bm,mats,dst,hinge=None,ang=38):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=bpy.data.meshes.new(name);bm.to_mesh(m);bm.free();o=bpy.data.objects.new(name,m)
    for k in mats: m.materials.append(bpy.data.materials[k])
    if hinge:
        a,b=hinge;o.location=(a+b)/2
        for v in m.vertices: v.co-=o.location
        o["axe"]=(b-a).normalized()
    dst.objects.link(o);return o
def sect(st,P): return [T(st[0]+st[1]*p.x+st[2]*p.y) for p in P]
def sg(v): return 1 if v>0 else -1 if v<0 else 0
def flipy(P,s): return [Vector((p.x,p.y*s,p.z)) for p in P]
PM=["GE_PEINTURE","GE_METAL_BRUT"]
LEz=[(-19.75,1.2),(-19.95,1.9),(-20.12,2.2),(-20.32,2.42),(-20.62,2.62),(-21.01,2.90),(-21.98,3.75),(-22.95,4.59),(-23.57,5.18),(-23.75,5.3)]
def fst(z):
    a=smooth(LEz,0,z,1);b=-24.21-.692*(z-1.28);c=a-b;return (Vector((a,0,z)),Vector((-c,0,0)),Vector((0,c,0)))
def ftc(z): return min(.105,-.42/fst(z)[1].x)
def rng(a,b,h):
    n=max(1,round((b-a)/h));return [a+(b-a)*i/n for i in range(n+1)]
def fsec(z,k): return sect(fst(z),prof(k,ftc(z),.70))
for nm,bays in(("DERIVE_BAS",[(1.2,1.5,'full'),(1.5,3.1,'box')]),("DERIVE_HAUT",[(3.1,4.55,'box'),(4.55,5.2,'full')])):
    bm=bmesh.new()
    for a,b,k in bays: loft(bm,[fsec(z,k) for z in rng(a,b,.1)])
    fini(nm,bm,PM,CE)
bm=bmesh.new();loft(bm,[fsec(z,'gov') for z in rng(1.51,4.54,.25)])
def fh(z,h):
    s=fst(z);return T(s[0]+s[1]*h)
fini("GOUVERNE_DIRECTION",bm,PM,CE,(fh(1.51,.715),fh(4.54,.715)))
def strip(name,secs,dst):
    bm=bmesh.new();V=[[bm.verts.new(p) for p in s] for s in secs]
    for a,b in zip(V,V[1:]):
        for i in range(len(a)-1): bm.faces.new((a[i],a[i+1],b[i+1],b[i]))
    # bande ouverte : normales vers l'avant (+X)
    fini(name,bm,["GE_METAL_BRUT"],dst);m=bpy.data.objects[name].data
    if sum(p.normal.x*p.area for p in m.polygons)<0: m.flip_normals()
S=[]
for z in rng(3.0,5.0,.2):
    s=fst(z);S.append([T(s[0]+s[1]*p.x+s[2]*p.y+Vector((.004,.004*sg(p.y),0))) for p in prof('full',ftc(z)) if p.x<.035])
strip("BA_DERIVE",S,CE)
def ex(c,e): return math.copysign(abs(c)**(2/e),c)
def ringT(top,bot,w,n=40,e=2.4):
    t=Vector((top[0],0,top[1]));b=Vector((bot[0],0,bot[1]));m=(t+b)/2;d=(t-b)/2;o=[]
    for i in range(n):
        a=2*math.pi*i/n;p=m+d*ex(math.cos(a),e);p.y=w*ex(math.sin(a),e);o.append(T(p))
    return o
def spl(tab,x): return [smooth(tab,k,x) for k in range(1,len(tab[0]))]
B=[(0,-23.45,5.10,-23.45,5.06,.01),(.04,-23.58,5.22,-23.5,4.98,.08),(.1,-23.85,5.44,-23.62,4.86,.135),(.18,-24.24,5.65,-23.9,4.76,.185),(.27,-24.6,5.72,-24.3,4.68,.215),(.42,-25.24,5.74,-25.0,4.62,.23),(.68,-26.3,5.735,-26.0,4.62,.205),(.86,-27.05,5.725,-26.75,4.67,.165),(1,-27.57,5.71,-27.11,4.73,.12)]
R=[]
for u in rng(0,1,.03):
    q=spl(B,u);R.append(ringT((q[0],q[1]),(q[2],q[3]),q[4]))
bm=bmesh.new();loft(bm,R);fini("BULBE_EMPENNAGE",bm,PM,CE)
TIP=[(4.17,-27.33),(4.33,-27.50),(4.47,-27.74),(4.57,-28.08),(4.63,-28.55)]
def sst(y):
    a=-23.62-.8897*y if y<=4.17 else smooth(TIP,1,y)
    b=-26.68-.5205*y;c=a-b;return (Vector((a,y,4.94-.087*y)),Vector((-c,0,0)),Vector((0,0,c)))
def stc(y): return .095-.012*y/4.6 if y<4.17 else .083*math.sqrt(max(.03,1-((y-4.17)/.465)**2))
def ssec(y,k,s): return flipy(sect(sst(y),prof(k,stc(y),.68)),s)
AX=[(3.12,-26.70,-26.96,2.25),(3.16,-26.64,-26.99,2.253),(3.4,-26.55,-26.99,2.27),(4.74,-26.1,-26.95,2.35),(5.9,-26.65,-27.02,2.485),(6.03,-26.71,-27.03,2.497),(6.07,-26.78,-27.02,2.5)]
QA=(Vector((-19.27,.55,-.38)),Vector((-21.81,.45,-.12)));QB=(Vector((-19.6,.92,-1.0)),Vector((-21.88,.86,-.58)))
for s,l in((1,'G'),(-1,'D')):
    for nm,bays in(("INT",[(0.02,.27,'full'),(.27,2.35,'box')]),("EXT",[(2.35,4.3,'box'),(4.3,4.628,'full')])):
        bm=bmesh.new()
        for a,b,k in bays: loft(bm,[ssec(y,k,s) for y in (rng(a,b,.4) if a<4.3 else [4.3,4.38,4.45,4.51,4.56,4.595,4.618,4.628])])
        fini("STAB_%s_%s"%(l,nm),bm,PM,CE)
    bm=bmesh.new();loft(bm,[ssec(y,'gov',s) for y in rng(.278,4.292,.4)])
    ha=sst(.278);hb=sst(4.292);h2=flipy([T(ha[0]+ha[1]*.695),T(hb[0]+hb[1]*.695)],s)
    fini("PROFONDEUR_"+l,bm,PM,CE,(h2[0],h2[1]))
    S=[]
    for y in rng(.3,4.17,.35):
        st=sst(y);S.append(flipy([T(st[0]+st[1]*p.x+st[2]*p.y+Vector((.004,0,.004*sg(p.y)))) for p in prof('full',stc(y)) if p.x<.05],s))
    strip("BA_STAB_"+l,S,CE)
    S=[]
    for i,(z,a,b,y) in enumerate(AX):
        c=a-b;S.append(flipy(sect((Vector((a,y,z)),Vector((-c,0,0)),Vector((0,c,0))),prof('full',.09 if 0<i<6 else .03)),s))
    bm=bmesh.new();loft(bm,S);fini("DERIVE_AUX_"+l,bm,PM,CE)
    S=[]
    for t in(-.6,-.2,.2,.6,.95,1):
        a=QA[0].lerp(QB[0],t);b=QA[1].lerp(QB[1],t);c=b-a;nn=c.cross(QB[0]-QA[0]).normalized()*c.length
        S.append(flipy(sect((a,c,nn),prof('full',.028 if t<1 else .012)),s))
    bm=bmesh.new();loft(bm,S);fini("QUILLE_"+l,bm,PM,CC)
PD=[(0,-19.30,2.30,-19.30,1.95,.15),(.1,-19.45,2.33,-19.45,1.9,.17),(.4,-20.1,2.42,-20.1,1.8,.165),(1,-21.3,2.50,-21.3,1.7,.10)]
R=[ringT((-19.55,2.27),(-19.55,1.99),.11,28,3.2),ringT((-19.31,2.285),(-19.31,1.965),.135,28,3.2)]
for u in rng(0,1,.1):
    q=spl(PD,u);R.append(ringT((q[0],q[1]),(q[2],q[3]),q[4],28,3.2))
bm=bmesh.new();loft(bm,R);fini("PRISE_DORSALE",bm,PM,CC)
K=[(-7.3,.3,-.55,-.66),(-7.6,.8,-.38,-.76),(-8,1.15,-.2,-.85),(-9,1.55,.1,-1.05),(-9.7,1.72,.25,-1.17),(-11,1.8,.22,-1.25),(-13,1.8,.1,-1.27),(-15,1.75,0,-1.26),(-16.5,1.6,-.1,-1.13),(-17.7,1.35,-.2,-.93),(-19,.95,-.3,-.66),(-19.8,.5,-.4,-.5)]
bm=bmesh.new();loft(bm,[ringT((X,smooth(K,2,X)),(X,smooth(K,3,X)),smooth(K,1,X),64,2.6) for X in rng(-19.8,-7.3,.25)]);fini("KARMAN",bm,PM,CC)
V=[(-11.75,.10,-1.24),(-11.5,.26,-1.30),(-11,.42,-1.41),(-10.3,.54,-1.59),(-9.95,.58,-1.65),(-9.25,.62,-1.70),(-8.55,.63,-1.65),(-8.2,.62,-1.54),(-7.85,.59,-1.39),(-7.5,.53,-1.03),(-7.2,.44,-.84),(-6.95,.31,-.73),(-6.78,.12,-.67)]
bm=bmesh.new();loft(bm,[ringT((X,-.35 if X>-9 else -.6),(X,smooth(V,2,X)),smooth(V,1,X),56,2.7) for X in rng(-11.75,-6.78,.13)]);fini("RADOME_VENTRAL",bm,["GE_RADOME"],CC)
ZC=[(-22.51,.96),(-21.6,1.0),(-20.1,1.07),(-18.8,1.10),(-18.2,1.15),(-17.55,1.205)]
OR=[(-22.52,.45),(-21.6,.63),(-20.74,.78),(-20.1,.855),(-19.5,.91),(-18.8,.935),(-18.1,.875),(-17.75,.80),(-17.65,.765)]
def nr(X,r,s,n=72,wob=0):
    c=T((X,2.25*s,smooth(ZC,1,X)));o=[]
    for i in range(n):
        a=2*math.pi*i/n;q=r+wob*math.cos(12*a);o.append(c+Vector((0,q*math.cos(a),q*math.sin(a))))
    return o
def tube(name,Q,s,mt,n=72):
    bm=bmesh.new();loft(bm,[nr(x,r,s,n) for x,r in Q],False);return fini(name,bm,[mt],CM)
def seg(a,b): return [(a,smooth(OR,1,a)-.02)]+[(x,smooth(OR,1,x)) for x in reversed(rng(b,a,.12))]+[(b,smooth(OR,1,b)-.02)]
LIP=[(-17.84,.6235),(-17.74,.626),(-17.66,.634),(-17.60,.646),(-17.56,.662),(-17.545,.68),(-17.55,.702),(-17.58,.73),(-17.65,.765),(-17.75,.80),(-17.86,.828)]
BL=[(.17,.12,18,.0,.12),(.25,.16,28,.005,.09),(.34,.20,40,.015,.06),(.43,.235,50,.02,.042),(.52,.25,57,.012,.032),(.58,.245,61,-.005,.026),(.614,.225,64,-.02,.022)]
FP=[Vector((x,yt(x,1))) for x in reversed(cs(0,1,8))]+[Vector((x,-yt(x,1))) for x in cs(0,1,8)][1:-1]
SP=[(.33,.004),(.325,.02),(.30,.05),(.24,.095),(.16,.14),(.07,.175),(0,.19),(-.10,.195)]
for s,l in((1,'G'),(-1,'D')):
    tube("NACELLE_%s_LEVRE"%l,LIP,s,"GE_METAL_BRUT")
    tube("NACELLE_%s_ENTREE"%l,seg(-17.864,-18.55),s,"GE_PEINTURE")
    tube("NACELLE_%s_CAPOT"%l,seg(-18.555,-20.1),s,"GE_PEINTURE")
    tube("NACELLE_%s_INVERSEUR"%l,seg(-20.105,-21.7),s,"GE_PEINTURE")
    tube("NACELLE_%s_TUYERE"%l,seg(-21.705,-22.51)[:-1]+[(-22.515,.438),(-22.3,.455),(-21.9,.49),(-21.2,.53)],s,"GE_PEINTURE")
    tube("CONDUIT_%s"%l,[(-17.842,.6235),(-18.1,.62),(-18.5,.624),(-18.95,.60)],s,"GE_BLANC")
    for n,X,r in(("FOND_SOUFFLANTE_",-18.97,.62),("FOND_TUYERE_",-21.2,.54)):
        bm=bmesh.new();bm.faces.new([bm.verts.new(p) for p in nr(X,r,s)]);o=fini(n+l,bm,["GE_NOIR"],CM)
        if (o.data.polygons[0].normal.x>0)!=(X>-20): o.data.flip_normals()
    bm=bmesh.new();loft(bm,[nr(-21.0,.36,s,96,.03),nr(-21.3,.36,s,96,.07),nr(-21.55,.37,s,96,.09),nr(-21.54,.355,s,96,.09),nr(-21.3,.345,s,96,.07)],False);fini("MELANGEUR_"+l,bm,["GE_METAL_BRUT"],CM)
    tube("CONE_ECHAPPEMENT_"+l,[(-21.1,.21),(-21.4,.205),(-21.65,.16),(-21.85,.09),(-21.95,.01)],s,"GE_METAL_BRUT",40)
    X0=-18.80;c=T((X0,2.25*s,smooth(ZC,1,X0)));bm=bmesh.new()
    for i in range(44):
        M=Matrix.Rotation(2*math.pi*i/44,3,'X')
        loft(bm,[[c+M@Vector((x,y,r)) for x,y in((.09,.012),(0,.006),(-.09,0),(0,-.004))] for r in(.2,.4,.61)],False)
    fini("REDRESSEURS_"+l,bm,["GE_NOIR"],CM)
    X0=-18.35;c=T((X0,2.25*s,smooth(ZC,1,X0)));bm=bmesh.new()
    for i in range(24):
        M=Matrix.Rotation(2*math.pi*i/24,3,'X');S=[]
        for r in rng(.17,.614,.04):
            ch,be,sw,tk=spl(BL,r);be=math.radians(be);R=[]
            for p in FP:
                u=p.x-.5;n=p.y*tk*ch+.2*ch*(.25-u*u)*(1-r)
                ax=-u*ch*math.cos(be)+sw+n*math.sin(be);th=(u*ch*math.sin(be)+n*math.cos(be))/r
                R.append(M@Vector((ax,-r*math.sin(th),r*math.cos(th))))
            S.append(R)
        loft(bm,S)
    n0=len(bm.faces)
    loft(bm,[[Vector((x,r*math.cos(2*math.pi*i/40),r*math.sin(2*math.pi*i/40))) for i in range(40)] for x,r in SP])
    bm.faces.ensure_lookup_table()
    for f in bm.faces[n0:]: f.material_index=1
    o=fini("SOUFFLANTE_"+l,bm,["GE_METAL_BRUT","GE_NOIR"],CM,None,45);o.location=c;o["axe"]=Vector((1,0,0))
    S=[]
    for y,a,b,z in((.55,-17.95,-23.0,1.18),(1.05,-18.05,-22.9,1.19),(1.4,-18.15,-22.7,1.18),(1.62,-18.3,-22.45,1.16),(1.76,-18.6,-22.25,1.14)):
        k=a-b;S.append(flipy(sect((Vector((a,y,z)),Vector((-k,0,0)),Vector((0,0,k))),prof('full',.075)),s))
    bm=bmesh.new();loft(bm,S);fini("PYLONE_"+l,bm,PM,CM)
bpy.ops.wm.save_mainfile()
print({c.name:sum(len(p.vertices)-2 for o in c.objects for p in o.data.polygons) for c in lod.children})
