// Lignes de structure, trappes, salissures et marquages poses sur la geometrie reelle (lancer de rayon). node outils/textures/structure.mjs
import fs from'fs';import{RACINE}from'./glb.mjs';import{tir,pieces,objets,triangles}from'./surface.mjs';
const T=RACINE+'textures/',JT=JSON.parse(fs.readFileSync(T+'exterieur/trappes.json')),JB=JSON.parse(fs.readFileSync(T+'exterieur/joints.json')),JM=JSON.parse(fs.readFileSync(T+'marquages/cases.json')),JS=JSON.parse(fs.readFileSync(T+'exterieur/salissures.json'));
const r5=v=>+v.toFixed(5),un=v=>{const l=Math.hypot(...v);return v.map(c=>c/l)},dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],vec=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];

// ---------------- lignes : intersection de la surface avec un plan. Cote + de la normale = haut de la bande (joints.json)
const BRUT=[];const inf=99;const li=(piecesRe,bande,p,n,u,boite={},o={})=>{n=un(n);BRUT.push({entier:o.entier,l:{pieces:piecesRe,bande,point:p.map(r5),normale:n.map(r5),u,min:[boite.x?.[0]??-inf,boite.y?.[0]??-inf,boite.z?.[0]??-inf],max:[boite.x?.[1]??inf,boite.y?.[1]??inf,boite.z?.[1]??inf]}})};
const FUS='^(CABINE_PILOTAGE|FUSELAGE_|CONE_QUEUE|APU$)';const ang=(y,z)=>({tour:[y,z]});const axe=(...a)=>({axe:un(a).map(r5)});
// ---- fuselage. Cadres places entre les hublots (pas d'environ 0,38 m), sections aux quatre jonctions, joints de toles intermediaires
const cadre=(x,b,bo)=>li(FUS,b,[x,0,0],[1,0,0],ang(0,x<-5?-.035*(x+5):0),bo);
[10.13,5.66,-1.83,-6.83].forEach(x=>cadre(x,'joint_serre'));[7.22,3.31,.80,-3.40,-5.10,-8.90].forEach(x=>cadre(x,'joint_rivets_1'));[8.755,4.10,-.76,-7.95].forEach(x=>cadre(x,'rivets_2'));
[7.985,6.35,4.88,2.52,1.61,.015,-2.22,-2.60,-3.00,-3.82,-4.30,-4.72,-5.50,-5.95,-6.40,-7.30,-7.65,-8.45,-9.30,-9.70,-10.35].forEach(x=>cadre(x,'rivets_1'));
cadre(-10.99,'joint_vis');li('^(NEZ_RADOME|CABINE_PILOTAGE)$','joint_mastic',[13.44,0,0],[1,0,0],ang(0,-.45));
[[10.52,0,'rivets_1'],[11.10,-.02,'rivets_1'],[11.52,-.10,'rivets_1'],[11.95,-.15,'joint_rivets_1'],[12.70,-.35,'rivets_1'],[13.28,-.42,'joint_vis']].forEach(([x,z,b])=>li(FUS,b,[x,0,0],[1,0,0],ang(0,z),{z:[-inf,.34]}));
[10.52,11.10].forEach(x=>li(FUS,'rivets_1',[x,0,0],[1,0,0],ang(0,0),{z:[.80,inf]}));
// toles longitudinales : recouvrements (visibles sur les photos au-dessus et au-dessous des hublots), lisses en plans rayonnants
li(FUS,'recouvrement',[0,0,.98],[0,0,1],axe(1,0,0),{x:[-5.1,10.13]});li(FUS,'recouvrement',[0,0,-.36],[0,0,1],axe(1,0,0),{x:[-5.1,10.13]});li(FUS,'joint_rivets_1',[0,0,-.98],[0,0,1],axe(1,0,0),{x:[-5.1,10.13]});
for(const z of[-.10,-.82])li(FUS,'rivets_1',[0,0,z],[0,0,1],axe(1,0,0),{x:[-5.1,10.13]});
const ray=(re,b,o,a,t,bo)=>{const e=[0,Math.sin(t*Math.PI/180),Math.cos(t*Math.PI/180)];li(re,b,o,vec(un(a),e),axe(...a),bo)};
for(const t of[12,24,34,62])for(const s of[1,-1])ray(FUS,'rivets_1',[0,0,0],[1,0,0],s*t,{x:[-5.1,10.13]});
for(const t of[22,48,68])for(const s of[1,-1])ray(FUS,t==48?'joint_rivets_1':'rivets_1',[-5.1,0,.004],[1,0,-.035],s*t,{x:[-10.99,-5.1]});ray(FUS,'recouvrement',[-5.1,0,.004],[1,0,-.035],-90,{x:[-10.99,-5.1]});
for(const t of[16,36])for(const s of[1,-1])ray(FUS,'rivets_1',[10.13,0,0],[1,0,-.03],s*t,{x:[10.13,11.6],z:[.7,inf]});
li(FUS,'rivets_1',[10.13,0,-.36],[-.03,0,1],axe(1,0,0),{x:[10.13,13.28]});li(FUS,'recouvrement',[10.13,0,-.80],[-.13,0,1],axe(1,0,0),{x:[10.13,13.44]});li(FUS,'rivets_1',[10.13,0,-.10],[.02,0,1],axe(1,0,0),{x:[10.13,11.52]});
const ZC=.30; // hauteur de la ligne de capot des nacelles
// ---- voilure et empennage
for(const[s,c]of[[1,'G'],[-1,'D']]){const A=`^AILE_${c}_(INT|MED|EXT)$`,bx=(a,b)=>s>0?[a,b]:[-b,-a];
 const long=(re,b,pts,sens=1)=>{for(let i=0;i<pts.length-1;i++){const[y0,x0]=pts[i],[y1,x1]=pts[i+1];li(re,b,[x0,s*y0,0],[(y1-y0)*sens,-s*(x1-x0)*sens,0],axe(x1-x0,s*(y1-y0),0),{y:bx(y0,y1)})}};
 const AVT=[[1.9,3.38],[6.37,.22],[9.86,-2.52],[13.67,-5.55]],ARR=[[1.9,.32],[6.37,-1.28],[9.86,-3.32],[13.67,-5.95]],entre2=k=>AVT.map(([y,x],i)=>[y,x+(ARR[i][1]-x)*k]);
 long(A,'joint_rivets_2',AVT);long(A,'joint_rivets_1',ARR);long(A,'rivets_1',entre2(.18).slice(0,3));long(A,'joint_rivets_1',entre2(.5).slice(0,3));long(A,'rivets_1',entre2(.80).slice(0,3));long(A,'rivets_1',entre2(1.22).slice(0,2));
 for(const y of[6.37,9.86])li(A,'joint_rivets_2',[0,s*y,0],[0,1,0],axe(1,0,0));for(const y of[4.20,8.10,11.60])li(A,'rivets_2',[0,s*y,0],[0,1,0],axe(1,0,0));for(const y of[2.7,3.45,4.95,5.7,7.0,7.55,8.7,9.28,10.45,11.02,12.2,12.8,13.3])li(A,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));
 li(`^WINGLET_${c}$`,'joint_vis',[0,s*14.1,-.47],[0,s*.35,1],axe(1,0,0));[-.1,.2,.5].forEach(z=>li(`^WINGLET_${c}$`,'rivets_1',[0,0,z],[0,0,1],axe(1,0,0)));li(`^WINGLET_${c}$`,'joint_vis',[-6.45,0,0],[1,0,.72],axe(-.72,0,1),{z:[-.42,inf]});
 // becs polis : joints fins et doubles rangs de rivets alternes, d'apres la photo du bord d'attaque
 for(const y of[2.72,3.05,3.60,4.1,4.65,5.15,5.65,6.8,7.45,8.05,9.4,10.05,10.7,12.0,12.55,13.1]){const j=[3.05,4.1,5.15,7.45,10.05,12.55].includes(y);li(`^BEC_${c}`,j?'joint_rivets_1':'rivets_2',[y<6.37?3.77-.76*(y-2.5):.83-.80*(y-6.37),s*y,0],[-.6,s*.8,0],axe(.8,s*.6,0))}
 for(const y of[2.8,3.3,3.8,4.9,5.4,5.9,6.9,7.6,8.1,8.7,9.2])li(`^VOLET_${c}`,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));for(const y of[10.3,10.7,11.1,11.95,12.4,12.85])li(`^AILERON_${c}`,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));li(`^AILERON_${c}`,'joint_vis',[0,s*11.5,0],[0,1,0],axe(1,0,0));
 for(const y of[3.12,3.52,4.33,4.74,5.56,5.96,6.72,7.05,7.72,8.05,8.72,9.05])li(`^SPOILER_${c}`,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));
 for(const[y,x]of[[4.52,-1.75],[7.2,-2.75],[9.53,-4.1]])li(`^RAIL_(FIXE|VOLET)_${c}`,'joint_vis',[x+.45,s*y,0],[1,0,0],axe(0,1,0),{y:bx(y-.3,y+.3)}),li(`^RAIL_(FIXE|VOLET)_${c}`,'joint_vis',[x-.5,s*y,0],[1,0,0],axe(0,1,0),{y:bx(y-.3,y+.3)});
 // plan horizontal
 const S=`^STAB_${c}_(INT|EXT)$`,SA=[[.30,-10.75],[4.75,-14.55]],SB=[[.30,-12.15],[4.75,-15.15]];long(S,'joint_rivets_1',SA);long(S,'joint_rivets_1',SB);for(const k of[.36,.68])long(S,'rivets_1',SA.map(([y,x],i)=>[y,x+(SB[i][1]-x)*k]));li(S,'joint_rivets_2',[0,s*2.45,0],[0,1,0],axe(1,0,0));for(const y of[.75,1.3,1.88,3.0,3.55,4.1])li(S,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));for(const y of[.9,1.4,1.95,2.5,3.0,3.5,4.0])li(`^PROFONDEUR_${c}$`,'rivets_1',[0,s*y,0],[0,1,0],axe(1,0,0));for(const y of[.8,1.3,1.85,2.35,2.9,3.4,3.9])li(`^BA_STAB_${c}$`,[1.3,2.35,3.4].includes(y)?'joint_rivets_1':'rivets_2',[0,s*y,0],[0,1,0],axe(1,0,0));for(const z of[3.1,3.75,4.6,5.1])li(`^DERIVE_AUX_${c}$`,'rivets_1',[0,0,z],[0,0,1],axe(1,0,0));
 // ---- nacelles, d'apres les photos : trois anneaux, ligne de capot a mi-hauteur, charniere haute, joint bas
 const ny=s*2.35,nz=.44,N=`^NACELLE_${c}_`,ent=`^NACELLE_${c}_ENTREE$`,cap=`^NACELLE_${c}_CAPOT$`,inv=`^NACELLE_${c}_INVERSEUR$`;const tr=(x,b,re=N,bo)=>li(re,b,[x,0,0],[1,0,0],ang(ny,nz),bo);
 tr(-4.185,'joint_rivets_1');tr(-4.915,'joint_capot');tr(-6.515,'joint_capot');tr(-4.40,'rivets_1',ent);tr(-4.80,'rivets_2',ent);tr(-5.02,'rivets_1',cap);tr(-5.86,'rivets_1',cap);tr(-6.42,'rivets_1',cap);tr(-6.64,'joint_rivets_1',inv);tr(-7.90,'rivets_1',inv);tr(-8.08,'joint_rivets_1',inv);tr(-8.28,'joint_simple',`^NACELLE_${c}_TUYERE$`);
 const ext=bx(2.35,inf);li(cap,'joint_capot',[0,0,ZC],[0,0,1],axe(1,0,0),{y:ext});li(cap,'charniere',[0,ny-s*.35,0],[0,1,0],axe(1,0,0),{z:[nz,inf]});li(`^NACELLE_${c}_(CAPOT|INVERSEUR)$`,'joint_simple',[0,ny,0],[0,1,0],axe(1,0,0),{z:[-inf,nz]});for(const z of[.98,-.12])li(cap,'rivets_1',[0,0,z],[0,0,1],axe(1,0,0),{y:ext});
 li(ent,'joint_rivets_1',[0,0,nz],[0,0,1],axe(1,0,0));for(const a of[.785,2.356])li(`^NACELLE_${c}_LEVRE$`,'joint_rivets_1',[0,ny,nz],[0,Math.cos(a),Math.sin(a)],axe(1,0,0));
 for(const[x,b]of[[-5.2,'rivets_1'],[-6.0,'joint_vis'],[-6.8,'rivets_1'],[-7.6,'joint_vis'],[-8.4,'rivets_1'],[-8.9,'joint_vis']])li(`^PYLONE_${c}$`,b,[x,0,0],[1,0,0],axe(0,1,0));
 // ailettes ventrales : rang parallele au bord bas, comme sur la photo
 for(const x of[-6.2,-6.75,-7.4,-7.95])li(`^QUILLE_${c}$`,'rivets_1',[x,0,0],[1,0,0],axe(0,0,1));li(`^QUILLE_${c}$`,'joint_vis',[-6.6,0,-1.47],[-.12,0,1],axe(1,0,.12));
 for(const z of[1.52,2.05])li(`^MAT_(AV|AR)_${c}$`,z<2?'joint_vis':'rivets_1',[0,0,z],[0,0,1],axe(1,0,0));for(const[x,z]of[[4.75,1.40],[5.95,2.19]])li(`^CONTREFICHE_${c}$`,'joint_vis',[x,0,z],[.8,0,.6],axe(0,1,0));
 for(const[n,x]of[['AV',6.38],['AR',.60]])for(const d of[-.55,0,.55])li(`^CARENAGE_MAT_${n}_${c}$`,d?'joint_vis':'joint_vis_2',[x+d,0,0],[1,0,0],axe(0,1,0));}
