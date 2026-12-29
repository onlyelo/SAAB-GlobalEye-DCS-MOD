"""Cabine complete du poste (salle de repos, entree, fond ferme) et equipage du modele exterieur : appele par exporter.py."""
import bpy, bmesh, math, os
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

EQUIPAGE = os.path.join('blender', 'equipage', 'COMPLET_PILOTES.blend')
# argument -> piece montree quand il vaut 1 : tete et casque pour un autre joueur, corps aussi pour le joueur lui-meme (Systems/corps.lua)
import fils   # casques a mettre soi-meme et fil souple
import jambes   # hanches, genoux et chevilles des deux pilotes
VISIBLE_POSTE = {'EQUIPAGE_G_TETE': 7905, 'EQUIPAGE_D_TETE': 7906, 'EQUIPAGE_G_BOUCHE': 7905, 'EQUIPAGE_D_BOUCHE': 7906, 'EQUIPAGE_G_CORPS': 7911, 'EQUIPAGE_D_CORPS': 7912, 'EQUIPAGE_G_CASQUE': 7913, 'EQUIPAGE_D_CASQUE': 7914}
# postes arriere occupes : fichier de PILOTE-3D, argument du corps, argument de la tete, premier des 4 arguments de la tete
ARRIERE = {1: ('COMPLET_A1.blend', 7916, 7917, 1661), 2: ('COMPLET_A2.blend', 7918, 7919, 1665), 5: ('COMPLET_A5.blend', 7938, 7939, 1669),
    3: ('COMPLET_A3.blend', 7974, 7975, 1673), 4: ('COMPLET_A4.blend', 7976, 7977, 1677)}
FUMEE = 7940   # cigare de l'homme n° 3 : un tour de fumee de 0 a 1 (Systems/corps.lua)
VIE = {1: 4400, 2: 4500, 3: 4600, 4: 4700, 5: 4800}   # premier des arguments de vie de chacun (cockpit/equipage_actions.json) : + 6 = mettre son casque
CASQUE_PILOTES = {'G': (4206, .30, .80), 'D': (4306, .31, .82)}   # meme chose pour les pilotes : argument, casque pris, casque mis
CASQUE_PRIS, CASQUE_MIS = .28, .78   # mouvement + 6 : casque accroche avant, en main entre les deux, sur la tete apres (Systems/corps.lua)
CIGARE = {'CIGARE_FUMANT': 4890, 'FUMEE': 4890, 'CIGARE_MAIN': 4891, 'FUMEE_MAIN': 4891, 'FUMEE_BOUFFEE': 4892}   # au cendrier, en main, fumee soufflee (Systems/corps.lua)
PIECES = {1: ('CARNET', 'STYLO'), 2: ('CARNET', 'STYLO'), 3: ('TASSE',), 4: ('TASSE',), 5: ('CENDRIER', 'CIGARES', 'FUMEE_OS') + tuple(CIGARE)}   # pieces en plus : carnet et stylo (caches quand la planchette est sortie), tasse, cendrier et cigares toujours la
MOUVEMENTS_ARRIERE = ('tete_lacet', 'tete_tangage', 'tete_gauche_droite', 'tete_avant_arriere')
def visible(o, arg, present=True):
    """present : montre quand l'argument vaut 1 ; sinon cache quand il vaut 1"""
    o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{o.name}')
    for f, v in ((100, not present), (149, not present), (150, present), (200, present)): o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=f)
def visible_plage(o, arg, a, b, dedans=True):
    """montre (ou cache, dedans=False) la piece quand l'argument est entre a et b, de 0 a 1 : casque accroche, en main, tasse, cigare"""
    o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{o.name}'); a, b = round(100 + 100 * a), round(100 + 100 * b)
    cles = ([(100, not dedans), (a - 1, not dedans)] if a > 100 else []) + [(a, dedans)] + ([(b - 1, dedans), (b, not dedans), (200, not dedans)] if b < 200 else [(200, dedans)])
    for f, v in cles: o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=f)
TETES = {5: 'TETE'}   # Bernard : tete complete, ses meches blanches sont trop epaisses en version legere (111 000 triangles au lieu de 19 000)
def equipage_arriere(racine, parent):
    """les personnes assises aux postes arriere, chacune dans son fichier de PILOTE-3D, deja posee a sa place. Corps complet : le joueur voit ses mains de pres ; tete et casque en version legere."""
    tout = []
    for poste, (fichier, corps, tete, debut) in ARRIERE.items():
        f = os.path.join(racine, 'blender', 'equipage', fichier); q = f'EQUIPAGE_A{poste}_'
        if not os.path.exists(f): raise SystemExit('EQUIPAGE ARRIERE ABSENT ' + f)
        connues = {m.name for m in bpy.data.materials}
        with bpy.data.libraries.load(f) as (a, b): b.objects = [q + 'CORPS', q + TETES.get(poste, 'TETE_LOD1'), q + 'CASQUE_LOD1', q + 'OS', q + 'BOUCHE', q + 'CASQUE_MAIN'] + [q + n for n in PIECES.get(poste, ())]
        L = list(b.objects)
        if None in L: raise SystemExit('EQUIPAGE INCOMPLET ' + f)
        for o in L: parent.objects.link(o); o['equipage'] = 1
        for o in L[:3] + L[4:]:   # tenue et casque communs : une seule matiere pour tous
            for t in o.material_slots:
                n = t.material.name.rsplit('.', 1)[0] if t.material.name[-4:-3] == '.' else t.material.name
                if n in connues: t.material = bpy.data.materials[n]
            if o in L[6:]:
                if o.name[len(q):] in CIGARE: visible(o, CIGARE[o.name[len(q):]])
                elif o.name[len(q):] in ('CARNET', 'STYLO'): visible_plage(o, 7985 + poste, 0, .25)   # la planchette prend leur place
            elif o is L[5]: visible_plage(o, VIE[poste] + 6, CASQUE_PRIS, CASQUE_MIS)
            else: visible(o, corps if o is L[0] else tete if o in (L[1], L[4]) else fils.SUR_LA_TETE[f'A{poste}'])
        for t in L[3].animation_data.nla_tracks:   # l'exportateur lit le numero au debut du nom de l'action
            st = t.strips[0]
            if st.action.name[:4].isdigit(): continue
            k = next(i for i, m in enumerate(MOUVEMENTS_ARRIERE) if m in st.action.name); st.action.name = st.name = t.name = f'{debut + k}_{MOUVEMENTS_ARRIERE[k]}'
        tout += L + fils.fil(racine, parent, f'A{poste}', L[2])
        for o in L[6:]:
            if o.type == 'ARMATURE':
                for t in o.animation_data.nla_tracks: st = t.strips[0]; st.action.name = st.name = t.name = f'{FUMEE}_fumee'
    bpy.context.view_layer.update()
    for o in tout: print('ARRIERE', o.name, [round(v, 3) for v in o.matrix_world.translation], [m.name for m in o.data.materials] if o.type == 'MESH' else '', o.parent and o.parent.name, [t.name for t in o.animation_data.nla_tracks] if o.animation_data else '')
    return tout
