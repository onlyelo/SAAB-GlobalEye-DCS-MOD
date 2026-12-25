# etape 2, 2026-12-24T10:06:36.301Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;X=Vector((1,0,0));Y=Vector((0,1,0));Z=Vector((0,0,1));CF=D.collections["FEUX"];CS=D.collections["SONDES"]
for o in list(CF.objects)+[o for o in CS.objects if o.name.startswith(("SONDE_TEMP","BANDES"))]: D.objects.remove(o)
def put(name,bm,mats,loc,dst,ang=35):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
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
def dome(name,h,r,hh,m,dst=CF):
    if not h: return
    p,n=h;bm=bmesh.new();lathe(bm,p-n*.004,n,[(0,r*1.18),(.008,r*1.18),(.010,r*1.05)],1);lathe(bm,p+n*.004,n,[(0,r),(hh*.5,r*.92),(hh*.82,r*.62),(hh*.97,r*.25),(hh,r*.05)],0);put(name,bm,[m,"GE_METAL_BRUT"],p,dst)
for s,l in((1,'G'),(-1,'D')):
    p,n=hit(["CABINE_PILOTAGE"],(12.95,3*s,-.63),(0,-s,0));bm=bmesh.new();lathe(bm,p-n*.003,n,[(0,.035),(.005,.035),(.006,.012),(.07,.010)],0,20);lathe(bm,p+n*.075-X*.02,X,[(0,.012),(.05,.016),(.052,.011),(.03,.009)],0,16);put("SONDE_TEMP_"+l,bm,["GE_METAL_BRUT"],p,CS)
NZ=pts("NEZ_RADOME")
def zc(x):
    Q=[p.z for p in NZ if abs(p.x-x)<.06] or [-.55];return (max(Q)+min(Q))/2
bm=bmesh.new()
for a in(38,142,218,322):
    a=math.radians(a);r=Vector((0,math.cos(a),math.sin(a)));q=X.cross(r);R=[]
    for k in range(13):
        x=13.62+.52*k/12;h=hit(["NEZ_RADOME"],Vector((x,0,zc(x)))+r*1.5,-r)
        if h: p,n=h;R.append([p-q*.007-n*.002,p-q*.006+n*.003,p+q*.006+n*.003,p+q*.007-n*.002])
    rings(bm,R,0)
R=[]
for k in range(6):
    h=hit(["NEZ_RADOME","CABINE_PILOTAGE"],Vector((13.50+.24*k/5,0,2)),-Z)
    if h: p,n=h;R.append([p-Y*.007-n*.002,p-Y*.006+n*.003,p+Y*.006+n*.003,p+Y*.007-n*.002])
rings(bm,R,0);put("BANDES_PARAFOUDRE",bm,["GE_BLANC"],(0,0,0),CS)
for s,l,c in((1,'G',"GE_FEU_ROUGE"),(-1,'D',"GE_FEU_VERT")):
    E="ESM_BOUT_AILE_"+l;P=pts(E);x0=min(p.x for p in P);x1=max(p.x for p in P)
    F=[p for p in P if p.x>x1-.03];B=[p for p in P if p.x<x0+.03];a=sum(F,Vector())/len(F);b=sum(B,Vector())/len(B)
    dome("FEU_NAV_"+l,hit([E],b.lerp(a,.72)+Y*2*s,(0,-s,0)),.034,.062,c);dome("FEU_ECLAT_"+l,hit([E],b.lerp(a,.36)+Y*2*s,(0,-s,0)),.030,.05,"GE_FEU_BLANC");dome("FEU_NAV_AR_"+l,hit([E],b-X,(1,0,0)),.024,.03,"GE_FEU_BLANC")
P=pts("APU");xt=min(p.x for p in P);Q=[p for p in P if p.x<xt+.01];p=sum(Q,Vector())/len(Q);dome("FEU_NAV_QUEUE",(p+X*.012,-X),.030,.05,"GE_FEU_BLANC")
dome("FEU_ANTICOLLISION_HAUT",hit(["BULBE_EMPENNAGE"],(-11.7,0,8),(0,0,-1)),.055,.07,"GE_FEU_ROUGE")
dome("FEU_ANTICOLLISION_BAS",hit(["KARMAN"],(1.2,0,-5),(0,0,1)),.055,.07,"GE_FEU_ROUGE")
def bande(name,names,org,d,u,L,h):
    u=Vector(u).normalized();d=Vector(d).normalized();v=d.cross(u).normalized();bm=bmesh.new();m=8
    for hh,ep,mi,ll in((h,.004,1,L),(h*.62,.006,0,L-.02)):
        R=[]
        for k in range(m+1):
            c=Vector(org)+u*(ll*(k/m-.5));A=hit(names,c+v*hh/2,d);B=hit(names,c-v*hh/2,d)
            if A and B: R.append([A[0]-A[1]*.003,A[0]+A[1]*ep,B[0]+B[1]*ep,B[0]-B[1]*.003])
        rings(bm,R,mi)
    put(name,bm,["GE_FORMATION","GE_NOIR"],(0,0,0),CF)
for s,l in((1,'G'),(-1,'D')):
    bande("BANDE_FORM_FUS_"+l,["FUSELAGE_AV"],(8.73,3*s,-.17),(0,-s,0),X,.60,.075)
    bande("BANDE_FORM_DERIVE_"+l,["DERIVE_BAS","DERIVE_HAUT"],(-8.3,2*s,2.75),(0,-s,0),Vector((-.72,0,.69)),.50,.07)
    P=pts("WINGLET_"+l);zz=max(p.z for p in P);zb=min(p.z for p in P);zm=zb+(zz-zb)*.45;Q=[p for p in P if abs(p.z-zm)<.12];xm=(min(p.x for p in Q)+max(p.x for p in Q))/2;T=[p for p in P if p.z>zz-.05];xh=(min(p.x for p in T)+max(p.x for p in T))/2
    bande("BANDE_FORM_WINGLET_"+l,["WINGLET_"+l],(xm,17*s,zm),(0,-s,0),Vector((xh-xm,0,zz-zm)),.42,.055)
    P=pts("QUILLE_"+l);c=Vector([(min(p[i] for p in P)+max(p[i] for p in P))/2 for i in range(3)]);bande("BANDE_FORM_QUILLE_"+l,["QUILLE_"+l],(c.x,4*s,c.z),(0,-s,0),X,.42,.06)
for y in(1.45,1.6,1.7,1.8,1.85):
    r=[]
    for z in(-1.0,-1.05,-1.1,-1.15,-1.2,-1.25,-1.3,-1.4):
        a=BC["KARMAN"].ray_cast(Vector((12,y,z)),Vector((-1,0,0)));r.append(a[0] and round(a[0].x,2))
    print(y,r)
P=pts("KARMAN")
for n in("PRISE_DORSALE","APU","QUILLE_G","EMBASE_EO","EO_AZIMUT","NACELLE_G_INVERSEUR","NACELLE_G_TUYERE","BEC_G1","RADOME_VENTRAL","AILERON_G","WINGLET_G","PROFONDEUR_G","DERIVE_AUX_G","STAB_G_EXT","RADAR_AV","RADAR_AR"):
    P=pts(n);print(n,[(round(min(p[i] for p in P),2),round(max(p[i] for p in P),2)) for i in range(3)])
print(len(CF.objects),len(CS.objects));bpy.ops.wm.save_mainfile()

