// Fabrique docs/notice/GlobalEye_notice.pdf : node outils/notice_pdf.mjs [vues] ; docs/notice/GlobalEye_tuto_arriere.pdf : node outils/notice_pdf.mjs tuto [vues] (textes : outils/tuto_arriere.mjs)
// Textes : outils/notice_avant.mjs (pilotes) et outils/notice_arriere.mjs (postes arrière). Images : docs/notice/img, allégées dans efm/build/notice.
// Chaque page est composée à la main ; le script dit celles qui débordent. « vues » : enregistre aussi chaque page en image (efm/build/notice/page_NN.png).
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync } from 'node:child_process'; import { pathToFileURL } from 'node:url';
import { ouvrir } from './textures/chrome.mjs';
import { avant } from './notice_avant.mjs'; import { arriere } from './notice_arriere.mjs'; import { tuto } from './tuto_arriere.mjs';
const TUTO = process.argv.includes('tuto'), VUES = process.argv.includes('vues'), NOM = TUTO ? 'tuto' : 'notice';
const T = path.resolve('efm/build/notice'), IMG = path.resolve('docs/notice/img'); fs.mkdirSync(T, { recursive: true });
const DATE = '1er janvier 2027, version 0.5.0';

// ---- mise en forme : [[touche]], `texte d'écran`, **gras**
const f = s => String(s).replace(/\[\[(.+?)\]\]/g, '<kbd>$1</kbd>').replace(/`(.+?)`/g, '<code>$1</code>').replace(/\*\*(.+?)\*\*/g, '<b>$1</b>');
const images = new Set(), pages = [];
const legere = n => n.replace(/[\/.]/g, '_') + '.jpg';
const src = n => { images.add(n); return legere(n); };
let chap = '', num = 0;
const O = {
	p: s => `<p>${f(s)}</p>`,
	h: s => `<h3>${f(s)}</h3>`,
	i: (n, l = '', larg = 100) => `<figure style="width:${larg}%"><img src="${src(n)}">${l ? `<figcaption>${f(l)}</figcaption>` : ''}</figure>`,
	// photo recadrée à une hauteur donnée (mm)
	r: (n, h, l = '', pos = 'center') => `<figure><div class="cadre" style="height:${h}mm"><img src="${src(n)}" style="object-position:${pos}"></div>${l ? `<figcaption>${f(l)}</figcaption>` : ''}</figure>`,
	g: (n, l, esp = 4) => `<div class="grille" style="grid-template-columns:${typeof n === 'string' ? n : `repeat(${n},1fr)`};gap:${esp}mm">${l.map(x => `<div>${x}</div>`).join('')}</div>`,
	t: (tete, l, larg = []) => `<table>${larg.length ? `<colgroup>${larg.map(x => `<col style="width:${x}%">`).join('')}</colgroup>` : ''}${tete ? `<tr>${tete.map(x => `<th>${f(x)}</th>`).join('')}</tr>` : ''}${l.map(r => `<tr>${r.map(x => `<td>${f(x)}</td>`).join('')}</tr>`).join('')}</table>`,
	s: (l, d = 1) => `<ol style="counter-reset:n ${d - 1}">${l.map(x => `<li>${f(x)}</li>`).join('')}</ol>`,
	l: l => `<ul>${l.map(x => `<li>${f(x)}</li>`).join('')}</ul>`,
	n: s => `<div class="note">${f(s)}</div>`,
	w: s => `<div class="note att">${f(s)}</div>`,
	page: (titre, ...c) => pages.push({ titre, c: c.join('\n'), ch: chap, no: num }),
	chapitre: (titre, photo, intro) => { num++; chap = titre; pages.push({ titre, ch: titre, no: num, tete: true, photo: src(photo), intro: f(intro) }); },
};
if (TUTO) tuto(O); else { avant(O); arriere(O); }
const couverture = src('vues/v05_decollage.jpg');