// ---- derive : longerons paralleles au bord d'attaque, nervures, panneau de pied brise (photo)
const DH='^DERIVE_(BAS|HAUT)$',DE=(b,x,o)=>li(DH,b,[x,0,2.43],[1.9,0,1.75],axe(-1.75,0,1.9),o);li(DH,'joint_rivets_2',[0,0,2.43],[0,0,1],axe(1,0,0));for(const z of[1.05,1.35,1.75,2.1,2.85,3.25,3.65,4.05])li(DH,'rivets_1',[0,0,z],[0,0,1],axe(1,0,0));
DE('joint_rivets_1',-8.45);DE('rivets_1',-9.0);DE('joint_rivets_1',-9.55);DE('rivets_1',-10.1);DE('joint_vis',-10.75);
for(const z of[1.2,1.5,1.85,2.2,2.55,2.9,3.25,3.6])li('^GOUVERNE_DIRECTION$','rivets_1',[0,0,z],[0,0,1],axe(1,0,0));for(const z of[2.6,2.9,3.2,3.5,3.85,4.15])li('^BA_DERIVE$',[2.9,3.5].includes(z)?'joint_rivets_1':'rivets_2',[-7.65-1.24*(z-2.4),0,z],[-.78,0,.63],axe(.63,0,.78));for(const x of[-10.6,-11.1,-12.4,-13.2])li('^BULBE_EMPENNAGE$',x==-11.1||x==-12.4?'joint_vis':'rivets_1',[x,0,0],[1,0,0],ang(0,4.5));li('^BULBE_EMPENNAGE$','joint_vis',[0,0,4.62],[0,0,1],axe(1,0,0),{x:[-12.4,-10.0]});
li('^PRISE_DORSALE$','joint_vis',[-6.35,0,0],[1,0,0],ang(0,1.2));li('^PRISE_DORSALE$','rivets_1',[-7.1,0,0],[1,0,0],ang(0,1.2));
// ---- carenage ventral : panneaux composites visses, ecartes des capteurs et des lance-leurres
const K='^KARMAN$';for(const x of[5.45,4.72,3.35,2.10,.55,-2.05,-3.38,-5.25,-6.15])li(K,'joint_vis_2',[x,0,0],[1,0,0],ang(0,-.6));for(const x of[2.75,1.35,-2.72])li(K,'joint_peint',[x,0,0],[1,0,0],ang(0,-.6));
li(K,'joint_vis_2',[0,0,-.93],[0,0,1],axe(1,0,0),{x:[-3.38,inf]});li(K,'joint_vis',[0,0,-1.08],[0,0,1],axe(1,0,0),{x:[-6.15,-5.25]});for(const y of[.86,-.86])li(K,'joint_vis_2',[0,y,0],[0,Math.sign(y),0],axe(1,0,0),{z:[-inf,-1.45],x:[-5.25,inf]});
// ---- radar dorsal : modules d'antenne (axe incline) ; radome ventral
const pe=-.0725;for(let k=1;k<8;k++)li('^RADAR_ANTENNE_[GD]$',k%2?'joint_peint':'joint_simple',[-1.76+k*.934,0,3.0],[1,0,pe],axe(0,0,1));li('^RADAR_(AV|CENTRE)$','joint_antenne',[5.86,0,2.75],[1,0,pe],axe(0,0,1));li('^RADAR_(AR|CENTRE)$','joint_antenne',[-1.85,0,3.32],[1,0,pe],axe(0,0,1));for(const x of[4.0,1.98,.1])li('^RADAR_CENTRE$','joint_vis',[x,0,3.03],[1,0,pe],axe(0,0,1));li('^RADAR_AV$','joint_antenne',[6.45,0,2.7],[1,0,pe],axe(0,0,1));li('^RADAR_AR$','joint_antenne',[-2.45,0,3.4],[1,0,pe],axe(0,0,1));
for(const[x,b]of[[2.9,'joint_vis'],[4.35,'joint_simple'],[5.45,'joint_vis_2'],[6.75,'joint_peint']])li('^RADOME_VENTRAL$',b,[x,0,0],[1,0,0],ang(0,-1.6));li('^RADOME_VENTRAL$','joint_vis_2',[0,0,-1.95],[0,0,1],axe(1,0,0),{x:[4.35,6.75]});
li('^CARENAGE_EO$','joint_vis',[9.35,0,0],[1,0,0],ang(0,-1.2));li('^EMBASE_EO$','joint_vis',[10.0,0,0],[1,0,0],ang(0,-1.2));
for(const{l}of BRUT)if(!pieces(new RegExp(l.pieces)).length)console.log('LIGNE SANS PIECE',l.pieces);

