// Aperçu hors jeu de la carte des postes arrière, avec son fond. node outils/ecrans/apercu_carte.mjs <sortie.png> [portée] [page] [écran] [PARAM=valeur …]
import fs from 'node:fs'; import { execFileSync } from 'node:child_process'; import { ouvrir } from '../textures/chrome.mjs';
const [sortie, por = '160', pg = '1', ecran = 'ECRAN_OP_1', ...plus] = process.argv.slice(2), LUA = 'G:/DCS World/bin/luae.exe', E = sortie + '.txt', J = sortie + '.json';
console.log(execFileSync(LUA, ['outils/essai_carte_surv.lua', E, por, pg]).toString().trim());
console.log(execFileSync(LUA, ['outils/ecrans/apercu_jeu.lua', E, J, ecran, ...plus]).toString().trim());
const d = JSON.parse(fs.readFileSync(J, 'utf8')), L = 1360, H = Math.round(d.h * L / d.l);
const noms = [...new Set(d.formes.filter(f => f.img && f.vu).map(f => f.img))];
const html = fs.readFileSync('visionneuse/jeu/index.html', 'utf8').replace('<body style="margin:0;background:#333">', '<body style="margin:0;background:#000">').replace('margin:4px;', '')
	.replace(/fetch\('apercu[^)]*\)+\.then\(r=>r\.json\(\)\)/, () => `Promise.all(${JSON.stringify(noms)}.map(n=>new Promise(o=>{const i=new Image();i.onload=()=>{(window.FONDS??={})[n]=i;o()};i.onerror=o;i.src='data:image/png;base64,'+IMG[n]}))).then(()=>(${JSON.stringify(d).replace(/</g, '\\u003c')}))`)
	.replace('<script', () => `<script>const IMG=${JSON.stringify(Object.fromEntries(noms.map(n => [n, fs.readFileSync(`export/arriere/tuiles/${n}.png`).toString('base64')])))}</script><script`);
const nav = await ouvrir(); await nav.page(html, L, H, false); await nav.js('new Promise(r=>setTimeout(r,1500))'); await nav.photo(sortie, L, H); await nav.fermer(); fs.rmSync(E); fs.rmSync(J); console.log(noms.join(' '));
process.exit(0);
