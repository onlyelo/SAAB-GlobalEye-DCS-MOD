# etape 3, 2026-12-24T11:17:37.363Z
import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects;CP=D.collections["TRAPPES"]
for o in list(CP.objects): D.objects.remove(o)
SRC={n:D.objects["SAUV_"+n].data for n in("AILE_G_INT","AILE_D_INT","CABINE_PILOTAGE")};SRC["KARMAN"]=D.meshes["KARMAN_FIN"]
BV={n:BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices for p in m.polygons]) for n,m in SRC.items()}
def skin(x,y,L):
    for j in((0,0),(.0007,.0004),(-.0009,.0006),(.002,-.0017),(-.003,.0023),(.006,-.005),(-.008,-.007)):
        z=[]
        for n in L:
            h=BV[n].ray_cast(Vector((x+j[0],y+j[1],-4)),Vector((0,0,1)))
            if h[0]: z.append(h[0].z)
        if z: return min(z)
    print("PAS DE PEAU",x,y);return -1.3
YC=1.45;YD=1.66;YE=1.985;XA=13.437
def new(name,bm,mats,ang=30,loc=None,parent=None,rec=True):
    if rec: bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m)
    for k in mats: m.materials.append(D.materials[k])
    if loc is not None:
        for v in m.vertices: v.co-=loc
        o.location=loc
    if parent: o.parent=parent;o.location=loc-parent.location
    CP.objects.link(o);return o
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
def suivre(c,t):
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
def trappe(name,x0,x1,y0,y1,L,s,hy=None,deg=0,bake=False,cles=None,rot=None,ribs=(2,3),pas=.04,th=.02,g=.003,ver=None):
    """ver=(x, a1, a2, b1, b2, rayon corps, rayon tige) : verin, cotes depuis l'axe de charniere (vers l'interieur, vers le haut)"""
    X0,X1=x0,x1;x0+=g;x1-=g;y0+=g if y0>0 else .0015;y1-=g;nx=max(3,round((x1-x0)/pas));ny=max(3,round((y1-y0)/pas))
    G=[[Vector((x0+(x1-x0)*i/nx,(y0+(y1-y0)*j/ny)*s,0)) for j in range(ny+1)] for i in range(nx+1)]
    for r in G:
        for p in r: p.z=skin(p.x,p.y,L)
    bm=bmesh.new();A=[[bm.verts.new(p) for p in r] for r in G];Nn=[]
    for i in range(nx+1):
        q=[]
        for j in range(ny+1):
            u=G[min(i+1,nx)][j]-G[max(i-1,0)][j];v=G[i][min(j+1,ny)]-G[i][max(j-1,0)];n=u.cross(v).normalized();q.append(n if n.z>0 else -n)
        Nn.append(q)
    B=[[bm.verts.new(G[i][j]+Nn[i][j]*th) for j in range(ny+1)] for i in range(nx+1)]
    for i in range(nx):
        for j in range(ny):
            bm.faces.new((A[i][j],A[i+1][j],A[i+1][j+1],A[i][j+1]));bm.faces.new((B[i][j],B[i+1][j],B[i+1][j+1],B[i][j+1])).material_index=1
    C=[(i,0) for i in range(nx)]+[(nx,j) for j in range(ny)]+[(i,ny) for i in range(nx,0,-1)]+[(0,j) for j in range(ny,0,-1)]
    for (a,b),(c,d) in zip(C,C[1:]+C[:1]): bm.faces.new((A[a][b],A[c][d],B[c][d],B[a][b]))
    def nerf(P,N,w,h):
        # nervure continue suivant la peau
        R=[]
        for i,p in enumerate(P):
            t=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized();n=N[i];b=t.cross(n).normalized();o=p+n*(th-.001);R.append([bm.verts.new(o+b*w*a+n*h*c) for a,c in((-1,0),(1,0),(.55,1),(-.55,1))])
        for a,b in zip(R,R[1:]):
            for k in range(4): bm.faces.new((a[k],a[(k+1)%4],b[(k+1)%4],b[k])).material_index=1
        bm.faces.new(R[0]).material_index=1;bm.faces.new(R[-1]).material_index=1
    for k in range(1,ribs[0]+1):
        i=round(nx*k/(ribs[0]+1));nerf(G[i][1:ny],Nn[i][1:ny],.010,.018)
    for k in range(1,ribs[1]+1):
        j=round(ny*k/(ribs[1]+1));nerf([G[i][j] for i in range(1,nx)],[Nn[i][j] for i in range(1,nx)],.008,.012)
    org=None
    if hy is not None:
        a,b=[Vector((x,hy*s,skin(x,hy*s,L)-.002)) for x in(X0,X1)];ax=(b-a).normalized();org=(a+b)/2
        if ver:
            vx,a1,a2,b1,b2,rb,rt=ver;Hx=a+ax*((vx-a.x)/ax.x);U=Vector((0,-s,0));U=(U-ax*U.dot(ax)).normalized();W=ax.cross(U)
            if W.z<0: W=-W
            PA=Hx+U*a1+W*a2;PB=Hx+U*b1+W*b2;base=Vector((PA.x,PA.y,skin(PA.x,PA.y,L)+th-.002))
            for q in(-1,1):
                c=ax*(q*(rt*1.1+.005));box(bm,(PA+base)/2+c-W*0,(PA-base)/2+(PA-base).normalized()*rt*.8,U*rt*1.7,ax*.0035,1)
            box(bm,base,U*rt*3.2,ax*(rt*1.1+.018),W*.004,1);cyl(bm,PA-ax*(rt*1.1+.012),PA+ax*(rt*1.1+.012),rt*.62,1,12)
        if bake:
            q=Quaternion(ax,math.radians(deg))
            for v in bm.verts: v.co=org+q@(v.co-org)
    if rot:
        p,q=rot
        for v in bm.verts: v.co=p+q@(v.co-p)
        org=p
    o=new(name,bm,["GE_PEINTURE","GE_PUITS"],32,org)
    if hy is None: return o
    dg=float(-deg if bake else deg);o["axe"]=[float(k) for k in ax];o["cmd"]="train";o["deg"]=dg;o["cles"]=[float(k) for k in cles]
    if ver:
        PA0=Hx+Quaternion(ax,math.radians(deg))@(PA-Hx) if bake else PA
        ts=sorted({t for i in range(0,len(cles)-2,2) for k in range(7) for t in[cles[i]+(cles[i+2]-cles[i])*k/6] if cles[i+1]!=cles[i+3] or k in(0,6)})
        e0=(PA0-PB).normalized();f0=ax.cross(e0);ka=[];kl=[];LL=[]
        for t in ts:
            d=Quaternion(ax,math.radians(dg*suivre(cles,t)))@(PA0-Hx)+Hx-PB;ka+=[float(t),math.degrees(math.atan2(d.dot(f0),d.dot(e0)))];kl+=[float(t),d.length-(PA0-PB).length];LL.append(d.length)
        l0,l1=min(LL),max(LL);L0=(PA0-PB).length;Lb=l0-rt*3.4;Lr=l1-Lb+.022;mono=all((LL[i+1]-LL[i])*(LL[1]-LL[0]+LL[-1]-LL[-2] or 1)>=-1e-6 for i in range(len(LL)-1)) 
        print(name,"verin L %.3f>%.3f"%(l0,l1),"fond de tige",round(l0-Lr,3),"angles",round(min(ka[1::2]),1),round(max(ka[1::2]),1))
        bm=bmesh.new();cyl(bm,PB-ax*(rb*1.15),PB+ax*(rb*1.15),rb*.85,0,18)
        lathe(bm,PB+e0*rb*.3,e0,[(0,rb*.7),(rb*.5,rb),(Lb*.16,rb),(Lb*.16+.001,rb*1.1),(Lb*.16+.010,rb*1.1),(Lb*.16+.011,rb),(Lb-rb*1.5,rb),(Lb-rb*1.45,rb*1.16),(Lb-rb*.35,rb*1.16),(Lb-rb*.3,rb*.8)],0,24)
        # deux raccords hydrauliques
        for h in(.22,.82):
            p=PB+e0*Lb*h;cyl(bm,p,p+ax*rb*1.7,rb*.26,1,10);cyl(bm,p+ax*rb*1.55-e0*rb*.1,p+ax*rb*1.55+e0*Lb*(.2 if h<.5 else -.2),rb*.2,2,8)
        c=new("VERIN_"+name.replace("TRAPPE_",""),bm,["GE_BLANC","GE_METAL_BRUT","GE_NOIR"],35,PB);c["axe"]=[float(k) for k in ax];c["cmd"]="train";c["deg"]=1.0;c["cles"]=ka
        bm=bmesh.new();cyl(bm,PA0-e0*Lr,PA0-e0*rt*.8,rt*.72,0,18);cyl(bm,PA0-ax*rt*1.0,PA0+ax*rt*1.0,rt*1.35,1,18)
        r=new("TIGE_VERIN_"+name.replace("TRAPPE_",""),bm,["GE_REFLECTEUR","GE_BLANC"],35,PA0,c);r["cmd"]="train";r["glisse"]=[float(k) for k in e0];r["cles"]=kl
        FER.append((PB.copy(),ax.copy(),rb,name))
    return o
