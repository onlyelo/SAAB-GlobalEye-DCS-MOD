"""Camera du nez (EVS, image de la VTH) avancee contre le joint du radome, plus courte et plus basse, comme sur les photos (50294425573 et nose.PNG : 0,35 m de long, 7 cm de haut, juste derriere le joint).
Chaque point garde sa hauteur au-dessus de la peau, reduite. A passer apres 243, sur les deux fichiers ; une seule fois (repere : cle 'avancee'). VUE=1 : image sans enregistrer."""
import bpy, os, math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D = bpy.data; O = D.objects; SRC = D.filepath; S = bpy.context.scene; S.frame_set(100); bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get()
AV0, LONG0, AV1, LONG1 = 13.339, .437, 13.435, .36
V, F = [], []
for o in O:
    if o.type == 'MESH' and any(c.name in ('FUSELAGE', 'RADAR') for c in o.users_collection) and not o.hide_get():
        n = len(V); V += [o.matrix_world @ v.co for v in o.data.vertices]; F += [[n + i for i in p.vertices] for p in o.data.polygons]
T = BVHTree.FromPolygons(V, F)
def peau(x, y): h = T.ray_cast(Vector((x, y, 1.0)), Vector((0, 0, -1))); assert h[0] is not None, (x, y); return h[0].z
e = O['EVS']; print('PEAU', [(x, round(peau(x, 0), 3)) for x in (12.9, 13.1, 13.3, 13.44, 13.5, 13.7)])
haut = max((e.matrix_world @ v.co).z - peau((e.matrix_world @ v.co).x, (e.matrix_world @ v.co).y) for v in e.data.vertices); K = .085 / haut; print('SAILLIE', round(haut, 3), 'facteur', round(K, 3))
if not e.get('avancee'):
    for n in ('EVS', 'EVS_VITRE'):
        o = O[n]; M = o.matrix_world.copy(); I = M.inverted(); vus = set()
        for v in o.data.vertices:
            q = M @ v.co; h = q.z - peau(q.x, q.y); q.x = AV1 - (AV0 - q.x) * LONG1 / LONG0; q.y *= .9; q.z = peau(q.x, q.y) + (h * K if h > 0 else h); v.co = I @ q
        o.data.update(); o['avancee'] = 1
bpy.context.view_layer.update()
for n in ('EVS', 'EVS_VITRE', 'NEZ_RADOME'):
    q = [O[n].matrix_world @ v.co for v in O[n].data.vertices]; print('POSE', n, [round(min(v[k] for v in q), 3) for k in range(3)], [round(max(v[k] for v in q), 3) for k in range(3)])
if os.environ.get('VUE'):
    for o in O:
        if o.type == 'MESH': o.hide_render = not any(c.name in ('FUSELAGE', 'CAPTEURS', 'ANTENNES', 'CARENAGES', 'RADAR', 'SONDES') for c in o.users_collection)
    c = D.cameras.new('p'); co = O.new('p', c); S.collection.objects.link(co); S.camera = co; c.lens = 60; p = Vector((15.2, 2.6, .5)); co.location = p; co.rotation_euler = (Vector((13.2, 0, 0)) - p).to_track_quat('-Z', 'Y').to_euler()
    S.render.engine = 'BLENDER_WORKBENCH'; S.display.shading.light = 'STUDIO'; S.display.shading.color_type = 'TEXTURE'; S.render.resolution_x, S.render.resolution_y, S.render.resolution_percentage = 1000, 640, 100
    S.render.filepath = os.path.join(os.environ['TEMP'], 'evs_neuf.png'); bpy.ops.render.render(write_still=True)
else: bpy.ops.wm.save_as_mainfile(filepath=SRC, copy=True); print('ECRIT', SRC)
