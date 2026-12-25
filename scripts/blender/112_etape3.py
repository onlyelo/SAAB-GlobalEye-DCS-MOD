# etape 3, 2026-12-24T11:47:34.202Z
import bpy
from mathutils import Vector,Matrix
O=bpy.data.objects
INF={"LARGAGE_CARB":"FERME|LARGAGE","HYD_COUPURE":"NORMAL|COUPURE","MASQUES_LARGAGE":"AUTO|LARGAGE","BALISE_SECOURS":"AUTO|EMISSION","STAB_COUPURE_G":"NORMAL|COUPURE","STAB_COUPURE_D":"NORMAL|COUPURE"}
i=0
for k in INF:
    g=O.get("CK_"+k+"_CACHE")
    if g is None:
        g=O["CK_"+k];g.name="CK_"+k+"_CACHE"
        f=g["arg"]
    else: f=O["CK_"+k]["arg"]
    pl="PLAFOND" in g.data.name
    n=Vector((-.335,0,-.942)) if pl else Vector((-.115,0,.993))
    t=Vector((-.942,0,.335)) if pl else Vector((-.993,0,-.115))
    n.normalize();t.normalize()
    hs=[(v.co).dot(n) for v in g.data.vertices];ts=[(v.co).dot(t) for v in g.data.vertices]
    src="BT_TOG_PLAFOND" if pl else "BT_TOG_PYLONE"
    nm=src+"_CACHE";me=bpy.data.meshes.get(nm)
    if me is None:
        me=bpy.data.meshes[src].copy();me.name=nm;me.transform(Matrix.Scale(.68,4))
    s=O.get("CK_"+k)
    if s is None:
        s=O.new("CK_"+k,me);bpy.data.collections["CK_COMMANDES"].objects.link(s)
    s.location=g.location+t*((min(ts)+max(ts))/2)
    if i==0 or i==4: print(k,"cache h",round(min(hs),4),round(max(hs),4),"t",round(min(ts),4),round(max(ts),4),"inter h",round(max([v.co.dot(n) for v in me.vertices]),4))
    s["clic"]="PTR_"+k;s["cmd"]="clic";s["arg"]=f;s["genre"]="TOG";s["typ"]="BASCULE2";s["noms"]=INF[k];s["defaut"]=0.;s["vmin"]=0.;s["vmax"]=1.;s["pas"]=1.
    s["axe"]=[0.,1.,0.];s["deg"]=-36. if pl else 36.;s["cles"]=[0.,-.5,1.,.5];s["titre"]=g["titre"].replace("Cache ","");s["systeme"]=g["systeme"];s["cache"]="CK_"+k+"_CACHE"
    g["clic"]="PTR_"+k+"_CACHE";g["arg"]=1811+i;g["titre"]="Cache "+s["titre"][0:1].lower()+s["titre"][1:]
    i+=1
bpy.context.view_layer.update()
# collections des connecteurs
par=None
for c in bpy.data.collections:
    if c.name=="Export": par=c
cc=bpy.data.collections.get("CONNECTEURS_COCKPIT")
if cc is None:
    cc=bpy.data.collections.new("CONNECTEURS_COCKPIT");bpy.data.collections["COCKPIT_0"].children.link(cc)
for e in list(cc.objects): O.remove(e,do_unlink=True)
def vide(nom,p,o,t,M=None):
    e=O.new(nom,None);e.empty_display_type="CUBE" if M is None else "ARROWS";e.empty_display_size=t;cc.objects.link(e)
    e.parent=o;e.matrix_parent_inverse=Matrix();W=(M or Matrix()).copy();W.translation=p
    e.matrix_local=o.matrix_world.inverted()@W
    e["edm_type"]="Connector"
    return e
L=[o for c in("COCKPIT_0","CABINE_0") for o in bpy.data.collections[c].all_objects if o.type=="MESH"]
n1=0;ecr=[];args={};dbl=[]
for o in L:
    if "arg" in o:
        a=int(o["arg"])
        if a in args: dbl.append((a,o.name,args[a]))
        args[a]=o.name
    if "clic" in o:
        v=[o.matrix_world@x.co for x in o.data.vertices]
        lo=Vector([min(p[k] for p in v) for k in range(3)]);hi=Vector([max(p[k] for p in v) for k in range(3)])
        vide(o["clic"],(lo+hi)/2,o,max(hi-lo)/2);n1+=1
    if o.get("genre")=="ECRAN":
        A=Vector()
        for f in o.data.polygons:
            if o.name!="VERRE_VISEUR" or f.normal.x<0: A+=f.normal*f.area
        nn=(o.matrix_world.to_3x3()@A).normalized();u=(Vector((0,0,1))-nn*nn.z).normalized();r=(-nn).cross(u)
        v=[o.matrix_world@x.co for x in o.data.vertices];c=sum(v,Vector())/len(v)
        us=[(p-c).dot(u) for p in v];rs=[(p-c).dot(r) for p in v]
        c=c+u*(max(us)+min(us))/2+r*(max(rs)+min(rs))/2;hu=(max(us)-min(us))/2;hr=(max(rs)-min(rs))/2
        M=Matrix((r,u,nn)).transposed().to_4x4()
        for s,p in(("CENTER",c),("DOWN",c-u*hu),("RIGHT",c+r*hr)): vide(o.name+"_"+s,p,o,.02,M)
        o["demi_h"]=hu;o["demi_l"]=hr;ecr.append((o.name,round(hr*2,4),round(hu*2,4),round(hr/hu,3),[round(x,2) for x in r]))
print("connecteurs",n1,len(cc.objects),"doublons arg",dbl,"doublons nom",[e.name for e in cc.objects if "." in e.name])
for e in ecr: print(e)
