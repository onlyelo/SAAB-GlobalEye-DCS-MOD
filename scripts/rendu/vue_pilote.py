"""Vues depuis l'oeil du pilote (Workbench, rapide). Rien n'est enregistre dans le .blend.
  blender.exe -b blender/globaleye_edm.blend --python scripts/rendu/vue_pilote.py -- <dossier> <prefixe> [D]   (D : place du copilote)"""
import bpy,sys,os,math
from mathutils import Vector,Matrix
A=sys.argv[sys.argv.index('--')+1:];S=bpy.data.scenes['Scene'];bpy.context.window.scene=S;S.frame_set(100)
Q=-1 if A[2:]==['D'] else 1
OEIL=Vector((11.16,.53*Q,.592))   # oeil du jeu, tete au repos : mesure sur une capture (6 cm devant CockpitLocalPoint, 2 cm dessous)
def vitre(o):   # rien que du verre : cachee, on voit a travers
    u={p.material_index for p in o.data.polygons};return bool(u) and all(i<len(o.material_slots) and o.material_slots[i].material and 'VERRE' in o.material_slots[i].material.name for i in u)
for o in list(S.collection.all_objects):
    if not o: continue
    o.hide_render=o.type!='MESH' or vitre(o) or o.name.startswith(('PARE_BRISE','REND'))
R=S.render;R.engine='BLENDER_WORKBENCH';R.film_transparent=False;R.image_settings.file_format='PNG'
S.view_settings.exposure=1.3
d=S.display.shading;d.light='STUDIO';d.color_type='TEXTURE';d.show_cavity=True;d.show_shadows=False;S.display.render_aa='16'
c=bpy.data.cameras.new('c');k=bpy.data.objects.new('c',c);S.collection.objects.link(k);S.camera=k;c.clip_start=.02;c.clip_end=200;c.sensor_fit='HORIZONTAL'
def vue(nom,oeil,dir,f,w,h):
    R.resolution_x,R.resolution_y,R.resolution_percentage=w,h,100;c.sensor_width=36;c.lens=36*f/w
    k.matrix_world=Matrix.Translation(oeil)@dir.to_track_quat('-Z','Y').to_matrix().to_4x4();R.filepath=os.path.join(A[0],A[1]+'_'+nom+'.png');bpy.ops.render.render(write_still=True)
p=math.radians(-16);P=Vector((11.80,.80*Q,.03))
vue('repos',OEIL,Vector((math.cos(p),0,math.sin(p))),612,1456,819)
vue('panneau',OEIL,P-OEIL,1500,1456,1000)
vue('zoom',OEIL,Vector((11.806,.765*Q,.0))-OEIL,4600,1456,819)
