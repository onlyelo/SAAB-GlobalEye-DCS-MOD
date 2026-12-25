// Page à consulter (iPad compris) : export/catalogue/ = index.html, donnees.json, mini.json (vignettes), ecran-N.json (grandes images d'un écran, chargées à la demande). Lancer après rendre.mjs.
import fs from'fs';import path from'path';import{fileURLToPath}from'url';import{SYSTEMES,ETAPES}from'./systemes.mjs';
const R=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../..'),P=R+'/export/catalogue/',S=R+'/export/pages/';fs.rmSync(P,{recursive:true,force:true});fs.mkdirSync(P,{recursive:true});const uri=f=>'data:image/webp;base64,'+fs.readFileSync(f).toString('base64'),mini={},grand={};
const L=JSON.parse(fs.readFileSync(S+'pages.json','utf8')).map(p=>{const id=p.id.replace(/_/g,'-');mini[id]=uri(S+'mini/'+p.id+'.webp');(grand[p.ecran]??={})[id]=uri(S+p.id+'.webp');return{id,ecran:p.ecran,fam:p.fam,titre:p.titre,acces:p.acces,w:p.w,h:p.h,formes:p.formes,sys:SYSTEMES.flatMap(g=>g.l).filter(s=>s[2].split(' ').some(a=>a&&p.cles.some(c=>c.split('.')[0]==a))).map(s=>s[0])}});
fs.writeFileSync(P+'mini.json',JSON.stringify(mini,null,0).replace(/","/g,'",\n"'));Object.values(grand).forEach((g,i)=>fs.writeFileSync(P+'ecran-'+(i+1)+'.json',JSON.stringify(g).replace(/","/g,'",\n"')));
const sy=SYSTEMES.map(g=>({g:g.g,l:g.l.map(([n,dev,,role,comment,e])=>({n,dev:!!dev,role,comment,e:ETAPES[e]}))}));
fs.writeFileSync(P+'donnees.json','{"pages":[\n'+L.map(p=>JSON.stringify(p)).join(',\n')+'\n],\n"systemes":[\n'+sy.map(p=>JSON.stringify(p)).join(',\n')+'\n]}');
const n=sy.flatMap(g=>g.l).length;
fs.writeFileSync(P+'index.html',`<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Écrans du GlobalEye</title>
<meta name="claude:search" content="Catalogue des ${L.length} pages d'écran du GlobalEye pour DCS : pilotes, consoles, viseur et tablettes. On choisit un écran, on touche ses onglets pour changer de page, puis on lit la liste des ${n} systèmes de l'avion. Grand écran d'avion sur fond bleu pétrole, puis vignettes et tableau sur fond blanc.">
<style>
:root{color-scheme:light dark;--bg:light-dark(#fff,#0c1a1e);--ink:light-dark(#12252b,#e6eff1);--doux:light-dark(#4c636b,#9db3ba);--trait:light-dark(#cbd8dc,#29424a);--champ:#0f4c5c;--vif:light-dark(#c8401a,#ff8a5e)}
:root[data-theme=light]{color-scheme:light}:root[data-theme=dark]{color-scheme:dark}
*{box-sizing:border-box;min-width:0}
body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.5 "Segoe UI",system-ui,-apple-system,sans-serif;overflow-x:clip}
.band{padding:clamp(20px,3vw,44px) max(4vw,16px)}.band>*{max-width:1240px;margin-inline:auto}
#haut{background:var(--champ);color:#fff}
h1{font-size:clamp(28px,4vw,42px);line-height:1.1;margin:0 auto 6px}h2{font-size:clamp(22px,2.6vw,30px);line-height:1.15;margin:0 auto 14px}h3{font-size:17px;margin:26px auto 10px}
p{margin:0 auto 14px;max-width:1240px}
button{font:inherit;color:inherit;cursor:pointer}button:focus-visible{outline:3px solid #ffd23f;outline-offset:2px}
.rang{display:flex;gap:8px;overflow-x:auto;padding:4px 0 8px;scrollbar-width:thin}.rang button{flex:none;min-height:44px;padding:0 14px;border:1px solid #6fa3b0;border-radius:6px;background:none;color:#fff;font-size:15px}.rang button[aria-pressed=true]{background:#fff;color:#0f4c5c;border-color:#fff;font-weight:700}
#cadre{position:relative;background:#1a1d1f;border-radius:14px;padding:clamp(8px,1.6vw,20px);width:fit-content;max-width:100%;margin:8px auto 12px;box-shadow:inset 0 0 0 2px #3a4043}
#vue{position:relative}#vue img{display:block;width:100%;height:100%}#vue button{position:absolute;background:none;border:0;padding:0}
#pied{display:flex;gap:12px;align-items:center;justify-content:space-between}#pied button{min-width:48px;min-height:48px;border:1px solid #6fa3b0;border-radius:6px;background:none;color:#fff;font-size:22px}#nom{text-align:center}#nom b{display:block;font-size:19px}#nom span{font-size:14px;color:#cfe4e9}
.grille{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:14px}.grille button{border:0;background:none;padding:0;text-align:start;font-size:14px;line-height:1.3}.grille span{display:flex;aspect-ratio:4/3;background:#0a0f12;border-radius:6px;overflow:hidden;margin-bottom:6px}.grille img{width:100%;height:100%;object-fit:contain}.grille small{display:block;color:var(--doux);font-size:13px}
table{border-collapse:collapse;width:100%;font-size:15px}td,th{padding:9px 14px 9px 0;border-bottom:1px solid var(--trait);text-align:start;vertical-align:top}th{font-size:14px;color:var(--doux);font-weight:400}td:first-child{font-weight:700}.neuf{color:var(--vif);font-weight:700}
@media(max-width:760px){.stack thead{display:none}.stack tr{display:grid;padding-block:10px;border-bottom:1px solid var(--trait)}.stack td{display:flow-root;border:0;padding:3px 0 3px 7em}.stack td:first-child{padding-left:0;font-size:17px}.stack td:not(:first-child)::before{content:attr(data-l);float:left;width:6.5em;margin-left:-7em;color:var(--doux);font-weight:400}.grille{grid-template-columns:repeat(2,minmax(0,1fr))}}
</style></head><body>
<header class="band" id="haut"><h1>Écrans du GlobalEye</h1><p>${L.length} pages, ${n} systèmes. Contenu fictif, à valider. Choisissez un écran, puis touchez ses onglets.</p>
<nav class="rang" id="ecrans" aria-label="Écran"></nav><div id="cadre"><div id="vue"><p id="attente">Chargement des pages…</p></div></div>
<div id="pied"><button id="avant" aria-label="Page précédente">‹</button><div id="nom" aria-live="polite"></div><button id="apres" aria-label="Page suivante">›</button></div>
<nav class="rang" id="familles" aria-label="Famille de pages"></nav><nav class="rang" id="pages" aria-label="Page"></nav></header>
<main><section class="band"><h2>Toutes les pages</h2><div id="toutes"></div></section>
<section class="band"><h2>Les ${n} systèmes</h2><p>« Boutons reliés » : le système reçoit déjà ses commandes, son calcul reste à écrire. Rien n’a encore été essayé dans DCS.</p><div id="systemes"></div></section></main>
<script>{
const $=i=>document.getElementById(i),el=(t,o={},...c)=>{const e=Object.assign(document.createElement(t),o);e.append(...c);return e};
const lire=f=>fetch(f).then(r=>{if(!r.ok)throw Error(r.status);return r.json()});
Promise.all([lire('donnees.json'),lire('mini.json')]).then(([{pages,systemes},mini])=>{const grand={};
 const ecrans=[...new Set(pages.map(p=>p.ecran))];let ici;
 const bouton=(t,on,f)=>{const b=el('button',{textContent:t,onclick:f});b.setAttribute('aria-pressed',on);return b};
 const rang=(id,l)=>{const r=$(id);r.hidden=l.length<2;r.replaceChildren(...l);const b=r.querySelector('[aria-pressed=true]');if(b)r.scrollLeft=b.offsetLeft-r.offsetLeft-40};
 const zone=(p,x,y,w,h)=>{const b=el('button',{onclick:()=>va(p)});b.setAttribute('aria-label',p.titre);Object.assign(b.style,{left:x+'%',top:y+'%',width:w+'%',height:h+'%'});return b};
 function va(p,memo=true){ici=p;const m=pages.filter(q=>q.ecran===p.ecran),fam=[...new Set(m.map(q=>q.fam))],f=m.filter(q=>q.fam===p.fam);
  const v=$('vue'),im=el('img',{src:mini[p.id],alt:p.ecran+' : '+p.titre,width:p.w,height:p.h});
  v.style.aspectRatio=p.w+'/'+p.h;v.style.width='min(100%,'+(p.w<700?p.w*1.15:1100)+'px,calc(74vh*'+p.w/p.h+'))';if(p.w<700)v.style.width='min(100%,'+p.w+'px)';$('cadre').style.width=p.w<700?'fit-content':'100%';$('cadre').style.maxWidth=p.w<700?'100%':'min(100%,calc(74vh*'+p.w/p.h+' + 40px))';v.style.width=p.w<700?'min('+p.w+'px,80vw)':'100%';
  im.dataset.id=p.id;(grand[p.ecran]??=lire('ecran-'+(ecrans.indexOf(p.ecran)+1)+'.json').catch(()=>{delete grand[p.ecran];$('nom').lastChild.textContent='Image réduite : la grande ne se charge pas.'})).then(g=>{if(g&&ici===p){im.src=g[p.id];im.dataset.grand=1}});
  const z=[];
  if(p.ecran==='Écran central bas'){fam.forEach((n,i)=>z.push(zone(m.find(q=>q.fam===n),i*13.82,0,13.8,5.4)));f.forEach((q,i)=>z.push(zone(q,i*100/f.length,94.6,100/f.length,5.4)))}
  if(p.ecran==='Consoles')f.forEach((q,i)=>z.push(zone(q,i*100/f.length,95,100/f.length,5)));
  if(p.ecran==='Tablettes')m.forEach((q,i)=>z.push(zone(q,i*12.5,92,12.5,8)));
  v.replaceChildren(im,...z);
  $('nom').replaceChildren(el('b',{textContent:p.titre}),el('span',{textContent:p.acces}));
  rang('ecrans',ecrans.map(n=>bouton(n,n===p.ecran,()=>va(pages.find(q=>q.ecran===n)))));
  rang('familles',fam.map(n=>bouton(n,n===p.fam,()=>va(m.find(q=>q.fam===n)))));
  rang('pages',f.map(q=>bouton(q.titre,q===p,()=>va(q))));
  if(memo)history.replaceState(null,'','#'+p.id)}
 const pas=d=>va(pages[(pages.indexOf(ici)+d+pages.length)%pages.length]);
 $('avant').onclick=()=>pas(-1);$('apres').onclick=()=>pas(1);addEventListener('keydown',e=>{if(e.key==='ArrowLeft')pas(-1);if(e.key==='ArrowRight')pas(1)});
 const lien=()=>{const p=pages.find(q=>'#'+q.id===location.hash);if(p)va(p,false);return p};addEventListener('hashchange',lien);
 if(!lien())va(pages.find(q=>q.ecran==='Écran central bas'),false);
 for(const n of ecrans)$('toutes').append(el('h3',{textContent:n}),el('div',{className:'grille'},...pages.filter(p=>p.ecran===n).map(p=>el('button',{onclick:()=>{va(p);$('haut').scrollIntoView()}},el('span',{},el('img',{src:mini[p.id],alt:''})),p.titre,el('small',{textContent:p.fam===p.titre||p.fam==='Pages'?p.acces:p.fam})))));
 for(const g of systemes){const c=['Système','Rôle','Dans DCS','Chantier','État'],t=el('table',{className:'stack'},el('thead',{},el('tr',{},...c.map(x=>el('th',{textContent:x})))),el('tbody',{},...g.l.map(s=>el('tr',{},...[s.n,s.role,s.comment,s.e,s.dev?'Boutons reliés':'À ajouter'].map((x,i)=>{const d=el('td',{textContent:x});d.dataset.l=c[i];if(i===4&&!s.dev)d.className='neuf';return d})))));$('systemes').append(el('h3',{textContent:g.g}),t)}
}).catch(e=>{$('attente').textContent='Les pages ne se chargent pas ('+e.message+'). Rechargez la page.'})}
</script></body></html>`);
const t=fs.readdirSync(P,{recursive:true}).filter(f=>/\./.test(f)).map(f=>fs.statSync(P+f).size);console.log(L.length,'pages,',n,'systemes,',t.length,'fichiers,',(t.reduce((a,b)=>a+b)/1e6).toFixed(1)+' Mo');
