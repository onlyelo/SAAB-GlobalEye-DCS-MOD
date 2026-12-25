# consoles et train avant, 2026-12-24T15:49:35.036Z
import bpy,bmesh,math
from mathutils import Vector,Matrix
D=bpy.data;O=D.objects
P=Vector((11.9,0,-1.2));A=Vector((.0833,0,-.99652)).normalized();F=Vector((.99652,0,.0833)).normalized();S=Vector((0,1,0))
def L(r,u,v): return P+A*r+F*u+S*v
MT=["GE_BLANC","GE_NOIR","GE_METAL_BRUT","GE_ROUGE","GE_JAUNE","GE_CHROME","GE_REFLECTEUR","GE_PHARE","GE_VERRE_PHARE"]
ECH={"GE_BLANC":.6,"GE_NOIR":.5,"GE_METAL_BRUT":.5,"GE_ROUGE":.04,"GE_JAUNE":.04,"GE_CHROME":.1,"GE_REFLECTEUR":.1,"GE_PHARE":.06,"GE_VERRE_PHARE":.06}
def base(ax):
    ax=ax.normalized();t=Vector((0,1,0)) if abs(ax.y)<.9 else Vector((1,0,0));x=t.cross(ax).normalized();return x,ax.cross(x)
def tour(bm,o,ax,prof,m=0,n=24,capot=True):
    ax=ax.normalized();x,y=base(ax);R=[]
    for t,r in prof:
        if r<1e-6: R.append([bm.verts.new(o+ax*t)])
        else: R.append([bm.verts.new(o+ax*t+(x*math.cos(2*math.pi*i/n)+y*math.sin(2*math.pi*i/n))*r) for i in range(n)])
    for a,b in zip(R,R[1:]):
        for i in range(n):
            j=(i+1)%n
            if len(a)==1 and len(b)==1: continue
            if len(a)==1: f=bm.faces.new((a[0],b[j],b[i]))
            elif len(b)==1: f=bm.faces.new((a[i],a[j],b[0]))
            else: f=bm.faces.new((a[i],a[j],b[j],b[i]))
            f.material_index=m
    if capot:
        if len(R[0])>1:
            f=bm.faces.new(R[0][::-1]);f.material_index=m
        if len(R[-1])>1:
            f=bm.faces.new(R[-1]);f.material_index=m
def cyl(bm,a,b,r,m=0,n=16,ch=.002):
    l=(b-a).length;ch=min(ch,r*.4,l*.3);tour(bm,a,b-a,[(0,r-ch),(ch,r),(l-ch,r),(l,r-ch)],m,n)
def boite(bm,c,X,Y,Z,dx,dy,dz,m=0,ch=.0025):
    X,Y,Z=X.normalized(),Y.normalized(),Z.normalized();g=bmesh.ops.create_cube(bm,size=1)["verts"]
    for q in g: q.co=c+X*q.co.x*dx+Y*q.co.y*dy+Z*q.co.z*dz
    fs={f for q in g for f in q.link_faces};bmesh.ops.recalc_face_normals(bm,faces=list(fs))
    for f in fs: f.material_index=m
    r=bmesh.ops.bevel(bm,geom=list({e for f in fs for e in f.edges}),offset=min(ch,.3*min(dx,dy,dz)),segments=1,affect="EDGES",profile=.5)
    for f in r["faces"]: f.material_index=m
def tuyau(bm,pts,r,m=1,n=8,k=5):
    Q=[]
    for i in range(len(pts)-1):
        a,b,c,d=pts[max(0,i-1)],pts[i],pts[i+1],pts[min(len(pts)-1,i+2)]
        for j in range(k):
            t=j/k;Q.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    Q.append(pts[-1]);x,y=base(Q[1]-Q[0]);R=[]
    for i,q in enumerate(Q):
        t=(Q[min(i+1,len(Q)-1)]-Q[max(i-1,0)]).normalized();x=(x-t*x.dot(t)).normalized();y=t.cross(x)
        R.append([bm.verts.new(q+(x*math.cos(2*math.pi*h/n)+y*math.sin(2*math.pi*h/n))*r) for h in range(n)])
    for a,b in zip(R,R[1:]):
        for h in range(n):
            f=bm.faces.new((a[h],a[(h+1)%n],b[(h+1)%n],b[h]));f.material_index=m
    for q in(R[0][::-1],R[-1]):
        f=bm.faces.new(q);f.material_index=m
