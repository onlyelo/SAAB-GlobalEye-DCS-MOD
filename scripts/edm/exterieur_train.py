"""Détails des trains : contrefiche avant ajourée et ressorts, vérins de direction, durites, plaques, phares ; au train principal, freins, tige et vérin de rentrée chromés, plaques, durites, biellette de trappe, boulons de jante.
Dessiné en repère du .blend, train sorti, amortisseurs détendus, roues droites."""
import bpy, math
from mathutils import Vector, Matrix
import exterieur_outils as X
from exterieur_outils import Piece, pose, lieu, arbre, retoucher
V = Vector; O = bpy.data.objects; SORTI = {0: 1, 3: 1, 5: 1}
B, T, M, C, N, F, J = 'GE_BLANC', 'GE_TRAIN', 'GE_METAL_BRUT', 'GE_CHROME', 'GE_NOIR', 'GE_FLEXIBLE', 'GE_JAUNE'
D = N        # durites hydrauliques : caoutchouc noir, comme sur les photos

def finir(p, nom, porteur, liste):
    o = O[porteur]; liste.append((nom, p.triangles())); return p.objet(nom, o.users_collection[0], o, pose(o, SORTI))
def deux(f):
    for s in (1, -1): f(s)

# ================================================================ train avant
def axe_av(z): return V((11.92 + (-1.4 - z) * .074, 0, z))
def avant(L):
    P = {n: pose(O[n], SORTI) for n in ('JAMBE_AV', 'CONTREFICHE_BAS_AV', 'CONTREFICHE_HAUT_AV', 'DIRECTION_AV', 'TIGE_AV', 'COMPAS_HAUT_AV', 'COMPAS_BAS_AV', 'BIELLE_TRAPPE_AV', 'TRAPPE_JAMBE_AV')}
    # la plaque à trous ronds, les cordons et les ressorts d'origine laissent la place aux pièces détaillées
    retoucher(O['CONTREFICHE_BAS_AV'], P['CONTREFICHE_BAS_AV'], lambda m, a, b: '' if m == N or m == M or (m == B and b.y - a.y > .12 and a.y < 0 < b.y) else None)
    def j(m, a, b):
        c = (a + b) / 2
        if m in ('GE_ROUGE',) and b.z - a.z < .05: return ''
        if m == T and max(b - a) < .06 and min(b - a) < 4e-3: return ''
        if m == N and abs(abs(c.y) - .0885) < .003 and b.z - a.z < .2: return ''
        if m == J: return ''
        if m == 'GE_ROUGE': return D
        if m == N and b.z - a.z > .3 and b.x < 11.9: return F
        if m == M and 12.0 < a.x and b.x < 12.04 and -1.75 < a.z and b.z < -1.6: return ''
        if m == T and 11.82 < c.x < 11.85 and -1.61 < a.z and b.z < -1.5 and abs(c.y) < .01: return ''
        if m == M and 11.82 < a.x and b.x < 11.835 and -1.6 < a.z and b.z < -1.51: return ''
    retoucher(O['JAMBE_AV'], P['JAMBE_AV'], j)
    # ---- contrefiche basse : A pied, B articulation, u le long, n vers l'avant et le bas
    A, Bh = V((11.998, 0, -1.774)), V((12.21, 0, -1.347)); u = (Bh - A).normalized(); y = V((0, 1, 0)); n = u.cross(y); n = n if n.x > 0 else -n; H = (Bh - A).length; q = Piece(); R = Matrix((u, y, u.cross(y))).transposed().to_4x4(); sg = 1 if u.cross(y).dot(n) > 0 else -1
    def pt(t, yy, k=0.): return A + u * t + y * yy + n * k
    def la(t): return .050 + .016 * t / H
    def dalle(contour, ep, k, trous=(), arete=.002, mat=B): q.plaque(contour, ep, Matrix.Translation(A + n * k) @ R, mat, trous, arete)
    t0, t1 = .055, .425; pas = [t0 + .014 + (t1 - t0 - .028) * i / 5 for i in range(6)]; tr = []
    for i, (a, b) in enumerate(zip(pas, pas[1:])):       # treillis : diagonales alternées, alvéoles à coins adoucis
        s = 1 if i % 2 else -1; w0, w1 = la(a) - .012, la(b) - .012; g = .0055
        for tri in (((a + g, -s * w0), (b - g, -s * w1), (b - g * 2.4, s * (w1 - .010))), ((a + g, s * w0), (b - g * 3.6, s * w1), (a + g, -s * (w0 - .012)))):
            c = [sum(p[k] for p in tri) / 3 for k in (0, 1)]; l = []
            for p0, p1, p2 in zip(tri[-1:] + tri[:-1], tri, tri[1:] + tri[:1]):
                for o in (p0, p2): f = min(.28, .009 / max(1e-3, math.dist(p1, o))); l.append((p1[0] + (o[0] - p1[0]) * f, p1[1] + (o[1] - p1[1]) * f))
            ar = sum(l[k][0] * l[(k + 1) % 6][1] - l[(k + 1) % 6][0] * l[k][1] for k in range(6)); tr.append(l if ar < 0 else l[::-1])
    dalle([(t0, -la(t0)), (t1, -la(t1)), (t1, la(t1)), (t0, la(t0))], .020, .002, tr, .0022)
    dalle([(t0 + .01, -la(t0) + .008), (t1 - .012, -la(t1) + .008), (t1 - .012, la(t1) - .008), (t0 + .01, la(t0) - .008)], .0025, -.007, [], 0)      # fond de tôle : on ne voit pas au travers, comme une pièce de fonderie
    for t, ep in ((t0 + .004, .034), (t1 - .004, .036)): q.boite(Matrix.Translation(pt(t, 0, 0)) @ R, (.016, la(t) * 2 - .004, ep), B, .003)
    def flanc(s):
        # longeron : semelles en relief, alvéoles, boulons
        for k in (-.0165, .0165):
            a, b = pt(.04, s * .064, k), pt(H - .045, s * .0775, k); x = (b - a).normalized(); q.boite(Matrix.Translation((a + b) / 2) @ X.base(x, n).to_4x4(), (.0055, .010, (b - a).length), B, .0015)
        for t in (.10, .19, .28, .37): q.boite(Matrix.Translation(pt(t, s * (.0635 + .0135 * t / H), 0)) @ R, (.007, .010, .030), B, .0015)
        for t in (.055, .145, .235, .325, .405): q.boulon(pt(t, s * (.0628 + .0145 * t / H), 0), y * s, .0062)
        # articulations : bagues, écrous, axe freiné
        q.anneau(A + y * s * .062, y * s, .014, .031, .006, M, 24); q.anneau(Bh + y * s * .0575, y * s, .012, .030, .006, M, 24)
        # ressort de verrouillage : il court derrière le longeron
        a, b = pt(.150, s * .048, -.034), pt(.350, s * .056, -.034); d = (b - a).normalized(); q.ressort(a + d * .022, b - d * .022, .0105, .0021, 15, M, 4, 9)
        for e, w in ((a, d), (b, -d)): q.tube([e + w * .024, e + w * .010], .0045, M, 7); q.anneau(e - y * .003, y, .0035, .0085, .006, M, 12); q.boite(Matrix.Translation(e + n * .013) @ R, (.013, .008, .026), B, .002); q.boulon(e + y * s * .003, y * s, .0050)
        q.cyl(a + d * .025, a + d * .060, .0066, M, 10)
        # tampons en caoutchouc de l'avant
        q.tour(pt(.105, s * .036, .010), n, [(0, .008), (.007, .008), (.0075, .0105), (.013, .0105), (.017, .006)], N, 12)
    deux(flanc)
    # petit vérin de verrouillage au dos de la contrefiche
    a, b = pt(.165, 0, -.030), pt(.385, 0, -.030); d = (b - a).normalized(); q.cyl(a, a + d * .118, .0165, B, 16, .003); q.cyl(a + d * .110, a + d * .126, .0185, M, 16); q.cyl(a + d * .120, b, .0072, C, 12); q.cyl(a - d * .004, a + d * .012, .0185, B, 16); q.cyl(b - y * .016, b + y * .016, .0105, M, 14); deux(lambda s: q.boite(Matrix.Translation(b + y * s * .013 + n * .012) @ R, (.022, .006, .034), B, .002)); q.boite(Matrix.Translation(a + d * .02 + n * .012) @ R, (.024, .030, .022), B, .003)
    q.durite([a + d * .02 - n * .015, a + d * .02 - n * .034, a + d * .055 - n * .042 + y * .02, a + d * .11 - n * .036 + y * .040], .0042, D, 6)
    for s in (1, -1): q.collier(a + d * (.045 + .035 * (s > 0)), d, .0165, M, .007)
    L_ = finir(q, 'CONTREFICHE_BAS_AV_DETAIL', 'CONTREFICHE_BAS_AV', L)
    # ---- articulation : écrous, capteur de verrouillage, fil en boucle
    q = Piece()
    def bout(s): e = Bh + y * s * .132 + V((0, 0, 0)); q.tour(Bh + y * s * .1235, y * s, [(0, .029), (.002, .031), (.004, .031), (.005, .027)], M, 24); q.ecrou(e, y * s, .0085)
    deux(bout)
    q.boite(Matrix.Translation(Bh + V((.034, .103, .034))) @ R, (.040, .016, .016), M, .002); q.tour(Bh + V((.028, .103, .050)), V((-.35, 0, 1)), [(0, .0065), (.014, .0065), (.016, .005), (.022, .005)], N, 10)
    c = Bh + V((.021, .103, .071)); q.durite([c, c + V((-.012, .004, .030)), c + V((-.05, .008, .036)), c + V((-.068, .006, .006)), c + V((-.045, .000, -.018)), c + V((-.020, -.002, -.010))], .0026, N, 5, (None, None))
    finir(q, 'CONTREFICHE_HAUT_AV_DETAIL', 'CONTREFICHE_HAUT_AV', L)
    # ---- jambe
    q = Piece(); ar = arbre(['JAMBE_AV'], P); d = (axe_av(-2.0) - axe_av(-1.5)).normalized()
    def cote(s):
        # plaque de l'amortisseur, sur le flanc
        q.panneau(V((11.9285, s * .0885, -1.527)), (0, s, 0), -d, .044, .112, 'FICHE' if s > 0 else 'SCHEMA')
        # vérin de direction : étiquette, brides boulonnées, purge, tête de tige
        c = V((12.137, s * .084, -2.064)); xa = V((1, 0, .075)).normalized(); q.etiquette(ar, c + V((0, s * .05, 0)), (0, s, .12), (0, 0, 1), .070, .027, 'NO_STEP', 4, 5)
        for x in (12.078, 12.197, 12.243):
            m = V((x, s * .084, -2.0655 + (x - 12.155) * .075)); q.anneau(m - xa * .004, xa, .036, .0445 if x < 12.2 else .0435, .008, M, 24)
            for k in range(8) if x > 12.2 else (): g = 2 * math.pi * (k + .5) / 8; q.boulon(m + V((0, math.cos(g), math.sin(g))) * .0428, V((0, math.cos(g), math.sin(g))), .0032, M, False)
        m = V((12.197, s * .084, -2.0625)); q.boite(Matrix.Translation(m + V((0, s * .046, 0))) @ X.base((0, s, 0), xa).to_4x4(), (.010, .020, .012), M, .001); q.boulon(m + V((0, s * .046, .010)), (0, 0, 1), .0042)
        # tirants des deux flasques : écrous
        for x in (12.0485, 12.1085): q.ecrou(V((x + (.0135 if 0 else 0), s * .105, -2.0025 if x > 12.09 else -2.004)), (0, 0, 1), .0075); q.ecrou(V((x, s * .105, -2.170 if x < 12.09 else -2.164)), (0, 0, -1), .0075)
        # tuyauterie du vérin : du bout avant au bloc hydraulique, le long du flanc
        a = V((12.262, s * .084, -2.006)); q.durite([a, a + V((.004, s * .004, .020)), a + V((-.03, s * .026, .024)), (12.170, s * .124, -1.996), (12.085, s * .1365, -1.990), (12.000, s * .128, -1.985), (11.925, s * .108, -1.972), (11.885, s * .096, -1.930), (11.874, s * .0965, -1.880)], .0062, D, 8, bague=J)
        q.durite([(12.147, s * .084, -2.017), (12.146, s * .092, -2.000), (12.118, s * .118, -1.9885), (12.05, s * .1255, -1.9765), (11.96, s * .1125, -1.963), (11.905, s * .100, -1.920), (11.890, s * .0965, -1.880)], .0052, D, 7, bague=J)
        for x, yy in ((12.10, .1335), (11.99, .1245)): q.boite(Matrix.Translation((x, s * yy, -1.9835)) @ X.base((1, 0, .06)).to_4x4(), (.026, .020, .009), M, .001); q.boulon((x, s * yy, -1.971), (0, 0, 1), .0040)
        # colliers et raccords des faisceaux du dos de jambe
        for z in (-1.50, -1.73, -1.80, -1.935): q.collier((11.835 + (-1.5 - z) * .083, s * .028, z), d, .0088, J if z in (-1.73,) else M, .013)
        # faisceau électrique : gaine fine et ses attaches, sur le flanc
        q.durite([(11.862, s * .070, -1.24), (11.868, s * .0825, -1.36), (11.872, s * .0925, -1.48), (11.880, s * .0925, -1.60), (11.893, s * .0915, -1.70), (11.912, s * .1005, -1.79), (11.915, s * .098, -1.84), (11.950, s * .090, -1.90), (12.000, s * .087, -1.938)], .0042, N, 6, (None, None))
        # câble du phare : boucle sous l'optique
        q.durite([(12.008, s * .0835, -1.9395), (11.990, s * .092, -1.945), (11.975, s * .104, -1.968), (11.995, s * .112, -1.990), (12.020, s * .100, -1.975)], .0036, N, 6, (None, None))
        # boulonnerie de la jambe
        for x, z in ((11.905, -1.62), (11.985, -1.625), (11.906, -1.715), (11.995, -1.715), (11.94, -1.845), (11.985, -1.845)):
            h = ar.ray_cast(V((x, s * .3, z)), V((0, -s, 0)), .4)
            if h[0]: q.boulon(h[0], h[1], .0056)
        q.ecrou(V((11.998, s * .1325, -1.770)), (0, s, 0), .0105); q.anneau(V((11.998, s * .118, -1.770)), (0, s, 0), .020, .0325, .0085, M, 24)
        # deux petits vérins verticaux derrière le collier (rappel de la direction)
        a = V((11.862, s * .058, -2.004)); q.cyl(a, a + V((-.004, 0, .062)), .0125, B, 14, .002); q.cyl(a + V((-.004, 0, .058)), a + V((-.005, 0, .072)), .0085, M, 6, .001); q.anneau(a + V((0, 0, .010)), (-.06, 0, 1), .011, .0145, .006, M, 14); q.durite([a + V((-.005, 0, .070)), a + V((-.010, 0, .10)), a + V((-.006, s * .012, .14)), a + V((-.012, s * .012, .20))], .0045, D, 6, bague=J)
    deux(cote)
    for s in (1, -1): q.boite(Matrix.Translation((11.882, s * .0935, -1.862)) @ X.base(d, (-1, 0, 0)).to_4x4(), (.036, .024, .034), N, .002); q.boulon((11.882, s * .1055, -1.862), (0, s, 0), .0055); q.boite(Matrix.Translation((11.992, s * .046, -1.590)) @ X.base(d, (-1, 0, 0)).to_4x4(), (.046, .026, .032), T, .003); q.boite(Matrix.Translation((11.968, s * .047, -1.332)), (.050, .030, .026), T, .003)
    # étiquettes : avertissement de face, gonflage au bas du fût, limite de remorquage derrière
    q.etiquette(ar, V((12.05, 0, -1.862)), (1, 0, 0), (0, 0, 1), .062, .024, 'ATTENTION', 8, 2); q.etiquette(ar, V((11.98, .08, -2.213)), (.35, 1, 0), (0, 0, 1), .034, .050, 'FICHE', 6, 4); q.etiquette(ar, V((11.98, -.08, -2.213)), (.35, -1, 0), (0, 0, 1), .034, .050, 'SCHEMA', 6, 4)
    # bloc hydraulique noir au dos : distributeur, bouchons blancs, connecteurs
    K = Matrix.Translation(V((11.806, 0, -1.565))) @ X.base(d, (-1, 0, 0)).to_4x4()
    q.boite(K, (.034, .096, .112), N, .004, 2); q.boite(K @ Matrix.Translation((.021, 0, -.012)), (.012, .072, .060), M, .002); q.boite(K @ Matrix.Translation((-.019, 0, 0)), (.008, .030, .12), M, .001)
    q.panneau(K @ V((.0285, 0, -.012)), K.to_3x3() @ V((1, 0, 0)), -d, .062, .046, 'NOIRE')
    for yy in (-.034, 0, .034): q.cyl(K @ V((.004, yy, .054)), K @ V((.004, yy, .078)), .0095, M, 6, .001); q.cyl(K @ V((.004, yy, -.054)), K @ V((.004, yy, -.072)), .0095, M if yy else J, 12, .001)
    for yy in (-.034, .034):
        s = 1 if yy > 0 else -1; q.durite([K @ V((.004, yy, .076)), K @ V((.002, yy, .13)), (11.836, yy + s * .012, -1.74), (11.842, yy + s * .016, -1.79)], .0055, D, 7, bague=J); q.durite([K @ V((.004, yy, -.070)), K @ V((.003, yy, -.12)), K @ V((-.004, yy * .9, -.2)), K @ V((-.006, yy * .9, -.29))], .0055, D, 7, ('GE_METAL_BRUT', None), J)
    K = Matrix.Translation(V((11.845, 0, -1.826))) @ X.base(d, (-1, 0, 0)).to_4x4(); q.boite(K, (.030, .128, .046), N, .003, 2)
    for yy in (-.044, -.016, .016, .044): q.tour(K @ V((.014, yy, .004)), K.to_3x3() @ V((1, 0, 0)), [(0, .0098), (.004, .0098), (.0055, .008), (.006, .0035)], B, 14)
    for s in (1, -1): q.durite([K @ V((0, s * .052, .022)), K @ V((.002, s * .054, .06)), K @ V((-.002, s * .050, .12)), (11.858, s * .055, -1.99)], .0050, D, 7, bague=J); q.boulon(K @ V((.014, s * .058, -.014)), K.to_3x3() @ V((1, 0, 0)), .0034, M, False)
    # grande boucle de durites entre la jambe et la contrefiche
    for yy, h in ((.030, 0), (-.030, .012)): q.durite([(11.985, yy * 1.6, -1.330), (12.030, yy * 1.2, -1.352 - h), (12.072, yy, -1.392 - h), (12.076, yy, -1.450 - h), (12.050, yy * 1.1, -1.500 - h), (12.018, yy * 1.3, -1.540 - h), (12.004, yy * 1.5, -1.575 - h)], .0078, D, 9, bague=J)
    q.collier((12.0725, 0, -1.424), (0, 0, 1), .004, M, .008); q.boite(Matrix.Translation((12.0745, 0, -1.428)), (.010, .076, .010), M, .001)
    finir(q, 'JAMBE_AV_DETAIL', 'JAMBE_AV', L)
    # ---- phares : cercle vissé, pattes, plaque, presse-étoupe
    def phare(s):
        q = Piece(); c = V((12.0965, s * .0835, -1.9415)); av = V((1, 0, 0)); q.anneau(c - av * .004, av, .0555, .0640, .0125, B, 32, .0022); q.anneau(c + av * .0075, av, .0525, .0575, .0030, M, 28, .0008)
        for k in range(6): g = 2 * math.pi * (k + .5) / 6; e = V((0, math.cos(g), math.sin(g))); q.boite(lieu(c + av * .002 + e * .0655, e, av), (.010, .010, .006), B, .0012); q.boulon(c + av * .0068 + e * .0665, av, .0030, M)
        q.boite(lieu(c + V((.001, 0, -.069)), (0, 0, -1), av), (.012, .014, .014), B, .002); q.cyl(c + V((.001, 0, -.074)), c + V((.001, 0, -.084)), .0042, M, 8, .001)
        q.tour(c + V((-.082, 0, .000)), (-1, 0, 0), [(0, .0125), (.004, .0125), (.005, .0105), (.012, .0105), (.013, .006), (.018, .006)], N, 12)
        a2 = arbre(['PHARE_TRAIN_' + 'GD'[s < 0]], {'PHARE_TRAIN_' + 'GD'[s < 0]: pose(O['PHARE_TRAIN_' + 'GD'[s < 0]], SORTI)}); q.etiquette(a2, c + V((-.032, s * .06, 0)), (-.25, s, .1), (0, 0, 1), .036, .023, 'BLANCHE', 5, 5)
        finir(q, 'PHARE_TRAIN_CERCLE_' + 'GD'[s < 0], 'JAMBE_AV', L)
    deux(phare)
    # ---- compas, collier tournant, fourche
    q = Piece(); a3 = arbre(['COMPAS_HAUT_AV'], P)
    def ch(s): q.ecrou(V((11.880, s * .0600, -2.105)), (0, s, 0), .0110); q.anneau(V((11.880, s * .052, -2.105)), (0, s, 0), .010, .0195, .007, M, 20); q.ecrou(V((11.738, s * .0385, -2.244)), (0, s, 0), .0085); q.boulon(V((11.83, s * .0445, -2.152)), (0, s, 0), .0045)
    deux(ch); h = a3.ray_cast(V((11.70, .031, -2.10)), V((1, 0, -.95)).normalized(), .4)
    q.durite([(11.900, .040, -2.075), (11.868, .058, -2.090), (11.80, .056, -2.160), (11.757, .048, -2.215), (11.748, .046, -2.240)], .0040, D, 6)
    finir(q, 'COMPAS_HAUT_AV_DETAIL', 'COMPAS_HAUT_AV', L)
    q = Piece()
    def cb(s): q.ecrou(V((11.910, s * .060, -2.346)), (0, s, 0), .0095); q.boulon(V((11.82, s * .0445, -2.294)), (0, s, 0), .0045)
    deux(cb); q.durite([(11.748, .046, -2.244), (11.775, .053, -2.262), (11.84, .058, -2.298), (11.90, .062, -2.325), (11.95, .062, -2.352)], .0040, D, 6); finir(q, 'COMPAS_BAS_AV_DETAIL', 'COMPAS_BAS_AV', L)
    q = Piece(); a4 = arbre(['TIGE_AV'], P); q.etiquette(a4, V((12.06, 0, -2.345)), (1, 0, .1), (0, 0, 1), .036, .040, 'SCHEMA', 6, 3)
    def tg(s):
        for k in range(4): g = math.pi / 2 * k + .4; q.boulon(V((12.003 + .031 * math.cos(g), s * .1185, -2.428 + .031 * math.sin(g))), (0, s, 0), .0045)
        q.anneau(V((12.003, s * .122, -2.428)), (0, s, 0), .029, .0385, .014, M, 24)
    deux(tg); q.tour(V((12.003 - .0265, 0, -2.262)) + V((0, 0, 0)), d, [(0, .0505), (.006, .0525), (.010, .0525), (.012, .0495)], N, 28); q.durite([(11.95, .062, -2.352), (11.958, .064, -2.385), (11.955, .085, -2.405), (11.965, .108, -2.408)], .0040, D, 6); finir(q, 'TIGE_AV_DETAIL', 'TIGE_AV', L)
    # ---- bielle de trappe : embouts à rotule, tige chromée, contre-écrous
    q = Piece(); a, b = V((11.866, 0, -1.9255)), V((11.688, 0, -2.084)); e = (b - a).normalized()
    for p, s in ((a, 1), (b, -1)): q.anneau(p - y * .010, y, .0065, .0165, .020, M, 18); q.ecrou(p + y * (.026 if s > 0 else .012), y, .0065); q.cyl(p + e * s * .015, p + e * s * .046, .0095, M, 6, .001); q.cyl(p + e * s * .046, p + e * s * .060, .0165, B, 14)
    q.cyl(a + e * .125, a + e * .175, .0105, C, 14); q.cyl(a + e * .055, a + e * .128, .0155, B, 14); deux(lambda s: q.boite(lieu(b + y * s * .0135 + e * .012 + V((.004, 0, .002)), e, y), (.0045, .024, .036), B, .0012)); finir(q, 'BIELLE_TRAPPE_AV_DETAIL', 'BIELLE_TRAPPE_AV', L)

