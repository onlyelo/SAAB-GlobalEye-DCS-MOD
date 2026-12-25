# etape 3, 2026-12-24T10:49:58.196Z

import bpy,bmesh,math
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
MATS=["INT_PANNEAU","INT_NOIR","INT_BOUTON","INT_METAL","INT_GRAVURE","INT_ECRAN","INT_PLASTIQUE","INT_CUIR_CLAIR","INT_ROUGE","INT_JAUNE","INT_PAROI_GRIS","INT_VERT","INT_CUIR","INT_MOQUETTE","INT_ALU","INT_TABLE","INT_LUMIERE","INT_PAROI"]
I=Matrix()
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
def pw(v,e): return math.copysign(abs(v)**e,v)
def cous(bm,M,c,d,e=.32,mi=12,tz=0,nu=24,nv=14):
    t=bmesh.new();R=[]
    for j in range(1,nv):
        a=-math.pi/2+math.pi*j/nv;r=[]
        for i in range(nu):
            u=2*math.pi*i/nu;z=pw(math.sin(a),e);k=1-tz*(z+1)/2;r.append(t.verts.new((d[0]/2*pw(math.cos(a),e)*pw(math.cos(u),e),d[1]/2*k*pw(math.cos(a),e)*pw(math.sin(u),e),d[2]/2*z)))
        R.append(r)
    for p,q in zip(R,R[1:]):
        for i in range(nu): t.faces.new((p[i],p[(i+1)%nu],q[(i+1)%nu],q[i]))
    t.faces.new(R[0]);t.faces.new(R[-1]);add(bm,t,M@Matrix.Translation(c),mi)
def prof(bm,po,x0,x1,mi,b=0):
    t=bmesh.new();A=[t.verts.new((x0,y,z)) for y,z in po];B=[t.verts.new((x1,y,z)) for y,z in po];n=len(po);t.faces.new(A);t.faces.new(B)
    for i in range(n): t.faces.new((A[i],A[(i+1)%n],B[(i+1)%n],B[i]))
    if b: bmesh.ops.bevel(t,geom=t.edges[:],offset=b,segments=2,affect='EDGES')
    add(bm,t,I,mi)
def mk(nom,bm,ang=36):
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(nom);bm.to_mesh(m);bm.free()
    for q in MATS: m.materials.append(D.materials[q])
    return m
def obj(nom,m,col,loc=(0,0,0),**k):
    o=O.get(nom)
    if not o: o=D.objects.new(nom,m);D.collections[col].objects.link(o)
    o.data=m;o.location=loc
    for q in k: o[q]=k[q]
    return o
def cadreM(o,n):
    n=Vector(n).normalized();X=Vector((1,0,0));Y=n.cross(X);return Matrix.Translation(o)@Matrix((X,Y,n)).transposed().to_4x4()
def ecr(F,w,h,z,c):
    t=bmesh.new();uv=t.loops.layers.uv.new("UVMap");f=t.faces.new([t.verts.new(F@Vector((i*w/2,j*h/2,z))-Vector(c)) for i,j in((-1,-1),(1,-1),(1,1),(-1,1))])
    for l,q in zip(f.loops,((0,0),(1,0),(1,1),(0,1))): l[uv].uv=q
    m=D.meshes.new("ECRAN_OP");t.to_mesh(m);t.free();m.materials.append(D.materials["INT_ECRAN"]);return m
# --- console type, en local (x centre = 0)
S=cadreM((0,.895,.255),(0,-.49,.07));C=cadreM((0,.780,-.0625),(0,-.135,.12))
bm=bmesh.new()
po=[(.50,-.130),(.722,-.130),(.838,0),(.860,.010),(.930,.500),(1.075,.500),(1.165,.25),(1.185,.0),(1.165,-.20),(1.08,-.235),(.50,-.165)]
for s in(-1,1): prof(bm,po,s*.505-.012,s*.505+.012,15,.004)
prof(bm,[(.505,-.133),(.722,-.133),(.838,-.003),(.863,.008),(.932,.497),(1.07,.497),(1.16,.25),(1.18,.0),(1.16,-.20),(1.08,-.23),(.505,-.162)],-.494,.494,15)
# ecran : cadre et poignees
W,H=.640,.420;xe=-.075
for i in(-1,1): box(bm,S,(xe+i*(W/2+.016),0,.022),(.032,H+.064,.044),.005,1);box(bm,S,(xe,i*(H/2+.016),.022),(W+.002,.032,.044),.005,1)
box(bm,S,(xe,0,.012),(W,H,.02),0,1)
for i in(-1,1):
    x=xe+i*(W/2+.018)
    for j in(-1,1): box(bm,S,(x,j*.062,.060),(.012,.014,.036),.003,1)
    box(bm,S,(x,0,.078),(.013,.138,.012),.004,1,3)
