"""Volets sur rails : les carénages sous l'aile restent fixes, les volets glissent dessus, poussés par des vérins qui s'allongent.
Avant : l'arrière du carénage (RAIL_VOLET_*) partait avec le volet. Maintenant RAIL_FIXE_* porte tout le carénage ; son dessus suit l'enveloppe basse du volet balayé de 0 à 100 %, avec une rainure où court la ferrure (RAIL_VOLET_*, seule pièce qui part avec le volet).
VERIN_VOLET_* : tige chromée, CORPS_VERIN_VOLET_* : corps articulé au fond du carénage ; arguments 9 (droite) et 10 (gauche), ceux des volets."""
import bpy, math, re, bmesh
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
import exterieur_outils as X
from exterieur_outils import Piece, pose, lieu
V = Vector; O = bpy.data.objects; PAS = [i / 20 for i in range(21)]; ARG = {'G': 10, 'D': 9}
B, M, C, N, P_ = 'GE_BLANC', 'GE_METAL_BRUT', 'GE_CHROME', 'GE_NOIR', 'GE_PUITS'
STATIONS = {1: ('VOLET_G1', 1.64), 2: ('VOLET_G2', 1.13), 3: ('VOLET_G2', .88)}      # volet porteur, corde du volet au droit du rail
JEU = .006
ECHANCRURE = False     # True : les joues du carénage sont abaissées pour voir la tige chromée de côté (carénage moins lisse)

class Source:
    """carénage d'origine, au repos : forme et image"""
    def __init__(s, k):
        s.f = []; s.bvh = []; me_ = []
        for n in (f'RAIL_FIXE_G{k}', f'RAIL_VOLET_G{k}'):
            o = O[n]; W = pose(o, {}); me = o.data; u = me.uv_layers[0].data; co = [W @ v.co for v in me.vertices]
            F = [([co[v] for v in p.vertices], [u[i].uv.copy() for i in p.loop_indices]) for p in me.polygons]; c = [q for f in F for q in f[0]]; i = 0; idx = []
            for f in F: idx.append(tuple(range(i, i + len(f[0])))); i += len(f[0])
            s.f.append(F); s.bvh.append(BVHTree.FromPolygons(c, idx)); me_.append(co)
        a, b = me_; s.nez = max(p.x for p in a); s.joint = max(p.x for p in b); s.bout = min(p.x for p in b); s.y = sum((min(q) + max(q)) / 2 for q in ([p.y for p in a], [p.y for p in b])) / 2
        s.rx = sorted({round(p.x, 3) for p in a if p.x > s.joint + .01}, reverse=True)
    def coupe(s, x, n):
        """n + 1 points de la section x, du dessus vers le dessous et retour, avec leur image"""
        x = min(s.nez - .004, max(s.bout + .004, x)); k = 0 if x > s.joint + .0005 else 1; x = max(x, s.joint + .002) if not k else min(x, s.joint - .002); T = s.bvh[k]; F = s.f[k]
        h = T.ray_cast(V((x, s.y + 1.7e-4, 5)), V((0, 0, -1))); b = T.ray_cast(V((x, s.y + 1.7e-4, -5)), V((0, 0, 1))); zt, zb = h[0].z, b[0].z; c = V((x, s.y, (zt + zb) / 2)); r = []
        for i in range(n + 1):
            a = math.pi / 2 - .02 - (2 * math.pi - .04) * i / n; d = V((0, math.cos(a), math.sin(a))); q = next(h for e in (0, 4e-4, -4e-4, 1.5e-3, -1.5e-3, 4e-3) for h in (T.ray_cast(c + V((e, 1.3e-4 + e / 3, 0)) + d * 2, -d, 2.2),) if h[0]); p = q[0]; P, U = F[q[2]]; w = poly_3d_calc(P, p); r.append((p, sum((t * e for t, e in zip(w, U)), V((0, 0))), q[2], k))
        return zb, zt, r
    def image(s, k, i, p):
        P, U = s.f[k][i]; w = poly_3d_calc(P, p); return sum((t * e for t, e in zip(w, U)), V((0, 0)))

