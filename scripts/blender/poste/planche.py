"""Planche avant : casquette, levre de cuir, structure des ecrans, colonnes secours et train, panneaux lateraux. Places relevees sur A02, A03, A16, B03, B07, B10, B18, C04."""
from .pieces import *
from .bandeau import CB, H as HB, basculeur, finir, lisse, cadre_aile
from . import bandeau as B
W = Cadre((11.9, 0, .3), axes=((0, -1, 0), (0, 0, 1), (-1, 0, 0)))      # x a droite, y en haut, z vers le pilote, en mm
def m3(x, y, z): return (-y * 1000, (z - .3) * 1000, (11.9 - x) * 1000)  # point de l'avion -> repere W
CE = Cadre((11.93325, 0, .11115), 10)                                    # plan des trois grands ecrans
def CL(s): c = Cadre((11.815, s * .815, .115), 10, s * 37); c.o = c.o + c.n * .02; return c     # panneaux lateraux
def interp1(x, P):
    if x <= P[0][0]: return P[0][1]
    for (a, p), (b, q) in zip(P, P[1:]):
        if x <= b: t = (x - a) / (b - a); t = t * t * (3 - 2 * t) if len(P) < 4 else t; return p + (q - p) * t
    return P[-1][1]
def doux(x, a, b): t = max(0., min(1., (x - a) / (b - a))); return t * t * (3 - 2 * t)

# ------------------------------------------------------------------ casquette, cuir, voutes
Y1 = B.L / 2000 + B.LR / 1000                                             # debut de l'aile
def x_plaque(y): return 11.862 - max(0., abs(y) - Y1) * math.tan(radians(B.LACET_AILE))
_BORD = lisse([(-.05, 11.835), (.10, 11.835), (.25, 11.835), (.36, 11.8345), (.47, 11.817), (.609, 11.791), (.70, 11.722), (.80, 11.632), (.90, 11.533), (.958, 11.473), (1.0, 11.462), (1.05, 11.46)], 6)
_ARRIERE = [(0, 12.735), (.08, 12.73), (.16, 12.708), (.24, 12.671), (.32, 12.621), (.40, 12.556), (.48, 12.474), (.56, 12.374), (.64, 12.253), (.72, 12.101), (.76, 12.006), (.80, 11.899), (.84, 11.80), (.88, 11.70), (.92, 11.66), (.96, 11.625), (1.05, 11.60)]   # joint des vitres au ras de la casquette (mesure par lancer de rayons)
def x_bord(y): return interp1(abs(y), _BORD)
_ZB = lisse([(-.05, .396), (.10, .396), (.25, .3955), (.32, .393), (.3725, .388), (.4505, .371), (.51, .354), (.57, .340), (.64, .332), (.75, .327), (.90, .325), (1.05, .325)], 6)      # le bourrelet descend vers les vitres (image de Luke)
def z_bord(y): return interp1(abs(y), _ZB)
def stations(a, b, n): return [a + (b - a) * i / n for i in range(n + 1)]
def bezier(q, u): return ((1 - u) ** 3) * q[0] + 3 * u * (1 - u) ** 2 * q[1] + 3 * u * u * (1 - u) * q[2] + u ** 3 * q[3]
def arc_voute(s, t):
    """du haut du panneau lateral (t = 0 : cote ecrans, 1 : cote vitre) au dessous de la casquette"""
    c = CL(s); J = joint(c, s, 150); a = c.p(J * (1 - t) - s * 112 * t, 150, 1); y = .600 + .275 * t; x, z = x_bord(y), z_bord(y); k = doux(t, .55, 1)      # t = 1 : on reste devant la paroi
    return [a, a + Vector((-.012 - .006 * k, -s * .022 * k, .045 - .012 * k)), Vector((x + .075 - .035 * k, s * y, z - .020)), Vector((x + .020, s * y, z - .0115))]
