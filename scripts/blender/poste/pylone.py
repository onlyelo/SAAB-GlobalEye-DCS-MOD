"""Pylone central. Places relevees sur l'image A15 redressee (437 mm du bas des claviers au bas des panneaux) et B12, A09, C03.
Repere C : X de -226 a 226 (bord des panneaux), Y vers l'avant. Pente 11,2 degres et ecran du bas a 28 degres, mesures sur la photo d'un Global 6500 (D03). Chaque panneau (Pan) est dessine en mm depuis son coin haut gauche, y vers le bas."""
from .pieces import *
_c, _s = cos(radians(11.2)), sin(radians(11.2)); C = Cadre((11.2415, 0, -.24905), axes=((0, -1, 0), (_c, 0, _s), (-_s, 0, _c)))
E4 = Cadre((11.7867, 0, -.1004), axes=((0, -1, 0), (.88295, 0, .46947), (-.46947, 0, .88295)))      # ecran du bas
XG, XM, XD, LP = -226., -74.5, 77., 149.      # bord gauche des trois colonnes, largeur d'un panneau
AV, VERT, AMBRE = (-1, 0, 0), '#58ff62', '#ffb347'        # AV : axe d'un levier qui part vers l'avant
T3 = lambda x, y, z=0: Matrix.Translation((x, y, z))
F = []                                         # feuilles, dans l'ordre de remplissage

# ------------------------------------------------------------------ outils
def place(w, h, **k):
    for f in (F[2], F[0], F[1]):                  # la troisieme est plus fine : les legendes des touches d'abord
        e = f.lx, f.ly, f.lh
        try: return f.place(w, h, **k)
        except AssertionError: f.lx, f.ly, f.lh = e
    raise AssertionError(('feuilles pleines', w, h))
RESERVE = {}
PLANS = (0, ((149, 175), (149, 175), (98, 192))), (0, ((149, 175), (149, 154.5), (99, 144))), (1, ((47, 240), (149, 126), (48.5, 144), (149, 98))), (1, ((149, 98), (149, 98))), (1, ((149, 57), (149, 46))), (2, ((202, 109), (98, 47))), (2, ((149, 73.5), (149, 49)))
def reserve():
    """grandes plaques d'abord, par rangees : le reste des feuilles est pour les touches"""
    RESERVE.clear()
    for i, rang in PLANS:
        f = F[i]
        if f.lh: f.lx, f.ly, f.lh = 4, f.ly + f.lh + 6, 0
        for w, h in rang: RESERVE.setdefault((w, h), []).append(f.place(w, h, 0, -h))
class Pan:
    def __init__(s, w, h, feuille=None, fond=GRIS, genre='plaque'): s.w, s.h, s.r, s.T, s.k, s.vis = w, h, RESERVE[w, h].pop(0), [], Maille(), []; s.r.fond, s.r.genre = fond, genre
    def t(s, x, y, t, h=3, a='m', **k): s.r.texte(x, -y, t, h, a, **k); return s
    def l(s, P, e=.45, **k): s.r.trait([(x, -y) for x, y in P], e, **k); return s
    def arc(s, x, y, r, a0, a1, e=.45): s.r.arc(x, -y, r, a0, a1, e); return s
    def titre(s, x0, x1, y, t, h=3.6): s.r.titre(x0, x1, -y, t, h); return s
    def ombre(s, x, y, r): s.r.trous.append([x - r, -y - r, x + r, -y + r])
    def trou(s, c, ombre=True):
        s.T.append(c)
        if ombre: s.r.trous.append([f(p[i] for p in c) for f in (min, max) for i in (0, 1)])
    def dzus(s, *P):
        for i, (x, y) in enumerate(P): s.r.trous.append([x - 4.6, -y - 4.6, x + 4.6, -y + 4.6]); s.vis.append((x, y, 8 + (i * 37 + int(x * 3 + y)) % 26))
    def contour(s, r):
        """bord de la plaque, avec l'encoche ronde de chaque vis quart de tour"""
        c = [(r, -s.h), (s.w - r, -s.h), (s.w, -s.h + r)]; R = 4.9
        for x, y, _ in sorted((v for v in s.vis if v[0] > s.w / 2), key=lambda v: -v[1]): c += [(s.w, -y - R)] + [(x - R * sin(pi * i / 8), -y - R * cos(pi * i / 8)) for i in range(9)] + [(s.w, -y + R)]
        c += [(s.w, -r), (s.w - r, 0), (r, 0), (0, -r)]
        for x, y, _ in sorted((v for v in s.vis if v[0] < s.w / 2), key=lambda v: v[1]): c += [(0, -y + R)] + [(x + R * sin(pi * i / 8), -y + R * cos(pi * i / 8)) for i in range(9)] + [(0, -y - R)]
        return c + [(0, -s.h + r)]
    def fin(s, z0=-4.5, z1=0, r=1.0, contour=None, **k):
        c = contour or s.contour(r); s.k.plaque(c, s.T, z0, z1, s.r.f.nom, s.r, biseau=.45, **k)
        for x, y, a in s.vis: dzus(s.k, x, -y, a, z1)
        return s.k
def dzus(m, x, y, a, z=0):
    k = Maille(); k.plaque(cercle(3.95, 14), [rr(1.15, 6.2, .3, 1)], -1.8, 0, 'INT_ACIER_NOIR', tranche='INT_ACIER_NOIR', biseau=.5, bt=.12, paroi='INT_NOIR'); k.face(k.pts([(-1, -4, -1.1), (1, -4, -1.1), (1, 4, -1.1), (-1, 4, -1.1)]), 'INT_NOIR')
    c = cercle(4.6, 12); k.face(k.pts([(p[0], p[1], -3.5) for p in c]), 'INT_NOIR'); m.ajoute(k, T3(x, y, z - .35) @ Matrix.Rotation(radians(-a), 4, 'Z'))
def cruci(m, x, y, z=0, r=2.6, a=20):
    k = Maille(); k.tour([(r + .35, .02), (r + .3, .05), (r, .05), (r * .94, .5), (0, .75)], 'INT_ACIER_NOIR', 12)
    for q in (0, 90):
        M = Matrix.Rotation(radians(q + a), 3, 'Z'); k.face(k.pts([M @ Vector(p) for p in ((-r * .62, -.33, .8), (r * .62, -.33, .8), (r * .62, .33, .8), (-r * .62, .33, .8))]), 'INT_NOIR')
    m.ajoute(k, T3(x, y, z))
def boulon(m, x, y, z=0, r=3.7):
    m.tour([(r + .5, z), (r + .5, z + .5), (r, z + .7), (r, z + 2), (r - .5, z + 2.5), (r * .62, z + 2.5)], 'INT_ACIER_NOIR', 22, x, y); c = cercle(r * .62, 6, x, y); m.anneaux([(c, z + 2.5), (c, z + .9)], 'INT_NOIR'); m.face(m.pts([(p[0], p[1], z + .95) for p in c]), 'INT_NOIR')
def tire(m, poly, a0, a1, mat, bout=None, b=.8):
    """profil (y, z) sens inverse des aiguilles vu de la droite, tire de X = a0 a a1, aretes cassees"""
    A = [(rentre(poly, b), a0), (rentre(poly, b * .3), a0 + b * .3), (poly, a0 + b), (poly, a1 - b), (rentre(poly, b * .3), a1 - b * .3), (rentre(poly, b), a1)]
    I = m.anneaux([[(a, p[0], p[1]) for p in c] for c, a in A], mat); m.face(I[-1], bout or mat); m.face(I[0][::-1], bout or mat); return m
def loft(m, S, mat, dessus=True, n=3):
    """S : [(cx, cy, w, h, r, z)] sections rondes a plat, du bas vers le haut"""
    I = m.anneaux([(rr(w, h, r, n, cx, cy), z) for cx, cy, w, h, r, z in S], mat)
    if dessus: m.face(I[-1], mat)
    return m
def touche_c(c, haut=3.2, r=None, corps='INT_BOUTON'):
    m = Maille(); I = m.anneaux([(c, -4), (c, haut - .7), (rentre(c, .2), haut - .2), (rentre(c, .65), haut), (rentre(c, 1.15), haut - .25)], corps); m.bouche(I[-1], r.f.nom if r else corps, r); return m
FACES = {}
def face(t, w, h, ht=None, rond=False, dessin=None, fond=NOIR, **k):
    """legende d'une touche ; la meme image sert a toutes les touches pareilles"""
    c = (t, w, h, ht, rond, fond, str(k))
    if c in FACES: return FACES[c]
    r = FACES[c] = place(w - 2.2, h - 2.2, genre='rond' if rond else 'touche', fond=fond)
    if dessin: dessin(r)
    else:
        L = t.split('\n'); ht = ht or (4. if len(L) == 1 else 3.4)
        for i, l in enumerate(L): r.texte(0, ((len(L) - 1) / 2 - i) * ht * 1.27, l, ht, larg=w - 2.9, **k)
    return r
def cle(nom, x, y, t, w=13.4, h=10.6, c=None, z=0, rond=False, dessin=None, ht=None, haut=3.2, fixe=None, **P):
    r = face(t, w, h, ht, rond, dessin); m = touche_c(cercle(w / 2, 20) if rond else rr(w, h, 1.3, 2), haut, r)
    if fixe: fixe.ajoute(m, T3(x, y, z)); return
    return commande(nom, m, c or C, x, y, z, saillie=haut, course=1.2, **P)
def temoin(nom, o, x, y, z, w=5, h=1.2, mat='INT_VERT', r=None):
    """voyant pose sur une piece mobile : barre de couleur, ou legende (r) invisible eteinte"""
    m = Maille(); c = rr(w, h, .4, 1); I = m.anneaux([(c, -.4), (c, .1), (rentre(c, .15), .2)], r.f.nom if r else mat)
    if r: m = Maille(); I = [m.pts([(p[0], p[1], .04) for p in c])]
    m.bouche(I[-1], r.f.nom if r else mat, r); q = poser('LED_' + nom, m, C, x, y, z, parent=o); q['lampe'] = int(o['lampe']); o['voyant'] = 1; return q
def legende(t, w, h, col=VERT, ht=3.):
    c = ('L', t, w, h, col)
    if c not in FACES: r = FACES[c] = place(w, h, genre='touche'); r.trait([(-w / 2 + .5, -h / 2 + .5), (w / 2 - .5, -h / 2 + .5), (w / 2 - .5, h / 2 - .5), (-w / 2 + .5, h / 2 - .5)], .35, col='#2c322c', emi=col, ferme=True).texte(0, 0, t, ht, col='#2c322c', emi=col, larg=w - 2)
    return FACES[c]
def korry(nom, x, y, t, etat, w=21, h=17, col=VERT, fond=NOIR, **P):
    """poussoir carre : fonction en haut (retroeclairee), etat en bas (voyant)"""
    r = face(t + '|' + etat, w, h, None, False, lambda r: [r.texte(0, (h * .2 if etat else 0) + ((len(t.split('\n')) - 1) / 2 - i) * 3.9, l, 3.5, larg=w - 3.6) for i, l in enumerate(t.split('\n'))], fond)
    o = commande(nom, touche_c(rr(w, h, 1.2, 2), 4, r), C, x, y, saillie=4, course=1.6, **P)
    if etat: temoin(nom, o, 0, -h * .23, 3.72, w - 6, 5, r=legende(etat, w - 6, 5, col))
    return o
def molette(r=7, h=11, trait=True, n=28):
    """bouton rond lisse, trait blanc sur le dessus et le flanc"""
    m = Maille(); m.tour([(r, .3), (r, h * .3), (r * .95, h - .9), (r * .9, h - .25), (r * .82, h), (0, h)], 'INT_BOUTON', n)
    if trait: m.face(m.pts([(-.45, r * .15, h + .04), (.45, r * .15, h + .04), (.45, r * .84, h + .04), (-.45, r * .84, h + .04)]), 'INT_GRAVURE'); m.face(m.pts([(-.45, r * .86, h + .02), (.45, r * .86, h + .02), (.45, r * .955, h - .8), (-.45, r * .955, h - .8)]), 'INT_GRAVURE')
    return m
def index(r=7.5, h=12, bec=2.8):
    """bouton a crete : jupe ronde, barrette qui depasse en pointe, trait blanc"""
    m = Maille(); m.tour([(r, .3), (r, 2.6), (r * .93, 3.6), (r * .8, h * .55), (0, h * .55)], 'INT_BOUTON', 24); a = r * .52
    c = [(a * .62, r + bec), (-a * .62, r + bec), (-a, r * .3), (-a * 1.05, -r * .55), (-a * .6, -r * .92), (a * .6, -r * .92), (a * 1.05, -r * .55), (a, r * .3)]; I = m.anneaux([(c, 1.6), (c, h - 1), (rentre(c, .3), h - .3), (rentre(c, 1), h)], 'INT_BOUTON'); m.bouche(I[-1], 'INT_BOUTON')
    m.face(m.pts([(-.45, r * .1, h + .05), (.45, r * .1, h + .05), (.45, r + bec - 1.2, h + .05), (-.45, r + bec - 1.2, h + .05)]), 'INT_GRAVURE'); return m
