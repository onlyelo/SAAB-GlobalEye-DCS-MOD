# etape 2, 2026-12-24T10:00:49.178Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
D=bpy.data;lod=D.collections["LOD_0_300"];tmp=D.collections["_CONSTRUCTION"]
def coll(n):
    c=D.collections.get(n)
    if not c: c=D.collections.new(n);lod.children.link(c)
    return c
CT=coll("TRAIN");CL=coll("LOGEMENTS");CP=coll("TRAPPES")
for c in(CL,CP):
    for o in list(c.objects): D.objects.remove(o)
def mat(n,col,met,rou):
    m=D.materials.get(n) or D.materials.new(n);m.use_nodes=True;b=next(k for k in m.node_tree.nodes if k.type=="BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value=(*col,1);b.inputs["Metallic"].default_value=met;b.inputs["Roughness"].default_value=rou;return m
mat("GE_PUITS",(.55,.57,.55),0,.6)
cut=["KARMAN","FUSELAGE_CENTRE","AILE_G_INT","AILE_D_INT","CABINE_PILOTAGE"]
SRC={}
for n in cut:
    s=D.objects.get("SAUV_"+n)
    if not s:
        s=D.objects.new("SAUV_"+n,D.objects[n].data.copy());tmp.objects.link(s);s.hide_render=True
    SRC[n]=s.data
BV={n:BVHTree.FromPolygons([v.co for v in m.vertices],[p.vertices for p in m.polygons]) for n,m in SRC.items()}
def skin(x,y,L):
    z=[]
    for n in L:
        h=BV[n].ray_cast(Vector((x,y,-4)),Vector((0,0,1)))
        if h[0]: z.append(h[0].z)
    return min(z)
def cutbox(bm,x0,x1,y0,y1,zm):
    e=.02
    for co,no in(((x0,0,0),(1,0,0)),((x1,0,0),(1,0,0)),((0,y0,0),(0,1,0)),((0,y1,0),(0,1,0))):
        F=[]
        for f in bm.faces:
            X=[v.co.x for v in f.verts];Y=[v.co.y for v in f.verts];Z=[v.co.z for v in f.verts]
            if max(X)>x0-e and min(X)<x1+e and max(Y)>y0-e and min(Y)<y1+e and min(Z)<zm: F.append(f)
        if not F: return
        E={k for f in F for k in f.edges};V={k for f in F for k in f.verts}
        bmesh.ops.bisect_plane(bm,geom=list(V)+list(E)+F,plane_co=co,plane_no=no,dist=.0002)
    K=[]
    for f in bm.faces:
        c=f.calc_center_median()
        if x0<c.x<x1 and y0<c.y<y1 and c.z<zm: K.append(f)
    bmesh.ops.delete(bm,geom=K,context='FACES')
# (x0,x1,y0,y1,zmax)
MA=[(-1.70,-.58,.17,1.26,-.755),(-1.15,-.58,1.26,1.96,-.96)]
NA=[(12.72,13.42,-.37,.37,-.45),(11.78,12.72,-.25,.25,-.45)]
def mir(b): return(b[0],b[1],-b[3],-b[2],b[4])
J={"KARMAN":MA+[mir(b) for b in MA],"FUSELAGE_CENTRE":MA+[mir(b) for b in MA],"AILE_G_INT":MA,"AILE_D_INT":[mir(b) for b in MA],"CABINE_PILOTAGE":NA}
ref=D.objects["REF_FUSELAGE_LISSE"].data;rb=BVHTree.FromPolygons([v.co for v in ref.vertices],[p.vertices for p in ref.polygons]);vn=[v.normal.copy() for v in ref.vertices]
def nclean(p):
    loc,n,i,d=rb.find_nearest(p);vs=ref.polygons[i].vertices;w=poly_3d_calc([ref.vertices[k].co for k in vs],loc);q=Vector()
    for k,a in zip(vs,w):q+=vn[k]*a
    return q.normalized(),d
for n,L in J.items():
    bm=bmesh.new();bm.from_mesh(SRC[n])
    for b in L: cutbox(bm,*b)
    o=D.objects[n];mt=list(o.data.materials);old=o.data;m=D.meshes.new(n);bm.to_mesh(m);bm.free();o.data=m
    if not m.materials:
        for k in mt: m.materials.append(k)
    if old.users==0: D.meshes.remove(old)
    if n in("FUSELAGE_CENTRE","CABINE_PILOTAGE"):
        m.shade_smooth();N=[None]*len(m.loops)
        for p in m.polygons:
            for li in p.loop_indices:
                q,d=nclean(m.vertices[m.loops[li].vertex_index].co);N[li]=q if d<.02 and q.dot(p.normal)>.8 else p.normal.copy()
        m.normals_split_custom_set(N)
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
# logement : cellules (i,j)->hauteurs aux 4 coins
def bay(name,xs,ys,H,L,s=1):
    bm=bmesh.new();inside=[]
    def hz(c,i,j): return H[c][(i-c[0])+2*(j-c[1])]
    def wall(p,q,za,zb,inn,ext):
        n=max(1,round((q-p).length/.07));A=[]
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
    o=None
    for f,n in inside:
        f.normal_update()
        if f.normal.dot(n)<0: f.normal_flip()
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m);m.materials.append(D.materials["GE_PUITS"]);CL.objects.link(o);return o
zc=-.76
for s,l in((1,'G'),(-1,'D')):
    L=["KARMAN","AILE_%s_INT"%l]
    H={}
    for i in(0,1):
        H[(i,0)]=[zc]*4;H[(i,1)]=[zc,zc,-.89,-.89]
    H[(1,2)]=[-1.07,-.965,-1.07,-.965]
    bay("LOGEMENT_PRINC_"+l,[-1.70,-1.15,-.58],[.17,1.10,1.26,1.96],H,L,s)