def bosse(y): return doux(abs(y), .33, .5)
def casquette():
    o = D.objects['CASQUETTE_POSTE']; ar = lambda y: interp1(abs(y), _ARRIERE) + .015
    m = Maille(); S = stations(1.0, -1.0, 160); L = []
    def pts(y):
        x, z, r = x_bord(y), z_bord(y), .012; P = [(x + .062, z - r + .004), (x + .034, z - r), (x + .015, z - r)]
        P += [(x + r - r * sin(a) * 1.0, z - r * cos(a)) for a in (radians(q) for q in range(15, 166, 15))]
        P += [(x + .015, z + r), (x + .0262, z + r + .0002), (x + .0274, z + r - .0011), (x + .0286, z + r + .0002), (x + .045, z + r - .0004), (x + .075, z + r - .004 + .004 * bosse(y))]; z1 = z + r - .004 + .004 * bosse(y)
        b = max(ar(y), x + .125); return P + [(x + .075 + (b - x - .075) * q, z1 + (.3885 - z1) * doux(q, 0, .85)) for q in (.08, .2, .35, .5, .65, .8, 1)]
    P = [pts(y) for y in S]
    for k in range(len(P[0])): L.append([m3(p[k][0], y, p[k][1]) for y, p in zip(S, P)])
    m.anneaux(L, 'INT_PARE_SOLEIL', ferme=False)
    for i, sens in ((0, 1), (-1, -1)):                                   # bouts fermes
        q = m.pts([L[k][i] for k in range(len(L))]); m.face(q[::-1] if sens > 0 else q, 'INT_PARE_SOLEIL')
    # levre de cuir beige sous le bandeau, fond noir derriere les ailes, voute noire jusqu'aux ecrans
    F = .592; S = stations(F, -F, 128); L = []; MT = []; BA = sorted((-x / 1000 * cos(radians(B.LACET_AILE)) + Y1, y / 1000) for x, y in lisse(B.AILE[8:]))      # bas de la feuille : (y avion, hauteur)
    def bas(y):
        a = abs(y); zl = CB.o.z + (interp1(a, BA) if a > Y1 else -B.H / 2000) * .978 + .001; x = x_plaque(y) + (zl - CB.o.z) * .2126; k = max(.01, 1 - doux(a, .50, .580)); zb = z_bord(y) - .012; e = .0052 * k; c = (x + .0095, zl - e)
        u = doux(a, .54, F); P = [(11.985, .2572, 0), (11.955, .2585, 0), (11.915, .2615 + .02 * u, 0), (x + .030, zl - 2 * e + .001, 0), (x + .020, zl - 2 * e, 1)]
        P += [(c[0] - .0135 * sin(g) * k, c[1] - e * cos(g), 1) for g in (radians(q) for q in range(0, 181, 20))]
        return P + [(x + .016, zl + .001, 0), (x + .022, min(zl + .03, zb + .006), 0), (max(x + .030, x_bord(y) + .031), max(zb + .002, zl + .004), 0)]
    P = [bas(y) for y in S]
    for k in range(len(P[0])): L.append([m3(p[k][0], y, p[k][1]) for y, p in zip(S, P)]); MT.append('INT_CUIR_BEIGE' if P[0][k][2] else 'INT_NOIR')
    m.anneaux(L, None, ferme=False, mats=[a if a == b else 'INT_NOIR' for a, b in zip(MT, MT[1:])])
    for s in (1, -1):                                                    # lisere de cuir : du dessous de l'aile au haut du panneau lateral
        c = CL(s); a = c.p(joint(c, s, 150), 150, 1); m.tube([m3(*p) for p in ((11.950, s * .44, .2635), (11.950, s * .50, .2635), (11.950, s * .555, .2635), (11.949, s * (abs(a.y) - .012), .2635), (a.x + .002, a.y, a.z + .002), (a.x - .02, a.y + s * .03, a.z + .001))], 5.6, 'INT_CUIR_BEIGE', 16)
    poser('CASQUETTE_POSTE', m, W); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0); o.scale = (1, 1, 1)
    # voutes de cuir au-dessus des panneaux lateraux
    m = Maille()
    for s in (1, -1):
        c = CL(s); n = 40; R = []
        for i in range(n + 1):
            q = arc_voute(s, i / n)
            R.append([m3(*bezier(q, j / 14)) for j in range(15)])
        if s < 0: R.reverse()
        m.anneaux([[r[j] for r in R] for j in range(15)], 'INT_CUIR_BEIGE', ferme=False)
        # couture double le long du haut
        for u in (12, 13): m.tube([(r[u][0], r[u][1] - .3, r[u][2] + .3) for r in R], .35, 'INT_CUIR', 5, False)
    poser('VOUTE_CUIR', m, W)

# ------------------------------------------------------------------ structure
def joint(c, s, y):
    """abscisse, dans le panneau lateral, ou il coupe le plan des ecrans"""
    a, d = c.p(0, y, 0), c.d; return (CE.o + CE.n * .002 - a).dot(CE.n) / d.dot(CE.n) * 1000
YH, YB = 150., -142.
XC = 219.                                                                 # axe des deux colonnes
def structure():
    retire_ilots('PLANCHE_BORD', lambda a, b: (a.z + b.z) / 2 > -.06 or a.z > -.07)
    m = Maille(); jx = lambda s, y: CE.local(CL(s).p(joint(CL(s), s, y), y, 0))[0]
    cote = [(jx(-1, y) - .6, CE.local(CL(-1).p(joint(CL(-1), -1, y), y))[1]) for y in stations(-158, 158, 8)]; g = [(-x, y) for x, y in cote][::-1]
    def coupe(P, y):                                                      # arrete le bord exactement a y
        P = sorted(P, key=lambda p: p[1]); return interp1(y, [(p[1], p[0]) for p in P] + [(1e6, 0)])
    k = [(coupe(cote, y), y) for y in stations(YB, YH, 6)]; contour = k + [(-x, y) for x, y in k][::-1]
    T = [rr(300, 223, 2, 3, x, 0) for x in (-438, 0, 438)] + [rr(93, 286, 2.5, 4, s * XC, 4) for s in (-1, 1)]
    m.plaque(contour, T, -14, 2, 'INT_GRIS_POSTE', tranche='INT_GRIS_POSTE', biseau=.6, paroi='INT_NOIR')
    for x in (-438, 0, 438):                                              # cadres des ecrans : epais, bords ronds, biseau vers la dalle
        c = rr(337, 269, 8, 6, x, -4.5); q = rr(307, 230, 2.2, 6, x, 0)
        m.anneaux([(rentre(c, -.8), 1.9), (rentre(c, -.8), 2.05), (c, 2.05), (c, 6.2), (rentre(c, .5), 7.2), (rentre(c, 1.6), 7.8), (rentre(c, 2.6), 8)], None, mats=['INT_NOIR', 'INT_NOIR'] + ['INT_GRIS_POSTE'] * 4)
        a = rentre(c, 2.6); e = rentre(q, -2.6); m.anneaux([(a, 8), (e, 8), (rentre(q, -1.9), 7.7), (rentre(q, -.9), 6.4), (q, 4.6), (q, .5)], None, mats=['INT_GRIS_POSTE'] * 4 + ['INT_NOIR'])
        m.boite(26, 11, 7.6, 8.5, 'INT_GRIS_POSTE', x - 62, -127, .8, .25); m.boite(108, 10, 7.6, 8.35, 'INT_GRIS_POSTE', x + 18, -127, .8, .2)
        for u in (-66, -58): m.anneaux([(cercle(1, 12, x + u, -127), 8.52), (cercle(.05, 12, x + u, -127), 8.52)], 'INT_NOIR')
    for s in (-1, 1): I = m.anneaux([(rr(94, 288, 2, 3, s * XC, 4), -13), (rr(94, 288, 2, 3, s * XC, 4), -12)], 'INT_NOIR'); m.bouche(I[-1], 'INT_NOIR')
    poser('STRUCTURE_ECRANS', m, CE)
    # bourrelet de cuir au bas de la planche, de la jonction au pylone
    m = Maille()
    for s in (1, -1):
        c = CL(s); P = [c.p(s * -205, -146, 2), c.p(s * -60, -146, 2), c.p(joint(c, s, -146) - s * 26, -146, 2)] + [CE.p(-s * x, YB, 3) for x in (600, 500, 400, 300, 205)]; Q = []
        for a, b in zip(P, P[1:]): Q += [a.lerp(b, i / 6) for i in range(6)]
        Q.append(P[-1])
        for _ in range(3): Q = [Q[0]] + [(Q[i - 1] + 2 * Q[i] + Q[i + 1]) / 4 for i in range(1, len(Q) - 1)] + [Q[-1]]
        R = []
        for i, p in enumerate(Q):
            t = (Q[min(i + 1, len(Q) - 1)] - Q[max(i - 1, 0)]).normalized(); n = Vector((t.y, -t.x, 0)).normalized(); n = n if n.x < 0 else -n
            R.append([m3(*(p + n * u + Vector((0, 0, w)))) for u, w in ((-.02, -.0205), (0, -.0205), (.0065, -.0185), (.0105, -.0135), (.0115, -.0085), (.0095, -.0035), (.005, -.0004), (-.002, .0004), (-.012, .0004))])
        if s < 0: R.reverse()
        m.anneaux([[r[j] for r in R] for j in range(9)], 'INT_CUIR_BEIGE', ferme=False)
        for r in (R[0], R[-1]): m.face(m.pts(r if r is R[0] else r[::-1]), 'INT_CUIR_BEIGE')
    poser('BOURRELET_PLANCHE', m, W)

