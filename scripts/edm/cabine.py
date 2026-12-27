"""Cabine complete du poste (salle de repos, entree, fond ferme) et equipage du modele exterieur : appele par exporter.py."""
import bpy, bmesh, os
from mathutils import Matrix
FIXES = ('ISSUE_SECOURS', 'PORTE_PRINCIPALE', 'CADRE_PORTE', 'ESCALIER_HAUT', 'ESCALIER_BAS')   # vues du dedans, fermees : sans elles la cabine est ouverte
# lampe : force, distance de coupure en metres. L'entree touche le poste de pilotage : courte et faible, le jeu ne coupe pas la lumiere aux cloisons.
LAMPES = {'LUM_MISSION': (14, 4.5), 'LUM_REPOS': (14, 2.4), 'LUM_ENTREE': (5, 1.3), 'LUM_CONSOLE': (6, 2.0)}

def completer(garde):
    """pieces de la cabine absentes de garde, sauf les armoires du fond (125 000 triangles derriere une porte fermee)"""
    C = bpy.data.collections; bpy.context.view_layer.update(); L = [o for n in ('CB_STRUCTURE', 'CB_REPOS') for o in C[n].all_objects if o not in garde]
    for n in FIXES:
        o = bpy.data.objects[n]; m = o.matrix_world.copy(); o.animation_data_clear(); o.parent = None; o.matrix_parent_inverse = Matrix.Identity(4); o.matrix_world = m
        for x in o.constraints[:]: o.constraints.remove(x)
        for c in o.users_collection: c.objects.unlink(o)   # sort des niveaux de detail de l'exterieur
        C['CB_STRUCTURE'].objects.link(o)
        peau = {i for i, s in enumerate(o.material_slots) if s.material and s.material.name.startswith('PEAU')}
        if peau:   # la face peinte ne se voit que du dehors
            o.data = o.data.copy(); b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.delete(b, geom=[f for f in b.faces if f.material_index in peau], context='FACES'); b.to_mesh(o.data); b.free()
        L.append(o)
    L += [o for o in C['LUMIERES_INT'].all_objects if o.name.startswith(('LUM_REPOS', 'LUM_ENTREE'))]
    print('CABINE', len(L), 'pieces ajoutees', sum(len(p.vertices) - 2 for o in L if o.type == 'MESH' for p in o.data.polygons), 'triangles'); return L

def porte_arriere(arg):
    """son mouvement portait l'argument 1705, celui du degivrage des ailes : elle s'entrouvrait avec ce bouton"""
    a = bpy.data.objects['PORTE_ARRIERE'].animation_data
    if a and a.action: print('porte :', a.action.name, '->', arg); a.action.name = f'{arg}_PORTE_ARRIERE'

def equipage(racine, parent, args=None):
    """les deux pilotes : dans l'interieur vu du dehors (cache depuis le poste) ; ou dans le poste avec args = (gauche, droite), montres quand l'argument vaut 1 (place occupee par un autre joueur)"""
    f = os.path.join(racine, 'blender', 'pilotes.blend')
    if not os.path.exists(f): print('EQUIPAGE ABSENT'); return []
    with bpy.data.libraries.load(f) as (a, b): b.collections = ['PILOTES']
    parent.children.link(b.collections[0]); L = sorted(b.collections[0].objects, key=lambda o: o.name, reverse=True); print('EQUIPAGE', [o.name for o in L], args)
    for o, arg in zip(L, args or ()):
        o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{o.name}')
        for f, v in ((100, False), (149, False), (150, True), (200, True)): o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=f)
    return L
