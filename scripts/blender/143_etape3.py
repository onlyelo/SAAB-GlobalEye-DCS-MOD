# etape 3, 2026-12-24T12:34:41.950Z
import bpy,math
from mathutils import Vector
D=bpy.data;O=D.objects
for l,s in(("G",1),("D",-1)):
    for n in("TRAPPE_PRINC_","TRAPPE_JAMBE_"):
        o=O[n+l];M=o.matrix_world.copy();I=M.inverted();me=o.data;pe={i for p in me.polygons if p.material_index==0 for i in p.vertices};P={i:M@me.vertices[i].co for i in pe}
        x0,x1=min(p.x for p in P.values()),max(p.x for p in P.values())
        for i,p in P.items():
            y=abs(p.y)
            d=.0018
            p.x+=d*max(0,1-(x1-p.x)/.04)-d*max(0,1-(p.x-x0)/.04)
            if "PRINC" in n: y-=.0017*max(0,1-(y-.1728)/.04);y+=.0010*max(0,1-(1.4055-y)/.04)*(1 if y<1.4056 else 1)
            else: y+=.0018*max(0,1-(1.982-y)/.04)
            p.y=y*s;me.vertices[i].co=I@p
        me.update()
# remise au repos
def suivre(c,t): return 0
for o in D.objects:
    if o.get("cmd")=="train" and o.type=="MESH":
        if "axe" in o: o.rotation_quaternion=(1,0,0,0)
        if "p0" in o: o.location=Vector(o["p0"]);del o["p0"]
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()
for n in("PHARE_ATT_G1","PHARE_ATT_G2","PHARE_ATT_G3","VERRE_PHARE_G","VERRE_PHARE_D","PHARE_ATT_D1"):
    o=O[n];print(n,tuple(round(k,3) for k in o.matrix_world.translation),[m.name for m in o.data.materials],{k:(v if isinstance(v,(str,int,float)) else 0) for k,v in o.items()})
print([(o.name,o.users_collection[0].name) for o in D.objects if "PHARE" in o.name or "LOG_" in o.name])
print("AILE_G_INT mats",[m.name for m in O["AILE_G_INT"].data.materials])
