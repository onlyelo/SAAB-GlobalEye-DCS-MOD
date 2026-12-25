# etape 2, 2026-12-24T10:07:48.465Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;X=Vector((1,0,0));Y=Vector((0,1,0));Z=Vector((0,0,1));CF=D.collections["FEUX"];CS=D.collections["SONDES"];tmp=D.collections["_CONSTRUCTION"]
for o in list(D.objects):
    if o.name.startswith(("BANDES_PARA","PHARE_ATT","PHARE_ROUL","VERRE_PHARE","CUT_PHARE")): D.objects.remove(o)
s=D.objects.get("SAUV_KARMAN_PHARES")
if not s:
    s=D.objects.new("SAUV_KARMAN_PHARES",D.objects["KARMAN"].data.copy());tmp.objects.link(s);s.hide_render=True
def fin(name,bm,mats,loc,dst,ang=35,rec=True):
    if rec: bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m)
    for x in mats: m.materials.append(D.materials[x])
    loc=Vector(loc)
    for v in m.vertices: v.co-=loc
    o.location=loc;dst.objects.link(o);return o
def rings(bm,R,mi=0,cap=True):
    V=[[bm.verts.new(p) for p in r] for r in R];n=len(V[0]);F=[]
    for a,b in zip(V,V[1:]):
        for i in range(n): F.append(bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i])))
    if cap: F+=[bm.faces.new(V[0]),bm.faces.new(V[-1])]
    for f in F: f.material_index=mi
def lathe(bm,a,d,prof,mi=0,n=28):
    d=Vector(d).normalized();u=d.orthogonal().normalized();v=d.cross(u);a=Vector(a)
    rings(bm,[[a+d*h+u*(r*math.cos(2*math.pi*i/n))+v*(r*math.sin(2*math.pi*i/n)) for i in range(n)] for h,r in prof],mi)
def bvh(o): return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[q.vertices for q in o.data.polygons])
T=bvh(D.objects["NEZ_RADOME"])
def mid(x):
    a=T.ray_cast(Vector((x,0,3)),-Z)[0];b=T.ray_cast(Vector((x,0,-4)),Z)[0];return (a.z+b.z)/2
m0,m1=mid(13.64),mid(14.14)
bm=bmesh.new()
for a in(38,142,218,322,90):
    x1=13.86 if a==90 else 14.14;a=math.radians(a);r=Vector((0,math.cos(a),math.sin(a)));q=X.cross(r);R=[]
    for k in range(21):
        x=13.64+(x1-13.64)*k/20;h=T.ray_cast(Vector((x,0,m0+(m1-m0)*(x-13.64)/.5))+r*1.6,-r)
        if h[0]: p=h[0];R.append([p-q*.007-r*.003,p-q*.006+r*.004,p+q*.006+r*.004,p+q*.007-r*.003])
    rings(bm,R,0)
fin("BANDES_PARAFOUDRE",bm,["GE_BLANC"],(0,0,0),CS)
# escalier replie : garder 8 cm sous la peau
ref=D.objects["REF_FUSELAGE_LISSE"];RB=bvh(ref);bpy.context.view_layer.update()
for n in("ESCALIER_HAUT","ESCALIER_BAS","POTEAU_RAMPE_AV","POTEAU_RAMPE_AR","MAIN_COURANTE_AV","MAIN_COURANTE_AR"):
    o=D.objects[n];mw=o.matrix_world.copy();mi=mw.inverted();P=[mw@v.co for v in o.data.vertices];z0=min(p.z for p in P);z1=max(p.z for p in P)
    b=bmesh.new();b.from_mesh(o.data);b.transform(mw)
    if n.startswith("ESC"):
        k=1
        while z0+.1*k<z1: bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=(0,0,z0+.1*k),plane_no=(0,0,1));k+=1
    c=0;w=0
    for v in b.verts:
        q,nn,i,d=RB.find_nearest(v.co);sd=(v.co-q).dot(nn);w=max(w,sd)
        if sd>-.075: v.co=q-nn*.075;c+=1
    b.transform(mi);b.to_mesh(o.data);b.free();print(n,"deplaces",c,"depassement max",round(w,3))
