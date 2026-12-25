import bpy,math
from mathutils import Vector
s=bpy.data.scenes.get("RENDU") or bpy.data.scenes.new("RENDU")
for o in list(s.collection.objects): bpy.data.objects.remove(o)
ex=bpy.data.collections["Export"]
if "Export" not in [c.name for c in s.collection.children]: s.collection.children.link(ex)
w=bpy.data.worlds.get("GE_CIEL") or bpy.data.worlds.new("GE_CIEL");s.world=w;w.use_nodes=True;nt=w.node_tree;nt.nodes.clear()
sk=nt.nodes.new('ShaderNodeTexSky');sk.sky_type='NISHITA';sk.sun_elevation=math.radians(38);sk.sun_rotation=math.radians(140);sk.sun_intensity=.35;bg=nt.nodes.new('ShaderNodeBackground');bg.inputs[1].default_value=.16;ou=nt.nodes.new('ShaderNodeOutputWorld')
nt.links.new(sk.outputs[0],bg.inputs[0]);nt.links.new(bg.outputs[0],ou.inputs[0])
m=bpy.data.materials.get("REND_SOL") or bpy.data.materials.new("REND_SOL");m.use_nodes=True
b=next(n for n in m.node_tree.nodes if n.type=="BSDF_PRINCIPLED");b.inputs["Base Color"].default_value=(.22,.22,.225,1);b.inputs["Roughness"].default_value=.75
me=bpy.data.meshes.new("REND_SOL");me.from_pydata([(-400,-400,-2.735),(400,-400,-2.735),(400,400,-2.735),(-400,400,-2.735)],[],[(0,1,2,3)]);me.materials.append(m)
sol=bpy.data.objects.new("REND_SOL",me);s.collection.objects.link(sol)
s.render.engine='CYCLES';s.cycles.samples=40;s.cycles.use_denoising=True;s.cycles.use_adaptive_sampling=True
s.render.resolution_x=1920;s.render.resolution_y=1080;s.view_settings.view_transform='AgX';s.view_settings.exposure=.3
def shot(n,pos,tgt,lens,air=False):
    cd=bpy.data.cameras.get("R_"+n) or bpy.data.cameras.new("R_"+n);cd.lens=lens;cd.clip_end=2000
    o=bpy.data.objects.new("R_"+n,cd);s.collection.objects.link(o);o.location=pos;o.rotation_euler=(Vector(tgt)-Vector(pos)).to_track_quat('-Z','Y').to_euler()
    s.camera=o;sol.hide_render=air;s.render.filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\etape1_"+n+".png";bpy.ops.render.render(scene="RENDU",write_still=True)
shot("avant",(34,20,2.2),(0,0,.8),50)
shot("nez",(21,6.5,.6),(11.0,0,-.5),50)
shot("radar",(12,8,5.2),(2,0,2),45)
