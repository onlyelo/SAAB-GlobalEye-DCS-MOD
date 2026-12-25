"""Belles images de l'avion (Cycles). Blender 4.5 :
  blender.exe -b blender/globaleye_edm.blend --python scripts/rendu/studio.py -- <vue> [final]
Sans « final » : essai rapide. Sorties dans rendus/belles/. Rien n'est enregistré dans le .blend."""
import bpy, sys, os, math, random, time
from mathutils import Vector, Matrix, Euler
A = sys.argv[sys.argv.index('--') + 1:]
VUE, FINAL = A[0], 'final' in A
RACINE = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
S = bpy.data.scenes['Scene']; bpy.context.window.scene = S
C = bpy.data.collections; O = bpy.data.objects
random.seed(4)
for n in ('_CONSTRUCTION', 'RENDU', 'CONNECTEURS_COCKPIT'):
    for o in list(C[n].all_objects): O.remove(o)
for o in list(S.collection.objects): O.remove(o)

# ------------------------------------------------------------ avion
def pose(valeurs):
    """Pose chaque piece mobile : {argument: valeur}. 0 par defaut."""
    for o in list(S.collection.all_objects):
        for d in (o, o.data):
            if not d or not getattr(d, 'animation_data', None) or not d.animation_data.action: continue
            act = d.animation_data.action; arg = act.name.split('_')[0]
            f = 100 + 100 * valeurs.get(int(arg), 0) if arg.isdigit() else 100
            for c in act.fcurves:
                v = c.evaluate(f)
                try:
                    p = d.path_resolve(c.data_path)
                    if hasattr(p, '__len__'): p[c.array_index] = v
                    else: setattr(d, c.data_path, v)
                except Exception: pass
            d.animation_data_clear()
    bpy.context.view_layer.update()

def textures(peau):
    for i in bpy.data.images:
        if i.name.startswith('web_PEAU_'):
            n = i.name[4:].split('_4k')[0]
            if n.endswith('_col') and peau not in ('tout',) and n not in peau: continue
            p = os.path.join(RACINE, 'textures', 'finales', n + '.png')
            esp = i.colorspace_settings.name
            if n.endswith('_col'): i.filepath = p; i.reload(); i.colorspace_settings.name = esp

def antennes():
    """Panneaux radar bien plats : normales ponderees par la surface."""
    for o in C['RADAR'].objects:
        if o.name.startswith('RADAR_ANTENNE'):
            m = o.modifiers.new('plat', 'WEIGHTED_NORMAL'); m.weight = 100; m.keep_sharp = True

def emission(nom, force):
    m = bpy.data.materials.get(nom)
    if m: next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED').inputs['Emission Strength'].default_value = force

FEUX = {}
def lampes(**k):
    """Force par type de feu (multiplie les candelas du modele) ; 0 = eteint."""
    for o in list(S.collection.all_objects):
        if o.type != 'LIGHT' or 'feu' not in o: continue
        f = k.get(o['feu'], 0)
        if f <= 0: o.hide_render = True; continue
        o.data.energy = o['cd'] * 4 * math.pi * f; o.data.use_custom_distance = False
        o.data.shadow_soft_size = max(o.data.shadow_soft_size, 0.03)

# ------------------------------------------------------------ outils
class N:
    """Raccourci pour ecrire des materiaux."""
    def __init__(s, t): s.t = t; t.nodes.clear()
    def __call__(s, typ, _e=None, **k):
        n = s.t.nodes.new(typ)
        for a, v in k.items(): setattr(n, a, v)
        for a, v in (_e or {}).items():
            i = n.inputs[a]
            if isinstance(v, bpy.types.NodeSocket): s.t.links.new(v, i)
            else: i.default_value = v
        return n
    def math(s, op, a, b=0.0, c=0.0, clamp=False):
        return s('ShaderNodeMath', {0: a, 1: b, 2: c}, operation=op, use_clamp=clamp).outputs[0]
    def rampe(s, f, pts, interp='LINEAR'):
        n = s('ShaderNodeValToRGB', {0: f}); e = n.color_ramp; e.interpolation = interp
        while len(e.elements) < len(pts): e.elements.new(0.5)
        for x, (p, c) in zip(e.elements, pts):
            x.position = p; x.color = c if len(c) == 4 else (*c, 1)
        return n.outputs[0]
    def mel(s, f, a, b, mode='MIX'):
        n = s('ShaderNodeMix', data_type='RGBA', blend_type=mode)
        for i, v in ((0, f), (6, a), (7, b)):
            if isinstance(v, bpy.types.NodeSocket): s.t.links.new(v, n.inputs[i])
            else: n.inputs[i].default_value = v if i == 0 or len(v) == 4 else (*v, 1)
        return n.outputs[2]
    def bruit(s, v, ech, det=6, rug=0.55, dist=0.0, dim='3D'):
        return s('ShaderNodeTexNoise', {'Vector': v, 'Scale': ech, 'Detail': det, 'Roughness': rug, 'Distortion': dist}, noise_dimensions=dim).outputs[0]

