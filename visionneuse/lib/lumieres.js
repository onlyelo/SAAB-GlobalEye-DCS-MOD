// Éclairage du GlobalEye : ambiances jour / crépuscule / nuit, feux extérieurs, lumières de bord.
// Les lampes sont posées dans Blender (collections LUMIERES_EXT et LUMIERES_INT) et arrivent avec le modèle.
import * as THREE from 'three';
// Une lampe de cabine n'éclaire pas la peau à travers la coque, et un feu extérieur n'éclaire pas la cabine :
// les lampes intérieures portent une décroissance de 2,1 qui sert d'étiquette. Une lampe hors de portée n'est pas calculée.
const tri=l=>`\n#ifdef DEHORS\nif ( ${l}.decay > 2.05 ) directLight.visible = false;\n#endif\n#ifdef DEDANS\nif ( ${l}.decay < 2.05 ) directLight.visible = false;\n#endif\n`;
const appel='RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );',k=THREE.ShaderChunk.lights_fragment_begin.split(appel);
if(k.length===4)THREE.ShaderChunk.lights_fragment_begin=k[0]+tri('pointLight')+'if ( directLight.visible ) '+appel+k[1]+tri('spotLight')+'if ( directLight.visible ) '+appel+k[2]+appel+k[3];else console.warn('éclairage : tri des lampes non posé');
const OPS=n=>[1,2,3,4,5].map(i=>`clic:CB_OP${i}_${n}`),CK=n=>'clic:CK_'+n,CHAUD=new THREE.Color(1,.95,.88);
// feu -> commandes du poste (ou réglage propre à la visionneuse quand aucun bouton n'existe à bord)
export const CDE={NAV:[CK('FEU_NAV')],BALISE:[CK('FEU_BALISE')],ECLATS:[CK('FEU_ECLAT')],ATT_G:[CK('PHARE_G')],ATT_D:[CK('PHARE_D')],TRAIN:[CK('PHARE_NEZ')],ROULAGE:[CK('PHARE_ROULAGE')],AILE:[CK('FEU_AILE')],DERIVE:[CK('FEU_DERIVE')],FORMATION:['lum:FORMATION'],CABINE:['lum:CABINE'],CONSOLES:OPS('AUD_LAMPE'),ECLAIR_OP:OPS('AUD_ECLAIR'),
 PLANCHE_G:[CK('LAT_G_ECLAIRAGE_PLANCHE')],PLANCHE_D:[CK('LAT_D_ECLAIRAGE_PLANCHE')],ECRANS_G:[CK('LAT_G_ECLAIRAGE_ECRANS')],ECRANS_D:[CK('LAT_D_ECLAIRAGE_ECRANS')],SOL_G:[CK('LAT_G_ECLAIRAGE_SOL')],SOL_D:[CK('LAT_D_ECLAIRAGE_SOL')],PYLONE:[CK('ECLAIRAGE_PYLONE')],DOME:[CK('ECLAIRAGE_DOME')],PLAFOND:[CK('ECLAIRAGE_PLAFOND')],LISEUSE_G:[CK('ECLAIRAGE_LISEUSE_G')],LISEUSE_D:[CK('ECLAIRAGE_LISEUSE_D')],BANDEAU:[CK('ECLAIRAGE_BANDEAU')]};
