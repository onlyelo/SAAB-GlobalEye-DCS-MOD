# etape 2, 2026-12-24T10:30:49.637Z

import bpy,math
from mathutils import Vector,Quaternion
D=bpy.data;s=D.scenes["RENDU"];r=s.render;L=D.collections["LOD_0_300"].all_objects
def key(c,t):
    if t<=c[0]: return c[1]
    for i in range(0,len(c)-2,2):
        if t<=c[i+2]: return c[i+1]+(c[i+3]-c[i+1])*(t-c[i])/max(1e-9,c[i+2]-c[i])
    return c[-1]
for o in L:
    if "axe" in o or "deg" in o: o.rotation_mode='QUATERNION';o.rotation_quaternion=(1,0,0,0)
bpy.context.view_layer.update()
print("au repos",all("_z" not in o for o in L))
bpy.ops.wm.save_mainfile()
ref={o.name:o.location.copy() for o in L}
for o in L:
    t={"volets":1,"becs":1,"spoilers":.7,"porte":1,"direction":.6,"profondeur":-.6,"ailerons":.7}.get(o.get("cmd"),0)
    if t:
        k=key(list(o["cles"]),t) if "cles" in o else t
        if "glisse" in o: o.location=Vector(o.location)+Vector(o["glisse"])*k
        o.rotation_quaternion=Quaternion(Vector(o["axe"]),math.radians(o["deg"]*k))
def cam(n,p,c,f):
    o=D.objects[n];o.location=p;o.rotation_mode='QUATERNION';o.rotation_quaternion=(Vector(c)-Vector(p)).to_track_quat('-Z','Y');o.data.lens=f
cam("R_porte",(16.5,10,.2),(9.7,1.4,-.95),44);cam("R_train",(2.2,6.6,-1.7),(-1.0,1.5,-1.75),50)
e0=s.view_settings.exposure
for n,e in(("R_volets",0),("R_porte",0),("R_train",1.3)):
    s.view_settings.exposure=e0+e;s.camera=D.objects[n];r.filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\etape2_"+n[2:]+".png";bpy.ops.render.render(write_still=True,scene="RENDU")
s.view_settings.exposure=e0
for o in L:
    o.location=ref[o.name]
    if "axe" in o or "deg" in o: o.rotation_quaternion=(1,0,0,0)
bpy.context.view_layer.update();bpy.ops.wm.save_mainfile()
tri=0
for o in L:
    o.data.calc_loop_triangles();tri+=len(o.data.loop_triangles)
print("pieces",len(L),"triangles",tri)

