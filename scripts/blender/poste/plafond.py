"""Panneau de plafond. Places relevees sur l'image C_06 redressee a 3 px/mm : X(px), Y(px) convertissent en mm dans le repere du plafond (y vers l'arriere, bord avant des panneaux a -372).
Jusqu'aux tirettes coupe-feu : tout est a la place du vrai. Derriere (y > 118) : commandes propres a notre avion, dans le meme style."""
import numpy as np
from mathutils.bvhtree import BVHTree
from .pieces import *
CP = Cadre((11.515, 0, .9375), axes=((0, -1, 0), (-.942057, 0, .335452), (-.335452, 0, -.942057)))
def X(p): return (p - 30) / 3 - 291.5
def Y(p): return -372 + (1020 - p) / 3
GR, BO, NO = 'INT_PLAF_GRIS', 'INT_BOUTON', 'INT_NOIR'
FOND = '#403e39'
H1, H2, H3 = 4.7, 3.8, 3.5                                # titres, noms, positions
LED_ON, LED_AMBRE, LED_VERT, LED_ROUGE = '#ffd9a3', '#ffab38', '#7ee08c', '#ff5a3c'; LED_BLEU = '#38b6ff'
PX = 9.2
COL = ((30, 463), (471, 905), (909, 1342), (1347, 1780))
NEUFS, VOYANTS = [], []

# ------------------------------------------------------------------ motif du carbone (sergé 2/2, 16 meches de 2,6 mm)
def motif_carbone():
    d = os.path.join(RACINE, 'textures', 'motifs'); f = os.path.join(d, 'carbone_col.png')
    n, k = 1024, 16; c = n // k; j, i = np.mgrid[0:n, 0:n]; u, v = i // c, j // c; a, b = (i % c + .5) / c, (j % c + .5) / c
    chaine = ((u + v) % 4) < 2; rng = np.random.default_rng(4)
    pos = np.where(chaine, (v + u) % 4, (u + v) % 4 - 2)                                    # rang dans le flotte de deux
    t = np.where(chaine, b, 1 - a) if False else np.where(chaine, b, a); w = np.where(chaine, a, b)
    long = np.where(chaine, (pos + b) / 2, (np.where((u + v) % 4 == 2, 0, 1) + a) / 2)      # 0..1 le long du flotte
    bombe = np.sin(np.pi * np.clip(long, 0, 1)); trav = np.sqrt(np.clip(1 - (2 * w - 1) ** 2, 0, 1))
    fil = rng.normal(0, 1, (n, 1)); fil = (fil + np.roll(fil, 1, 0)) / 2; fils = np.where(chaine, np.broadcast_to(fil.T, (n, n)), np.broadcast_to(fil, (n, n)))
    h = .55 * bombe + .45 * trav; col = np.where(chaine, .62, 1.38) * (.55 + .6 * bombe * trav) * (1 + .10 * fils)
    col = np.clip((col / col.mean()) ** 2.3 * .34, 0, 1)
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 5.5 + np.where(chaine, fils * .10, 0); gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 5.5 + np.where(chaine, 0, fils * .10); l = np.sqrt(gx * gx + gy * gy + 1)
    un = np.ones((n, n))
    for s, A in (('col', (col, col, col)), ('nrm', (.5 - gx / l / 2, .5 - gy / l / 2, .5 + 1 / l / 2)), ('roughmet', (un, .34 + .10 * (1 - trav), un * .0))):
        q = D.images.new('carb', n, n); q.colorspace_settings.name = 'Non-Color' if s != 'col' else 'sRGB'; q.pixels.foreach_set(np.dstack((*A, un)).astype(np.float32).ravel()); q.filepath_raw = os.path.join(d, f'carbone_{s}.png'); q.file_format = 'PNG'; q.save(); D.images.remove(q)

class Dessin(Rect):
    """lettres etroites, au plus pres de celles des images, un peu plus grasses et plus hautes pour rester lisibles depuis l'oeil du pilote"""
    def texte(s, x, y, t, h=4.2, ancre='m', **k): k.setdefault('graisse', 600); k['larg'] = min(k.get('larg', 999), len(t) * h * .68); return super().texte(x, y, t, h, ancre, **k)
# ------------------------------------------------------------------ feuilles : les plaques sont rangees par colonnes, les petites pieces dans un coin reserve
class Reserve:
    def __init__(s, plaques):
        s.F = [Feuille('PL_PLAFOND_' + n, 4096, 4096, PX) for n in 'AB']; H = 4096 / PX - 1; s.c = [[f, i, .5, H - (205 if k == 1 and i == 2 else 0)] for k, f in enumerate(s.F) for i in range(3)]; s.R = {}
        for n, (a, b, c, d) in sorted(plaques.items(), key=lambda q: q[1][1] - q[1][3]):
            w, h = (c - a) / 3 + 2, (d - b) / 3 + 2; k = min((k for k in s.c if k[2] + h <= k[3]), key=lambda k: k[3] - k[2] - h, default=None); assert k, ('feuilles pleines', n)
            s.R[n] = s.rect(k[0], 4 + k[1] * 148 * PX, k[2] * PX, w, h, X(a) - 1, Y(d) - 1, 'plaque', FOND); k[2] += h + .8
        s.x, s.y, s.l, s.x0, s.x1 = 4 + 296 * PX, s.c[5][3] * PX + 6, 0, 4 + 296 * PX, 4088; s.f = s.F[1]
    def rect(s, f, *a): r = Dessin(f, *a); f.R.append(r); f.ly = max(f.ly, a[1] + a[3] * PX); return r
    def petit(s, w, h, genre='touche', fond=NOIR):
        a, b = w * PX, h * PX
        if s.x + a > s.x1: s.x, s.y, s.l = s.x0, s.y + s.l + 5, 0
        if s.y + b >= 4092 and s.f is s.F[1]: s.f = Feuille('PL_PLAFOND_C', 2048, 2048, PX); s.F.append(s.f); s.x0, s.x1, s.x, s.y, s.l = 4, 2040, 4, 4, 0
        assert s.y + b < (4092 if s.f is s.F[1] else 2044), 'coin des petites pieces plein'
        r = s.rect(s.f, s.x, s.y, w, h, -w / 2, -h / 2, genre, fond); s.x += a + 5; s.l = max(s.l, b); return r

# ------------------------------------------------------------------ plaque et son contenu
class Plaque:
    def __init__(s, z, nom, boite, vis):
        s.z, s.nom, s.b, s.T = z, nom, boite, []; s.r = z.res.R[nom]; s.vis = [(X(a), Y(b)) for a, b in vis]
    def titre(s, t, x, y, *L, h=H1):
        q = len(t) * h * 1.06 + 5; L = [(a, min(b, x - q)) if b < x else (max(a, x + q), b) for a, b in L] if len(L) == 2 else L
        if y - s.b[1] < 50: L = [(max(a, s.b[0] + 38), min(b, s.b[2] - 38)) for a, b in L]
        for a, b in L:
            if b - a > 5: s.r.trait([(X(a), Y(y)), (X(b), Y(y))], .5)
        s.r.texte(X(x), Y(y), t, h); return s
    def t(s, x, y, t, h=H3, ancre='m', **k): s.r.texte(X(x), Y(y), t, h, ancre, **k); return s
    def l(s, *P, e=.5): s.r.trait([(X(a), Y(b)) for a, b in P], e); return s
    def cadre(s, x0, y0, x1, y1, vides=(), rc=2.6):
        """filet arrondi, interrompu en haut par les noms : vides = [(debut, fin)] en px"""
        a, b, c, d = X(x0), Y(y1), X(x1), Y(y0); V = sorted((X(u), X(v)) for u, v in vides); g, f = (V[0][0], V[-1][1]) if V else ((a + c) / 2,) * 2
        arc = lambda cx, cy, a0: [(cx + rc * cos(radians(a0 + i * 18)), cy + rc * sin(radians(a0 + i * 18))) for i in range(6)]
        P = []
        if g > a + rc: P += [(g, d), *arc(a + rc, d - rc, 90)]
        else: P += [(a, d - 2.6)]
        P += [*arc(a + rc, b + rc, 180), *arc(c - rc, b + rc, 270)]
        if f < c - rc: P += [*arc(c - rc, d - rc, 0), (f, d)]
        else: P += [(c, d - 2.6)]
        s.r.trait(P, .5)
        for (_, u), (v, _) in zip(V, V[1:]): s.r.trait([(u, d), (v, d)], .5)
        return s
    def nom_cadre(s, x, y0, y1, noms, lx, h2=H2):
        """nom(s) au-dessus d'un bouton, le dernier interrompt le filet ; lx : demi-largeur du filet en px"""
        for i, n in enumerate(noms): s.t(x, y0 - 14 * (len(noms) - 1 - i), n, h2)
        q = len(noms[-1]) * h2 * 1.02 + 4; s.cadre(x - lx, y0, x + lx, y1, [(x - q, x + q)])
    def finir(s):
        x0, y0, x1, y1 = X(s.b[0]), Y(s.b[3]), X(s.b[2]), Y(s.b[1])
        for q in s.T: xs, ys = [p[0] for p in q], [p[1] for p in q]; s.r.trous.append([min(xs), min(ys), max(xs), max(ys)])
        s.z.fixe.plaque(rr(x1 - x0, y1 - y0, 1.2, 2, (x0 + x1) / 2, (y0 + y1) / 2), s.T, -4.5, 0, s.r.f.nom, s.r, tranche=GR, biseau=.9, bt=.3, paroi=NO)
        for k, (x, y) in enumerate(s.vis): vis_plafond(s.z.fixe, x, y, (17 * k + int(abs(y) * 7)) % 40 - 8)
def vis_plafond(m, x, y, a=10, z=0, mat='INT_ACIER_NOIR'):
    """vis quart de tour dans son bossage"""
    C = lambda r, n=18: cercle(r, n, x, y)
    I = m.anneaux([(C(5.15), z - .1), (C(4.95), z + .45), (C(4.1), z + .55), (C(3.9), z + .02)], GR); m.bouche(I[-1], NO)
    k = Maille(); k.plaque(cercle(3.6, 18), [rr(1.15, 5.9, .3, 1)], 0, .75, mat, tranche=mat, biseau=.35, bt=.1, paroi=NO); m.ajoute(k, Matrix.Translation((x, y, z)) @ Matrix.Rotation(radians(a), 4, 'Z'))

