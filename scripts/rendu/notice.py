"""Images de la notice. Prepare (processeur) puis calcule des scenes deja faites : plans du teaser et vues de studio.py, avec l'avion a jour.
  B=logiciels/blender-4.5.18-windows-x64/blender.exe ; Z=export/notice_rendus (hors git)
  1) $B -b blender/globaleye_edm.blend --python scripts/rendu/avion_detaille.py -- $Z/avion.blend
  2) $B -b $Z/avion.blend --python scripts/rendu/notice.py -- preparer plan08|plan31|v06_poste...   -> $Z/<nom>.blend
  3) $B -b $Z/plan08.blend --python scripts/rendu/notice.py -- calculer image=28 l=2400 h=2030 ech=256 seuil=.012 zoom=1 dx=0 dy=0 sortie=plan08.png [cpu=1]"""
import bpy, sys, os, time
A = sys.argv[sys.argv.index('--') + 1:]; R = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')); Z = os.path.join(R, 'export', 'notice_rendus')
def lire(p): return open(p, encoding='utf8').read()
def change(t, a, b): assert a in t, a; return t.replace(a, b)
if A[0] == 'preparer':
    nom = A[1]; dest = os.path.join(Z, nom + '.blend'); sauve = 'bpy.ops.wm.save_as_mainfile(filepath=%r, compress=False, copy=True)' % dest; debut = sys.argv[:sys.argv.index('--') + 1]
    if nom.startswith('plan'):
        vol = nom in ('plan10', 'plan11', 'plan15', 'plan23', 'plan29', 'plan31', 'plan36', 'plan52'); f = os.path.join(R, 'export', 'teaser', 'plans', 'vol.py' if vol else 'sol.py'); t = lire(f)
        t = change(t, "filepath=os.path.join(T, nom + '.blend')" if vol else "filepath=os.path.join(SORTIE, PLAN_SOL + '.blend')", 'filepath=%r' % dest); sys.argv = debut + [nom]
    else:
        f = os.path.join(R, 'scripts', 'rendu', 'studio.py'); t = lire(f); sys.argv = debut + [nom, 'final']
        t = change(t, 't0 = time.time(); bpy.ops.render.render(write_still=True)', 't0 = time.time(); ' + sauve)
    __file__ = f; exec(compile(t, f, 'exec')); print('PRET', nom)
else:
    o = dict(x.split('=', 1) for x in A[1:]); S = bpy.context.scene; r, c = S.render, S.cycles; L, H = int(o.get('l', 2400)), int(o.get('h', 1350)); cpu = 'cpu' in o
    if cpu: c.device = 'CPU'; c.denoising_use_gpu = False; r.threads_mode = 'FIXED'; r.threads = int(o['cpu'])
    else:
        p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'OPTIX'; p.get_devices(); c.device = 'GPU'; c.denoising_use_gpu = True
        for d in p.devices: d.use = d.type == 'OPTIX'
    r.resolution_x, r.resolution_y, r.resolution_percentage = L, H, 100; c.samples = int(o.get('ech', 256)); c.use_adaptive_sampling = True; c.adaptive_threshold = float(o.get('seuil', .012)); c.texture_limit_render = o.get('textures', '2048' if L < 1000 else '4096')
    r.use_motion_blur = r.use_motion_blur and o.get('bouge', '1') == '1'; W = H * 16 // 9   # largeur de l'image 16:9 d'origine : les flous du montage la suivent
    if 'pas' in o: c.volume_step_rate = float(o['pas'])
    if 'expo' in o: S.view_settings.exposure += float(o['expo'])
    if S.node_tree:
        for n in S.node_tree.nodes:
            if n.type == 'BLUR': n.size_x = n.size_y = max(1, W // 5)
            if n.name == 'AIR': n.inputs[2].default_value = n.inputs[3].default_value = n['force'] * 4 * W / 960
    S.frame_set(int(o.get('image', S.frame_current))); k = S.camera.data   # hauteur du cadre d'origine gardee, les cotes sont coupes
    k.sensor_height = k.sensor_width * 9 / 16 if k.sensor_fit != 'VERTICAL' else k.sensor_height; k.sensor_fit = 'VERTICAL'; k.sensor_height /= float(o.get('zoom', 1))
    k.shift_x += float(o.get('dx', 0)); k.shift_y += float(o.get('dy', 0))
    s = os.path.join(Z, o.get('sortie', os.path.basename(bpy.data.filepath)[:-6] + '.png')); r.filepath = s; r.image_settings.file_format = 'PNG'; t0 = time.time(); bpy.ops.render.render(write_still=True); print('MESURE', os.path.basename(s), L, H, round(time.time() - t0), 's')
