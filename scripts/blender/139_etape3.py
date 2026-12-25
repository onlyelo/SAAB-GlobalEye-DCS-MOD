# etape 3, 2026-12-24T12:33:14.508Z
import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects;CP=D.collections["TRAPPES"];CL=D.collections["LOGEMENTS"]
# 1. fond de planche : retirer ce qui descend dans le puits
o=O["DESSOUS_PLANCHE"];bm=bmesh.new();bm.from_mesh(o.data);n0=len(bm.faces)
for co,no in(((0,.41,0),(0,1,0)),((0,-.41,0),(0,1,0)),((0,0,-.435),(0,0,1)),((13.46,0,0),(1,0,0)),((11.75,0,0),(1,0,0))):
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=co,plane_no=no,dist=.0002)
K=[f for f in bm.faces for c in[f.calc_center_median()] if abs(c.y)<.41 and c.z<-.435 and 11.75<c.x<13.46]
print("dessous planche",n0,"retires",len(K),[tuple(round(k,2) for k in f.calc_center_median()) for f in K][:8],[round(v,2) for v in(min(v.co.x for v in bm.verts),max(v.co.x for v in bm.verts),min(v.co.z for v in bm.verts))])
bmesh.ops.delete(bm,geom=K,context='FACES');bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS');bm.to_mesh(o.data);bm.free();o.data.update()
for n in("TRAPPE_JAMBE_AV","TRAPPE_AV_G","TRAPPE_AV_D","TRAPPE_PIVOT_AV_G","TRAPPE_PIVOT_AV_D","VERIN_AV_G","VERIN_AV_D","VERIN_PIVOT_AV_G","VERIN_PIVOT_AV_D","TIGE_VERIN_AV_G","TIGE_VERIN_AV_D","TIGE_VERIN_PIVOT_AV_G","TIGE_VERIN_PIVOT_AV_D","LOGEMENT_AV"): D.objects.remove(O[n])
m=O["SAUV_CABINE_PILOTAGE"].data;BV=BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices for p in m.polygons])
def skin(x,y):
    for j in((0,0),(.0007,.0004),(-.0009,.0006),(.002,-.0017),(-.003,.0023),(-.006,-.005)):
        h=BV.ray_cast(Vector((x+j[0],y+j[1],-4)),Vector((0,0,1)))
        if h[0]: return h[0].z
    print("PAS DE PEAU",x,y);return -1.3
XA=13.437
def box(bm,c,u,v,w,mi=0):
    P=[bm.verts.new(c+u*a+v*b+w*d) for a in(-1,1) for b in(-1,1) for d in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)): bm.faces.new([P[i] for i in q]).material_index=mi
def lathe(bm,a,d,prof,mi=0,n=20):
    d=d.normalized();u=d.orthogonal().normalized();v=d.cross(u);R=[[bm.verts.new(a+d*h+u*(r*math.cos(2*math.pi*i/n))+v*(r*math.sin(2*math.pi*i/n))) for i in range(n)] for h,r in prof]
    for p,q in zip(R,R[1:]):
        for i in range(n): bm.faces.new((p[i],p[(i+1)%n],q[(i+1)%n],q[i])).material_index=mi
    bm.faces.new(R[0][::-1]).material_index=mi;bm.faces.new(R[-1]).material_index=mi
def cyl(bm,a,b,r,mi=0,n=16):
    L=(b-a).length;c=min(.0025,r*.3);lathe(bm,a,b-a,[(0,r-c),(c,r),(L-c,r),(L,r-c)],mi,n)
def tube(bm,P,r,mi,n=8,pas=6):
    # tuyau lisse (Catmull-Rom) a repere transporte
    Q=[]
    for i in range(len(P)-1):
        a,b,c,d=P[max(i-1,0)],P[i],P[i+1],P[min(i+2,len(P)-1)]
        for k in range(pas):
            t=k/pas;Q.append(((b*2)+(c-a)*t+(a*2-b*5+c*4-d)*t*t+(b*3-a-c*3+d)*t*t*t)*.5)
    Q.append(P[-1]);R=[];u=None
    for i,p in enumerate(Q):
        t=(Q[min(i+1,len(Q)-1)]-Q[max(i-1,0)]).normalized();u=t.orthogonal() if u is None else u-t*u.dot(t);u.normalize();v=t.cross(u);R.append([bm.verts.new(p+u*r*math.cos(2*math.pi*k/n)+v*r*math.sin(2*math.pi*k/n)) for k in range(n)])
    for a,b in zip(R,R[1:]):
        for k in range(n): bm.faces.new((a[k],a[(k+1)%n],b[(k+1)%n],b[k])).material_index=mi
    bm.faces.new(R[0][::-1]).material_index=mi;bm.faces.new(R[-1]).material_index=mi
