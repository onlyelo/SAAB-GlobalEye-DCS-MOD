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
CR=coll("RADAR");CS=coll("CAPTEURS");CT=coll("TRAIN");CA=coll("ANTENNES")
def yt(x,tc):
    x=min(max(x,0),1);return 5*tc*(.2969*math.sqrt(x)-.126*x-.3516*x*x+.2843*x**3-.1036*x**4)+.0015*x
FU=[Vector((x*x,yt(x*x,1))) for x in [1-i/16 for i in range(17)]]+[Vector((x*x,-yt(x*x,1))) for x in [i/16 for i in range(1,17)]]
def loft(bm,secs,cap=True,closed=False):
    V=[[bm.verts.new(p) for p in s] for s in secs];n=len(V[0])
    P=list(zip(V,V[1:]))+([(V[-1],V[0])] if closed else [])
    for a,b in P:
        for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
    if cap and not closed:
        f=[bm.faces.new(V[0]),bm.faces.new(V[-1])];bmesh.ops.triangulate(bm,faces=f,ngon_method='EAR_CLIP')
def fini(name,bm,mats,dst,org=None,axe=None,ang=38):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=bpy.data.meshes.new(name);bm.to_mesh(m);bm.free();o=bpy.data.objects.new(name,m)
    for k in mats: m.materials.append(bpy.data.materials[k])
    if org:
        o.location=org
        for v in m.vertices: v.co-=o.location
    if axe: o["axe"]=Vector(axe)
    dst.objects.link(o);return o
def ex(c,e): return math.copysign(abs(c)**(2/e),c)
def ringT(top,bot,w,n=40,e=2.4,yc=0):
    t=Vector((top[0],0,top[1]));b=Vector((bot[0],0,bot[1]));m=(t+b)/2;d=(t-b)/2;o=[]
    for i in range(n):
        a=2*math.pi*i/n;p=m+d*ex(math.cos(a),e);p.y=yc+w*ex(math.sin(a),e);o.append(T(p))
    return o
def flipy(P,s): return [Vector((p.x,p.y*s,p.z)) for p in P]
# radar : 3 troncons
E=9
AV=[((-7.13,3.60),(-7.13,3.40),.09),((-7.15,3.65),(-7.135,3.35),.125),((-7.22,3.695),(-7.17,3.16),.155),((-7.36,3.725),(-7.24,3.0),.178),((-7.61,3.745),(-7.42,2.945),.19),((-8.2,3.79),(-8.13,2.998),.19)]
AR=[((-15.6,4.385),(-15.53,3.565),.19),((-16.28,4.44),(-16.05,3.607),.19),((-16.34,4.42),(-16.35,3.64),.185),((-16.42,4.02),(-16.52,3.70),.17),((-16.62,3.98),(-16.62,3.79),.13)]
def rad(name,Q,m,e=E):
    bm=bmesh.new();loft(bm,[ringT(a,b,w,48,e) for a,b,w in Q]);return fini(name,bm,m,CR,None,None,30)
rad("RADAR_AV",AV,["GE_RADOME"]);rad("RADAR_AR",AR,["GE_RADOME"])
rad("RADAR_CENTRE",[AV[-1],((-11.9,4.0875),(-11.83,3.2815),.19),AR[0]],["GE_RADOME"])
def top(X): return 3.745-.0803*(X+7.61)
def bot(X): return 2.945-.0765*(X+7.42)
for s,l in((1,'G'),(-1,'D')):
    bm=bmesh.new()
    for a,b in((-8.3,-10.08),(-10.1,-11.88),(-11.9,-13.68),(-13.7,-15.48)):
        bv=[]
        for y in(.188,.196):
            i=.012 if y>.19 else 0
            bv.append([T((X,y*s,z)) for X,z in((a-i,bot(a)+.09+i),(b+i,bot(b)+.09+i),(b+i,top(b)-.09-i),(a-i,top(a)-.09-i))])
        loft(bm,bv)
    fini("RADAR_ANTENNE_"+l,bm,["GE_RADOME"],CR)
