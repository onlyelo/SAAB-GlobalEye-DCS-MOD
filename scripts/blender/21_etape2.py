# etape 2, 2026-12-24T10:03:38.426Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
D=bpy.data;CP=D.collections["PORTES"];tmp=D.collections["_CONSTRUCTION"];CF=D.collections["FUSELAGE"]
for o in list(D.objects):
    if o.name.startswith(("ESCALIER","POTEAU_RAMPE","MAIN_COURANTE","CADRE_PORTE","HUBLOT_OBTURE")): D.objects.remove(o)
s=D.objects.get("SAUV_PORTE_PRINCIPALE")
if not s:
    s=D.objects.new("SAUV_PORTE_PRINCIPALE",D.objects["PORTE_PRINCIPALE"].data.copy());tmp.objects.link(s);s.hide_render=True
ref=D.objects["REF_FUSELAGE_LISSE"].data;rb=BVHTree.FromPolygons([v.co for v in ref.vertices],[p.vertices for p in ref.polygons]);vn=[v.normal.copy() for v in ref.vertices]
def nclean(p):
    loc,n,i,d=rb.find_nearest(p);vs=ref.polygons[i].vertices;w=poly_3d_calc([ref.vertices[k].co for k in vs],loc);q=Vector()
    for k,a in zip(vs,w):q+=vn[k]*a
    return q.normalized(),d
W={}
def put(name,bm,mats,loc,dst,parent=None,ang=35,**k):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m)
    for x in mats: m.materials.append(D.materials[x])
    loc=Vector(loc)
    for v in m.vertices: v.co-=loc
    W[name]=loc;o.location=loc
    if parent: o.parent=D.objects[parent];o.location=loc-W[parent]
    dst.objects.link(o)
    for a,b in k.items(): o[a]=b
    return o
def box(bm,c,u,v,w,mi=0):
    P=[bm.verts.new(c+u*a+v*b+w*d) for a in(-1,1) for b in(-1,1) for d in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)): bm.faces.new([P[i] for i in q]).material_index=mi
def tube(bm,P,r,mi=0,n=12):
    R=[];u=None
    for i,p in enumerate(P):
        d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized();u=(u-d*u.dot(d)).normalized() if u else d.orthogonal().normalized();v=d.cross(u);R.append([bm.verts.new(p+u*(r*math.cos(2*math.pi*j/n))+v*(r*math.sin(2*math.pi*j/n))) for j in range(n)])
    for a,b in zip(R,R[1:]):
        for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i])).material_index=mi
    bm.faces.new(R[0]).material_index=mi;bm.faces.new(R[-1]).material_index=mi
X=Vector((1,0,0));xc=9.593;H=Vector((xc,1.0205,-.868));OUV=143.;sl=math.radians(-50)
S=Vector((0,math.cos(sl),math.sin(sl)));N=Vector((0,-S.z,S.y))  # pente et normale haute
back=Quaternion(X,math.radians(OUV))
def ferme(bm):
    for v in bm.verts: v.co=H+back@(v.co-H)
# panneau de porte
bm=bmesh.new();bm.from_mesh(s.data)
bmesh.ops.delete(bm,geom=[f for f in bm.faces if nclean(f.calc_center_median())[1]>.003 or nclean(f.calc_center_median())[0].dot(f.normal)<.6],context='FACES')
out=bm.faces[:]
for f in out: f.material_index=0
dup=bmesh.ops.duplicate(bm,geom=bm.verts[:]+bm.edges[:]+out)["geom"]
dv=[g for g in dup if isinstance(g,bmesh.types.BMVert)];df=[g for g in dup if isinstance(g,bmesh.types.BMFace)]
for v,n in [(v,nclean(v.co)[0]) for v in dv]: v.co-=n*.07
for f in df: f.material_index=1
be=[e for e in bm.edges if e.is_boundary and all(f in set(out) for f in e.link_faces)]
ex=bmesh.ops.extrude_edge_only(bm,edges=be)["geom"]
ev=[g for g in ex if isinstance(g,bmesh.types.BMVert)]
for v,n in [(v,nclean(v.co)[0]) for v in ev]: v.co-=n*.07
bmesh.ops.remove_doubles(bm,verts=ev+dv,dist=.0005)
old=D.objects["PORTE_PRINCIPALE"];D.objects.remove(old)
put("PORTE_PRINCIPALE",bm,["GE_PEINTURE","GE_BLANC"],H,CP,None,40,axe=[1.,0.,0.],cmd="porte",deg=-OUV)
# escalier, dessine porte ouverte
dz=.225;dy=dz/math.tan(-sl);p0=H+Vector((0,.06,0))
def tread(bm,k):
    c=p0+Vector((0,dy*k,-dz*k));box(bm,c+Vector((0,.0,-.014)),X*.30,Vector((0,.115,0)),Vector((0,0,.014)),0)
    box(bm,c+Vector((0,.075,.004)),X*.298,Vector((0,.042,0)),Vector((0,0,.005)),1)
    if k<8: box(bm,c+Vector((0,.105,-dz/2-.01)),X*.295,Vector((0,.006,0)),Vector((0,0,dz/2-.012)),0)
def limon(bm,a,b):
    for q in(1,-1): box(bm,p0+S*((a+b)/2)-N*.035+X*.312*q,S*((b-a)/2),N*.095,X*.012,0)
st=dz/math.sin(-sl)
bm=bmesh.new()
for k in range(7): tread(bm,k)
limon(bm,-.10,st*6+.13)
for q in(1,-1):
    for a in(.45,1.35): box(bm,p0+S*a-N*.17+X*.25*q,S*.03,N*.07,X*.02,0)