def new(name,bm,mats,ang=30,loc=None,parent=None):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m)
    for k in mats: m.materials.append(D.materials[k])
    for v in m.vertices: v.co-=loc
    o.location=loc
    if parent: o.parent=parent;o.location=loc-parent.location
    CP.objects.link(o);return o
def suivre(c,t):
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
FER=[]
def trappe(name,x0,x1,y1,s,deg,bake,cles,ribs,ver,pas=.02,th=.02,g=.0011,charn=()):
    X0,X1=x0,x1;x0+=g;x1-=g;y0=.0007;y1-=g;nx=round((x1-x0)/pas);ny=round((y1-y0)/pas)
    G=[[Vector((x0+(x1-x0)*i/nx,(y0+(y1-y0)*j/ny)*s,0)) for j in range(ny+1)] for i in range(nx+1)]
    for r in G:
        for p in r: p.z=skin(p.x,p.y)
    bm=bmesh.new();A=[[bm.verts.new(p) for p in r] for r in G];Nn=[]
    for i in range(nx+1):
        q=[]
        for j in range(ny+1):
            u=G[min(i+1,nx)][j]-G[max(i-1,0)][j];v=G[i][min(j+1,ny)]-G[i][max(j-1,0)];n=u.cross(v).normalized();q.append(n if n.z>0 else -n)
        Nn.append(q)
    # face interieure en retrait : les chants fuient vers l'interieur, rien ne depasse a la fermeture
    B=[]
    for i in range(nx+1):
        r=[]
        for j in range(ny+1):
            p=G[i][j]+Nn[i][j]*th;p.x=min(max(p.x,x0+.002),x1-.002);p.y=s*min(max(p.y*s,y0+.002),y1-.002);r.append(bm.verts.new(p))
        B.append(r)
    for i in range(nx):
        for j in range(ny):
            bm.faces.new((A[i][j],A[i+1][j],A[i+1][j+1],A[i][j+1]));bm.faces.new((B[i][j],B[i+1][j],B[i+1][j+1],B[i][j+1])).material_index=1
    C=[(i,0) for i in range(nx)]+[(nx,j) for j in range(ny)]+[(i,ny) for i in range(nx,0,-1)]+[(0,j) for j in range(ny,0,-1)]
    for (a,b),(c,d) in zip(C,C[1:]+C[:1]): bm.faces.new((A[a][b],A[c][d],B[c][d],B[a][b]))
    def nerf(P,N,w,h):
        R=[]
        for i,p in enumerate(P):
            t=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized();n=N[i];b=t.cross(n).normalized();o=p+n*(th-.001);R.append([bm.verts.new(o+b*w*a+n*h*c) for a,c in((-1,0),(1,0),(.6,1),(-.6,1))])
        for a,b in zip(R,R[1:]):
            for k in range(4): bm.faces.new((a[k],a[(k+1)%4],b[(k+1)%4],b[k])).material_index=1
        bm.faces.new(R[0]).material_index=1;bm.faces.new(R[-1]).material_index=1
    # cadre + nervures
    e=2
    for k in range(1,ribs[0]+1):
        i=round(nx*k/(ribs[0]+1));nerf(G[i][e:ny-e+1],Nn[i][e:ny-e+1],.007,.016)
    for k in range(1,ribs[1]+1):
        j=round(ny*k/(ribs[1]+1));nerf([G[i][j] for i in range(e,nx-e+1)],[Nn[i][j] for i in range(e,nx-e+1)],.006,.011)
    for j in(e,ny-e): nerf([G[i][j] for i in range(e,nx-e+1)],[Nn[i][j] for i in range(e,nx-e+1)],.004,.008)
    for i in(e,nx-e): nerf(G[i][e:ny-e+1],Nn[i][e:ny-e+1],.004,.008)
    hy=y1-.0005;a,b=[Vector((x,hy*s,skin(x,hy*s))) for x in(X0,X1)]
    fl=max(a.z+(b.z-a.z)*k/12-skin(a.x+(b.x-a.x)*k/12,hy*s) for k in range(13));a.z-=fl+.002;b.z-=fl+.002
    ax=(b-a).normalized();org=(a+b)/2
    vx,a1,a2,b1,b2,rb,rt=ver;Hx=a+ax*((vx-a.x)/ax.x);U=Vector((0,-s,0));U=(U-ax*U.dot(ax)).normalized();W=ax.cross(U)
    if W.z<0: W=-W
    PA=Hx+U*a1+W*a2;PB=Hx+U*b1+W*b2;base=Vector((PA.x,PA.y,skin(PA.x,PA.y)+th-.002))
    # chape de verin : semelle boulonnee, deux flasques, axe
    dn=(PA-base).normalized()
    for q in(-1,1):
        c=ax*(q*(rt*1.1+.005));P=[(-rt*3,0),(rt*3,0),(rt*1.5,1),(rt*.7,1.0),(-rt*.7,1.0),(-rt*1.5,1)];h=(PA-base).length+rt*1.3
        vs=[[bm.verts.new(base+c+ax*z*.003+U*u+dn*h*k*(1 if abs(u)<rt else .82 if k else 1)) for u,k in P] for z in(-1,1)]
        for r in vs: bm.faces.new(r).material_index=1
        for k in range(6): bm.faces.new((vs[0][k],vs[0][(k+1)%6],vs[1][(k+1)%6],vs[1][k])).material_index=1
    box(bm,base,U*rt*4,ax*(rt*1.1+.022),W*.004,1);cyl(bm,PA-ax*(rt*1.1+.012),PA+ax*(rt*1.1+.012),rt*.62,1,12)
    for q in(-1,1):
        for z in(-1,1): cyl(bm,base+U*rt*3.2*q+ax*(rt*1.1+.015)*z+W*.003,base+U*rt*3.2*q+ax*(rt*1.1+.015)*z+W*.0085,.0045,1,6)
    # charnieres : bras coude vers l'axe
    for x in charn:
        p=a+ax*((x-a.x)/ax.x);z0=skin(x,(y1-.045)*s)
        for q in(-1,1):
            c=p+ax*q*.011;F=[(.050,.0),(.050,.010),(.016,.024),(.004,.020),(.004,.012),(.020,.004)];zb=z0+th-.003-p.z
            vs=[[bm.verts.new(c+ax*z*.003+U*u+W*(zb+k)) for u,k in F] for z in(-1,1)]
            for r in vs: bm.faces.new(r).material_index=1
            for k in range(6): bm.faces.new((vs[0][k],vs[0][(k+1)%6],vs[1][(k+1)%6],vs[1][k])).material_index=1
        cyl(bm,p+U*.010+W*(zb+.017)-ax*.018,p+U*.010+W*(zb+.017)+ax*.018,.004,1,10)
    if bake:
        q=Quaternion(ax,math.radians(deg))
        for v in bm.verts: v.co=org+q@(v.co-org)
    o=new(name,bm,["GE_PEINTURE","GE_PUITS"],32,org)
    dg=float(-deg if bake else deg);o["axe"]=[float(k) for k in ax];o["cmd"]="train";o["deg"]=dg;o["cles"]=[float(k) for k in cles]
    PA0=Hx+Quaternion(ax,math.radians(deg))@(PA-Hx) if bake else PA
    ts=sorted({t for i in range(0,len(cles)-2,2) for k in range(7) for t in[cles[i]+(cles[i+2]-cles[i])*k/6] if cles[i+1]!=cles[i+3] or k in(0,6)})
    e0=(PA0-PB).normalized();f0=ax.cross(e0);ka=[];kl=[];LL=[];ins=9
    for t in ts:
        q=Quaternion(ax,math.radians(dg*suivre(cles,t)))@(PA0-Hx)+Hx;d=q-PB;ka+=[float(t),math.degrees(math.atan2(d.dot(f0),d.dot(e0)))];kl+=[float(t),d.length-(PA0-PB).length];LL.append(d.length)
        if (q-Hx).dot(W)<.02:
            k=((Hx-PB).dot(W)+.02)/d.dot(W) if abs(d.dot(W))>1e-6 else 1;ins=min(ins,(PB+d*k-Hx).dot(U))
    l0,l1=min(LL),max(LL);Lb=l0-rt*3.4;Lr=l1-Lb+.022
    print(name,"L %.3f>%.3f"%(l0,l1),"fond",round(l0-Lr,3),"angles",round(min(ka[1::2]),1),round(max(ka[1::2]),1),"passage levre",round(ins,3))
    bm=bmesh.new();cyl(bm,PB-ax*(rb*1.15),PB+ax*(rb*1.15),rb*.85,0,18)
    lathe(bm,PB+e0*rb*.3,e0,[(0,rb*.7),(rb*.5,rb),(Lb*.16,rb),(Lb*.16+.001,rb*1.1),(Lb*.16+.010,rb*1.1),(Lb*.16+.011,rb),(Lb-rb*1.5,rb),(Lb-rb*1.45,rb*1.16),(Lb-rb*.35,rb*1.16),(Lb-rb*.3,rb*.8)],0,24)
    # bagues, purge, canalisation rigide du fond a la tete, flexibles jusqu'a l'articulation
    lathe(bm,PB+e0*Lb*.55,e0,[(0,rb*1.02),(.001,rb*1.09),(.006,rb*1.09),(.007,rb*1.02)],1,24)
    lathe(bm,PB+e0*(Lb+rb*.02),e0,[(-.004,rt*1.35),(.0,rt*1.35),(.002,rt*.95)],2,20)
    sd=f0.normalized()
    for q,h in((1,.2),(-1,.80)):
        p=PB+e0*Lb*h+ax*rb*1.0;cyl(bm,p-ax*rb*.3,p+ax*rb*.45,rb*.34,1,6);cyl(bm,p+ax*rb*.45,p+ax*rb*.75,rb*.24,1,12)
        dep=p+ax*rb*.7;lat=sd*q*rb*.55;fin=PB-e0*rb*.2+ax*rb*1.75+sd*q*rb*.55
        P=[dep,dep+ax*rb*.35-e0*rb*.25,PB+e0*(Lb*.12)+ax*rb*1.55+lat*(.6 if q>0 else 1),fin,fin-e0*rb*1.6+ax*rb*.25]
        if q<0: P.insert(2,PB+e0*Lb*.45+ax*rb*1.5+lat)
        tube(bm,P,rb*.17,2,8)
    c=new("VERIN_"+name.replace("TRAPPE_",""),bm,["GE_BLANC","GE_METAL_BRUT","GE_NOIR"],35,PB);c["axe"]=[float(k) for k in ax];c["cmd"]="train";c["deg"]=1.0;c["cles"]=ka
    bm=bmesh.new();cyl(bm,PA0-e0*Lr,PA0-e0*rt*.8,rt*.72,0,18);cyl(bm,PA0-ax*rt,PA0+ax*rt,rt*1.35,1,18);lathe(bm,PA0-e0*rt*2.5,e0,[(0,rt*.8),(.001,rt*1.05),(rt*1.2,rt*1.05),(rt*1.5,rt*.9)],1,12)
    r=new("TIGE_VERIN_"+name.replace("TRAPPE_",""),bm,["GE_CHROME","GE_BLANC"],35,PA0,c);r["cmd"]="train";r["glisse"]=[float(k) for k in e0];r["cles"]=kl
    FER.append((PB.copy(),ax.copy(),rb,name));return o
