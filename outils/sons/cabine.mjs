// Bruits de la cabine : réacteurs, air, cellule. node outils/sons/cabine.mjs. Tout est calculé ici, aucun enregistrement. Joués par Systems/bruits.lua.
// Boucles de 6 s sans raccord : chaque fréquence y fait un nombre entier de tours. Toutes au même niveau moyen (NIVEAU) : le mélange se règle dans reglages_bruits.lua.
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const M = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../mod/Sounds'), HZ = 44100, NIVEAU = 0.2, TAU = 2 * Math.PI;
let g = 4177; const alea = () => (g = (g * 16807) % 2147483647) / 2147483647, entre = (a, b) => a + (b - a) * alea();
const ton = (x, D, f, a) => { f = Math.max(1, Math.round(f * D)) / D; const w = TAU * f / HZ, p = alea() * TAU, c = 2 * Math.cos(w); let u = Math.sin(p - w), v = Math.sin(p); for (let i = 0; i < x.length; i++) { x[i] += a * v; const n = c * v - u; u = v; v = n } };
const souffle = (x, D, n, f0, f1, pente, a) => { for (let k = 0; k < n; k++) { const f = f0 * (f1 / f0) ** ((k + alea()) / n); ton(x, D, f, a * (f / f0) ** pente * entre(0.5, 1.4)) } }; // bruit : n fréquences réparties en octaves
const lent = (D, n, fmax, creux) => { const L = Array.from({ length: n }, () => [Math.ceil(alea() * fmax * D) / D, alea() * TAU]); return t => { let s = 0; for (const [f, p] of L) s += Math.sin(TAU * f * t + p); return 1 - creux * (0.5 + 0.5 * Math.tanh(s / Math.sqrt(n))) } };
const ecrire = (nom, x, boucle) => {
	let r = 0, c = 0; for (const v of x) { r += v * v; c = Math.max(c, Math.abs(v)) } r = Math.sqrt(r / x.length); const k = boucle ? NIVEAU / r : 0.8 / c, b = Buffer.alloc(44 + x.length * 2); let e = 0, h = 0;
	b.write('RIFF', 0); b.writeUInt32LE(36 + x.length * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(HZ, 24); b.writeUInt32LE(HZ * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(x.length * 2, 40);
	x.forEach((v, i) => { v = Math.tanh(v * k * 1.05) * 0.97; e += v * v; h = Math.max(h, Math.abs(v)); b.writeInt16LE(Math.round(v * 32000), 44 + i * 2) });
	fs.writeFileSync(path.join(M, 'Effects/GlobalEye_FR', nom + '.wav'), b); fs.writeFileSync(path.join(M, 'sdef/GlobalEye_FR', nom + '.sdef'), `wave = "Effects/GlobalEye_FR/${nom}"\ninner_radius = 10\nouter_radius = 100\ngain = 1\n`);
	const saut = Math.abs(x[0] - x[x.length - 1]) * k; console.log(nom.padEnd(18), (x.length / HZ).toFixed(1) + ' s', 'moyen', (20 * Math.log10(Math.sqrt(e / x.length))).toFixed(1), 'dB  crête', h.toFixed(2), boucle ? 'raccord ' + saut.toFixed(3) : '');
};
const boucle = (nom, D, faire, forme) => { const x = new Float64Array(HZ * D); faire(x, D); if (forme) for (let i = 0; i < x.length; i++) x[i] = forme(x[i], i / HZ); ecrire(nom, x, true) };
// ---- réacteurs, à plein régime (la hauteur suit N1 en jeu)
boucle('reacteur_grave', 6, (x, D) => { souffle(x, D, 260, 38, 700, -0.62, 1); for (const [f, a] of [[96, 2.6], [192, 1.5], [288, 0.8], [384, 0.5], [97, 1.2]]) ton(x, D, f, a) });
boucle('reacteur_siffle', 6, (x, D) => { for (const [f, a] of [[1720, 1], [1726, 0.5], [3440, 0.3], [860, 0.35], [2580, 0.12]]) for (let k = -2; k <= 2; k++) ton(x, D, f + k * 1.3, a * Math.exp(-k * k / 2) * 0.6); souffle(x, D, 260, 700, 6500, -0.5, 0.17) });
// ---- air autour de la cellule
{ const m = lent(6, 7, 0.9, 0.3); boucle('air', 6, (x, D) => souffle(x, D, 460, 130, 6000, -0.55, 1), (v, t) => v * m(t)) }
{ const m = lent(6, 9, 3.2, 0.75); boucle('remous', 6, (x, D) => { souffle(x, D, 240, 16, 160, -0.35, 1); souffle(x, D, 90, 180, 900, -0.8, 0.22) }, (v, t) => v * m(t)) } // train, volets, aérofreins : l'air cogne
boucle('ventilation', 6, (x, D) => { souffle(x, D, 360, 160, 5200, -0.4, 1); for (const [f, a] of [[398, 2.2], [796, 0.8], [118, 1.6]]) ton(x, D, f, a) });
// ---- sol et mécanismes
{ const J = Array.from({ length: 15 }, () => [alea() * 6, entre(0.4, 1)]), m = lent(6, 7, 2.5, 0.35); // roulage : grondement et joints de dalles, deux jambes l'une après l'autre
	boucle('roulage', 6, (x, D) => souffle(x, D, 260, 20, 420, -0.45, 1), (v, t) => { let s = v * m(t); for (const [t0, a] of J) for (const d of [0, 0.11]) { const u = (t - t0 - d + 12) % 6; if (u < 0.25) s += 26 * a * Math.exp(-u * 26) * Math.sin(TAU * 52 * u) } return s }) }
boucle('verins', 6, (x, D) => { for (const [f, a] of [[372, 1], [744, 0.55], [1116, 0.35], [186, 0.6], [1488, 0.15], [375, 0.5]]) ton(x, D, f, a); souffle(x, D, 160, 250, 3000, -0.6, 0.1) }); // pompe et vérins : train, volets
// ---- bruits courts
const bref = (nom, D, f) => { const x = new Float64Array(Math.round(HZ * D)); f(x); const n = x.length; for (let i = 0; i < 400; i++) x[n - 1 - i] *= i / 400; ecrire(nom, x, false) };
const coup = (x, t0, L, a) => { const i0 = Math.round(t0 * HZ), P = L.map(() => alea() * 0.3); for (let i = i0; i < x.length; i++) { const t = (i - i0) / HZ; let s = 0; L.forEach(([f, d, k], j) => { s += k * Math.exp(-t * d) * Math.sin(TAU * f * t + P[j]) }); x[i] += a * s * Math.min(1, t / 0.0015) } };
const heurt = (x, t0, a, d = 45, coupe = 0.25) => { const i0 = Math.round(t0 * HZ); let b = 0; for (let i = i0; i < Math.min(x.length, i0 + HZ * 0.3); i++) { b += coupe * (alea() * 2 - 1 - b); x[i] += a * b * Math.exp(-(i - i0) / HZ * d) } };
bref('train_verrou', 0.9, x => { for (const [t, a] of [[0.01, 1], [0.13, 0.55]]) { coup(x, t, [[58, 14, 1], [97, 18, 0.6], [214, 30, 0.35], [611, 55, 0.12]], a); heurt(x, t, a * 1.1) } });
for (const [n, f] of [[1, 1], [2, 0.86]]) bref('toucher_' + n, 1.5, x => { for (const [t, a] of [[0.01, 1], [0.09 * f + 0.04, 0.8]]) { coup(x, t, [[34 * f, 6, 1.2], [61 * f, 9, 0.8], [128 * f, 20, 0.35]], a); heurt(x, t, a * 1.4, 22, 0.12) } for (let k = 0; k < 16; k++) { const t = 0.05 + alea() ** 1.6 * 0.8, h = entre(700, 2600); coup(x, t, [[h, 70, 0.1], [h * 1.47, 90, 0.05]], 1 - t) } }); // puis l'aménagement qui tremble
for (const [n, h, k] of [[1, 520, 9], [2, 740, 6], [3, 390, 12], [4, 910, 7]]) bref('craque_' + n, 0.8, x => { let t = 0.01, pas = entre(0.03, 0.06); for (let i = 0; i < k; i++) { const a = Math.sin(Math.PI * (i + 0.6) / k) * entre(0.6, 1), f = h * (1 + 0.012 * i); coup(x, t, [[f, 95, 0.6], [f * 1.83, 130, 0.35], [f * 0.42, 60, 0.4]], a); t += pas; pas *= entre(0.82, 1.1) } }); // panneaux qui jouent
for (const [n, h] of [[1, 1], [2, 1.35], [3, 0.8]]) bref('tremble_' + n, 0.7, x => { for (let i = 0; i < 9; i++) { const t = 0.01 + i * 0.042 + alea() * 0.016, f = h * entre(900, 1900); coup(x, t, [[f, 80, 0.5], [f * 2.3, 120, 0.2], [f * 0.21, 45, 0.6]], Math.exp(-i * 0.28)) } }); // rangements et portes qui vibrent
