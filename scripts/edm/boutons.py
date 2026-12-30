"""Pieces ajoutees a l'export (rien dans le .blend) : fenetres NAV (bleue) et ATT (verte) des boutons IRS, boutons TO/GA des manettes de gaz et leurs zones de clic.
Voyants : NAV 3721 a 3723, ATT 8721 a 8723. Enfoncement des boutons TO/GA : 5560 (gauche) et 5561 (droite)."""
import bpy, bmesh, math
from mathutils import Matrix, Vector

def matiere(nom, couleur):
    m = bpy.data.materials.get(nom)
    if m: return m
    m = bpy.data.materials.new(nom); m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    p.inputs['Base Color'].default_value = (0.002, 0.002, 0.002, 1); p.inputs['Emission Color'].default_value = (*couleur, 1); p.inputs['Emission Strength'].default_value = 1
    return m

def poser(col, nom, bm, mat, parent, repere):
    """Objet enfant de parent ; bm est dessine dans le repere (x = droite, y = haut, z = vers le pilote)."""
    me = bpy.data.meshes.new(nom); bm.to_mesh(me); bm.free()
    uv = me.uv_layers.new(name='UVMap')
    for b in me.loops: uv.data[b.index].uv = [k * 40 for k in me.vertices[b.vertex_index].co[:2]]
    me.materials.append(mat); o = bpy.data.objects.new(nom, me); col.objects.link(o)
    o.parent = parent; o.matrix_parent_inverse = parent.matrix_world.inverted(); o.matrix_world = repere
    return o

def plaque(l, h, y, z):
    bm = bmesh.new(); q = [bm.verts.new((a * l / 2, y + b * h / 2, k)) for k in (z, 0) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    bm.faces.new(q[:4])
    for i in range(4): j = (i + 1) % 4; bm.faces.new((q[i], q[i + 4], q[j + 4], q[j]))
    return bm

def texte(mot, haut, y, z, large=1.0):
    """Lettres en maillage, centrees ; haut = hauteur des capitales."""
    c = bpy.data.curves.new('T_' + mot, 'FONT'); c.body = mot; c.font = bpy.data.fonts.load('C:/Windows/Fonts/framd.ttf', check_existing=True); c.resolution_u = 3
    o = bpy.data.objects.new('T_' + mot, c); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bm = bmesh.new(); bm.from_mesh(me)
    bpy.data.objects.remove(o); bpy.data.curves.remove(c); bpy.data.meshes.remove(me)
    lo = [min(v.co[i] for v in bm.verts) for i in (0, 1)]; hi = [max(v.co[i] for v in bm.verts) for i in (0, 1)]; k = haut / (hi[1] - lo[1])
    for v in bm.verts: v.co = ((v.co.x - (lo[0] + hi[0]) / 2) * k * large, (v.co.y - (lo[1] + hi[1]) / 2) * k + y, z)
    return bm

def irs(col):
    bleu, vert = matiere('INT_BLEU_LAMPE', (0.02, 0.22, 1.0)), matiere('INT_VERT_IRS_LAMPE', (0.05, 1.0, 0.12))
    faits, propre = [], None
    n = Vector((-0.33545, 0, -0.94206)); u = Vector((-0.94206, 0, 0.33545)); d = u.cross(n)     # face vers le pilote, haut des lettres vers l'arriere (tete levee)
    for i in (1, 2, 3):
        b = bpy.data.objects.get(f'CK_CALAGE_IRS_{i}')
        if not b: continue   # nouveau plafond : pas de bouton de calage (cockpit/virtuelles.json)
        if not propre:   # sans la barre blanche ; ce maillage sert aussi a d'autres boutons, d'ou la copie
            propre = b.data.copy(); g = [k for k, m in enumerate(propre.materials) if m and m.name == 'INT_GRAVURE']
            bm = bmesh.new(); bm.from_mesh(propre); bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index in g], context='FACES'); bm.to_mesh(propre); bm.free()
        b.data = propre
        r = b.matrix_world @ Matrix.Translation(Vector((-2.345, 0, -6.595)) / 1000) @ Matrix((d, u, n)).transposed().to_4x4()
        for mot, y, mat, arg in (('NAV', 0.00205, bleu, 3720 + i), ('ATT', -0.00205, vert, 8720 + i)):
            o = poser(col, f'IRS_{i}_{mot}', plaque(0.0094, 0.0036, y, 0.00035), mat, b, r); o['lampe'] = arg
            faits += [o, poser(col, f'IRS_{i}_{mot}_TEXTE', texte(mot, 0.0023, y, 0.00050), bpy.data.materials['INT_PANNEAU'], b, r)]
    return faits

# Manettes (scripts/blender/poste/pylone.py) : un barillet couche par manette. Automanette : le poussoir au fond de son bout exterieur, deja modele. TO/GA : ajoute ici, sur le barillet, face au pilote.
AXE_X, AXE_Z, RAYON, DEMI = 11.4168, -0.1664, 0.0250, 0.0342     # barillets au ralenti
POIGNEES = {'G': (0.0114, 1), 'D': (-0.0584, -1)}     # y du milieu du barillet, cote du bout exterieur
VERS_PILOTE = Vector((-0.60, 0, 0.80))
def repere_poignee(y, dehors, r):
    n = dehors.normalized(); d = Vector((0, -1, 0)); u = n.cross(d)
    return Matrix.Translation(Vector((AXE_X, y, AXE_Z)) + n * r) @ Matrix((d, u, n)).transposed().to_4x4()
