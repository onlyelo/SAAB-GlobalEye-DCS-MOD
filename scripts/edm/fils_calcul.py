"""Fil souple des casques : forme au repos et pour chaque mouvement du personnage (tête, buste, volant), calculée une fois pour toutes.
Le fil part de la pince sur la poitrine (bout du fil modelé avec le casque) et va à la prise de la console. Corde pesante posée sur le corps, le siège et la console.
Usage : blender -b blender/globaleye_edm.blend --python scripts/edm/fils_calcul.py -- G|D|A1|A2|A3|A4|A5   ->  cockpit/fils/<place>.json, lu par scripts/edm/fils.py"""
import bpy, json, os, sys
from mathutils import Vector
from mathutils.bvhtree import BVHTree
R = os.environ.get('RACINE') or os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); sys.path.insert(0, os.path.join(R, 'scripts', 'edm'))
SORTIE = os.environ.get('SORTIE') or os.path.join(R, 'cockpit', 'fils')   # dossier des formes
from fils import PLACES, ilots, est_pince, bout_du_fil, poids_doux, OS
P = sys.argv[sys.argv.index('--') + 1]; D = PLACES[P]; S = bpy.context.scene
if P in 'GD': D['obstacles'] = D['obstacles'] + ['MASQUE_OXYGENE_' + P]
N, RAYON, TOURS, MELANGES = 43, 0.0040, 500, 240   # noeuds ; ecart garde avec les surfaces
RAIDE = .30 if P in 'GD' else 0   # raideur en plus, sur trois noeuds de chaque cote : sans elle le fil des pilotes, plus long, se plie en deux pres de la prise
q = 'EQUIPAGE_' + P + '_'
with bpy.data.libraries.load(os.path.join(R, 'blender', 'equipage', D['fichier'])) as (a, b): b.objects = [q + 'CORPS_LOD1', q + 'CASQUE_LOD1', q + 'OS']
corps, casque, os_ = b.objects
for o in b.objects: S.collection.objects.link(o)
pistes = list(os_.animation_data.nla_tracks)
for t in pistes:
    t.mute = False
    for st in t.strips: st.use_animated_time = True
def poser(piste, image): poser_tout({piste: image})
def poser_tout(images):
    # toutes les pistes restent actives : une piste coupee laisse ses os ou ils etaient, au lieu de les ramener au repos
    for t in pistes:
        for st in t.strips:
            v = float(images.get(t, 100)); st.strip_time = v
            for fc in st.fcurves:
                if fc.data_path == 'strip_time':
                    for k in fc.keyframe_points: k.co.y = v
                    if not fc.keyframe_points: fc.keyframe_points.insert(1, v)
    S.frame_set(100); bpy.context.view_layer.update()
def arbre(o, d, boite):
    e = o.evaluated_get(d); m = e.to_mesh(); M = e.matrix_world; V = [M @ v.co for v in m.vertices]
    F = [tuple(p.vertices) for p in m.polygons if any(all(boite[0][k] < V[i][k] < boite[1][k] for k in range(3)) for i in p.vertices)]; e.to_mesh_clear()
    return BVHTree.FromPolygons(V, F) if F else None
stub = max((g for g in ilots(casque.data) if est_pince(casque, g)), key=len); fin = bout_du_fil(casque, stub)
def etat():
    """depart du fil, sa direction, et le corps dans la pose courante"""
    d = bpy.context.evaluated_depsgraph_get(); e = casque.evaluated_get(d); m = e.to_mesh(); M = e.matrix_world
    a, b = (sum((M @ m.vertices[i].co for i in g), Vector()) / len(g) for g in fin); e.to_mesh_clear()
    return a, (a - b).normalized(), arbre(corps, d, BOITE)
