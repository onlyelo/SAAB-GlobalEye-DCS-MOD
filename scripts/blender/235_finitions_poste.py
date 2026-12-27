"""Finitions du poste : volants gainés de cuir cousu, sièges à coussins piqués et passepoil, porte et cloison du poste refaites.
Relançable : part toujours de la sauvegarde *_avant_finitions.blend et écrit le fichier normal. Blender 4.5, deux fois :
  blender.exe -b blender/globaleye_avant_finitions.blend --python scripts/blender/235_finitions_poste.py      ; pareil avec globaleye_edm_avant_finitions.blend"""
import bpy, bmesh, math, os
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
D = bpy.data; O = D.objects; S = D.scenes['Scene']; bpy.context.window.scene = S
SRC = bpy.path.abspath(D.filepath); assert '_avant_finitions' in SRC, SRC
EDM = 'edm' in os.path.basename(SRC); FIN = os.path.normpath(os.path.join(os.path.dirname(SRC), '..', 'textures', 'finales'))
if EDM: S.frame_set(100)
bpy.context.view_layer.update()
ECH = {'INT_CUIR': .25, 'INT_CUIR_PERFORE': .25, 'INT_CUIR_CLAIR': .25, 'INT_FIL': .006, 'INT_CAOUTCHOUC': .5, 'INT_NOIR': .5, 'INT_METAL': .25, 'INT_ALU': .25, 'INT_PAROI_POSTE': .4, 'INT_BOUTON': .04, 'INT_PANNEAU': .2, 'INT_VTH': .12, 'INT_VTH_ANO': .12, 'INT_PLASTIQUE': .12}

# ------------------------------------------------------------ matières neuves : copie du cuir avec d'autres images
for n, modele in (('INT_CUIR_PERFORE', 'INT_CUIR'), ('INT_FIL', 'INT_CUIR'), ('INT_CAOUTCHOUC', 'INT_CUIR'), ('INT_VTH', 'INT_CUIR'), ('INT_VTH_ANO', 'INT_CUIR'), ('INT_VERRE_VTH', 'INT_VERRE')):
    m = D.materials.get(n) or D.materials[modele].copy(); m.name = n; m.use_fake_user = True
    for t in m.node_tree.nodes:
        if t.type != 'TEX_IMAGE' or not t.image: continue
        a = t.image; nom = a.name.replace(modele, n); web = nom.startswith('web_') or '.webp' in nom
        f = os.path.join(FIN, 'web', nom.replace('web_', '')) if web else os.path.join(FIN, nom)
        b = D.images.load(f) if os.path.exists(f) else D.images.new(nom, 8, 8); b.name = nom; b.colorspace_settings.name = a.colorspace_settings.name; t.image = b
        if not os.path.exists(f): print('IMAGE ABSENTE', f)

# ------------------------------------------------------------ outils
class Piece:
    """Travaille dans le repère monde sur le maillage d'un objet, puis le remet à sa place."""
    def __init__(s, nom):
        s.o = O[nom]
        if s.o.data.users > 1: s.o.data = s.o.data.copy()
        s.M = s.o.matrix_world.copy(); s.bm = bmesh.new(); s.bm.from_mesh(s.o.data); s.bm.transform(s.M); s.uv = s.bm.loops.layers.uv.verify(); s.tag = s.bm.faces.layers.int.new('tag')
        s.noms = [x.material.name for x in s.o.material_slots]
    def mat(s, n):
        if n not in s.noms: s.o.data.materials.append(D.materials[n]); s.noms.append(n)
        return s.noms.index(n)
    def iles(s, m=None, mini=1):
        s.bm.faces.index_update(); vu, r = set(), []
        for f in s.bm.faces:
            if f in vu: continue
            p, i = [f], []; vu.add(f)
            while p:
                g = p.pop(); i.append(g)
                for v in g.verts:
                    for h in v.link_faces:
                        if h not in vu: vu.add(h); p.append(h)
            if len(i) >= mini and (m is None or s.noms[max(set(g.material_index for g in i), key=[g.material_index for g in i].count)] == m): r.append(i)
        return r
    def oter(s, faces): bmesh.ops.delete(s.bm, geom=list({v for f in faces for v in f.verts}), context='VERTS')
    def boite_uv(s, faces, m):
        k = ECH[m]
        for f in faces:
            n = f.normal; a = max(range(3), key=lambda i: abs(n[i]))
            for l in f.loops:
                c = l.vert.co; l[s.uv].uv = ((c.y, c.z) if a == 0 else (-c.x, c.z) if a == 1 else (-c.x, c.y)); l[s.uv].uv /= k
    def poser(s, t, m, uv=None):
        """ajoute le bmesh t ; uv : couche déjà remplie dans t (sinon projection par faces)"""
        i = s.mat(m); bmesh.ops.recalc_face_normals(t, faces=t.faces); t.normal_update()
        cp = {}; neuf = []
        for v in t.verts: cp[v] = s.bm.verts.new(v.co)
        for f in t.faces:
            g = s.bm.faces.new([cp[v] for v in f.verts]); g.material_index = i; g.smooth = True; neuf.append(g)
            if uv:
                for a, b in zip(f.loops, g.loops): b[s.uv].uv = a[uv].uv
        for g in neuf: g.normal_update()
        if not uv: s.boite_uv(neuf, m)
        t.free(); return neuf
    def finir(s, angle=38):
        for e in s.bm.edges: e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(3) < math.radians(angle)
        s.bm.faces.layers.int.remove(s.tag); s.bm.transform(s.M.inverted()); s.bm.to_mesh(s.o.data); s.bm.free(); s.o.data.update(); print('PIECE', s.o.name, len(s.o.data.polygons))

