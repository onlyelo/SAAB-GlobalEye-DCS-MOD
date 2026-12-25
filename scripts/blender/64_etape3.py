# etape 3, 2026-12-24T10:48:12.442Z

import bpy,bmesh,math
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
for l in "GD":
    O["CK_COLONNE_"+l]["deg"]=-9.;O["CK_VOLANT_"+l]["deg"]=-70.
    for c,q in(("G",1),("D",-1)): O["CK_PALONNIER_%s_%s"%(l,c)]["glisse"]=[q*.055,0.,0.]
    m=O["REPOSE_PIEDS_"+l].data
    for p in m.polygons:
        if p.material_index==14: p.material_index=6
print("roue avant",list(O["DIRECTION_AV"]["axe"]),O["DIRECTION_AV"]["deg"])
O["CK_VOLANT_ROUE_AVANT"]["deg"]=math.copysign(75.,O["DIRECTION_AV"]["axe"][2]*O["DIRECTION_AV"]["deg"])
MATS=["INT_PANNEAU","INT_NOIR","INT_BOUTON","INT_METAL","INT_GRAVURE","INT_ECRAN","INT_PLASTIQUE","INT_CUIR_CLAIR","INT_ROUGE","INT_JAUNE","INT_PAROI_GRIS","INT_VERT","INT_VERRE","INT_LUMIERE"]
def add(bm,t,M,mi):
    for f in t.faces: f.material_index=mi
    bmesh.ops.transform(t,matrix=M,verts=t.verts);bmesh.ops.recalc_face_normals(t,faces=t.faces);m=D.meshes.new("_t");t.to_mesh(m);t.free();bm.from_mesh(m);D.meshes.remove(m)
I=Matrix()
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
P="PLAFOND";FR={P:rep((11.515,0,.9375),-70.4)};CPT=[1700]
def mesh_bt(ty,fr):
    n="BT_%s_%s"%(ty,fr);m=D.meshes.get(n)
    if m: return m
    M=FR[fr].to_3x3().to_4x4()@Matrix.Rotation(math.pi,4,'Z');bm=bmesh.new()
    if ty=="PB": box(bm,M,(0,0,.003),(.0125,.0105,.008),.0012,2);box(bm,M,(0,.0022,.0071),(.006,.0012,.0004),0,4)
    if ty=="KORRY": box(bm,M,(0,0,.003),(.0175,.0175,.009),.0014,2);box(bm,M,(0,-.004,.0076),(.010,.003,.0004),0,11);box(bm,M,(0,.004,.0076),(.010,.0014,.0004),0,4)
    if ty=="ROT":
        cyl(bm,M,(0,0,.002),.0095,.004,24,2,.0008);cyl(bm,M,(0,0,.010),.0074,.014,24,2,.0014)
        for i in range(12): a=i*math.pi/6;box(bm,M@Matrix.Rotation(a,4,'Z'),(.0074,0,.0095),(.0012,.0016,.010),0,6)
        box(bm,M,(0,.0042,.0172),(.0012,.006,.0005),0,4)
    if ty=="SEL": cyl(bm,M,(0,0,.003),.0135,.006,24,2,.001);box(bm,M,(0,0,.012),(.007,.028,.014),.002,2);box(bm,M,(0,.0105,.0193),(.0014,.007,.0005),0,4)
    if ty=="TOG": cyl(bm,M,(0,0,.008),.0022,.016,12,3,0,.0032);cyl(bm,M,(0,0,.0175),.0036,.005,12,3,.0014)
    if ty=="FEU": box(bm,M,(0,0,.005),(.030,.022,.012),.002,8);box(bm,M,(0,0,.0113),(.016,.003,.0004),0,4)
    if ty=="GARDE": box(bm,M,(0,-.011,.012),(.017,.022,.018),.002,8)
    m=D.meshes.new(n);fin(m,bm);return m
DEG={"ROT":270,"SEL":90,"TOG":36,"GARDE":-95}
def bt(ty,fr,x,y,nom,pos=2):
    M=FR[fr];p=M@Vector((x,y,0));n=(M.to_3x3()@Vector((0,0,1))).normalized();h=(M.to_3x3()@Vector((-1,0,0))).normalized();CPT[0]+=1
    k={"clic":"PTR_"+nom,"arg":CPT[0],"cmd":"clic","pos":pos,"genre":ty}
    if ty in("PB","KORRY","FEU"): k["glisse"]=[float(v) for v in -n*.0025]
    else: k["axe"]=[float(v) for v in(n if ty in("ROT","SEL") else h)];k["deg"]=float(DEG[ty])
    return obj("CK_"+nom,mesh_bt(ty,fr),"CK_COMMANDES",p,**k)
