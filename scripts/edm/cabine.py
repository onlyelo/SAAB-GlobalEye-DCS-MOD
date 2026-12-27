"""Cabine complete du poste (salle de repos, entree, fond ferme) et equipage du modele exterieur : appele par exporter.py."""
import bpy, bmesh, os
from mathutils import Matrix, Vector
FIXES = ('ISSUE_SECOURS', 'PORTE_PRINCIPALE', 'CADRE_PORTE', 'ESCALIER_HAUT', 'ESCALIER_BAS')   # vues du dedans, fermees : sans elles la cabine est ouverte
# lampe : force, distance de coupure en metres. L'entree touche le poste de pilotage : courte et faible, le jeu ne coupe pas la lumiere aux cloisons.
LAMPES = {'LUM_MISSION': (14, 4.5), 'LUM_REPOS_1': (14, 1.85), 'LUM_REPOS': (14, 2.4), 'LUM_ENTREE': (5, 1.6), 'LUM_CONSOLE': (6, 2.0)}

def entree_vers_l_arriere():
    """le plafonnier d'entree, une lampe ronde, eclairait la porte du poste a travers son epaisseur (elle paraissait transparente) : projecteur tourne vers la cabine"""
    o = bpy.data.objects['LUM_ENTREE']; o.data = o.data.copy(); o.data.type = 'SPOT'; l = o.data; l.spot_size, l.spot_blend = 1.75, 0.6
    o.location = (10.12, 0, 0.92); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = Vector((-0.75, 0, -0.66)).to_track_quat('-Z', 'Y')

def vers_l_interieur(o, ecart=0.008):
    """le modele exterieur, dessine aussi quand on est au poste, a la meme piece au meme endroit : les deux clignotaient en taches bleues. Celle du poste avance de 8 mm vers l'axe de la cabine."""
    if o.data.users > 1: o.data = o.data.copy()
    M = o.matrix_world; I = M.inverted()
    for v in o.data.vertices:
        p = M @ v.co; r = Vector((0, p.y, p.z - 0.2)); v.co = I @ (p - r.normalized() * ecart)
    o.data.update()

def elargir(o, bord=0.025):
    """prolonge le tour de la piece de 2,5 cm derriere la paroi : un trait de jour passait en bas de l'issue de secours"""
    M = o.matrix_world; I = M.inverted(); b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5)
    reste = {e for e in b.edges if e.is_boundary}; tours = []
    while reste:
        pile = [reste.pop()]; T = []
        while pile:
            e = pile.pop(); T.append(e)
            for v in e.verts:
                for x in v.link_edges:
                    if x in reste: reste.discard(x); pile.append(x)
        tours.append(T)
    def etendue(T): P = [M @ v.co for e in T for v in e.verts]; return max(p.x for p in P) - min(p.x for p in P)
    T = max(tours, key=etendue); P = [M @ v.co for e in T for v in e.verts]; mx, mz = ((max(q) + min(q)) / 2 for q in ([p.x for p in P], [p.z for p in P]))
    r = bmesh.ops.extrude_edge_only(b, edges=T)
    for v in (g for g in r['geom'] if isinstance(g, bmesh.types.BMVert)):
        p = M @ v.co; v.co = I @ (p + Vector((bord if p.x > mx else -bord, 0, bord if p.z > mz else -bord)))
    b.to_mesh(o.data); b.free()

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
        vers_l_interieur(o); L.append(o)
        if n == 'ISSUE_SECOURS': elargir(o)
    L += [o for o in C['LUMIERES_INT'].all_objects if o.name.startswith(('LUM_REPOS', 'LUM_ENTREE'))]
    print('CABINE', len(L), 'pieces ajoutees', sum(len(p.vertices) - 2 for o in L if o.type == 'MESH' for p in o.data.polygons), 'triangles'); return L

def porte_arriere(arg):
    """son mouvement portait l'argument 1705, celui du degivrage des ailes : elle s'entrouvrait avec ce bouton"""
    a = bpy.data.objects['PORTE_ARRIERE'].animation_data
    if a and a.action: print('porte :', a.action.name, '->', arg); a.action.name = f'{arg}_PORTE_ARRIERE'

