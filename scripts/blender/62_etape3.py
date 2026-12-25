# etape 3, 2026-12-24T10:45:51.015Z

import bpy,bmesh,math
from mathutils import Vector,Matrix
D=bpy.data;O=D.objects
MATS=["INT_PANNEAU","INT_NOIR","INT_BOUTON","INT_METAL","INT_GRAVURE","INT_ECRAN","INT_PLASTIQUE","INT_CUIR_CLAIR","INT_ROUGE","INT_JAUNE","INT_PAROI_GRIS","INT_VERT"]
def add(bm,t,M,mi):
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
def sph(bm,M,c,r,mi,sc=(1,1,1),n=20):
    t=bmesh.new();bmesh.ops.create_uvsphere(t,u_segments=n,v_segments=n//2,radius=r);bmesh.ops.scale(t,vec=sc,verts=t.verts);add(bm,t,M@Matrix.Translation(c),mi)
def fin(m,bm,ang=35):
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    bm.to_mesh(m);bm.free()
    if not m.materials:
        for q in MATS: m.materials.append(D.materials[q])
def obj(name,m,col,loc=(0,0,0),parent=None,**k):
    o=O.get(name)
    if not o: o=D.objects.new(name,m);D.collections[col].objects.link(o)
    o.data=m;o.location=loc
    if parent: o.parent=O[parent]
    for q in k: o[q]=k[q]
    return o
def rep(o,t,yaw=0):
    a=math.radians(t);s,c=math.sin(a),math.cos(a);M=Matrix(((0,s,-c),(-1,0,0),(0,c,s))).to_4x4();return Matrix.Translation(o)@Matrix.Rotation(math.radians(yaw),4,'Z')@M
FR={"PYLONE":rep((11.29,0,-.285),83.4)}
CPT=[1300]
def mesh_bt(ty,fr):
    n="BT_%s_%s"%(ty,fr);m=D.meshes.get(n)
    if m: return m
    M=FR[fr].to_3x3().to_4x4();bm=bmesh.new()
    if ty=="PB": box(bm,M,(0,0,.003),(.0125,.0105,.008),.0012,2);box(bm,M,(0,.0022,.0071),(.006,.0012,.0004),0,4)
    if ty=="TCH": box(bm,M,(0,0,.0025),(.0098,.0088,.007),.001,2,1);box(bm,M,(0,0,.0061),(.0035,.0012,.0003),0,4)
    if ty=="KORRY": box(bm,M,(0,0,.003),(.0175,.0175,.009),.0014,2);box(bm,M,(0,-.004,.0076),(.010,.003,.0004),0,11);box(bm,M,(0,.004,.0076),(.010,.0014,.0004),0,4)
    if ty=="ROT":
        cyl(bm,M,(0,0,.002),.0095,.004,24,2,.0008);cyl(bm,M,(0,0,.010),.0074,.014,24,2,.0014)
        for i in range(12): a=i*math.pi/6;box(bm,M@Matrix.Rotation(a,4,'Z'),(.0074,0,.0095),(.0012,.0016,.010),0,6)
        box(bm,M,(0,.0042,.0172),(.0012,.006,.0005),0,4)
    if ty=="GROS":
        cyl(bm,M,(0,0,.004),.0135,.008,28,2,.001);cyl(bm,M,(0,0,.014),.0095,.014,24,2,.0016);box(bm,M,(0,.0055,.0212),(.0014,.008,.0005),0,4)
        for i in range(16): a=i*math.pi/8;box(bm,M@Matrix.Rotation(a,4,'Z'),(.0095,0,.014),(.0012,.0018,.010),0,6)
    if ty=="SEL": cyl(bm,M,(0,0,.003),.0115,.006,24,2,.001);box(bm,M,(0,0,.011),(.006,.024,.012),.002,2);box(bm,M,(0,.009,.0173),(.0014,.006,.0005),0,4)
    if ty=="TOG": cyl(bm,M,(0,0,.008),.0022,.016,12,3,0,.0032);cyl(bm,M,(0,0,.0175),.0036,.005,12,3,.0014)
    if ty=="GARDE": box(bm,M,(0,-.011,.012),(.017,.022,.018),.002,8)
    m=D.meshes.new(n);fin(m,bm);return m
DEG={"ROT":270,"GROS":270,"SEL":90,"TOG":36,"GARDE":-95}
def bt(ty,fr,x,y,nom,pos=2):
    M=FR[fr];p=M@Vector((x,y,0));n=(M.to_3x3()@Vector((0,0,1))).normalized();h=(M.to_3x3()@Vector((-1,0,0))).normalized();CPT[0]+=1
    k={"clic":"PTR_"+nom,"arg":CPT[0],"cmd":"clic","pos":pos,"genre":ty}
    if ty in("PB","KORRY","TCH"): k["glisse"]=[float(v) for v in -n*.0025]
    else: k["axe"]=[float(v) for v in(n if ty in("ROT","GROS","SEL") else h)];k["deg"]=float(DEG[ty])
    return obj("CK_"+nom,mesh_bt(ty,fr),"CK_COMMANDES",p,**k)
P="PYLONE";M=FR[P]
bm=bmesh.new()
def plaque(x,y,w,h,mi=0,e=.004):
    box(bm,M,(x,y,e/2),(w-.0015,h-.0015,e),.0008,mi,1)
    for i in(-1,1):
        for j in(-1,1): cyl(bm,M,(x+i*(w/2-.006),y+j*(h/2-.006),e),.0030,.0012,12,3);box(bm,M@Matrix.Translation((x+i*(w/2-.006),y+j*(h/2-.006),e+.0007))@Matrix.Rotation(.6,4,'Z'),(0,0,0),(.0045,.0007,.0003),0,1)
# corps
t=bmesh.new();po=[(10.85,-.70),(10.85,-.342),(11.735,-.240),(11.905,-.050),(11.95,-.050),(11.95,-.70)]
A=[t.verts.new((x,-.242,z)) for x,z in po];B=[t.verts.new((x,.242,z)) for x,z in po];n=len(po);t.faces.new(A);t.faces.new(B)
for i in range(n): t.faces.new((A[i],A[(i+1)%n],B[(i+1)%n],B[i]))
bmesh.ops.bevel(t,geom=t.edges[:],offset=.010,segments=2,affect='EDGES');add(bm,t,Matrix(),0)
# jonc clair le long des bords
for s in(-1,1):
    pt=[(10.852,-.338),(11.735,-.236),(11.900,-.050)]
    for (x0,z0),(x1,z1) in zip(pt,pt[1:]):
        d=Vector((x1-x0,0,z1-z0));box(bm,Matrix.Translation((( x0+x1)/2,s*.243,(z0+z1)/2))@d.to_track_quat('X','Z').to_matrix().to_4x4(),(0,0,0),(d.length+.012,.020,.022),.007,7,3)
Y0=0
for s,c in((-1,"G"),(1,"D")):
    x=s*.158;plaque(x,.372,.148,.105);box(bm,M,(x,.417,.005),(.110,.006,.003),.001,11)
    k=0
    for j in range(5):
        for i in range(10): k+=1;bt("TCH",P,x-.0585+i*.013,.400-j*.0135,"CLAVIER_%s_%02d"%(c,k))
    # commande de curseur
    plaque(x,.236,.148,.160);sph(bm,M,(x+s*.004,.232,.006),.036,2,(1,1.25,.75),28);cyl(bm,M,(x,.232,.005),.048,.006,32,6,.002)
    box(bm,M@Matrix.Translation((x-s*.004,.282,.016))@Matrix.Rotation(-.35,4,'X'),(0,0,0),(.050,.030,.024),.008,2,3)
    for i,nm in enumerate(("MENU","ECRAN","RETOUR","VALIDE")): bt("PB",P,x-.054+i*.036,.172,"CURSEUR_%s_%s"%(c,nm))
    # audio
    plaque(x,.108,.148,.088);k=0
    for j in range(3):
        for i in range(7): k+=1;bt("PB",P,x-.054+i*.018,.132-j*.024,"AUDIO_%s_%02d"%(c,k))
plaque(0,.372,.158,.105)
for i,nm in enumerate(("REV_ECRAN_G","REV_ECRAN_D","REV_ADC","REV_IRS")): bt("KORRY",P,-.054+i*.036,.398,nm)
bt("SEL",P,-.038,.350,"REV_EICAS",3);bt("SEL",P,.038,.350,"REV_MFD",3)
# bloc manettes
plaque(0,.180,.158,.272);
for x,y,h in((-.020,.200,.185),(.030,.200,.185),(-.062,.195,.160)): box(bm,M,(x,y,.0045),(.013,h,.002),.0008,1)
for i,nm in enumerate(("MOTEUR_G_MARCHE","MOTEUR_D_MARCHE")): bt("TOG",P,-.020+i*.050,.068,nm);cyl(bm,M,(-.020+i*.050,.068,.005),.0065,.004,6,3)
# trims, eclairages
plaque(-.158,.010,.148,.100);plaque(.158,.010,.148,.100)
for i,nm in enumerate(("TRIM_AILERON","TRIM_STAB","TRIM_STAB_SECOURS")): bt("TOG",P,-.205+i*.047,.034,nm,3);cyl(bm,M,(-.205+i*.047,.034,.005),.0065,.004,6,3)
bt("GROS",P,-.195,-.012,"TRIM_DIRECTION",10);bt("GROS",P,-.120,-.012,"RADAR_METEO_SITE",10)
for i,nm in enumerate(("RADAR_METEO_GAIN","RADAR_METEO_MODE","TCAS","ECLAIRAGE_PYLONE","ECLAIRAGE_DOME","CHAUFFAGE_POSTE")): bt("ROT",P,.112+(i%3)*.046,.034-(i//3)*.046,nm,10)
plaque(-.158,-.098,.148,.112);plaque(.158,-.098,.148,.112);k=0
for j in range(4):
    for i in range(8): k+=1;bt("TCH",P,-.2145+i*.0162,-.062-j*.024,"SYSTEME_%02d"%k)
for i,nm in enumerate(("SEAT_G","SATCOM_VOL","CABINE_VOL")): bt("ROT",P,.112+i*.046,-.072,nm,10)
for i,nm in enumerate(("APPEL_CABINE","APPEL_MISSION","ENREGISTREUR")): bt("KORRY",P,.112+i*.046,-.122,nm)
# frein de parc, volets
plaque(0,-.045,.158,.175);box(bm,M,(-.030,-.040,.0045),(.070,.140,.002),.003,1);box(bm,M,(.052,-.040,.0045),(.013,.130,.002),.0008,1)
for i in range(4): box(bm,M,(.070,.018-i*.038,.0045),(.012,.0015,.0008),0,4)
plaque(0,-.185,.158,.100);bt("SEL",P,-.040,-.165,"STAB_CANAL",3);bt("SEL",P,.040,-.165,"NOSE_STEER",2);bt("GARDE",P,-.040,-.200,"STAB_COUPURE_G");bt("GARDE",P,.040,-.200,"STAB_COUPURE_D")
plaque(-.158,-.205,.148,.095);plaque(.158,-.205,.148,.095)
for i,nm in enumerate(("RAT","GENERATEUR_SECOURS","HYDRAULIQUE_SECOURS")): bt("KORRY",P,-.205+i*.047,-.205,nm)
for i,nm in enumerate(("ACARS","IMPRIMANTE","LIAISON_DONNEES")): bt("PB",P,.112+i*.046,-.205,nm)
plaque(0,-.330,.464,.145);box(bm,M,(0,-.325,.006),(.30,.10,.008),.004,6);box(bm,M,(0,-.285,.011),(.09,.010,.006),.002,3)
m=D.meshes.new("PYLONE_CENTRAL");fin(m,bm);obj("PYLONE_CENTRAL",m,"CK_PYLONE")
# leviers : pivot sous la surface
Y=[0.,1.,0.]
def levier(nom,x,y,prof,inc,forme,**k):
    piv=M@Vector((x,y,-prof));R=Matrix.Rotation(math.radians(inc),4,'Y')@M.to_3x3().to_4x4();bm=bmesh.new()
    if forme=="GAZ":
        box(bm,R,(0,0,(prof+.05)/2),(.009,.022,prof+.05),.002,3);s=1 if x>0 else -1
        cyl(bm,R,(s*.004,0,prof+.058),.0125,.046,24,4,.003,None,(1,0,0));box(bm,R,(s*.018,-.010,prof+.052),(.010,.008,.010),.002,8)
    if forme=="INV": box(bm,R,(0,.020,prof+.030),(.006,.010,.055),.002,3);cyl(bm,R,(0,.024,prof+.058),.007,.030,16,2,.002,None,(1,0,0))
    if forme=="SPOILER": box(bm,R,(0,0,(prof+.05)/2),(.007,.014,prof+.05),.002,2);cyl(bm,R,(0,0,prof+.062),.011,.030,20,3,.004)
    if forme=="VOLET": box(bm,R,(0,0,(prof+.03)/2),(.007,.014,prof+.03),.002,3);box(bm,R,(-.004,0,prof+.040),(.040,.016,.020),.005,4,3)
    if forme=="FREIN": cyl(bm,R,(0,0,(prof+.03)/2),.007,prof+.03,16,3);box(bm,R,(0,0,prof+.040),(.026,.085,.024),.009,2,4)
    m=D.meshes.new(nom);fin(m,bm);CPT[0]+=1;return obj("CK_"+nom,m,"CK_COMMANDES",piv,clic="PTR_"+nom,arg=CPT[0],genre="LEVIER",**k)
for x,c in((-.020,"G"),(.030,"D")):
    a=levier("MANETTE_GAZ_"+c,x,.200,.10,-30,"GAZ",cmd="gaz",axe=Y,deg=60.,pos=10);b=levier("INVERSEUR_"+c,x,.200,.10,-30,"INV",cmd="inverseurs",axe=Y,deg=-40.,pos=2);b.parent=a;b.location=(0,0,0)
levier("LEVIER_SPOILERS",-.062,.195,.09,30,"SPOILER",cmd="spoilers",axe=Y,deg=-60.,pos=5)
levier("LEVIER_VOLETS",.052,-.040,.09,26,"VOLET",cmd="volets",axe=Y,deg=-52.,pos=4)
levier("FREIN_PARC",-.030,-.040,.01,0,"FREIN",cmd="clic",axe=[float(v) for v in M.to_3x3()@Vector((0,0,1))],deg=90.,pos=2)
# reprise des comblements lateraux
me=O["DESSOUS_PLANCHE"].data;bm=bmesh.new();bm.from_mesh(me);vu=set()
for v0 in list(bm.verts):
    if v0 in vu: continue
    L=[v0];vu.add(v0);C=[]
    while L:
        v=L.pop();C.append(v)
        for e in v.link_edges:
            w=e.other_vert(v)
            if w not in vu: vu.add(w);L.append(w)
    c=sum((v.co for v in C),Vector())/len(C)
    if .60<abs(c.y)<.9 and c.x<11.96:
        s=1 if c.y>0 else -1;a=36 if abs(c.y)<.75 else 74;bmesh.ops.rotate(bm,verts=C,cent=c,matrix=Matrix.Rotation(math.radians(s*a),3,'Z'))
bm.to_mesh(me);bm.free();me.update()
print("arg max",CPT[0]);bpy.context.view_layer.update();O["I_poste"].location=(10.95,0,.70);O["I_poste"].rotation_quaternion=(Vector((11.75,0,-.10))-Vector((10.95,0,.70))).to_track_quat('-Z','Y');bpy.ops.wm.save_mainfile()

