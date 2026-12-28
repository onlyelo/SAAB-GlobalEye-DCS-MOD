"""Viseur tete haute, vitre fumee, stores lateraux, entourages de vitres, montants et compas. Tout est calcule en mm dans les axes de l'avion (cadre W) ; la gauche est modelee, la droite est son miroir (textes exceptes).
Les six reperes VERRE_VISEUR*_CENTER / _DOWN / _RIGHT ne bougent jamais : la glace garde sa courbure autour d'eux."""
import shutil
from mathutils.bvhtree import BVHTree
from mathutils.geometry import intersect_point_line
from .pieces import *
import numpy as np
W = Cadre((0, 0, 0), axes=((1, 0, 0), (0, 1, 0), (0, 0, 1))); OEIL = Vector((11100, 530, 610))
NO, HA, GA, FU = 'INT_VISEUR_NOIR', 'INT_HABILLAGE_NOIR', 'INT_GARNITURE', 'INT_VERRE_FUME'
STORE = FU                               # film bleu transparent des images A_08 et A_11 ('INT_STORE' : toile opaque)
V3 = lambda *a: Vector(a)

# ------------------------------------------------------------------ outils de la zone
def rep(o, n, haut=(0, 0, 1)):
    """repere local (x a droite, y en haut, z = n) pose en o, en mm avion"""
    n = Vector(n).normalized(); x = Vector(haut).cross(n).normalized(); y = n.cross(x); return Matrix.Translation(o) @ Matrix((x, y, n)).transposed().to_4x4()
def retourne(m): m.f = [f[::-1] for f in m.f]; m.uv = [u[::-1] if u else u for u in m.uv]; return m
def miroir(m): m.v = [V3(v.x, -v.y, v.z) for v in m.v]; return retourne(m)
def cote(m, s): return m if s > 0 else miroir(m)
def aires(m):
    for f in m.f:
        k = Vector()
        for i in range(len(f)): k += m.v[f[i]].cross(m.v[f[(i + 1) % len(f)]])
        yield f, k / 2
def dehors(m):
    """solide ferme : peau vers l'exterieur"""
    c = sum(m.v, Vector()) / len(m.v)
    return m if sum((m.v[f[0]] - c).dot(k) for f, k in aires(m)) > 0 else retourne(m)
def vers(m, p=OEIL):
    """nappe ouverte : peau tournee vers le point p"""
    return m if sum((Vector(p) - m.v[f[0]]).normalized().dot(k) for f, k in aires(m)) > 0 else retourne(m)
def loft(S, mat, n=2, bouts=True):
    """solide : S = [(centre, axe a, axe b, largeur, epaisseur, rayon)]"""
    m = Maille(); I = m.anneaux([[Vector(c) + Vector(a) * p[0] + Vector(b) * p[1] for p in rr(w, h, r, n)] for c, a, b, w, h, r in S], mat)
    if bouts: m.face(I[-1], mat); m.face(I[0][::-1], mat)
    return dehors(m)
def cyl(a, b, r, mat, n=24, ch=.8):
    """cylindre chanfreine de a vers b"""
    n = max(8, round(n * .62)); a, b = Vector(a), Vector(b); u = (b - a).normalized(); l = (b - a).length; k = Maille(); k.tour([(r - ch, 0), (r, ch), (r, l - ch), (r - ch, l), (0, l)], mat, n); k.face(k.pts([(p[0], p[1], 0) for p in cercle(r - ch, n)])[::-1], mat)
    return k.bouge(rep(a, u, (0, 0, 1) if abs(u.z) < .9 else (1, 0, 0)))
def cap_vis(m, M, r=3.4):
    """vis a tete cylindrique creuse"""
    k = Maille(); k.tour([(r, -.5), (r, r * .75), (r * .86, r * .95), (r * .56, r * .95)], 'INT_ACIER_NOIR', 10); a = cercle(r * .56, 10); k.anneaux([(a, r * .95), (a, r * .3)], 'INT_NOIR'); k.face(k.pts([(p[0], p[1], r * .3) for p in a]), 'INT_NOIR'); m.ajoute(k, M)
def suite(P, pas=None, n=None, ferme=False):
    """ligne brisee redecoupee a pas egal"""
    P = [Vector(p) for p in P]; Q = P + [P[0]] if ferme else P; L = [0]
    for a, b in zip(Q, Q[1:]): L.append(L[-1] + (b - a).length)
    n = n or max(2, round(L[-1] / pas)); r = []; j = 0
    for i in range(n if ferme else n + 1):
        s = L[-1] * i / n
        while j < len(Q) - 2 and L[j + 1] < s: j += 1
        r.append(Q[j].lerp(Q[j + 1], (s - L[j]) / max(1e-9, L[j + 1] - L[j])))
    return r
def catmull(P, k):
    n = len(P); r = []
    for i in range(n):
        a, b, c, d = (Vector(P[(i + j) % n]) for j in (-1, 0, 1, 2))
        for q in range(k): t = q / k; r.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return r
def nappe_texte(m, rect, mat, w, h, pt, nx=6, ny=2):
    """etiquette souple : pt(x, y) donne le point 3D du dessin"""
    I = [m.pts([pt(-w / 2 + w * i / nx, -h / 2 + h * j / ny) for i in range(nx + 1)]) for j in range(ny + 1)]
    for j in range(ny):
        for i in range(nx): m.face((I[j][i], I[j][i + 1], I[j + 1][i + 1], I[j + 1][i]), mat, [rect.uv(-w / 2 + w * a / nx, -h / 2 + h * b / ny) for a, b in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))])

# ------------------------------------------------------------------ mur du poste
_C = {}
def mur():
    if 'arbre' not in _C:
        o = D.objects['PAROI_POSTE']; M = o.matrix_world; V = [M @ v.co * 1000 for v in o.data.vertices]; F = [tuple(p.vertices) for p in o.data.polygons]; _C['arbre'] = BVHTree.FromPolygons(V, F); _C['V'], _C['F'] = V, F
        N = [Vector() for _ in V]
        for f in F:
            k = Vector()
            for i in range(len(f)): k += V[f[i]].cross(V[f[(i + 1) % len(f)]])
            c = sum((V[i] for i in f), Vector()) / len(f)
            if k.dot(V3(c.x - 300 if c.x > 11600 else c.x, 0, 500) - c) < 0: k = -k
            for i in f: N[i] += k
        _C['N'] = [k.normalized() if k.length else V3(0, 0, -1) for k in N]; E = {}
        for f in F:
            for i in range(len(f)): e = frozenset((f[i], f[(i + 1) % len(f)])); E[e] = E.get(e, 0) + 1
        A = {}
        for e, c in E.items():
            if c == 1: a, b = tuple(e); A.setdefault(a, []).append(b); A.setdefault(b, []).append(a)
        vu = set()
        for s in A:
            if s in vu: continue
            l = [s]; vu.add(s)
            while True:
                q = [k for k in A[l[-1]] if k not in vu]
                if not q: break
                l.append(q[0]); vu.add(q[0])
            P = [V[i] for i in l]
            if len(P) > 150 or max(p.y for p in P) < 0: continue
            P = suite(P, n=88 if len(P) > 60 else 76, ferme=True)
            for _ in range(5): P = [(P[i - 1] + 2 * P[i] + P[(i + 1) % len(P)]) / 4 for i in range(len(P))]
            _C['PB' if len(l) > 60 else 'VL'] = P
    return _C['arbre']
def baie(nom): mur(); return _C[nom]
def contact(p):
    """point du mur le plus proche et sa normale vers l'interieur (normale lissee)"""
    q, n, i, _ = mur().find_nearest(Vector(p)); f = _C['F'][i]; w = [1 / max(1, (q - _C['V'][j]).length) for j in f]; n = sum((_C['N'][j] * a for j, a in zip(f, w)), Vector()).normalized(); return q, n
def dist(p, P): return min((p - (lambda q, t: P[i - 1] if t < 0 else P[i] if t > 1 else q)(*intersect_point_line(p, P[i - 1], P[i]))).length for i in range(len(P)))
def bord(nom):
    """chaque point du bord de baie : (point, normale vers l'interieur, direction qui s'eloigne du trou)"""
    P = baie(nom); n = len(P); r = []; G = sum(P, Vector()) / n
    N = [contact(p)[1] for p in P]
    for _ in range(3): N = [(N[i - 1] + 2 * N[i] + N[(i + 1) % n]).normalized() for i in range(n)]
    T = [(P[(i + 1) % n] - P[i - 1]).cross(N[i]).normalized() for i in range(n)]
    if sum(t.dot(p - G) for t, p in zip(T, P)) < 0: T = [-t for t in T]
    return list(zip(P, N, T))