# panneau vertical a droite de l'ecran
def plaque(F,x,y,w,h,mi=0):
    box(bm,F,(x,y,.003),(w,h,.006),.001,mi,1)
    for i in(-1,1):
        for j in(-1,1): cyl(bm,F,(x+i*(w/2-.007),y+j*(h/2-.007),.0065),.0032,.0016,10,3)
def touche(F,x,y,d=.012,mi=2): box(bm,F,(x,y,.009),(d,d*.8,.008),.001,mi,1)
def rota(F,x,y,r=.009): cyl(bm,F,(x,y,.008),r*1.3,.004,20,2);cyl(bm,F,(x,y,.016),r,.016,20,2,.0015);box(bm,F,(x,y+r*.5,.0243),(.0015,r*.8,.0006),0,4)
plaque(S,.390,.120,.150,.215,10);plaque(S,.390,-.105,.150,.215,0)
cyl(bm,S,(.36,.17,.012),.014,.012,20,1,.002);cyl(bm,S,(.42,.17,.012),.014,.012,20,1,.002);box(bm,S,(.39,.095,.008),(.10,.045,.006),.001,1);rota(S,.36,.045);rota(S,.42,.045)
for i in range(7): box(bm,S,(.390,-.035-i*.022,.0065),(.11,.007,.002),0,1)
# panneaux inclines : deux radios, liseuse de badge, boutons
for x,w in((-.385,.175),(-.215,.140)):
    plaque(C,x,0,w,.150);box(bm,C,(x,.018,.007),(w*.60,.082,.006),.0015,1);box(bm,C,(x,.018,.0104),(w*.52,.068,.0008),0,5)
    for i in(-1,1): rota(C,x+i*(w/2-.017),-.050,.007);rota(C,x+i*(w/2-.017),.050,.005)
    for i in range(4): touche(C,x-.030+i*.020,-.046,.012)
plaque(C,.0,0,.24,.150,10);box(bm,C,(.02,.02,.007),(.12,.035,.003),.001,1);touche(C,-.09,.02,.018,9)
plaque(C,.230,0,.18,.150)
for j in range(3):
    for i in range(6): touche(C,.168+i*.025,.050-j*.024,.015,11 if (i+j)%5==0 else 2)
for i in range(3): rota(C,.18+i*.05,-.045,.008)
plaque(C,.405,0,.130,.150);cyl(bm,C,(.405,.01,.010),.040,.014,28,1,.003);box(bm,C,(.405,.01,.020),(.022,.050,.012),.004,1)
# pied en V, chemin de cables, repose-pieds
for s in(-1,1):
    box(bm,I,(s*.40,.62,-.185),(.05,.24,.03),.004,0)
    for y0,y1 in((.52,.70),(.94,.76)):
        a=Vector((s*.40,y0,-.19));b=Vector((s*.40,y1,-.855));d=b-a;box(bm,Matrix.Translation((a+b)/2)@d.to_track_quat('Z','Y').to_matrix().to_4x4(),(0,0,0),(.040,.040,d.length),.005,0)
    box(bm,I,(s*.40,.73,-.850),(.07,.32,.014),.003,3)
