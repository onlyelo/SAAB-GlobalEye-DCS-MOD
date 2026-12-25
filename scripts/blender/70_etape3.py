# etape 3, 2026-12-24T10:52:11.963Z

import bpy,math
from mathutils import Vector,Matrix
from mathutils.bvhtree import BVHTree
D=bpy.data;O=D.objects
for n in("STAB_COUPURE_G","STAB_COUPURE_D"): O["CK_"+n]["deg"]=95.
for n in("LARGAGE_CARB","HYD_COUPURE","MASQUES_LARGAGE","BALISE_SECOURS"): O["CK_"+n]["deg"]=-84.
for l in "GD": O["CK_INVERSEUR_"+l]["deg"]=-27.
for i in range(1,6): O["CB_TABLETTE_%d"%i]["glisse"]=[0.,-.030,0.]
def T(n,M=Matrix()):
    o=O[n];return BVHTree.FromPolygons([M@(o.matrix_world@v.co) for v in o.data.vertices],[p.vertices for p in o.data.polygons])
def ess(n,ds,gl=(0,0,0)):
    o=O[n];p=o.matrix_world.translation.copy();c=[x.name for x in D.collections["COCKPIT_0"].all_objects if x.name!=n and x.parent!=o and x!=o.parent]
    if n[:2]=="CB": c=["CONSOLE_1","CB_FAUTEUIL_1"]
    for d in ds:
        M=Matrix.Translation(Vector(gl))@Matrix.Translation(p)@Matrix.Rotation(math.radians(d),4,Vector(o["axe"]))@Matrix.Translation(-p);B=T(n,M);r=[]
        for x in c:
            if (O[x].matrix_world.translation-p).length<.35 or x in("PLANCHE_BORD","PYLONE_CENTRAL","PANNEAU_SUPERIEUR","PROJECTEUR_VISEUR","CK_PARE_SOLEIL_G"):
                k=len(B.overlap(T(x)))
                if k: r.append((x,k))
        print(n,d,r)
ess("CK_VISEUR_BRAS",(0,50,58,64,70,78));ess("CK_STAB_COUPURE_G",(0,50,95));ess("CK_LARGAGE_CARB",(-84,));ess("CK_INVERSEUR_G",(-27,));ess("CB_TABLETTE_1",(0,45,88),(0,-.03,0))
# troncature des pieces : proprietes utilisees par la visionneuse
print(sorted(set(o["cmd"] for o in D.objects if "cmd" in o)))