# ------------------------------------------------------------------ colonne gauche : horizon de secours, TAWS/SMS, vitesses limites
def plaquette(f, w, h, cx, cy, fond=None): return f.place(w, h, cx - w / 2, cy - h / 2, bas=True, fond=fond)
def colonne_secours():
    f = Feuille('PL_PLANCHE_G_SEC', 2048, 4096, 13); fixe = Maille(); x = -XC
    # instrument
    y, d = 101, 88; r = plaquette(f, d, d, x, y, '#3b3b39'); T = [rr(63.4, 63.4, 3, 4, x - 1, y + 4)]
    def cle(nom, X, Y, w, h, t='', g=None, **P): T.append(trou_touche(X, Y, w, h, .3)); return commande(nom, touche(w, h, g or face_touche(f, w - 2, h - 2, t, 2.7), f.nom, haut=2.4, r=.8), CE, X, Y, z=9, saillie=2.4, **P)
    cle('SECOURS_BARO', x + 26, y + 40, 13, 5.4, 'STD'); cle('SECOURS_CAGE', x - 22, y - 38, 14, 6, 'CAGE'); r.texte(x + 12, y - 34.5, 'BARO', 3.0)
    for nom, dy, pts in (('BRT_PLUS', 19, [(-1.3, -.8), (1.3, -.8), (0, 1.4)]), ('BRT_MOINS', -14, [(-1.3, .8), (0, -1.4), (1.3, .8)])): cle(nom, x - 39, y + dy, 6.2, 16, g=f.place(4.2, 14, genre='touche', fond=NOIR).aplat(pts))
    commande('SECOURS_REGLAGE', bouton_rond(6.6, 14, dents=16, creux=.5, jupe=7.8), CE, x + 33, y - 31, z=9, saillie=11, taille=7)
    r.trous += [[x + 24, y - 40, x + 42, y - 22]]; fixe.plaque(rr(d, d, 7, 6, x, y), T, -4, 9, f.nom, r, tranche='INT_BOUTON', biseau=1.4, bt=1.6, paroi='INT_NOIR')
    for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1)):
        if (a, b) != (1, -1): vis(fixe, x + a * 39, y + b * 39, 2.2, 35 * a * b, 9)
    ecran('ECRAN_SECOURS', CE, x - 1, y + 4, 61, 61, 6.4)
    # avertisseur de sol
    y, h = 17.5, 74; r = plaquette(f, d, h, x, y); T = []; r.titre(x - 38, x + 38, y + 32, 'TAWS/SMS', 3.9, .01)
    for nom, dx, dy, t in (('GPWS_PENTE', -19, 12, 'GS'), ('GPWS_VOLETS', 20, 12, 'FLAPS'), ('GPWS_TERRAIN', -19, -20, 'TERRAIN')):
        X, Y = x + dx, y + dy; T.append(trou_touche(X, Y, 17, 17, .5)); r.texte(X, Y + 12.7, t, 3.4); fixe.plaque(rr(20.4, 20.4, 1.4, 4, X, Y), [rr(17.6, 17.6, 1, 4, X, Y)], 2, 5.2, 'INT_BOUTON', tranche='INT_BOUTON', biseau=.5, bt=.4)
        g = f.place(14.6, 14.6, genre='touche', fond=NOIR).texte(0, 0, 'OFF', 4.2, col='#5c574c', emi=0); commande(nom, touche(17, 17, g, f.nom, haut=3), CE, X, Y, z=4, saillie=3, taille=8, veilleuse='AMBRE')
    for a, dy in ((-1, 18), (1, 18), (-1, -20), (1, -20)): vis(fixe, x + a * 37.5, y + dy, 4, 70 + 20 * a, 4)
    fixe.plaque(rr(d, h, 2, 4, x, y), T, -4, 4, f.nom, r)
    # vitesses limites
    y, h = -80.5, 117; r = plaquette(f, d, h, x, y); u = x - 40; v = x + 40; r.texte(x, y + 50, 'AIRSPEED LIMITS - IAS (KTS)', 2.9)
    G = [((39, 'VA (SEA LEVEL @ 92,500LB)', '248'), (34, 'VLO (L/G EXT & RET)', '200'), (29, 'VLE (L/G EXTENDED)', '250')), ((18, 'VFE (SLATS OUT, 0\u00b0FLAPS)', '225'), (13, 'VFE (SLATS OUT, 6\u00b0FLAPS)', '210'), (8, 'VFE (SLATS OUT, 16\u00b0FLAPS)', '210'), (3, 'VFE (SLATS OUT, 30\u00b0FLAPS)', '185')), ((-8, 'MMO (30,267 TO 35,000FT)', '.089'), (-13, 'MMO (SPLR 1/4) (30,850 TO 36,313FT)', '.090'))]
    for q in G:
        for dy, t, n in q: r.texte(u, y + dy, t, 2.5, 'g', larg=64, graisse=500); r.texte(v, y + dy, n, 2.5, 'd', graisse=500); a = u + min(64, len(t) * 1.52) + 1.5; r.trait([(a, y + dy - 1.1), (v - 7, y + dy - 1.1)], .35, points=1)
    for dy in (23.7, -2.6, -30): r.trait([(u, y + dy), (v, y + dy)], .35)
    r.texte(x, y - 39, 'CREW LIFE VEST UNDER SEAT', 3.2, larg=78).texte(v, y - 51, 'OC780-735-6', 1.8, 'd', graisse=400)
    fixe.plaque(rr(d, h, 2, 4, x, y), [], -4, 4, f.nom, r); f.ecrit(); poser('COLONNE_SECOURS', fixe, CE)

