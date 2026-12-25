// Planches de gravures du poste : node outils/textures/gravures.mjs
// Positions lues dans export/globaleye.glb, aucune gravure sous un bouton ni sur une autre (controle au pixel en fin de script).
import fs from'fs';import{charger,RACINE}from'./glb.mjs';import{ouvrir}from'./chrome.mjs';import{lirePNG,ecrirePNG}from'./png.mjs';
import{PLANCHES,NOMS,POS}from'./gravures_donnees.mjs';import{consoles}from'./gravures_consoles.mjs';
const SORTIE=RACINE+'textures/gravures/';fs.mkdirSync(SORTIE,{recursive:true});
const{objets}=charger();const dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],sub=(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]];
const nav=await ouvrir();
// --- metriques de la police
export const POLICE="Bahnschrift, 'DIN Alternate', 'Arial Narrow', sans-serif";
await nav.page(`<body><svg id=s width=900 height=300></svg>`,900,300);
const MET=await nav.js(`(()=>{const o={};const s=document.getElementById('s');for(const[w,st]of[[600,75],[400,75],[600,87]]){const k=w+'_'+st;o[k]={};for(const c of "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -+/.,'°%()"){const t=document.createElementNS('http://www.w3.org/2000/svg','text');t.setAttribute('style',"font:"+w+" 100px Bahnschrift;font-kerning:none;font-stretch:"+st+"%;white-space:pre");t.textContent=c+c+c+c;s.appendChild(t);o[k][c]=t.getComputedTextLength()/400;t.remove()}}const g=document.createElement('canvas').getContext('2d');g.font="600 100px Bahnschrift";o.cap=g.measureText('H').actualBoundingBoxAscent/100;return o})()`);
const larg=(t,h,st)=>{let w=0;for(const c of t)w+=MET[st][c]??.5;return w*h/MET.cap+Math.max(0,t.length-1)*h*.06}; // interlettrage 6 %
const PAS=.00025; // grille de controle : 0,25 mm
const rot=(p,o,a,ang)=>{const l=Math.hypot(...a),k=a.map(x=>x/l),c=Math.cos(ang),s=Math.sin(ang),v=sub(p,o),d=dot(k,v)*(1-c);const x=[k[1]*v[2]-k[2]*v[1],k[2]*v[0]-k[0]*v[2],k[0]*v[1]-k[1]*v[0]];return v.map((q,i)=>o[i]+q*c+x[i]*s+k[i]*d)};
const facteur=(e,val)=>{const c=e.cles;if(!c)return val;for(let i=0;i<c.length-2;i+=2)if(val<=c[i+2]||i>=c.length-4){const t=(val-c[i])/(c[i+2]-c[i]);return c[i+1]+t*(c[i+3]-c[i+1])}return c[1]};
const angle=(o,val)=>(o.extras.deg||0)*facteur(o.extras,val)*Math.PI/180;
const crans=o=>{const e=o.extras,N=(e.noms||'').split('|');if(!/SELECTEUR|BASCULE|LEVIER|ROTATIF/.test(e.typ)||N.length<2)return[];return N.map((t,i)=>({t,val:e.vmin+(e.vmax-e.vmin)*i/(N.length-1)}))};
const projection={convention:'Repere Blender, metres. Pour un point P : U = dot(P - origine, axe_u)/taille[0] ; V = dot(P - origine, axe_v)/taille[1] (V vers le haut, comme dans Blender). origine = coin bas gauche de l image.',planches:{}};
const textes={};let echecs=[];

