import math
"""Export de l'avion au format DCS (EDM). Blender 4.5 :
  blender.exe -b blender/globaleye_edm.blend --python scripts/edm/exporter.py -- exterieur|cockpit|collision
Modeles allégés et epave (scripts/edm/lod.py), apres exterieur : -- lod1|lod2|lod3|epave|bout_g|bout_d
Travaille en memoire sur la copie d'export : le .blend n'est pas enregistre."""
import bpy, bmesh, sys, os, re, time, json
from mathutils import Vector, Matrix

QUOI = sys.argv[sys.argv.index('--') + 1]
NIVEAU = QUOI if QUOI in ('lod1', 'lod2', 'lod3', 'epave', 'bout_g', 'bout_d') else ''   # modele allege : meme chemin que l'exterieur
if NIVEAU: QUOI = 'exterieur'
RACINE = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
SORTIE = os.path.join(RACINE, 'mod', 'Shapes')
NOM = 'GlobalEye_FR'
PREFIXE = 'gefr_'
OEIL = (11.10, 0.53, 0.61)      # oeil du pilote gauche (repere Blender) = origine du modele du poste ; meme point dans mod/Views.lua et mainpanel_init.lua
CLARTE_POSTE = 2.5   # ecrans et inscriptions du poste : lisibles en plein jour (juge en jeu)
ECRANS_ACTIFS = ('ECRAN_1', 'ECRAN_2', 'ECRAN_3', 'ECRAN_4', 'ECRAN_SECOURS', 'ECRAN_LAT_G', 'ECRAN_LAT_D', 'AFF_PA_1', 'AFF_PA_2', 'AFF_PA_3', 'AFF_PA_4', 'AFF_RADIO_G', 'AFF_RADIO_D', 'ECRAN_OP_1', 'ECRAN_OP_2', 'ECRAN_OP_3', 'ECRAN_OP_4', 'ECRAN_OP_5') + tuple('AFF_OP_%s_%d' % (g, i) for g in ('HAUT', 'CHRONO', 'RADIO', 'INTER') for i in range(1, 6))   # ecrans dessines par le jeu : dalle noire au lieu de l'image fixe
# Le jeu n'arrete pas ces lumieres aux parois : une lampe ronde eclairait l'aile, la cabine et le poste a travers la coque. Chaque feu devient un projecteur tourne vers le vide : direction, ouverture en degres.
VERS_DEHORS = {'LUM_BALISE_BAS': ((0, 0, -1), 160), 'LUM_BALISE_HAUT': ((0, 0, 1), 160), 'LUM_NAV_G': ((.55, .83, 0), 150), 'LUM_NAV_D': ((.55, -.83, 0), 150), 'LUM_NAV_AR_G': ((-1, .25, 0), 140), 'LUM_NAV_AR_D': ((-1, -.25, 0), 140),
    'LUM_NAV_QUEUE': ((-1, 0, -.35), 100), 'LUM_ECLAT_G': ((0, 1, 0), 160), 'LUM_ECLAT_D': ((0, -1, 0), 160)}
CABINE_VUE_DU_DEHORS = 1.7   # portee des lampes de cabine sur le modele exterieur : sous la distance aux ailes
BAISSE = {'LUM_ATT': 3.5, 'LUM_TRAIN': 2, 'LUM_ROULAGE': 1.2, 'LUM_AILE': 3, 'LUM_NAV_AR': .25, 'LUM_NAV_QUEUE': .25, 'LUM_NAV': .16}  # puissance divisee ; sous 1 : renforcee (feux de navigation). Le premier nom qui convient compte
# Phares vus trop hauts et trop courts en jeu (29/12/2026) : la piste ne s'eclairait qu'au toucher. Nom : portee (m), site voulu train sorti (degres sous l'axe de l'avion), ouverture (degres)
PHARES = {'LUM_ATT': (700, 10, 28), 'LUM_TRAIN': (300, 6.5, 44), 'LUM_ROULAGE': (140, 10, 66)}
PORTEE_NAV = {'LUM_NAV_AR': 30, 'LUM_NAV_QUEUE': 30, 'LUM_NAV': 45}
SITE_TRAIN = 1.72   # site d'origine des phares de la jambe avant, train sorti (scripts/blender/205_consoles_train.py)
# Rétroéclairage : une valeur par zone (jauges RETRO_* de mainpanel_init.lua, calculées par Systems/eclairage.lua)
RETRO = {'PLANCHE_G': 8001, 'PLANCHE_D': 8002, 'BANDEAU': 8003, 'PLAFOND': 8004, 'PYLONE': 8005}   # consoles : 8011 à 8015
RETRO_FORCE = 1.6   # molette à fond, par rapport à l'ancienne force fixe
def zone(o, m):
    x = re.match(r'(?:CB_OP|CONSOLE_|CLAVIER_)(\d)', o.name)
    if x: return 8010 + int(x.group(1))
    for debut, z in (('PL_BANDEAU', 'BANDEAU'), ('PL_VTH_D', 'PLANCHE_D'), ('PL_COLONNE_TRAIN', 'PLANCHE_D'), ('PL_LATERAL_DROIT', 'PLANCHE_D'), ('PL_PLAFOND', 'PLAFOND'), ('PL_PYLONE', 'PYLONE'), ('PL_', 'PLANCHE_G')):
        if m.startswith(debut): return RETRO[z]
    a = int(o.get('arg') or 0)
    if 9200 <= a < 9300: return RETRO['BANDEAU']        # commandes neuves du poste (scripts/blender/poste)
    if 9350 <= a < 9400: return RETRO['PLAFOND']
    if 9400 <= a < 9450: return RETRO['PYLONE']
    if a >= 1700 and a < 1800: return RETRO['PLAFOND']
    if a >= 1100 and a < 1600: return RETRO['PYLONE']
    if a >= 1040 and a < 1100: return RETRO['BANDEAU']
    if a >= 1000: return RETRO['PLANCHE_D' if o.matrix_world.translation.y < 0 else 'PLANCHE_G']
    return -1
