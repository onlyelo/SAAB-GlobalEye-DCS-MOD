"""Pedales des deux places (palonnier et freins), repose-talons, fentes de plancher. D'apres les images A_02, A_09 et A_10 : plaque de metal quadrillee, trois fenetres hautes, joue mince de chaque cote, plaque lisse et sombre sous chaque talon.
Suppose (non visible) : bras, fente de plancher, charniere du frein, courses. Distance au siege : reglee pour que la jambe d'un pilote de 1,80 m atteigne la pedale."""
from .pieces import *

SOL = -.700; INCL = 35                                        # plancher ; inclinaison de la plaque par rapport a la verticale
CH = (11.879, -.559)                                          # charniere (x, z) au neutre
YP, ECART = .53, .134                                         # axe du siege ; demi-distance entre les deux pedales
L, H, BAS = 128., 120., -6.                                   # plaque : largeur, hauteur, bord bas par rapport a la charniere
COURSE, FREIN = .055, 12.                                     # avance ou recul (m) ; bascule de la pointe au freinage (degres)
ARG = {'G_G': (1607, 9510 + 16), 'G_D': (1608, 9510 + 17), 'D_G': (1617, 9510 + 18), 'D_D': (1618, 9510 + 19)}

def dans(x, y, trous, bord):
    if abs(x) > L / 2 - bord or not BAS + bord < y < BAS + H - bord: return False
    return not any(abs(x - a) < w / 2 + bord and abs(y - b) < h / 2 + bord for a, b, w, h in trous)

def plaque_pedale():
    m = Maille(); haut = BAS + H; f = [(k * 39.5, haut - 23 - 26, 28., 52.) for k in (-1, 0, 1)]
    m.plaque(rr(L, H, 9, 5, 0, BAS + H / 2), [rr(w, h, 6, 4, a, b) for a, b, w, h in f], -3.5, 3.5, 'INT_PEDALE', tranche='INT_PEDALE', biseau=1.4, bt=1.1)
    p, r, n = 4.6, 1.5, int(H / 4.6)                         # quadrillage : petites pointes tronquees, en relief
    for i in range(-14, 15):
        for j in range(n + 1):
            x, y = i * p, BAS + H / 2 + (j - n / 2) * p
            if not dans(x, y, f, 3.2) or y > haut - 12.5 or y < BAS + 9.5 or abs(x) > L / 2 - 6: continue
            c = lambda q, z: [(x - q, y - q, z), (x + q, y - q, z), (x + q, y + q, z), (x - q, y + q, z)]
            I = m.anneaux([c(r + .35, 3.45), c(r * .8, 4.4)], 'INT_PEDALE'); m.face(I[-1], 'INT_PEDALE_POINTE')
    m.anneaux([(rentre(rr(L, H, 9, 5, 0, BAS + H / 2), 5), -3.5), (rentre(rr(L, H, 9, 5, 0, BAS + H / 2), 5), -9), (rentre(rr(L, H, 9, 5, 0, BAS + H / 2), 8), -9), (rentre(rr(L, H, 9, 5, 0, BAS + H / 2), 8), -3.5)], 'INT_PEDALE')   # nervure au dos
    for y, z, r in ((haut - 5.2, -4.4, 8.2), (BAS + 3.4, -2.2, 5.6)): m.tube([(-L / 2 + 1.5, y, z), (-L / 2 + 3, y, z), (L / 2 - 3, y, z), (L / 2 - 1.5, y, z)], [r - 1.5, r, r, r - 1.5], 'INT_PEDALE', 24)   # bord du haut roule (l'avant du pied s'y appuie), petit roule en bas
    for s in (-1, 1): m.boite(9, 22, -13, -3.4, 'INT_ACIER_NOIR', s * 44, 0, 2, .6)                                                                                       # pattes de la charniere
    return m

def bras(C):
    """chariot : deux joues minces, axe de charniere, bras coude qui descend dans le plancher"""
    m = Maille(); X = L / 2 + 2.5
    P = [(-20, -30), (-20, 4), (40, 6.5), (96, 6.5), (108, 4), (115, -4), (117, -14), (117, -20), (111, -22), (70, -22), (20, -30)]   # (hauteur, profondeur)
    for s in (-1, 1):
        a, b = s * X, s * (X + 3); r = lambda x, d: [(x, y, z) for y, z in rentre(P, d)]
        A = [r(a, .6), r(a, 0), r(b, 0), r(b, .6)]; A[0] = [(a - s * .5, y, z) for _, y, z in A[0]]; A[-1] = [(b + s * .5, y, z) for _, y, z in A[-1]]
        if s < 0: A = [k[::-1] for k in A]
        I = m.anneaux(A, 'INT_PEDALE'); m.face(I[-1], 'INT_PEDALE'); m.face(I[0][::-1], 'INT_PEDALE')
        m.tube([(s * (X + 3), 0, -12), (s * (X + 6.5), 0, -12)], 6.5, 'INT_ACIER_NOIR', 6)
    m.tube([(-X - 1, 0, -12), (X + 1, 0, -12)], 5.5, 'INT_METAL', 16)
    k = C.local((CH[0] + .100, 0, SOL - .06)); q = C.local((CH[0] + .083, 0, SOL + .06)); k = (0, k.y, k.z); q = (0, q.y, q.z)
    m.tube([(0, -2, -14), (0, -14, -34), tuple((a + b) / 2 for a, b in zip((0, -14, -34), q)), q, k], [13, 14, 12.5, 12, 12], 'INT_ACIER_NOIR', 16)
    m.boite(46, 30, -30, -8, 'INT_ACIER_NOIR', 0, -2, 5, 1.2)
    return m

