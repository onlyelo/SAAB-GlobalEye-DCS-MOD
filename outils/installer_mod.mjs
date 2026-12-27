// Copie le mod dans DCS (Saved Games). Ne touche qu'au dossier GlobalEye_FR, créé par ce script.
import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os'; import { fileURLToPath } from 'node:url';
const M = path.join(path.dirname(fileURLToPath(import.meta.url)), '../mod');
const D = path.join(os.homedir(), 'Saved Games/DCS/Mods/aircraft/GlobalEye_FR'), marque = path.join(D, 'installe_par_le_projet.txt');
if (fs.existsSync(D) && !fs.existsSync(marque)) throw new Error('Dossier déjà présent et pas créé par ce projet : ' + D);
fs.mkdirSync(D, { recursive: true }); fs.writeFileSync(marque, 'Dossier copié depuis D:/DEVELOPPEMENT/GLOBALEYE-DCS/mod par outils/installer_mod.mjs\n');
let n = 0, o = 0;
const copier = (a, b) => { const s = fs.statSync(a); fs.mkdirSync(path.dirname(b), { recursive: true }); if (fs.existsSync(b)) { const t = fs.statSync(b); if (t.size === s.size && t.mtimeMs >= s.mtimeMs) return; } fs.copyFileSync(a, b); n++; o += s.size; };
const dossier = (r, f = () => true) => { for (const e of fs.readdirSync(path.join(M, r), { withFileTypes: true })) { const p = path.join(r, e.name); if (e.isDirectory()) dossier(p, f); else if (f(e.name)) copier(path.join(M, p), path.join(D, p)); } };
for (const f of ['entry.lua', 'GlobalEye_FR.lua', 'lumieres.lua', 'Views.lua', 'comm.lua', 'Suspension.lua']) copier(path.join(M, f), path.join(D, f));
dossier('Shapes'); dossier('Sounds'); dossier('Liveries'); dossier('Input'); dossier('InputArriere'); dossier('Cockpit'); dossier('VOIP_Radios'); dossier('SRS'); dossier('bin', f => f.endsWith('.dll'));
const util = new Set(['textures_utilisees.txt', 'textures_cockpit.txt'].flatMap(f => fs.readFileSync(path.join(M, f), 'utf8').split(/\r?\n/)).map(x => x + '.dds'));
dossier('Textures', f => util.has(f));
console.log(`${n} fichier(s) copié(s), ${(o / 1e6).toFixed(0)} Mo -> ${D}`);
