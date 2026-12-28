"""Boite a pieces du nouveau poste de pilotage. Tout est en millimetres dans le repere d'un panneau : x a droite, y en haut, z vers le pilote.
Regle unique des surfaces : une suite de contours (sens inverse des aiguilles, vus de face) donne une peau dont la face visible est a droite du trajet :
monter = flanc exterieur, rentrer = dessus, descendre = paroi d'un trou."""
import bpy, glob, json, math, os
from math import cos, sin, pi, radians
from mathutils import Vector, Matrix, Quaternion
from mathutils.geometry import tessellate_polygon
RACINE = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
D = bpy.data

# ------------------------------------------------------------------ matieres
MM = {'INT_BOUTON': 40, 'INT_PLASTIQUE': 120, 'INT_NOIR': 500, 'INT_GRIS_POSTE': 200, 'INT_GRIS_FONCE': 200, 'INT_ROUGE': 40, 'INT_JAUNE': 40, 'INT_METAL': 250, 'INT_CHROME': 1000, 'INT_ALU': 250, 'INT_CUIR': 250, 'INT_CUIR_BEIGE': 250, 'INT_MOUTON': 150, 'INT_PARE_SOLEIL': 400}   # taille d'un motif
for _f in glob.glob(os.path.join(RACINE, 'outils', 'textures', 'poste_matieres', '*.json')):
    for _n, _a in json.load(open(_f, encoding='utf8')).items(): MM[_n] = _a[4]
def matiere(nom):
    m = D.materials.get(nom)
    if m: return m
    m = D.materials['PL_BANDEAU_CENTRE' if nom.startswith('PL_') else 'INT_BOUTON'].copy(); m.name = nom
    for n in m.node_tree.nodes:
        if n.type != 'TEX_IMAGE' or not n.image: continue
        g = n.image.name.rsplit('_', 1)[1]; f = os.path.join(RACINE, 'textures', 'finales', f'{nom}_{g}'); c = n.image.colorspace_settings.name
        i = D.images.get(f'{nom}_{g}') or D.images.new(f'{nom}_{g}', 8, 8); i.source = 'FILE'; i.filepath = f; i.colorspace_settings.name = c; n.image = i
    return m

# ------------------------------------------------------------------ reperes
class Cadre:
    """o : origine en metres (repere avion). incl : le panneau regarde vers le haut de tant de degres. lacet : tourne vers la gauche/droite (+ pour un panneau a gauche)."""
    def __init__(s, o, incl=0, lacet=0, axes=None):
        s.o = Vector(o)
        if axes: s.m = Matrix(axes).transposed()       # (droite, haut, vers soi)
        else:
            i = radians(incl); s.m = Matrix.Rotation(radians(lacet), 3, 'Z') @ Matrix(((0, -1, 0), (sin(i), 0, cos(i)), (-cos(i), 0, sin(i)))).transposed()
        s.d, s.h, s.n = (Vector(c) for c in s.m.transposed())
    def p(s, x, y, z=0): return s.o + s.m @ (Vector((x, y, z)) / 1000)
    def v(s, x, y, z=0): return s.m @ (Vector((x, y, z)) / 1000)
    def local(s, p): return (s.m.transposed() @ (Vector(p) - s.o)) * 1000

# ------------------------------------------------------------------ contours (listes de points x, y)
def rr(w, h, r=1, n=4, cx=0, cy=0):
    r = min(r, w / 2 - 1e-3, h / 2 - 1e-3); c = []
    for k, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(n + 1): a = pi / 2 * (k + i / n); c.append((cx + sx * (w / 2 - r) + r * cos(a), cy + sy * (h / 2 - r) + r * sin(a)))
    return c
def cercle(r, n=32, cx=0, cy=0, dents=0, creux=0, a0=0): return [(cx + (r - creux * (.5 - .5 * cos(dents * t))) * cos(t + a0), cy + (r - creux * (.5 - .5 * cos(dents * t))) * sin(t + a0)) for t in (2 * pi * i / n for i in range(n))]
def aire(c): return sum(c[i][0] * c[(i + 1) % len(c)][1] - c[(i + 1) % len(c)][0] * c[i][1] for i in range(len(c))) / 2
def rentre(c, d):
    """contour rentre de d (sorti si d < 0)"""
    r, n = [], len(c)
    for i in range(n):
        a, b, e = Vector(c[i - 1]), Vector(c[i]), Vector(c[(i + 1) % n]); u, w = (b - a), (e - b)
        if u.length < 1e-6: u = w
        if w.length < 1e-6: w = u
        u.normalize(); w.normalize(); k = Vector((-u.y - w.y, u.x + w.x)); l = k.length
        if l < 1e-6: r.append(tuple(b)); continue
        k /= l; r.append(tuple(b + k * d / max(.35, k.dot(Vector((-u.y, u.x))))))
    return r