def boite(c, d, b=.002, seg=2, rot=None):
    t = bmesh.new(); bmesh.ops.create_cube(t, size=1); bmesh.ops.scale(t, vec=d, verts=t.verts)
    if b: bmesh.ops.bevel(t, geom=t.edges[:], offset=b, segments=seg, affect='EDGES', profile=.5)
    t.transform(Matrix.Translation(c) @ (rot or Matrix())); return t
def cyl(c, ax, r, h, n=20, b=.0006, r2=None):
    t = bmesh.new(); bmesh.ops.create_cone(t, cap_ends=True, segments=n, radius1=r, radius2=r if r2 is None else r2, depth=h)
    if b: bmesh.ops.bevel(t, geom=[e for e in t.edges if len(e.link_faces) == 2 and any(len(f.verts) > 4 for f in e.link_faces)], offset=b, segments=2, affect='EDGES', profile=.5)
    t.transform(Matrix.Translation(c) @ Vector(ax).to_track_quat('Z', 'Y').to_matrix().to_4x4()); return t
def anneaux(R, ferme=False, uvs=None, bouts=True):
    """surface tendue entre des anneaux de points ; uvs[i][j] avec une colonne de plus pour la couture d'image"""
    t = bmesh.new(); u = t.loops.layers.uv.new('Float2'); V = [[t.verts.new(p) for p in r] for r in R]; n = len(R[0]); m = len(R)
    for i in range(m if ferme else m - 1):
        for j in range(n):
            q = ((i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)); f = t.faces.new([V[a % m][b % n] for a, b in q])
            if uvs:
                for l, (a, b) in zip(f.loops, q): l[u].uv = uvs(a, b)
    if bouts and not ferme:
        for r, i in ((V[0], 0), (V[-1], m - 1)):
            f = t.faces.new(r)
            for l in f.loops: l[u].uv = (l.vert.co.y * 4, l.vert.co.z * 4)
    return t, u
def tube(P, r, n=8, ferme=False, ech=.25, bouts=True):
    """tuyau de rayon r le long des points P"""
    R = []; L = [0]; m = len(P); ref = None
    for i, p in enumerate(P):
        d = (P[(i + 1) % m] - P[i - 1]) if ferme else (P[min(i + 1, m - 1)] - P[max(i - 1, 0)]); d.normalize()
        if ref is None: ref = d.orthogonal()
        x = (ref - d * ref.dot(d)).normalized(); ref = x; y = d.cross(x); q = r(i / (m - 1)) if callable(r) else r
        R.append([p + (x * math.cos(2 * math.pi * j / n) + y * math.sin(2 * math.pi * j / n)) * q for j in range(n)])
        L.append(L[-1] + (P[(i + 1) % m] - p).length)
    q = r(0.5) if callable(r) else r
    return anneaux(R, ferme, lambda a, b: (L[a] / ech, b / n * max(1, round(2 * math.pi * q / ech)) if ech < .02 else b / n * 2 * math.pi * q / ech), bouts)
def points(P, pas, ferme=False):
    """rééchantillonne une ligne à pas constant : [(point, direction)]"""
    Q = list(P) + ([P[0]] if ferme else []); L = [0]
    for a, b in zip(Q, Q[1:]): L.append(L[-1] + (b - a).length)
    n = max(1, round(L[-1] / pas)); r = []; k = 0
    for i in range(n if ferme else n + 1):
        s = L[-1] * i / n
        while k < len(L) - 2 and L[k + 1] < s: k += 1
        t = (s - L[k]) / max(1e-9, L[k + 1] - L[k]); r.append((Q[k].lerp(Q[k + 1], t), (Q[k + 1] - Q[k]).normalized()))
    return r
def fil(p, a, b, n, r=.00042, arc=.0007, fin=True):
    """un point de couture de a vers b, bombé selon n, les deux bouts plongés dans le cuir"""
    P = [a.lerp(b, t) + n * h for t, h in (((0, -.0006), (.14, arc * .55), (.5, arc), (.86, arc * .55), (1, -.0006)) if fin else ((0, -.0004), (.5, arc * .8), (1, -.0004)))]
    t, u = tube(P, r, 5 if fin else 3, ech=.006, bouts=False); p.poser(t, 'INT_FIL', u)
