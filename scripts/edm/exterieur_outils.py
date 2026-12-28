"""Outils des détails extérieurs (exterieur_train.py, exterieur_volets.py, exterieur_saumon.py) : pièces mécaniques en maillage, pose des trains sans toucher aux animations, vérins animés.
Tout se construit en repère du .blend, train sorti, puis se rattache à la pièce mobile qui le porte."""
import bpy, bmesh, math, os, re
from mathutils import Vector, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
V = Vector
RACINE = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
# mètres couverts par une image, relevés sur les pièces d'origine
TAILLE = {'GE_TRAIN': .63, 'GE_BLANC': .63, 'GE_METAL_BRUT': .53, 'GE_CHROME': .30, 'GE_FLEXIBLE': .30, 'GE_NOIR': .52, 'GE_JAUNE': .15, 'GE_ROUGE': .15, 'GE_TITANE': .56, 'GE_JANTE': .73, 'GE_PUITS': 1.0, 'GE_REFLECTEUR': .10, 'GE_VERRE_PHARE': .07, 'GE_FEU_ROUGE': .04, 'GE_FEU_VERT': .04, 'GE_ECLAT': .04}
# planche des étiquettes (exterieur_plaques.py) : x0, y0, x1, y1 en pixels sur 2048 x 1024
ZONES = {'NO_STEP': (0, 0, 512, 192), 'ATTENTION': (512, 0, 1024, 192), 'JAUNE': (1024, 0, 1536, 192), 'PETITE': (1536, 0, 2048, 192), 'FICHE': (0, 192, 512, 832), 'SCHEMA': (512, 192, 1024, 832), 'ALU': (1024, 192, 1536, 512), 'BLANCHE': (1536, 192, 2048, 512), 'GONFLAGE': (1024, 512, 1536, 832), 'DANGER': (1536, 512, 2048, 832), 'BAGUE': (0, 832, 1024, 928), 'NOIRE': (1024, 832, 2048, 928), 'FLECHES': (0, 928, 2048, 1024)}
NOMS_ZONES = list(ZONES)

def materiau(nom):
    m = bpy.data.materials.get(nom)
    if m: return m
    m = bpy.data.materials.new(nom); m.use_nodes = True; t = m.node_tree; p = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED')
    def img(genre):
        n = t.nodes.new('ShaderNodeTexImage'); f = os.path.join(RACINE, 'textures', 'finales', f'{nom}_{genre}.png'); x = f'{nom}_{genre}.png'
        n.image = bpy.data.images.get(x) or (bpy.data.images.load(f) if os.path.exists(f) else bpy.data.images.new(x, 4, 4)); n.image.name = x
        if genre != 'col': n.image.colorspace_settings.name = 'Non-Color'
        return n
    c, r, k = img('col'), img('roughmet'), img('nrm'); t.links.new(c.outputs[0], p.inputs['Base Color']); s = t.nodes.new('ShaderNodeSeparateColor'); t.links.new(r.outputs[0], s.inputs[0]); t.links.new(s.outputs[1], p.inputs['Roughness']); t.links.new(s.outputs[2], p.inputs['Metallic'])
    q = t.nodes.new('ShaderNodeNormalMap'); t.links.new(k.outputs[0], q.inputs['Color']); t.links.new(q.outputs[0], p.inputs['Normal']); return m

def courbe(P, pas=.012):
    """courbe douce passant par les points"""
    P = [V(p) for p in P]; Q = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]; r = [P[0]]
    for a, b, c, d in zip(Q, Q[1:], Q[2:], Q[3:]):
        n = max(2, min(12, round((c - b).length / pas)))
        for i in range(1, n + 1):
            t = i / n; r.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    g = [r[0]]                                                # un point tous les 11 degrés de virage suffit
    for i in range(1, len(r) - 1):
        if (r[i + 1] - r[i]).angle(r[i] - g[-1], 0) > .19 or i == 1 or i == len(r) - 2: g.append(r[i])
    return g + [r[-1]]
