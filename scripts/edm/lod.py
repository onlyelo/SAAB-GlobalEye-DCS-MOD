"""Modeles allegés du modele exterieur : appele par exporter.py (lod1, lod2, lod3, epave, bout_g, bout_d), sur la copie en memoire.
Toutes les pieces sont reunies dans un seul maillage, allege d'un coup (les petites formes cedent avant les grandes), puis rendues a leurs objets :
noms, parents et animations ne changent pas, la suite de l'export est la meme que pour le modele complet."""
import bpy, bmesh, re, math, os
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
import degats
#           triangles vises, taille mini des pieces (m), rayon des lampes (None : verres d'origine)
NIVEAUX = {'lod1': (150000, 0.25, None), 'lod2': (34000, 0.50, 0.08), 'lod3': (5200, 1.60, 0.20), 'epave': (16000, 0.70, 0.0), 'bout_g': (3000, 0.30, 0.0), 'bout_d': (3000, 0.30, 0.0)}
SUFFIXE = {'lod1': '_LOD1', 'lod2': '_LOD2', 'lod3': '_LOD3', 'epave': '_epave', 'bout_g': '_bout_aile_G', 'bout_d': '_bout_aile_D'}
LAMPES = re.compile(r'FEU_|PHARE_(ATT|ROULAGE|TRAIN)_'); EMISSIF = {'GE_FEU_ROUGE', 'GE_FEU_VERT', 'GE_FEU_BLANC', 'GE_ANTICOLLISION', 'GE_ECLAT', 'GE_PHARE'}
SOUDES = ('NEZ_RADOME', 'CABINE_PILOTAGE', 'FUSELAGE_AV', 'FUSELAGE_CENTRE', 'FUSELAGE_AR', 'CONE_QUEUE', 'APU')
MARQUES = re.compile(r'NEZ_RADOME|CABINE_PILOTAGE|FUSELAGE_|DERIVE_(BAS|HAUT)|HUBLOT_OBTURE'); COUTURE = {'lod1': 1.0, 'lod2': 0.02}
LOIN = re.compile(r'(NEZ_RADOME|CABINE_PILOTAGE|FUSELAGE_\w+|CONE_QUEUE|APU|KARMAN|RADOME_VENTRAL|AILE_[GD]_\w+|WINGLET_[GD]|ESM_BOUT_AILE_[GD]|BEC_[GD]\d|VOLET_[GD]\d|AILERON_[GD]|SPOILER_[GD]\d|NACELLE_[GD]_\w+|FOND_\w+|PYLONE_[GD]|DERIVE_\w+|BA_\w+|BULBE_EMPENNAGE|GOUVERNE_DIRECTION|STAB_\w+|PROFONDEUR_[GD]|QUILLE_[GD]|RADAR_(CENTRE|AV|AR)|MAT_\w+|JAMBE_\w+|TIGE_(AV|PRINC_[GD])|DIRECTION_AV|ROUE_\w+|CARENAGE_EO|PRISE_DORSALE)$')
EPAVE_SANS = re.compile(r'(JAMBE_|TIGE_|DIRECTION_|ROUE_|COMPAS|CONTREFICHE_(BAS|HAUT)|TRAPPE|BIELLE|VERIN|PHARE|FEU|VERRE|LOGEMENT|SOUFFLANTE|EO_|AILE_G_EXT|AILE_D_EXT|WINGLET|ESM|AILERON|BEC_[GD][345]|VOLET_[GD]2|VOLET_G1|SPOILER_[GD][25]|STAB_G_EXT|BA_STAB_G|PROFONDEUR|DERIVE_AUX_G|DEPERD|GOUVERNE|BANDE|RAIL_VOLET|HUBLOT_[GD]|PAREBRISE|VITRE|ANTENNE)')
NOIR = ('GE_NOIR_col', 'GE_VERRE_HUBLOT_roughmet')
def bout(s): return re.compile(r'(AILE_%s_EXT|WINGLET_%s|ESM_BOUT_AILE_%s|AILERON_%s|BEC_%s[345])$' % ((s,) * 5))