# ------------------------------------------------------------------ habillage des parois
def fmin(*a, k=14):
    r = a[0]
    for b in a[1:]: h = max(0, min(1, .5 + .5 * (b - r) / k)); r = b + (r - b) * h - k * h * (1 - h)
    return r
def champ_noir(p):
    a, b = dist(p, baie('PB')), dist(p, baie('VL')); c = dist(V3(p.x, -p.y, p.z), baie('PB')); f = fmin(a - 46, b - 40, a + b - 222)
    return min(f, a + c - 150, max(11962 - p.x, p.y - 372))
def champ_garniture(p): return max(-champ_noir(p) - 10, 10296 - p.x, 716 - p.z, min(314 - p.y, 11962 - p.x, p.x - 11480))      # jusqu'a la cloison, et derriere le panneau superieur
def peau(champ, h, mat, pas=24):
    """morceau de paroi double : suit le mur a h mm, coupe net la ou champ = 0, avec sa tranche"""
    mur(); V, N, F = _C['V'], _C['N'], _C['F']; P, Q, T = [], [], []; ref = {}
    def som(i):
        if i not in ref: ref[i] = len(P); P.append(V[i]); Q.append(N[i])
        return ref[i]
    for f in F:
        if max(V[i].x for i in f) < 10290 or max(V[i].y for i in f) < -1 or max(V[i].z for i in f) < 340 or min(V[i].x for i in f) > 12760: continue
        for j in range(1, len(f) - 1): T.append((som(f[0]), som(f[j]), som(f[j + 1])))
    mil = {}
    def m2(a, b):
        e = (min(a, b), max(a, b))
        if e not in mil:
            c = (P[a] + P[b]) / 2; k = ((c - Q[a] * (c - P[a]).dot(Q[a])) + (c - Q[b] * (c - P[b]).dot(Q[b]))) / 2; mil[e] = len(P); P.append(c.lerp(k, .7 if Q[a].dot(Q[b]) > .8 else 0)); Q.append((Q[a] + Q[b]).normalized())
        return mil[e]
    val = {}
    def fv(i):
        if i not in val: val[i] = max(champ(P[i]), -P[i].y)
        return val[i]
    def long(a, b):
        """on ne decoupe finement que le long de la limite du champ"""
        l = (P[a] - P[b]).length; return l > pas and (l > 130 or fv(a) * fv(b) < 0 or min(abs(fv(a)), abs(fv(b))) < l * .35)
    while True:
        R, coupe = [], False
        for t in T:
            L = [long(t[i], t[(i + 1) % 3]) for i in range(3)]
            if not any(L): R.append(t); continue
            coupe = True; k = sum(L)
            if k == 3: a, b, c = m2(t[0], t[1]), m2(t[1], t[2]), m2(t[2], t[0]); R += [(t[0], a, c), (a, t[1], b), (c, b, t[2]), (a, b, c)]
            elif k == 1: i = L.index(True); a, b, c = t[i], t[(i + 1) % 3], t[(i + 2) % 3]; d = m2(a, b); R += [(a, d, c), (d, b, c)]
            else: i = L.index(False); a, b, c = t[i], t[(i + 1) % 3], t[(i + 2) % 3]; d, e = m2(b, c), m2(c, a); R += [(a, b, d), (a, d, e), (e, d, c)]
        T = R
        if not coupe: break
    f = [fv(i) for i in range(len(P))]; X = {}; m = Maille(); ids = {}
    def pos(k):
        if k not in ids:
            if isinstance(k, tuple): t = f[k[0]] / (f[k[0]] - f[k[1]]); p, q = P[k[0]].lerp(P[k[1]], t), Q[k[0]].lerp(Q[k[1]], t).normalized()
            else: p, q = P[k], Q[k]
            ids[k] = len(m.v); m.v.append(p + q * h); X[ids[k]] = (p, q)
        return ids[k]
    E = {}
    for t in T:
        c = []
        for i in range(3):
            a, b = t[i], t[(i + 1) % 3]
            if f[a] <= 0: c.append(pos(a))
            if (f[a] <= 0) != (f[b] <= 0): c.append(pos((min(a, b), max(a, b))))
        if len(c) < 3: continue
        k = (m.v[c[1]] - m.v[c[0]]).cross(m.v[c[2]] - m.v[c[0]])
        if k.dot(X[c[0]][1]) < 0: c.reverse()
        m.face(c, mat)
        for i in range(len(c)): E[(c[i], c[(i + 1) % len(c)])] = 1
    for a, b in [e for e in E if (e[1], e[0]) not in E]:
        if abs(m.v[a].y) < 1 and abs(m.v[b].y) < 1: continue
        if (m.v[a] - m.v[b]).length > .01: i, j = m.pts([X[a][0], X[b][0]]); m.face((b, a, i, j), mat)
    return m
def moulure(nom, S, mat, g=None):
    """jonc continu autour d'une baie. S : [(distance au bord, hauteur au-dessus du mur)]"""
    B = bord(nom); m = Maille(); m.anneaux([[p + t * a + n * b for p, n, t in B] for a, b in S], mat); return vers(m)
def deux(nom, m, coll='CK_STRUCTURE'):
    """pose la piece gauche et son miroir"""
    k = Maille().ajoute(m); poser(nom + '_G', m, W, coll=coll); poser(nom + '_D', miroir(k), W, coll=coll)

ZR = 384.                               # dessus du rebord de vitre (flancs.py)
def gorge(m):
    """fente du store entre deux levres, posee sur le rebord"""
    P = [bas_vitre(10745 + 735 * i / 10) for i in range(11)]
    for d, l, h, mat in ((0, 6, .6, 'INT_NOIR'), (-9, 2, 3.4, NO), (9, 2, 3.4, NO)):
        k = Maille(); k.anneaux([[V3(p.x, p.y + d + a, ZR + b) for p in P] for a, b in ((l, -2), (l - .8, h), (-l + .8, h), (-l, -2))], mat, ferme=False); m.ajoute(vers(k, V3(11000, 400, 5000)))
def habillage():
    m = peau(champ_noir, 5, HA, 50)
    for nom in ('PB', 'VL'):
        m.ajoute(moulure(nom, [(1.5, -40), (-2, -8), (-1.4, 4), (2, 8.4), (11, 9), (15, 4)], 'INT_NOIR'))
        m.ajoute(moulure(nom, [(15, 4), (17, 7.4), (19.2, 4)], HA))
    gorge(m)
    # vis de fixation de l'entourage
    for nom, K in (('PB', (16, 30, 44)), ('VL', (12, 27, 41, 62))):
        B = bord(nom)
        for i in K:
            p, n, t = B[i % len(B)]
            if p.y > 60: m.ajoute(tete(), rep(p + t * 26 + n * 5.4, n))
    deux('HABILLAGE_VITRES', m)
    deux('GARNITURE_PLAFOND', peau(champ_garniture, 2.5, GA, 50).ajoute(bourrelet()).ajoute(plafond_bas()))
def zmur(x, y):
    h = mur().ray_cast(V3(x, y, 600), V3(0, 0, 1))[0]; return h.z if h else 1200.
def pan(x): return 937.5 - (x - 11515) * .3561 - 9.                 # plan du bord de la console (plafond.py), a cette abscisse
def pli_y(x, z, y0, y1=780.):
    """la ou un plafond a la hauteur z rencontre la paroi, en s'ecartant de l'axe"""
    y = y0
    while y < y1 and zmur(x, y) - 2.5 > z: y += 2.
    return y