def retro(m): return m.startswith('PL_') or m in ('INT_TOUCHES', 'INT_POUSSOIRS')
def eclater(o):
    # un panneau porte les gravures de plusieurs zones : une pièce par gravure, chacune avec sa molette
    noms = [s.material.name if s.material else '' for s in o.material_slots]
    pl = [i for i, n in enumerate(noms) if retro(n)]
    if o.children or o.get('lampe') or len({zone(o, noms[i]) for i in pl}) + (len(noms) > len(pl)) < 2: return [o]
    if o.data.users > 1: o.data = o.data.copy()   # maillage commun (les cinq claviers, les consoles) : sans copie, la premiere piece prenait les gravures de toutes les autres
    r = [o]
    for i in pl:
        n = o.copy(); n.data = o.data.copy(); n.name = o.name + '_' + noms[i]
        for c in o.users_collection: c.objects.link(n)
        b = bmesh.new(); b.from_mesh(n.data); bmesh.ops.delete(b, geom=[g for g in b.faces if g.material_index != i], context='FACES'); b.to_mesh(n.data); b.free()
        if len(n.data.polygons): n['retro'] = zone(o, noms[i]); r.append(n)
        else: bpy.data.objects.remove(n)
    b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.delete(b, geom=[g for g in b.faces if g.material_index in pl], context='FACES'); b.to_mesh(o.data); b.free()
    return r
T0 = time.time()
S = bpy.data.scenes['Scene']
bpy.context.window.scene = S
bpy.ops.preferences.addon_enable(module='io_scene_edm')
S.frame_set(100)  # argument 0 : avion au repos, train rentre
C = bpy.data.collections

def objets(nom):
    return list(C[nom].all_objects)

def vider(noms):
    for n in noms:
        if n in C:
            for o in objets(n):
                bpy.data.objects.remove(o)

def racine(o):
    while o.parent: o = o.parent
    return o

# ---------------------------------------------------------------- matieres
ARG_FEU = {'GE_FEU_ROUGE': 190, 'GE_FEU_VERT': 191, 'GE_FEU_BLANC': 192, 'GE_ANTICOLLISION': 193, 'GE_ECLAT': 204, 'GE_FORMATION': 200, 'INT_LUMIERE': 1710}
ARG_PHARE = {'PHARE_ROULAGE': 209, 'PHARE_ATT_G': 208, 'PHARE_ATT_D': 1708, 'PHARE_TRAIN': 1709, 'FEU_AILE': 1712, 'FEU_DERIVE': 1713}
FORCE = {'GE_FEU_ROUGE': 6.0, 'GE_FEU_VERT': 6.0, 'GE_FEU_BLANC': 6.0, 'GE_ANTICOLLISION': 12.0, 'GE_ECLAT': 15.0, 'GE_FORMATION': 1.0, 'INT_LUMIERE': 3.0, 'GE_PHARE': 6.0, 'INT_ECRANS': 1.0}
TEXTURES = set()

def image(nom):
    n = PREFIXE + nom
    TEXTURES.add(n)
    return bpy.data.images.get(n) or bpy.data.images.new(n, 4, 4)

