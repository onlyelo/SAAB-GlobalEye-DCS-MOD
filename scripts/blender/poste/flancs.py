"""Flancs du poste : rebord noir sous les vitres laterales, cuir beige cousu jusqu'a la tablette, tablette gris clair (A02, A10, A11)."""
from .pieces import *
from .planche import W, m3, interp1, stations, doux, lisse, arc_voute, bezier, CL, x_bord, z_bord, coin_lateral
_REBORD = lisse([(10.312, 1.108), (10.6, 1.066), (10.8, 1.032), (11.05, .986), (11.2, .966), (11.3, .956), (11.40, .950), (11.475, .946)], 6)
_VITRE = [(10.25, 1.202), (10.45, 1.180), (10.6, 1.165), (10.8, 1.130), (11.0, 1.092), (11.2, 1.043), (11.4, .990), (11.5, .966)]
_MUR = [(10.2, 1.239), (10.5, 1.203), (10.8, 1.162), (11.0, 1.127), (11.2, 1.079), (11.4, 1.027), (11.5, 1.0), (11.7, .93)]       # paroi a z = .24
OURLET = [(0, -1.5), (0, 1.6), (.5, 3.2), (1.7, 4.3), (3.4, 4.7), (5.6, 4.6)]                    # bourrelet : (retrait du bord, hauteur au-dessus du panneau)
def rebord():
    m = Maille(); c = Maille()
    for s in (1, -1):
        X = stations(10.314, 11.48, 60); R, Q = [], []
        for x in X:
            f, v, w = interp1(x, _REBORD), interp1(x, _VITRE) + .02, interp1(x, _MUR); r = .011; zt = .384; k = doux(x, 11.30, 11.48); w = w - .010
            f2 = min(f + .040, w - .030); P = [(f2 + .018, .294), (f2 + .006, .294), (f2, .300)] + [(f + (r - r * sin(a)), zt - r + r * cos(a) * 1) for a in (radians(q) for q in range(100, -1, -20))]
            P += [(f + .030, zt + .0004), (max(v, f + .04), zt + .0004)]; R.append([m3(x, s * y, z) for y, z in P])
            p = [(w - .004, .0165), (w - .008, .030), (w - .010, .055), (w - .012, .110), (w - .018, .170), (w - .030, .225), ((w - .030 + f2 + .012) / 2, .262), (f2 + .012, .290), (f2 + .010, .2965)]; Q.append([m3(x, s * y, z) for y, z in p])
        # coin : du flanc au panneau lateral et a la voute
        B = [(p[1], p) for p in Q[-1]]; C = CL(s); K = []
        # le cuir se termine par un bourrelet roule pose sur le panneau : son bord suit exactement la decoupe du panneau (planche.coin_lateral), rien ne se traverse
        for j in range(41):
            b = -104 + 254 * j / 40; a = coin_lateral(b); k = 1 - doux(b, 126, 149); q = C.p(-s * a, b, 1); K.append((q.z, [C.p(-s * (a + u * k + i * .12), b, 1 - k + z * k) for i, (u, z) in enumerate(OURLET)]))
        for j in range(1, 15): q = bezier(arc_voute(s, 1), j / 14); K.append((.266 + .0305 * j / 14, [q + C.v(-s * i * .12, 0, 0) for i in range(len(OURLET))]))
        G = []
        for z, L in K:
            h = (z - .3) * 1000; g = [interp1(h, [(b0, p[i]) for b0, p in B]) for i in range(3)]; q = m3(*L[-1]); G.append([tuple(g[i] + (q[i] - g[i]) * u for i in range(3)) for u in (v / 8 for v in range(9))] + [m3(*p) for p in L[-2::-1]])
        H = []                                                            # fond noir entre le cuir et le dessous de la casquette
        for u, q in enumerate(G[-1][:9]): y = .952 - .077 * u / 8; h = m3(x_bord(y) + .019, s * y, z_bord(y) - .010); H.append([tuple(q[i] + (h[i] - q[i]) * v / 3 for i in range(3)) for v in range(4)])
        H = [[l[v] for l in H] for v in range(4)]; m.anneaux(H if s > 0 else [l[::-1] for l in H], 'INT_PARE_SOLEIL', ferme=False)
        c.anneaux(G if s > 0 else [l[::-1] for l in G], 'INT_CUIR_BEIGE', ferme=False)
        if s > 0: R.reverse(); Q.reverse()                               # sens de parcours : de gauche a droite vu depuis le siege
        A = lambda R: [[r[j] for r in R] for j in range(len(R[0]))]
        m.anneaux([l[::-1] for l in A(R)], 'INT_PARE_SOLEIL', ferme=False); c.anneaux([l[::-1] for l in A(Q)], 'INT_CUIR_BEIGE', ferme=False)
        for k in (0, -1):                                                # bouts
            q = m.pts(R[k]); m.face(q, 'INT_PARE_SOLEIL'); m.face(m.pts(R[k])[::-1], 'INT_PARE_SOLEIL')
        for j, dz in ((5, 0), (5, 3.2)): c.tube([(q[j][0], q[j][1] + dz, q[j][2]) for q in Q], .5, 'INT_CUIR', 5, False)
    poser('REBORD_VITRE_G', m, W); o = D.objects['REBORD_VITRE_G']; o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0); oter('REBORD_VITRE_D'); poser('FLANCS_CUIR', c, W)
def tablettes():
    """dessous de planche : meme forme, nouvelles matieres (les consoles laterales sont faites par consoles.py)"""
    for n in ('DESSOUS_PLANCHE',):
        o = D.objects.get(n)
        if not o: continue
        for i, a in enumerate(o.data.materials):
            b = {'INT_PAROI_POSTE': 'INT_CUIR_BEIGE', 'INT_PANNEAU': 'INT_GRIS_FONCE'}.get(a.name if a else '')
            if b: o.data.materials[i] = matiere(b)
def sans_liseuses():
    """Luke : plus de veilleuses a col de cygne sur le rebord des vitres ; les lampes LUM_LISEUSE et les boutons READING LIGHT du plafond restent"""
    for n in ('LISEUSE_G', 'LISEUSE_D'): oter(n)
def tout(): rebord(); tablettes(); sans_liseuses()
