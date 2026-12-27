// Lignes de structure, trappes, salissures et marquages poses sur la geometrie reelle (lancer de rayon). node outils/textures/structure.mjs
import fs from'fs';import{RACINE}from'./glb.mjs';import{tir,pieces,objets}from'./surface.mjs';
const T=RACINE+'textures/',JT=JSON.parse(fs.readFileSync(T+'exterieur/trappes.json')),JB=JSON.parse(fs.readFileSync(T+'exterieur/joints.json')),JM=JSON.parse(fs.readFileSync(T+'marquages/cases.json')),JS=JSON.parse(fs.readFileSync(T+'exterieur/salissures.json'));
const r5=v=>+v.toFixed(5),un=v=>{const l=Math.hypot(...v);return v.map(c=>c/l)},dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],vec=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
// ---------------- lignes : intersection de la surface avec un plan
const L=[];const inf=99;const li=(piecesRe,bande,p,n,u,boite={})=>{n=un(n);L.push({pieces:piecesRe,bande,point:p.map(r5),normale:n.map(r5),u,min:[boite.x?.[0]??-inf,boite.y?.[0]??-inf,boite.z?.[0]??-inf],max:[boite.x?.[1]??inf,boite.y?.[1]??inf,boite.z?.[1]??inf]})};
const FUS='^(CABINE_PILOTAGE|FUSELAGE_|CONE_QUEUE|APU$)';const ang=(y,z)=>({tour:[y,z]});const axe=(...a)=>({axe:un(a).map(r5)});
// cadres : entre les hublots
const cadre=(x,b)=>li(FUS,b,[x,0,0],[1,0,0],ang(0,x<-5?.0-.035*(x+5):0));
[10.13,5.66,-1.83,-6.83].forEach(x=>cadre(x,'joint_rivets_2'));[8.755,7.22,3.31,.80,-3.40,-5.10,-8.90].forEach(x=>cadre(x,'joint_rivets_1'));[9.10-.02,7.985,6.35,4.88,4.10,2.52,.015,-.76,-2.60,-4.30,-5.95,-7.65,-9.70,-10.35].filter(x=>x!=9.08).forEach(x=>cadre(x,'rivets_1'));
cadre(-10.99,'joint_vis');li('^(NEZ_RADOME|CABINE_PILOTAGE)$','joint_mastic',[13.44,0,0],[1,0,0],ang(0,-.45));
[[11.10,-.02],[11.95,-.15],[12.70,-.35]].forEach(([x,z])=>li(FUS,x==11.95?'joint_rivets_1':'rivets_1',[x,0,0],[1,0,0],ang(0,z),{z:[-inf,.36]}));
// lisses et recouvrements, le long du fuselage
for(const[z,b]of[[.98,'recouvrement'],[-.36,'recouvrement'],[-1.12,'joint_rivets_1'],[.70,'rivets_1'],[-.75,'rivets_1'],[1.22,'rivets_1']]){li(FUS,b,[0,0,z],[0,0,1],axe(1,0,0),{x:[-5.1,10.13]});if(z>-1&&z<1.2)li(FUS,b,[-5.1,0,z],[z>0?-.10*z+.035:.10*-z*1.6+.035,0,1],axe(1,0,0),{x:[-10.99,-5.1]})}
li(FUS,'rivets_1',[10.13,0,-.36],[-.03,0,1],axe(1,0,0),{x:[10.13,13.44]});li(FUS,'recouvrement',[10.13,0,-.80],[-.13,0,1],axe(1,0,0),{x:[10.13,13.44]});
// ailes
for(const[s,c]of[[1,'G'],[-1,'D']]){const A=`^AILE_${c}_(INT|MED|EXT)$`,bx=(a,b)=>s>0?[a,b]:[-b,-a];
 const long=(re,b,pts)=>{for(let i=0;i<pts.length-1;i++){const[y0,x0]=pts[i],[y1,x1]=pts[i+1];li(re,b,[x0,s*y0,0],[y1-y0,-s*(x1-x0),0],axe(x1-x0,s*(y1-y0),0),{y:bx(y0,y1)})}};
 long(A,'joint_rivets_1',[[1.9,3.38],[6.37,.22],[9.86,-2.52],[13.67,-5.55]]);long(A,'joint_rivets_1',[[1.9,.32],[6.37,-1.28],[9.86,-3.32],[13.67,-5.95]]);long(A,'rivets_1',[[1.9,2.35],[6.37,-.28],[9.86,-2.79],[13.67,-5.69]]);long(A,'rivets_1',[[1.9,1.33],[6.37,-.78],[9.86,-3.05],[13.67,-5.82]]);
 for(const y of[6.37,9.86])li(A,'joint_rivets_2',[0,s*y,0],[0,1,0],axe(1,0,0));for(const y of[4.20,8.10,11.60])li(A,'joint_rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));for(const y of[2.7,3.45,4.95,5.7,7.0,7.55,8.7,9.28,10.45,11.02,12.2,12.8,13.3])li(A,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));
 li(`^WINGLET_${c}$`,'joint_vis',[0,0,-.45],[0,s*.35,1],axe(1,0,0));[-.1,.2,.5].forEach(z=>li(`^WINGLET_${c}$`,'rivets_1',[0,0,z],[0,0,1],axe(1,0,0)));
 for(const y of[3.05,4.1,5.15,7.0,7.9,9.65,10.5,12.1,12.85])li(`^BEC_${c}`,'joint_mastic',[y<6.37?3.77-.76*(y-2.5):.83-.80*(y-6.37),s*y,0],[-.6,s*.8,0],axe(.8,s*.6,0));
 for(const y of[3.3,4.3,5.3,7.5,8.7])li(`^VOLET_${c}`,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));for(const y of[10.7,11.5,12.4])li(`^AILERON_${c}`,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));
 // plan horizontal
 const S=`^STAB_${c}_(INT|EXT)$`;long(S,'joint_rivets_1',[[.30,-10.75],[4.75,-14.55]]);long(S,'rivets_1',[[.30,-11.60],[4.75,-14.95]]);li(S,'joint_rivets_2',[0,s*2.45,0],[0,1,0],axe(1,0,0));for(const y of[.75,1.3,1.88,3.0,3.55,4.1])li(S,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));for(const y of[1.4,2.5,3.5])li(`^PROFONDEUR_${c}$`,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));for(const y of[1.3,2.35,3.4])li(`^BA_STAB_${c}$`,'joint_mastic',[0,s*y,0],[0,1,0],axe(1,0,0));for(const z of[3.1,3.75,4.6,5.1])li(`^DERIVE_AUX_${c}$`,'rivets_1',[0,0,z],[0,0,1],axe(1,0,0));
 // nacelles
 const ny=s*2.35,nz=.44,N=`^NACELLE_${c}_`;const tr=(x,b,re=N)=>li(re,b,[x,0,0],[1,0,0],ang(ny,nz));tr(-4.185,'joint_mastic');tr(-4.905,'joint_simple');tr(-6.515,'joint_simple');tr(-4.40,'rivets_1',`^NACELLE_${c}_ENTREE$`);tr(-4.72,'rivets_1',`^NACELLE_${c}_ENTREE$`);tr(-6.70,'rivets_1',`^NACELLE_${c}_INVERSEUR$`);tr(-7.45,'joint_rivets_1',`^NACELLE_${c}_INVERSEUR$`);tr(-8.02,'rivets_1',`^NACELLE_${c}_INVERSEUR$`);tr(-8.28,'joint_simple',`^NACELLE_${c}_TUYERE$`);
 li(`^NACELLE_${c}_(CAPOT|INVERSEUR)$`,'joint_simple',[0,ny,0],[0,1,0],axe(1,0,0),{z:[-inf,nz]});li(`^NACELLE_${c}_(CAPOT|INVERSEUR)$`,'charniere',[0,ny-s*.35,0],[0,1,0],axe(1,0,0),{z:[nz,inf]});li(`^NACELLE_${c}_ENTREE$`,'joint_rivets_1',[0,0,nz],[0,0,1],axe(1,0,0));for(const a of[.785,2.356])li(`^NACELLE_${c}_LEVRE$`,'joint_mastic',[0,ny,nz],[0,Math.cos(a),Math.sin(a)],axe(1,0,0));
 li(`^PYLONE_${c}$`,'joint_vis',[-6.0,0,0],[1,0,0],axe(0,1,0));li(`^PYLONE_${c}$`,'joint_vis',[-7.6,0,0],[1,0,0],axe(0,1,0));li(`^PYLONE_${c}$`,'rivets_1',[-5.2,0,0],[1,0,0],axe(0,1,0));li(`^PYLONE_${c}$`,'rivets_1',[-6.8,0,0],[1,0,0],axe(0,1,0));
 for(const x of[-6.2,-7.0,-7.8])li(`^QUILLE_${c}$`,'rivets_1',[x,0,0],[1,0,0],axe(0,0,1));li(`^MAT_(AV|AR)_${c}$`,'joint_vis',[0,0,1.52],[0,0,1],axe(1,0,0));
 li(`^CARENAGE_MAT_AV_${c}$`,'joint_vis',[6.38,0,0],[1,0,0],axe(0,1,0));li(`^CARENAGE_MAT_AR_${c}$`,'joint_vis',[.60,0,0],[1,0,0],axe(0,1,0));}
