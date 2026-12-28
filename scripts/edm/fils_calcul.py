"""Fil souple des casques : forme au repos et pour chaque mouvement du personnage (tête, buste, volant), calculée une fois pour toutes.
Le fil part de la pince sur la poitrine (bout du fil modelé avec le casque) et va à la prise de la console. Corde pesante posée sur le corps, le siège et la console.
Usage : blender -b blender/globaleye_edm.blend --python scripts/edm/fils_calcul.py -- G|D|A1|A2|A3|A4|A5   ->  cockpit/fils/<place>.json, lu par scripts/edm/fils.py"""
import bpy, json, os, sys
from mathutils import Vector
from mathutils.bvhtree import BVHTree
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fils import PLACES, ilots, est_pince, bout_du_fil
P = sys.argv[sys.argv.index('--') + 1]; D = PLACES[P]; S = bpy.context.scene
N, RAYON = 43, 0.0045   # noeuds ; ecart garde avec les surfaces
RAIDE = .30 if P in 'GD' else 0   # raideur en plus, sur trois noeuds de chaque cote : sans elle le fil des pilotes, plus long, se plie en deux pres de la prise
q = 'EQUIPAGE_' + P + '_'
with bpy.data.libraries.load(os.path.join(R, 'blender', 'equipage', D['fichier'])) as (a, b): b.objects = [q + 'CORPS_LOD1', q + 'CASQUE_LOD1', q + 'OS']
corps, casque, os_ = b.objects
for o in b.objects: S.collection.objects.link(o)
pistes = list(os_.animation_data.nla_tracks)
def poser(piste, image):
    for t in pistes: t.mute = t is not piste
    S.frame_set(int(image), subframe=image % 1); bpy.context.view_layer.update()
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
def pousser(p, T):
    for t in T:
        h = t.find_nearest(p, .05)
        if h[0] is None: continue
        v = p - h[0]; dedans = v.dot(h[1]) < 0; e = v.length
        if dedans and e < .03: p = h[0] + h[1] * RAYON
        elif not dedans and e < RAYON: p = h[0] + (v / e if e > 1e-6 else h[1]) * RAYON
    return p
def relacher(X, depart, dir0, T, pas, tours):
    """corde pesante : inertie amortie, longueur constante, raideur legere, contacts"""
    def sortie(X): return (dir0 + (X[3] - X[1]).normalized() * .8).normalized()   # le coude a la pince se partage entre plusieurs noeuds
    V = [p.copy() for p in X]; fin_, dir1 = C[-1], Vector(D['arrivee']).normalized()
    for it in range(tours):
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
            if p is not X[i]: V[i] = p.lerp(V[i], .3); X[i] = p
    X[0], X[1], X[-1], X[-2] = depart, depart + (sortie(X) if RAIDE else dir0) * pas, fin_, fin_ - dir1 * pas
    return X
poser(None, 100); a0, d0, t0 = etat(); C[0] = a0; X, L = spline([a0, a0 + d0 * .04] + C[1:-1] + [C[-1] - Vector(D['arrivee']).normalized() * .03, C[-1]], N); pas = L / (N - 1)
base = relacher(X, a0, d0, [t0] + FIXES, pas, 420)
def ecart(p, T): return min([(t.find_nearest(p)[0] - p).length for t in T])
libre = [round(ecart(p, [t0] + FIXES), 4) for p in base]
R_ = {'place': P, 'longueur': round(L, 3), 'base': [[round(c, 4) for c in p] for p in base], 'libre': libre, 'pistes': {}}
print('FIL', P, 'longueur', round(L, 3), 'depart', [round(v, 3) for v in a0], 'point le plus bas', round(min(p.z for p in base), 3))
for k, t in enumerate(pistes):
    F = R_['pistes'][str(D['args'][k])] = {'100': [[0, 0, 0]] * N}
    for sens in ((150, 200), (50, 0)):
        Y = [p.copy() for p in base]
        for im in sens:
            poser(t, im); a, d, T = etat(); Y = relacher(Y, a, d, [T] + FIXES, pas, 170)
            E = [y - b for y, b in zip(Y, base)]
            for _ in range(3): E = [E[0], E[1]] + [(E[i - 1] + E[i] * 2 + E[i + 1]) / 4 for i in range(2, N - 2)] + [E[-2], E[-1]]
            F[str(im)] = [[round(c, 4) for c in e] for e in E]
    print('  ', t.name, D['args'][k], 'depart', [round((Vector(F[i][0])).length, 3) for i in ('0', '200')], 'milieu', [round(max(Vector(e).length for e in F[i]), 3) for i in ('0', '200')])
os.makedirs(os.path.join(R, 'cockpit', 'fils'), exist_ok=True); json.dump(R_, open(os.path.join(R, 'cockpit', 'fils', P + '.json'), 'w'), separators=(',', ':'))