# ------------------------------------------------------------------ pieces mobiles
def carre(w=14.7, haut=.1, bande=False):
    """touche carree lumineuse, face lisse au fond de son cadre ; bande : barrette qui la coupe en deux"""
    m = Maille(); c = rr(w, w, .7, 2); I = m.anneaux([(c, -5), (c, haut - .35), (rentre(c, .35), haut)], BO); m.bouche(I[-1], BO)
    if bande: m.boite(w - .9, 1.0, haut - .1, haut + .45, BO, 0, 0, .2, .2)
    return m
def tige():
    m = Maille(); m.tour([(2.1, -2), (2.15, 4), (2.35, 8), (2.9, 11.8), (3.05, 13.9), (2.85, 15.2), (2.3, 16.1), (1.3, 16.6), (0, 16.75)], 'INT_PLAF_LEVIER', 16); return m
def tige_verrou():
    """basculeur a verrou : il faut tirer le gros embout pour passer le cran"""
    m = Maille(); m.tour([(2.7, -2), (2.7, 7), (2.9, 7.8), (2.9, 9.6)], 'INT_ACIER_NOIR', 16); m.tour([(2.8, 8.8), (3.7, 9.0), (4.1, 9.8), (4.1, 15.4), (3.85, 16.7), (3.2, 17.6), (1.9, 18.1), (0, 18.25)], 'INT_PLAF_LEVIER', 18); return m
def bec():
    """bouton a bec : disque, barre large qui monte du bord vers le milieu, trait blanc"""
    m = Maille(); m.tour([(12.2, .3), (12.2, 3.0), (11.8, 3.6), (0, 3.9)], BO, 36); zt = lambda y: min(4.2 + (12.2 - y) * .824, 12.6)
    a = math.acos(7.3 / 12.2); C = [(12.2 * cos(a + (pi - 2 * a) * i / 8), 12.2 * sin(a + (pi - 2 * a) * i / 8)) for i in range(9)] + [(-7.3, 2), (-7.3, -9.2), (-4.6, -14.2), (4.6, -14.2), (7.3, -9.2), (7.3, 2)]; E = rentre(C, .45)
    I = m.anneaux([(C, .3), [(x, y, zt(y) - .45) for x, y in C], [(x, y, zt(y)) for x, y in E]], BO)[-1]; m.face(I[:10] + [I[14]], BO); m.face(I[9:15], BO)
    for u, v in ((11.4, 2.02), (2.02, -5.2)): m.face(m.pts([(-.5, u, zt(u) + .07), (-.5, v, zt(v) + .07), (.5, v, zt(v) + .07), (.5, u, zt(u) + .07)]), 'INT_GRAVURE')
    return m
def cannele(r=7.0, h=17, jupe=12.2):
    """bouton de temperature ou de lumiere : jupe plate, corps cannele haut, trait blanc"""
    m = Maille(); m.tour([(jupe, .3), (jupe, 2.4), (jupe - .7, 3.3), (r + 1.4, 4.4), (r + .2, 5.4)], BO, 32); m.tour([(r, 4.8, 1), (r * .97, h - 1.2, 1), (r * .9, h - .2, .5), (r * .82, h, 0), (0, h)], BO, 60, dents=12, creux=1.0)
    m.face(m.pts([(-.5, 1.2, h + .06), (.5, 1.2, h + .06), (.5, r * .82, h + .06), (-.5, r * .82, h + .06)]), 'INT_GRAVURE'); m.face(m.pts([(-.45, r + .12, h - 1.6), (.45, r + .12, h - 1.6), (.45, r + .12, 6), (-.45, r + .12, 6)][::-1]), 'INT_GRAVURE'); return m
LG, HG = 22.4, 27.6                                       # gardes : largeur, hauteur
def garde(mat=None):
    """garde a charniere (en haut, a l'origine). sans matiere : couvercle transparent ; sinon plein, avec sa fenetre"""
    m = Maille(); w, h = LG, HG; c = rr(w, h, 1.1, 2, 0, -h / 2 + 1); e = 6.2; k = mat or 'INT_PLAF_ACRYL'
    if mat: m.plaque(c, [rr(12.8, 13.2, .5, 2, 0, -h / 2 - .4)], 1.0, e, mat, tranche=mat, biseau=.7, bt=.4)
    else:
        q = rentre(c, .75); m.plaque(c, [q], e - .9, e, k, tranche=k, biseau=.25, bt=.12); m.anneaux([(c, .9), (c, e - .9)], k); v = rr(w - 5, h - 5, .5, 2, 0, -h / 2 + 1)       # la vitre n'est pas posee : INT_VERRE blanchit le fond, qui est noir sur les images
        m.plaque(rentre(c, .75), [v], 1.6, 3.2, BO, tranche=BO, biseau=.2, bt=.2, paroi=BO)
    m.boite(w - 1.4, 3.2, e - .3, e + .9, k if mat else NO, 0, -.9, .4, .5); m.boite(w + 1.0, 1.6, 2.2, e + .2, k if mat else NO, 0, .3, .5, .5); m.tube([(-w / 2 - .7, .3, 3.6), (w / 2 + .7, .3, 3.6)], .8, 'INT_ACIER_NOIR', 8); return m
def buse(m, x, y, r=30.5):
    """aerateur orientable : coupelle noire et buse metallique basculee vers l'arriere"""
    z = -2.6; m.tour([(r + 1.6, z - .2), (r + 1.6, z + .7), (r + .9, z + 1.4), (r - .6, z + 1.4), (r - 1.4, z + .6), (r * .88, z - 3), (r * .80, z - 7)], 'INT_PLAF_PEINT', 48, x, y); m.tour([(r * .80, z - 7), (r * .77, z - 4.5), (r * .72, z - 4), (r * .66, z - 7), (r * .58, z - 11), (r * .5, z - 13), (0, z - 13)], 'INT_PLAF_BUSE', 48, x, y)
    k = Maille(); R = 14.2; k.tour([(R * 1.12, -13), (R * 1.18, -6), (R * 1.08, 0), (R * .93, 5), (R * .90, 9), (R * .98, 14.5), (R * 1.08, 17), (R * 1.08, 17.9), (R * 1.0, 18.3), (R * .92, 17.6)], 'INT_PLAF_BUSE', 36); k.tour([(R * .92, 17.6), (R * .80, 10), (R * .78, -6), (0, -6)], NO, 36)
    m.ajoute(k, Matrix.Translation((x, y, z - 4)) @ Matrix.Rotation(radians(-14), 4, 'X') @ Matrix.Rotation(radians(6), 4, 'Y'))

