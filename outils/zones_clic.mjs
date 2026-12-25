// Zones de clic : un cube par commande, posé sur ce qu'on saisit, réduit tant qu'il gêne une commande voisine.
// Lit cockpit/zones_mesurees.json (outils/zones_mesurer.py), écrit cockpit/zones_clic.json (lu par scripts/edm/exporter.py).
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
const cube = (z, o, d) => entree(z, z.c.map(x => x - z.s / 2), z.c.map(x => x + z.s / 2), o, d);
// yeux : place normale, puis tête penchée
const YEUX = { P: [[11.10, .53, .61], [11.22, .38, .60]], C: [[11.10, -.53, .61], [11.22, -.38, .60]] };
for (let i = 1; i <= 5; i++) { const x = 4.2 - 1.05 * (i - 1); YEUX['O' + i] = [[x, -.02, .42], [x, .2, .5]] }
const MINI = .010, bout = { G: [], D: [] };
for (const z of D) {
	let b = [z.lo, z.hi], max = 1;
	if (/^(MANETTE_GAZ|LEVIER_SPOILERS|LEVIER_VOLETS|FREIN_PARC)/.test(z.nom)) { b = z.haut; max = .042 }
	else if (/^ACCOUDOIR/.test(z.nom)) { b = z.avant; max = .045 }
	else if (/^FAUTEUIL/.test(z.nom)) { b = [z.lo, z.hi]; max = .10 }
	else if (/^TABLETTE_\d/.test(z.nom)) max = .10;
	else if (/^PARE_SOLEIL/.test(z.nom)) max = .10;
	else if (/^VISEUR_BRAS/.test(z.nom)) { b = z.haut; max = .07 }
	const d = dims(b).sort((x, y) => y - x);
	z.c = milieu(b); z.s = Math.max(MINI, Math.min(max, d[0])); z.mini = Math.min(z.s, Math.max(MINI, d[1] * .85));
	const poser = (x, y, h, s) => { z.c = T(z.R, sub([x, y, h], z.t)); z.s = s; z.mini = Math.min(z.mini, s) }, w = monde(z, z.c);
	if (/^MANETTE_GAZ/.test(z.nom)) poser(11.452, w[1], -.262, .040); // devant et sous l'inverseur
	if (/^INVERSEUR/.test(z.nom)) poser(w[0], w[1], w[2], .026);
	if (z.nom === 'LEVIER_TRAIN') poser(11.892, w[1], w[2], .045); // la boule, au bout du levier
	if (/^CLAVIER_[GD]_/.test(z.nom)) z.s = z.mini = .0125; // touches de 9 mm espacées de 13 : presque jointives
	if (/^FAUTEUIL/.test(z.nom)) z.c = T(z.R, [0, .26, .02 - z.t[2] - .33]); // bord avant de l'assise, vers la console
}
const place = z => { const m = z.nom.match(/^(?:OP|TABLETTE_|FAUTEUIL_)(\d)/); return m ? ['O' + m[1]] : monde(z, z.c)[1] > .12 ? ['P'] : monde(z, z.c)[1] < -.12 ? ['C'] : ['P', 'C'] };
function controle() {
	const G = new Map(), mal = [];
	for (const z of D) {
		const e3 = dims([z.lo, z.hi]), ax = [0, 1, 2].sort((i, j) => e3[j] - e3[i]), pts = [z.c];
		if (z.s <= .06) for (const [u, v] of [[.3, 0], [-.3, 0], [0, .3], [0, -.3]]) { const q = [...z.c]; q[ax[0]] += u * z.s; q[ax[1]] += v * Math.min(z.s, e3[ax[1]]); pts.push(q) }
		let bon = 0, n = 0;
		for (const k of place(z)) for (const [ie, e] of YEUX[k].entries()) for (const [ip, p] of pts.entries()) {
			const d = sub(monde(z, p), e); let t = cube(z, e, d) ?? 1, w = null;
			for (const y of D) if (y !== z) { const u = cube(y, e, d); if (u !== null && u < t - 1e-9) { t = u; w = y } }
			n++; if (!w) { bon++; continue }
			const vu = entree(w, w.lo, w.hi, e, d); if (vu !== null && vu < 1) continue; // la pièce elle-même est devant : normal
			if (!G.has(w)) G.set(w, new Set()); G.get(w).add(z.nom);
		}
		z.part = bon / n; if (z.part < .5) mal.push(z);
	}
	return { G, mal };
}
let r; for (let k = 0; k < 25; k++) { r = controle(); let bouge = 0; for (const [w] of r.G) if (w.s > w.mini + 1e-6) { w.s = Math.max(w.mini, w.s * .92); bouge++ } if (!bouge) break }
console.log('zones', D.length, '; masquées plus d\'une fois sur deux :', r.mal.length);
console.log(r.mal.map(z => z.nom + ' ' + (z.part * 100).toFixed(0) + '%').join(' '));
for (const [w, l] of [...r.G].sort((a, b) => b[1].size - a[1].size).slice(0, 25)) console.log('  gêne :', w.nom, (w.s * 1000).toFixed(0) + ' mm', '->', l.size, [...l].slice(0, 5).join(' '));
fs.writeFileSync(P('zones_clic.json'), '{\n' + D.map(z => `"${z.nom}": [${monde(z, z.c).map(x => x.toFixed(4)).join(', ')}, ${z.s.toFixed(4)}]`).join(',\n') + '\n}\n');
