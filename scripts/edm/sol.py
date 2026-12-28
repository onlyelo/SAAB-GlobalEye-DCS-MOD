"""Pièces ajoutées à l'export du modèle extérieur (rien dans le .blend) :
- grillage : fine toile métallique (cage de Faraday) derrière chaque hublot restant de la cabine arrière, avec son cadre ; visible à moins de 60 m seulement ;
- protections au sol, cachées tant que leur argument vaut 0 : 1728 caches de sondes, 1729 caches moteur, 1730 cales et sûretés du train.
Les arguments sont tenus par efm/src/sol.h. Images : outils/textures/sol.py."""
import bpy, bmesh, math, random, re
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
SONDES, MOTEURS, CALES = 1728, 1729, 1730
MAILLE = 0.040                         # côté du carreau de l'image du grillage (8 mailles de 5 mm)
RETRAIT, CADRE = 0.012, 0.009          # distance du grillage à la vitre, largeur du cadre
ZONES = {'RUBAN': (0, 0, 2048, 288), 'TOILE': (0, 304, 1024, 1328), 'DISQUE': (1024, 304, 2048, 1328), 'JAUNE': (0, 1344, 1024, 1920), 'BANDE': (0, 1950, 820, 2046), 'CORDE': (1024, 1344, 2048, 1664), 'NOIR': (1024, 1680, 2048, 2048)}

def uv(zone, u, v):
    """u, v de 0 à 1 dans une zone de la planche GE_SOL (v vers le haut), avec une marge contre les bavures"""
    x0, y0, x1, y1 = ZONES[zone]; m = 6; u, v = min(1, max(0, u)), min(1, max(0, v))
    return ((x0 + m + (x1 - x0 - 2 * m) * u) / 2048, 1 - (y1 - m - (y1 - y0 - 2 * m) * v) / 2048)
def points(o): return [o.matrix_world @ v.co for v in o.data.vertices]
def arbre(noms):
    co, f = [], []
    for n in noms:
        o = bpy.data.objects[n]; d = len(co); co += points(o); f += [tuple(d + i for i in p.vertices) for p in o.data.polygons]
    return BVHTree.FromPolygons(co, f)

