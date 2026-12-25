# etape 3, 2026-12-24T10:51:54.754Z

import bpy,math
from mathutils import Vector,Quaternion,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
q=O["REF_FUSELAGE_LISSE"];T=BVHTree.FromPolygons([q.matrix_world@v.co for v in q.data.vertices],[p.vertices for p in q.data.polygons])
o=O["ESCALIER_HAUT"];Wi=o.matrix_world.inverted();k=0
for v in o.data.vertices:
    p=o.matrix_world@v.co;c,nn,i,d=T.find_nearest(p);out=c-Vector((c.x,0,0));s=d if (p-c).dot(out)>0 else -d
    if s>-.022:
        n=nn if nn.dot(out)>0 else -nn;v.co=Wi@(p-n*(s+.022));k+=1
o.data.update();print("sommets rentres",k)
allo=[x for c in("COCKPIT_0","CABINE_0") for x in D.collections[c].all_objects if x.type=='MESH']
pts={};bb={}
for x in allo:
    w=[x.matrix_world@v.co for v in x.data.vertices];pts[x.name]=(w,[p.vertices for p in x.data.polygons]);bb[x.name]=[f for i in range(3) for f in(min(p[i] for p in w),max(p[i] for p in w))]
trees={}
def tr(n):
    if n not in trees: trees[n]=BVHTree.FromPolygons(pts[n][0],pts[n][1])
    return trees[n]
def fam(x):
    r=[x]
    for c in x.children: r+=fam(c)
    return r
SYM=("ailerons","profondeur","direction","orientation_roue");nb=0
for x in allo:
    if "cmd" not in x or x.get("genre") in("PB","KORRY","TCH","ROT","GROS","WARN","CAUT","FEU"): continue
    nb+=1;F=fam(x);ex=set(f.name for f in F);piv=x.matrix_world.translation.copy();par=x.parent
    if par: ex.add(par.name)
    base=None;res={}
    ech=(0,-1,-.5,.5,1) if x["cmd"] in SYM else (0,.25,.5,.75,1)
    for t in ech:
        M=Matrix.Translation(piv)
        if "axe" in x: M=M@Matrix.Rotation(math.radians(x["deg"]*t),4,Vector(x["axe"]))
        if "glisse" in x: M=Matrix.Translation(Vector(x["glisse"])*t)@M
        M=M@Matrix.Translation(-piv);P=[];Q=[]
        for f in F:
            a=len(P);P+=[M@p for p in pts[f.name][0]];Q+=[[i+a for i in q] for q in pts[f.name][1]]
        B=BVHTree.FromPolygons(P,Q);b=[g for i in range(3) for g in(min(p[i] for p in P),max(p[i] for p in P))]
        cur={}
        for n in pts:
            if n in ex: continue
            c=bb[n]
            if c[1]<b[0] or c[0]>b[1] or c[3]<b[2] or c[2]>b[3] or c[5]<b[4] or c[4]>b[5]: continue
            k=len(B.overlap(tr(n)))
            if k: cur[n]=k
        if base is None: base=cur
        else:
            for n in cur:
                if cur[n]>base.get(n,0)*1.5+2: res[n]=max(res.get(n,(0,0)),(cur[n],t))
    if res: print(x.name,res)
print("essayes",nb)