def taille(o): p = [o.matrix_world @ Vector(b) for b in o.bound_box]; return (Vector([max(q[i] for q in p) for i in range(3)]) - Vector([min(q[i] for q in p) for i in range(3)])).length
def triangles(o):
    """sommets (monde), triangles, uv, matiere, normales de coin"""
    me = o.data; me.calc_loop_triangles(); n = len(me.loop_triangles); L = np.empty(n * 3, np.int32); me.loop_triangles.foreach_get('loops', L); V = np.empty(n * 3, np.int32); me.loop_triangles.foreach_get('vertices', V)
    M = np.empty(n, np.int32); me.loop_triangles.foreach_get('material_index', M); co = np.empty(len(me.vertices) * 3, np.float64); me.vertices.foreach_get('co', co); w = np.array(o.matrix_world); co = co.reshape(-1, 3) @ w[:3, :3].T + w[:3, 3]
    uv = np.zeros(len(me.loops) * 2, np.float32); me.uv_layers[0].uv.foreach_get('vector', uv); no = np.empty(len(me.loops) * 3, np.float32); me.loops.foreach_get('normal', no); no = no.reshape(-1, 3) @ np.linalg.inv(w[:3, :3]); no /= np.linalg.norm(no, axis=1, keepdims=True) + 1e-12
    T = V.reshape(-1, 3)
    if np.linalg.det(w[:3, :3]) < 0: T = T[:, ::-1]; L = L.reshape(-1, 3)[:, ::-1].ravel()
    return co, T, uv.reshape(-1, 2)[L].reshape(-1, 3, 2), M, no[L].reshape(-1, 3, 3)
def maillage(nom, co, T, uv, mats=None, indices=None, normales=None):
    me = bpy.data.meshes.new(nom); me.vertices.add(len(co)); me.vertices.foreach_set('co', np.asarray(co, np.float32).ravel()); me.loops.add(len(T) * 3); me.loops.foreach_set('vertex_index', np.asarray(T, np.int32).ravel())
    me.polygons.add(len(T)); me.polygons.foreach_set('loop_start', np.arange(len(T), dtype=np.int32) * 3); u = me.uv_layers.new(name='Float2'); me.update(calc_edges=True); u.uv.foreach_set('vector', np.asarray(uv, np.float32).ravel())
    for m in mats or (): me.materials.append(m)
    if indices is not None: me.polygons.foreach_set('material_index', np.asarray(indices, np.int32))
    me.polygons.foreach_set('use_smooth', np.ones(len(T), bool)); me.update()
    if normales is not None: me.normals_split_custom_set(np.asarray(normales, np.float32).reshape(-1, 3).tolist())
    return me
def lampe(o, r):
    """verre remplace par une petite boule de 20 faces, plus grosse que nature pour rester visible de loin"""
    s = next((x.material for x in o.material_slots if x.material and x.material.name in EMISSIF), None)
    if not s: return
    i = next(k for k, x in enumerate(o.material_slots) if x.material == s); l = [o.data.vertices[v].co for p in o.data.polygons if p.material_index == i for v in p.vertices]; c = sum(l, Vector()) / len(l)
    b = bmesh.new(); bmesh.ops.create_icosphere(b, subdivisions=1, radius=r, matrix=Matrix.Translation(c)); me = bpy.data.meshes.new(o.name); u = b.loops.layers.uv.new('Float2')
    for f in b.faces:
        f.smooth = True
        for q in f.loops: q[u].uv = (0.5, 0.5)
    b.to_mesh(me); b.free(); me.materials.append(s); o.data = me
