// Copie le mod dans DCS (Saved Games). Ne touche qu'au dossier GlobalEye_FR, créé par ce script.
import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os';
import { lister } from './liste_mod.mjs';
const D = path.join(os.homedir(), 'Saved Games/DCS/Mods/aircraft/GlobalEye_FR'), marque = path.join(D, 'installe_par_le_projet.txt');
if (fs.existsSync(D) && !fs.existsSync(marque)) throw new Error('Dossier déjà présent et pas créé par ce projet : ' + D);
fs.mkdirSync(D, { recursive: true }); fs.writeFileSync(marque, 'Dossier copié depuis D:/DEVELOPPEMENT/GLOBALEYE-DCS/mod par outils/installer_mod.mjs\n');
let n = 0, o = 0;
const copier = (a, b) => { const s = fs.statSync(a); fs.mkdirSync(path.dirname(b), { recursive: true }); if (fs.existsSync(b)) { const t = fs.statSync(b); if (t.size === s.size && t.mtimeMs >= s.mtimeMs) return; } fs.copyFileSync(a, b); n++; o += s.size; };
for (const [r, a] of lister()) copier(a, path.join(D, r));
console.log(`${n} fichier(s) copié(s), ${(o / 1e6).toFixed(0)} Mo -> ${D}`);