box(bm,I,(0,.86,-.30),(.78,.10,.08),.008,1);cyl(bm,I,(0,.66,-.70),.016,.80,16,3,0,None,(1,0,0));box(bm,I,(0,.88,-.52),(.36,.20,.24),.008,0)
for i in range(8): box(bm,I,(0,.778,-.43-i*.024),(.30,.004,.010),0,1)
mc=mk("CONSOLE",bm)
# tablette rabattable
bm=bmesh.new();box(bm,I,(0,-.085,-.015),(.96,.170,.022),.007,15,3);cyl(bm,I,(0,.002,-.018),.007,.90,12,3,0,None,(1,0,0));mt=mk("TABLETTE_OP",bm)
# clavier et souris
bm=bmesh.new();box(bm,I,(0,0,.008),(.36,.135,.014),.003,1)
for j in range(5):
    for i in range(16): box(bm,I,(-.165+i*.022,.048-j*.0225,.018),(.0185,.0190,.007),.0015,2,1)
box(bm,I,(-.01,-.0600,.018),(.14,.013,.006),.001,2,1);mk1=mk("CLAVIER_OP",bm)
bm=bmesh.new();cous(bm,I,(0,0,.016),(.060,.105,.034),.75,2,0,18,10);cyl(bm,I,(0,.026,.033),.006,.004,10,1,0,None,(1,0,0));ms=mk("SOURIS_OP",bm)
ce=S@Vector((xe,0,.0235));me=ecr(S@Matrix.Translation((xe,0,0)),W,H,.0235,ce)
# fauteuil operateur : avant = +x local puis tourne vers +y
R9=Matrix.Rotation(math.pi/2,4,'Z')
bm=bmesh.new();B=R9@Matrix.Translation((-.215,0,.02))@Matrix.Rotation(math.radians(-11),4,'Y')
cous(bm,R9,(.02,0,-.02),(.50,.47,.12),.30,12);cous(bm,R9,(.03,0,.025),(.45,.38,.07),.35,12)
cous(bm,B,(0,0,.33),(.115,.46,.60),.28,12,.10);cous(bm,B,(.035,0,.32),(.08,.33,.52),.32,12,.06);cous(bm,B,(-.045,0,.32),(.06,.44,.60),.20,1,.10);cous(bm,B,(.005,0,.735),(.115,.31,.19),.36,12)
for q in(1,-1): cyl(bm,B,(-.01,q*.07,.635),.007,.10,10,3)
cous(bm,R9,(.0,0,-.075),(.46,.44,.05),.22,1)
for q in(1,-1):
    cyl(bm,R9,(-.18,q*.262,.17),.026,.040,20,1,.004,None,(0,1,0));cous(bm,R9,(.02,q*.262,.185),(.36,.055,.045),.42,12,0,18,10);box(bm,R9,(-.17,q*.250,.04),(.045,.018,.24),.005,1)
box(bm,B,(.060,.10,.30),(.004,.045,.50),.001,6);cyl(bm,R9,(.02,0,.070),.024,.014,20,3,.003)
cyl(bm,I,(0,0,-.19),.055,.20,24,3,.004);cyl(bm,I,(0,0,-.30),.085,.07,28,1,.008)
mf=mk("FAUTEUIL_OP",bm)
bm=bmesh.new();box(bm,I,(0,0,-.355),(.34,.40,.045),.010,1,2)
for q in(1,-1): box(bm,I,(q*.13,0,-.386),(.028,.62,.012),.003,14);box(bm,I,(q*.13,.17,-.355),(.05,.07,.055),.008,1);box(bm,I,(q*.13,-.17,-.355),(.05,.07,.055),.008,1)
mb=mk("SOCLE_FAUTEUIL_OP",bm)
A=2000
for i,x in enumerate((4.25,3.20,2.15,1.10,.05)):
    n=i+1;obj("CONSOLE_%d"%n,mc,"CB_CONSOLES",(x,0,0));obj("ECRAN_OP_%d"%n,me,"CB_CONSOLES",(x+ce.x,ce.y,ce.z),arg=A+n,genre="ECRAN")
    obj("CB_TABLETTE_%d"%n,mt,"CB_CONSOLES",(x,.496,-.128),axe=[1.,0.,0.],deg=88.,cmd="clic",clic="PTR_TABLETTE_%d"%n,arg=A+10+n,pos=2,genre="LEVIER")
    obj("CLAVIER_%d"%n,mk1,"CB_CONSOLES",(x-.06,.62,-.128));obj("SOURIS_%d"%n,ms,"CB_CONSOLES",(x+.23,.61,-.129))
    obj("SOCLE_OP_%d"%n,mb,"CB_CONSOLES",(x-.03,.03,-.466));obj("CB_FAUTEUIL_%d"%n,mf,"CB_CONSOLES",(x-.03,.03,-.416),axe=[0.,0.,1.],deg=-75.,cmd="clic",clic="PTR_FAUTEUIL_%d"%n,arg=A+20+n,pos=2,genre="LEVIER")