// ---------------- pose d'une image : haut = direction voulue vers le haut de l'image
const echecs=[];var pose=(re,de,dir,haut,taille,o={})=>{const h=tir(new RegExp(re),de,un(dir),o.mat);if(!h){echecs.push([re,de.join(' ')]);return null}const n=h.n;let v=haut.map((c,i)=>c-n[i]*dot(haut,n));v=un(v);let u=vec(v,n);if(o.u&&dot(u,o.u)<0)u=u.map(c=>-c);return{piece:h.piece,centre:h.p.map(r5),axe_u:u.map(r5),axe_v:v.map(r5),normale:n.map(r5),taille:taille.map(r5),profondeur:o.prof??.06}};
const GD=[[1,'G'],[-1,'D']],HZ=[0,0,1],AV=[1,0,0];const flanc=(re,x,z,s,taille,o)=>pose(re,[x,s*6,z],[0,-s,0],HZ,taille,o),dessous=(re,x,y,taille,o)=>pose(re,[x,y,-6],[0,0,1],AV,taille,o),dessus=(re,x,y,taille,o)=>pose(re,[x,y,7],[0,0,-1],AV,taille,o);

const TR=[],SA=[],MA=[];const tr=(cas,p)=>{if(!p)return;p.taille=[...JT.cases[cas].pose_m];TR.push({trappe:cas,...p})},sa=(b,p,op=.6)=>p&&SA.push({salissure:b,opacite:op,...p}),ma=(m,p)=>p&&MA.push({marquage:m,...p});
// coulure : part du point touche (tir de 'de' vers 'dir') et s'etend sur L metres dans la direction 'vers', largeur l
let grn=17;const hasard=()=>{grn=(grn*16807)%2147483647;return grn/2147483647};
const coule=(b,re,de,dir,vers,L,l,op,avance=0,prof=.12)=>{const a=tir(new RegExp(re),de,un(dir));if(!a){echecs.push(['coulure '+b,re,de.join(' ')]);return}const u=un(vers.map((c,i)=>c-a.n[i]*dot(vers,a.n))),m=L/2+avance;const p=pose(re,de.map((c,i)=>c+u[i]*m),dir,vec(a.n,u),[L,l],{prof});if(p){p.axe_u=u.map((c,i)=>c-p.normale[i]*dot(u,p.normale));p.axe_u=un(p.axe_u).map(r5);if(hasard()<.5)p.axe_v=p.axe_v.map(v=>-v);sa(b,p,op)}};
// x du bord avant d'une gouverne a l'envergure y (vu de dessus si z>0)
const bord=(re,y,z,x0,x1)=>{for(let x=x0;x>x1;x-=.03)if(tir(new RegExp(re),[x,y,z],[0,0,-Math.sign(z)]))return x-.03;return x0};
const COUL=['coulures_a','coulures_b','coulures_c'],TV=[-.75,0,-.66],BASV=[-.10,0,-1];let nc=0;const sy0=y=>S0*y;let S0=1;const tm=k=>JM.cases[k].taille;const F='^(CABINE_PILOTAGE|FUSELAGE_|CONE_QUEUE|APU$)';

const kxs=(y,k=0)=>{const I=T=>{for(let i=0;i<3;i++)if(y<=T[i+1][0])return T[i][1]+(T[i+1][1]-T[i][1])*(y-T[i][0])/(T[i+1][0]-T[i][0])},a=I([[1.9,3.38],[6.37,.22],[9.86,-2.52],[13.67,-5.55]]),b=I([[1.9,.32],[6.37,-1.28],[9.86,-3.32],[13.67,-5.95]]);return a+(b-a)*k};

