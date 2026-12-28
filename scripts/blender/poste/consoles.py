"""Consoles laterales des deux places : dessus en panneaux vises, bord de cuir cousu, bac, porte-gobelet, logement du masque a oxygene, flanc de cuir et panneau nervure.
Manette de vitre : voir vitre_platine (supposee).
Vu : D03, D01, D02, poste_vision_gauche (gobelet encastre a l'avant, petit couvercle a cote, grand panneau gris a loquets, masque a poignees rouges et flexible, panneau sombre en biais en bas du flanc), A10 (dessus gris, flanc beige, panneau a nervures), B06 (bac profond, tablette a fentes, bord de cuir).
Suppose : cotes, profondeurs, vis, textes, fond raye du bac, dessous des trappes. Tout est construit a gauche puis retourne pour la droite ; mm, origine (11, 0, 0), x vers l'avant, y vers le mur, z en haut."""
from .pieces import *
from .planche import interp1, doux
C0 = Cadre((11., 0, 0), axes=((1, 0, 0), (0, 1, 0), (0, 0, 1)))
ZT, X0, X1 = -22.5, -708., 1120.                               # dessus ; bout arriere (cloison) ; bout avant (sous la planche)
DES, TR, CU, FIL, NO, NE = 'INT_CONSOLE_DESSUS', 'INT_CONSOLE_TRANCHE', 'INT_CUIR_BEIGE', 'INT_CONSOLE_FIL', 'INT_NOIR', 'INT_CONSOLE_NERVURE'
_MUR = [(-700, 1254.3), (-600, 1243.7), (-500, 1232.6), (-400, 1221.3), (-300, 1209.3), (-200, 1196.4), (-100, 1182.1), (0, 1165.2), (100, 1144.5), (200, 1122.5), (300, 1099.9), (400, 1077), (500, 1053), (600, 1028.9), (700, 1004.2), (800, 978), (900, 952)]     # paroi au ras du dessus (mesure)
_CUIR = [(-670, 1208.4), (-600, 1200), (-500, 1187.9), (-400, 1174.3), (-300, 1160.6), (-200, 1147), (-100, 1129.5), (0, 1111.7), (100, 1088), (200, 1063.9), (300, 1038), (400, 1011.9), (480, 990.6), (550, 976.9), (600, 967.1), (660, 955.4)]     # bas du cuir du flanc, z = 20 (mesure)
def mur(x): return interp1(x, _MUR) + 3
def bord(x): return 848. - 56 * doux(x, 650, 820)                                     # face interieure : genoux entre 350 et 650
def large(x): return 10.5 + 13.5 * (1 - doux(x, 500, 600))                            # bande de cuir du dessus
def crete(x): return -20.8 + 6.5 * (1 - doux(x, 480, 600))                              # le bourrelet depasse du dessus : il retient le fil du casque
def bas(x): return -655. if x < 200 else (-190. if x > 470 else -655. + 465. * (x - 200) / 270)   # limite cuir / panneau nervure

class Sens:
    """dessin d'une feuille lu depuis le siege : a droite, l'avant de l'avion est a gauche du lecteur"""
    def __init__(s, r, sg, cx, cy): s.r, s.sg, s.cx, s.cy = r, sg, cx, cy
    def uv(s, X, Y): return s.r.uv(s.sg * (X - s.cx), Y - s.cy)
def miroir(m):
    k = Maille(); k.v = [Vector((v.x, -v.y, v.z)) for v in m.v]; k.f = [f[::-1] for f in m.f]; k.mt = list(m.mt); k.uv = [u[::-1] if u else None for u in m.uv]; return k
def point(m, a, b, n, r=.85):
    """un point de couture : petite bosse de fil a quatre pans, posee sur le cuir de normale n"""
    t = (b - a).normalized(); w = n.cross(t) * r; c = (a + b) / 2; I = m.pts([a, b, c + w, c - w, c + n * r]); m.face((I[0], I[3], I[4]), FIL); m.face((I[3], I[1], I[4]), FIL); m.face((I[1], I[2], I[4]), FIL); m.face((I[2], I[0], I[4]), FIL)