class Forme:
    """accumule des faces avec leur image"""
    def __init__(s): s.b = bmesh.new(); s.l = s.b.loops.layers.uv.new('Float2')
    def face(s, P, U, doux=True):
        try: f = s.b.faces.new(P)
        except ValueError: return
        f.smooth = doux
        for q, u in zip(f.loops, U): q[s.l].uv = u
    def grille(s, R, U, ferme=False, doux=True, envers=False):
        """R : rangées de points ; U(i, j) : image"""
        V = [[s.b.verts.new(p) for p in r] for r in R]; n = len(R[0])
        for i in range(len(R) - 1):
            for j in range(n if ferme else n - 1):
                k = (j + 1) % n; P, I = (V[i][j], V[i][k], V[i + 1][k], V[i + 1][j]), (U(i, j), U(i, j + 1), U(i + 1, j + 1), U(i + 1, j)); s.face(P[::-1] if envers else P, I[::-1] if envers else I, doux)
        return V
    def tube(s, L, rayons, zone, n=10, pas=.25, bouts=(True, True), haut=1.0):
        """tuyau le long de L ; rayons : un nombre ou une liste"""
        R = []; d0 = None; lg = [0]
        for a, b in zip(L, L[1:]): lg.append(lg[-1] + (b - a).length)
        x = None
        for i, p in enumerate(L):
            d = (L[min(i + 1, len(L) - 1)] - L[max(i - 1, 0)]).normalized(); x = d.orthogonal() if x is None else x - d * x.dot(d); x.normalize(); y = d.cross(x); r = rayons[i] if isinstance(rayons, list) else rayons
            R.append([p + (x * math.cos(2 * math.pi * k / n) + y * math.sin(2 * math.pi * k / n)) * r for k in range(n)])
        z = lambda t: abs((t / pas) % 2 - 1)         # aller-retour dans la zone : pas de couture
        U = lambda i, j: uv(zone, z(lg[i]), haut * abs(2 * j / n - 1)); V = s.grille(R, U, True)
        for k, r in ((0, V[0][::-1]), (1, V[-1])):
            if bouts[k]: s.face(r, [uv(zone, .5 + .1 * math.cos(2 * math.pi * q / n), .3 + .1 * math.sin(2 * math.pi * q / n)) for q in range(n)], False)
    def boite(s, M, dim, zone, arete=.006, ech=.6):
        """pavé aux arêtes cassées ; M : repère, dim : tailles"""
        b = bmesh.new(); bmesh.ops.create_cube(b, size=1, matrix=Matrix.Diagonal((*dim, 1)))
        if arete: bmesh.ops.bevel(b, geom=list(b.edges), offset=arete, segments=2, profile=.5, affect='EDGES')
        s.coller(b, M, zone, ech)
    def coller(s, b, M, zone, ech, centre=(.3, .5)):
        """ajoute un maillage, image projetée selon la face"""
        b.normal_update(); cp = {v: s.b.verts.new(M @ v.co) for v in b.verts}
        for f in b.faces:
            a = max(range(3), key=lambda k: abs(f.normal[k])); c = [q for q in range(3) if q != a]
            s.face([cp[v] for v in f.verts], [uv(zone, centre[0] + v.co[c[0]] / ech, centre[1] + v.co[c[1]] / ech) for v in f.verts])
        b.free()
    def flamme(s, p, long=.46, larg=.065, dehors=Vector((0, 1, 0)), graine=0, simple=False, cordon=.05):
        """ruban rouge pendu au point p, imprimé des deux côtés ; dehors : direction qu'il regarde"""
        a = random.Random(graine); d = Vector((dehors.x, dehors.y, 0)).normalized(); d = Matrix.Rotation(a.uniform(-.35, .35), 3, 'Z') @ d; c = Vector((0, 0, 1)).cross(d); n = 2 if simple else 12
        pen, ph, am = a.uniform(-.05, .05), a.uniform(0, 6), a.uniform(.008, .015); h = p - Vector((0, 0, cordon))
        if not simple: s.tube([p, (p + h) / 2 + d * .003, h - Vector((0, 0, .016))], .0022, 'CORDE', 5, .1)
        def ligne(e, sens):
            R = []
            for i in range(n + 1):
                t = i / n; o = d * (am * math.sin(ph + 5.5 * t) * t ** .6 + e) + c * pen * t * long; tw = Matrix.Rotation(.35 * math.sin(ph + 3 * t) * t, 3, 'Z')
                R.append([h - Vector((0, 0, long * t)) + o + tw @ c * larg * k for k in (-.5, .5)])
            # texte lu de haut en bas : u suit la longueur
            # les deux côtés sont coupés selon la même diagonale : sinon, là où le ruban vrille, l'envers passe devant l'endroit
            V = [[s.b.verts.new(q) for q in r] for r in R]; image = lambda i, j: uv('RUBAN', i / n, 1 - j if sens > 0 else j)
            for i in range(n):
                for T in (((i, 0), (i, 1), (i + 1, 0)), ((i, 1), (i + 1, 1), (i + 1, 0))): T = T[::sens]; s.face([V[a][b] for a, b in T], [image(a, b) for a, b in T])
        ligne(.0006, -1); ligne(-.0006, 1)
    def couchee(s, p, d, long, larg):
        """ruban posé au sol à partir de p, dans la direction d"""
        d = d.normalized(); c = Vector((0, 0, 1)).cross(d); n = 10; R = [[p + d * long * t + c * (larg * k + .02 * math.sin(4 * t)) + Vector((0, 0, .004 + .010 * math.sin(math.pi * 3 * t) ** 2 * (1 + k))) for k in (-.5, .5)] for t in [i / n for i in range(n + 1)]]
        s.grille(R, lambda i, j: uv('RUBAN', i / n, j), envers=True)
    def objet(s, nom, matiere, col, parent=None):
        me = bpy.data.meshes.new(nom); s.b.normal_update()
        for e in s.b.edges: e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(3) < math.radians(40)
        bmesh.ops.triangulate(s.b, faces=[f for f in s.b.faces if len(f.verts) > 4]); s.b.to_mesh(me); s.b.free(); me.materials.append(matiere)
        o = bpy.data.objects.new(nom, me); col.objects.link(o)
        if parent: o.parent = parent; o.matrix_parent_inverse = Matrix.Identity(4)
        return o