# ------------------------------------------------------------------ zone
def cles_de(o): return float(o['vmin']), float(o['vmax'])
class Zone:
    def __init__(s, plaques): s.res, s.fixe = Reserve(plaques), Maille()
    # poussoirs
    def cle(s, P, nom, px, py, leg=(), bande=False, garde_=None, haut=.1, valeurs=None, **k):
        """bouton carre centre en (px, py). leg : [(texte, lampe, place -1/0/1, couleur)]. garde_ : (argument ou None, titre, matiere). valeurs : [(valeur, enfoncement 0..1)] si la commande n'est pas un poussoir"""
        x, y = X(px), Y(py); dy = -1.6 if garde_ else 0; P.T.append(rr(18.4, 18.4, 1.2, 2, x, y + dy)); f = s.fixe
        if garde_: f.plaque(rr(LG + 1.2, HG + 1.4, 1.2, 2, x, y), [rr(15.2, 15.2, .6, 2, x, y + dy)], -4, .8, BO, tranche=BO, biseau=.5, bt=.4, paroi=NO)
        else: f.plaque(rr(17.9, 17.9, 1.1, 2, x, y), [rr(15.2, 15.2, .6, 2, x, y)], -4, .9, BO, tranche=BO, biseau=.5, bt=.5, paroi=NO)
        neuf = 'CK_' + nom not in D.objects or nom in NEUFS
        m = touche(14.7, 14.7, haut=haut, r=1.6) if haut > 3 else carre(14.7, haut, bande); lampes = [l for l in leg if l[1]]
        if lampes: k.setdefault('voyant', 1); 'lampe' in k or D.objects.get('CK_' + nom) and D.objects['CK_' + nom].get('lampe') or k.setdefault('lampe', lampes[0][1])
        if garde_: k['cache'] = f'CK_{nom}_CACHE'
        o = commande(nom, m, CP, x, y + dy, saillie=haut + .4, taille=8, **k)
        if valeurs: s.mouvement(o, nom, 'location', [(v, CP.p(x, y + dy, -1.6 * e)) for v, e in valeurs]); o['genre'] = 'KORRY'
        for i, (t, a, w, c) in enumerate(leg):
            h = 6.2 if w else 12.6; r = s.res.petit(13, h, fond='#121314'); L = t.split('\n')
            for j, q in enumerate(L): r.texte(0, ((len(L) - 1) / 2 - j) * 4.6, q, 3.5, larg=11.6, col='#191a1c', emi=c)
            g = Maille(); g.face(g.pts([(-6.5, -h / 2, 0), (6.5, -h / 2, 0), (6.5, h / 2, 0), (-6.5, h / 2, 0)]), r.f.nom, [r.uv(u, v) for u, v in ((-6.5, -h / 2), (6.5, -h / 2), (6.5, h / 2), (-6.5, h / 2))])
            q = poser(f'LED_{nom}' + (f'_{i + 1}' if i else ''), g, CP, 0, 3.6 * w, haut + .08, 'CK_COMMANDES', o); q['lampe'] = a; VOYANTS.append((q.name, a, t, 'CK_' + nom, o['typ']))
        if garde_:
            a, ti, mat = garde_; K = dict(typ='CACHE', genre='CACHE', deg=-125., vmin=0., vmax=1., pas=1., axe=(1, 0, 0))
            if a: K.update(arg=a, titre=ti, systeme=o['systeme'], noms='FERME|OUVERT'); NEUFS.append(nom + '_CACHE')
            commande(nom + '_CACHE', garde(mat), CP, x, y + HG / 2 - 1, saillie=5, taille=6, **K); D.objects[f'PTR_{nom}_CACHE'].location = CP.v(0, -HG + 5, 6.4)
        return o
    def mouvement(s, o, nom, chemin, V):
        """anime une piece dont le mouvement ne suit pas son type : [(valeur, position)]"""
        for c in ('axe', 'glisse'): o.pop(c, None)
        o.rotation_quaternion = (1, 0, 0, 0)
        if chemin != 'location': o.location = o['_lieu'] if '_lieu' in o else o.location
        action(o, f"{int(o['arg'])}_CK_{nom}", chemin, [(100 + 100 * v, q) for v, q in V]); setattr(o, chemin, V[0][1])
    # basculeurs
    def bascule(s, P, nom, px, py, textes=(), verrou=False, valeurs=None, lt=99, pos=(8.1, .9, -3.1), **k):
        """textes : [(place 1 haut / 0 / -1 bas, texte)] a droite. valeurs : [(valeur, inclinaison -1..1)] ; vers le haut = 1. lt : largeur maxi des textes (mm). pos : hauteur des textes haut, milieu, bas ; remontes pour que le levier ne les cache pas depuis l'oeil du pilote (verifie au lancer de rayons)"""
        x, y = X(px), Y(py); P.r.arc(x, y, 7.7, 0, 360, .5); P.T.append(cercle(6.7, 28, x, y)); f = s.fixe
        f.anneaux([(cercle(6.7, 28, x, y), -.25), (cercle(6.1, 28, x, y), -1.4)], BO)
        if verrou: f.tour([(6.1, -1.4), (6.0, -.5), (5.5, 0), (5.0, -.4), (4.8, -6), (0, -6)], 'INT_ACIER_NOIR', 28, x, y, matc=NO)
        else: f.tour([(6.1, -1.4), (5.6, -2.2), (4.6, -3.4), (3.2, -3.8), (2.2, -3.4), (0, -3.4)], 'INT_PLAF_PUITS', 28, x, y)
        for w, t in textes: v = pos[1 - w]; P.r.texte(x + (8.7 if abs(v) > 4 else 9.2), y + v, t, H3, 'g', larg=lt)
        V = valeurs or [(0, -1), (1, 1)]; K = [q for v, e in V for q in (float(v), e * .5)]; o = D.objects.get('CK_' + nom); typ = k.get('typ') or o['typ']
        if typ in ('POUSSOIR', 'BOUTON'):
            o = commande(nom, tige_verrou() if verrou else tige(), CP, x, y, z=-3, saillie=11, taille=6, **k); o.location = CP.p(x, y, -3); a = CP.m @ Vector((1, 0, 0)); o.pop('glisse', None)
            action(o, f"{int(o['arg'])}_CK_{nom}", 'rotation_quaternion', [(100 + 100 * v, Quaternion(a, radians(-22 * e))) for v, e in V]); o['axe'] = list(a); o['deg'] = -44.; o['cles'] = K; o['genre'] = 'TOG'; return o
        return commande(nom, tige_verrou() if verrou else tige(), CP, x, y, z=-3, saillie=11, taille=6, axe=(1, 0, 0), **{**dict(deg=-44., cles=K, genre='TOG'), **k})
    # selecteurs a bec
    def bec(s, P, nom, px, py, angles, arc=(-14, 214), valeurs=None, **k):
        """angles : crans en degres depuis le haut, + vers la gauche ; valeurs : valeur de chaque cran"""
        x, y = X(px), Y(py); P.r.arc(x, y, 13.2, *arc, .5)
        for a in angles: u, v = -sin(radians(a)), cos(radians(a)); P.r.trait([(x + 13.2 * u, y + 13.2 * v), (x + 15.4 * u, y + 15.4 * v)], .5)
        o = D.objects.get('CK_' + nom); typ = k.get('typ') or o['typ']; V = valeurs
        if typ == 'POUSSOIR':
            o = commande(nom, bec(), CP, x, y, saillie=10, taille=11, **k); o.location = CP.p(x, y, 0); o.pop('glisse', None); a = CP.m @ Vector((0, 0, 1))
            action(o, f"{int(o['arg'])}_CK_{nom}", 'rotation_quaternion', [(100 + 100 * (v0 + (v1 - v0) * i / 8), Quaternion(a, radians(a0 + (a1 - a0) * i / 8))) for (v0, a0), (v1, a1) in [((0, V[0]), (1, V[1]))] for i in range(9)]); o['axe'] = list(a); o['deg'] = -90.; o['cles'] = [0., -V[0] / 90, 1., -V[1] / 90]; o['genre'] = 'SEL'; return o
        return commande(nom, bec(), CP, x, y, saillie=10, taille=11, **{**dict(deg=-90., cles=[q for v, a in V for q in (float(v), -a / 90)], genre='SEL'), **k})
    def rond(s, P, nom, px, py, r=7.0, h=17, jupe=12.2, ra=14.2, arc=True, **k):
        x, y = X(px), Y(py)
        if arc: fleche(P.r, x, y, ra)
        return commande(nom, cannele(r, h, jupe), CP, x, y, z=k.pop('z', 0), saillie=12, taille=10, **{**dict(deg=-270.), **k})
def bouts(r, x, y, ra, a, b, h=3.3):
    """les deux bouts de course, de chaque cote du bouton : en dessous, le bouton les cache"""
    r.texte(x - ra - .8, y + 2, a, h, 'd', larg=7.4); r.texte(x + ra + .8, y + 2, b, h, 'g', larg=5.8)
def fleche(r, x, y, ra, a0=212, a1=-28):
    r.arc(x, y, ra, a1 + 8, a0, .5); a = radians(a1 + 3); u, t = Vector((cos(a), sin(a))), Vector((sin(a), -cos(a))); c = Vector((x, y)) + u * ra; r.aplat([tuple(c + t * 2.2), tuple(c - t * 1.2 + u * 1.5), tuple(c - t * 1.2 - u * 1.5)])

# ------------------------------------------------------------------ plaques : bords en px, vis
PLAQ = {'ELT': (30, 270, 463, 408), 'HYD1': (30, 413, 463, 557), 'HYD2': (30, 562, 463, 680), 'ELEC': (30, 685, 463, 1020), 'CABINE': (471, -25, 905, 186), 'SONS': (471, 191, 905, 332), 'CARB': (471, 338, 905, 710), 'MOTEUR': (471, 717, 905, 876), 'APU': (471, 881, 905, 1020), 'AIR': (909, -25, 1342, 1025), 'PRESS': (1347, 283, 1780, 542), 'PB': (1347, 550, 1780, 692), 'FEUX': (1347, 698, 1780, 912), 'SIGNES': (1347, 918, 1780, 1025)}
def coins(b):
    """une vis a chaque coin, entierement dans la plaque ; les plaques tres hautes en ont aussi le long des bords"""
    y = [b[1] + 25, b[3] - 25]; n = max(0, round((b[3] - b[1]) / 340) - 1)
    return tuple((x, y[0] + (y[1] - y[0]) * k / (n + 1)) for x in (b[0] + 18, b[2] - 18) for k in range(n + 2))
VIS = {n: coins(b) for n, b in PLAQ.items()}

def neuf(nom, arg, titre, sy, typ='POUSSOIR', effet=False, **k): NEUFS.append(nom); return dict(arg=arg, titre=titre + ('' if effet else ' (sans effet)'), systeme=sy, typ=typ, **k)
SEL3 = lambda *n: dict(vmin=0., vmax=.1 * (len(n) - 1), pas=.1, noms='|'.join(n))