def couture(m, P, n=(0, 0, 1), pas=9., plein=.62):
    """points reguliers le long d'une ligne 3D"""
    P = [Vector(p) for p in P]; n = Vector(n); L = [0.]
    for a, b in zip(P, P[1:]): L.append(L[-1] + (b - a).length)
    def en(s):
        for i in range(len(L) - 1):
            if s <= L[i + 1]: return P[i].lerp(P[i + 1], (s - L[i]) / max(1e-6, L[i + 1] - L[i]))
        return P[-1]
    k = int(L[-1] / pas)
    for i in range(k): s = (i + .5) * L[-1] / k; point(m, en(s - pas * plein / 2), en(s + pas * plein / 2), n)
def bloc(m, w, h, z0, z1, mat, cx=0, cy=0, r=1., b=.4):
    """petit pave a coins casses"""
    c = rr(w, h, r, 1, cx, cy); I = m.anneaux([(c, z0), (c, z1 - b), (rentre(c, b), z1)], mat); m.bouche(I[-1], mat)
def visse(m, x, y, z=ZT, r=2.9, a=20):
    k = Maille(); I = k.anneaux([(cercle(r + .7, 12), .04), (cercle(r, 12), .04), (cercle(r - .4, 12), .9)], None, mats=[NO, 'INT_ACIER_NOIR']); k.bouche(I[-1], 'INT_ACIER_NOIR')
    k.face(k.pts([(-.5, -r * .8, .95), (.5, -r * .8, .95), (.5, r * .8, .95), (-.5, r * .8, .95)]), NO); m.ajoute(k, Matrix.Translation((x, y, z)) @ Matrix.Rotation(radians(a), 4, 'Z'))
def fond(m, P, z): m.face(m.pts([(p[0], p[1], z) for p in P]), NO)
def rect(x0, x1, y0, y1, r=5, n=3): return rr(x1 - x0, y1 - y0, r, n, (x0 + x1) / 2, (y0 + y1) / 2)

# ------------------------------------------------------------------ flanc
def stations():
    X = [X0, 200, 290, 380, 470, 500, 525, 550, 575, 600, 650] + [650 + 170 * i / 10 for i in range(1, 11)] + [X1]
    for c in COUT: X += [c - 3.5, c - 1.2, c, c + 1.2, c + 3.5]
    return sorted(set(round(x, 2) for x in X))
COUT = (-255., 190.)                                          # coutures verticales du cuir
def profil(x):
    """section du bord : (recul depuis la face interieure, z), du bas vers le haut puis vers le mur"""
    b, w, r, zc = bas(x), large(x), 9., crete(x); k = max((1 - abs(x - c) / 3.5 for c in COUT), default=0); k = max(0., k) * 2.2
    P = [(5.5, b), (2.6, b + 2), (1.6, b + 7), (1.6, (b - 100) / 2), (1.6, -100), (1.8, -72), (2.4, -64.5), (4.2, -62.2), (4.2, -61.4), (2.2, -59.2), (1.0, -54), (.2, -46), (0, -38)]
    P += [(r - r * cos(a), zc - r + r * sin(a)) for a in (radians(q) for q in (0, 22, 45, 67, 90))]
    e = w - r; P += [(r + e * .45, zc - .35 * (zc + 20.8)), (w - 2.2, -20.8), (w - .6, -21.6), (w, -23.2), (w, -28.8)]; return [(d + (k if i < 7 else 0), z) for i, (d, z) in enumerate(P)]
