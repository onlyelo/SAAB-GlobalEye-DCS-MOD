// Images des écrans pour la notice : rejoue le vrai dessin du jeu (outils/ecrans/apercu_jeu.lua) et l'enregistre en PNG.
// node outils/notice_ecrans.mjs [filtre]   → docs/notice/img/ecrans/<nom>.png
import fs from 'node:fs'; import { execFileSync } from 'node:child_process'; import { ouvrir } from './textures/chrome.mjs';
import { VUES } from './notice_vues.mjs';
const LUA = 'G:/DCS World/bin/luae.exe', ET = 'efm/build/etats/', OU = 'docs/notice/img/ecrans/', TMP = 'efm/build/etats/_vue' + process.pid + '.json';
const filtre = process.argv[2], html = fs.readFileSync('visionneuse/jeu/index.html', 'utf8');
// morceaux du fond de carte montrés par cette vue
const fonds = formes => [...new Set(formes.filter(f => f.img && f.vu).map(f => f.img))].filter(n => fs.existsSync(`export/arriere/tuiles/${n}.png`)).map(n => [n, 'data:image/png;base64,' + fs.readFileSync(`export/arriere/tuiles/${n}.png`).toString('base64')]);
const nav = await ouvrir(), etats = new Set();
for (const v of VUES) {
	if (filtre && !new RegExp(filtre).test(v.nom)) continue;
	const e = v.etat || 'croisiere', src = ET + e + '.txt', plein = ET + 'n' + process.pid + '_' + e + '.txt';
	if (!etats.has(e)) { execFileSync('efm/build/banc.exe', ['etat', src, e]); fs.writeFileSync(plein, fs.readFileSync(src, 'utf8') + fs.readFileSync('outils/ecrans/nav_exemple.txt', 'utf8')); etats.add(e); }
	let f = plein; if (v.dump) { f = ET + 'n_' + v.nom + '.txt'; fs.writeFileSync(f, fs.readFileSync(plein, 'utf8') + v.dump.map(d => fs.readFileSync(d, 'utf8')).join('')); }
	execFileSync(LUA, ['outils/ecrans/apercu_jeu.lua', f, TMP, v.ecran, ...Object.entries(v.plus || {}).map(([k, x]) => k + '=' + x)]);
	const d = fs.readFileSync(TMP, 'utf8'), { l, h, formes } = JSON.parse(d), L = v.large || 1360, H = Math.round(h * L / l);
	const page = html.replace('<body style="margin:0;background:#333">', '<body style="margin:0;background:#000">').replace("margin:4px;", "").replace(/fetch\('apercu[^)]*\)+\.then\(r=>r\.json\(\)\)/, () => `Promise.all(${JSON.stringify(fonds(formes))}.map(([n,u])=>new Promise(o=>{const i=new Image();i.onload=()=>{(window.FONDS??={})[n]=i;o()};i.onerror=o;i.src=u}))).then(()=>(${d.replace(/</g, '\\u003c')}))`).replace("(q.get('w')||1360)", `(${L})`);
	await nav.page(page, L, H, false); await nav.js(`new Promise(r=>setTimeout(r,${formes.some(f => f.img && f.vu) ? 1500 : 60}))`); await nav.photo(OU + v.nom + '.png', L, H); console.log(v.nom, L, H);
}
await nav.fermer();
