# etape 2, 2026-12-24T10:26:16.186Z

import bpy,math
from mathutils import Vector,Quaternion
D=bpy.data;s=D.scenes["RENDU"];r=s.render
def key(c,t):
    if t<=c[0]: return c[1]
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
for o in D.collections["LOD_0_300"].all_objects:
    t={"volets":1,"becs":1,"spoilers":.7,"porte":1,"direction":.6,"profondeur":-.6,"ailerons":.7}.get(o.get("cmd"),0)
    if t:
        k=key(list(o["cles"]),t) if "cles" in o else t
        o["_z"]=list(o.location)
        if "glisse" in o: o.location=Vector(o.location)+Vector(o["glisse"])*k
        o.rotation_mode='QUATERNION';o.rotation_quaternion=Quaternion(Vector(o["axe"]),math.radians(o["deg"]*k))
def cam(n,p,c,f):
    o=D.objects.get(n)
    if not o:
        o=D.objects.new(n,D.cameras.new(n));s.collection.objects.link(o)
    o.location=p;o.rotation_mode='QUATERNION';o.rotation_quaternion=(Vector(c)-Vector(p)).to_track_quat('-Z','Y');o.data.lens=f;return o
cam("R_volets",(-14,14,4.2),(-2.2,4.6,-.6),45);cam("R_optronique",(12.6,1.5,-2.15),(10.35,0,-1.55),50);cam("R_porte",(16.5,9.5,.2),(9.6,1.2,-.7),50);cam("R_train",(3.6,5.2,-1.9),(-1.0,1.4,-1.6),45)
print(s.cycles.samples,s.cycles.device,s.world)
s.cycles.samples=min(s.cycles.samples,96)
for n in("R_volets","R_porte"):
    s.camera=D.objects[n];r.filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\etape2_"+n[2:]+".png";bpy.ops.render.render(write_still=True,scene="RENDU")