# ------------------------------------------------------------------ maillage
class Maille:
    def __init__(s): s.v, s.f, s.mt, s.uv = [], [], [], []
    def pts(s, P): a = len(s.v); s.v += [Vector(p) for p in P]; return list(range(a, a + len(P)))
    def face(s, idx, mat, uv=None): s.f.append(tuple(idx)); s.mt.append(mat); s.uv.append(uv)
    def anneaux(s, L, mat, ferme=True, mats=None):
        """L : contours successifs [(points 2D, z)] ou listes de points 3D, meme nombre de points. mats : une matiere par bande."""
        I = [s.pts([(p[0], p[1], a[1]) for p in a[0]] if isinstance(a, tuple) else a) for a in L]; n = len(I[0])
        for k in range(len(I) - 1):
            for j in range(n if ferme else n - 1): q = (j + 1) % n; s.face((I[k][j], I[k][q], I[k + 1][q], I[k + 1][j]), mats[k] if mats else mat)
        return I
    def bouche(s, I, mat, rect=None, x=0, y=0):
        """ferme un anneau (face vers le pilote). rect : dessin de la feuille, centre en (x, y)"""
        s.face(I, mat, [rect.uv(s.v[i].x - x, s.v[i].y - y) for i in I] if rect else None)
    def plaque(s, contour, trous, z0, z1, mat, rect=None, tranche='INT_GRIS_POSTE', biseau=.5, bt=.25, paroi=None):
        """tole epaisse percee. contour et trous : listes de points ; rect : dessin pose sur la face, dans les memes coordonnees que le contour"""
        e = s.anneaux([(contour, z0), (contour, z1 - biseau), (rentre(contour, biseau * .3), z1 - biseau * .3), (rentre(contour, biseau), z1)], tranche)[-1]
        T = [s.anneaux([(rentre(t, -bt), z1), (t, z1 - bt), (t, z0)], paroi or tranche)[0] for t in trous]
        L = [e] + T; plat = [i for l in L for i in l]
        for t in tessellate_polygon([[s.v[i] for i in l] for l in L]):
            t = [plat[i] for i in t]; a, b, c = (s.v[i] for i in t); k = (b - a).cross(c - a).z
            if abs(k) < 1e-9: continue
            if k < 0: t.reverse()
            s.face(t, mat, [rect.uv(s.v[i].x, s.v[i].y) for i in t] if rect else None)
    def tour(s, profil, mat, n=40, cx=0, cy=0, dents=0, creux=0, rect=None, matc=None):
        """piece tournee : profil [(rayon, z[, part de cannelure 0..1])] ; dernier rayon nul = fermee. rect : dessin de la face du bout"""
        fin = profil[-1][0] < 1e-6; P = profil[:-1] if fin else profil
        I = s.anneaux([(cercle(p[0], n, cx, cy, dents, creux * (p[2] if len(p) > 2 else 0)), p[1]) for p in P], mat)
        if fin: s.bouche(I[-1], matc or mat, rect, cx, cy)
        return I
    def boite(s, w, h, z0, z1, mat, cx=0, cy=0, r=.5, b=.4):
        c = rr(w, h, r, 3, cx, cy); I = s.anneaux([(c, z0), (c, z1 - b), (rentre(c, b * .3), z1 - b * .3), (rentre(c, b), z1)], mat); s.bouche(I[-1], mat); return I
    def tube(s, P, r, mat, n=10, bouts=True):
        """fil ou barre le long de points 3D"""
        P = [Vector(p) for p in P]; A = []; u = None
        for i, p in enumerate(P):
            t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
            u = (u - t * u.dot(t)).normalized() if u else t.orthogonal().normalized()
            w = t.cross(u); A.append([p + (u * cos(a) + w * sin(a)) * (r[i] if isinstance(r, (list, tuple)) else r) for a in (2 * pi * k / n for k in range(n))])
        I = s.anneaux(A, mat)
        if bouts: s.face(I[-1], mat); s.face(I[0][::-1], mat)
    def ajoute(s, m, M=None):
        a = len(s.v); s.v += [(M @ v if M else v.copy()) for v in m.v]; s.f += [tuple(i + a for i in f) for f in m.f]; s.mt += m.mt; s.uv += m.uv; return s
    def bouge(s, M): s.v = [M @ v for v in s.v]; return s
    def maillage(s, nom, c, lisse=38):
        """donnees Blender dans les axes de l'avion (origine de la piece en 0), normales ponderees par les aires, aretes vives au-dela de `lisse` degres"""
        me = D.meshes.get(nom)
        if me and not me.users: D.meshes.remove(me)
        me = D.meshes.new(nom); me.from_pydata([c.m @ (v / 1000) for v in s.v], [], s.f); noms = list(dict.fromkeys(s.mt))
        for n in noms: me.materials.append(matiere(n))
        me.polygons.foreach_set('material_index', [noms.index(m) for m in s.mt]); u = me.uv_layers.new(name='UVMap').data; N = []
        for f in s.f:
            k = Vector()
            for i in range(len(f)): a, b = s.v[f[i]], s.v[f[(i + 1) % len(f)]]; k += a.cross(b)
            N.append(k)                                                   # norme = deux fois l'aire
        autour = [[] for _ in s.v]
        for i, f in enumerate(s.f):
            for q in f: autour[q].append(i)
        U = [k.normalized() if k.length > 1e-12 else Vector((0, 0, 1)) for k in N]; seuil = cos(radians(lisse)); nl = []; l = 0
        for i, f in enumerate(s.f):
            uv, t, k = s.uv[i], MM.get(s.mt[i], 200), U[i]; ax = max(range(3), key=lambda a: abs(k[a]))
            for j, q in enumerate(f):
                p = s.v[q]; u[l].uv = uv[j] if uv else ((p.x / t, p.y / t) if ax == 2 else (p.y / t, p.z / t) if ax == 0 else (p.x / t, p.z / t)); l += 1
                z = Vector()
                for g in autour[q]:
                    if U[g].dot(k) >= seuil: z += N[g]
                nl.append((c.m @ (z if z.length > 1e-12 else k)).normalized())
        me.polygons.foreach_set('use_smooth', [True] * len(me.polygons)); me.update(); me.normals_split_custom_set(nl); return me

