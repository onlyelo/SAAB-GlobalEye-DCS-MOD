// Pose le fichier passerelle dans Saved Games\DCS\Scripts\Hooks : node outils/installer_passerelle.mjs (retirer : ajouter « retirer »)
// N'écrit et n'efface que GlobalEyePasserelle.lua ; aucun autre fichier du dossier n'est touché. Relancer DCS ensuite.
import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os';
const ici = path.join('outils', 'passerelle', 'GlobalEyePasserelle.lua'), la = path.join(os.homedir(), 'Saved Games', 'DCS', 'Scripts', 'Hooks', 'GlobalEyePasserelle.lua');
if (process.argv[2] === 'retirer') { fs.rmSync(la, { force: true }); console.log('retiré : ' + la); }
else { fs.mkdirSync(path.dirname(la), { recursive: true }); fs.copyFileSync(ici, la); console.log('posé : ' + la); }