// ---------------- obstacles : sommets des accessoires montes sur la peau (capteurs, antennes, phares, vitres, grilles...)
const case3=(x,y,z)=>Math.floor(x*4)+','+Math.floor(y*4)+','+Math.floor(z*4);
const grille=()=>{const M=new Map();return{met(p,q){const k=case3(...p);(M.get(k)??M.set(k,[]).get(k)).push([p,q])},*pres(c,r){const a=c.map(v=>Math.floor((v-r)*4)),b=c.map(v=>Math.floor((v+r)*4));for(let i=a[0];i<=b[0];i++)for(let j=a[1];j<=b[1];j++)for(let k=a[2];k<=b[2];k++)for(const e of M.get(i+','+j+','+k)??[])yield e}}};
const ACC=/^(HUBLOT_|GRILLE_|SORTIE_RONDE|VITRE_|CADRE_PORTE|PORTE_PRINC|ISSUE_|POIGNEES_|OUIES_|DRAIN_|PRISE_DERIVE|PRISE_RADAR|RADOME_LATERAL|DETECTEUR_|LANCE_|SATCOM|ANTENNE_|DEPERDITEURS|FEU_|BANDE_FORM|PHARE_R|VERRE_PHARE|PITOT|GIROU|SONDE_|EO_|BANDES_PARA)/;
const GA=grille();for(const o of objets.values())if(ACC.test(o.nom))for(const p of o.prims())for(const v of p.v)GA.met(v,o.nom);
const local=(p,c)=>{const d=c.map((v,i)=>v-p.centre[i]);return[dot(d,p.axe_u),dot(d,p.axe_v),dot(d,p.normale)]};
const touche=(p,G,m,nm=.16)=>{const S=new Set();for(const[c,q]of G.pres(p.centre,Math.hypot(...p.taille)/2+m)){const[a,b,n]=local(p,c);if(Math.abs(a)<p.taille[0]/2+m&&Math.abs(b)<p.taille[1]/2+m&&Math.abs(n)<nm)S.add(q)}return S};
const DOS=[0,1,0];const conflits=[];
// trappe : verifie les accessoires et les autres trappes. o.libre = pose volontaire autour d'un accessoire
const croise=(p,q,m=0)=>{for(const[a,b]of[[p,q],[q,p]])for(const i of[-1,0,1])for(const j of[-1,0,1]){const c=a.centre.map((v,k)=>v+a.axe_u[k]*i*a.taille[0]/2+a.axe_v[k]*j*a.taille[1]/2),[u,v,n]=local(b,c);if(Math.abs(u)<b.taille[0]/2+m&&Math.abs(v)<b.taille[1]/2+m&&Math.abs(n)<.2)return true}return false};
const tp=(cas,p,o={})=>{if(!p)return;if(o.piece)p.piece=o.piece;p.taille=[...JT.cases[cas].pose_m];if(!o.libre){const S=touche(p,GA,-.015);for(const q of TR)if(!q.libre&&croise(p,q,-.03))S.add('trappe '+q.trappe);if(S.size)conflits.push(cas+' '+p.centre.map(v=>v.toFixed(2))+' : '+[...S].join(' '))}TR.push({trappe:cas,...p,libre:o.libre})};

// ---------------- trappes. (photo) = place d'apres les photos ; le reste est plausible mais invente
const TF=[];for(const[s,c]of GD){S0=s;const f=(cas,x,z,o={})=>{const p=flanc(F,x,z,s,[1,1],{prof:.12,...o});tp(cas,p,o);TF.push([s,x,z,...JT.cases[cas].pose_m])};
 // nez : porte de baie avionique delimitee par les joints et deux genouilleres (photo), visite ovale haute (photo), petites trappes basses (photo)
 for(const x of[12.20,12.55])tp('loquet_nez',flanc(F,x,-.80+.13*(x-10.13),s,[1,1]),{libre:1});f('visite_nez_330x470',11.735,-.90);f('panneau_avionique_460x420',12.33,-.80);f('trappe_oxygene_170x130',12.93,-.80);tp('plaque_statique_110',flanc(F,11.30,-.52,s,[1,1]));
 f(s>0?'panneau_vis_200x150':'trappe_oxygene_170x130',10.81,-.58);f(s>0?'panneau_vis_200x150':'trappe_service_300x360',8.37,-.59);f('panneau_vis_300x200',7.60,-.59);f(s>0?'panneau_340x240':'trappe_loquets_400x260',6.78,-.59);if(s<0)f('panneau_340x240',9.60,-.59);
 for(const x of[3.705,.405,-1.49])f('trappe_visite_150x110',x,-.235);f('panneau_vis_200x150',-4.51,.16);if(s>0)f('porte_soute_700x1000',-3.94,.03,{prof:.3});else f('trappe_loquets_400x260',-3.90,.16);
 f('trappe_loquets_400x260',-6.39,.20);f('prise_naca_260x120',-6.62,.66,{u:[-1,0,0],prof:.1});if(s>0){f('grille_vissee_440x230',-6.25,-.22);f('trappe_3_loquets_340x130',-6.78,-.20)}else{f('panneau_vis_300x200',-6.25,-.22);f('trappe_visite_150x110',-6.62,-.22)}
 f('panneau_vis_200x150',-7.80,.20);f('ovale_vis_260x160',-9.10,.12);f('trappe_service_300x360',-10.02,.12);tp('panneau_rond_verrou_110',flanc(F,-9.50,-.16,s,[1,1]));
 // hublots : couronne de rivets (photo)
 for(const x of[8.365,7.605,6.835,5.255,4.495,3.705,2.925,2.025,1.195,.405,-.375,-1.155].concat(s<0?[9.145]:[])){const p=flanc('^(FUSELAGE_|HUBLOT_|ISSUE_)',x,.29,s,[1,1],{prof:.14});tp('entourage_hublot',p,{libre:1,piece:s<0&&x==2.025?'ISSUE_SECOURS':x>5.66?'FUSELAGE_AV':'FUSELAGE_CENTRE'})}
 // dessous du fuselage
 for(const[cas,x,y]of[['panneau_vis_200x150',8.75,.55],['rond_vis_140',11.5,.36],['trappe_visite_150x110',7.35,.42],['point_levage_70',9.35,.62],['trappe_visite_150x110',10.32,.55]])tp(cas,dessous(F,x,s*y,[1,1],{prof:.1}));
 for(const x of[12.10,-7.05])tp('masse_30',dessous(F,x,s*.30,[1,1]));
 // carenage ventral
 const K='^KARMAN$',k=(cas,x,y)=>tp(cas,dessous(K,x,s*y,[1,1],{prof:.12}));k('panneau_340x240',3.05,1.22);k('panneau_vis_300x200',1.72,.43);k('trappe_loquets_400x260',.95,.44);k('trappe_loquets_400x260',-2.38,.45);k('panneau_340x240',-3.05,.45);k('panneau_vis_200x150',-4.86,.42);k('panneau_vis_300x200',2.42,1.25);k('ovale_vis_260x160',.95,1.22);k('trappe_visite_150x110',-3.05,1.12);k('drain_ouies_120x60',-2.60,.98);k('purge_40',2.0,.35);k('purge_40',-3.4,.25);k('masse_30',-2.2,1.10);
 tp(s>0?'trappe_loquets_400x260':'carburant_pression_220',flanc(K,5.08,-1.17,s,[1,1],{prof:.12}));if(s<0)tp('masse_30',flanc(K,4.80,-1.17,s,[1,1]));tp('panneau_vis_200x150',flanc(K,3.0,-.76+.02,s,[1,1],{prof:.1}));tp('panneau_long_620x170',flanc(K,-2.70+.0,-1.10,s,[1,1],{prof:.12}));
 {const n=un([-.21,s*.65,-.53]),v=un(HZ.map((q,i)=>q-n[i]*n[2]));tp('cadre_lance_leurres',{piece:'KARMAN',centre:[-4.01,s*1.35,-1.39],axe_u:vec(v,n).map(r5),axe_v:v.map(r5),normale:n.map(r5),taille:[1,1],profondeur:.40},{libre:1})}
 // nacelle : anneau, capot a verrous (photo), portes d'inverseur a decrochement (photo)
 const N='^NACELLE_'+c+'_(CAPOT|ENTREE|INVERSEUR)$',nr=(x,a,haut,o)=>pose(N,[x,s*(2.35+3*Math.cos(a)),.44+3*Math.sin(a)],[0,-s*Math.cos(a),-Math.sin(a)],haut,[1,1],{prof:.25,...o});
 for(const a of[1.02,-1.02])tp('porte_inverseur',nr(-7.36,a,[0,s*Math.sin(Math.abs(a)),-Math.sign(a)*Math.cos(a)],{u:[-1,0,0]}),{libre:1});
 for(const x of[-5.14,-5.43,-5.72,-6.01,-6.30]){const p=nr(x,Math.asin(-.14/.86),HZ);if(p&&!touche({...p,taille:[.06,.20]},GA,.0).size)tp('verrou_capot',p,{libre:1})}
 tp('trappe_huile_200x160',flanc(N,-6.07,.66,s,[1,1],{prof:.08}));tp('trappe_oxygene_170x130',flanc(N,-5.40,.70,s,[1,1],{prof:.08}));tp('ouies_300x160',flanc(N,-7.02,.12,s,[1,1],{prof:.08}));tp('panneau_vis_200x150',nr(-5.45,-.80,HZ));tp('trappe_visite_150x110',nr(-6.12,-.85,HZ));tp('drain_ouies_120x60',dessous(N,-6.25,s*2.58,[1,1]));tp('purge_40',dessous(N,-5.0,s*2.55,[1,1]));tp('purge_40',dessous(N,-6.05,s*2.20,[1,1]));tp('panneau_vis_200x150',flanc(N,-4.55,.80,s,[1,1]));
 // voilure : trappes de visite des reservoirs entre nervures, alignees sur les longerons
 const A='^AILE_'+c+'_(INT|MED|EXT)$',kx=(y,k)=>{const I=(T)=>{for(let i=0;i<3;i++)if(y<=T[i+1][0])return T[i][1]+(T[i+1][1]-T[i][1])*(y-T[i][0])/(T[i+1][0]-T[i][0])};const a=I([[1.9,3.38],[6.37,.22],[9.86,-2.52],[13.67,-5.55]]),b=I([[1.9,.32],[6.37,-1.28],[9.86,-3.32],[13.67,-5.95]]);return a+(b-a)*k};
 const al=(y,sens,k=.34)=>{const d=kx(y+.05,k)-kx(y-.05,k);return un([.1,-s*d,0])},sa2=(cas,y,k,haut=false)=>tp(cas,pose(A,[kx(y,k),s*y,haut?7:-6],[0,0,haut?-1:1],al(y,1,k),[1,1],{prof:.06}));
 for(const y of[3.07,3.82,4.57,5.32,6.03,6.68,7.27,7.82,8.40])sa2('ovale_reservoir_460x270',y,.34);for(const y of[3.07,4.57,5.32])sa2('ovale_reservoir_460x270',y,.65);sa2('ovale_vis_260x160',4.0,.76);for(const y of[6.68,7.27,7.82])sa2('ovale_vis_260x160',y,.65);for(const y of[8.99,9.57,10.15,10.73,11.31,11.90,12.50,13.05])sa2('ovale_vis_260x160',y,.44);
 for(const[y,k]of[[3.25,.90],[4.80,.90],[7.1,.92],[9.1,.86]])sa2('purge_40',y,k);sa2('point_levage_70',6.20,.09);sa2('masse_30',9.95,.30);sa2('masse_30',2.30,.72);sa2('panneau_vis_200x150',5.32,.90);sa2('trappe_visite_150x110',3.82,.92);sa2('panneau_vis_200x150',2.42,1.12);
 sa2('bouchon_carburant_90',8.45,.65,true);for(const y of[3.07,4.57])sa2('panneau_vis_200x150',y,1.10,true);sa2('trappe_visite_150x110',10.73,.45,true);sa2('trappe_visite_150x110',12.50,.45,true);
 for(const[x,y]of[[.54,3.55],[-.565,5.75]])tp('embase_antenne_430x130',pose(A,[x,s*y,-6],[0,0,1],DOS,[1,1]),{libre:1});tp('embase_antenne_230x90',pose(A,[1.5,s*2.35,-6],[0,0,1],DOS,[1,1]),{libre:1});tp('embase_antenne_230x90',pose(F,[8.34,s*.65,-6],[0,0,1],DOS,[1,1]),{libre:1});
 // empennage
 const S='^STAB_'+c+'_(INT|EXT)$';for(const[y,x]of[[1.02,-11.95],[2.17,-12.85],[3.28,-13.75]])tp(y<2?'panneau_vis_200x150':'trappe_visite_150x110',dessous(S,x,s*y,[1,1]));
 const D='^DERIVE_(BAS|HAUT)$';for(const[cas,x,z]of[['panneau_340x240',-6.95,1.20],['panneau_vis_200x150',-8.27,1.93],['trappe_visite_150x110',-9.22,1.12],['trappe_visite_150x110',-10.28,2.27],['panneau_vis_200x150',-9.57,2.15],['trappe_visite_150x110',-11.36,3.45]])tp(cas,flanc(D,x,z,s,[1,1]));}