ferme(bm);put("ESCALIER_HAUT",bm,["GE_BLANC","GE_NOIR"],H,CP,"PORTE_PRINCIPALE",30)
F=p0+S*(st*6+.14)+N*.062
bm=bmesh.new();tread(bm,7);tread(bm,8);limon(bm,st*6+.15,st*8+.12)
qf=Quaternion(X,math.radians(174))
for v in bm.verts: v.co=F+qf@(v.co-F)
ferme(bm);Fc=H+back@(F-H);put("ESCALIER_BAS",bm,["GE_BLANC","GE_NOIR"],Fc,CP,"PORTE_PRINCIPALE",30,axe=[1.,0.,0.],cmd="porte",deg=-174.,cles=[0.,0.,.45,0.,1.,1.])
for q,l in((1,'AV'),(-1,'AR')):
    b=p0+S*1.22+X*.335*q+N*.03;up=.60;t=b+N*up
    bm=bmesh.new();tube(bm,[b,b+N*(up*.5),t],.011);tube(bm,[b-X*.018*q,b+X*.016*q],.026)
    qp=Quaternion(X,math.radians(-88))
    for v in bm.verts: v.co=b+qp@(v.co-b)
    ferme(bm);bc=H+back@(b-H);put("POTEAU_RAMPE_"+l,bm,["GE_METAL_BRUT"],bc,CP,"PORTE_PRINCIPALE",40,axe=[1.,0.,0.],cmd="porte",deg=88.,cles=[0.,0.,.4,0.,.95,1.])
    # rampe : reste parallele a la pente
    t2=b+qp@(t-b);bm=bmesh.new();tube(bm,[t2,t2-S*.6,t2-S*1.30,t2-S*1.38+N*.02],.012);ferme(bm);tc=H+back@(t2-H)
    put("MAIN_COURANTE_"+l,bm,["GE_METAL_BRUT"],tc,CP,"POTEAU_RAMPE_"+l,40,axe=[1.,0.,0.],cmd="porte",deg=-88.,cles=[0.,0.,.4,0.,.95,1.])
# cadre de porte : contour projete, profondeur 12 cm
def rr(cx,cz,w,h,r,n=8):
    o=[]
    for sx,sz,a0 in((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
        for i in range(n+1):
            a=math.radians(a0+90*i/n);o.append((cx+sx*(w/2-r)+r*math.cos(a),cz+sz*(h/2-r)+r*math.sin(a)))
    P=[]
    for i,a in enumerate(o):
        b=o[(i+1)%len(o)];L=math.dist(a,b);m=max(1,round(L/.08))
        for k in range(m): P.append((a[0]+(b[0]-a[0])*k/m,a[1]+(b[1]-a[1])*k/m))
    return P
SX,OX,OZ=1.0405,14.4,-.665
def proj(x,z,sd,d=0):
    h=rb.ray_cast(Vector((x,3*sd,z)),Vector((0,-sd,0)));n=nclean(h[0])[0];return h[0]+n*d
C=rr(xc,.72+OZ,.76*SX,1.86,.12)
bm=bmesh.new();R=[]
for d,g in((-.012,0),(-.075,0),(-.078,.03),(-.17,.03)):
    c2=rr(xc,.72+OZ,.76*SX+2*g,1.86+2*g,.12+g);R.append([bm.verts.new(proj(x,z,1,d)) for x,z in (c2 if len(c2)==len(C) else C)])
for a,b in zip(R,R[1:]):
    n=len(a)
    for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
put("CADRE_PORTE",bm,["GE_BLANC"],(0,0,0),CP,None,40)
# hublots obtures
def plaque(name,X0,sd):
    x=SX*X0+OX;z=.955+OZ;bm=bmesh.new();R=[]
    for k,d in((1.0,-.001),(.985,.0025),(.7,.0025),(.4,.0025),(.12,.0025)):
        o=[]
        for sx,sz,a0 in((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
            for i in range(7):
                a=math.radians(a0+15*i);w,h,r=.328*k,.42*k,.09*k;o.append((x+sx*(w/2-r)+r*math.cos(a),z+sz*(h/2-r)+r*math.sin(a)))
        R.append([bm.verts.new(proj(a,b,sd,d)) for a,b in o])
    n=28
    for a,b in zip(R,R[1:]):
        for i in range(n): bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i]))
    bm.faces.new(R[-1]);put(name,bm,["GE_PEINTURE"],(0,0,0),CF,None,20)
for i,X0 in enumerate((-8.79,-9.52,-10.28,-11.03,-11.89,-12.69,-13.45,-14.20,-14.95)): plaque("HUBLOT_OBTURE_G%d"%(i+1),X0,1)
for i,X0 in enumerate((-5.05,-13.45,-14.20,-14.95)): plaque("HUBLOT_OBTURE_D%d"%(i+1),X0,-1)
# controle porte ouverte : pose provisoire
def key(c,t):
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
sc=D.scenes["RENDU"]
for o in CP.objects:
    if o.get("cmd")=="porte":
        v=key(list(o["cles"]),1.) if "cles" in o else 1.;o.rotation_mode='QUATERNION';o.rotation_quaternion=Quaternion(Vector(o["axe"]),math.radians(o["deg"]*v))
bpy.context.view_layer.update()
z=[min((o.matrix_world@v.co).z for v in o.data.vertices) for o in (D.objects["ESCALIER_BAS"],D.objects["PORTE_PRINCIPALE"])];print("bas escalier, porte",z)

