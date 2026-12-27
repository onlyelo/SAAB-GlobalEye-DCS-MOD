"""Essuie-glaces : un bras et son balai par pare-brise, faits a l'export (rien dans le .blend).
Comme sur un 747 : l'axe est sur la tole du nez, juste sous le bord bas de la vitre et devant le pilote ; le balai est deporte par rapport au bras.
Range, le balai est couche le long du bord bas, vers l'exterieur ; il balaie ensuite vers le montant central.
Argument : 0 = range, 1 = en haut. Exterieur 1724 (gauche) et 1725 (droite), poste 7902 et 7903."""
import bpy, bmesh, math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

AXE_Y, SOUS = 0.46, 0.045              # axe : écart au plan de l'avion, distance devant le bord bas de la vitre (place cherchée par calcul : la plus grande vue dégagée devant le pilote)
MI, DEMI = 0.34, 0.30                  # longueur du bras (axe → attache, au milieu du balai), demi-longueur du balai
DEPORT = math.radians(-16)             # angle du balai par rapport au bras
MARGE, PAS = 0.014, 16                 # distance gardée entre le balai et le bord de la vitre, nombre de poses

def poses(vitre, s):
    """Pour chaque angle : axe, direction et normale du bras ; attache, direction et normale du balai ; relief de la vitre sous le balai ; normale de la tôle sous l'axe."""
    def arbre(o): return BVHTree.FromPolygons([o.matrix_world @ v.co for v in o.data.vertices], [tuple(p.vertices) for p in o.data.polygons])
    b = arbre(vitre); tole = arbre(bpy.data.objects['CABINE_PILOTAGE'])
    x = next(k / 500 for k in range(6600, 5500, -1) if b.ray_cast(Vector((k / 500, s * AXE_Y, 2)), Vector((0, 0, -1)))[0])   # bord bas de la vitre
    o, no, _, _ = tole.ray_cast(Vector((x + SOUS, s * AXE_Y, 1.5)), Vector((0, 0, -1))); no = no if no.z > 0 else -no
    n = sum((vitre.matrix_world.to_3x3() @ p.normal * p.area for p in vitre.data.polygons if (vitre.matrix_world @ p.center - o).length < MI + DEMI), Vector()).normalized(); n = n if n.z > 0 else -n
    e = Vector((0, s, 0)); e = (e - n * n.dot(e)).normalized(); cote = n.cross(e).normalized(); cote = cote if cote.x < 0 else -cote
    def sur(p):
        """point de la vitre à l'aplomb de p ; None hors de la vitre"""
        h, m, _, _ = b.ray_cast(p + n * .4, -n); return None if h is None else (h, m if m.dot(n) > 0 else -m)
    def dir(a): return e * math.cos(a) + cote * math.sin(a)
    def attache(a):
        """attache du balai : sur la vitre, à MI de l'axe"""
        t = MI
        for _ in range(6):
            q = sur(o + dir(a) * t)
            if q is None: return None
            t += MI - (q[0] - o).length
        return q[0], q[1], o + dir(a) * t
    def bout(a, k, y=0.0): c = attache(a); d = dir(a + DEPORT); return c and sur(c[2] + d * DEMI * k + n.cross(d) * y)
    bon = [g / 2 for g in range(0, 340) if all(bout(math.radians(g / 2), k / 7, y) for k in range(-7, 8) for y in (-MARGE, MARGE))]
    assert bon and bon[-1] - bon[0] == (len(bon) - 1) / 2, ('balayage coupé', bon); bas, haut = bon[0], bon[-1]; print('BALAI angles', bas, haut)
    r = []
    for i in range(PAS + 1):
        a = math.radians(bas + (haut - bas) * i / PAS)
        c, nc, _ = attache(a); xb = (bout(a, 1)[0] - bout(a, -1)[0]).normalized(); zb = (nc - xb * xb.dot(nc)).normalized()   # balai : il bascule sur l'attache et suit la pente
        x = (c - o).normalized(); z = (no - x * x.dot(no)).normalized()            # bras : de l'axe à l'attache, à plat sur la tôle
        f = []
        for k in (-1, -.5, .5, 1): f.append((b.ray_cast(c + xb * DEMI * k + zb * .1, -zb)[0] - c).dot(zb))
        r.append((o, x, z, c + nc * 0.0005, xb, zb, f, no))
    return r