// plan de symetrie : embases d'antennes, queue, ventre
for(const x of[7.36,3.04,-1.22,-3.15,-4.865])tp('embase_antenne_430x130',pose(F,[x,0,7],[0,0,-1],DOS,[1,1]),{libre:1});for(const x of[8.35,-2.20,-4.15])tp('embase_antenne_230x90',pose(F,[x,0,7],[0,0,-1],DOS,[1,1]),{libre:1});
for(const[x,re]of[[8.185,F],[11.24,F],[1.265,'^KARMAN$'],[-.815,'^KARMAN$'],[-3.625,'^KARMAN$']])tp('embase_antenne_430x130',pose(re,[x,0,-6],[0,0,1],DOS,[1,1]),{libre:1});
tp('trappe_queue_1500x620',pose(F,[-9.32,0,-6],[0,0,1],DOS,[1,1],{prof:.34}));tp('trappe_loquets_400x260',dessous(F,7.72,0,[1,1],{prof:.1}));tp('purge_40',dessous(F,-7.2,0,[1,1]));
tp('entourage_porte',flanc('^PORTE_PRINCIPALE$',9.595,.055,1,[1,1],{prof:.55}),{libre:1,piece:'FUSELAGE_AV'});tp('entourage_issue',flanc('^(ISSUE_SECOURS|HUBLOT_D8)$',2.045,.29,-1,[1,1],{prof:.30}),{libre:1,piece:'FUSELAGE_CENTRE'});
tp('bouton_porte_60',flanc('^PORTE_PRINCIPALE$',9.40,.32,1,[1,1]),{libre:1});

// ---------------- decoupe des lignes : elles s'arretent au bord des trappes et des capteurs, comme de vraies toles
const jointFort=b=>!/^rivets/.test(b);const bandeDe=l=>l.bande;
const echant=l=>{const re=new RegExp(l.pieces),E=[];for(const o of pieces(re))for(const t of triangles(o)){const V=[t.a,t.b,t.c],d=V.map(p=>dot(p.map((v,i)=>v-l.point[i]),l.normale));for(let i=0;i<3;i++){const j=(i+1)%3;if((d[i]<0)==(d[j]<0))continue;const q=d[i]/(d[i]-d[j]);V[i]&&E.push([V[i].map((v,k)=>v+(V[j][k]-v)*q),t])}}
 // segments : chaque triangle coupe donne deux points consecutifs, on intercale tous les 25 mm
 const R=[];for(let i=0;i+1<E.length;i++){const[a,ta]=E[i],[b,tb]=E[i+1];if(ta!==tb)continue;const L=Math.hypot(...a.map((v,k)=>v-b[k])),n=Math.max(1,Math.ceil(L/.025));for(let k=0;k<=n;k++)R.push(a.map((v,q)=>v+(b[q]-v)*k/n))}return R.filter(p=>p.every((v,k)=>v>=l.min[k]-1e-6&&v<=l.max[k]+1e-6))};
