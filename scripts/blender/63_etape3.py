# etape 3, 2026-12-24T10:46:47.263Z

import bpy,bmesh,math
from mathutils import Vector,Matrix
D=bpy.data;O=D.objects
MATS=["INT_PANNEAU","INT_NOIR","INT_BOUTON","INT_METAL","INT_GRAVURE","INT_ECRAN","INT_PLASTIQUE","INT_CUIR_CLAIR","INT_ROUGE","INT_JAUNE","INT_PAROI_GRIS","INT_VERT","INT_CUIR","INT_MOQUETTE","INT_ALU"]
# sens des gouvernes
for n in("PROFONDEUR_G","AILERON_G","AILERON_D","GOUVERNE_DIRECTION"):
    o=O[n];w=[v.co for v in o.data.vertices];m=min(p.x for p in w);b=[p for p in w if p.x<m+.05][0];r=Matrix.Rotation(math.radians(o["deg"]),4,Vector(o["axe"]))@b;print(n,"deplacement du bord de fuite a +1 :",[round(k,2) for k in r-b])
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
def pw(v,e): return math.copysign(abs(v)**e,v)
def cous(bm,M,c,d,e=.32,mi=12,tz=0,nu=28,nv=16):
    # superellipsoide ; tz : retrecissement en haut
    t=bmesh.new();R=[]
    for j in range(1,nv):
        a=-math.pi/2+math.pi*j/nv;r=[]
        for i in range(nu):
            u=2*math.pi*i/nu;z=pw(math.sin(a),e);k=1-tz*(z+1)/2;r.append(t.verts.new((d[0]/2*pw(math.cos(a),e)*pw(math.cos(u),e),d[1]/2*k*pw(math.cos(a),e)*pw(math.sin(u),e),d[2]/2*z)))
        R.append(r)
    for p,q in zip(R,R[1:]):
        for i in range(nu): t.faces.new((p[i],p[(i+1)%nu],q[(i+1)%nu],q[i]))
    t.faces.new(R[0]);t.faces.new(R[-1]);add(bm,t,M@Matrix.Translation(c),mi)
def tube(bm,pts,rs,mi,n=14,pas=5):
    P=[Vector(p) for p in pts];S=[]
    for i in range(len(P)-1):
        a=P[max(0,i-1)];b,c=P[i],P[i+1];e=P[min(len(P)-1,i+2)]
        for k in range(pas+(i==len(P)-2)):
            t=k/pas;S.append((.5*(2*b+(c-a)*t+(2*a-5*b+4*c-e)*t*t+(3*b-a-3*c+e)*t**3),rs[i]+(rs[i+1]-rs[i])*t))
    t=bmesh.new();R=[]
    for i,(p,r) in enumerate(S):
        d=(S[min(i+1,len(S)-1)][0]-S[max(i-1,0)][0]).normalized();x=Vector((1,0,0));x=(x-d*x.dot(d)).normalized();y=d.cross(x)
        R.append([t.verts.new(p+x*r*1.15*math.cos(2*math.pi*j/n)+y*r*math.sin(2*math.pi*j/n)) for j in range(n)])
    for a,b in zip(R,R[1:]):
        for j in range(n): t.faces.new((a[j],a[(j+1)%n],b[(j+1)%n],b[j]))
    t.faces.new(R[0]);t.faces.new(R[-1]);add(bm,t,I,mi)
def fin(nom,bm,col,org=(0,0,0),parent=None,ang=38,**k):
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    bmesh.ops.translate(bm,verts=bm.verts,vec=-Vector(org));m=D.meshes.new(nom);bm.to_mesh(m);bm.free()
    for q in MATS: m.materials.append(D.materials[q])
    o=O.get(nom)
    if not o: o=D.objects.new(nom,m);D.collections[col].objects.link(o)
    o.data=m;o.parent=O[parent] if parent else None;o.location=Vector(org)-(O[parent]["_m"].to_3() if False else Vector(P0.get(parent,(0,0,0))));P0[nom]=tuple(org)
    for q in k: o[q]=k[q]
    return o