AXE = dict(typ='AXE', genre='ROT', deg=-270., cles=[0., -.5, 1., .5], vmin=0., vmax=1., pas=.05)
BASC = dict(typ='BASCULE2', genre='TOG', deg=36., cles=[0., -.5, 1., .5], vmin=0., vmax=1., pas=1.)
BASC3 = dict(typ='BASCULE3', genre='TOG', deg=44., cles=[-1., -.5, 1., .5], vmin=-1., vmax=1., pas=1.)
def neuf(nom, arg, titre, systeme, effet=False, **P):
    """reglages d'une commande nouvelle ; rien si elle existe deja avec un autre auteur"""
    return dict(arg=arg, titre=titre + ('' if effet else ' (sans effet)'), systeme=systeme, **P)
def tourner(nom, a0, a1):
    """poussoir du jeu, mais piece qui tourne : seule l'animation change"""
    o = D.objects['CK_' + nom]; o.location = o.location.copy(); L = o.location.copy(); action(o, f"{int(o['arg'])}_CK_{nom}", 'rotation_quaternion', [(100 + 10 * i, Quaternion(C.n, radians(a0 + (a1 - a0) * i / 10))) for i in range(11)]); o.location = L
def glisser(nom, course):
    o = D.objects['CK_' + nom]; o.rotation_quaternion = (1, 0, 0, 0); L = o.location.copy(); action(o, f"{int(o['arg'])}_CK_{nom}", 'location', ((100, L), (200, L - C.n * course / 1000))); o.location = L
def clic(nom, x, y, z, demi=None):
    t = D.objects['PTR_' + nom]; t.location = C.v(x, y, z)
    if demi: t.empty_display_size = demi / 1000

# ------------------------------------------------------------------ claviers
def d_lettre(t, cadre=False, barre=False):
    def f(r):
        r.texte(0, 0, t, 6.1 if not cadre else 5.4)
        if cadre: r.trait([(-3.7, -3.7), (3.7, -3.7), (3.7, 3.7), (-3.7, 3.7)], .5, ferme=True)
        if barre: r.trait([(-2.2, -3.1), (2.2, 3.1)], .6)
    return f
def d_fleche(a):
    def f(r):
        k, s = cos(radians(a)), sin(radians(a)); R = lambda x, y: (x * k - y * s, x * s + y * k); r.trait([R(-3.5, 0), R(2.2, 0)], .75).aplat([R(1.2, 1.7), R(1.2, -1.7), R(3.9, 0)], emi='#ffd9a3')
    return f
def d_direct(r): r.texte(-.9, 0, 'D', 5.6).trait([(-3.6, 0), (3, 0)], .65).aplat([(2.2, 1.5), (2.2, -1.5), (4.8, 0)], emi='#ffd9a3')
def d_point(r): r.arc(0, 0, .45, 0, 360, .9)
def d_enter(r):
    for i, l in enumerate('ENTER'): r.texte(0, 7.6 - 3.8 * i, l, 3.1)
def clavier(fixe):
    p = Pan(LP, 126, F[1]); a, b = 10.4, 10.4; Y = [53.3, 65.9, 78.4, 91.]; X = [9.5, 22, 34.4, 46.9, 59.4, 71.9, 84.3, 97, 110, 123]
    K = [('08', 11.8, 37.6, 14, 10.6, 'MSG', {}), ('02', 29.6, 37.6, 14, 10.6, 'ROUTE', dict(ht=3.6)), ('01', 47.7, 37.6, 14, 10.6, 'FMS', {}), ('03', 65.8, 37.6, 14, 10.6, 'D>', dict(dessin=d_direct)), ('04', 83.6, 37.6, 14, 10.6, 'DEP/\nARR', {}), ('CNCL', 117.5, 37.6, 14, 10.6, 'CNCL', {}), ('10', 135.6, 37.6, 14, 10.6, 'EXEC', {})]
    n = 11
    for i, l in enumerate(('ABCDEFG123', 'HIJKLMN456', 'OPQRSTU789')):
        for j, t in enumerate(l): K.append((str(n), X[j], Y[i], 11.8 if j > 6 else a, 11.8 if j > 6 else b, t, dict(rond=j > 6, dessin=d_lettre(t, t in 'ENSW')))); n += 1
    for k, x, t, q in ((41, 0, 'V', dict(dessin=d_lettre('V'))), (42, 1, 'W', dict(dessin=d_lettre('W', True))), (43, 2, 'X', dict(dessin=d_lettre('X'))), (44, 3, 'Y', dict(dessin=d_lettre('Y'))), (45, 4, 'Z', dict(dessin=d_lettre('Z'))), (47, 5, 'SP', dict(ht=4.)), (46, 6, '/', dict(dessin=d_lettre('/'))), (50, 7, '.', dict(rond=True, dessin=d_point)), (49, 8, '0', dict(rond=True, dessin=d_lettre('0', barre=True))), (48, 9, '+/-', dict(rond=True, ht=4.2))): K.append((str(k), X[x], Y[3], 11.8 if x > 6 else a, 11.8 if x > 6 else b, t, q))
    K += [('ENTER', 136.6, 57.4, 11, 22.4, 'ENTER', dict(dessin=d_enter)), ('09', 136.6, 76, 11, 10.6, 'CLR/\nDEL', dict(ht=2.8)), ('MEM', 136.6, 91, 11.8, 11.8, 'MEM', dict(rond=True, ht=3.2)), ('CAS', 24.5, 106, 14, 10.4, 'CAS', {}), ('CNS', 40.8, 106, 14, 10.4, 'CNS', {}), ('CHART', 24.5, 117.6, 14, 10.4, 'CHART', dict(ht=3.6)), ('ECL', 40.8, 117.6, 14, 10.4, 'ECL/\nSYS', {}),
          ('GCH', 59, 111.8, 10.4, 10.4, '<', dict(dessin=d_fleche(180))), ('HAUT', 71.8, 106, 10.4, 10.4, '^', dict(dessin=d_fleche(90))), ('BAS', 71.8, 117.6, 10.4, 10.4, 'v', dict(dessin=d_fleche(-90))), ('DRT', 84.6, 111.8, 10.4, 10.4, '>', dict(dessin=d_fleche(0))), ('PREV', 102.6, 111.8, 14, 10.4, 'PREV', {}), ('NEXT', 120.6, 111.8, 14, 10.4, 'NEXT', {})]
    G = dict(CNCL='SYSTEME_30', ENTER='SYSTEME_29', CAS='SYSTEME_31', CNS='SYSTEME_14', CHART='SYSTEME_16', ECL='SYSTEME_15', HAUT='SYSTEME_27', BAS='SYSTEME_28')      # fonctions deja en service, sur le clavier du pilote
    NEUVES = ['CNCL', 'ENTER', 'CAS', 'CNS', 'CHART', 'ECL', 'HAUT', 'BAS']; T = dict(CNCL='CNCL', ENTER='ENTER', CAS='CAS', CNS='CNS', CHART='CHART', ECL='ECL/SYS', HAUT='fleche haut', BAS='fleche bas', MEM='MEM', GCH='fleche gauche', DRT='fleche droite')
    for i, (s, ox, cote) in enumerate((('G', XG, 'gauche'), ('D', XD, 'droit'))):
        for k, x, y, w, h, t, q in K:
            if k.isdigit(): nom, P = f'CLAVIER_{s}_{k}', {}
            elif k in ('PREV', 'NEXT'): nom = f'CLAVIER_{s}_{k}'; P = dict(arg=5564 + 2 * i + (k == 'NEXT'), titre=f"Clavier {cote} : point {'suivant' if k == 'NEXT' else 'précédent'}", systeme='ECRANS')
            elif s == 'G' and k in G: nom, P = G[k], {}
            else: nom = f'FMS_{s}_{k}'; P = neuf(nom, 9420 + NEUVES.index(k) if k in NEUVES else {'MEM': 9428, 'GCH': 9430, 'DRT': 9432}[k] + i, f'Clavier {cote} {T[k]}', 'ECRANS')
            cle(nom, ox + x, 411 - y, t, w, h, **q, **P)
    for k, x, y, w, h, t, q in K: p.trou(cercle(w / 2 + .5, 16, x, -y) if q.get('rond') else rr(w + 1, h + 1, 1.5, 1, x, -y))
    p.trou(rr(86, 11, .8, 2, 75, -17)); p.trou(rr(12, 1.5, .5, 1, 135.9, -27.2), False); p.dzus((5, 14.5), (144, 14.5), (5, 113), (144, 113)); k = p.fin()
    c = rr(86, 11, .8, 2, 75, -17); k.anneaux([(c, -.4), (c, -2.2)], 'INT_NOIR'); k.face(k.pts([(q[0], q[1], -1.7) for q in c]), 'INT_VERRE_FMS'); k.boite(13, 2.5, -3, -1, 'INT_NOIR', 135.9, -27.2)
    for ox in (XG, XD): fixe.ajoute(k, T3(ox, 411))

# ------------------------------------------------------------------ panneau GND LIFT DUMP / EVENT
def puits(m, x, y, r, z=0, mat='INT_BOTTE'):
    """collerette et soufflet d'un basculeur, dans un trou de rayon r"""
    m.tour([(r, z - .3), (r - .5, z - 3.5), (r * .72, z - 3.2), (r * .45, z - 1.2), (r * .3, z + .4), (0, z + .4)], mat, 16, x, y)
def evenement(fixe):
    p = Pan(LP, 57, F[0]); p.t(37, 5.5, 'GND LIFT', 3.9).t(37, 10.8, 'DUMP', 3.9).t(110.8, 5.5, 'EVENT', 3.9); y = 28
    p.arc(37, y, 8.9, 0, 360, .75).arc(110.8, y, 8.9, 0, 360, .75); p.trou(cercle(7.8, 28, 37, -y)); p.trou(cercle(7.6, 28, 110.8, -y)); p.t(48, y - 9.3, 'MANUAL', 3.3, 'g').t(48, y - 5.3, 'ARM', 3.3, 'g').t(48, y + .8, 'AUTO', 3.3, 'g').t(48, y + 8.6, 'OFF', 3.3, 'g'); p.dzus((5, 14.5), (144, 37))
    k = p.fin(); puits(k, 37, -y, 7.8, mat='INT_NOIR'); m = Maille(); m.tour([(2.2, -2), (2.4, 5), (4.1, 7), (4.4, 15.5), (3.9, 17.3), (2.6, 18), (0, 18)], 'INT_CHROME', 22)
    commande('GND_LIFT_DUMP', m, C, XM + 37, 411 - y, -1, saillie=15, taille=6, axe=AV, noms='ARRET|AUTO|ARME MANUEL', defaut=0., **BASC3, **neuf('', 9400, 'Aerofreins au sol, armement', 'COMMANDES_VOL'))
    m = Maille(); m.tour([(7.1, -4), (7.1, 1.6), (6.7, 2.3), (6, 2.4), (5.4, 1.9), (0, 1.6)], 'INT_BOUTON', 32); o = commande('ENREGISTREUR', m, C, XM + 110.8, 411 - y, saillie=2, course=1.4); temoin('ENREGISTREUR', o, 0, 0, 1.75, 8, 4, r=legende('MARK', 8, 4, VERT, 2.2)); fixe.ajoute(k, T3(XM, 411))