def mat(nom):
    m = bpy.data.materials.new(nom); m.use_nodes = True; return m, N(m.node_tree)

def objet(nom, verts, faces, m=None):
    me = bpy.data.meshes.new(nom); me.from_pydata(verts, [], faces); me.update()
    o = O.new(nom, me); S.collection.objects.link(o)
    if m: me.materials.append(m)
    return o
def plan(nom, x0, y0, x1, y1, z, m): return objet(nom, [(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)], [(0, 1, 2, 3)], m)
def pave(nom, lo, hi, m):
    v = [(x, y, z) for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]
    return objet(nom, v, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], m)

def brume(k, g, couleur, dist, maxi=0.95):
    """Fond l'objet dans la brume selon la distance a la camera."""
    d = k('ShaderNodeCameraData').outputs['View Distance']
    f = k.math('MULTIPLY', k.math('SUBTRACT', 1.0, k.math('EXPONENT', k.math('DIVIDE', d, -dist))), maxi)
    rayon = k('ShaderNodeLightPath').outputs['Is Camera Ray']
    e = k('ShaderNodeEmission', {'Color': (*couleur, 1), 'Strength': 1.0})
    return k('ShaderNodeMixShader', {0: k.math('MULTIPLY', f, rayon), 1: g, 2: e.outputs[0]}).outputs[0]

def ciel(haut, azimut, force=0.12, air=1.0, poussiere=1.0, taille=0.545, soleil=1.0, nuages=0.0, alt=0.0, graine=0.0, ench=2.2, teinte_ciel=None):
    """Ciel physique + cirrus proceduraux. azimut en degres depuis l'avant de l'avion (x), vers la gauche (y)."""
    w = bpy.data.worlds.new('CIEL'); S.world = w; w.use_nodes = True; k = N(w.node_tree)
    s = k('ShaderNodeTexSky', sky_type='NISHITA', sun_elevation=math.radians(haut), sun_rotation=math.radians(90 - azimut), sun_size=math.radians(taille),
          sun_intensity=soleil, air_density=air, dust_density=poussiere, altitude=alt, ozone_density=1.5)
    c = s.outputs[0]
    if nuages:
        v = k('ShaderNodeTexCoord').outputs['Generated']; x = k('ShaderNodeSeparateXYZ', {0: v})
        z = k.math('ADD', k.math('MAXIMUM', x.outputs[2], 0.0), 0.12)
        p = k('ShaderNodeCombineXYZ', {0: k.math('DIVIDE', x.outputs[0], z), 1: k.math('DIVIDE', x.outputs[1], z), 2: graine}).outputs[0]
        et = k('ShaderNodeMapping', {'Vector': p, 'Scale': (0.55, 1.25, 1), 'Rotation': (0, 0, 0.6)}).outputs[0]
        n1 = k.bruit(et, 0.9, 12, 0.62, 0.55); n2 = k.bruit(p, 0.28, 4, 0.5)
        f = k.math('MULTIPLY', k.rampe(n1, [(0.46, (0, 0, 0)), (0.78, (1, 1, 1))]), k.rampe(n2, [(0.40, (0, 0, 0)), (0.62, (1, 1, 1))]))
        f = k.math('MULTIPLY', k.math('MULTIPLY', f, nuages), k.rampe(x.outputs[2], [(0.0, (0, 0, 0)), (0.10, (1, 1, 1))]))
        # nuage = ciel eclairci, teinte par le soleil bas
        sansdisque = k('ShaderNodeTexSky', sky_type='NISHITA', sun_elevation=math.radians(haut), sun_rotation=math.radians(90 - azimut), sun_disc=False, air_density=air, dust_density=poussiere, altitude=alt)
        clair = k('ShaderNodeVectorMath', {0: sansdisque.outputs[0], 'Scale': ench}, operation='SCALE').outputs[0]
        teinte = (1.0, 0.72, 0.52) if haut < 9 else (1.0, 0.98, 0.95)
        clair = k.mel(1.0, k.mel(0.55, clair, k.mel(1.0, k('ShaderNodeRGBToBW', {0: clair}).outputs[0], teinte, 'MULTIPLY')), (1, 1, 1))
        c = k.mel(f, c, clair)
    if teinte_ciel is None: teinte_ciel = (1.0, 0.84, 1.0) if haut < 9 else (1, 1, 1)
    c = k.mel(1.0, c, teinte_ciel, 'MULTIPLY')
    bg = k('ShaderNodeBackground', {0: c, 1: force}); k('ShaderNodeOutputWorld', {0: bg.outputs[0]})

