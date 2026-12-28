"""Sieges pilotes, harnais, cloison arriere (disjoncteurs, lampe, boitier de prises), d'apres D01, D02, D03 (sieges) et B_05, B_06 (cloison).
Mesures en mm : x vers l'avant depuis 11.100, y a gauche depuis l'axe du siege, z absolu. Assise a la meme hauteur que l'ancienne. Cuirs et mouton : feuille INT_SIEGE_PEAU peinte par outils/textures/poste_cuirs.mjs.
Le siege droit est le gauche deplace (les lettres restent lisibles) ; seuls molette, leviers et boitier passent de l'autre cote."""
from .pieces import *
import random
from mathutils import noise
from mathutils.bvhtree import BVHTree
ID = ((1, 0, 0), (0, 1, 0), (0, 0, 1)); CX, CY = 11100., 536.
CUIR, COQUE, SANGLE, PEAU = 'INT_CUIR_SIEGE', 'INT_SIEGE_COQUE', 'INT_SANGLE_SIEGE', 'INT_SIEGE_PEAU'

# ------------------------------------------------------------------ feuille de cuir peinte avec ses coutures et son usure
class Carte:
    def __init__(s, f, x, y, w, h, x0, y0, genre, **k): s.f = f; s.d = dict(x=x, y=y, w=w, h=h, x0=x0, y0=y0, genre=genre, usure=[], plis=[], coutures=[], **k)
    def uv(s, X, Y): d = s.d; return ((d['x'] + (X - d['x0']) * s.f.px) / s.f.W, 1 - (d['y'] + (d['h'] - (Y - d['y0'])) * s.f.px) / s.f.H)
    def couture(s, P, **k):
        """sillon le long de P ; rangs : ecarts des rangs de fil peints ; prof : creux (mm)"""
        s.d['coutures'].append(dict(p=[[round(q[0], 2), round(q[1], 2)] for q in P], **k)); return s
    def usure(s, x, y, rx, ry, f, **k): s.d['usure'].append(dict(x=x, y=y, rx=rx, ry=ry, f=f, **k)); return s
    def plis(s, x, y, rx, ry, **k): s.d['plis'].append(dict(x=x, y=y, rx=rx, ry=ry, **k)); return s
class Peau:
    def __init__(s, nom, W, H, px): s.nom, s.W, s.H, s.px = nom, W, H, px; s.vide()
    def vide(s): s.cartes = []; s.lx = s.ly = 4; s.lh = 0; s.bas = s.H - 4
    def place(s, w, h, x0, y0, genre, **k):
        a, b = math.ceil(w * s.px), math.ceil(h * s.px)
        if w > 1000:                             # bandes : rangees par le bas
            s.bas -= b + 6; assert a + 8 <= s.W and s.bas > s.ly + s.lh; c = Carte(s, 4, s.bas, w, h, x0, y0, genre, **k); s.cartes.append(c); return c
        if s.lx + a + 4 > s.W: s.lx, s.ly, s.lh = 4, s.ly + s.lh + 8, 0
        assert s.lx + a + 4 <= s.W and s.ly + b + 4 <= s.bas, ('peau pleine', s.nom, w, h, s.lx, s.ly)
        c = Carte(s, s.lx, s.ly, w, h, x0, y0, genre, **k); s.lx += a + 8; s.lh = max(s.lh, b); s.cartes.append(c); return c
    def ecrit(s):
        d = os.path.join(RACINE, 'outils', 'textures', 'poste_cuirs'); os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, s.nom + '.json'), 'w', encoding='utf8') as f: json.dump(dict(nom=s.nom, W=s.W, H=s.H, px=s.px, cartes=[c.d for c in s.cartes]), f)
        print('PEAU', s.nom, len(s.cartes), 'cartes, remplie a', round(100 * (s.ly + s.lh + s.H - s.bas) / s.H), '%')
class MailleN(Maille):
    """maillage dont certaines faces (meches) prennent la normale de la surface qui les porte"""
    def __init__(s): super().__init__(); s.nf = {}
    def ajoute(s, m, M=None):
        a = len(s.f); R = M.to_3x3() if M else None; super().ajoute(m, M)
        for i, n in getattr(m, 'nf', {}).items(): s.nf[a + i] = (R @ n) if R else n
        return s
    def maillage(s, nom, c, lisse=38):
        me = super().maillage(nom, c, lisse)
        if s.nf:
            nl = [n.vector.copy() for n in me.corner_normals]; k = 0
            for i, f in enumerate(s.f):
                if i in s.nf:
                    n = (c.m @ s.nf[i]).normalized()
                    for j in range(len(f)): nl[k + j] = (nl[k + j] * .45 + n).normalized()
                k += len(f)
            me.normals_split_custom_set(nl)
        return me

# ------------------------------------------------------------------ lettres
def contours_texte(t, h, larg=1., ital=0., police='arialbd.ttf', res=6):
    """[lettre -> [contours fermes]] en mm, centre sur (0, 0), capitales de hauteur h"""
    from mathutils.geometry import interpolate_bezier
    cu = D.curves.new('TMP_TXT', 'FONT'); f = os.path.join(os.environ.get('WINDIR', 'C:/Windows'), 'Fonts', police)
    if os.path.exists(f): cu.font = D.fonts.load(f, check_existing=True)
    R = []; x = 0
    def lit(s):
        cu.body = s; o = D.objects.new('TMP_TXT', cu); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.update(); g = bpy.context.evaluated_depsgraph_get(); q = o.evaluated_get(g).to_curve(g, apply_modifiers=False); L = []
        for sp in q.splines:
            B = sp.bezier_points; P = []
            for i in range(len(B)):
                a, b = B[i], B[(i + 1) % len(B)]; droit = a.handle_right_type == 'VECTOR' and b.handle_left_type == 'VECTOR'; I = interpolate_bezier(a.co, a.handle_right, b.handle_left, b.co, res)
                P += [tuple(p.xy) for p in ([a.co] if droit or abs((a.handle_right - a.co).cross(b.co - a.co).length) + abs((b.handle_left - b.co).cross(b.co - a.co).length) < 1e-6 else I[:-1])]
            L.append(P)
        w = max([p[0] for l in L for p in l] or [0]); H = max([p[1] for l in L for p in l] or [0]); o.to_curve_clear() if hasattr(o, 'to_curve_clear') else None; D.objects.remove(o); return L, w, H
    ref = lit('H')[2]; k = h / ref
    for ch in t:
        L, w, _ = lit(ch); R.append([[((p[0] + x + ital * p[1]) * k * larg, p[1] * k - h / 2) for p in l] for l in L]); x += w + .085
    D.curves.remove(cu); m = (min(p[0] for l in R for c in l for p in c) + max(p[0] for l in R for c in l for p in c)) / 2
    return [[[(p[0] - m, p[1]) for p in c] for c in l] for l in R]
def lettres_relief(m, t, h, larg, ital, x, y, z0, z1, mat):
    for L in contours_texte(t, h, larg, ital, res=4):
        L = sorted([[(p[0] + x, p[1] + y) for p in c] for c in L], key=lambda c: -abs(aire(c))); L = [c if aire(c) > 0 else c[::-1] for c in L]; m.plaque(L[0], L[1:], z0, z1, mat, tranche=mat, biseau=.15, bt=.12)

# ------------------------------------------------------------------ coussins
def _sdf(x, y, A, B, R):
    """distance au bord d'un rectangle arrondi (R : rayon selon le signe de y), point du bord le plus proche et direction sortante"""
    r = R[0] if y >= 0 else R[1]; sx, sy = math.copysign(1, x), math.copysign(1, y); qx, qy = abs(x) - (A - r), abs(y) - (B - r)
    if qx > 0 and qy > 0: l = math.hypot(qx, qy); n = (qx / l * sx, qy / l * sy); d = l - r
    elif A - abs(x) < B - abs(y): n = (sx, 0); d = abs(x) - A
    else: n = (0, sy); d = abs(y) - B
    return d, n
def _carre(s, t, A, B, R):
    """point d'une grille carree -> rectangle a coins ronds"""
    r = R[0] if t >= 0 else R[1]; p, q = abs(s) - (A - r), abs(t) - (B - r)
    if p <= 0 or q <= 0: return s, t
    m = max(p, q); a = pi / 4 * (q / p if p >= q else 2 - p / q); return math.copysign(A - r + m * cos(a), s), math.copysign(B - r + m * sin(a), t)
def reparti(a, pas, D, fin): 
    """abscisses de -a-D a a+D : pas regulier sur le dessus, plus serre sur l'arrondi"""
    n = max(2, round(2 * a / pas)); L = [-a + 2 * a * i / n for i in range(n + 1)]; k = max(2, round(D / fin)); E = [a + D * i / k for i in range(1, k + 1)]; return [-e for e in E[::-1]] + L + E
