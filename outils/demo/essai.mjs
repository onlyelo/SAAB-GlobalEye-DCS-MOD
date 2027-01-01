// Essai de la démo dans un Chrome sans fenêtre : node outils/demo/essai.mjs <dossier des images>
import http from 'http'; import fs from 'fs'; import { ouvrir } from '../textures/chrome.mjs'; const S = process.argv[2];
const T = { html: 'text/html', js: 'text/javascript', json: 'application/json', png: 'image/png', webp: 'image/webp' };
const s = http.createServer((q, r) => { const f = 'demo_arriere' + (q.url == '/' ? '/index.html' : q.url.split('?')[0]); if (!fs.existsSync(f)) { r.writeHead(404); return r.end() } r.writeHead(200, { 'content-type': T[f.split('.').pop()] }); fs.createReadStream(f).pipe(r) }).listen(0, '127.0.0.1');
await new Promise(r => s.on('listening', r)); const nav = await ouvrir(); await nav.taille(1440, 940); await nav.cdp('Page.navigate', { url: `http://127.0.0.1:${s.address().port}/` });
const att = ms => new Promise(r => setTimeout(r, ms)); for (let k = 0; k < 60 && !await nav.js('typeof BT!="undefined"&&!!BT&&document.getElementById("charge").hidden'); k++) await att(500);
const photo = (n, w = 1440, h = 940) => nav.photo(`${S}/${n}.png`, w, h);
const b = (t, st) => nav.js(`(()=>{const G=BT.groupes;for(let k=G.length-1;k>=0;k--){if(!G[k].si.every(vrai))continue;for(const b of G[k].boutons||[])if(b.t==${JSON.stringify(t)}&&(${JSON.stringify(st || '')}==''||b.s==${JSON.stringify(st || '')})&&b.fait){const p=placeB(b),x=(p[0]+p[2])/2,y=(p[1]+p[3])/2;const d=sous(x,y);if(d!==b)return 'autre bouton: '+(d&&d.t);presser(b);return 'ok'}}return 'absent'})()`);
const etat = () => nav.js('JSON.stringify({exo,rang,page,msg:V.msg})'); export { nav, att, photo, b, etat, s };
const fin = async () => { await nav.fermer(); process.exit(0) };
const dit = async (n, v) => console.log(n, v, await etat());
await att(1500); await photo('1_accueil');
// exercice 1
await nav.js('choisir(105)'); await att(200); await dit('IFF', await b('IFF')); await att(1600); await nav.js('DIR[7]()'); await dit('HOSTILE', ''); await nav.js('choisir(101)'); await att(60); await nav.js('choisir(105)'); await att(300); await photo('2_braa'); await nav.js('document.getElementById("faire").click();SIM.vite=30'); await att(9000); await dit('intercept', ''); await photo('3_fin');
// exercice 2
await nav.js('ouvrirExo(1)'); await att(400); await nav.js('O.EMET=1;SIM.vite=10'); await att(1000); await photo('4_esm1'); await nav.js('SIM.vite=30'); await att(6000); await nav.js('SIM.vite=1'); await photo('5_esm2'); await dit('MARK', await b('MARK')); await att(200); await dit('ecoute', '');
// exercice 3
await nav.js('ouvrirExo(2);choisir(110)'); await att(500); await dit('FOLLOW', await b('CAMERA', 'FOLLOW')); await att(700); await photo('6_fenetre'); await dit('FULL', await b('FULL')); await att(600); await photo('7_camera'); for (let k = 0; k < 4; k++) await b('ZOOM', '+'); await att(400); await photo('8_navire'); await dit('LENS', await b('LENS')); await att(400); await photo('9_ir'); await nav.js('DIR[7]()'); await dit('HOST', ''); await att(200); await dit('camera', '');
// exercice 4
await nav.js('ouvrirExo(3);O.CUR={x:-280e3,z:684e3}'); await att(500); await nav.js('document.getElementById("faire").click()'); await att(1800); await photo('10_radar'); await att(9000); await photo('11_radar_fini'); await nav.js('SOLR.prochain={x:-284.9e3,z:683.8e3,t:5}'); await att(300); await photo('12_cadre'); await dit('TAKE', await b('TAKE')); await att(9000); await photo('13_piste'); await dit('MODE', await b('MODE')); await att(2500); await photo('14_eventail'); await dit('EXIT', await b('EXIT')); await att(300); await dit('sol', '');
// exercice 5
await nav.js('ouvrirExo(4)'); await att(300); await nav.js('document.getElementById("faire").click()'); await b('JAM'); await att(1500); await photo('15_missile'); await nav.js('SIM.vite=10'); for (let k = 0; k < 40 && !await nav.js('SIM.sauve||SIM.touche||0'); k++) { await att(400); await b('RELEASE') } await dit('missile', await nav.js('JSON.stringify([SIM.sauve,SIM.touche])'));
// tous les boutons, à toutes les pages
console.log(await nav.js(`(()=>{let n=0;const f=[];for(let p=1;p<6;p++)for(let g=1;g<6;g++)for(const m of [3,1,4,5,6])for(const so of p==2?[0,1]:[0])for(const ba of [0,1])for(const G of BT.groupes)for(const b of G.boutons||[]){ouvrirExo(5);poste=p==3?3:g;page=p;O.SOL=so;O.SEL=105;O.CAM=g%3;O.MENU=m;O.BAND=ba;if(g>3&&so){prendreImage(-280e3,684e3,10)}preparerListe();if(!b.fait||!G.si.every(vrai))continue;n++;try{presser(b);dessiner()}catch(e){f.push(p+' '+b.t+' '+e.message)}}ouvrirExo(5);return n+' appuis, fautes : '+f.length+' '+[...new Set(f)].slice(0,8).join(' | ')})()`));
await nav.js('ouvrirExo(5);O.MENU=1;O.ECOU=1'); await att(500); await photo('16_radio'); await nav.js('O.MENU=4;O.ACTION=13;O.BAND=1'); await att(300); await photo('17_actions');
for (const [w, h] of [[720, 1300], [390, 1300]]) { await nav.taille(w, h); await att(600); console.log(w, 'largeur de page', await nav.js('document.documentElement.scrollWidth')); await photo('mob_' + w, w, h) }
await nav.taille(1440, 940); console.log('images par seconde', await nav.js('new Promise(r=>{let n=0,t=performance.now();const f=()=>{n++;performance.now()-t<2000?requestAnimationFrame(f):r(n/2)};f()})')); await fin();