const RETRO=['PLANCHE_G','PLANCHE_D','PYLONE','PLAFOND','BANDEAU','SOL_G','SOL_D','ECLAIR_OP'];
// bouton du panneau -> feux commandés, valeur « allumé »
export const BOUTONS={'Navigation':[['NAV']],'Anticollision':[['BALISE']],'Éclats':[['ECLATS']],'Atterrissage':[['ATT_G','ATT_D']],'Phare de nez':[['TRAIN']],'Roulage':[['ROULAGE']],'Aile':[['AILE']],'Dérive':[['DERIVE']],'Formation':[['FORMATION']],'Cabine':[['CABINE']],'Consoles':[['CONSOLES']],'Plafonnier':[['DOME'],.8],'Liseuses':[['LISEUSE_G','LISEUSE_D'],.8],'Rétroéclairage':[RETRO,.6]};
const TOUT=Object.keys(CDE);
const PRE={Jour:{CABINE:1,CONSOLES:1,ECRANS_G:.85,ECRANS_D:.85,...Object.fromEntries(RETRO.map(n=>[n,.4]))},
 'Crépuscule':{NAV:1,BALISE:1,DERIVE:1,CABINE:1,CONSOLES:1,ECRANS_G:.65,ECRANS_D:.65,...Object.fromEntries(RETRO.map(n=>[n,.55]))},
 Nuit:{NAV:1,BALISE:1,DERIVE:1,ROULAGE:1,FORMATION:.6,CABINE:.6,CONSOLES:1,ECRANS_G:.45,ECRANS_D:.45,...Object.fromEntries(RETRO.map(n=>[n,.6]))}};
const AMB={Jour:{soleil:[0xfff2e0,2.6,14,26,16],ext:.42,sol:.42,int:.42,intDedans:.75,expo:.95,halo:.35},
 'Crépuscule':{soleil:[0xffc9a6,1.5,-22,9,20],ext:1.15,sol:1,int:.1,intDedans:.14,expo:1.05,halo:.8},
 Nuit:{soleil:[0xa9bce0,.34,14,26,10],ext:2.6,sol:2.2,int:.012,intDedans:.012,expo:1.3,halo:1}};
function ciel(nuit){const w=nuit?4096:1024,h=w/2,c=document.createElement('canvas');c.width=w;c.height=h;const x=c.getContext('2d'),g=x.createLinearGradient(0,0,0,h);
 for(const[p,k]of nuit?[[0,'#04060b'],[.3,'#070b14'],[.47,'#0e1521'],[.499,'#151d2a'],[.502,'#0a0d12'],[1,'#06080b']]:[[0,'#1b2a47'],[.25,'#3d5274'],[.4,'#7f8898'],[.465,'#b9a595'],[.499,'#d9b08c'],[.502,'#454043'],[1,'#38343a']])g.addColorStop(p,k);x.fillStyle=g;x.fillRect(0,0,w,h);
 if(nuit){let s=9;const a=()=>(s=s*16807%2147483647)/2147483647;for(let i=0;i<2600;i++){const y=Math.acos(1-a())/Math.PI*h;x.fillStyle=`rgba(${a()<.2?'255,225,200':'215,228,255'},${(.15+.75*a()**3).toFixed(2)})`;const t=a()<.05?1.7:1;x.fillRect(a()*w,y,t/Math.max(.25,Math.sin(y/h*Math.PI)),t)}}
 const t=new THREE.CanvasTexture(c);t.mapping=THREE.EquirectangularReflectionMapping;t.colorSpace=THREE.SRGBColorSpace;return t}
