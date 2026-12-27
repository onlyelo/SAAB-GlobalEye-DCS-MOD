// Police de la VTH : nos propres lettres, tracées au trait (aucune image du jeu), fond totalement transparent.
//   node outils/vth/police.mjs   -> mod/Cockpit/Textures/police_vth2.dds + mod/Cockpit/Scripts/Ecrans/police_vth.lua
// Chaque taille réduite de l'image est redessinée, pas rétrécie : le trait garde au moins 1,4 point, 6 et 8 restent lisibles de loin.
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const R = path.join(path.dirname(fileURLToPath(import.meta.url)), '../..');
const TAILLE = 1024, CASES = 8, U = 64; // image, cases par côté, unités par case (l'échelle déclarée au jeu, mesurée avec la police du radar du sol)
// Le jeu cale la boîte d'une lettre à gauche et en BAS de sa case : une boîte moins haute que la case coupe le haut des lettres (vu en jeu). Boîte de toute la hauteur, dessin de 22 x 38 au milieu.
const BOITE = [31, U], MARGE_X = 4.5, MARGE_Y = (U - 38) / 2, TRAIT = 5; 
// M, L droites ; Q courbe (point de tirage, point d'arrivée). x 0..22, y 0..38 vers le bas.
const O = 'M 7 0 L 15 0 Q 22 0 22 7 L 22 31 Q 22 38 15 38 L 7 38 Q 0 38 0 31 L 0 7 Q 0 0 7 0';
const L = {
	' ': '', 0: O, 1: 'M 4 7 L 12 0 L 12 38', 2: 'M 0 7 Q 0 0 7 0 L 15 0 Q 22 0 22 7 L 22 11 Q 22 15 18 19 L 0 38 L 22 38',
	3: 'M 0 6 Q 1 0 8 0 L 14 0 Q 21 0 21 7 L 21 11 Q 21 18 14 18 L 8 18 M 14 18 Q 22 18 22 25 L 22 31 Q 22 38 15 38 L 7 38 Q 0 38 0 31',
	4: 'M 16 38 L 16 0 L 0 26 L 22 26', 5: 'M 21 0 L 2 0 L 1 17 L 14 15 Q 22 15 22 23 L 22 30 Q 22 38 14 38 L 7 38 Q 0 38 0 31',
	6: 'M 18 0 Q 0 6 0 24 L 0 30 Q 0 38 8 38 L 14 38 Q 22 38 22 30 L 22 25 Q 22 17 14 17 L 8 17 Q 1 17 0 25', 7: 'M 0 0 L 22 0 L 8 38',
	8: 'M 8 18 Q 1 18 1 11 L 1 7 Q 1 0 8 0 L 14 0 Q 21 0 21 7 L 21 11 Q 21 18 14 18 L 8 18 Q 0 18 0 26 L 0 30 Q 0 38 8 38 L 14 38 Q 22 38 22 30 L 22 26 Q 22 18 14 18',
	9: 'M 4 38 Q 22 32 22 14 L 22 8 Q 22 0 14 0 L 8 0 Q 0 0 0 8 L 0 13 Q 0 21 8 21 L 14 21 Q 21 21 22 13',
	A: 'M 0 38 L 11 0 L 22 38 M 4 25 L 18 25', B: 'M 0 18 L 14 18 Q 21 18 21 11 L 21 7 Q 21 0 14 0 L 0 0 L 0 38 L 14 38 Q 22 38 22 30 L 22 26 Q 22 18 14 18',
	C: 'M 22 7 Q 22 0 15 0 L 7 0 Q 0 0 0 7 L 0 31 Q 0 38 7 38 L 15 38 Q 22 38 22 31', D: 'M 0 0 L 12 0 Q 22 0 22 10 L 22 28 Q 22 38 12 38 L 0 38 L 0 0',
	E: 'M 21 0 L 0 0 L 0 38 L 21 38 M 0 18 L 17 18', F: 'M 21 0 L 0 0 L 0 38 M 0 18 L 17 18', G: 'M 22 7 Q 22 0 15 0 L 7 0 Q 0 0 0 7 L 0 31 Q 0 38 7 38 L 15 38 Q 22 38 22 31 L 22 21 L 13 21',
	H: 'M 0 0 L 0 38 M 22 0 L 22 38 M 0 18 L 22 18', I: 'M 5 0 L 17 0 M 11 0 L 11 38 M 5 38 L 17 38', J: 'M 20 0 L 20 30 Q 20 38 12 38 L 8 38 Q 0 38 0 30', K: 'M 0 0 L 0 38 M 22 0 L 0 23 M 8 15 L 22 38',
	L: 'M 0 0 L 0 38 L 21 38', M: 'M 0 38 L 0 0 L 11 20 L 22 0 L 22 38', N: 'M 0 38 L 0 0 L 22 38 L 22 0', O, P: 'M 0 38 L 0 0 L 14 0 Q 22 0 22 8 L 22 12 Q 22 20 14 20 L 0 20',
	Q: O + ' M 13 27 L 22 38', R: 'M 0 38 L 0 0 L 14 0 Q 22 0 22 8 L 22 11 Q 22 19 14 19 L 0 19 M 11 19 L 22 38',
	S: 'M 22 7 Q 22 0 15 0 L 7 0 Q 0 0 0 7 L 0 10 Q 0 16 7 18 L 15 20 Q 22 22 22 28 L 22 31 Q 22 38 15 38 L 7 38 Q 0 38 0 31',
	T: 'M 0 0 L 22 0 M 11 0 L 11 38', U: 'M 0 0 L 0 30 Q 0 38 8 38 L 14 38 Q 22 38 22 30 L 22 0', V: 'M 0 0 L 11 38 L 22 0', W: 'M 0 0 L 4 38 L 11 15 L 18 38 L 22 0', X: 'M 0 0 L 22 38 M 22 0 L 0 38', Y: 'M 0 0 L 11 18 L 22 0 M 11 18 L 11 38', Z: 'M 0 0 L 22 0 L 0 38 L 22 38',
	'.': 'M 10.5 36.5 L 11.5 36.5 M 10.5 38 L 11.5 38', ',': 'M 12 36 L 9 42', ':': 'M 11 11 L 11 13 M 11 29 L 11 31', '-': 'M 3 19 L 19 19', '+': 'M 2 19 L 20 19 M 11 10 L 11 28', '/': 'M 1 38 L 21 0',
	'%': 'M 1 38 L 21 0 M 4 3 L 4 7 M 18 31 L 18 35', '(': 'M 14 -1 Q 6 9 6 19 Q 6 29 14 39', ')': 'M 8 -1 Q 16 9 16 19 Q 16 29 8 39', '<': 'M 19 7 L 3 19 L 19 31', '>': 'M 3 7 L 19 19 L 3 31', '=': 'M 3 13 L 19 13 M 3 25 L 19 25',
	'*': 'M 11 9 L 11 29 M 3 14 L 19 24 M 19 14 L 3 24', "'": 'M 11 0 L 11 8', _: 'M 0 38 L 22 38', a: 'M 3 16 Q 5 12 10 12 L 13 12 Q 20 12 20 19 L 20 38 M 20 23 L 8 23 Q 1 23 1 30 Q 1 38 8 38 L 11 38 Q 17 38 20 33', h: 'M 1 0 L 1 38 M 1 21 Q 3 12 11 12 Q 20 12 20 20 L 20 38',
};
const lettres = Object.keys(L);
if (lettres.length > CASES * CASES) throw new Error('trop de lettres');
function segments(d) {
	const m = d.split(' ').filter(Boolean), s = []; let x = 0, y = 0;
	for (let i = 0; i < m.length;) {
		const c = m[i++], n = () => +m[i++];
		if (c === 'M') { x = n(); y = n(); } else if (c === 'L') { const a = n(), b = n(); s.push([x, y, a, b]); x = a; y = b; } else if (c === 'Q') {
			const p = n(), q = n(), a = n(), b = n(), X = x, Y = y;
			for (let k = 1; k <= 12; k++) { const t = k / 12, u = 1 - t, e = u * u * X + 2 * u * t * p + t * t * a, f = u * u * Y + 2 * u * t * q + t * t * b; s.push([x, y, e, f]); x = e; y = f; }
		} else throw new Error(`tracé : ${c}`);
	}
	return s;
}
const S = lettres.map(c => segments(L[c]));
function image(N) { // une taille de l'image : opacité = part du point couverte par le trait
	const o = Buffer.alloc(N * N * 4, 255), cote = N / CASES, e = cote / U, r = Math.max(TRAIT / 2 * e, 0.7);
	for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
		const k = Math.floor(y / cote) * CASES + Math.floor(x / cote), X = (x + 0.5) % Math.max(cote, 1) / e - MARGE_X, Y = (y + 0.5) % Math.max(cote, 1) / e - MARGE_Y;
		let d = 1e9;
		for (const [a, b, c, f] of S[k] ?? []) { const u = c - a, v = f - b, t = Math.max(0, Math.min(1, ((X - a) * u + (Y - b) * v) / (u * u + v * v))); d = Math.min(d, Math.hypot(X - a - t * u, Y - b - t * v)); }
		o[(y * N + x) * 4 + 3] = cote < 4 ? 0 : Math.round(255 * Math.max(0, Math.min(1, r - d * e + 0.5)));
	}
	return o;
}
const tailles = []; for (let n = TAILLE; n >= 1; n >>= 1) tailles.push(image(n));
const t = Buffer.alloc(128); t.write('DDS ', 0, 'latin1');
[[4, 124], [8, 0x2100f], [12, TAILLE], [16, TAILLE], [20, TAILLE * 4], [28, tailles.length], [76, 32], [80, 0x41], [88, 32], [92, 0xff0000], [96, 0xff00], [100, 0xff], [104, 0xff000000], [108, 0x401008]].forEach(([p, v]) => t.writeUInt32LE(v >>> 0, p));
fs.writeFileSync(path.join(R, 'mod/Cockpit/Textures/police_vth2.dds'), Buffer.concat([t, ...tailles]));
fs.writeFileSync(path.join(R, 'mod/Cockpit/Scripts/Ecrans/police_vth.lua'), `-- Fichier fabriqué par outils/vth/police.mjs : ne pas modifier à la main.
-- resolution et size sont l'échelle des lettres (${U} unités par case), pas la taille de l'image (${TAILLE} points) : plus de finesse sans changer la taille à l'écran.
local chars = {}
for k, c in ipairs({${lettres.map(c => c.charCodeAt(0)).join(', ')}}) do chars[k] = {c, ${BOITE.join(', ')}} end
return {texture = LockOn_Options.script_path.."../Textures/police_vth2.dds", size = {${CASES}, ${CASES}}, resolution = {${U * CASES}, ${U * CASES}}, default = {${BOITE.join(', ')}}, chars = chars}
`);
console.log(`${lettres.length} lettres, ${tailles.length} tailles`);