def rond(a,b,r): return [(a+r*math.cos(i*math.pi/8),b+r*math.sin(i*math.pi/8)) for i in range(16)]
def plaque(bm,o,X,Y,cont,trous,ep,m=0,ch=.002):
    X=X.normalized();Y=Y.normalized();N=X.cross(Y);cu=D.curves.new("tmp","CURVE");cu.dimensions="2D";cu.fill_mode="BOTH";cu.extrude=ep/2-ch;cu.bevel_depth=ch;cu.bevel_resolution=0
    for t in [cont]+trous:
        s=cu.splines.new("POLY");s.points.add(len(t)-1);s.use_cyclic_u=True
        for p,(a,b) in zip(s.points,t): p.co=(a,b,0,1)
    ob=O.new("tmp",cu);bpy.context.scene.collection.objects.link(ob);dg=bpy.context.evaluated_depsgraph_get();me=D.meshes.new_from_object(ob.evaluated_get(dg));vs=[bm.verts.new(o+X*v.co.x+Y*v.co.y+N*v.co.z) for v in me.vertices]
    for p in me.polygons:
        if len(set(p.vertices))>2:
            f=bm.faces.new([vs[i] for i in p.vertices]);f.material_index=m
    O.remove(ob);D.curves.remove(cu);D.meshes.remove(me)
def etiq(bm,c,X,Y,l,h,m=3):
    X=X.normalized();Y=Y.normalized();N=X.cross(Y)
    for dl,dn,mm in((.004,.0006,0),(0,.0012,m)):
        q=[bm.verts.new(c+X*a*(l+dl)/2+Y*b*(h+dl)/2+N*dn) for a,b in((-1,-1),(1,-1),(1,1),(-1,1))];f=bm.faces.new(q);f.material_index=mm
def poser(n,bm,garde=()):
    o=O[n];me=o.data;bm.normal_update();bm.transform(o.matrix_world.inverted());vieux=[m.name for m in me.materials];b2=bmesh.new()
    nom=me.uv_layers[0].name if me.uv_layers else "UVMap"
    if garde:
        b2.from_mesh(me);bmesh.ops.delete(b2,geom=[f for f in b2.faces if vieux[f.material_index] not in garde],context="FACES")
    noms=[x for x in vieux if x in garde]
    for f in b2.faces: f.material_index=noms.index(vieux[f.material_index])
    uv=bm.loops.layers.uv.new(nom);us=sorted({f.material_index for f in bm.faces})
    for i in us:
        if MT[i] not in noms: noms.append(MT[i])
    for f in bm.faces:
        q=MT[f.material_index];f.smooth=True;e=ECH[q];f.material_index=noms.index(q);a=[abs(z) for z in f.normal];ax=a.index(max(a))
        for l in f.loops:
            q=l.vert.co;l[uv].uv=(q.y/e,q.z/e) if ax==0 else (-q.x/e,q.z/e) if ax==1 else (-q.x/e,q.y/e)
    t=D.meshes.new("tmpm");bm.to_mesh(t);bm.free();b2.from_mesh(t);D.meshes.remove(t);me.materials.clear()
    for q in noms: me.materials.append(D.materials[q])
    b2.to_mesh(me);b2.free();me.update();me.set_sharp_from_angle(angle=math.radians(38));print(n,len(me.polygons),noms);return o