const OBS=[];const boite=(p,m)=>{const e=[0,1,2].map(k=>Math.abs(p.axe_u[k])*(p.taille[0]/2+m)+Math.abs(p.axe_v[k])*(p.taille[1]/2+m)+Math.abs(p.normale[k])*.10);return{min:p.centre.map((v,k)=>v-e[k]),max:p.centre.map((v,k)=>v+e[k]),p,m}};
for(const q of TR)if(!q.libre)OBS.push(boite(q,-.022));for(const q of TR)if(q.trappe=='cadre_lance_leurres')OBS.push({...boite(q,.0),p:null});
for(const o of objets.values())if(/^(DETECTEUR_|LANCE_|RADOME_LATERAL|POIGNEES_|OUIES_NAC|GRILLE_AR|SORTIE_RONDE|FEU_AILE|PHARE_ROULAGE|BANDE_FORM_FUS)/.test(o.nom)){const G=o.nom.startsWith('POIGNEES')?null:0;if(G===null)continue;let a=[9e9,9e9,9e9],b=[-9e9,-9e9,-9e9];for(const p of o.prims())for(const v of p.v)for(let k=0;k<3;k++){a[k]=Math.min(a[k],v[k]);b[k]=Math.max(b[k],v[k])}const m=/^(DETECT|LANCE)/.test(o.nom)?.05:.015;OBS.push({min:a.map(v=>v-m),max:b.map(v=>v+m),p:null})}
const dans=(p,o)=>p.every((v,k)=>v>o.min[k]&&v<o.max[k])&&(!o.p||(()=>{const[a,b]=local(o.p,p);return Math.abs(a)<o.p.taille[0]/2+o.m&&Math.abs(b)<o.p.taille[1]/2+o.m})());
const L=[],GL=grille();for(const{l,entier}of BRUT){let R=[{l,E:echant(l)}];if(!R[0].E.length){if(/^joint_(rivets_1|capot)$/.test(l.bande)&&/NACELLE/.test(l.pieces))L.push(l);else console.log('LIGNE VIDE',l.pieces,l.bande,l.point.join(' '));continue}// les joints poses juste au raccord de deux pieces ne coupent aucun triangle
 if(!entier)for(const o of OBS){const N=[];for(const r of R){if(!r.E.some(p=>dans(p,o))){N.push(r);continue}
  // soustraction d'une boite : on retient seulement les morceaux qui contiennent vraiment de la ligne
  let reste={min:[...r.l.min],max:[...r.l.max]},E=r.E;const ordre=[0,1,2].sort((a,b)=>Math.abs(l.normale[a])-Math.abs(l.normale[b]));
  const libre=[1,2,0].filter(k=>Math.abs(l.normale[k])<.9);const axes=Math.abs(l.normale[0])>.9?[1,2]:[0,...libre.filter(k=>k)];
  for(const k of axes){const cote=k==1&&Math.abs(l.normale[0])>.9;const lo=cote&&o.min[1]>0?0:cote&&o.max[1]<0?-99:o.min[k],hi=cote&&o.min[1]>0?99:cote&&o.max[1]<0?0:o.max[k];
   for(const[a,b]of[[reste.min[k],lo],[hi,reste.max[k]]]){if(b-a<.04)continue;const mn=[...reste.min],mx=[...reste.max];mn[k]=Math.max(a,reste.min[k]);mx[k]=Math.min(b,reste.max[k]);const e=E.filter(p=>p.every((v,q)=>v>=mn[q]-1e-6&&v<=mx[q]+1e-6));if(e.length>4)N.push({l:{...r.l,min:mn.map(r5),max:mx.map(r5)},E:e})}
   reste.min[k]=Math.max(reste.min[k],lo);reste.max[k]=Math.min(reste.max[k],hi);if(k!=1||!cote)break;}
 }R=N}
 for(const r of R){L.push(r.l);for(const p of r.E)GL.met(p,jointFort(l.bande)?1:0)}}

