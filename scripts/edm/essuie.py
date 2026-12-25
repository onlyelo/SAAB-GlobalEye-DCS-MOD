"""Essuie-glaces : un bras et son balai par pare-brise, faits a l'export (rien dans le .blend).
Pivot en bas, pres du montant central ; range le long du bas de la vitre, il remonte jusqu'au montant.
Argument : 0 = range, 1 = en haut. Exterieur 1724 (gauche) et 1725 (droite), poste 7902 et 7903."""
import bpy, bmesh, math
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

LONG, PIVOT = 0.40, (0.11, 0.030)      # longueur du balai compris le bras ; pivot : ecart au plan de l'avion, distance au bord bas
RANGE, HAUT, PAS = 6.0, 74.0, 16       # angles depuis le bas de la vitre (degres), nombre de poses

def poses(vitre, s):
    """Pour chaque angle : origine, direction du bras, normale. Le bras part du pivot et son bout touche la vitre."""
    me = vitre.data; mw = vitre.matrix_world
    b = BVHTree.FromPolygons([mw @ v.co for v in me.vertices], [tuple(p.vertices) for p in me.polygons])
    centre = sum((mw @ v.co for v in me.vertices), Vector()) / len(me.vertices)
    def sur(p):
        q, n, _, _ = b.find_nearest(p); n = n.normalized()
        return q, (n if n.x + n.z > 0 else -n)
    bas = [mw @ v.co for v in me.vertices if abs(abs((mw @ v.co).y) - PIVOT[0]) < 0.06]
    p0 = min(bas, key=lambda p: p.z); p0 = Vector((p0.x, s * PIVOT[0], p0.z))
    o, n = sur(p0); haut = (Vector((-1, 0, 1)) - n * n.dot(Vector((-1, 0, 1)))).normalized()
    o, n = sur(o + haut * PIVOT[1]); haut = (haut - n * n.dot(haut)).normalized()
    # direction du bas de la vitre, vers l'exterieur
    bord = sorted((mw @ v.co for v in me.vertices), key=lambda p: (p - o).dot(haut))[:30]
    loin = max(bord, key=lambda p: s * p.y); e = loin - o; e = (e - n * n.dot(e)).normalized()
    cote = n.cross(e).normalized();  cote = cote if cote.dot(haut) > 0 else -cote
    r = []
    for i in range(PAS + 1):
        a = math.radians(RANGE + (HAUT - RANGE) * i / PAS)
        d = (e * math.cos(a) + cote * math.sin(a)).normalized(); q = o
        for _ in range(40):                      # marche le long de la vitre
            q, m = sur(q + d * (LONG / 40)); d = (d - m * m.dot(d)).normalized()
        milieu, mn = sur(o + (q - o) / 2)
        x = (q - o).normalized(); z = (mn - x * x.dot(mn)).normalized()
        r.append((o + n * 0.004, x, z, (q - o).length, [(sur(o + x * t)[0] - (o + x * t)).dot(z) for t in (0.1, 0.2, 0.3)]))
    return r

def forme(fleche):
    bm = bmesh.new()
    def barre(x0, x1, y, l, z0, h, f=0.0, n=8):
        t = []
        for i in range(n + 1):
            x = x0 + (x1 - x0) * i / n; dz = f * 4 * (x / LONG) * (1 - x / LONG)
            t.append([bm.verts.new((x, y + a, z0 + dz + b)) for a, b in ((-l, 0), (l, 0), (l, h), (-l, h))])
        for a, b in zip(t, t[1:]):
            for k in range(4): bm.faces.new((a[k], a[(k + 1) % 4], b[(k + 1) % 4], b[k]))
        bm.faces.new(t[0][::-1]); bm.faces.new(t[-1])
    barre(0.10, LONG, 0, 0.0025, 0.0, 0.010, fleche)          # lame
    barre(0.10, LONG, 0, 0.006, 0.010, 0.004, fleche)         # monture
    barre(-0.012, 0.27, 0, 0.006, 0.016, 0.007, fleche, 6)    # bras
    bmesh.ops.create_cone(bm, cap_ends=True, segments=16, radius1=0.016, radius2=0.013, depth=0.026, matrix=Matrix.Translation((0, 0, 0.010)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    uv = bm.loops.layers.uv.new('Float2')
    for f in bm.faces:
        for l in f.loops: l[uv].uv = (l.vert.co.x * 2, l.vert.co.y * 2)
    return bm

def monter(col, args, parent=None):
    """args : (gauche, droite). Renvoie les deux objets."""
    r = []
    for c, s, arg in (('G', 1, args[0]), ('D', -1, args[1])):
        P = poses(bpy.data.objects['PAREBRISE_' + c], s)
        fl = sum(p[4][1] for p in P) / len(P)
        bm = forme(fl); me = bpy.data.meshes.new('ESSUIE_' + c); me.materials.append(bpy.data.materials['INT_NOIR']); bm.to_mesh(me); bm.free()
        o = bpy.data.objects.new('ESSUIE_' + c, me); col.objects.link(o)
        if parent: o.parent = parent; o.matrix_parent_inverse = Matrix.Identity(4)
        o.rotation_mode = 'QUATERNION'; o.animation_data_create(); o.animation_data.action = bpy.data.actions.new(f'{arg}_ESSUIE_{c}')
        avant = None; ecart = 0
        for i, (org, x, z, L, g) in enumerate(P):
            q = Matrix((x, z.cross(x), z)).transposed().to_quaternion()
            if avant and avant.dot(q) < 0: q.negate()
            avant = q; o.location = org; o.rotation_quaternion = q
            o.keyframe_insert('rotation_quaternion', frame=100 + 100 * i / PAS)
            ecart = max(ecart, max(abs(v - fl * k) for v, k in zip(g, (0.75, 1, 0.75))))
        for f in o.animation_data.action.fcurves:
            for k in f.keyframe_points: k.interpolation = 'LINEAR'
        print('ESSUIE', c, 'arg', arg, 'pivot', [round(v, 3) for v in P[0][0]], 'courbure mm', round(fl * 1000, 1), 'ecart maxi a la vitre mm', round(ecart * 1000, 1))
        r.append(o)
    return r
