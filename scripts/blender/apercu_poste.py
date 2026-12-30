"""Rendu de controle du nouveau poste. blender.exe -b <essai.blend> --python scripts/blender/apercu_poste.py -- <dossier> <prefixe> <vue ...>
vue : nom connu (V) ou nom=ox,oy,oz,vx,vy,vz,focale. NUIT=1 : retroeclairage seul. TAILLE=1600x900, ECH=64 echantillons, SOLEIL=dx,dy,dz direction du soleil."""
import bpy, sys, os
from mathutils import Vector
A = sys.argv[sys.argv.index('--') + 1:]; DOS, PRE, VUES = A[0], A[1], A[2:]; R = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')); NUIT = os.environ.get('NUIT')
S = bpy.data.scenes['Scene']; bpy.context.window.scene = S; S.frame_set(int(os.environ.get('IMAGE', 100)))      # IMAGE=200 : commandes en bout de course
V = {'pilote': ((11.10, .53, .61), (11.93, .16, .17), 20), 'bandeau': ((11.33, .06, .47), (11.87, 0, .318), 42), 'bandeau_pres': ((11.62, .13, .42), (11.87, .06, .32), 40), 'bandeau_large': ((11.15, .3, .60), (11.87, .02, .27), 27),
     'planche_g': ((11.2, .55, .5), (11.9, .62, .08), 26), 'train': ((11.55, -.1, .28), (11.93, -.22, .1), 40), 'pylone': ((11.0, .22, .35), (11.45, -.02, -.32), 28), 'plafond': ((11.05, .35, .25), (11.6, -.05, .85), 24), 'siege': ((11.75, .05, .75), (11.0, .62, -.05), 24), 'volant': ((11.18, .75, .42), (11.60, .53, .05), 35), 'viseur': ((11.05, .53, .66), (11.46, .53, .74), 28), 'cote': ((11.2, .2, .55), (11.75, .95, .1), 22)}
for i in bpy.data.images:
    f = os.path.join(R, 'textures', 'finales', os.path.basename(i.filepath or i.name))
    if os.path.exists(f) and not i.name.startswith('web_'):
        if i.packed_file: i.unpack(method='REMOVE')
        i.source = 'FILE'; i.filepath = f; i.reload()
for o in bpy.data.objects:
    if o.type == 'LIGHT' and o.name.startswith('LUM_'): o.data.animation_data_clear(); o.data.energy = 0 if NUIT else o.data.energy
    if o.get('equipage') or o.name in ('REND_SOL', 'PORTE_POSTE', 'CLOISON_POSTE', 'AFFICHE_G', 'AFFICHE_D') or o.name.startswith('EQUIPAGE') and not os.environ.get('EQUIPE'): o.hide_render = True
for m in bpy.data.materials:
    if m.use_nodes:
        for n in m.node_tree.nodes:
            if n.type == 'BSDF_PRINCIPLED' and m.name.startswith(('PL_', 'INT_TOUCHES', 'INT_POUSSOIRS')): n.inputs['Emission Strength'].default_value = .9 if NUIT else 0
            if n.type == 'BSDF_PRINCIPLED' and m.name in ('INT_GRAVURE', 'INT_VERT', 'INT_JAUNE'): n.inputs['Emission Strength'].default_value = .5 if NUIT else 0
if not NUIT:      # jour diffus venu des vitres et de la cabine, pour juger les couleurs comme en jeu
    for q, e, t in (((10.6, .1, 1.0), 5., .8), ((11.0, 1.0, .75), 3., .5), ((11.0, -1.0, .75), 3., .5)):
        l = bpy.data.lights.new('JOUR', 'AREA'); l.energy = e * float(os.environ.get('JOUR', 1)); l.size = t; l.color = (1, .97, .92); k = bpy.data.objects.new('JOUR', l); S.collection.objects.link(k); k.location = q; k.rotation_euler = (Vector((11.9, 0, .2)) - Vector(q)).to_track_quat('-Z', 'Y').to_euler()
so = bpy.data.objects.get('SOLEIL')
if so:
    so.data.energy = 0 if NUIT else 4.; so.data.angle = .01
    if os.environ.get('SOLEIL'): so.rotation_mode = 'XYZ'; so.rotation_euler = Vector(map(float, os.environ['SOLEIL'].split(','))).to_track_quat('-Z', 'Y').to_euler()
if NUIT and S.world and S.world.use_nodes:
    for n in S.world.node_tree.nodes:
        if n.type == 'BACKGROUND': n.inputs['Strength'].default_value = .004