def drap(m, M, A, B, R, Dp, Rf, pas, h, carte, mat, warp=None, fin=None, relief=0, uvk=1):
    """nappe tendue sur un coussin : dessus A x B (demi-cotes, coins R), retombee Dp sur les flancs avec un arrondi Rf. h(x, y) : hauteur du dessus. Rend le bord (indices, sens direct) et les points porteurs"""
    if not isinstance(R, tuple): R = (R, R)
    Re = (R[0] + Dp, R[1] + Dp); S, T = reparti(A, pas, Dp, fin or pas), reparti(B, pas, Dp, fin or pas); I = []; Q = []
    for t in T:
        l = []; ql = []
        for s in S:
            x, y = _carre(s, t, A + Dp, B + Dp, Re); d, n = _sdf(x, y, A, B, R)
            if d <= 0: p = Vector((x, y, h(x, y)))
            else:
                bx, by = x - n[0] * d, y - n[1] * d; a = min(d / Rf, pi / 2); o = Rf * sin(a); b = Rf * (1 - cos(a)) + max(0, d - Rf * pi / 2); p = Vector((bx + n[0] * o, by + n[1] * o, h(bx, by) - b))
            if relief: q = Vector((x * .085, y * .085, relief)); k = noise.noise(q) * 1.5 + noise.noise(q * 2.3) * .9; p += Vector((n[0], n[1], .4)).normalized() * k if d > 0 else Vector((0, 0, k))
            if warp: p = warp(p)
            l.append((x, y)); ql.append(p)
        I.append(m.pts(ql)); Q.append(l)
    for j in range(len(T) - 1):
        for i in range(len(S) - 1): m.face((I[j][i], I[j][i + 1], I[j + 1][i + 1], I[j + 1][i]), mat, [carte.uv(*Q[b][a]) for a, b in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))] if carte else None)
    nS, nT = len(S), len(T); bord = [I[0][i] for i in range(nS - 1)] + [I[j][nS - 1] for j in range(nT - 1)] + [I[nT - 1][i] for i in range(nS - 1, 0, -1)] + [I[j][0] for j in range(nT - 1, 0, -1)]
    return bord, (I, Q)
def ligne_carte(A, B, R, d, n=6):
    """contour a la distance d du bord du dessus, dans les mesures de la carte (d > 0 : sur le flanc)"""
    if not isinstance(R, tuple): R = (R, R)
    P = []
    for sx, sy, a0 in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
        r = R[0] if sy > 0 else R[1]
        for i in range(n + 1): a = radians(a0 + 90 * i / n); P.append((sx * (A - r) + (r + d) * cos(a), sy * (B - r) + (r + d) * sin(a)))
    return P
def ferme(m, bord, mat, w, k=(.93, .5), dw=(6, 8)):
    """dos plat d'un coussin : resserre le bord vers l'arriere et le ferme. w(p) -> hauteur du dos"""
    P = [m.v[i].copy() for i in bord]; c = sum(P, Vector()) / len(P); A = [P]
    for q, d in zip(k, dw): A.append([Vector((c.x + (p.x - c.x) * q, c.y + (p.y - c.y) * q, p.z - d)) for p in P])
    I = m.anneaux(A[::-1], mat); m.face(I[0][::-1], mat)
def meches(m, porteur, n, carte, mat, lg=7., r=1.5, graine=1, bord=.85, garde=None):
    """petites meches de laine en volume sur la nappe : surtout en lisiere, ou elles font la silhouette ; garde(x, y) : zone permise"""
    I, Q = porteur; al = random.Random(graine); nj, ni = len(I), len(I[0]); k = 0
    def n3(i, j): a, b, c = m.v[I[j][i]], m.v[I[j][i + 1]], m.v[I[j + 1][i]]; return (b - a).cross(c - a).normalized()
    while k < n:
        lis = al.random() < bord
        if lis:
            e = al.randrange(4); q = al.random()
            if al.random() < nj / (ni + nj): i, j = (e if al.random() < .5 else ni - 2 - e), int(q * (nj - 1))
            else: i, j = int(q * (ni - 1)), (e if al.random() < .5 else nj - 2 - e)
        else: i, j = al.randrange(ni - 1), al.randrange(nj - 1)
        s, t = al.random(), al.random(); f = lambda V: (V(i, j) * (1 - s) + V(i + 1, j) * s) * (1 - t) + (V(i, j + 1) * (1 - s) + V(i + 1, j + 1) * s) * t; q = f(lambda a, b: Vector(Q[b][a]))
        if garde and not garde(q.x, q.y): continue
        k += 1; p = f(lambda a, b: m.v[I[b][a]]); N = n3(i, j); T = N.orthogonal().normalized(); T = Matrix.Rotation(al.random() * 6.28, 3, N) @ T; W = N.cross(T); L = lg * (.55 + .7 * al.random()) * (1 if lis else .7); rr_ = r * (.7 + .6 * al.random())
        P = [p + (T * cos(a) + W * sin(a)) * rr_ - N * 1.2 for a in (0, 2.094, 4.189)]; b = p + N * L * .62 + T * L * .5; J = m.pts(P + [b]); U = [carte.uv(q.x + 1.5 * cos(a), q.y + 1.5 * sin(a)) for a in (0, 2.094, 4.189)] + [carte.uv(q.x + 1, q.y + 3)]
        for a, c in ((0, 1), (1, 2), (2, 0)): m.nf[len(m.f)] = N; m.face((J[a], J[c], J[3]), mat, [U[a], U[c], U[3]])
def ruban(m, P, Nr, larg, mat=SANGLE, ep=1.7, t=100., u0=0):
    """sangle : P points du milieu, Nr normales (cote visible)"""
    A = []; L = [0.]
    for i, p in enumerate(P):
        d = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized(); n = (Nr[i] - d * Nr[i].dot(d)).normalized(); w = d.cross(n) * larg / 2; A.append([p - w, p - w * .94 + n * ep, p + w * .94 + n * ep, p + w, p]); L.append(L[-1] + (P[min(i + 1, len(P) - 1)] - p).length)
    I = [m.pts(a[:4]) for a in A]; X = [-.5 * larg, -.47 * larg, .47 * larg, .5 * larg]
    for i in range(len(I) - 1):
        for j in range(4):
            q = (j + 1) % 4; f = (I[i][j], I[i][q], I[i + 1][q], I[i + 1][j]); x0, x1 = X[j], X[q]; w = [((x0) / t, L[i] / t), (x1 / t, L[i] / t), (x1 / t, L[i + 1] / t), (x0 / t, L[i + 1] / t)]; m.face(f[::-1], mat, w[::-1])
    return A
def boucle_metal(m, p, d, n, larg, lg=30, e=2.4, mat='INT_METAL', barre=True):
    """passant metallique a barrette, pose a plat sur la sangle"""
    d = (d - n * d.dot(n)).normalized(); w = d.cross(n); M = Matrix((w, -d, n)).transposed()
    if M.determinant() < 0: M = Matrix((-w, -d, n)).transposed()
    M = M.to_4x4(); M.translation = p; k = Maille(); W = larg + 12; T = [rr(larg + 3, lg / 2 - 5.5, 1.5, 1, 0, lg / 4 - .8), rr(larg + 3, lg / 2 - 5.5, 1.5, 1, 0, -lg / 4 + .8)] if barre else [rr(larg + 3, lg - 9, 1.5, 1)]
    k.plaque(rr(W, lg, 4, 2), T, 0, e, mat, tranche=mat, biseau=.7, bt=.4, paroi=mat); m.ajoute(k, M)

# ------------------------------------------------------------------ reperes du siege
def _rep(o, x, y, z): return Matrix.Translation(Vector(o)) @ Matrix((x, y, z)).transposed().to_4x4()
DOS = _rep((-133, 0, 0), (0, 1, 0), (-.226, 0, .97413), (.97413, 0, .226))       # x : vers la gauche de l'avion, y : le long du dossier, z : vers l'avant
ASS = _rep((0, 0, -149.5), (.99656, 0, .0829), (0, 1, 0), (-.0829, 0, .99656))    # dessus de l'assise
RET = Matrix.Rotation(pi, 4, 'Y')                                                # pour les pieces vues de derriere
def bosse(x, y, cx, cy, rx, ry): return math.exp(-((x - cx) / rx) ** 2 - ((y - cy) / ry) ** 2)
UC, UX = 62., 122.          # decoupe en U de l'assise : demi-largeur et fond (x depuis 11.100)
def contour_u(e=0.):
    """contour de l'assise vu de dessus, sens direct, a partir du fond du U ; e : retrait. Rend [(x, y, cote U)]"""
    A, B, R = 230 - e, 221 - e, 84 - e; X = UX - 46 - e; Y = UC + e; L = [(X, -y, 1) for y in (Y - 18, Y * .35, -Y * .35, -Y + 18)][::-1]; L = [(X, y, 1) for y in (Y * .35, -Y * .35)][::-1]
    def arc(cx, cy, r, a0, a1, n, u): return [(cx + r * cos(radians(a0 + (a1 - a0) * i / n)), cy + r * sin(radians(a0 + (a1 - a0) * i / n)), u) for i in range(n + 1)]
    ri = 14 + e; rl = max(4, 24 - e)
    H = [(X, 0, 1), (X, Y * .5, 1)] + arc(X + ri, Y - ri, ri, 180, 90, 4, 1) + [(X + ri + (A - rl - X - ri) * t, Y, 1) for t in (.35, .7)] + arc(A - rl, Y + rl, rl, -90, 0, 4, 1)
    H += [(A, (Y + rl + B - R) / 2, 0)] + arc(A - R, B - R, R, 0, 90, 6, 0) + [(x, B, 0) for x in (110, 45, -20, -85, -140)] + arc(-A + R, B - R, R, 90, 180, 6, 0) + [(-A, 90, 0), (-A, 0, 0)]
    return H + [(x, -y, u) for x, y, u in H[-2:0:-1]]