# ------------------------------------------------------------------ feuilles de dessin (peintes par outils/textures/poste.mjs)
BLANC, NOIR, ROUGE, GRIS, FONCE = '#f1eee4', '#1b1c1e', '#8e1712', '#777670', '#2b2c2e'
class Rect:
    """surface dessinee ; coordonnees en mm, origine au choix (x0, y0 = coin bas gauche)"""
    def __init__(s, f, x, y, w, h, x0, y0, genre, fond): s.f, s.x, s.y, s.w, s.h, s.x0, s.y0 = f, x, y, w, h, x0, y0; s.genre, s.fond, s.dessins, s.trous = genre, fond, [], []
    def uv(s, X, Y): return ((s.x + (X - s.x0) * s.f.px) / s.f.W, 1 - (s.y + (s.h - (Y - s.y0)) * s.f.px) / s.f.H)
    def texte(s, x, y, t, h=4.2, ancre='m', **k): s.dessins.append(dict(g='texte', x=x, y=y, t=t, h=h, ancre=ancre, **k)); return s     # y : milieu des capitales ; larg (mm maxi), col, emi, graisse, rot (degres), interligne
    def trait(s, P, e=.45, **k): s.dessins.append(dict(g='trait', p=[list(p) for p in P], e=e, **k)); return s
    def arc(s, x, y, r, a0, a1, e=.45, **k): s.dessins.append(dict(g='arc', x=x, y=y, r=r, a0=a0, a1=a1, e=e, **k)); return s       # degres, 0 a droite, sens inverse des aiguilles
    def arrondi(s, x, y, r, a, t, h=2.6, **k): s.dessins.append(dict(g='arrondi', x=x, y=y, r=r, a=a, t=t, h=h, **k)); return s       # texte en arc centre sur l'angle a ; dedans=True : lu depuis le centre (bas de cercle)
    def aplat(s, P, col=BLANC, **k): s.dessins.append(dict(g='aplat', p=[list(p) for p in P], col=col, **k)); return s
    def titre(s, x0, x1, y, t, h=4.2, bas=2.2, **k):
        """titre de groupe entre deux equerres : une ligne de chaque cote du mot, qui redescend"""
        l = len(t) * h * .40 + 1.6; m = (x0 + x1) / 2
        s.trait([(x0, y - bas), (x0, y), (m - l, y)], **k); s.trait([(m + l, y), (x1, y), (x1, y - bas)], **k); return s.texte(m, y, t, h)
