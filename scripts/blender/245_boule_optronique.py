"""Nouvelle boule optronique ventrale, d'apres la photo donnee par Luke : carter carre (EO_AZIMUT), boule a quatre fenetres (EO_BOULE), verres (EO_OPTIQUE_1 a 3). Memes noms, memes axes, memes animations que l'ancienne.
A passer apres 243 et 244, sur les deux fichiers ; relancable. Matiere : outils/textures/boule.py (GE_BOULE). Centre reporte dans mod/Cockpit/Scripts/reglages_camera_native.lua (boule). VUE=1 : images sans enregistrer."""
import bpy, bmesh, os, sys, math, importlib.util
from mathutils import Vector, Matrix
D = bpy.data; O = D.objects; SRC = D.filepath; S = bpy.context.scene; S.frame_set(100); bpy.context.view_layer.update(); RAC = os.path.normpath(os.path.join(os.path.dirname(SRC), '..'))
sp = importlib.util.spec_from_file_location('boule', os.path.join(RAC, 'outils', 'textures', 'boule.py')); F = importlib.util.module_from_spec(sp); sp.loader.exec_module(F)
R, CX, CZ = .14, 10.12, -1.644          # rayon, centre ; dessous de l'embase a -1,443
TOP, RC, RI, BAS, YB, YA = 1.30, 1.02, .985, .40, .841, .861   # en rayons : dessus ; fixation dehors (la boule fait 1) et dedans ; bas de l'ouverture ; boule coupee a plat a YB, face des joues de la fixation a YA
def larg(y): return math.sqrt(max(0, 1 - y * y))
def matiere():
    m = D.materials.get('GE_BOULE')
    if not m:
        m = D.materials['GE_NOIR'].copy(); m.name = 'GE_BOULE'
        for k in m.node_tree.nodes:
            if k.type == 'TEX_IMAGE' and k.image: a = k.image; k.image = D.images.load(os.path.join(RAC, 'textures', 'finales', a.name.replace('GE_NOIR', 'GE_BOULE')), check_existing=True); k.image.colorspace_settings.name = a.colorspace_settings.name
    return m
MAT = matiere(); print('IMAGES', [k.image.name for k in MAT.node_tree.nodes if k.type == 'TEX_IMAGE' and k.image])
def case(n, u, v): x, y, t = F.CASES[n]; u, v = min(.995, max(.005, u)), min(.995, max(.005, v)); return ((x + u * t) / 2048, 1 - (y + (1 - v) * t) / 2048)
L, B, H = F.AVANT
def uv(genre, p):
    if genre == 'face': return case('face', (p.y / F.FACE + 1) / 2, (p.z / F.FACE + 1) / 2)
    if genre in ('avant', 'cote'):       # deroule du cylindre : longueur d'arc
        a, c = (p.y, p.x) if genre == 'avant' else (-p.x if p.y > 0 else p.x, p.y); return case(genre, (math.atan2(a, abs(c)) * math.hypot(a, c) / L + 1) / 2, (p.z - B) / (H - B))
    if genre == 'dessus': return case('peinture', p.x / 2.6 + .5, p.y / 2.6 + .5)
    if genre in ('peinture', 'noir', 'metal', 'collier'): return case(genre, (p.y * .7 + p.x * .3) / 2.6 + .5, p.z / 2.6 + .5)
    raise KeyError(genre)
def poser(nom, bm, mats, angle=32):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces) if nom not in ('EO_BOULE', 'EO_AZIMUT') else None
    for e in bm.edges: e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(3) < math.radians(angle)
    for f in bm.faces: f.smooth = True
    me = D.meshes.new(nom); bm.to_mesh(me); bm.free()
    for m in mats: me.materials.append(m)
    o = O.get(nom); v = o.data; o.data = me
    if v.users == 0: D.meshes.remove(v)
    me.calc_loop_triangles(); print('PIECE', nom, len(me.loop_triangles), 'triangles'); return o
NUV = O['EO_BOULE'].data.uv_layers[0].name
def neuf(): b = bmesh.new(); return b, b.loops.layers.uv.new(NUV), b.faces.layers.string.new('g')
def finir_uv(b, u, g):
    for f in b.faces:
        k = f[g].decode()
        if k:
            for l in f.loops: l[u].uv = uv(k, l.vert.co)
    b.faces.layers.string.remove(g); bmesh.ops.scale(b, vec=(R, R, R), verts=b.verts)