def assise(m, pe):
    """coussin de cuir ivoire a decoupe en U, peau de mouton a poil court posee dessus (D01, D02, D03)"""
    ax, A, B, R = 46., 216., 207., (74, 74)
    def h(x, y):                                # x mesure depuis le milieu du coussin
        X = x + ax; return 3.5 * (abs(y) / B) ** 4 - 4 * min(1, abs(y) / 150) ** 2 - 6.5 * bosse(X, abs(y), -25, 62, 85, 62) - 3 * bosse(X, abs(y), 130, 92, 120, 45) + 2.5 * bosse(X, y, 120, 0, 90, 26) - 15 * max(0, (x - 150) / 69) ** 2.2 - 5 * max(0, (-x - 170) / 49) ** 2
    M = ASS @ Matrix.Translation((ax, 0, 0)); Dp, Rf = 17., 11.; c = pe.place(2 * (A + Dp) + 4, 2 * (B + Dp) + 4, -A - Dp - 2, -B - Dp - 2, 'mouton')
    c.usure(-70, 62, 85, 66, .8); c.usure(-70, -62, 85, 66, .8); c.usure(75, 118, 120, 46, .55); c.usure(75, -118, 120, 46, .55); c.usure(0, 0, 120, 100, .3)
    # nappe : grille dont deux lignes tombent sur les bords du U
    xu, yu = UX - ax - 21, UC + 21; E = [Dp * k / 3 for k in (1, 2, 3)]; pas = lambda a, b, n: [a + (b - a) * i / n for i in range(n)]
    S = [-A - e for e in E[::-1]] + pas(-A, xu, 20) + pas(xu, A, 9) + [A] + [A + e for e in E]; T = [-B - e for e in E[::-1]] + pas(-B, -yu, 9) + pas(-yu, yu, 11) + pas(yu, B, 9) + [B] + [B + e for e in E]; ix = 3 + 20; j0, j1 = 3 + 9, 3 + 9 + 11
    k = MailleN(); I, Q = [], []
    for t in T:
        l, P = [], []
        for s in S:
            x, y = _carre(s, t, A + Dp, B + Dp, (R[0] + Dp,) * 2); d, n = _sdf(x, y, A, B, R)
            if d <= 0: p = Vector((x, y, h(x, y)))
            else: bx, by = x - n[0] * d, y - n[1] * d; a = min(d / Rf, pi / 2); p = Vector((bx + n[0] * Rf * sin(a), by + n[1] * Rf * sin(a), h(bx, by) - Rf * (1 - cos(a)) - max(0, d - Rf * pi / 2)))
            q = Vector((x * .085, y * .085, 3.1)); p.z += noise.noise(q) * 1.1 + noise.noise(q * 2.6) * .7; l.append((x, y)); P.append(p)
        I.append(k.pts(P)); Q.append(l)
    trou = lambda i, j: i >= ix and j0 <= j < j1
    for j in range(len(T) - 1):
        for i in range(len(S) - 1):
            if not trou(i, j): k.face((I[j][i], I[j][i + 1], I[j + 1][i + 1], I[j + 1][i]), PEAU, [c.uv(*Q[b][a]) for a, b in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))])
    # tranche de la peau : lisiere repliee, tout autour, U compris
    ar = {}; uv = {}
    for f, u in zip(k.f, k.uv):
        for a in range(4): ar[(f[a], f[(a + 1) % 4])] = 1; uv[f[a]] = u[a]
    bo = {a: b for a, b in ar if (b, a) not in ar}; a = next(iter(bo)); B0 = []
    while a not in B0: B0.append(a); a = bo[a]
    n = len(B0); C = []
    for i, a in enumerate(B0): t = (k.v[B0[(i + 1) % n]] - k.v[B0[i - 1]]).normalized(); C.append(k.v[a] + Vector((-t.y, t.x, 0)) * 2.5 - Vector((0, 0, 6.5)))
    J = k.pts(C)
    for i in range(n): q = (i + 1) % n; k.face((J[i], J[q], B0[q], B0[i]), PEAU, [uv[B0[i]], uv[B0[q]], uv[B0[q]], uv[B0[i]]])
    meches(k, (I, Q), 330, c, PEAU, 6.2, 1.4, 5, .85, lambda x, y: not (x > xu - 4 and abs(y) < yu + 4)); al = random.Random(3)
    for _ in range(170):                        # lisiere du U : petites touffes couchees vers le cuir
        i = al.randrange(n); a, b = B0[i], B0[(i + 1) % n]; p = k.v[a].lerp(k.v[b], al.random())
        if not (p.x > xu - 6 and abs(p.y) < yu + 6): continue
        t = (k.v[b] - k.v[a]).normalized(); o = Vector((t.y, -t.x, 0)); r = 1.6 + al.random(); N = Vector((0, 0, 1)); g = k.pts([p - t * r - o * 1.5, p + t * r - o * 1.5, p + o * (1.5 + 2.5 * al.random()) + t * (al.random() - .5) * 4 - N * 1.5, p + N * 1.4 - o]); u = uv[a]
        for w in ((0, 2, 3), (2, 1, 3)): k.nf[len(k.f)] = N; k.face(tuple(g[z] for z in w), PEAU, [u, (u[0] + .001, u[1]), (u[0], u[1] + .001)])
    m.ajoute(k, M)
    # coussin de cuir : meme contour, U compris ; f : une seule bande, repetee en miroir a gauche et a droite
    prof = [(30, -9), (18, -8), (9.5, -10.4), (3.6, -16), (.4, -25), (-1.5, -36), (.6, -45.5), (-2, -57), (-1, -72), (3, -84), (12, -90)]; ha = lambda x, y: h(max(-A, min(A, x)), max(-B, min(B, y))); k = Maille(); C0 = contour_u(); nC = len(C0); mi = nC // 2; L = [0.]
    for i in range(nC): L.append(L[-1] + math.dist(C0[i][:2], C0[(i + 1) % nC][:2]))
    tot = L[-1]; f = pe.place(1010, 112, -5, -110, 'cuir_beige'); s = [0.]
    for a, b in zip(prof, prof[1:]): s.append(s[-1] + math.dist(a, b))
    Ri = []
    for o, z in prof:
        P = []
        for (x, y, u) in contour_u(o): zz = z + (5.5 if u and z > -14 else 0); P.append((x, y, zz + ha(x, y) * (1 if z > -20 else max(0, 1 + (z + 20) / 40))))
        Ri.append(k.pts(P))
    for a in range(len(prof) - 1):
        for j in range(nC):
            q = (j + 1) % nC; l0, l1 = L[j], L[j + 1]
            if l0 >= tot / 2 - 1: l0, l1 = tot - l0, tot - l1
            k.face((Ri[a + 1][j], Ri[a + 1][q], Ri[a][q], Ri[a][j]), PEAU, [f.uv(l0, -s[a + 1]), f.uv(l1, -s[a + 1]), f.uv(l1, -s[a]), f.uv(l0, -s[a])])
    k.face(Ri[-1][::-1], COQUE)            # pas de dessus sous la laine : il la traversait dans le creux des cuisses
    lu = max(L[i] for i in range(mi) if C0[i][2]); f.couture([(lu + 26, -s[6]), (1005, -s[6])], prof=1.6, rangs=[-3], pas=5.2, ep=.5); f.couture([(0, -s[6]), (lu + 26, -s[6])], prof=.9, rangs=[], pas=5.2); f.couture([(0, -s[9]), (1005, -s[9])], prof=1.0, rangs=[2.6], pas=5.2, ep=.45)
    for x in (lu + 28,): f.couture([(x, -s[2]), (x, -s[9])], prof=1.2, rangs=[-2.8, 2.8], pas=5.2, ep=.45)
    f.usure(40, -26, 60, 14, .5); f.usure(lu - 20, -30, 40, 34, .55); f.usure(420, -30, 160, 18, .35)
    for x, w in ((lu + 90, 60), (430, 90), (800, 110)): f.plis(x, -60, w, 30, ang=84, pas=9, f=.6)
    m.ajoute(k, M); P = [M @ Vector((x, y, -89)) for x, y, u in contour_u(5)]; m.tube(P + P[:1], 2.3, CUIR, 6, False)

V0 = 133.; LOMB = lambda y: 9 * math.exp(-((y + 128) / 95) ** 2) - 5 * math.exp(-((y - 60) / 120) ** 2)
def h_dos(x, y): return -9 + LOMB(y) + 9 * (min(abs(x), 186) / 168) ** 3 - 9 * max(0, (y - 205) / 75) ** 2 - 8 * max(0, (-y - 235) / 45) ** 2 - 11 * math.exp(-((y + 198) / 62) ** 2 - (x / 150) ** 4)      # creux du bassin
def cale(v, K):
    """courbe douce passant par les points (v, valeur)"""
    if v <= K[0][0]: return K[0][1]
    for (a, p), (b, q) in zip(K, K[1:]):
        if v <= b: t = (v - a) / (b - a); return p + (q - p) * t * t * (3 - 2 * t)
    return K[-1][1]