// derive
li('^DERIVE_(BAS|HAUT)$','joint_rivets_2',[0,0,2.43],[0,0,1],axe(1,0,0));for(const z of[1.35,1.75,2.1,2.85,3.25,3.65,4.05])li('^DERIVE_(BAS|HAUT)$','rivets_1',[0,0,z],[0,0,1],axe(1,0,0));li('^DERIVE_(BAS|HAUT)$','joint_rivets_1',[-8.45,0,2.43],[1.9,0,1.75],axe(-1.75,0,1.9));li('^DERIVE_(BAS|HAUT)$','rivets_1',[-9.55,0,2.43],[1.9,0,1.75],axe(-1.75,0,1.9));for(const z of[1.5,2.2,2.9])li('^GOUVERNE_DIRECTION$','rivets_1',[0,0,z],[0,0,1],axe(1,0,0));for(const z of[2.9,3.5])li('^BA_DERIVE$','joint_mastic',[0,0,z],[0,0,1],axe(1,0,0));for(const x of[-11.1,-12.4])li('^BULBE_EMPENNAGE$','joint_vis',[x,0,0],[1,0,0],ang(0,4.5));
// carenage ventral : panneaux visses
for(const x of[5.75,4.55,3.35,2.10,.55,-2.05,-3.30,-4.55,-5.45])li('^KARMAN$','joint_vis',[x,0,0],[1,0,0],ang(0,-.6));li('^KARMAN$','joint_vis',[0,0,-1.02],[0,0,1],axe(1,0,0));li('^KARMAN$','joint_vis',[0,.80,0],[0,1,0],axe(1,0,0),{z:[-inf,-1.2]});li('^KARMAN$','joint_vis',[0,-.80,0],[0,1,0],axe(1,0,0),{z:[-inf,-1.2]});
// radar dorsal : panneaux d'antenne (axe incline)
const pe=-.0725;for(let k=1;k<8;k++)li('^RADAR_ANTENNE_[GD]$','joint_simple',[-1.76+k*.934,0,3.0],[1,0,pe],axe(0,0,1));li('^RADAR_(AV|CENTRE)$','joint_mastic',[5.86,0,2.75],[1,0,pe],axe(0,0,1));li('^RADAR_(AR|CENTRE)$','joint_mastic',[-1.85,0,3.32],[1,0,pe],axe(0,0,1));li('^RADAR_CENTRE$','joint_vis',[1.98,0,3.03],[1,0,pe],axe(0,0,1));for(const x of[3.6,5.2,6.5])li('^RADOME_VENTRAL$',x==5.2?'joint_mastic':'joint_simple',[x,0,0],[1,0,0],ang(0,-1.6));
for(const l of L)if(!pieces(new RegExp(l.pieces)).length)console.log('LIGNE SANS PIECE',l.pieces);
// ---------------- pose d'une image : haut = direction voulue vers le haut de l'image
const echecs=[];var pose=(re,de,dir,haut,taille,o={})=>{const h=tir(new RegExp(re),de,un(dir),o.mat);if(!h){echecs.push([re,de.join(' ')]);return null}const n=h.n;let v=haut.map((c,i)=>c-n[i]*dot(haut,n));v=un(v);let u=vec(v,n);if(o.u&&dot(u,o.u)<0)u=u.map(c=>-c);return{piece:h.piece,centre:h.p.map(r5),axe_u:u.map(r5),axe_v:v.map(r5),normale:n.map(r5),taille:taille.map(r5),profondeur:o.prof??.06}};
const GD=[[1,'G'],[-1,'D']],HZ=[0,0,1],AV=[1,0,0];const flanc=(re,x,z,s,taille,o)=>pose(re,[x,s*6,z],[0,-s,0],HZ,taille,o),dessous=(re,x,y,taille,o)=>pose(re,[x,y,-6],[0,0,1],AV,taille,o),dessus=(re,x,y,taille,o)=>pose(re,[x,y,7],[0,0,-1],AV,taille,o);
const TR=[],SA=[],MA=[];const tr=(cas,p)=>p&&TR.push({trappe:cas,...p}),sa=(b,p,op=.6)=>p&&SA.push({salissure:b,opacite:op,...p}),ma=(m,p)=>p&&MA.push({marquage:m,...p});
// coulure : part du point touche (tir de 'de' vers 'dir') et s'etend sur L metres dans la direction 'vers', largeur l
let grn=17;const hasard=()=>{grn=(grn*16807)%2147483647;return grn/2147483647};
const coule=(b,re,de,dir,vers,L,l,op,avance=0,prof=.12)=>{const a=tir(new RegExp(re),de,un(dir));if(!a){echecs.push(['coulure '+b,re,de.join(' ')]);return}const u=un(vers.map((c,i)=>c-a.n[i]*dot(vers,a.n))),m=L/2+avance;const p=pose(re,de.map((c,i)=>c+u[i]*m),dir,vec(a.n,u),[L,l],{prof});if(p){p.axe_u=u.map((c,i)=>c-p.normale[i]*dot(u,p.normale));p.axe_u=un(p.axe_u).map(r5);if(hasard()<.5)p.axe_v=p.axe_v.map(v=>-v);sa(b,p,op)}};
// x du bord avant d'une gouverne a l'envergure y (vu de dessus si z>0)
const bord=(re,y,z,x0,x1)=>{for(let x=x0;x>x1;x-=.03)if(tir(new RegExp(re),[x,y,z],[0,0,-Math.sign(z)]))return x-.03;return x0};
const COUL=['coulures_a','coulures_b','coulures_c'],TV=[-.75,0,-.66],BASV=[-.10,0,-1];let nc=0;const sy0=y=>S0*y;let S0=1;const C=[.512,.512];const tm=k=>JM.cases[k].taille;const F='^(CABINE_PILOTAGE|FUSELAGE_|CONE_QUEUE|APU$)';
for(const[s,c]of GD){S0=s;
 tr('plaque_statique_110',flanc(F,11.55,-.52,s,C));ma('anneau_statique',flanc(F,11.55,-.52,s,tm('anneau_statique')));ma('prise_statique',flanc(F,11.55,-.68,s,tm('prise_statique')));
 tr('panneau_avionique_460x420',flanc(F,12.35,-.75,s,C,{prof:.12}));tr('panneau_vis_300x200',flanc(F,7.60,-.78,s,C,{prof:.10}));ma('sonde_chaude',flanc(F,12.36,-.28,s,tm('sonde_chaude')));ma('acces_avionique',flanc(F,12.32,-1.02,s,tm('acces_avionique'),{prof:.1}));
 tr('panneau_vis_200x150',flanc(F,-4.72,-.05,s,C));tr('trappe_loquets_400x260',flanc(F,-6.38,.10,s,C,{prof:.10}));tr('ovale_vis_260x160',flanc(F,-9.30,.10,s,C,{prof:.08}));tr('trappe_service_300x360',flanc(F,-10.02,.10,s,C,{prof:.12}));ma('acces_apu',flanc(F,-10.02,.36,s,tm('acces_apu')));
 ma('danger_apu',flanc(F,-10.66,.52,s,[.44,.11],{prof:.10}));
 const N=`^NACELLE_${c}_(CAPOT|ENTREE|INVERSEUR)$`;tr('trappe_huile_200x160',flanc(N,-5.95,.62,s,C,{prof:.08}));ma('huile_moteur',flanc(N,-5.95,.79,s,tm('huile_moteur')));tr('trappe_oxygene_170x130',flanc(N,-5.35,.78,s,C,{prof:.08}));tr('ouies_300x160',flanc(N,-7.15,.35,s,C,{prof:.08}));ma('danger_aspiration',flanc(N,-4.57,.44,s,[.44,.11]));ma('danger_souffle',flanc(N,-7.75,.62,s,[.42,.105]));
 ma('ligne_rouge_danger',flanc(N,-4.99,.20,s,[1.024,.05]) && (()=>{const p=flanc(N,-5.0,.44,s,[1.40,.045],{prof:.45});if(!p)return null;p.axe_u=[0,0,1];p.axe_v=[1,0,0];return p})());
 const A=`^AILE_${c}_(INT|MED|EXT)$`,sy=y=>s*y;
 [[-.55+.9,3.0],[-1.05,6.75],[-3.1,9.7]].forEach(([x,y])=>ma('ne_pas_marcher',dessus(A,x+.12,sy(y),tm('ne_pas_marcher'))));ma('ne_pas_marcher_ici_bord',dessus(A,2.55,sy(2.55),tm('ne_pas_marcher_ici_bord')));
 tr('bouchon_carburant_90',dessus(A,-1.7,sy(8.45),C));ma('carburant_gravite',dessus(A,-1.86,sy(8.45),tm('carburant_gravite')));
 [[1.9,3.8],[.75,5.35],[-.62,7.3],[-3.1,10.75],[-4.35,12.45]].forEach(([x,y])=>tr('ovale_vis_260x160',dessous(A,x,sy(y),C)));[[1.0,3.1],[-.25,4.6]].forEach(([x,y])=>tr('purge_40',dessous(A,x,sy(y),C)));ma('repere_levage',dessous(A,.55,sy(6.05),tm('repere_levage')));ma('point_levage',dessous(A,.40,sy(6.05),tm('point_levage')));
 ma('gouverne_mobile',dessus(`^AILERON_${c}$`,-4.90,sy(11.2),[.26,.065]));
 ma('code_derive',flanc('^DERIVE_',-9.75,3.55,s,[1.10,.275],{prof:.08}));ma(s>0?'drapeau_gauche':'drapeau_droit',flanc('^DERIVE_',-9.35,2.62+.34,s,[.66,.44],{prof:.08}));ma('numero_serie',flanc('^DERIVE_',-9.25,1.55,s,[.60,.15],{prof:.08}));
 ma('cocarde',flanc(F,-3.02,.24,s,[.85,.85],{prof:.16}));ma('cocarde',dessous(A,-2.12,sy(8.62),[.80,.80],{prof:.08}));ma('titre_armee',flanc(F,s>0?4.0:5.25,.82,s,[4.6,.2875],{prof:.14}));ma('insigne_fictif',flanc('^CABINE_PILOTAGE$',10.45,.02,s,[.42,.42],{prof:.10}));
 ma('danger_radar',flanc(F,5.0,1.10,s,[.50,.125],{prof:.10}));ma('radome_peinture',flanc('^NEZ_RADOME$',13.62,-.45,s,[.26,.065]));
 ma('extincteur_decharge',flanc(F,-9.30,-.12,s,[.22,.055]));ma('chiffre_train',flanc(`^TRAPPE_JAMBE_${c}$`,-.86,-1.55,s,tm('chiffre_train')));
 // salissures : u vers l'arriere
 const flc=(b,re,x,z,vers,L,l,op,av)=>coule(b,re,[x,s*6,z],[0,-s,0],vers,L,l,op,av),sous=(b,re,x,y,L,l,op,av)=>coule(b,re,[x,y,-6],[0,0,1],[-1,0,0],L,l,op,av),sur=(b,re,x,y,L,l,op,av)=>coule(b,re,[x,y,7],[0,0,-1],[-1,0,0],L,l,op,av),cv=()=>COUL[nc++%3],h=(a,b)=>a+(b-a)*hasard();
 // sous les trappes des flancs : filets vers le bas, puis trainee vers l'arriere
 for(const[x,z,w,q,op]of[[12.35,-.75,.46,.42,.42],[7.60,-.78,.30,.20,.40],[-4.72,-.05,.20,.15,.38],[-6.38,.10,.40,.26,.48],[-9.30,.10,.26,.16,.50],[-10.02,.10,.30,.36,.58]])flc(cv(),F,x,z-q/2,BASV,h(.28,.46),w*.92,op),flc('trainee_large',F,x-w/2+.02,z-q*.25,[-1,0,-.12],h(.5,.8),q*.9,op*.8);
 {const N0='^NACELLE_'+c+'_(CAPOT|ENTREE|INVERSEUR)$';flc(cv(),N0,-5.95,.54,[-.25,0,-1],h(.42,.55),.16,.70);flc('trainee_moyenne',N0,-6.02,.60,[-1,0,-.10],.75,.12,.55);flc(cv(),N0,-5.35,.715,[-.25,0,-1],.32,.14,.45);flc('trainee_large',N0,-7.30,.35,[-1,0,-.05],.8,.20,.60);
 // dessous de nacelle : drain, huile, film gras
 sous('film_gras',N0,-5.75,sy0(2.35),2.3,.46,.62);sous('coulure_huile',N0,-5.92,sy0(2.35),1.9,.13,.85);sous('coulure_huile',N0,-6.55,sy0(2.35+.17),1.3,.09,.6);sous('trainee_moyenne',N0,-5.0,sy0(2.35-.22),1.6,.14,.5)}
 // hublots et obturateurs : filets de pluie
 for(const x of s>0?[8.365,7.605,6.835,5.255,4.495,3.705,2.925,2.025,1.195,.405,-.375,-1.155]:[9.145,8.365,7.605,6.835,5.255,4.495,3.705,2.925,1.195,.405,-.375,-1.155])flc(cv(),'^FUSELAGE_',x+h(-.04,.04),.079,BASV,h(.16,.40),h(.20,.27),h(.12,.28));
 // porte et issue de secours, plaque statique, sondes
 if(s>0){flc('usure_seuil','^PORTE_PRINCIPALE$',9.93,-.74,[-1,0,0],.68,.15,.55);flc('usure_seuil',F,9.98,-.95,[-1,0,0],.80,.18,.50);for(const[x,w]of[[9.78,.2],[9.48,.24]])flc(cv(),F,x,-.885,BASV,h(.25,.36),w,.55);flc('pas',F,9.95,-1.0,[-1,0,0],.72,.20,.5)}else{flc(cv(),'^FUSELAGE_',2.05,-.27,BASV,.34,.5,.40);
  for(const[x,z,w,q,re]of[[4.95,-1.18,.22,.22,'^KARMAN$'],[11.85,-.95,.26,.18,F],[10.55,-.62,.17,.13,F],[8.36,-.78,.30,.36,F]])flc(cv(),re,x,z-q/2,BASV,h(.22,.38),w*.9,.58),flc('trainee_large',re,x-w/2,z-q*.2,[-1,0,-.15],.7,q*.9,.48);flc('film_gras','^KARMAN$',4.90,-1.27,[-.7,0,-.7],.55,.26,.55)}
 if(s>0)flc(cv(),F,10.55,-.695,BASV,.24,.18,.45);for(const[x,z]of[[12.88,-.18],[12.62,-.07],[12.98,-.48]])flc('trainee_fine',F,x-.03,z,[-1,0,-.12],h(.45,.7),.07,.55);flc('trainee_fine',F,11.50,-.52,[-1,0,-.08],.55,.08,.6);
 // grilles, sorties d'air et ecopes de l'arriere
 flc('panache',F,-5.93,-.52,[-1,0,.05],.75,.30,.42);flc('panache',F,-7.25,-.33,[-1,0,.06],.85,.24,.55);flc('trainee_large',F,-6.56,.66,[-1,0,.05],.7,.16,.5);
 // aile : dessous (trappes de visite, purges, logement de train), dessus (bouchon, gouvernes)
 {const A0='^AILE_'+c+'_(INT|MED|EXT)$';for(const[x,y]of[[1.9,3.8],[.75,5.35],[-.62,7.3],[-3.1,10.75],[-4.35,12.45]])sous('trainee_large',A0,x-.12,sy0(y),h(.6,1.1),.15,h(.35,.6));for(const[x,y]of[[1.0,3.1],[-.25,4.6]])sous('coulure_huile',A0,x-.01,sy0(y),h(.7,1.1),.10,.8);for(const y of[2.55,3.2])sous('film_gras','^(AILE_'+c+'_INT|VOLET_'+c+'1)$',-.9,sy0(y),1.0,.40,.45);
 sur('trainee_moyenne',A0,-1.74,sy0(8.45),.65,.12,.65);sur('coulure_huile',A0,-1.75,sy0(8.45),.40,.06,.35);
 for(const y of[10.35,11.55,12.75])sur('trainee_fine','^AILERON_'+c+'$',bord('^AILERON_'+c+'$',sy0(y),7,-3.5,-6.2),sy0(y),.36,.07,.55);for(const y of[3.0,3.65,4.2,4.85,5.45,6.1,6.65,7.15,7.65,8.15,8.65,9.15])sur('trainee_fine','^SPOILER_'+c,bord('^SPOILER_'+c,sy0(y),7,.2,-3.8),sy0(y),h(.3,.5),h(.05,.10),h(.3,.6));
 for(const y of[4.52,7.2,9.53])sous('film_gras','^RAIL_(VOLET|FIXE)_'+c,(y<5?-.75:y<8?-1.7:-3.2),sy0(y),1.35,.16,.80),sous('coulure_huile','^RAIL_(VOLET|FIXE)_'+c,(y<5?-1.5:y<8?-2.5:-3.9),sy0(y),.8,.07,.75);
 // zone de marche a l'emplanture : antiderapant et traces de pas
 sur('antiderapant','^AILE_'+c+'_INT$',2.10,sy0(2.52),1.95,.46,.38);sur('pas','^AILE_'+c+'_INT$',2.25,sy0(2.52),1.5,.60,.50);sur('pas','^AILE_'+c+'_INT$',.95,sy0(2.58),1.5,.60,.42);sur('pas','^AILE_'+c+'_INT$',1.6,sy0(3.35),1.5,.62,.28)}
 // empennage : charnieres de la direction, derive au-dessus des moteurs
 for(const z of[1.35,2.35,3.35])flc('trainee_fine','^GOUVERNE_DIRECTION$',-10.42-(z-1.35)*.87,z,[-1,0,-.1],.42,.07,.6);for(const y of[1.2,2.6,3.9])coule('trainee_fine','^PROFONDEUR_'+c+'$',[bord('^PROFONDEUR_'+c+'$',sy0(y),-6,-12,-15.7),sy0(y),-6],[0,0,1],[-1,0,0],.4,.08,.6);
 // logement de train : film gras sur le carenage ventral, vers l'arriere
 sous('film_gras','^KARMAN$',-1.72,sy0(.85),2.6,.75,.70);sous('coulure_huile','^KARMAN$',-1.72,sy0(.50),1.8,.14,.75);sous('coulure_huile','^KARMAN$',-1.72,sy0(1.12),1.5,.10,.65);sous('poussiere_roue','^KARMAN$',-1.75,sy0(1.25),2.2,.50,.70);
 const ar=[-1,0,0];sa('trainee_moyenne',flanc(F,-6.35,-.52,s,[.8,.14],{u:ar,prof:.12}),.55);
 for(const y of[3.3,4.5,5.9,7.5,8.9])sa('trainee_moyenne',dessous(`^VOLET_${c}`,y<6.37?-1.95-(y-2.5)*.13:-2.45-(y-6.37)*.46,sy(y),[1.0,.18],{u:ar,prof:.15}),.5);
 for(const y of[4.52,6.75,9.2])sa('coulure_huile',dessous(A,y<6.37?.62-(y-1.9)*.36:-.98-(y-6.37)*.585,sy(y),[.8,.12],{u:ar,prof:.1}),.5);
 sa('suie_echappement',flanc(`^PYLONE_${c}$`,-8.6,.52,s,[1.6,.30],{u:ar,prof:.3}),.45);
 sa('usure_marche',dessus(A,1.25,sy(2.75),[2.6,1.0],{u:ar,prof:.18}),.55);}