def enveloppe(l, moteur):
    """remplace les pieces par leur enveloppe convexe ; entree et tuyere de moteur en noir"""
    D = [triangles(o) for o in l]; o = l[0]; W = o.matrix_world.inverted(); b = bmesh.new(); mats = []; co, tr, uv, mi, n = [], [], [], [], 0
    for x, d in zip(l, D):
        k = [s.material for s in x.material_slots]; mats += [m for m in k if m not in mats]; co += [Vector(c) for c in d[0].tolist()]; tr += (d[1] + n).tolist(); uv += d[2].tolist(); mi += [mats.index(k[min(j, len(k) - 1)]) for j in d[3]]; n = len(co)
    if moteur: noir = bpy.data.materials['GE_VITRE_LOIN'] if 'GE_VITRE_LOIN' in bpy.data.materials else degats.matiere('GE_VITRE_LOIN', NOIR); mats.append(noir)
    h = BVHTree.FromPolygons(co, tr)
    for c in co: b.verts.new(c)
    r = bmesh.ops.convex_hull(b, input=b.verts[:]); bmesh.ops.delete(b, geom=[v for v in b.verts if not v.link_faces], context='VERTS'); bmesh.ops.triangulate(b, faces=b.faces[:]); bmesh.ops.recalc_face_normals(b, faces=b.faces[:]); u = b.loops.layers.uv.new('Float2')
    for f in b.faces:
        k = h.find_nearest(f.calc_center_median())[2]; t = tr[k]; f.smooth = False; f.material_index = len(mats) - 1 if moteur and abs(f.normal.x) > 0.8 else mi[k]
        p0, e1, e2 = co[t[0]], co[t[1]] - co[t[0]], co[t[2]] - co[t[0]]; d00, d01, d11 = e1.dot(e1), e1.dot(e2), e2.dot(e2); dn = d00 * d11 - d01 * d01
        for q in f.loops:
            v = q.vert.co - p0; d20, d21 = v.dot(e1), v.dot(e2); y, z = ((d11 * d20 - d01 * d21) / dn, (d00 * d21 - d01 * d20) / dn) if dn > 1e-12 else (0, 0); y, z = max(-3, min(3, y)), max(-3, min(3, z))
            q[u].uv = [uv[k][0][i] * (1 - y - z) + uv[k][1][i] * y + uv[k][2][i] * z for i in (0, 1)]
    b.transform(W); me = bpy.data.meshes.new(o.name); b.to_mesh(me); b.free(); o.data = me
    for m in mats: me.materials.append(m)
def boucher(b, uv, perimetre, sombre, vitres):
    """ferme les trous (hublots, vitres, puits de train) ; sombre devant une vitre"""
    vus = set(); n = 0
    for e0 in [e for e in b.edges if e.is_boundary]:
        if e0 in vus: continue
        l, pile = [], [e0]
        while pile:
            e = pile.pop()
            if e in vus: continue
            vus.add(e); l.append(e); pile += [x for v in e.verts for x in v.link_edges if x.is_boundary and x not in vus]
        if sum(e.calc_length() for e in l) > perimetre: continue
        for f in bmesh.ops.holes_fill(b, edges=l, sides=0)['faces']:
            c = f.calc_center_median(); n += 1; v0 = min(((c - v).length for v in vitres), default=9)
            for q in f.loops:
                a = next((x for x in q.vert.link_loops if x.face != f), None)
                if a: q[uv].uv = a[uv].uv
            if v0 < 0.45: f.material_index = sombre
            else: f.material_index = next((x.face.material_index for x in f.loops[0].vert.link_loops if x.face != f), 0)
    return n

