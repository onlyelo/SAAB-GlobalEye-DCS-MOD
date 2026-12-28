// La boucle s'entend-elle ? node outils/sons/mesurer.mjs <dossier des wav> [dossier des partitions de regimes.lua]
// Fichiers : durée, raccord, niveau. Régimes : l'enveloppe du mélange, bande par bande, se répète-t-elle ? Autocorrélation de 0,25 à 70 s : 1 = répétition parfaite, moins de 0,2 = hasard. Deux chiffres par bande : battement court (0,25 à 3 s), puis boucle (3 à 70 s).
import fs from 'node:fs'; import path from 'node:path'; import { lireWav, melanger, fourier } from './base.mjs';
const [, , W, P, seul] = process.argv, BANDES = [31, 62, 125, 250, 500, 1000, 2000, 4000], PAS = 50; // enveloppe : 50 valeurs par seconde
const db = v => 10 * Math.log10(v + 1e-20);
const bandes = (x, hz) => { // puissance par bande d'octave et par tranche de 20 ms
	const biquad = (x, f) => { const w = 2 * Math.PI * f / hz, a = Math.sin(w) / (2 * 1.414), c = Math.cos(w), a0 = 1 + a; let y = x; for (let k = 0; k < 2; k++) { const z = new Float32Array(x.length); let x1 = 0, x2 = 0, y1 = 0, y2 = 0; for (let i = 0; i < x.length; i++) { const v = (a * y[i] - a * x2 + 2 * c * y1 - (1 - a) * y2) / a0; x2 = x1; x1 = y[i]; y2 = y1; y1 = v; z[i] = v } y = z } return y };
	return BANDES.filter(f => f < hz * 0.4).map(f => { const y = biquad(x, f), n = Math.floor(x.length / hz * PAS), E = new Float64Array(n), q = hz / PAS; for (let i = 0; i < n; i++) { let s = 0; for (let k = Math.round(i * q); k < Math.round((i + 1) * q); k++) s += y[k] * y[k]; E[i] = s / q } return E });
};
const correl = E => { // autocorrélation normée de l'enveloppe en dB, lissée sur 60 ms et sans ses variations de plus de 10 s
	const n = E.length, m = 2 ** Math.ceil(Math.log2(2 * n)), L = E.map(db), M = L.map((_, i) => (L[Math.max(0, i - 1)] + L[i] + L[Math.min(n - 1, i + 1)]) / 3), re = new Float64Array(m); let s = 0; const C = [0, ...M.map(v => s += v)], K = PAS * 5;
	for (let i = 0; i < n; i++) { const a = Math.max(0, i - K), b = Math.min(n, i + K); re[i] = M[i] - (C[b] - C[a]) / (b - a) }
	const [a, b] = fourier(re, new Float64Array(m)), p = a.map((v, i) => v * v + b[i] * b[i]), [r] = fourier(p, new Float64Array(m), 1); return k => (r[k] / (n - k)) / (r[0] / n);
};
if (!seul) for (const f of fs.readdirSync(W).filter(f => /^(reacteur|air|ventil|remous|roulage|verins|apu).*\.wav$/.test(f))) {
	const { hz, x } = lireWav(path.join(W, f)), n = x.length; let e = 0, d = 0, c = 0; for (let i = 0; i < n; i++) { e += x[i] ** 2; d += (x[i] - x[(i + n - 1) % n]) ** 2; c = Math.max(c, Math.abs(x[i])) } d = Math.sqrt(d / n);
	const pente = (x[0] - x[n - 1]) - (x[n - 1] - x[n - 2]); let q = 0; for (let i = 2; i < n; i++) q += (x[i] - 2 * x[i - 1] + x[i - 2]) ** 2; q = Math.sqrt(q / n);
	console.log(f.padEnd(24), (n / hz).toFixed(1).padStart(5), 's', hz, 'Hz ', db(e / n).toFixed(1), 'dB  crête', c.toFixed(2), ' raccord : saut', (Math.abs(x[0] - x[n - 1]) / d).toFixed(2), 'fois la marche moyenne, pente', (Math.abs(pente) / q).toFixed(2), 'fois ; octaves', bandes(x, hz).map(E => db(E.reduce((a, b) => a + b, 0) / E.length).toFixed(1)).join(' '));
}
if (P) for (const f of fs.readdirSync(P).filter(f => f.endsWith('.txt') && (!seul || f === seul + '.txt'))) {
	const t = fs.readFileSync(path.join(P, f), 'utf8'), x = melanger(t, W).slice(44100, -88200), B = bandes(x, 44100), tot = db(x.reduce((s, v) => s + v * v, 0) / x.length), N = B.map(E => db(E.reduce((a, b) => a + b, 0) / E.length)), sorties = [];
	B.forEach((E, i) => { if (N[i] < tot - 30) return; const r = correl(E), n = Math.min(E.length - PAS * 20, PAS * 70); const pic = (a, b) => { let m = 0, k0 = 0; for (let k = a; k < b; k++) if (r(k) > m) { m = r(k); k0 = k } return `${m.toFixed(2)} (${(k0 / PAS).toFixed(1)} s)` }; sorties.push(`${BANDES[i]} Hz : ${pic(13, PAS * 3)} ${pic(PAS * 3, n)}`) });
	console.log(f.replace('.txt', '').padEnd(18), tot.toFixed(1), 'dB |', sorties.join(' | '), '| octaves', N.map(v => v.toFixed(0)).join(' '));
}