def flanc(m):
    X = stations(); S = [[(x, bord(x) + d, z) for d, z in profil(x)] for x in X]; m.anneaux([[s[j] for s in S] for j in range(len(S[0]))], CU, ferme=False)
    f = lambda x, d, z: (x, bord(x) + d, z); L = [x for x in X if x < 840]
    couture(m, [f(x, 1.5, -57.0) for x in L if x > -262], (0, -1, 0)); couture(m, [f(x, 9.2, crete(x)) for x in L if x < 690]); couture(m, [f(194.6, 1.6, z) for z in (bas(194) + 12, -72)], (0, -1, 0), 10)
    # plinthe au sol, panneau sombre a nervures, baguette
    P = [x for x in X if x <= 212]; m.anneaux([[f(x, d, z) for x in P] for d, z in ((6, -699), (6, -653))], NE, ferme=False)
    n = 26; zh, zb = -186., -698.; R = []
    for i in range(n + 1):
        z = zb + (zh - zb) * i / n
        for dz, d in ((0, 9.5), (6.5, 9.5), (8.5, 5.8), (17.5, 5.8)): R.append((min(z + dz, zh), d))
    def debut(z): return 196. if z <= -655 else 196. + (z + 655) / 465 * 270
    G = []
    for z, d in R: a = debut(z) - 4; U = [a, 650] + [650 + 170 * j / 5 for j in range(1, 6)] + [X1]; G.append([f(x, d, z) for x in U])
    m.anneaux(G, NE, ferme=False)
    B = [f(200, 5., -655), f(335, 5., bas(335)), f(462, 5., -200), f(474, 5., -191), f(490, 5., -189.5)] + [f(650 + 170 * j / 5, 5., -189.5) for j in range(6)] + [f(X1, 5., -189.5)]; m.tube(B, 2.6, 'INT_ACIER_NOIR', 6)
    # vide-poche mince derriere la cuisse
    k = Maille(); k.plaque(rr(150, 104, 9, 4), [rr(132, 9, 3, 3, 0, 38)], 0, 6.5, NE, tranche=NE, biseau=1.6, bt=.8, paroi=NO); k.face(k.pts([(p[0], p[1], .4) for p in rr(132, 9, 3, 3, 0, 38)]), NO)
    m.ajoute(k, Matrix(((1, 0, 0, 62), (0, 0, -1, 850), (0, 1, 0, -392), (0, 0, 0, 1))))
    # bouts
    for x, mat, P in ((X0, NO, [(bord(X0), -32), (bord(X0) + 9, ZT - 1), (mur(X0), ZT - 1), (1215, -400), (1085, -699), (bord(X0), -699)]), (X1, NO, [(792, -699), (840, -699), (840, -40), (792, -40)])):      # sans depasser la coque de l'avion
        m.face(m.pts([(x, y, z) for y, z in P]), mat)

# ------------------------------------------------------------------ dessus
def contour(a, b, j=.7):
    n = max(3, int((b - a) / 45)); X = [a + j + (b - a - 2 * j) * i / n for i in range(n + 1)]; return [(x, bord(x) + large(x) + .9) for x in X] + [(x, mur(x)) for x in X[::-1]]
def trappe(m, P, z=ZT, mat='INT_GRIS_POSTE', r=None): m.plaque(P, [], z - 3.6, z + .5, mat, r, tranche=TR, biseau=.7)
def loquet(m, x, y, l=17, rot=0):
    k = Maille(); bloc(k, l, 5.6, 0, .9, NE); bloc(k, l * .5, 2.2, .9, 1.7, 'INT_ACIER_NOIR'); m.ajoute(k, Matrix.Translation((x, y, ZT + .45)) @ Matrix.Rotation(rot, 4, 'Z'))
def gobelet(m, cx, cy):
    m.tour([(41.5, ZT - 1), (41.5, ZT + .9), (40.7, ZT + 1.9), (39.2, ZT + 2.2), (37.6, ZT + 1.8), (36.9, ZT + .6), (36.6, ZT - 2)], 'INT_CHROME', 40, cx, cy)
    m.tour([(36.6, ZT - 2), (36.0, ZT - 30), (35.4, ZT - 58), (33.4, ZT - 61), (30, ZT - 61.6)], 'INT_CONSOLE_METAL', 40, cx, cy); m.tour([(30, ZT - 61.6), (29.4, ZT - 60.4), (0, ZT - 60.4)], NE, 20, cx, cy)
