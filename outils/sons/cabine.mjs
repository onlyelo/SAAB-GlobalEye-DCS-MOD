// Bruits de la cabine : réacteurs, APU, air, cellule. node outils/sons/cabine.mjs. Tout est calculé ici, aucun enregistrement. Joués par Systems/bruits.lua. Contrôle : mesurer.mjs.
// Boucles longues (31 à 47 s), de durées sans rapport simple : le mélange ne se répète jamais. Raccord exact : chaque fréquence fait un nombre entier de tours. Même niveau moyen (NIVEAU) : le mélange se règle dans reglages_bruits.lua.
// À ne pas refaire : boucles de 6 s (le même souffle revenait toutes les 6 à 7 s), notes voisines à écart fixe (battement régulier), même fichier pour les deux réacteurs (l'un en écho de l'autre).
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url'; import { ecrireWav, fourier, TAU } from './base.mjs';
const M = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../mod/Sounds'), HZ = 44100, NIVEAU = 0.2;
let g = 4177; const alea = () => (g = (g * 16807) % 2147483647) / 2147483647, entre = (a, b) => a + (b - a) * alea();
const ecrire = (nom, x, niveau, hz = HZ) => { // niveau : moyen, pour une boucle ; sinon la crête est mise à 0,8
	let r = 0, c = 0; for (const v of x) { r += v * v; c = Math.max(c, Math.abs(v)) } r = Math.sqrt(r / x.length); const k = niveau ? niveau / r : 0.8 / c, y = x.map(v => Math.tanh(v * k * 1.05) * 0.97 * 32000 / 32767);
	ecrireWav(path.join(M, 'Effects/GlobalEye_FR', nom + '.wav'), y, hz); fs.writeFileSync(path.join(M, 'sdef/GlobalEye_FR', nom + '.sdef'), `wave = "Effects/GlobalEye_FR/${nom}"\ninner_radius = 10\nouter_radius = 100\ngain = 1\n`);
	let e = 0, h = 0; for (const v of y) { e += v * v; h = Math.max(h, Math.abs(v)) } console.log(nom.padEnd(18), (x.length / hz).toFixed(1) + ' s', 'moyen', (10 * Math.log10(e / x.length)).toFixed(1), 'dB  crête', h.toFixed(2), (x.length * 2 / 1e6).toFixed(1) + ' Mo');
};
// ---- boucles : on remplit le spectre (une case = un tour de boucle), on revient au temps, puis on ajoute les notes
const boucle = (nom, D, hz, faire, forme, niveau = NIVEAU) => {
	const N = D * hz, re = new Float64Array(N), im = new Float64Array(N), notes = [];
	const raie = (k, a) => { const p = alea() * TAU; re[k] += a * Math.cos(p); im[k] += a * Math.sin(p) };
	const o = {
		souffle: (n, f0, f1, pente, a) => { const d = n / Math.log(f1 / f0) / D * 0.485; for (let k = Math.ceil(f0 * D); k <= f1 * D; k++) raie(k, a * (k / D / f0) ** pente * Math.sqrt(2 * d * D / k)) }, // bruit : toutes les cases de f0 à f1
		note: (f, a) => notes.push([f, a]),
	};
	faire(o);
	for (const [f, a] of notes) for (let k = Math.round((f * 0.996 - 2) * D); k <= (f * 1.004 + 2) * D; k++) raie(k, a * 0.45 * Math.sqrt(1 / D / (f * 0.008 + 4))); // un cinquième de la note, étalé autour : elle frémit sans battre
	const x = fourier(re, im, 1)[0], p = lent(D, 40, 0.9), q = lent(D, 40, 2), T = 64, P = new Float64Array(N / T + 2 | 0), Q = P.map(() => 0); // l'arbre tourne à ±0,05 % près ; toutes les notes d'un moteur suivent
	for (let i = 0; i < P.length; i++) { P[i] = p(i * T / hz); Q[i] = q(i * T / hz) }
	for (const [f, a] of notes) { const w = TAU * Math.round(f * D) / D / hz, d = alea() * TAU, b = 0.4 * Math.sqrt(f / 100); for (let i = 0; i < N; i++) { const u = i / T, j = u | 0, v = u - j; x[i] += a * 0.89 * (1 + 0.06 * (Q[j] + (Q[j + 1] - Q[j]) * v)) * Math.sin(w * i + d + b * (P[j] + (P[j + 1] - P[j]) * v)) } }
	if (forme) for (let i = 0; i < N; i++) x[i] = forme(x[i], i / hz);
	ecrire(nom, x, niveau, hz);
};
const lent = (D, n, fmax) => { const L = Array.from({ length: n }, () => [TAU * Math.ceil(alea() * fmax * D) / D, alea() * TAU]); return t => { let s = 0; for (const [w, p] of L) s += Math.sin(w * t + p); return s / Math.sqrt(n) } }; // variation lente et irrégulière, autour de 0
const creuser = (D, fmax, creux) => { const l = lent(D, 40, fmax); return t => 1 - creux * (0.5 + 0.5 * Math.tanh(l(t))) };
// réacteurs, à plein régime (la hauteur suit N1 en jeu) : un fichier par moteur
for (const [n, D, E] of [[1, 37, 31], [2, 43, 41]]) {
	boucle('reacteur_grave_' + n, D, 22050, o => { o.souffle(260, 38, 700, -0.62, 1); for (const [f, a] of [[96, 2.9], [192, 1.5], [288, 0.8], [384, 0.5]]) o.note(f, a) });
	boucle('reacteur_siffle_' + n, E, HZ, o => { for (const [f, a] of [[1722, 1.12], [3444, 0.3], [861, 0.35], [2583, 0.12]]) o.note(f, a * 0.8); o.souffle(260, 700, 6500, -0.5, 0.17) });
}
// APU : turbine, engrenages, ronflement de la structure, souffle
boucle('apu', 31, HZ, o => { for (const [f, a] of [[1180, 0.59], [2360, 0.2], [3540, 0.07], [590, 0.35], [295, 0.3], [118, 0.45], [177, 0.25]]) o.note(f, a); o.souffle(420 * Math.log(300 / 90) / Math.log(45), 90, 300, 0, 0.075 / 0.985); o.souffle(420 * Math.log(13.5) / Math.log(45), 300, 4050, -0.45, 0.075 / 0.985) }, null, 0.302);
// air autour de la cellule
{ const m = creuser(47, 0.9, 0.3); boucle('air', 47, HZ, o => o.souffle(460, 130, 6000, -0.55, 1), (v, t) => v * m(t)) }
{ const m = creuser(41, 3.2, 0.75); boucle('remous', 41, 22050, o => { o.souffle(240, 16, 160, -0.35, 1); o.souffle(90, 180, 900, -0.8, 0.22) }, (v, t) => v * m(t)) } // train, volets, aérofreins : l'air cogne
boucle('ventilation', 31, HZ, o => { o.souffle(360, 160, 5200, -0.4, 1); for (const [f, a] of [[398, 2.2], [796, 0.8], [118, 1.6]]) o.note(f, a) });
// sol et mécanismes
{ const D = 47, J = [], m = creuser(D, 2.5, 0.35); for (let t = 0.1; t < D - 0.2; t += entre(0.15, 0.65)) J.push([t, entre(0.4, 1)]); // roulage : grondement et joints de dalles, deux jambes l'une après l'autre
	const C = new Float64Array(D * 22050); for (const [t0, a] of J) for (const d of [0, 0.11]) for (let i = 0; i < 5512; i++) { const u = i / 22050; C[(Math.round((t0 + d) * 22050) + i) % C.length] += 26 * a * Math.exp(-u * 26) * Math.sin(TAU * 52 * u) }
	boucle('roulage', D, 22050, o => o.souffle(260, 20, 420, -0.45, 1), (v, t) => v * m(t) + C[Math.round(t * 22050)]) }