bm=bmesh.new();f=[ringT((-16.345,4.36),(-16.40,4.05),.13,28,8),ringT((-16.36,4.36),(-16.415,4.05),.13,28,8)];loft(bm,f);fini("RADAR_SORTIE_AIR",bm,["GE_NOIR"],CR)
bm=bmesh.new();f=[ringT((-7.125,3.56),(-7.125,3.44),.06,28,5),ringT((-7.14,3.56),(-7.14,3.44),.06,28,5)];loft(bm,f);fini("RADAR_ENTREE_AIR",bm,["GE_NOIR"],CR)
def blade(bm,pts,s=1):
    S=[]
    for le,c,t in pts: S.append((Vector(le),c,t))
    R=[]
    for i,(le,c,t) in enumerate(S):
        u=(S[min(i+1,len(S)-1)][0]-S[max(i-1,0)][0]);u.x=0
        n=Vector((0,u.z,-u.y)).normalized() if u.length>1e-6 else Vector((0,1,0))
        R.append(flipy([T(le+Vector((-c*p.x,0,0))+n*(p.y*t*c)) for p in FU],s))
    loft(bm,R)
for s,l in((1,'G'),(-1,'D')):
    bm=bmesh.new();blade(bm,[((-7.50,.47,1.75),.40,.30),((-7.52,.42,1.95),.36,.30),((-7.55,.13,2.85),.34,.30),((-7.5,.10,3.02),.42,.30)],s);fini("MAT_AV_"+l,bm,["GE_PEINTURE"],CR)
    bm=bmesh.new();blade(bm,[((-13.05,.50,1.75),.40,.30),((-13.07,.46,1.95),.36,.30),((-13.10,.13,3.24),.34,.30),((-13.05,.10,3.42),.42,.30)],s);fini("MAT_AR_"+l,bm,["GE_PEINTURE"],CR)
    # contrefiche
    a=Vector((-7.86,.07,2.98));b=Vector((-9.55,.16,1.93));bm=bmesh.new();d=(b-a).normalized();n1=d.cross(Vector((0,1,0))).normalized();R=[]
    for k in range(9):
        p=a.lerp(b,k/8);R.append(flipy([T(p+Vector((0,1,0))*(.036*math.cos(q))+n1*(.06*math.sin(q))) for q in [2*math.pi*i/20 for i in range(20)]],s))
    loft(bm,R);fini("CONTREFICHE_"+l,bm,["GE_PEINTURE"],CR)
    # carenages de pied : bulles sur le dos
    for nm,xa,xb in(("AV",-6.85,-8.95),("AR",-12.35,-14.55)):
        bm=bmesh.new();R=[];th=math.radians(23)
        for k in range(25):
            u=-1+2*k/24;f=max(.02,(1-abs(u)**2.2))**.5;R.append([])
            for i in range(28):
                q=2*math.pi*i/28;yy=.27*f*math.cos(q);zz=.115*f*math.sin(q)
                R[-1].append(T(((xa+xb)/2+(xb-xa)/2*u,s*(.50+yy*math.cos(th)+zz*math.sin(th)),1.85-yy*math.sin(th)+zz*math.cos(th))))
        loft(bm,R);fini("CARENAGE_MAT_%s_%s"%(nm,l),bm,["GE_PEINTURE"],CR)
bm=bmesh.new();loft(bm,[ringT((x,3.55-.0765*(x+15)),(x,3.33-.0765*(x+13.25)),w,32,3) for x,w in((-12.55,.03),(-12.6,.10),(-12.8,.17),(-13.6,.17),(-13.85,.10),(-13.9,.03))]);fini("CARENAGE_RADAR",bm,["GE_PEINTURE"],CR)
# boule optronique
bm=bmesh.new()
def fr(X,zb,w): return ringT((X,-.45),(X,zb),w,40,2.4)
loft(bm,[fr(x,z,w) for x,z,w in((-5.42,-.66,.05),(-5.3,-.72,.13),(-5.0,-.86,.22),(-4.7,-1.0,.27),(-4.45,-1.09,.29),(-4.26,-1.13,.295),(-4.12,-1.12,.285),(-4.04,-1.08,.265),(-4.0,-1.02,.235),(-3.985,-.94,.20))]);fini("CARENAGE_EO",bm,["GE_PEINTURE"],CS)
bm=bmesh.new();loft(bm,[ringT((X,-.45),(X,z),w,40,2.2) for X,z,w in((-3.38,-.675,.08),(-3.45,-.72,.20),(-3.6,-.75,.27),(-3.85,-.76,.29),(-4.1,-.76,.28))]);fini("EMBASE_EO",bm,["GE_PEINTURE"],CS)
c=T((-3.75,0,-.985))
def rev(prof_,org,ax,n,mt,name,dst,o0,axe=None,closed=False,ang=38):
    bm=bmesh.new();R=[]
    for i in range(n):
        q=2*math.pi*i/n
        if ax=='z': R.append([org+Vector((r*math.cos(q),r*math.sin(q),h)) for r,h in prof_])
        elif ax=='y': R.append([org+Vector((r*math.cos(q),h,r*math.sin(q))) for r,h in prof_])
        else: R.append([org+Vector((h,r*math.cos(q),r*math.sin(q))) for r,h in prof_])
    V=[[bm.verts.new(p) for p in s] for s in R]
    m=len(prof_)
    for i in range(n):
        a=V[i];b=V[(i+1)%n]
        for j in range(m if closed else m-1): bm.faces.new((a[j],a[(j+1)%m],b[(j+1)%m],b[j]))
    bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.00005)
    return fini(name,bm,mt,dst,o0,axe,ang)