# ------------------------------------------------------------------ colonne droite : train et freins
def levier_train():
    """levier de l'image de Luke : bras plat noir (la cuillere) qui s'elargit en goutte, un cylindre a bande de metal de chaque cote, talon visse sur le dessus ; repos = train sorti ; pivot derriere la tole"""
    b = Maille(); R, U = 21.5, 98.; K = Matrix(((0, 0, -1, 0), (0, 1, 0, 0), (1, 0, 0, 0), (0, 0, 0, 1)))       # dessin a plat : u le long du bras, v vers le haut, w vers la gauche
    def lame(P, w, mat='INT_ACIER_NOIR', b0=.9):
        I = b.anneaux([(rentre(P, b0), -w), (rentre(P, b0 * .3), -w + b0 * .3), (P, -w + b0), (P, w - b0), (rentre(P, b0 * .3), w - b0 * .3), (rentre(P, b0), w)], mat); b.bouche(I[-1], mat); b.face(I[0][::-1], mat)
    lame([(-8, -8.6), (40, -9.2), (62, -9.6), (76, -10.4), (78, -6), (78, 9), (75, 12.4), (56, 11.4), (30, 9.6), (-8, 8.6)], 4.9)                             # bras epais, dans la fente
    r = R - .5; arc = [(U + r * cos(radians(a)), r * sin(radians(a))) for a in range(-144, 145, 8)]; lame([(68, -10.2), (74, -10.8)] + arc + [(74, 12.4), (68, 12.2)], 2.7)      # la goutte, entre les deux cylindres
    lame([(66, 9), (80, 9), (80, 15.2), (78.6, 16.6), (67.4, 16.6), (66, 15.2)], 6.6)                                                                       # talon sur le dessus, tenu par une vis
    v = Maille(); v.tour([(3.6, 0), (3.6, .7), (3.1, 1.2), (1.7, 1.2), (1.5, .2), (0, .2)], 'INT_METAL', 18); b.ajoute(v, Matrix(((0, 1, 0, 73.2), (0, 0, 1, 16.5), (1, 0, 0, 0), (0, 0, 0, 1))))
    for s in (1, -1):                                                                                                                                      # un cylindre de chaque cote : flanc noir arrondi, moyeu en creux, large bande de metal avec une gorge
        c = Maille(); L = 15.6; N = 64
        c.tour([(R - 1.6, 2.4), (R - .5, 2.8), (R - .1, 3.6)], 'INT_BOUTON', N); c.tour([(R - .1, 3.6), (R, 4), (R, 7.4), (R - .55, 7.7), (R - .55, 8.3), (R, 8.6), (R, L - 3.4)], 'INT_ALU', N)
        c.tour([(R, L - 3.4), (R - .35, L - 2), (R - 1.3, L - .7), (R - 2.8, L), (11.4, L), (10.9, L - .7), (10.2, L - .7), (9.7, L), (.01, L)], 'INT_BOUTON', N)
        b.ajoute(c, Matrix.Translation((U, 0, 0)) @ Matrix.Rotation(0 if s > 0 else pi, 4, 'X'))
    m = Maille(); return m.ajoute(b, Matrix.Rotation(radians(18), 4, 'X') @ K)