def convertir(m, descriptions):
    t = m.node_tree
    p = next((n for n in t.nodes if n.type == 'BSDF_PRINCIPLED'), None)
    base, coul, force, cemi = None, (0.5, 0.5, 0.5, 1), 0.0, (0, 0, 0, 1)
    images, trans = {}, False
    if p:
        coul = tuple(p.inputs['Base Color'].default_value)
        force = p.inputs['Emission Strength'].default_value
        cemi = tuple(p.inputs['Emission Color'].default_value)
        trans = bool(p.inputs['Alpha'].links)
    for n in t.nodes:
        if n.type == 'TEX_IMAGE' and n.image:
            x = re.match(r'(?:web_)?(.+?)_(col|nrm|roughmet|emi)(?:_4k)?\.\w+$', n.image.name)
            if x: images[x.group(2)] = x.group(1) + '_' + x.group(2)
    if t.animation_data: t.animation_data_clear()
    t.nodes.clear()
    sortie = t.nodes.new('ShaderNodeOutputMaterial')
    glace = trans and QUOI == 'cockpit' and m.name in ('INT_VERRE', 'INT_VERRE_FUME', 'INT_VERRE_VTH', 'EQUIPAGE_P4_FUMEE')   # le jeu met de la pluie sur toute matière « verre » du poste : les glaces intérieures sont en matière ordinaire transparente
    verre = trans and 'VERRE' in m.name and not glace
    g = t.nodes.new('EdmGlassShaderNodeType' if verre else 'EdmDefaultShaderNodeType')
    g.post_init(descriptions['EDM_Glass_Material' if verre else 'EDM_Default_Material'])
    if g.outputs: t.links.new(g.outputs[0], sortie.inputs[0])
    def lier(genre, entree):
        if genre not in images: return False
        n = t.nodes.new('ShaderNodeTexImage'); n.image = image(images[genre])
        t.links.new(n.outputs['Color'], g.inputs[entree]); return True
    if verre:
        g.inputs['Glass Color (Color Filter)'].default_value = (0.90, 0.97, 0.92, 1) if 'VTH' in m.name else (0.96, 0.97, 0.97, 1)
        if m.name == 'VERRE_PB_EAU': g.glass_type = 'GLASS_COCKPIT'   # les gouttes de pluie du jeu se posent sur ce type de verre
        lier('col', 'Diffuse Color (Dirt)'); lier('roughmet', 'RoughMet (Non-Color)'); lier('nrm', 'Normal/Scratches (Non-Color)')
        return
    if glace or m.name == 'GE_GRILLAGE':   # grillage : melange, pas de seuil, pour un voile regulier de loin
        g.transparency, g.shadow_caster = 'ALPHA_BLENDING', 'SHADOW_CASTER_NO'
        n = t.nodes.new('ShaderNodeTexImage'); n.image = image(images['col']); t.links.new(n.outputs['Color'], g.inputs['Base Color']); t.links.new(n.outputs['Alpha'], next(i for i in g.inputs if i.name.startswith('Base Alpha')))
        lier('roughmet', 'RoughMet (Non-Color)'); lier('nrm', 'Normal (Non-Color)')
        return
    veille = next((c for n, c in VEILLEUSES.items() if m.name.endswith(f'_VEIL_{n}_LAMPE')), None)      # alarme : toute la fenetre s'allume, le texte reste sombre
    if veille: images.pop('emi', None); cemi, force = (*veille, 1), 1.0
    barre = m.name in ('INT_JAUNE_LAMPE', 'INT_JAUNE_ATT_LAMPE', 'INT_VERT_LAMPE', 'INT_BLEU_LAMPE', 'INT_VERT_IRS_LAMPE')   # barres de voyant : sans leur peinture vive, sinon elles ont l'air allumees tout le temps
    if m.name.startswith('INT_JAUNE') and barre: cemi, force = (1.0, 0.42, 0.0, 1), 1.2
    if barre: images['col'], images['roughmet'] = 'INT_NOIR_col', 'INT_NOIR_roughmet'   # une couleur sans image devient beige dans le jeu
    if m.name == 'PAGE_BLOC_NOTES':   # feuille des planchettes : image où le jeu dessine son bloc-notes
        n = t.nodes.new('ShaderNodeTexImage'); n.image = bpy.data.images.get('mfd3') or bpy.data.images.new('mfd3', 4, 4)
        t.links.new(n.outputs['Color'], g.inputs['Base Color']); lier('roughmet', 'RoughMet (Non-Color)'); return
    if not lier('col', 'Base Color'): g.inputs['Base Color'].default_value = coul if sum(coul[:3]) else (0.002, 0.002, 0.002, 1)
    if m.name.startswith(('EQUIPAGE_PATCH_', 'EQUIPAGE_NOM_', 'EQUIPAGE_GRADE_')):   # insignes : forme decoupee par la transparence de l'image, remplacable par une livree
        g.transparency = 'Z_TEST'; n = next(n for n in t.nodes if n.type == 'TEX_IMAGE'); t.links.new(n.outputs['Alpha'], next(i for i in g.inputs if i.name.startswith('Base Alpha')))
    lier('roughmet', 'RoughMet (Non-Color)')
    lier('nrm', 'Normal (Non-Color)')
    if QUOI == 'cockpit' and os.path.exists(os.path.join(RACINE, 'mod', 'Textures', PREFIXE + 'OMBRES_POSTE_roughmet.dds')):   # ombres douces cuites (scripts/edm/ombres.py)
        n = t.nodes.new('ShaderNodeTexImage'); n.image = image('OMBRES_POSTE_roughmet'); c = t.nodes.new('ShaderNodeUVMap'); c.uv_map = 'Ombres'
        t.links.new(c.outputs['UV'], n.inputs['Vector']); t.links.new(n.outputs['Color'], g.inputs['LightMap (Non-Color)'])
    if m.name == 'GE_PHARE': cemi, force = (1.0, 0.95, 0.88, 1), 1.0
    if force > 0:
        if not lier('emi', 'Emissive'): g.inputs['Emissive'].default_value = cemi
        v = FORCE.get(m.name, force)
        if QUOI == 'cockpit' and not m.name.endswith('_LAMPE'): v *= CLARTE_POSTE; print('lumineux', m.name, round(v, 2))
        e = g.inputs['Emissive Value']; e.default_value = v
        if m.name.endswith('_LAMPE'):
            for f, x in ((100, 0.0), (200, 1.5 if m.name.startswith('INT_VERT') or veille else 4.0)):   # éteint, puis allumé ; le rétroéclairage envoie une petite valeur entre les deux
                e.default_value = x; e.keyframe_insert('default_value', frame=f)
        elif QUOI == 'cockpit' and (retro(m.name) or m.name == 'INT_ECRANS_OP'):
            for f, x in ((100, 0.0), (200, v if m.name == 'INT_ECRANS_OP' else v * RETRO_FORCE)):
                e.default_value = x; e.keyframe_insert('default_value', frame=f)
        elif m.name in ARG_FEU or m.name == 'GE_PHARE':
            for f, x in ((100, 0.0), (200, v)):
                e.default_value = x; e.keyframe_insert('default_value', frame=f)

def matieres():
    import materials.material_tools as mt
    d = mt.build_material_descriptions()
    for m in bpy.data.materials:
        if m.users and m.use_nodes: convertir(m, d)
    if 'GE_PEINTURE' in bpy.data.materials: pass

VEILLEUSES = {'ROUGE': (1.0, .03, .02), 'AMBRE': (1.0, .36, 0.0)}
def separer(n):
    # le meme pupitre a des boutons a voyant et d'autres sans : matiere a part pour ceux qui s'allument
    for s in n.material_slots:
        m = s.material; veil = n.get('veilleuse')
        if m and m.name.startswith('PL_') and not m.name.endswith('_LAMPE'):      # legende ou fenetre dessinee sur une feuille du poste
            nom = m.name + (f'_VEIL_{veil}' if veil else '') + '_LAMPE'; s.link = 'OBJECT'; q = bpy.data.materials.get(nom)
            if not q: q = m.copy(); q.name = nom
            s.material = q; continue
        if not m or m.name.endswith('_LAMPE') or m.name not in ('INT_POUSSOIRS', 'INT_TOUCHES', 'INT_VERT') + (('INT_JAUNE',) if n.name.startswith(('CB_OP', 'LED_')) else ()): continue   # INT_VERT : barre verte au-dessus des touches des operateurs
        nom = m.name + ('_ATT_LAMPE' if n.name.endswith('_ATT') else '_LAMPE')
        s.link = 'OBJECT'; s.material = bpy.data.materials.get(nom) or m.copy()
        if not s.material.name.endswith('_LAMPE'): s.material.name = nom

