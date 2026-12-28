"""Jambes des deux pilotes : hanche, genou et cheville ajoutés au squelette de PILOTE-3D (où les jambes sont d'un seul bloc), et leurs mouvements. Appelé par cabine.py.
Numéros (cockpit/equipage_actions.json) : base + 18 et 19 pied gauche, pied droit (0 : posé à plat devant le siège, 1 : sur la pédale) ; + 20 palonnier (-1 à 1) ; + 21 et 22 frein gauche, droit.
Palonnier et frein se calculent pied posé : Systems/volant_pilotes.lua les multiplie par la place du pied. Un os par mouvement, comme les bras.
Pédales : docs/ATELIER_COCKPIT.md, partie « Palonnier ». Repère du .blend, mètres."""
import bpy, numpy as np
from math import cos, sin, radians, pi
from mathutils import Vector, Matrix, Quaternion
HANCHE, GENOU, CHEVILLE = (11.110, .096, -.115), (11.500, .216, -.152), (11.520, .175, -.586)   # au repos ; y : écart au milieu du siège, à gauche comme à droite
RECUL = 13                     # degrés : tibia ramené vers le siège quand le pied quitte les pédales ; la cuisse ne bouge pas, les mains s'y posent
APPUI, CHARNIERE = Vector((11.917, 0, -.498)), Vector((11.879, 0, -.559))
COURSE, FREIN = .055, 9        # m ; degrés de cheville à fond de frein
RAMPE = lambda x: -.697 + .30 * (x - 11.638)
PEDALE_Y = .134                # écart au milieu du siège
MILIEU = {'G': .53, 'D': -.53}; BASE = {'G': 4200, 'D': 4300}
doux = lambda t: t * t * (3 - 2 * t)


def pas(x, a, b): return doux(np.clip((x - a) / (b - a), 0, 1))
def repere(axe, travers):
    e = axe.normalized(); t = (travers - travers.dot(e) * e).normalized(); return Matrix((e, t, e.cross(t))).transposed()


def poids(o, q, os):
    """partage le poids du bloc JAMBES entre le bassin et les trois os de chaque jambe"""
    me = o.data; g = o.vertex_groups.get('JAMBES')
    if not g: return
    noms = {x.index: x.name for x in o.vertex_groups}; G = {n: o.vertex_groups.new(name=n) for n in {n for t in os.values() for n in t}}; n = 0
    for v in me.vertices:
        w = next((x.weight for x in v.groups if x.group == g.index), 0)
        if w <= 0: continue
        p = v.co; s = 'G' if p.y > MILIEU[q] else 'D'; H, K, C, _, _ = os_places(q, s); u, t = (K - H).normalized(), (C - K).normalized()
        cuisse = float(pas((p - H).dot(u), -.01, .13) * pas(abs(p.y - MILIEU[q]), 0, .05))
        if p.z < -.21: cuisse = 1.
        tibia = float(pas((p - K).dot((u + t).normalized()), -.055, .055)); pied = float(pas((p - C).dot((Vector((1, 0, 0)) + t).normalized()), -.04, .03)) if p.z < -.45 else 0.
        parts = {'JAMBES': 1 - cuisse, os[s][0]: cuisse * (1 - tibia), os[s][1]: cuisse * tibia * (1 - pied), os[s][2]: cuisse * tibia * pied}
        tout = {noms[x.group]: x.weight for x in v.groups if x.group != g.index}
        for k, x in parts.items(): tout[k] = tout.get(k, 0) + x * w
        garde = sorted(((x, k) for k, x in tout.items() if x > .004), reverse=True)[:4]; total = sum(x for x, _ in garde)
        for x in o.vertex_groups:
            if x.name in tout or x.index == g.index: x.remove([v.index])
        for x, k in garde: (G.get(k) or o.vertex_groups[k]).add([v.index], x / total, 'REPLACE')
        n += 1
    return n