def lin(a, c, n): return [a + (c - a) * i / n for i in range(n + 1)]
# ------------------------------------------------ boule
b, u, g = neuf(); NS = 120
PY = [YB * math.sin(math.radians(t)) for t in range(-90, 91, 5)]
AN = [[b.verts.new((larg(y) * math.cos(2 * math.pi * i / NS), y, larg(y) * math.sin(2 * math.pi * i / NS))) for i in range(NS)] for y in PY]
for A, C in zip(AN, AN[1:]):
    for i in range(NS): b.faces.new((A[i], A[(i + 1) % NS], C[(i + 1) % NS], C[i]))
for A in (AN[0], AN[-1]): b.faces.new(A)[g] = b'peinture'
b.normal_update()
def tranche(d, h):
    bmesh.ops.bisect_plane(b, geom=b.verts[:] + b.edges[:] + b.faces[:], dist=1e-5, plane_co=d * h, plane_no=d, clear_outer=True)
    bord = [e for e in b.edges if len(e.link_faces) == 1 and all(abs(v.co.dot(d) - h) < 1e-4 for v in e.verts)]; assert len(bord) > 8, len(bord)
    return bord
for f in b.faces:
    if not f[g]: f[g] = b'face' if f.calc_center_median().x > -.05 else b'peinture'
verres = []
for nom, si, az, ray, genre in F.FENETRES:
    d = Vector(F.direction(si, az)); h = math.cos(math.radians(ray)); bord = tranche(d, h); print('COUPE', nom, len(bord), sum(len([e for e in bord if v in e.verts]) != 2 for v in {v for e in bord for v in e.verts})); vs = {v for e in bord for v in e.verts}
    uu, vv = (Vector(q) for q in F.repere(tuple(d))); ang = lambda v: math.atan2(v.co.dot(vv), v.co.dot(uu)); ext = sorted(vs, key=ang)
    N = 96; plan = lambda P, z: [b.verts.new(d * (h + z) + uu * p[0] + vv * p[1]) for p in P]
    contour = [(x * .982, y * .982) for x, y in F.contour(nom, N)]; r1 = plan(contour, 0)
    # plaque entre le cercle de coupe et la fenetre : bande entre deux anneaux de nombres de points differents
    for q in bmesh.ops.triangle_fill(b, edges=bord + [b.edges.new((r1[i], r1[(i + 1) % N])) for i in range(N)], use_beauty=True, use_dissolve=False)['geom']:
        if isinstance(q, bmesh.types.BMFace): q[g] = b'face'
    def bande(a, c, k):
        for i in range(N): b.faces.new((a[i], a[(i + 1) % N], c[(i + 1) % N], c[i]))[g] = k
    creux = -.035 if genre == 'vert' else -.045; m = lambda k: [(x * k, y * k) for x, y in contour]
    r2 = plan(m(.965), -.006); bande(r1, r2, b'noir'); r3 = plan(m(.955), creux); bande(r2, r3, b'noir')
    ray3 = math.sin(math.radians(ray))
    if genre == 'vert':
        f = b.faces.new(r3); f.normal_update(); f[g] = b''
        for l in f.loops: p = l.vert.co; l[u].uv = case('verte', p.dot(uu) / ray3 / 2 + .5, p.dot(vv) / ray3 / 2 + .5)
    else:
        verres.append((d, uu, vv, h + creux * .6, m(.958)))
        fond = -.34 if nom == 'grande' else -.17; r4 = plan(m(.80), fond); bande(r3, r4, b'noir'); f = b.faces.new(r4); f.normal_update()
        for l in f.loops: p = l.vert.co; l[u].uv = case(nom, p.dot(uu) / (.80 * ray3) * .485 + .5, p.dot(vv) / (.80 * ray3) * .485 + .5)
