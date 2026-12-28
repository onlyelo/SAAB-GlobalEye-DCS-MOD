"""Pieces ajoutees a l'export (rien dans le .blend) : fenetres NAV (bleue) et ATT (verte) des boutons IRS, boutons TO/GA des manettes de gaz et leurs zones de clic.
Voyants : NAV 3721 a 3723, ATT 8721 a 8723. Enfoncement des boutons TO/GA : 5560 (gauche) et 5561 (droite). Touches PREV WPT et NEXT WPT des claviers du FMS : 5564 a 5567. Interrupteurs INTERCOM : 7996 et 7997."""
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
        b = bpy.data.objects[f'CK_CALAGE_IRS_{i}']
        if not propre:   # sans la barre blanche ; ce maillage sert aussi a d'autres boutons, d'ou la copie
            propre = b.data.copy(); g = [k for k, m in enumerate(propre.materials) if m and m.name == 'INT_GRAVURE']
            bm = bmesh.new(); bm.from_mesh(propre); bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index in g], context='FACES'); bm.to_mesh(propre); bm.free()
        b.data = propre
        r = b.matrix_world @ Matrix.Translation(Vector((-2.345, 0, -6.595)) / 1000) @ Matrix((d, u, n)).transposed().to_4x4()
        for mot, y, mat, arg in (('NAV', 0.00205, bleu, 3720 + i), ('ATT', -0.00205, vert, 8720 + i)):
            o = poser(col, f'IRS_{i}_{mot}', plaque(0.0094, 0.0036, y, 0.00035), mat, b, r); o['lampe'] = arg
            faits += [o, poser(col, f'IRS_{i}_{mot}_TEXTE', texte(mot, 0.0023, y, 0.00050), bpy.data.materials['INT_PANNEAU'], b, r)]
    return faits

# Manettes : le bouton rouge existe deja (automanette). TO/GA est a l'autre bout de la poignee, face au pilote.
AXE_X, AXE_Z, ROUGE = 11.4060, -0.2345, Vector((11.3942, 0, -0.2433))
POIGNEES = {'G': (0.0375, 0.0085), 'D': (-0.0475, -0.0185)}     # y du bouton rouge, y du bouton TO/GA
def repere_poignee(y, dehors, r):
    n = dehors.normalized(); d = Vector((0, -1, 0)); u = n.cross(d)
    return Matrix.Translation(Vector((AXE_X, y, AXE_Z)) + n * r) @ Matrix((d, u, n)).transposed().to_4x4()

def toga(col):
    faits = []; M = bpy.data.materials
    for i, (c, (_, y)) in enumerate(POIGNEES.items()):
        g = bpy.data.objects['CK_MANETTE_GAZ_' + c]; r = repere_poignee(y, Vector((-0.966, 0, 0.259)), 0.0105)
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

# Claviers du FMS : deux touches larges sous la derniere rangee (point precedent, point suivant). Legendes : INT_TOUCHES, ligne 9 (outils/textures/touches.mjs).
TOUCHES_FMS = [(f'{c}_{m}', y - 0.0195 * k, 5564 + 2 * i + j) for i, (c, y) in enumerate((('G', 0.158), ('D', -0.158))) for j, (m, k) in enumerate((('PREV', -1), ('NEXT', 1)))]
def repere_clavier(y, h=0):
    n = Vector((-0.11494, 0, 0.99337)).normalized(); d = Vector((0, -1, 0)); u = n.cross(d)
    return Matrix.Translation(Vector((11.6203, y, -0.2428)) + n * h) @ Matrix((d, u, n)).transposed().to_4x4()

