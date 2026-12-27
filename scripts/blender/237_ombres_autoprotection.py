"""Efface, dans les images de la peau arrière (PEAU_FUS_AR), les ombres et la teinte peintes sous l'ancien bossage et les anciens détecteurs (voir 236). Une fois :
  blender.exe -b blender/globaleye_avant_lanceurs.blend --python scripts/blender/237_ombres_autoprotection.py
Part des copies textures/avant_lanceurs/ (faites au premier passage). Ensuite : node outils/textures/dds.mjs PEAU_FUS_AR, et refaire les .webp de textures/finales/web (tailles d'avant)."""
import bpy, os, shutil, time
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from mathutils.interpolate import poly_3d_calc
O = bpy.data.objects; T0 = time.time(); D = os.path.normpath(os.path.join(os.path.dirname(bpy.data.filepath), '..', 'textures', 'finales')); N = 8192
P = [(O[n], BVHTree.FromPolygons([O[n].matrix_world @ v.co for v in O[n].data.vertices], [p.vertices for p in O[n].data.polygons])) for n in ('KARMAN', 'FUSELAGE_AR')]
M = np.zeros((N, N), bool)
for nom, marge in [(f'{a}_{l}{k}', m) for l in 'GD' for a, k, m in (('RADOME_LATERAL', '', .11), ('DETECTEUR_AR', '1', .09), ('DETECTEUR_AR', '2', .09))]:
    o = O[nom]; V = [o.matrix_world @ v.co for v in o.data.vertices]; sk, t = P[0] if 'RADOME' in nom else P[1]
    H = [(t.find_nearest(v)) for v in V]; H = [h for h in H if h[3] < .03]; c = sum((h[0] for h in H), Vector()) / len(H); n = sum((h[1] for h in H), Vector()).normalized(); n = n if n.dot(c - Vector((c.x, 0, 0))) > 0 else -n
    x = (Vector((1, 0, 0)) - n * n.x).normalized(); y = n.cross(x); q = np.array([((h[0] - c).dot(x), (h[0] - c).dot(y)) for h in H]); a, b = q.min(0) - marge, q.max(0) + marge; W = sk.matrix_world.inverted(); U = sk.data.uv_layers[0].data; nb = 0
    for i in np.arange(a[0], b[0], .0035):
        for j in np.arange(a[1], b[1], .0035):
            h = t.find_nearest(c + x * i + y * j)
            if h[3] > .12: continue
            f = sk.data.polygons[h[2]]; w = poly_3d_calc([sk.data.vertices[k].co for k in f.vertices], W @ h[0]); u = sum((U[l].uv.x * k for l, k in zip(f.loop_indices, w))); v = sum((U[l].uv.y * k for l, k in zip(f.loop_indices, w)))
            if 0 <= u < 1 and 0 <= v < 1: M[int(v * N), int(u * N)] = True; nb += 1
    print(nom, nb, 'points', round(time.time() - T0, 1), 's')
def gonfle(m, k):
    for _ in range(k): z = m.copy(); z[1:] |= m[:-1]; z[:-1] |= m[1:]; z[:, 1:] |= m[:, :-1]; z[:, :-1] |= m[:, 1:]; m = z
    return m
def remplir(a, bon):
    """valeurs lisses sous les trous, à partir du bord : réductions successives, puis retour"""
    if bon.all() or min(a.shape[:2]) < 2: return np.where(bon[..., None], a, a[bon].mean(0) if bon.any() else 0)
    h, w = a.shape[0] // 2 * 2, a.shape[1] // 2 * 2; g = bon[:h, :w, None].astype(np.float32); s = a[:h, :w] * g; f = lambda z: z[::2, ::2] + z[1::2, ::2] + z[::2, 1::2] + z[1::2, 1::2]
    k = f(g); b = remplir(f(s) / np.maximum(k, 1), k[..., 0] > 0); y = (np.arange(a.shape[0]) - .5) / 2; x = (np.arange(a.shape[1]) - .5) / 2
    y0 = np.clip(np.floor(y).astype(int), 0, b.shape[0] - 1); x0 = np.clip(np.floor(x).astype(int), 0, b.shape[1] - 1); y1 = np.minimum(y0 + 1, b.shape[0] - 1); x1 = np.minimum(x0 + 1, b.shape[1] - 1); fy = np.clip(y - y0, 0, 1)[:, None, None]; fx = np.clip(x - x0, 0, 1)[None, :, None]
    e = (b[y0][:, x0] * (1 - fx) + b[y0][:, x1] * fx) * (1 - fy) + (b[y1][:, x0] * (1 - fx) + b[y1][:, x1] * fx) * fy; return np.where(bon[..., None], a, e).astype(np.float32)
def flou(a, k=24):
    for ax in (0, 1):
        p = np.pad(a, [(k + 1, k) if i == ax else (0, 0) for i in range(3)], 'edge'); c = np.cumsum(p, ax, dtype=np.float64); n = a.shape[ax]; a = (np.take(c, range(2 * k + 1, 2 * k + 1 + n), ax) - np.take(c, range(n), ax)) / (2 * k + 1)
    return a.astype(np.float32)
M = gonfle(M, 3); vu = M.copy(); zones = []
while vu.any():                                                              # une fenêtre par tache
    j, i = np.argwhere(vu)[0]; y0, y1, x0, x1 = j, j + 1, i, i + 1
    while True:
        k = 12; a = (max(0, y0 - k), min(N, y1 + k), max(0, x0 - k), min(N, x1 + k)); q = np.argwhere(vu[a[0]:a[1], a[2]:a[3]]); b = (min(y0, a[0] + q[:, 0].min()), max(y1, a[0] + q[:, 0].max() + 1), min(x0, a[2] + q[:, 1].min()), max(x1, a[2] + q[:, 1].max() + 1))
        if b == (y0, y1, x0, x1): break
        y0, y1, x0, x1 = b
    vu[y0:y1, x0:x1] = False
    if (y1 - y0) * (x1 - x0) > 400: zones.append((max(0, y0 - 60), min(N, y1 + 60), max(0, x0 - 60), min(N, x1 + 60)))
print(len(zones), 'taches', zones)
for t in ('col', 'roughmet'):
    f = os.path.join(D, f'PEAU_FUS_AR_{t}.png'); s = os.path.join(D, '..', 'avant_lanceurs', f'PEAU_FUS_AR_{t}_avant_lanceurs.png'); os.makedirs(os.path.dirname(s), exist_ok=True)
    if not os.path.exists(s): shutil.copy2(f, s)
    im = bpy.data.images.load(s); im.colorspace_settings.name = 'Non-Color'; px = np.empty(N * N * 4, np.float32); im.pixels.foreach_get(px); px = px.reshape(N, N, 4)
    for a, b, c, d in zones:
        z = px[a:b, c:d, :3]; m = M[a:b, c:d]; bas = flou(remplir(z, ~m) * 0 + z); neuf = remplir(z, ~m); neuf = flou(neuf, 8)
        r = z * np.clip(neuf / np.maximum(flou(z, 10), .02), .5, 2)          # garde le grain, change la teinte
        if t == 'roughmet': r[..., 0] = neuf[..., 0]
        z[m] = np.clip(r, 0, 1)[m]
    im.pixels.foreach_set(px.ravel()); im.filepath_raw = f; im.file_format = 'PNG'; im.save(); print('ECRIT', f, round(time.time() - T0, 1), 's')