def colonne_train():
    f = Feuille('PL_COLONNE_TRAIN_N', 2048, 4096, 13); x0 = XC; d, h = 88, 262; yc = 14; fixe = Maille(); r = plaquette(f, d, h, x0, yc); T = []; z = 4
    X = lambda x: x0 + (x - 42.5) * 1.03; Y = lambda y: yc + h / 2 - y                                  # mesures prises depuis le coin haut gauche de la plaque (85 x 262)
    r.texte(X(42.5), Y(3.6), 'GEAR AND BRAKES', 4.6, larg=52).trait([(X(5), Y(3.6)), (X(13), Y(3.6))], .5).trait([(X(72), Y(3.6)), (X(80), Y(3.6))], .5)
    for a, b in ((3.6, 14.5), (81.4, 14.5), (5, 131.5), (81, 127), (6.5, 245), (80.5, 238)): vis(fixe, X(a), Y(b), 4.4, 80 + a % 23, z)
    # orientation de la roue avant
    a, b = X(16), Y(46.4); r.texte(a, Y(28), 'NOSE', 3.7).texte(a, Y(32.6), 'STEER', 3.7).texte(X(22.6), Y(38.6), 'ARM', 3.1, 'g').texte(X(24.6), Y(54.4), 'OFF', 3.1, 'g'); T.append(cercle(8, 32, a, b)); fixe.plaque(cercle(8.8, 36, a, b), [cercle(7.2, 32, a, b)], 2, z + 1, 'INT_METAL', tranche='INT_METAL', biseau=.4, bt=.3)
    I = fixe.anneaux([(cercle(7.4, 28, a, b), z - 2), (cercle(6, 28, a, b), z + .6), (cercle(3.6, 28, a, b), z + 3)], 'INT_ROUGE_CIRE'); commande('NOSE_STEER', levier(24, 1.9, 3.5), CE, a, b, z=z, saillie=16, taille=8, axe=(-1, 0, 0), typ='BASCULE2', genre='TOG', deg=44., vmin=0., vmax=.1, pas=.1, cles=[0., -.5, .1, .5], noms='ARRET|ARME')
    # alarme sonore, essai des freins
    a, b = X(42.7), Y(44.8); r.texte(a, Y(27.4), 'HORN', 3.7); T.append(rr(19, 21, 1.2, 4, a, b)); r.trait([(a - 11.2, b - 12.2), (a + 11.2, b - 12.2), (a + 11.2, b + 12.2), (a - 11.2, b + 12.2)], .5, ferme=True); fixe.plaque(rr(21, 23, 1.6, 4, a, b), [rr(18.2, 20.2, 1.2, 4, a, b)], 1, z + 2.2, 'INT_BOUTON', tranche='INT_BOUTON', biseau=.6, bt=.5)
    g = f.place(14.6, 16.6, genre='touche', fond='#1e2329').texte(0, 0, 'MUTED', 3, col='#4c4a44', emi=0); commande('ALARME_TRAIN_MUTE', touche(17.4, 19.4, g, f.nom, haut=2.6), CE, a, b, z=z, saillie=3, taille=9, veilleuse='AMBRE')
    a, b = X(69.6), Y(45.6); r.texte(a, Y(27), 'BTMS OVHT', 3.4, larg=25).texte(a, Y(31.6), 'WARN RESET', 3.4, larg=26); T.append(cercle(6.7, 32, a, b)); r.arc(a, b, 8.7, 0, 360, .5); c = Maille(); c.tour([(6.2, -4), (6.2, 2.4), (5.7, 3), (4.9, 3), (4.6, 2.5), (0, 2.1)], 'INT_BOUTON', 36); commande('FREINS_SURCHAUFFE', c, CE, a, b, z=z, saillie=3, taille=6, arg=9301, titre='Annulation alarme freins chauds (sans effet)', systeme='TRAIN')
    # levier de train
    a = X(43.4); r.texte(a, Y(67.4), 'LDG GEAR', 3.9); b = (Y(87) + Y(154)) / 2; T.append(rr(13.4, 68, 1, 4, a, b)); q = [(a - .3, b), (a, b)]; commande('LEVIER_TRAIN', levier_train(), CE, a, b, z=-34, saillie=2, taille=15)
    L = D.objects['CK_LEVIER_TRAIN']; t = D.objects['PTR_LEVIER_TRAIN']; ax = CE.m @ Vector((-1, 0, 0)); L['axe'] = list(ax); L['deg'] = 36.; action(L, '1200_CK_LEVIER_TRAIN', 'rotation_quaternion', [(100 + 10 * i, Quaternion(ax, radians(3.6 * i))) for i in range(11)]); t.location = CE.m @ (Matrix.Rotation(radians(18), 3, 'X') @ Vector((0, 0, .098))); t.empty_display_size = .019
    k = X(63.4); r.texte(k, Y(105), 'UP', 3.6).aplat([(k - 6, Y(115)), (k - 3, Y(115)), (k - 3, Y(118.4)), (k + 3, Y(118.4)), (k + 3, Y(115)), (k + 6, Y(115)), (k, Y(108.4))])
    a, b = X(22.6), Y(154.6); r.texte(X(23), Y(137.6), 'DN LOCK', 3.3).texte(X(23), Y(141.8), 'RELEASE', 3.3); T.append(rr(8.6, 21, 4.2, 8, a, b)); c = Maille(); c.tour([(3.7, -3), (3.7, 2.2), (3.1, 3.2), (1.6, 3.8), (0, 3.9)], 'INT_ROUGE', 28); commande('TRAIN_VERROU', c, CE, a, b + 4, z=z - 2, saillie=3, taille=5, arg=9300, titre='Deverrouillage du levier de train (sans effet)', systeme='TRAIN')
    # freinage automatique
    a, b = X(43.4), Y(217); r.texte(X(41), Y(187.4), 'AUTOBRAKE', 4.2)
    for g, t, an in ((90, 'OFF', 'm'), (58, 'LO', 'g'), (26, 'MED', 'g'), (-6, 'HI', 'g')):
        g0 = radians(g); r.trait([(a + 16.2 * cos(g0), b + 16.2 * sin(g0)), (a + 18.6 * cos(g0), b + 18.6 * sin(g0))], .5); r.texte(a + 20 * cos(g0) + (.6 if an == 'g' else 0), b + 21.4 * sin(g0), t, 3.5, an)
    c = Maille(); c.tour([(14.6, .4), (14.6, 1.6), (13.9, 3), (13.2, 4.4), (0, 4.4)], 'INT_BOUTON', 48); p = [(-6.4, -11.5), (6.4, -11.5), (7.4, -6), (6.6, 6), (3.4, 14.6), (-3.4, 14.6), (-6.6, 6), (-7.4, -6)]; p = lisse(p + p[:1], 4)[:-1]; I = c.anneaux([(p, 4), (rentre(p, .5), 14), (rentre(p, 1.1), 16.4), (rentre(p, 2.2), 17.4)], 'INT_BOUTON'); c.bouche(I[-1], 'INT_BOUTON'); c.face(c.pts([(-.55, 2, 17.46), (.55, 2, 17.46), (.55, 12.2, 17.46), (-.55, 12.2, 17.46)]), 'INT_GRAVURE'); c.face(c.pts([(-.55, 12.3, 17.3), (.55, 12.3, 17.3), (.55, 14.3, 13), (-.55, 14.3, 13)]), 'INT_GRAVURE')
    commande('AUTOBRAKE', c, CE, a, b, z=z, saillie=13, taille=13, deg=-96., cles=[0., 0., .3, 1.])
    r.trous += [[min(p[0] for p in t), min(p[1] for p in t), max(p[0] for p in t), max(p[1] for p in t)] for t in T]; fixe.plaque(rr(d, h, 2, 4, x0, yc), T, -6, z, f.nom, r, paroi='INT_NOIR')
    y, h2 = -129.5, 21; r = plaquette(f, d, h2, x0, y).texte(x0, y + 5.4, 'SUSTAINED GROUND OPERATION', 2.4, graisse=500).texte(x0, y + 1.4, 'PROHIBITED BETWEEN 66-80% N1', 2.4, graisse=500).texte(x0, y - 5.4, 'CREW LIFE VEST UNDER SEAT', 3, larg=78); fixe.plaque(rr(d, h2, 2, 4, x0, y), [], -4, z, f.nom, r)
    f.ecrit(); poser('COLONNE_TRAIN', fixe, CE)

