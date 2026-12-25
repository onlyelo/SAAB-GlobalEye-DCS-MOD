# Mesure chaque commande du poste (zone de clic et pièce saisie) pour outils/zones_clic.mjs. Lancer :
# logiciels/blender-4.5.18-windows-x64/blender.exe -b blender/globaleye_edm.blend --python outils/zones_mesurer.py
import bpy, json, os
from mathutils import Vector, Matrix
R0 = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
cmd = json.load(open(os.path.join(R0, 'cockpit/commandes.json'), encoding='utf-8'))['commandes']
bpy.context.view_layer.update()
def boite(inv, P):
    P = [inv @ p for p in P]
    return [[min(a[i] for a in P) for i in range(3)], [max(a[i] for a in P) for i in range(3)]]
D = []
for c in cmd:
    p, o = bpy.data.objects.get(c['connecteur']), bpy.data.objects.get(c['objet'])
    if not p or not o: print('ABSENT', c['nom']); continue
    R = p.matrix_world.to_3x3().normalized(); t = p.matrix_world.translation
    inv = (Matrix.Translation(t) @ R.to_4x4()).inverted()
    V = [o.matrix_world @ v.co for v in o.data.vertices]
    def bout(k, part):   # sommets du bout de la pièce : k = 0 vers l'avant de l'avion, 2 vers le haut
        a, b = min(v[k] for v in V), max(v[k] for v in V)
        return boite(inv, [v for v in V if v[k] >= b - part * (b - a)])
    lo, hi = boite(inv, V)
    D.append(dict(nom=c['nom'], typ=c['typ'], t=list(t), R=[list(r) for r in R], lo=lo, hi=hi, haut=bout(2, .25), avant=bout(0, .18)))
json.dump(D, open(os.path.join(R0, 'cockpit/zones_mesurees.json'), 'w'))
print('MESURE', len(D))
