# consoles et train avant, 2026-12-24T16:45:51.740Z
import bpy
from math import radians
from mathutils import Vector,Quaternion
from mathutils.bvhtree import BVHTree
O=bpy.data.objects;vl=bpy.context.view_layer
def ilots(o):
    me=o.data;adj={}
    for e in me.edges:
        a,b=e.vertices;adj.setdefault(a,[]).append(b);adj.setdefault(b,[]).append(a)
    vu=set();I=[]
    for v in range(len(me.vertices)):
        if v in vu: continue
        p=[v];vu.add(v);g=[]
        while p:
            x=p.pop();g.append(x)
            for y in adj.get(x,[]):
                if y not in vu: vu.add(y);p.append(y)
        I.append(sorted(g))
    return I
def bv(o):
    M=o.matrix_world;return BVHTree.FromPolygons([M@v.co for v in o.data.vertices],[p.vertices[:] for p in o.data.polygons])
# bloc central plus etroit, il ne mord plus dans les phares ; tuyau lateral prolonge jusqu'a lui
o=O["JAMBE_AV"];me=o.data;M=o.matrix_world;Mi=M.inverted();I=ilots(o)
n=0
for g in I:
    V=[M@me.vertices[i].co for i in g];c=sum(V,Vector())/len(g);l=max(v.y for v in V)
    if len(g)==24 and (c-Vector((12.057,0,-1.9645))).length<.004 and l>.03:
        n+=1
        for i in g: q=M@me.vertices[i].co;q.y*=.6;me.vertices[i].co=Mi@q
    if len(g)==368 and abs(V[-1].y)<.045 and V[-1].x>12.04:
        n+=1;s=1 if V[-1].y>0 else -1
        for i in g:
            q=M@me.vertices[i].co
            if q.x>12.03 and q.z<-1.96 and abs(q.y)<.05: q.y-=s*.014*min(1.,(.05-abs(q.y))/.017);me.vertices[i].co=Mi@q
print("bloc+tuyaux",n);me.update()
for c in "GD":
    p=O["PHARE_TRAIN_"+c];m=p.data;Mp=p.matrix_world;Mq=Mp.inverted();k=0;cy=.0835 if c=="G" else -.0835
    for g in ilots(p):
        V=[Mp@m.vertices[i].co for i in g];ys=[abs(v.y-cy) for v in V]
        if len(g)<40 and max(v.z for v in V)-min(v.z for v in V)<.006 and max(ys)>.054 and min(ys)>.025 and max(v.x for v in V)-min(v.x for v in V)<.006:
            for i,v in zip(g,V):
                if abs(v.y-cy)>.0525: v.y=cy+(.0525 if v.y>cy else -.0525);m.vertices[i].co=Mq@v;k+=1
    m.update();print("supports d'ampoule",c,k)
vl.update()
I=ilots(o);de={}
for k,g in enumerate(I):
    for i in g: de[i]=k
F=[[] for g in I]
for p in me.polygons: F[de[p.vertices[0]]].append(p.vertices[:])
B=[]
for k,g in enumerate(I):
    ix={i:j for j,i in enumerate(g)};V=[M@me.vertices[i].co for i in g];B.append((BVHTree.FromPolygons(V,[[ix[i] for i in f] for f in F[k]]),sum(V,Vector())/len(g)))
for c in "GD":
    b=bv(O["PHARE_TRAIN_"+c])
    for k,g in enumerate(I):
        h=len(B[k][0].overlap(b))
        if h: print("phare",c,"touche",len(g),[round(x,3) for x in B[k][1]],h)
def suivre(c,t):
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
P=[x for x in O if x.get("cmd")=="train" and "_AV" in x.name];sv={x.name:(x.rotation_mode,x.rotation_quaternion.copy(),x.rotation_euler.copy(),x.location.copy()) for x in P}
mes=["JAMBE_AV","PHARE_TRAIN_G","PHARE_TRAIN_D"]
aut=[x for x in O if x.type=="MESH" and x.visible_get() and x.name not in mes and any(w in x.name for w in("TRAPPE","CONTREFICHE","LOGEMENT","PUITS","VERIN","CABINE_PILOTAGE","NEZ_RADOME")) and ("_AV" in x.name or x.name in("CABINE_PILOTAGE","NEZ_RADOME"))];R={}
for t in(0.,.1,.2,.3,.4,.5,.6,.7,.74,.76,.78,.8,.9,1.):
    for x in P:
        s=sv[x.name];q0=s[1] if s[0]=="QUATERNION" else s[2].to_quaternion();mm=suivre(list(x["cles"]),t) if "cles" in x.keys() else t;x.rotation_mode="QUATERNION"
        if "deg" in x.keys(): x.rotation_quaternion=Quaternion(Vector(x["axe"]).normalized(),radians(x["deg"]*mm))@q0
        if "glisse" in x.keys(): x.location=s[3]+Vector(x["glisse"])*mm
    vl.update();A={x.name:bv(x) for x in aut}
    for n in mes:
        b=bv(O[n])
        for a in A:
            h=len(b.overlap(A[a]))
            if h: R.setdefault(n+" / "+a,{})[t]=h
for x in P:
    s=sv[x.name];x.rotation_mode=s[0];x.rotation_quaternion=s[1];x.rotation_euler=s[2];x.location=s[3]
vl.update()
for k,v in R.items(): print(k,v)
bpy.ops.wm.save_mainfile()