# ------------------------------------------------------------------ panneaux lateraux : decrochage, montre, aerateur, disjoncteurs, annexe
_COIN = lisse([(-150, 204), (-60, 204), (0, 203.6), (25, 200.5), (45, 192.5), (66, 179), (92, 160.5), (120, 138.5), (150, 112)], 6)
def coin_lateral(y):
    """bord exterieur visible du panneau lateral : le coin du haut est coupe en arrondi, en retrait de la paroi de l'avion ; le bourrelet de cuir (flancs.py) suit la meme ligne"""
    return interp1(y, _COIN)
def chanfrein(s, d=0., r=4.):
    """contour de la platine du bord : 92 x 206, coin haut exterieur coupe parallelement au cuir (d : agrandie de d mm)"""
    P = [(-90, -115), (-90, 91), (-154, 91), (-182, 54), (-182, -115)]; R = []
    for i, p in enumerate(P):
        p = Vector(p); a, b = (Vector(P[i - 1]) - p).normalized(), (Vector(P[(i + 1) % 5]) - p).normalized(); q = r if i in (2, 3) else 1.4
        for t in (0, .33, .67, 1): k = (p + a * q) * (1 - t) ** 2 + p * 2 * t * (1 - t) + (p + b * q) * t * t; R.append((s * k.x, k.y))
    R = R if aire(R) > 0 else R[::-1]; return rentre(R, -d) if d else R
