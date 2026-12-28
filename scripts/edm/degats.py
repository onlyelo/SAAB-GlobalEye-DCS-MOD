"""Degats visibles du modele exterieur : appele par exporter.py, sur la copie en memoire.
- impacts : masque a quatre niveaux (outils/textures/degats.mjs), lu par l'argument de degat de chaque piece ;
- bouts arraches : ailes, pieces a os ramassees en un point (os P<argument>) ; empennage, pieces cachees (VISIBLE) ;
- cassures : moignons sombres, toujours presents mais caches dans la piece tant qu'elle est la.
Memes numeros que args dans mod/GlobalEye_FR.lua."""
import bpy, bmesh, re, math, random
import numpy as np
from mathutils import Vector, Matrix
Y_AILE, Y_STAB, Z_DERIVE = 9.86, 2.45, 2.43      # plans de cassure (repere Blender)
CARREAU = 2.8                                    # metres par carreau, comme degats.mjs
COTE = {'G': dict(IN=225, MED=224, OUT=223, AILERON=226, VOLET1=227, VOLET2=229, STAB_IN=236, STAB_OUT=235, PROF=240, MOTEUR=167, ROUE=136),
        'D': dict(IN=215, MED=214, OUT=213, AILERON=216, VOLET1=217, VOLET2=219, STAB_IN=234, STAB_OUT=233, PROF=238, MOTEUR=161, ROUE=135)}
REGLES = [(re.compile(r'(?:%s)$' % m), a) for m, a in (
    (r'AILE_([GD])_INT|AILE_RACINE_([GD])|BEC_([GD])1|GRILLE_BEC_([GD])|SPOILER_([GD])[123]|RAIL_FIXE_([GD])1|TRAPPE_(?:PRINC|JAMBE)_([GD])', 'IN'),
    (r'AILE_([GD])_MED|BEC_([GD])[23]|SPOILER_([GD])[456]|RAIL_FIXE_([GD])[23]', 'MED'),
    (r'AILE_([GD])_EXT|WINGLET_([GD])|BEC_([GD])[45]|ESM_BOUT_AILE_([GD])|FEU_(?:ECLAT|NAV|NAV_AR)_([GD])|BANDE_FORM_WINGLET_([GD])|DEPERDITEURS_(?:AILE|WINGLET)_([GD])', 'OUT'),
    (r'(?:DEPERDITEURS_)?AILERON_([GD])', 'AILERON'), (r'(?:RAIL_)?VOLET_([GD])1', 'VOLET1'), (r'(?:RAIL_)?VOLET_([GD])[23]', 'VOLET2'),
    (r'STAB_([GD])_INT|BA_STAB_([GD])|FEU_DERIVE_([GD])|CASSURE_STAB_([GD])', 'STAB_IN'),
    (r'STAB_([GD])_EXT|BA_STAB_([GD])_EXT|DERIVE_AUX_([GD])|DEPERDITEURS_(?:DERIVE_AUX|STAB)_([GD])', 'STAB_OUT'),
    (r'(?:DEPERDITEURS_)?PROFONDEUR_([GD])', 'PROF'), (r'NACELLE_([GD])_\w+|(?:PYLONE|OUIES_NACELLE|POIGNEES_NACELLE)_([GD])', 'MOTEUR'), (r'ROUE_PRINC_([GD])_\w+', 'ROUE'),
    (r'ROUE_AV_[GD]', 134), (r'DERIVE_BAS|PRISE_DORSALE', 243), (r'DERIVE_HAUT|BA_DERIVE|BULBE_EMPENNAGE|BANDE_FORM_DERIVE_[GD]|FEU_ANTICOLLISION_HAUT', 242), (r'GOUVERNE_DIRECTION', 247),
    (r'NEZ_RADOME|BANDES_PARAFOUDRE', 146), (r'CABINE_PILOTAGE', 65), (r'FUSELAGE_AV|PORTE_PRINCIPALE', 154), (r'FUSELAGE_CENTRE', 153), (r'FUSELAGE_AR|QUILLE_[GD]|CARENAGE_QUILLE_[GD]|ECOPE_DOS_G', 158), (r'CONE_QUEUE|APU', 81),
    (r'KARMAN|RADOME_VENTRAL', 152), (r'RADAR_(?:CENTRE|ANTENNE_[GD]|AV|AR)|BARRETTES_RADAR_A[VR]|(?:CARENAGE_)?MAT_A[VR]_[GD]|CARENAGE_RADAR|CONTREFICHE_[GD]', 151))]
