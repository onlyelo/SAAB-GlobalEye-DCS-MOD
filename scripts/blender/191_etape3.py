# etape 3, 2026-12-24T15:07:25.620Z
import bpy,bmesh
from math import radians,cos,sin,pi,ceil
from mathutils import Vector,Matrix
D=bpy.data;sc=bpy.context.scene;dg=bpy.context.evaluated_depsgraph_get()
MATS=[D.materials[n] for n in("GE_METAL_BRUT","GE_REFLECTEUR","GE_PHARE")]
# lampe encastree : collerette, reflecteur conique, ampoule ; axe local +Z = vers l'exterieur
def lampe(nom,p,n,r):
    if nom in D.objects: D.objects.remove(D.objects[nom],do_unlink=True)
    bm=bmesh.new();N=32
    def rond(r,z): return [bm.verts.new((r*cos(2*pi*i/N),r*sin(2*pi*i/N),z)) for i in range(N)]
    def bande(a,b,m):
        for i in range(N): f=bm.faces.new((a[i],a[(i+1)%N],b[(i+1)%N],b[i]));f.material_index=m;f.smooth=True
    A=[rond(r*1.28,-.012),rond(r*1.24,.004),rond(r*1.05,.006),rond(r,.002)]
    for i in range(3): bande(A[i],A[i+1],0)
    B=[rond(r*.995,.002),rond(r*.8,-.0035),rond(r*.45,-.006)]
    bande(B[0],B[1],1);bande(B[1],B[2],1)
    c=rond(r*.45,-.0055);h=rond(r*.3,-.001);t=bm.verts.new((0,0,.001));bande(c,h,2)
    for i in range(N): f=bm.faces.new((h[i],h[(i+1)%N],t));f.material_index=2;f.smooth=True
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    uv=bm.loops.layers.uv.new("Float2")
    for f in bm.faces:
        for l in f.loops: l[uv].uv=(l.vert.co.x*4+.5,l.vert.co.y*4+.5)
    me=D.meshes.new(nom);bm.to_mesh(me);bm.free()
    for m in MATS: me.materials.append(m)
    o=D.objects.new(nom,me);D.collections["FEUX"].objects.link(o);n=Vector(n).normalized()
    o.matrix_world=Matrix.Translation(Vector(p)+n*.001)@n.to_track_quat("Z","Y").to_matrix().to_4x4()
    return o
def tir(p,d): 
    ok,co,n,f,o,m=sc.ray_cast(dg,Vector(p),Vector(d),distance=8);return co,n,o.name
for c,s in(("G",1),("D",-1)):
    co,n,a=tir((5.95,4*s,-.42),(0,-s,0));lampe("FEU_AILE_"+c,co,n,.045);print(a,co,n)
    co,n,a=tir((-11.9,1.35*s,3.6),(0,0,1));lampe("FEU_DERIVE_"+c,co,n,.045);print(a,co,n)
# ---- lumieres
for n in("L_arriere","L_entree","L_mission","L_poste","L_repos"):
    if n in D.objects: l=D.objects[n].data;D.objects.remove(D.objects[n],do_unlink=True);D.lights.remove(l)
def coll(n):
    c=D.collections.get(n)
    if c is None: c=D.collections.new(n);sc.collection.children.link(c)
    for o in list(c.objects):
        l=o.data;D.objects.remove(o,do_unlink=True);D.lights.remove(l)
    return c
CE,CI=coll("LUMIERES_EXT"),coll("LUMIERES_INT")
# nom, feu, position, direction, couleur, candelas, angle total, portee, argument, rythme, groupe
def lum(c,nom,feu,p,d,col,cd,ang=0,portee=30,arg=0,rythme="",groupe="",parent=None):
    l=D.lights.new(nom,"SPOT" if ang else "POINT");l.color=col;l.energy=cd*4*pi**2 if ang else cd*4*pi**2;l.shadow_soft_size=.03;l.use_custom_distance=True;l.cutoff_distance=portee
    if ang: l.spot_size=radians(ang);l.spot_blend=.6
    o=D.objects.new(nom,l);c.objects.link(o);M=Matrix.Translation(Vector(p))
    if d is not None: M=M@Vector(d).normalized().to_track_quat("-Z","Y").to_matrix().to_4x4()
    if parent: o.parent=D.objects[parent];o.matrix_parent_inverse=D.objects[parent].matrix_world.inverted()
    o.matrix_world=M
    for k,v in dict(feu=feu,cd=float(cd),ang=float(ang),portee=float(portee),arg_lum=arg,rythme=rythme,groupe=groupe,coul=list(col)).items(): o[k]=v
    return o