// ---------------- marquages. md = petit texte technique : cherche tout seul la place la plus proche sans joint, trappe ni accessoire dessous
const mf=(m,p)=>{if(p)MA.push({marquage:m,...p,fixe:1})};
const cout=(p,cle)=>{let c=0;for(const[q,g]of GL.pres(p.centre,Math.hypot(...p.taille)/2+.01)){const[a,b,n]=local(p,q);if(Math.abs(a)<p.taille[0]/2*.94+.004&&Math.abs(b)<p.taille[1]/2*.8+.004&&Math.abs(n)<.1)c+=g?1:.12}c+=touche(p,GA,.012).size*60;for(const q of TR)if(!/^entourage|cadre_lance|porte_inverseur/.test(q.trappe)&&croise(p,q,-.012))c+=40;for(const q of MA)if(croise(p,q,.012))c+=80;return c};
const DEP=[];for(let i=-6;i<=6;i++)for(let j=-6;j<=6;j++)DEP.push([i*.035,j*.03]);DEP.sort((a,b)=>Math.hypot(...a)-Math.hypot(...b));
// Luke, 28/12/2026 : trop de consignes, et trop grosses. PETIT : taille des consignes par rapport a la planche ; OTES : plus posees ; AU_PLUS : nombre par cote.
const PETIT=.55,OTES=/^(repere_\d+|masse|visite_reservoir|purge_carburant|ne_pas_pousser|gaz_chauds|ne_pas_obstruer|batterie|hydraulique|soute|detecteur_\w+|leurres_securite|chargeur_leurres|drain|vidange|azote|air_parc|acces_apu|inverseur|capot_verrous|demarrage_air|charge_plancher|balise|gouverne_mobile|bec_mobile|optique|ne_pas_marcher_ici_bord|stabilisateur|enregistreur)$/,AU_PLUS={volets:1,ne_pas_marcher:2,sonde_chaude:1},poses={};
const genes=[];const md=(m,fait,taille)=>{if(OTES.test(m))return;const n=poses[m]=(poses[m]??0)+1;if(AU_PLUS[m]&&n>AU_PLUS[m])return;const t=(taille??tm(m)).map(v=>v*PETIT);let best=null;for(const[a,b]of DEP){const p=fait(a,b,t);if(!p)continue;const c=cout(p)+Math.hypot(a,b)*3;if(!best||c<best.c)best={c,p};if(c<.7)break}if(!best){echecs.push([m]);return}if(best.c>8)genes.push(m+' '+best.p.centre.map(v=>v.toFixed(2))+' '+best.c.toFixed(1));MA.push({marquage:m,...best.p})};
{const n0=echecs.length;for(const[s,c]of GD){for(const k in poses)delete poses[k];const fl=(m,re,x,z,t,o={})=>md(m,(a,b,q)=>{const e=echecs.length,p=flanc(re,x+a,z+b,s,q,{prof:.08,...o});echecs.length=e;return p},t),ds=(m,re,x,y,t,o={})=>md(m,(a,b,q)=>{const e=echecs.length,p=dessous(re,x+b,s*(y+a),q,{prof:.07,...o});echecs.length=e;return p},t),du=(m,re,x,y,t,o={})=>md(m,(a,b,q)=>{const e=echecs.length,p=dessus(re,x+b,s*(y+a),q,{prof:.07,...o});echecs.length=e;return p},t);
 const A='^AILE_'+c+'_(INT|MED|EXT)$',N='^NACELLE_'+c+'_(CAPOT|ENTREE|INVERSEUR)$',K='^KARMAN$';
 // grands marquages : exactement ceux d'avant
 mf('code_derive',flanc('^DERIVE_',-9.75,3.55,s,[1.10,.275],{prof:.08}));mf(s>0?'drapeau_gauche':'drapeau_droit',flanc('^DERIVE_',-9.35,2.96,s,[.66,.44],{prof:.08}));mf('numero_serie',flanc('^DERIVE_',-9.25,1.55,s,[.60,.15],{prof:.08}));
 mf('cocarde',flanc(F,-3.02,.24,s,[.85,.85],{prof:.16}));mf('cocarde',dessous(A,-2.12,s*8.62,[.80,.80],{prof:.08}));mf('titre_armee',flanc(F,s>0?4.0:5.25,.82,s,[4.6,.2875],{prof:.14}));mf('insigne_fictif',flanc('^CABINE_PILOTAGE$',10.45,.02,s,[.42,.42],{prof:.10}));
 mf('ligne_rouge_danger',(()=>{const p=flanc(N,-4.985,.44,s,[1.40,.045],{prof:.45});if(!p)return null;p.axe_u=[0,0,1];p.axe_v=[1,0,0];return p})());mf('anneau_statique',flanc(F,11.30,-.52,s,tm('anneau_statique')));mf('repere_levage',dessous(A,.55,s*6.05,tm('repere_levage')));mf('chiffre_train',flanc('^TRAPPE_JAMBE_'+c+'$',-.86,-1.55,s,tm('chiffre_train')));
 // nez et fuselage
 fl('sonde_chaude',F,12.42,-.17);fl('sonde_chaude',F,13.02,-.29,[.30,.075]);fl('prise_statique',F,11.30,-.73,[.30,.075]);fl('acces_avionique',F,12.33,-.38);fl('ne_pas_pousser',F,11.30,.18);fl('radome_peinture','^NEZ_RADOME$',13.72,-.45,[.36,.09]);fl('danger_radar',F,5.0,1.10,[.56,.14],{prof:.1});fl(s>0?'interphone':'oxygene',F,10.81,-.44);fl(s>0?'air_parc':'azote',F,12.93,-.95,s>0?[.26,.065]:undefined);
 fl('batterie',F,7.60,-.42);if(s<0){fl('eau_potable',F,8.37,-.31);fl('hydraulique',F,6.78,-.40)}else fl('soute',F,-3.94,.44);fl('ne_pas_obstruer',F,-5.75,-.33);fl('gaz_chauds',F,-7.15,-.56);fl('acces_apu',F,-10.02,.37,[.32,.08]);fl('danger_apu',F,-10.60,.48,[.46,.115],{prof:.12});fl('extincteur_decharge',F,-9.50,-.02,[.28,.07]);fl('enregistreur',F,-8.20,.33,[.36,.09]);fl('balise',F,-7.45,.62);fl('ne_pas_obstruer',F,-6.62,.53);
 ds('point_levage',F,9.22,.62,[.34,.085]);for(const x of[12.10,-7.05])ds('masse',F,x-.09,.30);
 // carenage, capteurs et lance-leurres
 fl('danger_leurres',K,-4.0,-1.07,[.46,.115],{prof:.12});fl('leurres_securite',K,-3.12,-1.32);fl('chargeur_leurres',K,-3.12,-1.44);fl('detecteur_missile',K,-4.66,-1.05,[.26,.065]);fl('detecteur_radar',K,-5.30,-1.05,[.28,.07]);fl('detecteur_missile',K,4.53,-1.10,[.26,.065]);fl('detecteur_radar','^RADOME_VENTRAL$',5.60,-1.60);fl('purge_carburant',K,2.0,-1.62);
 ds('hydraulique',K,-2.60,.45);ds('masse',K,-2.29,1.10);ds('vidange',K,1.90,.35);ds('drain',K,-2.70,.98);
 // nacelle
 fl('danger_aspiration',N,-4.55,.40,[.46,.115]);fl('danger_souffle',N,-7.75,.44,[.52,.13]);fl('inverseur',N,-7.10,.62);fl('huile_moteur',N,-6.07,.82);fl('demarrage_air',N,-5.40,.86);fl('incendie',N,-5.60,.10);fl('capot_verrous',N,-5.60,-.22);fl('ne_pas_obstruer',N,-7.02,-.03);
 // voilure
 for(const[x,y]of[[.47,3.0],[-.93,6.75],[-2.98,9.7]])du('ne_pas_marcher',A,x,y);du('ne_pas_marcher_ici_bord',A,2.55,2.55);du('carburant_gravite',A,-1.86,8.45);du('charge_plancher',A,1.30,2.75);du('ne_pas_marcher',A,-3.90,11.4,[.36,.09]);du('gouverne_mobile','^AILERON_'+c+'$',-4.90,11.2,[.28,.07]);
 for(const[x,y]of[[-1.72,3.4],[-2.0,5.2],[-2.75,7.8]])du('volets','^VOLET_'+c,x,y,[.30,.075]);for(const y of[3.4,5.2])du('bec_mobile',A,kxs(y)-.24,y,[.30,.075]);
 ds('point_levage',A,.36,6.05);for(const[y,k]of[[3.07,.34],[4.57,.34],[6.03,.34],[7.27,.34]])ds('visite_reservoir',A,kxs(y,k)-.24,y,[.26,.065]);for(const[y,k]of[[3.25,.90],[7.1,.92]])ds('purge_carburant',A,kxs(y,k)-.09,y,[.24,.06]);ds('masse',A,kxs(9.95,.30)-.08,9.95,[.16,.04]);ds('masse',A,kxs(2.30,.72)-.08,2.30,[.16,.04]);
 {let i=s>0?0:8;for(const[y,k]of[[3.82,.34],[5.32,.34],[6.68,.34],[4.57,.65],[5.32,.65],[7.82,.34],[8.99,.44],[11.31,.44]])ds('repere_'+(i++%16),A,kxs(y,k)-.21,y)}
 // empennage
 fl('gouverne_mobile','^GOUVERNE_DIRECTION$',-11.0,1.95,[.30,.075]);du('stabilisateur','^STAB_'+c+'_INT$',-11.7,1.05,[.36,.09]);du('gouverne_mobile','^PROFONDEUR_'+c+'$',-14.02,2.7,[.20,.05]);du('ne_pas_marcher','^STAB_'+c+'_EXT$',-13.7,3.3,[.34,.085]);fl('repere_'+(s>0?5:13),'^DERIVE_(BAS|HAUT)$',-6.95,1.40);
 fl('optique','^EMBASE_EO$',10.3,-1.28,[.24,.06],{prof:.1});}
 const u=(m,re,x,z,s,t,o)=>md(m,(a,b,q)=>{const e=echecs.length,p=flanc(re,x+a,z+b,s,q,{prof:.08,...o});echecs.length=e;return p},t);
 mf('sortie_secours',flanc('^ISSUE_SECOURS$',2.045,.65,-1,[.34,.085],{prof:.1}));mf('tirer_tourner',flanc('^ISSUE_SECOURS$',2.045,-.02,-1,[.24,.06]));mf('fleche_secours',flanc('^ISSUE_SECOURS$',2.045,-.09,-1,[.22,.055]));
 mf('decoupe_secours',flanc(F,7.60,1.14,1,[.36,.09],{prof:.1}));for(const[a,b,q]of[[1,1,0],[-1,1,1],[1,-1,2],[-1,-1,3]]){const p=flanc(F,7.60+a*.33,1.14+b*.09,1,[.09,.09],{prof:.06});if(p){if(a<0)p.axe_u=p.axe_u.map(v=>-v);if(b<0)p.axe_v=p.axe_v.map(v=>-v);mf('coin_decoupe',p)}}
 mf('tirer_tourner',flanc('^PORTE_PRINCIPALE$',9.59,.13,1,[.22,.055]));mf('fleche_secours',flanc('^PORTE_PRINCIPALE$',9.59,.05,1,[.20,.05]));
 u('carburant_pression','^KARMAN$',5.08,-.99,-1,[.42,.105],{prof:.1});u('air_parc','^KARMAN$',5.08,-.96,1);mf('pastille_terre',flanc('^KARMAN$',4.80,-1.17,-1,tm('pastille_terre')));u('mise_terre','^KARMAN$',4.86,-1.33,-1,[.22,.055]);
 {const e=echecs.length;md('vidange',(a,b,q)=>dessous(F,-7.32+b,a,q,{prof:.07}));echecs.length=e}}

