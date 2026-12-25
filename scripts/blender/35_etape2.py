# etape 2, 2026-12-24T10:17:09.782Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
D=bpy.data;CL=D.collections["LOGEMENTS"];CP=D.collections["TRAPPES"]
for c in(CL,CP):
    for o in list(c.objects): D.objects.remove(o)
SRC={n:D.objects["SAUV_"+n].data for n in("AILE_G_INT","AILE_D_INT","CABINE_PILOTAGE")};SRC["KARMAN"]=D.meshes["KARMAN_FIN"]
BV={n:BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices for p in m.polygons]) for n,m in SRC.items()}
def skin(x,y,L):
    z=[]
    for n in L:
        h=BV[n].ray_cast(Vector((x,y,-4)),Vector((0,0,1)))
        if h[0]: z.append(h[0].z)
    return min(z)
def haut(x,y,L):
    z=[-9];b=skin(x,y,L)
    for n in L:
        h=BV[n].ray_cast(Vector((x,y,-.3)),Vector((0,0,-1)))
        if h[0] and h[0].z>b+.12: z.append(h[0].z)
    return max(z) if max(z)>-9 else -.3
YC=1.45;XA=13.437
def new(name,bm,mats,dst,ang=30,loc=None):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m)
    for k in mats: m.materials.append(D.materials[k])
    if loc is not None:
        o.location=loc
        for v in m.vertices: v.co-=o.location
    dst.objects.link(o);return o
def box(bm,c,u,v,w,mi=0):
    P=[bm.verts.new(c+u*a+v*b+w*d) for a in(-1,1) for b in(-1,1) for d in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)): bm.faces.new([P[i] for i in q]).material_index=mi
