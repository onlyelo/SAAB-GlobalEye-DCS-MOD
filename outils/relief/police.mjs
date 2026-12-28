// Fabrique les deux « polices » de la carte du relief : chaque lettre est un point d'une seule couleur (mod/Cockpit/Scripts/relief_carte.lua donne l'ordre des rangs).
// relief_1.tga : hauteur par rapport à l'avion ; relief_2.tga : altitude. Rang 0 vide, 1 à 3 eau, puis 5 familles de 12 nuances, ou 12 familles de 5.
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const R = path.join(path.dirname(fileURLToPath(import.meta.url)), '../..'), N = 512, CASE = 64;
const EAU = [[16, 52, 104], [22, 68, 128], [32, 86, 150]];
const FAMILLES = {
	1: [12, [[204, 40, 30], [216, 116, 24], [198, 178, 40], [52, 132, 56], [36, 66, 42]]],
	2: [5, [[84, 126, 76], [110, 146, 82], [144, 164, 92], [180, 178, 106], [198, 172, 104], [186, 146, 88], [166, 120, 74], [148, 104, 70], [140, 110, 90], [160, 142, 130], [202, 196, 192], [240, 241, 245]]],
};
for (const [m, [nb, familles]] of Object.entries(FAMILLES)) {
	const c = [[0, 0, 0, 0], ...EAU.map(q => [...q, 255])];
	for (const f of familles) for (let s = 0; s < nb; s++) { const g = 0.40 + 0.92 * s / (nb - 1); c.push([...f.map(v => g <= 1 ? v * g : v + (255 - v) * (g - 1) * 0.9), 255]); }
	if (c.length !== 64) throw new Error('64 couleurs attendues, ' + c.length);
	const o = Buffer.alloc(18 + N * N * 4); o[2] = 2; o.writeUInt16LE(N, 12); o.writeUInt16LE(N, 14); o[16] = 32; o[17] = 0x28;
	for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
		const q = c[Math.floor((y + N - 24) % N / CASE) * 8 + Math.floor((x + 24) % N / CASE)], p = 18 + (y * N + x) * 4; // 24 points de marge autour de chaque dessin de 16 ; DCS le lit en bas à gauche de sa case (vu en jeu le 28/12/2026)
		for (let i = 0; i < 3; i++) o[p + 2 - i] = Math.round(255 * (q[i] / 255) ** 2.2); // le jeu éclaircit les teintes
		o[p + 3] = q[3];
	}
	fs.writeFileSync(path.join(R, 'mod/Cockpit/Textures/relief_' + m + '.tga'), o);
	fs.writeFileSync(path.join(R, 'outils/relief/couleurs_' + m + '.json'), JSON.stringify(c.map(q => q.map(Math.round))));
}
