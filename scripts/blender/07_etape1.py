import bpy,math
from mathutils import Vector,Matrix
C0=Vector((-14,0,.5))
cams={"v5":(-1.5033099178862745,.07643480956615646,.0015308124553791427,67.09806677707459,-6.662344541583385,-5.659645108176505,8.019801583013136),"v2":(-1.0037721217223396,-.7824851048953677,.010895121160782992,60.241937793173086,-.9247720783986724,-1.530556712913656,8.213821020285382),"v3":(2.0706096428729284,-.5050370288599857,.00618103425962173,58.75002281589752,2.0680348638483155,2.299446790393236,8.275781765045139),"v4":(2.2606665589493056,.4321233752624273,-.05379960017242942,53.589802249731285,3.5329932031490037,-2.1682537845566205,8.274722709156158),"v6":(-1.0626991506424486,.6725233507608788,-.005496426019477223,58.85112549818827,-1.1869652227603944,.9900075295459818,8.200165329828234)}
F={"v5":"ab729fdd6b30dd3eab0d101b979b49a93be45c35f13009e156bd0594a6377d29","v2":"4dbcf54414ffa513a8e53a87fee2b7879ccd2703fc31095dfb8e15a6ed5a98a6","v3":"da3112ada0b02c368ed454158cfc5276e7089d52d90575eab57035c3bc278ca7","v4":"e371ba9d9cbf8f5e3c041c96559838a7ef5bb4f9be132c9574fd1a3ea202f2ff","v6":"dda2a00d695e0223868c6b6f0dd7b3604b262c82e3b61310ccf41f28d27ef510"}
sc=bpy.data.scenes.get("COMPARAISON") or bpy.data.scenes.new("COMPARAISON")
for o in list(sc.collection.objects): bpy.data.objects.remove(o)
e=bpy.data.objects.new("CMP_AVION",None);e.instance_type='COLLECTION';e.instance_collection=bpy.data.collections["Export"]
e.location=(-14.4/1.0405,0,.665);e.scale=(1/1.0405,1/1.0437,1);sc.collection.objects.link(e)
sc.render.engine='BLENDER_WORKBENCH';sc.render.resolution_x=1920;sc.render.resolution_y=1080;sc.render.resolution_percentage=100;sc.render.film_transparent=True
sc.view_settings.view_transform='Standard'
sh=sc.display.shading;sh.light='STUDIO';sh.color_type='SINGLE';sh.single_color=(.6,.6,.6);sh.show_cavity=True
sc.use_nodes=True;nt=sc.node_tree;nt.nodes.clear()
rl=nt.nodes.new('CompositorNodeRLayers');rl.scene=sc
ao=nt.nodes.new('CompositorNodeAlphaOver');ao.inputs[1].default_value=(1,1,1,1);nt.links.new(rl.outputs['Image'],ao.inputs[2])
im=nt.nodes.new('CompositorNodeImage')
b1=nt.nodes.new('CompositorNodeRGBToBW');b2=nt.nodes.new('CompositorNodeRGBToBW');cb=nt.nodes.new('CompositorNodeCombineColor');co=nt.nodes.new('CompositorNodeComposite')
nt.links.new(im.outputs[0],b1.inputs[0]);nt.links.new(ao.outputs[0],b2.inputs[0])
nt.links.new(b2.outputs[0],cb.inputs[0]);nt.links.new(b1.outputs[0],cb.inputs[1]);nt.links.new(b1.outputs[0],cb.inputs[2]);nt.links.new(cb.outputs[0],co.inputs[0])
D="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\"
for k,c in cams.items():
    az,el,ro=c[:3];b=Vector((math.cos(el)*math.cos(az),math.cos(el)*math.sin(az),math.sin(el)));R=Vector((-math.sin(az),math.cos(az),0));U=b.cross(R)
    R2=R*math.cos(ro)+U*math.sin(ro);U2=U*math.cos(ro)-R*math.sin(ro);p=C0+b*c[3]+R2*c[4]+U2*c[5]
    cd=bpy.data.cameras.new("CMP_"+k);cd.sensor_width=36;cd.lens=math.exp(c[6])/1920*36;cd.clip_end=500
    o=bpy.data.objects.new("CMP_"+k,cd);sc.collection.objects.link(o)
    o.matrix_world=Matrix(((R2.x,U2.x,b.x,p.x),(R2.y,U2.y,b.y,p.y),(R2.z,U2.z,b.z,p.z),(0,0,0,1)))
    sc.camera=o;im.image=bpy.data.images.load(D+"docs\\references\\image-"+F[k]+".webp",check_existing=True)
    sc.render.filepath=D+"rendus\\comparaison_"+k+".png";bpy.ops.render.render(scene="COMPARAISON",write_still=True)
print("ok")
