"""Autoprotection sous les flancs, derrière les ailes (photo SE-RMU de Luke) :
- RADOME_LATERAL_x : la carlingue est simplement aplatie à cet endroit (plan moyen de la peau ; la peau d'origine est découpée dessous), raccord doux et peinture de l'avion, à la place du bossage ;
- LANCE_LEURRES_x : encastrés dans cette face, quatre modules de 30 cases (5 x 6) = 120 cases ; deux de leurres (rouge) devant, deux de paillettes (métal) derrière ;
- DETECTEUR_IR_AR/AV_x et DETECTEUR_EM_AR/AV_x : détecteurs de départ missile infrarouge (dôme miroir) et radar (bloc à bandes claires), un de chaque derrière les lanceurs et un de chaque à l'avant, aux points marqués par Luke. Remplacent DETECTEUR_AR_*, BAS_*, AILE_*, VENTRE_*, RADAR_*.
Relançable : part toujours de *_avant_lanceurs.blend et écrit le fichier normal. À passer après 235. Blender 4.5, deux fois :
  blender.exe -b blender/globaleye_avant_lanceurs.blend --python scripts/blender/236_lance_leurres.py ; pareil avec globaleye_edm_avant_lanceurs.blend   (VUE=1 : rendus seulement)"""
import bpy, bmesh, math, os
import numpy as np
from math import sin, cos, pi, radians
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
D = bpy.data; O = D.objects; VUE = os.environ.get('VUE')
MATS = ['GE_BLANC', 'GE_NOIR', 'GE_METAL_BRUT', 'GE_ROUGE']; BLANC, NOIR, METAL, ROUGE = range(4); SRC = D.filepath; assert '_avant_lanceurs' in SRC, SRC
PAS, CAP = .0245, .0212                 # une case, un capuchon (m)
MX, MY, PMX = .1335, .1690, .1385       # un module, et l'écart entre deux modules
CX, CY = .5720, .1880                   # cadre extérieur
PX, PY, EP, RAC = .612, .216, .002, .10  # zone aplatie, hauteur au-dessus du plan moyen de la peau, largeur du raccord doux
def cadre(bm, M, w, h, c, z, n=4):
    o = []
    for sx, sy, a0 in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
        for i in range(n + 1): a = radians(a0 + (90 * i / n if n else 45)); o.append(bm.verts.new(M @ Vector((sx * (w / 2 - c) + c * cos(a), sy * (h / 2 - c) + c * sin(a), z))))
    return o
def contour(bm, M, w, h, c, z):
    """comme cadre, avec des points tous les 2 cm environ le long des côtés, en même nombre pour toutes les tailles"""
    o = []; k = (w / 2 - c, h / 2 - c)
    for sx, sy, a0, m in ((1, 1, 0, 30), (-1, 1, 90, 12), (-1, -1, 180, 30), (1, -1, 270, 12)):
        for i in range(9): a = radians(a0 + 90 * i / 8); o.append((sx * k[0] + c * cos(a), sy * k[1] + c * sin(a)))
        x, y = o[-1]; X, Y = (-x, y) if m == 30 else (x, -y); o += [(x + (X - x) * i / m, y + (Y - y) * i / m) for i in range(1, m)]
    return [bm.verts.new(M @ Vector((x, y, z))) for x, y in o]
def pile(bm, R, mi, fond=True):
    """anneaux successifs, puis le fond"""
    for k, (A, B) in enumerate(zip(R, R[1:])):
        for i in range(len(A)): j = (i + 1) % len(A); f = bm.faces.new((A[i], A[j], B[j], B[i])); f.material_index = mi[k] if isinstance(mi, list) else mi
    if fond: bm.faces.new(R[-1]).material_index = mi[-1] if isinstance(mi, list) else mi
def rond(bm, M, prof, s, mi):
    R = [[bm.verts.new(M @ Vector((r * cos(2 * pi * i / s), r * sin(2 * pi * i / s), z))) for i in range(s)] for r, z in prof]; pile(bm, R, mi)