def camera(pos, cible, focale, f=None, net=None, roulis=0.0, format=(3840, 2160)):
    d = bpy.data.cameras.new('CAM'); o = O.new('CAM', d); S.collection.objects.link(o); S.camera = o
    pos, cible = Vector(pos), Vector(cible)
    q = (cible - pos).to_track_quat('-Z', 'Y'); o.rotation_mode = 'QUATERNION'
    o.rotation_quaternion = q @ Euler((0, 0, math.radians(roulis))).to_quaternion(); o.location = pos
    d.lens = focale; d.clip_end = 200000; d.clip_start = 0.02
    if f:
        d.dof.use_dof = True; d.dof.aperture_fstop = f; d.dof.focus_distance = (Vector(net or cible) - pos).length; d.dof.aperture_blades = 9
    S.render.resolution_x, S.render.resolution_y = format
    return o

def surface(nom, centre, vers, l, h, w, couleur=(1, 1, 1), cache=True):
    d = bpy.data.lights.new(nom, 'AREA'); d.shape = 'RECTANGLE'; d.size, d.size_y, d.energy, d.color = l, h, w, couleur
    o = O.new(nom, d); S.collection.objects.link(o); o.location = centre
    o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (Vector(vers) - Vector(centre)).to_track_quat('-Z', 'Y')
    if cache: o.visible_camera = False
    return o

def sol_avion():
    """Altitude du sol sous les roues."""
    dg = bpy.context.evaluated_depsgraph_get(); z = 9
    for o in O:
        if o.name.startswith(('ROUE_PRINC', 'ROUE_AV')):
            z = min(z, min((o.matrix_world @ v.co).z for v in o.data.vertices)) if o.name.startswith('ROUE_PRINC') else z
    return z + 0.012

def incliner(roulis=0, tangage=0, cap=0):
    """Penche l'avion en vol (autour du centre)."""
    e = O.new('AVION', None); S.collection.objects.link(e)
    for o in list(C['Export'].all_objects) + list(C['LUMIERES_EXT'].objects) + list(C['LUMIERES_INT'].objects):
        if o.parent is None: o.parent = e
    e.rotation_euler = Euler((math.radians(roulis), math.radians(-tangage), math.radians(cap)), 'XYZ')
    bpy.context.view_layer.update(); return e