ECH = {'INT_VTH': .12, 'INT_CAOUTCHOUC': .5, 'INT_METAL': .25}   # taille des motifs (m)

def forme(fleche):
    """Bras et balai. Repère du bras : axe à l'origine, x vers l'attache ; repère du balai : attache à l'origine. z sort de la vitre, lèvre de caoutchouc à z = 0."""
    BRAS, BALAI = ({k: bmesh.new() for k in ECH} for _ in range(2)); P = BALAI; mi = MI; dz = lambda x: -fleche * (x / DEMI) ** 2
    def etire(m, prof, X, z=lambda x: 0.0, l=lambda x: 1.0, h=lambda x: 1.0, courbe=True):
        """profil (y, z) étiré le long de x ; z, l, h : montée, largeur et épaisseur selon x"""
        bm = P[m]; R = [[bm.verts.new((x, y * l(x), (dz(x) if courbe else 0) + z(x) + q * h(x))) for y, q in prof] for x in X]; n = len(prof)
        for a, b in zip(R, R[1:]):
            for k in range(n): bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
        bm.faces.new(R[0][::-1]); bm.faces.new(R[-1])
    def pas(a, b, n): return [a + (b - a) * i / n for i in range(n + 1)]
    def pave(l, h, c): return [(-l + c, 0), (l - c, 0), (l, c), (l, h - c), (l - c, h), (-l + c, h), (-l, h - c), (-l, c)]   # bande aux arêtes cassées
    def rond(m, c, r, h, n=16, axe='Z', r2=None):
        M = Matrix.Translation(c) @ (Matrix.Rotation(math.pi / 2, 4, 'X') if axe == 'Y' else Matrix.Rotation(math.pi / 2, 4, 'Y') if axe == 'X' else Matrix())
        bmesh.ops.create_cone(P[m], cap_ends=True, segments=n, radius1=r, radius2=r if r2 is None else r2, depth=h, matrix=M)
    def tuyau(m, L, r, n=6):
        bm = P[m]; R = []
        for i, p in enumerate(L):
            d = (L[min(i + 1, len(L) - 1)] - L[max(i - 1, 0)]).normalized(); x = Vector((0, 1, 0)); x = (x - d * x.dot(d)).normalized() if abs(d.y) < 0.95 else d.orthogonal().normalized(); y = d.cross(x)
            R.append([bm.verts.new(p + (x * math.cos(2 * math.pi * k / n) + y * math.sin(2 * math.pi * k / n)) * r) for k in range(n)])
        for a, b in zip(R, R[1:]):
            for k in range(n): bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
        bm.faces.new(R[0][::-1]); bm.faces.new(R[-1])
    # lame : lèvre fine, gorge, talon ; puis les deux lamelles d'acier qui la tiennent
    etire('INT_CAOUTCHOUC', [(-.0005, 0), (.0005, 0), (.0011, .0052), (.0032, .0066), (.0032, .0078), (.0012, .0084), (.0012, .0092), (.0036, .0098), (.0036, .0112), (-.0036, .0112), (-.0036, .0098), (-.0012, .0092), (-.0012, .0084), (-.0032, .0078), (-.0032, .0066), (-.0011, .0052)], pas(-DEMI, DEMI, 26))
    etire('INT_METAL', pave(.0041, .0011, .0003), pas(-DEMI - .002, DEMI + .002, 26), lambda x: .0112)
    for x in (-DEMI - .002, DEMI + .002): etire('INT_VTH', pave(.0050, .0070, .0012), [x - .004, x + .004], lambda q: .0070)
    # monture à palonniers : 8 griffes, 4 petits arceaux, 2 moyens, 1 grand
    g = [DEMI * (2 * k - 1) for k in (.035, .165, .295, .425, .575, .705, .835, .965)]
    def arceau(a, b, z0, z1, l, e, n=12):
        u = lambda x: (x - a) / (b - a); etire('INT_VTH', pave(l, e, e * .28), pas(a, b, n), lambda x: z0 + (z1 - z0) * (1 - (2 * u(x) - 1) ** 2) ** .8, lambda x: .72 + .28 * (1 - abs(2 * u(x) - 1)))
    for x in g: etire('INT_VTH', pave(.0054, .0046, .0010), [x - .0045, x + .0045], lambda q: .0100)
    m1 = [(g[k] + g[k + 1]) / 2 for k in (0, 2, 4, 6)]; m2 = [(m1[0] + m1[1]) / 2, (m1[2] + m1[3]) / 2]
    for k, c in zip((0, 2, 4, 6), m1): arceau(g[k] - .003, g[k + 1] + .003, .0140, .0180, .0046, .0022, 8); rond('INT_METAL', (c, 0, dz(c) + .0200), .0016, .0125, 10, 'Y')
    for c, a, b in ((m2[0], m1[0], m1[1]), (m2[1], m1[2], m1[3])): arceau(a - .005, b + .005, .0196, .0250, .0052, .0026, 12); rond('INT_METAL', (c, 0, dz(c) + .0272), .0018, .0145, 10, 'Y')
    arceau(m2[0] - .007, m2[1] + .007, .0268, .0345, .0062, .0032, 18)
    # attache du bras : chape et axe goupillé
    P = BRAS; zc = .0372; etire('INT_VTH', pave(.0088, .0105, .0015), [mi - .013, mi + .011], lambda q: .0318, courbe=False); rond('INT_METAL', (mi, 0, zc + .0005), .0026, .0215, 14, 'Y')
    for s in (1, -1): rond('INT_METAL', (mi, s * .0108, zc + .0005), .0042, .0012, 14, 'Y')
    # bras : tête forgée sur l'axe, charnière, poutre effilée
    rond('INT_VTH', (0, 0, .0205), .0165, .027, 28); rond('INT_VTH', (0, 0, .0355), .0165, .003, 28, r2=.0145); rond('INT_METAL', (0, 0, .0380), .0105, .0018, 24); rond('INT_METAL', (0, 0, .0422), .0082, .0068, 6); rond('INT_METAL', (0, 0, .0475), .0042, .0050, 14)
    etire('INT_VTH', pave(.0125, .0190, .0030), pas(.006, .058, 4), lambda x: .0130, lambda x: 1 - 3.0 * max(0, x - .010), courbe=False)
    rond('INT_METAL', (.052, 0, .0245), .0036, .0275, 16, 'Y')
    for s in (1, -1): rond('INT_METAL', (.052, s * .0138, .0245), .0062, .0014, 16, 'Y')
    haut = lambda x: .0175 + ((.0340 - .0175)) * min(1, max(0, (x - .046) / (mi - .046))) ** .85
    etire('INT_VTH', pave(.0105, .0110, .0024), pas(.044, mi - .006, 14), haut, lambda x: 1 - .42 * (x - .044) / (mi - .044), lambda x: 1 - .22 * (x - .044) / (mi - .044), courbe=False)
    # ressort de rappel sous le bras, avec ses crochets
    a, b = .066, .066 + (mi - .066) * .55; t = 15; N = t * 10
    tuyau('INT_METAL', [Vector((a + (b - a) * i / N, .0036 * math.cos(2 * math.pi * t * i / N), haut(a + (b - a) * i / N) - .0046 + .0036 * math.sin(2 * math.pi * t * i / N))) for i in range(N + 1)], .00075, 5)
    for x, y in ((a, a - .012), (b, b + .014)): tuyau('INT_METAL', [Vector((x, .0036, haut(x) - .0046)), Vector(((x + y) / 2, 0, haut(x) - .0040)), Vector((y, 0, haut(y) + .001))], .00085, 5)
    # tuyau du lave-glace, colliers et gicleur
    L = [Vector((.004, .0150, .012)), Vector((.018, .0165, .020))] + [Vector((x, .0125 - .0045 * (x - .05) / (mi - .05), haut(x) + .0075)) for x in pas(.040, mi - .022, 10)]
    tuyau('INT_CAOUTCHOUC', L, .0021, 8)
    for k in (.30, .62, .92): x = .05 + (mi - .072) * k; etire('INT_METAL', pave(.0118 - .0035 * k, .0128, .0020), [x - .0022, x + .0022], lambda q: haut(q) - .0008, courbe=False)
    rond('INT_METAL', (mi - .018, .0085, haut(mi - .02) + .0070), .0030, .010, 12, 'X')
    return BRAS, BALAI

