# etape 2, 2026-12-24T10:05:24.197Z

import bpy,bmesh,math
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
D=bpy.data;lod=D.collections["LOD_0_300"];tmp=D.collections["_CONSTRUCTION"]
X=Vector((1,0,0));Y=Vector((0,1,0));Z=Vector((0,0,1))
# limons de l'escalier : coupe au sol, puis retour au repos
o=D.objects["ESCALIER_BAS"];mw=o.matrix_world.copy();mi=mw.inverted();S=Vector((0,math.cos(math.radians(50)),-math.sin(math.radians(50))))
for v in o.data.vertices:
    p=mw@v.co
    if p.z<-2.725: v.co=mi@(p-S*((-2.725-p.z)/S.z*-1) if False else p+S*((-2.725-p.z)/S.z))
for o in D.collections["PORTES"].objects: o.rotation_mode='QUATERNION';o.rotation_quaternion=(1,0,0,0)
bpy.context.view_layer.update()
def coll(n):
    c=D.collections.get(n)
    if not c: c=D.collections.new(n);lod.children.link(c)
    for k in list(c.objects): D.objects.remove(k)
    return c
CF=coll("FEUX");CS=coll("SONDES")
def mat(n,col,met,rou,em=0):
    m=D.materials.get(n) or D.materials.new(n);m.use_nodes=True;b=next(k for k in m.node_tree.nodes if k.type=="BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value=(*col,1);b.inputs["Metallic"].default_value=met;b.inputs["Roughness"].default_value=rou
    if em: b.inputs["Emission Color"].default_value=(*col,1);b.inputs["Emission Strength"].default_value=em
mat("GE_FEU_ROUGE",(.8,.01,.01),0,.1,.6);mat("GE_FEU_VERT",(.0,.6,.12),0,.1,.6);mat("GE_FEU_BLANC",(.95,.95,.9),0,.1,.5);mat("GE_FORMATION",(.75,.85,.45),0,.4,.3)
W={}
def wl(n):
    if n not in W:
        o=D.objects[n];W[n]=o.matrix_world.translation.copy()
    return W[n]
def put(name,bm,mats,loc,dst,parent=None,ang=35,norm=True,**k):
    if norm: bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
    m=D.meshes.new(name);bm.to_mesh(m);bm.free();o=D.objects.new(name,m)
    for x in mats: m.materials.append(D.materials[x])
    loc=Vector(loc)
    for v in m.vertices: v.co-=loc
    W[name]=loc;o.location=loc
    if parent: o.location=loc-wl(parent);o.parent=D.objects[parent]
    dst.objects.link(o)
    for a,b in k.items(): o[a]=b
    return o
def rings(bm,R,mi=0,cap=True):
    V=[[bm.verts.new(p) for p in r] for r in R];n=len(V[0]);F=[]
    for a,b in zip(V,V[1:]):
        for i in range(n): F.append(bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i])))
    if cap: F+=[bm.faces.new(V[0]),bm.faces.new(V[-1])]
    for f in F: f.material_index=mi
def lathe(bm,a,d,prof,mi=0,n=24,cap=True,sq=1,up=None):
    d=Vector(d).normalized();u=(up-d*up.dot(d)).normalized() if up else d.orthogonal().normalized();v=d.cross(u);a=Vector(a)
    rings(bm,[[a+d*h+u*(r*math.cos(2*math.pi*i/n))+v*(r*sq*math.sin(2*math.pi*i/n)) for i in range(n)] for h,r in prof],mi,cap)
def box(bm,c,u,v,w,mi=0):
    P=[bm.verts.new(c+u*a+v*b+w*d) for a in(-1,1) for b in(-1,1) for d in(-1,1)]
    for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)): bm.faces.new([P[i] for i in q]).material_index=mi
BC={}
def hit(names,p,d):
    best=None
    for n in names:
        if n not in BC:
            o=D.objects[n];BC[n]=BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[q.vertices for q in o.data.polygons])
        h=BC[n].ray_cast(Vector(p),Vector(d).normalized())
        if h[0] and (best is None or h[3]<best[3]): best=h
    n=best[1] if best[1].dot(Vector(d))<0 else -best[1]
    return best[0],n
def dome(bm,p,n,r,h,mi=0,base=1):
    lathe(bm,p-n*.004,n,[(0,r*1.18),(.008,r*1.18),(.010,r*1.05)],base,24);lathe(bm,p+n*.004,n,[(0,r),(h*.5,r*.92),(h*.82,r*.62),(h*.97,r*.25),(h,r*.05)],mi,24)
