# Vue de face du pupitre d'un poste, pour la notice : blender -b blender/globaleye.blend --python ce fichier, puis py outils/notice_pupitre.py
import bpy, os
from mathutils import Vector
S=bpy.context.scene; O=bpy.data.objects
try: S.render.engine='BLENDER_EEVEE_NEXT'
except TypeError: S.render.engine='BLENDER_EEVEE'
c=bpy.data.cameras.new('p');co=O.new('p',c);S.collection.objects.link(co);S.camera=co;c.type='ORTHO';c.ortho_scale=.262;c.clip_start=.01
t=Vector((4.25,.775,-.04));N=Vector((0,-.7474,.66437));co.location=t+N*.34+Vector((0,-.02,0));co.rotation_euler=(t-co.location).to_track_quat('-Z','Y').to_euler()
l=bpy.data.lights.new('l','AREA');l.energy=4;l.size=.5;lo=O.new('l',l);S.collection.objects.link(lo);lo.location=t+N*.5+Vector((.3,0,.2));lo.rotation_euler=(t-lo.location).to_track_quat('-Z','Y').to_euler()
S.render.resolution_x,S.render.resolution_y,S.render.resolution_percentage=1544,967,100
S.view_settings.view_transform='Standard';S.render.filepath=os.environ['TEMP']+'/pup3.png';bpy.ops.render.render(write_still=True)