class Feuille:
    """image d'une zone. nom : commence par PL_BANDEAU, PL_PLANCHE_G, PL_COLONNE_TRAIN / PL_LATERAL_DROIT, PL_PLAFOND ou PL_PYLONE : c'est ce qui choisit la molette de retroeclairage"""
    def __init__(s, nom, W=4096, H=2048, px=10.5): s.nom, s.W, s.H, s.px, s.R, s.lx, s.ly, s.lh, s.hb, s.bx, s.bb = nom, W, H, px, [], 4, 4, 0, H, 4, 0
    def place(s, w, h, x0=None, y0=None, genre='plaque', fond=None, bas=False):
        """bas : range une grande plaque en bas de la feuille, les petites pieces remplissent le haut"""
        fond = fond or (GRIS if genre == 'plaque' else NOIR)
        a, b = w * s.px, h * s.px; r = lambda x, y: Rect(s, x, y, w, h, -w / 2 if x0 is None else x0, -h / 2 if y0 is None else y0, genre, fond)
        if bas:
            if s.bx + a + 4 > s.W or b > s.bb: s.hb -= b + 6; s.bx, s.bb = 4, b
            assert s.hb > s.ly + s.lh and a + 8 <= s.W, ('feuille pleine', s.nom, w, h); k = r(s.bx, s.hb); s.bx += a + 6; s.R.append(k); return k
        if s.lx + a + 4 > s.W: s.lx, s.ly, s.lh = 4, s.ly + s.lh + 6, 0
        assert s.lx + a + 4 <= s.W and s.ly + b + 4 <= s.hb, ('feuille pleine', s.nom, w, h)
        r = r(s.lx, s.ly); s.lx += a + 6; s.lh = max(s.lh, b); s.R.append(r); return r
    def ecrit(s):
        with open(os.path.join(RACINE, 'cockpit', 'poste', s.nom + '.json'), 'w', encoding='utf8') as f: json.dump(dict(nom=s.nom, W=s.W, H=s.H, px=s.px, rects=[dict(x=r.x, y=r.y, w=r.w, h=r.h, x0=r.x0, y0=r.y0, genre=r.genre, fond=r.fond, dessins=r.dessins, trous=r.trous) for r in s.R]), f, ensure_ascii=False)
        print('FEUILLE', s.nom, 'remplie a', round(100 * (s.ly + s.lh) / s.H), '%')

# ------------------------------------------------------------------ pose dans la scene
def oter(nom):
    o = D.objects.get(nom)
    if o:
        for c in list(o.children): oter(c.name)
        D.objects.remove(o)
def poser(nom, m, c, x=0, y=0, z=0, coll='CK_PLANCHE', parent=None):
    """piece fixe, ou remplace le maillage d'une piece existante"""
    o = D.objects.get(nom); me = m.maillage(nom, c)
    if o is None: o = D.objects.new(nom, me); D.collections[coll].objects.link(o); o.rotation_mode = 'QUATERNION'
    else: o.data = me
    if parent: o.parent = parent; o.matrix_parent_inverse = Matrix.Identity(4); o.location = c.v(x, y, z)
    else: o.location = c.p(x, y, z)
    return o
def interp(v, K):
    P = sorted(zip(K[0::2], K[1::2]))
    if v <= P[0][0]: return P[0][1]
    for (a, p), (b, q) in zip(P, P[1:]):
        if v <= b: return p + (q - p) * (v - a) / (b - a)
    return P[-1][1]
def action(o, nom, chemin, cles):
    o.animation_data_clear(); a = D.actions.get(nom)
    if a: D.actions.remove(a)
    a = D.actions.new(nom); o.animation_data_create().action = a
    for f, v in cles: setattr(o, chemin, v); o.keyframe_insert(chemin, frame=f)
    for fc in a.fcurves:
        for k in fc.keyframe_points: k.interpolation = 'LINEAR'
    if a.slots: o.animation_data.action_slot = a.slots[0]