LARG = lambda v: cale(v, [(-172, 216), (-120, 234), (-62, 231), (40, 209), (240, 196), (400, 191), (470, 193)])      # demi-largeur de la coque
ARR = lambda v: cale(v, [(-172, -168), (0, -174), (250, -164), (372, -146), (440, -136), (480, -128)])                  # dos de la coque
POINTE = lambda v: cale(v, [(-165, 0), (-157, 26), (-148, 66), (-128, 88), (-104, 80), (-62, 44), (-15, 12), (45, 0)])     # avancee du bas de la coque vers l'assise
VB, VT = -172., 322.                                                                                       # ouverture en arche du dos
def arche(v, r=0): t = max(0, min(1, (v - VB) / (VT - VB))); return max(0, 168 * (1 - t ** 3.1) ** .5 - r)
def dossier(m, pe):
    """peau de mouton sur l'avant, coque de cuir galbee qui s'elargit vers le bas, ouverture en arche bordee d'un bourrelet, coussin arriere bombe (D01, D02)"""
    B2, Dp = 272., 19.; ls = lambda y: min(190, LARG(y + V0) - 34); A2 = 180.; lar = lambda y: ls(y) / A2
    c = pe.place(2 * (A2 + Dp) + 4, 2 * (B2 + Dp) + 4, -A2 - Dp - 2, -B2 - Dp - 2, 'mouton'); c.usure(0, 95, 100, 120, .55); c.usure(0, -135, 115, 75, .6)
    for s in (-1, 1): c.plis(s * 40, -190, 120, 40, ang=s * 8, pas=16, f=.6)
    k = MailleN(); b, q = drap(k, None, A2, B2, (64, 56), Dp, 10, 22, lambda x, y: h_dos(x * lar(y), y) + 8.5 - 4 * bosse(x, y, 0, 90, 90, 110), c, PEAU, warp=lambda p: Vector((p.x * lar(p.y), p.y, p.z)), fin=6.5, relief=7.7)
    li = [k.v[i].copy() for i in b]; meches(k, q, 110, c, PEAU, 6.2, 1.5, 9, .85, lambda x, y: abs(abs(x * lar(y)) - 34 - 40 * max(0, min(1, (y + 250) / 545)) ** .7) > 28); M = DOS @ Matrix.Translation((0, V0, 0)); m.ajoute(k, M); m.tube([M @ p for p in li + li[:1]], 3.4, COQUE, 6, False)
    # coque : sections horizontales, de l'arriere (cote droit) a l'arriere (cote gauche) en passant par l'avant
    N = 15; ST = [VB + (VT - VB) * sin(pi / 2 * i / N) for i in range(N + 1)]; ST = [-172, -165, -157, -148, -138, -128, -116, -104, -90, -76, -62, -46, -30, -15, 5, 25, 45, 65, 85, 105] + [v for v in ST if v > 122] + [338, 356, 372, 386, 399, 411, 423, 434]; ST = [(v, 0) for v in sorted(ST)] + [(444, 1), (453, 5), (461, 13), (467, 26)]; k = MailleN(); I = []
    for v, e in ST:
        W, zb = LARG(v) - e, ARR(v) + e; o = arche(v) if v < VT - .01 else 0; y = v - V0; zf = lambda x: h_dos(x, y) - 6 - e; W1 = W - 40; z1 = zf(W1) - 40 + POINTE(v); H = [(0, zf(0)), (W1 * .5, zf(W1 * .5)), (W1 + 1, zf(W1) - 4)] + [(W1 + 40 * sin(a), z1 + 40 * cos(a)) for a in (pi / 8, pi / 4, 3 * pi / 8, pi / 2)]
        zc = zb + 36; H += [(W + 2.5, (z1 + zc) / 2), (W, zc)] + [(W - 36 * (1 - cos(a)), zc - 36 * sin(a)) for a in (pi / 8, pi / 4, 3 * pi / 8, pi / 2)]; g = W - 36; bo = lambda x: zb - 7 * (1 - (x / g) ** 2); H += [(o + (g - o) * t, bo(o + (g - o) * t)) for t in (.66, .33, 0)]
        G = [(-x, z) for x, z in H[:0:-1]]; ligne = G + H; J = k.pts([(x, v, z) for x, z in ligne])
        if o == 0: J[-1] = J[0]
        I.append(J)
    n = len(I[0])
    for a in range(len(I) - 1):
        for i in range(n - 1):
            f = [I[a][i], I[a][i + 1], I[a + 1][i + 1], I[a + 1][i]]; g = [x for z, x in enumerate(f) if x not in f[:z]]
            if len(g) > 2: k.face(g, CUIR)
    k.face(I[-1][:-1], COQUE); encastre(k, 3.); m.ajoute(k, DOS)
    # bourrelet de l'arche, levre et fond noir ajoure
    AR = []
    for i in range(-18, 19): t = 1 - abs(i / 18) ** 1.5; v = VB + (VT - VB) * sin(pi / 2 * t); x = arche(v) * (1 if i > 0 else -1); AR.append((x, v))
    zr = lambda x, v: ARR(v) - 7 * (1 - (x / (LARG(v) - 36)) ** 2); m.tube([DOS @ Vector((x, v, zr(x, v) - .5)) for x, v in AR], 6.8, CUIR, 7)
    r2 = [(x * .925, VB + (v - VB) * .958) for x, v in AR]; m.tube([DOS @ Vector((x, v, zr(x, v) + 5)) for x, v in r2], 5.2, CUIR, 6)
    k = Maille(); J = k.anneaux([[(x * .90, VB + (v - VB) * .945, zr(x, v) + z) for x, v in AR] for z in (4, 50)], COQUE, ferme=False); k.f = [f[::-1] for f in k.f] + k.f; k.mt *= 2; k.uv *= 2; m.ajoute(k, DOS)
    t = pe.place(290, 150, -145, -62, 'tresse'); k = Maille(); J = k.pts([(-145, 172, -132), (145, 172, -132), (145, 322, -147), (-145, 322, -147)]); k.face(J[::-1], PEAU, [t.uv(*p) for p in ((-145, -62), (145, -62), (145, 88), (-145, 88))][::-1]); J = k.pts([(-166, VB, -126), (166, VB, -126), (150, 200, -126), (-150, 200, -126)]); k.face(J[::-1], COQUE); m.ajoute(k, DOS)
    # coussin arriere bombe, plus bas que l'arche : laisse voir le creux
    w0 = lambda v: 151 * max(0, 1 - max(0, (v + 178) / 424) ** 3.0) ** .5; vc = 14.; nb = 20; H = []
    for i in range(nb + 1): t = i / nb; v = -178 + 424 * sin(pi / 2 * min(1, t * 1.02)); H.append((w0(v), v))
    C = [(-60, -178), (0, -178), (60, -178)] + H + [(-x, v) for x, v in H[-2::-1]]; C = [C[1]] + C[2:] + [C[0]]
    c = pe.place(312, 458, -156, -184, 'cuir_beige'); prof = [(.965, -126), (.995, -150), (1, -163), (.985, -174), (.94, -184), (.86, -191), (.72, -197), (.5, -202), (.25, -204)]; k = Maille(); pt = lambda x, v, s: (x * s, vc + (v - vc) * s)
    J = [k.pts([(*pt(x, v, s), z) for x, v in C]) for s, z in prof]; n = len(C)
    for a in range(len(prof) - 1):
        for i in range(n):
            q = (i + 1) % n; u = [pt(*C[g], prof[b][0]) for g, b in ((i, a), (i, a + 1), (q, a + 1), (q, a))]; k.face((J[a][i], J[a + 1][i], J[a + 1][q], J[a][q]), PEAU, [c.uv(-x, y) for x, y in u])
    k.face(J[-1][::-1], PEAU, [c.uv(-pt(*p, .25)[0], pt(*p, .25)[1]) for p in C][::-1]); m.ajoute(k, DOS)
    P = [(x * .80, -178 + (v + 178) * .70) for x, v in C if v > -177]; c.couture(P, prof=1.8, rangs=[-3.2, 3.2], pas=5.4, ep=.5); c.usure(0, 60, 110, 90, .3); c.usure(0, 205, 80, 26, .4); c.plis(-90, -120, 40, 60, ang=70, pas=10, f=.5); c.plis(95, -100, 40, 60, ang=106, pas=10, f=.5)
    # mecanisme entre dossier et assise : pivots d'inclinaison et traverse
    for s in (-1, 1):
        k = Maille(); k.tour([(36, -16), (36, 6), (33, 9), (24, 9), (23, 7), (9, 7), (8, 9), (0, 9)], COQUE, 18); k.tour([(7, 8.5), (7, 11), (6, 12), (0, 12)], 'INT_METAL', 6); m.ajoute(k, DOS @ Matrix.Translation((s * 206, -196, -118)) @ Matrix(((0, 0, s, 0), (0, 1, 0, 0), (-s, 0, 0, 0), (0, 0, 0, 1))))
        k = Maille(); k.boite(74, 96, -8, 4, COQUE, 0, 0, 20, 2); m.ajoute(k, DOS @ Matrix.Translation((s * 200, -190, -112)) @ Matrix(((0, 0, s, 0), (0, 1, 0, 0), (-s, 0, 0, 0), (0, 0, 0, 1))))
    k = Maille(); k.boite(384, 60, -168, -112, COQUE, 0, -200, 12, 5); m.ajoute(k, DOS)
# moyeux : poses dans une cuvette encastree au coin arriere de la coque, tournes de 35 degres vers l'arriere
VM, AXE, PLAN, RCU = 452., radians(28), 188., 54.       # hauteur, orientation, distance de la facette a l'axe du siege, rayon de la cuvette
def rep_moyeu(s):
    n = Vector((s * cos(AXE), 0, -sin(AXE))); y = Vector((0, 1, 0)); t = y.cross(n); M = Matrix((t, y, n)).transposed().to_4x4(); M.translation = n * PLAN + Vector((s * sin(AXE), 0, cos(AXE))) * -5 + y * VM; return M
