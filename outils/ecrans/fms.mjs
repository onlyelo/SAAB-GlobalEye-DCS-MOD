// Images de la page FLIGHT PLAN dans tous ses états : node outils/ecrans/fms.mjs [filtre]   → rendus/fms/<état>.png
// Les états viennent du vrai programme : "G:/DCS World/bin/luae.exe" outils/essai_fms.lua images
import fs from 'node:fs'; import { execFileSync } from 'node:child_process'; import { ouvrir } from '../textures/chrome.mjs';
const ET = 'efm/build/etats/', TMP = ET + '_fms' + process.pid + '.json', OU = 'rendus/fms/', ECRAN = 'ECRAN_4', base = ET + '_fms' + process.pid + '.txt';
fs.mkdirSync(OU, { recursive: true });
execFileSync('efm/build/banc.exe', ['etat', base, 'croisiere']);
const html = fs.readFileSync('visionneuse/jeu/index.html', 'utf8'), nav = await ouvrir(), W = 1360;
for (const f of fs.readdirSync(ET).filter(f => /^fms_.*\.txt$/.test(f) && (!process.argv[2] || f.includes(process.argv[2])))) {
	const plein = ET + '_' + f;
	fs.writeFileSync(plein, fs.readFileSync(base, 'utf8') + fs.readFileSync('outils/ecrans/nav_exemple.txt', 'utf8') + fs.readFileSync(ET + f, 'utf8'));
	execFileSync('G:/DCS World/bin/luae.exe', ['outils/ecrans/apercu_jeu.lua', plein, TMP, ECRAN]);
	const d = fs.readFileSync(TMP, 'utf8'), t = JSON.parse(d), H = Math.round(t.h * W / t.l);
	const page = html.replace('margin:4px;', '').replace(/fetch\('apercu[^)]*\)+\.then\(r=>r\.json\(\)\)/, `Promise.resolve(${d.replace(/</g, '\\u003c')})`);
	await nav.page(page, W, H, false); await nav.js('new Promise(r=>setTimeout(r,60))'); await nav.photo(OU + f.slice(4, -4) + '.png', W, H); console.log(f, W, H);
	fs.unlinkSync(plein);
}
for (const f of [TMP, base]) fs.unlinkSync(f);
await nav.fermer();
