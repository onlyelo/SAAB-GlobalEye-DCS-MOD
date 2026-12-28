"""Ligne des feux au plafond (demande de Luke) : trois rotatifs A B C D (NAV, BEACON, STROBE), feux ranges par famille, essuie-glaces dans le bloc ANTI-ICE.
A passer apres 240, sur globaleye.blend et globaleye_edm.blend ; relancable. Ensuite : 222_glb.py, gravures, generer_cockpit.mjs, ombres. VUE=1 : sans enregistrer."""
import bpy, os
from mathutils import Vector
D = bpy.data; O = D.objects; SRC = D.filepath; bpy.context.scene.frame_set(100); bpy.context.view_layer.update()
pan = O['PANNEAU_SUPERIEUR']; I = pan.matrix_world.inverted()
def sur(x, y): z = .9375 - (x - 11.515) * .3561; return pan.matrix_world @ pan.closest_point_on_mesh(I @ Vector((x, y, z)))[1]
BAS, HAUT, BLOC = 11.8824, 11.7030, 11.6530    # x : ligne du bas, essuie-glaces, selecteurs ANTI-ICE
PLACE = dict(FEU_NAV=(BAS, .2715), FEU_NAV_MODE=(BAS, .2352), FEU_FORMATION=(BAS, .1990), FEU_DERIVE=(BAS, .1635),
    FEU_BALISE=(BAS, .1265), FEU_BALISE_MODE=(BAS, .0902), FEU_ECLAT=(BAS, .0540), FEU_ECLAT_MODE=(BAS, .0177),
    PHARE_G=(BAS, -.0180), PHARE_NEZ=(BAS, -.0540), PHARE_D=(BAS, -.0902), PHARE_ROULAGE=(BAS, -.1265),
    FEU_AILE=(BAS, -.1635), SIGNE_CEINTURE=(BAS, -.1995), SIGNE_FUMEE=(BAS, -.2355), ISSUES_SECOURS=(BAS, -.2715),
    ESSUIE_GLACE_G=(HAUT, .2465), ESSUIE_GLACE_D=(HAUT, .1885), DEGIVRAGE_SOURCE=(BLOC, .2465), DEGIVRAGE_MODE=(BLOC, .1885))
ROT = dict(FEU_NAV_MODE=(7971, 'Mode des feux de navigation'), FEU_BALISE_MODE=(7972, 'Mode des feux anticollision rouges'), FEU_ECLAT_MODE=(7973, 'Mode des feux à éclats blancs'))
m, p = O['CK_FEU_FORMATION'], O['PTR_FEU_FORMATION']
for nom, (arg, titre) in ROT.items():
    for n in ('PTR_' + nom, 'CK_' + nom):
        if n in O: D.objects.remove(O[n])
    o = m.copy(); o.name = 'CK_' + nom; o['clic'] = 'PTR_' + nom; o['arg'] = arg; o['titre'] = titre; o['typ'] = 'SELECTEUR'; o['noms'] = 'A|B|C|D'; o['vmin'] = 0.; o['vmax'] = .3; o['pas'] = .1; o['defaut'] = 0.
    o['deg'] = -135.; o['cles'] = [0., -.5, .3, .5]
    for c in m.users_collection: c.objects.link(o)
    if m.animation_data and m.animation_data.action:           # de -67,5 a +67,5 degres entre 0 et 0,3 ; le modele tourne de 270 degres entre 0 et 1
        src = m.animation_data.action; ac = src.copy(); ac.name = f'{arg}_CK_{nom}'; o.animation_data_clear(); o.animation_data_create().action = ac
        if ac.slots: o.animation_data.action_slot = ac.slots[0]
        for fc in ac.fcurves:
            f0 = next(g for g in src.fcurves if g.data_path == fc.data_path and g.array_index == fc.array_index)
            while len(fc.keyframe_points): fc.keyframe_points.remove(fc.keyframe_points[0], fast=True)
            for k in range(0, 13):                              # valeur v = k/40 ; angle voulu -67,5 + 450 v ; image du modele : 150 + angle / 2,7
                v = k / 40; q = fc.keyframe_points.insert(100 + 100 * v, f0.evaluate(150 + (-67.5 + 450 * v) / 2.7)); q.interpolation = 'LINEAR'
            fc.update()
    t = p.copy(); t.name = 'PTR_' + nom; t.parent = o; t.matrix_parent_inverse = p.matrix_parent_inverse.copy()
    for c in p.users_collection: c.objects.link(t)
# deplacer les commandes, avec leur visserie : ecrou et bague (EMBASES_BASCULEURS), platine a six pans (PANNEAU_SUPERIEUR)
def ilots(ob):
    me = ob.data; P = [ob.matrix_world @ v.co for v in me.vertices]; vois = [set() for _ in P]
    for e in me.edges: a, b = e.vertices; vois[a].add(b); vois[b].add(a)
    vu = [False] * len(P); r = []
    for i in range(len(P)):
        if vu[i]: continue
        pile, l = [i], []; vu[i] = True
        while pile:
            a = pile.pop(); l.append(a)
            for b in vois[a]:
                if not vu[b]: vu[b] = True; pile.append(b)
        r.append((l, sum((P[k] for k in l), Vector()) / len(l), max((P[k] - P[l[0]]).length for k in l)))
    return P, [x for x in r if x[2] < .03]
visserie = [(ob, *ilots(ob)) for ob in (O['EMBASES_BASCULEURS'], pan)]; mouv = [{} for _ in visserie]; poses = {}
for nom, (x, y) in PLACE.items():
    o = O['CK_' + nom]; av = o.location.copy(); neuf = sur(x, y)
    if nom not in ROT:
        neuf = neuf + (av - sur(av.x, av.y)); d = neuf - av
        if o['genre'] == 'TOG':
            n = []
            for (ob, P, L), m_ in zip(visserie, mouv):
                q = [k for k, (l, c, t_) in enumerate(L) if (c - av).length < .016]; n.append(len(q))
                for k in q: assert k not in m_, nom; m_[k] = d
            print(nom, 'pieces', n, [round(v, 4) for v in d]); assert n[0]
    poses[nom] = neuf
for nom, v in poses.items(): O['CK_' + nom].location = v
for (ob, P, L), m_ in zip(visserie, mouv):
    WI = ob.matrix_world.inverted()
    for k, d in m_.items():
        for i in L[k][0]: ob.data.vertices[i].co = WI @ (P[i] + d)
    ob.data.update()
bpy.context.view_layer.update()
for nom in PLACE: print('PLACE', nom, [round(v, 4) for v in O['CK_' + nom].matrix_world.translation], O['CK_' + nom].animation_data and O['CK_' + nom].animation_data.action and O['CK_' + nom].animation_data.action.name)
if not os.environ.get('VUE'): bpy.ops.wm.save_as_mainfile(filepath=SRC, copy=True); print('ECRIT', SRC)