def station(k, simple, L):
    nom, corde = STATIONS[k]; e = corde / 1.64; S = Source(k); vol = O[nom]; A0 = pose(vol, {}); arg = ARG['G']; T = [pose(vol, {arg: t}) @ A0.inverted() for t in PAS]; me = vol.data
    co = [A0 @ v.co for v in me.vertices]; fa = [tuple(p.vertices) for p in me.polygons]; bas0 = BVHTree.FromPolygons(co, fa); arb = [BVHTree.FromPolygons([t @ p for p in co], fa) for t in T]
    def env(x, y):
        """point le plus bas du volet, toutes positions, à la verticale de (x, y)"""
        z = [h[0].z for a in arb for dx in (-.07, -.045, -.02, 0, .02, .045, .07) for h in (a.ray_cast(V((x + dx, y, -4)), V((0, 0, 1))),) if h[0]]; return min(z) if z else 9.
    def dessous(x, y): return bas0.ray_cast(V((x, y, -4)), V((0, 0, 1)))[0].z
    xj, y0 = S.joint, S.y
    c_0 = V((xj - .25 * e, y0, dessous(xj - .25 * e, y0))); dv = T[-1] @ c_0 - c_0; mp = dv.y / dv.x; uy = V((-mp, 1, 0)).normalized()     # la ferrure est dans le sens de la course (le volet recule de biais)
    Y = lambda x: y0 + mp * (x - (xj - .30 * e))
    # ---- ferrure du volet et trajectoires
    zf = lambda x: dessous(x, Y(x)); pt = lambda x, dz=0: V((x, Y(x), zf(x) + dz))
    rec = .47
    while True:                                                                 # galet arrière : le plus loin possible, mais sa piste reste toujours sous le volet
        Pa = pt(xj - rec * e, -.088 * e)
        if rec < .17 or all((t @ Pa).z + .026 * e < env((t @ Pa).x, (t @ Pa).y) for t in T): break
        rec -= .01
    x1, x2 = xj - .055 * e, xj - (rec + .14) * e; Pf = pt(xj - .10 * e, -.046 * e); Ey = V((xj - .015 * e, Y(xj - .015 * e), zf(x1) - .052 * e))
    if bas0.ray_cast(V((x2, Y(x2), -4)), V((0, 0, 1)))[0] is None: raise ValueError('ferrure hors du volet')
    peau = O[f'RAIL_FIXE_G{k}'].data.materials[0].name; X.TAILLE[peau] = 15.5; q = Piece(); ep = .0065 * e; a, b = pt(x1), pt(x2); d = (b - a).normalized(); nb = d.cross(uy); nb = nb if nb.z < 0 else -nb; R = Matrix((d, uy, d.cross(uy))).transposed().to_4x4(); sg = 1 if d.cross(uy).z < 0 else -1; R2 = Matrix((d, d.cross(uy), -uy)).transposed().to_4x4()
    q.boite(Matrix.Translation((a + b) / 2 + nb * .003 * e) @ R, ((b - a).length, .064 * e, .009 * e), peau, .002 * e)
    def pl(p): v = p - a; return (v.dot(d), v.dot(R.to_3x3().col[2]))
    def rond(c, r, a0, a1, n=6): return [(c[0] + r * math.cos(a0 + (a1 - a0) * i / n), c[1] + r * math.sin(a0 + (a1 - a0) * i / n)) for i in range(n + 1)]
    f, r_, y_ = pl(Pf), pl(Pa), pl(Ey); r = .024 * e; lg = (b - a).length; g = sg
    ct = [(.03 * e, g * .002)] + [(y_[0] - .010 * e, y_[1] - g * .020 * e), (y_[0] - .022 * e, y_[1]), (y_[0] - .012 * e, y_[1] + g * .020 * e), (y_[0] + .012 * e, y_[1] + g * .020 * e)] + [(f[0] + .02 * e, f[1] + g * .013 * e), (r_[0] - .02 * e, r_[1] + g * .012 * e), (r_[0], r_[1] + g * .016 * e), (r_[0] + .02 * e, r_[1] + g * .010 * e), (r_[0] + .026 * e, r_[1] - g * .002 * e)] + [(r_[0] + .05 * e, g * .030 * e), (lg - .02 * e, g * .010 * e), (lg - .02 * e, g * .002)]
    trous = [] if simple else [[(cx + rx * e * math.cos(2 * math.pi * i / 12), g * cy * e + ry * e * math.sin(2 * math.pi * i / 12)) for i in range(12)] for cx, cy, rx, ry in ((r_[0] - .075 * e, .036, .024, .014), (r_[0] + .002 * e, .038, .016, .014))]
    for s in (1, -1): q.plaque(ct, ep, Matrix.Translation(a + uy * s * .0165 * e) @ R2, B, trous, .0012 * e)
    if not simple:
        for p, rr in ((Pf, .016), (Pa, .019)): q.cyl(p - uy * .030 * e, p + uy * .030 * e, .0085 * e, M, 8); [q.cyl(p + uy * s * .0215 * e, p + uy * s * .0315 * e, rr * e, M, 14, .002 * e) for s in (1, -1)]; [q.ecrou(p + uy * s * .0312 * e, uy * s, .0080 * e, bout=False) for s in (1, -1)]
        q.cyl(Ey - uy * .024 * e, Ey + uy * .024 * e, .0075 * e, M, 10); [q.boulon(Ey + uy * s * .0205 * e, uy * s, .0095 * e) for s in (1, -1)]
        for t in (.12, .50, .88): [q.boulon(a + d * lg * t + nb * .0072 * e + uy * s * .0285 * e, nb, .0058 * e) for s in (1, -1)]
        q.boite(Matrix.Translation(a + d * lg * .42 + nb * .02 * e) @ R, (.012 * e, .034 * e, .030 * e), B, .002 * e)
    im = S.coupe(xj - .3 * e, 24)[2][4][1]; ip = q.mat(peau)
    for fc in q.b.faces:
        if fc.material_index == ip: c0 = fc.loops[0][q.l].uv.copy(); c1 = fc.calc_center_median(); [setattr(lo[q.l], 'uv', im + (lo[q.l].uv - c0)) for lo in fc.loops]
    ferrure = q; pts = [v.co.copy() for v in q.b.verts]
    # ---- vérin : la tige suit l'œil de la ferrure, le corps est dans le carénage, sur la droite moyenne
    Eyes = [t @ Ey for t in T]; course = (Eyes[0] - Eyes[-1]).length; lc = course + .075 * e; m_ = (Eyes[0] - Eyes[-1]).normalized(); pied = Eyes[0] + V((m_.x, m_.y, 0)).normalized() * (lc + .03 * e) - V((0, 0, .026 * e)); lt = (pied - Eyes[0]).length
    def tige(i): d = (pied - Eyes[i]).normalized(); return Matrix.Translation(Eyes[i]) @ X.base(d, uy).to_4x4()
    def corps(i): d = (Eyes[i] - pied).normalized(); return Matrix.Translation(pied) @ X.base(d, uy).to_4x4()
    ln = lt - .028 * e                                                          # longueur du corps, du pied au nez
    # ---- place à laisser dans la rainure : tout ce qui bouge, à toutes les positions
    libre = []                                                                  # (x, y, z) balayés
    for t in T: libre += [t @ p for p in pts]
    for E in Eyes:
        for i in range(9): m = E.lerp(pied, i / 8); libre += [m + uy * s * .010 * e + V((0, 0, -.010 * e)) for s in (1, -1)]
        for i in range(9): m = pied + (E - pied).normalized() * ln * i / 8; libre += [m + uy * s * .023 * e + V((0, 0, -.023 * e)) for s in (1, -1)]
    xs = [p.x for p in libre]; ent = pied.x + .045 * e; fin = min(p.x for p in libre if p.z < env(p.x, p.y) - JEU - .012) - .060 * e; my = sum(p.y for p in libre) / len(libre); mx = sum(xs) / len(xs)
    pte = sum((p.x - mx) * (p.y - my) for p in libre) / sum((p.x - mx) ** 2 for p in libre); ys = lambda x: my + pte * (x - mx); ecart = [p.y - ys(p.x) for p in libre]; my += (max(ecart) + min(ecart)) / 2; ecart = [p.y - ys(p.x) for p in libre]; hw = max(ecart) + .014 * e
    def fond(x): z = [p.z for p in libre if abs(p.x - x) < .05 * e]; return (min(z) if z else 0) - .017 * e
    def creneau(x):
        # échancrure des joues : la tige chromée se voit de côté quand elle s'allonge
        a_, b_ = xj - .07 * e, Eyes[-1].x + .03 * e; m = .07 * e; w = min(1, max(0, (a_ - x) / m + 1), max(0, (x - b_) / m + 1)); w = w * w * (3 - 2 * w)
        if simple or not ECHANCRURE or w <= 0: return 9
        E = Eyes[-1]; return pied.z + (E.z - pied.z) * (x - pied.x) / (E.x - pied.x) - .004 * e + (1 - w) * .10 * e
    # ---- profil du carénage : dessous creusé en douceur pour loger la rainure
    xt = min(xj - .54 * corde, fin - .10 * e); xo = S.rx[2]; zj = S.coupe(xo, 24)[0]; zt = env(xt, y0) - .016 * e; zc = zj; Xs = [ent - (ent - fin) * i / 20 for i in range(21)]
    def bez(x, zc):
        # courbe de second degré : tangente au dessous d'origine au joint, remonte à peine vers la pointe
        u_ = max(0, min(1, (xo - x) / (xo - xt))); return (1 - u_) ** 2 * zj + 2 * u_ * (1 - u_) * zc + u_ * u_ * zt
    def elarg(x, w):
        # le carénage s'évase juste ce qu'il faut pour garder une joue de chaque côté de la rainure
        if simple or x > ent + .1: return 1
        k_ = 1 if x >= fin else max(0, 1 - (fin - x) / max(1e-3, fin - xt)) ** .7
        k_ *= max(0, min(1, (ent + .1 - x) / .1)); return 1 + k_ * max(0, (hw + .010 * e + abs(ys(x) - y0)) / w - 1)
    arr = {}
    for x in Xs:                                                                # rondeur du dessous au bord de la rainure
        s_ = (xj - x) / (xj - xt); zb, zh, Q = S.coupe(x if x >= xj else xj - s_ ** .9 * (xj - S.bout - .003), 24); w = max(abs(p.y - y0) for p, *_ in Q); El = elarg(x, w); h = hw
        arr[x] = max(sorted((abs(y0 + (p.y - y0) * El - ys(x) - c * h), (p.z - zb) / (zh - zb)) for p, *_ in Q[6:19])[0][1] for c in (1, -1))
    def rond_(x, zc): z = bez(x, zc); return z + arr[x] * (min(env(x, y0) - JEU, zf(x1)) - z)
    while any(rond_(x, zc) > fond(x) - .006 * e for x in Xs if x < xo and x > fin + .05 * e) and zc > zj - .7: zc -= .004
    def bas(x): return bez(x, zc)
    nx = [S.nez - .004] + [x for x in S.rx[1:]]; nx += [xj + .02 * e, xj]; nb_ = 9 if simple else 16; nx += [xj + (xt + .003 - xj) * i / nb_ for i in range(1, nb_ + 1)]; na = 16 if simple else 24
    if not simple: nx += [ent + .10, ent + .05, ent + .025] + [xj + i * .03 for i in range(-2, 9) if xj + i * .03 < ent - .02]
    if not simple: nx = [x for x in nx if abs(x - ent) > .004 and abs(x - fin) > .004] + [ent + 1e-4, ent, fin, fin - 1e-4]
    nx = sorted(set(nx), reverse=True); sec = []
    flap = max(p.x for p in co if y0 - .3 < p.y < y0 + .3) + .08
    for x in nx:
        s = (xj - x) / (xj - xt); src = x if x >= xj else xj - s ** .9 * (xj - S.bout - .003); zb, zh, Q = S.coupe(src, na); w = max(abs(p.y - y0) for p, *_ in Q); El = elarg(x, w); Q = [(V((p.x, y0 + (p.y - y0) * El, p.z)), p) + tuple(u) for p, *u in Q]; w *= El; h = min(hw, .45 * w) if not fin - 1e-6 <= x <= ent + 1e-6 else hw; g = not simple and fin - 1e-6 <= x <= ent + 1e-6; yc = y0 if simple else y0 + (ys(min(ent, max(fin, x))) - y0) * max(0, 1 - max(x - ent, fin - x, 0) / .12)
        z0 = bas(x) if x < xo else zb; z1 = zh if x >= xj else max(z0 + .004, min(env(x, y0) - JEU, creneau(x), zh if s < .02 else 9))
        ventre = sorted((p.y, z0 + (p.z - zb) / (zh - zb) * (z1 - z0)) for i, (p, *_) in enumerate(Q) if na * .25 <= i <= na * .75)
        def bas_(y):
            for (a, za), (b, z_b) in zip(ventre, ventre[1:]):
                if a <= y <= b: return za + (z_b - za) * (y - a) / max(1e-6, b - a)
            return max(ventre[0][1], ventre[-1][1])
        ligne = []; dos = sorted((p.y, z0 + (p.z - zb) / (zh - zb) * (z1 - z0)) for i, (p, *_) in enumerate(Q) if i < na * .26 or i > na * .74)
        def haut_(y):
            for (a, za), (b, z_b) in zip(dos, dos[1:]):
                if a <= y <= b: return za + (z_b - za) * (y - a) / max(1e-6, b - a)
            return dos[0][1] if y < dos[0][0] else dos[-1][1]
        for i, (p, p0, uv, face, kk) in enumerate(Q):
            y = p.y; v = (p.z - zb) / (zh - zb); haut = i < na * .22 or i > na * .78
            if haut and not simple: y = max(y, yc + h) if i < na / 2 else min(y, yc - h)
            z = z0 + v * (z1 - z0) if y == p.y else haut_(y)
            if x < flap: z = min(z, env(x, y) - JEU, creneau(x))
            ligne.append((V((x, y, z)), p0, uv, face, kk))
        if not simple:
            zs = [min(haut_(y), min(env(x, y) - JEU, creneau(x)) if x < flap else 9) for y in (yc - h, yc + h)]; zz = [min(max(fond(x), bas_(y) + .005), q_ - .002) for y, q_ in zip((yc - h, yc + h), zs)] if g else zs
            ligne += [(V((x, yc - h, zs[0])),), (V((x, yc - h, zz[0])),), (V((x, yc + h, zz[1])),), (V((x, yc + h, zs[1])),)]
        sec.append(ligne)
    q = Piece(); G = [[q.b.verts.new(p[0]) for p in l] for l in sec]; m = len(sec[0])
    for a_, b_, la, lb in zip(G, G[1:], sec, sec[1:]):
        for i in range(m):
            j = (i + 1) % m; Vs = (a_[i], b_[i], b_[j], a_[j]); D = (la[i], lb[i], lb[j], la[j])
            if X_aire([v.co for v in Vs]) < 2e-8: continue
            if i < na:
                U = []; c0 = D[0]
                for t in D: U.append(t[2] if (t[2] - c0[2]).length < .05 else S.image(c0[4], c0[3], t[1]))
                q.face(Vs, peau, U)
            elif simple: c0 = la[0]; q.face(Vs, peau, [c0[2]] * 4)
            elif i in (na, na + 4): q.face(Vs, peau, [la[na][2]] * 4)
            elif i == na + 2 and not (fin - 1e-6 <= la[0][0].x <= ent + 1e-6 and fin - 1e-6 <= lb[0][0].x <= ent + 1e-6) and abs(la[0][0].x - lb[0][0].x) > 1e-3: q.face(Vs, peau, [la[na][2] + V(((v.co.x - la[0][0].x) / 15.5, (v.co.y - la[0][0].y) / 15.5)) for v in Vs])
            else: q.face(Vs, P_)
    q.face(G[0][:na + 1][::-1], peau, [sec[0][0][2]] * (na + 1)); q.face(G[-1][:na + 1], peau, [sec[-1][0][2]] * (na + 1))
    bmesh.ops.remove_doubles(q.b, verts=q.b.verts[:], dist=2e-5)
    # ---- dans la rainure : rails, corps du vérin, durites
    if not simple:
        def joue(x): return min(min(env(x, ys(x) + c * hw) for c in (1, -1)) - JEU, creneau(x))   # haut des joues
        for g_ in (1, -1): q.tube([V((c.x, ys(c.x) + g_ * (hw - .004 * e), min(c.z - .014 * e, joue(c.x) - .016 * e))) for c in (t @ Pa for t in T[::2])], .0075 * e, M, 5)      # chemin de roulement, fixé aux joues de la rainure
    # largeur utile en contrôle
    infos = dict(k=k, tige_sous_joue=min(env(x, y0) for x in (Eyes[-1].x + .05 * e,)) - Eyes[-1].z, rec=rec, xt=xt, hw=hw, demi=max(abs(p.y - y0) for p, *_ in S.coupe(xj, 24)[2]), creux=zj - min(bas(x) for x in nx if x < xj), course=course, profondeur=max(env(x, y0) - fond(x) for x in Xs if env(x, y0) < 5))
    print('RAIL', {a: round(b, 3) for a, b in infos.items()})
    # ---- tige
    t = Piece()
    if not simple: z = V((0, 0, 1)); t.anneau(-V((.0125 * e, 0, 0)), V((1, 0, 0)), .0078 * e, .0185 * e, .025 * e, M, 18); t.cyl(z * .014 * e, z * .034 * e, .0125 * e, M, 6, .001); t.cyl(z * .032 * e, z * (course + .055 * e), .0125 * e, C, 14)
    c_ = Piece()
    if not simple: z = V((0, 0, 1)); c_.cyl(z * .010 * e, z * ln, .0205 * e, B, 14, .003 * e); c_.cyl(z * (ln - .020 * e), z * (ln + .004 * e), .0230 * e, M, 14); c_.cyl(z * ln * .5, z * (ln * .5 + .016 * e), .0225 * e, M, 14); c_.cyl(V((-.030 * e, 0, 0)), V((.030 * e, 0, 0)), .011 * e, M, 12); c_.boite(Matrix.Translation(z * ln * .72 + V((0, .021 * e, 0))), (.018 * e, .012 * e, .026 * e), M, .001)
    return ferrure, q, t, c_, [(v, tige(i)) for i, v in enumerate(PAS)], [(v, corps(i)) for i, v in enumerate(PAS)]

