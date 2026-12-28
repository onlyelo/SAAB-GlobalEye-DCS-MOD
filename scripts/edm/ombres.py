"""Ombres douces cuites du poste et de la cabine (occlusion ambiante) : creux, dessous et coins plus sombres, à la place de l'éclairage plat du jeu.
Une seule image pour tout, textures/finales/OMBRES_POSTE_roughmet.png, lue avec une deuxième couche de coordonnées, « Ombres ».
Cuisson (à refaire si la géométrie du poste change ; environ 1 min) : OMBRES=1 blender.exe -b blender/globaleye_edm.blend --python scripts/edm/exporter.py -- cockpit
puis node outils/textures/dds.mjs OMBRES. L'export normal relit les coordonnées dans textures/ombres_poste.bin ; une pièce qui a changé depuis reste sans ombre (signalée)."""
import bpy, bmesh, os, pickle, time, math
from array import array
NOM, COUCHE, TAILLE, PORTEE = 'OMBRES_POSTE_roughmet', 'Ombres', 4096, 0.9
BLANC = 2.5 / TAILLE                       # coin blanc de l'image : pièces sans ombre cuite
SANS = ('INT_FIL', 'INT_ECRANS', 'INT_VERRE', 'INT_VERRE_VTH', 'INT_VERRE_FUME', 'VERRE_PB_EAU', 'INT_LUMIERE')
def fichier(R): return os.path.join(R, 'textures', 'ombres_poste.bin')
def mats(o): return [s.material.name if s.material else '' for s in o.material_slots]
def couche(me):
    a = me.uv_layers.active; u = me.uv_layers.get(COUCHE)
    if not u:
        i = me.uv_layers.active_index if a else 0; u = me.uv_layers.new(name=COUCHE, do_init=False); u.data.foreach_set('uv', array('f', [BLANC]) * (2 * len(me.loops)))
        if a: me.uv_layers.active_index = i; me.uv_layers[i].active_render = True
    return me.uv_layers[COUCHE]

def appliquer(R, L):
    """L : pièces du poste. Donne à toutes la couche d'ombres."""
    T = pickle.load(open(fichier(R), 'rb')) if os.path.exists(fichier(R)) else {}; vus = 0; perdu = []
    for o in L:
        if o.type != 'MESH': continue
        t = T.get(o.name)
        if t and t[0] == len(o.data.loops):
            if o.data.users > 1: o.data = o.data.copy()
            couche(o.data).data.foreach_set('uv', array('f', (v / 65535 for v in t[1]))); vus += 1
        else:
            if t: perdu.append(o.name)
            couche(o.data)
    print('OMBRES', vus, 'pieces', 'A RECUIRE : ' + ' '.join(perdu[:12]) if perdu else '')