def base(d, haut=None):
    """repère dont Z suit d ; X vers haut si donné"""
    d = V(d).normalized(); x = V(haut) if haut is not None else d.orthogonal(); x = x - d * x.dot(d)
    if x.length < 1e-6: x = d.orthogonal()
    x.normalize(); return Matrix((x, d.cross(x), d)).transposed()
def lieu(p, d, haut=None): return Matrix.Translation(V(p)) @ base(d, haut).to_4x4()
def arbre(noms, mondes=None):
    co, f = [], []
    for n in noms:
        o = bpy.data.objects[n]; M = mondes[n] if mondes else o.matrix_world; d = len(co); co += [M @ v.co for v in o.data.vertices]; f += [tuple(d + i for i in p.vertices) for p in o.data.polygons]
    return BVHTree.FromPolygons(co, f)

class Piece:
    """pièce mécanique : plusieurs matières, une seule couche d'image"""
    def __init__(s): s.b = bmesh.new(); s.l = s.b.loops.layers.uv.new('Float2'); s.z = s.b.faces.layers.int.new('zone'); s.m = []
    def mat(s, nom):
        if nom not in s.m: s.m.append(nom)
        return s.m.index(nom)
    def face(s, P, mat, U=None, zone=0):
        try: f = s.b.faces.new(P)
        except ValueError: return
        f.material_index = s.mat(mat); f[s.z] = zone; f.smooth = True
        if U is None:
            f.normal_update(); k = max(range(3), key=lambda i: abs(f.normal[i])); c = [i for i in range(3) if i != k]; t = TAILLE.get(mat, .5); U = [(q.vert.co[c[0]] / t, q.vert.co[c[1]] / t) for q in f.loops]
        for q, u in zip(f.loops, U): q[s.l].uv = u
        return f
    def coller(s, b, M, mat):
        """ajoute un maillage fermé, faces remises vers l'extérieur"""
        bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); cp = {v: s.b.verts.new(M @ v.co) for v in b.verts}; flip = M.to_3x3().determinant() < 0
        for f in b.faces: P = [cp[v] for v in f.verts]; s.face(P[::-1] if flip else P, mat)
        b.free()
    def tube(s, L, r, mat, n=8, bouts=(True, True)):
        L = [V(p) for p in L]; t = TAILLE.get(mat, .5); lg = [0]; x = None; R = []
        for a, c in zip(L, L[1:]): lg.append(lg[-1] + (c - a).length)
        for i, p in enumerate(L):
            d = (L[min(i + 1, len(L) - 1)] - L[max(i - 1, 0)]).normalized(); x = d.orthogonal() if x is None else x - d * x.dot(d); x.normalize(); y = d.cross(x); q = r[i] if isinstance(r, (list, tuple)) else r
            R.append([s.b.verts.new(p + (x * math.cos(2 * math.pi * k / n) + y * math.sin(2 * math.pi * k / n)) * q) for k in range(n)])
        c = max(.5, round(2 * math.pi * (max(r) if isinstance(r, (list, tuple)) else r) / t * 2) / 2)
        for i in range(len(L) - 1):
            for k in range(n): j = (k + 1) % n; s.face((R[i][k], R[i][j], R[i + 1][j], R[i + 1][k]), mat, [(lg[i] / t, k / n * c), (lg[i] / t, (k + 1) / n * c), (lg[i + 1] / t, (k + 1) / n * c), (lg[i + 1] / t, k / n * c)])
        if bouts[0]: s.face(R[0][::-1], mat)
        if bouts[1]: s.face(R[-1], mat)
    def tour(s, p, d, profil, mat, n=20, a0=0., fond=True):
        """pièce tournée autour de d ; profil : (avance, rayon), rayon 0 = pointe"""
        M = lieu(p, d); t = TAILLE.get(mat, .5); R = []; lg = 0; av = None; rm = max(r for _, r in profil); c = max(1, round(2 * math.pi * rm / t)) if rm * 6 > t / 2 else .5
        for h, r in profil:
            if av: lg += math.hypot(h - av[0], r - av[1])
            av = (h, r); R.append((lg / t, [s.b.verts.new(M @ V((r * math.cos(a0 + 2 * math.pi * k / n), r * math.sin(a0 + 2 * math.pi * k / n), h))) for k in range(n)] if r > 1e-6 else [s.b.verts.new(M @ V((0, 0, h)))]))
        for (u0, A), (u1, B) in zip(R, R[1:]):
            for k in range(n):
                j = (k + 1) % n; w0, w1 = k / n * c, (k + 1) / n * c
                if len(A) == 1: s.face((A[0], B[j], B[k]), mat, [(u0, w0), (u1, w1), (u1, w0)])
                elif len(B) == 1: s.face((A[k], A[j], B[0]), mat, [(u0, w0), (u0, w1), (u1, w0)])
                else: s.face((A[k], A[j], B[j], B[k]), mat, [(u0, w0), (u0, w1), (u1, w1), (u1, w0)])
        if fond and len(R[0][1]) > 1: s.face(R[0][1][::-1], mat)
        if len(R[-1][1]) > 1: s.face(R[-1][1], mat)
    def cyl(s, a, b, r, mat, n=16, c=.002):
        a, b = V(a), V(b); h = (b - a).length; c = min(c, h / 3, r / 3); s.tour(a, b - a, [(0, r - c), (c, r), (h - c, r), (h, r - c)], mat, n)
    def anneau(s, p, d, r0, r1, h, mat, n=20, c=.0015):
        """bague creuse"""
        s_ = [(0, r0), (0, r1 - c), (c, r1), (h - c, r1), (h, r1 - c), (h, r0), (0, r0)]; M = lieu(p, d); t = TAILLE.get(mat, .5); R = [[s.b.verts.new(M @ V((r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n), z))) for k in range(n)] for z, r in s_[:-1]]
        for i in range(len(R)):
            A, B = R[i], R[(i + 1) % len(R)]
            for k in range(n): j = (k + 1) % n; s.face((A[k], A[j], B[j], B[k]), mat, [(k * .1, i * .02), (k * .1 + .1, i * .02), (k * .1 + .1, i * .02 + .02), (k * .1, i * .02 + .02)])
    def boite(s, M, dim, mat, arete=.002, seg=1):
        b = bmesh.new(); bmesh.ops.create_cube(b, size=1, matrix=Matrix.Diagonal((*dim, 1)))
        if arete: bmesh.ops.bevel(b, geom=list(b.edges), offset=min(arete, min(dim) / 3), segments=seg, profile=.5, affect='EDGES')
        s.coller(b, M, mat)
    def plaque(s, contour, ep, M, mat, trous=(), arete=0.):
        """tôle découpée dans le plan XY de M, épaisseur ep centrée ; trous : contours intérieurs"""
        b = bmesh.new(); E = []
        for c in [contour] + list(trous):
            q = [b.verts.new((x, y, -ep / 2)) for x, y in c]; E += [b.edges.new((q[i], q[(i + 1) % len(q)])) for i in range(len(q))]
        F = [f for f in bmesh.ops.triangle_fill(b, use_beauty=True, use_dissolve=False, edges=E)['geom'] if isinstance(f, bmesh.types.BMFace)]
        def dedans(p, c):
            r = False
            for (x0, y0), (x1, y1) in zip(c, c[1:] + c[:1]):
                if (y0 > p.y) != (y1 > p.y) and p.x < (x1 - x0) * (p.y - y0) / (y1 - y0) + x0: r = not r
            return r
        bmesh.ops.delete(b, geom=[f for f in F if any(dedans(f.calc_center_median(), list(c)) for c in trous) or not dedans(f.calc_center_median(), list(contour))], context='FACES_ONLY')
        r = bmesh.ops.extrude_face_region(b, geom=b.faces[:]); bmesh.ops.translate(b, verts=[v for v in r['geom'] if isinstance(v, bmesh.types.BMVert)], vec=(0, 0, ep))
        if arete: bmesh.ops.bevel(b, geom=[e for e in b.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > 1.0 and abs(e.verts[0].co.z - e.verts[1].co.z) < 1e-6], offset=arete, segments=1, affect='EDGES')
        s.coller(b, M, mat)
    # ---- quincaillerie
    def boulon(s, p, d, t=.008, mat='GE_METAL_BRUT', rondelle=True, h=None):
        """tête à six pans de rayon t sur sa rondelle"""
        p, d = V(p), V(d).normalized(); h = h or t * .8; e = t * .22 if rondelle else 0
        if rondelle: s.tour(p - d * .001, d, [(0, t * 1.45), (e + .001, t * 1.45)], mat, 8, 0, False)
        s.tour(p + d * (e - .001), d, [(0, t), (h, t), (h + t * .16, t * .8)], mat, 6, .3, False)
    def ecrou(s, p, d, t=.010, mat='GE_METAL_BRUT', bout=True):
        """écrou, bout de filetage qui dépasse"""
        p, d = V(p), V(d).normalized(); s.tour(p - d * .001, d, [(0, t * 1.4), (t * .2, t * 1.4)], mat, 9, 0, False); s.tour(p + d * t * .15, d, [(0, t), (t * .9, t), (t * 1.05, t * .82)], mat, 6, .2, False)
        if bout: s.tour(p + d * t, d, [(0, t * .55), (t * .6, t * .55), (t * .75, t * .4)], mat, 6, 0, False)
    def ressort(s, a, b, R, r, tours, mat='GE_METAL_BRUT', n=5, pas=10):
        M = lieu(a, V(b) - V(a)); h = (V(b) - V(a)).length; m = round(tours * pas); s.tube([M @ V((R * math.cos(2 * math.pi * i / pas), R * math.sin(2 * math.pi * i / pas), h * i / m)) for i in range(m + 1)], r, mat, n)
    def raccord(s, p, d, r, mat='GE_METAL_BRUT', bague=None):
        """bout de durite serti : olive, écrou, bague de repérage"""
        p, d = V(p), V(d).normalized(); s.tour(p, d, [(0, r * .8), (.001, r * 1.05), (r * 2.2, r * 1.25), (r * 3.2, r * 1.25), (r * 3.6, r * 1.05)], mat, 8, 0, False); s.tour(p + d * r * .3, d, [(0, r * 1.62), (r * 1.5, r * 1.62)], mat, 6)
        if bague: s.tour(p + d * r * 4, d, [(0, r * 1.08), (.0005, r * 1.18), (r * 2.6, r * 1.18), (r * 2.7, r * 1.02)], bague, 8, 0, False)
    def durite(s, P, r=.006, mat='GE_FLEXIBLE', n=7, bouts=('GE_METAL_BRUT', 'GE_METAL_BRUT'), bague=None, pas=.014):
        L = courbe(P, pas); s.tube(L, r, mat, min(n, 5 if r < .0046 else 6 if r < .0063 else 7), (not bouts[0], not bouts[1]))
        if bouts[0]: s.raccord(L[0], L[1] - L[0], r, bouts[0], bague)
        if bouts[1]: s.raccord(L[-1], L[-2] - L[-1], r, bouts[1], bague)
        return L
    def collier(s, p, d, r, mat='GE_METAL_BRUT', large=.010, patte=None):
        """collier autour d'un tube ; patte : direction de sa vis"""
        p, d = V(p), V(d).normalized(); s.tour(p - d * large / 2, d, [(0, r + .0002), (.0004, r + .0018), (large - .0004, r + .0018), (large, r + .0002)], mat, 10)
        if patte is not None: k = V(patte) - d * V(patte).dot(d); k.normalize(); s.boite(lieu(p + k * (r + .006), d, k), (.012, .004, large), mat, .0008); s.boulon(p + k * (r + .008) + d.cross(k) * .002, d.cross(k), .0032, rondelle=False)
    def etiquette(s, arb, c, vers, haut, w, h, zone, n=5, m=3, e=.0012, long=.25):
        """étiquette drapée sur une forme : lancer de rayons vers le bas de -vers, écart e"""
        c, k = V(c), V(vers).normalized(); y = V(haut) - k * V(haut).dot(k); y.normalize(); x = y.cross(k); z = NOMS_ZONES.index(zone) + 1; x0, y0, x1, y1 = ZONES[zone]; G = []
        for i in range(n + 1):
            for j in range(m + 1):
                q = c + x * w * (i / n - .5) + y * h * (j / m - .5); a = arb.ray_cast(q + k * long, -k, 2 * long); G.append((q, a[0], a[1]))
        vus = [(q - a).dot(k) for q, a, _ in G if a]; assert vus, ('étiquette dans le vide', zone, c); moy = sorted(vus)[len(vus) // 2]
        P = [s.b.verts.new((a if a and abs((q - a).dot(k) - moy) < .03 else q - k * moy) + k * e) for q, a, _ in G]
        def U(i, j): return ((x0 + 3 + (x1 - x0 - 6) * i / n) / 2048, 1 - (y1 - 3 - (y1 - y0 - 6) * j / m) / 1024)
        for i in range(n):
            for j in range(m): I = ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)); s.face([P[a * (m + 1) + b] for a, b in I], 'GE_PLAQUES', [U(a, b) for a, b in I], z)
    def panneau(s, c, vers, haut, w, h, zone, ep=.0016):
        """plaque rigide, plane, avec quatre rivets"""
        c, k = V(c), V(vers).normalized(); y = V(haut) - k * V(haut).dot(k); y.normalize(); x = y.cross(k); s.boite(Matrix.Translation(c) @ Matrix((x, y, k)).transposed().to_4x4(), (w, h, ep), 'GE_METAL_BRUT', .0005)
        x0, y0, x1, y1 = ZONES[zone]; z = NOMS_ZONES.index(zone) + 1; Q = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        s.face([s.b.verts.new(c + x * (a * (w / 2 - .001)) + y * (b * (h / 2 - .001)) + k * (ep / 2 + .0004)) for a, b in Q], 'GE_PLAQUES', [((x0 + 3 if a < 0 else x1 - 3) / 2048, 1 - (y1 - 3 if b < 0 else y0 + 3) / 1024) for a, b in Q], z)
        for a, b in Q: s.tour(c + x * a * (w / 2 - .004) + y * b * (h / 2 - .004) + k * ep / 2, k, [(0, .0022), (.0009, .0016), (.0013, 0)], 'GE_METAL_BRUT', 6)
    def miroir(s):
        """copie de l'autre côté de l'avion (y -> -y), textes à l'endroit"""
        n = Piece(); n.b.free(); n.b = s.b.copy(); n.l = n.b.loops.layers.uv['Float2']; n.z = n.b.faces.layers.int['zone']; n.m = list(s.m)
        for v in n.b.verts: v.co.y *= -1
        bmesh.ops.reverse_faces(n.b, faces=n.b.faces[:])
        for f in n.b.faces:
            if f[n.z]: x0, _, x1, _ = ZONES[NOMS_ZONES[f[n.z] - 1]]
            for q in f.loops if f[n.z] else (): q[n.l].uv.x = (x0 + x1) / 2048 - q[n.l].uv.x
        return n
    def triangles(s): return sum(len(f.verts) - 2 for f in s.b.faces)
    def objet(s, nom, col, parent=None, monde=None, angle=38):
        """monde : place du parent au moment du dessin (train sorti)"""
        for e in s.b.edges: e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(3) < math.radians(angle)
        I = (monde if monde is not None else parent.matrix_world if parent else Matrix.Identity(4)).inverted(); s.b.transform(I)
        bmesh.ops.triangulate(s.b, faces=[f for f in s.b.faces if len(f.verts) > 4]); s.b.faces.layers.int.remove(s.z); me = bpy.data.meshes.new(nom); s.b.to_mesh(me); s.b.free()
        for m in s.m: me.materials.append(materiau(m))
        o = bpy.data.objects.new(nom, me); (col if not isinstance(col, str) else bpy.data.collections[col]).objects.link(o)
        if parent: o.parent = parent; o.matrix_parent_inverse = Matrix.Identity(4)
        return o