def os_places(q, s):
    k = 1 if s == 'G' else -1; f = lambda p: Vector((p[0], MILIEU[q] + k * p[1], p[2])); talon, pointe = Vector((11.465, MILIEU[q] + k * .168, -.697)), Vector((11.655, MILIEU[q] + k * .205, -.697))   # sous la semelle : talon, avant du pied
    return f(HANCHE), f(GENOU), f(CHEVILLE), talon, pointe


class Jambe:
    def __init__(self, q, s):
        self.q, self.s, self.k = q, s, 1 if s == 'G' else -1; self.H, self.K, self.C, self.talon, self.pointe = os_places(q, s)
        self.a, self.b = (self.K - self.H).length, (self.C - self.K).length; self.L = (self.pointe - self.talon).length
        self.trav = (self.K - self.H).cross(self.C - self.K).normalized(); self.R0 = repere(self.K - self.H, self.trav), repere(self.C - self.K, self.trav); self.P0 = repere(self.pointe - self.talon, Vector((0, 1, 0)))
        m = (self.H + self.C) / 2; self.pole0 = (self.K - m).normalized()
        th = Quaternion(self.trav, radians(RECUL)); self.Cr = self.K + th @ (self.C - self.K)                                        # pied retiré
        e = Vector((0, 1, 0)); av = self.pointe - self.C; bas = self.Cr.z - (-.697); self.Rr = Quaternion(e, self._incline(av, bas)).to_matrix()

    def _incline(self, av, bas):
        """cheville un peu haute : la pointe reste au sol"""
        return min((abs((Quaternion(Vector((0, 1, 0)), radians(d / 4)) @ av).z + bas), d) for d in range(-10, 60))[1] / 4 * pi / 180

    def pose_pedale(self, b):
        """pied à plat contre la plaque, talon sur la rampe : place de la cheville, rotation du pied"""
        y = MILIEU[self.q] + self.k * PEDALE_Y; sens = b if self.s == 'D' else -b; d = Vector((.574, 0, .819)); A = Vector((APPUI.x + COURSE * sens, y, APPUI.z))
        t = (A.z - (-.697 + .30 * (A.x - 11.638))) / (d.z - .30 * d.x); talon = A - d * t + d * .004; R = repere(d, Vector((0, 1, 0))) @ self.P0.transposed()
        return talon + R @ (self.C - self.talon), R

    def rotations(self, C, R, pole):
        """rotations, comptées depuis le repos, de la cuisse, du tibia et du pied, pour une cheville en C"""
        v = C - self.H; d = min(v.length, (self.a + self.b) * .9985); e = v.normalized(); x = (self.a ** 2 - self.b ** 2 + d * d) / (2 * d); h = max(0, self.a ** 2 - x * x) ** .5
        p = (pole - pole.dot(e) * e).normalized(); K = self.H + e * x + p * h; C = self.H + e * d; t = (K - self.H).cross(C - K).normalized()
        return repere(K - self.H, t) @ self.R0[0].transposed(), repere(C - K, t) @ self.R0[1].transposed(), R

    def pied(self, a):
        """a : 0 retiré, 1 sur la pédale au neutre. Le pied se lève, avance, puis se pose."""
        C1, R1 = self.pose_pedale(0); t = doux(a); C = self.Cr.lerp(C1, t) + Vector((.03, 0, .012)) * sin(pi * a); R = self.Rr.to_quaternion().slerp(R1.to_quaternion(), doux(min(1, a * 1.1))).to_matrix()
        return self.rotations(C, R, self.pole0.lerp(Vector((.5, self.k * .22, .84)).normalized(), t).normalized())

    def palonnier(self, b):
        C, R = self.pose_pedale(b); return self.rotations(C, R, Vector((.5, self.k * .22, .84)).normalized())


