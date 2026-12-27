"""Vues de contrôle de l'intérieur (Cycles). blender.exe -b <scène.blend> --python scripts/blender/apercu_interieur.py -- <préfixe> [vue ...]
Travaille en mémoire : le .blend n'est pas enregistré."""
import bpy, sys, math, os
from mathutils import Vector
A = sys.argv[sys.argv.index('--') + 1:]; PRE, VUES = A[0], A[1:]
RACINE = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
S = bpy.data.scenes['Scene']; bpy.context.window.scene = S; S.frame_set(100)
# nom : œil, point visé, focale (mm)
V = {
    'poste': ((10.95, .53, .66), (12.0, .25, .10), 18), 'volant': ((11.28, .62, .30), (11.60, .53, .06), 40), 'vth': ((11.12, .80, .80), (11.44, .53, .74), 40), 'vth2': ((11.05, .53, .66), (11.46, .53, .74), 40), 'vth3': ((11.30, .30, .70), (11.40, .53, .86), 45), 'plaque0': ((11.10, .53, .30), (11.6, .53, .08), 38), 'plaque': ((11.44, .69, .20), (11.565, .657, .137), 38), 'plaque2': ((11.42, .47, .17), (11.565, .40, .13), 38), 'volant2': ((11.42, .62, .16), (11.585, .665, .09), 45),
    'siege': ((11.75, .05, .75), (11.0, .62, -.05), 24), 'pylone': ((11.0, .22, .35), (11.45, -.02, -.32), 28), 'plafond': ((11.05, .35, .25), (11.6, -.05, .85), 24),
    'porte': ((11.5, .10, .35), (10.25, -.05, .05), 20), 'casquette': ((11.15, .45, .62), (11.9, .2, .33), 24), 'cote': ((11.2, .2, .55), (11.75, .95, .1), 22),
    'salle': ((5.3, -.35, .75), (2.6, .5, -.05), 18), 'fond': ((2.0, .1, .55), (-.6, -.05, .05), 22), 'console': ((4.25, -.25, .5), (4.3, .8, .0), 22), 'repos': ((9.0, -.1, .6), (6.0, .3, -.1), 18), 'pare_brise': ((10.95, .53, .66), (12.3, .35, .62), 24),
}
for m in bpy.data.materials:      # images de travail à jour, pas les copies du fichier
    if not m.use_nodes: continue
    for n in m.node_tree.nodes:
        if n.type == 'TEX_IMAGE' and n.image:
            f = os.path.join(RACINE, 'textures', 'finales', os.path.basename(n.image.filepath or n.image.name))
            if not os.path.exists(f): f = os.path.join(RACINE, 'textures', 'finales', n.image.name)
            if os.path.exists(f) and not n.image.name.startswith('web_'):
                if n.image.packed_file: n.image.unpack(method='REMOVE')
                n.image.filepath = f; n.image.reload()
for n in ('LUM_MISSION_1', 'LUM_MISSION_2', 'LUM_MISSION_3', 'LUM_REPOS_1', 'LUM_REPOS_2', 'LUM_ENTREE'):
    o = bpy.data.objects.get(n)
    if o: o.data.animation_data_clear(); o.data.energy = 12
so = bpy.data.objects.get('SOLEIL')
if so: so.data.energy = 3.0
if 'REND_SOL' in bpy.data.objects: bpy.data.objects['REND_SOL'].hide_render = True
S.render.engine = 'CYCLES'; S.cycles.samples = 48; S.cycles.use_denoising = True
p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'OPTIX'; p.get_devices()
for d in p.devices: d.use = d.type == 'OPTIX'
S.cycles.device = 'GPU'; S.render.resolution_x, S.render.resolution_y, S.render.resolution_percentage = 1400, 800, 100
S.render.image_settings.file_format = 'JPEG'; S.render.image_settings.quality = 90
S.view_settings.exposure = 2.2
c = bpy.data.cameras.new('APERCU'); o = bpy.data.objects.new('APERCU', c); S.collection.objects.link(o); S.camera = o; c.clip_start = .01
for v in VUES or V:
    oeil, but, f = V[v]; o.location = oeil; o.rotation_euler = (Vector(but) - Vector(oeil)).to_track_quat('-Z', 'Y').to_euler(); c.lens = f
    S.render.filepath = os.path.join(RACINE, 'rendus', 'matieres', f'{PRE}_{v}.jpg'); bpy.ops.render.render(write_still=True); print('VUE', S.render.filepath)