CLICS = {'CAFE_OP3': ('EQUIPAGE_A3_TASSE',), 'CAFE_OP4': ('EQUIPAGE_A4_TASSE',), 'CIGARE_OP5': ('EQUIPAGE_A5_CENDRIER', 'EQUIPAGE_A5_CIGARE_FUMANT'), 'BOITE_CIGARES_OP5': ('EQUIPAGE_A5_CIGARES',)}
def zones(col):
    """PTR_x sur les tasses, le cendrier et la boite a cigares, a leur place de repos. Echelle = demi-taille, 1 cm de marge."""
    faits = []
    for nom, objets in CLICS.items():
        P = [o.matrix_world @ v.co for o in (bpy.data.objects[n] for n in objets) for v in o.data.vertices]
        a = [min(p[k] for p in P) for k in range(3)]; b = [max(p[k] for p in P) for k in range(3)]
        e = bpy.data.objects.new('PTR_' + nom, None); col.objects.link(e); e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'; e.parent = bpy.data.objects['POSTE']
        e.matrix_world = Matrix.LocRotScale(Vector([(a[k] + b[k]) / 2 for k in range(3)]), None, Vector([(b[k] - a[k]) / 2 + .01 for k in range(3)])); faits.append(e)
        print('CLIC', nom, [round(v, 3) for v in e.matrix_world.translation], [round(v, 3) for v in e.matrix_world.to_scale()])
    return faits
def souris():
    """la souris de chaque operateur suit sa main (argument du poste + 21, de -1 a 1 ; formule de PILOTE-3D)"""
    for poste, debut in VIE.items():
        o = bpy.data.objects[f'SOURIS_{poste}']; M = o.matrix_world.copy(); pivot = Matrix.Translation((4.2 - 1.05 * (poste - 1) + .26, .61, 0))
        o.rotation_mode = 'QUATERNION'; o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{debut + 21}_{o.name}')
        for f, m in ((0, -1), (100, 0), (200, 1)):
            N = Matrix.Translation((.0125 * m, .0085 * m, 0)) @ pivot @ Matrix.Rotation(math.radians(-3 * m), 4, 'Z') @ pivot.inverted() @ M
            o.location, o.rotation_quaternion = N.translation, N.to_quaternion()
            for v in ('location', 'rotation_quaternion'): o.keyframe_insert(v, frame=f)
        for c in o.animation_data.action.fcurves:
            for k in c.keyframe_points: k.interpolation = 'LINEAR'
def prenoms(racine, parent):
    """post-it des cinq operateurs et plaques gravees des deux pilotes (PILOTE-3D), deja a leur place, sans argument"""
    tout = []
    for fichier, noms in (('POSTITS_ARRIERE.blend', [f'EQUIPAGE_A{i}_POSTIT' for i in range(1, 6)]), ('ETIQUETTES_PILOTES.blend', ['EQUIPAGE_G_ETIQUETTE', 'EQUIPAGE_D_ETIQUETTE'])):
        with bpy.data.libraries.load(os.path.join(racine, 'blender', 'equipage', fichier)) as (a, b): b.objects = [n for n in a.objects if n in noms]
        if len(b.objects) != len(noms): raise SystemExit('PRENOMS INCOMPLETS ' + fichier)
        tout += list(b.objects)
    for o in tout: parent.objects.link(o); o['equipage'] = 1
    bpy.context.view_layer.update()
    for o in tout: print('ARRIERE', o.name, [round(v, 3) for v in o.matrix_world.translation], [m.name for m in o.data.materials])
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
            if o.name.endswith('_CASQUE_MAIN'): visible_plage(o, *CASQUE_PILOTES[o.name[9]]); continue
            arg = VISIBLE_POSTE[o.name]; o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{o.name}')
            for f, v in ((100, False), (149, False), (150, True), (200, True)): o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=f)
        L += list(OS)
        for c in 'GD': jambes.jambes(bpy.data.objects[f'EQUIPAGE_{c}_OS'], [bpy.data.objects[f'EQUIPAGE_{c}_CORPS']], c)
        for c in 'GD': L += fils.fil(racine, parent, c, bpy.data.objects[f'EQUIPAGE_{c}_CASQUE'])
    for o in L: o['equipage'] = 1
    print('EQUIPAGE', nom, [o.name for o in L], sum(len(p.vertices) - 2 for o in L if o.type == 'MESH' for p in o.data.polygons), 'triangles'); return L