AILES = {COTE[s][k]: s for s in 'GD' for k in ('OUT', 'AILERON', 'VOLET1', 'VOLET2')}   # bouts arraches portes par des os
STABS = {COTE[s][k]: s for s in 'GD' for k in ('STAB_IN', 'STAB_OUT', 'PROF')}          # de meme sur le stabilisateur
QUEUE = {242, 247}                                                                      # bouts arraches caches

def cellule(o):
    n = o.name
    for r, a in REGLES:
        m = r.match(n)
        if m: return a if isinstance(a, int) else COTE[next(g for g in m.groups() if g)][a]
    if re.match(r'HUBLOT_OBTURE|ISSUE_SECOURS', n):
        x = o.matrix_world.translation.x if not o.type == 'MESH' else sum((o.matrix_world @ Vector(b)).x for b in o.bound_box) / 8
        return 154 if x > 5.66 else 153 if x > -1.83 else 158
    return -1
def perte_aile(o):
    """argument qui arrache cette piece d'aile ou de stabilisateur, ou None"""
    a = cellule(o); return a if a in AILES or a in STABS else None
def cible(a):
    if a in STABS: c = 1 if STABS[a] == 'G' else -1; return Vector((-12.0, 0, 4.4)) if a in (236, 234) else Vector((-12.3, c * 1.6, 4.13))   # au coeur du bulbe, ou de la racine restante
    s = AILES[a]; return Vector((-2.2 if a in (223, 213, 226, 216) else 1.0 if a in (227, 217) else -1.2, (9.6 if a in (223, 213, 226, 216) else 4.2 if a in (227, 217) else 8.0) * (1 if s == 'G' else -1), -0.9))   # au coeur de l'aile restante

# ---------------------------------------------------------------- coupes et cassures
def couper(nom, nouveau, axe, val):
    """separe la partie au-dela de val (metres, compte depuis l'axe de l'avion) dans une nouvelle piece"""
    o = bpy.data.objects.get(nom)
    if not o: return
    signe = 1 if sum((o.matrix_world @ Vector(b))[axe] for b in o.bound_box) > 0 else -1
    n = o.copy(); n.data = o.data.copy(); n.name = nouveau
    for c in o.users_collection: c.objects.link(n)
    mi = o.matrix_world.inverted(); no = Vector((0, 0, 0)); no[axe] = signe; co = Vector((0, 0, 0)); co[axe] = signe * val
    for p, dehors in ((o, False), (n, True)):
        b = bmesh.new(); b.from_mesh(p.data)
        bmesh.ops.bisect_plane(b, geom=b.verts[:] + b.edges[:] + b.faces[:], dist=1e-5, plane_co=mi @ co, plane_no=(o.matrix_world.to_3x3().transposed() @ no).normalized(), clear_outer=not dehors, clear_inner=dehors)
        b.to_mesh(p.data); b.free()
def section(o, axe, val):
    b = bmesh.new(); b.from_mesh(o.data); b.transform(o.matrix_world); no = Vector((0, 0, 0)); no[axe] = 1; co = no * val
    r = bmesh.ops.bisect_plane(b, geom=b.verts[:] + b.edges[:] + b.faces[:], dist=1e-5, plane_co=co, plane_no=no); p = [v.co.copy() for v in r['geom_cut'] if isinstance(v, bmesh.types.BMVert)]; b.free(); return p
