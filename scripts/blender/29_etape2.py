# etape 2, 2026-12-24T10:10:01.241Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;lod=D.collections["LOD_0_300"];X=Vector((1,0,0));Y=Vector((0,1,0));Z=Vector((0,0,1))
CA=D.collections["ANTENNES"];CC=D.collections["CAPTEURS"];CF=D.collections["FEUX"];CM=D.collections["MOTEURS"]
pre=("ANTENNE_AILE","ANTENNE_BASSE","ANTENNE_VENTRE_AV","DEPERDITEURS","DETECTEUR","RADOME_LATERAL","ANTENNE_NACELLE","PRISE_DERIVE","ERGOT_RADAR","APU_SORTIE")
for o in list(D.objects):
    if o.name.startswith(pre): D.objects.remove(o)
def fin(name,bm,mats,loc,dst,parent=None,ang=35):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m)
    for x in mats: m.materials.append(D.materials[x])
    loc=Vector(loc)
    for v in m.vertices: v.co-=loc
    o.location=loc
    if parent: o.location=loc-D.objects[parent].matrix_world.translation;o.parent=D.objects[parent]
    dst.objects.link(o);return o
def rings(bm,R,mi=0,cap=True):
    V=[[bm.verts.new(p) for p in r] for r in R];n=len(V[0]);F=[]
    for a,b in zip(V,V[1:]):
        for i in range(n): F.append(bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i])))
    if cap: F+=[bm.faces.new(V[0]),bm.faces.new(V[-1])]
    for f in F: f.material_index=mi
def lathe(bm,a,d,prof,mi=0,n=24):
    d=Vector(d).normalized();u=d.orthogonal().normalized();v=d.cross(u);a=Vector(a)
    rings(bm,[[a+d*h+u*(r*math.cos(2*math.pi*i/n))+v*(r*math.sin(2*math.pi*i/n)) for i in range(n)] for h,r in prof],mi)
def pts(n):
    o=D.objects[n];return [o.matrix_world@v.co for v in o.data.vertices]
BC={}
def hit(names,p,d):
    best=None
    for n in names:
        if n not in BC: BC[n]=BVHTree.FromPolygons(pts(n),[q.vertices for q in D.objects[n].data.polygons])
        h=BC[n].ray_cast(Vector(p),Vector(d).normalized())
        if h[0] and (best is None or h[3]<best[3]): best=h
    if best is None: print("RATE",names,p,d);return None
    n=best[1] if best[1].dot(Vector(d))<0 else -best[1]
    return best[0],n
PR=((.5,0),(.44,.35),(.3,.8),(.1,1),(-.12,.95),(-.32,.6),(-.5,.08))
def blade(name,h,c0,c1,H,th,sw,dst=CA,mat="GE_BLANC",up=None):
    if not h: return
    p,n=h;n=(up or n).normalized();t=(X-n*X.dot(n)).normalized();q=n.cross(t);bm=bmesh.new()
    sh=[(a,b) for a,b in PR]+[(a,-b) for a,b in PR[-1:0:-1]]
    def sec(k,c,w,dx): return [p+n*k+t*(a*c-dx)+q*(b*w) for a,b in sh]
    rings(bm,[sec(-.012,c0*1.25,th*2.2,0),sec(.005,c0*1.25,th*2.2,0),sec(.007,c0*1.18,th*1.9,0)],0)
    rings(bm,[sec(0,c0,th,0),sec(H*.5,(c0+c1)/2,th*.85,sw*.5),sec(H*.95,c1,th*.7,sw*.95),sec(H,c1*.85,th*.35,sw)],0)
    return fin(name,bm,[mat],p,dst)