CAB=["CABINE_PILOTAGE"]
for s,l in((1,'G'),(-1,'D')):
    # pitots
    for i,(x,z) in enumerate(((12.56,-.05),(12.91,-.46))):
        p,n=hit(CAB,(x,3*s,z),(0,-s,0));n=(n+Vector((0,0,.0))).normalized();t=(X-n*X.dot(n)).normalized();q=n.cross(t)
        bm=bmesh.new();c=p+n*.105
        a=[p-n*.01+t*u+q*v for u,v in((.075,0),(.02,.013),(-.055,.004),(-.055,-.004),(.02,-.013))];b=[c-t*.01+t*u*.55+q*v*.8 for u,v in((.075,0),(.02,.013),(-.055,.004),(-.055,-.004),(.02,-.013))]
        rings(bm,[a,b],0);lathe(bm,c-X*.05,X,[(0,.004),(.02,.013),(.16,.013),(.29,.009),(.292,.006),(.27,.005)],0,16);lathe(bm,p-n*.002,n,[(0,.075),(.005,.075),(.006,.07)],0,28,True,.5,t)
        put("PITOT_%s%d"%(l,i+1),bm,["GE_METAL_BRUT"],p,CS)
    p,n=hit(CAB,(12.90,3*s,-.15),(0,-s,0));t=(X-n*X.dot(n)).normalized();q=n.cross(t)
    bm=bmesh.new();lathe(bm,p-n*.003,n,[(0,.05),(.006,.05),(.008,.022),(.03,.02),(.032,.015)],0,28);rings(bm,[[p+n*.03+t*u+q*v for u,v in((.02,0),(-.02,.010),(-.07,.003),(-.07,-.003),(-.02,-.010))],[p+n*.085+t*u+q*v for u,v in((-.012,0),(-.03,.006),(-.075,.002),(-.075,-.002),(-.03,-.006))]],1)
    put("GIROUETTE_AOA_"+l,bm,["GE_METAL_BRUT","GE_NOIR"],p,CS,axe=[float(k) for k in n])
    p,n=hit(CAB,(12.95,3*s,-.64),(0,-s,-.2));bm=bmesh.new();lathe(bm,p-n*.003,n,[(0,.035),(.005,.035),(.006,.012),(.07,.010)],0,20);lathe(bm,p+n*.075-X*.02,X,[(0,.012),(.05,.016),(.052,.011),(.03,.009)],0,16);put("SONDE_TEMP_"+l,bm,["GE_METAL_BRUT"],p,CS)
# bandes parafoudre du radome
bm=bmesh.new();c0=Vector((14.0,0,-.56))
def strip(a):
    r=Vector((0,math.cos(a),math.sin(a)));q=X.cross(r);R=[]
    for k in range(13):
        x=13.62+.55*k/12;p,n=hit(["NEZ_RADOME"],Vector((x,0,-.56-.03*(14.3-x)))+r*1.5,-r);R.append([p-q*.007-n*.002,p-q*.006+n*.003,p+q*.006+n*.003,p+q*.007-n*.002])
    rings(bm,R,0)
for a in(38,142,218,322): strip(math.radians(a))
r=Z;R=[]
for k in range(6):
    p,n=hit(["NEZ_RADOME","CABINE_PILOTAGE"],Vector((13.50+.24*k/5,0,2)),-Z);R.append([p-Y*.007-n*.002,p-Y*.006+n*.003,p+Y*.006+n*.003,p+Y*.007-n*.002])
rings(bm,R,0);put("BANDES_PARAFOUDRE",bm,["GE_BLANC"],(0,0,0),CS)
# feux
for s,l,c in((1,'G',"GE_FEU_ROUGE"),(-1,'D',"GE_FEU_VERT")):
    e=D.objects["ESM_BOUT_AILE_"+l];P=[e.matrix_world@v.co for v in e.data.vertices];x0=min(p.x for p in P);x1=max(p.x for p in P);zm=(max(p.z for p in P)+min(p.z for p in P))/2
    p,n=hit(["ESM_BOUT_AILE_"+l],(x0+(x1-x0)*.72,17*s,zm),(0,-s,0));bm=bmesh.new();dome(bm,p,n,.032,.06);put("FEU_NAV_"+l,bm,[c,"GE_METAL_BRUT"],p,CF)
    p,n=hit(["ESM_BOUT_AILE_"+l],(x0+(x1-x0)*.62,17*s,zm),(0,-s,0));bm=bmesh.new();dome(bm,p,n,.028,.045);put("FEU_ECLAT_"+l,bm,["GE_FEU_BLANC","GE_METAL_BRUT"],p,CF)
    p,n=hit(["ESM_BOUT_AILE_"+l],(x0-2,(p.y),zm),(1,0,0));bm=bmesh.new();dome(bm,p,n,.022,.03);put("FEU_NAV_AR_"+l,bm,["GE_FEU_BLANC","GE_METAL_BRUT"],p,CF)
