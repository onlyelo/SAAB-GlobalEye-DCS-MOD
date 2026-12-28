// Outils communs aux scripts de sons : lire et écrire un wav, transformée de Fourier, mélange d'une partition (outils/essai_bruits.lua, outils/sons/regimes.lua).
import fs from 'node:fs'; import path from 'node:path';
export const TAU = 2 * Math.PI;
export const lireWav = f => { const b = fs.readFileSync(f); return { hz: b.readUInt32LE(24), x: Float32Array.from({ length: (b.length - 44) >> 1 }, (_, i) => b.readInt16LE(44 + i * 2) / 32768) } };
export const ecrireWav = (f, x, hz = 44100) => { // x : -1 à 1
	const b = Buffer.alloc(44 + x.length * 2); b.write('RIFF', 0); b.writeUInt32LE(36 + x.length * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(hz, 24); b.writeUInt32LE(hz * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(x.length * 2, 40);
	for (let i = 0; i < x.length; i++) b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, x[i])) * 32767), 44 + i * 2); fs.writeFileSync(f, b);
};
// Transformée de toute longueur dont les facteurs premiers sont petits ; signe +1 : sans division par n
export const fourier = (re, im, signe = -1) => {
	const n = re.length, F = []; for (let m = n, p = 2; m > 1;) if (m % p === 0) { F.push(p); m /= p } else p++;
	const C = new Float64Array(n), S = new Float64Array(n); for (let i = 0; i < n; i++) { C[i] = Math.cos(TAU * i / n); S[i] = signe * Math.sin(TAU * i / n) }
	let ar = re, ai = im, br = new Float64Array(n), bi = new Float64Array(n), l = 1;
	for (const p of F) { const m = n / (l * p); // Stockham : l tours déjà faits
		for (let k = 0; k < l; k++) for (let u = 0; u < p; u++) { const pas = (k + l * u) * m;
			for (let j = 0; j < m; j++) { let r = 0, s = 0, w = 0; for (let v = 0; v < p; v++) { const i = (k * p + v) * m + j; r += ar[i] * C[w] - ai[i] * S[w]; s += ar[i] * S[w] + ai[i] * C[w]; w += pas; while (w >= n) w -= n } br[pas + j] = r; bi[pas + j] = s } }
		[ar, br] = [br, ar === re ? new Float64Array(n) : ar]; [ai, bi] = [bi, ai === im ? new Float64Array(n) : ai]; l *= p }
	return [ar, ai];
};
// Partition : lignes « B temps son#n hauteur volume » toutes les 0,05 s et « C temps son hauteur volume ». Rend une piste par son si `separe`.
export const melanger = (texte, dossier, { hz = 44100, separe = false } = {}) => {
	const W = {}, wav = n => W[n] ??= lireWav(path.join(dossier, n + '.wav')), V = {}, L = texte.trim().split('\n').map(l => l.split(' ')).filter(l => +l[1] >= 0), D = Math.max(...L.map(l => +l[1])) + 1, N = Math.ceil(D * hz), R = {};
	const piste = n => R[separe ? n : 'tout'] ??= new Float32Array(N);
	for (const [k, t, n, h, v] of L) if (k === 'C') { const w = wav(n), x = piste(n), i0 = Math.round(t * hz), pas = h * w.hz / hz; for (let i = 0; i * pas < w.x.length - 1 && i0 + i < N; i++) x[i0 + i] += w.x[Math.floor(i * pas)] * v } else (V[n] ??= new Map()).set(Math.round(t * 20), [+h, +v]);
	for (const [n, m] of Object.entries(V)) { const w = wav(n.split('#')[0]), y = w.x, x = piste(n); let p = 0, g = 0, h = 1; for (let i = 0; i < N; i++) { const e = m.get(Math.floor(i / hz * 20) + 1); g += ((e ? e[1] : 0) - g) * 0.0008; if (g < 1e-5) continue; if (e) h = e[0]; p = (p + h * w.hz / hz) % y.length; const a = Math.floor(p), f = p - a; x[i] += g * (y[a] * (1 - f) + y[(a + 1) % y.length] * f) } }
	return separe ? R : R.tout;
};
