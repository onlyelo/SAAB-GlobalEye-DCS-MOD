// Ce qui part chez un joueur : [chemin dans le mod, chemin source]. Sert à l'installation ici (installer_mod.mjs) et aux paquets de l'installeur (publier_version.mjs).
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
export const R = path.join(path.dirname(fileURLToPath(import.meta.url)), '..'), M = path.join(R, 'mod');
export function lister() {
	const L = [], dossier = (r, f = () => true) => { for (const e of fs.readdirSync(path.join(M, r), { withFileTypes: true })) { const p = path.join(r, e.name); if (e.isDirectory()) dossier(p, f); else if (f(e.name)) L.push([p, path.join(M, p)]); } };
	for (const f of ['entry.lua', 'GlobalEye_FR.lua', 'lumieres.lua', 'Views.lua', 'comm.lua', 'Suspension.lua', 'LICENCE.txt']) L.push([f, path.join(M, f)]);
	for (const d of ['Shapes', 'Sounds', 'Liveries', 'Input', 'InputArriere', 'Cockpit', 'VOIP_Radios', 'SRS', 'Skins']) dossier(d, f => !/^contours_/.test(f));   // contours_* : sources des fonds de carte, le jeu ne les lit pas
	 dossier('bin', f => f.endsWith('.dll'));
	const util = new Set(['textures_utilisees.txt', 'textures_cockpit.txt'].flatMap(f => fs.readFileSync(path.join(M, f), 'utf8').split(/\r?\n/)).map(x => x + '.dds'));
	dossier('Textures', f => util.has(f)); return L;
}
// Le fichier posé dans Scripts\Hooks réunit plusieurs sources, chacune isolée : la passerelle (unités, touches), le partage entre joueurs, l'IFF et la tête.
export const passerelle = () => ['GlobalEyePasserelle.lua', 'GlobalEyePartage.lua', 'GlobalEyeIFF.lua', 'GlobalEyeTete.lua', 'GlobalEyeZones.lua'].map(f => 'do\n' + fs.readFileSync(path.join(R, 'outils', 'passerelle', f), 'utf8').replace(/^\uFEFF/, '') + '\nend\n').join('');