def gauche(z):
    P = z.p('ELT'); P.titre('ELT', 375, 286, (335, 354), (396, 415)); z.bascule(P, 'ELT', 374, 354, verrou=True); P.t(401, 330, 'ON', ancre='g').t(408, 350, 'ARM/', ancre='g').t(408, 362, 'RESET', ancre='g')
    P.t(292, 379, 'FOR AVIATION', H2).t(292, 392, 'EMER USE ONLY', H2).l((222, 402), (345, 402)); f = z.fixe
    for x in (116, 154): P.T.append(cercle(1.7, 12, X(x), Y(356)))
    P.T.append(cercle(3.6, 20, X(245), Y(356))); q = z.res.petit(8, 8, fond='#121314'); q.aplat(cercle(2.3, 24), col='#2a1410', emi='#ff2c14'); m = Maille(); m.bouche(m.pts([(a, b, 0) for a, b in cercle(3.5, 24)]), q.f.nom, q); led('ELT', int(D.objects['CK_ELT']['lampe']), CP, X(245), Y(356), m=m, z=-1.2); D.objects['CK_ELT']['voyant'] = 1; VOYANTS.append(('LED_ELT', 3755, 'pastille', 'CK_ELT', 'POUSSOIR'))
    P = z.p('HYD1'); P.titre('HYDRAULIC', 245, 433, (60, 192), (298, 435))
    for x, n, t, k in ((131, 'HYD_COUPURE', 'L HYD SOV', dict(valeurs=[(0, 0), (1, 1)])), (363, 'HYD_COUPURE_D', 'R HYD SOV', neuf('HYD_COUPURE_D', 9351, 'Hydraulique : robinet coupe-feu droit', 'HYDRAULIQUE', noms='NORMAL|COUPURE'))):
        P.nom_cadre(x, 446, 549, [t], 39); z.cle(P, n, x, 502, [('CLSD', 9560 if n[-1] != 'D' else 9561, -1, LED_AMBRE)], garde_=(None, '', None) if n == 'HYD_COUPURE' else (9352, 'Cache robinet coupe-feu droit', None), **k)
    P = z.p('HYD2'); P.titre('HYDRAULIC', 245, 577, (60, 192), (298, 435)); P.l((186, 602), (186, 592), (199, 592)).l((228, 592), (278, 592)).l((308, 592), (322, 592), (322, 598))
    for x, n in ((134, '1B'), (213, '3A'), (293, '3B'), (373, '2B')):
        P.t(x, 592, n, H2); a = n == '3A'; z.bascule(P, 'POMPE_HYD_' + n, x, 629, ((1, 'AUTO'), (0, 'OFF'), (-1, 'ON')) if a else ((1, 'ON'), (0, 'OFF'), (-1, 'AUTO')), valeurs=[(0, 0), (.1, 1), (.2, -1)] if a else [(0, 0), (.1, -1), (.2, 1)], lt=8.4, pos=(8.1, 3.3, -.7))
    P = z.p('ELEC'); P.titre('ELECTRICAL', 241, 698, (60, 184), (300, 431)); P.t(115, 717, 'BATT MASTER', H2); z.bascule(P, 'BATT_MASTER', 115, 755, ((1, 'OFF'), (0, 'EMS'), (-1, 'ON')), True, [(-1, 1), (0, 0), (1, -1)], **neuf('BATT_MASTER', 9350, 'Batteries : arret, secours, marche', 'ELECTRIQUE', 'BASCULE3', True, vmin=-1., vmax=1., pas=1., defaut=-1., noms='ARRET|SECOURS|MARCHE'))
    for x, y, n, t in ((290, 758, 'SERVITUDE_EXT_AC', 'EXT AC'), (374, 758, 'SERVITUDE_EXT_DC', 'EXT DC'), (108, 859, 'GENERATEUR_1', 'GEN 1'), (192, 859, 'GENERATEUR_2', 'GEN 2'), (290, 859, 'GENERATEUR_3', 'GEN 3'), (374, 859, 'GENERATEUR_4', 'GEN 4'), (241, 965, 'GENERATEUR_APU', 'APU GEN')): P.nom_cadre(x, y - 41, y + 36, [t], 36); z.cle(P, n, x, y, [('ON', lampe(n), -1, LED_ON)] + ([('AVAIL', 9583, 1, LED_BLEU)] if n == 'SERVITUDE_EXT_AC' else []), True)
    P.nom_cadre(107, 903, 1006, ['EMER DC PWR'], 39); z.cle(P, 'BUS_SECOURS', 107, 958, [('ON', 3784, -1, LED_AMBRE)], garde_=(9381, 'Cache alimentation continue de secours', 'INT_ROUGE'))
    P.nom_cadre(375, 903, 1006, ['RAT GEN'], 39); z.cle(P, 'GENERATEUR_SECOURS', 375, 958, [('ON', lampe('GENERATEUR_SECOURS'), -1, LED_ON)], garde_=(9382, 'Cache generateur de la turbine de secours', None))
def lampe(n): return int(D.objects['CK_' + n]['lampe'])
def centre_g(z):
    P = z.p('CABINE'); P.titre('CABIN SYSTEMS', 689, -8, (503, 610), (768, 875)); P.nom_cadre(561, 62, 138, ['CABIN', 'OUTLETS'], 36); z.cle(P, 'CABINE_PRISES', 561, 101, [('OFF', 9570, 0, LED_ON)], **neuf('CABINE_PRISES', 9357, 'Cabine : prises electriques', 'CABINE', noms='MARCHE|ARRET'))
    P.nom_cadre(820, 62, 138, ['CABIN', 'POWER'], 36); z.cle(P, 'DELESTAGE', 820, 101, [('OFF', 3790, 0, LED_ON)])
    # deux ajouts dans le vide du milieu, demandes par Luke : la porte du poste et les masques des passagers
    P.nom_cadre(647, 62, 138, ['COCKPIT', 'DOOR'], 36); z.cle(P, 'PORTE_POSTE_VERROU', 647, 101, [('LOCK', 9584, 0, LED_ON)])
    P.nom_cadre(734, 54, 146, ['PAX', 'OXYGEN'], 36); z.cle(P, 'MASQUES_LARGAGE', 734, 109, [('ON', 9585, 0, LED_AMBRE)], garde_=(None, '', None), valeurs=[(0, 0), (1, 1)])
    P = z.p('SONS'); P.titre('AURAL WARNING', 688, 207, (503, 602), (775, 876)); P.t(634, 225, 'CH 1', H2).t(748, 225, 'CH 2', H2).cadre(594, 225, 788, 325, [(616, 652), (730, 766)])
    for i, x in ((1, 634), (2, 748)): z.cle(P, f'ALARME_SONORE_{i}', x, 278, [('MUTED', 9570 + i, 0, LED_AMBRE)], garde_=(9354 + i, f'Cache alarme sonore, voie {i}', None), **neuf(f'ALARME_SONORE_{i}', 9352 + i, f'Alarmes sonores : couper la voie {i}', 'ALARMES', noms='NORMAL|COUPEE'))
    P = z.p('CARB'); P.titre('FUEL', 688, 352, (503, 656), (720, 876))
    for c, x, g in (('G', 560, 0), ('D', 819, 1)):
        q = 'LR'[g]; P.t(x, 364, q, H2).t(x, 380, 'WING FEED', H2, larg=20.5); a, b = x - 48, x + 48; P.l((a + 12, 380), (a, 380), (a, 598), (a + 12, 598)).l((b - 12, 380), (b, 380), (b, 598), (b - 12, 598)).l((a + 12, 612), (a, 612), (a, 698), (a + 12, 698)).l((b - 12, 612), (b, 612), (b, 698), (b - 12, 698)); co = ('gauche', 'droite')[g]
        P.nom_cadre(x, 420, 500, ['AUX PUMP'], 37, 3.6); z.cle(P, 'POMPE_AUX_' + c, x, 462, [('ON', 9573 + g, 0, LED_ON)], **neuf('POMPE_AUX_' + c, 9358 + g, f'Carburant : pompe auxiliaire {co}', 'CARBURANT', noms='ARRET|MARCHE'))
        P.nom_cadre(x, 512, 592, ['PRI PUMPS'], 37, 3.6); z.cle(P, 'POMPE_CARB_' + c, x, 554, [('ON', 9562 + g, 0, LED_ON)], valeurs=[(0, 0), (.1, .5), (.2, 1)])
        P.nom_cadre(x, 616, 693, [q + ' RECIRC'], 36, 3.6); z.cle(P, 'CARB_RECIRC_' + c, x, 656, [('OFF', 9575 + g, 0, LED_ON)], **neuf('CARB_RECIRC_' + c, 9360 + g, f'Carburant : recirculation {co}', 'CARBURANT', noms='MARCHE|ARRET'))
    P.t(687, 368, 'WING XFER', H2).t(687, 381, 'AUTO').t(673, 490, 'OFF'); z.bec(P, 'TRANSFERT_CARB', 687, 434, (0, 180), (-68, 248), [(0, 90), (.1, 180), (.2, 270)], deg=-360., cles=[0., -.25, .1, -.5, .2, -.75])
    for s in (-1, 1): e = lambda a, b: (X(687 + s * a), Y(434 + b)); P.r.aplat([e(47, -3), e(58, -3), e(58, -9), e(72, 0), e(58, 9), e(58, 3), e(47, 3)])
    P.nom_cadre(688, 503, 580, ['XFEED SOV'], 38, 3.6); z.cle(P, 'CARB_INTERCOM', 688, 543, [('OPEN', 9577, -1, LED_ON)], True, **neuf('CARB_INTERCOM', 9362, 'Carburant : robinet d\'intercommunication', 'CARBURANT', noms='FERME|OUVERT'))
    P.t(687, 588, 'AFT XFER', H2).t(687, 602, 'AUTO').t(652, 617, 'OFF', ancre='d').t(722, 617, 'ON', ancre='g'); z.bec(P, 'CARB_TRANSFERT_AR', 687, 655, (45, 0, -45), valeurs=[(0, 45), (.1, 0), (.2, -45)], **neuf('CARB_TRANSFERT_AR', 9363, 'Carburant : transfert arriere', 'CARBURANT', 'SELECTEUR', defaut=.1, **SEL3('ARRET', 'AUTO', 'MARCHE')))
    P = z.p('MOTEUR'); P.titre('ENGINE', 686, 729, (503, 640), (732, 876)); P.t(567, 756, 'START', H2).t(567, 770, 'AUTO').t(533, 785, 'L CRANK', ancre='d', larg=13).t(601, 785, 'R CRANK', ancre='g', larg=14.5); z.bec(P, 'DEMARREUR', 566, 823, (45, 0, -45), valeurs=[(0, 45), (.1, 0), (.2, -45)], **neuf('DEMARREUR', 9364, 'Demarrage : brassage gauche, auto, brassage droite', 'MOTEURS', 'SELECTEUR', True, defaut=.1, **SEL3('BRASSAGE GAUCHE', 'AUTO', 'BRASSAGE DROITE')))
    P.t(687, 761, 'IGNITION', H2).cadre(652, 785, 722, 858); z.cle(P, 'ALLUMAGE', 687, 821, [('ON', 3741, 0, LED_ON)])
    P.titre('MODE', 799, 757, (738, 772), (827, 861), h=H2).t(760, 776, 'L', H2).t(836, 776, 'R', H2)
    for g, (c, x) in enumerate((('G', 760), ('D', 836))): z.bascule(P, 'MOTEUR_MODE_' + c, x, 824, ((1, 'N1'), (-1, 'EPR')), True, lt=6.4, pos=(8.1, 0, 2.5), **neuf('MOTEUR_MODE_' + c, 9365 + g, 'Regulation moteur %s : EPR ou N1' % ('gauche', 'droit')[g], 'MOTEURS', 'BASCULE2', noms='EPR|N1'))
    P = z.p('APU'); P.titre('APU', 684, 895, (503, 655), (713, 876)); P.t(683, 922, 'RUN').t(649, 937, 'OFF', ancre='d').t(718, 937, 'START', ancre='g'); z.bec(P, 'APU_MARCHE', 683, 974, (45, 0, -45), valeurs=[(-1, 45), (0, 0), (1, -45)])