C = [Vector(p) for p in D['chemin']]; BOITE = [[min(p[k] for p in C) - .30 for k in range(3)], [max(p[k] for p in C) + .30 for k in range(3)]]
dg = bpy.context.evaluated_depsgraph_get(); FIXES = [t for t in (arbre(bpy.data.objects[n], dg, BOITE) for n in D['obstacles']) if t]
def spline(L, n):
    Q = [L[0] * 2 - L[1]] + L + [L[-1] * 2 - L[-2]]; s = []
    for i in range(1, len(Q) - 2):
        a, b, c, d = Q[i - 1:i + 3]
        for k in range(40): t = k / 40; s.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t))
    s.append(L[-1]); l = [0.]
    for i in range(1, len(s)): l.append(l[-1] + (s[i] - s[i - 1]).length)
    r, j = [], 0
    for k in range(n):
        x = l[-1] * k / (n - 1)
        while j < len(l) - 2 and l[j + 1] < x: j += 1
        r.append(s[j].lerp(s[j + 1], (x - l[j]) / max(1e-9, l[j + 1] - l[j])))
    return r, l[-1]
_s = 1 if C[0].y > 0 else -1
DIR = [Vector(d).normalized() for d in ((0, 0, 1), (0, -_s, .3), (1, 0, .4), (-1, 0, .4), (.3, -_s * .5, 1), (-.3, _s * .3, 1), (0, _s, .5))]
def dedans(t, p):
    """vrai si, dans presque toutes les directions, on voit d'abord l'envers d'une face (la normale du point le plus proche trompe pres d'une arete)"""
    n = 0
    for d in DIR:
        h = t.ray_cast(p, d); n += h[0] is not None and h[1].dot(d) > 0
    return n >= 5
def pousser(p, T, G0=RAYON):
    for t in T:
        G = G0 + (.004 if P in 'GD' and t is FIXES[-1] else 0)   # un peu plus au-dessus des poignees du masque, trop fines pour les noeuds du fil
        h = t.find_nearest(p, .06)
        if h[0] is None: continue
        v = p - h[0]; e = v.length
        if v.dot(h[1]) < 0 and dedans(t, p): p = h[0] - v * (G / max(e, 1e-6)) if e > 1e-5 else h[0] + h[1] * G
        elif e < G: p = h[0] + (v / e if e > 1e-5 else h[1]) * G
    return p
def relacher(X, depart, dir0, T, pas, tours):
    """corde pesante : inertie amortie, longueur constante, raideur legere, contacts"""
    def sortie(X):   # le coude a la pince se partage entre plusieurs noeuds ; le premier noeud reste hors du buste
        d = (dir0 + (X[3] - X[1]).normalized() * .8).normalized(); q = pousser(depart + d * pas, T[:1]); return (q - depart).normalized()
    V = [p.copy() for p in X]; fin_, dir1 = C[-1], Vector(D['arrivee']).normalized()
    for it in range(tours):
        AV = [p.copy() for p in X]
        for i in range(2, N - 2): v = (X[i] - V[i]) * .93; V[i] = X[i].copy(); X[i] = X[i] + v + Vector((0, 0, -.00016))
        for _ in range(14):
            X[0], X[1], X[-1], X[-2] = depart, depart + (sortie(X) if RAIDE else dir0) * pas, fin_, fin_ - dir1 * pas
            for i in range(N - 1):
                d = X[i + 1] - X[i]; l = d.length; d *= (l - pas) / max(l, 1e-9) * .5; X[i] = X[i] + d; X[i + 1] = X[i + 1] - d
            for i in range(1, N - 1): X[i] = X[i] + ((X[i - 1] + X[i + 1]) * .5 - X[i]) * .06
            if RAIDE:
                M_ = [(X[i - 1] + X[i + 1]) * .5 for i in range(1, N - 1)]
                for i in range(2, N - 2):
                    k = min(3, i, N - 1 - i); X[i] = X[i] + ((M_[i - 1] * 4 - (X[i - k] + X[i + k]) * .5) / 3 - X[i]) * RAIDE * .5 if k > 1 else X[i]
        for i in range(2, N - 2):
            p = pousser(X[i], T)
            if p is not X[i]:
                d = p - AV[i]; X[i] = AV[i].lerp(p, .5) if FROT and d.length < .0004 else p; V[i] = X[i].copy() if FROT else p.lerp(V[i], .3)
        for i in range(2, N - 3):   # le milieu de chaque segment aussi : sinon le fil coupe les aretes
            m = (X[i] + X[i + 1]) * .5; p = pousser(m, T, .0025)
            if p is not m:
                if i > 2: X[i] = X[i] + (p - m) * .7
                X[i + 1] = X[i + 1] + (p - m) * .7
    X[0], X[1], X[-1], X[-2] = depart, depart + (sortie(X) if RAIDE else dir0) * pas, fin_, fin_ - dir1 * pas
    return X
