# Equipage : le pilote assis de Luke (Pilote_FR_V5_assis.blend, lu seulement), remis en pose mains sur le volant, allege, une seule image.
# Ecrit blender/pilotes.blend (collection PILOTES, repere de l'avion) et textures/finales/PILOTE_{col,roughmet}.png. Lancer :
# logiciels/blender-4.5.18-windows-x64/blender.exe -b <Pilote_FR_V5_assis.blend> --python scripts/blender/235_pilote.py
import bpy, math, os
import numpy as np
from mathutils import Matrix, Vector
R0 = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')); D = os.path.join(R0, 'textures', 'finales'); os.makedirs(D, exist_ok=True)
S = bpy.context.scene; S.frame_set(30); RIG = next(o for o in bpy.data.objects if o.type == 'ARMATURE'); P = RIG.pose.bones
POSE = {b.name: b.matrix.copy() for b in P}; RIG.animation_data_clear()
for b in P: b.matrix = POSE[b.name]; bpy.context.view_layer.update()
TX, TZ, Y = 11.085, -1.065, 0.53                     # origine du personnage : bassin sur l'assise, oeil a la hauteur de l'oeil du pilote
def rig(x, y, z): return Vector((y, -(x - TX), z - TZ))   # avion (y compte depuis l'axe du siege) -> personnage
def tourner(nom, axe, deg):
    b = P[nom]; m = b.matrix.copy(); t = m.translation.copy(); m.translation = (0, 0, 0)
    n = Matrix.Rotation(math.radians(deg), 4, axe) @ m; n.translation = t; b.matrix = n; bpy.context.view_layer.update()
tourner('Spine', 'X', 5); tourner('Head', 'X', -9)   # buste un peu en avant, regard droit devant (un peu vers le bas)
def cible(os, nom, but, pole):
    e = bpy.data.objects.new('CIBLE_' + nom, None); S.collection.objects.link(e); e.location = but
    q = bpy.data.objects.new('POLE_' + nom, None); S.collection.objects.link(q); q.location = pole
    c = P[os].constraints.new('IK'); c.target = e; c.chain_count = 2; c.pole_target = q
    best = None
    for a in range(-180, 180, 5):                    # l'angle qui met le coude (ou le genou) du cote du pole
        c.pole_angle = math.radians(a); bpy.context.view_layer.update(); d = (P[os].head - q.location).length
        if best is None or d < best[0]: best = (d, a)
    c.pole_angle = math.radians(best[1]); bpy.context.view_layer.update(); print('IK', nom, 'ecart mm', round((P[os].tail - e.location).length * 1000, 1), 'angle', best[1])
BARRE = {'L': (.147, 1), 'R': (-.147, -1)}
for c, (y, s) in BARRE.items():
    barre = rig(11.590, y, .075)                     # milieu de la poignee du volant
    m = POSE['Hand.' + c]; poignet = barre + Vector((s * .024, .096, .016))
    cible('Forearm.' + c, 'main_' + c, poignet, Vector((s * .75, .25, .75)))
    m = m.copy(); m.translation = P['Hand.' + c].head; P['Hand.' + c].matrix = m; bpy.context.view_layer.update()
    for doigt in ('Index', 'Middle', 'Ring', 'Little'):  # doigts refermes sur la poignee
        for k, a in (('01', 6), ('02', 30), ('03', 34)): tourner(f'{doigt}.{k}.{c}', 'Z', -s * a)
    tourner(f'Thumb.01.{c}', 'Z', -s * 10); tourner(f'Thumb.02.{c}', 'Z', -s * 18)
    cible('Shin.' + c, 'pied_' + c, rig(11.60, s * .135, -.70 + .108), Vector((s * .16, -2, 1.3)))
    m = POSE['Foot.' + c].copy(); m.translation = P['Foot.' + c].head; P['Foot.' + c].matrix = m; bpy.context.view_layer.update()
# --- une image de 2048 : tenue de face, de dos, visage, couleurs unies
A = np.zeros((2048, 2048, 4), np.float32); A[..., :3] = (.13, .15, .10); A[..., 3] = 1
def pixels(i, w, h):
    j = i.copy(); j.scale(w, h); a = np.empty(w * h * 4, np.float32); j.pixels.foreach_get(a); return a.reshape(h, w, 4)
img = {}
for m in bpy.data.materials:
    n = next((n for n in m.node_tree.nodes if n.type == 'TEX_IMAGE' and n.image), None) if m.node_tree else None
    if n: img[m.name] = n.image