def bac(m):
    """bac profond, tablette a fentes du cote du mur, bord de cuir cousu tout autour. Le fil du casque passe entre ce bord et le mur (cockpit/fils) : ne pas elargir"""
    a, b, y0, y1, ym = -640., -292., 893., 1040., 984.; G = 'INT_GRIS_BAC'; o = rect(a, b, y0, y1, 12, 5); zf = ZT - 145
    m.anneaux([(rentre(o, d), z) for d, z in ((-14, ZT - .5), (-14.3, ZT + 1.5), (-13, ZT + 4), (-10, ZT + 5.8), (-6.5, ZT + 6.4), (-3, ZT + 5.6), (-.8, ZT + 3.2), (0, ZT), (0, ZT - 11))], CU)
    couture(m, [(p[0], p[1], ZT + 5.0) for p in rentre(o, -11.2) + rentre(o, -11.2)[:1]], pas=11)
    lg = lambda P, X: m.anneaux([[(x, y, z) for x in X] for y, z in P], G, ferme=False)                       # tole pliee tiree selon x
    P = [(ym, ZT - 13), (ym + 1.2, ZT - 11.2), (ym + 7, ZT - 11)]                                 # tablette a fentes
    for i in range(5): y = ym + 9 + i * 9; P += [(y, ZT - 11), (y + .4, ZT - 17), (y + 4.6, ZT - 17), (y + 5, ZT - 11)]
    P += [(y1 + 2, ZT - 11)]; XX = (a - 1, a + 14, a + 118, a + 124, a + 226, a + 232, b - 14, b + 1)
    for i in range(7):
        if i % 2: lg(P, XX[i:i + 2])
        else: lg([(ym, ZT - 13), (ym + 1.2, ZT - 11.2), (y1 + 2, ZT - 11)], XX[i:i + 2])
    for i in range(1, 7): x = XX[i]; [m.face(m.pts([(x, ym + 9 + j * 9, ZT - 11), (x, ym + 14 + j * 9, ZT - 11), (x, ym + 13.6 + j * 9, ZT - 17), (x, ym + 9.4 + j * 9, ZT - 17)][::1 if i % 2 else -1]), G) for j in range(5)]
    F = [(y0, zf)]                                                                                  # fond raye
    for i in range(7): y = y0 + 7 + i * 11.4; F += [(y, zf), (y + 1.2, zf + 2.6), (y + 4.6, zf + 2.6), (y + 5.8, zf)]
    lg(F + [(ym, zf)], (a, b)); q = lambda *p: m.face(m.pts(p), G)
    q((a, ym, zf), (b, ym, zf), (b, ym, ZT - 13), (a, ym, ZT - 13)); q((b, y0, zf), (a, y0, zf), (a, y0, ZT - 9), (b, y0, ZT - 9))
    q((a, y0, zf), (a, ym, zf), (a, ym, ZT - 9), (a, y0, ZT - 9)); q((b, ym, zf), (b, y0, zf), (b, y0, ZT - 9), (b, ym, ZT - 9))
    return rentre(o, -8)