def commande(nom, m, c, x, y, z=0, saillie=5, taille=None, course=1.6, axe=None, coll='CK_COMMANDES', **P):
    """commande cliquable CK_<nom>. Existante : garde son nom, son argument et ses reglages, prend la nouvelle forme et la nouvelle place. Nouvelle : donner arg, typ, titre, systeme (vmin, vmax, pas, defaut, noms...).
    typ BOUTON/POUSSOIR : s'enfonce de `course` mm. Autres : tourne autour de `axe` (repere du panneau, defaut z) de deg * position selon cles [valeur, position, ...].
    saillie : hauteur du point de clic ; taille : demi-cote du point de clic (mm) ; voyant : la lampe est une piece a part (voir led)"""
    o = D.objects.get('CK_' + nom); neuf = o is None; o = poser('CK_' + nom, m, c, x, y, z, coll); L = o.location.copy(); o.scale = (1, 1, 1); o.rotation_mode = 'QUATERNION'
    if neuf:
        for k, v in dict(cmd='clic', genre='PB', typ='BOUTON', noms='', defaut=0., systeme='DIVERS', titre=nom, vmin=0., vmax=1., pas=1.).items(): o[k] = v
        assert 'arg' in P, ('argument manquant', nom)
    o['clic'] = 'PTR_' + nom
    for k, v in P.items():
        if v is None: o.pop(k, None)
        else: o[k] = v
    A = f"{int(o['arg'])}_CK_{nom}"
    if o['typ'] in ('BOUTON', 'POUSSOIR'): g = -c.n * course / 1000; o['glisse'] = list(g); action(o, A, 'location', ((100, L), (200, L + g)))
    elif o['typ'] != 'CACHE' or 'deg' in P:
        a = c.m @ Vector(axe or (0, 0, 1)); o['axe'] = list(a); d = radians(o['deg']); K = list(o.get('cles') or (o['vmin'], 0., o['vmax'], 1.)); v0, v1 = min(K[0::2]), max(K[0::2]); n = max(2, int(abs(d) * (max(K[1::2]) - min(K[1::2])) / .1) + 1)
        V = sorted({round(v0 + (v1 - v0) * i / n, 5) for i in range(n + 1)} | set(K[0::2])); action(o, A, 'rotation_quaternion', [(100 + 100 * v, Quaternion(a, d * interp(v, K))) for v in V])
    t = D.objects.get('PTR_' + nom)
    if t is None: t = D.objects.new('PTR_' + nom, None); D.collections['CONNECTEURS_COCKPIT'].objects.link(t); t['edm_type'] = 'Connector'
    t.parent = o; t.matrix_parent_inverse = Matrix.Identity(4); t.location = c.v(0, 0, saillie); t.rotation_mode = 'QUATERNION'; t.rotation_quaternion = (1, 0, 0, 0); t.empty_display_type = 'CUBE'
    if taille is None: taille = max(max(abs(v.x), abs(v.y)) for v in m.v)
    t.empty_display_size = taille / 1000; return o
def led(nom, lampe, c, x, y, r=1.15, mat='INT_VERT', m=None, z=0):
    """voyant a part, allume par la jauge `lampe`"""
    if m is None: m = Maille(); m.tour([(r, -.8), (r, .1), (r * .8, .45), (r * .4, .65), (0, .7)], mat, 14)
    o = poser('LED_' + nom, m, c, x, y, z); o['lampe'] = lampe; return o
def ecran(nom, c, x, y, w, h, z=-.6):
    """deplace la dalle d'un petit afficheur et ses trois reperes (centre, bas, droite)"""
    o = D.objects[nom]; me = o.data
    if me.users > 1: me = o.data = me.copy()
    uv = me.uv_layers.active.data; q = sorted(range(4), key=lambda i: (uv[i].uv.y, uv[i].uv.x)); P = {q[0]: (-1, -1), q[1]: (1, -1), q[2]: (-1, 1), q[3]: (1, 1)}
    for i, (a, b) in P.items(): me.vertices[me.loops[i].vertex_index].co = c.v(a * w / 2, b * h / 2)
    me.update(); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = (1, 0, 0, 0); o.scale = (1, 1, 1); o.location = c.p(x, y, z); bpy.context.view_layer.update()
    for s, d in (('_CENTER', (0, 0)), ('_DOWN', (0, -h / 2)), ('_RIGHT', (w / 2, 0))):
        t = D.objects[nom + s]; k = t.matrix_world.copy(); k.translation = c.p(x + d[0], y + d[1], z); t.matrix_world = k

