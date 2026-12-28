"""Ailes et stabilisateur qui plient : appele par exporter.py (exterieur), sur la copie en memoire.
Argument 1721 : aile gauche, 1722 : aile droite. -1 a 1 = -COURSE a COURSE metres au saumon, 0 = forme du modele (avion au sol). Calcul : efm/src/souplesse.h.
Un os tous les 1,1 m d'envergure porte la peau ; volets, becs, ailerons et spoilers ont leurs propres os, accroches aux premiers : ils bougent et plient a la fois.
Argument 1723 : stabilisateur, -1 a 1 = -12 a 12 degres, positif = bord d'attaque vers le bas (cabrer). Un os au pivot porte les deux moities.
Arguments 1726 et 1727 : moities gauche et droite du stabilisateur, -1 a 1 = -0,35 a 0,35 m au bout ; la gouverne de profondeur plie avec elles."""
import bpy, re, math
import degats
from mathutils import Vector, Matrix, Quaternion
COURSE = 1.4; Y0, Y1, N = 1.95, 13.8, 11          # emplanture, saumon, nombre d'os par aile
PIECES = re.compile(r'(AILERON|AILE|ANTENNE_AILE|CASSURE_AILE|BANDE_FORM_WINGLET|BEC|DEPERDITEURS_AILERON|DEPERDITEURS_AILE|DEPERDITEURS_WINGLET|ESM_BOUT_AILE|FEU_ECLAT|FEU_NAV|FEU_NAV_AR|GRILLE_BEC|RAIL_FIXE|RAIL_VOLET|SPOILER|VOLET|WINGLET)_([DG])(\d?|_EXT|_INT|_MED)$')
STAB = re.compile(r'(BA_STAB|CASSURE_STAB|STAB|PROFONDEUR|DEPERDITEURS_STAB|DERIVE_AUX|DEPERDITEURS_DERIVE_AUX|DEPERDITEURS_PROFONDEUR|FEU_DERIVE)_([DG])(_EXT|_INT)?$')
PIVOT_STAB = (-12.6, 0, 4.12)
class Surface:
    """aile ou stabilisateur : os (lettre), emplanture, bout, nombre d'os, course au bout, arguments gauche et droit, longeron (x, z), pertes"""
    def __init__(s, lettre, motif, y0, y1, n, course, args, longeron, pertes):
        s.lettre, s.motif, s.y0, s.y1, s.n, s.course, s.args, s.longeron, s.pertes = lettre, motif, y0, y1, n, course, args, longeron, pertes
        s.Y = [y0 + (y1 - y0) * k / (n - 1) for k in range(n)]
AILE = Surface('W', PIECES, Y0, Y1, N, COURSE, (1721, 1722), lambda y: (1.9 - (y - 1.95) * 0.62, -0.95), degats.AILES)      # x du longeron, pour la torsion
QUEUE = Surface('Q', STAB, 0.3, 4.9, 6, 0.35, (1726, 1727), lambda y: (-11.9 - (y - 0.3) * 0.52, 4.2 - y * 0.05), degats.STABS)
SURFACES = (AILE, QUEUE)

def flexion(S, y, a, c):
    """place et rotation de la section y (cote c = 1 gauche, -1 droite) pour l'argument a"""
    L = S.y1 - S.y0; u = max(0.0, (y - S.y0) / L)
    w = a * S.course * u * u; p = 2 * a * S.course * u / L
    court = (2 * a * S.course / L) ** 2 * u ** 3 * L / 6                    # l'aile garde sa longueur : le saumon rentre un peu
    r = Quaternion((1, 0, 0), c * math.atan(p)) @ Quaternion((0, 1, 0), 0.5 * p * 0.47)   # aile en fleche : en montant, elle pique un peu
    return Vector((0, -c * court, w)), r

def cles(act, bone, f, loc, rot):
    b = 'pose.bones["%s"].' % bone
    for nom, v in (('location', loc), ('rotation_quaternion', rot)):
        for i, x in enumerate(v):
            c = act.fcurves.find(b + nom, index=i) or act.fcurves.new(b + nom, index=i)
            k = c.keyframe_points.insert(f, x); k.interpolation = 'LINEAR'