boucle('verins', 13, HZ, o => { for (const [f, a] of [[372, 1.12], [744, 0.55], [1116, 0.35], [186, 0.6], [1488, 0.15]]) o.note(f, a); o.souffle(160, 250, 3000, -0.6, 0.1) }); // pompe et vérins : train, volets
// ---- bruits courts
g = 1670845529; // mêmes tirages qu'avant : ces sons n'ont pas changé
const bref = (nom, D, f) => { const x = new Float64Array(Math.round(HZ * D)); f(x); const n = x.length; for (let i = 0; i < 400; i++) x[n - 1 - i] *= i / 400; ecrire(nom, x) };
const coup = (x, t0, L, a) => { const i0 = Math.round(t0 * HZ), P = L.map(() => alea() * 0.3); for (let i = i0; i < x.length; i++) { const t = (i - i0) / HZ; let s = 0; L.forEach(([f, d, k], j) => { s += k * Math.exp(-t * d) * Math.sin(TAU * f * t + P[j]) }); x[i] += a * s * Math.min(1, t / 0.0015) } };
const heurt = (x, t0, a, d = 45, coupe = 0.25) => { const i0 = Math.round(t0 * HZ); let b = 0; for (let i = i0; i < Math.min(x.length, i0 + HZ * 0.3); i++) { b += coupe * (alea() * 2 - 1 - b); x[i] += a * b * Math.exp(-(i - i0) / HZ * d) } };
bref('train_verrou', 0.9, x => { for (const [t, a] of [[0.01, 1], [0.13, 0.55]]) { coup(x, t, [[58, 14, 1], [97, 18, 0.6], [214, 30, 0.35], [611, 55, 0.12]], a); heurt(x, t, a * 1.1) } });
for (const [n, f] of [[1, 1], [2, 0.86]]) bref('toucher_' + n, 1.5, x => { for (const [t, a] of [[0.01, 1], [0.09 * f + 0.04, 0.8]]) { coup(x, t, [[34 * f, 6, 1.2], [61 * f, 9, 0.8], [128 * f, 20, 0.35]], a); heurt(x, t, a * 1.4, 22, 0.12) } for (let k = 0; k < 16; k++) { const t = 0.05 + alea() ** 1.6 * 0.8, h = entre(700, 2600); coup(x, t, [[h, 70, 0.1], [h * 1.47, 90, 0.05]], 1 - t) } }); // puis l'aménagement qui tremble
for (const [n, h, k] of [[1, 520, 9], [2, 740, 6], [3, 390, 12], [4, 910, 7]]) bref('craque_' + n, 0.8, x => { let t = 0.01, pas = entre(0.03, 0.06); for (let i = 0; i < k; i++) { const a = Math.sin(Math.PI * (i + 0.6) / k) * entre(0.6, 1), f = h * (1 + 0.012 * i); coup(x, t, [[f, 95, 0.6], [f * 1.83, 130, 0.35], [f * 0.42, 60, 0.4]], a); t += pas; pas *= entre(0.82, 1.1) } }); // panneaux qui jouent
for (const [n, h] of [[1, 1], [2, 1.35], [3, 0.8]]) bref('tremble_' + n, 0.7, x => { for (let i = 0; i < 9; i++) { const t = 0.01 + i * 0.042 + alea() * 0.016, f = h * entre(900, 1900); coup(x, t, [[f, 80, 0.5], [f * 2.3, 120, 0.2], [f * 0.21, 45, 0.6]], Math.exp(-i * 0.28)) } }); // rangements et portes qui vibrent