# ------------------------------------------------------------------ pave curseur et repose-main
def curseur(fixe):
    y0 = 281; p = Pan(LP, 154.5, F[0]); p.dzus((4.8, 14), (144.2, 14), (4.8, 141), (144.2, 141)); th = math.atan2(17, 137); LR = 137 / cos(th)
    # rampe
    pied = [(10.5, -3)] + [(10.5 + 15.5 * t, -3 - 137 * t) for t in (.25, .5, .75, .95)] + [(27, -147), (33, -150.5), (45, -151.5), (75, -152), (105, -151.5), (122, -149), (133, -144), (136, -137)] + [(137.5 - 1.5 * (1 - t), -3 - 137 * (1 - t)) for t in (.05, .25, .5, .75)] + [(137.5, -3)]
    haut = [(11.5, 0)] + [(11.5 + 16.5 * t, -LR * t) for t in (.25, .5, .75, .92)] + [(29.5, -133.5), (33.5, -137), (45, -LR), (75, -LR), (90, -LR), (99, -137), (103, -133.5), (105, -127)] + [(136.5 - 31.5 * (1 - t), -LR * (1 - t)) for t in (.05, .25, .5, .75)] + [(136.5, 0)]
    p.trou([(x, y) for x, y in pied], False); R = T3(0, -3) @ Matrix.Rotation(-th, 4, 'X'); g = Maille(); T = []
    class U: uv = staticmethod(lambda X, Y: p.r.uv(X, Y - 3))
    yy = lambda y: -(y - 3) / cos(th); fl = lambda P: P if aire(P) > 0 else P[::-1]
    pent = {'GCH': fl([(-5.2, 0), (-1.2, -5.6), (4.6, -5.6), (4.6, 5.6), (-1.2, 5.6)]), 'DRT': fl([(5.2, 0), (1.2, -5.6), (-4.6, -5.6), (-4.6, 5.6), (1.2, 5.6)]), 'BAS': fl([(0, -5.2), (-5.8, -1), (-5.8, 4.4), (5.8, 4.4), (5.8, -1)])}
    fle = {'GCH': [(1.4, 3.4), (-2.4, 0), (1.4, -3.4)], 'DRT': [(-1.4, 3.4), (2.4, 0), (-1.4, -3.4)], 'BAS': [(-3.4, 1.4), (0, -2.4), (3.4, 1.4)]}
    pos = {'GCH': (97, 18.5), 'DRT': (114.5, 18.5), 'BAS': (105.75, 34.5)}
    p.t(105.75, 8, 'DSPL SEL', 3.5).arc(48, 18, 10.6, -52, 58, .55).arc(48, 18, 10.6, 122, 232, .55); p.r.arrondi(48, -18, 12.6, 90, 'DATA', 2.9)
    for k, (x, y) in pos.items(): T.append(rentre([(a + x, b + yy(y)) for a, b in pent[k]], -.5))
    for x, y, w, h in ((31.7, 41, 14.4, 10.4), (69.7, 41, 14.4, 10.4)): T.append(rr(w + 1, h + 1, 1.5, 2, x, yy(y)))
    T.append(cercle(8.6, 28, 48, yy(18))); g.plaque(fl(haut), T, -3.5, 0, p.r.f.nom, U, biseau=.35, bt=.25); g.boite(80, 40, -8, -6, 'INT_NOIR', 70, yy(24))
    g.bouge(R); H = [R @ Vector((x, y, -.1)) for x, y in haut]; M1 = [Vector((h.x + (q[0] - h.x) * .30, h.y + (q[1] - h.y) * .30, h.z * .86)) for h, q in zip(H, pied)]; M2 = [Vector((h.x + (q[0] - h.x) * .82, h.y + (q[1] - h.y) * .82, h.z * .13)) for h, q in zip(H, pied)]
    g.anneaux([[(q[0], q[1], -.3) for q in pied], M2, M1, H], 'INT_FLANC', ferme=False)
    a, b, d = R @ Vector((136.5, 0, 0)), R @ Vector((105, -127, 0)), Vector((136, -119, -1)); nf = (a - b).cross(d - b); nf = (nf if nf.z > 0 else -nf).normalized(); vf = (a - b).normalized(); pf = b + (a - b) * .16 + (d - b) * .42; pf -= nf * (pf - b).dot(nf)
    # repose-main
    def oeuf(k, z, dx=0, dy=0): return [(70 + dx + 43 * k * math.copysign(abs(cos(t)) ** .86, cos(t)) * (1 + .05 * sin(t)), -119 + dy + 50 * k * math.copysign(abs(sin(t)) ** .9, sin(t)), z + 4.5 * (.5 - .5 * sin(t)) * k) for t in (2 * pi * i / 44 for i in range(44))]
    I = g.anneaux([oeuf(.62, 15), oeuf(.9, 16.5), oeuf(.985, 20), oeuf(1, 24), oeuf(.985, 27.5), oeuf(.94, 31), oeuf(.85, 34.2), oeuf(.68, 37.2), oeuf(.45, 39.2), oeuf(.2, 40.1)], 'INT_REPOSE_MAIN'); g.face(I[-1], 'INT_REPOSE_MAIN'); g.face(I[0][::-1], 'INT_NOIR')
    g.tube([oeuf(1.004, 22.6)[i % 44] for i in range(45)], .28, 'INT_NOIR', 4, False)
    k = p.fin(); k.ajoute(g)
    for i, (s, ox) in enumerate((('G', XG), ('D', XD))):
        fixe.ajoute(k, T3(ox, y0)); cr = Cadre(C.p(ox, y0 - 3), axes=(C.d, C.h * cos(th) - C.n * sin(th), C.n * cos(th) + C.h * sin(th))); cote = ('gauche', 'droit')[i]; W = lambda v: C.d * v.x + C.h * v.y + C.n * v.z; cf = Cadre(C.p(ox + pf.x, y0 + pf.y, pf.z), axes=(W((yf := Vector((0, 1, 0)) - nf * nf.y).normalized().cross(nf)), W(yf.normalized()), W(nf)))
        cle(f'CURSEUR_{s}_RETOUR', 31.7, yy(41), 'ESC', 14.4, 10.4, c=cr); cle(f'CURSEUR_{s}_MENU', 69.7, yy(41), 'MENU', 14.4, 10.4, c=cr); cle(f'CURSEUR_{s}_ENT', 0, 0, 'ENT', 8.6, 8.6, c=cf, ht=2.7, **neuf('', 9418 + i, f'Curseur {cote} ENT', 'ECRANS'))
        for q, (x, y) in pos.items():
            P = {} if q == 'DRT' else neuf('', 9414 + 2 * i + (q == 'BAS'), f"Curseur {cote} : ecran {'de gauche' if q == 'GCH' else 'du bas'}", 'ECRANS')
            r = face('DS' + q, 14.6 if q == 'BAS' else 13, 13, dessin=lambda r, q=q: r.trait(fle[q], .7)); commande(f'CURSEUR_{s}_ECRAN' if q == 'DRT' else f'CURSEUR_{s}_{q}', touche_c(pent[q], 3, r), cr, x, yy(y), saillie=3, course=1.2, **P)
        r = face('VAL', 15, 15, rond=True, dessin=lambda r: r.arrondi(0, 0, 4.3, 90, 'PUSH', 2.5).arrondi(0, 0, 4.3, -90, 'ENTER', 2.3, dedans=True))
        m = Maille(); m.tour([(7.9, -3), (7.9, 1.4), (7.2, 2.2, 0), (7.2, 3, 1), (7, 12.6, 1), (6.8, 13.6, .5), (6.2, 14, 0), (5.7, 14), (5.5, 13.7), (0, 13.7)], 'INT_BOUTON', 60, dents=15, creux=.6, rect=r, matc=r.f.nom); commande(f'CURSEUR_{s}_VALIDE', m, cr, 48, yy(18), saillie=13, taille=7, course=1.3)

# ------------------------------------------------------------------ panneaux audio
def d_tri(r): r.trait([(-2.5, -1.7), (2.5, -1.7), (0, 2.8)], .55, ferme=True)
def d_rond(r): r.arc(0, 0, 2.3, 0, 360, .6)
def pot(d=d_tri, r=5.2, h=5.2):
    q = face(d.__name__, 2 * r + .6, 2 * r + .6, rond=True, dessin=d); m = Maille(); m.tour([(r, -2), (r, .6), (r, 1, 1), (r * .97, h - .9, 1), (r * .92, h - .2, .3), (r * .85, h), (0, h)], 'INT_BOUTON', 32, dents=16, creux=.5, rect=q, matc=q.f.nom); return m
DROIT = {'15': (9440, 'EMISSION VHF1'), '16': (9441, 'EMISSION VHF2'), '17': (9442, 'EMISSION VHF3'), '18': (9443, 'EMISSION UHF'), '19': (9444, 'EMISSION HF'), '20': (9445, 'EMISSION SATCOM'), '21': (9446, 'EMISSION CABINE'), '07': (9447, 'INTERPHONE'), '13': (9448, 'HAUT-PARLEUR'), '14': (9449, 'MASQUE')}
def audio(fixe):
    H = 73.5; p = Pan(LP, H, F[2]); X = [20.6 + 17.7 * i for i in range(7)]; Y = (10.7, 26.6, 43.6, 61.8)
    L = [('VHF1', '15', '01'), ('VHF2', '16', '02'), ('VHF3', '17', '03'), ('UHF', '18', '04'), ('HF', '19', '05'), ('SAT', '20', '06'), ('PA', '21', None)]
    for i, x in enumerate(X): p.trou(rr(10.6, 10.2, 1.2, 1, x, -Y[0])); p.t(x, 18.2, L[i][0], 3.3); p.r.arc(x, -3.2, .35, 0, 360, .7, col='#111', emi=0)
    for i in range(8): p.l([(X[0] - 8.85 + 17.7 * i, 6), (X[0] - 8.85 + 17.7 * i, 31)], .4)
    for x, t in zip(X, ('NAV1', 'NAV2', 'ADF1', 'ADF2', 'MKR', 'DME1', 'DME2')): p.t(x, 35.2, t, 3.3)
    for x, t in zip(X, ('I/C', 'BOTH', 'ST', 'VOX', 'MASK', 'SPKR', 'HDPH')): p.t(x, 52.1, t, 3.3)
    p.t(X[1] - 8, 55.6, 'ID', 3).t(X[1] + 8.2, 55.6, 'V', 3).l([(X[4] - 6.4, 52.6), (X[4] - 8.2, 52.6), (X[4] - 8.2, 67)], .4).l([(X[4] + 6.4, 52.6), (X[4] + 8.2, 52.6), (X[4] + 8.2, 67)], .4)
    for i, x in enumerate(X):
        for y in Y[1:]: p.ombre(x, y, 5.6)
    p.dzus((4.8, 14), (144.2, 14), (4.8, 62), (144.2, 62)); k = p.fin()
    for ox, oy, s in ((XG, 124, 'G'), (XD, 124, 'D'), (XG, -53, None)):
        fixe.ajoute(k, T3(ox, oy)); g = s == 'D'; cote = 'droit' if g else 'gauche'
        def mettre(nom, m, x, y, **P):
            n = nom.split('_')[-1]
            if g and n not in DROIT: P = None                       # a droite, seuls dix boutons ont un argument : les autres sont fixes
            elif g: P = neuf('', DROIT[n][0], 'Audio droit ' + DROIT[n][1], 'RADIO')
            if s and P is not None: commande(nom, m, C, ox + x, oy - y, saillie=6, course=1.2, **P)
            else: fixe.ajoute(m, T3(ox + x, oy - y) @ Matrix.Rotation(radians((int(x * 7 + y * 3) % 90) - 45), 4, 'Z'))
        for x, (t, em, ec) in zip(X, L):
            cle(f'AUDIO_{s}_{em}', ox + x, oy - Y[0], 'NOIRE', 9.8, 9.4, haut=2.4, dessin=lambda r: None, fixe=None if s else fixe, **(neuf('', DROIT[em][0], 'Audio droit ' + DROIT[em][1], 'RADIO') if g else {}))
            if ec: mettre(f'AUDIO_{s}_{ec}', pot(), x, Y[1])
        if s == 'G': mettre('CABINE_VOL', pot(), X[6], Y[1])
        else: mettre('AUDIO_D_PA', pot(), X[6], Y[1])
        a = 9434 + 6 * g
        for x, n in zip(X, ('08', '09', '12', 'ADF2', '11', '10', 'DME2')): mettre(f'AUDIO_{s}_{n}', pot(), x, Y[2], **({} if n.isdigit() else neuf('', a + (n == 'DME2'), f'Audio {cote} {n}', 'RADIO')))
        mettre(f'AUDIO_{s}_07', index(4.6, 7.5, 1.6), X[0], Y[3]); mettre(f'AUDIO_{s}_ID', index(4.6, 7.5, 1.6), X[1], Y[3], **neuf('', a + 2, f'Audio {cote} ID / BOTH / V', 'RADIO', typ='SELECTEUR', genre='SEL', deg=-100., cles=[0., -.5, .2, .5], vmin=0., vmax=.2, pas=.1, defaut=.1, noms='ID|BOTH|VOIX'))
        mettre(f'AUDIO_{s}_ST', index(4.6, 7.5, 1.6), X[2], Y[3], **neuf('', a + 3, f'Audio {cote} ST', 'RADIO', **AXE)); mettre(f'AUDIO_{s}_VOX', pot(), X[3], Y[3], **neuf('', a + 4, f'Audio {cote} VOX', 'RADIO', **AXE))
        mettre(f'AUDIO_{s}_14', pot(d_rond), X[4], Y[3]); mettre(f'AUDIO_{s}_13', pot(), X[5], Y[3]); h = index(5.4, 8.5, .8)
        if s: commande(f'RADIO_{s}_VOL', h, C, ox + X[6], oy - Y[3], saillie=8, taille=6)      # volume radio du bandeau, range ici : c'est le bouton de volume du casque
        else: mettre('HDPH', h, X[6], Y[3])

# ------------------------------------------------------------------ reglage des ecrans, eclairage
def reglage(p, x, y, nom, t, ox, oy, m, bas='OFF', haut='BRT', R=8.6, h=3.7, ecart=0, **P):
    p.t(x, y - R - 3.6, t, h).arc(x, y, R, -42, 222, .5); p.ombre(x, y, R - 1)
    if bas: p.t(x - R * .72 - 1.6, y + R * .72 + 1.8, bas, 3, 'd')
    if haut: p.t(x + R * .72 + 1.6, y + R * .72 + 1.8, haut, 3, 'g')
    commande(nom, m, C, ox + x, oy - y, saillie=10, **P)