# ================================================================ train principal (dessiné à gauche, copié à droite)
def axe_pr(z): return V((-.9695 - (-1.35 - z) * .2275, 1.8515, z))
def principal(L):
    noms = ('JAMBE_PRINC', 'TIGE_PRINC', 'COMPAS_HAUT', 'COMPAS_BAS', 'CONTREFICHE_BAS', 'CONTREFICHE_HAUT', 'TRAPPE_JAMBE'); P = {n: pose(O[n + '_G'], SORTI) for n in noms}; ax = (axe_pr(-2) - axe_pr(-1.4)).normalized(); y = V((0, 1, 0))
    for c in 'GD':
        W = {n: pose(O[f'{n}_{c}'], SORTI) for n in noms}; sy = 1 if c == 'G' else -1
        def t(m, a, b):
            q = (a + b) / 2; r = abs(q.y)
            if m == M and b.z > -1.6: return C                                            # tige de l'amortisseur : chrome
            if m == C: return ''                                                         # disques lisses
            if m == T and abs((b - a).x - .042) < .003 and abs((b - a).y - .028) < .003: return ''   # gros boulons
            if m == F and b.z > -2.06: return ''
        retoucher(O['TIGE_PRINC_' + c], W['TIGE_PRINC'], t)
        retoucher(O['CONTREFICHE_BAS_' + c], W['CONTREFICHE_BAS'], lambda m, a, b: C if (b - a).y > .2 else None)
    def poser(q, nom, porteur):
        d = q.miroir()
        for c, p in (('G', q), ('D', d)): o = porteur + '_' + c; L.append((f'{nom}_{c}', p.triangles())); p.objet(f'{nom}_{c}', O[o].users_collection[0], O[o], pose(O[o], SORTI))
    arb = {n: arbre([n + '_G'], {n + '_G': P[n]}) for n in noms}
    # ---- jambe
    q = Piece(); A = arb['JAMBE_PRINC']
    def dehors(a): return V((math.cos(a), math.sin(a), 0))
    q.etiquette(A, axe_pr(-1.655), (.72, .69, 0), -ax, .098, .150, 'FICHE', 10, 3); q.etiquette(A, axe_pr(-1.655), (.55, -.83, 0), -ax, .088, .130, 'SCHEMA', 9, 3); q.etiquette(A, axe_pr(-1.795), (.72, .69, 0), -ax, .080, .024, 'ATTENTION', 9, 1); q.etiquette(A, axe_pr(-1.795), (-.3, .95, 0), -ax, .060, .042, 'GONFLAGE', 7, 2); q.etiquette(A, axe_pr(-1.44), (.72, .69, 0), -ax, .070, .044, 'ALU', 8, 2)
    for z, r, n in ((-1.565, .0915, 0), (-1.745, .0925, 0), (-1.838, .0830, 0)): q.anneau(axe_pr(z) + ax * -.004, ax, r - .012, r + .0035, .008, M, 32, .0012)
    for k in range(14):                                                                  # chapeau d'étanchéité vissé
        a = 2 * math.pi * (k + .5) / 14; e = dehors(a); e = (e - ax * e.dot(ax)).normalized(); h = A.ray_cast(axe_pr(-1.822) + e * .3, -e, .4)
        if h[0] and h[1].dot(e) > .7: q.boulon(h[0], h[1], .0062)
    for z in (-1.475, -1.525):
        for a in (.9, 1.7, 2.5, 3.6, 4.5): e = dehors(a); h = A.ray_cast(axe_pr(z) + e * .3, -e, .4); h[0] and h[1].dot(e) > .7 and q.boulon(h[0], h[1], .0058)
    # valve de gonflage et son bouchon
    e = V((-.45, .89, 0)); h = A.ray_cast(axe_pr(-1.70) + e * .3, -e, .4); q.cyl(h[0] - e * .004, h[0] + e * .012, .013, M, 6, .001); q.cyl(h[0] + e * .010, h[0] + e * .030, .0062, M, 10); q.cyl(h[0] + e * .026, h[0] + e * .036, .0078, J, 10)
    # ferrure triangulaire de la biellette de trappe, sur le flanc extérieur
    Lp = V((-1.005, 2.052, -1.590)); K = Matrix.Translation(axe_pr(-1.585)) @ Matrix(((0, 0, 1), (1, 0, 0), (0, 1, 0))).to_4x4()
    for x in (-.017, .017): q.plaque([(.075, -.060), (.120, -.052), (.190, -.019), (.212, -.014), (.2125, .008), (.190, .012), (.120, .030), (.075, .042)], .007, Matrix.Translation((x + .015, 0, 0)) @ K, B, [[(.110 + .012 * math.cos(-2 * math.pi * k / 10), -.010 + .016 * math.sin(-2 * math.pi * k / 10)) for k in range(10)], [(.150 + .009 * math.cos(-2 * math.pi * k / 10), -.006 + .010 * math.sin(-2 * math.pi * k / 10)) for k in range(10)]], .0014)
    for yy, zz in ((.110, .022), (.110, -.044), (.172, .008)): q.cyl(K @ V((yy, zz, -.004)), K @ V((yy, zz, .034)), .006, M, 10); q.ecrou(K @ V((yy, zz, .035)), (1, 0, 0), .0055); q.boulon(K @ V((yy, zz, -.0055)), (-1, 0, 0), .0062)
    q.cyl(Lp + V((-.026, 0, 0)) + V((.012, 0, 0)), Lp + V((.042, 0, 0)), .0065, M, 10); q.ecrou(Lp + V((.0365, 0, 0)), (1, 0, 0), .0075)
    # faisceau au dos de la jambe : quatre tuyaux, brides, passage au compas
    for k, (yy, r, mt) in enumerate(((1.790, .0075, F), (1.812, .0062, F), (1.834, .0050, N), (1.852, .0062, M))):
        L0 = [axe_pr(z) + V((-(.092 + (.012 if z < -1.73 else .006) + r), yy - 1.8515, 0)) for z in (-1.14, -1.30, -1.46, -1.58, -1.70, -1.80)]; e = L0[-1]; q.durite(L0, r, mt, 8, bague=J if k < 2 else None)
    c = axe_pr(-1.808) + V((-.106, -.030, 0)); q.boite(Matrix.Translation(c) @ X.base(ax, y).to_4x4(), (.090, .034, .036), T, .003)
    for z in (-1.27, -1.42, -1.64, -1.765): c = axe_pr(z) + V((-(.106 + (.006 if z < -1.73 else 0)), -.030, 0)); q.boite(Matrix.Translation(c) @ X.base(ax, y).to_4x4(), (.092, .021, .011), M, .0015); [q.boulon(c + V((-.0105, dy, 0)), (-1, 0, 0), .0045) for dy in (-.033, .034)]
    # ferrure du vérin de rentrée sur la jambe
    for x in (-.712, -.628): q.anneau(V((x + (.0 if x > -.67 else -.007), 1.856, -1.524)), (1, 0, 0), .012, .038, .007, M, 26); q.ecrou(V((x + (.007 if x > -.67 else -.007), 1.856, -1.524)), (1 if x > -.67 else -1, 0, 0), .0125)
    poser(q, 'JAMBE_PRINC_DETAIL', 'JAMBE_PRINC')
    # ---- vérin de rentrée : fût blanc, tige chromée, écrou de fût, raccords
    a, b = V((-.67, 1.856, -1.524)), V((-.67, 1.505, -1.330)); e = (b - a).normalized(); q = Piece(); l = (b - a).length
    q.tour(a + e * l * .52, e, [(0, .030), (.003, .0355), (.022, .0355), (.026, .0335), (l * .48 - .012, .0335), (l * .48 - .006, .030)], B, 24); q.tour(a + e * (l * .52 - .010), e, [(0, .0285), (.012, .0300)], N, 20)
    for k in range(6): g = 2 * math.pi * k / 6; r = X.base(e) @ V((math.cos(g), math.sin(g), 0)); q.boulon(a + e * (l * .52 + .0125) + r * .0355, r, .0040, M, False)
    q.cyl(a + e * .036, a + e * .072, .0305, M, 6, .002); q.collier(a + e * (l * .80), e, .0335, M, .012, (0, 0, -1)); p = a + e * l * .64 + V((0, 0, -.030)); q.boite(lieu(p, e, (0, 0, 1)), (.022, .022, .030), B, .002); q.durite([p + V((0, 0, -.008)), p + V((.004, .004, -.036)), p + V((.026, -.020, -.046)), p + V((.044, -.080, -.004)), p + V((.040, -.150, .070))], .0060, D, 8, bague=J)
    poser(q, 'CONTREFICHE_BAS_DETAIL', 'CONTREFICHE_BAS')
    a, b = V((-.67, 1.250, -1.020)), V((-.67, 1.501, -1.333)); e = (b - a).normalized(); q = Piece()
    for t0 in (.09, .20, .30): q.cyl(a + e * t0, a + e * (t0 + .016), .0345, B if t0 != .20 else M, 24)
    for x in (-.712, -.628): q.ecrou(V((x, 1.501, -1.333)), (-1 if x < -.67 else 1, 0, 0), .0125)
    poser(q, 'CONTREFICHE_HAUT_DETAIL', 'CONTREFICHE_HAUT')
    # ---- freins, tige, fusée
    q = Piece(); c0 = V((-1.173, 0, -2.243))
    def frein(yc, s):
        """yc : face du corps de frein côté jambe ; s : vers la jambe"""
        Y = y * s; c = c0 + y * yc
        q.anneau(c - Y * .118, Y, .070, .176, .012, M, 28, .002)                          # plateau d'appui
        for k in range(4): q.anneau(c - Y * (.103 - k * .0205), Y, .088, .184 if k % 2 == 0 else .171, .0135, M if k % 2 else N, 28, .0015)    # disques et garnitures
        for k in range(8): g = 2 * math.pi * (k + .5) / 8; p = V((math.cos(g), 0, math.sin(g))) * .180; q.boite(lieu(c + p - Y * .070, Y, p), (.010, .026, .080), M, .0015)          # clavettes
        q.anneau(c - Y * .020, Y, .066, .163, .020, T, 28, .004); q.anneau(c - Y * .003, Y, .066, .092, .014, T, 24, .003)              # carter des pistons
        for k in range(6):
            g = 2 * math.pi * k / 6 + .52; p = c + V((math.cos(g), 0, math.sin(g))) * .128; ra = V((math.cos(g), 0, math.sin(g)))
            q.tour(p - Y * .003, Y, [(0, .0345), (.006, .0330), (.010, .0290), (.026, .0285), (.029, .0255)], T, 14, 0, False); q.tour(p + Y * .025, Y, [(0, .0215), (.005, .0215), (.006, .0195)], M, 6, 0, False)
            q.boite(lieu(c + ra * .100 + Y * .005, ra, Y), (.014, .020, .046), T, .003); w = c + V((math.cos(g + .52), 0, math.sin(g + .52))) * .147; q.boulon(w - Y * .001, Y, .0065)
            a = [c + V((math.cos(g + v), 0, math.sin(g + v))) * rr + Y * hh for v, rr, hh in ((.20, .137, .012), (.32, .154, .015), (.52, .1615, .015), (.72, .154, .015), (.84, .137, .012))]
            if k != 4: q.durite(a, .0036, M, 5, pas=.04)
        for g in (1.9, 5.3): p = c + V((math.cos(g), 0, math.sin(g))) * .150; q.cyl(p, p + Y * .030, .0042, M, 8); q.cyl(p + Y * .012, p + Y * .018, .0075, M, 6)       # témoins d'usure
        p = c + V((math.cos(1.05), 0, math.sin(1.05))) * .135; q.boite(lieu(p + Y * .010, Y, (0, 0, 1)), (.026, .030, .024), M, .002); return p + Y * .022
    e1, e2 = frein(1.733, 1), frein(1.963, -1)
    # nourrice sur la fusée, durites vers les deux freins, capteurs de roue
    K = lieu((-1.262, 1.848, -2.100), (-.55, 0, 1), y); q.boite(K, (.092, .030, .032), M, .003); q.boite(K @ Matrix.Translation((0, 0, -.028)), (.05, .018, .03), T, .002)
    for s, e in ((-1, e1), (1, e2)):
        w = K @ V((s * .040, 0, .016)); q.durite([w, w + V((-.012, s * .004, .030)), w + V((.010, s * .020, .056)), e + V((.012, -s * .012, .075)), e + V((.010, -s * .010, .030)), e + V((0, 0, .013))], .0066, D, 8, bague=J)
        q.durite([w + V((-.012, -s * .012, -.004)), w + V((-.030, s * .01, -.03)), (-1.30, 1.848 + s * .070, -2.19), (-1.262, 1.848 + s * .092, -2.235), (-1.235, 1.848 + s * .108, -2.243)], .0036, N, 6)
    for s in (-1, 1): q.anneau(c0 + y * (1.848 + s * .118), y * s, .070, .0865, .014, T, 32, .002); [q.boulon(c0 + V((math.cos(g) * .0862, 1.848 + s * .125, math.sin(g) * .0862)), (math.cos(g), 0, math.sin(g)), .0045) for g in (.4, 1.2, 2.0, 2.8, 3.6, 4.4, 5.2, 6.0)]
    q.tour(axe_pr(-2.055), -ax, [(0, .076), (.004, .0785), (.016, .0785), (.019, .070)], T, 32); q.tour(axe_pr(-1.862), ax, [(0, .070), (.004, .0735), (.009, .0735), (.012, .067)], N, 32)
    for k in range(8): g = 2 * math.pi * k / 8 + .2; e = dehors(g); e = (e - ax * e.dot(ax)).normalized(); q.boulon(axe_pr(-2.045) + e * .078, e, .0055)
    q.etiquette(arb['TIGE_PRINC'], V((-1.10, 1.848, -2.262)), (1, 0, -.12), (0, 0, 1), .064, .026, 'JAUNE', 5, 3)
    poser(q, 'TIGE_PRINC_DETAIL', 'TIGE_PRINC')
    # ---- compas : axes et écrous
    q = Piece()
    for s in (1, -1): q.ecrou(V((-.956, 1.847 + s * .076, -1.824)), (0, s, 0), .0110); q.ecrou(V((-.764, 1.847 + s * .051, -2.050)), (0, s, 0), .0105); q.anneau(V((-.956, 1.847 + s * .073, -1.824)), (0, s, 0), .010, .0225, .004, M, 20)
    h = arb['COMPAS_HAUT']; f = V((.75, 0, .66)); q.etiquette(h, V((-.862, 1.8895, -1.938)), f, V((-.66, 0, .75)), .026, .070, 'ATTENTION', 1, 1); poser(q, 'COMPAS_HAUT_DETAIL', 'COMPAS_HAUT')
    q = Piece()
    for s in (1, -1): q.ecrou(V((-1.036, 1.848 + s * .076, -2.171)), (0, s, 0), .0110)
    poser(q, 'COMPAS_BAS_DETAIL', 'COMPAS_BAS')
    # ---- roues : boulons d'assemblage sombres entre les rayons, clavettes, valve, moyeu
    for roue, s, face in (('EXT', 1, 2.0), ('INT', -1, 0)):
        q = Piece(); Y = y * s; nm = 'ROUE_PRINC_G_' + roue; W = arbre([nm], {nm: pose(O[nm], SORTI)})
        def surf(r, g): p = c0 + V((r * math.cos(g), 0, r * math.sin(g))); return W.ray_cast(p + y * (3 if s > 0 else 1), -Y, 3)[0]
        for k in range(10): g = 2 * math.pi * (k + .5) / 10; p = surf(.198, g); q.tour(p - Y * .002, Y, [(0, .0125), (.003, .0125), (.0035, .0095), (.013, .0095), (.014, .0075), (.014, .0055), (.024, .0055), (.026, .0035)], N, 8); q.boite(lieu(p + Y * .004 - V((math.cos(g), 0, math.sin(g))) * .012, Y, (math.cos(g), 0, math.sin(g))), (.026, .012, .008), M, .0015)
        for k in range(12): g = 2 * math.pi * k / 12; p = surf(.092, g); q.boulon(p - Y * .001, Y, .0048)
        p = c0 + y * (1.848 + s * .399); q.tour(p - Y * .002, Y, [(0, .0465), (.005, .0465), (.010, .042), (.0115, .034), (.0115, 0)], M, 24); [q.boulon(p + Y * .0085 + V((math.cos(g), 0, math.sin(g))) * .030, Y, .0032, M, False) for g in [k * math.pi / 3 for k in range(6)]]
        p = surf(.150, .157 * 2); q.cyl(p - Y * .002, p + Y * .022, .0045, M, 8); q.cyl(p + Y * .018, p + Y * .030, .0062, J, 8)
        r = q.miroir()
        for c, z in (('G', q), ('D', r)): o = O[f'ROUE_PRINC_{c}_{roue}']; L.append((f'ROUE_PRINC_{c}_{roue}_DETAIL', z.triangles())); z.objet(f'ROUE_PRINC_{c}_{roue}_DETAIL', o.users_collection[0], o, pose(o, SORTI))
    biellette(L, Lp)