def barre(bm, M, w, h, z0, z1, mi): pile(bm, [cadre(bm, M, w, h, .0002, z0, 0), cadre(bm, M, w - .0003, h - .0003, .0001, z1, 0)], mi)
def vis(bm, M, r, z): rond(bm, M, [(r, z - .0006), (r, z + .0006), (r * .86, z + .0011)], 10, METAL); barre(bm, M @ Matrix.Rotation(.7, 4, 'Z'), r * 1.3, r * .3, z + .0010, z + .0013, NOIR)
def poser_uv(me, metre):
    u = me.uv_layers.new(name='Float2')
    for p in me.polygons:
        a = max(range(3), key=lambda k: abs(p.normal[k])); i, j = [(1, 2), (0, 2), (0, 1)][a]
        for l in p.loop_indices: c = me.vertices[me.loops[l].vertex_index].co; u.data[l].uv = (c[i] / metre, c[j] / metre)
def arbre(o): return BVHTree.FromPolygons([o.matrix_world @ v.co for v in o.data.vertices], [p.vertices for p in o.data.polygons])
PEAUX = [(O[n], arbre(O[n])) for n in ('KARMAN', 'FUSELAGE_AR')]
def peau(p, d, nb=2):
    """point de la peau (la plus en dehors) sur la droite p, direction d"""
    r = [(q[3], q[0], q[1] if q[1].dot(d) > 0 else -q[1], o, q[2]) for o, t in PEAUX[:nb] for q in [t.ray_cast(p + d * 2, -d, 4)] if q[0]]
    return min(r, key=lambda k: k[0])[1:]
def proche(p): a, m, f, _ = PEAUX[0][1].find_nearest(p); return a, m if m.z < 0 else -m, f
def uv_peau(o, f, p):
    """image de la peau sous un point : le bossage garde la peinture de l'avion"""
    me = o.data; q = me.polygons[f]; I = o.matrix_world.inverted() @ p; w = poly_3d_calc([me.vertices[v].co for v in q.vertices], I); u = me.uv_layers[0].data
    return sum((Vector(u[l].uv) * k for l, k in zip(q.loop_indices, w)), Vector((0, 0)))
def repere(c, n, avant=Vector((1, 0, 0))): x = (avant - n * n.dot(avant)).normalized(); M = Matrix((x, n.cross(x), n)).transposed().to_4x4(); M.translation = c; return M
def lisser(me, angle):
    me.set_sharp_from_angle(angle=angle)
    for p in me.polygons: p.use_smooth = True
TROUS = []
def installer(nom, bm, mats, metre=None):
    me = D.meshes.new(nom); bm.normal_update(); bm.to_mesh(me); bm.free()
    for m in mats: me.materials.append(D.materials[m])
    if metre: poser_uv(me, metre)
    o = O.get(nom)
    if o: v = o.data; o.data = me; o.matrix_world = Matrix(); D.meshes.remove(v)
    else: o = O.new(nom, me); D.collections['CAPTEURS'].objects.link(o)
    return o
DOME, BAGUE, JOINT, VIS, RADAR, BANDE, FENTE, COLLERETTE = range(8)       # carreaux de GE_DETECTEURS (outils/textures/detecteurs.py)
def matiere():
    m = D.materials.get('GE_DETECTEURS')
    if not m:
        m = D.materials['GE_NOIR'].copy(); m.name = 'GE_DETECTEURS'
        for k in m.node_tree.nodes:
            if k.type == 'TEX_IMAGE' and k.image: a = k.image; k.image = D.images.load(os.path.join(os.path.dirname(SRC), '..', 'textures', 'finales', a.name.replace('GE_NOIR', 'GE_DETECTEURS')), check_existing=True); k.image.colorspace_settings.name = a.colorspace_settings.name
    return m.name
def tour(w, h, c, a=8, m=16):
    """contour arrondi régulier, même nombre de points pour toutes les tailles"""
    o = []
    for sx, sy, a0 in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
        o += [(sx * (w / 2 - c) + c * cos(radians(a0 + 90 * i / a)), sy * (h / 2 - c) + c * sin(radians(a0 + 90 * i / a))) for i in range(a + 1)]
        x, y = o[-1]; X, Y = (-x, y) if a0 in (0, 180) else (x, -y); o += [(x + (X - x) * i / m, y + (Y - y) * i / m) for i in range(1, m)]
    return o