// ---- images : JPEG, 1150 points de large au plus (planches et photos : 1600)
const liste = [...images].map(n => {
	const d = path.join(T, legere(n)), s = path.join(IMG, n);
	return fs.existsSync(d) && fs.statSync(d).mtimeMs > fs.statSync(s).mtimeMs ? null : [s, d, /^(poste|jeu|vues)\//.test(n) ? 1600 : 1150];
}).filter(Boolean);
if (liste.length) execFileSync('py', ['-c', `import sys,json
from PIL import Image
for s,d,l in json.load(sys.stdin):
    im=Image.open(s).convert('RGB')
    if im.width>l: im=im.resize((l,round(im.height*l/im.width)),Image.LANCZOS)
    im.save(d,quality=80,optimize=True,subsampling=0)`], { input: JSON.stringify(liste) });

// ---- sommaire
const som = [];
pages.forEach((p, i) => { p.n = i + 3; if (p.tete) som.push({ ...p, l: [] }); else som.at(-1).l.push(p); });
const sommaire = som.map(c => `<div class="sc"><a href="#p${c.n}"><b><i>${c.no}</i>${c.titre}</b><span>${c.n}</span></a>${c.l.map(p => `<a href="#p${p.n}">${p.titre}<span>${p.n}</span></a>`).join('')}</div>`).join('');
const pied = (n, ch) => `<footer><span>SAAB GlobalEye</span><span>${ch}</span><b>${n}</b></footer>`;
const corps = `<section class="page couv"><img src="${couverture}"><div class="voile"></div><div class="tc"><small>Mod pour DCS World</small><h1>GlobalEye<br>France</h1><p>${TUTO ? 'Tuto de la place arrière : contrôle aérien, ELINT, caméra, radar du sol' : 'Notice complète : démarrage, vol, navigation, alertes et pannes, postes arrière'}</p><em>Version d’essai du ${DATE}</em></div></section>
<section class="page" id="p2"><header><small>SAAB GlobalEye</small><h2>Sommaire</h2></header><main><div class="som">${sommaire}</div></main>${pied(2, 'Sommaire')}</section>
${pages.map(p => p.tete ? `<section class="page chap" id="p${p.n}"><img src="${p.photo}"><div class="voile"></div><div class="tc"><small>Partie ${p.no}</small><h1>${p.titre}</h1><p>${p.intro}</p></div></section>`
	: `<section class="page" id="p${p.n}"><header><small>${p.no}. ${p.ch}</small><h2>${p.titre}</h2></header><main>${p.c}</main>${pied(p.n, p.ch)}</section>`).join('\n')}`;
const css = `@page{size:210mm 297mm;margin:0}*{box-sizing:border-box}html,body{margin:0;background:#fff;-webkit-print-color-adjust:exact;print-color-adjust:exact}
body{font:9.7pt/1.42 "Segoe UI",sans-serif;color:#1d2023}
.page{position:relative;width:210mm;height:297mm;overflow:hidden;break-after:page;padding:13mm 15mm 0}
header{border-bottom:.6mm solid #f28c1e;padding-bottom:2mm;margin-bottom:4mm}header small{font:600 8.5pt Bahnschrift;color:#8a5a1c}h2{font:600 21pt/1.1 Bahnschrift;margin:.5mm 0 0}
main{height:239mm}main>*:first-child{margin-top:0}
h3{font:600 12.5pt/1.2 Bahnschrift;margin:4mm 0 1.6mm;color:#14171a}p{margin:0 0 2.4mm}
footer{position:absolute;left:15mm;right:15mm;bottom:8mm;display:flex;gap:4mm;font:8pt Bahnschrift;color:#6b7075;border-top:.2mm solid #cfd3d6;padding-top:1.6mm}footer span:nth-child(2){flex:1;text-align:right}footer b{color:#1d2023;min-width:7mm;text-align:right}
figure{margin:0 auto 2.6mm}figure img{display:block;width:100%;border-radius:1mm;background:#000}figcaption{font-size:8.5pt;line-height:1.32;color:#4a4f54;margin-top:1.1mm}.cadre{overflow:hidden;border-radius:1mm}.cadre img{height:100%;object-fit:cover}
.grille{display:grid;margin-bottom:2mm;align-items:start}.grille>div>*:first-child{margin-top:0}
table{border-collapse:collapse;width:100%;margin:0 0 3mm;font-size:9pt;line-height:1.34}th{font:600 9pt Bahnschrift;text-align:left;background:#22262a;color:#fff;padding:1.2mm 2mm}td{padding:1.15mm 2mm;border-bottom:.2mm solid #d5d9dc;vertical-align:top}tr:nth-child(odd) td{background:#f6f7f8}
ol{list-style:none;margin:0 0 3mm;padding:0}ol li{counter-increment:n;position:relative;padding:0 0 0 7.5mm;margin-bottom:1.7mm;min-height:5.4mm}ol li:before{content:counter(n);position:absolute;left:0;top:.1mm;width:5.2mm;height:5.2mm;border-radius:50%;background:#f28c1e;color:#14171a;font:600 8.6pt/5.2mm Bahnschrift;text-align:center}
ul{margin:0 0 3mm;padding-left:4.5mm}ul li{margin-bottom:1.1mm}ul li::marker{color:#f28c1e}
kbd{font:600 8.6pt Bahnschrift;background:#fff;border:.25mm solid #8b9197;border-bottom-width:.55mm;border-radius:.9mm;padding:0 1.2mm;white-space:nowrap}
code{font:600 8.7pt Bahnschrift;background:#1b2126;color:#8fe3ff;border-radius:.7mm;padding:.1mm 1.1mm;white-space:nowrap}
.note{background:#eef1f3;border-radius:1.2mm;padding:2.2mm 3mm;margin:0 0 3mm}.note.att{background:#fdebd3}
.couv,.chap{padding:0;background:#0d0f11;color:#fff}.couv>img,.chap>img{position:absolute;width:100%;height:100%;object-fit:cover}.chap>img{height:62%}.voile{position:absolute;inset:0;background:linear-gradient(#0d0f1100 25%,#0d0f11f2 72%)}.chap .voile{background:linear-gradient(#0d0f1100 25%,#0d0f11 61%)}
.tc{position:absolute;left:18mm;right:24mm;bottom:28mm}.tc h1{font:600 54pt/1 Bahnschrift;margin:2mm 0 6mm}.chap .tc{bottom:auto;top:188mm}.chap .tc h1{font-size:36pt;margin:1mm 0 5mm}.tc small{font:600 13pt Bahnschrift;color:#f9a54a}.tc p{font-size:14pt;line-height:1.4;max-width:150mm}.chap .tc p{font-size:12pt}.tc em{font-style:normal;color:#c3c8cc}
.som{columns:2;column-gap:10mm}.sc{break-inside:avoid;margin-bottom:4.4mm}.sc a{display:flex;justify-content:space-between;gap:3mm;color:inherit;text-decoration:none;padding:.55mm 0;border-bottom:.2mm solid #e2e5e7;font-size:9.3pt}.sc b{font:600 12pt Bahnschrift}.sc i{font-style:normal;color:#d9730a;margin-right:2mm}.sc span{color:#6b7075}`;
fs.writeFileSync(path.join(T, NOM + '.html'), `<!doctype html><html lang="fr"><meta charset="utf-8"><title>SAAB GlobalEye : ${TUTO ? 'tuto de la place arrière' : 'notice complète'}</title><style>${css}</style><body>${corps}</body></html>`);

// ---- mesure, PDF, images des pages
const c = await ouvrir(); await c.taille(794, 1123);
await c.cdp('Page.navigate', { url: pathToFileURL(path.join(T, NOM + '.html')).href });
for (let k = 0; k < 150; k++) { await new Promise(r => setTimeout(r, 100)); if (await c.js('document.readyState=="complete"&&document.fonts.status=="loaded"&&document.images.length>5')) break; }
const mesure = JSON.parse(await c.js(`JSON.stringify([...document.querySelectorAll('main')].map(m=>{const b=m.getBoundingClientRect();let h=0,l=0;for(const e of m.querySelectorAll('*')){if(e.closest('.cadre')&&!e.matches('.cadre'))continue;const r=e.getBoundingClientRect();h=Math.max(h,r.bottom-b.top);l=Math.max(l,r.right-b.right)}return[m.parentNode.id,Math.round((h-b.height)/3.78),Math.round(l/3.78)]}))`));
for (const [id, h, l] of mesure) if (h > 0 || l > 0) console.log(`DEBORDE ${id} : ${h} mm en bas, ${l} mm à droite`); else if (h < -45) console.log(`${id} : ${-h} mm de vide`);
console.log(await c.js(`[...document.images].filter(i=>!i.naturalWidth).map(i=>i.src).join(' ')||'images : toutes présentes'`));
const r = await c.cdp('Page.printToPDF', { printBackground: true, preferCSSPageSize: true, generateDocumentOutline: true, generateTaggedPDF: true });
let S = path.resolve(TUTO ? 'docs/notice/GlobalEye_tuto_arriere.pdf' : 'docs/notice/GlobalEye_notice.pdf'); try { fs.writeFileSync(S, Buffer.from(r.data, 'base64')); } catch (e) { if (e.code !== 'EBUSY') throw e; S = S.replace('.pdf', '_nouvelle.pdf'); fs.writeFileSync(S, Buffer.from(r.data, 'base64')); console.log('ancien PDF ouvert ailleurs : écrit sous un autre nom'); }
console.log(S, (fs.statSync(S).size / 1048576).toFixed(1), 'Mio,', pages.length + 2, 'pages');
if (VUES) for (let k = 0; k < pages.length + 2; k++) {
	const q = await c.cdp('Page.captureScreenshot', { format: 'png', captureBeyondViewport: true, clip: { x: 0, y: k * 1122.52, width: 793.7, height: 1122.52, scale: 1.5 } });
	fs.writeFileSync(path.join(T, `${TUTO ? 'tuto' : 'page'}_${String(k + 1).padStart(2, '0')}.png`), Buffer.from(q.data, 'base64'));
}
await c.fermer();