# ---------------------------------------------------------------- grillage
def contour(o):
    """bord du hublot, dans l'ordre"""
    b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5); b.transform(o.matrix_world); E = [e for e in b.edges if e.is_boundary]; r = [E[0].verts[0]]; e = E[0]
    while True:
        v = e.other_vert(r[-1])
        if v == r[0]: break
        r.append(v); e = next(x for x in v.link_edges if x.is_boundary and x != e)
    r = [v.co.copy() for v in r]; b.free(); return r
def grillage(col, matiere, cadre):
    n = 0; faces = 0; T, K = Forme(), Forme()
    for o in sorted((o for o in bpy.data.objects if re.match(r'HUBLOT_[GD]\d$', o.name)), key=lambda o: o.name):
        L = contour(o); s = 1 if L[0].y > 0 else -1; c = sum(L, Vector()) / len(L); vitre = arbre([o.name])
        x0, x1, z0, z1 = min(p.x for p in L), max(p.x for p in L), min(p.z for p in L), max(p.z for p in L)
        # profil de la vitre (y selon z), prolongé jusqu'aux bords : la toile en suit la courbe
        prof = []
        for k in range(13):
            z = z0 + (z1 - z0) * k / 12; h = vitre.ray_cast(Vector((c.x, 0, min(z1 - .004, max(z0 + .004, z)))), Vector((0, s, 0)))[0]; assert h, o.name; prof.append((z, h.y - s * RETRAIT))
        def y(z):
            k = min(11, max(0, int((z - z0) / (z1 - z0) * 12))); (a, p), (b, q) = prof[k], prof[k + 1]; return p + (q - p) * (z - a) / (b - a)
        sur = lambda x, z, e=0: Vector((x, y(z) - s * e, z)); plan = [(p.x, p.z) for p in L]; m = len(plan); rentre = []
        for i in range(m):         # contour rentré vers le centre
            (ax, az), (bx, bz) = plan[i - 1], plan[(i + 1) % m]; t = Vector((bx - ax, bz - az)).normalized(); q = Vector((-t.y, t.x)); p = Vector(plan[i])
            if q.dot(Vector((c.x, c.z)) - p) < 0: q = -q
            rentre.append(p + q * CADRE)
        # toile : bandes horizontales entre les bords gauche et droit
        def bornes(z):
            X = [a[0] + (b[0] - a[0]) * (z - a[1]) / (b[1] - a[1]) for a, b in zip(plan, plan[1:] + plan[:1]) if (a[1] - z) * (b[1] - z) <= 0 and abs(b[1] - a[1]) > 1e-9]; return min(X), max(X)
        Z = sorted({round(min(z1 - 1e-4, max(z0 + 1e-4, p[1])), 4) for p in plan} | {round(z0 + (z1 - z0) * k / 12, 4) for k in range(1, 12)}); Z = [z for i, z in enumerate(Z) if i == 0 or z - Z[i - 1] > 1.5e-3]
        R = [[sur(x, z) for x in bornes(z)] for z in Z]; T.grille(R, lambda i, j: (R[i][j].x / MAILLE, Z[i] / MAILLE), envers=s < 0)
        # cadre : une cornière plate autour, côté cabine
        ext, inn = [Vector(p) for p in plan], rentre
        A = [[sur(p.x, p.y, -.004) for p in ext], [sur(p.x, p.y, .003) for p in ext], [sur(p.x, p.y, .003) for p in inn], [sur(p.x, p.y, -.001) for p in inn]]
        aire = sum(a.x * b.y - b.x * a.y for a, b in zip(ext, ext[1:] + ext[:1])); K.grille(A, lambda i, j: (j * .02, i * .01), True, envers=(aire > 0) == (s > 0)); n += 1
    t = T.objet('GRILLAGE_HUBLOTS', matiere, col); k = K.objet('GRILLAGE_CADRES', cadre, col); print('GRILLAGE', n, 'hublots', len(t.data.polygons), '+', len(k.data.polygons), 'faces'); assert n == 12
    return [t, k]