OC=(0,0,.18,1,.82,1,1,0);RO=(0,0,.82,0,1,1)
for s,l in((1,'G'),(-1,'D')):
    trappe("TRAPPE_AV_"+l,12.72,XA,.37,s,92*s,False,OC,(3,1),(12.855,.10,.04,.075,.33,.017,.011),charn=(12.80,13.08,13.36))
    trappe("TRAPPE_PIVOT_AV_"+l,11.78,12.72,.25,s,104*s,True,RO,(4,1),(11.815,.085,.062,.105,.205,.013,.009),charn=(11.90,12.25,12.62))
# logement
def bay(name,xs,ys,H,F):
    bm=bmesh.new();inside=[];s=1
    def hz(c,i,j): return H[c][(i-c[0])+2*(j-c[1])]
    def wall(p,q,za,zb,inn,ext):
        n=max(1,round((q-p).length/.03));A=[]
        for k in range(n+1):
            r=p.lerp(q,k/n);top=za+(zb-za)*k/n;t=r+inn*.0015;bot=skin(t.x,t.y)+.0004 if ext is None else ext[0]+(ext[1]-ext[0])*k/n
            A.append((bm.verts.new((r.x,r.y,bot)),bm.verts.new((r.x,r.y,top))))
        for a,b in zip(A,A[1:]): inside.append((bm.faces.new((a[0],b[0],b[1],a[1])),inn))
        if ext is None:
            d=(q-p).normalized();m=max(1,round((q-p).length/.23));J=[]
            for k in range(n+1):
                r=p.lerp(q,k/n);z=skin(r.x+inn.x*.0015,r.y+inn.y*.0015)+.026;J.append([bm.verts.new((r.x+inn.x*a,r.y+inn.y*a,z+h)) for a,h in((0,0),(.008,0),(.011,.003),(.011,.010),(.008,.013),(0,.013))])
            for a,b in zip(J,J[1:]):
                for i in range(5): inside.append((bm.faces.new((a[i],b[i],b[i+1],a[i+1])),(Vector((0,0,-1)),inn,inn,inn,Vector((0,0,1)))[i]));inside[-1][0].material_index=1
            for k in range(1,m):
                r=p.lerp(q,k/m)+inn*.010;b=skin(r.x,r.y)+.046;t=za+(zb-za)*k/m-.004
                if t-b>.08: box(bm,Vector((r.x,r.y,(b+t)/2)),d*.006,inn*.010,Vector((0,0,(t-b)/2)))
    for c in H:
        i,j=c;P=[Vector((xs[i],ys[j],0)),Vector((xs[i+1],ys[j],0)),Vector((xs[i],ys[j+1],0)),Vector((xs[i+1],ys[j+1],0))]
        inside.append((bm.faces.new([bm.verts.new((P[k].x,P[k].y,H[c][k])) for k in(0,1,3,2)]),Vector((0,0,-1))))
        for (di,dj),(a,b),inn in(((-1,0),(0,2),Vector((1,0,0))),((1,0),(1,3),Vector((-1,0,0))),((0,-1),(0,1),Vector((0,1,0))),((0,1),(2,3),Vector((0,-1,0)))):
            nb=(i+di,j+dj)
            if nb in H:
                z=[hz(nb,i+k%2,j+k//2) for k in(a,b)]
                if z[0]<H[c][a]-.001 or z[1]<H[c][b]-.001: wall(P[a],P[b],H[c][a],H[c][b],inn,z)
            else: wall(P[a],P[b],H[c][a],H[c][b],inn,None)
    for f,n in inside:
        f.normal_update()
        if f.normal.dot(n)<0: f.normal_flip()
    bm.normal_update();t=BVHTree.FromBMesh(bm)
    for p,ax,r,n in F:
        h=t.ray_cast(p+Vector((0,0,.004)),Vector((0,0,1)));z=h[0].z if h[0] else p.z+.05
        if not h[0]: print("!! ferrure hors puits",n)
        for q in(-1,1):
            c=p+ax*q*(r*1.15+.005);bs=[bm.verts.new(c+ax*a*.004+Vector((0,y,k))) for a in(-1,1) for y,k in((-r*1.1,-r*.9),(r*1.1,-r*.9),(r*1.9,z-p.z),(-r*1.9,z-p.z))]
            for f in((0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)): bm.faces.new([bs[i] for i in f])
        cyl(bm,p-ax*(r*1.15+.014),p+ax*(r*1.15+.014),r*.45,0,12)
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m);m.materials.append(D.materials["GE_PUITS"]);m.materials.append(D.materials["GE_NOIR"]);CL.objects.link(o)
bay("LOGEMENT_AV",[11.78,12.15,12.72,XA],[-.37,-.25,.25,.37],{(0,1):[-1.02]*4,(1,1):[-.47]*4,(2,0):[-.47]*4,(2,1):[-.47]*4,(2,2):[-.47]*4},FER)
print([(o.name,len(o.data.polygons)) for o in CP.objects if "AV" in o.name])