for s,l in((1,'G'),(-1,'D')):
    W=["AILE_%s_INT"%l,"AILE_%s_MED"%l,"KARMAN"]
    blade("ANTENNE_AILE_%s1"%l,hit(W,(.55,3.55*s,-4),Z),.20,.12,.30,.012,.09,up=-Z)
    blade("ANTENNE_AILE_%s2"%l,hit(W,(-.55,5.75*s,-4),Z),.20,.12,.30,.012,.09,up=-Z)
    blade("ANTENNE_AILE_%s3"%l,hit(W,(1.5,2.35*s,-4),Z),.08,.05,.11,.006,.03,up=-Z)
    a=math.radians(-62);d=Vector((0,math.cos(a)*s,math.sin(a)));blade("ANTENNE_BASSE_"+l,hit(["FUSELAGE_AV"],Vector((8.35,0,0))+d*4,-d),.10,.06,.13,.007,.05)
    # radome ventral : detecteurs
    h=hit(["RADOME_VENTRAL"],(5.95,3*s,-1.68),(0,-s,0));p,n=h;t=(X-n*X.dot(n)).normalized();q=n.cross(t);bm=bmesh.new()
    def ov(k,a,b,dx): return [p+n*k+t*(dx+a*math.cos(u)*(1.35 if math.cos(u)<0 else 1))+q*(b*math.sin(u)) for u in [2*math.pi*i/32 for i in range(32)]]
    rings(bm,[ov(-.03,.17,.115,0),ov(.004,.155,.105,0),ov(.03,.12,.085,.005),ov(.042,.09,.07,.01),ov(.044,.07,.06,.01)],0)
    ax=(n+X*.55).normalized();lathe(bm,p+n*.02+t*.012,ax,[(0,.048),(.065,.048),(.075,.043),(.070,.036)],1);lathe(bm,p+n*.02+t*.012,ax,[(.03,.035),(.070,.034),(.078,.02),(.080,.004)],2)
    fin("DETECTEUR_VENTRE_"+l,bm,["GE_PEINTURE","GE_BLANC","GE_PHARE"],p,CC)
    # detecteurs arriere
    a=math.radians(-36);d=Vector((0,math.cos(a)*s,math.sin(a)));AR=["FUSELAGE_AR","KARMAN"]
    for i,x in enumerate((-5.05,-5.52)):
        h=hit(AR,Vector((x,0,-.05))+d*4,-d);p,n=h;ax=(n*.62-X*.78).normalized();bm=bmesh.new()
        lathe(bm,p-n*.03,n,[(0,.095),(.035,.092),(.05,.075),(.06,.05)],1);b=p+n*.055;lathe(bm,b-ax*.075,ax,[(0,.035),(.012,.055),(.16,.055),(.165,.062),(.185,.062),(.19,.055),(.18,.047)],0);lathe(bm,b-ax*.075,ax,[(.14,.046),(.18,.045),(.192,.028),(.195,.005)],2)
        fin("DETECTEUR_AR_%s%d"%(l,i+1),bm,["GE_BLANC","GE_PEINTURE","GE_PHARE"],p,CC)
    # radome lateral : pave aux angles arrondis pose sur la peau
    x0,L,HH=-4.25,.34,.15;bm=bmesh.new();R=[]
    for k,sc in((-.02,1),(.02,1),(.085,.97),(.115,.9),(.125,.75),(.127,.3)):
        r=[]
        for i in range(48):
            u=2*math.pi*(i+.5)/48;cu,su=math.cos(u),math.sin(u);xx=math.copysign(abs(cu)**.33,cu)*L*sc;yy=math.copysign(abs(su)**.33,su)*HH*sc
            tg=Vector((0,-d.z*s,d.y*s))*s;o=Vector((x0+xx,0,-.05))+tg*yy;h=hit(AR,o+d*4,-d);r.append(h[0]+d*k)
        R.append(r)
    rings(bm,R,0);fin("RADOME_LATERAL_"+l,bm,["GE_RADOME"],(0,0,0),CC,None,50)
    blade("ANTENNE_NACELLE_"+l,hit(["NACELLE_%s_INVERSEUR"%l],(-7.35,6*s,.42),(0,-s,0)),.16,.10,.10,.010,.05)
blade("ANTENNE_VENTRE_AV",hit(["CABINE_PILOTAGE"],(11.25,0,-4),Z),.26,.17,.36,.014,.10,up=-Z)
# prise tubulaire de derive et ergots radar
h=hit(["DERIVE_BAS"],(-8.0,2,1.55),(0,-1,0));p,n=h;bm=bmesh.new();lathe(bm,p-n*.005,n,[(0,.05),(.006,.048),(.01,.018),(.11,.015)],0);lathe(bm,p+n*.11-X*.03,X,[(0,.008),(.02,.02),(.20,.018),(.205,.013),(.15,.012)],0);fin("PRISE_DERIVE",bm,["GE_BLANC"],p,CC)
i=0
for x in(6.35,5.75,-1.75,-2.35):
    for y in(-.1,.1):
        i+=1;p,n=hit(["RADAR_AV","RADAR_AR","RADAR_CENTRE"],(x,y,6),-Z);bm=bmesh.new();lathe(bm,p-Z*.004,Z,[(0,.03),(.012,.03),(.018,.022),(.04,.014),(.045,.006)],0,16);fin("ERGOT_RADAR_%d"%i,bm,["GE_BLANC"],p,D.collections["RADAR"])
# deperditeurs
def te(n,ax,val):
    o=D.objects[n];mw=o.matrix_world;V=[mw@v.co for v in o.data.vertices];best=None
    for e in o.data.edges:
        a,b=V[e.vertices[0]],V[e.vertices[1]];da,db=a[ax]-val,b[ax]-val
        if da*db<=0 and abs(da-db)>1e-9:
            p=a.lerp(b,da/(da-db))
            if best is None or p.x<best.x: best=p
    return best