def boites(nom, L, matiere, collection):
    """une piece faite de paves (lo, hi), coordonnees de texture en metres"""
    b = bmesh.new(); u = b.loops.layers.uv.new('UVMap')
    for lo, hi in L:
        lo, hi = Vector(lo), Vector(hi); bmesh.ops.create_cube(b, size=1, matrix=Matrix.LocRotScale((lo + hi) / 2, None, hi - lo))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    for f in b.faces:
        n = [abs(v) for v in f.normal]; k = n.index(max(n)); a = [i for i in range(3) if i != k]
        for l in f.loops: l[u].uv = (l.vert.co[a[0]], l.vert.co[a[1]])
    me = bpy.data.meshes.new(nom); b.to_mesh(me); b.free(); me.materials.append(bpy.data.materials[matiere]); o = bpy.data.objects.new(nom, me); collection.objects.link(o); return o

def joints(collection):
    """butees de caoutchouc fixees aux cloisons, cote avant (les deux portes s'ouvrent vers l'arriere) : elles recouvrent les 5 mm de jour autour des battants, par ou passait la lumiere"""
    r = []
    for nom, x, y, z in (('JOINT_PORTE_POSTE', 10.2775, 0.270, 0.986), ('JOINT_PORTE_ARRIERE', -0.5125, 0.286, 0.916)):
        X = (x, x + 0.009); Y = y + 0.018; Z = z + 0.032; bas = -0.859
        r.append(boites(nom, [((X[0], y, bas), (X[1], Y, Z)), ((X[0], -Y, bas), (X[1], -y, Z)), ((X[0], -y, z), (X[1], y, Z)), ((X[0], -y, bas), (X[1], y, -0.826))], 'INT_CAOUTCHOUC', collection))
    return r

def veilleuse_porte(collection, ancre):
    """la porte du poste etait toute noire cote cabine : petit projecteur du couloir, court, pour ne pas atteindre le poste"""
    s = bpy.data.objects['LUM_ENTREE']; o = s.copy(); o.data = s.data.copy(); o.name = 'LUM_PORTE'; collection.objects.link(o); l = o.data; l.type = 'SPOT'; l.spot_size, l.spot_blend = 1.5, 0.8
    if l.animation_data and l.animation_data.action:
        a = l.animation_data.action = l.animation_data.action.copy()
        for c in a.fcurves:
            if c.data_path == 'energy':
                for q in c.keyframe_points: q.co.y *= 0.6; q.handle_left.y *= 0.6; q.handle_right.y *= 0.6
    l.cutoff_distance = 1.45; o.location = (9.30, 0, 0.95); o.rotation_mode = 'QUATERNION'; o.rotation_quaternion = Vector((0.85, 0, -0.75)).to_track_quat('-Z', 'Y'); o.EDMProps.LIGHT_POWER_ARG = s.EDMProps.LIGHT_POWER_ARG
    print('VEILLEUSE', l.energy, o.EDMProps.LIGHT_POWER_ARG); return o

def pieds_des_mats():
    """les mats avant du radar descendaient a travers le plafond de la cabine (deux croissants bleus) : leur pied s'arrete sous la peau du fuselage"""
    n = 0
    for o in bpy.data.objects:
        if o.type != 'MESH' or not o.name.startswith('MAT_AV'): continue
        m = o.matrix_world; i = m.inverted()
        for v in o.data.vertices:
            w = m @ v.co
            if w.z < 1.20: w.z = 1.20; v.co = i @ w; n += 1
    print('MATS', n, 'sommets releves')

EQUIPAGE = os.path.join('blender', 'equipage', 'PILOTES_DCS.blend')
# argument -> piece montree quand il vaut 1 : tete et casque pour un autre joueur, corps aussi pour le joueur lui-meme (Systems/corps.lua)
VISIBLE_POSTE = {'EQUIPAGE_G_TETE': 7905, 'EQUIPAGE_D_TETE': 7906, 'EQUIPAGE_G_CORPS': 7911, 'EQUIPAGE_D_CORPS': 7912, 'EQUIPAGE_G_CASQUE': 7913, 'EQUIPAGE_D_CASQUE': 7914}
ARRIERE = os.path.join('blender', 'equipage', 'FEMME1_ARRIERE.blend')
MOUVEMENTS_ARRIERE = {'tete_lacet': 1661, 'tete_tangage': 1662, 'tete_gauche_droite': 1663, 'tete_avant_arriere': 1664}
VISIBLE_ARRIERE = {'EQUIPAGE_A1_CORPS': 7916, 'EQUIPAGE_A1_TETE_LOD1': 7917, 'EQUIPAGE_A1_CASQUE_LOD1': 7917}
def visible(o, arg, present=True):
    """present : montre quand l'argument vaut 1 ; sinon cache quand il vaut 1"""
    o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{o.name}')
    for f, v in ((100, not present), (149, not present), (150, present), (200, present)): o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=f)