AVN = 11893.                                                       # contre le cadre noir du pare-brise
def bas(x): return 822 - (x - 11418) * .055                         # grand pan incline, plus bas que la console
ENCOCHE = [(11418, 506), (11497, 506), (11497, 470), (11512, 470), (11512, 409), (11640, 409), (11640, 484), (AVN, 484)]
def plafond_ar():
    """suite du pan vers l'arriere, au-dessus du pilote : il monte comme la console, puis rejoint la paroi ; cote axe, une pente douce remonte jusqu'au flanc de carbone (P6)"""
    X = [11418 - 768 * (i / 30) for i in range(31)]; L = []; YE = 455.
    for x in X:
        u = max(0, min(1, (11160 - x) / 510)); z = 822 + (11418 - x) * .33; h = zmur(x, YE) + 2; z = z + (max(h, z) - z) * (u * u * (3 - 2 * u)); a = V3(x, 313.4, min(pan(x) + .46 * (11640 - x), zmur(x, 314) - 1)); a.z = max(a.z, z); b = V3(x, YE, z); yc = pli_y(x, z, YE); c = V3(x, yc + 4, z); d = (a - b)
        L.append([a, a.lerp(b, .35), a.lerp(b, .7)] + [b + d * (1 - t) ** 2 * (26 / max(26, d.length)) + (c - b) * t * t * (26 / max(26, (c - b).length)) for t in (0, .25, .5, .75, 1)] + [b.lerp(c, .5), c])
    k = Maille(); k.anneaux(L, GA, ferme=False); k = vers(k, V3(11150, 480, 200)); e = L[0]; q = Maille(); q.anneaux([[V3(p.x, p.y, max(p.z, min(zmur(p.x, p.y), pan(11418) + 100)) + 2) for p in e[:-1]] + [V3(11418, 508, pan(11418) + 100)], e[:-1] + [V3(11418, 508, e[-1].z)]], GA, ferme=False); return k.ajoute(vers(q, V3(11900, 430, 700)))
def plafond_bas():
    """images A_12, P1, P5, P6 : le plafond affleure le bord de carbone, puis descend en un grand pan ou l'attache du viseur est encastree"""
    m = Maille(); X = [11418 + (11992 - 11418) * i / 46 for i in range(47)]; z = lambda x: pan(x) + .46 * max(0, 11640 - x); A = [V3(x, 313.4 - 24 * max(0, min(1, (x - 11885) / 50)), min(z(x), zmur(x, 314) - 1) + 3 * max(0, min(1, (x - 11885) / 50))) for x in X]; B = [V3(x, max(316, pli_y(x, z(x), 314) + 3), z(x)) for x in X]
    m.ajoute(plafond_ar()); k = Maille(); k.anneaux([[a.lerp(b, u) for a, b in zip(A, B)] for u in (0, .33, .66, 1)], GA, ferme=False); m.ajoute(vers(k, V3(11500, 400, 0)))
    # grand pan : contour vu de dessous, bord exterieur la ou il touche la paroi
    N = 26; E = [(x, pli_y(x, bas(x), 490) + 4) for x in (AVN + (11418 - AVN) * i / N for i in range(N + 1))]; C = [ENCOCHE[0]]
    for a, b in zip(ENCOCHE, ENCOCHE[1:]):
        n = max(1, int(math.dist(a, b) / 30)); C += [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(1, n + 1)]
    ni = len(C); P = C + E; s = 1 if aire(P) > 0 else -1
    if s < 0: P = P[::-1]
    R = [rentre(P, d) for d in (0, .7, 2.4, 6.)]; bord_ = [q in E for q in P]; k = Maille(); H = []
    for d, up in zip(R, (0, 0, 0, 0)): pass
    haut = [p if e else (p[0] - (10 if p[0] < 11419 else 0), p[1]) for p, e in zip(P, bord_)]
    L = [[V3(x, y, (bas(x) + 7 if x < 11419 else max(bas(x) + 8, min(zmur(x, y) + 4, bas(x) + 190)))) for x, y in haut], [V3(x, y, bas(x) + 6) for x, y in P], [V3(*R[1][i], bas(P[i][0]) + 2.4) for i in range(len(P))], [V3(*R[2][i], bas(P[i][0]) + .7) for i in range(len(P))], [V3(*R[3][i], bas(R[3][i][0])) for i in range(len(P))]]
    I = k.anneaux(L, GA); T = tessellate_polygon([[k.v[i] for i in I[-1]]])
    for q in T: k.face([I[-1][i] for i in q], GA)
    # chaque face vers le bas ou vers l'exterieur du pan
    for a, f in enumerate(k.f):
        n = (k.v[f[1]] - k.v[f[0]]).cross(k.v[f[2]] - k.v[f[0]])
        if a >= len(k.f) - len(T): ok = n.z < 0
        else: i = a % len(P); e = Vector(P[(i + 1) % len(P)]) - Vector(P[i]); ok = n.dot(V3(e.y, -e.x, -abs(n.z) * 0)) > 0
        if not ok: k.f[a] = f[::-1]
    m.ajoute(k); z0 = pan(11690)
    # bloc a six pans et lame du bati, dans les encoches (P5)
    k = Maille(); hx = [(11656, 446), (11668, 436), (11702, 436), (11714, 446), (11702, 482), (11668, 482)]; hx = hx if aire(hx) > 0 else hx[::-1]
    J = k.anneaux([[V3(x, y, z0 + 6) for x, y in hx], [V3(x, y, bas(11690) + 24) for x, y in hx], [V3(11685 + (x - 11685) * .8, 459 + (y - 459) * .8, bas(11690) + 13) for x, y in hx]], NO); k.face(J[-1], NO); m.ajoute(dehors(k))
    # bande noire de largeur constante le long du pare-brise, jusque sous le carbone (P3)
    k = Maille(); Y = [180 + 8 * i for i in range(47)]; R = [[], [], [], [], []]; B = []
    for y in Y:
        p, n, t, _ = haut_pb(y); b = p + t * 46; h = min(zmur(b.x, b.y), pan(b.x) if 296 < b.y < 400 else 1e4) if zmur(b.x, b.y) < 1100 else p.z + 40; B.append((p, n, t, b, h))
    Hb = [min(q[4] for q in B[max(0, i - 1):i + 2]) for i in range(len(B))]; Hb = [sum(Hb[max(0, i - 3):i + 4]) / len(Hb[max(0, i - 3):i + 4]) for i in range(len(B))]
    for y, (p, n, t, b, _), h in zip(Y, B, Hb):
        a = p + t * 20 + n * 4; w = max(0, min(1, (y - 480) / 60)); w = max(w, min(1, (300 - y) / 100)); e = 0; q = V3(b.x, b.y, h - 2.5 + 4 * w + e); a = a + V3(0, 0, e * .5); c = q - a
        for l, v in zip(R, (a, a + c * .5 + V3(0, 0, -1.5 * (1 - w)), a + c * .94, q + V3(0, 0, 1.2), q + V3(0, 0, 12) + t * 1)): l.append(v)
    k.anneaux(R, HA, ferme=False); m.ajoute(vers(k, V3(11400, 450, 300)))
    k = Maille(); L = []                                 # raccord clair : du bord de la bande jusqu'au pan, sans marche
    for y, (p, n, t, b, _), h in zip(Y, B, Hb):
        if not 330 <= y <= 500: continue
        l = []
        for s in (-3, 3, 8, 13, 18, 24):
            q = b + t * s; u = max(0, s) / 24; g = zmur(q.x, q.y); g = min(g if g < 1100 else 1e4, pan(q.x)) + 2.5 + 5 * max(0, (y - 420) / 80, (360 - y) / 30); w = h - 2.2 + 4 * max(0, min(1, (y - 480) / 60)); l.append(V3(q.x, q.y, w * (1 - u) + g * u))
        L.append(l)
    k.anneaux(L, GA, ferme=False); m.ajoute(vers(k, V3(11400, 450, 300)))
    m.ajoute(loft([(V3(x, y, (zb + zh) / 2), V3(0, 1, 0), V3(0, 0, 1), 11, zh - zb, 2) for x, y, zb, zh in ((11505, 397, 806, 872), (11560, 399, 800, 885), (11645, 404, 797, 880), (11780, 432, 791, 835), (AVN - 4, 452, 784, 796))], NO, 2)); return m
def tete(r=3.2):
    k = Maille(); k.tour([(r + .8, -.6), (r + .5, .5), (r * .9, .9), (r * .42, 1.1)], 'INT_ACIER_NOIR', 10); k.tour([(r * .42, 1.1), (r * .4, .1), (0, .1)], 'INT_NOIR', 6); return k