# ------------------------------------------------------------ decors
def beton(z, mouille=0.0, brum=((0.5, 0.55, 0.62), 2500), lignes=True, rayon=6000):
    m, k = mat('BETON')
    p = k('ShaderNodeNewGeometry').outputs['Position']; x = k('ShaderNodeSeparateXYZ', {0: p})
    def joint(c, pas, larg):  # 1 sur le joint
        t = k.math('ABSOLUTE', k.math('SUBTRACT', k.math('FRACT', k.math('ADD', k.math('DIVIDE', c, pas), 0.31)), 0.5))
        return k.math('GREATER_THAN', t, 0.5 - larg / pas / 2)
    j = k.math('MAXIMUM', joint(x.outputs[0], 6.0, 0.028), joint(x.outputs[1], 6.0, 0.028))
    dalle = k('ShaderNodeTexWhiteNoise', {'Vector': k('ShaderNodeVectorMath', {0: k('ShaderNodeVectorMath', {0: p, 1: (1 / 6, 1 / 6, 0)}, operation='MULTIPLY').outputs[0], 1: (0.81, 0.81, 0)}, operation='ADD').outputs[0]}, noise_dimensions='3D')
    fl = k('ShaderNodeVectorMath', {0: k('ShaderNodeVectorMath', {0: k('ShaderNodeVectorMath', {0: p, 1: (1 / 6, 1 / 6, 0)}, operation='MULTIPLY').outputs[0], 1: (0.81, 0.81, 0)}, operation='ADD').outputs[0]}, operation='FLOOR').outputs[0]
    k.t.links.new(fl, dalle.inputs['Vector'])
    gros, moyen, fin = k.bruit(p, 0.11, 8, 0.6), k.bruit(p, 1.7, 8, 0.65, 0.3), k.bruit(p, 95, 5, 0.7)
    c = k.rampe(moyen, [(0.30, (0.20, 0.195, 0.185)), (0.52, (0.30, 0.295, 0.28)), (0.72, (0.37, 0.362, 0.345))])
    c = k.mel(0.55, c, k.rampe(gros, [(0.35, (0.62, 0.61, 0.60)), (0.65, (1, 1, 1))]), 'MULTIPLY')
    c = k.mel(0.22, c, k('ShaderNodeRGBToBW', {0: dalle.outputs[1]}).outputs[0], 'OVERLAY')
    c = k.mel(0.35, c, k.rampe(fin, [(0.3, (0.55, 0.55, 0.55)), (0.65, (1, 1, 1))]), 'MULTIPLY')
    tache = k.rampe(k.bruit(p, 0.55, 5, 0.6, 1.2), [(0.62, (0, 0, 0)), (0.72, (1, 1, 1))])
    c = k.mel(k.math('MULTIPLY', tache, 0.5), c, (0.07, 0.068, 0.065))
    # traces de pneus dans l'axe
    ty = k.math('ABSOLUTE', k.math('SUBTRACT', k.math('ABSOLUTE', k.math('ADD', x.outputs[1], k.math('MULTIPLY', k.math('SUBTRACT', gros, 0.5), 1.2))), 1.85))
    tr = k.math('MULTIPLY', k.rampe(ty, [(0.0, (1, 1, 1)), (0.55, (0, 0, 0))]), k.rampe(k.bruit(k('ShaderNodeMapping', {'Vector': p, 'Scale': (0.12, 3, 1)}).outputs[0], 1.0, 5), [(0.42, (0, 0, 0)), (0.7, (1, 1, 1))]))
    c = k.mel(k.math('MULTIPLY', tr, 0.55), c, (0.035, 0.034, 0.033))
    peint = 0.0
    if lignes:
        us = k.rampe(k.bruit(p, 5, 9, 0.75), [(0.36, (0, 0, 0)), (0.46, (1, 1, 1))])
        ax = k.math('ABSOLUTE', x.outputs[1])
        jaune = k.math('MULTIPLY', k.math('LESS_THAN', ax, 0.075), us)
        bord = k.math('MULTIPLY', k.math('MAXIMUM', k.math('LESS_THAN', k.math('ABSOLUTE', k.math('SUBTRACT', ax, 23.0)), 0.075), k.math('LESS_THAN', k.math('ABSOLUTE', k.math('SUBTRACT', ax, 23.35)), 0.075)), us)
        peint = k.math('MAXIMUM', jaune, bord); c = k.mel(peint, c, (0.62, 0.40, 0.035))
    c = k.mel(j, c, (0.03, 0.03, 0.03))
    r = k.math('ADD', k.math('MULTIPLY', moyen, 0.3), 0.55); r = k.mel(tache, r, (0.35, 0.35, 0.35))
    haut = k.math('ADD', k.math('MULTIPLY', fin, 0.35), k.math('MULTIPLY', moyen, 1.4)); haut = k.math('SUBTRACT', haut, k.math('MULTIPLY', j, 2.0))
    bosse = k('ShaderNodeBump', {'Height': haut, 'Strength': 0.35, 'Distance': 0.01})
    b = k('ShaderNodeBsdfPrincipled', {'Base Color': c, 'Roughness': r, 'Normal': bosse.outputs[0]})
    if mouille:
        fl = k.rampe(k.math('ADD', k.math('MULTIPLY', k.bruit(p, 0.16, 6, 0.55, 0.4), 0.8), k.math('MULTIPLY', moyen, 0.2)), [(0.60 - 0.22 * mouille, (0, 0, 0)), (0.66 - 0.14 * mouille, (1, 1, 1))])
        humide = k.mel(1.0, c, (0.42, 0.42, 0.44), 'MULTIPLY')
        fr = k.mel(fl, (0.33, 0.33, 0.33), (0.03, 0.03, 0.03))
        nb = k('ShaderNodeBump', {'Height': haut, 'Strength': k.math('SUBTRACT', 0.30, k.math('MULTIPLY', fl, 0.295)), 'Distance': 0.01})
        b = k('ShaderNodeBsdfPrincipled', {'Base Color': humide, 'Roughness': fr, 'Normal': nb.outputs[0], 'IOR': 1.36})
    k('ShaderNodeOutputMaterial', {0: brume(k, b.outputs[0], *brum)})
    return plan('SOL', -rayon, -60, rayon, 60, z, m)