RG,VT,BL,EC,PH,CH=(1,.03,.02),(.05,1,.42),(1,.95,.86),(.86,.93,1),(1,.95,.88),(1,.84,.66)
for c,s in(("G",1),("D",-1)):
    lum(CE,"LUM_NAV_"+c,"NAV",(-5.42,14.32*s,-.5),None,RG if s>0 else VT,2.2,0,9,190 if s>0 else 191,"","BOUT_"+c)
    lum(CE,"LUM_NAV_AR_"+c,"NAV",(-7.3,14.05*s,-.5),None,BL,.8,0,6,192,"","BOUT_"+c)
    lum(CE,"LUM_ECLAT_"+c,"ECLATS",(-6.3,14.35*s,-.5),None,EC,45,0,22,204,"DOUBLE","BOUT_"+c)
    lum(CE,"LUM_ATT_"+c,"ATTERRISSAGE",(4.22,1.9*s,-1.17),(1,.035*s,-.075),PH,2600,26,130,208 if s>0 else 1708,"","ATT_"+c)
    lum(CE,"LUM_ROULAGE_"+c,"ROULAGE",(5.98,1.16*s,-1.18),(1,.42*s,-.16),PH,520,62,60,209,"","ROULAGE_"+c)
    lum(CE,"LUM_AILE_"+c,"AILE",(5.93,1.42*s,-.44),(-.86,.95*s,-.10),PH,70,50,18,1712,"","AILE_"+c)
    lum(CE,"LUM_DERIVE_"+c,"DERIVE",(-11.9,1.35*s,3.98),(.10,-1.15*s,-1.0),PH,16,95,7,1713,"","DERIVE_"+c)
lum(CE,"LUM_TRAIN","TRAIN",(12.1,0,-1.94),(1,0,-.12),PH,1300,38,90,1709,"","TRAIN","PHARE_TRAIN_G")
lum(CE,"LUM_NAV_QUEUE","NAV",(-12.12,0,.24),None,BL,1.6,0,8,192,"","QUEUE")
lum(CE,"LUM_BALISE_HAUT","BALISE",(-11.7,0,5.24),None,RG,26,0,20,193,"PULSE","BALISE_H")
lum(CE,"LUM_BALISE_BAS","BALISE",(.35,0,-2.1),None,RG,26,0,20,193,"PULSE","BALISE_B")
# interieur
lum(CI,"LUM_DOME","DOME",(10.72,0,1.12),None,CH,1.5,0,3.2,3468,"","DOME")
for c,s in(("G",1),("D",-1)):
    lum(CI,"LUM_LISEUSE_"+c,"LISEUSE_"+c,(11.12,.905*s,.49),(.25,-.42*s,-1),CH,1.1,70,2.4,3718+(s<0),"","LISEUSE_"+c)
    lum(CI,"LUM_SOL_"+c,"SOL_"+c,(11.75,.55*s,-.30),None,CH,.30,0,1.3,3020 if s>0 else 3030,"","SOL_"+c)
    lum(CI,"LUM_BANDEAU_"+c,"BANDEAU",(11.72,.42*s,.40),(.35,0,-1),CH,.35,130,1.3,3720,"","BANDEAU_"+c)
lum(CI,"LUM_ENTREE","CABINE",(9.65,0,1.0),None,CH,1.6,0,3.0,1710,"","ENTREE")
for i,x in enumerate((8.3,6.4)): lum(CI,"LUM_REPOS_"+str(i+1),"CABINE",(x,0,.92),None,CH,1.5,0,3.0,1710,"","REPOS_"+str(i+1))
for i,x in enumerate((4.5,2.5,.5)): lum(CI,"LUM_MISSION_"+str(i+1),"CABINE",(x,0,.92),None,CH,1.5,0,3.0,1710,"","MISSION_"+str(i+1))
for i,x in enumerate((-1.7,-3.5)): lum(CI,"LUM_ARRIERE_"+str(i+1),"CABINE",(x,0,.86),None,EC,1.5,0,3.0,1710,"","ARRIERE_"+str(i+1))
for i in range(5):
    q=D.objects["CB_LAMPE_"+str(i+1)];b=[q.matrix_world@Vector(v) for v in q.bound_box];p=sum(b,Vector())/8
    if i==0: print([[round(x,2) for x in v] for v in b])
    lum(CI,"LUM_CONSOLE_"+str(i+1),"CONSOLES",(4.485-1.05*i,.47,.085),(0,.25,-1),CH,.55,95,1.6,1711,"","CONSOLE_"+str(i+1))
print(len(CE.objects),len(CI.objects))
