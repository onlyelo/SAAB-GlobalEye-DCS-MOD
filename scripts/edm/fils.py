"""Casques a mettre soi-meme et leur fil souple : ce qui reste accroche ou pose, ce qui part sur la tete, et le fil jusqu'a la prise (appele par cabine.py).
Formes du fil : cockpit/fils/<place>.json (fils_calcul.py). Le fil suit la tete par les arguments du personnage, et se balance par deux arguments de plus (Systems/corps.lua)."""
import bpy, bmesh, json, os, re
from mathutils import Matrix, Vector
# args : numeros des pistes du squelette, dans l'ordre du fichier. chemin : par ou passe le fil (metres, repere de l'avion), jusqu'a l'entree de la prise. droite, devant : reperes du siege pour le balancement.
def arriere(x, fichier, args, ballant): return {'fichier': fichier, 'args': args, 'ballant': ballant, 'cote': (1, 0, 0), 'devant': (0, 1, 0), 'arrivee': (-.55, .8, 0),
    'chemin': [(x - .056, .105, .057), (x - .06, .20, -.10), (x - .13, .27, -.19), (x - .27, .31, -.16), (x - .36, .40, -.105), (x - .37, .52, -.125), (x - .395, .612, -.1280)]}
def pilote(s, args, ballant): return {'fichier': 'PILOTES_DCS.blend', 'args': args, 'ballant': ballant, 'cote': (0, 1, 0), 'devant': (1, 0, 0), 'arrivee': (1, .2 * s, 0), 'longueur': .88 if s > 0 else .90,   # longueur : part du chemin gardee, pour que le fil ne pende ni entre siege et console ni dans le bac
    'chemin': [(11.19, .60 * s, .257)] + ([] if s > 0 else [(11.21, -.53, .19)]) + [(11.13, .69 * s, .12), (11.03, .82 * s, .06), (10.985, .93 * s, .01), (10.95, 1.04 * s, -.012), (10.85, 1.075 * s, -.016), (10.70, 1.085 * s, -.016), (10.57, 1.095 * s, -.016), (10.495, 1.115 * s, -.016), (10.500, 1.150 * s, -.018), (10.538, 1.158 * s, -.019)]}
PLACES = {
    'G': pilote(1, (1601, 1602, 1641, 1642, 1643, 1644), (7956, 7957)), 'D': pilote(-1, (1611, 1612, 1651, 1652, 1653, 1654), (7958, 7959)),
    'A1': arriere(4.2, 'FEMME1_ARRIERE.blend', (1661, 1662, 1663, 1664), (7960, 7961)), 'A2': arriere(3.15, 'FEMME2_ARRIERE.blend', (1665, 1666, 1667, 1668), (7962, 7963)),
    'A5': arriere(0, 'HOMME3_ARRIERE.blend', (1669, 1670, 1671, 1672), (7964, 7965)),
    'A3': arriere(2.1, 'HOMME5_ARRIERE.blend', (1673, 1674, 1675, 1676), (7980, 7981)), 'A4': arriere(1.05, 'HOMME4_ARRIERE.blend', (1677, 1678, 1679, 1680), (7982, 7983))}
_obst = lambda i: ['CB_FAUTEUIL_%d' % i]
for _p, _i in [('A%d' % i, i) for i in range(1, 6)]: PLACES[_p]['obstacles'] = _obst(_i) + ['CONSOLE_%d' % _i, 'CB_TABLETTE_%d' % _i]
for _p in 'GD': PLACES[_p]['obstacles'] = ['SIEGE_PILOTE_' + _p, 'CONSOLE_LAT_' + _p]

def ilots(me):
    adj = [[] for _ in me.vertices]
    for e in me.edges: a, b = e.vertices; adj[a].append(b); adj[b].append(a)
    vu, R = set(), []
    for v in range(len(adj)):
        if v in vu: continue
        p, g = [v], []; vu.add(v)
        while p:
            x = p.pop(); g.append(x)
            for y in adj[x]:
                if y not in vu: vu.add(y); p.append(y)
        R.append(g)
    return R