def campagne(z, brum, graine=0.0):
    m, k = mat('HERBE')
    p = k('ShaderNodeNewGeometry').outputs['Position']
    c = k.rampe(k.bruit(p, 0.03, 8, 0.6), [(0.35, (0.055, 0.075, 0.022)), (0.5, (0.10, 0.115, 0.035)), (0.66, (0.19, 0.165, 0.07))])
    c = k.mel(0.7, c, k.rampe(k.bruit(p, 6, 6, 0.75), [(0.3, (0.45, 0.45, 0.45)), (0.7, (1.2, 1.2, 1.1))]), 'MULTIPLY')
    b = k('ShaderNodeBsdfPrincipled', {'Base Color': c, 'Roughness': 0.95, 'Specular IOR Level': 0.1, 'Normal': k('ShaderNodeBump', {'Height': k.bruit(p, 9, 6, 0.8), 'Strength': 1.0, 'Distance': 0.25}).outputs[0]})
    k('ShaderNodeOutputMaterial', {0: brume(k, b.outputs[0], *brum)})
    plan('HERBE', -30000, -30000, 30000, 30000, z - 0.12, m)
    # rideau d'arbres : houppiers aleatoires instancies
    ma, k = mat('ARBRE'); p = k('ShaderNodeNewGeometry').outputs['Position']
    al = k('ShaderNodeObjectInfo').outputs['Random']
    c = k.mel(al, (0.022, 0.040, 0.012), (0.055, 0.066, 0.020))
    b = k('ShaderNodeBsdfPrincipled', {'Base Color': k.mel(0.8, c, k.rampe(k.bruit(p, 1.3, 6, 0.8), [(0.3, (0.3, 0.3, 0.3)), (0.7, (1.4, 1.4, 1.2))]), 'MULTIPLY'), 'Roughness': 0.9, 'Specular IOR Level': 0.1})
    k('ShaderNodeOutputMaterial', {0: brume(k, b.outputs[0], *brum)})
    from mathutils import noise
    modeles = []
    for i in range(6):
        import bmesh
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=5, radius=1)
        for v in bm.verts:
            n = v.co.normalized(); q = n * 1.7 + Vector((i * 7.3, 0, 0))
            r = 1 + 0.38 * noise.noise(q) + 0.24 * noise.noise(q * 2.7) + 0.17 * noise.noise(q * 6.5) + 0.11 * noise.noise(q * 15)
            v.co = Vector((n.x * r, n.y * r, n.z * r * 1.25 + 1.15))
        me = bpy.data.meshes.new('ARBRE'); bm.to_mesh(me); bm.free(); me.materials.append(ma)
        for f in me.polygons: f.use_smooth = True
        modeles.append(me)
    col = C.new('ARBRES'); S.collection.children.link(col)
    for cote in (1, -1):
        for rang in range(3):
            y0 = cote * (260 + rang * 14 + 120 * (cote < 0))
            x = -2600
            while x < 2600:
                x += random.uniform(3.5, 9) * (1 + abs(x) / 900)
                if noise.noise(Vector((x * 0.006, cote * 9 + graine, 0))) < -0.28: continue
                o = O.new('A', random.choice(modeles)); col.objects.link(o); t = random.uniform(4.5, 8.5)
                o.location = (x, y0 + random.uniform(-9, 9), z - 0.8); o.scale = (t * random.uniform(.7, 1.05), t * random.uniform(.7, 1.05), t * random.uniform(.75, 1.15)); o.rotation_euler = (0, 0, random.uniform(0, 6.28))