def cuire(R, L, S):
    t0 = time.time(); choix = []
    for o in L:
        if o.type != 'MESH' or not o.data.polygons: continue
        n = mats(o)
        if any(x in SANS for x in n if x != 'INT_FIL') and len(set(n)) == 1: continue
        if o.name.startswith(('EQUIPAGE', 'ESSUIE', 'PB_')): continue
        if sum(p.area for p in o.data.polygons) > .035: choix.append(o)
    print('CUISSON', len(choix), 'pieces', round(sum(p.area for o in choix for p in o.data.polygons)), 'm2')
    for o in bpy.data.objects: o.select_set(False)
    P = []; bpy.context.view_layer.update()
    for o in choix:                        # copies à plat, dépliées puis réunies ; « piece » et « boucle » gardent l'origine de chaque coin
        me = o.data.copy(); me.transform(o.matrix_world); n = mats(o)
        while me.uv_layers: me.uv_layers.remove(me.uv_layers[0])
        me.uv_layers.new(name=COUCHE); a = me.attributes.new('boucle', 'INT', 'CORNER'); a.data.foreach_set('value', range(len(me.loops))); a = me.attributes.new('piece', 'INT', 'CORNER'); a.data.foreach_set('value', [len(P)] * len(me.loops))
        fil = [i < len(n) and n[i] in SANS for i in range(max(1, len(n)))]; a = me.attributes.new('fil', 'BOOLEAN', 'FACE'); a.data.foreach_set('value', [fil[p.material_index] if p.material_index < len(fil) else False for p in me.polygons])
        me.materials.clear(); c = bpy.data.objects.new('CUIT', me); S.collection.objects.link(c); P.append(c)
    bpy.context.view_layer.update()
    for c in P: c.select_set(True)
    bpy.context.view_layer.objects.active = P[0]; bpy.ops.object.join(); c = P[0]; me = c.data
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_mode(type='FACE'); b = bmesh.from_edit_mesh(me); f1 = b.faces.layers.bool['fil']; pc = b.loops.layers.int['piece']; u = b.loops.layers.uv[COUCHE]
    for f in b.faces: f.select_set(not f[f1]); f.material_index = 0
    bmesh.update_edit_mesh(me); bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=0, area_weight=0, correct_aspect=False, scale_to_bounds=False); print('  deplie', round(time.time() - t0), 's')
    bpy.ops.uv.select_all(action='SELECT'); bpy.ops.uv.average_islands_scale(); b = bmesh.from_edit_mesh(me); u = b.loops.layers.uv[COUCHE]; pc = b.loops.layers.int['piece']
    for f in b.faces:                      # le poste de pilotage, vu de près, est deux fois plus fin que la cabine
        k = 2.0 if f.calc_center_median().x > 10.15 else 1.0
        for l in f.loops: l[u].uv *= k
    bmesh.update_edit_mesh(me); bpy.ops.uv.pack_islands(rotate=False, scale=True, margin_method='FRACTION', margin=.0007, shape_method='AABB'); print('  range', round(time.time() - t0), 's')
    b = bmesh.from_edit_mesh(me); u = b.loops.layers.uv[COUCHE]; f1 = b.faces.layers.bool['fil']
    for f in b.faces:
        for l in f.loops: l[u].uv = (BLANC, BLANC) if f[f1] else [.004 + .995 * v for v in l[u].uv]
    bmesh.update_edit_mesh(me); bpy.ops.object.mode_set(mode='OBJECT')
    img = bpy.data.images.new('CUISSON', TAILLE, TAILLE, float_buffer=False, is_data=True); img.generated_color = (1, 1, 1, 1)
    m = bpy.data.materials.new('CUISSON'); m.use_nodes = True; n = m.node_tree.nodes.new('ShaderNodeTexImage'); n.image = img; m.node_tree.nodes.active = n; me.materials.clear(); me.materials.append(m)
    # tout le reste fait de l'ombre, sauf les verres, l'équipage et les originaux
    for o in bpy.data.objects: o.hide_render = o is not c and (o.type != 'MESH' or o in choix or o not in L or o.name.startswith(('EQUIPAGE', 'PB_', 'ESSUIE')) or any('VERRE' in x for x in mats(o)))
    S.render.engine = 'CYCLES'; p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'OPTIX'; p.get_devices()
    for d in p.devices: d.use = d.type == 'OPTIX'
    S.cycles.device = 'GPU'; S.cycles.samples = 96; S.world.light_settings.distance = PORTEE
    bpy.ops.object.bake(type='AO', margin=5, use_clear=False); print('  cuit', round(time.time() - t0), 's')
    px = array('f', bytes(16 * TAILLE * TAILLE)); img.pixels.foreach_get(px)
    lut = [int(255 * (.62 + .38 * min(1, (k / 255) * 1.12) ** .95) + .5) / 255 for k in range(256)]
    for i in range(0, len(px), 4): v = lut[min(255, max(0, int(px[i] * 255 + .5)))]; px[i] = px[i + 1] = px[i + 2] = v
    for y in range(8):
        for x in range(8): j = 4 * (y * TAILLE + x); px[j] = px[j + 1] = px[j + 2] = 1
    img.pixels.foreach_set(px); img.filepath_raw = os.path.join(R, 'textures', 'finales', NOM + '.png'); img.file_format = 'PNG'; img.save()
    N = len(me.loops); bo, pi, uv = array('i', bytes(4 * N)), array('i', bytes(4 * N)), array('f', bytes(8 * N)); me.attributes['boucle'].data.foreach_get('value', bo); me.attributes['piece'].data.foreach_get('value', pi); me.uv_layers[COUCHE].data.foreach_get('uv', uv)
    T = {o.name: (len(o.data.loops), array('H', bytes(4 * len(o.data.loops)))) for o in choix}; A = [T[o.name][1] for o in choix]; som = [0.0] * len(choix); cpt = [0] * len(choix)
    for i in range(N):
        k = bo[i] * 2; a = A[pi[i]]; x, y = uv[2 * i], uv[2 * i + 1]; a[k] = min(65535, max(0, int(x * 65535 + .5))); a[k + 1] = min(65535, max(0, int(y * 65535 + .5)))
        if i % 7 == 0: som[pi[i]] += px[4 * (min(TAILLE - 1, int(y * TAILLE)) * TAILLE + min(TAILLE - 1, int(x * TAILLE)))]; cpt[pi[i]] += 1
    pickle.dump(T, open(fichier(R), 'wb')); print('SOMBRES (sens des faces ?)', sorted((round(s / max(1, q), 2), o.name) for s, q, o in zip(som, cpt, choix))[:14]); print('CUISSON FINIE', round(time.time() - t0), 's')