function lueur(){const c=document.createElement('canvas');c.width=c.height=128;const x=c.getContext('2d'),g=x.createRadialGradient(64,64,0,64,64,64);for(const[p,a]of[[0,1],[.06,.85],[.14,.3],[.32,.09],[.6,.02],[1,0]])g.addColorStop(p,`rgba(255,255,255,${a})`);x.fillStyle=g;x.fillRect(0,0,128,128);return new THREE.CanvasTexture(c)}
const CALME=matchMedia('(prefers-reduced-motion:reduce)').matches;
const eclat=(r,t)=>{if(!r||CALME)return 1;if(r==='PULSE')return t%1150<170?1:0;const u=(t+400)%1300;return u<60||u>170&&u<230?1:0};
export function creer({R,S,C,sun,sol,val,room,tactile,telephone,redraw}){
 const NP=telephone?5:tactile?7:11,NS=telephone?3:tactile?4:8,pts=[],spots=[],fond=S.background,pm=new THREE.PMREMGenerator(R),cache={},tex=lueur();
 for(let i=0;i<NP;i++){const l=new THREE.PointLight(0,1,1,2);S.add(l);pts.push(l)}for(let i=0;i<NS;i++){const l=new THREE.SpotLight(0,1,1,.5,.6,2);S.add(l,l.target);spots.push(l)}
 let amb='Jour',lampes=[],mats=[],halos=[],dedans=false,phases='',M=null;
 // Postes operateur : L lampe de table, E ecran, R radio, I interphone, G legendes, suivi du numero de poste.
 const op=(i,n)=>val[`clic:CB_OP${i}_${n}`]??0,NOP={L:i=>op(i,'AUD_LAMPE')*op(i,'HAUT_LUM'),E:i=>op(i,'ALIM')*(.12+.88*op(i,'LUM_ECRAN')),R:i=>.1+.9*op(i,'RAD_LUM'),I:i=>.1+.9*op(i,'INT_LUM'),G:i=>op(i,'AUD_ECLAIR')};
 const niv=f=>f==='1'?1:/^OP[A-Z]\d$/.test(f)?NOP[f[2]](f[3]):f==='CONSOLES'?[1,2,3,4,5].reduce((s,i)=>s+NOP.L(i),0)/5:f==='PORTE'?Math.min(1,(val.porte??0)*4):f==='TRAIN'&&(val.train??0)>.1?0:f==='ECRANS'?Math.max(niv('ECRANS_G'),niv('ECRANS_D')):Math.max(0,val[CDE[f]?.[0]]??0);
 const cielDe=a=>cache[a]??=(()=>{const t=ciel(a==='Nuit');return{fond:t,env:pm.fromEquirectangular(t).texture}})();
 // À quel éclairage obéit une matière lumineuse : d'après son nom, sa pièce et sa place (repère three : x, haut, -gauche)
 function feuDe(n,piece,p){
  if(n==='GE_LUEUR_VERTE')return'PORTE';if(/^GE_(FEU_|ECLAT|ANTICOLLISION|PHARE$|FORMATION)/.test(n)){if(/^PHARE_ATT_G/.test(piece))return'ATT_G';if(/^PHARE_ATT_D/.test(piece))return'ATT_D';for(const[d,f]of[['PHARE_TRAIN','TRAIN'],['PHARE_ROULAGE','ROULAGE'],['FEU_AILE','AILE'],['FEU_DERIVE','DERIVE'],['FEU_ANTICOLLISION','BALISE'],['FEU_ECLAT','ECLATS'],['FEU_NAV','NAV'],['BANDE_FORM','FORMATION']])if(piece.startsWith(d))return f;return null}
  const q=/^CB_OP(\d)_|^(?:CONSOLE|CLAVIER|ECRAN_OP|AFF_OP_[A-Z]+|CB_LAMPE)_(\d)$/.exec(piece);if(q){const i=q[1]??q[2];if(n==='INT_LUMIERE')return'OPL'+i;if(n==='INT_ECRANS')return piece.startsWith('ECRAN')?'OPE'+i:piece.includes('RADIO')?'OPR'+i:piece.includes('INTER')?'OPI'+i:'1';return/^PL_|^INT_(GRAVURE|TOUCHES)$/.test(n)?'OPG'+i:null}
  const poste=p.x>10.28,g=p.z<0;
  if(n==='INT_LUMIERE')return poste?piece.startsWith('LISEUSE')?(g?'LISEUSE_G':'LISEUSE_D'):piece.startsWith('PANNEAU')?'DOME':'1':piece.startsWith('CB_LAMPE')?'CONSOLES':'CABINE';
  if(n==='INT_ECRANS')return!poste?'1':Math.abs(p.z)<.2?'ECRANS':g?'ECRANS_G':'ECRANS_D';
  if(!/^PL_|^INT_(GRAVURE|TOUCHES|POUSSOIRS)$/.test(n))return null;if(!poste)return'CONSOLES';
  if(n.startsWith('PL_BANDEAU'))return'BANDEAU';if(n.startsWith('PL_PLAFOND'))return'PLAFOND';if(n.startsWith('PL_PYLONE'))return'PYLONE';if(n==='PL_LATERAL_DROIT')return'PLANCHE_D';if(n.startsWith('PL_'))return'PLANCHE_G';
  if(p.y>.7)return'PLAFOND';if(Math.abs(p.z)<.27&&p.y<-.05)return'PYLONE';if(p.x>11.6&&p.y>.22)return'BANDEAU';return g?'PLANCHE_G':'PLANCHE_D'}
 const GAIN={GE_PHARE:16,GE_ECLAT:14,GE_ANTICOLLISION:9,GE_FEU_BLANC:6,GE_FEU_ROUGE:7,GE_FEU_VERT:6,GE_FORMATION:.9,GE_LUEUR_VERTE:.9,INT_LUMIERE:1.3,INT_ECRANS:1.15,INT_GRAVURE:1},gain=n=>GAIN[n]??.8;
 const X={amb:()=>amb,niv,
  // Une matière par zone éclairée séparément. À appeler avant la création des voyants.
  zones(m,nomDe){M=m;const cl=new Map(),b=new THREE.Box3(),p=new THREE.Vector3();M.updateWorldMatrix(true,true);M.traverse(o=>{if(!o.isMesh)return;const n=o.material.name;b.setFromObject(o,false).getCenter(p);const z=!/^(INT_|PL_)/.test(n)?'E':p.x>10.28?'P':'C',f=feuDe(n,nomDe(o),p),c=n+'|'+z+'|'+f;if(!cl.has(c)){const k=o.material.clone();k.userData={zone:z,feu:f};cl.set(c,k)}o.material=cl.get(c)})},
  // À appeler quand toutes les matières existent.
  recense(noeuds){const s=new Set();M.traverse(o=>{if(o.isMesh)s.add(o.material)});mats=[...s];for(const m of[...mats,sol.material]){m.defines={...m.defines,[(m.userData.zone??'E')==='E'?'DEHORS':'DEDANS']:''};m.envMap=room;if(m.name==='GE_PHARE')m.emissive.copy(CHAUD);m.needsUpdate=true}
   lampes=noeuds.map(({o,e})=>({o,feu:e.feu==='ATTERRISSAGE'?e.groupe:e.feu==='CONSOLES'?'OPL'+e.groupe.slice(-1):e.feu,cd:e.cd,ang:e.ang*Math.PI/360,portee:e.portee,r:e.rythme,g:e.groupe,int:e.arg_lum>3000||e.arg_lum===1710||e.arg_lum===1711,c:new THREE.Color(...e.coul),p:new THREE.Vector3(),d:new THREE.Vector3()}));
   for(const h of halos)S.remove(h.s);halos=lampes.filter(l=>!l.int).map(l=>{const s=new THREE.Sprite(new THREE.SpriteMaterial({map:tex,color:0,blending:THREE.AdditiveBlending,depthWrite:false,transparent:true}));s.raycast=()=>{};S.add(s);return{s,l}});X.regler(amb)},
  regler(a){amb=a;for(const f of TOUT)for(const c of CDE[f])val[c]=PRE[a][f]??0;X.ambiance()},
  basculer(n){const[l,v=1]=BOUTONS[n],on=X.allume(n);for(const f of l)for(const c of CDE[f])val[c]=on?0:v},
  allume:n=>BOUTONS[n][0].some(f=>niv(f)>.02),
  eteindre(){for(const f of TOUT)for(const c of CDE[f])if(!f.startsWith('ECRANS'))val[c]=0},
  ambiance(){const A=AMB[amb],[c,i,x,y,z]=A.soleil;sun.color.set(c);sun.intensity=i;sun.position.set(x,y,z);R.toneMappingExposure=A.expo;const j=amb==='Jour',k=j?null:cielDe(amb);S.background=j?fond:k.fond;const e=j?room:k.env;for(const m of[...mats,sol.material])if((m.userData.zone??'E')==='E')m.envMap=e;R.setPixelRatio(Math.min(devicePixelRatio,j?2:tactile?1.5:2));X.eclairer(true)},
  vue(d){dedans=d;X.eclairer(true)},
  // Rythme des feux clignotants : on ne redessine que quand l'un d'eux change d'état.
  tic(t){let s='';for(const l of lampes)if(l.r&&niv(l.feu)>0)s+=eclat(l.r,t);if(s!==phases){phases=s;X.eclairer(false,t)}},
  eclairer(tout,t=performance.now()){const A=AMB[amb],actif=dedans||amb!=='Jour',ph={BALISE:eclat('PULSE',t),ECLATS:eclat('DOUBLE',t)};
   const base=dedans?A.intDedans:A.int,n=amb==='Jour'?0:1,fp=base+n*(.10*niv('DOME')+.022*niv('PLANCHE_G')+.02*(niv('LISEUSE_G')+niv('LISEUSE_D'))),fc=base+n*(.30*niv('CABINE')+.05*niv('CONSOLES'));
   for(const m of mats){const u=m.userData;m.envMapIntensity=u.zone==='P'?fp:u.zone==='C'?fc:A.ext;if(u.feu&&!u.voyant)m.emissiveIntensity=niv(u.feu)*gain(m.name)*(ph[u.feu]??1)}sol.material.envMapIntensity=A.sol;
   for(const l of[...pts,...spots])l.visible=actif;
   const gr=new Map();if(actif)for(const l of lampes){const v=niv(l.feu);if(v<=0)continue;l.o.getWorldPosition(l.p);const q=gr.get(l.g)??{l,ls:[],o:0};q.ls.push(l);if(l.cd>q.l.cd)q.l=l;q.o=(l.int===dedans?0:1000)+(l.int?l.p.distanceTo(C.position):0);gr.set(l.g,q)}
   const ord=[...gr.values()].sort((a,b)=>a.o-b.o),pose=(slot,liste)=>slot.forEach((L,i)=>{const q=liste[i];L.color.setRGB(0,0,0);if(!q){L.position.set(0,-999,0);L.distance=.01;return}const l=q.l;for(const x of q.ls){const k=x.cd*niv(x.feu)*eclat(x.r,t);L.color.r+=x.c.r*k;L.color.g+=x.c.g*k;L.color.b+=x.c.b*k}L.position.copy(l.p);L.distance=l.portee;L.decay=l.int?2.1:2;if(L.isSpotLight){L.angle=l.ang;L.target.position.copy(l.p).add(l.d.set(0,0,-1).transformDirection(l.o.matrixWorld));L.target.updateMatrixWorld()}});
   pose(pts,ord.filter(q=>!q.l.ang));pose(spots,ord.filter(q=>q.l.ang));for(const h of halos)h.v=niv(h.l.feu)*eclat(h.l.r,t);redraw()},
  // Halos : face à l'œil, taille selon l'éloignement, plus forts dans l'axe d'un phare.
  avantRendu(){const H=AMB[amb].halo;for(const{s,l,v}of halos.map(h=>({s:h.s,l:h.l,v:h.v??0}))){s.visible=v>0&&!dedans;if(!s.visible)continue;l.o.getWorldPosition(l.p);const a=l.d.copy(C.position).sub(l.p),d=a.length();a.divideScalar(d);let k=l.ang?0:1;if(l.ang){const ax=new THREE.Vector3(0,0,-1).transformDirection(l.o.matrixWorld).dot(a);k=Math.max(0,(ax-.15)/.85)**2}s.position.copy(l.p).addScaledVector(a,Math.min(.25,d*.2));s.scale.setScalar((.12+.028*d)*(l.ang?1.2+2.2*k:l.r?1.7:1));s.material.color.copy(l.c).multiplyScalar(v*H*(l.ang?2.4*k:l.r?1.6:.9))}},
  get lampes(){return lampes},pts,spots,get mats(){return mats}};
 return X}