def bourrelet():
    """coussin noir au-dessus de l'angle des vitres (A_12, B_20)"""
    A, B0 = haut_pb(612)[0], haut_pb(705)[0]; d = (B0 - A).normalized(); S = []
    for i in range(11):
        u = i / 10; e = min(u, 1 - u) * 262; k = 1 - max(0, 1 - e / 16) ** 2.4 * .5; q, n = contact(A + d * (262 * u) + V3(0, 0, 14)); S.append((q + n * 15, d.cross(n).normalized(), n, 58 * k, 42 * k, 15 * k))
    S = [(S[0][0].lerp(S[-1][0], i / 10) * .5 + c * .5, *r) for i, (c, *r) in enumerate(S)]; S.insert(1, (S[0][0].lerp(S[1][0], .3), *S[1][1:])); S.insert(-1, (S[-1][0].lerp(S[-2][0], .3), *S[-2][1:]))
    return loft(S, HA, 4)
def haut_pb(y):
    """point du bord superieur du pare-brise a la distance y de l'axe : (point, normale, dehors, tangente vers l'axe)"""
    B = [b for b in bord('PB') if b[0].z > 690 and b[0].x < 12080]; B.sort(key=lambda b: b[0].y); i = max(1, min(len(B) - 2, next((k for k, b in enumerate(B) if b[0].y > y), len(B) - 2))); a, b = B[i - 1], B[i]; k = (y - a[0].y) / (b[0].y - a[0].y)
    return a[0].lerp(b[0], k), a[1].lerp(b[1], k).normalized(), a[2].lerp(b[2], k).normalized(), (B[i - 1][0] - B[i + 1][0]).normalized()

def antennes():
    """fils fins et trois pastilles imprimes sur le haut du pare-brise (P3, P4, A_12)"""
    def pt(s, b):
        """s : distance a l'axe (mm) ; b : distance sous le bord superieur"""
        p, n, t, d = haut_pb(max(95., min(640., s))); return p - t * b + n * 1.2, n, t, d
    m = Maille()
    def ruban(P, l=.55, fil='INT_ANTENNE'):
        for (a, b) in zip(P, P[1:]):
            p, n, *_ = pt(*a); q, o, *_ = pt(*b); d = (q - p).normalized(); g = d.cross(n).normalized() * l / 2; k = Maille(); k.face(k.pts([p - g, q - g, q + g, p + g]), fil); k.face(k.pts([p - g, q - g, q + g, p + g][::-1]), fil); m.ajoute(k)
    def arrondi(P, r):                                   # coins adoucis
        R = [P[0]]
        for a, b, c in zip(P, P[1:], P[2:]):
            a, b, c = Vector(a), Vector(b), Vector(c); u, v = b - a, c - b; k = min(r, u.length * .5, v.length * .5); p, q = b - u.normalized() * k, b + v.normalized() * k; R += [tuple(p.lerp(b, s).lerp(b.lerp(q, s), s)) for s in (0, .35, .65, 1)]
        return R + [P[-1]]
    # P3 : trois pastilles sous le crochet, six fils serres qui filent vers l'exterieur et remontent derriere le coussin
    S0 = 312.
    for i in range(3):
        x, w = S0 + 49 * i, 31.
        for k, (s, e) in enumerate(((x - .5, -1), (x + w + .5, 1))):
            j = 2 * i + k; b, fin = 15 + 3.3 * j, 596 + 3.6 * j; n = max(2, int((fin - s) / 22))
            ruban(arrondi([(s, 47), (s, 38), (s - 2.5 * e, 34), (s - 2.5 * e, b), (fin, b), (fin, 2)], 7) if n < 3 else arrondi([(s, 47), (s, 38), (s - 2.5 * e, 34), (s - 2.5 * e, b), (s + 14, b)], 4)[:-1] + [(s + 14 + (fin - 26 - s) * q / n, b) for q in range(n + 1)] + arrondi([(fin - 11, b), (fin, b), (fin, 2)], 7)[1:], .85)
        for i2 in range(6): ruban([(x, 39.5 + 1.7 * i2), (x + w / 2, 39.5 + 1.7 * i2), (x + w, 39.5 + 1.7 * i2)], 1.05, 'INT_ANTENNE_GRIS')      # trame fine, on voit le ciel au travers
    deux('ANTENNES_PARE_BRISE', m, 'CK_PLAFOND')

# ------------------------------------------------------------------ montant central : boudin, etiquette, repere d'oeil
def axe_montant(z):
    h = mur().ray_cast(V3(11600, 2, z), V3(1, 0, 0)); return V3(h[0].x, 0, z)
def montant(f):
    m = Maille(); Z = [418 + (764 - 418) * i / 22 for i in range(23)]; A = [axe_montant(z) for z in Z]; n = V3(-.57, 0, -.82).normalized(); L = []
    for i, p in enumerate(A):
        t = i / 22; k = min(1, t / .10, (1 - t) / .16); k = k * k * (3 - 2 * k); larg = 27 + 24 * max(0, (t - .84) / .16) ** 2; L.append([p + V3(0, larg * -cos(a), 0) + n * (3 + (5 + 15 * k) * sin(a) ** .8) for a in (pi * j / 14 for j in range(15))])
    k = Maille(); k.anneaux(L, HA, ferme=False); m.ajoute(vers(k))
    def sur(x, y, i=16.6):   # etiquette couchee en travers du montant, lisible du siege gauche
        s = (i + y / 22.5); j = int(s); p = A[j].lerp(A[j + 1], s - j); c = max(-1, min(1, x / 27)); return p + V3(0, -27 * c, 0) + n * (3.35 + 20 * (1 - c * c) ** .4)
    r = f.place(44, 15, genre='touche', fond='#cfccc2')
    for i, t in enumerate(('SELCAL  CF-JM', 'MODE S  3A 52 C7', 'HF 1  HF 2  SATCOM', 'FICHE RADIO : VOIR FMS')): r.texte(-20, 5.1 - i * 3.3, t, 2.1, 'g', larg=40, col='#2a2a2a', emi=0)
    nappe_texte(m, r, f.nom, 44, 15, sur, 10, 3); poser('MONTANT_CENTRAL', m, W, coll='CK_STRUCTURE')
    # repere de position de l'oeil : une bille blanche entre deux billes corail
    m = Maille(); p = axe_montant(600) + n * 21; av = V3(-1, 0, 0); m.ajoute(loft([(p + n * d, V3(0, 1, 0), n.cross(V3(0, 1, 0)), w, h, 3) for d, w, h in ((-6, 30, 40), (2, 30, 40), (4, 27, 37))], NO))
    c = p + V3(-16, 0, 6); m.ajoute(loft([(p + n * 2, V3(0, 1, 0), V3(0, 0, 1), 20, 26, 5), (p + V3(-9, 0, 4), V3(0, 1, 0), V3(0, 0, 1), 22, 20, 5), (c, V3(0, 1, 0), V3(0, 0, 1), 60, 11, 4), (c + V3(-10, 0, 0), V3(0, 1, 0), V3(0, 0, 1), 84, 9, 4), (c + V3(-14, 0, 0), V3(0, 1, 0), V3(0, 0, 1), 82, 7, 3)], NO))
    for y, dx, mat in ((-36, 0, 'INT_CORAIL'), (0, -13, 'INT_BLANC_REPERE'), (36, 0, 'INT_CORAIL')):
        q = c + V3(-6 + dx, y, -13); m.ajoute(cyl(q + V3(0, 0, 14), q + V3(0, 0, 3), 1.5, 'INT_METAL', 10, .2)); k = Maille(); k.tour([(5.4 * cos(a), 5.4 * sin(a)) for a in (-pi / 2 + pi * i / 10 for i in range(1, 10, 2))] + [(0, 5.4)], mat, 12); m.ajoute(k, Matrix.Translation(q))
    for y in (-9, 9): m.ajoute(tete(2.2), rep(p + n * 3.9 + V3(0, y, 0) + n.cross(V3(0, 1, 0)) * 14, n))
    oter('REPERE_OEIL'); poser('REPERE_ALIGNEMENT', m, W, coll='CK_STRUCTURE')