p,n=hit(["APU"],(-20,0,-.02+.0),(1,0,0)) if hit.__name__=="hit" else None
A=D.objects["APU"];tip=min((A.matrix_world@v.co for v in A.data.vertices),key=min.__call__) if False else None
xt=min((A.matrix_world@v.co).x for v in A.data.vertices);zt=[(A.matrix_world@v.co).z for v in A.data.vertices if (A.matrix_world@v.co).x<xt+.01];p=Vector((xt,0,sum(zt)/len(zt)))
bm=bmesh.new();dome(bm,p+X*.012,-X,.030,.05);put("FEU_NAV_QUEUE",bm,["GE_FEU_BLANC","GE_METAL_BRUT"],p,CF)
p,n=hit(["BULBE_EMPENNAGE"],(-11.7,0,8),(0,0,-1));bm=bmesh.new();dome(bm,p,n,.055,.07);put("FEU_ANTICOLLISION_HAUT",bm,["GE_FEU_ROUGE","GE_METAL_BRUT"],p,CF)
p,n=hit(["KARMAN"],(1.2,0,-5),(0,0,1));bm=bmesh.new();dome(bm,p,n,.055,.07);put("FEU_ANTICOLLISION_BAS",bm,["GE_FEU_ROUGE","GE_METAL_BRUT"],p,CF)
# bandes de formation
def bande(name,names,org,d,u,L,h):
    u=Vector(u).normalized();d=Vector(d).normalized();v=d.cross(u).normalized();bm=bmesh.new();m=8
    for hh,ep,mi,ll in((h,.004,1,L),(h*.62,.006,0,L-.02)):
        R=[]
        for k in range(m+1):
            c=Vector(org)+u*(ll*(k/m-.5));a,na=hit(names,c+v*hh/2,d);b,nb=hit(names,c-v*hh/2,d);R.append([a-na*.003,a+na*ep,b+nb*ep,b-nb*.003])
        rings(bm,R,mi)
    put(name,bm,["GE_FORMATION","GE_NOIR"],(0,0,0),CF)
for s,l in((1,'G'),(-1,'D')):
    bande("BANDE_FORM_FUS_"+l,["FUSELAGE_AV"],(8.73,3*s,-.17),(0,-s,0),X,.60,.075)
    bande("BANDE_FORM_DERIVE_"+l,["DERIVE_BAS","DERIVE_HAUT"],(-8.3,2*s,2.75),(0,-s,0),Vector((-.72,0,.69)),.50,.07)
    q=D.objects["WINGLET_"+l];P=[q.matrix_world@v.co for v in q.data.vertices];zz=max(p.z for p in P);zb=min(p.z for p in P);zc=zb+(zz-zb)*.42;Q=[p for p in P if abs(p.z-zc)<.12];xm=sum(p.x for p in Q)/len(Q)
    T=[p for p in P if p.z>zz-.05];xh=sum(p.x for p in T)/len(T)
    bande("BANDE_FORM_WINGLET_"+l,["WINGLET_"+l],(xm-.05,17*s,zc),(0,-s,0),Vector((xh-xm,0,zz-zc)),.42,.055)
    q=D.objects["QUILLE_"+l];P=[q.matrix_world@v.co for v in q.data.vertices];c=sum(P,Vector())/len(P);bande("BANDE_FORM_QUILLE_"+l,["QUILLE_"+l],(c.x,4*s,c.z),(0,-s,0),X,.42,.06)
print([o.name for o in CF.objects],xt)
k=D.objects["KARMAN"];P=[v.co for v in k.data.vertices]
for y in(1.45,1.6,1.7,1.8,1.85):
    r=[]
    for z in(-1.0,-1.05,-1.1,-1.15,-1.2,-1.25,-1.3,-1.4):
        h=[BVHTree.FromPolygons([v.co for v in k.data.vertices],[q.vertices for q in k.data.polygons])] if not r else h
        a=h[0].ray_cast(Vector((12,y,z)),Vector((-1,0,0)));r.append(a[0] and round(a[0].x,2))
    print(y,r)
bpy.ops.wm.save_mainfile()