def biellette(L, Lp):
    """petit vérin entre la ferrure de la jambe et la trappe : il s'allonge pendant la manœuvre (arguments 3 et 5)"""
    y = V((0, 1, 0)); J0 = pose(O['JAMBE_PRINC_G'], SORTI); H0 = pose(O['TRAPPE_JAMBE_G'], SORTI); A = arbre(['TRAPPE_JAMBE_G'], {'TRAPPE_JAMBE_G': H0}); best = None; loc = J0.inverted() @ Lp; vals = [i / 20 for i in range(21)]
    JJ = [pose(O['JAMBE_PRINC_G'], {5: v}) for v in vals]; HH = [pose(O['TRAPPE_JAMBE_G'], {5: v}) for v in vals]
    for z in (-1.56, -1.60):
        h = A.ray_cast(V((Lp.x, 2.0, z)), y, 1)
        if not h[0]: continue
        n = h[1] if h[1].y < 0 else -h[1]; p = H0.inverted() @ (h[0] + n * .016); l = [((a @ loc) - (b @ p)).length for a, b in zip(JJ, HH)]
        if best is None or l[-1] < best[0]: best = (l[-1], p, l, h[0], n)
    _, p, l, pied, n = best; h = A.ray_cast(V((Lp.x, 2.0, pied.z - .17)), y, 1); bas = h[0] + (h[1] if h[1].y < 0 else -h[1]) * .030; lm = l[-1]
    q = Piece(); q.boite(lieu(pied + n * .003, n, (1, 0, 0)), (.046, .040, .006), B, .002); [q.boite(lieu(pied + n * .014 + V((s * .011, 0, 0)), n, (1, 0, 0)), (.006, .026, .026), B, .002) for s in (1, -1)]; [q.boulon(pied + n * .006 + V((s * .017, 0, 0)) + n.cross(V((1, 0, 0))) * k * .014, n, .0036) for s in (1, -1) for k in (1, -1)]; q.cyl(pied + n * .016 + V((-.018, 0, 0)), pied + n * .016 + V((.018, 0, 0)), .0055, M, 10); r = q.miroir()
    for c, z in (('G', q), ('D', r)): o = O['TRAPPE_JAMBE_' + c]; L.append((f'TRAPPE_JAMBE_{c}_FERRURE', z.triangles())); z.objet(f'TRAPPE_JAMBE_{c}_FERRURE', o.users_collection[0], o, pose(o, SORTI))
    x = V((1, 0, 0)); rep = H0.inverted().to_3x3() @ (bas - (pied + n * .016)).normalized()        # couchée le long de la trappe tant que la jambe n'est pas là
    for c, arg, sy in (('G', 5, 1), ('D', 3, -1)):
        S = Matrix.Diagonal((1, sy, 1, 1)); q = Piece(); z = V((0, 0, 1)); q.anneau(-x * .007, x, .0050, .0125, .014, M, 14); q.cyl(z * .010, z * .028, .0070, M, 6, .001); q.cyl(z * .026, z * lm * .42, .0070, C, 10); q.cyl(z * lm * .40, z * (lm - .028), .0110, B, 12); q.cyl(z * lm * .40, z * lm * .46, .0130, M, 12); q.cyl(z * (lm - .030), z * (lm - .010), .0075, M, 6, .001); q.anneau(z * lm - x * .009, x, .0055, .0135, .018, M, 14)
        nom = 'BIELLETTE_TRAPPE_' + c; L.append((nom, q.triangles())); o = q.objet(nom, O['TRAPPE_JAMBE_' + c].users_collection[0]); k = []
        for v, a, b in zip(vals, JJ, HH):
            P2 = b @ p; u = min(1, max(0, (v - .55) / .25)); u = u * u * (3 - 2 * u); d = ((b.to_3x3() @ rep) * (1 - u) + ((a @ loc) - P2).normalized() * u).normalized(); m = X.base(S.to_3x3() @ d, x).to_4x4(); k.append((v, Matrix.Translation(S @ P2) @ m))
        X.animer(o, arg, k)

def construire():
    L = []; avant(L); principal(L); return L
