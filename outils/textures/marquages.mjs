// Decalcomanies a fond transparent + masque de camouflage pixelise. node outils/textures/marquages.mjs
import fs from'fs';import{RACINE}from'./glb.mjs';import{ouvrir}from'./chrome.mjs';import{lirePNG,ecrirePNG}from'./png.mjs';import{fbm,alea,lim}from'./bruit.mjs';
const D=RACINE+'textures/marquages/';const nav=await ouvrir();const R='#a3201c',N='#1d2023',B='#e6e6e0',J='#d2a21c',BL='#1c3166',RG='#c3202b',W='#e9e9e4',GR='#4b5257';
const t=(s,x,y,h,c=N,o={})=>{const f=h/.7;return`<text x="${x}" y="${y+h/2}" fill="${c}" text-anchor="${o.a||'middle'}" style="font-size:${f}px;font-weight:${o.p||600};font-stretch:${o.s||87}%;letter-spacing:${o.l||0}px"${o.w?` textLength="${o.w}" lengthAdjust="spacingAndGlyphs"`:''}>${s}</text>`};
const lignes=(L,h,c,cx=512,cy=128,o={})=>L.map((s,i)=>{const n=s.length*h*.80,m=o.max||960;return t(s,cx,cy+(i-(L.length-1)/2)*h*1.45,h,c,{...o,...(n>m?{s:75}:{}),...(s.length*h*.70>m?{w:m}:{})})}).join('');
const cadre=(c,l=8,m=14)=>`<rect x="${m}" y="${m}" width="${1024-2*m}" height="${256-2*m}" rx="10" fill="none" stroke="${c}" stroke-width="${l}"/>`;const fl=(x,y,l,c,a=0)=>`<g transform="translate(${x} ${y}) rotate(${a})"><path d="M${-l/2} -14H${l/2-46}V-42L${l/2} 0L${l/2-46} 42V14H${-l/2}Z" fill="${c}"/></g>`;
const verin=(x,y,c)=>`<g transform="translate(${x} ${y})" fill="${c}"><path d="M0 -84L52 -20H20V40H-20V-20H-52Z"/><rect x="-60" y="54" width="120" height="22"/></g>`;const terre=(x,y,c)=>`<g transform="translate(${x} ${y})" fill="${c}"><rect x="-7" y="-80" width="14" height="70"/><rect x="-62" y="-12" width="124" height="13"/><rect x="-40" y="16" width="80" height="13"/><rect x="-18" y="44" width="36" height="13"/></g>`;
const trefle=(x,y,r,c)=>{const q=[];for(const a of[30,150,270]){const p=(k,d)=>`${x+r*k*Math.cos((a+d)*Math.PI/180)} ${y+r*k*Math.sin((a+d)*Math.PI/180)}`;q.push(`<path d="M${p(.28,-30)}L${p(1,-30)}A${r} ${r} 0 0 1 ${p(1,30)}L${p(.28,30)}Z" fill="${c}"/>`)}return q.join('')+`<circle cx="${x}" cy="${y}" r="${r*.17}" fill="${c}"/>`};
const ondes=(x,y,c)=>`<g transform="translate(${x} ${y})" fill="none" stroke="${c}" stroke-width="13"><circle r="13" fill="${c}"/>${[38,66,94].map(r=>`<path d="M${r*.7} ${-r*.7}A${r} ${r} 0 0 1 ${r*.7} ${r*.7}M${-r*.7} ${-r*.7}A${r} ${r} 0 0 0 ${-r*.7} ${r*.7}"/>`).join('')}</g>`;
// largeur = largeur reelle conseillee en m pour la case entiere (rapport 4:1)
const P=[
['sortie_secours',.60,cadre(R)+lignes(['SORTIE DE SECOURS','EMERGENCY EXIT'],62,R)],
['pousser_ouvrir',.40,lignes(['POUSSER ICI','POUR OUVRIR'],54,R,610)+fl(170,128,250,R)],
['decoupe_secours',.55,lignes(['DECOUPER ICI EN CAS D\u2019URGENCE','CUT HERE IN EMERGENCY'],50,R)],
['tirer_tourner',.36,lignes(['TIRER PUIS TOURNER'],50,R,600)+`<path d="M60 170A92 92 0 0 1 225 96" fill="none" stroke="${R}" stroke-width="24"/><path d="M196 52L272 124L176 142Z" fill="${R}"/>`],
['ne_pas_marcher',.36,lignes(['NE PAS MARCHER'],84,N,512,128,{l:4})],
['ne_pas_marcher_ici_bord',.45,lignes(['NE PAS MARCHER','AU-DELA DE CETTE LIGNE'],58,N)],
['prise_statique',.30,lignes(['PRISE STATIQUE','NE PAS OBSTRUER'],60,R)],
['sonde_chaude',.26,lignes(['ATTENTION CHAUD','NE PAS TOUCHER'],62,R)],
['point_levage',.34,verin(120,128,N)+lignes(['POINT DE LEVAGE','VERIN'],58,N,610,128,{max:740})],
['carburant_pression',.40,lignes(['REMPLISSAGE CARBURANT','SOUS PRESSION','F-34 / F-35  -  3,5 BAR MAXI'],46,R)],
['carburant_gravite',.30,lignes(['CARBURANT','F-34 / F-35'],70,R)],
['oxygene',.26,`<rect x="14" y="20" width="996" height="216" rx="12" fill="#3f7a4a"/>`+lignes(['OXYGENE','NI HUILE NI GRAISSE'],60,W)],
['prise_parc_ac',.32,lignes(['PRISE DE PARC','115 / 200 V   400 HZ'],62,N)],
['prise_parc_dc',.26,lignes(['PRISE DE PARC','28 V CONTINU'],62,N)],
['mise_terre',.22,terre(120,138,N)+lignes(['MISE A LA TERRE'],64,N,600,128,{max:740})],
['huile_moteur',.24,lignes(['HUILE MOTEUR','VERIFIER NIVEAU'],62,N)],
['danger_apu',.60,cadre(R)+lignes(['DANGER','ECHAPPEMENT TURBINE AUXILIAIRE'],54,R,512,128,{max:890})],
['danger_aspiration',.55,cadre(R)+lignes(['DANGER','ASPIRATION REACTEUR'],62,R)],
['danger_souffle',.55,cadre(R)+lignes(['DANGER','SOUFFLE REACTEUR'],62,R)],
['danger_radar',.55,cadre(R)+ondes(140,128,R)+lignes(['DANGER RAYONNEMENT','NE PAS APPROCHER EN EMISSION'],44,R,630,128,{max:690})],
['radome_peinture',.36,lignes(['RADOME','NE PAS PEINDRE NI PERCER'],54,N)],
['remorquage',.36,lignes(['LIMITE DE REMORQUAGE','DEBRANCHER AVANT TRACTAGE'],50,R)],
['pression_pneus',.22,lignes(['VERIFIER PRESSION','DES PNEUS A FROID'],62,N)],
['extincteur_decharge',.26,`<circle cx="128" cy="128" r="84" fill="${R}"/><circle cx="128" cy="128" r="96" fill="none" stroke="${N}" stroke-width="8"/>`+lignes(['DECHARGE','EXTINCTEUR'],60,N,620,128,{max:740})],
['broche_train',.26,`<rect x="0" y="10" width="1024" height="236" rx="10" fill="${R}"/>`+lignes(['BROCHE DE SECURITE','OTER AVANT LE VOL'],60,W)],
['gouverne_mobile',.32,lignes(['ATTENTION','GOUVERNE MOBILE'],64,R)],
['optique',.26,lignes(['OPTIQUE FRAGILE','NE PAS TOUCHER'],62,N)],
['interphone',.20,lignes(['INTERPHONE SOL'],78,N)],
['eau_potable',.22,lignes(['EAU POTABLE','40 L'],70,'#1f3f7d')],
['vidange',.18,lignes(['PURGE'],96,N)],
['acces_apu',.30,lignes(['ACCES TURBINE','AUXILIAIRE'],66,N)],
['acces_avionique',.30,lignes(['ACCES BAIE','AVIONIQUE'],66,N)]];
const page=(s,w,h)=>`<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" style="display:block;font-family:Bahnschrift,'Arial Narrow',sans-serif">${s}</svg>`;
// legere usure : bords manges et pale par endroits ; couleur etendue sous la transparence
const user=(im,s,f)=>{const n=fbm(im.w,im.h,im.w>>4,im.h>>4,3,s),g=fbm(im.w,im.h,8,8,4,s+3);const o=im.d;for(let i=0;i<n.length;i++){if(o[i*4+3]){o[i*4+3]=Math.round(o[i*4+3]*lim(1-Math.max(0,n[i]*.9+g[i]*.5-1.15)*f)*(.95+.05*lim(1+g[i]*.3)))}}};
const etendre=im=>{const{w,h,d}=im;const v=new Uint8Array(w*h);let F=[];for(let i=0;i<w*h;i++)if(d[i*4+3]>200)v[i]=1;for(let i=0;i<w*h;i++)if(v[i])F.push(i);for(let p=0;p<10;p++){const S=[];for(const i of F){const x=i%w,y=i/w|0;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1]]){const X=x+a,Y=y+b;if(X<0||Y<0||X>=w||Y>=h)continue;const j=Y*w+X;if(!v[j]){v[j]=1;d[j*4]=d[i*4];d[j*4+1]=d[i*4+1];d[j*4+2]=d[i*4+2];S.push(j)}}}F=S}};
const J0={cases:{}};async function faire(nom,w,h,svg,usure=1){await nav.page(page(svg,w,h),w,h);let im=lirePNG(await nav.photo(null,w,h));if(im.n==3){const d=new Uint8Array(w*h*4);for(let i=0;i<w*h;i++){for(let k=0;k<3;k++)d[i*4+k]=im.d[i*3+k];d[i*4+3]=255}im={w,h,n:4,d}}etendre(im);user(im,nom.length*31,usure);ecrirePNG(D+nom+'_col.png',w,h,4,im.d)}
await faire('petits_marquages',4096,2048,P.map(([k,l,s],i)=>{const x=(i%4)*1024,y=(i>>2)*256;J0.cases[k]={fichier:'petits_marquages_col.png',uv:[x/4096,1-(y+256)/2048,(x+1024)/4096,1-y/2048],taille:[l,l/4]};return`<svg x="${x}" y="${y}" width="1024" height="256">${s}</svg>`}).join(''));
const seul=async(k,w,h,taille,svg,u)=>{J0.cases[k]={fichier:k+'_col.png',uv:[0,0,1,1],taille};await faire(k,w,h,svg,u)};
const coc=(l)=>`${l?`<circle cx="512" cy="512" r="506" fill="${J}"/>`:''}<circle cx="512" cy="512" r="${l?484:506}" fill="${RG}"/><circle cx="512" cy="512" r="${l?323:337}" fill="${W}"/><circle cx="512" cy="512" r="${l?161:169}" fill="${BL}"/>`;
await seul('cocarde',1024,1024,[.90,.90],coc(0));await seul('cocarde_lisere',1024,1024,[.90,.90],coc(1));
await seul('cocarde_basse_visibilite',1024,1024,[.60,.60],`<circle cx="512" cy="512" r="500" fill="${GR}"/><circle cx="512" cy="512" r="335" fill="#8d9498"/><circle cx="512" cy="512" r="168" fill="#3b4247"/>`);
const dr=(a,c)=>`<rect width="342" height="683" fill="${a}"/><rect x="341" width="342" height="683" fill="${W}"/><rect x="682" width="342" height="683" fill="${c}"/>`;const etir=s=>`<svg width="1024" height="1024" viewBox="0 0 1024 683" preserveAspectRatio="none">${s}</svg>`;
await seul('drapeau_gauche',1024,1024,[.90,.60],etir(dr(BL,RG)));await seul('drapeau_droit',1024,1024,[.90,.60],etir(dr(RG,BL)));
await seul('titre_armee',4096,256,[5.6,.35],t('ARM\u00c9E DE L\u2019AIR ET DE L\u2019ESPACE',2048,128,150,GR,{p:600,s:100,w:3980}));
await seul('titre_republique',4096,256,[4.2,.2625],t('R\u00c9PUBLIQUE FRAN\u00c7AISE',2048,128,150,GR,{p:600,s:100,w:3980}));
await seul('code_derive',1024,256,[1.60,.40],t('36-GA',512,128,190,GR,{p:700,s:100}));await seul('numero_serie',1024,256,[.80,.20],t('GE 01',512,128,170,GR,{p:600,s:100}));
await seul('chiffre_train',256,256,[.16,.16],t('GA',128,128,130,N,{p:700,s:87}));
await seul('coin_decoupe',256,256,[.12,.12],`<path d="M16 240V16H240V60H60V240Z" fill="${R}"/>`);
await seul('fleche_secours',512,128,[.40,.10],`<path d="M10 44H360V6L502 64L360 122V84H10Z" fill="${R}"/>`);
await seul('ligne_rouge_danger',1024,64,[1.024,.064],Array.from({length:1},()=>`<rect y="14" width="1024" height="36" fill="${R}"/>`).join(''),.7);
await seul('ligne_marche',1024,64,[1.024,.064],Array.from({length:8},(_,i)=>`<rect x="${i*128+16}" y="22" width="96" height="20" fill="${N}"/>`).join(''),1.2);
await seul('anneau_statique',256,256,[.17,.17],`<circle cx="128" cy="128" r="112" fill="none" stroke="${R}" stroke-width="13"/>`);
await seul('pastille_terre',256,256,[.08,.08],`<circle cx="128" cy="128" r="118" fill="${W}"/><circle cx="128" cy="128" r="112" fill="none" stroke="${N}" stroke-width="10"/><g transform="translate(128 136) scale(.95)">${terre(0,0,N)}</g>`);
await seul('repere_levage',256,256,[.12,.12],`<circle cx="128" cy="128" r="112" fill="none" stroke="${N}" stroke-width="12"/><path d="M128 20V236M20 128H236" stroke="${N}" stroke-width="10"/>`);
await seul('insigne_fictif',1024,1024,[.55,.55],`<circle cx="512" cy="512" r="496" fill="${GR}"/><circle cx="512" cy="512" r="456" fill="#c9cdcd"/><circle cx="512" cy="512" r="440" fill="${BL}"/><path d="M512 512L880 270A440 440 0 0 1 952 512Z" fill="#4f79a6"/><g fill="none" stroke="#c9cdcd" stroke-width="10"><circle cx="512" cy="512" r="150"/><circle cx="512" cy="512" r="290"/><path d="M512 512L880 270"/></g><path d="M262 600L500 540L560 470L590 478L580 530L770 500L772 520L590 575L560 640L535 642L540 590L270 622Z" fill="${W}"/><path d="M470 470L660 440L664 456L474 488Z" fill="${W}"/>`);
await nav.fermer();
// ---------- camouflage pixelise : facteurs de clarte, a multiplier (gris 128 = 1)
{const S=2048,n=128,q=S/n,a=fbm(n,n,5,4,4,611,.6),b=fbm(n,n,7,6,4,612,.6),r=alea(613);const o=new Uint8Array(S*S*3),v=new Uint8Array(n*n);for(let i=0;i<n*n;i++){const x=a[i]+(r()-.5)*.22,y=b[i]+(r()-.5)*.22;v[i]=x>.52?146:y>.62?112:x<-.75?120:128}for(let y=0;y<S;y++)for(let x=0;x<S;x++){const k=v[(y/q|0)*n+(x/q|0)];o.fill(k,(y*S+x)*3,(y*S+x)*3+3)}ecrirePNG(D+'camouflage_pixel_facteur.png',S,S,3,o)}
J0.dimensions_note='taille = largeur et hauteur reelles conseillees en metres de la case entiere';fs.writeFileSync(D+'cases.json',JSON.stringify(J0,null,1));console.log(Object.keys(J0.cases).length,'marquages');process.exit(0);