def est_pince(o, g):
    """fil et pince modeles avec le casque : les seuls morceaux tenus par le buste"""
    return any('BUSTE' in o.vertex_groups[w.group].name and w.weight > .05 for i in g for w in o.data.vertices[i].groups)
def bout_du_fil(o, g):
    """les deux derniers anneaux du fil du casque (sommets), du bout vers le haut"""
    z = min(g, key=lambda i: (o.matrix_world @ o.data.vertices[i].co).z); p = o.matrix_world @ o.data.vertices[z].co
    d = {i: (o.matrix_world @ o.data.vertices[i].co - p).length for i in g}
    return [i for i in g if d[i] < .008], [i for i in g if .015 < d[i] < .04]

# ---- Arguments : commande du casque pose (cache quand il est porte), casque sur la tete du personnage, fil
CASQUES = {'G': 7941, 'D': 7942, '1': 7943, '2': 7944, '3': 7945, '4': 7946, '5': 7947}
METTRE = {'G': 4206, 'D': 4306, '1': 4406, '2': 4506, '3': 4606, '4': 4706, '5': 4806}   # geste de mettre son casque (cockpit/equipage_actions.json)
SUR_LA_TETE = {'G': 7913, 'D': 7914, 'A1': 7951, 'A2': 7952, 'A3': 7953, 'A4': 7954, 'A5': 7955}
FIL = {'G': 7966, 'D': 7967, 'A1': 7968, 'A2': 7969, 'A5': 7970, 'A3': 7978, 'A4': 7979}
OS, RAYON, COTES = 12, .0026, 8          # os par fil ; rayon du fil (m) ; pans
BALLANT = .045                            # balancement le plus grand (m), jamais plus que la place libre

def visible(o, arg, present=True):
    o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{o.name}')
    for f, v in ((100, not present), (149, not present), (150, present), (200, present)): o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=f)
def couper(o, nom, prendre):
    """met a part les morceaux choisis d'un maillage ; rend le nouvel objet (meme place, meme squelette)"""
    pris = {i for g in ilots(o.data) if prendre(g) for i in g}; assert pris and len(pris) < len(o.data.vertices), nom
    n = o.copy(); n.data = o.data.copy(); n.name = nom; n.animation_data_clear()
    for q, garder in ((n, True), (o, False)):
        if q is o: q.data = q.data.copy()
        bm = bmesh.new(); bm.from_mesh(q.data); bm.verts.ensure_lookup_table()
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if (v.index in pris) != garder], context='VERTS'); bm.to_mesh(q.data); bm.free()
    for c in o.users_collection: c.objects.link(n)
    return n
def poses(col):
    """casques accroches (pilotes) ou poses sur la table : le casque et son cordon partent quand on le met, la prise et le crochet restent"""
    import cabine
    faits = []
    for c, arg in CASQUES.items():
        o = bpy.data.objects[('CASQUE_' if c in 'GD' else 'CB_CASQUE_') + c]; M = o.matrix_world; V = o.data.vertices
        def fixe(g, c=c):
            P = [M @ V[i].co for i in g]; a = [min(p[k] for p in P) for k in range(3)]; b = [max(p[k] for p in P) for k in range(3)]
            if c not in 'GD': return a[1] > .60
            return a[0] > 10.57 or a[0] > 10.535 and b[2] < .04 or a[0] > 10.445 and b[0] < 10.50
        n = couper(o, o.name + '_PRISE', fixe); cabine.visible_plage(o, METTRE[c], 0, cabine.CASQUE_PILOTES[c][1] if c in 'GD' else cabine.CASQUE_PRIS); faits.append(n); print('CASQUE POSE', o.name, len(o.data.polygons), 'restent', len(n.data.polygons))
    return faits
