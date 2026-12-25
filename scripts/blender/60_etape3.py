# etape 3, 2026-12-24T10:44:07.602Z

import bpy,bmesh,math
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
MATS=["INT_PANNEAU","INT_NOIR","INT_BOUTON","INT_METAL","INT_GRAVURE","INT_ECRAN","INT_PLASTIQUE","INT_CUIR_CLAIR","INT_ROUGE","INT_JAUNE","INT_PAROI_GRIS","INT_VERT"]
def add(bm,t,M,mi):
    if mi>=0:
        for f in t.faces: f.material_index=mi
    bmesh.ops.transform(t,matrix=M,verts=t.verts);bmesh.ops.recalc_face_normals(t,faces=t.faces);m=D.meshes.new("_t");t.to_mesh(m);t.free();bm.from_mesh(m);D.meshes.remove(m)
def box(bm,M,c,d,b=0,mi=0,seg=2):
    t=bmesh.new();bmesh.ops.create_cube(t,size=1);bmesh.ops.scale(t,vec=d,verts=t.verts)
    if b: bmesh.ops.bevel(t,geom=t.edges[:],offset=b,segments=seg,affect='EDGES',profile=.5)
    add(bm,t,M@Matrix.Translation(c),mi)
def cyl(bm,M,c,r,h,n=16,mi=0,b=0,r2=None,ax=(0,0,1)):
    t=bmesh.new();bmesh.ops.create_cone(t,cap_ends=True,segments=n,radius1=r,radius2=r if r2 is None else r2,depth=h)
    if b: bmesh.ops.bevel(t,geom=[e for e in t.edges if abs(e.verts[0].co.z-e.verts[1].co.z)<1e-5],offset=b,segments=2,affect='EDGES',profile=.5)
    add(bm,t,M@Matrix.Translation(c)@Vector(ax).to_track_quat('Z','Y').to_matrix().to_4x4(),mi)
def fin(m,bm,ang=35):
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    bm.to_mesh(m);bm.free()
    if not m.materials:
        for q in MATS: m.materials.append(D.materials[q])
def obj(name,m,col,loc=(0,0,0),**k):
    o=O.get(name)
    if not o: o=D.objects.new(name,m);D.collections[col].objects.link(o)
    o.data=m;o.location=loc
    for q in k: o[q]=k[q]
    return o
def rep(o,t,yaw=0):
    a=math.radians(t);s,c=math.sin(a),math.cos(a);M=Matrix(((0,s,-c),(-1,0,0),(0,c,s))).to_4x4();return Matrix.Translation(o)@Matrix.Rotation(math.radians(yaw),4,'Z')@M
FR={"PLANCHE":rep((11.94,0,.115),10),"BANDEAU":rep((11.858,0,.322),12),"ECRAN_BAS":rep((11.815,0,-.135),42),"LAT_G":rep((11.815,.815,.115),10,37),"LAT_D":rep((11.815,-.815,.115),10,-37)}
CPT=[1000]
def mesh_bt(ty,fr):
    n="BT_%s_%s"%(ty,fr);m=D.meshes.get(n)
    if m: return m
    M=FR[fr].to_3x3().to_4x4();bm=bmesh.new()
    if ty=="PB": box(bm,M,(0,0,.003),(.0125,.0105,.008),.0012,2);box(bm,M,(0,.0022,.0071),(.006,.0012,.0004),0,4)
    if ty=="KORRY": box(bm,M,(0,0,.003),(.0175,.0175,.009),.0014,2);box(bm,M,(0,-.004,.0076),(.010,.003,.0004),0,11);box(bm,M,(0,.004,.0076),(.010,.0014,.0004),0,4)
    if ty=="WARN": box(bm,M,(0,0,.004),(.022,.018,.010),.0015,8)
    if ty=="CAUT": box(bm,M,(0,0,.004),(.022,.018,.010),.0015,9)
    if ty=="ROT":
        cyl(bm,M,(0,0,.002),.0095,.004,24,2,.0008);cyl(bm,M,(0,0,.010),.0074,.014,24,2,.0014)
        for i in range(12): a=i*math.pi/6;box(bm,M@Matrix.Rotation(a,4,'Z'),(.0074,0,.0095),(.0012,.0016,.010),0,6)
        box(bm,M,(0,.0042,.0172),(.0012,.006,.0005),0,4)
    if ty=="GROS":
        cyl(bm,M,(0,0,.004),.0135,.008,28,2,.001);cyl(bm,M,(0,0,.014),.0095,.014,24,2,.0016);box(bm,M,(0,.0055,.0212),(.0014,.008,.0005),0,4)
        for i in range(16): a=i*math.pi/8;box(bm,M@Matrix.Rotation(a,4,'Z'),(.0095,0,.014),(.0012,.0018,.010),0,6)
    if ty=="SEL": cyl(bm,M,(0,0,.003),.0115,.006,24,2,.001);box(bm,M,(0,0,.011),(.006,.024,.012),.002,2);box(bm,M,(0,.009,.0173),(.0014,.006,.0005),0,4)
    if ty=="TOG": cyl(bm,M,(0,0,.008),.0022,.016,12,3,0,.0032);cyl(bm,M,(0,0,.0175),.0036,.005,12,3,.0014)
    if ty=="GARDE":
        box(bm,M,(0,-.011,.012),(.017,.022,.018),.002,8)
    m=D.meshes.new(n);fin(m,bm);return m
