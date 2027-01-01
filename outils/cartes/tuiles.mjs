// Fond noir et blanc de la carte des postes arrière (page SURV) : images DDS et liste des morceaux, par région.
// node outils/cartes/tuiles.mjs <Caucasus|Syria|PersianGulf|Afghanistan>  -> mod/Cockpit/Textures/fond/<région>_<niveau><n>.dds et mod/Cockpit/Scripts/cartes/fond_<région>.lua
// Relief, côtes, lacs, fleuves, routes et frontières sont dans l'image ; les noms sont écrits par l'écran (villes en fin de liste). Un morceau tout en mer n'est pas gardé : l'écran met la même teinte dessous.
import fs from 'fs'; import { fond, projeter, inverse, shp, dbf, REGIONS, vider, ecrirePng } from './fond.mjs';
const region = process.argv[2], r = REGIONS[region], N = 2048, M = 64, G = N + 2 * M, NM = 1852;
const TEX = 'mod/Cockpit/Textures/fond/', PNG = 'export/arriere/tuiles/'; fs.mkdirSync(TEX, { recursive: true }); fs.mkdirSync(PNG, { recursive: true });
const contours = fs.readFileSync(`mod/Cockpit/Scripts/cartes/contours_${region}.lua`, 'utf8');
const [xa, za, xb, zb] = contours.match(/bornes = \{([-\d., ]+)\}/)[1].split(',').map(v => +v * 100);
// niveau : mètres par point, portées servies, rang maximal des fleuves et des routes, épaisseurs en points
const NIVEAUX = [['a', 1280, [240, 320], 5, 4, 1, .8, .35, 1.5], ['b', 640, [160], 7, 5, 1.2, .9, .4, 1.7], ['c', 320, [80], 9, 7, 1.6, 1.1, .45, 1.9], ['d', 160, [10, 20, 40], 99, 99, 1.8, 1.3, .5, 2.1]];
const rou = shp('ne_10m_roads'), rouA = dbf('ne_10m_roads'), riv = shp('ne_10m_rivers_lake_centerlines'), rivA = dbf('ne_10m_rivers_lake_centerlines'), fro = shp('ne_10m_admin_0_boundary_lines_land');
const preparer = (S, garde) => S.flatMap((q, i) => garde && garde(i) < 0 ? [] : q.map(p => ({ rang: garde ? garde(i) : 0, p: p.filter(c => Math.abs(c[0] - lo0) < 24 && Math.abs(c[1] - la0) < 16).map(c => projeter(c[0], c[1], r)) }))).filter(q => q.p.length > 1);
const [lo0, la0] = inverse((xa + xb) / 2, (za + zb) / 2, r);
const ROUTES = preparer(rou, i => /ferry/i.test(rouA[i].type + rouA[i].featurecla) ? -1 : +rouA[i].scalerank), RIVIERES = preparer(riv, i => +rivA[i].scalerank), FRONTIERES = preparer(fro);
function tracer(o, eau, L, rang, X0, Z0, pas, ep, teinte, force, tiret) { // couverture d'abord, mélange ensuite : pas de points doubles aux jonctions
	const c = new Float32Array(G * G);
	for (const q of L) { if (q.rang > rang) continue; let s = 0; for (let k = 1; k < q.p.length; k++) {
		const ax = (q.p[k - 1][1] - Z0) / pas, ay = (X0 - q.p[k - 1][0]) / pas, bx = (q.p[k][1] - Z0) / pas, by = (X0 - q.p[k][0]) / pas, l = Math.hypot(bx - ax, by - ay), d0 = s; s += l;
		if (!l || l * pas > 3e5 || Math.max(ax, bx) < -3 || Math.min(ax, bx) > G + 3 || Math.max(ay, by) < -3 || Math.min(ay, by) > G + 3) continue;
		const nb = Math.max(1, Math.ceil(l / 24)); // morceaux courts : petites zones à parcourir
		for (let j = 0; j < nb; j++) { const x1 = ax + (bx - ax) * j / nb, y1 = ay + (by - ay) * j / nb, x2 = ax + (bx - ax) * (j + 1) / nb, y2 = ay + (by - ay) * (j + 1) / nb, dx = x2 - x1, dy = y2 - y1, m = dx * dx + dy * dy, e = ep / 2 + 1;
			for (let y = Math.max(0, Math.floor(Math.min(y1, y2) - e)); y <= Math.min(G - 1, Math.max(y1, y2) + e); y++) for (let x = Math.max(0, Math.floor(Math.min(x1, x2) - e)); x <= Math.min(G - 1, Math.max(x1, x2) + e); x++) {
				const t = Math.max(0, Math.min(1, ((x - x1) * dx + (y - y1) * dy) / m)), v = ep / 2 + .5 - Math.hypot(x - x1 - t * dx, y - y1 - t * dy);
				if (v <= 0) continue; if (tiret) { const u = (d0 + l * (j + t) / nb) % 25; if (u > 13 && u < 17 || u > 20 && u < 24.9) continue }
				const n = y * G + x; if (v > c[n]) c[n] = Math.min(1, v) } } } }
	for (let n = 0; n < G * G; n++) if (c[n] && (teinte > 20 || !eau[n])) o[n] = o[n] + (teinte - o[n]) * c[n] * force;
}
const CODE = new Uint8Array(256); for (let v = 0; v < 256; v++) CODE[v] = Math.round(255 * Math.min(1, v / 160) ** 1.35); // même correction que l'image de Noël (le jeu éclaircit), étalée sur toute l'échelle ; l'écran rend la teinte
function dds(fichier, img) {
	const h = Buffer.alloc(128); h.write('DDS '); [124, 0xA1007, N, N, N * N / 2, 0, 12].forEach((v, i) => h.writeUInt32LE(v, 4 + 4 * i)); [32, 4].forEach((v, i) => h.writeUInt32LE(v, 76 + 4 * i)); h.write('DXT1', 84); h.writeUInt32LE(0x401008, 108);
	const lots = [h]; let s = img, w = N; const V = l => l << 3 | l >> 2, P = l => l << 11 | (l << 1 | l >> 4) << 5 | l;
	for (let q = 0; q < 12; q++) { const nb = Math.max(1, w >> 2), b = Buffer.alloc(nb * nb * 8);
		for (let by = 0; by < nb; by++) for (let bx = 0; bx < nb; bx++) { const p = []; for (let y = 0; y < 4; y++) for (let x = 0; x < 4; x++) p.push(s[Math.min(w - 1, by * 4 + y) * w + Math.min(w - 1, bx * 4 + x)]);
			const a = Math.min(...p), z = Math.max(...p); let lo = Math.floor(a / 8.226), hi = Math.ceil(z / 8.226); if (hi == lo) { if (hi < 31) hi++; else lo-- }
			const c = [V(hi), V(lo), (2 * V(hi) + V(lo)) / 3, (V(hi) + 2 * V(lo)) / 3]; let bits = 0; for (let k = 15; k >= 0; k--) { let m = 0, e = 1e9; for (let j = 0; j < 4; j++) { const d = Math.abs(c[j] - p[k]); if (d < e) { e = d; m = j } } bits = bits * 4 + m }
			const o = (by * nb + bx) * 8; b.writeUInt16LE(P(hi), o); b.writeUInt16LE(P(lo), o + 2); b.writeUInt32LE(bits, o + 4) }
		lots.push(b); if (w > 1) { const m = w >> 1, d = new Uint8Array(m * m); for (let y = 0; y < m; y++) for (let x = 0; x < m; x++) { const k = 2 * y * w + 2 * x; d[y * m + x] = s[k] + s[k + 1] + s[k + w] + s[k + w + 1] + 2 >> 2 } s = d; w = m } }
	fs.writeFileSync(fichier, Buffer.concat(lots));
}
const lignes = [`-- Fait par outils/cartes/tuiles.mjs : ne pas modifier à la main. Fond de la carte des postes arrière, grille du jeu (nord, est).`,
	`-- Altitudes : Terrain Tiles de Tilezen (SRTM et GMTED2010 : U.S. Geological Survey ; ETOPO1 : NOAA). Côtes, lacs, fleuves, routes, frontières, villes : Natural Earth.`,
	`-- niveaux : {portées servies (NM), côté d'une image (km), {fichier, nord, est du milieu (km)}, …} ; villes : {nom, nord, est (km), rang (0 la plus grande)}`,
	`FOND_NB = {bornes = {${[xa, za, xb, zb].map(v => v / 1000)}}, niveaux = {`]; let total = 0;
