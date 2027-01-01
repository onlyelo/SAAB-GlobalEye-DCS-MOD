"""Pose dans Blender les textures prises avec piocher.mjs, à leur taille réelle. À importer depuis le script d'un autre projet :
  import sys; sys.dont_write_bytecode = True; sys.path.insert(0, 'D:/DEVELOPPEMENT/GLOBALEYE-DCS/outils/textures'); import poser
  P = poser.Pioche('D:/DEVELOPPEMENT/MON-PROJET')
  P.matiere('TG_SIEGE')            # crée ou refait la matière avec ses images (bpy.data.materials['TG_SIEGE'])
  P.deplier(objet)                 # UV en boîte, à la taille réelle de chaque matière ; ne touche pas aux matières inconnues de la pioche
Unités : mètres, objets à l'échelle 1 ou non (l'échelle de l'objet est prise en compte)."""
import bpy, json, os
import numpy as np
from mathutils import Vector

def transparent(i):
    if i.channels != 4: return False
    v = np.empty(len(i.pixels), np.float32); i.pixels.foreach_get(v); return bool(v[3::4].min() < .99)

class Pioche:
    def __init__(s, projet, couche='Float2'):
        s.R, s.couche, s.T = projet, couche, {}
        for f in ('nouveautes', 'pioche'):
            f = os.path.join(projet, 'textures', f + '.json')
            if os.path.exists(f): s.T.update(json.load(open(f, encoding='utf8')))

    def matiere(s, nom, force=1.0):
        t = s.T[nom]; m = bpy.data.materials.get(nom) or bpy.data.materials.new(nom); m.use_nodes = True; a = m.node_tree; a.nodes.clear(); L = a.links.new
        o = a.nodes.new('ShaderNodeOutputMaterial'); p = a.nodes.new('ShaderNodeBsdfPrincipled'); L(p.outputs[0], o.inputs[0]); o.location, p.location = (600, 0), (300, 0)
        for i, f in enumerate(t['fichiers']):
            g = f.rsplit('_', 1)[1][:-4]; n = a.nodes.new('ShaderNodeTexImage'); n.location = (-500, 300 - 300 * i)
            n.image = bpy.data.images.load(os.path.join(s.R, f), check_existing=True); n.image.colorspace_settings.name = 'sRGB' if g in ('col', 'emi') else 'Non-Color'
            if g == 'col':
                L(n.outputs['Color'], p.inputs['Base Color'])
                if transparent(n.image): L(n.outputs['Alpha'], p.inputs['Alpha'])
            elif g == 'nrm': q = a.nodes.new('ShaderNodeNormalMap'); q.location = (0, 300 - 300 * i); L(n.outputs['Color'], q.inputs['Color']); L(q.outputs[0], p.inputs['Normal'])
            elif g == 'roughmet': q = a.nodes.new('ShaderNodeSeparateColor'); q.location = (0, 300 - 300 * i); L(n.outputs['Color'], q.inputs[0]); L(q.outputs[1], p.inputs['Roughness']); L(q.outputs[2], p.inputs['Metallic'])
            elif g == 'emi': L(n.outputs['Color'], p.inputs['Emission Color']); p.inputs['Emission Strength'].default_value = force
        return m

    def deplier(s, o):
        """Projection en boîte dans le repère de l'objet : U vers l'arrière (-X) quand c'est possible, V vers le haut."""
        me = o.data; u = me.uv_layers.get(s.couche) or me.uv_layers.new(name=s.couche); k = o.matrix_world.to_scale(); fait = 0
        K = Vector([abs(c) for c in k])
        for p in me.polygons:
            m = o.material_slots[p.material_index].material if o.material_slots else None
            t = s.T.get(m.name) if m else None
            if not t or not t.get('metres'): continue
            n, (a, b) = p.normal, t['metres']; ax = max(range(3), key=lambda i: abs(n[i])); fait += 1
            for i in p.loop_indices:
                v = me.vertices[me.loops[i].vertex_index].co; x, y, z = v.x * K.x, v.y * K.y, v.z * K.z
                q = (-x, y) if ax == 2 else (-x, z) if ax == 1 else (y, z)
                u.data[i].uv = (q[0] / a, q[1] / b)
        return fait