for(const[s,c]of GD){S0=s;const A=`^AILE_${c}_(INT|MED|EXT)$`,sy=y=>s*y;

 // salissures : u vers l'arriere
 const flc=(b,re,x,z,vers,L,l,op,av)=>coule(b,re,[x,s*6,z],[0,-s,0],vers,L,l,op,av),sous=(b,re,x,y,L,l,op,av)=>coule(b,re,[x,y,-6],[0,0,1],[-1,0,0],L,l,op,av),sur=(b,re,x,y,L,l,op,av)=>coule(b,re,[x,y,7],[0,0,-1],[-1,0,0],L,l,op,av),cv=()=>COUL[nc++%3],h=(a,b)=>a+(b-a)*hasard();
 // sous les trappes des flancs : filets vers le bas, puis trainee vers l'arriere
 for(const[x,z,w,q,op]of[[12.33,-.80,.46,.42,.36],[7.60,-.59,.30,.20,.34],[-4.51,.16,.20,.15,.34],[-6.39,.20,.40,.26,.44],[-9.10,.12,.26,.16,.46],[-10.02,.12,.30,.36,.54]])flc(cv(),F,x,z-q/2,BASV,h(.28,.46),w*.92,op),flc('trainee_large',F,x-w/2+.02,z-q*.25,[-1,0,-.12],h(.5,.8),q*.9,op*.8);
 {const N0='^NACELLE_'+c+'_(CAPOT|ENTREE|INVERSEUR)$';flc(cv(),N0,-6.07,.58,[-.25,0,-1],h(.42,.55),.16,.70);flc('trainee_moyenne',N0,-6.14,.64,[-1,0,-.10],.75,.12,.55);flc(cv(),N0,-5.40,.635,[-.25,0,-1],.32,.14,.45);flc('trainee_large',N0,-7.17,.12,[-1,0,-.05],.8,.20,.60);
 // dessous de nacelle : drain, huile, film gras
 sous('film_gras',N0,-5.75,sy0(2.35),2.3,.46,.62);sous('coulure_huile',N0,-5.92,sy0(2.35),1.9,.13,.85);sous('coulure_huile',N0,-6.55,sy0(2.35+.17),1.3,.09,.6);sous('trainee_moyenne',N0,-5.0,sy0(2.35-.22),1.6,.14,.5)}
 // hublots et obturateurs : filets de pluie
 for(const x of s>0?[8.365,7.605,6.835,5.255,4.495,3.705,2.925,2.025,1.195,.405,-.375,-1.155]:[9.145,8.365,7.605,6.835,5.255,4.495,3.705,2.925,1.195,.405,-.375,-1.155])flc(cv(),'^FUSELAGE_',x+h(-.04,.04),.079,BASV,h(.16,.40),h(.20,.27),h(.12,.28));
 // porte et issue de secours, plaque statique, sondes
 if(s>0){flc('usure_seuil','^PORTE_PRINCIPALE$',9.93,-.74,[-1,0,0],.68,.15,.55);flc('usure_seuil',F,9.98,-.95,[-1,0,0],.80,.18,.50);for(const[x,w]of[[9.78,.2],[9.48,.24]])flc(cv(),F,x,-.885,BASV,h(.25,.36),w,.55);flc('pas',F,9.95,-1.0,[-1,0,0],.72,.20,.5)}else{flc(cv(),'^FUSELAGE_',2.05,-.27,BASV,.34,.5,.40);
  for(const[x,z,w,q,re]of[[5.08,-1.17,.22,.22,'^KARMAN$'],[10.81,-.58,.17,.13,F],[8.37,-.59,.30,.36,F]])flc(cv(),re,x,z-q/2,BASV,h(.22,.38),w*.9,.58),flc('trainee_large',re,x-w/2,z-q*.2,[-1,0,-.15],.7,q*.9,.48);flc('film_gras','^KARMAN$',5.03,-1.27,[-.7,0,-.7],.55,.26,.55)}
 if(s>0)flc(cv(),F,10.81,-.655,BASV,.24,.18,.45);for(const[x,z]of[[12.88,-.18],[12.62,-.07],[12.98,-.48]])flc('trainee_fine',F,x-.03,z,[-1,0,-.12],h(.45,.7),.07,.55);flc('trainee_fine',F,11.25,-.52,[-1,0,-.08],.55,.08,.6);
 // grilles, sorties d'air et ecopes de l'arriere
 flc('panache',F,-5.93,-.52,[-1,0,.05],.75,.30,.42);flc('panache',F,-7.25,-.33,[-1,0,.06],.85,.24,.55);flc('trainee_large',F,-6.56,.66,[-1,0,.05],.7,.16,.5);
 // aile : dessous (trappes de visite, purges, logement de train), dessus (bouchon, gouvernes)
 {const A0='^AILE_'+c+'_(INT|MED|EXT)$';for(const[x,y]of[[3.82,.34],[5.32,.34],[6.68,.34],[8.40,.34],[10.73,.44],[11.9,.44]].map(([y,k])=>[kxs(y,k),y]))sous('trainee_large',A0,x-.12,sy0(y),h(.6,1.1),.15,h(.35,.6));for(const[x,y]of[[3.25,.90],[4.80,.90],[7.1,.92]].map(([y,k])=>[kxs(y,k),y]))sous('coulure_huile',A0,x-.01,sy0(y),h(.7,1.1),.10,.8);for(const y of[2.55,3.2])sous('film_gras','^(AILE_'+c+'_INT|VOLET_'+c+'1)$',-.9,sy0(y),1.0,.40,.45);
 sur('trainee_moyenne',A0,kxs(8.45,.65)-.04,sy0(8.45),.65,.12,.65);sur('coulure_huile',A0,kxs(8.45,.65)-.05,sy0(8.45),.40,.06,.35);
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

const usage="Pour un point P de la surface : u = 0,5 + dot(P-centre, axe_u)/taille[0] ; v = 0,5 + dot(P-centre, axe_v)/taille[1] ; garder si 0<=u<=1, 0<=v<=1, |dot(P-centre, normale)| < profondeur et normale de surface . normale > 0,2, seulement sur la piece indiquee et ses voisines de meme peau. uv image = uv[0]+u*(uv[2]-uv[0]), uv[1]+v*(uv[3]-uv[1]).";
fs.writeFileSync(T+'exterieur/structure.json',JSON.stringify({repere:'Blender, metres : x avant, y gauche, z haut',lignes_usage:"Pour un point P d'une piece dont le nom suit l'expression 'pieces', dans la boite min..max : d = dot(P-point, normale) / racine(1 - (dot(normale, N))^2) avec N la normale de la surface ; si |d| < 0,032 m : v de la bande = milieu + d/0,064 * (1/16) ; u = longueur/1,024 avec longueur = dot(P, axe) ou, pour 'tour' [yc,zc], angle atan2(y-yc, z-zc) * rayon local.",images_usage:usage,bandes:'joints.json',trappes_uv:'trappes.json',salissures_uv:'salissures.json',lignes:L,trappes:TR.map(({libre,...q})=>({...q,uv:JT.cases[q.trappe].uv})),salissures:SA.map(q=>({...q,rugosite:JS.bandes[q.salissure].rugosite,uv:[0,JS.bandes[q.salissure].v[0],1,JS.bandes[q.salissure].v[1]]}))},null,1));
fs.writeFileSync(T+'marquages/placement.json',JSON.stringify({repere:'Blender, metres : x avant, y gauche, z haut',usage,note:'Positions proposees, calculees par lancer de rayon sur export/globaleye.glb ; taille en metres [largeur, hauteur].',marquages:MA.map(({fixe,...q})=>({...q,fichier:JM.cases[q.marquage].fichier,uv:JM.cases[q.marquage].uv}))},null,1));
if(conflits.length)console.log('CONFLITS TRAPPES\n '+conflits.join('\n '));if(genes.length)console.log('MARQUAGES GENES\n '+genes.join('\n '));console.log(L.length,'lignes',TR.length,'trappes',SA.length,'salissures',MA.length,'marquages ; echecs',JSON.stringify(echecs));const non=Object.keys(JM.cases).filter(k=>!MA.some(m=>m.marquage==k));console.log('non poses :',non.join(', '));