def collines(z, brum, haut=420, graine=0.0, dist=9000):
    from mathutils import noise
    m, k = mat('COLLINE')
    p = k('ShaderNodeNewGeometry').outputs['Position']
    b = k('ShaderNodeBsdfPrincipled', {'Base Color': k.rampe(k.bruit(p, 0.004, 8, 0.65), [(0.35, (0.03, 0.05, 0.02)), (0.65, (0.12, 0.12, 0.06))]), 'Roughness': 1.0, 'Specular IOR Level': 0.0})
    k('ShaderNodeOutputMaterial', {0: brume(k, b.outputs[0], *brum)})
    for c in range(3):
        n, rg = 720, 14; v, f = [], []; R = dist * (1 + c * 0.55)
        for i in range(n):
            a = i / n * 2 * math.pi
            h = haut * (0.55 + 0.6 * c) * max(0.06, 0.5 + 0.9 * noise.fractal(Vector((math.cos(a) * 3.1, math.sin(a) * 3.1, graine + c * 5)), 0.9, 2.1, 7))
            for j in range(rg):
                t = j / (rg - 1); r = R + 1800 * t
                hh = h * math.sin(t * math.pi / 2) * (1 + 0.16 * noise.noise(Vector((math.cos(a) * 40, math.sin(a) * 40, t * 4 + c))) * (1 - t))
                v.append((r * math.cos(a), r * math.sin(a), z - 3 + hh))
        for i in range(n):
            for j in range(rg - 1):
                q = (i + 1) % n; f.append((i * rg + j, q * rg + j, q * rg + j + 1, i * rg + j + 1))
        o = objet('COLLINE', v, f, m)
        for x in o.data.polygons: x.use_smooth = True

def aeroport(z, brum, nuit=False, y=95):
    """Hangars et mats au loin, cote gauche de l'avion (y positif)."""
    def simple(nom, coul, r, em=0.0, me=0.0):
        m, k = mat(nom)
        p = k('ShaderNodeNewGeometry').outputs['Position']
        c = k.mel(0.5, coul, k.rampe(k.bruit(p, 0.7, 7, 0.7), [(0.3, (0.6, 0.6, 0.6)), (0.7, (1, 1, 1))]), 'MULTIPLY')
        b = k('ShaderNodeBsdfPrincipled', {'Base Color': c, 'Roughness': r, 'Metallic': me, 'Emission Color': (*coul, 1), 'Emission Strength': em})
        k('ShaderNodeOutputMaterial', {0: brume(k, b.outputs[0], *brum)}); return m
    mur, toit, porte = simple('MUR', (0.42, 0.44, 0.45), 0.6), simple('TOIT', (0.22, 0.25, 0.27), 0.45), simple('PORTE_H', (0.30, 0.34, 0.37), 0.5)
    lum = simple('LUM', (1.0, 0.82, 0.58), 0.5, 6.0 if nuit else 0.0); bande = simple('BANDE', (0.55, 0.62, 0.66), 0.3, 1.6 if nuit else 0.0); dedans = simple('DEDANS', (1.0, 0.86, 0.66), 0.8, 1.1 if nuit else 0.0)
    for i, x in enumerate((-150, -72, 6, 84)):
        L, P, H, F = 68, 52, 14, 19.5
        v, f = [], []; n = 18
        for j in range(n + 1):
            t = j / n; yy = 0; xx = x - L / 2 + L * t; h = H + (F - H) * math.sin(math.pi * t)
            v += [(xx, y, z + h), (xx, y + P, z + h)]
        f = [(2 * j, 2 * j + 2, 2 * j + 3, 2 * j + 1) for j in range(n)]
        objet('TOIT', v, f, toit)
        av = [(x - L / 2, y + 0.5, z)] + [(a[0], y + 0.5, a[2]) for a in v[::2]] + [(x + L / 2, y + 0.5, z)]
        objet('FACADE', av, [tuple(range(len(av)))], mur)
        pave('COTE', (x - L / 2, y + 0.5, z), (x - L / 2 + 0.4, y + P, z + H), mur); pave('COTE', (x + L / 2 - 0.4, y + 0.5, z), (x + L / 2, y + P, z + H), mur)
        for q in range(8):
            xa = x - 29 + q * 7.25
            ouvert = nuit and i in (1, 2) and q in (3, 4)
            pave('VANTAIL', (xa + 0.06, y + 0.1 + 0.25 * (q % 2), z), (xa + 7.19, y + 0.35 + 0.25 * (q % 2), z + 12.2), dedans if ouvert else porte)
            pave('VITRE', (xa + 0.5, y + 0.04, z + 9.2), (xa + 6.7, y + 0.09 + 0.25 * (q % 2), z + 11.2), bande)
        if nuit:
            for q in (-26, 0, 26): pave('PROJ', (x + q - .5, y - .6, z + 13.0), (x + q + .5, y - .1, z + 13.3), lum); surface('P', (x + q, y - 1, z + 12.9), (x + q, y - 14, z), 1, .4, 1500, (1, .80, .55))
    for x in range(-260, 300, 65):
        pave('MAT', (x - .14, y - 22, z), (x + .14, y - 21.7, z + 17), mur)
        pave('TETE', (x - 1.3, y - 22.4, z + 17), (x + 1.3, y - 21.4, z + 17.35), lum if nuit else toit)
        if nuit: surface('M', (x, y - 22.6, z + 16.9), (x, y - 48, z), 2.2, .6, 2600, (1, .84, .62))