def centre_d(z):
    P = z.p('AIR'); P.titre('TEMPERATURE', 1129, -8, (943, 1052), (1206, 1316)); N = lambda x, y, *t: [P.t(x, y - 14 * (len(t) - 1 - i), k, H2) for i, k in enumerate(t)]
    for x, n, t in ((991, 'TEMP_POSTE', 'COCKPIT'), (1129, 'TEMP_MISSION', 'FWD CABIN'), (1268, 'TEMP_ARRIERE', 'AFT CABIN')): P.t(x, 14, t, H2); bouts(P.r, X(x), Y(74), 14.2, 'COLD', 'HOT'); z.rond(P, n, x, 74)
    P.titre('BLEED / AIR COND', 1129, 126, (943, 1034), (1224, 1316))
    for x, n, t, a, l, leg in ((1041, 'AIR_RECIRC', 'RECIRC', 9367, 9578, 'OFF'), (1131, 'AIR_MELANGE', 'TRIM AIR', 9368, 9579, 'OFF')): P.nom_cadre(x, 146, 232, [t], 37); z.cle(P, n, x, 192, [(leg, l, 0, LED_ON)], **neuf(n, a, {'RECIRC': 'Air : recirculation', 'TRIM AIR': 'Air : melange chaud'}[t], 'AIR', noms='MARCHE|ARRET'))
    P.nom_cadre(1224, 146, 243, ['RAM AIR'], 39); z.cle(P, 'AIR_DYNAMIQUE', 1224, 197, [('OPEN', 9580, 0, LED_ON)], garde_=(9370, 'Cache air dynamique', None), **neuf('AIR_DYNAMIQUE', 9369, 'Air dynamique de secours', 'AIR', noms='FERME|OUVERT'))
    P.nom_cadre(1130, 255, 353, ['AUX PRESS'], 39); z.cle(P, 'AIR_PRESS_AUX', 1130, 307, [('ON', 9581, 0, LED_ON)], garde_=(9372, 'Cache pressurisation auxiliaire', None), **neuf('AIR_PRESS_AUX', 9371, 'Pressurisation auxiliaire', 'AIR', noms='ARRET|MARCHE'))
    P.l((988, 126), (988, 288)).l((988, 326), (988, 388)).l((1270, 126), (1270, 288)).l((1270, 326), (1270, 388))
    for g, (c, x, xl) in enumerate((('G', 1030, 975), ('D', 1229, 1292))): P.t(x, 271, 'HOT').t(x, 346, 'COLD').t(xl, 300, 'LR'[g] + ' MAN', H2).t(xl, 314, 'TEMP', H2); z.bascule(P, 'TEMP_MANUEL_' + c, x, 308, valeurs=[(-1, -1), (0, 0), (1, 1)], **neuf('TEMP_MANUEL_' + c, 9373 + g, 'Temperature manuelle ' + ('gauche', 'droite')[g], 'AIR', 'BASCULE3R', vmin=-1., vmax=1., pas=1., noms='FROID|NEUTRE|CHAUD'))
    P.t(1129, 371, 'PACK CONTROL', H2).t(1129, 386, 'NORM').t(1081, 422, 'LO', ancre='d').t(1177, 422, 'HIGH', ancre='g').t(1130, 505, 'MAN'); z.bec(P, 'AIR_GROUPES', 1129, 440, (90, 0, -90, 180), (-88, 268), [(0, 90), (.1, 0), (.2, -90), (.3, -180)], **neuf('AIR_GROUPES', 9375, 'Groupes de conditionnement : debit', 'AIR', 'SELECTEUR', defaut=.1, deg=-270., cles=[0., -1 / 3, .1, 0., .2, 1 / 3, .3, 2 / 3], **SEL3('FAIBLE', 'NORMAL', 'FORT', 'MANUEL')))
    for g, (c, x) in enumerate((('G', 988), ('D', 1270))): P.nom_cadre(x, 400, 478, ['LR'[g] + ' PACK'], 37); z.cle(P, 'CONDITIONNEMENT_' + c, x, 441, [('ON', 9564 + g, -1, LED_ON)], True, valeurs=[(0, 0), (.1, .5), (.2, 1)])
    P.l((988, 478), (988, 497), (1059, 497), (1059, 715), (1086, 715)).l((1270, 478), (1270, 497), (1198, 497), (1198, 587)).l((1029, 587), (1088, 587)).l((1168, 587), (1229, 587))
    T3 = lambda x, y, n, a, b, c: P.t(x, y - 67, n, H2).t(x, y - 52, b).t(x - 33 - 11 * ('FROM' in a), y - 38 + 13 * ('FROM' in a), a, ancre='d').t(x + 33 + 11 * ('FROM' in c), y - 38 + 13 * ('FROM' in c), c, ancre='g')
    A = [(0, 45), (.1, 0), (.2, -45)]
    for x, y, n, *t in ((989, 587, 'AIR_MOTEUR_G', 'L ENG BLEED', 'OFF', 'AUTO', 'ON'), (1128, 587, 'INTERCOMMUNICATION', 'XBLEED', 'CLSD', 'AUTO', 'OPEN'), (1267, 587, 'AIR_MOTEUR_D', 'R ENG BLEED', 'OFF', 'AUTO', 'ON'), (1127, 715, 'AIR_APU', 'APU BLEED', 'OFF', 'AUTO', 'ON'), (1127, 855, 'DEGIVRAGE_MODE', 'WING', 'OFF', 'AUTO', 'ON'), (1127, 978, 'DEGIVRAGE_SOURCE', 'WING XBLEED', 'FROM L', 'AUTO', 'FROM R')): T3(x, y, *t); z.bec(P, n, x, y, (45, 0, -45), valeurs=A)
    P.titre('ANTI-ICE', 1127, 768, (931, 1070), (1184, 1322))
    for c, x, t in (('G', 988, 'L COWL'), ('D', 1267, 'R COWL')): T3(x, 855, t, 'OFF', 'AUTO', 'ON'); z.bec(P, 'DEGIVRAGE_CAPOT_' + c, x, 855, (45, 0, -45), valeurs=(45, -45), lampe=None)
def droite(z):
    P = z.p('PRESS'); y = 298; P.titre('PRESSURIZATION', 1566, y, (1382, 1402), (1461, 1486), (1646, 1668), (1737, 1755)).t(1431, y, 'MAN', H1).t(1703, y, 'AUTO', H1)
    P.nom_cadre(1430, 332, 408, ['AUTO/', 'MAN'], 36); z.cle(P, 'PRESSURISATION_MODE', 1430, 371, [('MAN', 9566, 0, LED_ON)], valeurs=[(0, 0), (.1, 0), (.2, 1)])
    P.t(1499, 334, 'MAN ALT', H2, larg=17).t(1606, 334, 'LDG ELEV', H2).t(1715, 334, 'RATE', H2)
    z.bascule(P, 'PRESSURISATION_MANUEL', 1499, 371, ((1, 'UP'), (-1, 'DN')), pos=(8.1, 0, 2.5), valeurs=[(-1, -1), (0, 0), (1, 1)]); z.bascule(P, 'ALT_TERRAIN_MODE', 1571, 371, ((1, 'MAN'), (-1, 'FMS')), lt=6.3, pos=(8.1, 0, 2.5), **neuf('ALT_TERRAIN_MODE', 9376, 'Altitude du terrain : FMS ou manuelle', 'AIR', 'BASCULE2', noms='FMS|MANUEL'))
    z.bascule(P, 'ALT_TERRAIN', 1642, 371, ((1, 'UP'), (-1, 'DN')), pos=(8.1, 0, 2.5), valeurs=[(-1, -1), (0, 0), (1, 1)], **neuf('ALT_TERRAIN', 9377, 'Altitude du terrain : descendre, monter', 'AIR', 'BASCULE3R', vmin=-1., vmax=1., pas=1., noms='DESCENTE|NEUTRE|MONTEE')); z.bascule(P, 'PRESSURISATION_TAUX', 1714, 371, ((1, 'HIGH'), (-1, 'NORM')), pos=(8.1, 0, 2.5), **neuf('PRESSURISATION_TAUX', 9378, 'Pressurisation : vitesse normale ou rapide', 'AIR', 'BASCULE2', noms='NORMAL|RAPIDE'))
    P.l((1543, 312), (1543, 413), (1653, 413), (1653, 530))
    P.nom_cadre(1431, 432, 534, ['EMER', 'DEPRESS'], 38); z.cle(P, 'PRESSURISATION_SECOURS', 1431, 486, [('ON', 9567, 0, LED_AMBRE)], garde_=(9383, 'Cache depressurisation de secours', 'INT_PLAF_JAUNE'), valeurs=[(0, 0), (1, 1)])
    P.t(1565, 426, 'OUTFLOW VALVE', H2, larg=30).l((1494, 435), (1494, 426), (1515, 426)).l((1615, 426), (1636, 426), (1636, 435))
    for i, x in ((1, 1521), (2, 1607)): P.nom_cadre(x, 445, 522, [str(i)], 36); z.cle(P, f'VANNE_{i}', x, 485, [('OPEN', 9567 + i, 0, LED_ON)], valeurs=[(0, 0), (1, 1)])
    P.nom_cadre(1702, 432, 534, ['DITCHING'], 38); z.cle(P, 'AMERRISSAGE', 1702, 486, [('ON', 9582, 0, LED_ON)], garde_=(9380, 'Cache amerrissage', None), **neuf('AMERRISSAGE', 9379, 'Amerrissage : fermer les vannes', 'AIR', noms='NORMAL|FERME'))
    P = z.p('PB'); P.titre('WINDSHIELD HEAT', 1566, 562, (1383, 1478), (1654, 1750))
    for c, x, t in (('G', 1487, 'L'), ('D', 1652, 'R')): P.t(x, 575, t, H2).t(x, 588, 'ON').t(x - 33, 588, 'OFF/', ancre='d').t(x - 33, 601, 'RESET', ancre='d'); z.bec(P, 'DEGIVRAGE_PB_' + c, x, 640, (45, 0), valeurs=(45, 0), lampe=None)
    P = z.p('FEUX'); P.titre('EXTERNAL LIGHTS', 1566, 712, (1383, 1482), (1649, 1750)); B = [(0, 0), (1, -1)]
    for x, n, t, *q in ((1412, 'FEU_NAV', 'NAV', (0, 'OFF'), (-1, 'ON')), (1487, 'FEU_BALISE', 'BEACON', (1, 'WHT'), (0, 'OFF'), (-1, 'RED')), (1563, 'FEU_ECLAT', 'STROBE', (0, 'OFF'), (-1, 'ON')), (1638, 'FEU_AILE', 'WINGINSP', (0, 'OFF'), (-1, 'ON')), (1713, 'FEU_DERIVE', 'LOGO', (0, 'OFF'), (-1, 'ON'))): P.t(x, 740, t, 3.6); z.bascule(P, n, x, 770, q, valeurs=B, pos=(8.1, 1.7, -2.3))
    P.t(1487, 812, 'LANDING', 3.6).l((1386, 824), (1386, 812), (1452, 812)).l((1522, 812), (1588, 812), (1588, 824))
    for x, n, t in ((1412, 'PHARE_G', 'L WING'), (1487, 'PHARE_NEZ', 'NLG'), (1563, 'PHARE_D', 'R WING')): P.t(x, 830, t, 3.6, larg=16); z.bascule(P, n, x, 868, ((1, 'PULSE'), (0, 'OFF'), (-1, 'STEADY')), valeurs=B, lt=9.3, pos=(8.1, .9, -5))
    P.t(1687, 815, 'TAXI/RECOG/', 3.6, larg=21).t(1675, 835, 'WINGTIP', 3.6); z.bascule(P, 'PHARE_ROULAGE', 1687, 868, ((1, 'WINGTIP'), (0, 'OFF'), (-1, 'ON')), valeurs=B, lt=14)
    P = z.p('SIGNES'); P.titre('PASS SIGNS', 1448, 932, (1367, 1392), (1505, 1530)).titre('EMER LIGHTS', 1676, 932, (1594, 1614), (1738, 1757)); Q = [(-1, 0), (0, -1), (1, 1)]
    for x, n, t in ((1411, 'SIGNE_FUMEE', 'NO SMKG'), (1487, 'SIGNE_CEINTURE', 'SEAT BELTS')): P.t(x, 949, t, 3.6, larg=23); z.bascule(P, n, x, 986, ((1, 'ON'), (0, 'OFF'), (-1, 'AUTO')), valeurs=Q, lt=7.6, pos=(8.1, 3.3, -.7))
    z.bascule(P, 'ISSUES_SECOURS', 1676, 982, ((1, 'ON'), (0, 'OFF'), (-1, 'ARM')), True, Q, pos=(8.9, 4.9, .9))

