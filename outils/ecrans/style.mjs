// Style commun des écrans : couleurs, formes simples (toutes faisables dans un indicateur DCS) et éléments réutilisés.
// Une page = liste (imbriquée) de formes. Angles en degrés, 0 = haut, sens horaire.
export const C={fond:'#05090d',pan:'#0c151c',pan2:'#172733',trait:'#2f414e',gris:'#9aa9b4',blanc:'#f0f4f6',vert:'#41e374',cyan:'#41cdf5',mag:'#f270e8',ambre:'#ffb22e',rouge:'#ff4a3d',ami:'#5cc8ff',neutre:'#74f08f',inconnu:'#ffe15a',hostile:'#ff5a4d',mer:'#081c2a',sol:'#27352b',cote:'#6d8576',ciel:'#2573c4',terre:'#74481f',noir:'#000',choix:'#1f5673'};
export const T=(x,y,s,c=C.blanc,h=26,a='g',g=600)=>({k:'T',x,y,s:String(s),c,h,a,g});
export const L=(x1,y1,x2,y2,c=C.blanc,e=3,d)=>({k:'L',x1,y1,x2,y2,c,e,d});
export const R=(x,y,w,h,f=null,c=null,e=2,r=0)=>({k:'R',x,y,w,h,f,c,e,r});
export const O=(x,y,q,f=null,c=null,e=3,d)=>({k:'O',x,y,q,f,c,e,d});
export const P=(p,f=null,c=null,e=3,o={})=>({k:'P',p,f,c,e,ferme:o.ferme??!!f,d:o.d});
export const G=(s,x=0,y=0,a=0,z=1)=>({k:'G',s,x,y,a,z});
export const K=(x,y,w,h,s)=>({k:'K',x,y,w,h,s});
export const I=(nom,x,y,w,h)=>({k:'I',nom,x,y,w,h});            // image calculée (caméra, radar) : pas une forme simple
export const M=s=>({k:'M',s});                                  // contenu de carte : étiquettes libres
export const rad=a=>(a-90)*Math.PI/180,pol=(x,y,q,a)=>[x+q*Math.cos(rad(a)),y+q*Math.sin(rad(a))];
export const A=(x,y,q,a0,a1,c=C.blanc,e=4,d)=>{const n=Math.max(2,Math.ceil(Math.abs(a1-a0)/5));return P(Array.from({length:n+1},(_,i)=>pol(x,y,q,a0+(a1-a0)*i/n)),null,c,e,{d})};
export const N=(v,d=0)=>{const[a,b]=Math.abs(v).toFixed(d).split('.');return(v<0?'-':'')+a.replace(/\B(?=(\d{3})+$)/g,' ')+(b?','+b:'')};
export const Z=(v,n)=>String(Math.round(v)).padStart(n,'0');
export const alea=g=>()=>(g=(g*16807)%2147483647)/2147483647;
// ---- éléments
export const bloc=(x,y,w,h,t,s=[],c=C.trait)=>[R(x,y,w,h,C.pan,c,2),t?[R(x,y,w,38,C.pan2),T(x+14,y+27,t,C.blanc,22,'g',700)]:[],s];
export const lv=(x,y,w,a,v,c=C.vert,h=26)=>[T(x,y,a,C.gris,h*.86),T(x+w,y,v,c,h,'d',700)];
export const liste=(x,y,w,q,pas=42,h=26)=>q.map(([a,v,c],i)=>lv(x,y+i*pas,w,a,v,c,h));
export const barre=(x,y,w,h,v,c=C.vert,o={})=>[R(x,y,w,h,C.pan2),R(x,y,Math.max(0,w*v),h,c),o.lim?L(x+w*o.lim,y-5,x+w*o.lim,y+h+5,C.rouge,4):[],R(x,y,w,h,null,C.trait,2)];
export const barreV=(x,y,w,h,v,c=C.vert)=>[R(x,y,w,h,C.pan2),R(x,y+h*(1-v),w,h*v,c),R(x,y,w,h,null,C.gris,2)];
export const jauge=(x,y,q,v,txt,nom,o={})=>{const a0=-130,a=a0+260*v,li=o.lim??.92,c=o.c??C.vert;return[A(x,y,q,a0,a0+260*li,C.blanc,5),A(x,y,q,a0+260*li,a0+260,C.rouge,9),o.cible!=null?L(...pol(x,y,q-2,a0+260*o.cible),...pol(x,y,q+16,a0+260*o.cible),C.cyan,6):[],L(x,y,...pol(x,y,q-8,a),c,7),O(x,y,7,c),R(x+4,y+q*.16,q*1.12,q*.5,C.noir,C.gris,2),T(x+q*1.06,y+q*.16+q*.41,txt,c,q*.42,'d',700),nom?T(x,y+q*1.28,nom,C.gris,24,'m'):[]]};
export const tableau=(x,y,w,cols,rows,o={})=>{const pas=o.pas??42,h=o.h??23;let X=x;const cx=cols.map(([t,l,a='g'])=>{const r=[t,a=='g'?X+12:a=='d'?X+l-12:X+l/2,a];X+=l;return r});return[R(x,y,w,38,C.pan2),cx.map(([t,p,a])=>T(p,y+27,t,C.gris,o.ht??20,a,700)),rows.map((r,i)=>[o.sel===i?R(x+1,y+40+i*pas,w-2,pas-2,'#103244',C.cyan,2):i%2?[]:R(x,y+40+i*pas,w,pas-2,C.pan),r.map((q,j)=>{const[s,c]=Array.isArray(q)?q:[q];return s===''||s==null?[]:T(cx[j][1],y+40+i*pas+pas*.5+h*.33,s,c??C.blanc,h,cx[j][2])})])]};
export const bouton=(x,y,w,h,t,on=0,c)=>[R(x,y,w,h,on?C.choix:C.pan2,on?C.cyan:C.trait,2,4),T(x+w/2,y+h/2+(h>44?9:7),t,c??(on?C.blanc:C.gris),h>44?24:20,'m',700)];
export const coche=(x,y,q,on)=>[R(x,y,q,q,on?'#1d5c37':C.pan,on?C.vert:C.gris,3),on?P([[x+q*.22,y+q*.52],[x+q*.42,y+q*.74],[x+q*.8,y+q*.24]],null,C.blanc,5):[]];
export const vanne=(x,y,ouv,v=1,c)=>[O(x,y,17,C.fond,c??(ouv?C.vert:C.gris),4),(ouv?v:!v)?L(x,y-17,x,y+17,c??(ouv?C.vert:C.gris),5):L(x-17,y,x+17,y,c??(ouv?C.vert:C.gris),5)];
export const pompe=(x,y,on,n,c)=>[O(x,y,25,on?'#123d24':C.fond,c??(on?C.vert:C.gris),4),T(x,y+8,n,c??(on?C.blanc:C.gris),22,'m',700)];
export const tuyau=(p,on=1,c)=>P(p,null,c??(on?C.vert:'#4a5a66'),on?6:4,{ferme:false});
export const bus=(x,y,w,n,on=1,v)=>[R(x-w/2,y,w,52,on?'#123d24':C.pan,on?C.vert:C.ambre,3),T(x,y+35,n,C.blanc,24,'m',700),v?T(x,y+80,v,on?C.vert:C.ambre,24,'m'):[]];
export const boite=(x,y,w,h,n,li,c=C.vert)=>[R(x-w/2,y,w,h,C.pan,c,3),T(x,y+30,n,C.blanc,23,'m',700),li.map((s,i)=>T(x,y+62+i*31,s,c,24,'m'))];
// ---- cadres : la famille en haut, la sous-page en bas, partout pareil
export const FAM={NAVIGATION:['ROUTE','PLAN','METEO','TERRAIN','TRAFIC'],FMS:['MENU','FPL','LEGS','DEP/ARR','PERF','VNAV','NAVDATA','MSG','PATROUILLE'],SYSTEMES:['ETAT','MOTEURS','ELEC AC','ELEC DC','HYDRAUL.','CARBUR.','AIR','DEGIVR.','CDES VOL','PORTES','MISSION','DISJ.'],RADIOS:['REGLAGE','TRANSPOND.'],LISTES:['NORMALES','SECOURS'],MISSION:['TACTIQUE','VIDEO']};
export const FAMOP={'SITUATION AERIENNE':['SITUATION','PISTES','IFF','RADAR','GUIDAGE'],'SITUATION MARITIME':['SITUATION','NAVIRES','IMAGE NAVIRE','IMAGE SOL','SECOURS'],'ECOUTE RADAR':['SPECTRE','GISEMENTS','BIBLIOTHEQUE','AUTOPROTECTION'],OPTRONIQUE:['INFRAROUGE','JOUR','POINTAGE','PRISES DE VUE'],LIAISONS:['RADIOS','LIAISON 16','LIAISON 22','MESSAGES','JOURNAL','ORDRES','CAPTEURS']};
const onglets=(x,y,w,h,q,on,t)=>q.map((s,i)=>{const l=w/q.length,o=s==on;return[R(x+i*l+2,y+3,l-4,h-6,o?C.choix:C.pan2,o?C.cyan:null,2,3),T(x+(i+.5)*l,y+h/2+t*.35,s,o?C.blanc:C.gris,t,'m',700)]});
export const multi=(fam,sous,s,heure)=>[R(0,0,1360,1020,C.fond),s,R(0,0,1360,54,C.fond),onglets(0,0,1130,54,Object.keys(FAM),fam,21),T(1346,36,heure,C.vert,24,'d',700),R(0,966,1360,54,C.fond),onglets(0,966,1360,54,FAM[fam],sous,FAM[fam].length>10?18:21)];
export const poste=(fam,sous,s,heure,n)=>[R(0,0,1360,892,C.fond),s,R(0,0,1360,46,C.pan2),T(16,33,fam,C.blanc,25,'g',700),T(680,33,'POSTE '+n,C.gris,22,'m'),T(1344,33,heure,C.vert,24,'d',700),R(0,848,1360,44,C.fond),onglets(0,848,1360,44,FAMOP[fam],sous,19)];
// ---- avion vu de dessus, en mètres, nez en haut (30,3 m x 28,7 m)
const miroir=p=>[p,p.map(([x,y])=>[-x,y])];
const AV={fus:[[0,-15],[.7,-14.2],[1.15,-12.8],[1.35,-11],[1.35,7],[1.1,10],[.6,13.2],[.2,15],[-.2,15],[-.6,13.2],[-1.1,10],[-1.35,7],[-1.35,-11],[-1.15,-12.8],[-.7,-14.2]],aile:[[1.35,-3.4],[2.6,-2],[13.6,6.3],[14.3,7.8],[13.5,7.9],[5.6,4.2],[1.35,4.2]],emp:[[.5,12.6],[4.6,14.8],[4.8,16],[.4,15]],mot:[[1.9,4.4],[3.5,4.4],[3.4,8.8],[2.1,8.8]]};
export const avion=(x,y,z,o={})=>{const f=p=>p.map(([a,b])=>[x+a*z,y+b*z]),c=o.c??'#5d7180',q=o.f??'#101c25';return[miroir(AV.aile).map(p=>P(f(p),q,c,2)),miroir(AV.emp).map(p=>P(f(p),q,c,2)),miroir(AV.mot).map(p=>P(f(p),q,c,2)),P(f(AV.fus),q,c,2),o.radar?R(x-.45*z,y-4*z,.9*z,9*z,C.pan2,c,2,4):[]]};
// ---- conversion en SVG
const ech=s=>s.replace(/&/g,'&amp;').replace(/</g,'&lt;'),n=v=>+(+v).toFixed(1);let idc=0;
export const svg=(f,im={},carte=0)=>{if(!f)return'';if(Array.isArray(f))return f.map(q=>svg(q,im,carte)).join('');const s=f.c?`stroke="${f.c}" stroke-width="${f.e}"${f.d?` stroke-dasharray="${f.d}"`:''}`:'',r=`fill="${f.f??'none'}"`;switch(f.k){
case'T':return`<text${carte?' class="m"':''} x="${n(f.x)}" y="${n(f.y)}" fill="${f.c}" font-size="${n(f.h)}" font-weight="${f.g}" text-anchor="${{g:'start',m:'middle',d:'end'}[f.a]}">${ech(f.s)}</text>`;
case'L':return`<line x1="${n(f.x1)}" y1="${n(f.y1)}" x2="${n(f.x2)}" y2="${n(f.y2)}" ${s}/>`;
case'R':return`<rect x="${n(f.x)}" y="${n(f.y)}" width="${n(f.w)}" height="${n(f.h)}" rx="${f.r}" ${r} ${s}/>`;
case'O':return`<circle cx="${n(f.x)}" cy="${n(f.y)}" r="${n(f.q)}" ${r} ${s}/>`;
case'P':return`<${f.ferme?'polygon':'polyline'} points="${f.p.map(q=>q.map(n).join()).join(' ')}" ${r} ${s} stroke-linejoin="round"/>`;
case'G':return`<g transform="translate(${n(f.x)} ${n(f.y)}) rotate(${n(f.a)}) scale(${f.z})">${svg(f.s,im,carte)}</g>`;
case'K':{const i='k'+ ++idc;return`<clipPath id="${i}"><rect x="${n(f.x)}" y="${n(f.y)}" width="${n(f.w)}" height="${n(f.h)}"/></clipPath><g clip-path="url(#${i})">${svg(f.s,im,carte)}</g>`}
case'M':return svg(f.s,im,1);
case'I':return`<svg x="${f.x}" y="${f.y}" width="${f.w}" height="${f.h}" viewBox="0 0 1000 600" preserveAspectRatio="xMidYMid slice">${im[f.nom]}</svg>`}throw Error('forme '+JSON.stringify(f).slice(0,80))};
export const compte=f=>!f?0:Array.isArray(f)?f.reduce((a,q)=>a+compte(q),0):f.s&&f.k!='T'?compte(f.s):1;