# tige, fourche, essieu
bm=bmesh.new();cyl(bm,L(.697,0,0),L(1.16,0,0),.047,5,32)
tour(bm,L(1.135,0,0),A,[(0,.050),(.004,.058),(.022,.058),(.026,.050),(.075,.043),(.105,.045),(.125,.052),(.185,.052),(.20,.040),(.205,.030)],0,28)
tour(bm,L(1.2846,0,-.118),S,[(0,.034),(.004,.040),(.012,.040),(.016,.035),(.070,.043),(.166,.043),(.220,.035),(.224,.040),(.232,.040),(.236,.034)],0,24);cyl(bm,L(1.2846,0,-.25),L(1.2846,0,.25),.030,2,24)
for s in(1,-1): plaque(bm,L(1.196,-.045,.040*s),F,A,[(-.045,-.018),(-.030,-.024),(.02,-.03),(.03,.05),(-.005,.045),(-.045,.012)],[],.014)
boite(bm,L(1.262,.072,0),F,S,A,.070,.040,.034);cyl(bm,L(1.262,.095,-.040),L(1.262,.095,.040),.0115,2,14)
tour(bm,L(1.338,0,0),A,[(0,.024),(.008,.024),(.016,.016),(.020,0)],2,16);boite(bm,L(1.17,.058,0),F,S,A,.012,.030,.040,2)
poser("TIGE_AV",bm)
# compas
X0=Vector((11.7635,0,-2.267));H1=Vector((11.88,0,-2.105));B1=Vector((11.915,0,-2.398))
def compas(n,a,haut):
    bm=bmesh.new();d=(X0-a);l=d.length;d.normalize();N=d.cross(S)
    plaque(bm,a,d,S,[(.004,-.044),(l-.012,-.018),(l-.012,.018),(.004,.044)],[[(.030,-.024),(l*.56,-.013),(l*.56,.013),(.030,.024)]],.012)
    for s in(1,-1):
        p=a+S*.041*s;q=X0+S*.0175*s;boite(bm,(p+q)/2,q-p,S,(q-p).cross(S),l-.004,.013,.026)
    cyl(bm,a-S*.052,a+S*.052,.0155,0,16)
    for s in(1,-1): cyl(bm,a+S*.052*s,a+S*.060*s,.011,2,6)
    if haut:
        for s in(1,-1): cyl(bm,X0+S*.0115*s,X0+S*.030*s,.0145,0,14)
        cyl(bm,X0-S*.040,X0+S*.040,.0068,2,10);etiq(bm,a+d*(l*.72)-N*.0066,S,d,.022,.030) if False else None
        c=a+d*(l*.74);q=S.cross(d);etiq(bm,c+q*.0064,S,d,.020,.030);tuyau(bm,[X0+S*.030,X0+S*.046+Vector((-.02,0,.01)),X0+S*.030+Vector((-.055,0,.030)),X0+Vector((-.062,0,.034))],.0045,0,8,4)
    else: cyl(bm,X0-S*.0105,X0+S*.0105,.0145,0,14)
    poser(n,bm)
compas("COMPAS_HAUT_AV",H1,True);compas("COMPAS_BAS_AV",B1,False)
# contrefiche repliable
J=Vector((11.998,0,-1.774));E=Vector((12.2095,0,-1.347));T=Vector((12.3,0,-.88))
def tri(a,b,h): return a
bm=bmesh.new();d=E-J;l=d.length;d.normalize();n=d.cross(S)
def w(t): return .044+(.063-.044)*t/l
plaque(bm,J,d,S,[(.040,-w(.04)),(l-.035,-w(l)),(l-.035,w(l)),(.040,w(.04))],[rond(.085,0,.022),[(.125,-.034),(.200,0.0),(.125,.034)],[(.150,-.040),(.225,-.044),(.215,-.006)],[(.150,.040),(.215,.006),(.225,.044)],rond(.262,0,.026),[(.300,-.046),(.390,-.050),(.300,.0)],[(.318,0.0),(.400,-.044),(.400,.044)],[(.300,.046),(.300,.004),(.390,.050)]][:1]+[rond(.150,0,.028),rond(.222,0,.031),rond(.298,0,.034),rond(.376,0,.034)],.012)
for s in(1,-1):
    p=J+S*.0535*s;q=E+S*.0725*s;boite(bm,(p+q)/2,q-p,S,(q-p).cross(S),l-.030,.017,.046,0,.004)
    cyl(bm,J+S*.045*s,J+S*.062*s,.036,0,24);cyl(bm,E+S*.062*s,E+S*.083*s,.036,0,24)
    for t in(.10,.19,.28,.37):
        c=J+d*t+S*(.0535+.019*t/l+.0085)*s;cyl(bm,c,c+S*.004*s,.006,2,6)
for s in(1,-1): tuyau(bm,[J+d*t+S*(.030+.02*t/l)*s-n*(.020 if i%2 else .028) for i,t in enumerate((.05,.13,.22,.31,.40,.455))],.0055,1,8,4)
poser("CONTREFICHE_BAS_AV",bm)
bm=bmesh.new();d=T-E;l=d.length;d.normalize();n=d.cross(S)
plaque(bm,E,d,S,[(.040,-.100),(.275,-.100),(.255,-.070),(.235,0),(.255,.070),(.275,.100),(.040,.100)],[rond(.085,-.058,.026),rond(.085,.058,.026),rond(.112,0,.030),rond(.165,-.058,.030),rond(.165,.058,.030),rond(.190,0,.024)],.012)
for s in(1,-1):
    p=E+S*.106*s;q=T+S*.106*s;boite(bm,(p+q)/2,q-p,S,(q-p).cross(S),l-.030,.019,.050,0,.004);cyl(bm,E+S*.088*s,E+S*.124*s,.036,0,24);cyl(bm,T+S*.090*s,T+S*.124*s,.040,0,24)
    cyl(bm,E+S*.124*s,E+S*.133*s,.018,2,6);cyl(bm,T+S*.222*s,T+S*.245*s,.036,0,20)
    for t in(.10,.20,.30,.40): c=E+d*t+S*.1155*s;cyl(bm,c,c+S*.004*s,.006,2,6)
