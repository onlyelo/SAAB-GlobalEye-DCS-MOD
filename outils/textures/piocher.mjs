// Pioche dans les textures déjà faites, pour un autre projet, sans rien refaire ni copier deux fois. Mode d'emploi : textures/bibliotheque/METHODE.md
//   node piocher.mjs cherche <mots…>                      ce qui existe (ici et dans les nouveautés des autres projets)
//   node piocher.mjs fiche <nom>                          détail et chemins complets
//   node piocher.mjs prends <nom> --projet <dossier> --nom <NOM> [--couleur #rrggbb] [--contraste 1] [--rugosite 1] [--pixels 1024]
//   node piocher.mjs liste --projet <dossier>             ce que ce projet a déjà pris
//   node piocher.mjs declare <nom> --projet <dossier> --description "…" --metres 0.5 [--emploi "…"]    texture nouvelle, faite dans ce projet
// N'écrit que dans <projet>/textures/. Le GlobalEye reste en lecture seule.
import fs from'fs';import path from'path';import{lirePNG,ecrirePNG}from'./png.mjs';
const ICI=decodeURIComponent(new URL('../../',import.meta.url).pathname.slice(1)),fin=m=>{console.error('REFUS : '+m);process.exit(1)};
const args=process.argv.slice(2),o={},mots=[];for(let i=0;i<args.length;i++)if(args[i].startsWith('--')){const v=args[i+1];if(v===undefined||v.startsWith('--'))fin(args[i]+' attend une valeur');o[args[i].slice(2)]=v;i++}else mots.push(args[i]);
const connus=['projet','nom','couleur','contraste','rugosite','pixels','description','metres','emploi'];for(const k in o)if(!connus.includes(k))fin(`option inconnue --${k} (connues : ${connus.join(', ')})`);
const cmd=mots.shift(),C=JSON.parse(fs.readFileSync(ICI+'textures/bibliotheque/catalogue.json','utf8'));
const T=[...Object.entries(C.motifs).map(([nom,m])=>({nom,genre:'motif',statut:'libre',...m})),...Object.entries(C.matieres).map(([nom,m])=>({nom,genre:'matiere',...m})),...Object.entries(C.pieces).map(([nom,m])=>({nom,genre:'piece',statut:'libre',...m}))].map(e=>({...e,racine:ICI,projet:'GLOBALEYE-DCS'}));
// nouveautés déclarées par les autres projets, rangées à côté de celui-ci
const voisins=path.resolve(ICI,'..');for(const d of fs.readdirSync(voisins)){const f=path.join(voisins,d,'textures/nouveautes.json');if(!fs.existsSync(f))continue;try{for(const[nom,m]of Object.entries(JSON.parse(fs.readFileSync(f,'utf8'))))T.push({nom,genre:'motif',statut:'libre',...m,racine:path.join(voisins,d).replace(/\\/g,'/')+'/',projet:d})}catch(e){console.error('illisible :',f,e.message)}}
const plat=s=>s.normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase(),me=m=>m?m.map(v=>+v.toFixed(4)).join(' x ')+' m':'',texte=e=>plat([e.nom,e.famille,e.description,e.emploi,e.note,e.recette&&Object.values(e.recette).join(' ')].filter(Boolean).join(' '));
const ligne=e=>`${e.statut=='libre'?'  ':e.statut=='interdit'?'X ':'- '}${e.nom.padEnd(34)} ${e.genre.padEnd(8)}${e.projet=='GLOBALEYE-DCS'?'':'['+e.projet+'] '}${me(e.metres).padEnd(20)} ${e.raison||e.emploi||e.note||(e.recette?Object.entries(e.recette).map(([k,v])=>k+' '+v).join(', '):'')}`;
const projet=()=>{if(!o.projet)fin('il manque --projet <dossier du projet>');const p=path.resolve(o.projet);if(!fs.existsSync(p))fin('dossier introuvable : '+p);const r=path.relative(path.resolve(ICI),p);if(!r||!(r.startsWith('..')||path.isAbsolute(r)))fin('le GlobalEye est en lecture seule : donner le dossier d’un autre projet');return p.replace(/\\/g,'/')+'/'};
const trouve=n=>{if(!n)fin('il manque le nom');const L=T.filter(e=>e.nom==n);if(!L.length)fin(`« ${n} » n’existe pas. Essayer : cherche ${n.split(/[_:]/)[0]}`);return L[0]};
const nomOk=n=>/^[A-Za-z][A-Za-z0-9_]*$/.test(n||'')||fin('--nom : lettres, chiffres et _ seulement');
const garde=(f,j)=>{fs.mkdirSync(path.dirname(f),{recursive:true});fs.writeFileSync(f+'.tmp',JSON.stringify(j,null,1));fs.renameSync(f+'.tmp',f)},lis=f=>fs.existsSync(f)?JSON.parse(fs.readFileSync(f,'utf8')):{};

