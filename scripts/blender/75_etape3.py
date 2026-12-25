# etape 3, 2026-12-24T10:54:28.524Z

import bpy,math
from mathutils import Matrix,Vector
D=bpy.data;O=D.objects
o=O["CK_LEVIER_TRAIN"];o.data.transform(Matrix.Rotation(math.radians(-44),4,'Y'));o.data.update()
def zz(M): P=[M@v.co for v in o.data.vertices];return round(min(p.z for p in P),3),round(max(p.z for p in P),3)
print("sorti",zz(Matrix()),"rentre",zz(Matrix.Rotation(math.radians(44),4,Vector(o["axe"]))))
S=D.scenes["RENDU"]
c=D.collections.get("LUMIERES_INT")
if not c: c=D.collections.new("LUMIERES_INT");S.collection.children.link(c)
def lum(n,p,e,sx,sy,col,b=None):
    l=D.lights.get(n) or D.lights.new(n,'AREA');l.shape='RECTANGLE';l.size=sx;l.size_y=sy;l.energy=e;l.color=col
    x=O.get(n)
    if not x: x=O.new(n,l);c.objects.link(x)
    x.location=p;x.visible_camera=False;x.visible_glossy=False
    x.rotation_mode='QUATERNION';x.rotation_quaternion=(Vector(b)-Vector(p)).to_track_quat('-Z','Y') if b else (1,0,0,0)
lum("L_mission",(2.5,0,.98),38,5.6,.7,(1,.97,.93));lum("L_repos",(7.3,0,.98),22,3.2,.7,(1,.95,.88));lum("L_arriere",(-2.6,0,.95),26,3.8,.5,(.95,.98,1));lum("L_entree",(9.65,0,1.05),8,.9,.8,(1,.96,.9));lum("L_poste",(10.6,0,1.12),7,.4,1.0,(1,.97,.93),(11.7,0,0))
def cam(n,p,q,f):
    x=O.get(n)
    if not x: x=O.new(n,D.cameras.new(n))
    if x.name not in S.collection.all_objects: S.collection.objects.link(x)
    x.data.lens=f;x.data.clip_start=.02;x.location=p;x.rotation_mode='QUATERNION';x.rotation_quaternion=(Vector(q)-Vector(p)).to_track_quat('-Z','Y');return x
cam("RI_poste",(10.36,0,.66),(11.9,0,.36),16);cam("RI_pilote",(11.10,.50,.62),(11.9,.24,.02),18);cam("RI_consoles",(5.28,-.55,.55),(2.2,.45,-.10),18);cam("RI_operateur",(3.55,-.62,.50),(3.0,.9,.02),19);cam("RI_baies",(-.70,0,.45),(-3.2,.05,0),16);cam("RI_repos",(5.75,-.1,.55),(8.6,0,-.12),17)
S.render.resolution_x=1600;S.render.resolution_y=900
print([(k.name,k.exclude) for k in S.view_layers[0].layer_collection.children],[(k.name,k.hide_render) for k in D.collections["Export"].children_recursive if k.hide_render])
S.camera=O["RI_poste"];S.render.filepath="D:\\DEVELOPPEMENT\\GLOBALEYE-DCS\\rendus\\etape3_poste.png";bpy.ops.wm.save_mainfile();bpy.ops.render.render(write_still=True,scene="RENDU")