def contour(p, u, v):
    p = sorted({(round(a[u], 4), round(a[v], 4)) for a in p})
    def demi(l):
        r = []
        for q in l:
            while len(r) > 1 and (r[-1][0] - r[-2][0]) * (q[1] - r[-2][1]) - (r[-1][1] - r[-2][1]) * (q[0] - r[-2][0]) <= 0: r.pop()
            r.append(q)
        return r[:-1]
    return [Vector(q) for q in demi(p) + demi(p[::-1])]
def matiere(nom, images):
    if nom in bpy.data.materials: return bpy.data.materials[nom]
    m = bpy.data.materials.new(nom); m.use_nodes = True
    for x in images: n = m.node_tree.nodes.new('ShaderNodeTexImage'); n.image = bpy.data.images.get(x + '.png') or bpy.data.images.new(x + '.png', 4, 4)
    return m
def cassure(nom, piece, coll, axe, val, longueur, segments=44, sens=1):
    """nervure et toles dechirees au plan de cassure, a l'interieur de la piece qui partira"""
    o = bpy.data.objects.get(piece)
    if not o: return
    s = sens if val > 0 else -sens; u, v = 0, 3 - axe; r = random.Random(nom[-3:] + 'x'); E = 0.012
    def cadre(d):
        p = section(o, axe, val + s * d); c = contour(p, u, v); x0, x1 = min(q.x for q in c), max(q.x for q in c); y0, y1 = min(q.y for q in c), max(q.y for q in c); return c, Vector(((x0 + x1) / 2, (y0 + y1) / 2)), Vector((x1 - x0, y1 - y0))
    c0, m0, t0 = cadre(E); c1, m1, t1 = cadre(longueur)
    L = [(c0[(i + 1) % len(c0)] - c0[i]).length for i in range(len(c0))]; T = sum(L); pts = []
    for k in range(segments):
        d = T * k / segments; i = 0
        while d > L[i]: d -= L[i]; i += 1
        pts.append(c0[i].lerp(c0[(i + 1) % len(c0)], d / L[i]))
    co, fa = [], []
    def place(q, d, serre):       # point du contour q, avance de d metres dans la piece
        t = d / longueur; m = m0.lerp(m1, t); k = Vector((1 + (t1.x / t0.x - 1) * t, 1 + (t1.y / t0.y - 1) * t)) * serre
        w = m + Vector(((q.x - m0.x) * k.x, (q.y - m0.y) * k.y)); a = [0, 0, 0]; a[u], a[v], a[axe] = w.x, w.y, val + s * d; co.append(a); return len(co) - 1
    base = [place(q, E, 0.985) for q in pts]; milieu = place(m0, E, 1)
    fa += [(base[k], base[(k + 1) % segments], milieu) for k in range(segments)]
    bas = [place(q, E, 0.95) for q in pts]; haut = [place(q, longueur * (0.06 + 0.5 * r.random() ** 2.2), 0.90) for q in pts]     # peau dechiquetee
    for k in range(segments):
        j = (k + 1) % segments
        if r.random() < 0.86: fa += [(bas[k], bas[j], haut[k]), (bas[j], haut[j], haut[k])]
    def coupe_x(x): return [m0.y + (q - m0.y) * 0.86 for q in (min(p.y for p in pts if abs(p.x - x) < t0.x * 0.06), max(p.y for p in pts if abs(p.x - x) < t0.x * 0.06))]
    for f, l in ((0.24, 0.95), (0.45, 0.45), (0.68, 0.75)):       # longerons tordus
        x = m0.x - t0.x / 2 + t0.x * f; a, b = coupe_x(x); g = [(0, 0), (l * .55, .12), (l * .8, .30), (l * .62, .55), (l * .97, .75), (l * .7, 1), (0, 1)]
        ids = [place(Vector((x, a + (b - a) * h)), E + (longueur - E) * d * 0.95, 1) for d, h in g]; fa += [(ids[0], ids[k], ids[k + 1]) for k in range(1, len(ids) - 1)]
    me = bpy.data.meshes.new(nom); me.from_pydata(co, [], fa); uv = me.uv_layers.new(name='Float2').data
    for l in me.loops: p = co[l.vertex_index]; uv[l.index].uv = ((p[u] + p[axe] * 0.6) / 1.4, (p[v] * 1.0 + p[axe] * 0.8) / 1.4)
    me.materials.append(matiere('GE_CASSURE', ('GE_EPAVE_col', 'GE_EPAVE_nrm', 'GE_EPAVE_roughmet')))
    n = bpy.data.objects.new(nom, me); bpy.data.collections[coll].objects.link(n); return n