poser(None, 100); a0, d0, t0 = etat(); C[0] = a0; X, L = spline([a0, a0 + d0 * .04] + C[1:-1] + [C[-1] - Vector(D['arrivee']).normalized() * .03, C[-1]], N); L *= D.get('longueur', 1); pas = L / (N - 1)
FROT = True; base = relacher(X, a0, d0, [t0] + FIXES, pas, TOURS)
I = [round(k * (N - 1) / (OS - 1)) for k in range(OS)]
def fine(B):
    F = []
    for i in range(N - 1):
        a, b, c, e = B[max(i - 1, 0)], B[i], B[i + 1], B[min(i + 2, N - 1)]
        for t in (0, .25, .5, .75): F.append(((i + t), .5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3)))
    return F
def corriger_base(B, T):
    for _ in range(60):
        n = 0
        for x, q in fine(B):
            i = int(x); t = x - i
            if i < 1 or i > N - 4: continue
            p = pousser(q, T, .0030)
            if p is not q:
                d = p - q; n += 1
                if i > 1: B[i] = B[i] + d * (1 - t)
                if i + 1 > 1: B[i + 1] = B[i + 1] + d * t
        if not n: break
    print('  base corrigee, reste', n); return B
base = corriger_base(base, [t0] + FIXES); FB = fine(base); W = [poids_doux(I, x) for x, _ in FB]; WN = [poids_doux(I, float(i)) for i in range(N)]
def reduire(Y, a, T):
    """decalages aux 12 os seulement : c'est la forme vraiment affichee ; on y repousse ce qui entre dans une surface"""
    c = [Y[i] - base[i] for i in I]; c[0] = a - base[0]; c[-1] = Vector()
    for _ in range(50):
        n = 0
        for (x, q), w in zip(FB, W):
            if x < 2 or x > N - 3: continue
            m = q + sum((k * v for k, v in zip(c, w)), Vector()); p = pousser(m, T, .0028)
            if p is not m:
                n += 1; d = p - m; z = sum(v * v for v in w[1:-1])
                if z > .02:
                    for k in range(1, OS - 1):
                        if w[k]: c[k] = c[k] + d * (w[k] / z * .8)
        if not n: break
    E = [sum((k * v for k, v in zip(c, w)), Vector()) for w in WN]
    for k, i in enumerate(I): E[i] = c[k]
    return E, n
def ecart(p, T): return 0. if any(dedans(t, p) for t in T) else min([(t.find_nearest(p)[0] - p).length for t in T])
libre = [round(ecart(p, [t0] + FIXES), 4) for p in base]
R_ = {'place': P, 'longueur': round(L, 3), 'base': [[round(c, 4) for c in p] for p in base], 'libre': libre, 'pistes': {}}
print('FIL', P, 'longueur', round(L, 3), 'depart', [round(v, 3) for v in a0], 'point le plus bas', round(min(p.z for p in base), 3), 'libre', [round(x * 1000) for x in libre])
print('  base', [tuple(round(c, 3) for c in p) for p in base[::2]])
for k, t in enumerate(pistes):
    F = R_['pistes'][str(D['args'][k])] = {'100': [[0, 0, 0]] * N}
    for sens in ((150, 200), (50, 0)):
        Y = [p.copy() for p in base]
        for im in sens:
            poser(t, im); a, d, T = etat()
            if (a - base[0]).length < .0005 and k == 3: E, n = [Vector()] * N, 0
            else: Y = relacher(Y, a, d, [T] + FIXES, pas, 170); E, n = reduire(Y, a, [T] + FIXES)
            F[str(im)] = [[round(c, 4) for c in e] for e in E]; print('  ', t.name, im, 'depart', [round(c * 1000) for c in a - base[0]], 'plus grand', round(max(e.length for e in E) * 1000), 'reste', n)