class Planche{
 constructor(d){Object.assign(this,d);const{u,v,n,o}=this.frame;this.O3=o.map((c,i)=>c+u[i]*this.x0+v[i]*this.y0);this.gw=Math.round(this.w/PAS);this.gh=Math.round(this.h/PAS);const N=this.gw*this.gh;
  this.Z=new Float32Array(N).fill(-1);this.B=new Uint8Array(N);this.Q=new Uint8Array(N);this.U=new Uint8Array(N);this.items=[];this.concernes=[]}
 loc(p){const q=sub(p,this.frame.o);return[dot(q,this.frame.u),dot(q,this.frame.v),dot(q,this.frame.n)]}
 tri(a,b,c,f){const X=p=>(p[0]-this.x0)/PAS-.5,Y=p=>(p[1]-this.y0)/PAS-.5;const ax=X(a),ay=Y(a),bx=X(b),by=Y(b),cx=X(c),cy=Y(c);const D=(bx-ax)*(cy-ay)-(cx-ax)*(by-ay);
  const x0=Math.max(0,Math.floor(Math.min(ax,bx,cx))),x1=Math.min(this.gw-1,Math.ceil(Math.max(ax,bx,cx))),y0=Math.max(0,Math.floor(Math.min(ay,by,cy))),y1=Math.min(this.gh-1,Math.ceil(Math.max(ay,by,cy)));if(Math.abs(D)<1e-9)return;
  for(let y=y0;y<=y1;y++)for(let x=x0;x<=x1;x++){const w1=((x-ax)*(cy-ay)-(cx-ax)*(y-ay))/D,w2=((bx-ax)*(y-ay)-(x-ax)*(by-ay))/D;if(w1<-.02||w2<-.02||w1+w2>1.02)continue;f(y*this.gw+x,a[2]+w1*(b[2]-a[2])+w2*(c[2]-a[2]))}}
 scene(){for(const o of objets.values()){if(!/^(CK_|CB_OP1_|ECRAN|AFF_|PANNEAU_SUP|PLANCHE_BORD|PYLONE_C|CONSOLE|CASQUETTE_POSTE|DESSOUS)/.test(o.nom))continue;const ps=o.prims();let pres=false;const mobile=/^(CK_|CB_OP1_)/.test(o.nom);
   const e=o.extras,states=mobile&&o.axe&&/SELECT|BASCULE|ROTATIF/.test(e.typ)?crans(o).map(c=>angle(o,c.val)):[mobile&&o.axe&&e.cles&&e.typ!='CACHE'?angle(o,e.defaut||0):0];
   const L=this.loc(o.origine);const ici=mobile&&Math.abs(L[2])<.012&&L[0]>this.x0&&L[0]<this.x0+this.w&&L[1]>this.y0&&L[1]<this.y0+this.h;if(ici)this.concernes.push(o.nom);
   const lev=/LEVIER/.test(e.typ||'');const hmax=lev?.09:.05;o.emp??={};const emp=[];
   for(const a of states)for(const p of ps){const v=p.v.map(q=>this.loc(a?rot(q,o.origine,o.axe,a):q));for(let i=0;i<p.id.length;i+=3){const A=v[p.id[i]],B=v[p.id[i+1]],C=v[p.id[i+2]];const mx=Math.max(A[2],B[2],C[2]),mn=Math.min(A[2],B[2],C[2]);if(mx<-.012||mn>hmax)continue;
     if(mobile)this.tri(A,B,C,k=>{this.B[k]|=lev?2:1});else{const g=/PANNEAU|PAROI_GRIS|TABLE/.test(p.mat)?1:0;this.tri(A,B,C,(k,z)=>{if(z<hmax&&z>this.Z[k]){this.Z[k]=z;this.Q[k]=g}})}}}
   if(ici)o.L=L}}
 // empreinte radiale d'un objet dans son etat a (repere local, centre objet)
 emprise(o,a=0){const c=this.loc(o.origine);const r=[];for(const p of o.prims())for(const q of p.v){const l=this.loc(a?rot(q,o.origine,o.axe,a):q);if(l[2]>-.002&&l[2]<.05)r.push([l[0]-c[0],l[1]-c[1],l[2],p.mat])}return r}
 libre(x0,y0,x1,y1,m=.0005,zseul=false){const a=Math.floor((x0-m-this.x0)/PAS),b=Math.ceil((x1+m-this.x0)/PAS),c=Math.floor((y0-m-this.y0)/PAS),d=Math.ceil((y1+m-this.y0)/PAS);if(a<0||c<0||b>=this.gw||d>=this.gh)return false;let mn=9,mx=-9;
  for(let y=c;y<=d;y++)for(let x=a;x<=b;x++){const k=y*this.gw+x;if((!zseul&&this.B[k])||this.U[k]||!this.Q[k])return false;const z=this.Z[k];if(z<mn)mn=z;if(z>mx)mx=z;if(mx-mn>.0004)return false}return mn>-.02}
 marquer(x0,y0,x1,y1){const a=Math.floor((x0-this.x0)/PAS),b=Math.ceil((x1-this.x0)/PAS),c=Math.floor((y0-this.y0)/PAS),d=Math.ceil((y1-this.y0)/PAS);for(let y=Math.max(0,c);y<=Math.min(this.gh-1,d);y++)for(let x=Math.max(0,a);x<=Math.min(this.gw-1,b);x++)this.U[y*this.gw+x]=1}
 boite(t,x,y,h,st='600_75'){const L=t.split('\n'),w=Math.max(...L.map(l=>larg(l,h,st))),H=h+(L.length-1)*h*1.5;return[x-w/2,y-H/2,x+w/2,y+H/2]}
 texte(t,x,y,h,o={}){const st=o.st||'600_75';const b=this.boite(t,x,y,h,st);this.marquer(...b);this.items.push({k:'t',t,x,y,h,st,b,o:o.o||null,role:o.role||'nom',c:o.c});}
 trait(x0,y0,x1,y1,e=.00035,o={}){const m=e/2;const b=[Math.min(x0,x1)-m,Math.min(y0,y1)-m,Math.max(x0,x1)+m,Math.max(y0,y1)+m];if(!o.force&&(Math.abs(x0-x1)<1e-6||Math.abs(y0-y1)<1e-6)&&!this.libre(...b,.0002,o.zseul))return false;if(Math.abs(x0-x1)<.004||Math.abs(y0-y1)<.004)this.marquer(...b);this.items.push({k:'l',p:[x0,y0,x1,y1],e,c:o.c});return true}
 titre(z){const h=z.h||.0026,w=larg(z.titre,h,'600_87');const x=z.x;for(const y of z.ys){if(!this.libre(x-w/2,y-h/2,x+w/2,y+h/2,.0007))continue;this.texte(z.titre,x,y,h,{st:'600_87',role:'titre',c:z.c});const d=z.w/2;
   for(const s of[-1,1]){let fin=d;while(fin>w/2+.004&&!this.libre(Math.min(x+s*(w/2+.002),x+s*fin),y-.0002,Math.max(x+s*(w/2+.002),x+s*fin),y+.0002,.0004))fin-=.0005;if(fin>w/2+.004){this.trait(x+s*(w/2+.002),y,x+s*fin,y,.00035,{c:z.c});const j=z.sens||-1;if(fin>d-.002)this.trait(x+s*fin,y,x+s*fin,y+j*.0028,.00035,{c:z.c})}}return true}
  echecs.push(this.nom+' titre '+z.titre);return false}
 pointe(o){const g=this.emprise(o).filter(q=>q[3]=='INT_GRAVURE');if(!g.length)return null;let x=0,y=0;g.forEach(q=>{x+=q[0];y+=q[1]});const l=Math.hypot(x,y);return l<1e-6?null:[x/l,y/l]}
 rayon(o,a,d){let r=0;for(const q of this.emprise(o,a)){const l=Math.hypot(q[0],q[1]);if(l>1e-5&&(q[0]*d[0]+q[1]*d[1])/l>.94&&l>r)r=l}return r}
 positions(objs,continu=1){ // noms des positions, taille commune a la rangee
  const jobs=[];for(const o of objs){const e=o.extras,c=this.loc(o.origine);
   if(/^(SELECTEUR|ROTATIF)/.test(e.typ)){const p=this.pointe(o);if(!p){echecs.push(this.nom+' sans repere '+o.nom);continue}for(const q of crans(o)){const a=angle(o,q.val);
      // rotation autour de l'axe : signe selon l'axe par rapport a la normale
      const s=Math.sign(dot(o.axe,this.frame.n))||1,A=a*s,d=[p[0]*Math.cos(A)-p[1]*Math.sin(A),p[0]*Math.sin(A)+p[1]*Math.cos(A)];jobs.push({o,c,d,r:this.rayon(o,a,d),t:POS[q.t]??q.t,tic:1})}}
   else if(/^BASCULE/.test(e.typ)){for(const q of crans(o)){const a=angle(o,q.val);const E=this.emprise(o,a);const top=E.reduce((m,z)=>Math.max(m,z[2]),0);const T=E.filter(z=>z[2]>top-.004);let x=0,y=0;T.forEach(z=>{x+=z[0]/T.length;y+=z[1]/T.length});const l=Math.hypot(x,y);
      if(l<.0015){const t=POS[q.t]??q.t;if(t)jobs.push({o,c,d:[1,0],r:.0068,t,tic:0});continue}const d=[x/l,y/l];const U=[...crans(o)].flatMap(w=>this.emprise(o,angle(o,w.val)));let r=.0068;for(const z of U){const g=z[0]*d[0]+z[1]*d[1];if(g>r)r=g}jobs.push({o,c,d,r,t:POS[q.t]??q.t,tic:0,axeV:1})}}
   else if(/^(AXE|AXE_C)$/.test(e.typ)&&continu){const p=this.pointe(o);if(!p)continue;const s=Math.sign(dot(o.axe,this.frame.n))||1;const R=Math.max(...this.emprise(o).map(q=>Math.hypot(q[0],q[1])))+.0011;const a0=Math.atan2(p[1],p[0])+angle(o,e.vmin)*s,a1=Math.atan2(p[1],p[0])+angle(o,e.vmax)*s;this.arc(c,R,a0,a1,e.typ=='AXE_C',o)}}
  for(let h=this.hpos||.0021;h>=.0013;h-=.0001){const pl=[];let ok=true;const U0=this.U.slice();for(const j of jobs){const st='400_75';let trouve=null;const t0=j.r+.0005,t1=t0+(j.tic?.0014:0);if(j.t){const w=larg(j.t,h,st)/2,b=h/2,k=(v,f)=>Math.max(-1,Math.min(1,v*f));
      for(const f of[2.4,1.2,.5,0])for(let g=.0007;g<.009&&!trouve;g+=.00025){const x=j.c[0]+j.d[0]*(t1+g)+w*k(j.d[0],f),y=j.c[1]+j.d[1]*(t1+g)+b*k(j.d[1],2.4);if(this.libre(x-w,y-b,x+w,y+b,.0005))trouve=[x,y]}
      if(!trouve){ok=false;j.echec=1;break}this.marquer(trouve[0]-w,trouve[1]-b,trouve[0]+w,trouve[1]+b)}pl.push([j,trouve,t0,t1])}
   this.U.set(U0);if(ok){for(const[j,p,t0,t1]of pl){if(j.tic)this.trait(j.c[0]+j.d[0]*t0,j.c[1]+j.d[1]*t0,j.c[0]+j.d[0]*t1,j.c[1]+j.d[1]*t1,.00045,{force:1});if(p)this.texte(j.t,p[0],p[1],h,{st:'400_75',o:j.o.nom,role:'position'})}return}}
  echecs.push(this.nom+' positions '+jobs.filter(j=>j.echec).map(j=>j.o.nom+':'+j.t).join())}
 arc(c,R,a0,a1,centre,o){const N=11;this.items.push({k:'a',c,R,a0,a1,o:o.nom,centre});for(let i=0;i<=40;i++){const a=a0+(a1-a0)*i/40;this.marquer(c[0]+Math.cos(a)*R-.0002,c[1]+Math.sin(a)*R-.0002,c[0]+Math.cos(a)*(R+.0012)+.0002,c[1]+Math.sin(a)*(R+.0012)+.0002)}}
 noms(objs,cote='haut'){const T=objs.map(o=>NOMS[o.nom.slice(3)]);objs.forEach((o,i)=>{if(!T[i])echecs.push('sans nom '+o.nom)});
  const ord=cote=='haut'?['haut','bas']:cote=='bas'?['bas','haut']:[cote];const hs=[];for(let h=this.hnom||.0027;h>=.0015;h-=.0001)hs.push(h);
  const E=objs.map(o=>{const st=crans(o).length&&/SELECT|BASC|ROTAT/.test(o.extras.typ)?crans(o).map(c=>angle(o,c.val)):[0];const q=st.flatMap(a=>this.emprise(o,a));return{h:Math.max(...q.map(z=>z[1])),b:Math.min(...q.map(z=>z[1])),g:Math.min(...q.map(z=>z[0])),d:Math.max(...q.map(z=>z[0])),c:this.loc(o.origine)}});
  for(const h of hs)for(const s of ord)for(let g=.0014;g<(this.dmax||.0135);g+=.00025){const P=[];let ok=true;
    for(let i=0;i<objs.length&&ok;i++){const w=larg(T[i]||'?',h,'600_75')/2,e=E[i];let x=e.c[0],y=e.c[1];if(s=='haut')y+=Math.max(...E.map(k=>k.h))+g+h/2;else if(s=='bas')y+=Math.min(...E.map(k=>k.b))-g-h/2;else if(s=='gauche')x+=e.g-g-w;else x+=e.d+g+w;
     ok=this.libre(x-w,y-h/2,x+w,y+h/2,.0009)&&!P.some(q=>Math.abs(q[0]-x)<q[2]+w+.0022&&Math.abs(q[1]-y)<h+.0006);P.push([x,y,w])}
    if(ok){objs.forEach((o,i)=>this.texte(T[i],P[i][0],P[i][1],h,{o:o.nom}));return}if(/gauche|droite/.test(s)&&g>.006)break}
  echecs.push(this.nom+' noms '+objs.map(o=>o.nom))}
 levier(l){const o=objets.get('CK_'+l.o);if(!o)return echecs.push('absent '+l.o);const val=l.valeurs||crans(o).map(c=>c.val);const s=l.cote=='droite'?1:-1;const P=val.map(v=>{const a=angle(o,v)||0;const q=[];for(const p of o.prims())for(const z of p.v){const w=this.loc(a?rot(z,o.origine,o.axe,a):z);q.push(w)}
        const top=Math.max(...q.map(z=>z[2])),T=q.filter(z=>z[2]>top-.024);return[0,1].map(i=>(Math.min(...T.map(z=>z[i]))+Math.max(...T.map(z=>z[i])))/2)});
  // bord de la fente : premiere zone plane vers l'exterieur
  P.forEach((p,i)=>{let x=p[0]+s*.004;while(Math.abs(x-p[0])<.02&&!this.libre(Math.min(x,x+s*.002),p[1]-.0003,Math.max(x,x+s*.002),p[1]+.0003,.0002,true))x+=s*.00025;x+=s*.0008;const lt=l.pos[i]?l.tic||.0035:.002;if(!this.trait(x,p[1],x+s*lt,p[1],.0005,{zseul:1}))echecs.push(this.nom+' cran '+l.o+i);if(l.pos[i]){const w=larg(l.pos[i],l.h,'600_75')/2;let ok=false;for(let d=0;d<.034&&!ok;d+=.0005){const X=x+s*(lt+.0012+w+d);if(this.libre(X-w,p[1]-l.h/2,X+w,p[1]+l.h/2,.0004)){this.texte(l.pos[i],X,p[1],l.h,{o:o.nom,role:'position'});ok=true}}if(!ok)echecs.push(this.nom+' levier '+l.o+' '+l.pos[i])}});
  if(l.titre){const ys=P.map(p=>p[1]),h=.0026,w=larg(l.titre,h,'600_87')/2;let ok=false;for(let d=.0075;d<.03&&!ok;d+=.0005)for(const y of[Math.max(...ys)+d,Math.min(...ys)-d]){for(const dx of[0,s*.006,s*.012,-s*.006]){const X=P[0][0]+dx;if(this.libre(X-w,y-h/2,X+w,y+h/2,.0006)){this.texte(l.titre,X,y,h,{st:'600_87',role:'titre',o:o.nom});ok=true;break}}if(ok)break}if(!ok)echecs.push(this.nom+' titre levier '+l.titre)}}
 composer(){this.scene();
  for(const p of this.plaques){const h=.0026,ht=p.y+p.h/2,bs=p.y-p.h/2;if(p.titre)this.titre({x:p.x,w:p.w-.020,titre:p.titre,ys:p.titreBas?[bs+.0055]:[ht-.0055,ht-.0048,ht-.0065,bs+.0055,bs+.0048],h,c:p.c});for(const z of p.zones||[])this.titre({...z,h:z.h||.0022,ys:[z.y,z.y+.0005,z.y-.0005,z.y+.001,z.y-.001]})}
  for(const l of this.libres||[]){const b=this.boite(l.t,l.x,l.y,l.h);if(this.libre(...b,.0004))this.texte(l.t,l.x,l.y,l.h,{role:'libre',c:l.c,o:l.o});else echecs.push(this.nom+' libre '+l.t)}
  // positions autour d'un disque : le texte s'eloigne du centre jusqu'a trouver la place
  for(const p of this.plaques)for(const a of p.rayons||[]){const c=Math.cos(a.ang),s=Math.sin(a.ang),w=larg(a.t,a.h,'600_75')/2;let ok=false;for(let r=.012;r<.07&&!ok;r+=.0005){const x=a.x+c*(r+w*Math.abs(c)),y=a.y+s*(r+a.h/2);if(this.libre(x-w,y-a.h/2,x+w,y+a.h/2,.0012)){this.texte(a.t,x,y,a.h,{c:a.c});ok=true}}if(!ok)echecs.push(this.nom+' rayon '+a.t)}
  for(const p of this.plaques)for(const l of p.leviers||[])this.levier(l);
  for(const p of this.plaques)for(const a of p.autour||[]){const s={haut:[0,1],bas:[0,-1],gauche:[-1,0],droite:[1,0]}[a.dir];let ok=false;for(let h=a.h;h>=a.h*.75&&!ok;h-=.0001)for(let g=.002;g<.034&&!ok;g+=.00025){const w=larg(a.t,h,'600_75')/2,x=a.x+s[0]*(g+w),y=a.y+s[1]*(g+h/2);if(this.libre(x-w,y-h/2,x+w,y+h/2,.0006)){this.texte(a.t,x,y,h,{c:a.c,o:a.o});ok=true}}if(!ok)echecs.push(this.nom+' autour '+a.t)}
  for(const p of this.plaques)for(const r of p.rangs||[]){const L=r.o.map(k=>objets.get('CK_'+k)||(echecs.push('absent '+k),null)).filter(Boolean);
    // sous un cache : positions de la bascule protegee non gravees autour du cache
    this.positions(L,r.continu??1)}
  for(const p of this.plaques)for(const r of p.rangs||[]){const L=r.o.map(k=>objets.get('CK_'+k)).filter(Boolean);if(L.length)this.noms(L,r.cote)}}
 svg(col='#efeee6'){const s=this.W/this.w,X=x=>((x-this.x0)*s).toFixed(2),Y=y=>((this.y0+this.h-y)*s).toFixed(2);let q='';for(const i of this.items){const c=typeof i.c=='string'?i.c:col;
   if(i.k=='l')q+=`<line x1="${X(i.p[0])}" y1="${Y(i.p[1])}" x2="${X(i.p[2])}" y2="${Y(i.p[3])}" stroke="${c}" stroke-width="${(i.e*s).toFixed(2)}"/>`;
   if(i.k=='a'){const n=48,P=[],Q=[];for(let k=0;k<=n;k++){const a=i.a0+(i.a1-i.a0)*k/n,f=i.centre?Math.abs(2*k/n-1):k/n,e=.00015+.00085*f;P.push(X(i.c[0]+Math.cos(a)*i.R)+','+Y(i.c[1]+Math.sin(a)*i.R));Q.unshift(X(i.c[0]+Math.cos(a)*(i.R+e))+','+Y(i.c[1]+Math.sin(a)*(i.R+e)))}q+=`<polygon points="${P.concat(Q).join(' ')}" fill="${c}"/>`;}
   if(i.k=='t'){const[w,st]=i.st.split('_'),L=i.t.split('\n'),fs=i.h/MET.cap*s;L.forEach((l,k)=>{const y=i.y+(L.length-1)*i.h*.75-k*i.h*1.5-i.h/2;q+=`<text x="${X(i.x-larg(l,i.h,i.st)/2)}" y="${Y(y)}" fill="${c}" style="font-family:${POLICE.replace(/"/g,"'")};font-weight:${w};font-stretch:${st}%;font-size:${fs.toFixed(2)}px;letter-spacing:${(i.h*.06*s).toFixed(2)}px;font-kerning:none;white-space:pre">${l.replace(/&/g,'&amp;')}</text>`})}}
  return`<body style="margin:0;background:transparent"><svg xmlns="http://www.w3.org/2000/svg" width="${this.W}" height="${this.H}" style="display:block">${q}</svg></body>`}
 async rendre(){await nav.page(this.svg(),this.W,this.H);const im=lirePNG(await nav.photo(null,this.W,this.H));const{w,h,d}=im;
  // controle au pixel : aucune gravure sur un obstacle
  let sous=0,encre=0;const s=this.W/this.w;for(let y=0;y<h;y++)for(let x=0;x<w;x++)if(d[(y*w+x)*4+3]>100){encre++;const gx=Math.floor((x+.5)/s/PAS),gy=Math.floor((this.h-(y+.5)/s)/PAS);if((this.B[gy*this.gw+gx]&1||!this.Q[gy*this.gw+gx]))sous++}
  const T=this.items.filter(i=>i.k=='t');let chev=0;for(let i=0;i<T.length;i++)for(let j=i+1;j<T.length;j++){const a=T[i].b,b=T[j].b;if(a[0]<b[2]&&b[0]<a[2]&&a[1]<b[3]&&b[1]<a[3]){chev++;echecs.push(this.nom+' chevauchement '+T[i].t+' / '+T[j].t)}}
  // etale la couleur sous les pixels transparents (evite les franges sombres en mipmap)
  const base=[239,238,230];const emi=new Uint8Array(w*h*3);let lum=new Float32Array(w*h);
  for(let i=0;i<w*h;i++){const a=d[i*4+3];if(a<8)for(let k=0;k<3;k++)d[i*4+k]=base[k];lum[i]=a/255*(Math.max(d[i*4],d[i*4+1],d[i*4+2])>90?1:.0)}
  ecrirePNG(SORTIE+this.nom.toLowerCase()+'_col.png',w,h,4,d);
  // version nuit : blanc chaud retroeclaire, halo leger dans le plexiglas, lampes inegales
  const R=Math.max(2,Math.round(.0011*s));const fl=flou(flou(lum,w,h,R),w,h,R);const sd=[...this.nom].reduce((a,c)=>a*31+c.charCodeAt(0)|0,7);
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){const i=y*w+x,X=x/s/.045,Y=y/s/.045;const v=.86+.14*Math.sin(X*2.1+sd%7)*Math.cos(Y*1.7+sd%5);const e=Math.min(1,lum[i]*v+fl[i]*.10*v);emi[i*3]=255*Math.pow(e,1/1.15);emi[i*3+1]=232*Math.pow(e,1/1.05);emi[i*3+2]=190*e}
  ecrirePNG(SORTIE+this.nom.toLowerCase()+'_emi.png',w,h,3,emi);
  projection.planches[this.nom]={fichiers:{couleur:this.nom.toLowerCase()+'_col.png',emissif:this.nom.toLowerCase()+'_emi.png'},pixels:[w,h],px_par_mm:+(s/1000).toFixed(2),origine:this.O3.map(r6),axe_u:this.frame.u.map(r6),axe_v:this.frame.v.map(r6),normale:this.frame.n.map(r6),taille:[this.w,this.h],piece:this.piece||(/PLAFOND/.test(this.nom)?'PANNEAU_SUPERIEUR':/PYLONE/.test(this.nom)?'PYLONE_CENTRAL':'PLANCHE_BORD'),zone_utile:this.plaques.map(p=>({x:p.x,y:p.y,w:p.w,h:p.h,titre:p.titre||null})),objets:this.concernes,...(this.instances?{instances:this.instances}:{})};
  textes[this.nom]=T.map(i=>({t:i.t,objet:i.o,role:i.role,x:r5(i.x),y:r5(i.y),h_mm:+(i.h*1000).toFixed(1),boite:i.b.map(r5)}));
  const hs=T.map(i=>i.h*1000);return{planche:this.nom,textes:T.length,commandes:this.concernes.length,encre,sous_bouton:sous,chevauchements:chev,h_min_mm:+Math.min(...hs).toFixed(1),h_min_px:+(Math.min(...hs)*s/1000).toFixed(0)}}}
