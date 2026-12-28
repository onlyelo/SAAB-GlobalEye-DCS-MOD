// Chiffres à segments des fenêtres du pilote auto (SPD, HDG, ALT, V/S) : nos propres tracés, penchés comme sur les images de référence.
//   node outils/vth/police_afficheur.mjs   -> mod/Cockpit/Textures/police_afficheur.dds + mod/Cockpit/Scripts/Ecrans/police_afficheur.lua
// Même méthode que police.mjs : chaque taille réduite est redessinée, le trait garde au moins 1,4 point.
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const R = path.join(path.dirname(fileURLToPath(import.meta.url)), '../..');
export const U = 64, LARGE = 36; // unités par case ; une lettre avance de 36
const N = 1024, CASES = 8, l = 24, h = 44, E = 5.6, PENTE = 0.1, JEU = 0.7, MX = 3.8, MY = (U - h) / 2;
const x0 = E / 2, x1 = l - E / 2, y0 = E / 2, y1 = h - E / 2, m = h / 2, c = l / 2;
const T = { a: [x0, y0, x1, y0], b: [x1, y0, x1, m], c: [x1, m, x1, y1], d: [x0, y1, x1, y1], e: [x0, m, x0, y1], f: [x0, y0, x0, m], g: [x0, m, x1, m], '|': [c, m - 9, c, m + 9], t: [c, y0, c, y1], h: [x0, y0, c, m], j: [x1, y0, c, m], v: [x0, m, c, y1], w: [x1, m, c, y1], '/': [x1, y0, x0, y1], '.': [c - 2, y1, c + 2, y1] };
const G = { 0: 'abcdef', 1: 'bc', 2: 'abged', 3: 'abgcd', 4: 'fgbc', 5: 'afgcd', 6: 'afgedc', 7: 'abc', 8: 'abcdefg', 9: 'abcdfg', ' ': '', '-': 'g', '+': 'g|', '.': '.', S: 'afgcd', P: 'abefg', D: 'abcdef', H: 'bcefg', G: 'afedc', A: 'abcefg', L: 'fed', T: 'at', V: 'fbvw', '/': '/', M: 'fbcehj', C: 'afed' };
// un segment = barre à bouts en pointe : [x, y, dx, dy, demi-longueur] puis six sommets
const barre = ([a, b, p, q]) => { const L = Math.hypot(p - a, q - b), u = [(p - a) / L, (q - b) / L]; return { o: [(a + p) / 2, (b + q) / 2], u, k: L / 2 - JEU + (L < 10 ? E / 2 : 0) }; };
const formes = Object.fromEntries(Object.entries(G).map(([k, s]) => [k, [...s].map(x => barre(T[x]))]));
if (true) for (const k of 'D') formes[k] = [[x0, y0, x1 - 5, y0], [x1 - 5, y0, x1, y0 + 7], [x1, y0 + 7, x1, y1 - 7], [x1, y1 - 7, x1 - 5, y1], [x1 - 5, y1, x0, y1], [x0, y0, x0, y1]].map(barre);
const poly = ({ o, u, k }) => { const e = E / 2, v = [-u[1], u[0]]; return [[-k, 0], [-k + e, -e], [k - e, -e], [k, 0], [k - e, e], [-k + e, e]].map(([a, b]) => { const x = o[0] + u[0] * a + v[0] * b, y = o[1] + u[1] * a + v[1] * b; return [+(MX + x + (h - y) * PENTE).toFixed(2), +(MY + y).toFixed(2)]; }); };
const lettres = Object.keys(formes);
function image(n) {
	const o = Buffer.alloc(n * n * 4, 255), cote = n / CASES, e = cote / U;
	for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) {
		const F = formes[lettres[Math.floor(y / cote) * CASES + Math.floor(x / cote)]] ?? [], Y = (y + .5) % Math.max(cote, 1) / e - MY, X = (x + .5) % Math.max(cote, 1) / e - MX - (h - Y) * PENTE;
		let d = 1e9; for (const { o: [a, b], u, k } of F) { const p = X - a, q = Y - b, s = Math.abs(p * u[0] + q * u[1]), t = Math.abs(p * u[1] - q * u[0]); d = Math.min(d, Math.max(t - E / 2, (s + t - k) / Math.SQRT2)); }
		o[(y * n + x) * 4 + 3] = cote < 4 ? 0 : Math.round(255 * Math.max(0, Math.min(1, Math.max(0, .7 - E / 2 * e) - d * e + .5)));
	}
	return o;
}
const tailles = []; for (let n = N; n >= 1; n >>= 1) tailles.push(image(n));
const t = Buffer.alloc(128); t.write('DDS ', 0, 'latin1');
[[4, 124], [8, 0x2100f], [12, N], [16, N], [20, N * 4], [28, tailles.length], [76, 32], [80, 0x41], [88, 32], [92, 0xff0000], [96, 0xff00], [100, 0xff], [104, 0xff000000], [108, 0x401008]].forEach(([p, v]) => t.writeUInt32LE(v >>> 0, p));
fs.writeFileSync(path.join(R, 'mod/Cockpit/Textures/police_afficheur.dds'), Buffer.concat([t, ...tailles]));
const traces = lettres.filter(k => k !== ' ').map(k => `[${k.charCodeAt(0)}] = {${formes[k].map(f => '{' + poly(f).map(p => `{${p}}`).join(', ') + '}').join(', ')}}`);
fs.writeFileSync(path.join(R, 'mod/Cockpit/Scripts/Ecrans/police_afficheur.lua'), `-- Fichier fabriqué par outils/vth/police_afficheur.mjs : ne pas modifier à la main.
-- Une case = ${U} unités (chiffre haut de ${h}, avance de ${LARGE}). traces : les mêmes lettres en polygones, pour les noms fixes et les images de la notice.
local chars = {}
for k, c in ipairs({${lettres.map(k => k.charCodeAt(0)).join(', ')}}) do chars[k] = {c, ${LARGE}, ${U}} end
return {police = {texture = LockOn_Options.script_path.."../Textures/police_afficheur.dds", size = {${CASES}, ${CASES}}, resolution = {${U * CASES}, ${U * CASES}}, default = {${LARGE}, ${U}}, chars = chars},
	unites = ${U}, avance = ${LARGE}, haut = ${h}, traces = {
	${traces.join(',\n\t')}}}
`);
console.log(`${lettres.length} signes, ${tailles.length} tailles`);
