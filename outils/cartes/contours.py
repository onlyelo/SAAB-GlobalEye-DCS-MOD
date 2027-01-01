# Contours du monde pour la carte des postes arrière : Natural Earth 1:10M (domaine public, naturalearthdata.com) -> mod/Cockpit/Scripts/cartes/contours_<région>.lua
# Usage : logiciels/blender-4.5.18-windows-x64/blender.exe -b --factory-startup --python scripts… -- (Blender sert seulement à découper les terres en triangles)
# Repère : grille du jeu, en hectomètres (x vers le nord, z vers l'est). La projection de chaque région est vérifiée avec les balises du jeu (beacons.lua).
import sys, os, re, struct, math
import numpy as np
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt
A = sys.argv[sys.argv.index('--') + 1:]
NE, JEU, CHOIX = A[0], A[1], A[2:]
SORTIE = 'mod/Cockpit/Scripts/cartes'
# méridien central, faux est, faux nord (projection de Mercator transverse, échelle 0,9996)
REGIONS = {'Caucasus': (33, -99517.0, -4998115.0), 'PersianGulf': (57, 75756.0, -2894933.0), 'Syria': (39, 282801.0, -3879866.0), 'Afghanistan': (63, -300150.0, -3759657.0)}
# niveaux : précision (m), marge autour de la région (m), surface mini d'une île ou d'un lac (km²), rivières, villes gardées
NIVEAUX = [(60, 260e3, 0.3, 7), (500, 420e3, 8, 5), (1100, 760e3, 40, 3)]
a, f, k0 = 6378137.0, 1 / 298.257223563, 0.9996
n = f / (2 - f)
RA = a / (1 + n) * (1 + n**2 / 4 + n**4 / 64)
AL = [n / 2 - 2 * n**2 / 3 + 5 * n**3 / 16, 13 * n**2 / 48 - 3 * n**3 / 5, 61 * n**3 / 240]
def projeter(ll, r):  # degrés (lon, lat) -> x nord, z est
	lo, la = np.radians(ll[:, 0] - r[0]), np.radians(ll[:, 1])
	e = 2 * math.sqrt(n) / (1 + n)
	t = np.sinh(np.arctanh(np.sin(la)) - e * np.arctanh(e * np.sin(la)))
	xi, et = np.arctan2(t, np.cos(lo)), np.arctanh(np.sin(lo) / np.sqrt(1 + t * t))
	x, y = xi.copy(), et.copy()
	for j, c in enumerate(AL):
		m = 2 * (j + 1)
		x += c * np.sin(m * xi) * np.cosh(m * et)
		y += c * np.cos(m * xi) * np.sinh(m * et)
	return np.stack([k0 * RA * x + r[2], k0 * RA * y + r[1]], 1)
def shp(couche):  # liste de (anneaux ou lignes), en degrés
	d = open(os.path.join(NE, couche, couche + '.shp'), 'rb').read()
	p, out = 100, []
	while p < len(d):
		l = struct.unpack('>i', d[p + 4:p + 8])[0] * 2
		b = d[p + 8:p + 8 + l]
		p += 8 + l
		t = struct.unpack('<i', b[:4])[0]
		if t == 1: out.append([np.frombuffer(b[4:20], '<f8').reshape(1, 2)])
		elif t in (3, 5):
			np_, nt = struct.unpack('<ii', b[36:44])
			deb = list(struct.unpack('<%di' % np_, b[44:44 + 4 * np_])) + [nt]
			pts = np.frombuffer(b[44 + 4 * np_:44 + 4 * np_ + 16 * nt], '<f8').reshape(-1, 2)
			out.append([pts[deb[i]:deb[i + 1]] for i in range(np_)])
		else: out.append([])
	return out