DEG={"ROT":270,"GROS":270,"SEL":90,"TOG":36,"GARDE":-95}
def bt(ty,fr,x,y,nom,pos=2):
    M=FR[fr];p=M@Vector((x,y,0));n=(M.to_3x3()@Vector((0,0,1))).normalized();h=(M.to_3x3()@Vector((-1,0,0))).normalized();CPT[0]+=1
    k={"clic":"PTR_"+nom,"arg":CPT[0],"cmd":"clic","pos":pos,"genre":ty}
    if ty in("PB","KORRY","WARN","CAUT"): k["glisse"]=[float(v) for v in -n*.0025]
    else: k["axe"]=[float(v) for v in(n if ty in("ROT","GROS","SEL") else h)];k["deg"]=float(DEG[ty])
    return obj("CK_"+nom,mesh_bt(ty,fr),"CK_COMMANDES",p,**k)
def plaque(bm,fr,x,y,w,h,mi=0,vis=True,e=.004):
    M=FR[fr];box(bm,M,(x,y,e/2),(w-.0015,h-.0015,e),.0008,mi,1)
    if vis:
        for i in(-1,1):
            for j in(-1,1): cyl(bm,M,(x+i*(w/2-.006),y+j*(h/2-.006),e),.0030,.0012,12,3);box(bm,M@Matrix.Translation((x+i*(w/2-.006),y+j*(h/2-.006),e+.0007))@Matrix.Rotation(.6,4,'Z'),(0,0,0),(.0045,.0007,.0003),0,1)
def ecran(nom,fr,x,y,w,h,z=.006):
    M=FR[fr];t=bmesh.new();uv=t.loops.layers.uv.new("UVMap");v=[t.verts.new(M@Vector((x+i*w/2,y+j*h/2,z))) for i,j in((-1,-1),(1,-1),(1,1),(-1,1))];f=t.faces.new(v)
    for l,q in zip(f.loops,((0,0),(1,0),(1,1),(0,1))): l[uv].uv=q
    c=M@Vector((x,y,z));bmesh.ops.translate(t,verts=t.verts,vec=-c);m=D.meshes.new(nom);t.to_mesh(m);t.free();m.materials.append(D.materials["INT_ECRAN"]);CPT[0]+=1;obj(nom,m,"CK_ECRANS",c,arg=CPT[0],genre="ECRAN")
def cadre(bm,fr,x,y,w,h,b,e=.012):
    M=FR[fr];
    for i in(-1,1): box(bm,M,(x+i*(w/2+b/2),y,e/2),(b,h+2*b,e),.0016,0);box(bm,M,(x,y+i*(h/2+b/2),e/2),(w+.002,b,e),.0016,0)
bm=bmesh.new()
# planche principale + ailes laterales
box(bm,FR["PLANCHE"],(0,.005,-.012),(1.36,.345,.022),.004,0)
for l in("LAT_G","LAT_D"): box(bm,FR[l],(0,.005,-.012),(.36,.345,.022),.006,0);plaque(bm,l,0,-.015,.30,.24)
box(bm,FR["PLANCHE"],(0,.160,-.002),(1.34,.032,.012),.004,7);box(bm,FR["PLANCHE"],(0,-.172,.004),(1.36,.018,.03),.006,7)
W,H=.307,.230
for i,x in enumerate((-.438,0,.438)):
    cadre(bm,"PLANCHE",x,-.005,W,H,.019);ecran("ECRAN_%d"%(i+1),"PLANCHE",x,-.005,W,H)