def piqure(p, P, bvh, ferme=False, pas=.0052, lg=.0036, r=.00042, ecart=0, haut=.0002, fin=False):
    """couture droite posée sur la surface bvh, le long de P décalée de « ecart » sur le côté"""
    for c, d in points(P, pas, ferme):
        q, n, _, _ = bvh.find_nearest(c)
        if q is None: continue
        if ecart: q, n, _, _ = bvh.find_nearest(c + d.cross(n).normalized() * ecart)
        d = (d - n * d.dot(n)).normalized(); fil(p, q - d * lg / 2 + n * haut, q + d * lg / 2 + n * haut, n, r, fin=fin)
def arbre(faces):
    V = {}; T = []
    for f in faces:
        for v in f.verts: V.setdefault(v, len(V))
        T.append([V[v] for v in f.verts])
    f = next(iter(faces)); b = BVHTree.FromPolygons([v.co.copy() for v in V], T); return b

# ------------------------------------------------------------ volants
def volant(nom, s):
    p = Piece(nom); y = s * .53; hx, hz = 11.60, .02
    tetes = p.iles('INT_NOIR', 200); tetes = [i for i in tetes if len(i) == 294]; assert len(tetes) == 2, [len(i) for i in tetes]
    bras = [i for i in p.iles('INT_BOUTON', 900)]; assert len(bras) == 2
    p.oter([f for i in bras for f in i])
    cu = p.mat('INT_CUIR')
    for q in (1, -1):
        C = [Vector(v) for v in ((hx, y + q * .022, hz - .002), (hx, y + q * .034, hz - .006), (hx, y + q * .075, hz - .022), (hx - .002, y + q * .118, hz - .020), (hx - .006, y + q * .143, hz + .018), (hx - .010, y + q * .146, hz + .066), (hx - .012, y + q * .134, hz + .108), (hx - .010, y + q * .114, hz + .134))]
        ry = [.0165, .0170, .0175, .0178, .0165, .0165, .0172, .0140]; N = 14; L = []
        for i in range(len(C) - 1):
            a, b, c, e = C[max(0, i - 1)], C[i], C[i + 1], C[min(len(C) - 1, i + 2)]
            for k in range(N + (i == len(C) - 2)):
                t = k / N; L.append((.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3), ry[i] + (ry[i + 1] - ry[i]) * t))
        lon = [0]
        for a, b in zip(L, L[1:]): lon.append(lon[-1] + (b[0] - a[0]).length)
        dedans = Vector((hx - .06, y + q * .045, hz + .085)); g0 = 11      # début de la gaine : après le moyeu
        rep = []
        for i, (c, r) in enumerate(L):
            d = (L[min(i + 1, len(L) - 1)][0] - L[max(i - 1, 0)][0]).normalized(); n = dedans - c; n = (n - d * n.dot(d)).normalized(); rep.append((c, d, n, d.cross(n), r))
        def rayon(i, ang):
            r = rep[i][4]; n, m = rep[i][2], rep[i][3]; v = n * math.cos(ang) + m * math.sin(ang)
            u = lon[i]; doigts = 1 + .035 * math.sin((u - .13) / .021 * math.pi * .95) * (marche(.13, .15, u) - marche(.215, .235, u)) * max(0, v.x)   # creux des doigts, côté tableau de bord
            return r * (1 + .15 * abs(v.x)) * doigts
        def marche(a, b, x): x = min(1, max(0, (x - a) / (b - a))); return x * x * (3 - 2 * x)
        # âme : court tronçon nu en plastique, puis bague
        t, u = anneaux([[rep[i][0] + (rep[i][2] * math.cos(a) + rep[i][3] * math.sin(a)) * rayon(i, a) * .94 for a in [2 * math.pi * j / 24 for j in range(24)]] for i in range(0, g0 + 2)], uvs=lambda a, b: (lon[a] / .5, b / 24 * .22)); p.poser(t, 'INT_NOIR', u)
        for i, lg in ((g0, .0032),):
            c, d, n, m, r = rep[i]; prof = ((-lg, .985), (-lg, 1.055), (-lg * .6, 1.085), (lg * .6, 1.085), (lg, 1.055), (lg, .985))
            t, u = anneaux([[c + d * dz + (n * math.cos(a) + m * math.sin(a)) * rayon(i, a) * k for a in [2 * math.pi * j / 32 for j in range(32)]] for dz, k in prof], uvs=lambda a, b: (b / 32 * .4, a * .01), bouts=False); p.poser(t, 'INT_METAL', u)
        # gaine de cuir : bords relevés le long de la couture, sillon au milieu
        ec = [0, .0006, .0013, .0022, .0034, .0050, .0072]; rl = [-.0015, -.0009, .0002, .0006, .0004, .0001, 0]
        def angles(r):
            a = [e / r for e in ec]; f = a[-1]; reste = [f + (2 * math.pi - 2 * f) * k / 20 for k in range(1, 20)]
            return a + reste + [2 * math.pi - v for v in a[:0:-1]], rl + [0] * 19 + rl[:0:-1]
        R = []; larg = []
        for i in range(g0, len(L) - 4):
            c, d, n, m, r = rep[i]; A, H = angles(r); bout = min(1, (i - g0) / 1.5 + .3, (len(L) - 5 - i) / 1.5 + .3)
            R.append([c + (n * math.cos(a) + m * math.sin(a)) * (rayon(i, a) + .0009 * bout + h * bout) for a, h in zip(A, H)]); larg.append([a * r for a in A] + [2 * math.pi * r])
        t, u = anneaux(R, uvs=lambda a, b: (lon[g0 + a] / .25, larg[a][b] / .25), bouts=True); neuf = p.poser(t, 'INT_CUIR', u)
        # couture croisée (façon volant) : un brin sur deux dans chaque sens
        ligne = [(rep[i][0], i) for i in range(g0 + 1, len(L) - 5)]; pas = .0042; u0 = lon[g0 + 1] + .002; k = 0
        def sur(sv, e):
            i = max(j for j in range(len(lon) - 1) if lon[j] <= sv); t = (sv - lon[i]) / (lon[i + 1] - lon[i]); a, b = rep[i], rep[min(i + 1, len(rep) - 1)]
            c = a[0].lerp(b[0], t); n = a[2].lerp(b[2], t).normalized(); m = a[3].lerp(b[3], t).normalized(); r = a[4] + (b[4] - a[4]) * t; an = e / r; v = n * math.cos(an) + m * math.sin(an)
            return c + v * (rayon(i, an) + .0013), v
        while u0 + k * pas + pas < lon[len(L) - 5] - .002:
            z = u0 + k * pas; a, na = sur(z, -.0027); b, nb = sur(z + pas * .62, .0027); fil(p, a, b, (na + nb).normalized(), .00048, .0008)
            a, na = sur(z + pas * .62, .0027); b, nb = sur(z + pas, -.0027); fil(p, a, b, (na + nb).normalized(), .00042, .0002); k += 1
        print('VOLANT', nom, q, 'points', k * 2)
    # poignées hautes : cuir, avec un passepoil et une piqûre de chaque côté sur le tour
    for i in p.iles('INT_NOIR', 200):
        if len(i) != 294: continue
        for f in i: f.material_index = cu
        r = bmesh.ops.subdivide_edges(p.bm, edges=list({e for f in i for e in f.edges}), cuts=1, use_grid_fill=True, smooth=1.0)
        i = next(j for j in p.iles('INT_CUIR', 800) if any(f.is_valid and f in j for f in i)); p.boite_uv(i, 'INT_CUIR')
        X = [v.co for f in i for v in f.verts]; c = Vector([(min(k[a] for k in X) + max(k[a] for k in X)) / 2 for a in range(3)]); b = arbre(i); xm = c.x + .006; T = []
        for k in range(72):
            a = 2 * math.pi * k / 72; v = Vector((0, math.cos(a), math.sin(a))); h, n, _, _ = b.ray_cast(Vector((xm, c.y, c.z)) + v * .2, -v)
            if h: T.append(h + v * .0002)
        t, u = tube(T, .0013, 7, True); p.poser(t, 'INT_CUIR', u)
        for e in (.0038, -.0038): piqure(p, T, b, True, .0046, .0032, .0004, e, fin=True)
    platines(p, nom); p.finir()