# --- armoires d'equipement
HW=[(-.74,1.0),(-.6,1.09),(-.3,1.21),(0,1.24),(.3,1.21),(.6,1.09),(.8,.95),(.93,.82)]
for s,l in((1,"G"),(-1,"D")):
    bm=bmesh.new();prof(bm,[(s*.47,-.74),(s*.47,.93)]+[(s*(y-.03),z) for z,y in reversed(HW)],-4.50,-.72,10)
    F=Matrix.Translation((0,s*.47,0))@Matrix(((-s,0,0),(0,0,-s),(0,1,0))).to_4x4()   # X local = droite vue du couloir, Y = haut, Z = vers couloir
    for b in range(6):
        xb=-s*(-1.035-b*.63)
        for i in(-1,1): box(bm,F,(xb+i*.305,.095,.010),(.020,1.66,.020),.002,3)
        if b in(1,4):
            box(bm,F,(xb,.095,.008),(.585,1.62,.016),.004,17);box(bm,F,(xb+.24,.05,.022),(.018,.12,.018),.004,3)
            for i in range(12): box(bm,F,(xb,-.62+i*.022,.0165),(.42,.010,.003),0,1)
            box(bm,F,(xb,.74,.0165),(.20,.06,.002),0,9)
            continue
        y=-.70;k=0
        while y<.84:
            h=(.178,.133,.222,.089)[(k+b*2+(s>0))%4];h=min(h,.90-y);ty=(k*3+b+(s>0))%4
            box(bm,F,(xb,y+h/2,.010),(.580,h-.004,.020),.002,(0,1,10,0)[ty])
            for i in(-1,1): 
                box(bm,F,(xb+i*.265,y+h/2,.040),(.010,min(.07,h*.6),.008),.002,3)
                for j in(-1,1): box(bm,F,(xb+i*.265,y+h/2+j*min(.03,h*.25),.030),(.010,.008,.022),.001,3)
            if ty==0:
                for i in range(5): box(bm,F,(xb-.20+i*.10,y+h/2,.022),(.085,h*.75,.006),.0015,1);cyl(bm,F,(xb-.20+i*.10,y+h*.72,.0265),.0035,.003,8,11)
            if ty==1:
                for i in range(int(h/.016)-1): box(bm,F,(xb-.05,y+.014+i*.016,.021),(.34,.007,.003),0,0)
                for i in range(3): cyl(bm,F,(xb+.18+i*.02,y+h/2,.022),.004,.004,8,(11,11,9)[i])
            if ty==2:
                for i in range(4): cyl(bm,F,(xb-.17+i*.075,y+h/2,.028),.016,.018,18,3,.002);cyl(bm,F,(xb-.17+i*.075,y+h/2,.038),.011,.004,14,1)
                box(bm,F,(xb+.17,y+h/2,.021),(.10,h*.5,.003),0,5)
            if ty==3:
                for i in range(8):
                    for j in(-1,1): box(bm,F,(xb-.19+i*.045,y+h/2+j*h*.2,.023),(.030,.018,.008),.001,2,1)
                cyl(bm,F,(xb+.20,y+h/2,.026),.014,.016,18,2,.002)
            y+=h;k+=1
    obj("ARMOIRES_"+l,mk("ARMOIRES_"+l,bm),"CB_ARMOIRES")