# ------------------------------------------------------------------ anciens panneaux du fond, absents du vrai avion (Luke : « en double »)
# Leurs fonctions sont tenues par les vrais boutons, voir Systems/renvois.lua. Seuls la porte et les masques des passagers restent, dans CABIN SYSTEMS.
RETIRES = ('EXTINCTEUR_BOUTEILLE ESSAI_FEU OXYGENE_EQUIPAGE OXYGENE_PASSAGERS MASQUES RADIO_SECOURS ESSUIE_GLACE_G ESSUIE_GLACE_D DEGIVRAGE_AILES DEGIVRAGE_SONDES ESSAI_DECROCHAGE ESSAI_ALARMES ESSAI_LAMPES ESSAI_FUITE ESSAI_GPWS '
           'DEMARRAGE_G DEMARRAGE_D VENTILATION_MOTEUR CVR_ESSAI CVR_EFFACER CALAGE_IRS_1 CALAGE_IRS_2 CALAGE_IRS_3 BUS_LIAISON TEMP_REPOS ECLAIRAGE_BANDEAU FEU_FORMATION FEU_NAV_MODE FEU_BALISE_MODE FEU_ECLAT_MODE '
           'LARGAGE_CARB LARGAGE_CARB_CACHE BALISE_SECOURS BALISE_SECOURS_CACHE PORTE_POSTE_APPEL DISJONCTEURS').split()
def arriere(z):
    for n in RETIRES:
        for p in ('PTR_', 'LED_', 'CK_'): oter(p + n)

# ------------------------------------------------------------------ tirettes coupe-feu, dans leur niche (image P6 ; le haut des tirettes n'est pas visible : longueur supposee)
FP = -13.                                                 # fond de la niche
def niche_feu():
    """niche arrondie vers l'arriere"""
    return [(135, -5), (135, 22)] + [(55 + 80 * cos(a), 22 + 80 * sin(a)) for a in (pi / 2 * i / 10 for i in range(1, 11))] + [(-55 - 80 * sin(a), 22 + 80 * cos(a)) for a in (pi / 2 * i / 10 for i in range(11))] + [(-135, -5)]
def coupe_feu(z):
    m = z.fixe; N = niche_feu(); m.anneaux([(N, -2.4), (N, FP)], 'INT_PLAF_GRIS'); m.bouche(m.pts([(*p, FP) for p in rentre(N, -.5)]), 'INT_PLAF_GRIS')
    m.boite(292, 18.5, -6, .6, GR, 1, -14.8, .8, .8)                                     # rebord gris entre la niche et les panneaux
    for x, y in ((-97, 6), (103, 6), (-104, 52), (110, 52)): m.tour([(2.6, FP), (2.6, FP + .5), (1.1, FP + .6), (1, FP - .4), (0, FP - .4)], 'INT_ACIER_NOIR', 12, x, y)
    for x, y0, l, n, t in ((-81, 20, 66, 'EXTINCTEUR_MOTEUR_G', 'L ENG'), (2, 47, 48, 'EXTINCTEUR_APU', 'APU'), (86, 20, 66, 'EXTINCTEUR_MOTEUR_D', 'R ENG')):
        yc = y0 + l / 2; m.plaque(rr(27, l + 5, 3, 3, x, yc - 1), [rr(23.6, l + 1.6, 2, 3, x, yc - 1)], FP - .5, FP + 1, NO, tranche=NO, biseau=.4, paroi=NO)
        k = Maille(); w, h = 21.6, 30.; r = z.res.petit(h + 2, l + 2, fond='#c8a820')
        for i in range(-3, 14): a = -l / 2 - 1 + i * 9.; r.aplat([(-h / 2 - 1, a), (h / 2 + 1, a + 11), (h / 2 + 1, a + 15.5), (-h / 2 - 1, a + 4.5)], '#17171a', emi=0)
        c = rr(w, l, 2.6, 3); I = k.anneaux([(c, FP - 4), (c, FP + h - 5)], NO)
        for i, f in enumerate(k.f): k.mt[i] = r.f.nom; k.uv[i] = [r.uv(max(-h / 2, min(h / 2, k.v[q].z - FP - h / 2 + 4)), k.v[q].y if abs(k.v[q].x) > w / 2 - 2.7 else k.v[q].x * .9 - l / 2 + 12) for q in f]
        k.anneaux([(c, FP + h - 5), (rentre(c, .5), FP + h - 4.4), (rentre(c, 1.9), FP + h - 4.2)], r.f.nom, mats=[r.f.nom] * 2)
        for i in range(len(k.f) - 2 * len(c), len(k.f)): k.uv[i] = [r.uv(k.v[q].x, k.v[q].y * .97) for q in k.f[i]]
        d = rr(w - 3.4, l - 3.4, 1.8, 3); g = z.res.petit(w - 3, l - 3, fond='#1d1815'); g.texte(0, -l / 2 + 6.2, 'PULL', 3.6); k.anneaux([(d, FP + h - 4.6), (d, FP + h - 3.4), (rentre(d, .5), FP + h - 3)], NO); k.bouche(k.pts([(*p, FP + h - 3) for p in rentre(d, .5)]), g.f.nom, g)
        o = commande(n, k, CP, x, yc, saillie=FP + h, taille=12, course=-17., genre='TIRETTE', voyant=1); a = int(o['lampe']); q = z.res.petit(16.6, 13, fond='#121314'); q.texte(0, 2.9, t, 3.9, larg=15, col='#2a1a16', emi=LED_ROUGE).texte(0, -2.9, 'FIRE', 4.4, larg=15, col='#2a1a16', emi=LED_ROUGE)
        v = Maille(); v.face(v.pts([(u, w2, 0) for u, w2 in ((-8.3, -6.5), (8.3, -6.5), (8.3, 6.5), (-8.3, 6.5))]), q.f.nom, [q.uv(u, w2) for u, w2 in ((-8.3, -6.5), (8.3, -6.5), (8.3, 6.5), (-8.3, 6.5))]); s = poser('LED_' + n, v, CP, 0, l / 2 - 13, FP + h - 2.9, 'CK_COMMANDES', o); s['lampe'] = a; VOYANTS.append((s.name, a, t + ' FIRE', 'CK_' + n, o['typ']))
    r = z.res.petit(15, 8, fond='#1b1a18'); r.texte(0, 1.9, 'LOCK', 2.7, larg=13).texte(0, -1.9, 'RELEASE', 2.7, larg=13); k = Maille(); k.plaque(rr(14.6, 7.6, .4, 1), [], 0, .4, r.f.nom, r, tranche=NO, biseau=.1); m.ajoute(k, Matrix.Translation((30, 34, FP)))
    m.plaque(rr(17, 13, 5, 4, 15, 41), [rr(9, 6.5, 3, 4, 16, 41)], FP - .5, FP + .9, NO, tranche=NO, biseau=.4, paroi=NO); m.boite(5, 9, FP, FP + 7, 'INT_ACIER_NOIR', 16, 43, 1.2, .8)

# ------------------------------------------------------------------ console en carbone (mesures sur P1 et P6)
CA, ZC, BX, BE, PLI, FIN = 'INT_CARBONE', -2.6, 295., 314., -482., 134.      # champ plat, bord exterieur, pli avant, bout arriere (P6 s'arrete aux tirettes : la suite n'est pas connue)
AFFL = -137.                                              # devant, l'habillage affleure le bord ; derriere, il remonte et decouvre le flanc
TR = (-72., 77., -378.)                                   # trappe du compas : gauche, droite, bord arriere
ZB = ZC - 6                                               # bas du biseau
def fond_plafond(x, y):
    """distance entre le panneau et la paroi, droit derriere le point (x, y)"""
    if 'mur' not in _M: p = D.objects['PAROI_POSTE']; _M['mur'] = BVHTree.FromPolygons([p.matrix_world @ v.co for v in p.data.vertices], [q.vertices[:] for q in p.data.polygons])
    h = _M['mur'].ray_cast(CP.p(x, y, 60), -CP.n, .5)[0]; return CP.local(h).z if h else -120.