# ------------------------------------------------------------------ pieces du poste
def touche(w=13.2, h=11, rect=None, mat=None, corps='INT_BOUTON', haut=3.2, r=1.1):
    """touche noire a deux marches : flanc, arete ronde, leger rebord, face creusee qui porte la legende"""
    m = Maille(); c = rr(w, h, r); I = m.anneaux([(c, -4), (c, haut - .7), (rentre(c, .2), haut - .2), (rentre(c, .65), haut), (rentre(c, .95), haut), (rentre(c, 1.2), haut - .28)], corps); m.bouche(I[-1], mat or corps, rect); return m
def face_touche(f, w, h, t, ht=None, fond=NOIR, **k):
    """dessin de la face d'une touche ; t peut avoir deux lignes"""
    r = f.place(w, h, genre='touche', fond=fond); L = t.split('\n'); ht = ht or (4.3 if len(L) == 1 else 3.35)
    for i, l in enumerate(L):
        if l: r.texte(0, ((len(L) - 1) / 2 - i) * ht * 1.28, l, ht, larg=w - 2.9, **k)
    return r
def trou_touche(x, y, w=13.2, h=11, j=.4): return rr(w + 2 * j, h + 2 * j, 1.4, 4, x, y)
def bouton_rond(r=11, h=16, rect=None, mat=None, corps='INT_BOUTON', dents=18, creux=.7, jupe=0, n=None, z0=.4):
    """bouton cannele. jupe : rayon de la base lisse"""
    m = Maille(); P = [(jupe, z0), (jupe, z0 + 1.6), (jupe - .6, z0 + 2.3), (r + .2, z0 + 2.6)] if jupe else [(r, z0)]
    P += [(r, z0 + (3.2 if jupe else .6), 1), (r * .975, h - 1.6, 1), (r * .95, h - .6, .7), (r * .90, h - .12, .2), (r * .84, h), (r * .78, h), (r * .75, h - .35), (0, h - .35)]
    m.tour(P, corps, n or dents * 6, dents=dents, creux=creux, rect=rect, matc=mat if rect else None); return m
def embase_ronde(r=17, h=13, corps='INT_BOUTON', repere=True, z0=.4):
    """gros selecteur exterieur lisse, legerement conique, avec son trait blanc en haut"""
    m = Maille(); m.tour([(r, z0), (r, z0 + 2.2), (r * .97, z0 + 3), (r * .90, h - 1.4), (r * .87, h - .4), (r * .82, h), (0, h)], corps, 56)
    if repere:
        for a, b, za, zb in ((r * .70, r * .82, h + .02, h + .02), (r * .82, r * .87, h + .02, h - .38), (r * .87, r * .90, h - .38, h - 1.38), (r * .90, r * .965, h - 1.38, z0 + 3.2)):
            m.face(m.pts([(-.7, a, za + .06), (.7, a, za + .06), (.7, b + .06, zb), (-.7, b + .06, zb)]), 'INT_GRAVURE')
    return m
def vis(m, cx, cy, r=4, a=20, z=0, mat='INT_ACIER_NOIR'):
    """vis quart de tour a fente dans sa cuvette"""
    k = Maille(); k.plaque(cercle(r, 28), [rr(1.25, r * 1.55, .3, 2)], -1.2, 1.1, mat, tranche=mat, biseau=.6, bt=.12, paroi='INT_NOIR'); k.face(k.pts([(-1, -r, -.5), (1, -r, -.5), (1, r, -.5), (-1, r, -.5)]), 'INT_NOIR')
    m.ajoute(k, Matrix.Translation((cx, cy, z)) @ Matrix.Rotation(radians(a), 4, 'Z')); m.anneaux([(cercle(r + .9, 28, cx, cy), z + .02), (cercle(r + .1, 28, cx, cy), z + .02)], 'INT_NOIR')