def alleger(quoi, C, vider):
    vise, mini, rayon = NIVEAUX[quoi]; vues = bpy.context.view_layer; loin = rayon is not None
    vider(['COCKPIT_0', 'CABINE_0', 'LUMIERES_INT']); vues.update()
    P = [o for o in C['LOD_0_300'].all_objects if o.type == 'MESH']
    monde = {o: o.matrix_world.copy() for o in bpy.data.objects}
    if quoi in ('epave', 'bout_g', 'bout_d'): garde = {o for o in P if (not EPAVE_SANS.match(o.name) if quoi == 'epave' else bout(quoi[-1].upper()).match(o.name)) and (quoi != 'epave' or taille(o) > mini)}
    elif quoi == 'lod3': garde = {o for o in P if LOIN.match(o.name)}
    else: garde = {o for o in P if taille(o) > mini or o.name.startswith('FOND_')}
    if quoi[:3] == 'lod': garde |= {o for o in P if LAMPES.match(o.name) and not (quoi != 'lod1' and re.match(r'FEU_(AILE|DERIVE)_[GD]', o.name))}
    if quoi == 'lod2': garde = {o for o in garde if not re.match(r'EO_|MAIN_COURANTE|POTEAU|VERIN|TIGE_VERIN|CONTREFICHE_(BAS|HAUT)_[GD]|JOINT_VITRES|POIGNEES|HUBLOT|PAREBRISE|VITRE|REDRESSEURS|EMBASE', o.name)}
    vitres = [sum((o.matrix_world @ Vector(b) for b in o.bound_box), Vector()) / 8 for o in P if re.match(r'HUBLOT_[GD]|PAREBRISE|VITRE', o.name)]
    for o in list(garde):        # un parent retire emporterait le mouvement de ses enfants
        while o.parent: o = o.parent; garde |= {o} if o.type == 'MESH' else set()
    if quoi == 'lod3' or quoi[:3] != 'lod':     # voilure et empennage d'un bloc, sans animation
        for o in P:
            if o.users_collection[0].name in ('AILES', 'EMPENNAGE') or quoi[:3] != 'lod': o.animation_data_clear(); o.parent = None; o.matrix_world = monde[o]
    if quoi == 'epave': degats.cassure('CASSURE_AILE_G', 'AILE_G_EXT', 'AILES', 1, degats.Y_AILE, 0.6); degats.cassure('CASSURE_AILE_D', 'AILE_D_EXT', 'AILES', 1, -degats.Y_AILE, 0.6); degats.cassure('CASSURE_STAB_G', 'STAB_G_EXT', 'EMPENNAGE', 1, degats.Y_STAB, 0.45)
    if quoi[:4] == 'bout': s = quoi[-1].upper(); degats.cassure('CASSURE_AILE_' + s, f'AILE_{s}_MED', 'AILES', 1, degats.Y_AILE * (1 if s == 'G' else -1), 0.6, sens=-1)
    if quoi[:3] != 'lod': vider(['LUMIERES_EXT'])
    for o in P:
        if o not in garde: bpy.data.objects.remove(o)
    P = sorted(garde, key=lambda o: o.name); vues.update()
    if loin:
        for o in P:
            if LAMPES.match(o.name): lampe(o, rayon)
    if quoi == 'lod3':        # au loin : enveloppes simples pour le radar, les moteurs et les roues
        for m in (r'RADAR_', r'NACELLE_G', r'NACELLE_D', r'ROUE_AV_G', r'ROUE_AV_D', r'ROUE_PRINC_G_1', r'ROUE_PRINC_G_2', r'ROUE_PRINC_D_1', r'ROUE_PRINC_D_2'):
            l = [o for o in P if re.match(m, o.name)]
            if l: enveloppe(l, m.startswith('NACELLE')); P = [o for o in P if o not in l[1:]]; [bpy.data.objects.remove(o) for o in l[1:]]
        vues.update()
    T = [o for o in P if not (loin and LAMPES.match(o.name))]
    noir = degats.matiere('GE_VITRE_LOIN', NOIR); mats = [noir]; A = []; base = 0; D = {}
    for k, o in enumerate(T):
        co, t, uv, m, no = D[o] = triangles(o); loc = []
        for s in o.material_slots:
            x = s.material
            if loin and 'VERRE' in x.name: x = noir
            if quoi == 'lod3': x = bpy.data.materials.get(re.sub('_(RADOME|POLI)$', '', x.name)) or x
            if x not in mats: mats.append(x)
            loc.append(mats.index(x))
        A.append((co, t + base, uv, np.array(loc)[np.minimum(m, len(loc) - 1)], np.full(len(t), k))); base += len(co)
    co, t, uv, mi, pid = (np.concatenate([a[i] for a in A]) for i in range(5)); avant = len(t)
    me = maillage('TOUT', co, t, uv, mats, mi); me.attributes.new('pid', 'INT', 'FACE').data.foreach_set('value', pid.astype(np.int32))
    b = bmesh.new(); b.from_mesh(me); lp = b.faces.layers.int['pid']; lu = b.loops.layers.uv['Float2']; S = {k for k, o in enumerate(T) if o.name in SOUDES}
    bmesh.ops.remove_doubles(b, verts=[v for v in b.verts if any(e.is_boundary for e in v.link_edges) and any(f[lp] in S for f in v.link_faces)], dist=5e-4)
    if loin and quoi[:4] != 'bout':
        ferme = set(k for k, o in enumerate(T) if o.name in SOUDES or (quoi == 'lod3' and re.match('KARMAN|AILE_[GD]_INT', o.name)))
        b2 = bmesh.new(); b2.from_mesh(me); b2.free(); marque = len(b.faces); n = boucher(b, lu, 9.0 if quoi == 'lod3' else 4.2 if quoi == 'epave' else 3.4, 0, vitres) if ferme else 0; b.faces.ensure_lookup_table()
        for f in b.faces[marque:]: f[lp] = next((x.face[lp] for q in f.loops for x in q.vert.link_loops if x.face.index < marque), 0)
        bmesh.ops.triangulate(b, faces=b.faces[marque:]); print('TROUS BOUCHES', n)
    # coutures du depliage du fuselage et de la derive : gardees, sinon cocarde et marquages bavent
    garder = set()
    if quoi in ('lod1', 'lod2'):
        for e in b.edges:
            if len(e.link_faces) != 2 or not MARQUES.match(T[e.link_faces[0][lp]].name): continue
            l1, l2 = e.link_loops; a, c, a2, c2 = l1[lu].uv, l1.link_loop_next[lu].uv, l2.link_loop_next[lu].uv, l2[lu].uv
            if (a - a2).length > 1e-4 or (c - c2).length > 1e-4: garder |= {e.verts[0].index, e.verts[1].index}
        print('COUTURES', len(garder), 'sommets sur', len(b.verts))
    b.verts.index_update(); b.to_mesh(me); b.free()
    tout = bpy.data.objects.new('TOUT', me); bpy.context.scene.collection.objects.link(tout); d = tout.modifiers.new('D', 'DECIMATE'); d.ratio = min(1, vise / len(me.polygons)); d.use_collapse_triangulate = True
    if garder:
        v = tout.vertex_groups.new(name='LIBRE'); v.add([i for i in range(len(me.vertices)) if i not in garder], 1.0, 'REPLACE'); d.vertex_group = 'LIBRE'; d.vertex_group_factor = COUTURE[quoi]
    vues.update()
    e = tout.evaluated_get(bpy.context.evaluated_depsgraph_get()); r = e.data; co, t, uv, mi, _ = triangles(e); r.calc_loop_triangles(); q = np.empty(len(r.loop_triangles), np.int32); r.loop_triangles.foreach_get('polygon_index', q)
    pid = np.empty(len(r.polygons), np.int32); r.attributes['pid'].data.foreach_get('value', pid); pid = pid[q]; bpy.data.objects.remove(tout)
    for k, o in enumerate(T):
        x = pid == k; f = t[x]
        if not len(f): o.data = maillage(o.name, np.zeros((3, 3)), [[0, 1, 2]], np.zeros((3, 2)), [mats[0]]); print('PIECE VIDE', o.name); continue
        s, i = np.unique(f, return_inverse=True); f = i.reshape(-1, 3); c = co[s]; mk, ml = np.unique(mi[x], return_inverse=True)
        # normales reprises sur la piece d'origine : pas de facettes visibles
        Co, To, _, _, No = D[o]; bvh = BVHTree.FromPolygons(Co.tolist(), To.tolist()); tri = c[f]; g = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0]); g /= np.linalg.norm(g, axis=1, keepdims=True) + 1e-12; nn = np.repeat(g[:, None], 3, 1); mil = tri.mean(1, keepdims=True); pts = tri + (mil - tri) * 0.12
        for a in range(len(f)):
            for z in range(3):
                h = bvh.find_nearest(Vector(pts[a, z]))
                if h[2] is None: continue
                w = Co[To[h[2]]]; v0, v1, v2 = w[1] - w[0], w[2] - w[0], np.array(h[0]) - w[0]; d00, d01, d11, d20, d21 = v0 @ v0, v0 @ v1, v1 @ v1, v2 @ v0, v2 @ v1; dn = d00 * d11 - d01 * d01
                if dn < 1e-14: continue
                y1, y2 = (d11 * d20 - d01 * d21) / dn, (d00 * d21 - d01 * d20) / dn; v = No[h[2]][0] * (1 - y1 - y2) + No[h[2]][1] * y1 + No[h[2]][2] * y2; l = math.sqrt(v @ v)
                if l > 1e-6 and v @ g[a] > 0.35 * l: nn[a, z] = v / l
        # coins presque pareils d'un meme sommet : meme normale, donc un seul sommet dans le fichier
        coins = nn.reshape(-1, 3); par = {}
        for q, v in enumerate(f.ravel().tolist()):
            n0 = coins[q]; g_ = par.setdefault(v, []); h = next((h for h in g_ if h[0] @ n0 > 0.88 * math.sqrt(h[0] @ h[0])), None)
            if h: h[0] = h[0] + n0; h[1].append(q)
            else: g_.append([n0.copy(), [q]])
        for g_ in par.values():
            for h in g_: coins[h[1]] = h[0] / math.sqrt(h[0] @ h[0])
        nn = coins.reshape(-1, 3, 3)
        w = np.array(o.matrix_world); wi = np.linalg.inv(w); cl = c @ wi[:3, :3].T + wi[:3, 3]; nl = nn.reshape(-1, 3) @ w[:3, :3]
        o.data = maillage(o.name, cl, f, uv[x], [mats[j] for j in mk], ml, nl)
    for o in P:
        for g in list(o.vertex_groups): o.vertex_groups.remove(g)
        for m in list(o.modifiers): o.modifiers.remove(m)
    if quoi == 'epave':          # tout en metal brule
        m = degats.matiere('GE_CASSURE', ())
        for o in P:
            while o.data.uv_layers: o.data.uv_layers.remove(o.data.uv_layers[0])
            degats.projeter(o, degats.cellule(o), 'Float2'); o.data.materials.clear(); o.data.materials.append(m)
    print('ALLEGE', quoi, len(P), 'pieces', avant, '->', sum(len(o.data.polygons) for o in P), 'triangles')

