"""Boule EO/IR et son carenage recules de 38 cm : centre a x 10,12 au lieu de 10,498.
Mesure sur deux photos (50294425573 cote gauche, 46692782125 cote droit) : camera recalee sur le nez, les roues, les hublots et la porte ; les deux donnent 10,12. Avant de l'embase allonge : 10,73 sur les photos.
A passer apres 242, sur globaleye.blend et globaleye_edm.blend ; relancable. Reporter la meme valeur dans mod/Cockpit/Scripts/reglages_camera_native.lua (boule). VUE=1 : images sans enregistrer."""
import bpy, os, math
from mathutils import Vector
D = bpy.data; O = D.objects; SRC = D.filepath; S = bpy.context.scene; S.frame_set(100); bpy.context.view_layer.update()
CX, AVANT, ANNEAU = 10.12, 10.73, .235
centre = lambda n: sum(((O[n].matrix_world @ Vector(c)).x for c in O[n].bound_box)) / 8
def vue(nom):
    cam = O.get('CAM_243') or O.new('CAM_243', D.cameras.new('CAM_243'))
    if cam.name not in S.collection.objects: S.collection.objects.link(cam)
    S.camera = cam; cam.data.type = 'PERSP'; cam.data.lens = 50; S.render.engine = 'BLENDER_WORKBENCH'; S.display.shading.light = 'STUDIO'; S.display.shading.color_type = 'TEXTURE'
    for o in O:
        if o.type == 'MESH': o.hide_render = not any(c.name in ('FUSELAGE', 'CAPTEURS', 'ANTENNES', 'TRAIN', 'CARENAGES', 'PORTES', 'RADAR') for c in o.users_collection)
    S.render.resolution_x, S.render.resolution_y, S.render.resolution_percentage = 1200, 700, 100
    for k, p in (('cote', (9.6, 9, -1.6)), ('dessous', (11.5, 3.5, -5))):
        cam.location = p; cam.rotation_euler = (Vector((9.6, 0, -1.2)) - Vector(p)).to_track_quat('-Z', 'Y').to_euler(); S.render.filepath = os.path.join(os.environ['TEMP'], f'boule_{nom}_{k}.png'); bpy.ops.render.render(write_still=True)
if os.environ.get('VUE'): vue('avant')
dx = CX - centre('EO_BOULE'); print('CENTRE', round(centre('EO_BOULE'), 4), 'decalage', round(dx, 4))
if abs(dx) > .001:
    for n in ('EMBASE_EO', 'CARENAGE_EO', 'EO_AZIMUT'):
        o = O[n]; a = o.animation_data.action if o.animation_data else None
        fc = [f for f in a.fcurves if f.data_path == 'location'] if a else []
        print('   ', n, 'parent', o.parent, 'cles de place', len(fc)); o.location.x += dx
        for f in fc:
            if f.array_index == 0:
                for k in f.keyframe_points: k.co.y += dx; k.handle_left.y += dx; k.handle_right.y += dx
    e = O['EMBASE_EO']; M = e.matrix_basis.copy(); bpy.context.view_layer.update(); M = e.matrix_world.copy(); I = M.inverted(); bout = max((M @ v.co).x for v in e.data.vertices); bord = CX + ANNEAU
    for v in e.data.vertices:
        q = M @ v.co
        if q.x > bord: q.x = bord + (q.x - bord) * (AVANT - bord) / (bout - bord); v.co = I @ q
    e.data.update(); bpy.context.view_layer.update()
for n in ('EMBASE_EO', 'CARENAGE_EO', 'EO_AZIMUT', 'EO_BOULE', 'EO_OPTIQUE_1', 'ANTENNE_VENTRE_1', 'ANTENNE_VENTRE_AV'):
    q = [(O[n].matrix_world @ v.co) for v in O[n].data.vertices]; print('POSE', n, [round(min(v[k] for v in q), 3) for k in range(3)], [round(max(v[k] for v in q), 3) for k in range(3)])
if os.environ.get('VUE'): vue('apres')
else: bpy.ops.wm.save_as_mainfile(filepath=SRC, copy=True); print('ECRIT', SRC)
