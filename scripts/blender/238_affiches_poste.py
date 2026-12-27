"""Deux affiches scotchées sur la cloison derrière les pilotes (demande de Luke), un peu de travers, un coin décollé : AFFICHE_G, AFFICHE_D (CK_STRUCTURE).
À passer après 236, dans la même commande ou seul sur le fichier normal ; relançable. Images : outils/textures/affiches.py. VUE=1 : sans enregistrer."""
import bpy, bmesh, math, os
from mathutils import Vector, Matrix
D = bpy.data; O = D.objects; SRC = D.filepath
m = D.materials.get('INT_AFFICHES')
if not m:
    m = D.materials['GE_NOIR'].copy(); m.name = 'INT_AFFICHES'
    for k in m.node_tree.nodes:
        if k.type == 'TEX_IMAGE' and k.image: a = k.image; k.image = D.images.load(os.path.join(os.path.dirname(SRC), '..', 'textures', 'finales', a.name.replace('GE_NOIR', 'INT_AFFICHES')), check_existing=True); k.image.colorspace_settings.name = a.colorspace_settings.name
L, H, NX, NY = .40, .60, 16, 24
dg = bpy.context.evaluated_depsgraph_get()
def mur(y, z):
    r = [h[0] for n in ('CLOISON_POSTE', 'PAROI_POSTE') for o in [O[n]] for i in [o.matrix_world.inverted()] for h in [o.ray_cast(i @ Vector((10.40, y, z)), i.to_3x3() @ Vector((-1, 0, 0)))[1:2]] if o.ray_cast(i @ Vector((10.40, y, z)), i.to_3x3() @ Vector((-1, 0, 0)))[0]]
    return max((O['CLOISON_POSTE'].matrix_world @ p).x for p in r)
for nom, y, z, angle, k, coin in (('AFFICHE_G', .575, .685, -2.2, 0, -1), ('AFFICHE_D', -.575, .680, 2.8, 1, 1)):
    x0 = max(mur(y + a, z + b) for a in (-.17, 0, .17) for b in (-.26, 0, .26)); print(nom, 'cloison x =', round(x0, 4), [round(mur(y + a, z + b), 4) for a in (-.17, .17) for b in (-.26, .26)])
    R = Matrix.Rotation(math.radians(angle), 3, 'X'); bm = bmesh.new(); u = bm.loops.layers.uv.new('Float2')
    def pt(a, b, e): return Vector((x0 + e, 0, 0)) + Vector((0, y, z)) + R @ Vector((0, a * L, b * H))   # a vers la droite de celui qui regarde, b vers le haut
    def releve(a, b):
        t = max(0, 1 - math.hypot((a - coin * .5) * L, (b + .5) * H) / .13)   # coin du bas décollé
        return .0012 + .0012 * (1 + math.sin(a * 7 + k)) * (.5 + b) * (.5 - b) * 4 + .030 * t * t
    G = [[bm.verts.new(pt(i / NX - .5, j / NY - .5, releve(i / NX - .5, j / NY - .5))) for i in range(NX + 1)] for j in range(NY + 1)]
    for j in range(NY):
        for i in range(NX):
            f = bm.faces.new((G[j][i], G[j][i + 1], G[j + 1][i + 1], G[j + 1][i])); f.smooth = True
            for l, (p, q) in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))): l[u].uv = ((k + .002 + .996 * p / NX) / 2, .25 + .75 * (.002 + .996 * q / NY))
    for sx, sy in ((-1, 1), (1, 1), (-coin, -1)):                            # ruban adhésif, sauf sur le coin décollé
        t = Matrix.Rotation(math.radians(45 * -sx * sy + 6 * k), 3, 'X'); c = Vector((0, sx * (L / 2 - .006), sy * (H / 2 - .006))); q = [R @ (c + t @ Vector((0, p * .030, r * .010))) + Vector((x0 + .0032, y, z)) for p, r in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        f = bm.faces.new([bm.verts.new(v) for v in q])
        for l, (p, r) in zip(f.loops, ((0, 0), (1, 0), (1, 1), (0, 1))): l[u].uv = (.1 + .3 * k + .15 * p, .06 + .05 * r)
    me = D.meshes.new(nom); bm.normal_update(); print(nom, 'normale', [round(v, 2) for v in bm.faces[0].normal] if bm.faces.ensure_lookup_table() is None else ''); bm.to_mesh(me); bm.free(); me.materials.append(m); o = O.get(nom)
    if o: v = o.data; o.data = me; D.meshes.remove(v)
    else: o = O.new(nom, me); D.collections['CK_STRUCTURE'].objects.link(o)
bpy.context.view_layer.update()
if not os.environ.get('VUE'): bpy.ops.wm.save_as_mainfile(filepath=SRC.replace('_avant_lanceurs', ''), copy=True); print('ECRIT', SRC.replace('_avant_lanceurs', ''))
