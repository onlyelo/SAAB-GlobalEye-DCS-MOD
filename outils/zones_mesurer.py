# Mesure chaque commande du poste (zone de clic et pièce saisie) pour outils/zones_clic.mjs. Lancer :
# logiciels/blender-4.5.18-windows-x64/blender.exe -b blender/globaleye_edm.blend --python outils/zones_mesurer.py
import bpy, json, math, os, re
from itertools import permutations
from mathutils import Vector, Matrix
R0 = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
cmd = json.load(open(os.path.join(R0, 'cockpit/commandes.json'), encoding='utf-8'))['commandes']; cmd = [c for c in cmd if not c.get('virtuel')]
S = bpy.data.scenes['Scene'] if 'Scene' in bpy.data.scenes else bpy.context.scene; bpy.context.window.scene = S; S.frame_set(100)   # commandes au repos, comme a l'export
bpy.context.view_layer.update()
def boite(inv, P):
    P = [inv @ p for p in P]
    return [[min(a[i] for a in P) for i in range(3)], [max(a[i] for a in P) for i in range(3)]]
def droit(o, V, R):
    """repere qui serre le mieux la piece : essaie ses grandes faces, garde celui du connecteur s'il est aussi bon"""
    M = o.matrix_world.to_3x3(); N = {}
    for f in o.data.polygons:
        n = (M.inverted().transposed() @ f.normal).normalized(); k = tuple(round(x * 12) for x in n); a = N.setdefault(k, [0, Vector()]); a[0] += f.area; a[1] += n * f.area
    L = [a[1].normalized() for a in sorted(N.values(), key=lambda a: -a[0])[:14] if a[1].length > 1e-9]; L += [R.col[i].copy() for i in range(3)]
    vol = lambda R: math.prod(max(.002, max(p.dot(R.col[i]) for p in V) - min(p.dot(R.col[i]) for p in V)) for i in range(3))
    mieux, v0 = R, vol(R); v = v0 * .97
    for i, n in enumerate(L):
        for m in L:
            u = m - n * m.dot(n)
            if u.length < .2: continue
            u.normalize(); w = n.cross(u); Q = Matrix((n, u, w)).transposed(); x = vol(Q)
            if x < v * .995: v, mieux = x, Q
    if mieux is R: return R, 1
    # memes noms d'axes que le connecteur : chaque axe neuf prend la place de l'ancien le plus proche
    P = max(permutations(range(3)), key=lambda p: sum(abs(mieux.col[p[i]].dot(R.col[i])) for i in range(3)))
    c = [mieux.col[P[i]] * (1 if mieux.col[P[i]].dot(R.col[i]) >= 0 else -1) for i in range(3)]; Q = Matrix(c).transposed()
    if Q.determinant() < 0: Q = Matrix((c[0], c[1], -c[2])).transposed()
    return Q, v / v0
D = []; serres = []
for c in cmd:
    p, o = bpy.data.objects.get(c['connecteur']), bpy.data.objects.get(c['objet'])
    if not p or not o: print('ABSENT', c['nom']); continue
    R = p.matrix_world.to_3x3().normalized(); t = p.matrix_world.translation
    V = [o.matrix_world @ v.co for v in o.data.vertices]
    # leviers, sieges et tablettes : zone posee sur leur bout par zones_clic.mjs, dans le repere du connecteur
    R, gain = (R, 1) if re.match(r'MANETTE_GAZ|LEVIER_|FREIN_PARC|ACCOUDOIR|FAUTEUIL|TABLETTE_\d|PARE_SOLEIL|INVERSEUR', c['nom']) else droit(o, V, R)
    if gain < 1: serres.append((gain, c['nom']))
    inv = (Matrix.Translation(t) @ R.to_4x4()).inverted()
    def bout(k, part):   # sommets du bout de la pièce : k = 0 vers l'avant de l'avion, 2 vers le haut
        a, b = min(v[k] for v in V), max(v[k] for v in V)
        return boite(inv, [v for v in V if v[k] >= b - part * (b - a)])
    lo, hi = boite(inv, V)
    D.append(dict(nom=c['nom'], typ=c['typ'], t=list(t), R=[list(r) for r in R], lo=lo, hi=hi, haut=bout(2, .25), avant=bout(0, .18)))
json.dump(D, open(os.path.join(R0, 'cockpit/zones_mesurees.json'), 'w'))
serres.sort(); print('MESURE', len(D), 'redressees', len(serres), [(n, round(g, 2)) for g, n in serres[:12]])