const r6=x=>+x.toFixed(6),r5=x=>+x.toFixed(5);
function flou(a,w,h,R){const t=new Float32Array(w*h),o=new Float32Array(w*h),n=2*R+1;for(let y=0;y<h;y++){let s=0;for(let x=-R;x<=R;x++)s+=a[y*w+Math.min(w-1,Math.max(0,x))];for(let x=0;x<w;x++){t[y*w+x]=s/n;s+=a[y*w+Math.min(w-1,x+R+1)]-a[y*w+Math.max(0,x-R)]}}for(let x=0;x<w;x++){let s=0;for(let y=-R;y<=R;y++)s+=t[Math.min(h-1,Math.max(0,y))*w+x];for(let y=0;y<h;y++){o[y*w+x]=s/n;s+=t[Math.min(h-1,y+R+1)*w+x]-t[Math.max(0,y-R)*w+x]}}return o}
const seul=process.argv[2];const bilan=[];
for(const d of[...PLANCHES,...consoles(objets)]){if(seul&&!d.nom.includes(seul))continue;const p=new Planche(d);p.composer();bilan.push(await p.rendre())}
console.table(bilan);if(echecs.length)console.log('A REPRENDRE\n'+echecs.join('\n'));
if(!seul){fs.writeFileSync(SORTIE+'projection.json',JSON.stringify(projection,null,1));fs.writeFileSync(SORTIE+'textes.json',JSON.stringify(textes));fs.writeFileSync(SORTIE+'controle.json',JSON.stringify({date:new Date().toISOString(),bilan,echecs},null,1))}
await nav.fermer();
