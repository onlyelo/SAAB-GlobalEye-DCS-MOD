"""Vitres du poste vues de l'intérieur : elles portent les gouttes de pluie du jeu (matière verre de type « cockpit »).
Une seule image pour les quatre vitres (0 à 1, sans chevauchement) : le jeu place les gouttes avec ces coordonnées, à la même échelle partout.
Zone balayée : SECTEURS tranches par pare-brise. Argument de la tranche à 0 : vitre mouillée ; à 1 : tranche cachée, donc vue parfaitement claire
(le jeu mouille TOUS les verres du poste, même de type « instrument » : une vitre sèche en matière verre aurait quand même des gouttes, vu en jeu le 27/12/2026 ;
c'est aussi pourquoi la glace de la VTH est en matière ordinaire transparente, voir convertir dans exporter.py).
Arguments 7920 + k à gauche, 7930 + k à droite (k = 0 en bas), calculés par efm/src/poste.h (S_ESSUYE_G0...)."""
import bpy, bmesh, math
from mathutils import Vector, Matrix
import essuie
SECTEURS, ARG = 8, {'G': 7920, 'D': 7930}
VITRES = ('PAREBRISE_G', 'PAREBRISE_D', 'VITRE_LAT_G', 'VITRE_LAT_D')

def plan(o):
    """repère à plat de la vitre : origine, u (vers la droite vu du poste), v (vers le haut)"""
    n = sum((p.normal * p.area for p in o.data.polygons), Vector()); n = (o.matrix_world.to_3x3() @ n).normalized(); v = (Vector((0, 0, 1)) - n * n.z).normalized(); u = v.cross(n).normalized()
    X = [o.matrix_world @ w.co for w in o.data.vertices]; return u, v, min(x.dot(u) for x in X), max(x.dot(u) for x in X), min(x.dot(v) for x in X), max(x.dot(v) for x in X)

def monter(col, matiere_mouillee):
    r = []; F = [plan(bpy.data.objects[n]) for n in VITRES]; L = max(f[3] - f[2] for f in F); H = max(f[5] - f[4] for f in F); cote = max(2 * L, 2 * H) + .06
    print('VITRES', [(n, round(f[3] - f[2], 2), round(f[5] - f[4], 2)) for n, f in zip(VITRES, F)], 'image de', round(cote, 2), 'm')
    def piece(nom, bm, m, arg=None):
        me = bpy.data.meshes.new(nom); bm.to_mesh(me); me.materials.append(m)
        o = bpy.data.objects.new(nom, me); col.objects.link(o); r.append(o)
        N = o.data.attributes['nrm'].data; me.normals_split_custom_set_from_vertices([N[i].vector.normalized() for i in range(len(me.vertices))]); me.attributes.remove(me.attributes['nrm'])
        if arg is not None:
            o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_{nom}')
            for f, v in ((100, True), (149, True), (150, False), (200, False)): o.VISIBLE = v; o.keyframe_insert('VISIBLE', frame=f)
    for i, (nom, (u, v, u0, u1, v0, v1)) in enumerate(zip(VITRES, F)):
        o = bpy.data.objects[nom]; bm = bmesh.new(); bm.from_mesh(o.data); bm.transform(o.matrix_world); bm.normal_update()
        nl = bm.verts.layers.float_vector.new('nrm')
        for w in bm.verts: w[nl] = w.normal
        c = nom[-1]; tranches = []
        if nom.startswith('PAREBRISE'):
            P = essuie.poses(o, 1 if c == 'G' else -1); Z = P[len(P) // 2][5]; P = [P[round(k * (len(P) - 1) / SECTEURS)] for k in range(SECTEURS + 1)]; D = essuie.DEMI
            B = [(p[3] - p[4] * D, p[3] + p[4] * D) for p in P]                   # bouts du balai à chaque limite de tranche
            for (la, ha), (lb, hb) in zip(B, B[1:]):                              # tranche : entre deux positions du balai et entre les cordes de ses deux bouts
                N = []
                for p, q, vers in ((la, ha, hb - ha), (lb, hb, ha - hb), (la, lb, ha - la), (ha, hb, la - ha)):
                    m = (q - p).cross(Z).normalized(); N.append((p, m if m.dot(vers) > 0 else -m))
                tranches.append(N)
            for N in tranches:
                for p, m in N: bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=p, plane_no=m, dist=1e-5)
            pris = set()
            for i_t, N in enumerate(tranches):
                T = [f for f in bm.faces if f not in pris and all((f.calc_center_median() - p).dot(m) > 0 for p, m in N)]; pris |= set(T); tranches[i_t] = T
        uv = bm.loops.layers.uv.verify(); cu, cv = (i % 2 + .5) / 2, (i // 2 + .5) / 2
        for f in bm.faces:
            f.smooth = True
            for l in f.loops: p = l.vert.co; l[uv].uv = (cu + (p.dot(u) - (u0 + u1) / 2) / cote, cv + (p.dot(v) - (v0 + v1) / 2) / cote)
        bm.faces.index_update(); lot = [{f.index for f in t} for t in tranches]
        def garder(ids):
            b = bm.copy(); b.faces.ensure_lookup_table(); bmesh.ops.delete(b, geom=[f for f in b.faces if f.index not in ids], context='FACES'); return b
        pris = set().union(*lot) if lot else set(); b = garder({f.index for f in bm.faces} - pris); piece('PB_' + nom, b, matiere_mouillee); b.free()
        for k, t in enumerate(lot):
            b = garder(t); piece(f'PB_{c}{k}', b, matiere_mouillee, ARG[c] + k); b.free()
        if lot: print('BALAYAGE', c, [len(t) for t in lot], 'surface', round(sum(f.calc_area() for t in tranches for f in t), 3), 'm2')
        bm.free()
    return r