def textures(liste):
    with open(os.path.join(RACINE, 'mod', liste), 'w') as f: f.write('\n'.join(sorted(TEXTURES)))
    for x in sorted(TEXTURES):
        if not os.path.exists(os.path.join(RACINE, 'mod', 'Textures', x + '.dds')): print('TEXTURE MANQUANTE', x)

def boite(nom, genre, lo, hi):
    o = bpy.data.objects.new(nom, None); o.empty_display_type = 'CUBE'
    lo, hi = Vector(lo), Vector(hi)
    o.location = (lo + hi) / 2; o.scale = (hi - lo) / 2
    C['Export'].objects.link(o); o.EDMProps.SPECIAL_TYPE = genre

def exporter(fichier):
    bpy.context.view_layer.update()
    r = bpy.ops.edm.export(filepath=os.path.join(SORTIE, fichier))
    f = os.path.join(SORTIE, fichier)
    print('EXPORT', r, fichier, os.path.getsize(f) if os.path.exists(f) else 'ABSENT', round(time.time() - T0), 's')

os.makedirs(SORTIE, exist_ok=True)
vider(['_CONSTRUCTION', 'RENDU'])
for n in ('REND_SOL', 'REPERE_OEIL'):
    if n in bpy.data.objects: bpy.data.objects.remove(bpy.data.objects[n])
for o in list(S.collection.objects): bpy.data.objects.remove(o)

if QUOI == 'exterieur':
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import tablettes; tablettes.en_portrait()
    vider(['CONNECTEURS_COCKPIT'])
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import cabine, degats, lod, sol
    SOL = sol.construire(NIVEAU, degats.matiere, cabine.visible)   # grillage des hublots, caches, cales : mesures avant l'allegement
    import exterieur; exterieur.construire(NIVEAU)   # trains, volets sur rails fixes, saumons
    if NIVEAU: lod.alleger(NIVEAU, C, vider)
    for o in objets('LUMIERES_INT'):
        if o.get('arg_lum') not in (1710,): bpy.data.objects.remove(o)
    # l'interieur vu du dehors : pieces fixes, visibles a moins de 60 m, cachees quand on est au poste (argument 114)
    if not NIVEAU: cabine.equipage(RACINE, C['COCKPIT_0'])
    cabine.pieds_des_mats()
    interieur = objets('COCKPIT_0') + objets('CABINE_0')
    mats = {o: o.matrix_world.copy() for o in interieur}
    ancre = bpy.data.objects.new('INTERIEUR', None)
    C['COCKPIT_0'].objects.link(ancre)
    for o in interieur: o.animation_data_clear()
    for o in interieur:
        o.parent = ancre; o.matrix_parent_inverse = Matrix.Identity(4); o.matrix_world = mats[o]
        for v in list(o.vertex_groups): o.vertex_groups.remove(v)
    loin = C.new('LOD_0_60'); C['Export'].children.link(loin)
    for n in ('COCKPIT_0', 'CABINE_0'):
        C['Export'].children.unlink(C[n]); loin.children.link(C[n])
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import aile_souple
    degats.preparer(NIVEAU in ('', 'lod1', 'lod2')); SOUPLE = NIVEAU in ('', 'lod1', 'lod2')
    if SOUPLE: aile_souple.monter(C['AILES'])
    C['LOD_0_300'].name = 'EXTERIEUR'
    import essuie; NIVEAU or essuie.monter(C['EXTERIEUR'], (1724, 1725)); sol.placer(SOL, C['EXTERIEUR'], loin)
    ancre.animation_data_create()
    a = bpy.data.actions.new('114_INTERIEUR'); ancre.animation_data.action = a
    for f, v in ((100, True), (199, True), (200, False)):
        ancre.VISIBLE = v; ancre.keyframe_insert('VISIBLE', frame=f)
    matieres()
    for o in objets('EXTERIEUR') + interieur:
        if o.type != 'MESH': continue
        o.EDMProps.TWO_SIDED = (not o.get('equipage') or 'TETE' in o.name)
        noms = [s.material.name for s in o.material_slots if s.material]
        arg = next((ARG_FEU[n] for n in noms if n in ARG_FEU), -1)
        if 'GE_PHARE' in noms: arg = next((v for k, v in ARG_PHARE.items() if o.name.startswith(k)), -1)
        o.EDMProps.EMISSIVE_ARG = arg
        if 'GE_PHARE' in noms and arg < 0: print('PHARE SANS ARGUMENT', o.name)
    for o in objets('LUMIERES_EXT') + objets('LUMIERES_INT'):
        o.EDMProps.LIGHT_POWER_ARG = int(o['arg_lum'])
        if o.data.users > 1: o.data = o.data.copy()
        if o.name in VERS_DEHORS:
            d, angle = VERS_DEHORS[o.name]; m = o.matrix_world.copy(); o.data.type = 'SPOT'; o.data.spot_size, o.data.spot_blend = math.radians(angle), .35
            o.matrix_world = Matrix.LocRotScale(m.translation, Vector(d).normalized().to_track_quat('-Z', 'Y'), None)
        elif o['arg_lum'] == 1710: o.data.cutoff_distance = min(o.data.cutoff_distance, CABINE_VUE_DU_DEHORS)
    for o in objets('LUMIERES_EXT'):
        k = next((v for n, v in BAISSE.items() if o.name.startswith(n)), 1)
        o.data.energy /= k
        for c in (o.data.animation_data.action.fcurves if k != 1 else []):
            if c.data_path == 'energy':
                for p in c.keyframe_points: p.co.y /= k; p.handle_left.y /= k; p.handle_right.y /= k
        portee = next((v for n, v in PORTEE_NAV.items() if o.name.startswith(n)), None)
        if portee: o.data.cutoff_distance = portee
        nom = next((n for n in PHARES if o.name.startswith(n)), None)
        if nom:
            portee, site, angle = PHARES[nom]; o.data.cutoff_distance = portee; o.data.spot_size = math.radians(angle); m = o.matrix_world.copy(); d = m.to_3x3() @ Vector((0, 0, -1))
            actuel = SITE_TRAIN if nom == 'LUM_TRAIN' else math.degrees(math.asin(-d.normalized().z))
            o.matrix_world = Matrix.Translation(m.translation) @ Matrix.Rotation(math.radians(site - actuel), 4, 'Y') @ Matrix.Translation(-m.translation) @ m
            bpy.context.view_layer.update(); d = (o.matrix_world.to_3x3() @ Vector((0, 0, -1))).normalized(); print('PHARE', o.name, 'direction', [round(v, 3) for v in d], 'portee', portee, 'puissance', [round(p.co.y) for c in o.data.animation_data.action.fcurves if c.data_path == 'energy' for p in c.keyframe_points])
    for n in ('PHARE_TRAIN_G', 'PHARE_TRAIN_D'):   # phares de la jambe avant : caches tant que le train n'est pas presque sorti
        if n not in bpy.data.objects: continue
        o = bpy.data.objects[n]; assert not (o.animation_data and o.animation_data.action), n
        o.animation_data_create(); o.animation_data.action = bpy.data.actions.new('0_' + n)
        for f, v in ((100, False), (179, False), (180, True), (200, True)): o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=f)
    for o in objets('EXTERIEUR'):
        if o.type == 'MESH' and o.name.startswith('RADAR_'):
            w = o.modifiers.new('NORMALES', 'WEIGHTED_NORMAL'); w.weight = 100; w.keep_sharp = True
    for n in ('PAREBRISE_G', 'PAREBRISE_D', 'VITRE_LAT_G', 'VITRE_LAT_D'):   # au poste, ce sont les vitres du modèle du poste (gouttes) : pas de double vitrage
        o = bpy.data.objects.get(n)
        if NIVEAU or not o: continue
        o.animation_data_create(); o.animation_data.action = bpy.data.actions.new('114_' + n)
        for f, v in ((100, True), (199, True), (200, False)): o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=f)
    if NIVEAU in ('', 'lod1', 'lod2', 'lod3'): degats.poser(objets('EXTERIEUR'), image, SOUPLE)
    boite('BOITE_UTILE', 'USER_BOX', (-16.2, -14.5, -2.95), (14.5, 14.5, 5.6))
    boite('BOITE_TOTALE', 'BOUNDING_BOX', (-16.6, -14.8, -3.4), (15.0, 14.8, 5.8))
    boite('BOITE_LUMIERE', 'LIGHT_BOX', (-60, -200, -300), (750, 200, 60))
    if NIVEAU: lod.regrouper(C, NIVEAU)
    exporter(NOM + lod.SUFFIXE.get(NIVEAU, '') + '.edm')
    if NIVEAU: lod.verifier(RACINE, TEXTURES)
    else: textures('textures_utilisees.txt')