# Mouvements ensemble : les decalages s'additionnent dans le jeu. On corrige ceux de chaque mouvement pour que des melanges tires au hasard restent hors des surfaces.
import random
random.seed(5); IM = (0, 50, 150, 200); ACT = [k for k in range(len(pistes)) if max(Vector(e).length for f in R_['pistes'][str(D['args'][k])].values() for e in f) > .002]
TH = {(k, im): [Vector(R_['pistes'][str(D['args'][k])][str(im)][i]) for i in I] for k in ACT for im in IM}
def parts(v):
    """part de chaque forme enregistree a l'image v (droite entre 0, 50, 100, 150, 200)"""
    c = (0, 50, 100, 150, 200); q = min(3, int(v // 50)); t = v / 50 - q; return [(im, h) for im, h in ((c[q], 1 - t), (c[q + 1], t)) if im != 100 and h > 1e-6]
MEL = [{k: float(im)} for k in ACT for im in (0, 25, 50, 75, 125, 150, 175, 200)] + [{k: random.uniform(0, 200) for k in ACT} for _ in range(MELANGES)]; CAS = []
for v in MEL:
    poser_tout({pistes[k]: x for k, x in v.items()}); CAS.append(([(k, im, h) for k, x in v.items() for im, h in parts(x)], etat()[2]))
for tour in range(40):
    n, pire = 0, 0.
    for H, t in CAS:
        c = [sum((TH[k, im][j] * h for k, im, h in H), Vector()) for j in range(OS)]; hh = sum(h * h for _, _, h in H)
        for (x, q), w in zip(FB, W):
            if x < 2 or x > N - 3: continue
            m = q + sum((c[j] * w[j] for j in range(OS) if w[j]), Vector()); p = pousser(m, [t] + FIXES, .0028)
            if p is m: continue
            z = sum(a * a for a in w[1:-1])
            if z < .02: continue
            d = p - m; n += 1; pire = max(pire, d.length)
            for j in range(1, OS - 1):
                if w[j]:
                    e = d * (w[j] / z * .5); c[j] = c[j] + e
                    for k, im, h in H: TH[k, im][j] = TH[k, im][j] + e * (h / hh)
    if tour % 8 == 0 or not n: print('  melanges, tour', tour, 'points pousses', n, 'pire mm', round(pire * 1000, 1), flush=True)
    if not n: break
for (k, im), c in TH.items():
    E = [sum((a * b for a, b in zip(c, w)), Vector()) for w in WN]
    for j, i in enumerate(I): E[i] = c[j]
    R_['pistes'][str(D['args'][k])][str(im)] = [[round(x, 4) for x in e] for e in E]
DEC = {(a, int(im)): [Vector(e) for e in E] for a, f in R_['pistes'].items() for im, E in f.items()}
for k, t in enumerate(pistes):
    for im in (0, 50, 150, 200):
        poser(t, im); a, d, T = etat(); E = DEC[str(D['args'][k]), im]
        libre = [round(min(l, ecart(b + e, [T] + FIXES)), 4) for l, b, e in zip(libre, base, E)]
R_['libre'] = libre; print('  libre sur toutes les poses', [round(x * 1000) for x in libre])
os.makedirs(SORTIE, exist_ok=True); json.dump(R_, open(os.path.join(SORTIE, P + '.json'), 'w'), separators=(',', ':'))