def wicks(name,src,ax,vals,parent,L=.17):
    bm=bmesh.new();c=0
    for v in vals:
        p=te(src,ax,v)
        if not p: print("pas de bord",src,v);continue
        c+=1;lathe(bm,p+X*.05,-X,[(0,.002),(.01,.005),(.075,.005),(.085,.003)],0,8);lathe(bm,p-X*.03,-X,[(0,.0028),(L*.85,.0022),(L,.0010)],1,6)
    fin(name,bm,["GE_METAL_BRUT","GE_NOIR"],(0,0,0) if not parent else D.objects[parent].matrix_world.translation,D.collections["ANTENNES"],parent)
for s,l in((1,'G'),(-1,'D')):
    wicks("DEPERDITEURS_AILERON_"+l,"AILERON_"+l,1,[s*k for k in(11.3,12.0,12.7)],"AILERON_"+l)
    wicks("DEPERDITEURS_AILE_"+l,"AILE_%s_EXT"%l,1,[s*k for k in(13.36,13.58)],None)
    wicks("DEPERDITEURS_WINGLET_"+l,"WINGLET_"+l,2,(.15,.42,.68),None)
    wicks("DEPERDITEURS_PROFONDEUR_"+l,"PROFONDEUR_"+l,1,[s*k for k in(3.75,4.25)],"PROFONDEUR_"+l)
    wicks("DEPERDITEURS_STAB_"+l,"STAB_%s_EXT"%l,1,[s*k for k in(4.62,4.82)],None)
    wicks("DEPERDITEURS_DERIVE_AUX_"+l,"DERIVE_AUX_"+l,2,(2.52,2.72,5.1,5.3),None)
# feu bas hors de l'antenne
o=D.objects["FEU_ANTICOLLISION_BAS"];p,n=hit(["KARMAN"],(.35,0,-5),Z);o.location=p
# sortie APU : vrai trou ovale
A=D.objects["APU"];sv=D.objects.get("SAUV_APU")
if not sv:
    sv=D.objects.new("SAUV_APU",A.data.copy());D.collections["_CONSTRUCTION"].objects.link(sv);sv.hide_render=True
A.data=sv.data.copy();A.data.name="APU"
if "GE_PUITS" not in [q.name for q in A.data.materials if q]: A.data.materials.append(D.materials["GE_PUITS"])
ip=[q.name for q in A.data.materials].index("GE_PUITS")
d=Vector((0,-.72,.69)).normalized();cx=Vector((-11.33,0,.24));h=hit(["APU"],cx+d*3,-d);p,n=h;t=(X-n*X.dot(n)).normalized();q=n.cross(t);ra,rb=.17,.115
b=bmesh.new();b.from_mesh(A.data);b.transform(A.matrix_world);b.normal_update()
for it in range(4):
    E=[e for e in b.edges if e.calc_length()>.022 and ((e.verts[0].co+e.verts[1].co)/2-p).length<.32 and not e.is_boundary]
    if E: bmesh.ops.subdivide_edges(b,edges=E,cuts=1,smooth=1.0,smooth_falloff='LINEAR',use_grid_fill=True)
def el(v):
    w=v-p;return math.hypot(w.dot(t)/ra,w.dot(q)/rb),w.dot(n)
H=[f for f in b.faces if el(f.calc_center_median())[0]<1 and el(f.calc_center_median())[1]>-.2];HS=set(H);E=set()
for f in H:E.update(f.edges)
bord=[e for e in E if sum(1 for f in e.link_faces if f in HS)==1];bmesh.ops.delete(b,geom=H,context='FACES');bord=[e for e in bord if e.is_valid];VV=set()
for e in bord: VV.update(e.verts)
for v in VV:
    r=el(v.co)[0];w=v.co-p;v.co-= (t*w.dot(t)+q*w.dot(q))*(1-1/r)
for k in(1,2,3):
    ex=bmesh.ops.extrude_edge_only(b,edges=bord)["geom"]
    for g in ex:
        if isinstance(g,bmesh.types.BMVert): g.co-=(n*.07-X*.03)
        elif isinstance(g,bmesh.types.BMFace): g.material_index=ip
    bord=[g for g in ex if isinstance(g,bmesh.types.BMEdge)]
for f in bmesh.ops.edgeloop_fill(b,edges=bord)["faces"]: f.material_index=ip
b.transform(A.matrix_world.inverted())
for f in b.faces: f.smooth=True
b.to_mesh(A.data);b.free();print("APU",len(H),len(A.data.polygons),p)
bpy.ops.wm.save_mainfile()