b.faces.ensure_lookup_table(); bmesh.ops.triangulate(b, faces=[f for f in b.faces if len(f.verts) > 4])
bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5); bmesh.ops.recalc_face_normals(b, faces=b.faces)
if sum((f.calc_center_median().dot(f.normal) > 0) * f.calc_area() for f in b.faces) < .5 * sum(f.calc_area() for f in b.faces): bmesh.ops.reverse_faces(b, faces=b.faces)
T_ = [e for e in b.edges if len(e.link_faces) == 1]; print('TROUS', len(T_), [(n, round(min(abs((e.verts[0].co.dot(Vector(F.direction(si, az))) - math.cos(math.radians(r_)))) for e in T_), 5), sum(abs(e.verts[0].co.dot(Vector(F.direction(si, az))) - math.cos(math.radians(r_))) < 1e-4 for e in T_)) for n, si, az, r_, _ in F.FENETRES] if T_ else ''); finir_uv(b, u, g); boule = poser('EO_BOULE', b, [MAT], 30)
# ------------------------------------------------ carter : bloc du dessus creuse autour de la boule, deux joues au bas arrondi, collier
b, u, g = neuf()
# Enveloppe : cylindre vertical jusqu'a l'axe de la boule, puis sphere. Les deux joues (au-dela de YA) finissent l'arrondi de la boule, coupee a plat.
def arche(y):                            # ouverture, devant et derriere : dessus plat, epaules arrondies, pentes jusqu'aux joues
    y = abs(y); a, c0 = 1.13, 1.13 - (y - .36) / (YA - .36) * (1.13 - BAS); k = .10; d = a - c0
    return max(BAS, min(a, c0) - max(0, k - abs(d)) ** 2 / (4 * k))
faits = set()
def face(vs, k, sens):                   # sens : direction que la face doit regarder
    f = b.faces.new(vs); f.normal_update(); m_ = f.calc_center_median()
    if sens == 'dehors': sens = Vector((m_.x, m_.y, min(0, m_.z)))
    if sens == 'dedans': sens = Vector((-m_.x, -m_.y, 0))
    if f.normal.dot(Vector(sens)) < 0: f.normal_flip()
    f[g] = (b'avant' if abs(m_.x) > abs(m_.y) else b'cote') if k == b'capot' else k; faits.add(f); return f
def bande_(P0, P1, k, sens, ferme=False):
    n = len(P0)
    for i in range(n if ferme else n - 1): face((P0[i], P0[(i + 1) % n], P1[(i + 1) % n], P1[i]), k, sens)
P_ = lambda pts: [b.verts.new(q) for q in pts]
def dalle(P0, P1, k):
    n = len(P0)
    for i in range(n): b.faces.new((P0[i], P0[(i + 1) % n], P1[(i + 1) % n], P1[i]))[g] = k
c, XM = .045, math.sqrt(RC * RC - YA * YA); tour_, NA, NX = [], 30, 28
for sx in (1, -1):                       # devant, derriere : de -YA a YA (puis l'inverse) ; joues entre les deux
    ys = [YA * math.sin(math.radians(90 * (2 * i / NA - 1))) for i in range(NA + 1)]; ys = ys if sx > 0 else ys[::-1]
    A = [(sx * math.sqrt(RC * RC - y * y), y) for y in ys]; I = [(sx * math.sqrt(RI * RI - y * y), y) for y in ys]; tour_ += A[:-1]
    b0, h0 = P_([(x, y, arche(y)) for x, y in A]), P_([(x, y, TOP - c) for x, y in A]); bande_(b0, h0, b'capot', 'dehors')
    i0, i1 = P_([(x, y, arche(y)) for x, y in I]), P_([(x, y, 1.134) for x, y in I]); bande_(b0, i0, b'peinture', (0, 0, -1)); bande_(i0, i1, b'peinture', 'dedans')
    sy = sx; xs = [sx * XM * math.cos(math.pi * i / NX) for i in range(NX + 1)]; J = [(x, sy * math.sqrt(RC * RC - x * x)) for x in xs]; tour_ += J[:-1]
    grille = [P_([(x, y, TOP - c) for x, y in J])] + [P_([(x, y, z) for x, y in J]) for z in (BAS, 0)]
    for t in range(1, 9):
        r_ = []
        for x, y in J: q = abs(y); f_ = math.acos(min(1, YA / q)) * t / 8; r_.append((x, sy * q * math.cos(f_), -q * math.sin(f_)))
        grille.append(P_(r_))
    for G0, G1 in zip(grille, grille[1:]): bande_(G0, G1, b'capot', 'dehors')
    bord = [(x, sy * YA, -math.sqrt(max(0, XM * XM - x * x))) for x in xs]; m0, m1 = P_(bord), P_([(x, y, 1.134) for x, y, z in bord]); bande_(m0, m1, b'peinture', (0, -sy, 0))