def crochet(p, axe, m=None):
    """crochet en T visse sous l'encadrement : p = milieu de la barre"""
    m = m or Maille(); p, axe = Vector(p), Vector(axe).normalized(); h = mur().ray_cast(p, V3(0, 0, 1)); q, n = contact(h[0]); q = h[0]
    a = (axe - n * axe.dot(n)).normalized(); b = n.cross(a); m.ajoute(loft([(q + n * d, a, b, w, e, 4) for d, w, e in ((0, 46, 20), (7, 46, 20), (8.5, 43, 17))], NO))
    for s in (-1, 1): m.ajoute(tete(2.6), rep(q + n * 8.3 + a * s * 16, n))
    c = V3(0, 0, 1).cross(axe).normalized(); m.ajoute(loft([(q + n * 7, a, b, 17, 13, 4), (q.lerp(p, .45), axe, c, 11, 9, 3), (p + V3(0, 0, 3), axe, c, 11, 9, 3)], NO, 3)); m.ajoute(cyl(p - axe * 27, p + axe * 27, 5.6, NO, 20, 1.2)); return m
# ------------------------------------------------------------------ viseur
C0 = V3(11446.4, 530, 602.3); GLACE = Matrix(((0, .2892, -.9573), (-1, 0, 0), (0, .9573, .2892))); PIVOT = V3(11470, 530, 772); REPLI = 95.; RS = 500.; YM = 115.   # courbure d'origine de la glace ; axe du moyeu a 115 mm a droite du centre
CONTOUR = [(1, -.206), (.988, .03), (.953, .27), (.894, .508), (.81, .73), (.692, .89), (.524, .98), (.254, 1), (-.015, 1), (-.285, 1), (-.503, .978), (-.663, .92), (-.781, .794), (-.865, .603), (-.928, .333), (-.975, .032), (-1, -.27), (-.981, -.476), (-.924, -.667), (-.832, -.816), (-.689, -.92), (-.42, -.994), (-.015, -1.006), (.389, -.981), (.658, -.911), (.81, -.794), (.911, -.619), (.978, -.43)]
DL, DH = 163., 89.
def contour_glace(n=84):
    """contour lisse, points serres la ou il tourne"""
    P = [V3(p.x * DL, p.y * DH, 0) for p in catmull([(a, b, 0) for a, b in CONTOUR], 8)]; k = len(P); L = [0]
    for i in range(k): L.append(L[-1] + (P[(i + 1) % k] - P[i]).length + 45 * (P[(i + 1) % k] - P[i]).angle(P[i] - P[i - 1]))
    r = []; j = 0
    for i in range(n):
        s = L[-1] * i / n
        while L[j + 1] < s: j += 1
        r.append(P[j].lerp(P[(j + 1) % k], (s - L[j]) / (L[j + 1] - L[j])))
    return r
def g3(u, v, n=0):
    """repere de la glace (droite, haut, vers le pilote ; mm) -> avion, sur la surface bombee"""
    return C0 + GLACE @ V3(u, v, (u * u + v * v) / (2 * RS) + n)
def g3n(u, v): return (GLACE @ V3(-u / RS, -v / RS, 1)).normalized()
def le_long(C, i0, i1, coupe, mat, q0=0, bouts=1.2):
    """barrette qui suit le contour de la glace, du point i0 au point i1 (sens des aiguilles). coupe : (largeur vers le dehors, epaisseur, rayon)"""
    n = len(C); I = []; i = i0 % n; i1 %= n
    while True:
        I.append(i)
        if i == i1: break
        i = (i - 1) % n
    S = []
    for j, i in enumerate(I):
        d = (C[(i + 1) % n] - C[i - 1]).normalized(); q = V3(d.y, -d.x, 0); p = C[i] + q * q0; k = GLACE @ q; e = g3n(p.x, p.y); k = (k - e * k.dot(e)).normalized(); l, h, r = coupe(j / max(1, len(I) - 1)) if callable(coupe) else coupe; S.append((g3(p.x, p.y), k, e, l, h, r))
    if bouts:
        for a, b in ((0, 1), (-1, -2)):
            c, k, e, l, h, r = S[a]; d = (c - S[b][0]).normalized(); S.insert(0 if a == 0 else len(S), (c + d * bouts, k, e, l - 2 * bouts, h - 2 * bouts, r))
    return loft(S, mat, 3 if S[1][3] > 10 else 1)
def proche(C, u, v): return min(range(len(C)), key=lambda i: (C[i] - V3(u, v, 0)).length)
def bras(s, f, rects):
    C = contour_glace(); m = Maille(); n = len(C)
    # barre noire : dessus puis cote du moyeu
    i0, i1 = proche(C, -86, 87), proche(C, 163, 8); m.ajoute(le_long(C, i0, i1, lambda t: (18.5 + 3 * math.exp(-((t - .66) / .16) ** 2), 18, 4.6), NO, 1.4))
    m.ajoute(le_long(C, proche(C, -44, 89), proche(C, 36, 89), (6, 14, 1.4), NO, -10))                 # machoire sous la barre
    m.ajoute(le_long(C, i1, proche(C, 162, -32), (6, 11, 1.6), NO, -.5))                                               # talon au bout de la barre
    for a, b in ((-60, -108), (110, 70)): m.ajoute(le_long(C, proche(C, a, -88), proche(C, b, -88), (3.2, 10, 1.2), 'INT_NOIR', 1.2, .6))        # deux reglettes du bas
    # lisere sombre du chant
    A = []
    for a, b in ((-.6, 2.9), (.9, 2.6), (1.3, 0), (.9, -2.6), (-.6, -2.9)):
        L = []
        for i in range(n): d = (C[(i + 1) % n] - C[i - 1]).normalized(); p = C[i] + V3(d.y, -d.x, 0) * a; L.append(g3(p.x, p.y, b))
        A.append(L)
    k = Maille(); k.anneaux(A, 'INT_NOIR'); m.ajoute(dehors(k))
    # col : de l'angle de la barre au moyeu
    Y = V3(0, 1, 0); yh = 530 - YM; bas = g3(103, 94, -1.5); haut = V3(PIVOT.x, yh + 5, PIVOT.z); e = g3n(104, 77); S = []
    for t in (0, .12, .3, .5, .7, .88, 1):
        k = t * t * (3 - 2 * t); p = bas.lerp(haut, t) + V3(4 * sin(pi * t), 0, 0); d = (haut - bas).normalized(); g = Y.cross(d).normalized(); S.append((p, Y, g, 38 - 11 * k, 14 + 8 * k, 5))
    m.ajoute(loft(S, NO, 3))
    m.ajoute(cyl(V3(PIVOT.x, yh + 20, PIVOT.z), V3(PIVOT.x, yh - 8, PIVOT.z), 20.5, NO, 40, 1.4)); m.ajoute(cyl(V3(PIVOT.x, yh + 41, PIVOT.z), V3(PIVOT.x, yh + 20.6, PIVOT.z), 25, NO, 48, 2.2)); m.ajoute(cyl(V3(PIVOT.x, yh + 42.4, PIVOT.z), V3(PIVOT.x, yh + 40, PIVOT.z), 17, 'INT_ACIER_NOIR', 32))
    m.ajoute(tete(3.4), rep(V3(PIVOT.x, yh + 42.3, PIVOT.z), Y)); cap_vis(m, rep(V3(PIVOT.x - 24.6, yh + 31, PIVOT.z), (-1, 0, 0)), 2.4)
    for x in (-66, -28, 10): i = proche(C, x, 88); d = (C[(i + 1) % n] - C[i - 1]).normalized(); p = C[i] + V3(d.y, -d.x, 0) * 3; m.ajoute(tete(2.1), rep(g3(p.x, p.y, 8.3), g3n(p.x, p.y)))
    return cote(m, s)
def glace(s):
    C = contour_glace(); n = len(C); m = Maille(); uv = lambda u, v: (.5 - u / (2 * DL), .5 + v / (2 * DH))
    for h, sens in ((2.2, 1), (-2.2, -1)):
        A = [m.pts([g3(p.x * k, p.y * k, h) for p in C]) for k in (1, .7, .35)]; T = [[uv(p.x * k, p.y * k) for p in C] for k in (1, .7, .35)]; o = m.pts([g3(0, 0, h)])[0]
        for a, b, x, y in zip(A, A[1:], T, T[1:]):
            for i in range(n): j = (i + 1) % n; m.face((a[i], a[j], b[j], b[i])[::sens], 'INT_VERRE_VTH', [x[i], x[j], y[j], y[i]][::sens])
        for i in range(n): j = (i + 1) % n; m.face((A[-1][i], A[-1][j], o)[::sens], 'INT_VERRE_VTH', [T[-1][i], T[-1][j], (.5, .5)][::sens])
        if sens > 0: H, U = A[0], T[0]
        else:
            for i in range(n): j = (i + 1) % n; m.face((A[0][i], A[0][j], H[j], H[i]), 'INT_VERRE_VTH', [U[i], U[j], U[j], U[i]])
    return cote(m, s)
