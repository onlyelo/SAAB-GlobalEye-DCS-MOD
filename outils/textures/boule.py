"""Boule optronique ventrale (photo donnée par Luke) : forme des fenêtres, partagée avec scripts/blender/245_boule_optronique.py, et sa matière GE_BOULE (2048).
  py outils/textures/boule.py ; puis node outils/textures/dds.mjs GE_BOULE"""
import math, os
# fenêtres : site et azimut du centre (degrés ; azimut positif vers la gauche de l'avion, donc à droite quand on la regarde), rayon en degrés, genre
FENETRES = [('grande', 29.5, 13, 29.0, 'verre'), ('petite', 25, -39, 16.5, 'verre'), ('verte', -21.5, -20, 29.0, 'vert'), ('diodes', -31.5, 34.5, 18.0, 'verre')]
# coins coupés de la fenêtre verte : fenêtre d'en face, distance au centre en part du rayon
COUPES = {'verte': [('grande', .74), ('diodes', .80), ('petite', .86)], 'petite': [('grande', .82), ('verte', .84)], 'diodes': [('verte', .74)]}
# cases de l'image : x, y, taille (pixels), y vers le bas
CASES = {'face': (0, 0, 1024), 'avant': (1024, 0, 1024), 'cote': (0, 1024, 1024), 'grande': (1024, 1024, 512), 'verte': (1536, 1024, 512), 'petite': (1024, 1536, 256), 'diodes': (1280, 1536, 256), 'peinture': (1536, 1536, 256), 'noir': (1792, 1536, 256), 'metal': (1024, 1792, 256), 'collier': (1280, 1792, 256)}
FACE, AVANT = 1.05, (1.2, -.9, 1.5)           # demi-largeur de la vue de face ; carter : demi-largeur, bas, haut (en rayons de la boule)
def direction(s, a): s, a = math.radians(s), math.radians(a); return (math.cos(s) * math.cos(a), math.cos(s) * math.sin(a), math.sin(s))
def repere(d):                                # deux axes dans le plan de la fenêtre : vers la droite (y), vers le haut
    n = math.hypot(d[0], d[1]); u = (-d[1] / n, d[0] / n, 0); return u, (d[1] * u[2] - d[2] * u[1] if 0 else -d[2] * u[1], d[2] * u[0], d[0] * u[1] - d[1] * u[0])
def contour(nom, n=96, plus=0.):
    """points du bord dans le plan de la fenêtre (u, v), coins coupés compris ; plus : élargi de tant (en rayons de boule)"""
    f = next(q for q in FENETRES if q[0] == nom); r = math.sin(math.radians(f[3])) + plus; d = direction(f[1], f[2]); u, v = repere(d); C = []
    for autre, k in COUPES.get(nom, ()):
        g = next(q for q in FENETRES if q[0] == autre); e = direction(g[1], g[2]); a, b = sum(x * y for x, y in zip(e, u)), sum(x * y for x, y in zip(e, v)); m = math.hypot(a, b); C.append((a / m, b / m, (r - plus) * k + plus))
    P = []
    for i in range(n):
        t = 2 * math.pi * i / n; x, y = math.cos(t), math.sin(t); q = r
        for a, b, k in C:
            c = a * x + b * y
            if c > 0: q = min(q, k / c)
        P.append((q * x, q * y))
    return P
def vers_boule(nom, p):                       # point du plan -> repère de la boule (rayon 1)
    f = next(q for q in FENETRES if q[0] == nom); d = direction(f[1], f[2]); u, v = repere(d); h = math.cos(math.radians(f[3])); return tuple(d[k] * h + u[k] * p[0] + v[k] * p[1] for k in range(3))