prec = P_([(x, y, TOP - c) for x, y in tour_])
for t in (30, 60, 90): k_ = (RC - c + c * math.cos(math.radians(t))) / RC; R_ = P_([(x * k_, y * k_, TOP - c + c * math.sin(math.radians(t))) for x, y in tour_]); bande_(prec, R_, b'dessus', 'dehors' if t < 60 else (0, 0, 1), True); prec = R_
face(prec, b'dessus', (0, 0, 1)); i2 = P_([(x * .6, y * .6, 1.06) for x, y in tour_]); bande_(P_([(x * .99, y * .99, 1.134) for x, y in tour_]), i2, b'peinture', (0, 0, -1), True); face(i2, b'noir', (0, 0, -1))
def tour(r0, r1, z0, z1, k, n=48):
    A, C = ([b.verts.new((q * math.cos(2 * math.pi * i / n), q * math.sin(2 * math.pi * i / n), z)) for i in range(n)] for q, z in ((r0, z0), (r1, z1))); dalle(A, C, k); return C
zt = (-1.43 - CZ) / R                   # bague tournante : gorge noire, plateau rond, deux fentes, gorge fine, collerette sous l'embase
tour(.585, .585, TOP - .01, TOP + .03, b'noir'); z1 = zt - .075
tour(.60, .625, TOP + .028, TOP + .04, b'collier'); tour(.625, .625, TOP + .04, z1 - .015, b'collier'); b.faces.new(tour(.625, .61, z1 - .015, z1, b'collier'))[g] = b'collier'
q = [b.verts.new((.60 * math.cos(2 * math.pi * i / 48), .60 * math.sin(2 * math.pi * i / 48), TOP + .028)) for i in range(48)]; b.faces.new(q)[g] = b'noir'
tour(.56, .56, z1 - .002, zt - .05, b'noir'); tour(.70, .72, zt - .05, zt - .038, b'collier'); q = tour(.72, .72, zt - .038, zt + .01, b'collier'); b.faces.new(q)[g] = b'collier'
q = [b.verts.new((.70 * math.cos(2 * math.pi * i / 48), .70 * math.sin(2 * math.pi * i / 48), zt - .05)) for i in range(48)]; b.faces.new(q)[g] = b'collier'
def bloc_(a, l, r0, r1, z0, z2, k):       # petit pave sur la bague, a l'angle a
    d, t = Vector((math.cos(math.radians(a)), math.sin(math.radians(a)), 0)), Vector((-math.sin(math.radians(a)), math.cos(math.radians(a)), 0)); P = [b.verts.new(d * r_ + t * w + Vector((0, 0, z))) for z in (z0, z2) for r_, w in ((r0, -l), (r1, -l), (r1, l), (r0, l))]
    for f in ((0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)): b.faces.new([P[i] for i in f])[g] = k
for a in (22, 30, 142, 150, 262, 270): bloc_(a, .021, .5, .631, TOP + .029, z1 - .003, b'noir')
bmesh.ops.recalc_face_normals(b, faces=[f for f in b.faces if f not in faits]); bmesh.ops.triangulate(b, faces=[f for f in b.faces if len(f.verts) > 4]); bmesh.ops.remove_doubles(b, verts=list({v for f in b.faces if f[g] in (b'avant', b'cote') for v in f.verts}), dist=1e-5); bmesh.ops.dissolve_degenerate(b, edges=b.edges, dist=1e-5); finir_uv(b, u, g); poser('EO_AZIMUT', b, [MAT], 25)
# ------------------------------------------------ verres
for i, (d, uu, vv, h, P) in enumerate(verres):
    o = O['EO_OPTIQUE_%d' % (i + 1)]; mat = o.data.materials[0]; b = bmesh.new(); u = b.loops.layers.uv.new(o.data.uv_layers[0].name if o.data.uv_layers else NUV)
    A = [b.verts.new((d * (h + .02) + uu * x * .55 + vv * y * .55) * R) for x, y in P]; C = [b.verts.new((d * h + uu * x + vv * y) * R) for x, y in P]; n = len(P)
    faces = [b.faces.new(A)] + [b.faces.new((C[k], C[(k + 1) % n], A[(k + 1) % n], A[k])) for k in range(n)]
    for f in faces:
        f.normal_update()
        for l in f.loops: l[u].uv = (l.vert.co.dot(uu) / R / 2 + .5, l.vert.co.dot(vv) / R / 2 + .5)
    if faces[0].normal.dot(d) < 0: bmesh.ops.reverse_faces(b, faces=b.faces)
    bmesh.ops.triangulate(b, faces=[faces[0]])
    for f in b.faces: f.smooth = True
    me = D.meshes.new(o.name); b.to_mesh(me); b.free(); me.materials.append(mat); o.data = me; o.location = (0, 0, 0); print('VERRE', o.name, mat.name)