def support(s, f, R):
    """partie fixe (P5) : gros tambour a etiquette, bout fendu a pastille, collier a vis moletee, pied encastre dans le plafond"""
    m = Maille(); Y = V3(0, 1, 0); X = V3(1, 0, 0); Z = V3(0, 0, 1); yh = 530 - YM - 24.5; c = V3(PIVOT.x, yh, PIVOT.z); m.ajoute(cyl(c + Y * 15.8, c - Y * 14, 26, NO, 64, 1.2)); m.ajoute(cyl(c - Y * 13, c - Y * 17.5, 24.6, 'INT_NOIR', 48, .8))
    # bout : deux demi-lunes separees par une barre en biais
    a = radians(52); u = V3(cos(a), 0, sin(a)); w = V3(-sin(a), 0, cos(a))
    for q in (-1, 1):
        A = [c + u * (25.4 * sin(b)) * 1. + w * q * (25.4 * cos(b)) for b in (-1.19 + 2.38 * i / 14 for i in range(15))]; k = Maille(); k.anneaux([[p - Y * 17 for p in A], [p - Y * 21.5 for p in A], [c + (p - c) * .965 - Y * 22.6 for p in A]], NO); k.face([len(k.v) - 15 + i for i in range(15)], NO); m.ajoute(dehors(k))
    m.ajoute(loft([(c - Y * d, u, w, l, e, 5) for d, l, e in ((17, 50, 16), (24, 50, 16), (25.4, 47.6, 13.8))], NO, 4)); m.ajoute(cyl(c - Y * 25, c - Y * 26, 6.4, 'INT_METAL', 24, .3))
    # collier : cale en Z, vis moletee, trois ailettes ; tourne vers le pilote
    B = c + V3(-20, 21, 6); m.ajoute(loft([(B + V3(x, 0, zz), Y, V3(.3, 0, .95), 15, e, 2.5) for x, zz, e in ((14, 6, 30), (0, 0, 28), (-7, -4, 18), (-12, -13, 13), (-13, -24, 12))], NO, 3)); m.ajoute(cyl(B + V3(-7, 7, 4), B + V3(-7, 17, 4), 4, 'INT_ACIER_NOIR', 20, .6)); m.ajoute(cyl(B + V3(-3, -8.2, 8), B + V3(-3, -8.8, 8), 2.2, 'INT_NOIR', 12, .1))
    for i in range(3): m.ajoute(loft([(B + V3(-13 - .8 * i + x, 0, -18 - 5.2 * i), Y, Z, 15 - 2 * i, 2.8, .8) for x in (6, -6)], NO, 2))
    # pied : monte du tambour jusque dans l'encoche, contre la lame du bati
    m.ajoute(loft([(V3(x, yh + 3, z), Y, V3(.86, 0, -.5), w1, e, r) for x, z, w1, e, r in ((11474, 780, 25, 40, 6), (11490, 806, 25, 40, 6), (11506, 834, 27, 42, 6), (11518, 872, 30, 48, 7), (11526, 925, 34, 56, 8))], NO, 3))
    m = cote(m, s); c = V3(c.x, c.y * s, c.z)
    def sur(a0): return lambda x, y: c + V3(-26.25 * cos(a0 + y / 26.25), -x + s * 1.5, 26.25 * sin(a0 + y / 26.25))
    nappe_texte(m, R['push'], f.nom, 20, 9, sur(radians(24)), 1, 5); nappe_texte(m, R['code'], f.nom, 15, 34, sur(radians(-32)), 1, 10); return m
def viseur(f):
    R = dict(push=f.place(20, 9, genre='rond'), code=f.place(15, 34, genre='touche', fond='#d9d7d0')); R['push'].texte(0, 0, 'PUSH', 5, larg=18, emi=0); y = -15.5; i = 0
    while y < 15: e = (.45, 1.1, .6, 1.5, .5)[i % 5]; R['code'].aplat([(-6, y), (2.4, y), (2.4, y + e), (-6, y + e)], '#222222', emi=0); y += e + (.6, .9, .5)[i % 3]; i += 1
    R['code'].texte(5, 0, 'GE-1475-1C', 2.8, col='#222222', emi=0, rot=90)
    for s, c in ((1, ''), (-1, '_D')):
        o, g = D.objects['CK_VISEUR_BRAS' + c], D.objects['VERRE_VISEUR' + c]; RP = {n: D.objects[g.name + n].matrix_world.copy() for n in ('_CENTER', '_DOWN', '_RIGHT')}; P = V3(PIVOT.x, PIVOT.y * s, PIVOT.z); T = Matrix.Translation(-P); p = D.objects['PTR_VISEUR_BRAS' + c]
        o.animation_data_clear(); poser(o.name, bras(s, f, R).bouge(T), W, *P, coll='CK_PLAFOND'); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0); o.scale = (1, 1, 1); g.data = glace(s).bouge(T).maillage(g.name, W); bpy.context.view_layer.update()
        g.matrix_parent_inverse = Matrix.Identity(4); g.location = (0, 0, 0); g.rotation_mode = 'QUATERNION'; g.rotation_quaternion = (1, 0, 0, 0); g.scale = (1, 1, 1); bpy.context.view_layer.update()
        for n, M in RP.items(): D.objects[g.name + n].matrix_world = M
        p.matrix_parent_inverse = Matrix.Identity(4); p.location = V3(-26, (390 - 530) * s, -6) / 1000; p.empty_display_size = .026
        o['defaut'] = 0.; o['deg'] = REPLI; o['axe'] = [0., 1., 0.]; action(o, f"{int(o['arg'])}_{o.name}", 'rotation_quaternion', [(100 + 100 * i / 16, Quaternion((0, 1, 0), radians(REPLI) * i / 16)) for i in range(17)])
        poser('PROJECTEUR_VISEUR' + c, support(s, f, R), W, coll='CK_PLAFOND')

# ------------------------------------------------------------------ rail lateral, vitre fumee, stores
def teinte_vth(T):
    """glace du viseur : gris bleute de l'image B_20, au lieu du vert, un peu plus dense"""
    c = os.path.join(T, 'INT_VERRE_VTH_col.png'); i = D.images.load(c, check_existing=False); i.colorspace_settings.name = 'Non-Color'; p = np.empty(len(i.pixels), 'f'); i.pixels.foreach_get(p); p = p.reshape(-1, 4); p[:] = (.13, .14, .21, .24); i.pixels.foreach_set(p.ravel()); i.filepath_raw = c; i.file_format = 'PNG'; i.save(); D.images.remove(i)
def verre_fume():
    m = D.materials.get(FU)
    if not m: m = D.materials['INT_VERRE_VTH'].copy(); m.name = FU
    T = os.path.join(RACINE, 'textures', 'finales'); teinte_vth(T); i = D.images.new('_fume', 64, 64, alpha=True); i.pixels = [.01, .40, .43, .74] * 4096; i.filepath_raw = os.path.join(T, FU + '_col.png'); i.file_format = 'PNG'; i.save(); D.images.remove(i)
    for g in ('nrm', 'roughmet'): shutil.copyfile(os.path.join(T, f'INT_VERRE_VTH_{g}.png'), os.path.join(T, f'{FU}_{g}.png'))
    for n in m.node_tree.nodes:
        if n.type != 'TEX_IMAGE' or not n.image: continue
        g = n.image.name.split('.')[0].rsplit('_', 1)[1]; k = D.images.get(f'{FU}_{g}.png') or D.images.new(f'{FU}_{g}.png', 8, 8); c = n.image.colorspace_settings.name; k.source = 'FILE'; k.filepath = os.path.join(T, f'{FU}_{g}.png'); k.colorspace_settings.name = c; k.alpha_mode = 'CHANNEL_PACKED' if g == 'col' else k.alpha_mode; n.image = k; k.reload()
    return m