cyl(bm,E-S*.125,E+S*.125,.021,2,20);cyl(bm,T-S*.240,T+S*.240,.027,0,20)
poser("CONTREFICHE_HAUT_AV",bm)
# phares du train : boitier, reflecteur, ampoule, vitre
dx=Vector((1,0,-.03)).normalized()
for c,s in(("G",1),("D",-1)):
    bm=bmesh.new();o=L(.742,.066,.0835*s)
    tour(bm,o,dx,[(-.006,.010),(0,.024),(.016,.045),(.036,.054),(.058,.0565),(.060,.0605),(.072,.0605),(.074,.0570)],0,32,False)
    tour(bm,o,dx,[(.074,.0570),(.066,.0555)],2,32,False);tour(bm,o,dx,[(.066,.0555),(.050,.050),(.034,.038),(.026,.026)],6,32,False);tour(bm,o,dx,[(.026,.026),(.021,.012),(.020,0)],7,32,False)
    tour(bm,o,dx,[(.020,.006),(.030,.0095),(.040,.0095),(.046,.006),(.048,0)],7,14,False);tour(bm,o,dx,[(.067,.0555),(.0705,.036),(.072,0)],8,32,False)
    cyl(bm,o+dx*.050-S*.0555,o+dx*.050-S*.030,.0022,2,6);cyl(bm,o+dx*.050+S*.0555,o+dx*.050+S*.030,.0022,2,6)
    for i in range(3):
        t=i*2*math.pi/3+.5;q=S*math.cos(t)+Vector((0,0,1))*math.sin(t);boite(bm,o+dx*.066+q*.0615,dx,q,dx.cross(q),.018,.005,.012,2,.001)
    cyl(bm,o-dx*.022,o-dx*.002,.010,2,10);poser("PHARE_TRAIN_"+c,bm)
# jantes
for c,s in(("G",1),("D",-1)):
    W=O["ROUE_AV_"+c].matrix_world.translation.copy();ax=S*s;bm=bmesh.new()
    tour(bm,W,ax,[(-.052,.138),(-.0585,.1415),(-.066,.139),(-.066,.133),(-.058,.124),(-.034,.117),(-.016,.108),(-.010,.060),(-.014,.050),(-.040,.044),(-.044,.030)],0,48,False)
    tour(bm,W,ax,[(.036,.030),(.036,.044),(.026,.048),(.022,.058),(.025,.092),(.034,.108),(.050,.116),(.058,.123),(.066,.133),(.066,.139),(.0585,.1415),(.052,.138)][::-1],0,48,False)
    tour(bm,W,ax,[(.034,.037),(.050,.036),(.054,.031),(.055,.022)],1,28,False);tour(bm,W,ax,[(.054,.024),(.057,.022),(.057,.012)],2,24,False);cyl(bm,W+ax*.050,W+ax*.066,.0135,2,6);cyl(bm,W+ax*.060,W+ax*.072,.0055,2,10)
    u=Vector((1,0,0));v=Vector((0,0,1))
    for i in range(10):
        t=i*math.pi/5;e=u*math.cos(t)+v*math.sin(t);cyl(bm,W+e*.1005+ax*.026,W+e*.1005+ax*.0355,.0052,2,6)
    for i in range(5):
        t=i*2*math.pi/5+.3;e=u*math.cos(t)+v*math.sin(t);tour(bm,W+e*.076+ax*.022,ax,[(0,.0125),(.0035,.0125),(.0045,.0105)],0,16,False);tour(bm,W+e*.076+ax*.022,ax,[(.0045,.0105),(.003,.009),(.003,0)],1,16,False)
    e=u*math.cos(1.3)+v*math.sin(1.3);cyl(bm,W+e*.113+ax*.044,W+e*.106+ax*.066,.0040,2,8)
    poser("ROUE_AV_"+c,bm,("GE_PNEU","GE_PNEU_BANDE"))