def lateral(c):
    s = 1 if c == 'G' else -1; C = CL(s); cote = 'gauche' if s > 0 else 'droite'; f = Feuille('PL_PLANCHE_G_LAT' if s > 0 else 'PL_LATERAL_DROIT_N', 4096, 2048, 9); fixe = Maille(); a0 = 9302 if s > 0 else 9322
    j = [(s * (joint(C, s, y) * s) - s * .6, y) for y in stations(-146, 150, 6)]; e = -205 * s; o = [(-s * (coin_lateral(y) + 3.4 * (1 - doux(y, 126, 149))), y) for y in stations(-146, 150, 48)]; contour = (j + o[::-1]) if s > 0 else (j[::-1] + o)
    trous = []; mx = lambda x: s * x                                      # x : positif vers le centre de l'avion
    def tole(w, h, x, y, **k):
        trous.append(rr(w + 1.4, h + 1.4, 1.6, 4, mx(x), y)); return f.place(w, h, mx(x) - w / 2, y - h / 2, **k)
    def fixer(r, w, h, x, y, T, z=1.2, rayon=1.4, contour=None):
        r.trous += [[min(p[0] for p in t), min(p[1] for p in t), max(p[0] for p in t), max(p[1] for p in t)] for t in T]; fixe.plaque(contour or rr(w, h, rayon, 5, mx(x), y), T, -4, z, f.nom, r); n = rentre(contour, -1.5) if contour else rr(w + 3, h + 3, 2, 4, mx(x), y); I = fixe.anneaux([(n, -12), (n, -11)], 'INT_NOIR'); fixe.bouche(I[-1], 'INT_NOIR')
    # disjoncteurs electroniques
    ra = tole(92, 206, -136, -12, bas=True); trous[-1] = chanfrein(s, .7)
    W0, H0, x, y = 208, 108, 27, -14; r = tole(W0, H0, x, y, bas=True); T = []; ex, ey = mx(x), y + 14; z = 1.2
    fixe.plaque(rr(112, 70, 5, 5, ex, ey), [rr(98, 56, 1.5, 4, ex, ey)], 0, 3.6, 'INT_GRIS_POSTE', biseau=1.4, bt=1.6, paroi='INT_NOIR'); T.append(rr(100, 58, 1.5, 4, ex, ey)); ecran('ECRAN_LAT_' + c, C, ex, ey, 97, 55, 1.6)
    def cle(nom, X, Y, w, h, t='', g=None, ht=None, **P): T.append(trou_touche(X, Y, w, h, .35)); return commande(nom, touche(w, h, g or face_touche(f, w - 2.2, h - 2.2, t, ht), f.nom, haut=2.6, r=.9), C, X, Y, z=z, saillie=2.6, **P)
    for k, q in ((-1, 0), (1, 6)):
        X = ex + k * 82; fixe.plaque(rr(16.4, 48, 1.6, 4, X, ey + 2), [rr(13.4, 45, 1, 3, X, ey + 2)], 0, z + .7, 'INT_BOUTON', tranche='INT_BOUTON', biseau=.4, bt=.2)
        for i in range(6):
            Y = ey + 2 + 18.6 - i * 7.44; g = f.place(9.8, 4.4, genre='touche', fond=NOIR).trait([(-3.6 if k > 0 else -.6, 0), (.6 if k > 0 else 3.6, 0)], .6)
            cle(f'DISJ_{c}_{"G" if k < 0 else "D"}{i + 1}', X, Y, 12, 6.6, g=g, arg=a0 + q + i, titre=f'Disjoncteurs {cote}, touche {"gauche" if k < 0 else "droite"} {i + 1} (sans effet)', systeme='ELECTRIQUE'); r.trait([(X - k * 9.6, Y), (X - k * 22.6, Y)], .45)
    for i, (dy, P) in enumerate(((-30.5, [(-1.8, -1.2), (1.8, -1.2), (0, 1.8)]), (-38.6, [(-1.8, 1.2), (0, -1.8), (1.8, 1.2)]))): cle(f'DISJ_{c}_BRT_{"PLUS" if i == 0 else "MOINS"}', ex + 82, ey + dy, 12, 7.4, g=f.place(9.8, 5.2, genre='touche', fond=NOIR).aplat(P), arg=a0 + 12 + i, titre=f"Luminosite de l'ecran des disjoncteurs {cote}, {'plus' if i == 0 else 'moins'} (sans effet)", systeme='ELECTRIQUE')
    r.texte(ex + 73.5, ey - 34.6, 'BRT', 3.1, 'd'); yb = ey - 54.6
    for i, (X, t, nom) in enumerate(((-83, 'STAT', 'LAT_%s_1'), (-66, 'SYS', 'LAT_%s_2'), (-49, 'BUS', 'LAT_%s_3'), (-32, 'PREV\nPAGE', 'LAT_%s_4'), (-15, 'NEXT\nPAGE', 'DISJ_%s_SUIVANTE'), (5, 'CNTL', 'DISJ_%s_CNTL'), (22, 'TEST', 'DISJ_%s_ESSAI'))):
        cle(nom % c, ex + X, yb, 15, 9.6, t, ht=3.5 if '\n' not in t else 2.9, **({} if i < 4 else dict(arg=a0 + 10 + i, titre={'CNTL': f'Disjoncteurs {cote} : rearmer', 'TEST': f'Essai des voyants et des alarmes, {cote}'}.get(t, f'Disjoncteurs {cote} : {t.lower()} (sans effet)'.replace('\n', ' ')), systeme='ELECTRIQUE')))
    r.titre(ex - 90, ex - 7.6, yb + 8.8, 'CIRCUIT BREAKER', 3.1, .01); r.titre(ex - 2.6, ex + 29.6, yb + 8.8, 'SYSTEM', 3.1, .01); X = ex + 57; r.texte(X, yb + 8.8, 'BUS', 3.1); P = rr(27, 15.4, 3.4, 5, X, yb); q = [p for p in P if not (abs(p[0] - X) < 5 and p[1] > yb)]; r.trait([(X - 5, yb + 7.7)] + [p for p in P[6:12]] + P[12:24] + P[0:6] + [(X + 5, yb + 7.7)], .45)
    cle(f'DISJ_{c}_SECOURS', X, yb, 16.4, 10, g=face_touche(f, 14.2, 7.8, 'EMER\nCNTL', 2.9, fond='#a3211a'), arg=a0 + 17, titre=f'Commande de secours des barres {cote} (sans effet)', systeme='ELECTRIQUE')
    fixer(r, W0, H0, x, y, T, z)
    for k in (-1, 1):
        for dy in (40, 14, -10, -34): vis(fixe, ex + k * 98.6, y + dy, 3.9, 75 + dy, z)
    # decrochage
    ys = 77.; x, w, h = (-12, 74, 48); r = tole(w, h, x, ys, bas=True); X = mx(x); r.texte(X, ys + 17, 'STALL', 4.2).texte(X, ys + 9.4, 'PUSHER', 3.6).texte(X + 9, ys + 2, 'ON', 3.1, 'g').texte(X + 9, ys - 9.4, 'OFF', 3.1, 'g'); T = [cercle(5.6, 24, X, ys - 4)]; basculeur('POUSSEUR_' + c, fixe, C, X, ys - 4, l=17, arg=9320 if s > 0 else 9340, titre=f'Pousseur de manche {cote} (sans effet)', systeme='COMMANDES_VOL', typ='BASCULE2', genre='TOG', noms='ARRET|MARCHE', defaut=1.); fixer(r, w, h, x, ys, [], 1.2)
    vis(fixe, X + 32, ys + 14, 4, 80, 1.2); vis(fixe, X - 32, ys - 18.6, 4, 95, 1.2)
    # montre
    x, w = 60, 53; r = tole(w, w, x, ys, bas=True, fond='#35352f'); X = mx(x); g = 9341 if s > 0 else 9345; T = [cercle(18.6, 40, X, ys)]
    fixe.plaque(cercle(19.4, 48, X, ys), [rr(28, 17, 1, 3, X, ys + 1)], -2, 3.4, 'INT_BOUTON', tranche='INT_BOUTON', biseau=1.2, bt=.8, paroi='INT_NOIR'); fixe.face(fixe.pts([(X + a * 14.2, ys + 1 + b * 8.7, 1) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]), 'INT_NOIR')
    r.texte(X + 3.6, ys + 22.4, 'SEL', 2.7, 'g').texte(X + 15, ys + 14.8 + 2.4, 'ET', 2.6).texte(X + 21.4, ys + 11.6, 'RST', 2.6).texte(X - 20.8, ys - 12.4, 'MODE', 2.6).texte(X - 4.6, ys - 22.4, 'CHR', 2.7, 'g')
    for i, (n, dx, dy, t) in enumerate((('SEL', 13, 22, 'selection'), ('ET', 21.4, 18, 'temps ecoule'), ('MODE', -20.4, -18, 'mode'), ('CHR', -9.6, -22, 'chronometre'))): b = Maille(); b.tour([(2.6, -2), (2.6, 1.6), (2.1, 2.2), (0, 2.5)], 'INT_BOUTON_CLAIR', 20); T.append(cercle(3, 20, X + dx, ys + dy)); commande(f'MONTRE_{c}_{n}', b, C, X + dx, ys + dy, z=1.6, saillie=2.4, taille=3.4, arg=g + i, titre=f'Montre {cote} : {t} (sans effet)', systeme='NAVIGATION')
    fixer(r, w, w, x, ys, T, 1.6, 4)
    for dx, dy in ((-4, 22.4), (4, -22.6), (-22.4, 0), (22.4, 0)): vis(fixe, X + dx, ys + dy, 1.5, 30, 1.4)
    for dx, dy in ((-20.8, 20.8), (20.8, -20.8)): vis(fixe, X + dx, ys + dy, 2.5, 40, 1.4, 'INT_GRIS_POSTE')
    # aerateur rond orientable
    x = 125; X = mx(x); trous.append(cercle(27, 48, X, ys + 3)); a = Maille(); a.tour([(29.5, .1), (29.5, 2.2), (28.6, 3.4), (26.8, 3.6), (25.6, 2.4), (24.2, -4), (22, -14), (0, -16)], 'INT_ALU', 64); a.tour([(20.5, -14), (21.5, -8), (20.2, -2.4), (17.6, .6), (16, 1.4), (14.6, .4), (13.6, -6), (0, -7)], 'INT_NOIR', 56); a.tour([(12.6, -7), (12.8, -1), (12, .6), (11.2, .2), (10.6, -4), (0, -4.6)], 'INT_BOUTON', 48); a.tour([(4.2, -5), (4.2, 1.2), (3.4, 2.2), (0, 2.6)], 'INT_BOUTON', 28); fixe.ajoute(a, Matrix.Translation((X, ys + 3, 0)))
    # annexe : nos commandes qui n'existent pas a cet endroit sur le vrai (supposition)
    x, y, w, h = -136, -12, 92, 206; r = ra; X = mx(x); T = []; z = 1.2
    def cadran(nom, dx, dy, t, r0=6.4, dessous='', **P): r.texte(X + dx, y + dy + 13, t, 3.1, larg=27); r.arc(X + dx, y + dy, 9.6, -45, 225, .4); commande(nom, trait_petit(r0), C, X + dx, y + dy, z=z, saillie=10, taille=8, **P)
    r.titre(*sorted((mx(-155), mx(-101))), y + 96, 'MINIMUMS / FD', 3.5); commande('MINIMA_' + c, bouton_rond(9, 17, f.place(13.6, 13.6, genre='rond').arrondi(0, 0, 4.4, 90, 'PUSH', 1.9).arrondi(0, 0, 4.4, -90, 'BARO/RA', 1.9, dedans=True), f.nom, dents=20, creux=.6), C, X - 20, y + 76, z=z, saillie=14, taille=9); r.arc(X - 20, y + 76, 11.4, 0, 360, .4)
    T.append(trou_touche(X + 20, y + 76, 15.4, 13, .4)); g = face_touche(f, 13, 10.6, 'FD\nREV', 3.2); commande('FD_REVERSION_' + c, touche(15.4, 13, g, f.nom), C, X + 20, y + 76, z=z, saillie=3, taille=8, voyant=1); T.append(cercle(1.5, 14, X + 20, y + 87)); led('FD_REV_' + c, B.f_lampe('FD_REVERSION_' + c), C, X + 20, y + 87, z=.8)
    r.titre(X - 42, X + 42, y + 45, 'AUDIO', 3.5)
    for dx, n, a, b, t in ((-28, 'MICRO_MASQUE', 'MASK', 'BOOM', 'MIC'), (0, 'HAUT_PARLEUR', 'ON', 'OFF', 'SPKR'), (28, 'INTERCOM', 'COCKPIT', 'ALL', 'INTERCOM')):
        r.texte(X + dx, y + 38.4, t, 2.9).texte(X + dx, y + 34, a, 2.5).texte(X + dx, y + 11, b, 2.5); basculeur(f'LAT_{c}_{n}', fixe, C, X + dx, y + 22.6, l=13, **(dict(arg=7996 if s > 0 else 7997, typ='BASCULE2', genre='TOG', titre=f'Interphone {cote}, a qui je parle', systeme='RADIO', noms='TOUT L\'AVION|POSTE SEUL') if n == 'INTERCOM' else {}))
    v = 'VTH_' + ('' if s > 0 else 'D_'); r.titre(X - 42, X + 42, y - 13, 'HUD', 3.5); K = [(v + 'CTR', 'CONTRAST'), (v + 'ST_CTR', 'EVS CTRST')] if s > 0 else [(v + 'LUM', 'BRIGHT'), (v + 'CTR', 'CONTRAST'), (v + 'ST_LUM', 'EVS BRT'), (v + 'ST_CTR', 'EVS CTRST')]
    for i, (n, t) in enumerate(K): cadran(n, -28 + 28 * (i % 2 if s < 0 else i), -38 - 31 * (i // 2 if s < 0 else 0), t)
    dy = -39 if s > 0 else -53; r.texte(X + 28, y + dy + 15.8, 'EVS', 2.9).texte(X + 28, y + dy + 11.4, 'ON', 2.5).texte(X + 28, y + dy - 11.6, 'OFF', 2.5); basculeur(v + 'ST_ON', fixe, C, X + 28, y + dy, l=13)
    fixer(r, w, h, x, y, T, z, contour=chanfrein(s))
    for a, b in ((-94.6, 86.4), (-177.4, -110.4), (-94.6, -110.4), (-174, 54)): vis(fixe, mx(a), b, 2.8, 50 - a, z)
    fixe.plaque(contour, trous, -10, 0, 'INT_GRIS_POSTE', paroi='INT_NOIR', biseau=.6); f.ecrit(); poser('PANNEAU_LATERAL_' + c, fixe, C)
def trait_petit(r):
    m = bouton_rond(r, 12, dents=16, creux=.5, jupe=r + 1.5); m.face(m.pts([(-.4, .6, 11.8), (.4, .6, 11.8), (.4, r * .74, 11.8), (-.4, r * .74, 11.8)]), 'INT_GRAVURE'); return m
def tout():
    casquette(); structure(); colonne_secours(); colonne_train(); lateral('G'); lateral('D'); oter('VTH_GRAVURES'); oter('VTH_D_GRAVURES'); oter('VTH_GRAVURES_D')
    if D.objects.get('EMBASES_BASCULEURS'): retire_ilots('EMBASES_BASCULEURS', lambda a, b: a.x > 11.70 and min(abs(a.y), abs(b.y)) > .75)   # anciens panneaux lateraux