def zones(col, oeil):
    """PTR_CASQUE_x : une zone sur le casque pose ; elle reste la quand il est porte (reposer le casque au meme endroit). Echelle = demi-taille."""
    faits = []
    for c in CASQUES:
        o = bpy.data.objects[('CASQUE_' if c in 'GD' else 'CB_CASQUE_') + c]; P = [o.matrix_world @ v.co for v in o.data.vertices]
        a = [min(p[k] for p in P) for k in range(3)]; b = [max(p[k] for p in P) for k in range(3)]
        e = bpy.data.objects.new('PTR_CASQUE_' + ('OP' + c if c not in 'GD' else c), None); col.objects.link(e); e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'
        e.parent = bpy.data.objects['POSTE']; e.matrix_world = Matrix.LocRotScale(Vector([(a[k] + b[k]) / 2 for k in range(3)]), None, Vector([(b[k] - a[k]) / 2 for k in range(3)])); faits.append(e)
    return faits
def poids_doux(I, x):
    """part de chaque os au point x du fil : courbe lisse (quatre os a la fois), exacte aux deux bouts. A deux os, le fil se casse en segments droits."""
    m = len(I); N = [0] * 4 + list(range(1, m - 3)) + [m - 3] * 4
    def base(u):
        k = min(max(i for i in range(3, m) if N[i] <= u), m - 1); w = [1.0]
        for d in range(1, 4):
            v = [0.0] * (d + 1)
            for j in range(d):
                a, b = N[k - d + 1 + j], N[k + 1 + j]; r = (u - a) / (b - a); v[j] += (1 - r) * w[j]; v[j + 1] += r * w[j]
            w = v
        W = [0.0] * m
        for j, q in enumerate(w): W[k - 3 + j] = q
        return W
    bas, haut = 0.0, float(m - 3)
    for _ in range(40):
        u = (bas + haut) / 2
        if sum(q * i for q, i in zip(base(u), I)) < x: bas = u
        else: haut = u
    return base((bas + haut) / 2)