def socle():
    """embase fixe autour de l'axe : platine, bossage, joint et vis"""
    P = {k: bmesh.new() for k in ECH}
    def rond(m, c, r, h, n, r2=None): bmesh.ops.create_cone(P[m], cap_ends=True, segments=n, radius1=r, radius2=r if r2 is None else r2, depth=h, matrix=Matrix.Translation(c))
    rond('INT_CAOUTCHOUC', (0, 0, .0005), .0325, .0025, 36); rond('INT_VTH', (0, 0, .0030), .0305, .0030, 36, .0290); rond('INT_VTH', (0, 0, .0062), .0215, .0045, 32, .0185)
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2; c = (.0250 * math.cos(a), .0250 * math.sin(a), .0050); rond('INT_METAL', c, .0030, .0016, 14); rond('INT_VTH', (c[0], c[1], .0059), .0012, .0004, 6)
    return P

def maillage(nom, P):
    me = bpy.data.meshes.new(nom); bm = bmesh.new(); uv = bm.loops.layers.uv.new('Float2')
    for i, (m, t) in enumerate(P.items()):
        me.materials.append(bpy.data.materials.get(m) or bpy.data.materials['INT_VTH']); bmesh.ops.recalc_face_normals(t, faces=t.faces); cp = {v: bm.verts.new(v.co) for v in t.verts}
        for f in t.faces:
            g = bm.faces.new([cp[v] for v in f.verts]); g.material_index = i; g.smooth = True; n = f.normal; a = max(range(3), key=lambda k: abs(n[k]))
            for l in g.loops: c = l.vert.co; l[uv].uv = [q / ECH[m] for q in ((c.y, c.z) if a == 0 else (c.x, c.z) if a == 1 else (c.x, c.y))]
        t.free()
    bm.normal_update()
    for e in bm.edges: e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(3) < math.radians(38)
    bm.to_mesh(me); bm.free(); return me