def affine(k, pas=16.):
    """coupe en deux les aretes longues proches des moyeux, sans fente entre faces voisines"""
    MI = [rep_moyeu(s).inverted() for s in (-1, 1)]; mil = {}
    def pres(p): return any(abs(q.z) < 80 and math.hypot(q.x / 1.04, q.y) < 122 for q in (I @ p for I in MI))
    def milieu(a, b):
        c = (min(a, b), max(a, b))
        if c not in mil: p, q = k.v[a], k.v[b]; h = (p + q) / 2; mil[c] = k.pts([h])[0] if (p - q).length > pas and pres(h) else -1
        return mil[c]
    F, T, U = [], [], []
    for g, mt, uv in zip(k.f, k.mt, k.uv):
        P, W = [], []; n = len(g)
        for i in range(n):
            j = (i + 1) % n; P.append(g[i]); W.append(uv[i] if uv else None); h = milieu(g[i], g[j]) if n < 6 else -1
            if h >= 0: P.append(h); W.append(((uv[i][0] + uv[j][0]) / 2, (uv[i][1] + uv[j][1]) / 2) if uv else None)
        if len(P) == n: F.append(g); T.append(mt); U.append(uv); continue
        c = k.pts([sum((k.v[i] for i in g), Vector()) / n])[0]; w = (sum(a[0] for a in uv) / n, sum(a[1] for a in uv) / n) if uv else None
        for i in range(len(P)): j = (i + 1) % len(P); F.append((P[i], P[j], c)); T.append(mt); U.append([W[i], W[j], w] if uv else None)
    k.f, k.mt, k.uv = F, T, U
def encastre(k, creux=0., perce=True):
    """aplanit le cuir autour des moyeux et y ouvre la cuvette ; k dans le repere du dossier ; creux : retrait sous la facette"""
    affine(k)
    for s in (-1, 1):
        M = rep_moyeu(s); I = M.inverted(); dans = set()
        for i, p in enumerate(k.v):
            q = I @ p
            if q.z < -75 or q.z > 60: continue
            r = math.hypot(q.x / 1.04, q.y)
            if r > 122: continue
            f = 1 if r < 66 else (.5 + .5 * cos(pi * (r - 66) / 56)) * (q.z > -creux); q.z = q.z * (1 - f) - creux * f
            if q.z < -8 - creux or creux and p.y > VM + 4: q.z = min(q.z, -19) if r < RCU else q.z; k.v[i] = M @ q; continue      # deja sous la cuvette
            if r < RCU + 9: g = RCU / max(r, 1e-3); q.x *= g; q.y *= g; dans.add(i)
            k.v[i] = M @ q
        if perce:
            G = [a for a, f in enumerate(k.f) if not all(i in dans for i in f)]; nf = {n: k.nf[a] for n, a in enumerate(G) if a in k.nf}; k.f, k.mt, k.uv = [k.f[a] for a in G], [k.mt[a] for a in G], [k.uv[a] for a in G]; k.nf = nf
def detend(k, n=8):
    """adoucit le cuir tout autour des cuvettes (plis de coin de la nappe)"""
    MI = [rep_moyeu(s).inverted() for s in (-1, 1)]; V = {}
    for g in k.f:
        for i in range(len(g)): V.setdefault(g[i], set()).update((g[i - 1], g[(i + 1) % len(g)]))
    A = [(g[i - 1], g[i]) for g in k.f for i in range(len(g))]; B = set(A); bord = {i for a, b in B if (b, a) not in B for i in (a, b) if k.v[i].y > VM + 20}      # la jonction avant-arriere ne bouge pas
    Z = {}
    for i in V:
        if i in bord: continue
        for I in MI:
            q = I @ k.v[i]; r = math.hypot(q.x / 1.04, q.y)
            if abs(q.z) < 80 and RCU + 2 < r < 150: Z[i] = .6 * min(1, (150 - r) / 35)
    for _ in range(n):
        N = {i: k.v[i].lerp(sum((k.v[j] for j in V[i]), Vector()) / len(V[i]), c) for i, c in Z.items()}
        for i, p in N.items(): k.v[i] = p
def moyeux(m):
    """levre de cuir, cuvette ovale noire, anneau large, gorge claire, disque central bombe, presque a fleur (D01)"""
    for s in (-1, 1):
        M = rep_moyeu(s); k = Maille(); ov = lambda r, z, e: [(r * e * cos(a), r * sin(a), z) for a in (2 * pi * i / 30 for i in range(30))]
        L = ov(RCU + 1.5, -1.2, 1.04); k.tube(L + L[:1], 5.0, CUIR, 6, False); k.anneaux([ov(RCU - 1, 0, 1.04), ov(RCU - 2.5, -5, 1.04), ov(RCU - 4, -13, 1.02), ov(44, -14, 1)], 'INT_BOUTON')
        k.tour([(47.5, -15), (47.5, 7, 1), (46, 11, 1), (43, 13), (39, 13), (37.5, 11.5)], 'INT_ACIER_NOIR', 28); k.tour([(37.5, 11.5), (35.4, 3.5), (33.4, 2.5)], 'INT_ALU', 28); k.tour([(33.4, 2.5), (32.6, 9, 1), (31, 11, 1), (20, 13.2), (0, 14.4)], COQUE, 28); m.ajoute(k, DOS @ M)
def appui_tete(m, pe, inb):
    """large appui-tete de cuir, bombe devant et derriere ; il rejoint le haut du dossier par une couture a la hauteur des moyeux (D01, D03)"""
    A, B, R, Dp, Rf = 154., 90., (80, 44), 66., 46.; ze = -Rf * (1 - cos(Dp / Rf)); M = Matrix.Translation((0, 577, -18)); M2 = Matrix.Translation((0, 577, -18 + 2 * ze)) @ RET; tt = lambda y: max(0, min(1.25, (y + 40) / 170))
    def w(p, ar=0):
        t = tt(p.y); y = p.y + 7 * (1 - (p.x / 200) ** 2) * (-1 if p.y < -60 else 0) * min(1, (-p.y - 60) / 40); z = p.z - 16 * t * t if not ar else ze + (p.z - ze) * (1 - .30 * t * t) + 16 * t * t; y -= 17 * max(0, min(1, (p.z - ze) / -ze)) * max(0, min(1, (-p.y - 30) / 60)) if ar else 0; return Vector((p.x * (1.02 - .19 * t ** 1.6), y, z))
    h = lambda x, y: 4 - 6 * (abs(x) / A) ** 2.2 + 5 * (1 - (y / B) ** 2) - 5 * (abs(x) / A) ** 4
    hd = lambda x, y: 34 * (1 - (abs(x) / A) ** 2.4) * (1 - (.6 if y > 0 else .06) * (y / B) ** 2) - 2
    for ar, M3, hh in ((0, M, h), (1, M2, hd)):
        c = pe.place(2 * (A + Dp) + 4, 2 * (B + Dp) + 4, -A - Dp - 2, -B - Dp - 2, 'cuir_beige'); k = MailleN(); b, _ = drap(k, None, A, B, R, Dp, Rf, 26, hh, c, PEAU, warp=lambda p: w(p, ar), fin=13); k.bouge(M3)
        encastre(k); detend(k); m.ajoute(k, DOS); MI = [rep_moyeu(s).inverted() for s in (-1, 1)]
        if not ar: li = [k.v[i].copy() for i in b if k.v[i].y > 495 and all(math.hypot(*(I @ k.v[i]).xy) > RCU + 4 for I in MI)]; li.sort(key=lambda p: math.atan2(p.x, p.y - 545))
        c.couture(ligne_carte(A, B, R, 34 if ar else 27), ferme=True, prof=1.7, rangs=[-3], pas=5.4, ep=.5); c.usure(0, 35, 110, 60, .5); c.usure(0, 118, 150, 20, .4)
        for x, y, a in ((-120, -85, 6), (110, -90, -7), (-160, 50, 70), (165, 40, 108)): c.plis(x, y, 80 if abs(y) > 60 else 34, 26 if abs(y) > 60 else 60, ang=a, pas=8, f=.55)
    m.tube([DOS @ p for p in li], 2.4, CUIR, 5, False); moyeux(m)