# ---------------------------------------------------------------- caches de sondes
def axe_pitot(nom):
    """milieu du tube à l'avant et juste devant son mât"""
    P = points(bpy.data.objects[nom]); x = max(p.x for p in P)
    def milieu(a, b): Q = [p for p in P if a <= p.x <= b]; return sum(((Vector((f(p.x for p in Q), f(p.y for p in Q), f(p.z for p in Q)))) for f in (min, max)), Vector()) / 2
    return milieu(x - .03, x + 1), milieu(x - .15, x - .12)
def sondes(F, simple):
    for i, nom in enumerate(('PITOT_G1', 'PITOT_G2', 'PITOT_D1', 'PITOT_D2')):
        a, b = axe_pitot(nom); d = (a - b).normalized(); s = 1 if a.y > 0 else -1; b = b - d * .045; bout = a + d * .035
        F.tube([bout, bout - d * .006, bout - d * .03, b + d * .03, b + d * .022, b + d * .012, b], [.012, .020, .0235, .0265, .021, .021, .029], 'TOILE', 6 if simple else 14, .4)
        F.flamme(b + d * .017 - Vector((0, 0, .02)), .44, .062, Vector((.35, s, 0)), 11 + i, simple, .03)
    for i, nom in enumerate(('GIROUETTE_AOA_G', 'GIROUETTE_AOA_D', 'SONDE_TEMP_G', 'SONDE_TEMP_D')):
        P = points(bpy.data.objects[nom]); s = 1 if P[0].y > 0 else -1; lo, hi = (Vector([f(p[k] for p in P) for k in range(3)]) for f in (min, max))
        p0 = .008; lo -= Vector((.014, 0, .014)); hi += Vector((.014, 0, .014))
        if s > 0: lo.y += p0; hi.y += .014
        else: hi.y -= p0; lo.y -= .014
        F.boite(Matrix.Translation((lo + hi) / 2), hi - lo, 'TOILE', 0 if simple else .012, .5)
        F.flamme(Vector(((lo.x + hi.x) / 2, hi.y - .008 if s > 0 else lo.y + .008, lo.z + .004)), .36, .055, Vector((.3, s, 0)), 21 + i, simple, .03)

