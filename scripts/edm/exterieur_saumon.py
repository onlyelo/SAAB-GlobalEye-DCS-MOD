"""Saumons d'aile : logement creusé dans le bord d'attaque de l'ailette, sous un verre qui suit la forme.
LOGEMENT_FEU_x : cadre, vis, fond sombre, feu de navigation dans sa douille (GE_FEU_ROUGE à gauche, GE_FEU_VERT à droite) et bac du feu à éclats ; LAMPE_ECLAT_x : son tube (GE_ECLAT) ; VERRE_FEU_x : le verre.
Les arguments des feux viennent des matières (190, 191, 204) : rien de nouveau. Les feux d'origine de la nacelle restent en place."""
import bpy, bmesh, math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
import exterieur_outils as X
from exterieur_outils import Piece, pose
V = Vector; O = bpy.data.objects
U_, F_ = V((-.8, .6, 0)), V((.6, .8, 0)); P0 = V((-5.22, 13.67, 0))          # le long du bord d'attaque, vers l'avant
S0, S1 = .050, .415; zc = lambda s: -.6655 + .130 * s; Z = V((0, 0, 1))
B, M, N, CH, RF, G_ = 'GE_BLANC', 'GE_METAL_BRUT', 'GE_NOIR', 'GE_CHROME', 'GE_REFLECTEUR', 'GE_VERRE_PHARE'
NB = 40

def contour(k=1., marge=0.):
    """goutte : effilée vers l'aile, ronde vers le bout ; k = échelle autour du centre, marge en mètres"""
    r = []; n2 = NB // 2
    for i in range(NB):
        a = 2 * math.pi * i / NB; c, d = math.cos(a), math.sin(a); v = (1 + c) / 2; g = v ** .62 if c < 0 else v ** .62; h = (abs(d) ** .80) * (.62 + .38 * v) * (.0225 if d > 0 else .050)
        s = S0 + (S1 - S0) * v; r.append(V((s, h if d > 0 else -h)))
    m = V((S0 + (S1 - S0) * .55, 0)); q = []
    for i, p in enumerate(r):
        t = (r[(i + 1) % NB] - r[i - 1]).normalized(); q.append(m + (p - m) * k + V((t.y, -t.x)) * marge)
    return q
def point(p, f): return P0 + U_ * p.x + Z * (zc(p.x) + p.y) + F_ * f