def preparer(cassures=True):
    """avant aile_souple : coupe les pieces a cheval sur une cassure, pose les moignons"""
    bpy.context.view_layer.update()
    for s in 'GD': couper(f'BEC_{s}3', f'BEC_{s}5', 1, Y_AILE); couper(f'BA_STAB_{s}', f'BA_STAB_{s}_EXT', 1, Y_STAB)
    if cassures:
        for s, c in (('G', 1), ('D', -1)): cassure(f'CASSURE_AILE_{s}', f'AILE_{s}_EXT', 'AILES', 1, c * Y_AILE, 0.6); cassure(f'CASSURE_STAB_{s}', f'STAB_{s}_EXT', 'EMPENNAGE', 1, c * Y_STAB, 0.45)
        cassure('CASSURE_DERIVE', 'DERIVE_HAUT', 'EMPENNAGE', 2, Z_DERIVE, 0.5)
    bpy.context.view_layer.update()

# ---------------------------------------------------------------- arguments, impacts, disparitions
def projeter(o, a, nom='DEGATS'):
    """dépliage des impacts en metres reels : enroule autour du fuselage et des moteurs, a plat ailleurs"""
    me = o.data; n = len(me.loops); co = np.empty(len(me.vertices) * 3, np.float32); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3)
    m = np.array(o.matrix_world, np.float32); co = co @ m[:3, :3].T + m[:3, 3]; vi = np.empty(n, np.int32); me.loops.foreach_get('vertex_index', vi); p = co[vi]
    moteur = a in (167, 161) and o.name.startswith('NACELLE'); fuselage = a in (146, 65, 154, 153, 158, 81, 152)
    if moteur or fuselage:
        cy, cz, tours = (2.35 if a == 167 else -2.35, 0.44, 2) if moteur else (0, 0, 3)
        t = np.arctan2(p[:, 1] - cy, p[:, 2] - cz) / (2 * math.pi); d = np.empty(len(me.polygons), np.int32); q = np.empty(len(me.polygons), np.int32); me.polygons.foreach_get('loop_start', d); me.polygons.foreach_get('loop_total', q)
        t -= np.round(t - np.repeat(t[d], q)); w = t * tours
    else: w = p[:, 2 if a in (243, 242, 247, 151, 134, 135, 136) or re.match('WINGLET|DERIVE_AUX', o.name) else 1] / CARREAU
    u = (me.uv_layers.get(nom) or me.uv_layers.new(name=nom)).data; u.foreach_set('uv', np.stack([p[:, 0] / CARREAU, w], 1).astype(np.float32).ravel())
def cacher(o, a):
    """intercale au-dessus de o un repere qui disparait quand la cellule a est detruite"""
    p = o.parent; nom = 'PERTE_%d_%s' % (a, p.name if p else ''); e = bpy.data.objects.get(nom); inv = o.matrix_parent_inverse.copy() if p else Matrix.Identity(4)   # Blender l'efface en changeant de parent
    if e: o.parent = e; o.matrix_parent_inverse = inv; return
    e = bpy.data.objects.new(nom, None); o.users_collection[0].objects.link(e); e.parent = p; e.matrix_parent_inverse = Matrix.Identity(4); o.parent = e; o.matrix_parent_inverse = inv
    e.animation_data_create(); e.animation_data.action = bpy.data.actions.new('%d_%s' % (a, nom))
    for f, v in ((0, True), (100, True), (198, True), (199, False), (200, False)): e.VISIBLE = v; e.keyframe_insert('VISIBLE', frame=f)