def platines(p, nom):
    """petites platines arrondies autour des deux boutons de chaque poignée, encastrées dans le cuir (à la place des plaques carrées posées dessus)"""
    p.oter([f for i in p.iles('INT_PANNEAU') if len(i) == 54 for f in i]); vis = [i for i in p.iles() if len(i) < 80 and max(v.co.x for g in i for v in g.verts) < 11.5630]; print('VIS OTEES', len(vis)); p.oter([f for i in vis for f in i])
    for noms, rb in ((('_TRIM', '_PA_COUPURE'), .0083), (('_SYNC', '_ALTERNAT'), .0066)):
        C = []
        for n in noms:
            o = O[nom + n]; X = [o.matrix_world @ v.co for v in o.data.vertices]; C.append(Vector((0, *[(min(q[a] for q in X) + max(q[a] for q in X)) / 2 for a in (1, 2)])))
        # boutons et bagues remis à la verticale, au milieu de la tête de la poignée
        X = [v.co for f in min((i for i in p.iles('INT_CUIR', 800) if len(i) < 8000), key=lambda i: (sum((v.co.yz.to_3d() for f in i for v in f.verts), Vector()) / sum(len(f.verts) for f in i) - (C[0] + C[1]).yz.to_3d() / 2).length) for v in f.verts]
        # milieu de la tête, à peine plus près du moyeu et plus haut : c'est ainsi qu'elle paraît centrée depuis l'œil du pilote
        m = Vector((0, *[(min(q[k] for q in X) + max(q[k] for q in X)) / 2 for k in (1, 2)])); y0 = .53 if m.y > 0 else -.53; m += Vector((0, -.0025 if m.y > y0 else .0025, .0020)); ec = (C[1] - C[0]).length; bagues = [i for i in p.iles('INT_METAL') if len(i) == 140]
        for k, n in enumerate(noms):
            v = m + Vector((0, 0, ec * (k - .5))) - C[k]; o = O[nom + n]; P3 = o.parent.matrix_world.to_3x3().inverted(); o.matrix_parent_inverse = Matrix.Translation(P3 @ v) @ o.matrix_parent_inverse
            i = min(bagues, key=lambda i: (sum((q.co.yz.to_3d() for f in i for q in f.verts), Vector()) / sum(len(f.verts) for f in i) - C[k].yz.to_3d()).length)
            for q in {q for f in i for q in f.verts}: q.co += v
            C[k] = C[k] + v
        a, b = C; d = (b - a).normalized(); a, b = a - d * .0042, b + d * .0042; g = d.cross(Vector((1, 0, 0))); r = rb + .0036; xt = 11.5614; n = 18
        cuir = min((i for i in p.iles('INT_CUIR', 800)), key=lambda i: (Vector((0, *(sum((v.co for f in i for v in f.verts), Vector()) / sum(len(f.verts) for f in i)).yz)) - (a + b) / 2).length)
        def dist(q): q = Vector((0, q.y, q.z)); t = min(1, max(0, (q - a).dot(b - a) / (b - a).length_squared)); return (q - a.lerp(b, t)).length - r
        prs = [e for e in {e for f in cuir for e in f.edges} if all(v.co.x < 11.578 and dist(v.co) < .009 for v in e.verts)]
        pos = [v.co.copy() for f in cuir for v in f.verts][:3]; bmesh.ops.subdivide_edges(p.bm, edges=prs, cuts=2, use_grid_fill=True, smooth=1.0)
        cuir = next(i for i in p.iles('INT_CUIR', 800) if any((v.co - pos[0]).length < 1e-6 for f in i for v in f.verts)); V = {v for f in cuir for v in f.verts}
        for v in V:                       # le cuir plonge sous la platine, avec un bord souple de 5 mm
            if v.co.x < 11.578:
                s = dist(v.co)
                if s < .005: k = min(1, max(0, (.005 - s) / .0045)); v.co.x = max(v.co.x, xt - .0012 + .0034 * k * k * (3 - 2 * k))
        for f in cuir: f.normal_update()
        p.boite_uv(cuir, 'INT_CUIR'); bv = arbre(cuir)
        def tour(e, x):
            L = []
            for c, s0 in ((b, 0), (a, math.pi)):
                for k in range(n + 1):
                    w = s0 + math.pi * k / n - math.pi / 2; q = c + (d * math.cos(w) + g * math.sin(w)) * (r + e); L.append(Vector((x, q.y, q.z)))
            return L
        bas = []
        for q in tour(0, 0): h = bv.ray_cast(Vector((11.5, q.y, q.z)), Vector((1, 0, 0)))[0]; bas.append(Vector(((h.x if h else xt + .002) + .0012, q.y, q.z)))
        t, u = anneaux([bas, tour(0, xt + .0009), tour(-.0003, xt + .0003), tour(-.0009, xt), tour(-.0017, xt), tour(-.0019, xt + .0003), tour(-.0023, xt + .0003), tour(-.0025, xt)], uvs=lambda i, j: (i * .004, j * .01)); p.poser(t, 'INT_PLASTIQUE')
        for c, s in ((a, -1), (b, 1)):     # vis à tête creuse aux deux bouts
            q = c + d * s * (r - .0056); t = cyl((xt - .0002, q.y, q.z), (-1, 0, 0), .0017, .0008, 18, .0002); p.poser(t, 'INT_METAL'); t = cyl((xt - .00065, q.y, q.z), (-1, 0, 0), .0008, .0002, 6, 0); p.poser(t, 'INT_NOIR')
        print('PLATINE', nom, noms, round(2 * r * 1000, 1), 'x', round(((b - a).length + 2 * r) * 1000, 1), 'mm')