for (const [nom, pas, portees, rr, ro, er, eo, fo, ef] of NIVEAUX) {
	const cote = (N - 2) * pas, marge = nom == 'a' ? 0 : 60000, nx = Math.max(1, Math.ceil((xb - xa + 2 * marge) / cote)), nz = Math.max(1, Math.ceil((zb - za + 2 * marge) / cote)), xm = (xa + xb) / 2, zm = (za + zb) / 2; let L = [], n = 0;
	for (let i = 0; i < nx; i++) for (let j = 0; j < nz; j++) {
		const cx = xm + ((nx - 1) / 2 - i) * cote, cz = zm + (j - (nz - 1) / 2) * cote, { X0, Z0, o, eau } = await fond(region, cx, cz, G, G, pas, null); vider();
		if (eau.every(v => v)) continue;
		tracer(o, eau, RIVIERES, rr, X0, Z0, pas, er, 14, 1); tracer(o, eau, ROUTES, ro, X0, Z0, pas, eo, 178, fo); tracer(o, eau, FRONTIERES, 9, X0, Z0, pas, ef, 226, .72, true);
		const img = new Uint8Array(N * N); for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) img[y * N + x] = CODE[o[(y + M) * G + x + M]];
		const f = `${region}_${nom}${++n}`; dds(TEX + f + '.dds', img); ecrirePng(PNG + f + '.png', N, N, img); L.push(`{"${f}", ${+(cx / 1000).toFixed(3)}, ${+(cz / 1000).toFixed(3)}}`); total++; console.log(f);
	}
	lignes.push(`\t{{${portees}}, ${cote / 1000}, ${L.join(', ')}},`);
}
lignes.push(`}, villes = {`); for (const m of contours.split('villes = {')[contours.split('villes = {').length - 1].matchAll(/\{"([^"]+)", *(-?\d+), *(-?\d+), *(\d+)\}/g)) lignes.push(`\t{"${m[1].replace("SEVASTAPOL", "SEVASTOPOL").replace("NALTCHIK", "NALCHIK")}", ${m[2] / 10}, ${m[3] / 10}, ${m[4]}},`);
lignes.push('}}'); fs.writeFileSync(`mod/Cockpit/Scripts/cartes/fond_${region}.lua`, lignes.join('\n') + '\n'); console.log(region, total, 'images');