def chassis(m, inb):
    """bac, leviers, pied a verin, chariot et rails"""
    M = ASS @ Matrix.Translation((46, 0, 0)); k = Maille(); C = rr(452, 432, 40, 6)
    k.anneaux([(rentre(C, 44), -166), (rentre(C, 22), -160), (rentre(C, 6), -138), (rentre(C, 3), -96), (rentre(C, 8), -84)], COQUE); k.bouche(k.anneaux([(rentre(C, 44), -166), (rentre(C, 60), -166)], COQUE)[-1][::-1], COQUE); m.ajoute(k, M)
    # platine de commandes cote pylone : trois leviers, molette de lombaires
    F = M @ Matrix.Translation((30, inb * 214, -116)) @ Matrix(((-inb, 0, 0, 0), (0, 0, inb, 0), (0, 1, 0, 0), (0, 0, 0, 1))); k = Maille(); k.plaque(rr(214, 42, 10, 4), [], -4, 3, 'INT_GRIS_FONCE', tranche=COQUE, biseau=1.4)
    for x in (-70, -18, 34): k.tour([(9.5, 2), (9.5, 5), (8.6, 6), (6.5, 6)], COQUE, 24, x, 0); q = Maille(); q.boite(11, 46, 5, 11, 'INT_BOUTON', 0, 16, 5, 1.6); q.boite(11.6, 12, 9.5, 13.5, 'INT_BOUTON', 0, 33, 4, 1.5); k.ajoute(q, Matrix.Translation((x, 0, 0)) @ Matrix.Rotation(radians(62 if x < 0 else 80), 4, 'Z'))
    k.tour([(16, 2), (16, 13, 1), (15, 15, .6), (12, 15.6), (0, 15.6)], 'INT_BOUTON', 30, 84, 0, dents=15, creux=1); m.ajoute(k, F)
    # barre avant de reglage longitudinal
    m.tube([Vector(p) for p in ((215, -90, -318), (262, -90, -330), (272, -84, -334), (272, 84, -334), (262, 90, -330), (215, 90, -318))], 5, 'INT_METAL', 10)
    # pied : jambe centrale a soufflet et deux flasques evidees
    k = Maille(); P = [(64, -585)]
    for i in range(9): z = -575 + i * 27; P += [(64, z), (54, z + 13.5)]
    k.tour(P + [(54, -318)], 'INT_CAOUTCHOUC', 14, 18, 0); m.ajoute(k)
    for s in (-1, 1):
        k = Maille(); c = [(-128, -585), (150, -585), (118, -430), (138, -322), (-112, -322), (-92, -430)]; T = [cercle(34, 14, 12, -520), cercle(24, 12, 14, -430), cercle(15, 10, 13, -365)]; F = Matrix.Translation((0, s * 118, 0)) @ Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1))); k.plaque(c, T, -3.5, 3.5, 'INT_ALU', tranche='INT_ALU', biseau=1); 
        m.ajoute(k, F); q = Maille(); q.ajoute(k, Matrix.Rotation(pi, 4, 'Y')); m.ajoute(q, F @ Matrix.Translation((22, 0, 0)))
    m.boite(330, 372, -604, -582, COQUE, 18, 0, 14, 4)
    for s in (-1, 1):
        y = s * 150.; m.boite(300, 58, -676, -603, COQUE, 18, y, 8, 4)
        for x in (-100, 136): k = Maille(); k.tour([(15, -5), (16, -4), (16, 4), (15, 5), (0, 5)], 'INT_METAL', 20); m.ajoute(k, _rep((x, y + s * 31, -668), (1, 0, 0), (0, 0, 1), (0, -1, 0)) if s < 0 else _rep((x, y + s * 31, -668), (-1, 0, 0), (0, 0, 1), (0, 1, 0)))
        # rail en C, trous de verrouillage
        X0, X1 = -345., 426.; p = [(-28, -700.5), (-28, -694), (-16, -693), (-15, -683), (-6.5, -683), (-6.5, -692), (6.5, -692), (6.5, -683), (15, -683), (16, -693), (28, -694), (28, -700.5)]; I = m.anneaux([[(X0, y + a, z) for a, z in p], [(X1, y + a, z) for a, z in p]], 'INT_ALU', ferme=False)
        for J, d in ((I[0], 1), (I[1], -1)): m.face(J[::d], 'INT_ALU')
        for i in range(15): x = X0 + 28 + i * 50.8; c = cercle(8.2, 10, x, y); m.face(m.pts([(a, b, -682.7) for a, b in c]), 'INT_NOIR')
def pose_sangle(b, P, haut, ecart=2.2):
    """couche une ligne 3D sur les surfaces : `haut` direction d'arrivee"""
    R, N = [], []
    for p, d in P:
        d = Vector(d).normalized(); h = b.ray_cast(p + d * 40, -d, 420)
        R.append((h[0] + d * ecart) if h[0] is not None else p); N.append(d)
    for _ in range(4): R = [R[0]] + [R[i] * .5 + (R[i - 1] + R[i + 1]) * .25 for i in range(1, len(R) - 1)] + [R[-1]]
    for k in range(3):                          # jamais dans la laine
        for i, p in enumerate(R):
            h = b.ray_cast(p + N[i] * 60, -N[i], 60 + ecart); R[i] = h[0] + N[i] * ecart if h[0] is not None else p
        if k < 2: R = [R[0]] + [R[i] * .5 + (R[i - 1] + R[i + 1]) * .25 for i in range(1, len(R) - 1)] + [R[-1]]
    return R, N
def harnais(s):
    """harnais cinq points pose sur le siege vide ; s : maillage du siege (pour s'y poser)"""
    m = Maille(); b = BVHTree.FromPolygons(s.v, s.f); n = Vector((-.083, 0, .9966)); h = b.ray_cast(Vector((-25, 0, 100)), Vector((0, 0, -1)), 400); O = h[0] + n * 6; av = DOS.to_3x3() @ Vector((0, 0, 1))
    B = _rep(O, (0, 1, 0), (-.9966, 0, -.083), (-.083, 0, .9966)); B = _rep(O, (0, -1, 0), (.9966, 0, .083), n)
    for sg in (1, -1):
        P = []; N = 26
        for i in range(N + 1): t = i / N; v = 428 - 545 * t; u = sg * (74 - 40 * t ** 1.4); P.append((DOS @ Vector((u, v, 0)), av))
        for i in range(1, 7): t = i / 7; q = DOS @ Vector((sg * 34, -117, 0)); e = O + Vector((-30, sg * 17, 0)); a = q.lerp(e, t); P.append((a, av.lerp(n, min(1, t * 1.6))))
        R, Nn = pose_sangle(b, P, None, 3.6); R = [DOS @ Vector((sg * 74, 440, -34)), DOS @ Vector((sg * 74, 441, -12))] + R + [O + Vector((-26, sg * 15, 1))]; Nn = [DOS.to_3x3() @ Vector((0, 1, 0)), DOS.to_3x3() @ Vector((0, .8, .6))] + Nn + [n]
        ruban(m, R, Nn, 45); i = 12; boucle_metal(m, R[i] + Nn[i] * 1.6, R[i + 1] - R[i], Nn[i], 45, 34)
        i = 13; ruban(m, [r + q * 1.9 for r, q in zip(R[i:i + 6], Nn[i:i + 6])], Nn[i:i + 6], 45)      # sangle doublee sous le passant
        # sangles de bassin
        P = [(Vector((-52 + 42 * t, sg * (212 - 180 * t), -40)), Vector((-.05, sg * (.5 * (1 - t) ** 4), 1))) for t in (i / 12 for i in range(12))]; R, Nn = pose_sangle(b, P, None, 3.8); R = [Vector((-82, sg * 236, -236)), Vector((-64, sg * 234, -176)), Vector((-57, sg * 227, -153))] + R + [O + Vector((-6, sg * 24, 1))]; Nn = [Vector((0, sg, .1)), Vector((0, sg, .2)), Vector((0, sg * .7, .7))] + Nn + [n]; ruban(m, R, Nn, 45); i = 7; boucle_metal(m, R[i] + Nn[i] * 1.6, R[i + 1] - R[i], Nn[i], 45, 30)
        boucle_metal(m, Vector((-85, sg * 239, -243)), Vector((0, 0, 1)), Vector((0, sg, 0)), 45, 40, barre=False)
    P = [(Vector((112 - 84 * t, 0, -60)), n) for t in (i / 6 for i in range(6))]; R, Nn = pose_sangle(b, P, None, 3.4); R = [Vector((126.5, 0, -235)), Vector((126, 0, -190)), Vector((124.5, 0, -156))] + R + [O + Vector((24, 0, 1))]; Nn = [Vector((1, 0, 0)), Vector((1, 0, 0)), Vector((.8, 0, .6))] + Nn + [n]; ruban(m, R, Nn, 40); boucle_metal(m, R[5] + n * 1.6, Vector((1, 0, 0)), n, 40, 26)
    # boucle rotative : corps d'acier, cinq languettes, croisillon noir
    k = Maille(); k.tour([(29, -4), (31, -2.5), (31, 6), (29.6, 8.4), (26.5, 9.6), (24.5, 9.6), (24, 8.8)], 'INT_METAL', 30); k.tour([(24.2, 8.4), (23.6, 11.5, 1), (22.4, 13.4, 1), (20, 14.4, .4), (9, 14.8), (8, 14.2), (0, 14)], 'INT_BOUTON', 40, dents=5, creux=3.2)
    for i in range(3): q = Maille(); q.boite(3.4, 15, 14.4, 17.6, 'INT_ROUGE', 0, 11.5, 1.5, .8); k.ajoute(q, Matrix.Rotation(2 * pi * i / 3, 4, 'Z'))
    for a, w in ((0, 40), (100, 45), (147, 45), (213, 45), (260, 45)):
        q = Maille(); q.plaque(rr(w + 9, 25, 4, 3, 0, -39), [rr(w + 1.5, 6, 1.5, 2, 0, -44)], 0, 3, 'INT_METAL', tranche='INT_METAL', biseau=.7, bt=.4, paroi='INT_METAL'); q.boite(24, 14, .2, 2.7, 'INT_METAL', 0, -26, 1, .4); k.ajoute(q, Matrix.Rotation(radians(a + 180), 4, 'Z') if a == 0 else Matrix.Rotation(radians(a + 180), 4, 'Z'))
    m.ajoute(k, B); return m
def sans_accoudoirs():
    """ces sieges n'ont pas d'accoudoir : retire les anciens, leurs zones de clic et leurs animations, s'il en reste"""
    for q in 'GD':
        for s in 'GD': oter(f'CK_ACCOUDOIR_{q}_{s}'); oter(f'PTR_ACCOUDOIR_{q}_{s}')
    for x in [x for x in D.actions if 'CK_ACCOUDOIR_' in x.name]: D.actions.remove(x)
def siege(q, pe):
    inb = -1 if q == 'G' else 1; m = MailleN(); nt = lambda: sum(len(f) - 2 for f in m.f); L = []
    assise(m, pe); L.append(nt()); dossier(m, pe); L.append(nt()); appui_tete(m, pe, inb); L.append(nt()); h = harnais(m); chassis(m, inb); L.append(nt()); print('DETAIL SIEGE assise, dossier, appui-tete, chassis :', [b - a for a, b in zip([0] + L, L)]); return m, h