# ---------------------------------------------------------------- poses sans toucher à la scène
def pose(o, val):
    """place dans le monde de la pièce o quand chaque argument vaut val[arg] (0 si absent)"""
    a = o.animation_data.action if o.animation_data else None; loc, rot, ech = o.location.copy(), (o.rotation_quaternion.copy() if o.rotation_mode == 'QUATERNION' else o.rotation_euler.copy()), o.scale.copy()
    if a:
        m = re.match(r'(\d+)_', a.name); f = 100 + 100 * val.get(int(m.group(1)), 0)
        for c in a.fcurves:
            q = {'location': loc, 'scale': ech, 'rotation_quaternion': rot, 'rotation_euler': rot}.get(c.data_path)
            if q is not None: q[c.array_index] = c.evaluate(f)
    B = Matrix.LocRotScale(loc, rot.normalized() if isinstance(rot, Quaternion) else rot, ech)
    return pose(o.parent, val) @ o.matrix_parent_inverse @ B if o.parent else B

def animer(o, arg, cles):
    """cles : [(valeur 0 à 1, place dans le repère du parent)]"""
    o.rotation_mode = 'QUATERNION'; o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{o.name}'); avant = None
    for v, M in cles:
        l, q, _ = M.decompose()
        if avant and avant.dot(q) < 0: q.negate()
        avant = q.copy(); o.location, o.rotation_quaternion = l, q; o.keyframe_insert('location', frame=100 + 100 * v); o.keyframe_insert('rotation_quaternion', frame=100 + 100 * v)
    for c in o.animation_data.action.fcurves:
        for k in c.keyframe_points: k.interpolation = 'LINEAR'