def fms(col):
    faits = []; M = bpy.data.materials; ancre = bpy.data.objects['PYLONE_CENTRAL']; L, H, B = 0.0360, 0.0098, 0.0009      # largeur, hauteur, chanfrein (m)
    for nom, y, arg in TOUCHES_FMS:
        r = repere_clavier(y); bm = bmesh.new()
        t = [[bm.verts.new((a * (L / 2 - e), b * (H / 2 - e), z)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for e, z in ((0, -0.0015), (0, 0.0012), (B, 0.0019))]
        for s, q in zip(t, t[1:]):
            for i in range(4): j = (i + 1) % 4; bm.faces.new((s[i], s[j], q[j], q[i]))
        corps = poser(col, 'FMS_' + nom, bm, M['INT_BOUTON'], ancre, r); corps.parent = None; corps.matrix_world = r; bpy.context.view_layer.update()   # sans parent, comme les autres touches
        bm = bmesh.new(); l, h = L / 2 - B, H / 2 - B; bm.faces.new([bm.verts.new((a * l, b * h, 0.0019)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
        dessus = poser(col, 'FMS_' + nom + '_DESSUS', bm, M['INT_TOUCHES'], corps, r); dessus['retro'] = 8005
        u0 = (4 if nom.endswith('PREV') else 7) * 256; k = 750 / (2 * l)      # points de l'image par metre
        for b in dessus.data.loops:
            p = dessus.data.vertices[b.vertex_index].co; dessus.data.uv_layers.active.data[b.index].uv = ((u0 + 384 + p.x * k) / 4096, 1 - (9.5 * 256 - p.y * k) / 4096)
        a = corps.animation_data_create(); a.action = bpy.data.actions.new(f'{arg}_FMS_{nom}'); depart = corps.location.copy(); axe = (corps.matrix_basis.to_3x3() @ Vector((0, 0, 1))).normalized()
        for f, k in ((100, 0), (200, 0.0010)): corps.location = depart - axe * k; corps.keyframe_insert('location', frame=f)
        corps.location = depart; faits += [corps, dessus]
    return faits

# Interrupteur INTERCOM des panneaux lateraux, a la suite de MIC et SPKR : leur modele, 35 mm plus loin. En bas : tout l'avion ; en haut : le poste de pilotage seul (Systems/radio.lua).
INTER = {'G': (1, 7996, 'PL_VTH'), 'D': (-1, 7997, 'PL_VTH_D')}
def panneau_lateral(s):   # plan du panneau (scripts/blender/60_etape3.py)
    a = math.radians(10); return Matrix.Translation((11.815, s * 0.815, 0.115)) @ Matrix.Rotation(math.radians(s * 37), 4, 'Z') @ Matrix(((0, math.sin(a), -math.cos(a)), (-1, 0, 0), (0, math.cos(a), math.sin(a)))).to_4x4()
def ecart_inter(s): F = panneau_lateral(s).to_3x3(); return F @ Vector((s * 0.035, 0, 0))
def intercom(col):
    faits = []; M = bpy.data.materials
    for c, (s, arg, mat) in INTER.items():
        m = bpy.data.objects[f'CK_LAT_{c}_HAUT_PARLEUR']; o = m.copy(); o.name = f'CK_LAT_{c}_INTERCOM'; col.objects.link(o); o.location = m.location + ecart_inter(s); o['arg'] = arg; o['clic'] = f'PTR_LAT_{c}_INTERCOM'
        a = m.animation_data.action.copy(); a.name = f'{arg}_{o.name}'; o.animation_data.action = a
        if not o.animation_data.action_slot: o.animation_data.action_slot = a.slots[0]
        F = panneau_lateral(s); x, y = -s * 0.025, -0.045; bm = bmesh.new()
        for mot, dy, h in (('INTERCOM', 0.0158, 0.0024), ('COCKPIT', 0.0116, 0.0019), ('ALL', -0.0165, 0.0019)):
            t = texte(mot, h, dy, 0.0042); me = bpy.data.meshes.new('T'); t.to_mesh(me); t.free(); bm.from_mesh(me); bpy.data.meshes.remove(me)
        q = [bm.verts.new(v) for v in ((-0.0125, 0.03085, 0.0042), (0.0125, 0.03085, 0.0042), (0.0125, 0.0312, 0.0042), (-0.0125, 0.0312, 0.0042))]; bm.faces.new(q)   # prolonge le trait AUDIO
        for f in bm.faces:
            f.normal_update()
            if f.normal.z < 0: f.normal_flip()
        def tour(pr, n, mi, lis=True):   # meme embase et meme ecrou que les autres bascules (scripts/blender/164_etape3.py)
            an = [[bm.verts.new((r * math.cos(2 * math.pi * (i + .5) / n), r * math.sin(2 * math.pi * (i + .5) / n), h)) for i in range(n)] if r > 1e-6 else [bm.verts.new((0, 0, h))] for r, h in pr]
            for k, (A, B) in enumerate(zip(an, an[1:])):
                for i in range(n):
                    j = (i + 1) % n; f = bm.faces.new((A[i], A[j], B[0]) if len(B) == 1 else (A[i], A[j], B[j], B[i])); f.material_index = mi[k] if isinstance(mi, list) else mi; f.smooth = lis
        tour([(.0080, .0038), (.0080, .0045), (.0076, .0048), (.0060, .0048)], 28, 1)
        tour([(.0070, .0046), (.0070, .0068), (.0064, .0073), (.0050, .0073)], 6, 1, False)
        tour([(.0059, .0060), (.0059, .0084), (.0056, .0088), (.0052, .0088), (.0049, .0076), (0, .0072)], 24, [1, 1, 1, 2, 2])
        me = bpy.data.meshes.new(f'INTERCOM_{c}'); bm.to_mesh(me); bm.free(); me.transform(F @ Matrix.Translation((x, y, 0)))
        uv = me.uv_layers.new(name='UVMap')
        for b in me.loops: uv.data[b.index].uv = [k * 20 for k in me.vertices[b.vertex_index].co[1:]]
        for n in (mat, 'INT_METAL', 'INT_NOIR'): me.materials.append(M[n])
        g = bpy.data.objects.new(f'INTERCOM_{c}_GRAVURES', me); col.objects.link(g); faits += [o, g]
    return faits

def zones(col, oeil):
    """PTR_TOGA_x et PTR_AT_x : suivent la manette. Echelle = demi-taille."""
    faits = []; recul = Matrix.Translation(-Vector(oeil)); bpy.context.view_layer.update()
    for c, (rouge, y) in POIGNEES.items():
        g = bpy.data.objects['CK_MANETTE_GAZ_' + c]; dr = Vector((-0.803, 0, -0.596))
        for nom, m, k in (('PTR_TOGA_' + c, repere_poignee(y, Vector((-0.966, 0, 0.259)), 0.0135), 0.0047), ('PTR_AT_' + c, repere_poignee(rouge, dr, 0.0140), 0.0042)):
            e = bpy.data.objects.new(nom, None); col.objects.link(e); e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'
            e.parent = g; e.matrix_parent_inverse = g.matrix_world.inverted(); e.matrix_world = recul @ m @ Matrix.Diagonal((k, k, 0.003, 1)); faits.append(e)
    for c in 'GD':   # centre du volant (demander les commandes) : juste le moyeu, derrière la planchette quand elle est posée dessus
        g = bpy.data.objects['CK_VOLANT_' + c]; e = bpy.data.objects.new(f'PTR_VOLANT_{c}_CENTRE', None); col.objects.link(e); e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'
        o = g.matrix_world.translation; e.parent = g; e.matrix_parent_inverse = g.matrix_world.inverted()
        e.matrix_world = Matrix.Translation(o + Vector((-0.018, 0, 0.004))) @ Matrix.Diagonal((0.012, 0.042, 0.036, 1)); faits.append(e); print('ZONE VOLANT', c, [round(x, 3) for x in o])
    for c, (s, _, _) in INTER.items():
        g, q = bpy.data.objects[f'CK_LAT_{c}_INTERCOM'], bpy.data.objects[f'PTR_LAT_{c}_HAUT_PARLEUR']; e = bpy.data.objects.new(f'PTR_LAT_{c}_INTERCOM', None); col.objects.link(e); e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'
        e.parent = g; e.matrix_parent_inverse = g.matrix_world.inverted(); e.matrix_world = Matrix.Translation(ecart_inter(s)) @ q.matrix_world; faits.append(e)
    for nom, y, _ in TOUCHES_FMS:
        e = bpy.data.objects.new('PTR_CLAVIER_' + nom, None); col.objects.link(e); e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'
        e.parent = bpy.data.objects['POSTE']; e.matrix_world = recul @ repere_clavier(y, 0.0015) @ Matrix.Diagonal((0.0185, 0.0052, 0.004, 1)); faits.append(e)
    return faits