# --- cote droit de la zone mission
bm=bmesh.new();box(bm,I,(4.88,-.90,-.475),(1.02,.40,.72),.03,17,4);box(bm,I,(4.88,-.90,-.100),(1.05,.43,.035),.014,15,4)
for i in range(3): box(bm,I,(4.555+i*.325,-.697,-.47),(.310,.010,.62),.003,10);box(bm,I,(4.555+i*.325,-.688,-.215),(.12,.012,.018),.004,3)
obj("MEUBLE_BAS",mk("MEUBLE_BAS",bm),"CB_CONSOLES")
bm=bmesh.new();prof(bm,[(-.62,-.86),(-.62,.10),(-.66,.14),(-1.19,.14),(-1.20,-.05),(-1.17,-.35),(-1.05,-.62),(-.90,-.86)],-.46,.62,17,.012)
F=Matrix.Translation((.08,-.62,-.36))@Matrix(((1,0,0),(0,0,1),(0,1,0))).to_4x4();F=Matrix.Translation((.08,-.62,-.36))@Matrix(((-1,0,0),(0,0,1),(0,1,0))).to_4x4()
for i in(-1,1):
    box(bm,F,(i*.265,0,.004),(.50,.88,.010),.003,10);box(bm,F,(i*.05,.05,.014),(.016,.12,.016),.004,3)
    for j in range(8): box(bm,F,(i*.265,-.36+j*.022,.010),(.34,.010,.003),0,1)
box(bm,I,(.20,-.90,.185),(.46,.36,.09),.012,1,3);box(bm,I,(.20,-.90,.232),(.36,.22,.006),.002,2);cyl(bm,I,(-.40,-.66,.30),.045,.32,24,8,.018);cyl(bm,I,(-.40,-.66,.475),.016,.04,14,1,.003);box(bm,I,(-.40,-.62,.50),(.02,.10,.012),.003,1)
obj("ARMOIRE_MISSION",mk("ARMOIRE_MISSION",bm),"CB_ARMOIRES")
# boudins de plinthe, aerateurs, sortie
bm=bmesh.new();cyl(bm,I,(2.50,-.905,-.800),.062,3.70,24,13,.02,None,(1,0,0));cyl(bm,I,(2.50,.985,-.735),.055,5.80,20,13,.02,None,(1,0,0))
def bv(n):
    o=O[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
for s,l in((1,"G"),(-1,"D")):
    t=bv("CASQUETTE_MISSION_"+l)
    for x in(4.25,3.20,2.15,1.10,.05):
        for dx,g in((-.16,0),(-.07,0),(.06,1),(.15,1)):
            h=t.ray_cast(Vector((x+dx,s*.80,.2)),Vector((0,0,1)))
            if not h[0]: continue
            n=h[1] if h[1].z<0 else -h[1];M=Matrix.Translation(h[0])@n.to_track_quat('Z','Y').to_matrix().to_4x4()
            cyl(bm,M,(0,0,.004),.034,.010,28,14,.003);cyl(bm,M,(0,0,.010),.024,.006,24,16 if g else 1,.001)
            if not g: box(bm,M,(0,0,.014),(.036,.006,.004),.001,3);cyl(bm,M,(0,0,.014),.008,.006,14,3)
h=bv("CASQUETTE_MISSION_D").ray_cast(Vector((2.05,-.92,.2)),Vector((0,0,1)));z=h[0].z if h[0] else .57
box(bm,I,(2.05,-.92,z-.035),(.20,.022,.075),.005,8);box(bm,I,(2.05,-.9085,z-.035),(.15,.002,.035),0,4)
obj("EQUIPEMENT_MISSION",mk("EQUIPEMENT_MISSION",bm),"CB_STRUCTURE")
bpy.context.view_layer.update()
def cam(n,p,c,f):
    o=O.get(n)
    if not o: o=D.objects.new(n,D.cameras.new(n));bpy.context.scene.collection.objects.link(o)
    o.data.lens=f;o.data.clip_start=.02;o.location=p;o.rotation_mode='QUATERNION';o.rotation_quaternion=(Vector(c)-Vector(p)).to_track_quat('-Z','Y');return o
cam("I_mission",(5.30,-.55,.55),(2.2,.45,-.12),18);cam("I_console",(3.05,-.62,.48),(3.25,.9,.0),20);cam("I_arriere",(-.70,0,.45),(-3.2,.12,.0),16)
tot=0
for q in D.collections["CABINE_0"].all_objects: tot+=sum(len(p.vertices)-2 for p in q.data.polygons)
print("cabine",tot);bpy.context.scene.camera=O["I_mission"];bpy.ops.wm.save_mainfile()