S.render.engine = 'CYCLES'; S.cycles.samples = int(os.environ.get('ECH', 64)); S.cycles.use_denoising = True; p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'OPTIX'; p.get_devices()
for d in p.devices: d.use = d.type == 'OPTIX'
S.cycles.device = 'CPU' if os.environ.get('PROC') else 'GPU'
if os.environ.get('PROC'): S.render.threads_mode = 'FIXED'; S.render.threads = int(os.environ['PROC'])      # PROC=4 : sur le processeur, 4 coeurs (carte graphique prise par le jeu)
w, h = map(int, os.environ.get('TAILLE', '1600x900').split('x')); S.render.resolution_x, S.render.resolution_y, S.render.resolution_percentage = w, h, 100
S.render.image_settings.file_format = 'JPEG'; S.render.image_settings.quality = 92; S.view_settings.exposure = float(os.environ.get('EXPO', 1.2))
c = bpy.data.cameras.new('APERCU'); o = bpy.data.objects.new('APERCU', c); S.collection.objects.link(o); S.camera = o; c.clip_start = .01
for v in VUES:
    if v.startswith('pano_'):                    # panorama complet : pano_nom=x,y,z (centre de l'image vers l'avant)
        v, q = v.split('='); o.location = tuple(map(float, q.split(','))); o.rotation_euler = Vector((1, 0, 0)).to_track_quat('-Z', 'Y').to_euler(); c.type = 'PANO'; c.panorama_type = 'EQUIRECTANGULAR'; S.render.filepath = os.path.join(DOS, f'{PRE}_{v}.jpg'); bpy.ops.render.render(write_still=True); c.type = 'PERSP'; print('VUE', S.render.filepath); continue
    if v.startswith('plan_'):                    # vue a plat pour la notice : plan_nom=centre x3, normale x3, haut x3, largeur, recul, hauteur ; ecrit aussi la place de chaque commande dans l'image (json)
        import json; from mathutils import Matrix; from bpy_extras.object_utils import world_to_camera_view as wc
        v, q = v.split('='); q = list(map(float, q.split(','))); n = Vector(q[3:6]).normalized(); x = Vector(q[6:9]).cross(n).normalized(); M = Matrix((x, n.cross(x), n)).transposed().to_4x4(); M.translation = Vector(q[:3]) + n * q[10]
        c.type = 'ORTHO'; c.sensor_fit = 'HORIZONTAL'; c.ortho_scale = q[9]; o.rotation_mode = 'QUATERNION'; o.matrix_world = M; bpy.context.view_layer.update(); S.render.filepath = os.path.join(DOS, f'{PRE}_{v}.jpg'); J = {}
        l = bpy.data.lights.new('PLAN', 'AREA'); l.energy = float(os.environ.get('LAMPE', 3.5)); l.size = .9; k = bpy.data.objects.new('PLAN', l); S.collection.objects.link(k); k.rotation_mode = 'QUATERNION'; N = M.copy(); N.translation = Vector(q[:3]) + n * .8 + n.cross(x) * .25; k.matrix_world = N; l.use_shadow = True
        S.render.resolution_y = round(w * q[11] / q[9]); dg = bpy.context.evaluated_depsgraph_get()
        for e in bpy.data.objects:
            if e.type == 'MESH' and e.name.startswith('CK_'):
                b = [wc(S, o, e.evaluated_get(dg).matrix_world @ Vector(k)) for k in e.bound_box]; r = [min(k.x for k in b), 1 - max(k.y for k in b), max(k.x for k in b), 1 - min(k.y for k in b)]
                if r[2] > 0 and r[0] < 1 and r[3] > 0 and r[1] < 1 and max(k.z for k in b) > 0: J[e.name[3:]] = [round(k, 4) for k in r]
        json.dump(J, open(os.path.join(DOS, f'{PRE}_{v}.json'), 'w')); bpy.ops.render.render(write_still=True); print('PLAN', v, len(J)); bpy.data.objects.remove(k); continue
    if '=' in v: v, q = v.split('='); q = list(map(float, q.split(','))); a, b, f = q[:3], q[3:6], q[6]
    else: a, b, f = V[v]
    o.location = a; o.rotation_euler = (Vector(b) - Vector(a)).to_track_quat('-Z', 'Y').to_euler(); c.lens = f; S.render.filepath = os.path.join(DOS, f'{PRE}_{v}.jpg'); bpy.ops.render.render(write_still=True); print('VUE', S.render.filepath)