M=FR[P];bm=bmesh.new()
box(bm,M,(0,0,-.032),(.60,.90,.060),.012,0,3)
def plaque(x,y,w,h):
    box(bm,M,(x,y,.002),(w-.0015,h-.0015,.004),.0008,0,1)
    for i in(-1,1):
        for j in(-1,1): cyl(bm,M,(x+i*(w/2-.006),y+j*(h/2-.006),.004),.0030,.0012,12,3)
R=[(-.390,.080),(-.292,.112),(-.170,.128),(-.034,.140),(.108,.140),(.250,.140),(.380,.116)]
T={(0,0):("TOG","FEU_NAV FEU_BALISE FEU_ECLAT FEU_AILE",4),(1,0):("TOG","PHARE_G PHARE_NEZ PHARE_D",3),(2,0):("TOG","PHARE_ROULAGE FEU_DERIVE ESSUIE_GLACE_G",3),(3,0):("TOG","ESSUIE_GLACE_D SIGNE_CEINTURE SIGNE_FUMEE ISSUES_SECOURS",4),
(0,1):("KORRY","DEGIVRAGE_AILES DEGIVRAGE_CAPOT_G DEGIVRAGE_CAPOT_D DEGIVRAGE_PB_G DEGIVRAGE_PB_D DEGIVRAGE_SONDES",3),(1,1):("PB","ESSAI_FEU ESSAI_DECROCHAGE ESSAI_ALARMES ESSAI_FUITE ESSAI_LAMPES ESSAI_GPWS",3),(2,1):("KORRY","GPWS_TERRAIN GPWS_VOLETS GPWS_PENTE ELT CVR_ESSAI CVR_EFFACER",3),(3,1):("KORRY","SERVITUDE_EXT_AC SERVITUDE_EXT_DC BATTERIE_AV BATTERIE_AR BUS_LIAISON BUS_SECOURS",3),
(0,2):("SEL","DEGIVRAGE_SOURCE DEGIVRAGE_MODE",2),(1,2):("SEL","AIR_MOTEUR_G AIR_APU AIR_MOTEUR_D",3),(2,2):("SEL","POMPE_CARB_G TRANSFERT_CARB POMPE_CARB_D",3),(3,2):("KORRY","GENERATEUR_1 GENERATEUR_2 GENERATEUR_3 GENERATEUR_4 GENERATEUR_APU DELESTAGE",3),
(0,3):("KORRY","OXYGENE_EQUIPAGE OXYGENE_PASSAGERS MASQUES RADIO_SECOURS",2),(1,3):("SEL","CONDITIONNEMENT_G INTERCOMMUNICATION CONDITIONNEMENT_D",3),(2,3):("SEL","POMPE_HYD_1B POMPE_HYD_2B POMPE_HYD_3A POMPE_HYD_3B",2),(3,3):("ROT","TEMP_POSTE TEMP_REPOS TEMP_MISSION TEMP_ARRIERE",2),
(0,4):("ROT","ECLAIRAGE_PLAFOND ECLAIRAGE_LISEUSE_G ECLAIRAGE_LISEUSE_D ECLAIRAGE_BANDEAU",2),(1,4):("KORRY","DEMARRAGE_G DEMARRAGE_D ALLUMAGE VENTILATION_MOTEUR",2),(2,4):("SEL","APU_MARCHE PRESSURISATION_MODE",2),(3,4):("TOG","PRESSURISATION_SECOURS PRESSURISATION_MANUEL VANNE_1 VANNE_2",4),
(1,5):("FEU","EXTINCTEUR_MOTEUR_G EXTINCTEUR_MOTEUR_D EXTINCTEUR_APU EXTINCTEUR_BOUTEILLE",2),(2,5):("KORRY","RADAR_MISSION OPTRONIQUE_MISSION LIAISON_16 AUTOPROTECTION SERVITUDE_MISSION REFROIDISSEMENT_MISSION",3),
(0,6):("PB","CALAGE_IRS_1 CALAGE_IRS_2 CALAGE_IRS_3",3),(1,6):("GARDE","LARGAGE_CARB HYD_COUPURE",2),(2,6):("GARDE","MASQUES_LARGAGE BALISE_SECOURS",2),(3,6):("PB","PORTE_POSTE_VERROU PORTE_POSTE_APPEL DISJONCTEURS",3)}
for c in range(4):
    x0=-.2175+c*.145
    for r,(y,h) in enumerate(R):
        plaque(x0,y,.145,h)
        if (c,r) in T:
            ty,L,nc=T[(c,r)];L=L.split();nl=(len(L)+nc-1)//nc
            for i,nm in enumerate(L):
                a,b=i%nc,i//nc;bt(ty,P,x0+(a-(nc-1)/2)*(.108/max(1,nc-1) if nc>2 else .058),y+(b-(nl-1)/2)*.046,nm,3 if ty=="SEL" else(10 if ty=="ROT" else 2))
                if ty=="TOG": cyl(bm,M,(x0+(a-(nc-1)/2)*(.108/max(1,nc-1)),y+(b-(nl-1)/2)*.046,.005),.0065,.004,6,3)
        else:
            cyl(bm,M,(x0,y,.010),.052,.014,40,3,.004);cyl(bm,M,(x0,y,.0165),.040,.004,36,1,.001);cyl(bm,M,(x0,y,.020),.016,.006,24,3,.002)
            for i in range(6): box(bm,M@Matrix.Translation((x0,y,.0185))@Matrix.Rotation(i*math.pi/6,4,'Z'),(0,0,0),(.076,.0025,.002),0,6)