DECALAGE_POSTE = -1.05   # d'un poste arriere au suivant, vers la queue
VISIBLE_A2 = {'EQUIPAGE_A1_CORPS': 7918, 'EQUIPAGE_A1_TETE_LOD1': 7919, 'EQUIPAGE_A1_CASQUE_LOD1': 7919}   # tete : 1665 a 1668
def equipage_arriere(racine, parent):
    """la femme n° 1, assise aux postes arriere 1 et 2 (fichier de PILOTE-3D). Corps complet : le joueur voit ses mains de pres ; tete et casque en version legere."""
    f = os.path.join(racine, ARRIERE)
    if not os.path.exists(f): print('EQUIPAGE ARRIERE ABSENT'); return []
    with bpy.data.libraries.load(f) as (a, b): b.objects = list(VISIBLE_ARRIERE) + ['EQUIPAGE_A1_OS']
    L = list(b.objects); tout = []
    for o in L: parent.objects.link(o); o['equipage'] = 1
    bpy.context.view_layer.update()
    # poste 2 : memes maillages, autre squelette, ses propres mouvements
    M = {o: o.copy() for o in L}
    for o, c in M.items():
        c.name = o.name.replace('_A1_', '_A2_'); parent.objects.link(c); c['equipage'] = 1
        if o.parent in M: c.parent = M[o.parent]
        else: m = o.matrix_world.copy(); m.translation.x += DECALAGE_POSTE; c.matrix_world = m
        for d in c.modifiers:
            if d.type == 'ARMATURE': d.object = M[d.object]
    for os_, plus, copie in ((L[-1], 0, False), (M[L[-1]], 4, True)):
        for t in os_.animation_data.nla_tracks:   # l'exportateur lit le numero au debut du nom de l'action
            s = t.strips[0]
            if copie: s.action = s.action.copy()
            n = next(n for m, n in MOUVEMENTS_ARRIERE.items() if m in s.action.name) + plus
            s.action.name = s.name = t.name = f'{n}_{next(m for m in MOUVEMENTS_ARRIERE if m in s.action.name)}'
    for o in L[:-1]: visible(o, VISIBLE_ARRIERE[o.name]); M[o].animation_data_clear(); visible(M[o], VISIBLE_A2[o.name])
    for k, arg in ((1, 7916), (2, 7918)): visible(bpy.data.objects[f'CB_CASQUE_{k}'], arg, False)   # le casque pose sur la console : elle le porte
    bpy.context.view_layer.update(); tout = L + list(M.values())
    for o in tout: print('ARRIERE', o.name, [round(v, 3) for v in o.matrix_world.translation], o.parent and o.parent.name, [t.name for t in o.animation_data.nla_tracks])
    return tout
def equipage(racine, parent, poste=False):
    """les deux pilotes (fichier de PILOTE-3D). Au poste : squelettes animes, bras et buste par les arguments du volant, tete par 1641-1644 et 1651-1654.
    Vu du dehors : version legere, figee mains sur le volant (le volant n'y bouge pas non plus)."""
    f = os.path.join(racine, EQUIPAGE)
    if not os.path.exists(f): print('EQUIPAGE ABSENT'); return []
    nom = 'PILOTES' if poste else 'PILOTES_LOD1'
    with bpy.data.libraries.load(f) as (a, b): b.collections = [nom]
    c = b.collections[0]; parent.children.link(c); L = [o for o in c.objects if o.type == 'MESH']; OS = {o.parent for o in L}
    for arm in OS:
        if arm.name not in c.objects: c.objects.link(arm)
    bpy.context.view_layer.update()
    if not poste:
        d = bpy.context.evaluated_depsgraph_get()
        for o in L:
            me = bpy.data.meshes.new_from_object(o.evaluated_get(d), preserve_all_data_layers=True, depsgraph=d); m = o.matrix_world.copy()
            o.modifiers.clear(); o.parent = None; o.data = me; o.matrix_parent_inverse = Matrix.Identity(4); o.matrix_world = m; o.vertex_groups.clear()
        for arm in OS: bpy.data.objects.remove(arm)
    else:
        for o in L:
            arg = VISIBLE_POSTE[o.name]; o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{o.name}')
            for f, v in ((100, False), (149, False), (150, True), (200, True)): o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=f)
        L += list(OS)
    for o in L: o['equipage'] = 1
    print('EQUIPAGE', nom, [o.name for o in L], sum(len(p.vertices) - 2 for o in L if o.type == 'MESH' for p in o.data.polygons), 'triangles'); return L
