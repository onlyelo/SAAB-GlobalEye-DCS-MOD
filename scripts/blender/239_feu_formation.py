"""Bouton rotatif des feux de formation au plafond, panneau LIGHTS / WIPERS, entre LOGO et L WIPER (demande de Luke) : CK_FEU_FORMATION, copie du bouton d'eclairage du plafond en plus petit.
Relancable, sur globaleye.blend et globaleye_edm.blend ; a passer apres 238. Ensuite : 222_glb.py, gravures (outils/textures), generer_cockpit.mjs. VUE=1 : sans enregistrer."""
import bpy, os
from mathutils import Vector
D = bpy.data; O = D.objects; SRC = D.filepath; NOM, ARG, K, Y = 'FEU_FORMATION', 7950, .8, -.0995
bpy.context.scene.frame_set(100)
m, p = O['CK_ECLAIRAGE_PLAFOND'], O['PTR_ECLAIRAGE_PLAFOND']; w = O['CK_ESSUIE_GLACE_G']; l = O['CK_FEU_DERIVE']
for n in ('PTR_' + NOM, 'CK_' + NOM):
    if n in O: D.objects.remove(O[n])
o = m.copy(); o.name = 'CK_' + NOM; o.scale = [s * K for s in m.scale]
for c in m.users_collection: c.objects.link(o)
# meme hauteur au-dessus de la tole que le modele : distance de son origine au panneau, le long de la normale
N = Vector((-.33545, 0, -.94206)); dg = bpy.context.evaluated_depsgraph_get(); pan = O['PANNEAU_SUPERIEUR']; I = pan.matrix_world.inverted()
def tole(x, y): h = pan.ray_cast(I @ (Vector((x, y, .85)) + N * .15), I.to_3x3() @ -N); assert h[0]; return pan.matrix_world @ h[1]
a = m.matrix_world.translation; r = pan.closest_point_on_mesh(I @ a); haut = (a - pan.matrix_world @ r[1]).dot(N); print('hauteur du modele', round(haut, 5))
c = l.matrix_world.translation.copy(); c.y = Y; q = pan.matrix_world @ pan.closest_point_on_mesh(I @ c)[1]; o.location = q + N * haut * K; print('pose', [round(v, 4) for v in o.location])
assert o.parent is None
for k in m.keys(): o[k] = m[k]
o['clic'] = 'PTR_' + NOM; o['arg'] = ARG; o['titre'] = 'Feux de formation'; o['systeme'] = 'FEUX_EXT'
if m.animation_data and m.animation_data.action:
    ac = m.animation_data.action.copy(); ac.name = f'{ARG}_CK_{NOM}'; o.animation_data_clear(); o.animation_data_create().action = ac
    if ac.slots: o.animation_data.action_slot = ac.slots[0]
t = p.copy(); t.name = 'PTR_' + NOM; t.parent = o; t.matrix_parent_inverse = p.matrix_parent_inverse.copy()
for c in p.users_collection: c.objects.link(t)
bpy.context.view_layer.update(); print('OK', o.name, o['arg'], o.animation_data and o.animation_data.action and o.animation_data.action.name, [round(v, 4) for v in t.matrix_world.translation])
if not os.environ.get('VUE'): bpy.ops.wm.save_as_mainfile(filepath=SRC.replace('_avant_lanceurs', ''), copy=True); print('ECRIT', SRC.replace('_avant_lanceurs', ''))