def mer(z, brum, vagues=1.0):
    m, k = mat('MER')
    p = k('ShaderNodeNewGeometry').outputs['Position']
    q = k('ShaderNodeMapping', {'Vector': p, 'Scale': (1, 0.42, 1), 'Rotation': (0, 0, 0.5)}).outputs[0]
    h = k.math('ADD', k.math('MULTIPLY', k.bruit(q, 0.012, 9, 0.62, 0.3), 9.0), k.math('MULTIPLY', k.bruit(q, 0.11, 9, 0.68, 0.2), 1.6))
    moutons = k.math('MULTIPLY', k.rampe(k.bruit(q, 0.055, 12, 0.78, 0.5), [(0.655, (0, 0, 0)), (0.70, (1, 1, 1))]), k.rampe(k.bruit(p, 0.0016, 3), [(0.42, (0, 0, 0)), (0.62, (1, 1, 1))]))
    c = k.mel(k.bruit(p, 0.0009, 5), (0.004, 0.022, 0.040), (0.010, 0.060, 0.078))
    b = k('ShaderNodeBsdfPrincipled', {'Base Color': k.mel(moutons, c, (0.75, 0.80, 0.82)), 'Roughness': k.mel(moutons, (0.13, 0.13, 0.13), (0.7, 0.7, 0.7)), 'IOR': 1.33, 'Normal': k('ShaderNodeBump', {'Height': h, 'Strength': 0.55 * vagues, 'Distance': 1.0}).outputs[0]})
    k('ShaderNodeOutputMaterial', {0: brume(k, b.outputs[0], *brum)})
    plan('MER', -90000, -90000, 90000, 90000, z, m)

def mer_de_nuages(z0, z1, ech=0.0016, dens=0.03, couvre=0.5, etendue=14000, centre=(0, 0), pas=None, aniso=0.35, graine=0.0, bord=0.35):
    m, k = mat('NUAGES')
    p = k('ShaderNodeNewGeometry').outputs['Position']; x = k('ShaderNodeSeparateXYZ', {0: p})
    q = k('ShaderNodeVectorMath', {0: p, 1: (graine * 1000, 0, 0)}, operation='ADD').outputs[0]
    q = k('ShaderNodeMapping', {'Vector': q, 'Scale': (1, 1, 1.35)}).outputs[0]
    h = k.math('DIVIDE', k.math('SUBTRACT', x.outputs[2], z0), z1 - z0)
    base = k.bruit(q, ech, 3, 0.5, 0.0); det = k.bruit(q, ech * 7, 9, 0.62, 0.0)
    f = k.math('ADD', k.math('MULTIPLY', base, 1.0), k.math('MULTIPLY', k.math('SUBTRACT', det, 0.5), 0.42))
    seuil = k.math('ADD', 1 - couvre, k.math('MULTIPLY', k.math('POWER', k.math('MAXIMUM', h, 0.0), 1.4), bord))
    d = k.math('MULTIPLY', k.math('SUBTRACT', f, seuil), 9.0, clamp=True)
    v = k('ShaderNodeVolumePrincipled', {'Color': (0.985, 0.985, 0.985, 1), 'Density': k.math('MULTIPLY', d, dens), 'Anisotropy': aniso})
    k('ShaderNodeOutputMaterial', {1: v.outputs[0]})
    m.cycles.volume_step_rate = 1.0 if pas is None else pas
    return pave('NUAGES', (centre[0] - etendue, centre[1] - etendue, z0), (centre[0] + etendue, centre[1] + etendue, z1), m)