for n in ('EO_OPTIQUE_4', 'EO_OPTIQUE_5'):
    if n in O: D.objects.remove(O[n])
a = O['EO_AZIMUT']; a.location = (CX, 0, CZ)
for o in (boule, *(O['EO_OPTIQUE_%d' % k] for k in (1, 2, 3))): o.location = (0, 0, 0); o.matrix_parent_inverse.identity()
bpy.context.view_layer.update()
for n in ('EO_AZIMUT', 'EO_BOULE', 'EO_OPTIQUE_1', 'EMBASE_EO', 'CARENAGE_EO'):
    q = [O[n].matrix_world @ v.co for v in O[n].data.vertices]; an_ = O[n].animation_data; print('POSE', n, [round(min(v[k] for v in q), 3) for k in range(3)], [round(max(v[k] for v in q), 3) for k in range(3)], O[n].parent and O[n].parent.name, an_ and an_.action and [(f.data_path, f.array_index) for f in an_.action.fcurves][:4])
q = [O['EO_AZIMUT'].matrix_world @ v.co for v in O['EO_AZIMUT'].data.vertices]; print('RAYON capot', round(max(math.hypot(v.x - CX, v.y) for v in q), 3), 'carenage a', round(CX - max((O['CARENAGE_EO'].matrix_world @ v.co).x for v in O['CARENAGE_EO'].data.vertices), 3))
if os.environ.get('VUE'):
    for o in O:
        if o.type == 'MESH': o.hide_render = o.hide_render or not any(c.name in ('FUSELAGE', 'CAPTEURS', 'ANTENNES', 'CARENAGES') for c in o.users_collection)
        if o.type == 'LIGHT': o.hide_render = True
    try: S.render.engine = 'BLENDER_EEVEE_NEXT'
    except TypeError: S.render.engine = 'BLENDER_EEVEE'
    w = D.worlds.new('w'); w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.62, .68, .76, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 1.1; S.world = w
    for p, e in (((13, 2.5, -4.5), 90), ((12, -3, -2.5), 45)): l = D.lights.new('l', 'AREA'); l.energy = e; l.size = 1.2; lo = O.new('l', l); S.collection.objects.link(lo); lo.location = p; lo.rotation_euler = (Vector((CX, 0, CZ)) - Vector(p)).to_track_quat('-Z', 'Y').to_euler()
    c = D.cameras.new('p'); co = O.new('p', c); S.collection.objects.link(co); S.camera = co; c.lens = 85; S.view_settings.view_transform = 'Standard'; S.render.resolution_x, S.render.resolution_y, S.render.resolution_percentage = 900, 760, 100
    for k, p, vise in (('face', (11.35, .30, -1.62), (CX, 0, CZ + .02)), ('cote', (10.7, 1.6, -1.95), (10.0, 0, -1.6)), ('large', (12.6, 3.4, -2.6), (9.9, 0, -1.4))):
        co.location = p; co.rotation_euler = (Vector(vise) - Vector(p)).to_track_quat('-Z', 'Y').to_euler(); S.render.filepath = os.path.join(os.environ['TEMP'], f'nb_{k}.png'); bpy.ops.render.render(write_still=True)
else: bpy.ops.wm.save_as_mainfile(filepath=SRC, copy=True); print('ECRIT', SRC)
