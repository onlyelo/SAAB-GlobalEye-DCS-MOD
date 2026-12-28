// Decalcomanies a fond transparent + masque de camouflage pixelise. node outils/textures/marquages.mjs
import fs from'fs';import{RACINE}from'./glb.mjs';import{ouvrir}from'./chrome.mjs';import{lirePNG,ecrirePNG}from'./png.mjs';import{fbm,alea,lim}from'./bruit.mjs';
const D=RACINE+'textures/marquages/';const nav=await ouvrir();const R='#a3201c',N='#1d2023',B='#e6e6e0',J='#d2a21c',BL='#1c3166',RG='#c3202b',W='#e9e9e4',GR='#4b5257';
const t=(s,x,y,h,c=N,o={})=>{const f=h/.7;return`<text x="${x}" y="${y+h/2}" fill="${c}" text-anchor="${o.a||'middle'}" style="font-size:${f}px;font-weight:${o.p||700};font-stretch:${o.s||90}%;letter-spacing:${o.l||0}px"${o.w?` textLength="${o.w}" lengthAdjust="spacingAndGlyphs"`:''}>${s}</text>`};
const lignes=(L,h,c,cx=512,cy=128,o={})=>L.map((s,i)=>{const n=s.length*h*.80,m=o.max||960;return t(s,cx,cy+(i-(L.length-1)/2)*h*1.45,h,c,{...o,...(n>m?{s:75}:{}),...(s.length*h*.70>m?{w:m}:{})})}).join('');
const cadre=(c,l=8,m=14)=>`<rect x="${m}" y="${m}" width="${1024-2*m}" height="${256-2*m}" rx="10" fill="none" stroke="${c}" stroke-width="${l}"/>`;const fl=(x,y,l,c,a=0)=>`<g transform="translate(${x} ${y}) rotate(${a})"><path d="M${-l/2} -14H${l/2-46}V-42L${l/2} 0L${l/2-46} 42V14H${-l/2}Z" fill="${c}"/></g>`;
const verin=(x,y,c)=>`<g transform="translate(${x} ${y})" fill="${c}"><path d="M0 -84L52 -20H20V40H-20V-20H-52Z"/><rect x="-60" y="54" width="120" height="22"/></g>`;const terre=(x,y,c)=>`<g transform="translate(${x} ${y})" fill="${c}"><rect x="-7" y="-80" width="14" height="70"/><rect x="-62" y="-12" width="124" height="13"/><rect x="-40" y="16" width="80" height="13"/><rect x="-18" y="44" width="36" height="13"/></g>`;
const trefle=(x,y,r,c)=>{const q=[];for(const a of[30,150,270]){const p=(k,d)=>`${x+r*k*Math.cos((a+d)*Math.PI/180)} ${y+r*k*Math.sin((a+d)*Math.PI/180)}`;q.push(`<path d="M${p(.28,-30)}L${p(1,-30)}A${r} ${r} 0 0 1 ${p(1,30)}L${p(.28,30)}Z" fill="${c}"/>`)}return q.join('')+`<circle cx="${x}" cy="${y}" r="${r*.17}" fill="${c}"/>`};
const ondes=(x,y,c)=>`<g transform="translate(${x} ${y})" fill="none" stroke="${c}" stroke-width="13"><circle r="13" fill="${c}"/>${[38,66,94].map(r=>`<path d="M${r*.7} ${-r*.7}A${r} ${r} 0 0 1 ${r*.7} ${r*.7}M${-r*.7} ${-r*.7}A${r} ${r} 0 0 0 ${-r*.7} ${r*.7}"/>`).join('')}</g>`;
// largeur = largeur reelle conseillee en m pour la case entiere (rapport 4:1)
// hauteur de lettre visee : 18 a 26 mm sur l'avion, soit 10 a 14 pixels cuits ; en dessous le texte devient illisible
const verrou=(x,y,c)=>`<g transform="translate(${x} ${y})" fill="none" stroke="${c}" stroke-width="13"><rect x="-38" y="-70" width="76" height="140" rx="8"/><path d="M-38 10H38M0 -52V-12"/></g>`;
const P=[
['sortie_secours',.55,cadre(R,12)+lignes(['SORTIE DE SECOURS'],92,R,512,128,{max:880})],
['pousser_ouvrir',.34,lignes(['APPUYER ICI','PUIS TIRER'],72,N)],
['decoupe_secours',.62,lignes(['DÉCOUPER ICI','EN CAS D\u2019URGENCE'],64,R)],
['tirer_tourner',.40,lignes(['TIRER PUIS TOURNER'],62,R,655,128,{max:690})+`<path d="M60 170A92 92 0 0 1 225 96" fill="none" stroke="${R}" stroke-width="24"/><path d="M196 52L272 124L176 142Z" fill="${R}"/>`],
['ne_pas_marcher',.42,lignes(['NE PAS MARCHER'],88,N,512,128,{l:6})],
['ne_pas_marcher_ici_bord',.50,lignes(['NE PAS MARCHER','AU-DELÀ DE CETTE LIGNE'],60,N)],
['prise_statique',.34,lignes(['PRISE STATIQUE','NE PAS OBSTRUER'],70,R)],
['sonde_chaude',.36,lignes(['NE PAS MARCHER','DANGER','SONDE CHAUFFÉE'],56,R)],
['point_levage',.38,verin(120,128,N)+lignes(['POINT DE LEVAGE','VÉRIN'],66,N,610,128,{max:740})],
['carburant_pression',.44,lignes(['REMPLISSAGE CARBURANT','SOUS PRESSION','F-34 / F-35   3,5 BAR MAXI'],52,R)],
['carburant_gravite',.32,lignes(['CARBURANT','F-34 / F-35'],76,R)],
['oxygene',.32,`<rect x="14" y="20" width="996" height="216" rx="12" fill="#3f7a4a"/>`+lignes(['OXYGÈNE','NI HUILE NI GRAISSE'],66,W)],
['prise_parc_ac',.34,lignes(['PRISE DE PARC','115 / 200 V   400 HZ'],66,N)],
['prise_parc_dc',.32,lignes(['PRISE DE PARC','28 V CONTINU'],70,N)],
['mise_terre',.28,terre(120,138,N)+lignes(['MISE À','LA TERRE'],76,N,600,128,{max:740})],
['huile_moteur',.32,lignes(['HUILE MOTEUR','VÉRIFIER NIVEAU'],68,N)],
['danger_apu',.60,cadre(R,12)+lignes(['DANGER','ÉCHAPPEMENT TURBINE AUX.'],62,R,512,128,{max:890})],
['danger_aspiration',.55,cadre(R,12)+lignes(['DANGER','ASPIRATION RÉACTEUR'],66,R,512,128,{max:890})],
['danger_souffle',.55,cadre(R,12)+lignes(['DANGER','SOUFFLE RÉACTEUR'],66,R,512,128,{max:890})],
['danger_radar',.62,cadre(R,12)+ondes(140,128,R)+lignes(['DANGER RAYONNEMENT','NE PAS APPROCHER','RADAR EN ÉMISSION'],50,R,630,128,{max:690})],
['radome_peinture',.42,lignes(['RADÔME','NE PAS PEINDRE NI PERCER'],62,N)],
['remorquage',.42,lignes(['LIMITE DE REMORQUAGE','DÉBRANCHER AVANT TRACTAGE'],58,R)],
['pression_pneus',.30,lignes(['VÉRIFIER PRESSION','DES PNEUS À FROID'],68,N)],
['extincteur_decharge',.32,`<circle cx="128" cy="128" r="84" fill="${R}"/><circle cx="128" cy="128" r="96" fill="none" stroke="${N}" stroke-width="10"/>`+lignes(['DÉCHARGE','EXTINCTEUR'],70,N,620,128,{max:740})],
['broche_train',.32,`<rect x="0" y="10" width="1024" height="236" rx="10" fill="${R}"/>`+lignes(['BROCHE DE SÉCURITÉ','ÔTER AVANT LE VOL'],66,W)],
['gouverne_mobile',.36,lignes(['ATTENTION','GOUVERNE MOBILE'],68,R)],
['optique',.32,lignes(['OPTIQUE FRAGILE','NE PAS TOUCHER'],68,N)],
['interphone',.26,lignes(['INTERPHONE','SOL'],80,N)],
['eau_potable',.28,lignes(['EAU POTABLE','40 L'],76,'#1f3f7d')],
['vidange',.22,lignes(['PURGE'],110,N)],
['acces_apu',.36,lignes(['ACCÈS TURBINE','AUXILIAIRE'],72,N)],
['acces_avionique',.36,lignes(['ACCÈS BAIE','AVIONIQUE'],72,N)]];
// seconde planche : inscriptions d'entretien
const PT=[
['danger_leurres',.52,`<rect x="14" y="14" width="996" height="228" rx="10" fill="none" stroke="${R}" stroke-width="14"/><path d="M128 48L208 204H48Z" fill="none" stroke="${R}" stroke-width="16" stroke-linejoin="round"/><rect x="120" y="98" width="16" height="54" fill="${R}"/><rect x="120" y="164" width="16" height="17" fill="${R}"/>`+lignes(['DANGER LEURRES','DISPOSITIF PYROTECHNIQUE'],62,R,620,128,{max:730})],
['leurres_securite',.42,lignes(['NE PAS STATIONNER DEVANT','POSER LA SÉCURITÉ AU SOL'],58,R)],
['chargeur_leurres',.32,lignes(['LANCE-LEURRES','2 CHARGEURS'],70,N)],
['detecteur_missile',.32,lignes(['DÉTECTEUR','NE PAS TOUCHER'],70,N)],
['detecteur_radar',.32,lignes(['ANTENNE','NE PAS PEINDRE'],70,N)],
['gaz_chauds',.36,lignes(['DANGER','GAZ CHAUDS'],78,R)],
['point_hissage',.30,lignes(['POINT DE HISSAGE'],82,N)],
['ne_pas_obstruer',.30,lignes(['NE PAS OBSTRUER'],84,R)],
['ne_pas_pousser',.28,lignes(['NE PAS POUSSER'],88,N)],
['batterie',.28,lignes(['BATTERIE','28 V'],78,N)],
['hydraulique',.34,lignes(['HYDRAULIQUE','H-537   210 BAR'],70,'#1f3f7d')],
['soute',.40,verrou(90,128,N)+lignes(['SOUTE TECHNIQUE','FERMÉE EN VOL'],64,N,590,128,{max:800})],
['air_parc',.34,lignes(['CONDITIONNEMENT','PRISE DE PARC'],68,N)],
['demarrage_air',.34,lignes(['DÉMARRAGE À L\u2019AIR','3 BAR MAXI'],68,N)],
['visite_reservoir',.30,lignes(['VISITE RÉSERVOIR'],80,N)],
['purge_carburant',.28,lignes(['PURGE','CARBURANT'],82,R)],
['inverseur',.46,lignes(['INVERSEUR DE POUSSÉE','ZONE MOBILE'],62,R)],
['capot_verrous',.40,verrou(80,128,N)+lignes(['5 VERROUS','VÉRIFIER FERMETURE'],62,N,590,128,{max:800})],
['volets',.36,lignes(['ATTENTION','VOLETS MOBILES'],70,R)],
['bec_mobile',.36,lignes(['ATTENTION','BEC MOBILE'],72,R)],
['drain',.18,lignes(['DRAIN'],116,N)],
['azote',.26,lignes(['AZOTE','12 BAR'],82,N)],
['masse',.20,lignes(['MASSE'],110,N)],
['incendie',.40,`<path d="M20 60H190V20L262 128L190 236V196H20Z" fill="${R}"/>`+lignes(['ACCÈS POMPIERS','PERCER ICI'],62,R,650,128,{max:720})],
['charge_plancher',.36,lignes(['ZONE DE MARCHE','CHAUSSURES PROPRES'],62,N)],
['porte_ouverture',.40,lignes(['OUVERTURE','DÉGAGER LA ZONE'],68,R)],
['enregistreur',.40,`<rect x="0" y="10" width="1024" height="236" rx="10" fill="#c65a1c"/>`+lignes(['ENREGISTREUR DE VOL','NE PAS OUVRIR'],64,W)],
['balise',.36,lignes(['BALISE DE DÉTRESSE','406 MHZ'],64,'#b04c16')],
['fleche_noire',.20,fl(512,128,620,N)],
['stabilisateur',.42,lignes(['PLAN MOBILE','NE PAS POUSSER'],70,R)],
['reperes_a',.32,['191 AB','192 AR','531 BL','532 CR','611 DB','621 AT','822 AL','312 EZ'].map((c,i)=>t(c,128+(i%4)*256,64+(i>>2)*128,66,N,{p:600,w:196})).join('')],
['reperes_b',.32,['413 AL','423 BR','143 DL','144 FR','551 HB','651 CB','231 GT','326 AZ'].map((c,i)=>t(c,128+(i%4)*256,64+(i>>2)*128,66,N,{p:600,w:196})).join('')]];
const page=(s,w,h)=>`<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" style="display:block;font-family:Bahnschrift,'Arial Narrow',sans-serif">${s}</svg>`;
// legere usure : bords manges et pale par endroits ; couleur etendue sous la transparence
const user=(im,s,f)=>{const n=fbm(im.w,im.h,im.w>>4,im.h>>4,3,s),g=fbm(im.w,im.h,8,8,4,s+3);const o=im.d;for(let i=0;i<n.length;i++){if(o[i*4+3]){o[i*4+3]=Math.round(o[i*4+3]*lim(1-Math.max(0,n[i]*.9+g[i]*.5-1.15)*f)*(.95+.05*lim(1+g[i]*.3)))}}};
const etendre=im=>{const{w,h,d}=im;const v=new Uint8Array(w*h);let F=[];for(let i=0;i<w*h;i++)if(d[i*4+3]>200)v[i]=1;for(let i=0;i<w*h;i++)if(v[i])F.push(i);for(let p=0;p<10;p++){const S=[];for(const i of F){const x=i%w,y=i/w|0;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1]]){const X=x+a,Y=y+b;if(X<0||Y<0||X>=w||Y>=h)continue;const j=Y*w+X;if(!v[j]){v[j]=1;d[j*4]=d[i*4];d[j*4+1]=d[i*4+1];d[j*4+2]=d[i*4+2];S.push(j)}}}F=S}};
const J0={cases:{}};async function faire(nom,w,h,svg,usure=1){await nav.page(page(svg,w,h),w,h);let im=lirePNG(await nav.photo(null,w,h));if(im.n==3){const d=new Uint8Array(w*h*4);for(let i=0;i<w*h;i++){for(let k=0;k<3;k++)d[i*4+k]=im.d[i*3+k];d[i*4+3]=255}im={w,h,n:4,d}}etendre(im);user(im,nom.length*31,usure);ecrirePNG(D+nom+'_col.png',w,h,4,im.d)}
await faire('petits_marquages',4096,2048,P.map(([k,l,s],i)=>{const x=(i%4)*1024,y=(i>>2)*256;J0.cases[k]={fichier:'petits_marquages_col.png',uv:[x/4096,1-(y+256)/2048,(x+1024)/4096,1-y/2048],taille:[l,l/4]};return`<svg x="${x}" y="${y}" width="1024" height="256">${s}</svg>`}).join(''),.6);
await faire('marquages_techniques',4096,2048,PT.map(([k,l,s],i)=>{const x=(i%4)*1024,y=(i>>2)*256;J0.cases[k]={fichier:'marquages_techniques_col.png',uv:[x/4096,1-(y+256)/2048,(x+1024)/4096,1-y/2048],taille:[l,l/4]};return`<svg x="${x}" y="${y}" width="1024" height="256">${s}</svg>`}).join(''),.6);
for(const g of['a','b']){const c=J0.cases['reperes_'+g],[u0,v0,u1,v1]=c.uv;for(let i=0;i<8;i++)J0.cases['repere_'+(g=='a'?i:i+8)]={fichier:c.fichier,uv:[u0+(i%4)*(u1-u0)/4,v1-((i>>2)+1)*(v1-v0)/2,u0+(i%4+1)*(u1-u0)/4,v1-(i>>2)*(v1-v0)/2],taille:[.088,.044]}}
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