def dessus(m, sg, rm):
    g = sg > 0; gx, gy = (558., 928.) if g else (595., 918.); lx, lw = (479., 52.) if g else (506., 64.)
    A = rect(lx - lw / 2, lx + lw / 2, 884, 912, 3); V = [(-692, 1150), (-275, 1150), (-692, 884), (-275, 884)]
    m.plaque(contour(446, 800), [cercle(39.5, 40, gx, gy), rentre(A, -.8)], ZT - 4, ZT, DES, tranche=TR); fond(m, rentre(A, -2), ZT - 3.9); trappe(m, A); loquet(m, lx, 889, 13); gobelet(m, gx, gy)
    B1, B2, B3, B4 = rect(233, 315, 886, 966, 5), rect(20, 230, 886, 1066, 5), rect(-238, -18, 886, 1062, 5), rect(318, 436, 886, 966, 5)
    m.plaque(contour(-246, 446), [rentre(b, -.8) for b in (B1, B2, B3, B4)], ZT - 4, ZT, DES, tranche=TR)
    for b in (B1, B2, B4): fond(m, rentre(b, -2), ZT - 3.9); trappe(m, b)
    vitre_platine(m, sg, rm)
    for x in (252, 296): loquet(m, x, 891.5); loquet(m, x, 960.5)
    for x in (45, 205): loquet(m, x, 891.5); loquet(m, x, 1060.5)
    h = bac(m); m.plaque(contour(X0, -246), [h], ZT - 4, ZT, DES, tranche=TR)
    for x in (446, -246): m.face(m.pts([(x - 4, bord(x) + 20, ZT - 5), (x + 4, bord(x) + 20, ZT - 5), (x + 4, mur(x), ZT - 5), (x - 4, mur(x), ZT - 5)]), NO)      # noir sous les joints
    for x, y in ((458, 878), (456, 984), (-234, 878), (434, 984), (434, 878), (-234, 1138), (222, 1044), (8, 878), (612, 952)): visse(m, x, y, a=(x * 7 + y) % 90)
    for x, y in ((-264, 878), (-264, 1142), (-692, 878), (-692, 1196)): visse(m, x, y, a=(x * 5 + y) % 90)
    X = [-690 + 1350 * i / 30 for i in range(31)]; m.anneaux([[(x, interp1(x, _CUIR) + d, z) for x in X] for d, z in ((1.6, ZT - 3), (.6, ZT + 3), (.4, 0), (1.8, 21))], CU, ferme=False)      # le cuir du flanc descend jusqu'au dessus
    m.anneaux([[(x, interp1(x, _CUIR) + d, ZT + z) for x in X] for d, z in ((-2.4, -2.2), (-2.2, 1.2), (-.6, 1.8), (1.5, 1.4))], NE, ferme=False)                    # joint noir
    if g:                                                                                                                                                  # embase de la commande de direction au sol
        m.tour([(36, ZT - 1), (36, ZT + 2.2), (35.2, ZT + 3), (0, ZT + 3)], 'INT_ACIER_NOIR', 32, 660, 895)
        for a in (-42, 0, 42): c, s = -cos(radians(a)), sin(radians(a)); q = lambda r, t: (660 + c * r - s * t, 895 + s * r + c * t, ZT + .12); m.face(m.pts([q(38.5, -1), q(47.5, -1), q(47.5, 1), q(38.5, 1)]), 'INT_GRAVURE')
    masque_logement(m, B3, Sens(rm, sg, -128, 974), g); planchette(m)
VX, VY = 380., 936.                                           # axe de la manette de la vitre
def vitre_platine(m, sg, rm):
    """platine de la manette de la vitre laterale (demande de Luke). Aucune image ne montre cette manette : place cliquee par Luke, forme reprise du levier en triangle de D03 et D01 a cet endroit"""
    r = rm.vitre; Q = Sens(r, sg, VX - 3, 897.5); c = rr(100, 17, 1.6, 4, VX - 3, 897.5); m.plaque(c, [], ZT + .4, ZT + 1.5, 'PL_PLANCHE_G_CONSOLES', Q, tranche=TR, biseau=.4)
    for x, y in ((324.5, 959.5), (429.5, 959.5), (429.5, 912)): visse(m, x, y, ZT + .5, 2.6, a=(x + y) % 90)
    m.tour([(21, ZT + .4), (21, ZT + 2.4), (20, ZT + 3.4), (16.4, ZT + 3.4), (16.4, ZT + 1)], 'INT_ACIER_NOIR', 40, VX, VY)
    for a in (0, 48):                                              # reperes : fermee vers l'avant, ouverte vers la vitre
        k, s = cos(radians(a)), sin(radians(a)); q = lambda u, t: (VX + k * u - s * t, VY + s * u + k * t, ZT + .62); m.face(m.pts([q(23, -.9), q(29, -.9), q(29, .9), q(23, .9)]), 'INT_GRAVURE')