def ecrans(fixe):
    oy = 48; p = Pan(LP, 98, F[1]); q = lambda: molette(6.3, 10); L = dict(AXE, defaut=1.)
    reglage(p, 32.3, 18.7, 'LAT_G_ECLAIRAGE_ECRANS', 'L DSPL', XG, oy, q()); reglage(p, 74.3, 18.7, 'ECLAIRAGE_ECRAN_CTR', 'CTR DSPL', XG, oy, q(), **neuf('', 9405, 'Luminosite ecran central', 'ECLAIRAGE', **L)); reglage(p, 116, 18.7, 'LAT_D_ECLAIRAGE_ECRANS', 'R DSPL', XG, oy, q()); reglage(p, 74.3, 50, 'ECLAIRAGE_ECRAN_BAS', 'LWR DSPL', XG, oy, q(), **neuf('', 9406, 'Luminosite ecran du bas', 'ECLAIRAGE', **L))
    p.l([(11.5, 30.4), (54.5, 30.4), (54.5, 63.5), (94, 63.5), (94, 30.4), (138, 30.4)], .5)
    for x, t in ((33, 'DISPLAYS'), (116.3, 'TUNE')): p.t(x, 34.8, t, 3.5).t(x, 39.4, 'NORM', 3.1).l([(x, 41.6), (x, 43.8)], .9); p.ombre(x, 56.5, 12)
    p.arc(43.4, 47.3, .3, 0, 360, .6).t(45, 46.6, 'REV', 3.1, 'g').arc(105.9, 47.3, .3, 0, 360, .6).t(104.4, 43, 'VHF2', 3, 'd').t(104.4, 46.8, '121.5', 3, 'd').arc(126.7, 47.3, .3, 0, 360, .6).t(128.2, 43, 'DSPL', 3, 'g').t(128.2, 46.8, 'INHIB', 3, 'g')
    def gros():
        m = Maille(); m.tour([(11.6, .3), (11.6, 2.4), (10.9, 3.2), (9.6, 3.8), (9.2, 17.6), (8.8, 18.6), (8, 19), (0, 19)], 'INT_BOUTON', 44); m.face(m.pts([(-.5, 9.9, 3.75), (.5, 9.9, 3.75), (.5, 11.4, 2.75), (-.5, 11.4, 2.75)]), 'INT_GRAVURE'); m.face(m.pts([(-.45, 5, 19.05), (.45, 5, 19.05), (.45, 8, 19.05), (-.45, 8, 19.05)]), 'INT_GRAVURE'); return m
    commande('REV_ECRAN_G', gros(), C, XG + 33, oy - 56.5, saillie=17, voyant=1); D.objects['CK_REV_ECRAN_G'].location = C.p(XG + 33, oy - 56.5); tourner('REV_ECRAN_G', 0, -48)
    commande('TUNE_RADIO', gros(), C, XG + 116.3, oy - 56.5, saillie=17, noms='VHF2 121.5|NORMAL|ECRAN INHIBE', defaut=.1, **neuf('', 9401, 'Reglage radio de secours TUNE', 'RADIO', True, typ='SELECTEUR', genre='SEL', deg=-96., cles=[0., -.5, .2, .5], vmin=0., vmax=.2, pas=.1))
    y = 86; p.titre(24, 55.5, 76, 'L PFD', 3.4).titre(95, 126.5, 76, 'R PFD', 3.4).t(75, 76, 'AFCS', 3.6)
    for nom, x, t, P in (('REV_ADC', 31, 'ADC', {}), ('REV_IRS', 48.5, 'IRS', {}), ('AFCS_CANAL', 75, '1/2', neuf('', 9402, 'Pilote automatique, calculateur 1 ou 2', 'PILOTE_AUTO')), ('PFD_D_ADC', 102, 'ADC', neuf('', 9403, 'Ecran droit, autre source ADC', 'NAVIGATION')), ('PFD_D_IRS', 119.5, 'IRS', neuf('', 9404, 'Ecran droit, autre source IRS', 'NAVIGATION'))):
        p.trou(rr(14.4, 11, 1.5, 2, x, -y)); o = cle(nom, XG + x, oy - y, t, **P)
        if o.get('lampe'): temoin(nom, o, 0, -3.5, 2.92, 5.5, 1, 'INT_JAUNE')
    p.dzus((4.8, 13), (144.2, 13), (4.8, 85), (144.2, 85)); fixe.ajoute(p.fin(), T3(XG, oy))
def basc_lum(): m = Maille(); m.tour([(1.6, -1), (1.9, 3), (2.1, 9), (1.8, 12.4)], 'INT_BOUTON', 14); m.tour([(1.8, 12.4), (2.6, 13.4), (2.9, 14.8), (2.6, 16.2), (1.6, 17.1), (0, 17.4)], 'INT_CHROME', 16); return m
def eclairage(fixe):
    oy = 48; p = Pan(LP, 98, F[2]); K = lambda: index(7.2, 12, 2.6)
    reglage(p, 26, 24, 'ECLAIRAGE_DOME', 'AREA', XD, oy, molette(8, 13), R=10.6); p.t(38, 14.6, 'FLOOR/', 2.9, 'g').t(38, 17.8, 'CEILING', 2.9, 'g').t(14.4, 17.2, 'CEIL', 2.9, 'd', larg=9)
    for x, y, nom, t, P in ((71, 24, 'ECLAIRAGE_PLAFOND', 'OVHD INTEG', {}), (116, 24, 'ECLAIRAGE_DISJONCTEURS', 'CB INTEG', neuf('', 9407, 'Eclairage des disjoncteurs', 'ECLAIRAGE', **AXE)), (26, 55.5, 'LAT_G_ECLAIRAGE_PLANCHE', 'L INTEG', {}), (71, 55.5, 'ECLAIRAGE_PYLONE', 'CTR INTEG', {}), (116, 55.5, 'LAT_D_ECLAIRAGE_PLANCHE', 'R INTEG', {})): reglage(p, x, y, nom, t, XD, oy, K(), 'DIM', 'BRT', R=10.6, **P)
    y = 86
    for x, nom, t, L, P in ((22.7, 'FBA', 'FBA', ((-1.6, 'DIM'), (4.6, 'BRT')), dict(BASC, defaut=0., noms='BRT|DIM')), (53.3, 'EYE_REF', 'EYE REF', ((-1.6, 'ON'), (4.6, 'OFF')), dict(BASC, noms='ARRET|MARCHE')), (84.6, 'MASTER_INTEG', 'MASTER\nINTEG', ((-6.2, 'ON'), (0, 'AUTO'), (5.6, 'OFF')), dict(BASC3, defaut=0., noms='ARRET|AUTO|MARCHE')), (115.5, 'FOOT', 'FOOT', ((-1.6, 'ON'), (4.6, 'OFF')), dict(BASC, noms='ARRET|MARCHE'))):
        for i, l in enumerate(t.split('\n')[::-1]): p.t(x, y - 10.6 - 3.4 * i, l, 3.1 if '\n' in t else 3.6)
        p.arc(x, y, 7.6, 0, 360, .55).trou(cercle(6.6, 24, x, -y)); a = 9409 + ['FBA', 'EYE_REF', 'MASTER_INTEG', 'FOOT'].index(nom)
        for dy, l in L: p.t(x + 9.2, y + dy, l, 3, 'g')
        puits(p.k, x, -y, 6.6); commande(nom, basc_lum(), C, XD + x, oy - y, -.5, saillie=14, taille=5, axe=AV, **neuf('', a, {'FBA': 'Eclairage FBA', 'EYE_REF': 'Eclairage du repere des yeux', 'MASTER_INTEG': 'Eclairage integre general', 'FOOT': 'Eclairage des pieds'}[nom], 'ECLAIRAGE', nom == 'MASTER_INTEG', **P))
    p.dzus((144.2, 13), (4.8, 80), (144.2, 80)); fixe.ajoute(p.fin(), T3(XD, oy)); oy = -52.5; p = Pan(LP, 46, F[2]); q = lambda: molette(8, 13)
    reglage(p, 25, 25, 'LAT_G_ECLAIRAGE_SOL', 'L FLOOD', XD, oy, q(), R=10.6); reglage(p, 69, 25, 'ECLAIRAGE_FLOOD_CTR', 'CTR FLOOD', XD, oy, q(), R=10.6, **neuf('', 9408, "Eclairage d'ambiance central", 'ECLAIRAGE', **AXE)); reglage(p, 113, 25, 'LAT_D_ECLAIRAGE_SOL', 'R FLOOD', XD, oy, q(), R=10.6)
    p.dzus((4.8, 12), (144.2, 34)); fixe.ajoute(p.fin(), T3(XD, oy))
