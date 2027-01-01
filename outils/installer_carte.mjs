// Copie dans DCS la carte des postes arrière, le radar du sol et la caméra, et rien d'autre. Refuse si DCS tourne. Garde les fichiers remplacés dans export/sauvegarde_installee_carte.
// Laissés tels quels dans DCS : Systems/corps.lua, globaleye_noel.dds.
import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os'; import { execSync } from 'node:child_process';
const D = path.join(os.homedir(), 'Saved Games/DCS/Mods/aircraft/GlobalEye_FR'), S = 'export/sauvegarde_installee_carte';
if (/DCS\.exe/i.test(execSync('tasklist /FI "IMAGENAME eq DCS.exe"').toString())) { console.log('DCS est ouvert : rien copié.'); process.exit(1); }
const C = 'Cockpit/Scripts/', L = [...['boutons_operateur', 'briques', 'operateur', 'reglages_operateur', 'carte_surv', 'silhouette'].map(n => C + 'Ecrans/' + n + '.lua'),
	...['boule', 'capteurs_tourelle', 'carte_surv', 'carte_sites', 'ecran_clic', 'operateurs', 'touches', 'mission', 'radar_sol'].map(n => C + 'Systems/' + n + '.lua'), C + 'camera_boule.lua', C + 'radar_sol.lua', C + 'reseau_liste.lua',
	...['Caucasus', 'Syria', 'PersianGulf', 'Afghanistan'].map(n => C + 'cartes/fond_' + n + '.lua'), 'Input/commandes_globaleye.lua', 'bin/GlobalEyeCamera.dll',
	...fs.readdirSync('mod/Cockpit/Textures/fond').map(n => 'Cockpit/Textures/fond/' + n)];
let n = 0;
for (const f of L) {
	const a = path.join('mod', f), b = path.join(D, f), x = fs.readFileSync(a);
	if (fs.existsSync(b)) { if (fs.readFileSync(b).equals(x)) continue; const g = path.join(S, f); if (!fs.existsSync(g)) { fs.mkdirSync(path.dirname(g), { recursive: true }); fs.copyFileSync(b, g); } }
	fs.mkdirSync(path.dirname(b), { recursive: true }); fs.writeFileSync(b, x); n++;
}
console.log(n + ' fichier(s) copié(s)');