def X_aire(P): return ((P[1] - P[0]).cross(P[2] - P[0]).length + (P[2] - P[0]).cross(P[3] - P[0]).length) / 2
def changer(o, p, W, nom_peau, L):
    """met la pièce p à la place du maillage de o (même objet, même nom, même parent)"""
    L.append((o.name, p.triangles() - sum(len(f.vertices) - 2 for f in o.data.polygons)))
    n = p.objet('_' + o.name, o.users_collection[0], None, W); o.data = n.data; o.data.name = o.name; O.remove(n)
    for i, m in enumerate(o.data.materials):
        if m.name.startswith('PEAU_AILE'): o.data.materials[i] = bpy.data.materials[nom_peau]

def construire(niveau=''):
    L = []; simple = bool(niveau); S = Matrix.Diagonal((1, -1, 1, 1))
    for k in STATIONS:
        f, r, t, b, kt, kb = station(k, simple, L)
        for c, z in (('D', [p.miroir() for p in (f, r, t, b)]), ('G', [f, r, t, b])):
            ov, of = O[f'RAIL_VOLET_{c}{k}'], O[f'RAIL_FIXE_{c}{k}']; W = pose(ov, {}); changer(of, z[1], pose(of, {}), 'PEAU_AILE_' + c, L); changer(ov, z[0], W, 'PEAU_AILE_' + c, L)
            if simple: continue
            for n, p, cl in ((f'VERIN_VOLET_{c}{k}', z[2], kt), (f'CORPS_VERIN_VOLET_{c}{k}', z[3], kb)): L.append((n, p.triangles())); o = p.objet(n, of.users_collection[0]); X.animer(o, ARG[c], [(v, S @ m @ S if c == 'D' else m) for v, m in cl])
    if not simple: declarer()
    return L
def declarer():
    """les tiges plient avec l'aile et cassent avec leur volet"""
    import aile_souple, degats
    m = aile_souple.AILE.motif; aile_souple.AILE.motif = re.compile(m.pattern.replace('(AILERON|', '(VERIN_VOLET|CORPS_VERIN_VOLET|LOGEMENT_FEU|LAMPE_ECLAT|VERRE_FEU|AILERON|', 1))
    degats.REGLES[:0] = [(re.compile(r'(?:CORPS_)?VERIN_VOLET_([GD])1$'), 'VOLET1'), (re.compile(r'(?:CORPS_)?VERIN_VOLET_([GD])[23]$'), 'VOLET2'), (re.compile(r'(?:LOGEMENT_FEU|LAMPE_ECLAT|VERRE_FEU)_([GD])$'), 'OUT')]