def dbf(couche):
	d = open(os.path.join(NE, couche, couche + '.dbf'), 'rb').read()
	nb, tete, lg = struct.unpack('<IHH', d[4:12])
	ch, p, o = [], 32, 1
	while d[p] != 13:
		nom, t = d[p:p + 11].split(b'\0')[0].decode().lower(), d[p + 16]
		ch.append((nom, o, t)); o += t; p += 32
	return [{c: d[tete + i * lg + o:tete + i * lg + o + t].decode('utf8', 'replace').strip('\0 ') for c, o, t in ch} for i in range(nb)]
def coupe(p, b):  # anneau coupé à une boîte (u0, v0, u1, v1)
	for axe, lim, s in ((0, b[0], 1), (0, b[2], -1), (1, b[1], 1), (1, b[3], -1)):
		if len(p) == 0: return p
		d = (p[:, axe] - lim) * s
		if (d >= 0).all(): continue
		if (d < 0).all(): return p[:0]
		out = []
		for i in range(len(p)):
			j = i - 1
			if (d[i] >= 0) != (d[j] >= 0): out.append(p[j] + (p[i] - p[j]) * (d[j] / (d[j] - d[i])))
			if d[i] >= 0: out.append(p[i])
		p = np.array(out)
	return p
def bouts(l, b):  # ligne coupée à une boîte : garde les suites de points dedans (un point de plus à chaque bout)
	dedans = (l[:, 0] > b[0]) & (l[:, 0] < b[2]) & (l[:, 1] > b[1]) & (l[:, 1] < b[3])
	out, c = [], []
	for i in range(len(l)):
		if dedans[i] or (i and dedans[i - 1]) or (i + 1 < len(l) and dedans[i + 1]): c.append(l[i])
		else:
			if len(c) > 1: out.append(np.array(c))
			c = []
	if len(c) > 1: out.append(np.array(c))
	return out
def simplifier(p, tol):  # Douglas-Peucker
	garde = np.zeros(len(p), bool); garde[0] = garde[-1] = True
	pile = [(0, len(p) - 1)]
	while pile:
		i, j = pile.pop()
		if j - i < 2: continue
		q, d = p[i + 1:j] - p[i], p[j] - p[i]
		l = math.hypot(*d)
		e = np.abs(q[:, 0] * d[1] - q[:, 1] * d[0]) / l if l > 1 else np.hypot(q[:, 0], q[:, 1])
		k = int(e.argmax())
		if e[k] > tol: garde[i + 1 + k] = True; pile += [(i, i + 1 + k), (i + 1 + k, j)]
	return p[garde]
def aire(p): x, y = p[:, 0], p[:, 1]; return abs(np.dot(x, np.roll(y, 1)) - np.dot(y, np.roll(x, 1))) / 2e6
def anneau(p, tol):  # simplifié en gardant deux points opposés
	if len(p) > 1 and np.allclose(p[0], p[-1]): p = p[:-1]
	if len(p) < 4: return p
	k = int(np.hypot(*(p - p[0]).T).argmax())
	q = np.concatenate([simplifier(p[:k + 1], tol)[:-1], simplifier(np.concatenate([p[k:], p[:1]]), tol)[:-1]])
	return q
def triangles(anneaux):  # surface pair-impair des anneaux -> sommets, triangles
	v, e = [], []
	for r in anneaux:
		b = len(v); v += [Vector((float(q[1]), float(q[0]))) for q in r]
		e += [(b + i, b + (i + 1) % len(r)) for i in range(len(r))]
	if not v: return np.zeros((0, 2)), []
	s, _, t, *_ = delaunay_2d_cdt(v, e, [], 0, 1e-4)
	s = np.array([(q.y, q.x) for q in s]); t = np.array([x for x in t if len(x) == 3])
	c = s[t].mean(1)
	P = np.concatenate([np.array(r) for r in anneaux]); Q = np.concatenate([np.roll(np.array(r), -1, 0) for r in anneaux])
	dedans = np.zeros(len(c), bool)
	for i in range(0, len(c), 2000):
		q = c[i:i + 2000, None]
		m = (P[None, :, 1] > q[:, :, 1]) != (Q[None, :, 1] > q[:, :, 1])
		with np.errstate(divide='ignore', invalid='ignore'): x = P[None, :, 0] + (q[:, :, 1] - P[None, :, 1]) / (Q[:, 1] - P[:, 1])[None] * (Q[:, 0] - P[:, 0])[None]
		dedans[i:i + 2000] = (m & (q[:, :, 0] < x)).sum(1) % 2 == 1
	return s, t[dedans]