elif QUOI == 'cockpit':
    garde = [o for o in objets('COCKPIT_0') if o.get('edm_type') != 'Connector'] + [bpy.data.objects[n] for n in ('CLOISON_POSTE', 'PORTE_POSTE', 'MARCHE_POSTE')]
    # salle de mission : consoles, sieges et parois, pour les 5 places arriere
    garde += objets('CB_CONSOLES') + [bpy.data.objects[n] for n in ('PAROI_CABINE', 'PLANCHER_CABINE', 'CASQUETTE_MISSION_D', 'CASQUETTE_MISSION_G', 'PLAFOND_MISSION', 'LUMIERE_MISSION_D', 'LUMIERE_MISSION_G', 'CLOISON_REPOS', 'RIDEAU_REPOS', 'CLOISON_ARRIERE', 'PORTE_ARRIERE', 'EQUIPEMENT_MISSION', 'CB_EQUIPEMENT_PLAFOND', 'CB_SORTIES', 'ARMOIRE_MISSION')]
    garde += [o for o in objets('CONNECTEURS_COCKPIT') if racine(o) in garde]
    garde += [o for o in objets('LUMIERES_INT') if o['arg_lum'] > 3000 or o.name.startswith('LUM_MISSION')]
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import boutons, cabine, ecran_clic, essuie, tablettes; tablettes.en_portrait(); garde += cabine.completer(garde); cabine.porte_arriere(7904); garde += essuie.monter(C['Export'], (7902, 7903))   # avant d'enlever le pare-brise, qui sert de guide
    import pare_brise; eau = bpy.data.materials['GE_VERRE_POSTE'].copy(); eau.name = 'VERRE_PB_EAU'; garde += pare_brise.monter(C['Export'], eau)
    for o in [o for o in bpy.data.objects if o not in set(garde)]: bpy.data.objects.remove(o)
    garde += cabine.equipage(RACINE, C['Export'], True) + cabine.equipage_arriere(RACINE, C['Export']) + cabine.prenoms(RACINE, C['Export']) + cabine.joints(C['Export']); cabine.souris()   # les pilotes : corps du joueur, voisin si sa place est occupee
    import fils, planchettes; garde += fils.poses(C['Export']) + planchettes.poser(RACINE, C['Export'])
    garde += boutons.irs(C['Export']) + boutons.toga(C['Export'])
    ARG_FEU['INT_LUMIERE'] = 7900   # dans le poste, 1710 est deja le poussoir de degivrage des sondes
    porte = bpy.data.objects['PORTE_POSTE'].animation_data.action; print('porte :', porte.name); porte.name = '7901_PORTE_POSTE'   # 1704 est deja l'interrupteur du feu d'aile
    ancre = bpy.data.objects.new('POSTE', None); C['Export'].objects.link(ancre)
    ancre.location = [-v for v in OEIL]
    # Viseur : son repere est mis d'aplomb (perpendiculaire a l'axe de l'avion), pour que les milliradians du dessin soient ceux du monde.
    bpy.context.view_layer.update()
    bas, milieu = bpy.data.objects['VERRE_VISEUR_DOWN'], bpy.data.objects['VERRE_VISEUR_CENTER']
    m = bas.matrix_world.copy(); m.translation.x = milieu.matrix_world.translation.x; bas.matrix_world = m
    # Ces reperes servent aux deux viseurs (device_init.lua : celui du copilote est decale de 1,06 m) : fixes au poste, pas au bras du pilote.
    for s in ('_CENTER', '_DOWN', '_RIGHT'): o = bpy.data.objects['VERRE_VISEUR' + s]; m = o.matrix_world.copy(); o.parent = None; o.matrix_world = m
    bpy.context.view_layer.update()
    noir = bpy.data.materials.new('ECRAN_ACTIF'); noir.use_nodes = True
    p = next(n for n in noir.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); p.inputs['Base Color'].default_value = (0.002, 0.002, 0.003, 1)
    ZONES = json.load(open(os.path.join(RACINE, 'cockpit', 'zones_clic.json')))
    # petits afficheurs des consoles : trois reperes (centre, bas, droite) tires des coins de la dalle et de son image
    for o in [o for o in garde if re.match(r'AFF_OP_\w+_\d$', o.name)]:
        f, uv = o.data.polygons[0], o.data.uv_layers.active.data
        q = [(o.matrix_world @ o.data.vertices[o.data.loops[i].vertex_index].co, uv[i].uv.copy()) for i in f.loop_indices]; assert len(q) == 4
        for nom, l in (('CENTER', q), ('DOWN', sorted(q, key=lambda a: a[1].y)[:2]), ('RIGHT', sorted(q, key=lambda a: -a[1].x)[:2])):
            e = bpy.data.objects.new(o.name + '_' + nom, None); C['Export'].objects.link(e); e['edm_type'] = 'Connector'
            e.location = sum((a[0] for a in l), Vector()) / len(l); garde.append(e)
    # l'image du jeu etait posee exactement sur la dalle noire : les deux se battaient selon l'angle de vue (ecran qui clignote ou montre un grillage). On l'avance d'un millimetre.
    devant = 0; bpy.context.view_layer.update()
    for o in garde:
        if o.type != 'MESH' or not re.match(r'(ECRAN|AFF)_', o.name) or o.name.startswith('ECRAN_TABLETTE_'): continue
        rep = [bpy.data.objects.get(o.name + s) for s in ('_CENTER', '_DOWN', '_RIGHT')]
        if None in rep: continue
        q = max(o.data.polygons, key=lambda p: p.area); c = o.matrix_world @ q.center; k = (o.matrix_world.to_3x3() @ q.normal).normalized()
        oeil = Vector((c.x, 0, c.z)) if '_OP_' in o.name else Vector((OEIL[0] - .1, OEIL[1] if c.y > 0 else -OEIL[1], OEIL[2]))
        if k.dot(oeil - c) < 0: k = -k
        for e in rep: m = e.matrix_world.copy(); m.translation += k * .001; e.matrix_world = m
        devant += 1
    print('IMAGES AVANCEES', devant); bpy.context.view_layer.update()
    for o in garde:
        if o.parent is None: o.parent = ancre; o.matrix_parent_inverse = Matrix.Identity(4)
        if o.get('edm_type') == 'Connector':
            o.EDMProps.SPECIAL_TYPE = 'CONNECTOR'
            if o.name.startswith('PTR_'):   # le jeu lit la taille de la zone de clic dans l'echelle du connecteur (sans elle : cube d'un metre)
                assert not o.children, o.name
                o.scale = [2 * o.empty_display_size] * 3
        if o.type != 'MESH': continue
        if o.get('equipage'): continue   # garde ses poids et ses matieres
        for v in list(o.vertex_groups): o.vertex_groups.remove(v)
        if o.get('voyant') and o.get('lampe'): del o['lampe']       # son voyant est une piece a part (LED_)
        if o.get('lampe'): separer(o)
        if o.name == 'PYLONE_CENTRAL':   # fenetre au-dessus des claviers : verre noir, pas une barre verte
            for s in o.material_slots:
                if s.material and s.material.name == 'INT_VERT': s.link = 'OBJECT'; s.material = noir
        if o.name in ECRANS_ACTIFS or o.name.startswith('ECRAN_TABLETTE_'):
            for s in o.material_slots: s.link = 'OBJECT'; s.material = noir
    bpy.context.view_layer.update()
    # zones de clic : place et taille calculees par outils/zones_clic.mjs, pour qu'aucune zone n'en cache une autre
    ptr = [o for o in garde if o.name.startswith('PTR_')]
    for o in ptr:
        x, y, z, *c = ZONES[o.name[4:]]; q = Matrix((c[3:6], c[6:9], c[9:12])).to_quaternion(); c = [k / 2 for k in c[:3]]   # le jeu prend l'echelle comme une demi-taille (mesure a la souris en jeu : boite deux fois trop grande sinon)
        o.matrix_world = Matrix.LocRotScale((x - OEIL[0], y - OEIL[1], z - OEIL[2]), q, c)
    garde += tablettes.zones(C['Export'], OEIL) + boutons.zones(C['Export'], OEIL) + fils.zones(C['Export'], OEIL) + planchettes.zones(C['Export']) + cabine.zones(C['Export']) + ecran_clic.zones(C['Export'], OEIL)
    print('ZONES', len(ptr))
    bpy.context.view_layer.update()
    garde = [p for o in garde for p in (eclater(o) if o.type == 'MESH' else [o])]
    zones = {}
    for o in garde:
        if o.type != 'MESH' or o.get('lampe') or o.get('retro'): continue
        n = next((s.material.name for s in o.material_slots if s.material and retro(s.material.name)), None)
        if n:
            o['retro'] = zone(o, n)
            if o['retro'] < 0: print('SANS ZONE', o.name, n)
    for o in garde:
        if o.get('retro'): zones[o['retro']] = zones.get(o['retro'], 0) + 1
    print('RETRO', sorted(zones.items()))
    import ombres
    if os.environ.get('OMBRES'): ombres.cuire(RACINE, garde, S); sys.exit()
    ombres.appliquer(RACINE, garde)
    matieres()
    for o in garde:
        if o.type == 'MESH': o.EDMProps.TWO_SIDED = (not o.get('equipage') or any(n in o.name for n in ('TETE', 'POCHETTE', 'FUMEE', 'CASQUE_MAIN'))); o.EDMProps.EMISSIVE_ARG = int(o.get('lampe') or o.get('retro') or -1)
        elif o.type == 'LIGHT': o.EDMProps.LIGHT_POWER_ARG = 7900 if o['arg_lum'] == 1710 else int(o['arg_lum'])
    # salle sans hublot : lampes plus fortes, sinon noires a cote du plein jour des vitres
    for o in garde:
        k, coupure = next((v for n, v in cabine.LAMPES.items() if o.name.startswith(n)), (1, 0))
        if k == 1 or o.type != 'LIGHT': continue
        for c in o.data.animation_data.action.fcurves:
            if c.data_path == 'energy':
                for q in c.keyframe_points: q.co.y *= k; q.handle_left.y *= k; q.handle_right.y *= k
        o.data.cutoff_distance = coupure
    cabine.entree_vers_l_arriere(); cabine.veilleuse_porte(C['Export'], ancre)
    S.frame_set(100)
    boite('BOITE_UTILE', 'USER_BOX', (-11.9, -2, -1.8), (2.5, 1.2, 1.2))
    boite('BOITE_TOTALE', 'BOUNDING_BOX', (-12, -2.1, -1.9), (2.6, 1.3, 1.3))
    SORTIE = os.path.join(RACINE, 'mod', 'Cockpit', 'Shapes'); os.makedirs(SORTIE, exist_ok=True)
    print('POSTE', sum(o.type == 'MESH' for o in garde), 'pieces', sum(len(o.data.loop_triangles) or sum(len(p.vertices) - 2 for p in o.data.polygons) for o in garde if o.type == 'MESH'), 'triangles', sum(o.EDMProps.SPECIAL_TYPE == 'CONNECTOR' for o in garde if o.type == 'EMPTY'), 'connecteurs')
    exporter('Cockpit_GlobalEye.edm')
    textures('textures_cockpit.txt')