def vitre_manette(sg):
    """manette tournante : moyeu, deux bras coudes, poignee en travers ; fermee = vers l'avant"""
    m = Maille(); AN = 'INT_ACIER_NOIR'; m.tour([(16, .8), (16, 8), (15.2, 9.4), (12.6, 10.4), (12.6, 21), (11.8, 22.4), (0, 22.4)], AN, 36); m.tour([(7.4, 22.3), (7.4, 23.4), (6.6, 24), (0, 24)], 'INT_METAL', 24)
    m.face(m.pts([(-6, -.7, 24.06), (6, -.7, 24.06), (6, .7, 24.06), (-6, .7, 24.06)]), NO)
    def lisse3(P, n=5):
        R = []; P = [Vector(p) for p in P]
        for i in range(len(P) - 1):
            a, b, c, d = P[max(0, i - 1)], P[i], P[i + 1], P[min(len(P) - 1, i + 2)]; R += [.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for t in (j / n for j in range(n))]
        return R + [P[-1]]
    for q in (-1, 1): m.tube(lisse3([(6, q * 4, 15.5), (15, q * 9, 17), (32, q * 16, 26), (56, q * 24, 32), (66, q * 26.4, 33), (70.5, q * 24, 33), (72, q * 19, 33)]), 4.6, AN, 12)
    I = m.anneaux([[(72 + rr0 * cos(a), y, 33 + rr0 * sin(a)) for a in (2 * pi * k / 20 for k in range(20))][::-1] for y, rr0 in ((-21, 4.4), (-20.4, 6.2), (-18, 6.9), (0, 7.5), (18, 6.9), (20.4, 6.2), (21, 4.4))], 'INT_CAOUTCHOUC'); m.face(I[-1], 'INT_CAOUTCHOUC'); m.face(I[0][::-1], 'INT_CAOUTCHOUC')
    l = 'G' if sg > 0 else 'D'; m = m if sg > 0 else miroir(m)
    commande('VITRE_LATERALE_' + l, m, C0, VX, sg * VY, ZT + .5, saillie=30, taille=16, arg=9660 if sg > 0 else 9661, typ='BASCULE2', genre='TOG', deg=48. * sg, vmin=0., vmax=1., pas=1., defaut=0., noms='FERMEE|OUVERTE', titre=f'Manette de la vitre laterale {"gauche" if sg > 0 else "droite"} (sans effet)', systeme='CABINE'); clic('VITRE_LATERALE_' + l, 60, 0, 32); return tris(m)
def clic(nom, x, y, z): D.objects['PTR_' + nom].location = C0.v(x, y, z)
def planchette(m):
    """planchette de vol a rabat de cuir noir, pince de metal, a sa place d'origine"""
    c = rect(6, 234, 898, 1062, 7, 4); z = ZT + .5; I = m.anneaux([(c, z), (c, z + 2.2), (rentre(c, .7), z + 2.9), (rentre(c, 2.4), z + 2.9), (rentre(c, 2.4), z + 7), (rentre(c, 1.0), z + 7.2), (rentre(c, .4), z + 8.6), (rentre(c, 1.2), z + 10), (rentre(c, 3), z + 10.6)], None, mats=['INT_PLASTIQUE'] * 3 + ['INT_BLANC_POSTE'] + ['INT_CUIR'] * 4); m.bouche(I[-1], 'INT_CUIR')
    q = rentre(c, 6.5); couture(m, [(p[0], p[1], z + 10.7) for p in q + q[:1]], pas=11)
    bloc(m, 96, 17, z + 10.4, z + 12.2, 'INT_CONSOLE_METAL', 120, 1048, 3, .6); bloc(m, 60, 8, z + 12.2, z + 15.5, 'INT_CONSOLE_METAL', 120, 1050, 2.5, 1.2); m.tube([(90, 1056, z + 13), (150, 1056, z + 13)], 2.1, 'INT_METAL', 10)