def paquets(s, t, maxi=1300):  # pièces de moins de maxi sommets, voisins ensemble
	if len(t) == 0: return []
	c = s[t].mean(1)
	def couper(l):
		u = np.unique(t[l])
		if len(u) <= maxi: return [l]
		d = c[l]; ax = int(np.ptp(d[:, 1]) > np.ptp(d[:, 0]))
		o = l[np.argsort(d[:, ax])]
		return couper(o[:len(o) // 2]) + couper(o[len(o) // 2:])
	out = []
	for l in couper(np.arange(len(t))):
		u, inv = np.unique(t[l], return_inverse=True)
		out.append((s[u], inv.reshape(-1)))
	return out
def h(v): return str(int(round(v / 100)))
def h1(v): r = round(v / 100, 1); return str(int(r)) if r == int(r) else str(r)
terre, lacs, fr, riv, vil = (shp(c) for c in ('ne_10m_land', 'ne_10m_lakes', 'ne_10m_admin_0_boundary_lines_land', 'ne_10m_rivers_lake_centerlines', 'ne_10m_populated_places_simple'))
rrang = [float(q['scalerank'] or 99) for q in dbf('ne_10m_rivers_lake_centerlines')]
vinfo = dbf('ne_10m_populated_places_simple')
for reg in CHOIX or REGIONS:
	r = REGIONS[reg]
	t = open([os.path.join(JEU, 'Mods/terrains', reg, q) for q in os.listdir(os.path.join(JEU, 'Mods/terrains', reg)) if q.lower() == 'beacons.lua'][0], encoding='utf8', errors='replace').read()
	b = [tuple(map(float, m)) for m in re.findall(r'position = \{ ([-\d.]+), [-\d.]+, ([-\d.]+) \};.*?latitude = ([-\d.]+), longitude = ([-\d.]+)', t, re.S)]
	b = np.array(b); g = projeter(b[:, [3, 2]], r); ec = np.hypot(*(g - b[:, :2]).T)
	print(reg, 'balises', len(b), 'écart médian %.1f m, 90 %% %.1f m, maxi %.1f m' % (np.median(ec), np.percentile(ec, 90), ec.max()))
	assert np.median(ec) < 60
	x0, z0, x1, z1 = b[:, 0].min(), b[:, 1].min(), b[:, 0].max(), b[:, 1].max()
	lat, lon = (b[:, 2].min() + b[:, 2].max()) / 2, (b[:, 3].min() + b[:, 3].max()) / 2
	fen = (lon - 26, max(-60, lat - 17), lon + 26, min(80, lat + 17))
	def proche(L):
		for i, q in enumerate(L):
			for p in q:
				if p[:, 0].max() > fen[0] and p[:, 0].min() < fen[2] and p[:, 1].max() > fen[1] and p[:, 1].min() < fen[3]: yield i, p
	def fermes(L): return [projeter(c, r) for _, p in proche(L) for c in [coupe(p[:-1], fen)] if len(c) > 2]
	T, C = fermes(terre), fermes(lacs)
	F = [projeter(p, r) for _, q in proche(fr) for p in bouts(q, fen)]
	V = [(rrang[i], projeter(p, r)) for i, q in proche(riv) for p in bouts(q, fen)]
	o = ['-- Fait par outils/cartes/contours.py : ne pas modifier à la main. Contours : Natural Earth 1:10M, domaine public. Grille du jeu, en hectomètres (nord, est).',
		'-- bornes = {nord mini, est mini, nord maxi, est maxi} ; niveaux : terre et lacs = pièces {sommets, triangles} ; cotes, frontieres, rivieres = lignes ; villes = {nom, nord, est, rang (0 la plus grande)}',
		'CONTOURS = {bornes = {%s}, niveaux = {' % ', '.join(h(v) for v in (x0 - 150e3, z0 - 150e3, x1 + 150e3, z1 + 150e3))]
	for tol, marge, mini, rang in NIVEAUX:
		bo = (x0 - marge, z0 - marge, x1 + marge, z1 + marge)
		def surfaces(L):
			out = []
			for p in L:
				q = coupe(p, bo)
				if len(q) < 3 or aire(q) < mini: continue
				q = np.round(anneau(q, tol) / 10) * 10
				if len(q) > 2: out.append(q)
			return out
		def bord(p, q): return any(abs(p[a_] - bo[i]) < 15 and abs(q[a_] - bo[i]) < 15 for i, a_ in ((0, 0), (1, 1), (2, 0), (3, 1)))
		def traits(R):
			out = []
			for p in R:
				c = []
				for i in range(len(p) + 1):
					q, u = p[i % len(p)], p[(i - 1) % len(p)]
					if i and bord(u, q):
						if len(c) > 1: out.append(c)
						c = []
					c.append(q)
				if len(c) > 1: out.append(c)
			return out
		te, la_ = surfaces(T), surfaces(C)
		pt, pl = paquets(*triangles(te)), paquets(*triangles(la_))
		def lignes(L): return [simplifier(q, tol) for p in L for q in bouts(p, bo)]
		cot, fro, ri = traits(te) + traits(la_), lignes(F), lignes([p for k, p in V if k <= rang])
		e = h1 if tol < 200 else h
		def m(P): return '{' + ',\n'.join('{{%s},{%s}}' % (','.join(e(v) for v in s.reshape(-1)), ','.join(map(str, i))) for s, i in P) + '}'
		def li(P): return '{' + ',\n'.join('{%s}' % ','.join(e(v) for q in p for v in q) for p in P) + '}'
		o.append('{terre = %s, lacs = %s,\ncotes = %s,\nfrontieres = %s,\nrivieres = %s},' % (m(pt), m(pl), li(cot), li(fro), li(ri)))
		print('  ', tol, 'm : pièces', len(pt), len(pl), 'sommets', sum(len(s) for s, _ in pt), 'côtes', sum(map(len, cot)), 'frontières', sum(map(len, fro)), 'rivières', sum(map(len, ri)))
	o.append('}, villes = {')
	nb = 0
	bo = (x0 - 500e3, z0 - 500e3, x1 + 500e3, z1 + 500e3)
	vs = []
	for i, q in enumerate(vil):
		if not q or not (fen[0] < q[0][0, 0] < fen[2] and fen[1] < q[0][0, 1] < fen[3]): continue
		x, z = projeter(q[0], r)[0]
		if not (bo[0] < x < bo[2] and bo[1] < z < bo[3]): continue
		s = int(float(vinfo[i]['scalerank'])); nom = vinfo[i].get('nameascii') or vinfo[i]['name']
		nom = re.sub(r'[^A-Za-z \-]', '', nom).upper()[:14]
		if nom and s <= 7: vs.append((s, -float(vinfo[i].get('pop_max') or 0), nom, x, z))
	vs.sort()
	o.append(',\n'.join('{"%s",%s,%s,%d}' % (nom, h(x), h(z), s) for s, _, nom, x, z in vs) + '}}')
	d = '\n'.join(o) + '\n'
	open('%s/contours_%s.lua' % (SORTIE, reg), 'w', newline='\n').write(d)
	print('  villes', len(vs), 'fichier %.0f Ko' % (len(d) / 1024))