# ------------------------------------------------------------ viseur tête haute : peinture mate unie, articulations anodisées, verre net
def viseur(cote):
    for nom in ('PROJECTEUR_VISEUR', 'CK_VISEUR_BRAS'):
        p = Piece(nom + cote)
        for i in p.iles():
            X = [v.co for f in i for v in f.verts]; grand = max(max(q[a] for q in X) - min(q[a] for q in X) for a in range(3)) > .05
            for m, faces in ((m, [f for f in i if p.noms[f.material_index] == m]) for m in ('INT_NOIR', 'INT_PLASTIQUE', 'INT_PANNEAU')):
                if not faces: continue
                c = 'INT_VTH' if grand and m != 'INT_PANNEAU' else 'INT_VTH_ANO'; k = p.mat(c)
                for f in faces: f.material_index = k
                p.boite_uv(faces, c)
        if nom == 'CK_VISEUR_BRAS':
            bras = max(p.iles('INT_VTH', 300), key=len); X = [v.co.copy() for v in {v for f in bras for v in f.verts}]
            for s in (1, -1):              # embout arrondi au bout libre de la barre (le bout haut)
                y = max(q.y * s for q in X); L = [q for q in X if q.y * s > y - .0012]; c = sum(L, Vector()) / len(L)
                if c.z < .668: continue
                r = max(math.hypot(q.x - c.x, q.z - c.z) for q in L)
                Y = [(-.0060, 1.0), (-.0060, 1.03), (-.0054, 1.06), (.0006, 1.06), (.0022, 1.00), (.0034, .86), (.0042, .62), (.0045, .30)]
                bv = arbre(bras); R0 = max((h - k).length for w in range(12) for k in [Vector((c.x, s * (y - .0075), c.z))] for h in [bv.ray_cast(k, Vector((math.cos(w * math.pi / 6), 0, math.sin(w * math.pi / 6))))[0]] if h)
                t, u = anneaux([[Vector((c.x + math.cos(w) * R0 * k, c.y + s * dy, c.z + math.sin(w) * R0 * k)) for w in [2 * math.pi * j / 40 for j in range(40)]] for dy, k in Y]); p.poser(t, 'INT_VTH_ANO'); print('EMBOUT', nom + cote, [round(v, 3) for v in c], round(R0, 4))
            # plaque du bras : repères gravés
            for i in p.iles('INT_VTH_ANO', 60):
                X = [v.co for f in i for v in f.verts]
                if len(i) != 73 or min(q.z for q in X) < .73: continue
                f = max((f for f in i if f.normal.x < -.5), key=lambda f: f.calc_area()); n = f.normal.copy(); c = f.calc_center_median(); h = Vector((0, 0, 1)); h = (h - n * h.dot(n)).normalized(); dr = h.cross(n).normalized()
                for txt, taille, dz in (('HUD 2' if cote else 'HUD 1', .0062, .0075), ('28 V DC  45 W', .0026, -.0005), ('DO NOT TOUCH', .0026, -.0062), ('GLASS', .0026, -.0098)):
                    cu = D.curves.new('T', 'FONT'); cu.body = txt; cu.size = taille; cu.align_x = 'CENTER'; cu.resolution_u = 3; ob = O.new('T', cu); S.collection.objects.link(ob); bpy.context.view_layer.update()
                    me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get())); t = bmesh.new(); t.from_mesh(me); O.remove(ob); D.meshes.remove(me)
                    t.transform(Matrix.Translation(c + n * .0002 + h * dz) @ Matrix((dr, h, n)).transposed().to_4x4()); neuf = p.poser(t, 'INT_PAROI_POSTE')
                    for g in neuf:
                        g.normal_update()
                        if g.normal.dot(n) < 0: g.normal_flip()
                print('PLAQUE', nom + cote, [round(v, 3) for v in c])
        p.finir()