if __name__ == '__main__':
    from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
    K = 2; T = 2048 * K; D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'textures', 'finales')
    GRIS, ROUGE, NOIR = (126, 130, 134), (178, 44, 30), (12, 12, 13)
    col = Image.new('RGB', (T, T), GRIS); rm = Image.new('RGB', (T, T), (255, 150, 0)); haut = Image.new('L', (T, T), 128); c, r, h = ImageDraw.Draw(col), ImageDraw.Draw(rm), ImageDraw.Draw(haut)
    police = lambda t: ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', int(t))
    def boite(n): x, y, t = CASES[n]; return x * K, y * K, t * K
    def aplat(n, coul, rug, met): x, y, t = boite(n); b = (x, y, x + t - 1, y + t - 1); c.rectangle(b, fill=coul); r.rectangle(b, fill=(255, rug, met))
    # --- face de la boule
    X, Y, t = boite('face'); fx = lambda y: X + (y / FACE + 1) * t / 2; fz = lambda z: Y + (1 - z / FACE) * t / 2
    def trait(P, coul, e, ferme=True):
        q = [(fx(p[1]), fz(p[2])) for p in P if p[0] > .05]
        if ferme and len(q) == len(P): q += q[:2]
        c.line(q, fill=coul, width=int(e * K), joint='curve')
    def sphere(p): m = math.sqrt(sum(x * x for x in p)); return tuple(x / m for x in p)
    for f in FENETRES:
        trait([sphere(vers_boule(f[0], p)) for p in contour(f[0], 180, .030)], ROUGE, 3.2)
        c.polygon([(fx(p[1]), fz(p[2])) for p in (vers_boule(f[0], q) for q in contour(f[0], 180, .006))], fill=(36, 37, 39))
    arc = lambda a, b, n=40: [sphere(tuple(x + (y - x) * i / n for x, y in zip(a, b))) for i in range(n + 1)]
    for a, b in ((direction(5, 45), direction(2, 62)), (direction(-14, 14), direction(-4, 66)), (direction(-44, 13), direction(-62, 30)), (direction(40, -30), direction(62, -52)), (direction(8, -44), direction(-3, -70))): trait(arc(a, b), ROUGE, 2.6, False)
    def etiquette(y, z, l, ht):
        b = (fx(y - l), fz(z + ht), fx(y + l), fz(z - ht)); c.ellipse(b, fill=(232, 232, 228), outline=ROUGE, width=2 * K); m = (b[0] + b[2]) / 2
        c.chord(b, 180, 360, fill=ROUGE); hh = (b[3] - b[1]); c.text((m + hh * .2, b[1] + hh * .30), 'DANGER', font=police(hh * .24), fill='white', anchor='mm')
        k = b[0] + (b[2] - b[0]) * .24; c.polygon([(k, b[1] + hh * .28), (k - hh * .22, b[1] + hh * .70), (k + hh * .22, b[1] + hh * .70)], fill=(240, 200, 30), outline=NOIR); c.text((m + hh * .32, b[1] + hh * .66), 'LASER', font=police(hh * .19), fill=NOIR, anchor='mm')
    etiquette(.68, -.045, .115, .07); etiquette(-.735, .045, .08, .052)
    def vis(x, y, q):
        c.ellipse((x - q, y - q, x + q, y + q), fill=(172, 170, 162), outline=(70, 74, 78), width=K); r.ellipse((x - q, y - q, x + q, y + q), fill=(255, 90, 220)); c.line((x - q * .55, y - q * .3, x + q * .55, y + q * .3), fill=(52, 52, 52), width=max(2, int(q * .28))); h.ellipse((x - q, y - q, x + q, y + q), fill=150)
    for z in (.30, .15, -.19, -.32): vis(fx(.80), fz(z), 7 * K)
    vis(fx(-.80), fz(-.10), 7 * K)
    # --- carter, vu de l'avant (et de l'arrière), puis de côté
    L, B, H = AVANT; X, Y, t = boite('avant'); ax = lambda y, X=X: X + (y / L + 1) * t / 2; az = lambda z, Y=Y: Y + (H - z) / (H - B) * t
    for y in (-.66, .66):                # le capot est un cylindre : ici, largeurs mesurees le long de l'arrondi
        for z in (1.17, .93): vis(ax(y), az(z), 9 * K)
    for y in (-.30, .30): vis(ax(y), az(1.205), 8 * K)
    X, Y, t = boite('cote'); ax2 = lambda x: X + (x / L + 1) * t / 2; az2 = lambda z: Y + (H - z) / (H - B) * t
    for x in (-.588, .588):
        c.line((ax2(x), az2(1.265), ax2(x), az2(.36)), fill=(58, 60, 63), width=int(2.5 * K)); h.line((ax2(x), az2(1.265), ax2(x), az2(.36)), fill=80, width=3 * K)
        for z in (1.17, .86, .55): vis(ax2(x * .87), az2(z), 8 * K)
    for x in (-.22, .22): vis(ax2(x), az2(1.18), 8 * K)
    for a in range(200, 341, 28): vis(ax2(.46 * math.cos(math.radians(a))), az2(.45 * math.sin(math.radians(a))), 7 * K)
    c.ellipse((ax2(-.27), az2(.27), ax2(.27), az2(-.27)), outline=(66, 70, 74), width=3 * K); h.ellipse((ax2(-.27), az2(.27), ax2(.27), az2(-.27)), outline=100, width=4 * K)
    for a in range(0, 360, 60): vis(ax2(.20 * math.cos(math.radians(a))), az2(.20 * math.sin(math.radians(a))), 7 * K)
    b = (ax2(-.44), az2(1.05), ax2(.08), az2(.79)); c.rectangle(b, fill=(206, 206, 200), outline=(60, 60, 60), width=K)
    for i, s in enumerate(('EO/IR TURRET', 'S/N 0650-04', '28 VDC  12 A')): c.text((b[0] + 14 * K, b[1] + (12 + i * 32) * K), s, font=police(24 * K), fill=NOIR)
    # --- optiques
    def optique(n, anneaux, diodes=0):
        aplat(n, (6, 6, 8), 60, 0); x, y, t = boite(n); m = t / 2
        for q, coul, rug, met in anneaux: b = (x + m - q * m, y + m - q * m, x + m + q * m, y + m + q * m); c.ellipse(b, fill=coul); r.ellipse(b, fill=(255, rug, met))
        for i in range(diodes): a = 2 * math.pi * i / diodes; q = .055 * m; u, v = x + m + .72 * m * math.cos(a), y + m + .72 * m * math.sin(a); c.ellipse((u - q, v - q, u + q, v + q), fill=(196, 200, 205)); r.ellipse((u - q, v - q, u + q, v + q), fill=(255, 40, 120))
        return x, y, t
    x, y, t = optique('grande', [(.97, (26, 25, 24), 130, 60), (.86, (9, 9, 10), 90, 0), (.74, (58, 50, 40), 70, 200), (.70, (14, 11, 9), 30, 0), (.52, (34, 24, 14), 18, 60), (.40, (12, 9, 8), 14, 0), (.22, (46, 30, 16), 12, 80), (.12, (5, 5, 6), 10, 0)])
    for i in range(7): c.arc((x + t * .19, y + t * .19, x + t * .81, y + t * .81), 200 + i * 9, 204 + i * 9, fill=(120, 104, 84), width=int(t * .025))
    optique('petite', [(.95, (30, 30, 32), 120, 80), (.80, (8, 8, 10), 80, 0), (.62, (64, 62, 60), 70, 220), (.55, (18, 12, 20), 14, 40), (.30, (40, 16, 22), 10, 60), (.15, (5, 5, 6), 10, 0)])
    optique('diodes', [(.97, (20, 20, 22), 140, 0), (.50, (84, 84, 86), 80, 220), (.44, (10, 10, 13), 14, 0), (.26, (28, 30, 44), 10, 60), (.12, (5, 5, 6), 10, 0)], 16)
    aplat('verte', (13, 34, 17), 16, 30); aplat('peinture', GRIS, 150, 0); aplat('noir', (16, 16, 17), 200, 0); aplat('metal', (150, 151, 150), 90, 230); aplat('collier', (138, 145, 150), 110, 40)
    # --- usure légère : grain, clartés et coulures ; seulement sur la peinture
    masque = Image.new('L', (T, T), 0); m = ImageDraw.Draw(masque)
    for n in ('face', 'avant', 'cote', 'peinture', 'collier'): x, y, t = boite(n); m.rectangle((x, y, x + t - 1, y + t - 1), fill=255)
    def grain(t, f): return Image.effect_noise((t, t), f).resize((T, T), Image.BICUBIC)
    g = ImageChops.add(ImageChops.add(grain(24, 6), grain(160, 5), 2), Image.effect_noise((T, T), 5), 2)
    use = Image.merge('RGB', [ImageChops.add(k, g, 1, -128) for k in col.split()]); col = Image.composite(use, col, masque)
    a, b, d = rm.split(); rm = Image.merge('RGB', (a, Image.composite(ImageChops.add(b, grain(48, 22), 1, -128), b, masque), d))
    col, rm, haut = (i.resize((2048, 2048), Image.LANCZOS) for i in (col, rm, haut.filter(ImageFilter.GaussianBlur(K))))
    dx = ImageChops.offset(haut, 1, 0); dy = ImageChops.offset(haut, 0, 1); nx, ny = ImageChops.subtract(dx, haut, .25, 128), ImageChops.subtract(haut, dy, .25, 128)
    nrm = Image.merge('RGB', (nx, ny, Image.new('L', nx.size, 250)))
    for n, i in (('col', col), ('roughmet', rm), ('nrm', nrm)): i.convert('RGBA').save(os.path.join(D, f'GE_BOULE_{n}.png'))
    print('GE_BOULE', col.size)
    import itertools
    for p, q in itertools.combinations(FENETRES, 2): e = math.degrees(math.acos(sum(x * y for x, y in zip(direction(*p[1:3]), direction(*q[1:3]))))); print(p[0], q[0], 'ecart', round(e, 1), 'jeu', round(e - p[3] - q[3], 1))