def regrouper(C, quoi):
    """reunit les pieces qui bougent, s'allument et s'abiment ensemble : moins d'appels de dessin"""
    vues = bpy.context.view_layer; vues.update(); G = {}
    if 'INTERIEUR' in bpy.data.objects: bpy.data.objects.remove(bpy.data.objects['INTERIEUR'])
    if 'LOD_0_60' in C: C.remove(C['LOD_0_60'])
    if quoi[:3] != 'lod':      # boites a la taille de ce qui reste
        p = [o.matrix_world @ Vector(b) for o in C['EXTERIEUR'].all_objects if o.type == 'MESH' for b in o.bound_box]; lo, hi = (Vector([f(q[i] for q in p) for i in range(3)]) for f in (min, max)); print('BOITE', lo, hi)
        for n in ('BOITE_UTILE', 'BOITE_TOTALE'): e = bpy.data.objects[n]; e.location = (lo + hi) / 2; e.scale = (hi - lo) / 2 + Vector((0.1, 0.1, 0.1))
    for o in list(C['EXTERIEUR'].all_objects):
        if o.type != 'MESH': continue
        for m in [m for m in o.modifiers if m.type != 'ARMATURE']: o.modifiers.remove(m)
        if o.children or (o.animation_data and o.animation_data.action): continue
        p = o.parent; cote = ''
        if o.modifiers: cote = 'G' if (o.matrix_world @ Vector(o.bound_box[0])).y > 0 else 'D'
        G.setdefault((p.name if p else '', cote, o.EDMProps.EMISSIVE_ARG, o.EDMProps.DAMAGE_ARG), []).append(o)
    n = sum(len(l) for l in G.values())
    for l in G.values():
        if len(l) < 2: continue
        with bpy.context.temp_override(active_object=l[0], object=l[0], selected_objects=l, selected_editable_objects=l): bpy.ops.object.join()
    print('REGROUPE', n, '->', len(G), 'pieces,', sum(len(o.data.polygons) for o in C['EXTERIEUR'].all_objects if o.type == 'MESH'), 'triangles')

def verifier(racine, textures):
    """les niveaux allégés ne citent que des textures deja livrees avec le modele complet"""
    l = set(open(os.path.join(racine, 'mod', 'textures_utilisees.txt')).read().split())
    for x in sorted(textures - l): print('TEXTURE HORS LISTE', x)
