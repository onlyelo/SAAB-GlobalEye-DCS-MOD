# etape 2, 2026-12-24T10:11:32.558Z

import bpy,math
from mathutils import Vector,Quaternion,Matrix
from mathutils.bvhtree import BVHTree
O=bpy.data.objects
bpy.context.view_layer.update()
def cen(o):
    s=Vector()
    for v in o.data.vertices: s+=v.co
    return s/len(o.data.vertices)
def cmd(n,c,deg,want,gl=None):
    o=O[n];a=Vector(o["axe"]);c0=cen(o);d=(Quaternion(a,.05)@c0-c0).dot(Vector(want));o["cmd"]=c;o["deg"]=float(deg if d>0 else -deg)
    if gl: o["glisse"]=[float(k) for k in gl]
for l in "GD":
    for i in(1,2): cmd("VOLET_%s%d"%(l,i),"volets",32,(0,0,-1),(-.26,0,-.06))
    for i in range(1,5): cmd("BEC_%s%d"%(l,i),"becs",20,(0,0,-1),(.09,0,-.05))
    for i in range(1,7): cmd("SPOILER_%s%d"%(l,i),"spoilers",45,(0,0,1))
    cmd("AILERON_"+l,"ailerons",22,(0,0,1 if l=="G" else -1));cmd("PROFONDEUR_"+l,"profondeur",22,(0,0,1))
    O["SOUFFLANTE_"+l]["cmd"]="soufflantes";O["SOUFFLANTE_"+l]["deg"]=360.0
cmd("GOUVERNE_DIRECTION","direction",28,(0,1,0))
def par(c,p):
    c=O[c];p=O[p];w=c.matrix_world.translation.copy();c.parent=p;c.location=w-p.matrix_world.translation;bpy.context.view_layer.update()
if not O["EO_BOULE"].parent:
    par("EO_BOULE","EO_AZIMUT")
    for i in(1,2,3): par("EO_OPTIQUE_%d"%i,"EO_BOULE")
O["EO_AZIMUT"]["cmd"]="boule_azimut";O["EO_AZIMUT"]["deg"]=180.0;O["EO_BOULE"]["cmd"]="boule_site";O["EO_BOULE"]["deg"]=90.0
for n in("EO_AZIMUT","EO_BOULE","EO_OPTIQUE_1"): print(n,O[n].parent and O[n].parent.name,[round(k,3) for k in O[n].matrix_world.translation])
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
def tree(n,val):
    o=O[n];m=mat(o,val);return BVHTree.FromPolygons([m@v.co for v in o.data.vertices],[p.vertices for p in o.data.polygons])
def test(mobiles,fixes,cm,ts,ext={}):
    base={};R={}
    for t in ts:
        v=dict(ext);v[cm]=t;T={n:tree(n,v) for n in set(mobiles+fixes)}
        for i,a in enumerate(mobiles):
            for b in mobiles[i+1:]+fixes:
                if a==b: continue
                c=len(T[a].overlap(T[b]))
                if t==ts[0]: base[a,b]=c
                elif c>base[a,b]+4: R.setdefault((a,b),[]).append((round(t,2),c))
    for k,x in R.items(): print(k[0],"/",k[1],"base",base[k],x)
ts=[i/20 for i in range(21)]
print("== PRINCIPAL G")
test(["JAMBE_PRINC_G","TIGE_PRINC_G","COMPAS_HAUT_G","COMPAS_BAS_G","ROUE_PRINC_G_INT","ROUE_PRINC_G_EXT","CONTREFICHE_HAUT_G","CONTREFICHE_BAS_G","TRAPPE_PRINC_G","TRAPPE_JAMBE_G"],["LOGEMENT_PRINC_G","AILE_G_INT","KARMAN","FUSELAGE_CENTRE","ROUE_PRINC_D_INT","ROUE_PRINC_D_EXT","TRAPPE_PRINC_D"],"train",ts)
print("== AVANT")
test(["JAMBE_AV","DIRECTION_AV","TIGE_AV","COMPAS_HAUT_AV","COMPAS_BAS_AV","ROUE_AV_G","ROUE_AV_D","CONTREFICHE_HAUT_AV","CONTREFICHE_BAS_AV","TRAPPE_AV_G","TRAPPE_AV_D","TRAPPE_JAMBE_AV","PHARE_TRAIN_G","PHARE_TRAIN_D"],["LOGEMENT_AV","CABINE_PILOTAGE","NEZ_RADOME"],"train",ts)
q=[0,.25,.5,.75,1]
print("== VOILURE")
for n in(1,2): test(["VOLET_G%d"%n],["AILE_G_INT","AILE_G_MED","AILE_G_EXT","AILERON_G","ROUE_PRINC_G_EXT","ROUE_PRINC_G_INT","TRAPPE_JAMBE_G","KARMAN","SPOILER_G1","SPOILER_G4"],"volets",q)
for n in range(1,5): test(["BEC_G%d"%n],["AILE_G_INT","AILE_G_MED","AILE_G_EXT","KARMAN","ESM_BOUT_AILE_G","VERRE_PHARE_G"],"becs",q)
for n in(1,6): test(["SPOILER_G%d"%n],["AILE_G_INT","AILE_G_MED"],"spoilers",q)
s=[0,-1,-.5,.5,1]
test(["AILERON_G"],["AILE_G_EXT","VOLET_G2","WINGLET_G"],"ailerons",s);test(["PROFONDEUR_G"],["STAB_G_INT","STAB_G_EXT","DERIVE_AUX_G","BULBE_EMPENNAGE","DERIVE_HAUT"],"profondeur",s);test(["GOUVERNE_DIRECTION"],["DERIVE_BAS","DERIVE_HAUT","CONE_QUEUE","STAB_G_INT","PROFONDEUR_G","BULBE_EMPENNAGE"],"direction",s)
test(["SOUFFLANTE_G"],["CONDUIT_G","REDRESSEURS_G"],"soufflantes",[0,.02,.05]);test(["EO_BOULE"],["EO_AZIMUT","EMBASE_EO","CARENAGE_EO"],"boule_site",s)
test(["EO_AZIMUT","EO_BOULE"],["EMBASE_EO","CARENAGE_EO"],"boule_azimut",s)
print("== PORTE");test(["PORTE_PRINCIPALE","ESCALIER_HAUT","ESCALIER_BAS","POTEAU_RAMPE_AV","MAIN_COURANTE_AV"],["CADRE_PORTE","FUSELAGE_AV","CARENAGE_EO"],"porte",[i/10 for i in range(11)])
bpy.ops.wm.save_mainfile()