rev([(.17,.25),(.175,.12),(.185,.09),(.185,.06),(.175,.045),(0,.045)],c,'z',48,["GE_PEINTURE"],"EO_AZIMUT",CS,c,(0,0,1))
rev([(.19*math.sin(math.pi*i/24),.19*math.cos(math.pi*i/24)) for i in range(25)],c,'y',48,["GE_PEINTURE"],"EO_BOULE",CS,c,(0,1,0))
for i,(dy,dz,r) in enumerate(((.0,.055,.062),(-.075,-.045,.042),(.07,-.04,.045))):
    q=c+Vector((math.sqrt(.19**2-dy*dy-dz*dz)-.006,dy,dz));rev([(0,.004),(r*.85,.004),(r*.86,.012),(r,.010),(r,-.03)],q,'x',28,["GE_VERRE"],"EO_OPTIQUE_%d"%(i+1),CS,c)
# EVS
bm=bmesh.new();R=[]
for k in range(17):
    u=-1+2*k/16;f=max(.02,1-abs(u)**2.4)**.5
    R.append([T((-1.30-.26*u,.095*f*math.cos(q),.905-.13*(-u)*.0+.55*(-(-.26*u))*-1*.55*0+ (-.55*(-.26*u)) +.07*f*math.sin(q))) for q in [2*math.pi*i/24 for i in range(24)]])
loft(bm,R);fini("EVS",bm,["GE_PEINTURE"],CS)
# SATCOM
bm=bmesh.new();loft(bm,[[T((-4.755+.5*w*ex(math.cos(q),7),.28*w*ex(math.sin(q),7),z)) for q in [2*math.pi*i/48 for i in range(48)]] for z,w in((1.85,1.03),(2.02,1.03),(2.065,1.0),(2.085,.965),(2.09,.9))]);fini("SATCOM",bm,["GE_BLANC"],CA)
bm=bmesh.new();loft(bm,[[T((-12.0+.22*w*math.cos(q),.14*w*math.sin(q),z)) for q in [2*math.pi*i/32 for i in range(32)]] for z,w in((1.95,1),(2.02,1),(2.05,.85),(2.065,.5),(2.07,.05))]);fini("ANTENNE_GPS",bm,["GE_BLANC"],CA)
for i,X in enumerate((-6.75,-10.9,-15.0,-16.85,-18.5)):
    z0=1.95;bm=bmesh.new();blade(bm,[((X+.14,0,z0),.30,.12),((X+.12,0,z0+.07),.28,.12),((X+.0,0,z0+.30),.17,.12),((X-.02,0,z0+.325),.13,.08)]);fini("ANTENNE_DOS_%d"%(i+1),bm,["GE_BLANC"],CA)
for i,(X,z) in enumerate(((-5.95,-.66),(-12.6,-1.25),(-14.6,-1.24),(-17.3,-.98))):
    bm=bmesh.new();blade(bm,[((X+.12,0,z+.03),.26,.12),((X+.10,0,z-.05),.24,.12),((X-.02,0,z-.24),.14,.12),((X-.035,0,z-.26),.10,.08)]);fini("ANTENNE_VENTRE_%d"%(i+1),bm,["GE_BLANC"],CA)
