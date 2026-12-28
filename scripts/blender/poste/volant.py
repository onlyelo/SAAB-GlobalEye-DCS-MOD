"""Volants, colonnes, soufflets et boutons, d'apres A_02, A_07, A_09, A_10, B_03 et B_04. Mesures en mm autour de l'axe du volant : x vers l'avant, y a gauche, z en haut.
Les cornes sont une peau tendue sur une grille de points releves sur A_02 (camera calee sur l'anneau du moyeu) : COLS fait le tour de la section, RANGS va du moyeu au bec.
La poignee garde la place de l'ancienne (les mains y sont posees). Les cornes sont mesurees depuis z = .02 ; l'axe du volant est 25 mm plus haut (DZ). Cuir peint par outils/textures/poste_cuirs.mjs."""
from .pieces import *
from .sieges import Peau, MailleN, contours_texte, lettres_relief
from mathutils.bvhtree import BVHTree
from mathutils.geometry import delaunay_2d_cdt
ID = ((1, 0, 0), (0, 1, 0), (0, 0, 1)); AXE = {'G': (11.6, .53, .045), 'D': (11.6, -.53, .045)}
DZ, GM, GP, GRAIN = 25., 1.2, 1.12, 1.2      # axe du volant 25 mm au-dessus de l'origine des mesures (z = .02, repere des mains) ; moyeu, boutons et grain du cuir agrandis
FACE = Matrix(((0, 0, -1, 0), (-1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1)))       # piece tournee : z local vers le pilote
SATIN, GAINE, BAGUE, BLANCV, CAOUT = 'INT_VOLANT_SATIN', 'INT_VOLANT_GAINE', 'INT_VOLANT_BAGUE', 'INT_VOLANT_BLANC', 'INT_VOLANT_CAOUTCHOUC'

# ------------------------------------------------------------------ cornes
# colonnes : avant-dehors, dehors, arete dehors, face pilote, arete dedans, creux du pouce, joue, COUTURE, panneau interieur, arriere du panneau, avant
CO = 7; VIFS = {2: .35, 4: .55, 7: .9, 9: .35}                                          # rang de la couture ; aretes : 0 = fondue, 1 = vive
SUB = [6, 6, 6, 6, 5, 7, 7, 8, 6, 6, 6]                                                # facettes entre deux colonnes
RANGS = [
 [(8, 30, -34), (-6, 30, -44), (-17, 30, -46), (-21, 30, -46), (-23, 30, -45.4), (-23.8, 30, -44.6), (-24.2, 30, -43.8), (-24, 30, -42.5), (-13, 30, -24), (10, 30, -5), (19, 30, -16)],
 [(9, 56, -36), (-6, 56, -45), (-17, 56, -47.2), (-21, 56, -47), (-23.4, 56, -46.2), (-24.3, 56, -45.4), (-24.8, 56, -44.6), (-24.6, 56, -43.2), (-13, 56, -25), (10, 56, -7), (19, 56, -17)],
 [(9.5, 80, -39.5), (-6, 80, -47.5), (-17.5, 80, -49.6), (-21.6, 80, -49.4), (-24, 80, -48.6), (-24.9, 80, -47.8), (-25.4, 80, -47), (-25.2, 80, -45.6), (-13.4, 80, -29), (9, 80, -13.5), (18, 80, -22)],
 [(9.5, 103, -43), (-6, 104, -50.5), (-18, 104, -52.4), (-22.2, 104, -52), (-24.4, 104, -51.2), (-25.2, 104, -50.4), (-25.7, 104, -49.5), (-25.5, 104, -48.2), (-13.4, 101, -33.5), (7.5, 99, -20), (17, 100, -27)],
 [(9.5, 124, -45.5), (-6, 126, -52.4), (-18.5, 126, -54), (-23, 125.5, -53.4), (-25, 125, -52.5), (-25.8, 124.6, -51.7), (-26.2, 124.2, -50.8), (-26, 123.6, -49.4), (-13, 117.5, -35.5), (6.5, 114, -23), (15, 116, -29)],
 [(9, 144.5, -38), (-6, 149, -42.6), (-19.5, 148.4, -43.8), (-24.4, 146.2, -43.6), (-26.2, 144.6, -42.8), (-26.8, 143.6, -42.1), (-27, 142.6, -41.3), (-26.6, 140.8, -40.2), (-12, 131, -28), (5.5, 122.5, -16.5), (13.5, 131, -24.5)],
 [(8.5, 156, -20), (-6, 162, -22), (-20.8, 159.8, -23), (-25.8, 155.2, -23), (-27.4, 152.6, -22.6), (-27.9, 151.2, -22.2), (-28, 149.8, -21.8), (-27.4, 147.6, -21), (-11, 137, -14.5), (4.5, 126.8, -9), (12, 140, -14)],
 [(8, 158.5, 2), (-6.5, 164.2, 2), (-21.2, 161.4, 2), (-26.2, 156.6, 2), (-27.8, 153.6, 2), (-28.2, 152.2, 2), (-28.2, 150.8, 2), (-27.4, 148.4, 2), (-10.5, 138.6, 3), (4, 127.8, 4), (11.6, 141.5, 3)],
 [(8, 158.6, 25), (-6.8, 164, 25), (-21.4, 161.2, 25), (-26.4, 156.4, 25), (-28, 153.4, 25), (-28.4, 152, 25), (-28.4, 150.6, 25), (-27.4, 148.2, 25), (-10.5, 138.2, 25.5), (4, 127.5, 26), (11.6, 141.5, 25.5)],
 [(8, 158.4, 46), (-7, 163.6, 46), (-21.8, 160.6, 46.4), (-27, 155.6, 46.4), (-28.8, 152.2, 46), (-29.2, 150.4, 45.8), (-29, 148.8, 45.6), (-27.6, 146, 45.2), (-10, 136.4, 45.4), (4.4, 128, 45.6), (12, 142, 45.8)],
 [(8.4, 158, 65), (-7.6, 163.4, 66.5), (-24.4, 160, 68), (-30.6, 153.4, 68.2), (-31.6, 147, 67.6), (-30.8, 143.8, 66.8), (-28.8, 141, 65.6), (-25, 137.6, 63.6), (-8, 131.6, 63.6), (6, 129.4, 64), (12.8, 143, 64.8)],
 [(9.6, 157.4, 78), (-8.6, 163.2, 81.5), (-28, 160, 84.5), (-35.6, 149, 85.5), (-35.8, 137, 85), (-30.5, 131.8, 83), (-24, 127.2, 80), (-16.5, 123.5, 75.8), (-1, 125.5, 75.4), (10, 130.6, 76), (15, 143.6, 77)],
 [(13.6, 156.6, 90), (-10.2, 163, 98), (-32.2, 160.2, 106.5), (-35.5, 143, 107), (-34.6, 123.6, 106.5), (-22, 117.8, 102.2), (-10.5, 107.5, 96), (3, 98.5, 87), (9, 108, 84.5), (17, 127, 85), (19.6, 142.6, 87)],
 [(20.6, 155, 102), (-5, 161.5, 114), (-27.6, 158.8, 126.5), (-31, 140, 127.5), (-30.2, 117, 127), (-14.5, 111.8, 119.7), (.5, 98.5, 110.5), (17.5, 87.5, 98), (24, 99, 95), (28, 118, 94.5), (29, 138, 97)],
 [(29.4, 152.5, 113), (4, 158, 130), (-24, 156, 143), (-27.6, 138, 144), (-27, 114.2, 142.5), (-7, 107.6, 132.7), (11.5, 93.5, 121.5), (31, 83, 107.5), (37, 94, 104), (39.5, 114, 103.5), (38.6, 135, 106)],
 [(37.4, 149, 121), (12, 153, 140), (-19, 151.5, 153.5), (-23.6, 135, 156), (-23, 113.6, 153), (0, 106, 143.5), (21, 91.6, 131.2), (41, 83.5, 117), (46, 94, 113.5), (47.5, 113, 113), (46, 132, 114.5)],
 [(45, 144.5, 128), (24, 148, 145), (-3, 146.5, 157.5), (-6.5, 131, 160.5), (-6, 115, 158), (10, 106, 150), (29.5, 92.5, 138), (48, 87.5, 124), (52, 97, 121), (53.5, 113, 120.5), (52, 128.5, 122)],
 [(51, 139.5, 133), (36, 142.5, 146), (17, 140, 155), (16, 128, 157.5), (16.5, 116.5, 155.5), (26, 106, 149), (39, 96.5, 140), (53, 94, 129.5), (56.5, 102, 127), (57.5, 113.5, 127), (56.5, 126.5, 128)],
 [(55.5, 133, 136), (47, 135.5, 143), (37, 133.5, 147.5), (36.5, 125.5, 149), (37, 117.5, 148), (42, 109.5, 144.5), (49, 103.5, 139), (56.5, 102.5, 133), (58.5, 107.5, 131.5), (59, 114, 131.5), (58.5, 123, 132.5)]]