# ------------------------------------------------------------ rendu
def rendre(expo=0.0, ech=768, contraste='AgX - Medium High Contrast', halo=0.35, seuil_halo=2.0, vign=0.25, vol=0, blanc=6500):
    p = bpy.context.preferences.addons['cycles'].preferences; p.compute_device_type = 'OPTIX'; p.get_devices()
    for d in p.devices: d.use = d.type == 'OPTIX'
    r, c = S.render, S.cycles; r.engine = 'CYCLES'; c.device = 'GPU'
    c.samples = ech if FINAL else 48; c.use_adaptive_sampling = True; c.adaptive_threshold = 0.006 if FINAL else 0.06
    c.use_denoising = True; c.denoiser = 'OPENIMAGEDENOISE'; c.denoising_use_gpu = True; c.denoising_input_passes = 'RGB_ALBEDO_NORMAL'; c.denoising_prefilter = 'ACCURATE'
    c.max_bounces = 14; c.diffuse_bounces = 5; c.glossy_bounces = 8; c.transmission_bounces = 12; c.transparent_max_bounces = 32; c.volume_bounces = vol
    c.sample_clamp_indirect = 8; c.blur_glossy = 0.4; c.caustics_reflective = False; c.caustics_refractive = False
    c.volume_max_steps = 512 if FINAL else 96
    r.use_persistent_data = False; r.resolution_percentage = 100 if FINAL else 25
    S.view_settings.view_transform = 'AgX'; S.view_settings.look = contraste; S.view_settings.exposure = expo; S.view_settings.gamma = 1.0
    S.view_settings.use_white_balance = blanc != 6500; S.view_settings.white_balance_temperature = blanc
    r.image_settings.file_format = 'PNG'; r.image_settings.color_depth = '8'; r.image_settings.compression = 20; r.film_transparent = False
    S.use_nodes = True; t = S.node_tree; t.nodes.clear()
    rl = t.nodes.new('CompositorNodeRLayers'); rl.scene = S; s = rl.outputs[0]
    if halo:
        g = t.nodes.new('CompositorNodeGlare'); g.glare_type = 'BLOOM'; g.quality = 'HIGH'
        for a, v in (('Threshold', seuil_halo), ('Strength', halo), ('Size', 0.55), ('Smoothness', 0.4)):
            if a in g.inputs: g.inputs[a].default_value = v
        t.links.new(s, g.inputs[0]); s = g.outputs[0]
    if vign:
        e = t.nodes.new('CompositorNodeEllipseMask')
        for a, v in (('Size', (1.05, 1.05)),):
            if a in e.inputs: e.inputs[a].default_value = v
        if 'Size' not in e.inputs: e.width = 1.05; e.height = 0.75
        f = t.nodes.new('CompositorNodeBlur'); f.filter_type = 'FAST_GAUSS'
        n = r.resolution_x * r.resolution_percentage // 100 // 5
        if 'Size' in f.inputs and f.inputs['Size'].type == 'VECTOR': f.inputs['Size'].default_value = (n, n)
        else: f.size_x = f.size_y = n
        t.links.new(e.outputs[0], f.inputs[0])
        x = t.nodes.new('CompositorNodeMixRGB'); x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = vign
        t.links.new(s, x.inputs[1]); t.links.new(f.outputs[0], x.inputs[2]); s = x.outputs[0]
    o = t.nodes.new('CompositorNodeComposite'); t.links.new(s, o.inputs[0])
    d = os.path.join(RACINE, 'rendus', 'belles', '' if FINAL else 'essais'); os.makedirs(d, exist_ok=True)
    r.filepath = os.path.join(d, VUE + '.png'); t0 = time.time(); bpy.ops.render.render(write_still=True)
    print('RENDU', VUE, round(time.time() - t0), 's')

exec(compile(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'vues.py'), encoding='utf8').read(), 'vues.py', 'exec'))
VUES[VUE]()