_M = {}
def paroi_z(X0, y):
    """hauteur (mm) de la paroi au-dessus du point (X0, y) de l'avion"""
    fond_plafond(0, 0); h = _M['mur'].ray_cast(Vector((X0, y, 600)) / 1000, Vector((0, 0, 1)))[0]; return h.z * 1000
def avant(x):
    """profil du retour avant, du pli jusqu'au cadre noir du pare-brise"""
    X1 = lambda x: 12034 - 58 * (max(0, abs(x) - 225) / (BE - 225)) ** 2
    if 'pli' not in _M:                                  # courbe lisse et symetrique, juste sous la paroi
        U = np.linspace(0, BE, 40); H = np.array([paroi_z(X1(q), -q) for q in U]) - 5.5; c = np.polyfit(U ** 2, H, 3); _M['pli'] = c; _M['bas'] = max(0, float((np.polyval(c, U ** 2) - H).max()))
    # au milieu il plonge jusqu'au haut du pare-brise (P1) : le NO SMOKING regarde l'equipage ; aux coins il rejoint l'habillage
    w = min(1, abs(x) / BE) ** 5; zp = float(np.polyval(_M['pli'], x * x)) - _M['bas'] + 1; zb = min(zp, 742.) * (1 - w) + zp * w
    f = CP.local(Vector((X1(x) - 14 * (1 - w), -x, zb)) / 1000); a = Vector((x, PLI, ZC)); b = Vector((x, f.y, f.z)); c = Vector((x, PLI - 12, ZC)); R = [a]
    if abs(x) > BX: k = (abs(x) - BX) / (BE - BX); a.z -= 6 * k; c.z -= 6 * k
    d = c.lerp(b, .18)
    return [a] + [a.lerp(c, t).lerp(c.lerp(d, t), t) for t in (.35, .7, 1)] + [d.lerp(b, .5), b, b + Vector((0, 2, -9))]
def console(z):
    m = z.fixe; T = []; ins = 4; g, d, h = TR
    E = [(-BX, PLI), (g - 1.2, PLI), (g - 1.2, h + 1.2), (d + 1.2, h + 1.2), (d + 1.2, PLI), (BX, PLI)] + [(BX - 16 + 16 * cos(a), FIN - 16 + 16 * sin(a)) for a in (pi / 2 * i / 5 for i in range(6))] + [(-BX + 16 - 16 * sin(a), FIN - 16 + 16 * cos(a)) for a in (pi / 2 * i / 5 for i in range(6))]
    # ouvertures sous les plaques : une par colonne et par partie
    for a, b, c, e in ((30, 270, 463, 1020), (471, -25, 905, 1020), (909, -25, 1342, 1020), (1347, 283, 1780, 1020)): T.append(rr((c - a) / 3 - 2 * ins, (e - b) / 3 - 2 * ins, 1, 1, (X(a) + X(c)) / 2, (Y(b) + Y(e)) / 2))
    G = [(X(271), Y(118), 30.5), (X(1550), Y(118), 30.5), (-161, -432, 29.5), (161, -432, 29.5)]
    for x, y, r in G: T.append(cercle(r, 40, x, y)); buse(m, x, y, r)
    x, y = -110, -408; T.append(cercle(8.6, 28, x, y)); m.tour([(9.6, ZC - .1), (9.5, ZC + .5), (8.8, ZC + .6), (8.4, ZC - .6), (8.3, ZC - 4), (0, ZC - 4)], BO, 28, x, y)
    # liseuses : petites plaques en retrait
    for s, c in ((-1, 'G'), (1, 'D')):
        x, y = s * 231.5, -416.; T.append(rr(56, 57, 2, 2, x, y)); m.anneaux([(rr(57.6, 58.6, 2.6, 2, x, y), ZC + .02), (rr(56.8, 57.8, 2.2, 2, x, y), ZC + .35), (rr(56, 57, 2, 2, x, y), ZC + .02)], 'INT_PLAF_BUSE'); m.anneaux([(rr(56, 57, 2, 2, x, y), ZC - .3), (rr(56, 57, 2, 2, x, y), -9)], NO)
        r = z.res.petit(56, 57, 'plaque', FOND); r.texte(0, 13.6, 'READING LIGHT', H2, larg=42); bouts(r, 0, -4, 13.4, 'OFF', 'BRT'); fleche(r, 0, -4, 13.4); r.trous.append([-9, -13, 9, 5]); k = Maille(); k.plaque(rr(53.6, 54.6, 1.6, 2), [], -3, 0, r.f.nom, r, tranche=GR, biseau=.6)
        for a, b in ((-20.6, 21.2), (20.6, 21.2), (-20.6, -21.2), (20.6, -21.2)): vis_plafond(k, a, b, (a * 5 + b) % 30)
        m.ajoute(k, Matrix.Translation((x, y, -5.4))); commande('ECLAIRAGE_LISEUSE_' + c, cannele(6.4, 17, 10), CP, x, y - 4, z=-5.4, saillie=12, taille=9, deg=-270.)
    # grands logements gris de part et d'autre des tirettes (P6) : fond suppose, l'image s'arrete avant
    for s in (-1, 1):
        x, y, w, l = s * 234, 60, 118, 92; T.append(rr(w, l, 14, 5, x, y)); q = rr(w, l, 14, 5, x, y); I = m.anneaux([(q, ZC - .4), (rentre(q, 1), ZC - 3), (rentre(q, 5), -34), (rentre(q, 8), -39), (rentre(q, 14), -41)], 'INT_GARNITURE'); m.bouche(I[-1], 'INT_GARNITURE')
    T.append(rentre(niche_feu(), -.4))
    # avertissement
    r = z.res.petit(136, 13.4, 'touche', '#b5b2aa')
    r.trait([(-67.2, -5.9), (67.2, -5.9), (67.2, 5.9), (-67.2, 5.9)], .7, ferme=True, col='#a3221b', emi=0).texte(0, 2.5, 'WARNING - PRESSURE DIFFERENTIAL SHALL NOT EXCEED', 3.3, col='#17171a', emi=0, larg=126).texte(0, -2.6, '0.1 PSI DURING TAXI AND 1.0 PSI ON INITIAL LANDING', 3.3, col='#17171a', emi=0, larg=126)
    k = Maille(); k.plaque(rr(135.4, 12.8, .8, 2), [], 0, .5, r.f.nom, r, tranche='INT_PLAF_BUSE', biseau=.15); m.ajoute(k, Matrix.Translation((X(1573), Y(250) + .5, ZC)))
    m.plaque(E, T, ZC - 1.6, ZC, CA, tranche=CA, biseau=.25, bt=.3, paroi=NO)
    # biseau des cotes et de l'arriere, puis flanc : court devant, jusqu'a la paroi derriere
    C = [(BX, PLI + (FIN - 16 - PLI) * i / 34) for i in range(34)] + E[6:18] + [(-BX, FIN - 16 - (FIN - 16 - PLI) * i / 34) for i in range(1, 35)]; n = len(C); L = [[], [], [], [], []]
    for i, p in enumerate(C):
        a, b = Vector(C[max(i - 1, 0)]), Vector(C[min(i + 1, n - 1)]); t = (b - a).normalized(); q = Vector((t.y, -t.x)); e = Vector(p) + q * (BE - BX); f = fond_plafond(*(Vector(p) + q * (BE - BX + 1))) - 5; u = max(0, min(1, (p[1] - AFFL) / 24)); f = (ZB - 9) * (1 - u) + min(f, ZB - 9) * u
        for l, k in zip(L, ((*p, ZC), (*(e - q * .8), ZB + .25), (*e, ZB - .6), (*e, ZB - 4), (*e, f))): l.append(k)
    m.anneaux(L, CA, ferme=False)
    # retour avant, de part et d'autre de la trappe
    for a, b, k in ((-BE, g - 1.2, 14), (d + 1.2, BE, 14)): m.anneaux(list(map(list, zip(*[avant(a + (b - a) * i / k) for i in range(k + 1)])))[::-1], CA, ferme=False)
    # levre fixe, du retour jusqu'au cadre du pare-brise (P1)
    from .viseur import haut_pb
    L = [[], [], []]
    for i in range(41):
        x = -286 + 572 * i / 40; p, nn, tt, _ = haut_pb(max(96., abs(x))); q = p + tt * 5 + nn * 6; q = CP.local(Vector((q.x, -x, q.z)) / 1000); b = avant(x)[5] + Vector((0, -1.2, 0))
        for l, k in zip(L, (b, b.lerp(Vector(q), .5) + Vector((0, 0, 1.5)), Vector(q))): l.append(k)
    m.anneaux(L[::-1], CA, ferme=False)
    # joints de la trappe : chant noir en retrait
    for s, x in ((-1, g - 1.2), (1, d + 1.2)):
        P = [Vector((x, h + 1.2, ZC))] + avant(x)[:-1]; V = [p + Vector((0, 0, -26)) for p in P]; m.anneaux([P, V] if s > 0 else [V, P], NO, ferme=False)
    m.anneaux([[(g - 1.2, h + 1.2, ZC), (d + 1.2, h + 1.2, ZC)], [(g - 1.2, h + 1.2, -60), (d + 1.2, h + 1.2, -60)]][::-1], NO, ferme=False)
    # defense de fumer, sur le retour avant
    r = z.res.petit(116, 17, 'touche', '#8f8d86'); r.texte(0, 0, 'NO SMOKING', 9.5, larg=104, col='#b3201a', emi=0); _M['fumer'] = r
    k = Maille(); k.plaque(rentre([p for p in E], 3), [cercle(r * .9, 20, x, y) for x, y, r in G] + [rr(110, 84, 10, 4, s * 234, 60) for s in (-1, 1)] + [rentre(niche_feu(), 2)], -15, -14, NO, tranche=NO, biseau=.1, bt=.05); m.ajoute(k)
    trappe(z)