cadre(bm,"ECRAN_BAS",0,0,W,H,.019);box(bm,FR["ECRAN_BAS"],(0,0,-.012),(.40,.275,.022),.006,0);ecran("ECRAN_4","ECRAN_BAS",0,0,W,H)
# colonnes entre ecrans
plaque(bm,"PLANCHE",-.219,-.005,.088,.266);plaque(bm,"PLANCHE",.219,-.005,.088,.266)
cadre(bm,"PLANCHE",-.219,.078,.058,.058,.008,.010);ecran("ECRAN_SECOURS","PLANCHE",-.219,.078,.058,.058)
for i,(a,b) in enumerate((("SECOURS_BARO","SECOURS_CAGE"),("BRT_PLUS","BRT_MOINS"))): bt("PB","PLANCHE",-.237,.015-i*.024,a);bt("PB","PLANCHE",-.201,.015-i*.024,b)
bt("ROT","PLANCHE",-.219,-.075,"SECOURS_REGLAGE",10)
bt("SEL","PLANCHE",.219,-.085,"AUTOBRAKE",4);bt("KORRY","PLANCHE",.199,.095,"ALARME_TRAIN_MUTE");bt("KORRY","PLANCHE",.239,.095,"TRAIN_SECOURS")
box(bm,FR["PLANCHE"],(.219,.020,.004),(.020,.085,.003),.001,1)
# panneaux lateraux
for l,s in(("LAT_G",1),("LAT_D",-1)):
    c=l[-1];cyl(bm,FR[l],(s*.085,.055,.007),.034,.014,32,3,.004);cyl(bm,FR[l],(s*.085,.055,.0142),.021,.004,28,1,.001);cyl(bm,FR[l],(s*.085,.055,.0165),.008,.004,16,3,.001)
    for i in range(4): bt("PB",l,s*(-.115+i*.03),.070,"LAT_%s_%d"%(c,i+1))
    bt("ROT",l,-s*.10,.020,"LAT_%s_ECLAIRAGE_PLANCHE"%c,10);bt("ROT",l,-s*.055,.020,"LAT_%s_ECLAIRAGE_ECRANS"%c,10);bt("ROT",l,-s*.010,.020,"LAT_%s_ECLAIRAGE_SOL"%c,10)
    bt("TOG",l,-s*.10,-.045,"LAT_%s_MICRO_MASQUE"%c);bt("TOG",l,-s*.06,-.045,"LAT_%s_HAUT_PARLEUR"%c);cadre(bm,l,s*.045,-.055,.090,.055,.006,.008);ecran("ECRAN_LAT_"+c,l,s*.045,-.055,.090,.055,.005)
# bandeau
box(bm,FR["BANDEAU"],(0,0,-.012),(.99,.082,.022),.004,0)
plaque(bm,"BANDEAU",0,0,.345,.076)
for x in(-.235,.235): plaque(bm,"BANDEAU",x,0,.122,.076)
for x in(-.392,.392): plaque(bm,"BANDEAU",x,0,.188,.076)
for i,x in enumerate((-.128,-.045,.060,.128)): cadre(bm,"BANDEAU",x,.024,.046,.013,.003,.007);ecran("AFF_PA_%d"%(i+1),"BANDEAU",x,.024,.046,.013,.0045)
for x,n,p in((-.150,"PA_CRS1",10),(-.045,"PA_SPD",10),(.060,"PA_HDG",10),(.150,"PA_CRS2",10)): bt("GROS","BANDEAU",x,-.006,n,p)
bt("GROS","BANDEAU",.105,-.006,"PA_ALT",10)
for x,L in((-.100,("PA_FLC","PA_VNAV","PA_FD1")),(-.012,("PA_AP","PA_YD","PA_AT")),(.013,("PA_HDG_SEL","PA_NAV","PA_APPR")),(-.076,("PA_VS","PA_ALT_HOLD","PA_SPD_MAN"))):
    for i,n in enumerate(L): bt("PB","BANDEAU",x,.005-i*.0145 if x!=-.012 and x!=.013 else .024-i*.0165,n)
