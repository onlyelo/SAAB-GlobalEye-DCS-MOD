// Images du voile devant les yeux (Ecrans/VOILE_VUE) : node outils/voile_vue.mjs. Tout est calculé.
import fs from 'node:fs'; import { fileURLToPath } from 'node:url';
const N = 512, D = fileURLToPath(new URL('../mod/Cockpit/Textures/', import.meta.url)), lisse = x => { x = Math.max(0, Math.min(1, x)); return x * x * (3 - 2 * x) };
function tga(nom, f) {   // TGA 32 bits, haut en premier
	const t = Buffer.alloc(18 + N * N * 4); t[2] = 2; t.writeUInt16LE(N, 12); t.writeUInt16LE(N, 14); t[16] = 32; t[17] = 0x28;
	for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) { const [c, a] = f((x + .5) / N, (y + .5) / N), i = 18 + 4 * (y * N + x); t[i] = t[i + 1] = t[i + 2] = c; t[i + 3] = Math.round(255 * Math.max(0, Math.min(1, a + (Math.random() - .5) / 128))) }   // un grain très fin évite les marches dans le dégradé
	fs.writeFileSync(D + nom, t);
}
let g = 12345; const hasard = () => (g = (g * 1103515245 + 12345) % 2147483648) / 2147483648;
const grilles = [4, 8, 16].map(n => ({ n, v: Array.from({ length: n * n }, hasard) }));
const bruit = ({ n, v }, x, y) => { x *= n; y *= n; const i = Math.floor(x), j = Math.floor(y), a = lisse(x - i), b = lisse(y - j), q = (p, r) => v[((r % n) + n) % n * n + ((p % n) + n) % n]; return (q(i, j) * (1 - a) + q(i + 1, j) * a) * (1 - b) + (q(i, j + 1) * (1 - a) + q(i + 1, j + 1) * a) * b };
const rayon = (x, y) => Math.pow(Math.pow(Math.abs(2 * x - 1), 2.4) + Math.pow(Math.abs(2 * y - 1), 2.4), 1 / 2.4);
// taches : sombres (jamais claires, elles éblouiraient la nuit), moins fortes au centre du regard
tga('voile_trouble.tga', (x, y) => { const b = grilles.reduce((s, k, i) => s + bruit(k, x, y) * [.55, .3, .15][i], 0); return [14, lisse((b - .28) / .5) * .75 * (.55 + .45 * lisse(rayon(x, y) / .9))] });
tga('voile_bord.tga', (x, y) => [0, lisse((rayon(x, y) - .28) / .72)]);
console.log('voile_trouble.tga et voile_bord.tga écrits');