def carre(p, x, y, c=19.6): p.trou(rr(c + 1, c + 1, 1, 2, x, -y)); p.l([(x + a * (c / 2 + 1.5), y + b * (c / 2 + 1.5)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], .75, ferme=True)
def divers(fixe):
    oy = -101; p = Pan(LP, 49, F[0]); p.l([(6, 6), (47, 6)], .5).l([(101, 6), (143, 6)], .5).t(74, 6, 'MISC SYSTEMS', 4.1)
    p.t(27.5, 12.2, 'CREW', 3.3).t(27.5, 16.1, 'AREA PA', 3.3).t(117, 12.2, 'KA SAT', 3.3).t(117, 16.1, 'GND TX', 3.3); carre(p, 27.5, 31, 20); carre(p, 117, 31, 20)
    r = face('NOIRE2', 20, 20, dessin=lambda r: None); o = commande('APPEL_CABINE', touche_c(rr(20, 20, 1, 2), 3, r), C, XD + 27.5, oy - 31, saillie=3); temoin('APPEL_CABINE', o, 0, 0, 2.76, 14, 6, r=legende('CALL', 14, 6, VERT, 3.4))
    commande('KA_SAT', touche_c(rr(20, 20, 1, 2), 3, r), C, XD + 117, oy - 31, saillie=3, **neuf('', 9413, 'Emission SATCOM KA au sol', 'RADIO')); p.dzus((4.8, 15), (144.2, 36)); fixe.ajoute(p.fin(), T3(XD, oy))
    fixe.boite(LP, 19.5, -4.5, 0, 'INT_GRIS_POSTE', XG + LP / 2, -138.8, .8, .6)      # joue pleine sous le troisieme panneau audio

# ------------------------------------------------------------------ colonne du milieu : aerofreins, gaz, moteurs
def fente(m, x0, x1, y0, y1, z=-9, mat='INT_NOIR'):
    """parois et rideau noir d'une fente (repere du dessin)"""
    c = [(x1, y1), (x0, y1), (x0, y0), (x1, y0)]; c = c if aire(c) > 0 else c[::-1]; m.anneaux([(c, -4), (c, z)], mat); m.face(m.pts([(x, y, z) for x, y in c]), mat)
    n = max(3, int(abs(y1 - y0) / 11))                                   # plis du rideau
    for i in range(1, n): y = y0 + (y1 - y0) * i / n; m.anneaux([[(x0, y + a, z + b), (x1, y + a, z + b)] for a, b in ((.9, .02), (.3, .8), (-.3, .8), (-.9, .02))][::-1], 'INT_NOIR', ferme=False)
def aerofreins(fixe):
    oy, H = 352, 240; w = 47.; p = Pan(w, H, F[1]); X = 21.8; yy = lambda Y: oy - Y
    p.trou(rr(15, 92, 1, 2, X, -yy(248))); p.r.aplat([(36 + a, -yy(290) + b) for a, b in ((-.8, -4.5), (.8, -4.5), (.8, 1), (2.4, 1), (0, 5), (-2.4, 1), (-.8, 1))], emi='#ffd9a3'); p.r.aplat([(36 + a, -yy(203) + b) for a, b in ((-1.3, -4.5), (1.3, -4.5), (1.3, 4.5), (-1.3, 4.5))], emi='#ffd9a3')
    for i, l in enumerate('RETRACT'): p.t(36, yy(272.5 - 8.8 * i), l, 5.3)
    a0 = 245.5; Yp = lambda v: a0 + 55 * math.tan(radians(30 - 60 * v))
    for v, t in ((0, '0'), (.23, '1/4'), (.44, '1/2'), (.65, '3/4'), (.84, 'FULL'), (1, 'MAX')): p.t(10.3, yy(Yp(v)), t, 3.3, 'd').l([(11, yy(Yp(v))), (14, yy(Yp(v)))], .5)
    p.t(X + 1, yy(157.5), 'FLIGHT', 4).t(X + 1, yy(151.5), 'SPOILER', 4)
    for x in (13, 29.8): p.l([(x, 1), (x, 45)], .3, col='#4c4a45', emi=0)
    k = p.fin(z1=.8); k.ajoute(Maille()); fente(k, X - 7.5, X + 7.5, -yy(294), -yy(202)); cruci(k, 6.3, -17, .8, 2.4, 10); cruci(k, 39.4, -17, .8, 2.4, 50); cruci(k, X + 1, -yy(125), .8, 2.4, 30); fixe.ajoute(k, T3(XM - .5, oy))
    # levier coude vers la gauche ; pose : arg 0 = rentres, tout en avant
    x, m = XM - .5 + X, Maille(); t30 = math.tan(radians(30)); q = lambda z: (z + 55) * t30
    loft(m, [(0, q(z) + dy, a, b, r, z + 55) for z, a, b, r, dy in ((-14, 10.5, 18, 3, 0), (3, 10.5, 18, 3, 0))], 'INT_BOUTON', False, 3)
    loft(m, [(0, q(3), 10.5, 18, 3, 58), (-6, q(17) + 1, 12, 20, 3, 72), (-20, q(28), 15, 34, 4, 83), (-29, q(40), 18.5, 43, 4.5, 95), (-32, q(46), 19.5, 47, 4.5, 101)], 'INT_BOUTON', False, 3)
    xt, yt, zt = -32, q(48), 103                                          # tete metal, bouton rond en creux
    tete = Maille(); c = rr(22, 51, 5, 5); b = cercle(6.9, 28, 0, 2); tete.anneaux([(rentre(c, 1.3), -6), (c, -4.5), (c, 2.2)], 'INT_LEVIER_USE'); tete.face(tete.pts([(a, -b2, -6) for a, b2 in rentre(rr(22, 51, 5, 5), 1.3)]), 'INT_LEVIER_USE')
    tete.plaque(c, [b], 2.2, 4.2, 'INT_LEVIER', tranche='INT_LEVIER_POLI', biseau=1.4, bt=1.5, paroi='INT_LEVIER_POLI'); tete.tour([(6.9, 2.6), (6.5, 1.2), (5.8, 1.2), (5.6, 3.2), (5, 3.8), (3.5, 3.9), (0, 3.4)], 'INT_BOUTON', 28, 0, 2)
    m.ajoute(tete, T3(xt, yt, zt) @ Matrix.Rotation(radians(-14), 4, 'X') @ Matrix.Rotation(radians(-8), 4, 'Y')); commande('LEVIER_SPOILERS', m, C, x, a0, -55, axe=AV, taille=16); clic('LEVIER_SPOILERS', xt, yt, zt)
GAZ_P, GAZ_Z, GAZ_R, GAZ_A, GAZ_D = 258., -110., 172., 24., 38.                 # pivot, rayon de la poignee, angle au ralenti (vers l'arriere), debattement
GAZ_X = (-4.4, 51.2); GAZ_M = (-11.4, 58.4)                                     # fentes ; milieux des deux barillets
def gaz(fixe):
    ox, oy, w = XM + 50, 352, 98.; p = Pan(w, 192, F[1]); yy = lambda Y: oy - Y; xs = [x - ox for x in GAZ_X]
    for x in xs: p.trou(rr(20, 150, 1, 2, x, -yy(243)))
    p.l([(2.5, yy(284)), (8, yy(284))], .5).l([(90, yy(284)), (95.5, yy(284))], .5).l([(32, yy(284)), (38.4, yy(284))], .5).l([(57.4, yy(284)), (64, yy(284))], .5); xm = sum(xs) / 2; p.t(xm, yy(284), 'MAX', 3.8).t(xm, yy(279), 'THRUST', 3.8)
    for Y in (203, 198.5, 184): p.l([(2.5, yy(Y)), (8, yy(Y))], .4).l([(90, yy(Y)), (95.5, yy(Y))], .4)
    p.l([(32, yy(196)), (39, yy(196))], .5).l([(57, yy(196)), (64, yy(196))], .5).t(xm, yy(196), 'IDLE', 3.8)
    k = p.fin(z1=-1.2, contour=[(x + w / 2, y - 96) for x, y in rr(w, 192, 1, 2)])
    for x in xs: fente(k, x - 10, x + 10, -yy(318), -yy(168), -12)
    c = [(94.5, -34), (3.5, -34), (3.5, -18), (17, -18), (22, -13), (22, -1.5), (76, -1.5), (76, -13), (81, -18), (94.5, -18)]; k.plaque(c, [], -1.2, 1, 'INT_GRIS_POSTE', biseau=.6)      # couvercle visse
    for x, a in ((12.5, 15), (85.5, 60)): boulon(k, x, -9, -1.2, 3.2)
    for x in (5.4, xm - 8, xm + 8, 92.6): cruci(k, x, -40, -1.2, 2.2, 25 + x)
    fixe.ajoute(k, T3(ox, oy)); t0 = radians(GAZ_A); dir0 = lambda R: (-R * sin(t0), R * cos(t0))          # au ralenti, dans le repere du pivot
    yb, zb = dir0(GAZ_R)
    for i, s in enumerate('GD'):
        x0, xb = GAZ_X[i], GAZ_M[i]; dx = xb - x0; e = -1 if i == 0 else 1; m = Maille(); L = 34.2
        q = lambda z: -(z - GAZ_Z) * math.tan(t0)
        # bras : lame dans la fente, puis corps gris a pans qui recule jusqu'au barillet
        loft(m, [(0, q(z) + 3, 13, 24, 3, z - GAZ_Z) for z in (-20, 1)], 'INT_GRIS_POSTE', False, 3); loft(m, [(0, q(1) + 3, 13, 24, 3, 1 - GAZ_Z), (0, q(8) + 5, 17, 27, 3, 8 - GAZ_Z), (dx * .3, q(19) + 11, 34, 44, 5, 19 - GAZ_Z), (dx * .7, q(34) + 13, 48, 48, 5, 34 - GAZ_Z), (dx * .9, q(50) + 5, 50, 38, 5, 50 - GAZ_Z), (dx * .95, q(58), 50, 28, 5, 58 - GAZ_Z)], 'INT_GRIS_POSTE', False, 2)
        # barillet : trois etats d'usure, rainure au milieu, bouts sombres, cuvette profonde au bout exterieur
        b = Maille(); R, N = 25., 52; J = lambda z: [(R, z - .4), (R - .7, z - .2), (R - .7, z + .2), (R, z + .4)]
        for sg in (1, -1):
            k = Maille(); creux = sg == e
            k.tour([(R, .4), (R, L - 14)], 'INT_LEVIER_POLI', N)
            if creux:
                k.tour([(R, L - 14), (R, L - 9)], 'INT_LEVIER_USE', N); k.tour([(R, L - 9), (R, L - 6.2)], 'INT_LEVIER', N); k.tour([(R, L - 6.2), (R - .4, L - 4.6), (R - 1.6, L - 2.8), (R - 3.8, L - 1.2), (R - 6.6, L - .3), (15.6, L), (14, L - .5)], 'INT_ANTHRACITE', N)
                k.tour([(14, L - .5), (12.8, L - 1.8), (11.8, L - 4.2), (11.2, L - 7.6)], 'INT_LEVIER_USE', 40); k.tour([(11.2, L - 7.6), (9.6, L - 8.6), (9.2, L - 15), (6.8, L - 15), (6.6, L - 12), (5.6, L - 11.2), (3, L - 10.8), (0, L - 11.2)], 'INT_BOUTON', 36)
            else: k.tour([(R, L - 14), (R, L - 5)], 'INT_LEVIER_USE', N); k.tour([(R, L - 5), (R + .15, L - 4), (R + .75, L - 3), (R + .8, L - 1.9), (R + .1, L - .9), (R - 1.4, L - .35), (12, L - .3), (11.4, L - .8), (0, L - .8)], 'INT_LEVIER_POLI', N)      # jonc du joint
            b.ajoute(k, Matrix.Rotation(0 if sg > 0 else pi, 4, 'Y'))
        b.tour(J(0), 'INT_NOIR', N); m.ajoute(b, T3(dx, yb, zb) @ Matrix.Rotation(pi / 2, 4, 'Y'))
        jo = -e * 34.9; d = Maille(); d.tour([(5.4, R - .8), (5.4, R + .7), (4.9, R + 1.1), (3.9, R + 1.1), (3.7, R + .5)], 'INT_BOUTON', 20); d.tour([(3.7, R + .5), (3.7, R + 5.2), (3.2, R + 5.9), (0, R + 6.1)], 'INT_BOUTON', 20)      # petit poussoir noir, sans role connu (P2, A15)
        m.ajoute(d, T3(dx + jo + e * 11, yb, zb) @ Matrix.Rotation(radians(-82), 4, 'X'))
        o = [(23, -12), (40, -11), (44, -8.6), (41, -5), (28, 3.4), (24, 4)]; A = sorted((jo + e * 40.6, jo + e * 43.4)); k = Maille(); tire(k, [(y, z) for y, z in o], A[0], A[1], 'INT_GRIS_POSTE', b=.5); m.ajoute(k, T3(dx, yb, zb))
        commande('MANETTE_GAZ_' + s, m, C, x0, GAZ_P, GAZ_Z, axe=AV, taille=22, deg=GAZ_D); clic('MANETTE_GAZ_' + s, dx, yb, zb)
        # palette d'inverseur (P2, A15, A09) : tole plate devant le barillet, un bras epais, et la moitie d'une cuillere bombee ouverte vers le pilote, ou passent les doigts. w : distance au joint des deux manettes
        v = Maille(); G = 'INT_GRIS_POSTE'; X = lambda w: jo + e * w; z0 = lambda y: 4.5 - (y - 26) * .27; W, AV0, LV = 22., 61., 39.
        def corps(P2, z1, ep, b=.6):                                             # tole ou bloc suivant la pente ; P2 : (w, y)
            k = Maille(); P2 = [(X(w), y) for w, y in P2]; P2 = P2 if aire(P2) > 0 else P2[::-1]; k.plaque(P2, [], z1 - ep, z1, G, tranche=G, biseau=b)
            I = k.pts([(x, y, z1 - ep) for x, y in P2]); k.face(I[::-1], G)
            for q2 in k.v: q2.z += z0(q2.y)
            v.ajoute(k)
        Yb = lambda w: LV + 1.6 + (AV0 - 1.2 - LV - 1.6) * max(0., 1 - (w / W) ** 2.5) ** .5          # contour de la cuillere dans la tole
        n = 14; S = [.35 + (W - .35) * (1 - (1 - i / n) ** 1.5) for i in range(n + 1)]
        corps([(.35, AV0)] + [(w, Yb(w)) for w in S] + [(W, 25.8), (37.6, 25.8), (37.6, 40), (39, 41), (39, AV0)], 0, 3)
        corps([(W, 31), (W + 3, 31), (W + 3, 57), (W, 57)], -2.6, 5.4, .3); corps([(34.6, 31), (37.5, 31), (37.5, 58), (34.6, 58)], -2.6, 5.4, .3)      # joues du bras
        H = lambda w: 7.4 * max(0., 1 - (w / W) ** 3.2) ** .55; Lv = lambda w: LV + 1.9 * (w / W) ** 2; m0 = 9; D2 = []
        for w in S:
            a0, a1 = Lv(w), Yb(w); D2.append([(X(w), a0 + (a1 - a0) * u, z0(a0 + (a1 - a0) * u) + H(w) * max(0., 1 - u ** 2.4) ** .62) for u in (1 - (1 - i / m0) ** 1.5 for i in range(m0 + 1))])
        In = [[(x, y - (.0 if i == 0 else .7), z - 1.7) for i, (x, y, z) in enumerate(l)] for l in D2]
        for G2, sg in ((D2, 1), (In, -1)): v.anneaux(G2[::sg * e], G, ferme=False)
        for A2, B2, sg in (([l[0] for l in D2], [l[0] for l in In], 1), (In[0], D2[0], -1)): v.anneaux([A2, B2][::sg * e], G, ferme=False)
        rel = Cadre((0, 0, 0), axes=(C.d, C.h, C.n)); commande('INVERSEUR_' + s, v, rel, dx, yb, zb, axe=AV, taille=13); clic('INVERSEUR_' + s, X(16), 50, z0(50) + 6)
def moteurs(fixe):
    ox, oy, w, H = XM + 50, 158.5, 98., 47.; p = Pan(w, H, F[0]); xg, xd, y = 27, 71, 21
    p.T += [rr(9.5, 43, 1.5, 2, 6.3, -23), rr(9.5, 34, 1.5, 2, 49.2, -18), rr(9.5, 43, 1.5, 2, 91.8, -23), rr(8.5, 22, 2, 3, xg, -y), rr(8.5, 22, 2, 3, xd, -y)]
    for x, l, sx in ((xg, 'L', 11.5), (xd, 'R', -11.5)): p.t(x + sx, 7.2, 'ON', 3.7).t(x + sx * .92, 20.5, l, 3.7).t(x + sx, 34, 'OFF', 3.7)
    p.t(49.2, 42, 'ENGINE RUN', 3.9); k = p.fin(z1=-.6)
    for x, b in ((6.3, 43), (49.2, 34), (91.8, 43)): fente(k, x - 4.7, x + 4.7, -(23 if b == 43 else 18) + b / 2, -(23 if b == 43 else 18) - b / 2, -7)
    for x in (xg, xd): fente(k, x - 4.2, x + 4.2, -y + 11, -y - 11, -7)
    cruci(k, 17, -40, -.6, 2.4, 10); cruci(k, 81, -40, -.6, 2.4, 40)
    for x, l, y0 in ((6.3, 42, -2), (49.2, 33, -1.5), (91.8, 42, -2)):                  # ailettes de garde grises, chant metal
        P = [(y0 - l, -8), (y0, -8), (y0 - .5, 6), (y0 - 2.5, 14), (y0 - 7, 21), (y0 - 13, 24.6), (y0 - 18, 24.8), (y0 - l * .58, 21), (y0 - l * .78, 14), (y0 - l * .94, 5)]; P = P if aire(P) > 0 else P[::-1]; tire(k, P, x - 4, x + 4, 'INT_LEVIER', 'INT_GRIS_POSTE', 1.1)
    fixe.ajoute(k, T3(ox, oy))
    for nom, x in (('MOTEUR_G_MARCHE', xg), ('MOTEUR_D_MARCHE', xd)):
        m = Maille(); m.tour([(2.6, -6), (2.8, 6), (4.2, 10), (5, 16), (4.9, 22), (4, 25.4), (2.2, 27), (0, 27.4)], 'INT_BOUTON', 24); commande(nom, m, C, ox + x, oy - y, -3, saillie=22, taille=7, axe=AV)
    fixe.boite(LP, 15.5, -4.5, 0, 'INT_GRIS_POSTE', XM + LP / 2, 103, .8, .7)

# ------------------------------------------------------------------ vide-poche, frein de parc, volets, trims
def bac(fixe):
    oy, H, w = 94, 144, 99.; p = Pan(w, H, F[0]); xc = 49.5; yy = lambda Y: oy - Y; T = [(x + xc, y - yy(38)) for x, y in rr(78, 90, 16, 8)]; p.T += [T, rr(24, 33, 5, 4, xc, -yy(-28))]
    o = rentre(T, -2.6); bas = min(q[1] for q in o); g = [q for q in o if q[1] > bas + 1 or abs(q[0] - xc) > 17]; g = sorted(g, key=lambda q: math.atan2(q[0] - xc, -(q[1] + yy(38))) % (2 * pi))      # filet blanc autour du bac et du frein, d'un seul trait
    p.r.trait([(xc + 14.6, bas), (xc + 14.6, -yy(-42)), (xc + 11, -yy(-46.6)), (xc - 11, -yy(-46.6)), (xc - 14.6, -yy(-42)), (xc - 14.6, bas)], .55); p.r.trait([(xc + 14.6, bas)] + g + [(xc - 14.6, bas)], .55)
    for x in (xc - 32.5, xc + 32.5): p.t(x, yy(-22), 'PARK/EMER', 3.5).t(x, yy(-27.5), 'BRAKE', 4.4)
    k = p.fin(); k.anneaux([(T, -4), (rentre(T, 1.2), -20), (rentre(T, 2.5), -30), (rentre(T, 6), -36), (rentre(T, 12), -39)], 'INT_GRIS_BAC'); q = k.pts([(a, b, -39) for a, b in rentre(T, 12)]); k.face(q, 'INT_GRIS_BAC'); k.anneaux([(rr(24, 33, 5, 4, xc, -yy(-28)), -4), (rr(24, 33, 5, 4, xc, -yy(-28)), -16)], 'INT_NOIR'); k.face(k.pts([(a, b, -16) for a, b in rr(24, 33, 5, 4, xc, -yy(-28))]), 'INT_NOIR')
    for x, y in ((6.5, yy(86.5)), (92.5, yy(86.5)), (6.5, yy(-41)), (92.5, yy(-41))): cruci(k, x, -y, 0, 2.5, x)
    fixe.ajoute(k, T3(XM, oy)); X, yp, zp = XM + xc, -58., -8.; m = Maille()        # frein de parc : longue poignee couchee vers l'avant par-dessus le bac ; pivot a l'arriere, sous la fente ; tiree vers le haut
    zc = lambda y: 19.5 - .035 * y                                                  # fil de la poignee, y absolu (vers l'avant)
    def barre(S, mat, r=.4, a=False, b=False):                                       # sections [(y, largeur, hauteur, decalage z)] de l'arriere vers l'avant
        I = m.anneaux([[(u, y - yp, zc(y) + dz + v - zp) for u, v in rr(w2, h2, min(w2, h2) * r, 5)] for y, w2, h2, dz in S][::-1], mat)
        if b: m.face(I[0][::-1], mat)
        if a: m.face(I[-1], mat)
    barre([(-13, 11, 9, -1), (-12.4, 14, 12, -.6), (-11, 16.4, 14.6, -.2), (-8.5, 18, 16, 0), (13.4, 18, 16, 0), (14.2, 17.4, 15.4, 0), (14.4, 16, 14, 0)], 'INT_LEVIER_USE', .3, a=True)      # tete : bloc de metal
    barre([(14.4, 16, 14, 0), (14.6, 17, 15, 0), (18, 17, 15, 0), (18.2, 16, 14, 0)], 'INT_ROUGE')
    barre([(18.2, 16, 14, 0), (18.6, 16.6, 14.6, 0), (30, 17, 15, 0), (55, 17.4, 15.4, 0), (80, 16.8, 14.8, 0), (89.4, 16, 14, 0), (89.8, 15.2, 13.2, 0)], 'INT_BOUTON')
    barre([(89.8, 15.2, 13.2, 0), (90.2, 16, 14, 0), (94, 15.4, 13.4, 0), (98.5, 13.4, 11.6, -.3), (102, 10.4, 9, -.8), (104.4, 6.6, 5.6, -1.4), (105.4, 3, 2.6, -1.8)], 'INT_LEVIER', b=True)      # embout clair
    t = Maille(); c = rr(15.6, 24, 6.4, 9); b = cercle(5.2, 30, 0, -2.5); t.anneaux([(c, -1.5), (c, .5)], 'INT_LEVIER_USE'); t.plaque(c, [b], .5, 1.8, 'INT_LEVIER', tranche='INT_LEVIER_POLI', biseau=1.1, bt=.8, paroi='INT_LEVIER_POLI'); t.tour([(5.2, .6), (4.9, -.2), (4.6, -.2), (4.5, 1.4), (4.1, 1.9), (3.4, 2.1), (0, 1.8)], 'INT_BOUTON', 30, 0, -2.5)
    m.ajoute(t, T3(0, 1.8 - yp, zc(1.8) + 7.8 - zp))
    A = [(32 * math.cos(radians(a)), 32 * math.sin(radians(a))) for a in (-52, -44, -36, -28, -21, -14, -7, 0)] + [(32.4, 5), (33.6, 11), (36.2, 17), (40, 22), (44.6, 25.6), (50, 27.4)]      # bras en arc autour du pivot : tire, il sort toujours du fond du trou
    P = []
    for i, (y, z) in enumerate(A):
        (y0, z0), (y1, z1) = A[max(i - 1, 0)], A[min(i + 1, len(A) - 1)]; d = math.hypot(y1 - y0, z1 - z0); ny, nz = (z1 - z0) / d, -(y1 - y0) / d; P.append([(u, y + ny * v, z + nz * v) for u, v in rr(11, 13, 3, 4)])
    for a, b, mat in ((0, 4, 'INT_BOUTON'), (4, 5, 'INT_LEVIER_POLI'), (5, 7, 'INT_BOUTON'), (7, 8, 'INT_LEVIER_POLI'), (8, 13, 'INT_BOUTON')): m.anneaux(P[a:b + 1], mat)      # deux bagues claires visibles dans la fente
    commande('FREIN_PARC', m, C, X, yp, zp, axe=(1, 0, 0), taille=13, deg=26.); clic('FREIN_PARC', 0, 2 - yp, zc(2) + 10 - zp)
def volets(fixe):
    oy, w, H = 94, 48.5, 144; p = Pan(w, H, F[0]); xf = 22.5; Yc, dz = 25., -74.; yy = lambda Y: oy - Y; pos = lambda v: Yc - dz * math.tan(radians(26 - 52 * v)); W = [0, .28, .52, .76, 1.]
    for v, a, b in zip(W, ('IN', 'OUT', 'OUT', 'OUT', 'OUT'), ('0', '0', '6', '16', '30')): p.t(8.6, yy(pos(v)), a, 3.8, larg=12).t(38, yy(pos(v)), b, 3.8)
    p.t(9.6, yy(-31), 'SLAT', 4).t(38.5, yy(-31), 'FLAP', 4)
    haut, bas = pos(0) + 11, pos(1) - 11; N = 13; dents = lambda x, a, b, n=N: [(x, a + (b - a) * i / n) for i in range(n + 1)]
    C1 = dents(w, -H, 0) + dents(0, 0, -H); T1 = dents(xf + 6, -yy(bas), -yy(haut)) + dents(xf - 6, -yy(haut), -yy(bas)); p.T.append(T1); p.k.plaque(C1, p.T, -4.5, 0, p.r.f.nom, p.r, biseau=.6)
    k = p.k; bomb = lambda y: 6.5 * max(0, 1 - ((y + H / 2) / (H / 2 - 15)) ** 2) + 1.2                    # dessus bombe
    for v in k.v: v.z += bomb(v.y)
    fente(k, xf - 6, xf + 6, -yy(haut), -yy(bas), -8)
    for y in (6.5, 137.5):
        for x in (12, 35): boulon(k, x, -y, 1.2, 3.3)
    for x, y in ((9.5, yy(-21)), (38.5, yy(-21)), (9.5, yy(78)), (38.5, yy(78))): cruci(k, x, -y, bomb(-y) - .1, 1.8, 30 + y)
    for y in (13.5, 130.5): k.boite(w, .7, 0, 1.75, 'INT_NOIR', w / 2, -y, .2, .1)
    fixe.ajoute(k, T3(XM + 100.5, oy)); m = Maille(); t = math.tan(radians(26)); q = lambda z: (z - dz) * t        # levier au repos : tout en avant
    loft(m, [(0, q(z), 7.5, b, 2, z - dz) for z, b in ((-14, 13), (13, 13), (24, 20), (31, 26))], 'INT_ANTHRACITE', True); zt = 37 - dz; yt = q(37); h = Maille()
    c = rr(50, 40, 8, 5); I = h.anneaux([(rentre(c, 1), -6.5), (c, -5.6), (c, -3.8), (rentre(c, 1), -3)], 'INT_LEVIER_USE'); h.face(I[-1], 'INT_LEVIER_USE'); h.face(I[0][::-1], 'INT_LEVIER_USE')          # plateau du dessous
    prof = [(-26, -3), (-25, -4.6), (-18, -3.6), (0, 1), (16, 2), (20, 1.4), (24, 1.8), (26.5, 4.5), (26, 7.8), (22, 9.8), (12, 10.4), (0, 8.6), (-12, 4.6), (-22, 0)]; prof = prof if aire(prof) > 0 else prof[::-1]; tire(h, prof, -28, 28, 'INT_LEVIER', 'INT_LEVIER_USE', .9)
    cr = [(24, 4.6), (22, 6.6), (12, 7.2), (0, 5.6), (-8, 3), (0, 3), (12, 4), (20, 3.4)]; cr = cr if aire(cr) > 0 else cr[::-1]; tire(h, cr, -28.05, 28.05, 'INT_NOIR', b=.05)
    B = [(-25.4, -2.6), (-22, .35), (-12.5, 4.75), (-12.5, 4.3), (-22, -.2), (-25, -2.9)]; B = B if aire(B) > 0 else B[::-1]; tire(h, B, -26, 26, 'INT_CAOUTCHOUC', b=.1)      # bande antiderapante, cote pilote
    m.ajoute(h, T3(9, yt, zt) @ Matrix.Rotation(radians(6), 4, 'X')); commande('LEVIER_VOLETS', m, C, XM + 100.5 + xf, Yc, dz, axe=AV, taille=20, cles=[0., 0., .3333, .52, .6667, .76, 1., 1.]); clic('LEVIER_VOLETS', 9, yt, zt + 4)
def trims(fixe):
    oy, H = -52.5, 98; p = Pan(LP, H, F[2]); p.l([(6, 4.8), (52, 4.8)], .5).l([(90, 4.8), (143, 4.8)], .5).t(71, 4.8, 'TRIMS', 4.6); xa, y, xr = 40, 31, 108.5
    p.t(xa, 10.8, 'AIL', 3.6).l([(xa - 15, 14.6), (xa + 15, 14.6)], .5); [p.r.aplat([(xa + s * 17.4, -14.6), (xa + s * 13.6, -13.2), (xa + s * 13.6, -16)], emi='#ffd9a3') for s in (-1, 1)]
    A = [(xa + 17.2 * cos(t), max(-13.2, min(13.2, 17.2 * sin(t))) - y) for t in (2 * pi * i / 64 for i in range(64))]; p.r.trait(A, .7, ferme=True); p.trou(rentre(A, 1.4))
    for i, l in enumerate('LWD'): p.t(xa - 21.6, y - 4.4 + 4.4 * i, l, 3.2)
    for i, l in enumerate('RWD'): p.t(xa + 21.6, y - 4.4 + 4.4 * i, l, 3.2)
    yr = 33; p.t(xr, 9.6, 'RUD', 3.6).arc(xr, yr, 16.8, 0, 360, .7).arc(xr, yr, 19.4, 57, 123, .5).t(xr - 17, 17, 'NL', 3.2).t(xr + 17, 17, 'NR', 3.2); p.ombre(xr, yr, 15.5)
    for s in (-1, 1): a = radians(90 + s * 33); q = (xr + 19.4 * cos(a), -yr + 19.4 * sin(a)); p.r.aplat([(q[0] - s * 2.4, q[1] - .9), (q[0] - s * .2, q[1] + 1.4), (q[0] + s * .2, q[1] - 1.6)], emi='#ffd9a3')
    p.l([(xr, yr - 20.6), (xr, yr - 18)], .6); p.titre(43, 105, 56, 'STAB', 4.3).t(56, 61.8, 'CH1', 3.7).t(92, 61.8, 'CH2', 3.7)
    for x in (56, 92): p.trou(rr(19.6, 19.6, 1, 2, x, -77))
    p.dzus((4.8, 14), (144.2, 14), (4.8, 84), (144.2, 84)); k = p.fin(); c = rentre(A, 1.4); k.anneaux([(c, -.5), (rentre(c, 1.5), -9)], 'INT_GRIS_FONCE'); k.face(k.pts([(a, b, -9) for a, b in rentre(c, 1.5)]), 'INT_NOIR'); fixe.ajoute(k, T3(XM, oy))
    m = Maille(); N = 9                                                     # bascule en diabolo, dans son puits
    R = [[((6.5 + 3.2 * (abs(v) ** 2)) * a, 12.4 * v, 5.4 - 3.4 * (1 - v * v) - (0 if j in (1, 2) else 9)) for j, a in enumerate((1, .82, -.82, -1))] for v in (1 - 2 * i / N for i in range(N + 1))]
    m.anneaux([[P for P in r] for r in R], 'INT_BOUTON', ferme=False)
    m.face(m.pts(R[0][::-1]), 'INT_BOUTON'); m.face(m.pts(R[-1]), 'INT_BOUTON'); m.tour([(9.6, -6), (9.2, -1), (0, 0)], 'INT_BOUTON', 24); commande('TRIM_AILERON', m, C, XM + xa, oy - y, -1, saillie=6, taille=12, axe=(0, 1, 0))
    m = Maille(); m.tour([(15.2, .3), (15.2, 4.6), (14.9, 5.6), (13.4, 6.4), (0, 6.6)], 'INT_BOUTON', 48); c = [(3.8, 17.5), (-3.8, 17.5), (-5.6, 6), (-5.6, -9), (-3.4, -13.5), (3.4, -13.5), (5.6, -9), (5.6, 6)]; I = m.anneaux([(c, 3), (c, 17.4), (rentre(c, .4), 18.4), (rentre(c, 1.4), 18.9)], 'INT_BOUTON'); m.bouche(I[-1], 'INT_BOUTON'); m.face(m.pts([(-.6, -2, 18.95), (.6, -2, 18.95), (.6, 16, 18.95), (-.6, 16, 18.95)]), 'INT_GRAVURE'); commande('TRIM_DIRECTION', m, C, XM + xr, oy - yr, saillie=17, taille=13)
    for s, x in (('G', 56), ('D', 92)):
        commande('STAB_COUPURE_' + s, touche_c(rr(18.6, 18.6, .9, 2), 2.6, face('NOIRE2', 20, 20, dessin=lambda r: None)), C, XM + x, oy - 77, saillie=2.6, taille=8, axe=AV); glisser('STAB_COUPURE_' + s, 1.6)
        g = Maille(); q = [(a, b - 11.3) for a, b in rr(22.6, 22.6, 1.6, 3)]; g.plaque(q, [[(a, b - 11.3) for a, b in rr(20.4, 20.4, 1, 3)]], .15, 1.5, 'INT_BLANC_POSTE', tranche='INT_BLANC_POSTE', biseau=.3, bt=.2); g.tube([(-10, 0, .9), (10, 0, .9)], .8, 'INT_ACIER_NOIR', 8)      # le cadre blanc est la garde : il se leve
        commande(f'STAB_COUPURE_{s}_CACHE', g, C, XM + x, oy - 77 + 11.3, saillie=1, taille=8, axe=AV); clic(f'STAB_COUPURE_{s}_CACHE', 0, -21.8, 1, 6)

# ------------------------------------------------------------------ trappe carbone, RAT, sortie manuelle du train
def trappe(fixe):
    y0, y1, w = -153, -262, 202.; H = y0 - y1; p = Pan(w, H, F[1], '#14161a', 'touche'); r = p.r; k = 1.5
    for i in range(int(w / k)):
        for j in range(int(H / k)):
            x, y, s = i * k, -j * k - k, (i - j) % 3
            if s == 2: r.trait([(x + .2, y + k * .9), (x + k * .9, y + .3)], .5, col='#23282e', emi=0)
            if s == 0: r.trait([(x + .1, y + k * 1.05), (x + k * .62, y - .05)], .42, col='#79828a', emi=0)
    P = [(103 + a, -b) for a, b in ((-18, 58), (18, 58), (18, 72), (0, 90), (-18, 72))]; r.aplat(P, col='#d9dadb', emi=0).trait(P, .7, col='#101214', emi=0, ferme=True).texte(103, -65.5, 'OPEN', 8, col='#101214', emi=0, graisse=700, larg=32).trait([(86, -71.5), (120, -71.5)], .8, col='#101214', emi=0)
    lent = [(38 + 126 * i / 24, -10.5 + 3.4 * sin(pi * i / 24)) for i in range(25)]; bas = [(164 - 126 * i / 24, -10.5 - 20.5 * sin(pi * i / 24) ** .8) for i in range(1, 24)]; c = lent + bas; c = c if aire(c) > 0 else c[::-1]; p.T.append(c); p.fin(); q = p.k
    q.anneaux([(c, -4), (rentre(c, 3), -14), (rentre(c, 5), -26)], 'INT_NOIR'); q.face(q.pts([(a, b, -26) for a, b in rentre(c, 5)]), 'INT_NOIR'); fixe.ajoute(q, T3(-w / 2, y0))
    for nom, a, b, t in (('RAT', 0, .468, 'RAT'), ('TRAIN_SECOURS', .478, 1, 'LG MAN REL')):       # deux poignees rouges, tirees vers le haut
        X = [a + (b - a) * i / 12 for i in range(13)]; hy = lambda u: -10.9 + 3.4 * sin(pi * u); by = lambda u: hy(u) - 1.2 - 7.4 * min(1, sin(pi * min(1, max(0, u))) * 2.2 + .02); xx = lambda u: 39 + 124 * u; cx = xx((a + b) / 2)
        c2 = [(xx(u) - cx, hy(u) + 12) for u in X] + [(xx(u) - cx, by(u) + 12) for u in X[::-1]]; c2 = c2 if aire(c2) > 0 else c2[::-1]; rr2 = place(66, 13, genre='touche', fond='#7d1512').texte(5 if nom == 'RAT' else -8, -.3, t, 4.4); m = Maille(); I = m.anneaux([(c2, -3), (c2, 1.2), (rentre(c2, .5), 1.8)], 'INT_ROUGE'); m.bouche(I[-1], rr2.f.nom, rr2)
        sx = 12 if nom == 'RAT' else -14; m.boite(14, 16, -22, -3.2, 'INT_ROUGE', sx, -9, 1, .5); o = commande(nom, m, C, -w / 2 + cx, y0 - 12, 0, saillie=2, taille=8, course=-9.)
        temoin(nom, o, -8 if nom == 'RAT' else 16, -.6, 1.75, 5, 1.6, 'INT_JAUNE')
    for s in (-1, 1): coussin(fixe, s * 164, (y0 + y1) / 2, 123, H - 1, 6)
def coussin(m, cx, cy, w, h, r):
    c = rr(w, h, r, 4, cx, cy); I = m.anneaux([(rr(w - 2 * d, h - 2 * d, max(.6, r - d), 4, cx, cy), z) for d, z in ((0, -6), (0, -1.6), (.8, .2), (2.4, 1.3), (6, 2.2), (14, 2.9))], 'INT_CUIR_BEIGE'); m.face(I[-1], 'INT_CUIR_BEIGE')

# ------------------------------------------------------------------ panneaux MISSION, derriere la trappe
def cote_bouton(p, x, y, L, deg, R, h=3.1):
    n = len(L)
    for i, t in enumerate(L):
        a = radians(90 - deg * (i / (n - 1) - .5)); u, v = cos(a), sin(a); p.l([(x + (R - 1.8) * u, y - (R - 1.8) * v), (x + R * u, y - R * v)], .5); p.t(x + (R + 1.6) * u + (1.5 if .2 < u < .35 else -1.5 if -.35 < u < -.2 else 0), y - (R + 2.4) * v, t, h, 'm' if abs(u) < .35 else 'g' if u > 0 else 'd')
def mission(fixe):
    oy, H = -264, 175
    # pages, FMS, liaisons
    p = Pan(LP, H, F[0]); p.titre(12, 137, 7, 'SYSTEM PAGES', 4.1); N = {1: 'SUMMARY', 2: 'ENGINE', 3: 'AC ELEC', 4: 'DC ELEC', 5: 'HYD', 6: 'FUEL', 7: 'AIR', 8: 'ANTI-ICE', 9: 'FLT CTRL', 10: 'DOORS', 11: 'GEAR', 12: 'OXYGEN', 13: 'APU', 17: 'FPLN', 18: 'WEATHER', 19: 'TRAFFIC', 20: 'TERRAIN', 21: 'CAMERA', 22: 'RADAR', 23: 'EO / IR', 24: 'ESM', 25: 'LINK 16', 26: 'SELF PROT', 32: 'CLR CAS'}
    def bt(nom, x, y, t, w, h=11, **k): p.trou(rr(w + 1, h + 1, 1.5, 2, x, -y)); return cle(nom, XG + x, oy - y, t, w, h, ht=3.6, **k)
    for i, (n, t) in enumerate(N.items()): bt(f'SYSTEME_{n:02d}', 25.4 + 32.7 * (i % 4), 22 + 18 * (i // 4), t, 28, 13)
    p.titre(12, 71, 128, 'FMS L', 3.6).titre(78, 137, 128, 'FMS R', 3.6)
    for i, s in enumerate('GD'):
        for j, (n, t) in enumerate((('05', 'PERF'), ('06', 'VNAV'), ('07', 'NAV\nDATA'))): bt(f'CLAVIER_{s}_{n}', 21.5 + 66 * i + 20 * j, 145, t, 17, 14)
    p.dzus((4.8, 28), (144.2, 28), (4.8, 146), (144.2, 146)); fixe.ajoute(p.fin(), T3(XG, oy))
    # services, contre-mesures, interphone
    p = Pan(LP, H, F[0]); p.titre(12, 137, 7, 'MISSION SYSTEMS', 4.1); K = lambda x, y, w=27, h=17: p.trou(rr(w + 1, h + 1, 1.3, 2, x, -y))
    for i, (n, t) in enumerate((('SERVITUDE_MISSION', 'MSN PWR'), ('REFROIDISSEMENT_MISSION', 'COOLING'), ('RADAR_MISSION', 'RADAR'), ('OPTRONIQUE_MISSION', 'EO / IR'), ('LIAISON_16', 'LINK 16'), ('AUTOPROTECTION', 'SELF PROT'))): x, y = 32 + 42.5 * (i % 3), 23 + 21 * (i // 3); K(x, y); korry(n, XM + x, oy - y, t, 'ON', 27, 17)
    p.titre(12, 137, 61, 'COUNTERMEASURES', 4.1)
    six = dict(noms='FLARE|CHAFF|MIXED|HEAVY|PREVENT|CORRIDOR', vmax=.5, deg=-200., cles=[0., -.5] + [q for i in range(1, 5) for d in (-.01, .01) for q in (round(i * .1 + d, 3), round(i * .2 - .5, 3))] + [.5, .5])       # programme : six crans de 40 degres, un par mot (reglages_contre_mesures.lua, meme ordre). Petit palier a chaque cran : sans lui l'exporteur fond tout en un seul arc de 177 degres
    for x, n, t, L, deg, P in ((33, 'CM_SEL_MODE', 'MODE', ('OFF', 'MAN', 'SEMI', 'AUTO'), 135, {}), (80, 'CM_SEL_PROG', 'PROGRAM', ('FLR', 'CHF', 'MIX', 'HVY', 'PRE', 'COR'), 200, six)): cote_bouton(p, x, 82, L, deg, 11.4); p.t(x, 95.5, t, 3.3); p.ombre(x, 82, 8); commande(n, index(7.2, 12, 2.4), C, XM + x, oy - 82, saillie=10, **P)
    K(120, 82, 24, 17); korry('CM_BROUILLAGE', XM + 120, oy - 82, 'JAMMER', 'ON', 24, 17)
    for x, n, t in ((32, 'CM_TIR_PROG', 'PGM'), (74.5, 'CM_TIR_LEURRE', 'FLARE'), (117, 'CM_TIR_PAILLETTE', 'CHAFF')):
        K(x, 111, 27, 16); p.r.trait([(x + a * 15.4, -111 + b * 9.9) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], 1.1, col='#b3261f', emi='#ff4a3a', ferme=True); korry(n, XM + x, oy - 111, t, 'GO', 27, 16, AMBRE)
    p.titre(12, 137, 132, 'COMMUNICATIONS', 4.1)
    for x, n, t in ((25.4, 'ACARS', 'ACARS'), (58.1, 'IMPRIMANTE', 'PRINTER'), (90.8, 'LIAISON_DONNEES', 'DATALINK'), (123.5, 'APPEL_MISSION', 'CALL MSN')):
        K(x, 151, 28, 14); o = cle(n, XM + x, oy - 151, t, 28, 14, ht=3.6)
        if o.get('lampe'): temoin(n, o, 0, -4.6, 2.92, 9, 1.1)
    p.dzus((4.8, 34), (144.2, 34), (4.8, 146), (144.2, 146)); fixe.ajoute(p.fin(), T3(XM, oy))
    # radar meteo, reversions, secours, confort
    p = Pan(LP, H, F[0]); p.titre(8, 141, 7, 'WX RADAR / TCAS', 4.1); y = 27
    def rot(x, y, n, t, L=None, deg=0, R=9.4, m=None, bas=None): p.t(x, y + 13.6, t, 3.5); p.ombre(x, y, 7); cote_bouton(p, x, y, L, deg, R, 2.9) if L else p.arc(x, y, R - .6, -42, 222, .5); commande(n, m or index(6.4, 11, 2), C, XD + x, oy - y, saillie=9)
    rot(19, y, 'RADAR_METEO_SITE', 'TILT'); p.l([(19, y - 10.6), (19, y - 7.8)], .6).t(19, y - 13, '0', 3); rot(46, y, 'RADAR_METEO_GAIN', 'GAIN'); rot(80, y, 'RADAR_METEO_MODE', 'MODE', ('OFF', 'STBY', 'TEST', 'WX', 'TURB'), 144); rot(125, y, 'TCAS', 'TCAS', ('STBY', 'XPDR', 'ALT', 'TA', 'TA/RA'), 144)
    p.titre(8, 141, 52, 'REVERSION', 4.1); y = 71; rot(26, y, 'REV_EICAS', 'EICAS', ('L', 'AUTO', 'R'), 90); rot(68, y, 'REV_MFD', 'MFD', ('L', 'AUTO', 'R'), 90); p.trou(rr(25, 18, 1.3, 2, 115, -(y + 2))); korry('REV_ECRAN_D', XD + 115, oy - y - 2, 'R DSPL', 'REV', 24, 17, AMBRE)
    p.titre(8, 141, 94, 'STAB / EMERGENCY', 4.1); y = 113; rot(22, y, 'STAB_CANAL', 'CHANNEL', ('1', 'AUTO', '2'), 90)
    for x, n, t in ((52, 'TRIM_STAB', 'STAB'), (76, 'TRIM_STAB_SECOURS', 'STAB BKUP')): p.t(x, y + 14, t, 3.3).t(x, y - 9.8, 'DN', 3).t(x, y + 9.2, 'UP', 3); p.trou(cercle(6, 24, x, -y)); puits(p.k, x, -y, 6, mat='INT_NOIR'); canon(p.k, x, -y, 4.4, 3.4, -1); commande(n, levier(14, 1.4, 2.5), C, XD + x, oy - y, saillie=12, taille=6, axe=AV)
    p.trou(rr(28, 18, 1.3, 2, 115, -y)); korry('HYDRAULIQUE_SECOURS', XD + 115, oy - y, 'EMER HYD', 'ON', 27, 17)      # le generateur de secours (RAT GEN) est au plafond
    p.titre(8, 141, 136, 'COMFORT / SATCOM', 4.1); y = 154
    for x, n, t in ((28, 'CHAUFFAGE_SIEGES', 'SEAT HEAT'), (74, 'CHAUFFAGE_POSTE', 'CKPT HEAT'), (120, 'SATCOM_VOL', 'SATCOM VOL')): rot(x, y, n, t)
    p.dzus((4.8, 40), (144.2, 40), (4.8, 146), (144.2, 146)); fixe.ajoute(p.fin(), T3(XD, oy))

# ------------------------------------------------------------------ meuble
def meuble(m):
    """fond noir sous les joints, bord beige, flancs, encadrement de l'ecran du bas"""
    trous = [rr(17, 96, 1, 1, XM + 21.3, 248)] + [rr(21, 154, 1, 1, x, 243) for x in GAZ_X] + [rr(97, 46, 1, 1, XM + 99, 135), rr(80, 92, 16, 3, XM + 49.5, 38), rr(26, 35, 3, 1, XM + 49.5, -28), rr(16, 100, 1, 1, XM + 123, 25), rr(130, 28, 8, 3, 0, -172), rr(38, 32, 14, 3, XM + 40, -83.5)]
    m.plaque([(228, -441), (228, 424), (-228, 424), (-228, -441)], trous, -9, -5, 'INT_NOIR', tranche='INT_NOIR', biseau=.2)
    m.boite(453, 12.5, -5, 1.2, 'INT_GRIS_POSTE', 0, 419, 1.5, 1.5)               # reglette au-dessus des claviers
    # encadrement de l'ecran du bas (repere E4)
    q = Maille(); v0, v1 = -143, 131; vm, h = (v0 + v1) / 2, v1 - v0; q.plaque(rr(343, h, 4, 4, 0, vm), [rr(306.6, 229.6, 1.2, 2)], -12, 8, 'INT_GRIS_POSTE', biseau=1.6, bt=5.5, paroi='INT_GRIS_FONCE')
    def filet(x0, x1, y0, y1, e=.45):
        for a, b, c, d in ((x0, x1, y0, y0 + e), (x0, x1, y1 - e, y1), (x0, x0 + e, y0, y1), (x1 - e, x1, y0, y1)): q.face(q.pts([(a, c, 8.04), (b, c, 8.04), (b, d, 8.04), (a, d, 8.04)]), 'INT_NOIR')
    filet(-152, -17, -138.5, -127); filet(-10, 10, -140, -125); filet(17, 152, -138.5, -127); q.boite(18.6, 13.6, 7.6, 8.5, 'INT_GRIS_POSTE', 0, -132.5, .8, .3)
    for s in (-1, 1): q.boite(26, h, -16, -5, 'INT_GRIS_POSTE', s * 181, vm, 1, .8); q.boite(1.4, h, -5.2, -4.2, 'INT_NOIR', s * 174, vm, .3, .1)
    q.boite(400, h, -26, -18, 'INT_NOIR', 0, vm, 1, .5); M = Matrix([[*(C.m.transposed() @ E4.m).row[i], 0] for i in range(3)] + [[0, 0, 0, 1]]); M.translation = C.local(E4.o); m.ajoute(q, M)
    # bord beige : le long des claviers, puis il se resserre et remonte de chaque cote de l'ecran ; flanc jusqu'au plancher
    S = []                                                               # (point local, normale locale, x interieur, x exterieur)
    for y in (-444, -300, -150, 0, 150, 300, 390, 408): S.append((Vector((0, y, 0)), Vector((0, 0, 1)), 227, 252.5))
    n4, u4 = C.m.transposed() @ E4.n, C.m.transposed() @ E4.h; pe = lambda v: C.local(E4.p(0, v, 3)); nb = (Vector((0, 0, 1)) + n4).normalized() * 1.06; S.append((Vector((0, 421, .5)), nb, 227, 252.5))
    st = lambda t: t * t * (3 - 2 * t)
    for v in (-134, -124, -113, -102, -91, -80, -69, -58, -40, 0, 60, 126): t = st(min(1, max(0, (v + 140) / 82))); S.append((pe(v), n4, 227 - 38.5 * t, 252.5 - 47.5 * t))
    PR = [(0, -12), (0, .2), (.05, 1.6), (.16, 2.6), (.5, 3.1), (.84, 2.5), (.95, 1), (1, -1.2), (1, -9)]
    for s in (-1, 1):
        L = []; B = []
        for p, n, a, b in S: L.append([Vector((s * (a + (b - a) * k), 0, 0)) + p + n * z for k, z in PR]); e = L[-1][-1]; w = C.p(*e); B.append((e, w))
        L2 = [[l[j] for l in L] for j in range(len(PR))]; m.anneaux(L2 if s < 0 else L2[::-1], 'INT_CUIR_BEIGE', ferme=False)
        w = lambda k, z: [C.local((q.x, q.y + (-s) * k * -1 / 1000, max(-.70, z if z is not None else q.z))) for e, q in B]; haut = [e for e, q in B]; F2 = [haut, w(4, None), w(6, -.52), w(6, -.522)]
        dz = lambda k: [C.local((q.x, q.y + s * k / 1000, q.z + (-.60 - q.z) * .0)) for e, q in B]
        bande = [haut, [C.local((q.x, q.y + s * 6 / 1000, q.z - .006)) for e, q in B], [C.local((q.x, q.y + s * 7 / 1000, -.575)) for e, q in B]]; plinthe = [[C.local((q.x, q.y + s * 12 / 1000, z)) for e, q in B] for z in (-.575, -.70)]
        for G2, mat in ((bande, 'INT_CUIR_BEIGE'), (plinthe, 'INT_GRIS_FONCE')): m.anneaux(G2[::-1] if s < 0 else G2, mat, ferme=False)
        jonc = [[C.local((q.x, q.y + s * k / 1000, -.575)) for e, q in B] for k in (7, 12)]; m.anneaux(jonc[::-1] if s < 0 else jonc, 'INT_NOIR', ferme=False)
    # dos : arrondi beige puis plaque
    y = -441; pts = lambda z, d: [C.local((C.p(0, y, 0).x - d, -x / 1000, z)) for x in (252.5, 150, 50, -50, -150, -252.5)]; h0 = C.p(0, y, 0).z
    m.anneaux([pts(h0 - .30, .006), pts(h0 - .012, .006), [Vector((x, y - 4.6, -3)) for x in (252.5, 150, 50, -50, -150, -252.5)], [Vector((x, y - 2, 1.6)) for x in (252.5, 150, 50, -50, -150, -252.5)], [Vector((x, y + 1, 1.8)) for x in (252.5, 150, 50, -50, -150, -252.5)]], 'INT_CUIR_BEIGE', ferme=False)
    m.anneaux([pts(-.70, -.004), pts(h0 - .30, -.004), pts(h0 - .30, .006)], 'INT_GRIS_FONCE', ferme=False)
    a = [C.local((x, y, -.0405)) for x, y in ((11.95, -.205), (11.95, .205), (11.90, .205), (11.90, -.205))]; m.face(m.pts(a), 'INT_NOIR'); m.face(m.pts(a[::-1]), 'INT_NOIR')

def dalle(l=153.5, h=115):
    """l'ecran du bas (dessine par le jeu) et ses trois reperes suivent le cadre E4"""
    o = D.objects['ECRAN_4']; me = o.data
    if me.users > 1: me = o.data = me.copy()
    uv = me.uv_layers.active.data; q = sorted(range(4), key=lambda i: (round(uv[i].uv.y, 3), uv[i].uv.x))
    for i, (a, b) in zip(q, ((-1, -1), (1, -1), (-1, 1), (1, 1))): me.vertices[me.loops[i].vertex_index].co = E4.v(a * l, b * h)
    me.update(); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0); o.scale = (1, 1, 1); o.location = E4.p(0, 0); bpy.context.view_layer.update()
    for s, d in (('_CENTER', (0, 0)), ('_DOWN', (0, -h)), ('_RIGHT', (l, 0))): M = E4.m.to_4x4(); M.translation = E4.p(*d); D.objects['ECRAN_4' + s].matrix_world = M
def ancien():
    """retire l'ancien encadrement de l'ecran du bas et les embases des anciens basculeurs"""
    if D.objects.get('PLANCHE_BORD'): retire_ilots('PLANCHE_BORD', lambda a, b: b.z < -.02 and a.x < 11.90 and b.x < 11.93 and max(abs(a.y), abs(b.y)) < .21)
    if D.objects.get('EMBASES_BASCULEURS'): retire_ilots('EMBASES_BASCULEURS', lambda a, b: b.z < -.15 and max(abs(a.y), abs(b.y)) < .26)
def tout():
    FACES.clear(); F[:] = [Feuille('PL_PYLONE_A', 4096, 4096, 10), Feuille('PL_PYLONE_B', 4096, 4096, 10), Feuille('PL_PYLONE_C', 4096, 4096, 13)]; reserve(); ancien(); m = Maille()
    # grands panneaux d'abord, du plus haut au plus bas, pour bien remplir les feuilles
    mission(m); curseur(m); bac(m); volets(m); evenement(m); divers(m); moteurs(m)
    aerofreins(m); gaz(m); trappe(m); clavier(m); ecrans(m); trims(m); eclairage(m); audio(m); meuble(m); dalle()
    for f in F: f.ecrit()
    o = poser('PYLONE_CENTRAL', m, C); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0); o.scale = (1, 1, 1); bilan()
def bilan():
    def ici(o): p = o.matrix_world.translation; return o.type == 'MESH' and (o.name == 'PYLONE_CENTRAL' or o.name.startswith(('CK_', 'LED_')) and o.name != 'CK_NOSE_STEER' and abs(p.y) < .26 and p.z < -.13 and p.x < 11.70)
    bpy.context.view_layer.update(); L = sorted(((sum(len(p.vertices) - 2 for p in o.data.polygons), o.name) for o in D.objects if ici(o)), reverse=True); print('TRIANGLES PYLONE', sum(n for n, _ in L), 'en', len(L), 'objets', L[:8])
def essai():
    """rendus de controle seulement : cache NOSE_STEER, qui part sur la planche"""
    o = D.objects.get('CK_NOSE_STEER')
    if o: o.hide_render = True
