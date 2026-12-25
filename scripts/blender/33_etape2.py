# etape 2, 2026-12-24T10:12:09.238Z

import bpy,math
from mathutils import Vector,Quaternion,Matrix
from mathutils.bvhtree import BVHTree
O=bpy.data.objects
O["EO_BOULE"]["cles"]=[-1.,-.22,0.,0.,1.,1.]
O["ESCALIER_BAS"]["cles"]=[0.,0.,.3,0.,.8,1.]
for l in("AV","AR"):
    for n in("POTEAU_RAMPE_","MAIN_COURANTE_"): O[n+l]["cles"]=[0.,0.,.64,0.,1.,1.]
def key(c,t):
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
def mat(o,val):
    M=Matrix.Translation(o.location)
    if "cmd" in o and val.get(o["cmd"],0)!=0:
        t=val[o["cmd"]];k=key(list(o["cles"]),t) if "cles" in o else t
        if "glisse" in o: M=Matrix.Translation(o.location+Vector(o["glisse"])*k)
        if o.get("deg"): M=M@Quaternion(Vector(o["axe"]),math.radians(o["deg"]*k)).to_matrix().to_4x4()
    return mat(o.parent,val)@M if o.parent else M
def bv(n):
    o=O[n];return BVHTree.FromPolygons([o.matrix_world@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
sk=[bv(n) for n in("SAUV_KARMAN","SAUV_AILE_G_INT","SAUV_CABINE_PILOTAGE","SAUV_FUSELAGE_CENTRE")]
def skin(x,y):
    z=None
    for t in sk:
        h=t.ray_cast(Vector((x,y,-3)),Vector((0,0,1)))
        if h[0] and (z is None or h[0].z<z): z=h[0].z
    return z
SK={}
def sz(x,y):
    k=(round(x/.02),round(y/.02))
    if k not in SK: SK[k]=skin(k[0]*.02,k[1]*.02)
    return SK[k]
def sweep(names,ax,step,ab):
    R={}
    for n in names:
        o=O[n];vs=[v.co for v in o.data.vertices];vs=vs if len(vs)<1500 else vs[::max(1,len(vs)//1500)]
        prev=None
        for i in range(61):
            m=mat(o,{"train":i/60});P=[m@v for v in vs]
            if prev:
                for a,b in zip(prev,P):
                    for p in(a,b):
                        z=sz(p.x,p.y)
                        if z is not None and abs(p.z-z-.012)<.02:
                            k=round(p[ax]/step)*step;w=p[ab];r=R.setdefault(round(k,2),[9,-9,"",""])
                            if w<r[0]: r[0]=w;r[2]=n
                            if w>r[1]: r[1]=w;r[3]=n
            prev=P
    for k in sorted(R): print(k,[round(x,3) if not isinstance(x,str) else x for x in R[k]])
print("PRINC : par y, x min/max");sweep(["JAMBE_PRINC_G","TIGE_PRINC_G","COMPAS_HAUT_G","COMPAS_BAS_G","ROUE_PRINC_G_INT","ROUE_PRINC_G_EXT","CONTREFICHE_HAUT_G","CONTREFICHE_BAS_G"],1,.1,0)
print("AVANT : par x, y min/max");sweep(["JAMBE_AV","DIRECTION_AV","TIGE_AV","COMPAS_HAUT_AV","COMPAS_BAS_AV","ROUE_AV_G","ROUE_AV_D","CONTREFICHE_HAUT_AV","CONTREFICHE_BAS_AV","PHARE_TRAIN_G"],0,.1,1)