# ---------------------------------------------------------------- caches moteur
def cache(F, c, bord, sens, prof, n, rangs, creux):
    """bonnet de toile : fond un peu bombé, rebord qui enveloppe la nacelle. sens : +1 vers l'avant ; prof(angle, recul) : rayon extérieur"""
    cs = [(math.cos(2 * math.pi * k / n), math.sin(2 * math.pi * k / n)) for k in range(n)]; X = lambda e: bord + sens * e
    def cercle(e, r): return [Vector((X(e), c.y + r[k] * cs[k][0], c.z + r[k] * cs[k][1])) for k in range(n)]
    R0 = [prof(k, 0) for k in range(n)]; fond = []
    for i in range(1, rangs + 1): t = i / rangs; fond.append(cercle(.012 + creux * (1 - t * t), [r * t * .985 for r in R0]))
    def U(p): q = Vector((p.y - c.y, p.z - c.z)) / (max(R0) * 1.04); return uv('DISQUE', .5 + .5 * q.x * sens, .5 + .5 * q.y)
    V = F.grille(fond, lambda i, j: U(fond[i][j % n]), True, envers=sens > 0); m = F.b.verts.new((X(.012 + creux), c.y, c.z))
    for k in range(n): k, q = (k, (k + 1) % n)[::sens]; F.face((V[0][k], V[0][q], m), (U(fond[0][k]), U(fond[0][q]), uv('DISQUE', .5, .5)))
    reculs = (.012, .004, -.03, -.09, -.15, -.158); gonfle = [0] + [g + (max(R0) * (1 - math.cos(math.pi / n)) + .009 if rangs < 3 else 0) for g in (.010, .012, .009, .010, .004)]     # modèles lointains : moins de côtés, plus de jeu, sinon la lèvre perce la toile
    bordure = [[r * (.985 if i == 0 else 1) for r in R0] if i == 0 else [prof(k, max(0, -e)) + g for k in range(n)] for i, (e, g) in enumerate(zip(reculs, gonfle))]
    lg = 2 * math.pi * max(R0); tours = 2 * round(lg / 1.2)
    F.grille([cercle(e, r) for e, r in zip(reculs, bordure)], lambda i, j: uv('TOILE', abs(((j / n) * tours) % 2 - 1), .02 + .21 * i / 5), True, envers=sens > 0)
    for z in (-.67, .67) if rangs > 2 else ():        # deux poignées de sangle, sur leurs renforts
        F.tube([Vector((X(.012 + creux * (1 - y * y - z * z) + h), c.y + y * R0[0], c.z + z * R0[0])) for y, h in ((-.22, -.004), (-.20, .03), (-.1, .045), (.1, .045), (.20, .03), (.22, -.004))], .009, 'NOIR', 6)