# ------------------------------------------------------------------ masque a oxygene
MX, MY = -128., 974.                                          # centre du panneau du masque
def masque_logement(m, B, R, g):
    """panneau gris a deux trappes, puits noir au milieu"""
    o = rect(-196, -46, 912, 968, 26, 6); z = ZT - 3.6
    m.plaque(B, [o], z, ZT + .5, 'PL_PLANCHE_G_CONSOLES', R, tranche=TR, biseau=.7, paroi=NO)
    m.anneaux([(rentre(o, -.1), z + .5), (rentre(o, 3), ZT - 34)], NE); fond(m, rentre(o, 3), ZT - 34)
    m.anneaux([(rentre(o, -2.6), ZT + .45), (rentre(o, -2.4), ZT + 1.5), (rentre(o, -1.2), ZT + 1.9), (rentre(o, .4), ZT + 1.4), (rentre(o, .8), ZT - 3)], NE)                   # levre de caoutchouc
    for a, b, c, d in ((-122, -120.8, 886.5, 911), (-122, -120.8, 969, 998), (-237.5, -18.5, 997.4, 998.6)): m.face(m.pts([(a, c, ZT + .53), (b, c, ZT + .53), (b, d, ZT + .53), (a, d, ZT + .53)]), NO)      # joints des trappes
    for x in (-229, -27):
        for y in (930, 1020): m.tube([(x, y - 13, ZT + .8), (x, y + 13, ZT + .8)], 2.3, 'INT_ACIER_NOIR', 8)                                                            # charnieres
    for x, y in ((-229, 895), (-229, 1053), (-27, 895), (-27, 1053)): visse(m, x, y, ZT + .5, 2.6, a=(x + y) % 90)
def masque(sg):
    """poignees rouges a pincer, flexible annele, voyant de debit et bouton d'essai"""
    m = Maille(); y = 940.
    for q in (-1, 1):
        c = rr(38, 14.5, 5.5, 4); k = Maille(); I = k.anneaux([(rentre(c, 1.5), -16), (c, -12), (rentre(c, -.8), 4), (rentre(c, -.2), 11), (rentre(c, 1.6), 14.2), (rentre(c, 4), 15.4)], 'INT_CONSOLE_GRIP'); k.bouche(I[-1], 'INT_CONSOLE_GRIP')
        for i in range(4): bloc(k, 1.6, 9, 14.6, 16.2, 'INT_CONSOLE_GRIP', -9 + i * 6, 0, .5, .4)
        m.ajoute(k, Matrix.Translation((-76, y + q * 11.5, ZT + 1)) @ Matrix.Rotation(radians(-q * 9), 4, 'X') @ Matrix.Rotation(radians(q * 5), 4, 'Z'))
    bloc(m, 30, 9, ZT - 20, ZT + 6, NE, -76, y, 3, 1)
    m.tube([(-104, y, ZT - 8), (-98, y, ZT + 2), (-88, y, ZT + 6), (-80, y, ZT + 5)], [11, 12, 12, 9], NE, 14)                                                          # raccord
    P = [Vector((x, yy, z)) for x, yy, z in [(-98, y, ZT + 2), (-108, y, ZT + 9), (-124, y + .5, ZT + 15), (-143, y + 1, ZT + 15.5), (-161, y + 1, ZT + 10), (-173, y, ZT - 1), (-179, y, ZT - 16), (-181, y, ZT - 32)]]; Q = []
    for i in range(len(P) - 1):
        a, b, c, d = P[max(0, i - 1)], P[i], P[i + 1], P[min(len(P) - 1, i + 2)]
        for t in (j / 6 for j in range(6)): Q.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    m.tube(Q + [P[-1]], [9.4 if i % 2 else 7.7 for i in range(len(Q) + 1)], NE, 12)
    for x, r, mat, h in ((-196, 7.5, 'INT_PLAF_JAUNE', 1.2), (-168, 5.2, 'INT_BOUTON', 4.2)):
        m.tour([(r + 2.6, ZT + .4), (r + 2.6, ZT + 1.8), (r + 1.8, ZT + 2.6), (r + .3, ZT + 2.6), (r, ZT + 1.2)], 'INT_METAL', 18, x, 1020); m.tour([(r, ZT + .9), (r, ZT + h), (r - .7, ZT + h + .6), (0, ZT + h + .6)], mat, 18, x, 1020)
    l = 'G' if sg > 0 else 'D'; oter('MASQUE_OXYGENE_' + l); poser('MASQUE_OXYGENE_' + l, m if sg > 0 else miroir(m), C0, coll='CK_STRUCTURE'); return tris(m)