def _place(p, i, j):
    """les branches montent et s'elargissent vers le moyeu ; la poignee ne bouge pas"""
    x, y, z = p
    if i > 4: return Vector(p)
    k = (1, .86, .58, .3, .07)[i]; return Vector((x, y, z + ((29, 25.5, 19, 11, 2)[i] if j in (9, 10) else (21, 18, 14.5, 8.5, 1.5)[i] if j == 8 else 14 * k)))
def _pas(a, b, x): t = min(1., max(0., (x - a) / (b - a))); return t * t * (3 - 2 * t)
def _herm(P, vif, ferme):
    """tangentes d'une courbe lissee (pas inegaux). vif[i] : 1 = arete vive. Rend (tangente d'arrivee, tangente de depart) par point, par unite de longueur"""
    n = len(P); T = []
    for i in range(n):
        a = P[i - 1] if (ferme or i) else None; c = P[(i + 1) % n] if (ferme or i < n - 1) else None; b = P[i]
        if a is None: d = (c - b) / max(1e-6, (c - b).length); T.append((d, d)); continue
        if c is None: d = (b - a) / max(1e-6, (b - a).length); T.append((d, d)); continue
        l, r = max(1e-6, (b - a).length), max(1e-6, (c - b).length); u, w = (b - a) / l, (c - b) / r; m = (u * r + w * l) / (l + r); v = vif.get(i, 0) if vif else 0
        T.append((m.lerp(u, v), m.lerp(w, v)))
    return T
def _arc(a, b, ta, tb, t):
    l = (b - a).length; t2, t3 = t * t, t * t * t; return a * (2 * t3 - 3 * t2 + 1) + ta * l * (t3 - 2 * t2 + t) + b * (3 * t2 - 2 * t3) + tb * l * (t3 - t2)
def grille(pas=4.25):
    """peau dense de la corne gauche : liste d'anneaux de points ; indices des anneaux de RANGS"""
    R = [[_place(p, i, j) for j, p in enumerate(r)] for i, r in enumerate(RANGS)]; n = len(R[0]); cols = [_herm([r[j] for r in R], None, False) for j in range(n)]; L = []; rep = []
    for i in range(len(R) - 1):
        k = max(2, round(max((R[i + 1][j] - R[i][j]).length for j in range(n)) / pas)); rep.append(len(L))
        for q in range(k): L.append([_arc(R[i][j], R[i + 1][j], cols[j][i][1], cols[j][i + 1][0], q / k) for j in range(n)])
    rep.append(len(L)); L.append(R[-1]); G = []
    for i, r in enumerate(L):
        t = min(1, max(0, (i - rep[10]) / (rep[12] - rep[10]))); T = _herm(r, {**VIFS, 2: .35 + .35 * t, 4: .55 + .2 * t}, True); g = []           # aretes de la face des boutons plus nettes
        for j in range(n): b = (j + 1) % n; g += [_arc(r[j], r[b], T[j][1], T[b][0], q / SUB[j]) for q in range(SUB[j])]
        G.append(g)
    m = len(G[0]); js = sum(SUB[:CO])
    for _ in range(5):                                       # petits lissages : fond les facettes, garde l'arete de la couture
        G = [G[0]] + [[(g[j] * 2 + ((G[i - 1][j] + G[i + 1][j]) * .5 + (g[j - 1] + g[(j + 1) % m]) * .5)) / 4 if j != js else (g[j] * 2 + G[i - 1][j] + G[i + 1][j]) / 4 for j in range(m)] for i, g in enumerate(G) if 0 < i < len(G) - 1] + [G[-1]]
    K = cadre_plaque(1, *TRIM).inverted(); Z = K.inverted(); KF = cadre_plaque(1, *FPV).inverted(); ba, bf = rentre(bord_aplat(1), -1.6), [(p[0] * GP, p[1] * GP) for p in rentre(bord_fpv(1), -2.2)]
    for g in G[rep[10]:rep[16]]:                               # face des boutons : vraiment plane jusqu'a ses bords
        for j in range(m):
            q, u = K @ g[j], KF @ g[j]; w = max(_pas(-44, -20, q.y) * (1 - _pas(0, 7, _ecart(ba, q.x, q.y))), 1 - _pas(0, 6, _ecart(bf, u.x, u.y))) * (1 - _pas(6, 13, abs(q.z)))
            if w: q.z *= 1 - w; g[j] = Z @ q
    a, b = G[-1], sum(G[-1], Vector()) / m                    # nez : deux anneaux qui se referment, bombes
    d = Vector((.96, 0, .1)); G.append([p.lerp(b, .14) + d * 1.6 for p in a]); G.append([p.lerp(b, .40) + d * 3.2 for p in a]); G.append([p.lerp(b, .72) + d * 4.0 for p in a]); return G, rep, js