# phares d'atterrissage encastres
K=D.objects["KARMAN"];K.data=s.data.copy();K.data.name="KARMAN";TK=bvh(K)
TW=[bvh(o) for o in D.collections["AILES"].objects if o.name.startswith(("AILE_","BEC_"))]
def front(y,z): return TK.ray_cast(Vector((12,y,z)),-X)[0]
for y in(1.4,1.5,1.6,1.7,1.76):
    w=[t.ray_cast(Vector((12,y,-1.13)),-X)[0] for t in TW];print(y,round(front(y,-1.13).x,2),[round(q.x,2) for q in w if q])
ya,yb,za,zb=1.40,1.76,-1.215,-1.055
for sg,l in((1,'G'),(-1,'D')):
    ny,nz=16,6;bm=bmesh.new();A=[];B=[]
    for i in range(ny+1):
        for j in range(nz+1):
            y=(ya+(yb-ya)*i/ny)*sg;z=za+(zb-za)*j/nz;p=front(y,z);A.append(bm.verts.new(p+X*.15));B.append(bm.verts.new(p-X*.17))
    w=nz+1
    for i in range(ny):
        for j in range(nz):
            k=i*w+j;bm.faces.new((A[k],A[k+w],A[k+w+1],A[k+1]));bm.faces.new((B[k],B[k+1],B[k+w+1],B[k+w]))
    for i in range(ny):
        for j in(0,nz): k=i*w+j;bm.faces.new((A[k],A[k+w],B[k+w],B[k]))
    for j in range(nz):
        for i in(0,ny): k=i*w+j;bm.faces.new((A[k],A[k+1],B[k+1],B[k]))
    c=fin("CUT_PHARE_"+l,bm,["GE_PUITS"],(0,0,0),tmp);c.hide_render=True
    if "GE_PUITS" not in [q.name for q in K.data.materials if q]: K.data.materials.append(D.materials["GE_PUITS"])
    md=K.modifiers.new("b"+l,'BOOLEAN');md.operation='DIFFERENCE';md.solver='EXACT';md.object=c;md.material_mode='TRANSFER'
bpy.context.view_layer.update()
n0=len(K.data.polygons);me=D.meshes.new_from_object(K.evaluated_get(bpy.context.evaluated_depsgraph_get()));K.modifiers.clear();K.data=me;me.name="KARMAN"
print("karman",n0,len(me.polygons),[q.name for q in me.materials])
for sg,l in((1,'G'),(-1,'D')):
    D.objects.remove(D.objects["CUT_PHARE_"+l])
    for i,y in enumerate((1.46,1.58,1.70)):
        p=front(y*sg,-1.135)-X*.145;bm=bmesh.new()
        lathe(bm,p,X,[(0,.02),(.012,.045),(.05,.054),(.055,.054)],0);lathe(bm,p+X*.056,X,[(0,.057),(.008,.057),(.010,.050)],1);lathe(bm,p+X*.060,X,[(0,.049),(.008,.044),(.012,.02)],2)
        fin("PHARE_ATT_%s%d"%(l,i+1),bm,["GE_REFLECTEUR","GE_METAL_BRUT","GE_PHARE"],p,CF)
    bm=bmesh.new();V={}
    for i in range(17):
        for j in range(7): V[i,j]=bm.verts.new(front((ya+(yb-ya)*i/16)*sg,za+(zb-za)*j/6)-X*.002)
    for i in range(16):
        for j in range(6): bm.faces.new((V[i,j],V[i+1,j],V[i+1,j+1],V[i,j+1]))
    bm.normal_update()
    if sum(f.normal.x for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
    fin("VERRE_PHARE_"+l,bm,["GE_VERRE"],(0,0,0),CF,35,False)
    h=TK.ray_cast(Vector((12,1.12*sg,-1.17)),-X);p=h[0];n=h[1] if h[1].x>0 else -h[1];bm=bmesh.new()
    lathe(bm,p-n*.02,n,[(0,.075),(.024,.075),(.028,.068),(.026,.062)],1);lathe(bm,p-n*.004,n,[(0,.061),(.012,.056),(.018,.03),(.019,.005)],0)
    fin("PHARE_ROULAGE_"+l,bm,["GE_PHARE","GE_METAL_BRUT"],p,CF);print("roulage",p,n)
bpy.ops.wm.save_mainfile()

