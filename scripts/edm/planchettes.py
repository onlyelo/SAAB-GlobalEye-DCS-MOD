"""Sept planchettes de vol (PILOTE-3D), une par membre d'équipage : appelé par exporter.py.
Un argument par planchette. 0 / 0,5 / 1 : pilotes = tableau de bord / volant / côté ; arrière = au-dessus de l'écran / bureau / cuisses.
À 0,5, celle d'un pilote laisse la place à une copie tenue par le volant, qui en suit les mouvements. La zone de clic est attachée à la planchette et la suit."""
import bpy, os
from mathutils import Matrix, Vector
FICHIER = os.path.join('blender', 'equipage', 'PLANCHETTES.blend')
ARGS = {'G': 7984, 'D': 7985, 'A1': 7986, 'A2': 7987, 'A3': 7988, 'A4': 7989, 'A5': 7990}   # mêmes numéros dans outils/generer_cockpit.mjs
PAGE_DU_JEU = 'PAGE_BLOC_NOTES'   # matière qui montre l'image « mfd3 », où le jeu dessine son bloc-notes
def qui(o): return next(q for q in ARGS if q in o.name.split('_'))
def poser(racine, col):
    f = os.path.join(racine, FICHIER)
    if not os.path.exists(f): raise SystemExit('PLANCHETTES ABSENTES ' + f)
    with bpy.data.libraries.load(f) as (a, b): b.collections = ['PLANCHETTES']
    c = b.collections[0]; L = list(c.objects); L += [o for o in {o.parent for o in L if o.parent} if o not in L]
    for o in L:
        if o.name not in col.objects: col.objects.link(o)
        o['equipage'] = 1
        x = o.animation_data.action if o.animation_data else None
        if x is None: continue
        n = ARGS[qui(o)]
        if x.fcurves[0].data_path == '["montre"]':
            cles = [(k.co.x, bool(k.co.y)) for k in x.fcurves[0].keyframe_points]; o.animation_data.action = bpy.data.actions.new(f'{n}_{o.name}')
            for t, v in cles: o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=t)
        else: x.name = f'{n}_{o.name}'
    for v in [o for o in L if o.name.startswith('VOLANT_')]:   # du repère d'essai au vrai volant
        w = bpy.data.objects['CK_VOLANT_' + qui(v)]
        for o in [o for o in L if o.parent == v]: o.parent = w; o.matrix_parent_inverse = Matrix.Identity(4)
        L.remove(v); bpy.data.objects.remove(v)
    for o in [o for o in L if o.name.startswith('ECRAN_PLANCHETTE_')]: L.remove(o); bpy.data.objects.remove(o)   # repères d'écran : inutiles, la page vient du jeu
    bpy.data.collections.remove(c)
    page = bpy.data.materials.new(PAGE_DU_JEU); page.use_nodes = True
    for o in L:
        if o.type == 'MESH' and '_FEUILLE' in o.name: o.data = o.data.copy(); o.data.materials[0] = page
    print('PLANCHETTES', len(L), 'objets', sum(len(p.vertices) - 2 for o in L if o.type == 'MESH' for p in o.data.polygons), 'triangles')
    return L
def zones(col): return [zone(col, q) for q in ARGS]
def zone(col, q):
    """PTR_PLANCHETTE_x, enfant de la planchette : échelle = demi-taille de la pochette"""
    o = bpy.data.objects[f'EQUIPAGE_{q}_POCHETTE']; P = [o.matrix_local @ v.co for v in o.data.vertices]
    a = [min(p[k] for p in P) for k in range(3)]; b = [max(p[k] for p in P) for k in range(3)]
    e = bpy.data.objects.new('PTR_PLANCHETTE_' + q.replace('A', 'OP'), None); col.objects.link(e); e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'; e['equipage'] = 1
    e.parent = o.parent; e.matrix_local = Matrix.LocRotScale(Vector([(a[k] + b[k]) / 2 for k in range(3)]), None, Vector([(b[k] - a[k]) / 2 for k in range(3)])); return e