# ---- train
def roue(name,c,r,w,rr,s):
    h=w/2;tp=[(rr,-h*.72),(rr+.02,-h*.86),(rr+.35*(r-rr),-h),(rr+.68*(r-rr),-h*.95),(r-.035,-h*.76),(r-.008,-h*.5),(r,-h*.3)]
    tp=tp+[(r-.008,-h*.22),(r-.008,-h*.17),(r,-h*.1)]
    P=tp+[(a,-b) for a,b in reversed(tp)]
    bm=bmesh.new();R=[]
    for i in range(56):
        q=2*math.pi*i/56;R.append([bm.verts.new(c+Vector((a*math.cos(q),b,a*math.sin(q)))) for a,b in P])
    for i in range(56):
        a=R[i];b=R[(i+1)%56]
        for j in range(len(P)-1): bm.faces.new((a[j],a[j+1],b[j+1],b[j]))
    J=[(rr+.002,-h*.70),(rr-.015,-h*.74),(rr-.02,-h*.6),(rr*.80,-h*.35),(rr*.5,-h*.28),(rr*.42,-h*.55),(rr*.22,-h*.62),(0,-h*.62)]
    J=[(a,b*s) for a,b in J];J2=[(rr+.002,h*.70*s),(rr-.02,h*.66*s),(rr*.93,h*.1*s),(rr*.3,h*.08*s),(0,h*.08*s)]
    for Q in(J,J2):
        n0=len(bm.faces);R=[]
        for i in range(56):
            q=2*math.pi*i/56;R.append([bm.verts.new(c+Vector((a*math.cos(q),b,a*math.sin(q)))) for a,b in Q])
        for i in range(56):
            a=R[i];b=R[(i+1)%56]
            for j in range(len(Q)-1): bm.faces.new((a[j],a[j+1],b[j+1],b[j]))
        bm.faces.ensure_lookup_table()
        for f in bm.faces[n0:]: f.material_index=1
    bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.00005)
    fini(name,bm,["GE_PNEU","GE_BLANC"],CT,c,(0,1,0),32)
def cyl(bm,a,b,r1,r2=None,n=24):
    d=(b-a).normalized();u=d.orthogonal().normalized();v=d.cross(u);r2=r2 or r1
    loft(bm,[[p+u*(r*math.cos(2*math.pi*i/n))+v*(r*math.sin(2*math.pi*i/n)) for i in range(n)] for p,r in((a,r1),(b,r2))])
for s,l in((1,'G'),(-1,'D')):
    for k,y in(("INT",1.49),("EXT",2.05)):
        roue("ROUE_PRINC_%s_%s"%(l,k),T((-14.98,y*s,-1.64)),.43,.24,.235,s if k=="EXT" else -s)
    ax=T((-14.98,1.77*s,-1.64));up=T((-14.72,1.86*s,-.45));m=ax.lerp(up,.42)
    bm=bmesh.new();cyl(bm,m,up,.095);cyl(bm,m-(up-ax)*.02,m+(up-ax)*.05,.11);fini("JAMBE_PRINC_"+l,bm,["GE_BLANC"],CT)
    bm=bmesh.new();cyl(bm,ax,m.lerp(up,.05),.066);cyl(bm,ax+Vector((0,-.36,0)),ax+Vector((0,.36,0)),.05);cyl(bm,ax+Vector((0,-.09,0)),ax+Vector((0,.09,0)),.085);fini("TIGE_PRINC_"+l,bm,["GE_METAL_BRUT"],CT)
    bm=bmesh.new();cyl(bm,m.lerp(up,.35),T((-14.6,1.05*s,-.62)),.045);fini("CONTREFICHE_TRAIN_"+l,bm,["GE_BLANC"],CT)
    k=ax+Vector((-.17,0,.20));bm=bmesh.new();cyl(bm,ax+Vector((-.05,0,.04)),k,.03,.022,12);cyl(bm,k,m+Vector((-.08,0,.03)),.022,.03,12);fini("COMPAS_PRINC_"+l,bm,["GE_BLANC"],CT)
    roue("ROUE_AV_"+l,T((-2.30,.215*s,-1.79)),.28,.18,.15,s)
ax=T((-2.30,0,-1.79));up=T((-2.12,0,-.55));m=ax.lerp(up,.40)
bm=bmesh.new();cyl(bm,m,up,.07);cyl(bm,m,m.lerp(up,.1),.085);fini("JAMBE_AV",bm,["GE_BLANC"],CT)
bm=bmesh.new();cyl(bm,ax,m.lerp(up,.05),.048);cyl(bm,ax+Vector((0,-.22,0)),ax+Vector((0,.22,0)),.035);fini("TIGE_AV",bm,["GE_METAL_BRUT"],CT)
bm=bmesh.new();cyl(bm,m.lerp(up,.45),T((-2.95,0,-.60)),.035);fini("CONTREFICHE_TRAIN_AV",bm,["GE_BLANC"],CT)
bpy.ops.wm.save_mainfile()
mn=[1e9]*3;mx=[-1e9]*3
for o in lod.all_objects:
    for v in o.data.vertices:
        p=o.location+v.co
        for i in range(3): mn[i]=min(mn[i],p[i]);mx[i]=max(mx[i],p[i])
print([round(b-a,3) for a,b in zip(mn,mx)],mn,mx)
print({c.name:sum(len(p.vertices)-2 for o in c.objects for p in o.data.polygons) for c in lod.children})
