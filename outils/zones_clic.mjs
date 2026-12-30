// Zones de clic : une boîte par commande, à la forme de la pièce, avec un peu de marge ; la marge fond tant qu'elle mord sur ce qu'on voit d'une voisine.
// Lit cockpit/zones_mesurees.json (outils/zones_mesurer.py), écrit cockpit/zones_clic.json : milieu, taille, orientation (lu par scripts/edm/exporter.py).
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const P = f => path.join(path.dirname(fileURLToPath(import.meta.url)), '../cockpit', f), D = JSON.parse(fs.readFileSync(P('zones_mesurees.json')));
const sub = (a, b) => a.map((x, i) => x - b[i]), T = (R, v) => [0, 1, 2].map(j => R[0][j] * v[0] + R[1][j] * v[1] + R[2][j] * v[2]);
const monde = (z, c) => z.R.map((r, i) => r[0] * c[0] + r[1] * c[1] + r[2] * c[2] + z.t[i]);
const milieu = b => b[0].map((x, i) => (x + b[1][i]) / 2), dims = b => b[0].map((x, i) => b[1][i] - x);
function entree(z, lo, hi, o, d) { // distance où le rayon entre dans la boîte (repère de la commande)
	const a = T(z.R, sub(o, z.t)), b = T(z.R, d); let t0 = -1e9, t1 = 1e9;
	for (let i = 0; i < 3; i++) { if (Math.abs(b[i]) < 1e-9) { if (a[i] < lo[i] || a[i] > hi[i]) return null; continue }
		let u = (lo[i] - a[i]) / b[i], v = (hi[i] - a[i]) / b[i]; if (u > v) [u, v] = [v, u]; t0 = Math.max(t0, u); t1 = Math.min(t1, v) }
	return t0 <= t1 && t1 > 0 ? t0 : null;
}
const boite = (z, o, d) => entree(z, z.c.map((x, i) => x - z.b[i] / 2), z.c.map((x, i) => x + z.b[i] / 2), o, d);
// yeux : place normale, puis tête penchée
const YEUX = { P: [[11.10, .53, .61], [11.22, .38, .60]], C: [[11.10, -.53, .61], [11.22, -.38, .60]] };
for (let i = 1; i <= 5; i++) { const x = 4.2 - 1.05 * (i - 1); YEUX['O' + i] = [[x, [.03, .03, .10, .06, .08][i - 1], .42], [x, .2, .5]] }
const MARGE = .0005, MINI = .007; // au ras de la pièce : une zone qui dépasse semble flotter devant le bouton, surtout vue de loin ou de côté
for (const z of D) {
	let b = [z.lo, z.hi], max = 1;
	if (/^(MANETTE_GAZ|LEVIER_SPOILERS|LEVIER_VOLETS|FREIN_PARC)/.test(z.nom)) { b = z.haut; max = .042 }
	else if (/^ACCOUDOIR/.test(z.nom)) { b = z.avant; max = .045 }
	else if (/^FAUTEUIL/.test(z.nom)) { b = [z.lo, z.hi]; max = .10 }
	else if (/^TABLETTE_\d/.test(z.nom)) max = .10;
	else if (/^PARE_SOLEIL/.test(z.nom)) max = .10;
	if (/^VISEUR_BRAS/.test(z.nom)) { [z.lo, z.hi] = b = z.haut }
	const d = dims(b).sort((x, y) => y - x); z.special = max < 1 || /^(INVERSEUR|LEVIER_TRAIN)/.test(z.nom);
	z.c = milieu(b); z.s = Math.max(MINI, Math.min(max, d[0])); z.mini = Math.min(z.s, Math.max(MINI, d[1] * .85));
	const poser = (x, y, h, s) => { z.c = T(z.R, sub([x, y, h], z.t)); z.s = s; z.mini = Math.min(z.mini, s) }, w = monde(z, z.c);
	if (/^MANETTE_GAZ/.test(z.nom)) poser(11.4168, /G$/.test(z.nom) ? .0114 : -.0584, -.1664, .040); // le barillet, sous le bouton TO/GA (scripts/edm/boutons.py)
	if (/^INVERSEUR/.test(z.nom)) poser(w[0], w[1], w[2], .026);
	if (z.nom === 'FREIN_PARC') { poser(11.270, w[1], -.216, .042); z.forme = [3.1, .55, 1.1] } // longue poignée : couvre la poignée baissée et sa tête une fois tirée
	if (z.nom === 'LEVIER_TRAIN') poser(11.892, w[1], w[2], .045); // la boule, au bout du levier
	if (/^FAUTEUIL/.test(z.nom)) z.c = T(z.R, [0, .26, .02 - z.t[2] - .33]); // bord avant de l'assise, vers la console
}
const place = z => { const m = z.nom.match(/^(?:OP|TABLETTE_|FAUTEUIL_)(\d)/); return m ? ['O' + m[1]] : monde(z, z.c)[1] > .12 ? ['P'] : monde(z, z.c)[1] < -.12 ? ['C'] : ['P', 'C'] };
for (const z of D) { z.g = 1; z.piece = dims([z.lo, z.hi]) }
// g : part de la marge gardée. Les leviers et grandes pièces (special) gardent un cube, posé sur leur bout, qui peut rétrécir de moitié.
const tailler = z => { z.b = z.special ? (z.forme || [1, 1, 1]).map(k => k * (z.mini + (z.s - z.mini) * z.g)) : z.piece.map(p => p + z.g * Math.max(2 * MARGE, MINI - p)) };
for (const z of D) if (z.special) z.mini = Math.min(z.s, Math.max(MINI, z.s * .5));
D.forEach(tailler);
// Pour chaque œil, seules les commandes dont la sphère touche le faisceau œil -> pièce peuvent gêner : on ne teste que celles-là.
const long = a => Math.hypot(...a), dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
for (const z of D) { z.m = monde(z, milieu([z.lo, z.hi])); const c = monde(z, z.c); z.r = Math.max(long(z.piece) / 2, long(sub(c, z.m)) + long(z.b) / 2) + .002 }
const proches = (z, e) => { const v = sub(z.m, e), L = dot(v, v); return D.filter(y => { const a = sub(y.m, e), t = Math.max(0, Math.min(1.05, dot(a, v) / L)); return long(a.map((x, i) => x - v[i] * t)) < z.r + y.r }) };
// Rayons des yeux vers la face visible de chaque pièce (6 x 6 points par face), calculés une fois.
for (const z of D) { z.rayons = [];
	for (const k of place(z)) for (const e of YEUX[k]) { const Y = proches(z, e); for (let ax = 0; ax < 3; ax++) for (const f of [0, 1]) for (let i = 0; i < 6; i++) for (let j = 0; j < 6; j++) {
		const p = [0, 0, 0], [u, w] = [0, 1, 2].filter(x => x !== ax); p[ax] = f ? z.hi[ax] : z.lo[ax]; p[u] = z.lo[u] + z.piece[u] * (i + .5) / 6; p[w] = z.lo[w] + z.piece[w] * (j + .5) / 6;
		const d = sub(monde(z, p), e), t = entree(z, z.lo, z.hi, e, d); if (t === null || t < .9995) continue;
		if (Y.some(y => { if (y === z) return false; const c = entree(y, y.lo, y.hi, e, d); return c !== null && c < .999 })) continue;
		z.rayons.push([e, d, Y]);
	} }
}
function controle() {
	const G = new Map(), mal = [];
	for (const z of D) {
		let bon = 0;
		for (const [e, d, Y] of z.rayons) { let t = 1e9, w = null; for (const y of Y) { const u = boite(y, e, d); if (u !== null && u < t) { t = u; w = y } }
			if (w === z) bon++; else if (w) { if (!G.has(w)) G.set(w, new Set()); G.get(w).add(z.nom) } }
		z.part = z.rayons.length ? bon / z.rayons.length : 1; if (z.part < .5) mal.push(z);
	}
	return { G, mal };
}
let r; for (let k = 0; k < 30; k++) { r = controle(); let bouge = 0; for (const [w] of r.G) if (w.g > 0) { w.g = w.g < .1 ? 0 : w.g * .75; tailler(w); bouge++ } if (!bouge) break }
console.log('zones', D.length, '; masquées plus d\'une fois sur deux :', r.mal.length);
console.log(r.mal.map(z => z.nom + ' ' + (z.part * 100).toFixed(0) + '%').join(' '));
for (const [w, l] of [...r.G].sort((a, b) => b[1].size - a[1].size).slice(0, 25)) console.log('  gêne :', w.nom, w.b.map(x => (x * 1000).toFixed(0)).join('x') + ' mm', '->', l.size, [...l].slice(0, 5).join(' '));
fs.writeFileSync(P('zones_clic.json'), '{\n' + D.map(z => `"${z.nom}": [${monde(z, z.c).map(x => x.toFixed(4)).join(', ')}, ${z.b.map(x => x.toFixed(4)).join(', ')}, ${z.R.flat().map(x => +x.toFixed(5)).join(', ')}]`).join(',\n') + '\n}\n');