LN=["CABINE_PILOTAGE"]
bay("LOGEMENT_AV",[11.78,12.15,12.72,13.42],[-.37,-.25,.25,.37],{(0,1):[-1.02]*4,(1,1):[-.47]*4,(2,0):[-.47]*4,(2,1):[-.47]*4,(2,2):[-.47]*4},LN)
# trappes : peau echantillonnee
def trappe(name,x0,x1,y0,y1,L,s,th=.02,g=.005,hinge=None,deg=0,bake=False,cles=None,rot=None,ribs=(2,3)):
    x0+=g;x1-=g;y0+=g;y1-=g;nx=max(2,round((x1-x0)/.05));ny=max(2,round((y1-y0)/.05))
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
    # raidisseurs interieurs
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
    return o
OC=(0,0,.18,1,.82,1,1,0)
for s,l in((1,'G'),(-1,'D')):
    L=["KARMAN","AILE_%s_INT"%l]
    y=.178;h=(Vector((-1.7,y*s,skin(-1.7,y*s,L)+.012)),Vector((-.58,y*s,skin(-.58,y*s,L)+.012)))
    trappe("TRAPPE_PRINC_"+l,-1.70,-.58,.17,1.26,L,s,hinge=h,deg=-82*s,cles=OC,ribs=(4,3))
    y=1.952;h=(Vector((-1.15,y*s,skin(-1.15,y*s,L)+.012)),Vector((-.58,y*s,skin(-.58,y*s,L)+.012)))
    trappe("TRAPPE_JAMBE_"+l,-1.15,-.58,1.26,1.96,L,s,hinge=h,deg=122*s,bake=True,cles=(0,0,.82,0,1,1),ribs=(2,2))
    h=(Vector((12.72,.366*s,skin(12.72,.366*s,LN)+.012)),Vector((13.42,.366*s,skin(13.42,.366*s,LN)+.012)))
    trappe("TRAPPE_AV_"+l,12.72,13.42,.0,.37,LN,s,hinge=h,deg=95*s,cles=OC,ribs=(3,1))
P=Vector((11.90,0,-1.20))
trappe("TRAPPE_JAMBE_AV",11.78,12.72,-.25,.25,LN,1,rot=(P,Quaternion((0,1,0),math.radians(105.2))),ribs=(4,2))
bpy.ops.wm.save_mainfile()
for c in(CL,CP): print([(o.name,sum(len(p.vertices)-2 for p in o.data.polygons)) for o in c.objects])