def bay(name,xs,ys,H,L,s=1):
    bm=bmesh.new();inside=[]
    def hz(c,i,j): return H[c][(i-c[0])+2*(j-c[1])]
    def wall(p,q,za,zb,inn,ext):
        n=max(1,round((q-p).length/.05));A=[]
        for k in range(n+1):
            r=p.lerp(q,k/n);top=za+(zb-za)*k/n;t=r+inn*.003;bot=skin(t.x,t.y,L)+.001 if ext is None else ext[0]+(ext[1]-ext[0])*k/n
            A.append((bm.verts.new((r.x,r.y,bot)),bm.verts.new((r.x,r.y,top))))
        for a,b in zip(A,A[1:]):
            f=bm.faces.new((a[0],b[0],b[1],a[1]));inside.append((f,inn))
        if ext is None:
            d=(q-p).normalized();m=max(1,round((q-p).length/.23))
            for k in range(1,m):
                r=p.lerp(q,k/m)+inn*.012;b=skin(r.x,r.y,L)+.035;t=za+(zb-za)*k/m-.004
                if t-b>.08: box(bm,Vector((r.x,r.y,(b+t)/2)),d*.007,inn*.012,Vector((0,0,(t-b)/2)))
    for c in H:
        i,j=c;P=[Vector((xs[i],ys[j]*s,0)),Vector((xs[i+1],ys[j]*s,0)),Vector((xs[i],ys[j+1]*s,0)),Vector((xs[i+1],ys[j+1]*s,0))]
        f=bm.faces.new([bm.verts.new((P[k].x,P[k].y,H[c][k])) for k in(0,1,3,2)]);inside.append((f,Vector((0,0,-1))))
        for (di,dj),(a,b),inn in(((-1,0),(0,2),Vector((1,0,0))),((1,0),(1,3),Vector((-1,0,0))),((0,-1),(0,1),Vector((0,s,0))),((0,1),(2,3),Vector((0,-s,0)))):
            nb=(i+di,j+dj)
            if nb in H:
                ij=[(i+k%2,j+k//2) for k in(a,b)];z=[hz(nb,*q) for q in ij]
                if z[0]<H[c][a]-.001 or z[1]<H[c][b]-.001: wall(P[a],P[b],H[c][a],H[c][b],inn,z)
            else: wall(P[a],P[b],H[c][a],H[c][b],inn,None)
    for f,n in inside:
        f.normal_update()
        if f.normal.dot(n)<0: f.normal_flip()
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m);m.materials.append(D.materials["GE_PUITS"]);CL.objects.link(o)
zc=-.76
for s,l in((1,'G'),(-1,'D')):
    L=["KARMAN","AILE_%s_INT"%l];xs=[-1.70,-1.15,-.58];ys=[.17,1.10,YC,1.96]
    def hh(x,y,z): 
        m=min([haut(x+a,(y+b_)*s,L) for a in(-.06,0,.06) for b_ in(-.04,0,.04)])-.025;return min(z,m)
    H={}
    for i in(0,1):
        H[(i,0)]=[zc,zc,hh(xs[i],1.10,zc),hh(xs[i+1],1.10,zc)];H[(i,1)]=[H[(i,0)][2],H[(i,0)][3],hh(xs[i],YC,-.80),hh(xs[i+1],YC,-.80)]
    H[(1,2)]=[hh(xs[1],YC,-.965),hh(xs[2],YC,-.965),hh(xs[1],1.96,-.965),hh(xs[2],1.96,-.965)]
    if s>0: print({k:[round(q,3) for q in v] for k,v in H.items()},[round(skin(x,YC,L),3) for x in xs])
    bay("LOGEMENT_PRINC_"+l,xs,ys,H,L,s)
LN=["CABINE_PILOTAGE"]
bay("LOGEMENT_AV",[11.78,12.15,12.72,XA],[-.37,-.25,.25,.37],{(0,1):[-1.02]*4,(1,1):[-.47]*4,(2,0):[-.47]*4,(2,1):[-.47]*4,(2,2):[-.47]*4},LN)
def trappe(name,x0,x1,y0,y1,L,s,th=.02,g=.005,hinge=None,deg=0,bake=False,cles=None,rot=None,ribs=(2,3),pas=.05):
    x0+=g;x1-=g;y0+=g;y1-=g;nx=max(2,round((x1-x0)/pas));ny=max(2,round((y1-y0)/pas))
    G=[[Vector((x0+(x1-x0)*i/nx,(y0+(y1-y0)*j/ny)*s,0)) for j in range(ny+1)] for i in range(nx+1)]
    for r in G:
        for p in r: p.z=skin(p.x,p.y,L)
    bm=bmesh.new();A=[[bm.verts.new(p) for p in r] for r in G];Nn=[]
    for i in range(nx+1):
        q=[]
        for j in range(ny+1):
            u=G[min(i+1,nx)][j]-G[max(i-1,0)][j];v=G[i][min(j+1,ny)]-G[i][max(j-1,0)];n=u.cross(v).normalized()
            q.append(n if n.z>0 else -n)
        Nn.append(q)
    B=[[bm.verts.new(G[i][j]+Nn[i][j]*th) for j in range(ny+1)] for i in range(nx+1)]
    for i in range(nx):
        for j in range(ny):
            bm.faces.new((A[i][j],A[i+1][j],A[i+1][j+1],A[i][j+1]));bm.faces.new((B[i][j],B[i+1][j],B[i+1][j+1],B[i][j+1])).material_index=1
    C=[(i,0) for i in range(nx)]+[(nx,j) for j in range(ny)]+[(i,ny) for i in range(nx,0,-1)]+[(0,j) for j in range(ny,0,-1)]
    for (a,b),(c,d) in zip(C,C[1:]+C[:1]): bm.faces.new((A[a][b],A[c][d],B[c][d],B[a][b]))
    for k in range(1,ribs[0]+1):
        i=round(nx*k/(ribs[0]+1))
        for j in range(1,ny-1):
            a=G[i][j]+Nn[i][j]*(th+.009);b=G[i][j+1]+Nn[i][j+1]*(th+.009);box(bm,(a+b)/2,(b-a)/2,Vector((.009,0,0)),Nn[i][j]*.009,1)
    for k in range(1,ribs[1]+1):
        j=round(ny*k/(ribs[1]+1))
        for i in range(1,nx-1):
            a=G[i][j]+Nn[i][j]*(th+.006);b=G[i+1][j]+Nn[i+1][j]*(th+.006);d=(b-a).normalized();box(bm,(a+b)/2,(b-a)/2,Nn[i][j].cross(d)*.007,Nn[i][j]*.006,1)
    ax=None;org=None
    if hinge:
        a,b=hinge;ax=(b-a).normalized()
        if ax.x<0: ax=-ax
        org=(a+b)/2
        if bake:
            q=Quaternion(ax,math.radians(deg))
            for v in bm.verts: v.co=org+q@(v.co-org)
            deg=-deg
    if rot:
        p,q=rot
        for v in bm.verts: v.co=p+q@(v.co-p)
        org=p
    o=new(name,bm,["GE_PEINTURE","GE_PUITS"],CP,32,org)
    if hinge: o["axe"]=ax;o["cmd"]="train";o["deg"]=float(deg);o["cles"]=[float(k) for k in cles]
OC=(0,0,.18,1,.82,1,1,0)
for s,l in((1,'G'),(-1,'D')):
    L=["KARMAN","AILE_%s_INT"%l]
    y=.178;h=(Vector((-1.7,y*s,skin(-1.7,y*s,L)-.002)),Vector((-.58,y*s,skin(-.58,y*s,L)-.002)))
    trappe("TRAPPE_PRINC_"+l,-1.70,-.58,.17,YC,L,s,hinge=h,deg=-79*s,cles=OC,ribs=(4,3))
    y=1.952;h=(Vector((-1.15,y*s,skin(-1.15,y*s,L)-.002)),Vector((-.58,y*s,skin(-.58,y*s,L)-.002)))
    trappe("TRAPPE_JAMBE_"+l,-1.15,-.58,YC,1.96,L,s,hinge=h,deg=122*s,bake=True,cles=(0,0,.82,0,1,1),ribs=(2,2),pas=.03)
    h=(Vector((12.72,.366*s,skin(12.72,.366*s,LN)-.002)),Vector((XA,.366*s,skin(XA,.366*s,LN)-.002)))
    trappe("TRAPPE_AV_"+l,12.72,XA,.0,.37,LN,s,hinge=h,deg=95*s,cles=OC,ribs=(3,1))
trappe("TRAPPE_JAMBE_AV",11.78,12.72,-.25,.25,LN,1,rot=(Vector((11.90,0,-1.20)),Quaternion((0,1,0),math.radians(105.2))),ribs=(4,2))
o=D.objects["TRAPPE_JAMBE_AV"];o.parent=D.objects["JAMBE_AV"];o.location=(0,0,0)
# --- compas devant la jambe principale
def link(bm,a,b,w0,w1,t):
    a=Vector(a);b=Vector(b);d=(b-a).normalized();n=d.cross(Vector((0,1,0))).normalized()
    for s in(1,-1):
        p=a+Vector((0,s*w0,0));q=b+Vector((0,s*w1,0));e=(q-p).normalized();sd=n.cross(e);box(bm,(p+q)/2,(q-p)/2,n*t,sd*t*1.3)
    m=a.lerp(b,.55);box(bm,m,Vector((0,w0*.45+w1*.55,0)),n*t*.8,d*t*1.2);cyl(bm,a,w0+t*1.6,t*1.5);cyl(bm,b,w1+t*1.6,t*1.4)
def cyl(bm,c,h,r,n=16):
    R=[[bm.verts.new(c+Vector((r*math.cos(2*math.pi*i/n),y,r*math.sin(2*math.pi*i/n)))) for i in range(n)] for y in(-h,h)]
    for i in range(n): bm.faces.new((R[0][i],R[0][(i+1)%n],R[1][(i+1)%n],R[1][i]))
    bm.faces.new(R[0]);bm.faces.new(R[1])
def ik(B,A,l,side):
    d=A-B;q=min(d.length,2*l-1e-5);u=d.normalized();h=math.sqrt(max(0,l*l-q*q/4));return B+u*q/2+Vector((-u.y,u.x))*h*side
bpy.context.view_layer.update()
for s,l in((1,'G'),(-1,'D')):
    P=Vector((-.916,1.86*s,-1.115));A=Vector((-1.187,1.847*s,-2.305));d=(A-P).normalized();aft=(-X_ if False else Vector((-1,0,0)))
    aft=(aft-d*aft.dot(d)).normalized();fw=-aft
    for n,h0 in(("JAMBE_PRINC_"+l,P+d*.70),("TIGE_PRINC_"+l,A-d*.10)):
        o=D.objects[n];org=o.matrix_world.translation;b=bmesh.new();b.from_mesh(o.data);b.verts.ensure_lookup_table();vu=set();K=[]
        for v in b.verts:
            if v in vu: continue
            isl=[v];vu.add(v)
            for w in isl:
                for e in w.link_edges:
                    x=e.other_vert(w)
                    if x not in vu: vu.add(x);isl.append(x)
            if len(isl)==8:
                c=sum([w.co for w in isl],Vector())/8+org
                if (c-h0-aft*.09).length<.02 or (c-h0-fw*.09).length<.02: K+=isl
        print(n,"pattes retirees",len(K)//8)
        if K: bmesh.ops.delete(b,geom=K,context='VERTS')
        box(b,h0-org+fw*.09,fw*.035,Vector((0,.05,0)),d*.03);bmesh.ops.recalc_face_normals(b,faces=b.faces);b.to_mesh(o.data);b.free()
    u=P+d*.70+fw*.118;v=A-d*.10+fw*.118;U=Vector((u.x,u.z));V=Vector((v.x,v.z));dd=Vector((d.x,d.z));side=1
    if ik(U,V,.297,1).x<U.x: side=-1
    a1=[];a2=[];ts=(0,.25,.5,.75,1);K0=None
    for t in ts:
        w=V+dd*.16*t;k=ik(U,w,.297,side);K0=K0 or k;q=k-U;a1.append(math.degrees(math.atan2(q.y,q.x)));q=k-w;a2.append(math.degrees(math.atan2(q.y,q.x)))
    for L_ in(a1,a2):
        for i in range(1,5):
            while L_[i]-L_[i-1]>180: L_[i]-=360
            while L_[i]-L_[i-1]<-180: L_[i]+=360
    k3=Vector((K0.x,A.y,K0.y));u.y=v.y=A.y
    for n,p,L_ in(("COMPAS_HAUT_"+l,u,a1),("COMPAS_BAS_"+l,v,a2)):
        o=D.objects[n];bm=bmesh.new();link(bm,p,k3,.055,.030,.013);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<.6
        for f in bm.faces: f.smooth=True
        bmesh.ops.translate(bm,verts=bm.verts,vec=-p);bm.to_mesh(o.data);bm.free();o.location=p-o.parent.matrix_world.translation;c=[]
        for t,x in zip(ts,L_): c+=[float(t),-(x-L_[0])]
        o["cles"]=c
    print(l,"genou compas",k3)
bpy.ops.wm.save_mainfile()

