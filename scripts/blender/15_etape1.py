import bpy,math
from mathutils import Vector
s=bpy.data.scenes["RENDU"];sol=bpy.data.objects["REND_SOL"]
for o in list(s.collection.objects):
    if o.type=='CAMERA': bpy.data.objects.remove(o)
D="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\etape1_"
def shot(n,pos,tgt,lens,air=False):
    cd=bpy.data.cameras.get("R_"+n) or bpy.data.cameras.new("R_"+n);cd.lens=lens;cd.clip_end=2000
    o=bpy.data.objects.new("R_"+n,cd);s.collection.objects.link(o);o.location=pos;o.rotation_euler=(Vector(tgt)-Vector(pos)).to_track_quat('-Z','Y').to_euler()
    s.camera=o;sol.hide_render=air;s.render.filepath=D+n+".png";bpy.ops.render.render(scene="RENDU",write_still=True)
s.render.engine='CYCLES';s.cycles.samples=40
shot("avant",(34,20,2.6),(0,1.5,1.0),46)
shot("arriere",(-31,21,9),(-1.5,0,1.0),44)
shot("dessous",(24,-20,-15),(-.5,0,.5),42,True)
shot("nez",(21,6.5,.6),(11.0,0,-.5),50)
shot("radar",(12,8,5.2),(2,0,2),45)
shot("moteur",(-.5,8.2,2.2),(-6,2.0,.5),50)
s.render.engine='BLENDER_WORKBENCH';sh=s.display.shading;sh.light='STUDIO';sh.color_type='RANDOM';sh.show_cavity=True;s.view_settings.view_transform='Standard';s.view_settings.exposure=0
shot("pieces_dessus",(-24,26,20),(-1,0,0),40,True)
s.render.engine='CYCLES';s.view_settings.view_transform='AgX';s.view_settings.exposure=.3
bpy.ops.wm.save_mainfile()
lod=bpy.data.collections["LOD_0_300"]
print(len(lod.all_objects),sum(len(p.vertices)-2 for o in lod.all_objects for p in o.data.polygons))
print([o.name for o in lod.all_objects])
print([o.name for o in lod.all_objects if any(abs(x-1)>1e-6 for x in o.scale) or any(abs(x)>1e-6 for x in o.rotation_euler) or "." in o.name])
mn=[1e9]*3;mx=[-1e9]*3
for o in lod.all_objects:
    for v in o.data.vertices:
        p=o.location+v.co
        for i in range(3): mn[i]=min(mn[i],p[i]);mx[i]=max(mx[i],p[i])
print([round(b-a,3) for a,b in zip(mn,mx)],[round(q,3) for q in mn])
print("bulbe",max(v.co.z for v in bpy.data.objects["BULBE_EMPENNAGE"].data.vertices)+2.735)