def monter(coll):
    S = bpy.context.scene; vues = bpy.context.view_layer; O = bpy.data.objects
    S.frame_set(100); vues.update()
    de = {}                                       # surface de chaque piece
    for F_ in SURFACES:
        for o in O:
            if F_.motif.match(o.name) and not o.name.startswith('AILE_RACINE'): de[o] = F_
    pieces = list(de)
    mobiles = [o for o in pieces if o.animation_data and o.animation_data.action]
    monde = {o: o.matrix_world.copy() for o in pieces}
    # mouvement propre de chaque piece mobile, releve avant de toucher a quoi que ce soit
    propre = {}
    for o in mobiles:
        a = o.animation_data.action; f0, f1 = a.frame_range; propre[o] = []
        F = sorted({int(f0), int(f1), 100} | set(range(int(f0), int(f1) + 1, 5)))
        for f in F:
            S.frame_set(f); vues.update(); propre[o].append((f, o.matrix_world @ monde[o].inverted()))
    S.frame_set(100); vues.update()
    lampes = [o for o in O if o.type == 'LIGHT' and abs(o.matrix_world.translation.y) > 10]
    lm = {o: o.matrix_world.copy() for o in lampes}
    arm = bpy.data.armatures.new('SQUELETTE'); A = O.new('SQUELETTE', arm); coll.objects.link(A)
    vues.objects.active = A; bpy.ops.object.mode_set(mode='EDIT')
    def os_(nom, p, parent=None):
        e = arm.edit_bones.new(nom); e.head = p; e.tail = p + Vector((0, 0.2, 0)); e.roll = 0
        if parent: e.parent = arm.edit_bones[parent]
    tete = {}
    os_('PIVOT', Vector(PIVOT_STAB))
    for F_ in SURFACES:
        for c, s in ((1, 'G'), (-1, 'D')):
            for k, y in enumerate(F_.Y):
                x, z = F_.longeron(y); tete[F_, s, k] = Vector((x, c * y, z)); os_('%s%s%d' % (F_.lettre, s, k), tete[F_, s, k], 'PIVOT' if F_ is QUEUE else None)
    # os d'arrachement : sans effet jusqu'a l'argument de degat 1, puis tout se ramasse en un point dans l'aile (cellule detruite)
    pertes = {o: degats.perte_aile(o) for o in pieces}
    for F_ in SURFACES:
        for a, s in F_.pertes.items():
            for k in range(F_.n): os_('P%d.%d' % (a, k), tete[F_, s, k], '%s%s%d' % (F_.lettre, s, k))
    def porteur(o, s, k): return 'P%d.%d' % (pertes[o], k) if pertes[o] else '%s%s%d' % (de[o].lettre, s, k)
    portee = {}
    for o in mobiles:
        F_ = de[o]; Y = F_.Y; N = F_.n; s = F_.motif.match(o.name).group(2); l = [o] + [x for x in o.children_recursive if x in pieces]
        ys = [abs((monde[x] @ v.co).y) for x in l for v in x.data.vertices]
        k0 = max(0, max([k for k in range(N) if Y[k] <= min(ys)] or [0])); k1 = min(N - 1, min([k for k in range(N) if Y[k] >= max(ys)] or [N - 1]))
        portee[o] = (s, range(k0, k1 + 1))
        for k in range(k0, k1 + 1): os_('%s.%d' % (o.name, k), tete[F_, s, k], porteur(o, s, k))
    bpy.ops.object.mode_set(mode='OBJECT')
    for b in arm.bones: assert (b.matrix_local.to_3x3() - Matrix.Identity(3)).to_4x4().to_3x3().determinant() < 1e-6 and (b.matrix_local.to_3x3() @ Vector((1, 2, 3)) - Vector((1, 2, 3))).length < 1e-4, b.name
    for b in A.pose.bones: b.rotation_mode = 'QUATERNION'
    actions = {}
    def action(arg):
        if arg not in actions: actions[arg] = bpy.data.actions.new('%d_SQUELETTE' % arg)
        return actions[arg]
    F = range(0, 201, 25)
    for F_ in SURFACES:
        for s, c, arg in (('G', 1, F_.args[0]), ('D', -1, F_.args[1])):
            for k, y in enumerate(F_.Y):
                for f in F: cles(action(arg), '%s%s%d' % (F_.lettre, s, k), f, *flexion(F_, y, (f - 100) / 100, c))
    for f in F: cles(action(1723), 'PIVOT', f, Vector(), Quaternion((0, 1, 0), math.radians(12) * (f - 100) / 100))
    for F_, a, s in ((F_, a, s) for F_ in SURFACES for a, s in F_.pertes.items()):
        for k in range(F_.n):
            nom = 'P%d.%d' % (a, k); d = degats.cible(a) - tete[F_, s, k]
            for f, v, e in ((0, Vector(), 1), (100, Vector(), 1), (199, Vector(), 1), (200, d, 0.0005)):
                cles(action(a), nom, f, v, Quaternion())
                for i in range(3):
                    c = action(a).fcurves.find('pose.bones["%s"].scale' % nom, index=i) or action(a).fcurves.new('pose.bones["%s"].scale' % nom, index=i)
                    c.keyframe_points.insert(f, e).interpolation = 'LINEAR'
    for o in mobiles:
        s, ks = portee[o]; arg = int(o.animation_data.action.name.split('_')[0])
        for k in ks:
            for f, D in propre[o]: cles(action(arg), '%s.%d' % (o.name, k), f, D @ tete[de[o], s, k] - tete[de[o], s, k], D.to_quaternion())
    # peau
    for o in pieces:
        p = o if o in portee else o.parent if o.parent in portee else None
        F_ = de[o]; s, ks = portee[p] if p else (F_.motif.match(o.name).group(2), range(F_.n))
        o.animation_data_clear(); o.data = o.data.copy(); o.parent = None; o.matrix_world = monde[o]
        g = {k: o.vertex_groups.new(name='%s.%d' % (p.name, k) if p else porteur(o, s, k)) for k in ks}
        poids = {}
        for v in o.data.vertices:
            u = (abs((monde[o] @ v.co).y) - F_.y0) / (F_.Y[1] - F_.y0); u = min(max(u, ks[0]), ks[-1]); k = min(int(u), max(ks[-1] - 1, ks[0])); t = round(u - k, 3)
            for q, w in ((k, 1 - t), (k + 1, t)):
                if w > 0: poids.setdefault((q, w), []).append(v.index)
        for (q, w), l in poids.items(): g[q].add(l, w, 'REPLACE')
        o.parent = A; o.matrix_parent_inverse = Matrix.Identity(4); o.matrix_world = monde[o]
        m = o.modifiers.new('OS', 'ARMATURE'); m.object = A
    A.animation_data_create()
    for arg, a in sorted(actions.items()):
        t = A.animation_data.nla_tracks.new(); t.name = str(arg); d = int(a.frame_range[0]); q = t.strips.new(a.name, d, a); q.name = a.name
    # feux du saumon : la lampe suit le dernier os
    for s, c, arg in (('G', 1, 1721), ('D', -1, 1722)):
        e = O.new('SAUMON_' + s, None); coll.objects.link(e); e.location = tete[AILE, s, AILE.n - 1]; e.rotation_mode = 'QUATERNION'
        for o in lampes:
            if lm[o].translation.y * c > 0: o.parent = e; o.matrix_parent_inverse = Matrix.Identity(4); vues.update(); o.matrix_world = lm[o]
        e.animation_data_create(); e.animation_data.action = bpy.data.actions.new('%d_SAUMON_%s' % (arg, s))
        for f in F:
            l, r = flexion(AILE, AILE.y1, (f - 100) / 100, c); e.location = tete[AILE, s, AILE.n - 1] + l; e.rotation_quaternion = r
            e.keyframe_insert('location', frame=f); e.keyframe_insert('rotation_quaternion', frame=f)
    for o in (O['SAUMON_G'], O['SAUMON_D']):
        for c in o.animation_data.action.fcurves:
            for k in c.keyframe_points: k.interpolation = 'LINEAR'
    S.frame_set(100); vues.update()
    ecart = max([(o.matrix_world.translation - monde[o].translation).length for o in pieces] + [(o.matrix_world.translation - m.translation).length for o, m in list(lm.items())])
    assert ecart < 1e-4, ecart
    print('AILES SOUPLES', len(pieces), 'pieces,', len(mobiles), 'mobiles,', len(arm.bones), 'os,', len(lampes), 'lampes, dont stabilisateur', sum(f is QUEUE for f in de.values()), 'pieces')
    return A