def tris(m): return sum(len(f) - 2 for f in m.f)

def feuille():
    f = Feuille('PL_PLANCHE_G_CONSOLES', 4096, 2048, 9.2); R = []
    for sg in (1, -1):
        r = f.place(220, 150 + 26, fond='#6b6e69'); X = lambda x: sg * (x - MX); Y = lambda y: y - MY; g = '#f1eee4'
        r.titre(-52, 52, 68, 'OXYGEN MASK', 4.6); r.texte(X(-196), Y(1005), 'FLOW', 3.4); r.texte(X(-168), Y(1005), 'TEST', 3.4)
        r.texte(X(-76), Y(985), 'SQUEEZE AND PULL', 3.6); r.trait([(X(-76), Y(981)), (X(-76), Y(975))], .5); r.aplat([(X(-76) - 1.6, Y(976)), (X(-76) + 1.6, Y(976)), (X(-76), Y(972.5))])
        r.trous.append([X(-121) - 75, Y(912), X(-121) + 75, Y(968)]); R.append(r)
    for sg, r in zip((1, -1), R):
        v = r.vitre = f.place(100, 17, fond='#6b6e69'); v.titre(-48, 48, 4.4, 'SIDE WINDOW', 4.4, .01); v.texte(sg * 34, -3.6, 'CLOSED', 3.7); v.texte(-sg * 34, -3.6, 'OPEN', 3.7); v.trait([(sg * 20, -3.6), (-sg * 20, -3.6)], .5); v.aplat([(-sg * 23.5, -3.6), (-sg * 19.5, -1.7), (-sg * 19.5, -5.5)][::sg])
    f.ecrit(); return R
def tout():
    R = feuille(); n = 0
    for l, sg, r in (('G', 1, R[0]), ('D', -1, R[1])):
        m = Maille(); flanc(m); dessus(m, sg, r); o = D.objects['CONSOLE_LAT_' + l]; o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0); o.scale = (1, 1, 1)
        poser('CONSOLE_LAT_' + l, m if sg > 0 else miroir(m), C0, coll='CK_STRUCTURE'); a = tris(m); b = masque(sg) + vitre_manette(sg); n += a + b; print('CONSOLE', l, a, 'triangles, masque et manette de vitre', b)
    print('TOTAL', n); dessous()
def dessous():
    """retire la petite face isolee de DESSOUS_PLANCHE, visible entre les pieds"""
    retire_ilots('DESSOUS_PLANCHE', lambda a, b: b.x - a.x < .001 and abs(a.x - 11.75) < .003 and abs(a.y + .35) < .01 and abs(b.y - .35) < .01 and a.z < -.6)