def construire():
    L = []; w = O['WINGLET_G']; T = X.arbre(['WINGLET_G'], {'WINGLET_G': pose(w, {})})
    def peau(p, dz=0.):
        """point de la peau d'origine vu de l'avant, soulevé de dz"""
        for e in (0, 1e-3, -1e-3, 3e-3):
            h = T.ray_cast(point(p, 1) + Z * e, -F_)
            if h[0]: return h[0] - Z * e + h[1] * dz
        raise ValueError(p)
    # ---- découpe
    dehors, dos = contour(), contour(.90); D0 = -.088
    def outil(sy):
        b = bmesh.new(); A = [b.verts.new(point(p, .10)) for p in dehors]; C = [b.verts.new(point(p, D0)) for p in dos]
        # cône : même contour au ras de la peau, un peu plus petit au fond
        for i in range(NB): j = (i + 1) % NB; b.faces.new((A[i], A[j], C[j], C[i]))
        b.faces.new(A[::-1]); b.faces.new(C)
        if sy < 0: [setattr(v, 'co', V((v.co.x, -v.co.y, v.co.z))) for v in b.verts]
        bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); me = bpy.data.meshes.new('_OUTIL'); b.to_mesh(me); b.free(); me.uv_layers.new(name='Float2'); me.materials.append(X.materiau(N)); o = O.new('_OUTIL', me); w.users_collection[0].objects.link(o); return o
    for c, sy in (('G', 1), ('D', -1)):
        o = O['WINGLET_' + c]; W = pose(o, {}); n0 = sum(len(p.vertices) - 2 for p in o.data.polygons); t = outil(sy); t.matrix_world = W; t.data.transform(W.inverted())
        md = o.modifiers.new('_COUPE', 'BOOLEAN'); md.operation = 'DIFFERENCE'; md.solver = 'EXACT'; md.object = t; md.material_mode = 'TRANSFER'; dg = bpy.context.evaluated_depsgraph_get(); dg.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.remove(md)
        b = bmesh.new(); b.from_mesh(me); k = {i for i, m in enumerate(me.materials) if m and m.name == N}; mort = [f for f in b.faces if f.material_index in k]
        if not mort: raise ValueError('logement non creusé dans ' + o.name)
        bmesh.ops.delete(b, geom=mort, context='FACES'); bmesh.ops.triangulate(b, faces=[f for f in b.faces if len(f.verts) > 4]); b.to_mesh(me); b.free()
        me.name = o.data.name; O_ = [m for m in o.data.materials]; me.materials.clear(); [me.materials.append(m) for m in O_]; o.data = me; O.remove(t); L.append((o.name, sum(len(p.vertices) - 2 for p in me.polygons) - n0))
    # ---- cadre, vis et joint
    q = Piece()
    def bande(R, mat):
        V_ = [[q.b.verts.new(p) for p in r] for r in R]
        for a, b in zip(V_, V_[1:]):
            for i in range(NB): j = (i + 1) % NB; q.face((a[i], b[i], b[j], a[j]), mat)
    ext, mil = contour(1, .0085), contour(1, .0005)
    bande([[peau(p, -.0010) for p in contour(1, .0095)], [peau(p, .0011) for p in ext], [peau(p, .0012) for p in mil], [peau(p, -.004) for p in mil]], B)
    bande([[peau(p, .0009) for p in contour(1, .0012)], [peau(p, .0014) for p in contour(1, -.0008)], [peau(p, .0004) for p in contour(1, -.0030)], [peau(p, -.006) for p in contour(1, -.0030)]], N)
    vis = contour(1, .0046)
    for i in range(0, NB, 2):
        p = peau(vis[i], .0011); n = (T.find_nearest(p)[1]); q.tour(p - n * .0003, n, [(0, .0024), (.0005, .0022)], M, 6, 0, False)
    # ---- logement : joues, fond, tablette
    fd = [point(p, D0) for p in dos]; av = [peau(p, -.0035) for p in contour(1, -.0002)]
    V_ = [[q.b.verts.new(p) for p in r] for r in (av, [a.lerp(b, .5) for a, b in zip(av, fd)], fd)]
    for a, b in zip(V_, V_[1:]):
        for i in range(NB): j = (i + 1) % NB; q.face((a[i], a[j], b[j], b[i]), N)
    q.face(V_[2], N)
    R = Matrix((U_, Z.cross(U_) * 1, Z)).transposed().to_4x4(); R = Matrix((U_, F_, U_.cross(F_))).transposed().to_4x4()      # X le long, Y vers l'avant
    def ici(s, dz, f): return point(V((s, dz)), f)
    def boite(s, dz, f, dim, mat, ar=.0015): q.boite(Matrix.Translation(ici(s, dz, f)) @ R, dim, mat, ar)
    # feu de navigation : platine, douille carrée, coupelle, ampoule colorée
    sn = .205; feu = 'GE_FEU_ROUGE'; fz = -.002
    boite(sn, fz, D0 + .008, (.066, .016, .052), M); boite(sn, fz, D0 + .026, (.050, .024, .046), N, .003); q.anneau(ici(sn, fz, D0 + .036), F_, .0165, .0215, .010, M, 22)
    q.tour(ici(sn, fz, D0 + .0385), F_, [(0, .0), (.0005, .007), (.0035, .013), (.007, .0166)], RF, 20, 0, False)
    q.tour(ici(sn, fz, D0 + .0395), F_, [(0, .0135), (.010, .0135), (.017, .0115), (.022, .0070), (.024, 0)], feu, 18, 0, False)
    for a, b in ((-1, -1), (1, -1), (-1, 1), (1, 1)): q.boulon(ici(sn + a * .0285, fz + b * .020, D0 + .0155), F_, .0026, M, False)
    # feu à éclats : bac réflecteur et tube à décharge
    se = .305; ez = -.001; boite(se, ez, D0 + .008, (.090, .016, .050), M); LX, LZ, PF = .036, .017, .020
    def coin(a, b, f): return q.b.verts.new(ici(se + a, ez + b, D0 + f))
    a_, b_, c_ = [[coin(x * k, z * k, f) for x, z in ((-LX, -LZ), (LX, -LZ), (LX, LZ), (-LX, LZ))] for k, f in ((.62, .018), (1, .018 + PF), (1.12, .018 + PF))]; d_ = [coin(x * 1.12, z * 1.12, .012) for x, z in ((-LX, -LZ), (LX, -LZ), (LX, LZ), (-LX, LZ))]
    for i in range(4): j = (i + 1) % 4; q.face((a_[i], a_[j], b_[j], b_[i]), RF); q.face((b_[i], b_[j], c_[j], c_[i]), M); q.face((c_[i], c_[j], d_[j], d_[i]), N)
    q.face(a_[::-1], RF)
    k = Piece(); k.tube([ici(se + x, ez, D0 + .029) for x in (-.027, .027)], .0052, 'GE_ECLAT', 10)      # à part : un seul argument de lumière par objet
    [q.cyl(ici(se + g * .025, ez, D0 + .029), ici(se + g * .0325, ez, D0 + .029), .0064, M, 10, .0008) for g in (1, -1)]
    # entre les deux : boîtier d'allumage, câbles
    boite(.254, -.020, D0 + .016, (.018, .030, .012), B); boite(.135, -.002, D0 + .010, (.050, .018, .030), N, .002); [q.boulon(ici(.135 + g * .019, -.002, D0 + .019), F_, .0026, M, False) for g in (1, -1)]
    q.durite([ici(.160, .004, D0 + .012), ici(.170, .010, D0 + .024), ici(.182, .004, D0 + .020)], .0022, N, 5); q.durite([ici(.232, -.012, D0 + .018), ici(.243, -.021, D0 + .030), ici(.252, -.020, D0 + .031)], .0022, 'GE_ROUGE', 5)
    # ---- verre : à fleur de peau
    v = Piece(); R_ = [contour(1, -.0020)] + [[V((S0 + (S1 - S0) * .55, 0)).lerp(p, k) for p in contour(1, -.0020)] for k in (.86, .66, .42, .18)]
    H = [[v.b.verts.new(peau(p, .0004)) for p in r] for r in R_]; m = v.b.verts.new(peau(V((S0 + (S1 - S0) * .55, 0)), .0004)); t_ = .4; uv = lambda x: (V((x.co - P0)).dot(U_) / t_, x.co.z / t_)
    for a, b in zip(H, H[1:]):
        for i in range(NB): j = (i + 1) % NB; v.face((a[i], b[i], b[j], a[j]), G_, [uv(x) for x in (a[i], b[i], b[j], a[j])])
    for i in range(NB): j = (i + 1) % NB; v.face((H[-1][i], m, H[-1][j]), G_, [uv(x) for x in (H[-1][i], m, H[-1][j])])
    for p in (q, v, k):
        for f in p.b.faces: f.normal_update()
    for f in v.b.faces[:]:
        if f.normal.dot(F_) < 0: f.normal_flip()
    for c, (a, b, e) in (('D', (q.miroir(), v.miroir(), k.miroir())), ('G', (q, v, k))):
        if c == 'D': a.m = ['GE_FEU_VERT' if x == feu else x for x in a.m]
        for n, p in ((f'LOGEMENT_FEU_{c}', a), (f'LAMPE_ECLAT_{c}', e), (f'VERRE_FEU_{c}', b)): L.append((n, p.triangles())); p.objet(n, w.users_collection[0])
    return L