# ------------------------------------------------------------ sièges : boudins piqués
def coussin(p, faces, axe, n, normale, m='INT_CUIR_PERFORE', prof=.0065, larg=.011, coupes=2, pas=.0062):
    """affine le coussin, creuse n sillons perpendiculaires à « axe », puis pique de part et d'autre ; normale : côté visible"""
    X = [v.co.copy() for f in faces for v in f.verts]; axe, normale = axe.normalized(), normale.normalized(); cote = normale.cross(axe).normalized()
    lo, hi = min(x.dot(axe) for x in X), max(x.dot(axe) for x in X); l0, l1 = min(x.dot(cote) for x in X), max(x.dot(cote) for x in X); nm = (min(x.dot(normale) for x in X) + max(x.dot(normale) for x in X)) / 2
    for f in p.bm.faces: f[p.tag] = 0
    for f in faces: f[p.tag] = 1
    bmesh.ops.subdivide_edges(p.bm, edges=list({e for f in faces for e in f.edges}), cuts=coupes, use_grid_fill=True, smooth=1.0)
    faces = [f for f in p.bm.faces if f[p.tag] == 1]; p.bm.normal_update()
    lignes = [lo + (hi - lo) * (k + 1) / (n + 1) for k in range(n)]; mi = p.mat(m)
    for f in faces: f.material_index = mi
    p.boite_uv(faces, m)
    for v in {v for f in faces for v in f.verts}:
        d = min(abs(v.co.dot(axe) - z) for z in lignes); h = max(0, v.normal.dot(normale)) ** .5; v.co -= normale * h * prof * math.exp(-(d / larg) ** 2); v.co += normale * h * .0022 * (1 - math.exp(-(d / .03) ** 2))
    p.bm.normal_update(); b = arbre(faces)
    for z in lignes:
        L = []
        for k in range(41):
            q = axe * z + cote * (l0 + (l1 - l0) * (.06 + .88 * k / 40)); h, nn, _, _ = b.ray_cast(q + normale * (nm + .5), -normale)
            if h and nn.dot(normale) > .45: L.append(h)
        if len(L) < 3: continue
        t, u = tube([a - normale * .0006 for a in L], .0011, 6); p.poser(t, 'INT_CUIR', u)
        for e in (.0042, -.0042): piqure(p, L, b, False, pas, pas * .71, .00055, e)
    return faces, b