if(cmd=='cherche'){const q=mots.map(plat),R=T.filter(e=>q.every(m=>texte(e).includes(m))).sort((a,b)=>(a.ancien?1:0)-(b.ancien?1:0));R.slice(0,60).forEach(e=>console.log(ligne(e)));console.log(`${R.length} trouvé(s). « - » propre au GlobalEye, « X » interdit.`)}
else if(cmd=='fiche'){const{racine,...e}=trouve(mots[0]);console.log(JSON.stringify({...e,fichiers:e.fichiers.map(f=>racine+f)},null,1))}
else if(cmd=='liste'){const L=Object.entries(lis(projet()+'textures/pioche.json'));L.forEach(([n,p])=>console.log(n.padEnd(30),'<-',p.source,JSON.stringify(p.reglages),me(p.metres)));console.log(L.length,'texture(s) prise(s)')}
else if(cmd=='declare'){const P=projet(),n=mots[0];nomOk(n);if(!o.description||!(+o.metres>0))fin('declare demande --description et --metres (taille réelle couverte par l’image)');const D=['textures/motifs/','textures/finales/'].find(d=>fs.existsSync(P+d+n+'_col.png'));if(!D)fin(`${n}_col.png introuvable dans textures/motifs ou textures/finales`);
 if(T.some(e=>e.nom==n&&P!=e.racine))fin(`« ${n} » existe déjà : ${T.find(e=>e.nom==n).projet}. Prendre un autre nom, ou réutiliser celle-là`);const f=P+'textures/nouveautes.json',J=lis(f),b=lirePNG(P+D+n+'_col.png');J[n]={famille:'Nouveautés',description:o.description,emploi:o.emploi||'',metres:[+o.metres,+o.metres],pixels:[b.w,b.h],fichiers:['col','nrm','roughmet','emi'].map(s=>D+n+'_'+s+'.png').filter(q=>fs.existsSync(P+q))};garde(f,J);console.log('déclarée :',n)}