# ---------------------------------------------------------------- retouche des pièces d'origine
def morceaux(o, M):
    """parties séparées d'une pièce : (faces, matière, boîte basse, boîte haute), places données par M"""
    me = o.data; cle = {}; pere = {}
    def r(a):
        while pere[a] != a: pere[a] = pere[pere[a]]; a = pere[a]
        return a
    ids = []
    for v in me.vertices: k = tuple(round(c, 5) for c in v.co); ids.append(cle.setdefault(k, len(cle)))
    for i in cle.values(): pere[i] = i
    for p in me.polygons:
        a = r(ids[p.vertices[0]])
        for v in p.vertices[1:]:
            b = r(ids[v])
            if b != a: pere[b] = a
    G = {}
    for p in me.polygons: G.setdefault(r(ids[p.vertices[0]]), []).append(p.index)
    for F in G.values():
        P = [M @ me.vertices[v].co for f in F for v in me.polygons[f].vertices]; yield F, me.materials[me.polygons[F[0]].material_index].name, V([min(p[i] for p in P) for i in range(3)]), V([max(p[i] for p in P) for i in range(3)])
def retoucher(o, M, choix):
    """choix(matière, bas, haut) -> None garde, '' retire, 'NOM' change de matière ; renvoie le nombre de parties touchées"""
    o.data = o.data.copy(); me = o.data; ote = []; n = 0
    for F, mat, a, b in list(morceaux(o, M)):
        c = choix(mat, a, b)
        if c is None: continue
        n += 1
        if c == '': ote += F; continue
        if c not in me.materials: me.materials.append(materiau(c))
        k = me.materials.find(c)
        for f in F: me.polygons[f].material_index = k
    if ote:
        b = bmesh.new(); b.from_mesh(me); b.faces.ensure_lookup_table(); bmesh.ops.delete(b, geom=[b.faces[f] for f in ote], context='FACES'); b.to_mesh(me); b.free()
    return n
