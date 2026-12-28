// Fabrique la « police » de l'image radar du sol : chaque lettre est faite de deux points côte à côte, 8 nuances chacun.
// Un texte de 80 lettres dessine donc une ligne de 160 points. Même liste de lettres dans mod/Cockpit/Scripts/radar_sol.lua.
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const R = path.join(path.dirname(fileURLToPath(import.meta.url)), '../..');
const N = 512, CASE = 64, L = 32; // image de 512 points, 8 x 8 cases, dessin de 32 x 16 en bas à gauche de la case ; le reste prolonge ce dessin et le suivant, pour que les voisins ne bavent pas
const o = Buffer.alloc(18 + N * N * 4);
o[2] = 2; o.writeUInt16LE(N, 12); o.writeUInt16LE(N, 14); o[16] = 32; o[17] = 0x28; // non compressée, première ligne en haut
for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
	const X = (x + 16) % N, Y = (y + N - 24) % N; // 16 et 24 points de marge autour de chaque dessin ; DCS le lit en bas à gauche de sa case (vu en jeu le 28/12/2026)
	const k = Math.floor(Y / CASE) * 8 + Math.floor(X / CASE), n = X % CASE - 16 < L / 2 ? k >> 3 : k & 7, p = 18 + (y * N + x) * 4;
	o[p] = o[p + 1] = o[p + 2] = Math.round(255 * (n / 7) ** 1.5); o[p + 3] = Math.round(255 * (n / 7) ** 1.5); // le jeu éclaircit les nuances
}
fs.writeFileSync(path.join(R, 'mod/Cockpit/Textures/radar_sol.tga'), o);
