// Extrait à écouter hors du jeu : mélange une partition de outils/essai_bruits.lua ou de outils/sons/regimes.lua. node outils/sons/ecouter.mjs <partition> <sortie.wav> [dossier des sons] [gain] [secondes]
// Suppose que DCS applique hauteur et volume tels quels ; sans le bruit de réacteur que DCS ajoute lui-même chez le pilote.
import fs from 'node:fs'; import { melanger, ecrireWav } from './base.mjs';
const [, , P, S, E = 'mod/Sounds/Effects/GlobalEye_FR', G = 1, D] = process.argv, x = melanger(fs.readFileSync(P, 'utf8'), E).map(v => v * G).slice(0, D ? D * 44100 : undefined);
ecrireWav(S, x); console.log(S, (x.length / 44100).toFixed(0) + ' s, crête', x.reduce((c, v) => Math.max(c, Math.abs(v)), 0).toFixed(2));