FER=[];OC=(0,0,.18,1,.82,1,1,0);RO=(0,0,.82,0,1,1);LN=["CABINE_PILOTAGE"]
for s,l in((1,'G'),(-1,'D')):
    L=["KARMAN","AILE_%s_INT"%l]
    trappe("TRAPPE_PRINC_"+l,-1.70,-.58,.17,YD,L,s,.178,-79*s,cles=OC,ribs=(4,4),ver=(-.665,.30,.055,.055,.66,.027,.017))
    trappe("TRAPPE_JAMBE_"+l,-1.15,-.58,YD,YE,L,s,1.979,98*s,True,RO,ribs=(2,2),pas=.018,ver=(-1.105,.070,.036,.018,.20,.013,.009))
    trappe("TRAPPE_AV_"+l,12.72,XA,.0,.37,LN,s,.366,95*s,cles=OC,ribs=(3,1),pas=.03,ver=(12.775,.10,.0,.03,.33,.017,.011))
    trappe("TRAPPE_PIVOT_AV_"+l,11.78,12.10,.0,.25,LN,s,.246,100*s,True,RO,ribs=(2,1),pas=.03,ver=(12.055,.075,.036,.018,.20,.013,.009))
o=trappe("TRAPPE_JAMBE_AV",12.10,12.72,-.25,.25,LN,1,rot=(Vector((11.90,0,-1.20)),Quaternion((0,1,0),math.radians(105.2))),ribs=(3,2),pas=.03)
o.parent=O["JAMBE_AV"];o.location=(0,0,0)
# ferrures dans les puits
for l,F in(("LOGEMENT_AV",[f for f in FER if "AV" in f[3]]),("LOGEMENT_PRINC_G",[f for f in FER if f[3].endswith("_G") and "AV" not in f[3]]),("LOGEMENT_PRINC_D",[f for f in FER if f[3].endswith("_D") and "AV" not in f[3]])):
    lo=O[l];t=BVHTree.FromPolygons([v.co for v in lo.data.vertices],[p.vertices for p in lo.data.polygons]);bm=bmesh.new();bm.from_mesh(lo.data)
    if "PRINC" in l: s=1 if l.endswith("G") else -1;F=F+[(Vector((-.67,1.25*s,-1.02)),Vector((1,0,0)),.036,"CONTREFICHE")]
    for p,ax,r,n in F:
        h=t.ray_cast(p+Vector((0,0,.004)),Vector((0,0,1)));z=h[0].z if h[0] else p.z+.05
        for q in(-1,1):
            c=p+ax*q*(r*1.15+.005+(.012 if n=="CONTREFICHE" else 0));bs=[bm.verts.new(c+ax*a*.004+Vector((0,y,k))) for a in(-1,1) for y,k in((-r*1.1,-r*.9),(r*1.1,-r*.9),(r*1.9,z-p.z),(-r*1.9,z-p.z))]
            for f in((0,1,2,3),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)): bm.faces.new([bs[i] for i in f])
        cyl(bm,p-ax*(r*1.15+.014),p+ax*(r*1.15+.014),r*.45,0,12);print("  ferrure",n,"haut",round(z-p.z,3))
    bm.to_mesh(lo.data);bm.free();lo.data.update()
print(len(CP.objects),sum(len(p.vertices)-2 for o in CP.objects for p in o.data.polygons))