def haut_vitre(x):
    """sur le bord superieur de la vitre laterale, a l'abscisse x : (point, normale, direction du haut)"""
    B = [b for b in bord('VL') if b[0].z > 640]; p, n, t = min(B, key=lambda b: abs(b[0].x - x)); q, n = contact(V3(x, p.y - 10, p.z + 24)); return q, n
def rail(x): q, n = haut_vitre(x); return q + n * 40
def rail_lateral():
    m = Maille(); X = [10585 + i * 70 for i in range(12)]; P = [rail(x) for x in X]
    for _ in range(3): P = [P[0]] + [(P[i - 1] + 2 * P[i] + P[i + 1]) / 4 for i in range(1, len(P) - 1)] + [P[-1]]
    m.tube(P, 5, NO, 10)
    for i in (0, 5, 11):
        q, n = contact(P[i] + V3(0, 10, 30)); a = (P[min(i + 1, 11)] - P[max(i - 1, 0)]).normalized(); b = n.cross(a); m.ajoute(loft([(q + n * d, a, b, w, e, 4) for d, w, e in ((3, 40, 24), (9, 40, 24), (11, 37, 21))], NO)); m.ajoute(loft([(q + n * 9, a, b, 16, 16, 4), (P[i] + (q - P[i]).normalized() * 2, a, b, 13, 13, 4), (P[i] - (q - P[i]).normalized() * 6, a, b, 12, 12, 4)], NO))
        for k in (-14, 14): m.ajoute(tete(2.4), rep(q + n * 10.8 + a * k, n))
    deux('RAIL_PARE_SOLEIL', m, 'CK_PLAFOND')
def place_crochet(y):
    """barre du crochet, juste au-dessus du bord superieur du pare-brise (A_12, B_20) : (milieu, direction horizontale vers l'axe)"""
    p, n, t, d = haut_pb(y); h = V3(d.x, d.y, 0).normalized(); q = p + t * 24; return V3(q.x, q.y, q.z) + n * 6 + V3(0, 0, -27), h
def pose_ps(p, lacet, bas):
    """repere de la vitre : x le long (vers l'avant, puis vers l'axe de l'avion), y en haut, z vers le pilote. lacet : 0 le long de l'avion, 90 en travers ; bas : ecartement du bas vers l'exterieur (degres)"""
    a, b = radians(lacet), radians(bas); x = V3(cos(a), -sin(a), 0); z = V3(-sin(a), -cos(a), 0); y = V3(0, 0, 1); R = Matrix((x, y * cos(b) + z * sin(b), z * cos(b) - y * sin(b))).transposed(); return Vector(p), R
def trajet():
    r = rail(10770); P1, T1 = place_crochet(508); L1 = math.degrees(math.atan2(-T1.y, T1.x)); q, n = haut_vitre(10870); r2 = rail(11130)
    return [(0, r, 13, 25), (.08, r + V3(8, -16, -3), 13, 15), (.18, rail(10900) + V3(0, -34, -4), 14, 4), (.36, r2 + V3(0, -38, -4), 17, 6), (.54, V3(11330, 728, 760), 25, 13), (.66, V3(11440, 670, 760), 33, 14), (.78, V3(11570, 598, 752), 44, 10), (.92, P1 + V3(-34, -8, -14), L1, 3), (1, P1, L1, 0)]
def etapes(n=40):
    K = trajet(); r = []
    for i in range(n + 1):
        t = i / n; j = max(k for k in range(len(K) - 1) if K[k][0] <= t); a, b = K[j], K[j + 1]; u = (t - a[0]) / (b[0] - a[0]); A, B = K[max(j - 1, 0)], K[min(j + 2, len(K) - 1)]
        def h(f):
            m0 = (f(b) - f(A)) * ((b[0] - a[0]) / max(1e-6, b[0] - A[0])) if j else (f(b) - f(a)); m1 = (f(B) - f(a)) * ((b[0] - a[0]) / max(1e-6, B[0] - a[0])) if j + 2 < len(K) else (f(b) - f(a)); return f(a) * (2 * u ** 3 - 3 * u * u + 1) + m0 * (u ** 3 - 2 * u * u + u) + f(b) * (3 * u * u - 2 * u ** 3) + m1 * (u ** 3 - u * u)
        r.append((t, *pose_ps(h(lambda k: k[1]), h(lambda k: k[2]), h(lambda k: k[3]))))
    return r
def vitre_fumee(s):
    """vitre et sa pince ; origine sur l'axe de la barre du crochet"""
    m = Maille(); k = .30 * s; H0, H1, L = -40, -222, 184; P = [(L, H0 - 4), (-L + 6, H0), (-L - 2, H1 + 6), (L - 12, H1)]; P = [V3(x + k * (y + 123) * .55, y, 0) for x, y in P]; C = []
    for i in range(4):          # coins arrondis
        a, b, c = P[i - 1], P[i], P[(i + 1) % 4]; r = (20, 16, 24, 30)[i]; u, v = (a - b).normalized(), (c - b).normalized()
        for j in range(7): t = j / 6; C.append((b + u * r * (1 - t) ** 2 + v * r * t * t)[:2])
    C = C if aire(C) > 0 else C[::-1]; I = m.anneaux([(rentre(C, .5), -1.6), (C, -1.1), (C, 1.1), (rentre(C, .5), 1.6)], FU); m.face(I[-1], FU, [(.5 + m.v[i].x / 400, .5 + m.v[i].y / 400) for i in I[-1]]); m.face(I[0][::-1], FU, [(.5 + m.v[i].x / 400, .5 + m.v[i].y / 400) for i in I[0][::-1]])
    X, Y, Z = V3(1, 0, 0), V3(0, 1, 0), V3(0, 0, 1)
    # machoire qui serre la barre
    m.ajoute(cyl(V3(-13, 0, 0), V3(13, 0, 0), 10.5, NO, 28, 1.4)); m.ajoute(loft([(V3(0, -4, 1), X, Z, 26, 20, 4), (V3(0, -14, 1), X, Z, 34, 18, 4), (V3(0, -20, 1), X, Z, 48, 15, 3)], NO, 3))
    # platine, dos, mors du bas et ses deux vis
    m.ajoute(loft([(V3(0, y, 5), X, Z, w, e, 2.5) for y, w, e in ((-17, 50, 9), (-19, 54, 11), (-60, 54, 11), (-62, 50, 9))], NO, 3)); m.ajoute(loft([(V3(0, y, -6), X, Z, w, 8, 2) for y, w in ((-18, 48), (-20, 50), (-78, 50), (-80, 46))], NO, 3))
    m.ajoute(loft([(V3(0, y, 7), X, Z, w, e, 2.5) for y, w, e in ((-61, 50, 14), (-63, 54, 18), (-79, 54, 18), (-81, 50, 14))], NO, 3))
    for x in (-16, 16): k2 = Maille(); k2.tour([(6.6, 0), (6.6, .5), (5.6, .5)], 'INT_ACIER_NOIR', 14); m.ajoute(k2, Matrix.Translation((x, -71, 15.8))); cap_vis(m, Matrix.Translation((x, -71, 15.6)), 4.4)
    # joues de charniere
    for q in (-1, 1):
        m.ajoute(loft([(V3(q * 34, y, 3), X, Z, w, e, 2.5) for y, w, e in ((-32, 13, 14), (-35, 16, 18), (-64, 16, 18), (-70, 12, 12))], NO, 3)); m.ajoute(cyl(V3(q * 27, -42, 4), V3(q * 45, -42, 4), 4.2, 'INT_ACIER_NOIR', 16)); m.ajoute(tete(2.6), Matrix.Translation((q * 34, -56, 11.8)))
    # bouton de serrage a trois lobes
    ech = lambda e: [(p[0] * e, p[1] * e) for p in c]; k2 = Maille(); c = [((13.5 + 4.2 * cos(3 * t)) * cos(t), (13.5 + 4.2 * cos(3 * t)) * sin(t)) for t in (2 * pi * i / 48 for i in range(27))]; k2.tour([(9, 0), (9, 4), (7, 4.6)], NO, 16); I = k2.anneaux([(ech(.9), 4), (c, 5.4), (c, 11), (ech(.95), 12.6), (ech(.84), 13.4)], 'INT_BOUTON'); k2.bouche(I[-1], 'INT_BOUTON'); k2.anneaux([(ech(.9)[::-1], 4), ([(p[0] * .4, p[1] * .4) for p in c][::-1], 4)], 'INT_BOUTON'); k2.tour([(6.4, 13.3), (6.4, 15), (5.4, 15.8), (3, 15.8), (2.6, 14), (0, 14)], 'INT_ACIER_NOIR', 14); m.ajoute(k2, Matrix.Translation((0, -38, 10)) @ Matrix.Rotation(radians(26), 4, 'Z')); return m
