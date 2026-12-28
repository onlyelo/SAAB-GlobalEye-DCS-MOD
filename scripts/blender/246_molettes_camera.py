"""Molettes CAM BRT et CAM CONT (luminosite et contraste du retour camera) des cinq pupitres, entre CALL / CAM et l'horloge : copies de la molette LUM_ECRAN.
Arguments 5153 et 5154 (+100 par poste). A passer apres 245, sur les deux fichiers ; relancable. Ensuite : 222_glb.py, gravures, generer_cockpit.mjs, zones. VUE=1 : sans enregistrer."""
import bpy, os
from mathutils import Vector
D = bpy.data; O = D.objects; SRC = D.filepath; bpy.context.scene.frame_set(100); bpy.context.view_layer.update()
U, V, B0 = Vector((1, 0, 0)), Vector((0, .66437, .74740)), Vector((0, .778, -.0557)); K = .86
for nom, x, y, arg0, titre, pas, repos in (('CAM_LUM', -.0605, .0245, 5153, 'luminosité de la caméra', 1 / 12, .5), ('CAM_CTR', -.0605, -.0035, 5154, 'contraste de la caméra', .1, .6)):
    for i in range(1, 6):
        m, p = O['CB_OP%d_LUM_ECRAN' % i], O['PTR_OP%d_LUM_ECRAN' % i]; n = 'CB_OP%d_%s' % (i, nom); arg = arg0 + 100 * (i - 1)
        for k in ('PTR_' + n[3:], n):
            if k in O: D.objects.remove(O[k])
        dv = (m.location - B0 - U * O['CONSOLE_%d' % i].location.x); haut = dv - U * dv.dot(U) - V * dv.dot(V)        # hauteur au-dessus de la plaque
        o = m.copy(); o.name = n; o.location = B0 + U * (O['CONSOLE_%d' % i].location.x + x) + V * y + haut; o.scale = [s * K for s in m.scale]
        for c in m.users_collection: c.objects.link(o)
        o['clic'] = 'PTR_' + n[3:]; o['arg'] = arg; o['titre'] = 'Poste %d %s' % (i, titre); o['pas'] = pas; o['defaut'] = repos
        if m.animation_data and m.animation_data.action:
            ac = m.animation_data.action.copy(); ac.name = '%d_%s' % (arg, n); o.animation_data_clear(); o.animation_data_create().action = ac
            if ac.slots: o.animation_data.action_slot = ac.slots[0]
        t = p.copy(); t.name = 'PTR_' + n[3:]; t.parent = o; t.matrix_parent_inverse = p.matrix_parent_inverse.copy()
        for c in p.users_collection: c.objects.link(t)
bpy.context.view_layer.update()
for n in ('CB_OP1_CAM_LUM', 'CB_OP1_CAM_CTR', 'CB_OP5_CAM_CTR'): o = O[n]; print('POSE', n, [round(v, 4) for v in o.matrix_world.translation], o['arg'], o.animation_data and o.animation_data.action.name)
if not os.environ.get('VUE'): bpy.ops.wm.save_as_mainfile(filepath=SRC, copy=True); print('ECRIT', SRC)