def fil(racine, col, p, casque):
    """cordon du casque (jusqu'a la pince) mis a part, puis fil souple de la pince a la prise"""
    d = json.load(open(os.path.join(racine, 'cockpit', 'fils', p + '.json'))); B = [Vector(v) for v in d['base']]; n = len(B)
    cordon = couper(casque, f'EQUIPAGE_{p}_CORDON', lambda g: est_pince(casque, g)); visible(cordon, FIL[p])
    f0 = max(cordon.data.polygons, key=lambda f: len(f.vertices) == 4 and f.area); uv0 = [cordon.data.uv_layers.active.data[i].uv.copy() for i in f0.loop_indices]   # un bout du fil d'origine : meme noir
    # tube : anneaux tous les demi-noeuds, orientation transportee le long du fil
    S = []
    for i in range(n - 1):
        a, b, c, e = B[max(i - 1, 0)], B[i], B[i + 1], B[min(i + 2, n - 1)]
        for t in ((0, .25, .5, .75) if p in 'GD' else (0, .5)): S.append(((i + t) / (n - 1), .5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3)))
    S.append((1, B[-1])); import math
    V, F, u = [], [], None
    for i, (_, q) in enumerate(S):
        t = (S[min(i + 1, len(S) - 1)][1] - S[max(i - 1, 0)][1]).normalized(); u = (u - t * u.dot(t)).normalized() if u else t.orthogonal().normalized(); w = t.cross(u)
        V += [q + (u * math.cos(2 * math.pi * k / COTES) + w * math.sin(2 * math.pi * k / COTES)) * RAYON for k in range(COTES)]
        if i: F += [((i - 1) * COTES + k, (i - 1) * COTES + (k + 1) % COTES, i * COTES + (k + 1) % COTES, i * COTES + k) for k in range(COTES)]
    nom = f'EQUIPAGE_{p}_FIL'; me = bpy.data.meshes.new(nom); me.from_pydata(V, [], F); me.materials.append(casque.data.materials[0])
    uv = me.uv_layers.new(name=casque.data.uv_layers.active.name)
    for f in me.polygons:
        f.use_smooth = True
        for k, i in enumerate(f.loop_indices): uv.data[i].uv = uv0[k % len(uv0)]
    o = bpy.data.objects.new(nom, me); col.objects.link(o)
    # squelette : 12 points, un os par mouvement, l'un dans l'autre ; le dernier porte le fil. Os droits : leurs axes sont ceux de l'avion.
    P = {int(a): {int(i): [Vector(v) for v in e] for i, e in f.items()} for a, f in d['pistes'].items()}
    lib = [min(d['libre'][max(0, i - 1):i + 2]) for i in range(n)]; lib = [sum(lib[max(0, i - 2):i + 3]) / len(lib[max(0, i - 2):i + 3]) for i in range(n)]
    for a, axe in zip(PLACES[p]['ballant'], (Vector(PLACES[p]['cote']), Vector(PLACES[p]['devant']))):
        E = [axe * (min(BALLANT, max(0, 1.5 * (lib[i] - .008))) * min(1, i / 5, (n - 1 - i) / 5)) for i in range(n)]
        P[a] = {0: [-e for e in E], 100: [Vector()] * n, 200: E}
    ar = bpy.data.armatures.new(nom + '_OS'); s = bpy.data.objects.new(nom + '_OS', ar); col.objects.link(s); bpy.context.view_layer.objects.active = s; bpy.ops.object.mode_set(mode='EDIT')
    I = [round(k * (n - 1) / (OS - 1)) for k in range(OS)]; bout, L = {}, []
    for k, i in enumerate(I):
        haut = None
        for a, f in P.items():
            if k and max(e[i].length for e in f.values()) < .0015: continue
            b = ar.edit_bones.new(f'F{k:02d}_{a}'); b.head = B[i]; b.tail = B[i] + Vector((0, .01, 0)); b.roll = 0; b.parent = haut; haut = b; L.append((b.name, a, i))
        if haut is None: b = ar.edit_bones.new(f'F{k:02d}_FIXE'); b.head = B[i]; b.tail = B[i] + Vector((0, .01, 0)); haut = b
        bout[k] = haut.name
    bpy.ops.object.mode_set(mode='OBJECT'); s.animation_data_create()
    for a, f in P.items():
        ac = bpy.data.actions.new(f'{a}_{nom}')
        for b, a2, i in L:
            if a2 != a: continue
            for x in range(3):
                c = ac.fcurves.new(f'pose.bones["{b}"].location', index=x, action_group=b)
                for im in sorted(f): k = c.keyframe_points.insert(im, f[im][i][x]); k.interpolation = 'LINEAR'
        if not ac.fcurves: bpy.data.actions.remove(ac); continue
        t = s.animation_data.nla_tracks.new(); t.name = ac.name; st = t.strips.new(ac.name, 0, ac); st.name = ac.name; st.action_frame_start, st.action_frame_end, st.frame_start, st.frame_end = 0, 200, 0, 200
        if hasattr(st, 'action_slot') and st.action_slot is None and ac.slots: st.action_slot = ac.slots[0]
    G = {k: o.vertex_groups.new(name=b) for k, b in bout.items()}
    for j, (t, _) in enumerate(S):
        for g, w in enumerate(poids_doux(I, t * (n - 1))):
            if w > .001: G[g].add(list(range(j * COTES, j * COTES + COTES)), w, 'REPLACE')
    m = o.modifiers.new('OS', 'ARMATURE'); m.object = s; o.parent = s; visible(o, FIL[p])
    for q in (cordon, o, s): q['equipage'] = 1
    print('FIL', p, len(me.polygons) * 2, 'triangles', len(ar.bones), 'os', [t.name for t in s.animation_data.nla_tracks])
    return [cordon, o, s]