PLUS_LARGE, PLUS_LONG, EVASE, GALBE = 18., 78., 19., 24.      # mesures sur D01 : siege plus large, assise plus longue, bord avant galbe
ARC = [(-90, 24), (-60, 20), (-15, 12), (25, 4), (70, 0), (120, 3), (180, 13), (240, 30), (300, 45), (345, 54), (370, 58.5)]      # flancs en arc : retrait du bord (mm) selon x depuis 11.100, releve sur D01 ; dernier point : meme pente, prolongee (assise encore allongee, demande de Luke)
def arc(x):
    """courbe lisse passant par ARC (Catmull-Rom)"""
    n = len(ARC); x = max(ARC[0][0], min(ARC[-1][0], x)); i = next(k for k in range(n - 1) if x <= ARC[k + 1][0]); (a, p), (b, q) = ARC[i], ARC[i + 1]; pente = lambda k: (ARC[min(n - 1, k + 1)][1] - ARC[max(0, k - 1)][1]) / (ARC[min(n - 1, k + 1)][0] - ARC[max(0, k - 1)][0]); t = (x - a) / (b - a); h = b - a
    return (2 * t ** 3 - 3 * t * t + 1) * p + (t ** 3 - 2 * t * t + t) * h * pente(i) + (3 * t * t - 2 * t ** 3) * q + (t ** 3 - t * t) * h * pente(i + 1)
def ajuste(v):
    """elargit et allonge sans deformer les bords : seul le milieu s'etire ; pied et rails ne bougent pas"""
    d = lambda t: (lambda t: t * t * (3 - 2 * t))(max(0, min(1, t))); h = d((v.z + 318) / 6); a = abs(v.y); b = d((-40 - v.z) / 40)
    l = h * (PLUS_LONG * d((v.x + 25) / 130) - GALBE * d((v.x - 30) / 170) * max(0, (a - 75) / 150) ** 2)
    return Vector((v.x + l, v.y + math.copysign(h * ((PLUS_LARGE + EVASE * b) * min(1, a / 150) - b * arc(v.x + l) * d((a - 80) / 130)), v.y), v.z + l * .083))
def sieges():
    sans_accoudoirs(); pe = Peau(PEAU, 4096, 4096, 2.9)
    for q in 'GD':
        pe.vide(); T = Vector((CX, CY if q == 'G' else -CY, 0)); m, h = siege(q, pe); c = Cadre((0, 0, 0), axes=ID)
        for x in (m, h): x.v = [ajuste(v) + T for v in x.v]
        o = D.objects['SIEGE_PILOTE_' + q]; o.data = m.maillage(o.name, c, 40); e = D.objects['CEINTURE_PILOTE_' + q]; e.data = h.maillage(e.name, c, 40)
        for x in (o, e): x.matrix_world = Matrix.Identity(4); x.data.calc_loop_triangles(); print('TRIANGLES', x.name, len(x.data.loop_triangles))
    pe.ecrit()

# ------------------------------------------------------------------ cloison arriere
MUR = 10.275; VERS_AV = ((0, 1, 0), (0, 0, 1), (1, 0, 0))          # piece posee sur la cloison : x a gauche de l'avion, y en haut, z vers l'avant
NM = 'INT_CLOISON_NOIRE'
def disjoncteur(m, f, x, y, cal, z=0, vert=False):
    """disjoncteur a tirer : ecrou, bague (verte sur le panneau alternatif), bouton creux au calibre blanc"""
    m.tour([(9.4, z), (9.4, z + 1.2), (8.6, z + 1.9), (7.4, z + 1.9)], 'INT_ACIER_NOIR', 8, x, y); m.tour([(7.3, z + 1), (7.3, z + 5.2), (6.9, z + 5.8), (6.2, z + 5.8)], 'INT_DISJ_VERT' if vert else 'INT_BOUTON', 14, x, y)
    I = m.tour([(6.2, z + 5), (6.2, z + 10.4), (5.6, z + 11.2)], 'INT_DISJ_VERT' if vert else 'INT_BOUTON', 14, x, y)[-1]
    if cal not in f.cal: r = f.cal[cal] = f.place(12, 12, genre='touche', fond='#1c1d1f'); r.texte(0, 0, cal, 5.2 if len(cal) < 2 else 4.4, emi=0)
    m.bouche(I, f.nom, f.cal[cal], x, y)
def trou_disj(m, x, y, z=0):
    """emplacement vide : bouchon noir"""
    m.tour([(7.6, z), (7.6, z + .8), (6.6, z + 1.2), (0, z + 1.2)], 'INT_NOIR', 10, x, y)
def cadre_mur(m, c, larg=15, h=13, col=NM):
    """encadrement moule autour d'un panneau, adouci vers l'exterieur"""
    e = rentre(c, -larg); m.anneaux([(rentre(e, -5), -1), (rentre(e, -2.5), h * .55), (rentre(e, 1.5), h * .92), (rentre(e, 5), h), (rentre(c, -2.5), h), (rentre(c, -.7), h - .8), (c, h - 2.6), (c, 2)], col)
def coins(P, r=9, n=4):
    """polygone aux sommets arrondis"""
    R = []
    for i in range(len(P)):
        p = Vector(P[i]); a = (Vector(P[i - 1]) - p).normalized(); b = (Vector(P[(i + 1) % len(P)]) - p).normalized(); u, v = p + a * r, p + b * r
        for k in range(n + 1): t = k / n; q = u * (1 - t) ** 2 + p * 2 * t * (1 - t) + v * t * t; R.append((q.x, q.y))
    return R
def plinthes(m, x0, x1, y):
    """deux moulures horizontales sous le panneau"""
    X = [x0 + (x1 - x0) * i / 4 for i in range(5)]
    for d, h, e in ((0, 26, 15), (-33, 30, 11)):
        y0 = y + d; I = m.anneaux([[(x, a, b) for x in X] for a, b in ((y0 - h, -1), (y0 - h, e - 5), (y0 - h + 1.5, e - 1.5), (y0 - h + 5, e), (y0 - 5, e), (y0 - 1.5, e - 1.5), (y0, e - 5), (y0, -1))], NM, ferme=False); m.face([l[0] for l in I][::-1], NM); m.face([l[-1] for l in I], NM)
def panneau_gauche(f):
    """panneau de B_06 : rangees A et B en haut, rangee 115 VAC en bas, coin superieur exterieur coupe"""
    m = Maille(); W, H = 404., 300.; P = [(-W / 2, -H / 2), (W / 2, -H / 2), (W / 2, 30), (W / 2 - 74, H / 2), (-W / 2, H / 2)]; c = coins(P, 7); r = f.pg; m.plaque(c, [], 0, 3, f.nom, r, tranche=NM, biseau=.6); cadre_mur(m, c); T = lambda *a, **k: r.texte(*a, emi=0, **k); p = 25.; X = lambda i: -W / 2 + 26 + p * i
    def rangee(l, y, L):
        T(-W / 2 + 13, y, l, 11)
        for i in range(1, 15):
            if X(i) > (150 if y > 40 else 190): break
            T(X(i), y - 14, str(i), 3.6)
        for i, cal, t in L:
            disjoncteur(m, f, X(i), y, cal, 3); q = t.split('\n')
            for k, s in enumerate(q): T(X(i), y + 13 + 5.2 * (len(q) - 1 - k), s, 3.7)
    rangee('A', 92, [(2, '7½', 'PA\nAMP'), (3, '5', 'ORD\nSIGNS'), (4, '3', 'WOW\nRELAY'), (7, '3', 'BOARDING\nPANEL')]); T(X(3), 92 + 26, 'BATT CABIN FEED', 4.2); T(X(7), 92 + 26, 'AV BATT DIRECT', 4.2)
    rangee('B', 30, [(2, '7½', 'MCE 1'), (3, '5', 'COCKPIT\nTSE 1'), (6, '7½', 'MCE 2'), (7, '5', 'COCKPIT\nTSE 2')]); T(X(6.5), 30 + 26, 'DC 1 CABIN FEED 2', 4.2)
    rangee('C', -118, [(4, '15', 'BAGGAGE\nPCU'), (6, '3', 'CABIN\nPRINTER'), (8, '15', 'ENTRANCE'), (10, '15', 'CREDENZA'), (11, '5', '\nCKPT'), (12, '7½', 'LH\nCABIN'), (13, '7½', 'RH\nCABIN')]); T(X(8), -86, '115 VAC / 60 HZ', 4.8); T(X(12), -92, 'CABIN OUTLETS', 3.8)
    for x, y in ((-W / 2 + 7, H / 2 - 7), (W / 2 - 7, -H / 2 + 7), (-W / 2 + 7, -H / 2 + 7), (W / 2 - 84, H / 2 - 7)): vis(m, x, y, 2.8, 35, 3)
    plinthes(m, -W / 2 - 20, W / 2 + 20, -H / 2 - 26); k = Maille(); c = rr(180, 190, 9, 4, 96, -340); cadre_mur(k, c, 7, 7); k.face(k.pts([(p[0], p[1], 2.5) for p in c]), NM); m.ajoute(k); return m