def deplie(G, jc):
    """deplie la peau (coupee le long de la colonne jc, cachee) sans l'etirer ; rend les places en mm, anneau par anneau, m + 1 points"""
    m = len(G[0]); V = [G[i][(jc + k) % m] for i in range(len(G)) for k in range(m + 1)]; W = m + 1; F = [(i * W + k, i * W + k + 1, (i + 1) * W + k + 1, (i + 1) * W + k) for i in range(len(G) - 1) for k in range(m)]
    me = D.meshes.new('TMP_DEPLI'); me.from_pydata(V, [], F); me.uv_layers.new(name='UVMap'); o = D.objects.new('TMP_DEPLI', me); bpy.context.scene.collection.objects.link(o); vl = bpy.context.view_layer; av = vl.objects.active
    for q in list(bpy.context.selected_objects): q.select_set(False)
    vl.objects.active = o; o.select_set(True); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.unwrap(method='MINIMUM_STRETCH', iterations=60, margin=0); bpy.ops.object.mode_set(mode='OBJECT')
    U = [None] * len(V); u = o.data.uv_layers.active.data
    for p in o.data.polygons:
        for l in p.loop_indices: U[o.data.loops[l].vertex_index] = u[l].uv.copy()
    s3 = sum(p.area for p in o.data.polygons); s2 = sum(abs(sum(U[f[k]].cross(U[f[(k + 1) % 4]]) for k in range(4))) / 2 for f in F); D.objects.remove(o); D.meshes.remove(me); vl.objects.active = av
    k = math.sqrt(s3 / s2); U = [x * k for x in U]; sens = sum(sum(U[f[q]].cross(U[f[(q + 1) % 4]]) for q in range(4)) for f in F)
    if sens < 0: U = [Vector((x.x, -x.y)) for x in U]
    B = None
    for a in range(0, 180, 3):                               # orientation la moins haute
        c, s = cos(radians(a)), sin(radians(a)); Q = [Vector((c * x.x - s * x.y, s * x.x + c * x.y)) for x in U]; h = max(q.y for q in Q) - min(q.y for q in Q)
        if B is None or h < B[0]: B = (h, Q)
    Q = B[1]; e = sorted((V[f[1]] - V[f[0]]).length / max(1e-6, (Q[f[1]] - Q[f[0]]).length) for f in F); print('DEPLI etirement (tour) 5 %%, 95 %% : %.2f %.2f' % (e[len(e) // 20], e[-len(e) // 20])); return [Q[i * W:(i + 1) * W] for i in range(len(G))]
def fil(m, a, b, n, r=.52, h=.55, mat='INT_FIL'):
    """un point de couture : petit boudin a trois pans, bouts plonges dans le cuir"""
    d = (b - a).normalized(); w = d.cross(n).normalized(); P = []
    for t, z, k in ((0, -.35, .6), (.2, h * .8, 1), (.8, h * .8, 1), (1, -.35, .6)): q = a.lerp(b, t) + n * z; P.append([q - w * r * k - n * r * .5, q + n * r * .5, q + w * r * k - n * r * .5])
    m.anneaux(P, mat, ferme=False)
def rang(m, P, bvh, ecart=0., pas=3.6, lg=2.6, dec=None, **k):
    """rang de points le long de la ligne P, posee sur la surface ; dec : decalage de cote en plus, par point"""
    L = [0.]
    for a, b in zip(P, P[1:]): L.append(L[-1] + (b - a).length)
    n = max(1, int(L[-1] / pas)); i = 0
    for q in range(n):
        s = (q + .5) * L[-1] / n
        while i < len(L) - 2 and L[i + 1] < s: i += 1
        t = (s - L[i]) / max(1e-9, L[i + 1] - L[i]); p = P[i].lerp(P[i + 1], t); d = (P[i + 1] - P[i]).normalized(); p, nn, _, _ = bvh.find_nearest(p)
        e = ecart + (dec[i] + (dec[i + 1] - dec[i]) * t if dec else 0)
        if e: p, nn, _, _ = bvh.find_nearest(p + d.cross(nn).normalized() * e)
        d = (d - nn * d.dot(nn)).normalized(); fil(m, p - d * lg / 2, p + d * lg / 2, nn, **k)
def corne(m, peau, sg, gr, M, creux):
    """une corne et sa branche ; sg = 1 a gauche, -1 a droite. Pas de cuir dans le contour creux du repere M (aplat, plaque). Rend l'arbre de la surface entiere"""
    G, rep, js, jc, U = gr; n = len(G[0]); X = lambda p: Vector((p.x, p.y * sg, p.z)); Q = [[Vector((u.x, u.y * sg)) for u in l] for l in U]; T = [u for l in Q for u in l]
    x0, x1, y0, y1 = min(u.x for u in T) - 1, max(u.x for u in T) + 1, min(u.y for u in T) - 1, max(u.y for u in T) + 1; ca = peau.place(x1 - x0, y1 - y0, x0, y0, 'cuir_noir', col='#1d1f22', use='#4d4a45')
    pl = lambda i, j: Q[i][(j - jc) % n]; dec = [2. * _pas(rep[10], rep[12], i) for i in range(len(G))]; cut = [tuple(pl(i, js) + (pl(i, js - 1) - pl(i, js)).normalized() * dec[i]) for i in range(len(G))];      # sur la joue, couture ramenee du cote du pilote
    b0, b1 = rep[0], rep[-1]; ca.couture(cut[b0:b1 + 1], prof=1.1, pas=3.6)
    I = [m.pts([X(p) for p in g]) for g in G]; t0 = len(m.f)
    for i in range(len(G) - 1):
        for k in range(n):
            a, b = (jc + k) % n, (jc + k + 1) % n; q = [I[i][a], I[i][b], I[i + 1][b], I[i + 1][a]]; w = [ca.uv(*Q[i][k]), ca.uv(*Q[i][k + 1]), ca.uv(*Q[i + 1][k + 1]), ca.uv(*Q[i + 1][k])]
            if sg < 0: q.reverse(); w.reverse()
            m.face(q, 'INT_CUIR_CORNES', w)
    f = [I[-1][(jc + k) % n] for k in range(n)]; w = [ca.uv(*Q[-1][k]) for k in range(n)]; f, w = (f, w) if sg > 0 else (f[::-1], w[::-1]); m.face(f, 'INT_CUIR_CORNES', w)
    T = m.f[t0:]; K = M.inverted(); ici = {}
    def cache(v):
        if v not in ici: q = K @ m.v[v]; ici[v] = abs(q.z) < 13 and _dans(creux, q.x, q.y)
        return ici[v]
    g = [i for i in range(t0, len(m.f)) if not all(cache(v) for v in m.f[i])]; m.f, m.mt, m.uv = [m.f[:t0] + [q[i] for i in g] if q is m.f else q[:t0] + [q[i] for i in g] for q in (m.f, m.mt, m.uv)]
    vs = sorted({i for q in T for i in q}); ix = {v: i for i, v in enumerate(vs)}; b = BVHTree.FromPolygons([m.v[i] for i in vs], [[ix[i] for i in q] for q in T])
    lig = [X(G[i][js]) for i in range(rep[0], rep[17] + 1)]
    for e in (-1.7, 1.7): rang(m, lig, b, e, dec=[-sg * d for d in dec[rep[0]:rep[17] + 1]])
    # usure : dehors de la poignee (paume), devant (doigts), joue et haut de la tete (pouce), bord de la couture
    c = [sum(SUB[:k]) for k in range(11)]; z = lambda r, col, d, rx, ry, f, **k: ca.usure(*pl(rep[r], c[col] + d), rx, ry, f, **k)
    z(8, 1, 0, 30, 22, .55); z(9, 2, 0, 22, 18, .4); z(11, 1, 2, 24, 18, .35); z(9, 9, 2, 24, 18, .5); z(11, 9, 0, 18, 18, .4); z(13, 5, 3, 13, 10, .3); z(16, 3, 0, 18, 14, .2); z(4, 0, 4, 14, 10, .3)
    for i in range(rep[2], rep[16], 3): d = pl(i + 1, js) - pl(i - 1, js); ca.usure(*pl(i, js), 9, 2.8, .5, rot=math.degrees(math.atan2(d.y, d.x)))
    a = pl(rep[5], c[8]); ca.plis(a.x, a.y, 16, 14, ang=80 * sg, pas=4, f=.13); a = pl(rep[11], c[9]); ca.plis(a.x, a.y, 14, 14, ang=85 * sg, pas=4, f=.15); return b

# ------------------------------------------------------------------ plaques de boutons
TILT, PENCHE = 12.5, 8.                       # plaque inclinee vers l'avant ; tetes penchees vers le moyeu
XF = lambda z: -35.7 + (z - 105.5) * .222      # plan de la face pilote de la tete
TRIM, FPV = (139.5, 134.), (138., 129.)      # y, z : axe du compensateur, bouton FPV
def cadre_plaque(sg, y, z):
    """repere d'une plaque : droite, haut, vers le pilote ; posee sur la face inclinee de la tete"""
    t = radians(TILT); h = Vector((sin(t), 0, cos(t))); n = Vector((-cos(t), 0, sin(t))); return Matrix.Translation(Vector((XF(z), y * sg, z))) @ Matrix(((0, h.x, n.x), (-1, 0, 0), (0, h.z, n.z))).to_4x4() @ Matrix.Rotation(radians(-PENCHE * sg), 4, 'Z')
def arrondis(P, r=3., n=4):
    """polygone aux coins ronds ; r : un rayon ou une liste"""
    c = []; R = r if isinstance(r, (list, tuple)) else [r] * len(P)
    for i, p in enumerate(P):
        b = Vector(p); a, e = Vector(P[i - 1]), Vector(P[(i + 1) % len(P)]); u, w = (a - b), (e - b); k = min(R[i], u.length * .48, w.length * .48); p0, p1 = b + u.normalized() * k, b + w.normalized() * k
        c += [tuple(p0 * (1 - t) ** 2 + b * 2 * t * (1 - t) + p1 * t * t) for t in (j / n for j in range(n + 1))]
    return c if aire(c) > 0 else c[::-1]
def fleche(r, x, y, s, h=3.3): r.aplat([(x - .6, y - s * h / 2), (x + .6, y - s * h / 2), (x + .6, y - s * h * .02), (x + 1.65, y - s * h * .02), (x, y + s * h / 2), (x - 1.65, y - s * h * .02), (x - .6, y - s * h * .02)])
ROUGE_XY = (1.2, -34.)
def _dans(P, x, y):
    r = False
    for i in range(len(P)):
        (a, b), (c, d) = P[i - 1][:2], P[i][:2]
        if (b > y) != (d > y) and x < (c - a) * (y - b) / (d - b) + a: r = not r
    return r
def _ecart(P, x, y):
    """distance au contour, 0 dedans"""
    if _dans(P, x, y): return 0.
    d = 1e9
    for i in range(len(P)):
        (a, b), (c, e) = P[i - 1][:2], P[i][:2]; l = (c - a) ** 2 + (e - b) ** 2; t = min(1, max(0, ((x - a) * (c - a) + (y - b) * (e - b)) / l)) if l > 1e-9 else 0
        d = min(d, (a + t * (c - a) - x) ** 2 + (b + t * (e - b) - y) ** 2)
    return d ** .5
def bord_aplat(sg):
    """contour de la face du compensateur : jusqu'au bord dehors de la corne, pointe ronde sous MSTR DISC"""
    return arrondis([(p[0] * sg, p[1]) for p in ((-16.4, 18.6), (3, 20.6), (20.6, 16.4), (21, -4), (19.2, -26), (16.4, -44), (8, -58.5), (-6, -58.5), (-14.4, -45), (-17.4, -27), (-18, -6))], [4, 16, 4, 14, 16, 14, 8, 8, 14, 16, 12], 6)
def bord_fpv(s): return arrondis([(p[0] * s, p[1]) for p in ((-18.4, 16.4), (0, 18.4), (14.4, 18), (16.4, 2), (15.6, -18.6), (0, -21.6), (-10.6, -21.4), (-16.2, -4))], [4, 16, 4, 14, 4, 12, 4, 14], 5)
def feuille_volant():
    f = Feuille('PL_PLANCHE_G_VOLANT', 2048, 1024, 12.6); R = {}
    for sg in (1, -1):
        r = f.place(40, 74, -20, -55, genre='touche', fond='#17181a'); k = sg
        X = -11.2 if k > 0 else -16.0
        for y, s, t in ((9.9, 1, 'DN'), (-11.6, -1, 'UP')): r.texte(X, y, 'NOSE', 4.0, ancre='g', larg=12.2); fleche(r, X + 14.8, y, s, 4.4); r.texte(X + 18.6, y, t, 4.0, ancre='g', larg=6.6)
        r.arrondi(ROUGE_XY[0] * k, ROUGE_XY[1], 10.7, -137, 'MSTR', 3.5, dedans=True); r.arrondi(ROUGE_XY[0] * k, ROUGE_XY[1], 10.7, -64, 'DISC', 3.5, dedans=True); R['TRIM', sg] = r
    r = f.place(42, 48, genre='plaque', fond='#6f6c64'); r.arrondi(0, 0, 13.0, 90, 'FPV', 5.0); r.arrondi(0, 0, 13.0, -90, 'CAGE', 5.0, dedans=True); R['FPV'] = r
    r = f.place(22, 22, genre='rond', fond='#1b1c1e'); r.arrondi(0, 0, 7.4, 90, 'TCS', 3.0); R['TCS'] = r; r = f.place(13, 11, genre='touche', fond='#1b1c1e'); r.texte(0, 0, 'PTT', 3.9); R['PTT'] = r; f.ecrit(); return f, R
def plaque_ext(m, f, R, sg, b):
    """face du compensateur : aplat lisse de la corne elle-meme, moule sur sa surface ; creux de la bascule et du bouton rouge, oreille TCS dans la continuite"""
    M = cadre_plaque(sg, *TRIM); k = Maille(); r = R['TRIM', sg]; c = bord_aplat(sg); n = Vector(M.col[2][:3]); EP = .28
    def h(x, y):
        """hauteur du cuir au-dessus du plan de la face"""
        q, _, _, d = b.ray_cast(M @ Vector((x, y, 14)), -n, 40); return 14 - d if q else 0.
    S = lambda P, e: [(p[0], p[1], h(*p) + e) for p in P]
    X, Y = ROUGE_XY[0] * sg * GP, ROUGE_XY[1] * GP; puits, fente = cercle(8.9, 32, X, Y), rr(31.4 * GP, 14.4 * GP, 2.4, 5, 2.4 * sg * GP, -.6 * GP)
    k.anneaux([S(c, -.7), S(rentre(c, .3), .1), S(rentre(c, .9), EP)], SATIN); bord = rentre(c, .9); lim = [bord] + [rentre(t, -1.) for t in (puits, fente)]; V, E = [], []
    for l in lim: a = len(V); V += [Vector(p[:2]) for p in l]; E += [(a + i, a + (i + 1) % len(l)) for i in range(len(l))]
    dedans, hors = rentre(c, 2.4), [rentre(t, -2.4) for t in (puits, fente)]; V += [Vector((x * 5.2, y * 5.2)) for x in range(-5, 6) for y in range(-13, 6) if _dans(dedans, x * 5.2, y * 5.2) and not any(_dans(t, x * 5.2, y * 5.2) for t in hors)]
    W, _, T, *_ = delaunay_2d_cdt(V, E, [], 1, 1e-5); I = k.pts(S([tuple(p) for p in W], EP))
    for t in T:
        g = sum((W[i] for i in t), Vector((0, 0))) / 3
        if any(_dans(l, *g) for l in lim[1:]) or not _dans(bord, *g): continue
        t = list(t) if (W[t[1]] - W[t[0]]).cross(W[t[2]] - W[t[0]]) > 0 else list(t)[::-1]; k.face([I[i] for i in t], f.nom, [r.uv(W[i].x / GP, W[i].y / GP) for i in t])
    def creux(t, x, y, fond):
        """trou a bord doux, perpendiculaire a la surface ; rend son repere"""
        nl = Vector((h(x - 4, y) - h(x + 4, y), h(x, y - 4) - h(x, y + 4), 8)).normalized(); L = [S(rentre(t, -1.), EP), S(rentre(t, -.35), EP - .15)]; L += [[tuple(Vector(p) - nl * d) for p in S(rentre(t, e), EP)] for e, d in ((0, .8), (.3, fond + 1))]
        k.anneaux(L, SATIN); k.face(k.pts([tuple(Vector(p) - nl * fond) for p in S(rentre(t, .1), EP)]), 'INT_NOIR'); ax = Vector((1, 0, 0)); ax = (ax - nl * ax.dot(nl)).normalized(); A = Matrix((ax, nl.cross(ax), nl)).transposed().to_4x4(); A.translation = (x, y, h(x, y)); return A
    creux(fente, 2.4 * sg * GP, -.6 * GP, 4.); A = creux(puits, X, Y, 3.4); e = Maille(); e.tour([(8.7, -2.6), (7.7, -1.5), (6.7, -1.2), (6.2, -1.6), (6.1, -4)], 'INT_ACIER_NOIR', 30); k.ajoute(e, A); m.ajoute(k, M); k = Maille()
    # oreille du bouton TCS : cylindre et patte en biais, un peu en retrait de la plaque
    X, Y = -24.4 * sg, 5.4; e = Maille(); r = R['TCS']; q = cercle(10.4, 34, X, Y)
    e.anneaux([(rentre(q, .8), -13.8), (q, -13), (q, -.4), (rentre(q, .25), .15), (rentre(q, .8), .4)], SATIN); e.face(e.pts([(p[0], p[1], -13.8) for p in rentre(q, .8)])[::-1], SATIN); a = len(e.f); e.anneaux([(rentre(q, .8), .4), (cercle(4.8, 34, X, Y), .4)], f.nom)
    for i in range(a, len(e.f)): e.uv[i] = [r.uv(e.v[j].x - X, e.v[j].y - Y) for j in e.f[i]]
    e.anneaux([(cercle(4.8, 34, X, Y), .4), (cercle(4.5, 34, X, Y), 0), (cercle(4.5, 34, X, Y), -4)], 'INT_NOIR'); e.face(e.pts([(p[0], p[1], -2.6) for p in cercle(4.7, 20, X, Y)]), 'INT_NOIR')
    P = arrondis([(p[0] * sg, p[1]) for p in ((-10, 16.2), (-22, 15.8), (-32.0, 8.6), (-31.0, -2), (-14.5, -17), (-10, -18))], [2, 5, 5, 6, 6, 2]); e.plaque(P, [], -13, -.05, SATIN, tranche=SATIN, biseau=1.4); e.face(e.pts([(p[0], p[1], -13) for p in P])[::-1], SATIN); k.ajoute(e); m.ajoute(k, M @ Matrix.Scale(GP, 4)); return M, M @ A
def plaque_int(m, f, R, sg, b):
    """plaque claire FPV CAGE, bombee, et sa piqure"""
    M = cadre_plaque(sg, *FPV); k = Maille(); s = -sg; r = R['FPV']; c = bord_fpv(s); g = lambda p, z: z - (p[0] ** 2 + p[1] ** 2) * .0009
    A = [[(p[0], p[1], g(p, z)) for p in rentre(c, d)] for d, z in ((0, -9), (0, .5), (.35, 1.05), (1.1, 1.3))]; I = k.anneaux(A, 'INT_GRIS_POSTE'); n = len(c); bord = rentre(c, 1.1); Q = [[(p[0] * t, p[1] * t, g((p[0] * t, p[1] * t), 1.3)) for p in bord] for t in (1, .8, .6)]
    q = []
    for p in bord: a = math.atan2(p[1], p[0]); q.append((5.9 * cos(a), 5.9 * sin(a)))
    Q.append([(p[0], p[1], 1.25) for p in q]); a = len(k.f); k.anneaux(Q, f.nom)
    for i in range(a, len(k.f)): k.uv[i] = [r.uv(k.v[j].x, k.v[j].y) for j in k.f[i]]
    k.anneaux([[(p[0], p[1], 1.25) for p in q], [(p[0] * .97, p[1] * .97, .6) for p in q], [(p[0] * .97, p[1] * .97, -3) for p in q]], 'INT_NOIR'); k.tour([(5.7, -1.6), (5.5, 1.3), (5.1, 1.7), (4.4, 1.6), (4.2, -1)], 'INT_ACIER_NOIR', 30); k.face(k.pts([(p[0], p[1], -.6) for p in cercle(5.6, 20)]), 'INT_NOIR'); m.ajoute(k, M @ Matrix.Scale(GP, 4))
    L = [M @ Vector((p[0] * GP, p[1] * GP, 0)) for p in rentre(c, -1.5)]; rang(m, L + L[:1], b, 0, pas=3.0, lg=2.1, r=.4, h=.42); return M

# ------------------------------------------------------------------ moyeu
def _jupe(r, k=1.):
    """contour du moyeu : rond en haut, le bas descend entre les deux branches (points releves sur A_02)"""
    c = []
    for i in range(72):
        t = 2 * pi * i / 72; b = abs(((degrees(t) - 270 + 180) % 360) - 180); e = interp(b, [0, 12.2, 16, 12.8, 30, 14.2, 38, 14.0, 46, 10.5, 58, 6, 72, 2.8, 90, 1, 110, 0]); c.append(((r + e * k) * cos(t), (r + e * k) * sin(t)))
    return c
degrees = math.degrees
def moyeu(m):
    k = Maille(); n = 72; k.anneaux([(_jupe(37.0, 0), 25.4), (_jupe(37.4, .02), 26.4), (_jupe(38.4, .08), 26.9), (_jupe(40.6, .25), 26.3), (_jupe(43.4, .5), 24.2), (_jupe(45.6, .75), 20.9), (_jupe(46.9, .94), 16.8), (_jupe(47.3, 1), 12.6)][::-1], GAINE)
    k.anneaux([(_jupe(47.3, 1), 12.6), (_jupe(47.0, .97), 12.0), (_jupe(46.2, .92), 11.8)][::-1], 'INT_NOIR')
    k.anneaux([(_jupe(46.4, .93), 12.4), (_jupe(46.4, .96), 4), (_jupe(46.4, .92), -8), (_jupe(46, .7), -20), (_jupe(45, .3), -30), (_jupe(44, 0), -36)][::-1], GAINE)                                       # dessous, entre les branches
    k.tour([(40, -80.4), (44.6, -80.4), (46.4, -79.4), (47.1, -77.6), (47.3, 11.0), (46.9, 11.8), (45, 12)], SATIN, n)
    k.tour([(37.1, 25), (37.1, 27.2), (36.8, 27.8), (36.2, 28.1), (32.1, 28.1), (31.5, 27.8), (31.2, 27.2), (31.2, 24)], BAGUE, n)
    k.tour([(31.3, 24.2), (30.6, 24.4), (30.0, 25.2), (28.8, 25.9), (22, 26.6), (12, 27.0), (0, 27.1)], SATIN, n); lettres_relief(k, 'GlobalEye', 5.4, 1.12, .16, 0, -4.2, 26.2, 27.75, 'INT_VOLANT_LETTRE'); m.ajoute(k, Matrix.Translation((0, 0, DZ)) @ FACE @ Matrix.Diagonal((GM, GM, 1, 1)))

# ------------------------------------------------------------------ boutons
def demi_bascule(m, s, dy):
    """moitie du compensateur : coin strie, plus haut dehors qu'au milieu"""
    A = []
    for x, h, z in ((.35, 3.5, 6.4), (.8, 3.7, 6.9), (13.6, 4.9, 9.0), (14.4, 4.7, 8.6)):
        p = [(-6.4, -3), (-6.4, 1.2), (-6.2, 2.0), (-h - .4, z - .5), (-h, z)]
        for i in range(4): y = -h + 2 * h * (i + .5) / 4; e = h * .11; p += [(y - e * 1.5, z - .25 - .5 * (1 - abs(i - 1.5) / 1.5)), (y - e, z - 1.1), (y + e, z - 1.1), (y + e * 1.5, z - .25 - .5 * (1 - abs(i - 1.5) / 1.5))]
        p += [(h, z), (h + .4, z - .5), (6.2, 2.0), (6.4, 1.2), (6.4, -3)]; A.append([(s * x, y + dy * min(1, max(0, (w + 1) / 5)), w) for y, w in p])
    A = A if s > 0 else A[::-1]; I = m.anneaux([a[::-1] for a in A], 'INT_BOUTON', ferme=False); m.face(I[0], 'INT_BOUTON'); m.face(I[-1][::-1], 'INT_BOUTON')
def boutons(q, sge, MT, MF, R, f, b):
    """les commandes : memes noms, memes arguments, memes reglages, nouvelle place"""
    v = D.objects['CK_VOLANT_' + q]; a = {'G': 'gauche', 'D': 'droite'}[q]
    def met(nom, m, M, x, y, z, course=None, saillie=4, taille=5, neuf=None):
        n = f'VOLANT_{q}_{nom}'; c = Cadre((0, 0, 0), axes=[tuple(M.to_3x3().col[i]) for i in range(3)])
        if neuf: commande(n, m, c, 0, 0, 0, saillie, taille, 2., **neuf)
        o = D.objects['CK_' + n]; o.data = m.maillage('CK_' + n, c); o.parent = v; o.matrix_parent_inverse = Matrix.Identity(4); o.rotation_mode = 'QUATERNION'; o.scale = (1, 1, 1); L = (M @ Vector((x, y, z)) - Vector((0, 0, DZ))) / 1000; o.location = L
        if course: g = -c.n * course / 1000; o['glisse'] = list(g); action(o, o.animation_data.action.name if o.animation_data and o.animation_data.action else f"{int(o['arg'])}_CK_{n}", 'location', ((100, L), (200, L + g)))
        t = D.objects['PTR_' + n]; t.parent = o; t.matrix_parent_inverse = Matrix.Identity(4); t.location = c.v(0, 0, saillie); t.scale = (1, 1, 1); t.empty_display_size = taille / 1000; return o
    for nom, m, M, p, k in formes_boutons(sge, MT, MF, R, f, b):
        if nom == 'FPV': k['neuf'] = dict(arg={'G': 9510, 'D': 9511}[q], typ='BOUTON', genre='PB', titre=f'Volant FPV CAGE {a} (sans effet)', systeme='COMMANDES_VOL', vmin=0., vmax=1., pas=1.)
        met(nom, m, M, *p, **k)
def formes_boutons(*a):
    for nom, m, M, p, k in _formes(*a):
        if nom != 'ALTERNAT': m.v = [Vector(v) * GP for v in m.v]; p = tuple(c * GP for c in p)     # memes proportions que les plaques
        yield nom, m, M, p, k
def _formes(sge, MT, MF, R, f, b):
    MT, MR = MT
    m = Maille(); demi_bascule(m, -1, 1.1 * sge); demi_bascule(m, 1, -1.1 * sge); yield 'TRIM', m, MT, (2.4 * sge, -.6, -1.1), dict(saillie=6, taille=9)
    m = Maille(); m.tour([(5.4, -4.6), (5.4, 1.4), (5.1, 2.5), (4.4, 3.2), (3.3, 3.2), (2.4, 2.4), (0, 2.1)], 'INT_ROUGE', 30); yield 'PA_COUPURE', m, MR, (0, 0, 0), dict(course=2., saillie=3.5, taille=6)
    m = Maille(); m.tour([(3.2, -3), (3.2, 2.0), (4.1, 2.8), (4.25, 4.6), (3.7, 6.0), (2.2, 6.8), (0, 7.0)], BLANCV, 26); yield 'SYNC', m, MT, (-24.4 * sge, 5.4, .2), dict(course=1.6, saillie=5, taille=5)
    # alternat radio : sous le bord de la joue, cote moyeu, la ou se pose l'index
    n = Vector((-.60, -sge * .78, -.10)).normalized(); h = (Vector((0, 0, 1)) - n * n.z).normalized(); dr = h.cross(n); M = Matrix((dr, h, n)).transposed().to_4x4(); p, _, _, _ = b.find_nearest(Vector((-17, sge * 137, 56))); M.translation = p; m = Maille(); c = rr(14.6, 12.4, 2.2, 3); I = m.anneaux([(c, -7), (c, .8), (rentre(c, .5), 1.4), (rentre(c, 1.2), 1.4), (rentre(c, 1.25), .6)], SATIN)
    c = rr(12, 9.8, 1.6, 3); I = m.anneaux([(c, -3), (c, 2.8), (rentre(c, .5), 3.4)], 'INT_BOUTON'); m.bouche(I[-1], f.nom, R['PTT']); yield 'ALTERNAT', m, M, (0, 0, 0), dict(course=1.5, saillie=3, taille=6)
    m = Maille(); m.tour([(3.5, -4), (3.5, 8.2)], 'INT_BOUTON', 28); m.tour([(3.5, 8.2), (4.0, 8.4), (4.15, 9.0), (4.15, 11.6), (3.7, 12.6), (2.6, 13.1), (0, 13.3)], BLANCV, 28); yield 'FPV', m, MF, (0, 0, 0), dict(course=1.6, saillie=9, taille=6)

# ------------------------------------------------------------------ colonne (origine : pivot au plancher ; axe du volant en (-100, 0, 680))
def _se(o, i, w, no, ni, n=48):
    """section fermee entre un point exterieur o et un point interieur i (x, z) ; w : demi-largeur ; no, ni : carrure de chaque cote"""
    o, i = Vector((o[0], 0, o[1])), Vector((i[0], 0, i[1])); c = (o + i) / 2; e = (o - i) / 2; P = []
    for k in range(n):
        t = 2 * pi * k / n; u, v = cos(t), sin(t); p = 2 / (no if v > 0 else ni); P.append(c + e * math.copysign(abs(v) ** p, v) + Vector((0, w * math.copysign(abs(u) ** p, u), 0)))
    return P
def colonne(q):
    m = Maille(); T = lambda P, d=(-100, 0, 680 + DZ): [p + Vector(d) for p in P]
    # carter de tete : arche derriere le moyeu, puis capot en pente qui descend dans le poteau
    def tranche(x, zt, zb, w, ra, rb, na=2., nb=2.):
        """section debout : arc du haut (hauteur ra), flancs droits, arc du bas (hauteur rb)"""
        P = []
        for k in range(29): t = pi * k / 28; u, v = cos(t), sin(t); P.append(Vector((x, w * math.copysign(abs(u) ** (2 / na), u), zt - ra + ra * v ** (2 / na))))
        for k in range(29): t = pi * k / 28; u, v = cos(t), sin(t); P.append(Vector((x, -w * math.copysign(abs(u) ** (2 / nb), u), zb + rb - rb * v ** (2 / nb))))
        return P
    S = [(82.4, 43.4, -43.4, 37, 43, 43), (81.4, 45, -45, 38.6, 44, 44), (83, 46, -46, 39.6, 45, 45), (85.7, 46.2, -46.2, 39.8, 42, 45), (86, 46.2, -66, 39.8, 41, 8), (87, 46.2, -69, 39.8, 41, 7), (116, 46.2, -69, 39.8, 41, 7), (119.5, 45.4, -69, 39.8, 40.6, 7), (123, 43, -69, 39.8, 39, 7, 2.1), (133, 33, -69, 39.6, 34, 7, 2.3), (141, 25, -69, 39.2, 30, 7, 2.5), (144.4, 20.4, -69, 38.2, 28, 7, 2.6), (146.2, 16, -68.4, 36.6, 26, 7, 2.6), (147, 11, -66.6, 33.6, 23, 7, 2.6)]
    S = [(s[0], s[1] * GM, s[2] * GM if s[2] > -60 else s[2] - 27, s[3] * GM, s[4] * GM, s[5] * GM if s[5] > 20 else s[5], *s[6:]) for s in S]; I = m.anneaux([T(tranche(*s)) for s in S], SATIN); m.face(I[-1], SATIN)
    # poteau : capots emboites, joints, vis
    def sec(z, x0, x1, w, n=5.6): return [Vector((-100, 0, 0)) + p for p in _se((x1, z), (x0, z), w, n, n)]
    H = [(618, 89.5, 143.4, 34.6), (420, 89.5, 142.6, 34), (418.8, 90.2, 141.9, 33.3), (417.4, 90.2, 141.9, 33.3), (416.2, 88.6, 143.4, 34.9), (150, 88, 144.2, 35.6), (148.8, 88.7, 143.5, 34.9), (147.4, 88.7, 143.5, 34.9), (146.2, 87.2, 145, 36.4), (92, 86.6, 145.6, 37)]
    H = [(*h[:3], h[3] + 6.6) for h in H]; m.anneaux([sec(*h) for h in H], SATIN)
    for z in (560, 440, 396, 270, 170):
        for s in (-1, 1): v = Maille(); vis(v, 0, 0, 2.8, 25 * s + z); m.ajoute(v, Matrix.Translation((interp(z, [92, 86.6, 146, 87.2, 150, 88, 416, 88.6, 420, 89.5, 618, 89.5]) - 100 - .3, s * 29, z)) @ FACE)
    for s in (-1, 1):                               # nervures creuses des flancs (A_10)
        for x in (105, 128):
            y = s * 41.; P = [Vector((x - 100 + d, y + s * h, z)) for z in (190, 384) for d, h in ((-3.4, .9), (-2, 2.0), (2, 2.0), (3.4, .9))]; A = [P[:4], P[4:]]; m.anneaux(A if s > 0 else A[::-1], SATIN, ferme=False)
    # embase : large capot bas qui couvre le soufflet
    E = [(41, 44, 194, 54, 6), (43, 42.6, 195.4, 55, 6), (62, 43, 195, 55, 6), (68, 46, 192, 54, 5.4), (73, 54, 184, 52, 5), (88, 68, 169, 50, 4.8), (100, 76, 159, 48, 4.8), (106, 81, 153, 45.6, 5), (108, 86, 147, 43.4, 5.2)]; m.anneaux([sec(z, a, b, w, n) for z, a, b, w, n in E[::-1]], SATIN)
    m.anneaux([sec(41, 44, 194, 54, 6), sec(41, 52, 186, 47, 6)], 'INT_NOIR')
    # boitier rond accroche a la colonne (micro a main ?) et son cordon annele en boucle, cote pylone (A_02, A_09, D03)
    s = -1 if q == 'G' else 1; k = Maille(); g = [arrondis([(-w, 21 * w / 24), (0, 27 * w / 24), (w, 21 * w / 24), (w * 1.02, -8), (w * .62, -46 * h), (-w * .62, -46 * h), (-w * 1.02, -8)], [16, 16, 16, 22, 9, 9, 22], 6) for w, h in ((22.5, .97), (24, 1), (24, 1), (22.8, .98), (20.6, .95))]; g = [[p for p in c] for c in g]
    I = k.anneaux(list(zip(g, (0, 3, 13, 16.6, 18))), SATIN); k.bouche(I[-1], SATIN); k.tour([(17.6, 17.4), (17.6, 19.6), (16.9, 20.4), (15.6, 20.4), (15, 19.4)], 'INT_METAL', 40, 0, 2); k.tour([(15.1, 19.5), (12, 18.9), (10.2, 19.4), (8.6, 21), (5, 22.4), (0, 22.9)], SATIN, 32, 0, 2); k.tour([(7.2, 21.4), (6.6, 22.6), (4, 23.6), (0, 24)], 'INT_METAL', 24, 0, 2)
    m.ajoute(k, Matrix.Translation((-10.6, 0, 505)) @ FACE)
    P = [Vector((p[0], p[1] * s, p[2])) for p in ((79, 0, -216), (78, 1, -232), (76, 7, -262), (76, 20, -292), (80, 37, -306), (89, 49, -290), (98, 51.5, -250), (104, 51.7, -180), (106, 51, -110), (106, 46, -74), (107, 36, -58))]; Tg = _herm(P, None, False); L = []
    for i in range(len(P) - 1): k = max(2, round((P[i + 1] - P[i]).length / 2.1)); L += [_arc(P[i], P[i + 1], Tg[i][1], Tg[i + 1][0], j / k) for j in range(k)]
    m.tube(T(L, (-100, 0, 680)), [5.4 if j % 2 else 4.3 for j in range(len(L))], CAOUT, 10); return m
def soufflet():
    """soufflet carre au plancher (z du plancher = -40 dans le repere de la colonne) ; demi-largeur 66 mm au plus"""
    m = Maille(); x0 = 18.; c = lambda a, b, r, z: ([(p[0] + x0, p[1]) for p in rr(2 * a, 2 * b, r, 4)], z); m.anneaux([c(108, 66, 14, -41), c(108, 66, 14, -36.6), c(107.2, 65.2, 13.4, -35.8), c(97, 59, 12, -35.6)], 'INT_ACIER_NOIR'); A = []
    for i in range(7):
        z = -36 + i * 10.8; k = i * 2.0; A += [c(95 - k * 2.2, 60 - k * 1.1, 15, z + .4), c(95.6 - k * 2.2, 61 - k * 1.1, 15, z + 3.4), c(95 - k * 2.2, 60.4 - k * 1.1, 15, z + 5.6), c(87 - k * 2.2, 53.6 - k * 1.1, 12, z + 9.0), c(87 - k * 2.2, 53.4 - k * 1.1, 12, z + 10.2)]
    I = m.anneaux(A, CAOUT); m.face(I[-1], 'INT_NOIR')
    for x in (-82, -27, 27, 82):
        for s in (-1, 1): vis(m, x0 + x, s * 61.8, 2.6, 30 * s + x, -36.6)
    return m

# ------------------------------------------------------------------ assemblage
def corps(q, peau, f, R, gr):
    """maillage du volant et ce qu'il faut pour poser ses boutons"""
    sge = 1 if q == 'G' else -1; m = MailleN(); peau.vide(); B = {}
    for sg in (1, -1):
        M, c = (cadre_plaque(sg, *TRIM), rentre(bord_aplat(sg), 1.6)) if sg == sge else (cadre_plaque(sg, *FPV), [(p[0] * GP, p[1] * GP) for p in rentre(bord_fpv(-sg), 2)]); B[sg] = corne(m, peau, sg, gr, M, c)
        if sg == sge: MT = plaque_ext(m, f, R, sg, B[sg])
        else: MF = plaque_int(m, f, R, sg, B[sg])
    moyeu(m); return m, sge, MT, MF, B[sge]
def prepare():
    G, rep, js = grille(); jc = sum(SUB[:10]); return Peau('INT_CUIR_CORNES', 4096, 1024, 5.1), (G, rep, js, jc, deplie(G, jc))
def tout():
    peau, gr = prepare(); f, R = feuille_volant(); ax = Cadre((0, 0, 0), axes=ID)
    for q in 'GD':
        m, sge, MT, MF, b = corps(q, peau, f, R, gr); m.v = [Vector(v) - Vector((0, 0, DZ)) for v in m.v]; o = D.objects['CK_VOLANT_' + q]; o.data = m.maillage('CK_VOLANT_' + q, ax, 40); o.location = (-.1, 0, .68 + DZ / 1000); boutons(q, sge, MT, MF, R, f, b); D.objects['CK_COLONNE_' + q].data = colonne(q).maillage('CK_COLONNE_' + q, ax, 35)
        c = Cadre((11.7, AXE[q][1], -.66), axes=ID); o = poser('SOUFFLET_' + q, soufflet(), c, coll='CK_STRUCTURE'); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0); o.scale = (1, 1, 1)
        for n in ('CK_VOLANT_' + q, 'CK_COLONNE_' + q, 'SOUFFLET_' + q): D.objects[n].data.calc_loop_triangles(); print('TRIANGLES', n, len(D.objects[n].data.loop_triangles))
    for c in peau.cartes:                        # millimetres du cuir comptes plus petits : meme peau, meme nettete, grain plus gros
        d = c.d; d.update({k: d[k] / GRAIN for k in ('w', 'h', 'x0', 'y0')})
        for u in d['usure'] + d['plis']: u.update({k: u[k] / GRAIN for k in ('x', 'y', 'rx', 'ry', 'pas') if k in u})
        for u in d['coutures']: u['p'] = [[a / GRAIN for a in p] for p in u['p']]; u.update({k: u[k] / GRAIN for k in ('prof', 'pas') if k in u})
    peau.px *= GRAIN; peau.ecrit()