SA.splice(0,SA.length,...SA.filter(q=>q.opacite>0));
// un seul cote ou axe central
const ventre=(b,re,x,y,L,l,op)=>coule(b,re,[x,y,-6],[0,0,1],[-1,0,0],L,l,op,0,.14);
ventre('film_gras','^(CABINE_PILOTAGE|FUSELAGE_AV)$',11.6,0,2.2,.60,.60);ventre('coulure_huile','^(CABINE_PILOTAGE|FUSELAGE_AV)$',11.6,.10,1.6,.10,.7);ventre('trainee_large',F,8.0,.05,1.4,.34,.5);ventre('coulure_huile',F,-7.22,0,1.7,.13,.9);ventre('film_gras',F,-7.25,.02,2.2,.40,.55);ventre('trainee_large',F,-5.75,0,1.2,.28,.55);ventre('trainee_large',F,11.42,.32,.9,.14,.5);
ventre('coulure_huile','^KARMAN$',2.0,.35,1.5,.11,.7);ventre('coulure_huile','^KARMAN$',-3.4,-.25,1.7,.12,.75);ventre('film_gras','^KARMAN$',-3.6,.1,2.6,.8,.5);ventre('trainee_moyenne','^KARMAN$',.2,0,1.2,.16,.6);
ma('sortie_secours',flanc('^ISSUE_SECOURS$',2.045,.65,-1,[.46,.115],{prof:.1}));ma('tirer_tourner',flanc('^ISSUE_SECOURS$',2.045,-.02,-1,[.34,.085]));ma('fleche_secours',flanc('^ISSUE_SECOURS$',2.045,-.12,-1,[.30,.075]));
// zone de decoupe au-dessus des hublots avant gauche
{ma('decoupe_secours',flanc(F,7.95,1.14,1,[.52,.13],{prof:.1}));for(const[a,b,q]of[[1,1,0],[-1,1,1],[1,-1,2],[-1,-1,3]]){const p=flanc(F,7.95+a*.42,1.14+b*.10,1,[.09,.09],{prof:.06});if(p){if(a<0)p.axe_u=p.axe_u.map(v=>-v);if(b<0)p.axe_v=p.axe_v.map(v=>-v);ma('coin_decoupe',p)}}}
ma('tirer_tourner',flanc('^PORTE_PRINCIPALE$',9.59,.22,1,[.32,.08]));ma('fleche_secours',flanc('^PORTE_PRINCIPALE$',9.59,.10,1,[.28,.07]));
tr('carburant_pression_220',flanc('^KARMAN$',4.95,-1.18,-1,C,{prof:.12}));ma('carburant_pression',flanc('^KARMAN$',4.95,-1.02,-1,[.36,.09],{prof:.1}));ma('pastille_terre',flanc('^KARMAN$',4.72,-1.18,-1,tm('pastille_terre')));
tr('prise_de_parc_260x180',flanc(F,11.85,-.95,-1,C,{prof:.14}));ma('prise_parc_ac',flanc(F,11.85,-.80,-1,[.28,.07],{prof:.1}));tr('trappe_oxygene_170x130',flanc(F,10.55,-.62,-1,C,{prof:.1}));ma('oxygene',flanc(F,10.55,-.505,-1,[.22,.055]));tr('panneau_vis_200x150',flanc(F,10.55,-.62,1,C,{prof:.1}));ma('interphone',flanc(F,10.55,-.505,1,tm('interphone')));
tr('trappe_service_300x360',flanc(F,8.36,-.78,-1,C,{prof:.14}));ma('eau_potable',flanc(F,8.36,-.555,-1,tm('eau_potable')));tr('trappe_loquets_400x260',dessous(F,9.15-.95,0,C,{prof:.1}));tr('panneau_vis_300x200',dessous(F,-5.62,0,C,{prof:.1}));tr('rond_vis_140',dessous(F,10.90+.6,0.32,C,{prof:.1}));tr('purge_40',dessous(F,-7.2,0,C));ma('vidange',dessous(F,-7.32,0,tm('vidange')));
tr('prise_naca_260x120',flanc(F,-6.42,.66,-1,C,{prof:.1,u:[-1,0,0]}));tr('prise_naca_260x120',flanc(F,-6.42,.66,1,C,{prof:.1,u:[-1,0,0]}));ma('optique',flanc('^EMBASE_EO$',10.3,-1.28,1,[.24,.06],{prof:.1}));ma('optique',flanc('^EMBASE_EO$',10.3,-1.28,-1,[.24,.06],{prof:.1}));ma('mise_terre',flanc('^KARMAN$',4.72,-1.27,-1,[.18,.045]));
const usage="Pour un point P de la surface : u = 0,5 + dot(P-centre, axe_u)/taille[0] ; v = 0,5 + dot(P-centre, axe_v)/taille[1] ; garder si 0<=u<=1, 0<=v<=1, |dot(P-centre, normale)| < profondeur et normale de surface . normale > 0,2, seulement sur la piece indiquee et ses voisines de meme peau. uv image = uv[0]+u*(uv[2]-uv[0]), uv[1]+v*(uv[3]-uv[1]).";
fs.writeFileSync(T+'exterieur/structure.json',JSON.stringify({repere:'Blender, metres : x avant, y gauche, z haut',lignes_usage:"Pour un point P d'une piece dont le nom suit l'expression 'pieces', dans la boite min..max : d = dot(P-point, normale) / racine(1 - (dot(normale, N))^2) avec N la normale de la surface ; si |d| < 0,032 m : v de la bande = milieu + d/0,064 * (1/16) ; u = longueur/1,024 avec longueur = dot(P, axe) ou, pour 'tour' [yc,zc], angle atan2(y-yc, z-zc) * rayon local.",images_usage:usage,bandes:'joints.json',trappes_uv:'trappes.json',salissures_uv:'salissures.json',lignes:L,trappes:TR.map(q=>({...q,uv:JT.cases[q.trappe].uv})),salissures:SA.map(q=>({...q,rugosite:JS.bandes[q.salissure].rugosite,uv:[0,JS.bandes[q.salissure].v[0],1,JS.bandes[q.salissure].v[1]]}))},null,1));
fs.writeFileSync(T+'marquages/placement.json',JSON.stringify({repere:'Blender, metres : x avant, y gauche, z haut',usage,note:'Positions proposees, calculees par lancer de rayon sur export/globaleye.glb ; taille en metres [largeur, hauteur].',marquages:MA.map(q=>({...q,fichier:JM.cases[q.marquage].fichier,uv:JM.cases[q.marquage].uv}))},null,1));
console.log(L.length,'lignes',TR.length,'trappes',SA.length,'salissures',MA.length,'marquages ; echecs',JSON.stringify(echecs));const non=Object.keys(JM.cases).filter(k=>!MA.some(m=>m.marquage==k));console.log('non poses :',non.join(', '));