def monter(col, args, parent=None):
    """args : (gauche, droite). Renvoie les balais et leurs embases."""
    r = []
    for c, s, arg in (('G', 1, args[0]), ('D', -1, args[1])):
        P = poses(bpy.data.objects['PAREBRISE_' + c], s)
        fl = -sum(p[6][0] + p[6][3] for p in P) / len(P) / 2; bras, balai = forme(fl); O = []
        for nom, pieces in (('ESSUIE_', bras), ('ESSUIE_BALAI_', balai)):
            o = bpy.data.objects.new(nom + c, maillage(nom + c, pieces)); col.objects.link(o); O.append(o)
            o.parent = O[0] if len(O) > 1 else parent; o.matrix_parent_inverse = Matrix.Identity(4)
            o.rotation_mode = 'QUATERNION'; o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{nom}{c}')
        avant = [None, None]; ecart = 0; base = lambda p, x, z: Matrix.Translation(p) @ Matrix((x, z.cross(x), z)).transposed().to_4x4()
        for i, (org, x, z, att, xb, zb, g, _) in enumerate(P):
            A = base(org, x, z)
            for j, (o, M) in enumerate(zip(O, (A, A.inverted() @ base(att, xb, zb)))):
                q = M.to_quaternion()
                if avant[j] and avant[j].dot(q) < 0: q.negate()
                avant[j] = q; o.location = M.translation; o.rotation_quaternion = q
                for v in ('rotation_quaternion',) + (('location',) if j else ()): o.keyframe_insert(v, frame=100 + 100 * i / PAS)
            ecart = max(ecart, max(abs(v + fl * k) for v, k in zip(g, (1, .25, .25, 1))))
        for o in O:
            for f in o.animation_data.action.fcurves:
                for k in f.keyframe_points: k.interpolation = 'LINEAR'
        print('NORMALES bras, balai (degres)', [round(math.degrees(p[2].angle(p[5]))) for p in P[::4]]); print('ESSUIE', c, 'arg', arg, 'pivot', [round(v, 3) for v in P[0][0]], 'courbure mm', round(fl * 1000, 1), 'ecart maxi a la vitre mm', round(ecart * 1000, 1), 'faces', [len(o.data.polygons) for o in O])
        r += O
        k = bpy.data.objects.new('ESSUIE_SOCLE_' + c, maillage('ESSUIE_SOCLE_' + c, socle())); col.objects.link(k); org, x, z = P[0][0], P[0][1], P[0][7]; x = (x - z * z.dot(x)).normalized()
        if parent: k.parent = parent; k.matrix_parent_inverse = Matrix.Identity(4)
        k.matrix_basis = Matrix.Translation(org - z * .001) @ Matrix((x, z.cross(x), z)).transposed().to_4x4(); r.append(k)
    return r