# bord avant et liseuses
box(bm,M,(0,-.452,-.010),(.60,.022,.040),.008,1,3)
for s in(-1,1):
    cyl(bm,M,(s*.095,-.440,.014),.016,.026,24,3,.003);cyl(bm,M,(s*.095,-.440,.0275),.011,.003,20,13);box(bm,M,(s*.301,0,-.020),(.018,.90,.046),.006,7,3)
m=D.meshes.new("PANNEAU_SUPERIEUR");fin(m,bm);obj("PANNEAU_SUPERIEUR",m,"CK_PLAFOND")
# viseur tete haute, cote gauche
def ecr(nom,F,w,h,z,mat,col,**k):
    t=bmesh.new();uv=t.loops.layers.uv.new("UVMap");n=8;G=[[t.verts.new(F@Vector((w*(i/n-.5),h*(j-.5),z-.018*(2*i/n-1)**2*(1 if mat=="INT_VERRE" else 0)))) for i in range(n+1)] for j in range(2)]
    for i in range(n):
        f=t.faces.new((G[0][i],G[0][i+1],G[1][i+1],G[1][i]));f.smooth=True
        for l,q in zip(f.loops,((i/n,0),((i+1)/n,0),((i+1)/n,1),(i/n,1))): l[uv].uv=q
    c=k["org"] if "org" in k else F@Vector((0,0,z));bmesh.ops.translate(t,verts=t.verts,vec=-Vector(c));m=D.meshes.new(nom);t.to_mesh(m);t.free();m.materials.append(D.materials[mat]);CPT[0]+=1;return obj(nom,m,col,c,arg=CPT[0],genre="ECRAN")