def pare_soleil():
    for c in 'GD': oter('SUPPORT_PARE_SOLEIL_' + c)
    verre_fume(); rail_lateral(); m = crochet(*place_crochet(508)); crochet(*place_crochet(170), m); deux('CROCHETS_PARE_SOLEIL', m, 'CK_PLAFOND'); E = etapes()
    for s, c in ((1, 'G'), (-1, 'D')):
        R0 = E[0][2]; m = cote(vitre_fumee(s).bouge(R0.to_4x4()), s); mi = lambda p: V3(p.x, p.y * s, p.z); nom = 'CK_PARE_SOLEIL_' + c; o = D.objects[nom]; o.animation_data_clear(); poser(nom, m, W, *mi(E[0][1]), coll='CK_PLAFOND'); o.scale = (1, 1, 1); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0)
        for k, v in dict(typ='BASCULE2', noms='RANGE|POSE', vmin=0., vmax=1., pas=1., defaut=0., titre='Vitre fumee ' + ('du pilote' if s > 0 else 'du copilote'), deg=75.).items(): o[k] = v
        o['axe'] = [0., 0., -1. * s]; K = []; av = None
        for t, p, R in E:
            q = (R @ R0.transposed()).to_quaternion(); q = q if s > 0 else Quaternion((q.w, -q.x, q.y, -q.z)); q = -q if av and av.dot(q) < 0 else q; av = q; K.append((100 + 100 * t, mi(p) / 1000, q))
        anime(o, f"{int(o['arg'])}_{nom}", K); p = D.objects['PTR_PARE_SOLEIL_' + c]; p.parent = o; p.matrix_parent_inverse = Matrix.Identity(4); p.location = mi(R0 @ V3(0, -45, 16)) / 1000; p.rotation_mode = 'QUATERNION'; p.rotation_quaternion = (1, 0, 0, 0); p.scale = (1, 1, 1); p.empty_display_size = .036
def anime(o, nom, K):
    """trajet : [(image, place, rotation ou None)]"""
    o.animation_data_clear(); a = D.actions.get(nom)
    if a: D.actions.remove(a)
    a = D.actions.new(nom); o.animation_data_create().action = a
    for f, p, q in K:
        o.location = p; o.keyframe_insert('location', frame=f)
        if q is not None: o.rotation_quaternion = q; o.keyframe_insert('rotation_quaternion', frame=f)
    for fc in a.fcurves:
        for k in fc.keyframe_points: k.interpolation = 'LINEAR'
    if a.slots: o.animation_data.action_slot = a.slots[0]
    o.location = K[0][1]
GLISSE = -178.; BANDES = 3; PANS = ((10765, 11262), (11335, 11532))     # le store penche vers l'arriere en montant (A_08) ; pan arriere et petit pan avant (A_11)
def bas_vitre(x, e=11):
    B = [b for b in bord('VL') if b[0].z < 430]; B.sort(key=lambda b: b[0].x); i = max(1, min(len(B) - 1, next((k for k, b in enumerate(B) if b[0].x > x), len(B) - 1))); a, b = B[i - 1], B[i]; t = (x - a[0].x) / (b[0].x - a[0].x); p, n = a[0].lerp(b[0], t), a[1].lerp(b[1], t).normalized(); return V3(x, p.y, 0) + V3(n.x * 0, n.y, 0) * e + V3(0, 0, ZR + 9)
def stores():
    A = [(V3(*(rail(x + GLISSE))) - bas_vitre(x) + V3(0, 24, -5)) for x in (10800, 11013, 11200, 11434)]; print('MONTEE STORE', [tuple(round(k) for k in a) for a in A]); MONTE = sum(A[:3], Vector()) / 3; MONTE.x = GLISSE
    for s, c in ((1, 'G'), (-1, 'D')):
        O = bas_vitre(11013); m = Maille(); mi = lambda p: V3(p.x, p.y * s, p.z)
        for a, b in PANS:
            P = [bas_vitre(a + (b - a) * i / 10) - V3(0, 4, 0) for i in range(11)]; m.tube(P[::2], 4, 'INT_ACIER_NOIR', 8); d0, d1 = (P[1] - P[0]).normalized(), (P[-1] - P[-2]).normalized(); m.ajoute(cyl(P[0] - d0 * 5, P[0] + d0 * 7, 5.4, NO, 16)); m.ajoute(cyl(P[-1] - d1 * 7, P[-1] + d1 * 5, 5.4, NO, 16))
            q = P[5] if b - a > 300 else P[6]; d = (P[6] - P[4]).normalized(); u = V3(0, 0, 1); g = d.cross(u).normalized(); g = g if g.y < 0 else -g      # tirette : agrafe en crosse qui vient coiffer le rail
            m.ajoute(cyl(q - d * 15, q + d * 15, 6.4, NO, 18)); A = [(1, 6), (2.4, 10), (1, 14), (-5, 17), (-22, 17.5), (-30, 14), (-32, 6)]; m.ajoute(loft([(q + g * x * -1 + u * y, d, (g * cos(w) + u * sin(w)), 24, 3, 1.2) for (x, y), w in zip(A, (0, 0, .5, 1.3, 1.9, 2.7, 3.1))], NO, 3))
        m.v = [v - O for v in m.v]; nom = 'STORE_LATERAL_' + c; f0 = O; L = mi(O); o = commande(nom, cote(m, s), W, *L, saillie=0, taille=22, coll='CK_COMMANDES', arg=9540 if s > 0 else 9541, typ='BASCULE2', genre='LEVIER', titre='Store lateral ' + ('gauche' if s > 0 else 'droit'), systeme='CABINE', noms='REPLIE|DEPLIE', vmin=0., vmax=1., pas=1., deg=0.); monte = mi(MONTE); o['glisse'] = list(monte / 1000); o['axe'] = [0., 0., 1.]; anime(o, f"{int(o['arg'])}_CK_{nom}", [(100, L / 1000, None), (200, (L + monte) / 1000, None)])
        q = bas_vitre(sum(PANS[0]) / 2) - O; D.objects['PTR_' + nom].location = mi(q + V3(0, -6, 12)) / 1000
        for b in range(BANDES):
            m = Maille(); bande = MONTE / BANDES
            for x0, x1 in PANS:
                nx = 12 if x1 - x0 > 300 else 5; H = [bas_vitre(x0 + 3 + (x1 - x0 - 6) * i / nx) + V3(0, 6 + .25 * b, 0) for i in range(nx + 1)]
                A = [m.pts([p - bande * (k * 1.001) - O for p in H]) for k in (0, 1)]
                for i in range(nx): m.face((A[1][i], A[1][i + 1], A[0][i + 1], A[0][i]), STORE)
            vers(m, V3(0, -900, 100)); o = poser(f'STORE_TOILE_{c}_{b + 1}', cote(m, s), W, *L, coll='CK_PLAFOND'); anime(o, f"{9540 if s > 0 else 9541}_{o.name}", [(100, L / 1000, None), (200, (L + monte * (1 - b / BANDES)) / 1000, None)])
def tout():
    _C.clear(); f = Feuille('PL_PLAFOND_VISEUR', 1024, 1024, 9)
    habillage(); montant(f); oter('COMPAS_SECOURS'); antennes(); viseur(f); pare_soleil(); stores(); f.ecrit(); n = 0
    for o in D.objects:
        if o.type == 'MESH' and o.name.startswith(ZONE): n += sum(len(p.vertices) - 2 for p in o.data.polygons)
    print('TRIANGLES VISEUR', n)
ZONE = ('HABILLAGE_VITRES', 'GARNITURE_PLAFOND', 'MONTANT_CENTRAL', 'REPERE_ALIGNEMENT', 'ANTENNES_PARE_BRISE', 'CK_VISEUR_BRAS', 'VERRE_VISEUR', 'PROJECTEUR_VISEUR', 'RAIL_PARE_SOLEIL', 'CROCHETS_PARE_SOLEIL', 'CK_PARE_SOLEIL', 'CK_STORE_LATERAL', 'STORE_TOILE')