# ------------------------------------------------------------------ trappe du compas : elle s'ouvre vers le bas et porte le compas sur sa face interieure
def trappe(z):
    g, d, h = TR; m = Maille(); xs = [g + (d - g) * i / 10 for i in range(11)]; P = [avant(x) for x in xs]; ep = 3.
    N = [(g, PLI), (d, PLI), (d, h), (g, h)]; bx, by, bw, bl = -37, -432, 28, 66         # niche de la poignee
    m.plaque(N, [rr(bw, bl, 4, 3, bx, by)], ZC - ep, ZC, CA, tranche=CA, biseau=.4, bt=.4, paroi=NO); L = list(map(list, zip(*P)))[:-1]; m.anneaux(L[::-1], CA, ferme=False); m.anneaux([[p + Vector((0, .6, -ep)) for p in l] for l in L], NO, ferme=False)
    for j in (0, -1): A = [l[j] for l in L]; B = [p + Vector((0, .6, -ep)) for p in A]; m.anneaux([A, B] if j else [B, A], CA, ferme=False)
    m.bouche(m.pts([(x, y, ZC - ep) for x, y in N])[::-1], NO)
    q = rr(bw, bl, 4, 3, bx, by); m.anneaux([(q, ZC - .5), (q, -11)], NO); m.bouche(m.pts([(*p, -11) for p in q]), NO); I = m.anneaux([(rr(bw + .2, bl + .2, 4, 3, bx, by), -11.6), (rr(bw + .2, bl + .2, 4, 3, bx, by), ZC - ep)][::-1], NO); m.bouche(I[0] if False else m.pts([(*p, -11.6) for p in q])[::-1], NO)
    m.boite(20.5, 41, -10.5, ZC - 1.2, 'INT_PLASTIQUE', bx, by - 3, 6, 1.4)                             # poignee brune a coins ronds
    r = z.res.petit(52, 11.6, 'touche', '#8f8d86'); r.texte(0, 2.4, 'STANDBY COMPASS', 3.7, col='#17171a', emi=0, larg=47).texte(0, -2.6, 'PULL DOWN TO OPEN', 3.3, col='#17171a', emi=0, larg=45)
    k = Maille(); k.plaque(rr(51.4, 11, .6, 1), [], 0, .4, r.f.nom, r, tranche='INT_PLAF_BUSE', biseau=.1); m.ajoute(k, Matrix.Translation((23, -436, ZC)))
    r = _M['fumer']; A = [avant(-53 + 116 * i / 8) for i in range(9)]; f = lambda a, t: a[3].lerp(a[5], t) + Vector((0, -.25, .35)); lo = lambda t: [m.pts([f(a, t)])[0] for a in A]; J = [lo(.78), lo(.5), lo(.22)]        # le texte suit le galbe
    for j in range(2):
        for i in range(8): m.face((J[j][i], J[j][i + 1], J[j + 1][i + 1], J[j + 1][i]), r.f.nom, [r.uv(-58 + 116 * u / 8, -8.5 + 8.5 * v) for u, v in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))])
    # compas : boitier noir, fenetre, ligne de foi ; repere : x a droite, haut = vers la charniere, face vers l'equipage quand la trappe pend
    cx, cy = 4., -428.; R = Matrix(((1, 0, 0), (0, -1, 0), (0, 0, -1))).to_4x4(); K = Matrix.Translation((cx + 20, cy, ZC - ep)) @ R; k = Maille(); W0, H0 = 78., 58.
    k.anneaux([(rr(W0, H0, 9, 4), 0), (rr(W0, H0, 9, 4), 40), (rr(W0 - 1.4, H0 - 1.4, 9, 4), 41.6), (rr(W0 - 5, H0 - 5, 8, 4), 42.4)], 'INT_VISEUR_NOIR'); k.plaque(rr(W0 - 5, H0 - 5, 8, 4), [rr(52, 24, 5, 4, 0, 3)], 41, 42.41, 'INT_VISEUR_NOIR', tranche='INT_VISEUR_NOIR', biseau=.05, bt=.8, paroi=NO)
    k.anneaux([(rr(52, 24, 5, 4, 0, 3), 41), (rr(53, 25, 5, 4, 0, 3), 24)], NO); k.face(k.pts([(*p, 14) for p in rr(60, 46, 6, 4)]), NO); k.boite(.9, 24, 41.2, 41.9, 'INT_GRAVURE', 0, 3, .2, .1)
    r = z.res.petit(48, 8, 'touche', '#c9c6bd'); r.texte(0, 0, 'STANDBY COMPASS', 4, col='#17171a', emi=0, larg=43); q = Maille(); q.plaque(rr(47, 7.4, .5, 1), [], 0, .3, r.f.nom, r, tranche=NO, biseau=.1); k.ajoute(q, Matrix.Translation((0, -18, 42.4)))
    for a in (-32, 32):
        for b in (-22, 22): k.tour([(2.2, 42.3), (2.2, 43), (1.5, 43.3), (0, 43.3)], 'INT_ACIER_NOIR', 10, a, b)
    m.ajoute(k, K)
    # charniere au bord avant, contre le cadre
    c = avant(2.)[5]; O = Vector((2., c.y + 1.5, c.z - 2)); m.v = [v - O for v in m.v]; NEUFS.append('COMPAS_TRAPPE')
    o = commande('COMPAS_TRAPPE', m, CP, *O, saillie=0, taille=22, deg=112., axe=(1, 0, 0), cles=[0., 0., 1., 1.], coll='CK_COMMANDES', arg=9384, typ='BASCULE2', genre='LEVIER', titre='Compas de secours : ouvrir, refermer la trappe', systeme='NAVIGATION', noms='FERME|OUVERT', vmin=0., vmax=1., pas=1., defaut=0.)
    D.objects['PTR_COMPAS_TRAPPE'].location = CP.v(*(Vector((-6, -434, ZC + 4)) - O)); rose(z, o, Vector((cx + 20, cy - 3, ZC - ep - 20)) - O)
def rose(z, o, p):
    """carte graduee : tambour qui tourne autour de l'axe charniere-poignee ; arg 9385, 0 a 1 pour 0 a 360 degres"""
    R, h = 19.5, 19.; L = 2 * pi * R; r = z.res.petit(L, h, 'touche', '#141517'); u = lambda c: ((180 - c) % 360 - 180) / 360 * L
    for c in range(0, 360, 30):
        for x in ({u(c), u(c) - L, u(c) + L} if c == 180 else {-c / 360 * L if c < 180 else (360 - c) / 360 * L}):
            if abs(x) <= L / 2 + 5: r.texte(x, 3, {0: 'N', 90: 'E', 180: 'S', 270: 'W'}.get(c, str(c // 10)), 7.4 if c % 90 == 0 else 6.2)
    for c in range(0, 360, 5): x = -c / 360 * L if c < 180 else (360 - c) / 360 * L; r.trait([(x, -8.8), (x, -6.2 if c % 10 else -3)], .6)
    m = Maille(); n = 48; A = [2 * pi * i / n - pi for i in range(n + 1)]; q = lambda a, y: (R * sin(a), -y, -R * cos(a))      # a = 0 : face a l'equipage ; vers la droite, le cap diminue
    for i in range(n): m.face(m.pts([q(A[i], -h / 2), q(A[i + 1], -h / 2), q(A[i + 1], h / 2), q(A[i], h / 2)]), r.f.nom, [r.uv(A[j] * R, y) for j, y in ((i, -h / 2), (i + 1, -h / 2), (i + 1, h / 2), (i, h / 2))])
    for y, s in ((-h / 2, 1), (h / 2, -1)): m.face(m.pts([q(a, y) for a in A[:-1]])[::s], NO)
    k = poser('COMPAS_ROSE', m, CP, *p, 'CK_COMMANDES', o); k.rotation_mode = 'QUATERNION'; a = CP.m @ Vector((0, -1, 0)); action(k, '9385_COMPAS_ROSE', 'rotation_quaternion', [(100 + 100 * i / 36, Quaternion(a, 2 * pi * i / 36)) for i in range(37)]); k.rotation_quaternion = (1, 0, 0, 0)
def nettoie():
    oter('CK_BATTERIE_AV'); oter('CK_BATTERIE_AR'); retire_ilots('EMBASES_BASCULEURS', lambda a, b: a.z > .74 and b.x > 11.08 and a.x < 11.98 and max(abs(a.y), abs(b.y)) < .32)
def tout():
    _M.clear(); motif_carbone(); nettoie(); NEUFS.clear(); VOYANTS.clear(); z = Zone(PLAQ); PL = []
    def p(n): q = Plaque(z, n, PLAQ[n], VIS[n]); PL.append(q); return q
    z.p = p
    for f in (gauche, centre_g, centre_d, droite, arriere, coupe_feu): f(z)
    for q in PL: q.finir()
    console(z); o = poser('PANNEAU_SUPERIEUR', z.fixe, CP, coll='CK_PLAFOND'); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0); o.scale = (1, 1, 1)
    for f in z.res.F: f.ecrit()
    bilan(z)
def bilan(z):
    tri = lambda me: sum(len(p.vertices) - 2 for p in me.polygons); bpy.context.view_layer.update(); n = tri(z.fixe_objet().data) if hasattr(z, 'fixe_objet') else tri(D.objects['PANNEAU_SUPERIEUR'].data); c = 0
    for o in D.objects:
        if o.type == 'MESH' and o.name.startswith(('CK_', 'LED_')) and o.data.name.split('.')[0] == o.name:
            q = CP.local(o.matrix_world.translation)
            if abs(q.x) < 310 and -500 < q.y < 455 and abs(q.z) < 40: c += tri(o.data)
    print('PLAFOND triangles : fixe', n, 'mobiles', c, 'total', n + c)
    for a in VOYANTS: print('VOYANT', *a)
    for a in NEUFS: o = D.objects['CK_' + a]; print('NEUF', a, o['arg'], o['typ'], o['titre'])
