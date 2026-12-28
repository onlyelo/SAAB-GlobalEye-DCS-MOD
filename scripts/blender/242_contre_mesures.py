"""Panneau COUNTERMEASURES du pylone, a la place du panneau audio du copilote (demande de Luke) : rotatifs MODE et PROGRAM, poussoir JAMMER, trois touches rouges PGM, FLARE, CHAFF.
A passer apres 241, sur globaleye.blend et globaleye_edm.blend ; relancable. Ensuite : 222_glb.py, touches.mjs, gravures.mjs, generer_cockpit.mjs, zones, ombres. VUE=1 : sans enregistrer."""
import bpy, os
from mathutils import Vector, Matrix
D = bpy.data; O = D.objects; SRC = D.filepath; bpy.context.scene.frame_set(100); bpy.context.view_layer.update()
def cadre(v, n): return Matrix((Vector((0, -1, 0)), Vector(v), Vector(n))).transposed()       # colonnes : droite, haut, vers soi
PLAF, PYL = cadre((-.942057, 0, .335452), (-.335452, 0, -.942057)), cadre((.993373, 0, .114937), (-.114937, 0, .993373))
def sur(x, y): return Vector((11.29, 0, -.285)) + PYL @ Vector((x, y, 0))
def oter(nom):
    for n in ('PTR_' + nom, 'CK_' + nom):
        if n in O: D.objects.remove(O[n])
for i in range(1, 22): oter('AUDIO_D_%02d' % i)
X, HAUT, BAS = (.112, .158, .204), .1275, .0845
def copier(modele, nom, arg, titre, place, **cles):
    oter(nom); m, p = O['CK_' + modele], O['PTR_' + modele]; o = m.copy(); o.name = 'CK_' + nom; o['clic'] = 'PTR_' + nom; o['arg'] = arg; o['titre'] = titre; o['systeme'] = 'MISSION'
    for k, v in cles.items(): o[k] = v
    for c in m.users_collection: c.objects.link(o)
    o.location = place; t = p.copy(); t.name = 'PTR_' + nom; t.parent = o; t.matrix_parent_inverse = p.matrix_parent_inverse.copy()
    for c in p.users_collection: c.objects.link(t)
    src = m.animation_data.action if m.animation_data else None
    if src:
        ac = src.copy(); ac.name = f'{arg}_CK_{nom}'; o.animation_data_clear(); o.animation_data_create().action = ac
        if ac.slots: o.animation_data.action_slot = ac.slots[0]
    return o, t, src
def animer(o, courbe, points):
    for fc in o.animation_data.action.fcurves if o.animation_data else ():
        while len(fc.keyframe_points): fc.keyframe_points.remove(fc.keyframe_points[0], fast=True)
        for f in points: fc.keyframe_points.insert(f, courbe(fc, f)).interpolation = 'LINEAR'
        fc.update()
# rotatifs a quatre positions, de -67,5 a +67,5 degres ; le modele tourne de -72 a +72 entre les images 100 et 140
for nom, arg, titre, noms, x, repos in (('CM_SEL_MODE', 1430, 'Contre-mesures, mode', 'OFF|MAN|SEMI|AUTO', X[0], .1), ('CM_SEL_PROG', 1431, 'Contre-mesures, programme', 'FLARE|CHAFF|MIXED|HEAVY', X[1], .2)):
    o, t, src = copier('RADAR_METEO_MODE', nom, arg, titre, sur(x, HAUT), typ='SELECTEUR', noms=noms, vmin=0., vmax=.3, pas=.1, defaut=repos, deg=-135., cles=[0., -.5, .3, .5])
    if src: animer(o, lambda fc, f: next(g for g in src.fcurves if g.data_path == fc.data_path and g.array_index == fc.array_index).evaluate(120 + (-67.5 + 4.5 * (f - 100)) / 3.6), [100 + 2.5 * k for k in range(13)])
def presser(o, creux): animer(o, lambda fc, f: o.location[fc.array_index] + (creux[fc.array_index] if f > 150 else 0), (100, 200))
CREUX = PYL @ Vector((0, 0, -.0025))
o, t, _ = copier('GENERATEUR_SECOURS', 'CM_BROUILLAGE', 1432, 'Contre-mesures, brouilleur marche / arrêt', sur(X[2], HAUT), typ='BOUTON', noms='', lampe=3432); presser(o, CREUX)
# touches rouges : les poussoirs d'extincteur du plafond, tournes vers le pylone et reduits ; legende prise dans trois cases neuves de l'atlas des touches (ligne 9, colonnes 10 a 12)
K = .85; R = (PYL @ PLAF.transposed()).to_4x4() @ Matrix.Scale(K, 4)
for i, (nom, titre) in enumerate((('CM_TIR_PROG', 'Contre-mesures, larguer le programme choisi'), ('CM_TIR_LEURRE', 'Contre-mesures, larguer un leurre'), ('CM_TIR_PAILLETTE', 'Contre-mesures, larguer une paillette'))):
    o, t, _ = copier('EXTINCTEUR_BOUTEILLE', nom, 1433 + i, titre, sur(X[i], BAS), lampe=3433 + i, glisse=list(CREUX)); vieux = D.meshes.get('CK_' + nom)
    me = o.data.copy(); me.name = 'CK_' + nom; me.transform(R); o.data = me; uv = me.uv_layers[0].data; k = [m.name for m in me.materials].index('INT_TOUCHES')
    for p in me.polygons:
        if p.material_index == k:
            for l in p.loop_indices: uv[l].uv.x += (10 + i - 15) / 16; uv[l].uv.y += (6 - 9) / 16
    t.location = R @ t.location if t.matrix_parent_inverse == Matrix() else t.location; presser(o, CREUX)
bpy.context.view_layer.update()
for nom in ('CM_SEL_MODE', 'CM_SEL_PROG', 'CM_BROUILLAGE', 'CM_TIR_PROG', 'CM_TIR_LEURRE', 'CM_TIR_PAILLETTE'):
    o, t = O['CK_' + nom], O['PTR_' + nom]; q = [o.matrix_world @ v.co for v in o.data.vertices]
    d = [(PYL.transposed() @ (v - Vector((11.29, 0, -.285)))) for v in q]; print('POSE', nom, [round(v, 4) for v in o.matrix_world.translation], 'x', round(min(v.x for v in d), 4), round(max(v.x for v in d), 4), 'y', round(min(v.y for v in d), 4), round(max(v.y for v in d), 4), 'saillie', round(min(v.z for v in d), 4), round(max(v.z for v in d), 4), 'ptr', [round(v, 4) for v in PYL.transposed() @ (t.matrix_world.translation - Vector((11.29, 0, -.285)))], o.animation_data and o.animation_data.action.name)
print('RESTE', [o.name for o in O if 'AUDIO_D' in o.name])
if not os.environ.get('VUE'): bpy.ops.wm.save_as_mainfile(filepath=SRC, copy=True); print('ECRIT', SRC)