bt("PB","BANDEAU",-.012,-.0255,"PA_BANK");bt("PB","BANDEAU",.013,-.0255,"PA_FD2")
for s,c in((-1,"G"),(1,"D")):
    x=s*.235;cadre(bm,"BANDEAU",x,.008,.052,.044,.004,.008);ecran("AFF_RADIO_"+c,"BANDEAU",x,.008,.052,.044,.005)
    for i,n in enumerate(("COM","NAV","ATC")): bt("PB","BANDEAU",x-.043,.024-i*.014,"RADIO_%s_%s"%(c,n));bt("PB","BANDEAU",x+.043,.024-i*.014,"RADIO_%s_%s2"%(c,n))
    bt("ROT","BANDEAU",x-.040,-.024,"RADIO_%s_VOL"%c,10);bt("GROS","BANDEAU",x+.038,-.023,"RADIO_%s_FREQ"%c,10)
    bt("WARN","BANDEAU",s*.330,.012,"ALARME_ROUGE_"+c);bt("CAUT","BANDEAU",s*.330,-.013,"ALARME_AMBRE_"+c);bt("ROT","BANDEAU",s*.372,.0,"BARO_"+c,10);bt("ROT","BANDEAU",s*.402,.0,"MINIMA_"+c,10);bt("KORRY","BANDEAU",s*.440,.0,"FD_REVERSION_"+c)
m=D.meshes.new("PLANCHE_BORD");fin(m,bm);obj("PLANCHE_BORD",m,"CK_PLANCHE")
# levier de train
M=FR["PLANCHE"].to_3x3().to_4x4();bm=bmesh.new();box(bm,M,(0,0,.022),(.007,.007,.045),.002,3);cyl(bm,M,(0,0,.050),.014,.016,24,4,.003,None,(1,0,0));m=D.meshes.new("LEVIER_TRAIN");fin(m,bm)
p=FR["PLANCHE"]@Vector((.219,.020,0));obj("CK_LEVIER_TRAIN",m,"CK_COMMANDES",p,clic="PTR_LEVIER_TRAIN",arg=1200,cmd="train",axe=[0.,1.,0.],deg=-44.,pos=2,genre="LEVIER")
# casquette
ref=O["REF_FUSELAGE_LISSE"];tr=BVHTree.FromPolygons([ref.matrix_world@v.co for v in ref.data.vertices],[p.vertices for p in ref.data.polygons])
def xf(y):
    h=tr.ray_cast(Vector((10.8,y,.375)),Vector((1,0,0)));return (h[0].x if h[0] else 11.5)
bm=bmesh.new();C=[];N=48
for i in range(N+1):
    y=-1.0+2.0*i/N;a=abs(y);u=max(0,(a-.50)/.50);xa=11.852-.40*(u*u*(3-2*u))**.9;zt=.374-.012*u;xv=max(xf(y)-.045,xa+.03);dn=.004+.0*(u)
    pr=[(xv,zt+.004),(xa+(xv-xa)*.66,zt+.004),(xa+(xv-xa)*.33,zt+.003),(xa+.020,zt),(xa+.004,zt-.003),(xa-.010,zt-.012),(xa-.006,zt-.020),(xa+.010,zt-.022)]
    if a>.497: pr+=[(xa+.006,zt-.09),(xa+.03,zt-.098)]
    else: pr+=[(xa+.02,zt-.0225),(xa+.03,zt-.023)]
    C.append([bm.verts.new((px,y,pz)) for px,pz in pr])
for a,b in zip(C,C[1:]):
    for j in range(len(a)-1): bm.faces.new((a[j],a[j+1],b[j+1],b[j])).material_index=1
bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
if [f for f in bm.faces if abs(f.normal.z)>.9][5].normal.z<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
# dessous du bandeau
box(bm,FR["BANDEAU"],(0,-.043,-.055),(1.0,.008,.11),.003,1)
m=D.meshes.new("CASQUETTE_POSTE");fin(m,bm,40);obj("CASQUETTE_POSTE",m,"CK_PLANCHE")
print("commandes",CPT[0]-1000);bpy.context.view_layer.update();bpy.context.scene.camera=O["I_poste"];O["I_poste"].location=(11.02,0,.60);O["I_poste"].rotation_quaternion=(Vector((12,0,.1))-Vector((11.02,0,.60))).to_track_quat('-Z','Y');bpy.ops.wm.save_mainfile()

