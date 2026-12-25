# etape 2, 2026-12-24T10:10:41.285Z

import bpy,bmesh,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=bpy.data;X=Vector((1,0,0));Y=Vector((0,1,0));Z=Vector((0,0,1));CC=D.collections["CAPTEURS"]
for o in list(D.objects):
    if o.name.startswith("RADOME_LATERAL"): D.objects.remove(o)
def smooth(bm,ang):
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    for e in bm.edges: e.smooth=len(e.link_faces)==2 and e.calc_face_angle(3)<math.radians(ang)
    for f in bm.faces: f.smooth=True
def swap(name,bm,mats,ang=35):
    smooth(bm,ang);o=D.objects[name];m=D.meshes.new(name);bm.transform(o.matrix_world.inverted());bm.to_mesh(m);bm.free()
    for x in mats: m.materials.append(D.materials[x])
    o.data=m;return o
def rings(bm,R,mi=0,cap=True):
    V=[[bm.verts.new(p) for p in r] for r in R];n=len(V[0]);F=[]
    for a,b in zip(V,V[1:]):
        for i in range(n): F.append(bm.faces.new((a[i],a[(i+1)%n],b[(i+1)%n],b[i])))
    if cap: F+=[bm.faces.new(V[0]),bm.faces.new(V[-1])]
    for f in F: f.material_index=mi
def lathe(bm,a,d,prof,mi=0,n=32):
    d=Vector(d).normalized();u=d.orthogonal().normalized();v=d.cross(u);a=Vector(a)
    rings(bm,[[a+d*h+u*(r*math.cos(2*math.pi*i/n))+v*(r*math.sin(2*math.pi*i/n)) for i in range(n)] for h,r in prof],mi)
def bvh(n):
    o=D.objects[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[q.vertices for q in o.data.polygons])
TT=[bvh("FUSELAGE_AR"),bvh("KARMAN")]
for s,l in((1,'G'),(-1,'D')):
    a=math.radians(-47);d=Vector((0,math.cos(a)*s,math.sin(a)));H=[t.ray_cast(Vector((-4.0,0,-.05))+d*4,-d) for t in TT];h=min([k for k in H if k[0]],key=len) if False else None
    best=None
    for k in H:
        if k[0] and (best is None or k[3]<best[3]): best=k
    p=best[0];n=best[1] if best[1].dot(d)>0 else -best[1];t=(X-n*X.dot(n)).normalized();q=n.cross(t);bm=bmesh.new();R=[]
    for k,sc,de in((-.09,1.04,0),(.02,1.0,0),(.07,.975,.005),(.095,.93,.01),(.105,.84,.012),(.107,.4,.012)):
        R.append([p+n*k+t*(math.copysign(abs(math.cos(u))**.36,math.cos(u))*.36*sc-de)+q*(math.copysign(abs(math.sin(u))**.36,math.sin(u))*.15*(1-(1-sc)*1.6)) for u in [2*math.pi*(i+.5)/56 for i in range(56)]])
    rings(bm,R);smooth(bm,50);m=D.meshes.new("RADOME_LATERAL_"+l);bm.to_mesh(m);bm.free();m.materials.append(D.materials["GE_RADOME"]);CC.objects.link(D.objects.new("RADOME_LATERAL_"+l,m));print(p,n)
# boule optronique
C=Vector((10.5,0,-1.60));Rb=.165
def plan(z,x0,x1,w,e=.55,N=64): 
    xm=(x0+x1)/2;L=(x1-x0)/2
    return [Vector((xm+L*math.copysign(abs(math.cos(u))**e,math.cos(u)),w*math.copysign(abs(math.sin(u))**e,math.sin(u)),z)) for u in [2*math.pi*(i+.5)/N for i in range(N)]]
bm=bmesh.new();rings(bm,[plan(-1.12,9.70,11.02,.40),plan(-1.30,9.74,10.98,.385),plan(-1.38,9.80,10.90,.355),plan(-1.42,9.84,10.86,.335),plan(-1.436,9.87,10.83,.318),plan(-1.440,9.90,10.80,.295),plan(-1.440,10.29,10.71,.20,.9),plan(-1.425,10.30,10.70,.195,.9)]);swap("EMBASE_EO",bm,["GE_PEINTURE"],40)
bm=bmesh.new();lathe(bm,C+Z*.185,-Z,[(-.02,.186),(.012,.186),(.018,.180),(.03,.176),(.034,.165)],0,48)
for s in(1,-1):
    R=[]
    for yy,sc in((.168,.94),(.171,1),(.186,1),(.190,.92)):
        o=[]
        for i in range(17):
            u=math.pi+math.pi*i/16;o.append(C+Vector((.062*sc*math.cos(u),yy*s,.062*sc*math.sin(u))))
        o+=[C+Vector((.085*sc,yy*s,.16)),C+Vector((-.085*sc,yy*s,.16))];R.append(o)
    rings(bm,R);lathe(bm,C+Y*s*.186,Y*s,[(0,.030),(.006,.030),(.008,.026)],0,24)
swap("EO_AZIMUT",bm,["GE_RADOME"])
bm=bmesh.new();N=48;M=24
R=[[C+Vector((Rb*math.sin(math.pi*j/M)*math.cos(2*math.pi*i/N),Rb*math.cos(math.pi*j/M),Rb*math.sin(math.pi*j/M)*math.sin(2*math.pi*i/N))) for i in range(N)] for j in range(1,M)]
rings(bm,R)
opt=(("EO_OPTIQUE_1",0,12,.066),("EO_OPTIQUE_2",36,-26,.040),("EO_OPTIQUE_3",-36,-26,.040))
for nm,yw,pt,r in opt:
    y,p=math.radians(yw),math.radians(pt);d=Vector((math.cos(p)*math.cos(y),math.cos(p)*math.sin(y),math.sin(p)));sg=Rb-math.sqrt(Rb*Rb-r*r)
    lathe(bm,C,d,[(Rb-sg-.012,r*1.13),(Rb+.001,r*1.13),(Rb+.004,r*1.08),(Rb+.004,r*1.0),(Rb-.001,r*.99)],1,40)
swap("EO_BOULE",bm,["GE_RADOME","GE_NOIR"])
for nm,yw,pt,r in opt:
    y,p=math.radians(yw),math.radians(pt);d=Vector((math.cos(p)*math.cos(y),math.cos(p)*math.sin(y),math.sin(p)));bm=bmesh.new();lathe(bm,C,d,[(Rb-.004,r*.985),(Rb+.001,r*.985),(Rb+.002,r*.8),(Rb+.0025,r*.1)],0,40);swap(nm,bm,["GE_VERRE" if False else "GE_OPTIQUE"] if "GE_OPTIQUE" in D.materials else ["GE_VERRE"])
bpy.ops.wm.save_mainfile()