else if(cmd=='prends'){const P=projet(),e=trouve(mots[0]);nomOk(o.nom);if(e.statut!='libre')fin(`« ${e.nom} » : ${e.raison}`);if(P==e.racine)fin('cette texture est déjà dans ce projet');if(e.ancien)console.log('Attention :',e.emploi);if(/redessiner/.test(e.note||''))console.log('Attention :',e.note);
 if(o.couleur&&!/^#[0-9a-f]{6}$/i.test(o.couleur))fin('--couleur : #rrggbb');for(const k of['contraste','rugosite','pixels'])if(o[k]!==undefined&&!(+o[k]>0))fin(`--${k} : nombre positif`);if(o.contraste&&!o.couleur)fin('--contraste ne sert qu’avec --couleur');
 const reglages={...(o.couleur?{couleur:o.couleur.toLowerCase(),contraste:+(o.contraste||1)}:{}),...(o.rugosite?{rugosite:+o.rugosite}:{}),...(o.pixels?{pixels:+o.pixels}:{})},fr=P+'textures/pioche.json',J=lis(fr),source=e.projet+':'+e.nom,cle=x=>x.source+JSON.stringify(x.reglages);
 const deja=Object.entries(J).find(([n,x])=>n!=o.nom&&cle(x)==cle({source,reglages}));if(deja)fin(`déjà prise dans ce projet sous le nom « ${deja[0]} », avec les mêmes réglages : la réutiliser`);if(J[o.nom]&&cle(J[o.nom])!=cle({source,reglages}))fin(`le nom ${o.nom} sert déjà à ${J[o.nom].source} ${JSON.stringify(J[o.nom].reglages)}`);
 if(!J[o.nom]&&fs.existsSync(P+'textures/finales/'+o.nom+'_col.png'))fin(`textures/finales/${o.nom}_col.png existe déjà et ne vient pas d’ici : choisir un autre nom`);
 fs.mkdirSync(P+'textures/finales',{recursive:true});const sorties=[];let taille;
 for(const f of e.fichiers){const g=/_(col|nrm|roughmet|emi|masque)\.png$/.exec(f)[1];let i=lirePNG(e.racine+f);
  if(e.uv){const x0=Math.round(e.uv[0]*i.w),x1=Math.round(e.uv[2]*i.w),y0=Math.round((1-e.uv[3])*i.h),y1=Math.round((1-e.uv[1])*i.h),w=x1-x0,h=y1-y0,d=new Uint8Array(w*h*i.n);for(let y=0;y<h;y++)d.set(i.d.subarray(((y0+y)*i.w+x0)*i.n,((y0+y)*i.w+x1)*i.n),y*w*i.n);i={w,h,n:i.n,d}}
  while(o.pixels&&Math.max(i.w,i.h)>=2*o.pixels&&i.w>1&&i.h>1)i=moitie(i,g);
  if(g=='col'&&o.couleur)teinte(i,o.couleur,+(o.contraste||1));if(g=='roughmet'&&o.rugosite)for(let k=1;k<i.d.length;k+=i.n)i.d[k]=Math.min(250,Math.max(12,i.d[k]*o.rugosite));
  const s=`textures/finales/${o.nom}_${g}.png`;ecrirePNG(P+s,i.w,i.h,i.n,i.d);sorties.push(s);if(g=='col')taille=[i.w,i.h]}
 J[o.nom]={source,reglages,metres:e.metres,pixels:taille,fichiers:sorties,pris_le:new Date().toISOString().slice(0,10)};garde(fr,J);console.log(`${o.nom} : ${sorties.length} image(s), ${(taille||[]).join(' x ')} px, couvre ${me(e.metres)||'une taille à choisir'} -> ${P}textures/finales/`)}
else console.log(fs.readFileSync(new URL(import.meta.url),'utf8').split('\n').slice(0,8).map(l=>l.slice(3)).join('\n'));

// couleur voulue en moyenne (sRGB) ; le motif ne donne que le grain. Même calcul que poste.mjs. La transparence est gardée.
function teinte(i,c,k){const h=[1,3,5].map(q=>parseInt(c.slice(q,q+2),16)),d=i.d,n=i.n;let m=0,p=0;for(let q=0;q<d.length;q+=n){const a=n==4?d[q+3]:255;m+=(d[q]+d[q+1]+d[q+2])/3*a;p+=a}m=m/p||1;for(let q=0;q<d.length;q+=n){const r=Math.min(1.6,Math.max(.4,1+((d[q]+d[q+1]+d[q+2])/3/m-1)*k));for(let j=0;j<3;j++)d[q+j]=Math.min(255,Math.round(h[j]*r))}}
// moitié de taille : couleur moyennée en lumière, normales remises à longueur 1
function moitie(i,g){const W=i.w>>1,H=i.h>>1,n=i.n,d=new Uint8Array(W*H*n),s=i.d;for(let y=0;y<H;y++)for(let x=0;x<W;x++){const a=(y*2*i.w+x*2)*n,L=[a,a+n,a+i.w*n,a+i.w*n+n],q=(y*W+x)*n;if(g=='nrm'){const v=[0,1,2].map(k=>L.reduce((t,b)=>t+s[b+k]-127.5,0)),l=127.5/(Math.hypot(...v)||1);for(let k=0;k<3;k++)d[q+k]=Math.round(v[k]*l+127.5);if(n==4)d[q+3]=255}else for(let k=0;k<n;k++){const lu=(g=='col'||g=='emi')&&k<3;d[q+k]=lu?Math.round(255*(L.reduce((t,b)=>t+(s[b+k]/255)**2.2,0)/4)**(1/2.2)):Math.round(L.reduce((t,b)=>t+s[b+k],0)/4)}}return{w:W,h:H,n,d}}