P0={};arg=1600
for s,l in((1,"G"),(-1,"D")):
    y=s*.53;hx,hz=11.60,.02
    # colonne
    bm=bmesh.new();box(bm,I,(11.70,y,-.33),(.075,.085,.68),.014,1,3);box(bm,Matrix.Translation((11.690,y,.005))@Matrix.Rotation(.0,4,'Y'),(0,0,0),(.095,.098,.105),.022,1,3);cyl(bm,I,(11.642,y,hz),.026,.05,24,3,0,None,(1,0,0))
    arg+=1;fin("CK_COLONNE_"+l,bm,"CK_COMMANDES",(11.70,y,-.66),axe=[0.,1.,0.],deg=9.,cmd="profondeur",arg=arg)
    # soufflet au plancher
    bm=bmesh.new()
    for i in range(4): box(bm,I,(11.70,y,-.69+i*.016),(.19-i*.022,.17-i*.018,.014),.005,1)
    fin("SOUFFLET_"+l,bm,"CK_STRUCTURE")
    # volant
    bm=bmesh.new();cyl(bm,I,(hx,y,hz),.046,.050,36,1,.010,None,(1,0,0));cyl(bm,I,(hx-.0255,y,hz),.039,.004,36,3,.0015,None,(1,0,0));cyl(bm,I,(hx-.0275,y,hz),.031,.004,36,2,.001,None,(1,0,0))
    for q in(1,-1):
        tube(bm,[(hx,y+q*.030,hz-.004),(hx,y+q*.075,hz-.022),(hx-.002,y+q*.118,hz-.020),(hx-.006,y+q*.143,hz+.018),(hx-.010,y+q*.146,hz+.066),(hx-.012,y+q*.132,hz+.112),(hx-.010,y+q*.112,hz+.138)],[.018,.019,.018,.0165,.0165,.018,.013],2)
        cous(bm,Matrix.Translation((hx-.016,y+q*.128,hz+.116))@Matrix.Rotation(q*.45,4,'X'),(0,0,0),(.042,.044,.046),.45,1,0,18,10)
    arg+=1;fin("CK_VOLANT_"+l,bm,"CK_COMMANDES",(hx,y,hz),"CK_COLONNE_"+l,axe=[1.,0.,0.],deg=70.,cmd="ailerons",arg=arg)
    # boutons du volant : main exterieure
    for nm,q,dy,dz,g in(("PA_COUPURE",s,-.004,.128,8),("TRIM",s,.006,.108,2),("ALTERNAT",-s,.0,.118,2),("SYNC",-s,.004,.100,2)):
        bm=bmesh.new();c=(hx-.041,y+q*(.128+dy),hz+dz)
        if nm=="TRIM": cyl(bm,I,c,.0065,.012,16,g,.002,None,(1,0,0));box(bm,I,(c[0]-.006,c[1],c[2]),(.003,.004,.012),.001,4)
        else: cyl(bm,I,c,.0048,.010,14,g,.001,None,(1,0,0))
        arg+=1;fin("CK_VOLANT_%s_%s"%(l,nm),bm,"CK_COMMANDES",c,"CK_VOLANT_"+l,clic="PTR_VOLANT_%s_%s"%(l,nm),arg=arg,cmd="clic",pos=2,genre="PB",glisse=[.002,0.,0.])
    # pressoir : porte-carte au centre du volant
    # palonnier
    for q,c in((1,"G"),(-1,"D")):
        py=y+q*.105+s*.012;bm=bmesh.new();R=Matrix.Translation((12.33,py,-.52))@Matrix.Rotation(math.radians(22),4,'Y')
        box(bm,R,(0,0,0),(.016,.096,.150),.006,3,3)
        for i in(-1,0,1): box(bm,R,(-.010,i*.028,0),(.010,.016,.128),.003,1)
        box(bm,R,(-.008,0,-.082),(.030,.100,.014),.005,3);box(bm,R,(.045,0,.085),(.10,.022,.022),.005,1);box(bm,I,(12.43,py,-.58),(.03,.03,.22),.006,1)
        arg+=1;fin("CK_PALONNIER_%s_%s"%(l,c),bm,"CK_COMMANDES",(12.33,py,-.52),axe=[0.,1.,0.],glisse=[float(-q*.055),0.,0.],deg=0.,cmd="direction",arg=arg)
    bm=bmesh.new()
    for q in(1,-1): box(bm,I,(12.38,y+q*.105+s*.012,-.692),(.24,.030,.012),.003,3)
    box(bm,Matrix.Translation((12.16,y+s*.01,-.665))@Matrix.Rotation(math.radians(-14),4,'Y'),(0,0,0),(.20,.30,.012),.004,14);fin("REPOSE_PIEDS_"+l,bm,"CK_STRUCTURE")
    # siege
    yy=s*.548;bm=bmesh.new();B=Matrix.Translation((10.915,yy,-.17))@Matrix.Rotation(math.radians(-13),4,'Y')
    cous(bm,Matrix.Translation((11.135,yy,-.235))@Matrix.Rotation(math.radians(-5),4,'Y'),(0,0,0),(.49,.44,.125),.30,12);cous(bm,Matrix.Translation((11.14,yy,-.185))@Matrix.Rotation(math.radians(-5),4,'Y'),(0,0,0),(.45,.33,.075),.35,13)
    for q in(1,-1): cous(bm,Matrix.Translation((11.17,yy+q*.185,-.190))@Matrix.Rotation(math.radians(-6),4,'Y'),(0,0,0),(.42,.075,.085),.40,12,0,18,12)
    cous(bm,B,(0,0,.31),(.125,.44,.66),.30,12,.16);cous(bm,B,(.045,0,.30),(.09,.29,.56),.35,13,.10)
    for q in(1,-1): cous(bm,B@Matrix.Translation((.045,q*.180,.27))@Matrix.Rotation(q*.10,4,'X'),(0,0,0),(.10,.075,.46),.40,12,0,18,12)
    cous(bm,B,(.012,0,.735),(.105,.27,.18),.38,12)
    for q in(1,-1): cyl(bm,B,(-.005,q*.06,.64),.007,.12,12,3)
    # coque
    cous(bm,B,(-.040,0,.31),(.105,.455,.70),.24,1,.18);cous(bm,Matrix.Translation((11.12,yy,-.275)),(0,0,0),(.50,.45,.085),.22,1)
    for q in(1,-1):
        cyl(bm,B,(-.02,q*.232,.12),.040,.030,28,1,.006,None,(0,1,0));cyl(bm,B,(-.02,q*.249,.12),.030,.006,28,3,.002,None,(0,1,0))
        box(bm,Matrix.Translation((11.10,yy+q*.150,-.665)),(0,0,0),(.62,.034,.030),.004,14);box(bm,I,(11.12,yy+q*.150,-.60),(.30,.030,.12),.006,1)
    box(bm,I,(11.12,yy,-.45),(.26,.24,.27),.02,1);box(bm,I,(11.12,yy,-.545),(.34,.36,.03),.008,1)
    # harnais
    for q in(1,-1):
        box(bm,B@Matrix.Translation((.088,q*.075,.36))@Matrix.Rotation(q*.08,4,'X'),(0,0,0),(.004,.042,.48),.0015,6);box(bm,Matrix.Translation((11.05,yy+q*.13,-.135))@Matrix.Rotation(q*.12,4,'X'),(0,0,0),(.045,.20,.004),.0015,6)
    cyl(bm,I,(11.06,yy,-.128),.026,.016,24,3,.004);cyl(bm,I,(11.06,yy,-.118),.017,.006,20,8,.002)
    fin("SIEGE_PILOTE_"+l,bm,"CK_SIEGES")
    for q,c in((1,"G"),(-1,"D")):
        bm=bmesh.new();cous(bm,Matrix.Translation((11.09,yy+q*.247,.045)),(0,0,0),(.34,.050,.055),.42,12,0,18,12);box(bm,I,(11.06,yy+q*.247,.018),(.26,.030,.018),.004,1);cyl(bm,I,(10.945,yy+q*.247,.03),.020,.046,20,1,.004,None,(0,1,0))
        arg+=1;fin("CK_ACCOUDOIR_%s_%s"%(l,c),bm,"CK_SIEGES",(10.945,yy+q*.247,.03),axe=[0.,1.,0.],deg=-88.,cmd="clic",clic="PTR_ACCOUDOIR_%s_%s"%(l,c),arg=arg,pos=2,genre="LEVIER")
# volant de roue avant
bm=bmesh.new();cyl(bm,I,(11.66,.895,-.010),.034,.020,28,1,.004);cyl(bm,I,(11.66,.895,.012),.012,.03,16,3);cous(bm,I,(11.66,.895,.034),(.050,.105,.028),.5,2,0,20,10);cyl(bm,I,(11.66,.932,.050),.008,.022,14,2,.003)
arg+=1;fin("CK_VOLANT_ROUE_AVANT",bm,"CK_COMMANDES",(11.66,.895,0),axe=[0.,0.,1.],deg=75.,cmd="orientation_roue",arg=arg)
print("arg",arg);bpy.context.view_layer.update();O["I_poste"].location=(10.42,.05,.72);O["I_poste"].rotation_quaternion=(Vector((11.9,0,.02))-Vector((10.42,.05,.72))).to_track_quat('-Z','Y');bpy.ops.wm.save_mainfile()