def passepoil(p, faces, coupe_n, coupe_d, r=.0022, pique=(.007,), centre=None, pas=.0062):
    """jonc de cuir là où le plan coupe la pièce, avec une piqûre à côté"""
    n = coupe_n.normalized(); b = arbre(faces); X = [v.co for f in faces for v in f.verts]; c = centre or sum(X, Vector()) / len(X); c = c - n * (c.dot(n) - coupe_d); x = n.orthogonal().normalized(); y = n.cross(x); L = []
    for k in range(120):
        a = 2 * math.pi * k / 120; v = x * math.cos(a) + y * math.sin(a); h, nn, _, _ = b.ray_cast(c + v * .8, -v)
        if h: L.append(h + v * r * .25)
    if len(L) < 100: print('PASSEPOIL INCOMPLET', p.o.name, len(L)); return
    t, u = tube(L, r, 6, True); p.poser(t, 'INT_CUIR', u)
    for e in pique: piqure(p, L, b, True, pas, pas * .71, .00055, e)
def bornes(i):
    X = [v.co for f in i for v in f.verts]; return [min(x[k] for x in X) for k in range(3)], [max(x[k] for x in X) for k in range(3)]

def siege(nom):
    p = Piece(nom); R = Matrix.Rotation(math.radians(-13), 3, 'Y'); av, haut = R @ Vector((1, 0, 0)), R @ Vector((0, 0, 1)); R5 = Matrix.Rotation(math.radians(-5), 3, 'Y')
    for f in p.bm.faces:                              # plus de moquette sur un siège
        if p.noms[f.material_index] == 'INT_MOQUETTE':
            for l in f.loops: l[p.uv].uv *= 2
    ass = [i for i in p.iles('INT_MOQUETTE', 300) if bornes(i)[1][2] < 0]; dos = [i for i in p.iles('INT_MOQUETTE', 300) if bornes(i)[1][2] > .2]; assert len(ass) == len(dos) == 1
    coussin(p, ass[0], R5 @ Vector((1, 0, 0)), 4, R5 @ Vector((0, 0, 1)))
    dos = [i for i in p.iles('INT_MOQUETTE', 300) if bornes(i)[1][2] > .2]; coussin(p, dos[0], haut, 6, av)
    for i in p.iles('INT_CUIR', 300):
        lo, hi = bornes(i); d = [b - a for a, b in zip(lo, hi)]; mil = Vector([(a + b) / 2 for a, b in zip(lo, hi)])
        if len(i) == 1624: passepoil(p, i, R5 @ Vector((0, 0, 1)), (mil - Vector((0, 0, .012))).dot(R5 @ Vector((0, 0, 1))))               # tour de l'assise
        elif len(i) == 674: passepoil(p, i, av, (mil + av * .012).dot(av), pique=(.007, -.007))                                          # tour du dossier et de l'appuie-tête
        elif len(i) == 362: passepoil(p, i, Vector((0, 1, 0)), mil.y + (.012 if mil.y > sum(bornes(sum(p.iles('INT_CUIR_PERFORE', 300), []))[k][1] for k in (0, 1)) / 2 else -.012))
        elif len(i) == 756: passepoil(p, i, Vector((0, 1, 0)), mil.y)
    p.finir()

def fauteuil(nom):
    p = Piece(nom); L = p.iles('INT_CUIR', 400); T = sorted(L, key=len)
    ass = [i for i in L if len(i) == 1200]; ass = max(ass, key=lambda i: bornes(i)[1][2]); lo, hi = bornes(ass)
    dossiers = [i for i in L if len(i) == 530 and bornes(i)[0][2] < 0]; dossiers.sort(key=lambda i: bornes(i)[1][2] - bornes(i)[0][2]); d = dossiers[0]; dl, dh = bornes(d)
    s = 1 if (lo[1] + hi[1]) > (dl[1] + dh[1]) else -1;                                                   # regard vers +y ou -y
    # le dossier est penché : direction tirée de ses extrémités
    X = [v.co for f in d for v in f.verts]; h = [x for x in X if x.z > dh[2] - .04]; b = [x for x in X if x.z < dl[2] + .04]; haut = (sum(h, Vector()) / len(h) - sum(b, Vector()) / len(b)); haut.x = 0; haut.normalize(); av = Vector((0, haut.z, -haut.y)) * s
    coussin(p, ass, Vector((0, 1, 0)), 3, Vector((0, 0, 1)), coupes=1, pas=.0110)
    d = min((i for i in p.iles('INT_CUIR', 400) if len(i) == 530 and bornes(i)[0][2] < 0), key=lambda i: bornes(i)[1][2] - bornes(i)[0][2]); coussin(p, d, haut, 4, av, coupes=1, pas=.0110)
    for i in p.iles('INT_CUIR', 400):
        lo, hi = bornes(i); mil = Vector([(a + b) / 2 for a, b in zip(lo, hi)])
        if len(i) == 1200: passepoil(p, i, Vector((0, 0, 1)), mil.z, pas=.0110)
        elif len(i) == 530: passepoil(p, i, av, (mil + av * .008).dot(av), pas=.0110)
    p.finir()