def y_toga(c): y, s = POIGNEES[c]; return y - s * 0.012     # moitie interieure, a cote de la rainure du milieu

def toga(col):
    faits = []; M = bpy.data.materials
    for i, c in enumerate(POIGNEES):
        g = bpy.data.objects['CK_MANETTE_GAZ_' + c]; r = repere_poignee(y_toga(c), VERS_PILOTE, RAYON - 0.0010)
        def rond(rayon, bas, haut, chanfrein):
            bm = bmesh.new(); N = 24; a = [(rayon, bas), (rayon, haut - chanfrein), (rayon - chanfrein, haut)]
            q = [[bm.verts.new((k * math.cos(2 * math.pi * j / N), k * math.sin(2 * math.pi * j / N), z)) for j in range(N)] for k, z in a]; bm.faces.new(q[2])
            for s, t in zip(q, q[1:]):
                for j in range(N): bm.faces.new((s[j], s[(j + 1) % N], t[(j + 1) % N], t[j])).smooth = True
            return bm
        faits.append(poser(col, f'TOGA_{c}_BAGUE', rond(0.0046, -0.004, 0.0028, 0.0005), M['INT_METAL'], g, r))
        bouton = poser(col, f'TOGA_{c}', rond(0.0038, 0, 0.0046, 0.0005), M['INT_BOUTON'], g, r); faits.append(bouton)
        bpy.context.view_layer.update()
        faits.append(poser(col, f'TOGA_{c}_TEXTE', texte('TO', 0.0019, 0.00125, 0.00475), M['INT_GRAVURE'], bouton, r))
        faits.append(poser(col, f'TOGA_{c}_TEXTE2', texte('GA', 0.0019, -0.00125, 0.00475), M['INT_GRAVURE'], bouton, r))
        a = bouton.animation_data_create(); a.action = bpy.data.actions.new(f'{5560 + i}_TOGA_{c}'); depart = bouton.location.copy(); axe = (bouton.matrix_basis.to_3x3() @ Vector((0, 0, 1))).normalized()
        for f, k in ((100, 0), (200, 0.0014)): bouton.location = depart - axe * k; bouton.keyframe_insert('location', frame=f)
        bouton.location = depart
    return faits

PIVOT_X, PIVOT_Z, COURSE = 11.516, -0.3068, 38.0     # axe des manettes, degres du ralenti a fond (animations 1518 et 1520)
CRANS_TOGA, CRANS_AT = 13, 5     # zones le long de la course ; memes nombres dans clickabledata.lua et Systems/touches.lua
def zones(col, oeil):
    """PTR_TOGA_x_kk et PTR_AT_x_k : DCS garde une zone a sa place du chargement, meme posee sur une piece mobile. D'ou des zones fixes tout le long de la course ; touches.lua ne garde que celle ou se trouve la manette. Echelle = demi-taille."""
    faits = []; recul = Matrix.Translation(-Vector(oeil)); bpy.context.view_layer.update()
    for c, (y, s) in POIGNEES.items():
        bout = Matrix.Translation(Vector((AXE_X, y + s * (DEMI - 0.0035), AXE_Z)))     # tout le bout exterieur du barillet, visible des deux places
        for nom, n, m, k in (('PTR_TOGA_' + c + '_%02d', CRANS_TOGA, repere_poignee(y_toga(c), VERS_PILOTE, RAYON + 0.0020), (0.0050, 0.0050, 0.0030)), ('PTR_AT_' + c + '_%d', CRANS_AT, bout, (0.0250, 0.0045, 0.0250))):
            for i in range(n):
                p = Matrix.Translation((PIVOT_X, 0, PIVOT_Z)); tour = p @ Matrix.Rotation(math.radians(COURSE * i / (n - 1)), 4, 'Y') @ p.inverted()
                e = bpy.data.objects.new(nom % (i + 1), None); col.objects.link(e); e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'
                e.matrix_basis = recul @ tour @ m @ Matrix.Diagonal((*k, 1)); faits.append(e)
    for c in 'GD':   # centre du volant (demander les commandes) : juste le moyeu, derrière la planchette quand elle est posée dessus
        g = bpy.data.objects['CK_VOLANT_' + c]; e = bpy.data.objects.new(f'PTR_VOLANT_{c}_CENTRE', None); col.objects.link(e); e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'
        o = g.matrix_world.translation; e.parent = g; e.matrix_parent_inverse = g.matrix_world.inverted()
        e.matrix_world = Matrix.Translation(o + Vector((-0.018, 0, 0.004))) @ Matrix.Diagonal((0.012, 0.050, 0.043, 1)); faits.append(e); print('ZONE VOLANT', c, [round(x, 3) for x in o])
    return faits