def poser(objets, image, os_ailes=True):
    """apres les matieres et les feux ; image : fonction de exporter.py qui note les textures utilisees"""
    pieces = [o for o in objets if o.type == 'MESH']; vues = bpy.context.view_layer; vues.update(); mats, bilan = set(), {}
    for o in pieces:
        a = cellule(o)
        if a < 0: continue
        bilan.setdefault(a, []).append(o.name)
        if o.EDMProps.EMISSIVE_ARG >= 0 or o.name.startswith('CASSURE'): continue
        if o.data.users > 1: o.data = o.data.copy()
        o.EDMProps.DAMAGE_ARG = a; projeter(o, a); mats |= {s.material for s in o.material_slots if s.material}
    for m in mats:
        t = m.node_tree; g = next(n for n in t.nodes if n.bl_idname.startswith('Edm'))
        uv = t.nodes.new('ShaderNodeUVMap'); uv.uv_map = 'DEGATS'
        for x, e in (('GE_DEGATS_col', 'Damage Base'), ('GE_DEGATS_nrm', 'Damage Normal (Non-Color)'), ('GE_DEGATS_masque', 'Damage Map (Non-Color)')):
            n = t.nodes.new('ShaderNodeTexImage'); n.image = image(x); t.links.new(uv.outputs[0], n.inputs[0]); t.links.new(n.outputs['Color'], g.inputs[e])
    # bouts d'empennage (et d'aile sur le modele lointain, sans os) : caches ; les enfants suivent leur parent
    monde = {o: o.matrix_world.copy() for o in bpy.data.objects}
    for o in pieces:
        a = cellule(o)
        if (a in QUEUE or ((a in AILES or a in STABS) and not os_ailes)) and not (o.parent and cellule(o.parent) == a): cacher(o, a)
    for o in list(bpy.data.objects):      # lampes des bouts arraches
        if o.type != 'LIGHT': continue
        y = o.matrix_world.translation.y; s = 'G' if y > 0 else 'D'
        if abs(y) > 10: cacher(o.parent if o.parent and o.parent.name.startswith('SAUMON') else o, COTE[s]['OUT']) if not (o.parent and o.parent.parent) else None
        elif o.name == 'LUM_BALISE_HAUT': cacher(o, 242)
        elif o.name.startswith('LUM_DERIVE'): cacher(o, COTE[s]['STAB_IN'])
    vues.update(); [print('BOUGE', o.name, o.parent and o.parent.name, o.parent_type, m.translation, o.matrix_world.translation) for o, m in monde.items() if (o.matrix_world.translation - m.translation).length > 1e-3]; e = max((o.matrix_world.translation - m.translation).length for o, m in monde.items()); assert e < 1e-3, e
    print('DEGATS', {a: len(l) for a, l in sorted(bilan.items())}, len(mats), 'matieres')
    # aucun numero de degat ne doit deja servir a une animation ou a un feu
    pris = {int(x.name.split('_')[0]) for x in bpy.data.actions if re.match(r'\d+_', x.name) and 'PERTE' not in x.name and not x.name.startswith(tuple('%d_SQUELETTE' % a for a in (*AILES, *STABS)))}
    pris |= {o.EDMProps.EMISSIVE_ARG for o in pieces} | {o.EDMProps.LIGHT_POWER_ARG for o in bpy.data.objects if o.type == 'LIGHT'}
    assert not pris & set(bilan), pris & set(bilan)