class Capteur:
    """maillage posé sur la peau `nom_peau` : pièces (matière 0, carreau par face) et plaque peinte comme l'avion (matière 1)"""
    def __init__(s, nom_peau, c, n, dec):
        s.o = O[nom_peau]; s.T = arbre(s.o); s.M = repere(c, n); s.n = n; s.dec = dec; s.bm = bmesh.new(); s.u = s.bm.loops.layers.uv.new('Float2'); s.car = {}; s.uv = {}
    def peau(s, x, y):
        v = s.M @ Vector((x, y, 0)); q, m, f, _ = s.T.ray_cast(v + s.n * .15, -s.n, .4)
        if q is None: q, m, f, _ = s.T.find_nearest(v)
        return q, f
    def pose(s, x, y, h, uv=False):
        q, f = s.peau(x, y); v = s.bm.verts.new(q + s.n * h)
        if uv: s.uv[v] = s.peau(x, y + s.dec)
        return v
    def faces(s, R, k, fond=True):
        s.bm.faces.ensure_lookup_table(); a = len(s.bm.faces); pile(s.bm, R, 0, fond); s.bm.faces.ensure_lookup_table()
        for f in s.bm.faces[a:]: s.car[f] = k
    def forme(s, fct, k, *a):
        s.bm.faces.ensure_lookup_table(); n0 = len(s.bm.faces); fct(s.bm, *a); s.bm.faces.ensure_lookup_table()
        for f in s.bm.faces[n0:]: s.car[f] = k(f.material_index) if callable(k) else k; f.material_index = 0
    def rond(s, M, prof, n, k): s.forme(rond, k, M, prof, n, 0)
    def vis(s, x, y, h, r):
        q, _ = s.peau(x, y); e = .01; a, b = (s.peau(x + e, y)[0] - q), (s.peau(x, y + e)[0] - q); d = a.cross(b).normalized(); B = repere(q + d * h, d if d.dot(s.n) > 0 else -d)
        s.forme(vis, lambda m: VIS if m == METAL else FENTE, B, r, 0)
    def plaque(s, w, h, c):
        """joint noir puis trappe affleurante à la peinture de l'avion"""
        s.faces([[s.pose(x, y, z) for x, y in tour(w + a, h + a, c + a / 2)] for a, z in ((.0068, -.002), (.0060, .0016), (-.002, .0016))], FENTE, False)
        R = [[s.pose(x, y, z, True) for x, y in tour(w * k, h * k, c * k)] for k, z in ((1, .0010), (.985, .0024), (.85, .0022), (.68, .0020), (.5, .0018))]; s.faces(R, None, True)
    def fini(s, nom):
        me = s.o.data; W = s.o.matrix_world; I = s.M.inverted(); u = s.u; ma = me.materials[me.polygons[s.peau(0, s.dec)[1]].material_index].name
        for f in s.bm.faces:
            k = s.car[f]
            if k is None:                                                    # peinture de l'avion ; à cheval sur une couture de l'image, tout le carreau lit le même côté
                f.material_index = 1; c = [uv_peau(s.o, s.uv[l.vert][1], s.uv[l.vert][0]) for l in f.loops]
                if max((a - c[0]).length for a in c) > .05: c = [c[0]] * len(c)
                for l, a in zip(f.loops, c): l[u].uv = a
            else:
                for l in f.loops: v = I @ l.vert.co; l[u].uv = ((k % 4 + .5 + max(-.44, min(.44, (v.x + v.z * .4) * 2.6))) / 4, 1 - (k // 4 + .5 + max(-.44, min(.44, (v.y + v.z * .4) * 2.6))) / 2)
        o = installer(nom, s.bm, [matiere(), ma]); lisser(o.data, .6); o.data.calc_loop_triangles(); print(nom, [round(k, 3) for k in s.M.translation], ma, len(o.data.loop_triangles), 'triangles')
def capteur_ir(nom, nom_peau, c, n, dec, trappe=True):
    """détecteur infrarouge (photo de Luke) : dôme miroir, joint blanc, bague sombre à crans et vis, collerette claire, trappe affleurante"""
    s = Capteur(nom_peau, c, n, dec); M = s.M
    if trappe: s.plaque(.205, .205, .020)
    for i in range(16 if trappe else 0): a = .125; t = (i % 4 - 1.5) * .0625; x, y = [(t, a), (a, -t), (-t, -a), (-a, t)][i // 4]; s.vis(x, y, 0, .0050)
    s.rond(M, [(.0830, -.030), (.0830, .0050), (.0815, .0072), (.0750, .0072), (.0745, .0050)], 48, COLLERETTE)
    s.rond(M, [(.0748, .004), (.0748, .0120), (.0738, .0135), (.0620, .0350), (.0606, .0362), (.0560, .0362)], 48, BAGUE)
    pente = math.atan2(.0215, .0118)
    def sur_bague(a, t): return M @ Matrix.Rotation(a, 4, 'Z') @ Matrix.Translation((.0738 - .0118 * t, 0, .0135 + .0215 * t)) @ Matrix.Rotation(pente, 4, 'Y')   # t : 0 en bas de la bague, 1 en haut ; x local = vers le bas
    for i in range(14):
        a = 2 * pi * i / 14; B = sur_bague(a, .62); s.forme(pile, FENTE, [cadre(s.bm, B, .0100, .0060, .0029, z, 4) for z in (-.001, .0004)], 0)
        s.forme(vis, lambda m: VIS if m == METAL else FENTE, sur_bague(a + pi / 14, .40), .0028, .0006)
    for a0, a1, t0, t1 in ((.30, .335, .55, 1.0), (.30, .40, .50, .58), (.40, .435, .06, .58)):   # la jonction blanche en escalier de la bague
        R = [[s.bm.verts.new(sur_bague(a, t) @ Vector((0, 0, z))) for a, t in ((a0, t0), (a1, t0), (a1, t1), (a0, t1))] for z in (-.0005, .0008)]; s.faces(R, JOINT)
    s.rond(M, [(.0604, .0345), (.0604, .0378), (.0594, .0390), (.0575, .0390), (.0570, .0370)], 48, JOINT)
    b = .046; r = .060; s.rond(M, [(r * cos(t), b + r * sin(t)) for t in [-.18 + (pi / 2 + .16) * i / 15 for i in range(16)]], 48, DOME); s.fini(nom)
def capteur_em(nom, nom_peau, c, n, dec, HP=.286):
    """détecteur radar (photo de Luke) : bloc sombre au devant bombé entre deux bandes claires, joint noir, trappe affleurante vissée"""
    s = Capteur(nom_peau, c, n, dec); W, H, E = .150, .190, .056; s.plaque(.262, HP, .030)
    for i in range(6): x = (i - 2.5) * .040; s.vis(x, HP / 2 - .013, .0020, .0040); s.vis(x, .013 - HP / 2, .0020, .0040)
    for i in range(5): y = (i - 2) * .046; s.vis(.119, y, .0020, .0040); s.vis(-.119, y, .0020, .0040)
    s.faces([[s.pose(x, y, z) for x, y in tour(W + a, H + a, .014 + a / 2)] for a, z in ((.0150, 0), (.0140, .0046), (.004, .0050), (0, .0050))], FENTE, True)
    def profil(e):                                                           # vu de dessus : face plate, épaules rondes, flancs vers la peau
        w = W / 2 + e; k = .044; h = E + e; return [(-w, -.030)] + [(-w + k - k * cos(t), h - .036 + .036 * sin(t)) for t in [pi / 2 * i / 9 for i in range(10)]] + [(w - k + k * sin(t), h - .036 + .036 * cos(t)) for t in [pi / 2 * i / 9 for i in range(10)]] + [(w, -.030)]
    def tranche(ys, k, bouts=(True, True)):
        R = [[s.bm.verts.new(s.M @ Vector((x, y, z))) for x, z in profil(e)] for y, e in ys]
        for A, B in zip(R, R[1:]):
            for i in range(len(A) - 1): f = s.bm.faces.new((A[i], A[i + 1], B[i + 1], B[i])); s.car[f] = k
        for r, b in ((R[0], bouts[0]), (R[-1], bouts[1])):
            if b: s.car[s.bm.faces.new(r)] = k
    h = H / 2; tranche([(-h + .013, 0), (h - .013, 0)], RADAR, (False, False))
    for g in (-1, 1): tranche([(g * h, -.0010), (g * (h - .001), .0008), (g * (h - .0135), .0008), (g * (h - .0145), -.0010)], BANDE); tranche([(g * (h - .0142), .0002), (g * (h - .0160), .0002)], FENTE)
    for g in (-1, 1):
        for x in (-.024, 0, .024): s.forme(vis, lambda m: VIS if m == METAL else FENTE, s.M @ Matrix.Translation((x, g * (h - .0072), E + .0008)), .0026, .0006)
    s.fini(nom)
GLISSE = .15                            # phares d'atterrissage décalés vers le bout d'aile (demande de Luke), avec le bout du bec : place pour le détecteur infrarouge
def glisser(l, g):
    """fait glisser la peau de l'aile, le logement des phares et le bout du bec le long du bord d'attaque ; nul sous le carénage et au-delà de 3,7 m"""
    T = arbre(O['REF_AILE_' + l])
    def bord(y): return max((q[0] for k in range(-140, -40) for q in [T.ray_cast(Vector((8, y * g, k / 100)), Vector((-1, 0, 0)))] if q[0]), key=lambda v: v.x)
    a, b = bord(1.8), bord(3.6); d = (b - a).normalized(); t = Vector((d.x, d.y, 0)).normalized(); ar = Vector((-1, 0, 0)); ar = (ar - t * ar.dot(t)).normalized(); s = lambda k: (lambda q: q * q * (3 - 2 * q))(min(1, max(0, k)))
    def dep(p): y = p.y * g; c = (p - a).dot(ar); return d * GLISSE * s((y - 1.60) / .16) * s((3.7 - y) / 1.55) * s((1.3 - c) / .5)
    print(l, 'bord', [round(k, 3) for k in d], 'recul', [round(k, 3) for k in ar])
    for n in ('AILE_%s_INT' % l, 'BEC_%s1' % l, 'VERRE_PHARE_' + l):
        o = O[n]; M = o.matrix_world; I = M.inverted(); o.data = o.data.copy() if o.data.users > 1 else o.data; m = 0
        # l'aile est faite de tranches accolées dont les sommets ne tombent pas en face : mêmes points ajoutés des deux côtés, sinon une fente s'ouvre
        bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table(); W_ = [M @ v.co for v in bm.verts]; act = [i for i, q in enumerate(W_) if dep(q).length > 1e-5 or any(dep(M @ e.other_vert(bm.verts[i]).co).length > 1e-5 for e in bm.verts[i].link_edges)]; nt = 0
        for e in list(bm.edges):
            i, j = e.verts[0].index, e.verts[1].index; u = W_[j] - W_[i]; L2 = u.length_squared
            if L2 < 1e-8 or max(dep(W_[i]).length, dep(W_[j]).length) < 1e-5 and L2 < 1: continue
            ks = sorted({round((W_[v] - W_[i]).dot(u) / L2, 5) for v in act if v != i and v != j and 1e-3 < (W_[v] - W_[i]).dot(u) / L2 < 1 - 1e-3 and ((W_[v] - W_[i]) - u * ((W_[v] - W_[i]).dot(u) / L2)).length < 1.5e-3}); cour, va, fait = e, e.verts[0], 0.
            for k in ks:
                if (k - fait) * L2 ** .5 < 2e-4: continue
                _e, nv = bmesh.utils.edge_split(cour, va, (k - fait) / (1 - fait)); vb = next(x for x in nv.link_edges if x.other_vert(nv) is not va); cour, va, fait = vb, nv, k; nt += 1
        for v in bm.verts: q = M @ v.co; d_ = dep(q); m = max(m, d_.length); v.co = I @ (q + d_)
        bm.to_mesh(o.data); bm.free(); print('  points ajoutés', nt, 'normales figées', o.data.has_custom_normals)
        o.data.update(); print(n, 'glisse de', round(m, 3))
    for n in ('PHARE_ATT_%s1' % l, 'PHARE_ATT_%s2' % l, 'PHARE_ATT_%s3' % l, 'GRILLE_BEC_' + l, 'LUM_ATT_' + l):
        o = O[n]; q = o.matrix_world @ (sum((Vector(k) for k in o.bound_box), Vector()) / 8) if o.type == 'MESH' else o.matrix_world.translation.copy(); e = dep(q); M = o.matrix_world.copy(); M.translation += d * GLISSE if 'ATT' in n else e; o.matrix_world = M
bpy.context.view_layer.update()
for l, g in (('G', 1), ('D', -1)): glisser(l, g)
bpy.context.view_layer.update()
for l, g in (('G', 1), ('D', -1)):
    # face plate, parallèle à la peau
    d = Vector((0, .69 * g, -.72)).normalized(); o0 = Vector((-4.02, 0, -.05)); q, n, *_ = peau(o0, d)
    for _ in range(4):                                                       # plan moyen de la peau sous la zone
        M = repere(q, n); I = M.inverted(); P = [I @ peau(M @ Vector((x * PX / 6, y * PY / 4, 0)), n)[0] for x in range(-3, 4) for y in range(-2, 3)]
        a = np.linalg.lstsq(np.array([(k.x, k.y, 1) for k in P]), np.array([k.z for k in P]), rcond=None)[0]; q = M @ Vector((0, 0, a[2])); n = (M.to_3x3() @ Vector((-a[0], -a[1], 1))).normalized()
    M = repere(q + n * EP, n); I = M.inverted(); h = 0; H = [(I @ (M0 @ k)).z for M0 in [repere(q, n)] for k in P]
    fu = [(I @ k[0]).z for x in range(-3, 4) for y in range(-2, 3) for k in [PEAUX[1][1].ray_cast(M @ Vector((x * PX / 6, y * PY / 4, 1)), -n, 3)] if k[0]]
    print(l, 'centre', [round(k, 3) for k in q], 'normale', [round(k, 3) for k in n], 'peau par rapport au plan', round(min(H), 4), round(max(H), 4), 'fuselage dessous', round(max(fu), 3) if fu else None)
    # zone aplatie : la peau de l'avion, peinture comprise, rejoint en douceur le plan des lanceurs
    bm = bmesh.new(); u = bm.loops.layers.uv.new('Float2'); info = {}
    def pt(w, e, bas=None):
        c0 = .02 + e * .75; r = []
        for v in contour(bm, M, PX + 2 * e, PY + 2 * e, c0, 0):
            t = min(1, max(0, 1 - e / RAC)); t = t * t * (3 - 2 * t); a, m, f = proche(v.co); o = PEAUX[0][0]; info[v] = uv_peau(o, f, a), D.materials.find(o.data.materials[o.data.polygons[f].material_index].name)
            v.co = v.co.lerp(a - m * (.002 if w == 0 else 0), 1 - t); r.append(v)
        return r
    E = [RAC * k for k in (1, .96, .88, .78, .66, .54, .42, .30, .19, .09, 0)]; an = [pt(k, e) for k, e in enumerate(E)]
    for z in (0, -.0045):
        r = contour(bm, M, CX - .003, CY - .003, .0145, z); an.append(r)
        for v in r: a, m, f = proche(v.co); info[v] = uv_peau(PEAUX[0][0], f, a), info[an[0][0]][1]
    pile(bm, an, 0, False); mm = [k[1] for k in info.values()]; m = max(set(mm), key=mm.count)
    n_cout = 0
    for f in bm.faces:
        c = [info[k.vert][0] for k in f.loops]
        if max((a - c[0]).length for a in c) > .02:                          # à cheval sur une couture de l'image : tout le carreau lit le même côté
            a, mn, i = proche(f.calc_center_median()); me = PEAUX[0][0].data; W = PEAUX[0][0].matrix_world; q = me.polygons[i]; V = [W @ me.vertices[k].co for k in q.vertices]; X = repere(a, mn).inverted()
            S3 = np.linalg.lstsq(np.array([(*(X @ k)[:2], 1) for k in V]), np.array([tuple(me.uv_layers[0].data[k].uv) for k in q.loop_indices]), rcond=None)[0]; c = [tuple(np.array((*(X @ proche(k.vert.co)[0])[:2], 1)) @ S3) for k in f.loops]; n_cout += 1
        for k, a in zip(f.loops, c): k[u].uv = a
    print('carreaux sur une couture', n_cout); print('matières de peau sous la zone', {D.materials[k].name: mm.count(k) for k in set(mm)}); o = installer('RADOME_LATERAL_' + l, bm, [D.materials[m].name]); lisser(o.data, .5); TROUS.append((I, arbre(o), len(an[0])))
    # points marqués par Luke : IR puis radar derrière les lanceurs ; IR sur le bord d'attaque entre les phares et le carénage, radar sur l'avant du radôme ventral
    for f, nom, sous, c, *a in ((capteur_ir, 'DETECTEUR_IR_AR_', 'KARMAN', (-4.628, 1.210, -1.295), 0), (capteur_em, 'DETECTEUR_EM_AR_', 'KARMAN', (-4.940, 1.086, -1.268), 0, .228), (capteur_ir, 'DETECTEUR_IR_AV_', 'AILE_%s_INT' % l, (4.215, 1.800, -1.172), 0, False), (capteur_em, 'DETECTEUR_EM_AV_', 'RADOME_VENTRAL', (5.960, .640, -1.680), 0)):
        c = Vector((c[0], c[1] * g, c[2])); T = arbre(O[sous]); q, m, *_ = T.find_nearest(c); m = m if m.dot(Vector((0, g, -.3))) > 0 else -m
        B = repere(q, m); P = [T.find_nearest(B @ Vector((x * .035, y * .045, 0)))[0] for x in range(-2, 3) for y in range(-2, 3)]; k = np.linalg.svd(np.array(P) - np.mean(P, 0))[2][2]; k = Vector(k); m = k if k.dot(m) > 0 else -k   # pente moyenne sous le capteur
        f(nom + l, sous, q, m, *a)
    h = .0035; bm = bmesh.new()
    pile(bm, [cadre(bm, M, CX, CY, .016, -.004), cadre(bm, M, CX, CY, .016, h - .0015), cadre(bm, M, CX - .003, CY - .003, .0145, h), cadre(bm, M, 4 * PMX + .001, MY + .0035, .007, h), cadre(bm, M, 4 * PMX, MY + .0025, .0065, h - .0065)], [BLANC, BLANC, BLANC, NOIR])
    for k in range(4):
        A = M @ Matrix.Translation(((1.5 - k) * PMX, 0, 0)); z = h - .0035; mi = ROUGE if k < 2 else METAL   # +x = vers l'avant
        pile(bm, [cadre(bm, A, MX, MY, .006, h - .0065), cadre(bm, A, MX, MY, .006, z - .0008), cadre(bm, A, MX - .0016, MY - .0016, .0052, z)], METAL)
        for sx in (-1, 1):
            for sy in (-1, 1): vis(bm, A @ Matrix.Translation((sx * (MX / 2 - .012), sy * (MY / 2 - .0056), 0)), .0034, z + .0006)
        pile(bm, [cadre(bm, A, 5 * PAS + .001, 6 * PAS + .001, .0015, z + .0003, 2)], NOIR)
        for i in range(5):
            for j in range(6):
                B = A @ Matrix.Translation(((i - 2) * PAS, (j - 2.5) * PAS, 0)); t = z + .0026
                pile(bm, [cadre(bm, B, CAP, CAP, .0028, z + .0003, 1), cadre(bm, B, CAP, CAP, .0028, t - .0006, 1), cadre(bm, B, CAP - .0012, CAP - .0012, .0024, t, 1), cadre(bm, B, CAP - .0040, CAP - .0040, .0016, t, 1), cadre(bm, B, CAP - .0050, CAP - .0050, .0014, t - .0010, 1)], mi)
                if mi == ROUGE: barre(bm, B @ Matrix.Translation((-.0045, 0, 0)), .0022, .0120, t - .0010, t, mi); barre(bm, B @ Matrix.Translation((.0018, 0, 0)), .0104, .0022, t - .0010, t, mi)
                else: rond(bm, B, [(.0046, t - .0010), (.0040, t), (.0022, t), (.0018, t - .0007)], 10, [METAL, METAL, NOIR])
    for i in range(8):
        for s in (-1, 1): vis(bm, M @ Matrix.Translation(((i - 3.5) * .0700, s * (CY / 2 - .0042), 0)), .0026, h)
    for s in (-1, 1): vis(bm, M @ Matrix.Translation((s * (CX / 2 - .0044), 0, 0)), .0026, h)
    o = installer('LANCE_LEURRES_' + l, bm, MATS, .592); o.data.calc_loop_triangles(); print(o.name, len(o.data.loop_triangles), 'triangles')
    for n1 in ('DETECTEUR_BAS_' + l, 'DETECTEUR_AR_' + l + '1', 'DETECTEUR_AR_' + l + '2', 'DETECTEUR_AILE_' + l, 'DETECTEUR_VENTRE_' + l, 'DETECTEUR_RADAR_' + l): O.remove(O[n1], do_unlink=True)
# la peau d'origine : mailles fines puis trou sous chaque zone aplatie (le raccord recouvre le bord)
K = O['KARMAN']; b = bmesh.new(); b.from_mesh(K.data); W = K.matrix_world
def ecart(I, x):
    # pied du point sur le plan, le long de la normale de la peau (même correspondance que le raccord)
    p, N = x; v = I @ (W @ p); N = I.to_3x3() @ (W.to_3x3() @ N)
    if abs(v.z) > .3 or abs(N.z) < .2: return 9
    v = v - N * (v.z / N.z); a = max(abs(v.x) - PX / 2, 0); c = max(abs(v.y) - PY / 2, 0); return math.hypot(a, c)
def droit(I, p): v = I @ (W @ p); return math.hypot(max(abs(v.x) - PX / 2, 0), max(abs(v.y) - PY / 2, 0)) if abs(v.z) < .12 else 9
for I, couvre, tour in TROUS:
    for _ in range(12):
        bmesh.ops.triangulate(b, faces=[f for f in b.faces if len(f.verts) > 3 and min(droit(I, v.co) for v in list(f.verts) + [type('c', (), {'co': f.calc_center_median()})]) < RAC * 1.5])
        L = [e for e in b.edges if e.calc_length() > .022 and min(droit(I, (e.verts[0].co + e.verts[1].co) / 2), ecart(I, ((e.verts[0].co + e.verts[1].co) / 2, e.verts[0].normal))) < RAC + e.calc_length() * .5]
        if not L: break
        bmesh.ops.subdivide_edges(b, edges=L, cuts=1, use_grid_fill=True); b.normal_update()
    def cache(p): q = couvre.find_nearest(W @ p, .13); return q[0] is not None and q[2] // tour >= 2   # sous la zone, à l'intérieur du deuxième tour
    F = [f for f in b.faces if droit(I, f.calc_center_median()) < RAC * 2 and all(cache(v.co) for v in f.verts)]; bmesh.ops.delete(b, geom=F, context='FACES'); print('peau découpée', len(F))
b.to_mesh(K.data); b.free()
bpy.context.view_layer.update()
if not VUE: bpy.ops.wm.save_as_mainfile(filepath=SRC.replace('_avant_lanceurs', ''), copy=True); print('ECRIT', SRC.replace('_avant_lanceurs', ''))