def sol_place(l, s):
    """repose-talons (plan lisse qui monte vers la pedale) et fentes des bras, une piece par place"""
    y0 = s * YP; m = Maille(); C = Cadre((11.75, y0, SOL), axes=((0, -1, 0), (1, 0, 0), (0, 0, 1)))   # x a droite, y vers l'avant, z en haut
    for q in (-1, 1):
        x = q * ECART * 1000; a, b, w = -112., 108., 118.; z = lambda y: 3 + (y - a) * .30
        c = rr(w, b - a, 9, 5, x, (a + b) / 2); R = [[(p[0], p[1], h(p[1])) for p in rentre(c, d)] for d, h in ((0, lambda y: -1), (0, lambda y: z(y) - 1.6), (.5, lambda y: z(y) - .5), (1.6, z))]
        I = m.anneaux(R, 'INT_REPOSE_TALON'); m.face(I[-1], 'INT_REPOSE_TALON')
        for k in range(7):                                    # stries antiderapantes, en haut de la rampe
            y = b - 14 - k * 7; m.anneaux([[(x - 46, y + d, z(y + d) + h), (x + 46, y + d, z(y + d) + h)] for d, h in ((-1.6, 0), (-.8, .9), (.8, .9), (1.6, 0))], 'INT_REPOSE_TALON', ferme=False)
        cy = (CH[0] + .092 - 11.75) * 1000; e = rr(52, 206, 12, 5, x, cy); t = rr(29, 172, 14, 5, x, cy)
        m.plaque(e, [t], 0, 9, 'INT_ACIER_NOIR', tranche='INT_ACIER_NOIR', biseau=2, bt=1); m.face(m.pts([(p[0], p[1], 1.2) for p in t]), 'INT_NOIR')
        for d in (-1, 1): m.anneaux([[(x + d * 14.6, cy - 84, 7.5), (x + d * 14.6, cy + 84, 7.5)][::d], [(x + d * .5, cy - 84, 5.5), (x + d * .5, cy + 84, 5.5)][::d]], 'INT_LEVRE', ferme=False)   # levres souples
        for u, v in ((-20, -92), (20, -92), (-20, 92), (20, 92)): vis(m, x + u, cy + v, 3, 35, 9)
    oter('REPOSE_PIEDS_' + l); poser('REPOSE_PIEDS_' + l, m, C, coll='CK_STRUCTURE')

def barre(s):
    """barre ronde fixe sous le bord de la planche, au-dessus des deux pedales, pour poser les pieds (A_02, A_09, A_10)"""
    l = 'G' if s > 0 else 'D'; C = Cadre((11.911, s * .427, -.066)); m = Maille(); a = 165.
    m.tube([(-a, 0, 0), (-a + 1.2, 0, 0), (a - 1.2, 0, 0), (a, 0, 0)], [7.3, 8.5, 8.5, 7.3], 'INT_BARRE', 28)
    for x in (-a + 5, a - 5): m.tube([(x - 4, 0, 0), (x - 3, 0, 0), (x + 3, 0, 0), (x + 4, 0, 0)], [9.2, 10.2, 10.2, 9.2], 'INT_ACIER_NOIR', 28)         # colliers
    for x in (-a + 5, 0, a - 5): k = Maille(); k.boite(9, 26, -16, -2, 'INT_ACIER_NOIR', x, 9, 1.5, .5); m.ajoute(k)                                      # pattes, cachees par le bourrelet
    poser('BARRE_PIEDS_' + l, m, C, coll='CK_PLANCHE')

def pedales():
    pl = plaque_pedale()
    for l, s in (('G', 1), ('D', -1)):
        sol_place(l, s); barre(s)
        for c, q in (('G', 1), ('D', -1)):
            n = f'{l}_{c}'; a, af = ARG[n]; C = Cadre((CH[0], s * YP + q * ECART, CH[1]), INCL); o = poser('CK_PALONNIER_' + n, bras(C), C, coll='CK_COMMANDES'); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0); o.scale = (1, 1, 1)
            p = o.location.copy(); av = Vector((-q * COURSE, 0, 0))                    # +1 = palonnier a droite : la pedale droite avance (l'ancienne animation allait a l'envers)
            for k, v in dict(cmd='direction', arg=a, axe=[0., 1., 0.], glisse=list(av), deg=0.).items(): o[k] = v
            action(o, f'{a}_CK_PALONNIER_{n}', 'location', ((0, p - av), (100, p), (200, p + av)))
            f = poser('CK_PEDALE_' + n, pl, C, coll='CK_COMMANDES', parent=o); f.location = (0, 0, 0); f.rotation_mode = 'QUATERNION'
            for k, v in dict(cmd='frein_' + c.lower(), arg=af, axe=[0., 1., 0.], deg=FREIN).items(): f[k] = v
            action(f, f'{af}_CK_PEDALE_{n}', 'rotation_quaternion', [(100 + 25 * i, Quaternion((0, 1, 0), radians(FREIN * i / 4))) for i in range(5)])
            f.rotation_quaternion = (1, 0, 0, 0)
def tout(): pedales()