def cles(arm, action, valeurs):
    """valeurs : {os: [(image, rotation autour de la tête de l'os, repère du .blend)]}"""
    A = bpy.data.actions.new(action); piste = arm.animation_data.nla_tracks.new(); piste.name = action; arm.animation_data.action = A
    for nom, l in valeurs.items():
        pb = arm.pose.bones[nom]; pb.rotation_mode = 'QUATERNION'; M = arm.data.bones[nom].matrix_local.to_3x3(); avant = None
        for f, R in l:
            x = (M.inverted() @ R @ M).to_quaternion()
            if avant and avant.dot(x) < 0: x.negate()
            avant = x.copy(); pb.rotation_quaternion = x; pb.keyframe_insert('rotation_quaternion', frame=f)
        pb.rotation_quaternion = (1, 0, 0, 0)
    for c in A.fcurves:
        for k in c.keyframe_points: k.interpolation = 'LINEAR'
    arm.animation_data.action = None; d = min(f for l in valeurs.values() for f, _ in l); s = piste.strips.new(action, int(d), A); s.extrapolation = 'NOTHING'; s.blend_type = 'REPLACE'


def jambes(arm, corps, q):
    """arm : EQUIPAGE_<q>_OS ; corps : les objets à articuler"""
    noms = {s: {m: [f'{p}_{s}_{m}' for p in ('CUISSE', 'TIBIA', 'PIED')] for m in 'RP'} for s in 'GD'}; J = {s: Jambe(q, s) for s in 'GD'}; os = {s: [noms[s]['P'][0], noms[s]['P'][1], f'PIED_{s}_F'] for s in 'GD'}
    v = bpy.context.view_layer; cache = arm.hide_viewport; arm.hide_viewport = False; arm.hide_set(False)
    for o in v.objects.selected: o.select_set(False)
    v.objects.active = arm; bpy.ops.object.mode_set(mode='EDIT'); inv = arm.matrix_world.inverted()
    for s, j in J.items():
        parent = 'JAMBES'
        for i, p in enumerate((j.H, j.K, j.C)):
            for n in [noms[s]['R'][i], noms[s]['P'][i]] + ([f'PIED_{s}_F'] if i == 2 else []):
                e = arm.data.edit_bones.new(n); e.head = inv @ p; e.tail = e.head + Vector((0, 0, .04)); e.parent = arm.data.edit_bones[parent]; e.use_deform = n in os[s]; parent = n
    bpy.ops.object.mode_set(mode='OBJECT'); arm.hide_viewport = cache
    for o in corps: print('JAMBES', o.name, poids(o, q, os), 'points')
    I = Matrix.Identity(3); B = BASE[q]
    def suite(j, D): return D[0], D[0].transposed() @ D[1], D[1].transposed() @ D[2]                        # chaque os compte sa rotation depuis celui d'avant
    pose = {s: suite(j, j.pied(1)) for s, j in J.items()}
    for rang, s, mot in ((18, 'G', 'pied_gauche'), (19, 'D', 'pied_droit')):
        T = {n: [] for n in noms[s]['R']}
        for i in range(26):
            for n, R in zip(noms[s]['R'], suite(J[s], J[s].pied(i / 25))): T[n].append((100 + 4 * i, R))
        cles(arm, f'{B + rang}_{mot}_{q}', T)
    T = {}
    for s, j in J.items():
        # dans la chaîne, l'os du palonnier vient après celui du pied : il ne porte que la différence avec le neutre
        for i in range(9):
            b = i / 4 - 1
            for n, R, N in zip(noms[s]['P'], suite(j, j.palonnier(b)), pose[s]): T.setdefault(n, []).append((25 * i, N.transposed() @ R))
    cles(arm, f'{B + 20}_palonnier_{q}', T)
    for rang, s, mot in ((21, 'G', 'frein_gauche'), (22, 'D', 'frein_droit')): cles(arm, f'{B + rang}_{mot}_{q}', {f'PIED_{s}_F': [(100, I), (150, Quaternion((0, 1, 0), radians(FREIN / 2)).to_matrix()), (200, Quaternion((0, 1, 0), radians(FREIN)).to_matrix())]})
    print('JAMBES', q, 'portée au neutre %.3f, pédale loin %.3f, jambe tendue %.3f' % ((J['G'].pose_pedale(0)[0] - J['G'].H).length, (J['G'].pose_pedale(-1)[0] - J['G'].H).length, J['G'].a + J['G'].b))