# ------------------------------------------------------------ porte et cloison derrière les pilotes
def vis(p, y, z, x, r=.0045):
    p.poser(cyl((x, y, z), (1, 0, 0), r, .003, 16, .0008), 'INT_METAL'); p.poser(boite((x + .0014, y, z), (.0006, r * 1.3, .0011), 0, rot=Matrix.Rotation(y * 40 + z * 9, 4, 'X')), 'INT_NOIR')
def panneau(p, y0, y1, z0, z1, x, ep=.010, m='INT_CUIR_CLAIR'):
    """panneau rembourré, gainé et piqué sur le tour"""
    t = boite((x + ep / 2, (y0 + y1) / 2, (z0 + z1) / 2), (ep, y1 - y0, z1 - z0), ep * .48, 4); f = p.poser(t, m); b = arbre(f); e = .016; c = .02
    P = []
    for cy, cz, a0 in ((y1 - e - c, z1 - e - c, 0), (y0 + e + c, z1 - e - c, 90), (y0 + e + c, z0 + e + c, 180), (y1 - e - c, z0 + e + c, 270)):
        for k in range(7): a = math.radians(a0 + 15 * k); P.append(Vector((x + ep, cy + c * math.cos(a), cz + c * math.sin(a))))
    piqure(p, P, b, True, .0070, .0050, .0006); piqure(p, P, b, True, .0070, .0050, .0006, .006)
def porte():
    for nom, x in (('PORTE_POSTE', 10.266), ('CLOISON_POSTE', 10.275)):
        p = Piece(nom); g = p.mat('INT_PAROI_POSTE'); pa = p.noms.index('INT_PAROI')
        for f in p.bm.faces:
            f.normal_update()
            if f.material_index == pa and f.normal.x > .2:
                f.material_index = g
        if nom == 'PORTE_POSTE':
            panneau(p, -.245, .245, -.02, .44, x); panneau(p, -.245, .245, .47, .955, x)                                           # deux panneaux gainés, la poignée entre les deux n'est pas couverte
            p.poser(boite((x + .0012, 0, -.785), (.0024, .53, .085), .001), 'INT_ALU')                                             # plaque de propreté
            for y in (-.25, -.085, .085, .25):
                for z in (-.755, -.815): vis(p, y, z, x + .0032, .0035)
            p.poser(boite((x + .006, .0, -.36), (.012, .50, .018), .004, 3), 'INT_PAROI_POSTE')
            for z in (-.60, .10, .80): p.poser(cyl((x + .006, .279, z), (0, 0, 1), .007, .085, 16, .001), 'INT_METAL')              # charnières
            p.poser(boite((x + .009, -.225, -.115), (.018, .062, .105), .004, 3), 'INT_NOIR'); p.poser(cyl((x + .020, -.225, -.095), (1, 0, 0), .011, .006, 24, .001), 'INT_METAL')    # verrou
            p.poser(boite((x + .025, -.225, -.095), (.008, .005, .024), .0015), 'INT_METAL'); p.poser(boite((x + .0185, -.225, -.140), (.0012, .034, .012), .0004), 'INT_ALU')
            for sy, sz in ((1, 1), (-1, 1), (1, -1), (-1, -1)): vis(p, -.225 + sy * .025, -.115 + sz * .046, x + .0185, .0026)
        else:
            for a, b, z0, z1 in ((.322, .327, -.84, 1.0), (-.327, -.322, -.84, 1.0)): p.poser(boite((x + .003, (a + b) / 2, (z0 + z1) / 2), (.006, .008, z1 - z0), .002), 'INT_CAOUTCHOUC')
            for s in (1, -1):                                                                                                    # plinthe et lisse de protection
                p.poser(boite((x + .004, s * .62, -.79), (.008, .56, .11), .002), 'INT_ALU'); p.poser(boite((x + .006, s * .61, -.30), (.012, .54, .020), .005, 3), 'INT_PAROI_POSTE')
                for y in (.38, .62, .86): vis(p, s * y, -.79, x + .009, .004)
            for z in [-.62 + .20 * k for k in range(9)]:
                for y in (.30, -.30): vis(p, y, z, x + .011, .0036)
        p.boite_uv([f for f in p.bm.faces if f.material_index == g], 'INT_PAROI_POSTE'); p.finir(30)

volant('CK_VOLANT_G', 1); volant('CK_VOLANT_D', -1)
viseur(''); viseur('_D')
for n in ('SIEGE_PILOTE_G', 'SIEGE_PILOTE_D'): siege(n)
for k in range(1, 6): fauteuil(f'CB_FAUTEUIL_{k}')
porte()
if not EDM: pass
bpy.ops.wm.save_as_mainfile(filepath=SRC.replace('_avant_finitions', ''), copy=True); print('ECRIT', SRC.replace('_avant_finitions', ''))