def canon(m, cx, cy, r=5.2, h=4.5, z=0):
    """ecrou et canon chrome d'un basculeur"""
    m.tour([(r, z), (r, z + 1.6), (r - .5, z + 2), (r * .78, z + 2)], 'INT_METAL', 6, cx, cy); m.tour([(r * .78, z + 2), (r * .78, z + h - .4), (r * .7, z + h), (r * .52, z + h), (r * .5, z + 1)], 'INT_METAL', 28, cx, cy)
def levier(l=17, r=1.7, bout=2.9, mat='INT_METAL', capuchon=None):
    """manche de basculeur, pivot a l'origine ; capuchon : matiere du manchon de couleur"""
    m = Maille(); m.tour([(r * .9, 0), (r, l * .3), (bout * .82, l * .72), (bout, l * .86), (bout * .92, l * .95), (bout * .6, l), (0, l + .1)], mat, 20)
    if capuchon: m.tour([(bout + .35, l * .55), (bout + .75, l * .6), (bout + .8, l * .93), (bout * .8, l + .6), (0, l + .7)], capuchon, 20)
    return m
def cadre_afficheur(m, cx, cy, w=58, h=19.5, dw=52, dh=14.2, z=1.7):
    """encadrement noir en relief d'un petit afficheur, dalle en retrait"""
    m.plaque(rr(w, h, 1.8, 4, cx, cy), [rr(dw, dh, .8, 3, cx, cy)], -.2, z, 'INT_BOUTON', tranche='INT_BOUTON', biseau=.7, bt=.9, paroi='INT_NOIR')
def cache_rouge(w=20, h=22, e=6.5, mat='INT_ROUGE'):
    """garde rouge ouverte au milieu ; charniere en haut, a l'origine : y va de 0 a -h"""
    m = Maille(); c = rr(w, h, 1.6, 4, 0, -h / 2); m.plaque(c, [rr(w - 6, h - 8.5, 1, 4, 0, -h / 2 - .8)], e - 1.6, e, mat, tranche=mat, biseau=.6, bt=.4)
    for s in (-1, 1): m.boite(1.4, h - 2, .5, e - 1.2, mat, s * (w / 2 - .7), -h / 2, .3, .1)
    m.boite(w - 2, 1.4, .5, e - 1.2, mat, 0, -h + .8, .3, .1)
    for s in (-1, 1): m.tube([(s * w * .47, 0, e * .55), (s * w * .24, 0, e * .55)], 1.9, mat, 14)
    m.tube([(-w * .52, 0, e * .55), (w * .52, 0, e * .55)], .9, 'INT_METAL', 10); return m
def molette_pouce(R=26, larg=8.4, dents=40, creux=1.0, mat='INT_BOUTON'):
    """roue crantee a axe horizontal, centre a l'origine"""
    m = Maille(); a = larg / 2; m.tour([(R * .72, -a), (R - 1.6, -a, 1), (R - .4, -a + .5, 1), (R, -a + 1.3, 1), (R, a - 1.3, 1), (R - .4, a - .5, 1), (R - 1.6, a, 1), (R * .72, a)], mat, dents * 6, dents=dents, creux=creux); return m.bouge(Matrix.Rotation(pi / 2, 4, 'Y'))
def retire_ilots(nom, test, garde_test=False):
    """enleve d'un maillage les morceaux detaches dont la boite (bas, haut, en metres, repere avion) satisfait test(bas, haut)"""
    import bmesh
    o = D.objects[nom]; M = o.matrix_world; b = bmesh.new(); b.from_mesh(o.data); vu, mort, n = set(), [], 0
    for v in b.verts:
        if v in vu: continue
        pile, ilot = [v], []; vu.add(v)
        while pile:
            q = pile.pop(); ilot.append(q)
            for e in q.link_edges:
                w = e.other_vert(q)
                if w not in vu: vu.add(w); pile.append(w)
        P = [M @ q.co for q in ilot]; bas, haut = (Vector([f(p[i] for p in P) for i in range(3)]) for f in (min, max))
        if test(bas, haut): mort += ilot; n += 1
    bmesh.ops.delete(b, geom=mort, context='VERTS'); b.to_mesh(o.data); b.free(); print('ILOTS RETIRES', nom, n); return n
def profil_long(P, X, mat, m=None):
    """moulure : profil [(y, z)] du bas vers le haut (face vers le pilote), tiree le long des abscisses X (mm)"""
    m = m or Maille(); m.anneaux([[(x, p[0], p[1]) for x in X] for p in P], mat, ferme=False); return m