def panneau_droit(f):
    """panneau de B_05 : quatre rangees E F G H, bagues vertes, main courante"""
    m = Maille(); W, H = 404., 300.; r = f.pd; T = lambda *a, **k: r.texte(*a, emi=0, **k); g = random.Random(4); A, B = coins([(-W / 2, -H / 2), (-W / 2 + 92, -H / 2), (-W / 2 + 92, H / 2), (-W / 2, H / 2 - 40)], 6), coins([(-W / 2 + 112, -H / 2), (W / 2, -H / 2), (W / 2, H / 2), (-W / 2 + 112, H / 2)], 6)
    for c in (A, B): m.plaque(c, [], 0, 3, f.nom, r, tranche=NM, biseau=.6)
    e = coins([(-W / 2, -H / 2), (W / 2, -H / 2), (W / 2, H / 2), (-W / 2 + 60, H / 2), (-W / 2, H / 2 - 40)], 7); cadre_mur(m, e); b = coins([(-W / 2 + 92, -H / 2 - 6), (-W / 2 + 112, -H / 2 - 6), (-W / 2 + 112, H / 2 + 6), (-W / 2 + 92, H / 2 + 6)], 1.5, 1); m.plaque(b, [], 0, 12, NM, tranche=NM, biseau=2)
    N1 = ['NAC\nA/ICE', 'WSHLD\nHT L', 'GALLEY\nFAN', 'TRU 1', 'HYD\nPUMP 3', 'ESS\nTRU 2', 'BATT\nCHGR', 'RECIRC\nFAN', 'PROBE\nHT 1', 'STAB\nTRIM', 'FUEL\nPUMP', 'AV\nFAN']; V = {'E': (1, 3, 6), 'F': (0, 1, 2, 3, 4, 5, 6, 7, 8, 9), 'G': (3, 6, 9), 'H': (3, 4, 5, 6, 7, 8, 9)}; p = 23.4
    for l, y, ti in (('E', 98, 'AC ESS BUS'), ('F', 30, 'AC BUS 2'), ('G', -42, 'AC BUS 1'), ('H', -112, '')):
        T(-W / 2 + 122, y, l, 9)
        if ti: T(60, y + 34 if y > 90 else y + 32, ti, 5)
        for i in range(11):
            x = -W / 2 + 141 + p * i; T(x, y - 13.5, str(i + 1), 3.3)
            if i in V[l]:
                disjoncteur(m, f, x, y, g.choice(['3', '5', '7½', '10', '15']), 3, True); q = N1[(i * 5 + ord(l)) % 12].split('\n')
                for k, s in enumerate(q): T(x, y + 13 + 4.8 * (len(q) - 1 - k), s, 3.4)
            else: trou_disj(m, x, y, 3)
        for i in range(3): x = -W / 2 + 22 + p * i; trou_disj(m, x, y - (22 if l == 'E' else 0), 3); T(x, y - (22 if l == 'E' else 0) - 13.5, str(i + 1), 3.3)
    x = -W / 2 + 168; m.tube([(x + 10, H / 2 + 6, 8), (x + 9, H / 2 + 5, 26), (x + 4, H / 2 + 2, 38), (x, H / 2 - 12, 42), (x, -H / 2 + 14, 42), (x + 4, -H / 2, 38), (x + 9, -H / 2 - 4, 26), (x + 10, -H / 2 - 5, 8)], 4.6, 'INT_ALU', 12)
    for y in (H / 2 + 6, -H / 2 - 5): m.boite(26, 15, 9, 15, NM, x + 10, y, 5, 1.4)
    for x2, y in ((W / 2 - 7, H / 2 - 7), (W / 2 - 7, -H / 2 + 7), (-W / 2 + 7, -H / 2 + 7)): vis(m, x2, y, 2.8, 20, 3)
    plinthes(m, -W / 2 - 20, W / 2 + 20, -H / 2 - 26); return m
def boitier_prises(f):
    """boitier au pied de la cloison droite : dessus en pente, platine micro et casque cote couloir"""
    m = Maille(); w, h, d = 118., 430., 112.; e = lambda x, y, z: (x, y, z); a = 58.             # x : cote avion gauche, y : haut, z : vers l'avant
    prof = coins([(0, -h / 2), (d, -h / 2), (d, h / 2 - a), (0, h / 2)], 7, 3); m.anneaux([[(-w / 2 + 3, p[1], p[0]) for p in rentre(prof, 3)], [(-w / 2, p[1], p[0]) for p in prof], [(w / 2, p[1], p[0]) for p in prof], [(w / 2 + 3, p[1], p[0]) for p in rentre(prof, 3)]], NM); I = list(range(len(m.v) - len(prof), len(m.v))); m.face(I, NM); m.face(list(range(len(prof)))[::-1], NM)
    k = Maille(); W, H = 52., 196.; r = f.place(W, H, genre='plaque', fond='#55585c'); T = lambda *q, **z: r.texte(*q, emi=0, **z); k.plaque(rr(W, H, 2.5, 3), [cercle(6.5, 20, 0, -44), cercle(6.5, 20, 0, -76)], -2, 2.2, f.nom, r, tranche='INT_GRIS_POSTE', biseau=.5, paroi='INT_NOIR')
    T(0, 80, 'PUSH TO TALK', 3.8); T(-14, 62, 'ON', 3.4); T(0, 40, 'HEADSET VOL', 3.8); T(-17, 6, 'MIN', 3.2); T(17, 6, 'MAX', 3.2); T(0, -22, 'HEADSET', 3.8); T(-17, -44, 'MIC', 3.6); T(-17, -76, 'PHONE', 3.4)
    for y in (48, -14): r.trait([(-22, y), (22, y)], .5, emi=0)
    canon(k, 0, 62, 5, 4.5, 2.2); k.ajoute(levier(15, 1.6, 2.7), Matrix.Translation((0, 62, 5)) @ Matrix.Rotation(radians(-18), 4, 'X')); k.ajoute(bouton_rond(10.5, 15, dents=12), Matrix.Translation((0, 20, 1.8)))
    for y in (-44, -76): k.tour([(9, 2.2), (9, 3.4), (8.3, 4), (6.4, 4), (6, 3), (6, -3)], 'INT_METAL', 24, 0, y); k.face(k.pts([(q[0], q[1], -2) for q in cercle(6.4, 16, 0, y)]), 'INT_NOIR'); k.tour([(2, -2), (2, .5), (0, .8)], 'INT_METAL', 10, 0, y)
    for x in (-21, 21):
        for y in (-92, 92): vis(k, x, y, 2.4, 25 + y, 2.2)
    m.ajoute(k, Matrix.Translation((w / 2 + 3, -36, 56)) @ Matrix(((0, 0, 1, 0), (0, 1, 0, 0), (-1, 0, 0, 0), (0, 0, 0, 1)))); return m
def lampe():
    """lampe torche noire debout dans son support (B_06)"""
    m = Maille(); k = Maille(); k.tour([(15, -112), (17.5, -110), (17.5, -96), (16, -93), (16, 28, 1), (16, 34), (18, 40), (24.5, 58), (25.5, 62, 1), (25.5, 84, 1), (24.5, 88), (22.5, 90), (21.5, 88), (21, 80), (0, 79)], 'INT_BOUTON', 48, dents=24, creux=.7); k.tour([(15, -112), (0, -112)][::-1], 'INT_BOUTON', 20); 
    q = Maille(); q.boite(11, 24, 14, 19, COQUE, 0, 10, 4, 1.5); k.ajoute(q, Matrix.Rotation(-pi / 2, 4, 'X') @ Matrix.Identity(4)); m.ajoute(k, Matrix.Translation((0, 0, 40)) @ Matrix.Rotation(-pi / 2, 4, 'X'))
    m.boite(56, 214, 0, 9, COQUE, 0, -6, 6, 2.5)
    for y, a in ((-86, 20), (22, 18.6)):                                   # colliers a ressort
        P = [(a * sin(t), a * cos(t)) for t in (radians(-140 + 280 * i / 16) for i in range(17))]; Q = [(p[0] * 1.13, p[1] * 1.13) for p in P]; h = 9
        I = m.anneaux([[(p[0], y - h, 40 - p[1]) for p in P + Q[::-1]], [(p[0], y + h, 40 - p[1]) for p in P + Q[::-1]]], COQUE); n = len(P)
        for l, s in ((I[0], 1), (I[1], -1)):
            for i in range(n - 1): m.face([l[i], l[i + 1], l[2 * n - 2 - i], l[2 * n - 1 - i]][::s], COQUE)
    m.boite(60, 15, 8, 30, COQUE, 0, -118, 4, 2); vis(m, 0, 92, 3.2, 40, 9); return m
def cloison():
    f = Feuille('PL_PLANCHE_G_DISJ', 4096, 2048, 4.9); g = Feuille('PL_PLANCHE_G_PRISES', 512, 1024, 5.1); f.cal = {}; f.pg = f.place(404, 300, fond='#5d6064'); f.pd = f.place(404, 300, fond='#484c51'); o = D.objects['DISJONCTEURS_POSTE']; coll = o.users_collection[0].name; o.location = (0, 0, 0)
    for nom, m, y, z in (('DISJONCTEURS_POSTE', panneau_gauche(f), .586, .176), ('DISJONCTEURS_POSTE_D', panneau_droit(f), -.586, .176), ('BOITIER_PRISES_POSTE', boitier_prises(g), -.690, -.33), ('LAMPE_POSTE', lampe(), .905, .15)):
        q = poser(nom, m, Cadre((MUR, y, z), axes=VERS_AV), coll=coll); q.rotation_mode = 'QUATERNION'; q.rotation_quaternion = (1, 0, 0, 0); q.scale = (1, 1, 1); q.data.calc_loop_triangles(); print('TRIANGLES', nom, len(q.data.loop_triangles))
    f.ecrit(); g.ecrit()
def tout(): sieges(); cloison()
