// Suit chaque leçon en touchant seulement ce que le tuto entoure : node outils/demo/essai_tuto.mjs <dossier> <leçons, ex. 0,1> [fichier]
import http from 'http'; import fs from 'fs'; import { ouvrir } from '../textures/chrome.mjs'; const [, , S, L, FI] = process.argv;
const T = { html: 'text/html', js: 'text/javascript', json: 'application/json', png: 'image/png', webp: 'image/webp' };
const s = http.createServer((q, r) => { const f = 'demo_arriere' + (q.url == '/' ? '/index.html' : q.url.split('?')[0]); if (!fs.existsSync(f)) { r.writeHead(404); return r.end() } r.writeHead(200, { 'content-type': T[f.split('.').pop()] }); fs.createReadStream(f).pipe(r) }).listen(0, '127.0.0.1');
await new Promise(r => s.on('listening', r)); const nav = await ouvrir(), att = ms => new Promise(r => setTimeout(r, ms)); await nav.taille(1440, 940);
await nav.cdp('Page.navigate', { url: FI ? 'file:///' + process.cwd().replace(/\\/g, '/') + '/docs/notice/GlobalEye_tuto_interactif.html' : `http://127.0.0.1:${s.address().port}/` });
for (let k = 0; k < 60 && !await nav.js('typeof BT!="undefined"&&!!BT&&document.getElementById("charge").hidden').catch(() => 0); k++) await att(300);
const photo = (n, w = 1440, h = 940) => nav.photo(`${S}/${n}.png`, w, h);
for (const k of L.split(',').map(Number)) {
  await nav.js(`ouvrirExo(${k})`); let avant = -1, n = 0; const t0 = Date.now();
  while (Date.now() - t0 < 45000) {
    await att(260); const e = JSON.parse(await nav.js('JSON.stringify({rang,n:LECONS[exo].pas.length,nom:etape()&&etape().n,z:etape()?cible():0,ok:!!(etape()&&etape().ok),f:!!(etape()&&etape().f),msg:V.msg,m:SIM.missile?versPoint(NOUS,SIM.missile.x,SIM.missile.z).d/NM:0})'));
    if (e.rang >= e.n) break; if (e.rang != avant) { avant = e.rang; n = 0; if (!e.z && e.ok && !e.f) console.log(k, e.nom, 'RIEN DE MONTRÉ'); if ([0, 1, 4, 7].includes(e.rang)) await photo(`t${k}_${e.rang}`) }
    if (!e.ok) { await nav.js('document.getElementById("suivant").click()'); continue }
    if (e.f && (n == 0 || k == 5 && !e.m)) await nav.js('document.getElementById("faire").click()'); n++;
    if (e.z && !(k == 5 && e.rang == 4 && e.m > 21) && !(k == 2 && e.f)) await nav.js(`{const x=${e.z[0] + e.z[2] / 2},y=${e.z[1] + e.z[3] / 2},b=sous(x,y);b?presser(b):b===undefined&&toucher(x,y)}`);
    if (n == 40) console.log(k, 'lent :', e.nom, e.msg)
  }
  await att(200); console.log(k, await nav.js('LECONS[exo].nom+" "+rang+"/"+LECONS[exo].pas.length+" "+$("etape").innerText.slice(0,60).replace(/\\n+/g," | ")'), Math.round((Date.now() - t0) / 1000) + ' s'); await photo(`t${k}_fin`)
}
if (L.includes('0')) { // mission finale, recherche, petits écrans
  await nav.js('ouvrirExo(6);DIR[95]();choisir(105);DIR[7]();choisir(101)'); await att(100); await nav.js('choisir(105);$("ordre").click();O.EMET=1;choisir(110);verrouiller();SIM.vite=30'); await nav.js('DIR[7]()'); for (let k = 0; k < 40 && await nav.js('EMET[0].err>5*NM'); k++) await att(300); await nav.js('V.marques.push({x:EMET[0].x,z:EMET[0].z});choisirPoste(3);SIM.vite=10'); for (let k = 0; k < 70 && !await nav.js('SIM.sauve'); k++) { await att(200); await nav.js('DIR[66]()') } await att(300); console.log('mission', await nav.js('atteints.length+"/5 "+$("etape").innerText.slice(0,50)')); await photo('t6_fin');
  await nav.js('$("cherche").value="caméra";$("cherche").oninput()'); console.log('recherche', await nav.js('$("liste").children.length')); await nav.js('$("cherche").value="";$("cherche").oninput();ouvrirExo(0)'); await photo('t_page', 1440, 2300);
  for (const [w, h] of [[720, 1300], [390, 1300]]) { await nav.taille(w, h); await att(400); console.log(w, await nav.js('document.documentElement.scrollWidth')); await photo('t_' + w, w, h) }
}
await nav.fermer(); process.exit(0);