visage = next(k for k in img if k.startswith('Visage'))
CASES = {'face': (0, 512, 1024, 1536), 'dos': (1024, 512, 1024, 1536), visage: (0, 0, 819, 512), 'profil_droit': (1024, 0, 341, 512)}
for k, (x, y, w, h) in CASES.items(): A[y:y + h, x:x + w, :3] = pixels(img[k], w, h)[..., :3]
unis = [m for m in bpy.data.materials if m.users and m.name not in CASES]; UNI = {}
for i, m in enumerate(sorted(unis, key=lambda m: m.name)):
    c = next((n.inputs['Base Color'].default_value for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), m.diffuse_color) if m.use_nodes and m.node_tree else m.diffuse_color
    c = [12.92 * v if v <= .0031308 else 1.055 * v ** (1 / 2.4) - .055 for v in c[:3]]; x, y = 1408 + 128 * (i % 4), 128 * (i // 4); A[y:y + 128, x:x + 128, :3] = c; UNI[m.name] = ((x + 64) / 2048, (y + 64) / 2048); print('UNI', m.name, [round(v, 2) for v in c])
def png(nom, a, lin=False):
    i = bpy.data.images.new(nom, a.shape[1], a.shape[0], alpha=False); i.colorspace_settings.name = 'Non-Color' if lin else 'sRGB'; i.pixels.foreach_set(np.ascontiguousarray(a, np.float32).ravel()); i.filepath_raw = os.path.join(D, nom); i.file_format = 'PNG'; i.save(); return i
col = png('PILOTE_col.png', A); B = np.ones((64, 64, 4), np.float32); B[..., 1] = .78; B[..., 2] = 0; rm = png('PILOTE_roughmet.png', B, True)
M = bpy.data.materials.new('PILOTE'); M.use_nodes = True; nt = M.node_tree; bs = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); bs.inputs['Roughness'].default_value = .78
t = nt.nodes.new('ShaderNodeTexImage'); t.image = col; nt.links.new(t.outputs['Color'], bs.inputs['Base Color']); t = nt.nodes.new('ShaderNodeTexImage'); t.image = rm
# --- pieces figees, allegees, reunies
bpy.context.view_layer.update(); dg = bpy.context.evaluated_depsgraph_get(); GARDE = {'Main': 3000, 'Tete': 7000, 'Oreille': 300}; L = []
for o in [o for o in S.objects if o.type == 'MESH' and not o.name.startswith('Ongle')]:
    ev = o.evaluated_get(dg); me = bpy.data.meshes.new_from_object(ev, preserve_all_data_layers=True, depsgraph=dg); me.transform(ev.matrix_world); noms = [m.name for m in me.materials]
    u = me.uv_layers.active or me.uv_layers.new(); hors = 0
    for p in me.polygons:
        n = noms[p.material_index]
        for i in p.loop_indices:
            if n in CASES: x, y, w, h = CASES[n]; a = u.data[i].uv; hors += not (-.001 <= a.x <= 1.001 and -.001 <= a.y <= 1.001); u.data[i].uv = ((x + min(.998, max(.002, a.x)) * w) / 2048, (y + min(.998, max(.002, a.y)) * h) / 2048)
            else: u.data[i].uv = UNI[n]
        p.material_index = 0
    me.materials.clear(); me.materials.append(M); u.name = 'Float2'
    for x in [x for x in me.uv_layers if x != u]: me.uv_layers.remove(x)
    tri = sum(len(p.vertices) - 2 for p in me.polygons); but = next((v for k, v in GARDE.items() if o.name.startswith(k)), None) or (6000 if tri > 30000 else 3000 if tri > 10000 else 400 if 1000 < tri < 1600 else tri)
    q = bpy.data.objects.new('P_' + o.name, me); S.collection.objects.link(q)
    if but < tri:
        d = q.modifiers.new('ALLEGER', 'DECIMATE'); d.ratio = but / tri; bpy.context.view_layer.update(); neuf = bpy.data.meshes.new_from_object(q.evaluated_get(bpy.context.evaluated_depsgraph_get())); q.modifiers.clear(); q.data = neuf
    if hors: print('UV HORS IMAGE', o.name, hors)
    print('PIECE', o.name, tri, '->', sum(len(p.vertices) - 2 for p in q.data.polygons)); L.append(q)
for o in [o for o in bpy.data.objects if o not in L]: bpy.data.objects.remove(o)
with bpy.context.temp_override(active_object=L[0], object=L[0], selected_objects=L, selected_editable_objects=L): bpy.ops.object.join()
g = L[0]; c = bpy.data.collections.new('PILOTES'); S.collection.children.link(c)
for nom, y in (('PILOTE_G', Y), ('PILOTE_D', -Y)):
    me = g.data.copy(); me.name = nom; me.transform(Matrix.Translation((TX, y, TZ)) @ Matrix.Rotation(math.pi / 2, 4, 'Z')); c.objects.link(bpy.data.objects.new(nom, me))
bpy.data.objects.remove(g); print('PILOTE', sum(len(p.vertices) - 2 for p in me.polygons), 'triangles', [round(v, 2) for v in me.vertices[0].co])
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(R0, 'blender', 'pilotes.blend'), copy=True)