else:
    # coque simple pour les impacts et le sol : enveloppes convexes nommees comme les cellules du jeu
    P = {}
    def pts(noms, filtre=lambda v: True):
        r = []
        for n in noms:
            for o in (objets(n) if n in C else [bpy.data.objects[n]]):
                if o.type == 'MESH': r += [w for w in (o.matrix_world @ v.co for v in o.data.vertices) if filtre(w)]
        return r
    fus = ['CABINE_PILOTAGE', 'FUSELAGE_AV', 'FUSELAGE_CENTRE', 'FUSELAGE_AR', 'CONE_QUEUE', 'NEZ_RADOME']
    P['NOSE_CENTER'] = pts(fus, lambda v: v.x > 11.9)
    P['COCKPIT'] = pts(fus, lambda v: 9.9 < v.x < 12.1)
    P['FUSELAGE_CENTER_F'] = pts(fus, lambda v: 4.9 < v.x < 10.2)
    P['FUSELAGE_CENTER_T'] = pts(fus, lambda v: -2 < v.x < 5.8)
    P['TAIL_F'] = pts(fus, lambda v: -7 < v.x < -1.7)
    P['TAIL_T'] = pts(fus, lambda v: v.x < -6.7)
    P['FUSELAGE_BOTTOM'] = pts(['KARMAN', 'RADOME_VENTRAL'])
    P['RADAR'] = pts(['RADAR_CENTRE', 'RADAR_ANTENNE_G', 'RADAR_ANTENNE_D'])
    P['FIN_L_CENTER'] = pts(['DERIVE_BAS']); P['FIN_L_TOP'] = pts(['DERIVE_HAUT', 'BULBE_EMPENNAGE']); P['RUDDER'] = pts(['GOUVERNE_DIRECTION'])
    for c, l in (('G', 'L'), ('D', 'R')):
        P[f'WING_{l}_IN'] = pts([f'AILE_{c}_INT']); P[f'WING_{l}_CENTER'] = pts([f'AILE_{c}_MED']); P[f'WING_{l}_OUT'] = pts([f'AILE_{c}_EXT', f'WINGLET_{c}'])
        P[f'FLAP_{l}_IN'] = pts([f'VOLET_{c}1']); P[f'FLAP_{l}_OUT'] = pts([f'VOLET_{c}2']); P[f'AILERON_{l}'] = pts([f'AILERON_{c}'])
        P[f'STABILIZER_{l}_IN'] = pts([f'STAB_{c}_INT']); P[f'STABILIZER_{l}_OUT'] = pts([f'STAB_{c}_EXT']); P[f'ELEVATOR_{l}'] = pts([f'PROFONDEUR_{c}'])
        P[f'ENGINE_{l}'] = pts([f'NACELLE_{c}_LEVRE', f'NACELLE_{c}_ENTREE', f'NACELLE_{c}_CAPOT', f'NACELLE_{c}_INVERSEUR'])
    # roues : le jeu pose l'avion au sol sur les formes WHEEL_F, WHEEL_L et WHEEL_R (sans elles il traverse la piste).
    # Position jambe detendue (sur ce modele : arguments 1, 4 et 6 a 1), qui suit la sortie du train.
    ROUES = {'WHEEL_F': (0, ['ROUE_AV_G', 'ROUE_AV_D']), 'WHEEL_L': (5, ['ROUE_PRINC_G_INT', 'ROUE_PRINC_G_EXT']), 'WHEEL_R': (3, ['ROUE_PRINC_D_INT', 'ROUE_PRINC_D_EXT'])}
    for o in bpy.data.objects:
        if o.animation_data and o.animation_data.action and o.animation_data.action.name.split('_')[0] in ('2', '101', '102', '103'):
            S.frame_set(100); o.animation_data_clear()
    trajet = {k: [] for k in ROUES}; forme = {}
    for image in range(100, 201, 10):
        S.frame_set(image)
        for k, (arg, noms) in ROUES.items():
            p = [bpy.data.objects[x].matrix_world @ Vector(b) for x in noms for b in bpy.data.objects[x].bound_box]
            lo, hi = (Vector([g(v[i] for v in p) for i in range(3)]) for g in (min, max)); trajet[k].append((image, (lo + hi) / 2))
            if image == 200: forme[k] = ((hi.z - lo.z) / 2, (hi.y - lo.y) / 2); print('ROUE', k, [round(v, 3) for v in (lo + hi) / 2], 'bas', round(lo.z, 3), 'rayon', round(forme[k][0], 3), 'demi-largeur', round(forme[k][1], 3))
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    n = 0
    for k, (arg, noms) in ROUES.items():
        r, l = forme[k]; bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, segments=16, radius1=r, radius2=r, depth=2 * l, matrix=Matrix.Rotation(math.pi / 2, 4, 'X'))
        bmesh.ops.triangulate(bm, faces=bm.faces); me = bpy.data.meshes.new(k); bm.to_mesh(me); n += len(me.polygons); bm.free()
        o = bpy.data.objects.new(k, me); C['Export'].objects.link(o); o.EDMProps.SPECIAL_TYPE = 'COLLISION_SHELL'
        o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{k}')
        for image, c in trajet[k]: o.location = c; o.keyframe_insert('location', frame=image)
        # palpeur vertical de la roue, de la jambe au bas du pneu : c'est LUI qui touche le sol (noms imposes par le jeu)
        nom = {'WHEEL_F': 'FRONT_WHEEL', 'WHEEL_L': 'LEFT_WHEEL', 'WHEEL_R': 'RIGHT_WHEEL'}[k]
        me = bpy.data.meshes.new(nom); me.from_pydata([(0, 0, 1.3), (0, 0, -r)], [(0, 1)], []); o = bpy.data.objects.new(nom, me)
        C['Export'].objects.link(o); o.EDMProps.SPECIAL_TYPE = 'COLLISION_LINE'; o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{nom}')
        for image, c in trajet[k]: o.location = c; o.keyframe_insert('location', frame=image)
    for nom, p in P.items():
        if len(p) < 4: print('VIDE', nom); continue
        bm = bmesh.new()
        for v in p[::max(1, len(p) // 1500)]: bm.verts.new(v)
        r = bmesh.ops.convex_hull(bm, input=bm.verts)
        bmesh.ops.delete(bm, geom=list({v for v in r['geom_interior'] + r['geom_unused'] if isinstance(v, bmesh.types.BMVert)}), context='VERTS')
        bmesh.ops.dissolve_limit(bm, angle_limit=0.14, verts=bm.verts, edges=bm.edges)
        bmesh.ops.triangulate(bm, faces=bm.faces); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        me = bpy.data.meshes.new(nom); bm.to_mesh(me); n += len(me.polygons); bm.free()
        o = bpy.data.objects.new(nom, me); C['Export'].objects.link(o); o.EDMProps.SPECIAL_TYPE = 'COLLISION_SHELL'
    print('COQUE', len(P), 'pieces', n, 'triangles')
    # lignes de contact avec le sol et les obstacles : profil de cote, contour des ailes et de l'empennage, ventre des moteurs
    def points(debuts): return [o.matrix_world @ v.co for o in C['Export'].objects if o.name.startswith(debuts) and 'WHEEL' not in o.name and o.EDMProps.SPECIAL_TYPE == 'COLLISION_SHELL' for v in o.data.vertices]
    def tranches(pts, axe, pas):
        t = {}
        for p in pts: t.setdefault(round(p[axe] / pas), []).append(p)
        return [t[k] for k in sorted(t)]
    def ligne(nom, traces):
        co, ar = [], []
        for tr in traces:
            d = len(co); co += [tuple(p) for p in tr]; ar += [(d + i, d + i + 1) for i in range(len(tr) - 1)]
        me = bpy.data.meshes.new(nom); me.from_pydata(co, ar, []); o = bpy.data.objects.new(nom, me); C['Export'].objects.link(o); o.EDMProps.SPECIAL_TYPE = 'COLLISION_LINE'
        print('LIGNE', nom, len(ar), 'bas', round(min(c[2] for c in co), 2))
    axe = [p for p in points(('NOSE', 'COCKPIT', 'FUSELAGE', 'TAIL', 'FIN', 'RUDDER')) if abs(p.y) < 0.9]
    t = tranches(axe, 0, 1.0); plat = lambda p: Vector((p.x, 0, p.z))
    ligne('Line_MAIN', [[plat(min(k, key=lambda p: p.z)) for k in t], [plat(max(k, key=lambda p: p.z)) for k in t]])
    for c in 'LR':
        for nom, debuts in (('WING', tuple(f'{x}_{c}' for x in ('WING', 'FLAP', 'AILERON'))), ('STABIL', (f'STABILIZER_{c}', f'ELEVATOR_{c}'))):
            t = tranches(points(debuts), 1, 1.5); ligne(f'Line_{nom}_{c}', [[max(k, key=lambda p: p.x) for k in t], [min(k, key=lambda p: p.x) for k in t]])
        t = tranches(points((f'ENGINE_{c}',)), 0, 0.8); ligne(f'Line_ENGINE_{c}', [[min(k, key=lambda p: p.z) for k in t]])
    exporter(NOM + '_collision.edm')