def moteurs(F, simple, rubans=True):
    n = 32 if simple else 56
    for s, k in ((1, 'G'), (-1, 'D')):
        for quoi, noms, sens, creux in (('LEVRE', ('LEVRE', 'ENTREE'), 1, .05), ('TUYERE', ('TUYERE',), -1, .035)):
            o = bpy.data.objects[f'NACELLE_{k}_{quoi}']; P = points(o); f = max if sens > 0 else min; bord = f(p.x for p in P); H = [p for p in P if abs(p.x - bord) < .012]
            c = Vector((bord, (min(p.y for p in H) + max(p.y for p in H)) / 2, (min(p.z for p in H) + max(p.z for p in H)) / 2)); b = arbre([f'NACELLE_{k}_{q}' for q in noms])
            def prof(i, recul, b=b, c=c, bord=bord, sens=sens):
                a = 2 * math.pi * i / n; d = Vector((0, math.cos(a), math.sin(a))); h = b.ray_cast(Vector((bord - sens * max(recul, .006), c.y, c.z)) + d * 1.6, -d)[0]; assert h, (k, quoi, i, recul); return (h - Vector((h.x, c.y, c.z))).length
            cache(F, c, bord, sens, prof, n, 2 if simple else 6, creux)
            if rubans:
                a = -math.pi / 2; r = prof(round(n * 3 / 4), .1) + .012; F.flamme(Vector((bord - sens * .13, c.y, c.z - r)), .62, .088, Vector((sens, 0, 0)), 31 + len(quoi) + s, simple, .04)
                if quoi == 'LEVRE': y = c.y + s * (prof(0 if s > 0 else n // 2, .1) + .016); F.flamme(Vector((bord - .10, y, c.z)), .62, .088, Vector((.5, s, 0)), 41 + s, simple, .04)

# ---------------------------------------------------------------- cales et sûretés
def cale(F, x, sens, r, largeur, y, simple):
    """prisme posé contre le pneu, repère : axe de la roue ; x : -1 derrière, 1 devant"""
    th = math.radians(52); h = r * .40; d = r * math.tan(th / 2) + .006; haut = d + h / math.tan(th); b = bmesh.new(); prof = [(d, 0), (haut, h), (haut + .045, h), (haut + .045 + h * .55, 0)]
    A, B = ([b.verts.new((x * u, q, v)) for u, v in prof] for q in (-largeur / 2, largeur / 2))
    for i in range(4): b.faces.new((A[i], A[(i + 1) % 4], B[(i + 1) % 4], B[i]))
    b.faces.new(A[::-1]); b.faces.new(B); bmesh.ops.recalc_face_normals(b, faces=b.faces)
    if not simple: bmesh.ops.bevel(b, geom=list(b.edges), offset=.008, segments=2, profile=.5, affect='EDGES')
    F.coller(b, Matrix.Translation((0, y, -r)), 'JAUNE', 1.0, (.45, .35)); return x * (haut + .02), h
def course(roues, tige, jambe):
    """milieu des roues, train sorti, direction droite, pour toute la course d'amortisseur"""
    S = bpy.context.scene; O = bpy.data.objects; vues = bpy.context.view_layer
    def pose(f): S.frame_set(f); vues.update(); return {n: O[n].matrix_world.copy() for n in (jambe, tige)}
    m = pose(100); T0 = m[tige]; p = [O[n].matrix_world @ Vector(b) for n in roues for b in O[n].bound_box]; c = T0.inverted() @ (sum(p, Vector()) / len(p))
    direction = O[tige].parent
    sortie = pose(200)[jambe]; r = []
    for f in range(0, 201, 20):
        m = pose(f); S.frame_set(100); vues.update(); D0 = O[jambe].matrix_world.inverted() @ direction.matrix_world if direction.name != jambe else Matrix.Identity(4)     # direction au neutre
        S.frame_set(f); vues.update(); r.append((f, sortie @ D0 @ direction.matrix_world.inverted() @ m[tige] @ c))
    S.frame_set(100); vues.update(); return r
def cales(col, mat, simple):
    r = []; G = (('AV', 1, ('ROUE_AV_G', 'ROUE_AV_D'), 'TIGE_AV', 'JAMBE_AV', .27, .62, 0), ('G', 6, ('ROUE_PRINC_G_INT', 'ROUE_PRINC_G_EXT'), 'TIGE_PRINC_G', 'JAMBE_PRINC_G', .43, .95, 1), ('D', 4, ('ROUE_PRINC_D_INT', 'ROUE_PRINC_D_EXT'), 'TIGE_PRINC_D', 'JAMBE_PRINC_D', .43, .95, -1))
    for nom, arg, roues, tige, jambe, R, large, s in G:
        C = course(roues, tige, jambe); e = bpy.data.objects.new('SOL_REPERE_' + nom, None); col.objects.link(e); e.animation_data_create(); e.animation_data.action = bpy.data.actions.new(f'{arg}_SOL_REPERE_{nom}')
        for f, p in C: e.location = p; e.keyframe_insert('location', frame=f)
        for c in e.animation_data.action.fcurves:
            for k in c.keyframe_points: k.interpolation = 'LINEAR'
        print('CALES', nom, 'arg', arg, [tuple(round(v, 3) for v in C[i][1]) for i in (0, 5, 10)])
        F = Forme(); q = s or 1; P = [cale(F, x, x, R, large, 0, simple) for x in (1, -1)]; ey = q * (large / 2 + .012)
        if not simple:
            (xa, h), (xb, _) = P; n = 14; z0 = -R + h * .62           # corde entre les deux cales, posée au sol au milieu
            L = [Vector((xa + (xb - xa) * t, ey + q * .05 * math.sin(math.pi * t), -R + .012 + (h * .62 - .012) * abs(2 * t - 1) ** 3)) for t in [i / n for i in range(n + 1)]]
            F.tube([L[0] - Vector((0, q * .05, 0))] + L + [L[-1] - Vector((0, q * .05, 0))], .008, 'CORDE', 7, .12)
            F.couchee(Vector((xa * 1.05, ey + q * .01, -R)), Vector((.35, q, 0)), .42, .062)
        r.append(F.objet('SOL_CALE_' + nom, mat, col, e))
    return r
def suretes(F, simple):
    """broche et flamme de sûreté sur chaque jambe, train sorti (la partie fixe de la jambe)"""
    S = bpy.context.scene; S.frame_set(200); bpy.context.view_layer.update()
    for nom, z, y, d in (('JAMBE_AV', -1.80, 1, Vector((0, 1, 0))), ('JAMBE_PRINC_G', -1.62, 1, Vector((1, 0, 0))), ('JAMBE_PRINC_D', -1.62, -1, Vector((1, 0, 0)))): # à l'avant, sur le côté : les phares cachent la face
        b = arbre([nom]); P = [p for p in points(bpy.data.objects[nom]) if abs(p.z - z) < .12]; m = Vector(((min(p.x for p in P) + max(p.x for p in P)) / 2, (min(p.y for p in P) + max(p.y for p in P)) / 2, z))
        h = b.ray_cast(m + d * 1.5, -d)[0]; assert h, nom
        l = .085 if nom == 'JAMBE_AV' else .035; F.tube([h - d * .01, h + d * l], .008, 'TOILE', 6 if simple else 10); F.tube([h + d * (l - .005), h + d * (l + .001)], .017, 'TOILE', 6 if simple else 12)     # à l'avant, plus longue : le ruban pend devant le vérin de direction
        F.flamme(h + d * (l - .005) - Vector((0, 0, .012)), .44, .062, d + Vector((.2 * abs(d.y), .2 * y * d.x, 0)), 61 + len(nom) + y, simple, .05)
    S.frame_set(100); bpy.context.view_layer.update()

def construire(niveau, matiere, visible):
    """à appeler avant tout allègement : les mesures se font sur les pièces complètes. niveau : '' (près), lod1, lod2. Rien n'est encore placé dans une collection de l'export."""
    if niveau not in ('', 'lod1', 'lod2'): return None
    mat = matiere('GE_SOL', ('GE_SOL_col', 'GE_SOL_roughmet', 'GE_SOL_nrm')); simple = niveau != ''; g = None; S = bpy.context.scene.collection
    col = bpy.data.collections.new('SOL'); S.children.link(col); bpy.context.view_layer.update()
    if not niveau: g = bpy.data.collections.new('GRILLAGE'); S.children.link(g); grillage(g, matiere('GE_GRILLAGE', ('GE_GRILLAGE_col', 'GE_GRILLAGE_roughmet', 'GE_GRILLAGE_nrm')), bpy.data.materials['INT_METAL'])
    F = Forme(); moteurs(F, simple, niveau != 'lod2'); P = [(F.objet('SOL_CACHES_MOTEUR', mat, col), MOTEURS)]
    if niveau != 'lod2':      # à plus de 500 m, seuls les caches moteur se voient encore
        F = Forme(); sondes(F, simple); P.append((F.objet('SOL_CACHES_SONDES', mat, col), SONDES))
        F = Forme(); suretes(F, simple); P.append((F.objet('SOL_SURETES', mat, col), CALES)); P += [(o, CALES) for o in cales(col, mat, simple)]
    for o, a in P: visible(o, a)
    print('SOL', niveau or 'pres', {o.name: len(o.data.polygons) for o, _ in P}); return col, g
def placer(faits, ext, proche):
    """ext : collection du modèle ; proche : collection visible à moins de 60 m"""
    if not faits: return
    S = bpy.context.scene.collection
    for c, vers in zip(faits, (ext, proche)):
        if not c: continue
        S.children.unlink(c); vers.children.link(c)
        for o in c.objects:
            if o.type == 'MESH': o.EDMProps.TWO_SIDED = True