yp=.53;piv=(11.47,yp,.865);F=rep((11.415,yp,.625),18)
bm=bmesh.new()
for s in(-1,1): box(bm,F,(s*.108,.035,-.006),(.007,.21,.012),.002,1);cyl(bm,I,(11.47,yp+s*.085,.865),.012,.03,16,1,.002,None,(0,1,0))
box(bm,F,(0,.135,-.004),(.222,.018,.016),.004,1);box(bm,Matrix.Translation((11.468,yp,.808))@Matrix.Rotation(-.12,4,'Y'),(0,0,0),(.014,.10,.12),.004,1);box(bm,F,(0,-.069,-.008),(.21,.005,.010),.002,1)
bmesh.ops.translate(bm,verts=bm.verts,vec=-Vector(piv));m=D.meshes.new("CK_VISEUR_BRAS");fin(m,bm);CPT[0]+=1
b=obj("CK_VISEUR_BRAS",m,"CK_PLAFOND",piv,clic="PTR_VISEUR",cmd="clic",arg=CPT[0],pos=2,genre="LEVIER",axe=[0.,1.,0.],deg=78.)
g=ecr("VERRE_VISEUR",F,.206,.150,.004,"INT_VERRE","CK_ECRANS",org=piv);g.parent=b;g.location=(0,0,0)
bm=bmesh.new();box(bm,Matrix.Translation((11.17,yp,.925))@Matrix.Rotation(.10,4,'Y'),(0,0,0),(.36,.19,.10),.028,1,4);box(bm,Matrix.Translation((11.352,yp,.900))@Matrix.Rotation(.10,4,'Y'),(0,0,0),(.012,.11,.05),.004,5);box(bm,I,(11.47,yp,.895),(.06,.16,.05),.010,1);box(bm,I,(11.41,yp,.92),(.14,.10,.04),.008,1)
m=D.meshes.new("PROJECTEUR_VISEUR");fin(m,bm);obj("PROJECTEUR_VISEUR",m,"CK_PLAFOND")
# rebords des vitres laterales, pare-soleil, poignees, tablettes
ref=O["REF_FUSELAGE_LISSE"];tr=BVHTree.FromPolygons([ref.matrix_world@v.co for v in ref.data.vertices],[p.vertices for p in ref.data.polygons])
def hw(x,z): h=tr.ray_cast(Vector((x,0,z)),Vector((0,1,0)));return h[3] if h[0] else 0
for s,l in((1,"G"),(-1,"D")):
    bm=bmesh.new();S=[]
    for i in range(15):
        x=11.60-i*.092;w=hw(x,.385)-.040;u=min(1,i/4);d=.13-.045*u;z=.382-.010*u
        S.append([bm.verts.new((x,s*yy,zz)) for yy,zz in((w,z+.003),(w-d+.014,z),(w-d+.003,z-.004),(w-d,z-.014),(w-d+.004,z-.060-.03*(1-u)),(w-d+.03,z-.075-.03*(1-u)),(w+.015,z-.080-.03*(1-u)))])
    for a,c in zip(S,S[1:]):
        for j in range(6): bm.faces.new((a[j],a[j+1],c[j+1],c[j])).material_index=1
    bm.faces.new(S[0]).material_index=1;bm.faces.new(S[-1]).material_index=1
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);m=D.meshes.new("REBORD_VITRE_"+l);fin(m,bm);obj("REBORD_VITRE_"+l,m,"CK_STRUCTURE")
    def surf(x,y,dep):
        h=tr.ray_cast(Vector((x,y,0)),Vector((0,0,1)));n=h[1];n=n if n.z>0 else -n;Y=Vector((0,1,0));Y=(Y-n*Y.dot(n)).normalized();X=Y.cross(-n);return Matrix((X,Y,-n)).transposed().to_4x4(),h[0]-n*dep
    q,p=surf(11.36,s*.60,.085);bm=bmesh.new();box(bm,Matrix.Translation(p)@q,(0,0,0),(.13,.32,.012),.005,1,3);cyl(bm,Matrix.Translation(p)@q,(.070,0,0),.006,.34,12,3,0,None,(0,1,0))
    c=(Matrix.Translation(p)@q)@Vector((.070,0,0));bmesh.ops.translate(bm,verts=bm.verts,vec=-c);m=D.meshes.new("CK_PARE_SOLEIL_"+l);fin(m,bm);CPT[0]+=1;ax=q.to_3x3()@Vector((0,1,0));obj("CK_PARE_SOLEIL_"+l,m,"CK_PLAFOND",c,clic="PTR_PARE_SOLEIL_"+l,cmd="clic",pos=2,genre="LEVIER",arg=CPT[0],axe=[float(v) for v in ax],deg=95.)
    F=rep((11.40,s*.985,.175),14,s*62);bm=bmesh.new();box(bm,F,(0,0,-.008),(.262,.200,.014),.005,1,3);cyl(bm,I,(11.42,s*1.01,.05),.010,.20,14,3);cyl(bm,I,(11.42,s*1.01,-.030),.030,.014,20,1,.003);m=D.meshes.new("TABLETTE_"+l);fin(m,bm);obj("TABLETTE_"+l,m,"CK_PLANCHE");ecr("ECRAN_TABLETTE_"+l,F,.236,.174,.0002,"INT_ECRAN","CK_ECRANS")
    h=hw(11.56,.60)-.075;bm=bmesh.new();box(bm,Matrix.Translation((11.585,s*(h-.0),.60))@Matrix.Rotation(-s*.35,4,'X')@Matrix.Rotation(-s*.5,4,'Z'),(0,0,0),(.022,.020,.15),.009,1,3);m=D.meshes.new("POIGNEE_"+l);fin(m,bm);obj("POIGNEE_"+l,m,"CK_STRUCTURE")
bm=bmesh.new();box(bm,I,(12.33,0,.585),(.02,.075,.012),.003,1)
for i,mi in((-1,8),(0,4),(1,8)): cyl(bm,I,(12.318,i*.026,.588),.006,.006,14,mi,.0015,None,(1,0,0))
m=D.meshes.new("REPERE_OEIL");fin(m,bm);obj("REPERE_OEIL",m,"CK_STRUCTURE")
print("arg",CPT[0],"clics",sum("clic" in o for o in D.collections["COCKPIT_0"].all_objects));bpy.context.view_layer.update()
c=O["I_poste"];c.location=(10.36,0,.62);c.rotation_quaternion=(Vector((11.9,0,.42))-c.location).to_track_quat('-Z','Y');c.data.lens=16;bpy.ops.wm.save_mainfile()

