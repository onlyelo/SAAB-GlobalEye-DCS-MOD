// Peint les feuilles du nouveau poste (cockpit/poste/*.json, ecrites par scripts/blender/247_poste.py) et ses matieres unies. node outils/textures/poste.mjs [filtre]
// Sorties : textures/finales/<NOM>_{col,emi,nrm,roughmet}.png. Couleurs en sRGB absolu ; le motif ne donne que le grain.
import fs from'fs';import http from'http';import{RACINE}from'./glb.mjs';import{ouvrir}from'./chrome.mjs';
const T=RACINE+'textures/',F=T+'finales/',J=RACINE+'cockpit/poste/',filtre=new RegExp(process.argv[2]||'.');
const DM=RACINE+'outils/textures/poste_matieres/',MATIERES=Object.assign({},...fs.readdirSync(DM).filter(f=>f.endsWith('.json')).map(f=>JSON.parse(fs.readFileSync(DM+f,'utf8')))); // un fichier par zone : nom -> [motif, couleur, contraste, rugosite, taille du motif en mm]
const MES=JSON.parse(fs.readFileSync(T+'motifs/motifs.json')),FOND={plaque:['panneau_noir',.8,.92],touche:['plastique_bouton',.8,1],rond:['plastique_bouton',.8,1]};
const page=`<body><script>const S={};const im=async n=>{if(S[n])return S[n];const i=new Image();i.src='file:///${T}'+n;await i.decode();return S[n]=i};const can=(w,h)=>{const c=new OffscreenCanvas(Math.round(w),Math.round(h)),x=c.getContext('2d',{willReadFrequently:true});x.imageSmoothingQuality='high';return[c,x]};
const env=async(c,n)=>{const b=await c.convertToBlob({type:'image/png'});const r=await fetch(URL0+n,{method:'POST',body:b});if(!r.ok)throw Error(n)};
let g=7;const al=()=>{g=(g*16807)%2147483647;return g/2147483647};const hex=c=>[1,3,5].map(i=>parseInt(c.slice(i,i+2),16));
const teinte=async(mo,col,k,px)=>{const i=await im('motifs/'+mo+'_col.png'),[c,x]=can(px,px);x.drawImage(i,0,0,px,px);const D=x.getImageData(0,0,px,px),d=D.data;let m=0;for(let q=0;q<d.length;q+=4)m+=d[q]+d[q+1]+d[q+2];m/=d.length*.75;const h=hex(col);for(let q=0;q<d.length;q+=4){const r=1+((d[q]+d[q+1]+d[q+2])/3/m-1)*k;for(let j=0;j<3;j++)d[q+j]=Math.min(255,h[j]*Math.min(1.6,Math.max(.4,r)));d[q+3]=255}x.putImageData(D,0,0);return c};
const rough=async(mo,k,px,met)=>{const i=await im('motifs/'+mo+'_roughmet.png'),[c,x]=can(px,px);x.drawImage(i,0,0,px,px);const D=x.getImageData(0,0,px,px),d=D.data;for(let q=0;q<d.length;q+=4){d[q+1]=Math.min(250,Math.max(12,d[q+1]*k));d[q+3]=255}x.putImageData(D,0,0);return c};
const norm=async(mo,px)=>{const i=await im('motifs/'+mo+'_nrm.png'),[c,x]=can(px,px);x.drawImage(i,0,0,px,px);return c};
window.unie=async(n,mo,col,k,r)=>{const s=1024;await env(await teinte(mo,col,k,s),n+'_col.png');await env(await norm(mo,s),n+'_nrm.png');await env(await rough(mo,r??1,s),n+'_roughmet.png')};
const POL="Bahnschrift, 'Arial Narrow', sans-serif";
const dessine=(x,R,px,mode)=>{ // mode : col, emi, rug
 const E='#ffd9a3',U=d=>mode=='emi'?(d.emi===0||d.emi===false?null:d.emi||(d.col&&d.g!='aplat'?d.col:d.g=='aplat'&&d.col!='${'#f1eee4'}'?null:E)):mode=='rug'?'rgb(255,120,0)':d.col||'#f1eee4';
 x.save();x.translate(R.x-R.x0*px,R.y+(R.h+R.y0)*px);x.scale(px,-px);x.lineCap='butt';x.lineJoin='miter';
 for(const d of R.dessins){const c=U(d);if(!c)continue;x.fillStyle=x.strokeStyle=c;x.lineWidth=d.e||.45;
  const pol=h=>{x.fontStretch=d.etroit?'condensed':'semi-condensed';x.font=(d.graisse||600)+' '+(h/.7)+'px '+POL;x.letterSpacing=(h*.035)+'px'};
  if(d.g=='trait'){x.beginPath();d.p.forEach((p,i)=>i?x.lineTo(...p):x.moveTo(...p));d.ferme&&x.closePath();x.stroke()}
  else if(d.g=='aplat'){x.beginPath();d.p.forEach((p,i)=>i?x.lineTo(...p):x.moveTo(...p));x.closePath();x.fill()}
  else if(d.g=='arc'){x.beginPath();x.arc(d.x,d.y,d.r,d.a0*Math.PI/180,d.a1*Math.PI/180);x.stroke()}
  else if(d.g=='texte'){x.save();x.translate(d.x,d.y);x.rotate((d.rot||0)*Math.PI/180);x.scale(1,-1);pol(d.h);const w=x.measureText(d.t).width-d.h*.035,k=d.larg&&w>d.larg?d.larg/w:1;x.scale(k,1);x.textAlign='left';x.textBaseline='alphabetic';x.fillText(d.t,d.ancre=='g'?0:d.ancre=='d'?-w:-w/2,d.h/2);x.restore()}
  else if(d.g=='arrondi'){pol(d.h);x.textAlign='center';x.textBaseline='alphabetic';const L=[...d.t],W=L.map(c=>x.measureText(c).width),s=W.reduce((a,b)=>a+b,0),r=d.dedans?d.r+d.h/2:d.r-d.h/2;let u=-s/2;L.forEach((c,i)=>{const m=(u+W[i]/2)/(d.r);u+=W[i];const a=d.a*Math.PI/180+(d.dedans?m:-m);x.save();x.translate(d.x+r*Math.cos(a),d.y+r*Math.sin(a));x.rotate(a+(d.dedans?Math.PI/2:-Math.PI/2));x.scale(1,-1);x.fillText(c,0,0);x.restore()})}
 }x.restore()};
window.feuille=async(f,FOND,MES)=>{const{W,H,px}=f,[c,x]=can(W,H),[e,y]=can(W,H),[n,z]=can(W/2,H/2),[b,q]=can(W/2,H/2);x.fillStyle='#202020';x.fillRect(0,0,W,H);y.fillStyle='#000';y.fillRect(0,0,W,H);z.fillStyle='#8080ff';z.fillRect(0,0,W,H);q.fillStyle='rgb(255,150,0)';q.fillRect(0,0,W,H);z.scale(.5,.5);q.scale(.5,.5);
 for(const R of f.rects){const[mo,k,ru]=FOND[R.genre],s=Math.round(MES[mo].metres[0]*1000*px),w=R.w*px,h=R.h*px,zone=(X,img,m=2)=>{X.save();X.beginPath();X.rect(R.x-m,R.y-m,w+2*m,h+2*m);X.clip();if(img){for(let a=R.x-m;a<R.x+w+m;a+=img.width*(img.k||1))for(let v=R.y-m;v<R.y+h+m;v+=img.height*(img.k||1))X.drawImage(img,a,v,img.width*(img.k||1),img.height*(img.k||1))}};
  const cle=mo+R.fond+s,t=S[cle]||(S[cle]=await teinte(mo,R.fond,k,Math.min(s,2048)));t.k=s/t.width;zone(x,t);
  const P=(X,Y)=>[R.x+(X-R.x0)*px,R.y+(R.h-(Y-R.y0))*px];
  if(R.genre=='plaque'){
   for(let i=0;i<w*h/60000;i++){const a=R.x+al()*w,v=R.y+al()*h,r=(12+al()*45)*px,o=x.createRadialGradient(a,v,0,a,v,r),l=al()<.5;o.addColorStop(0,l?'rgba(255,248,232,.035)':'rgba(20,16,10,.05)');o.addColorStop(1,'rgba(0,0,0,0)');x.fillStyle=o;x.fillRect(a-r,v-r,2*r,2*r)}
   for(const T of R.trous){const[a,v]=P((T[0]+T[2])/2,(T[1]+T[3])/2),r=Math.hypot(T[2]-T[0],T[3]-T[1])/2*px;for(let i=0;i<5;i++){const da=(al()-.5)*r*.5,dv=(al()-.35)*r*.5,rr=r*(1.05+al()*.45),o=x.createRadialGradient(a+da,v+dv,r*.55,a+da,v+dv,rr);o.addColorStop(0,'rgba(24,18,10,.085)');o.addColorStop(1,'rgba(24,18,10,0)');x.fillStyle=o;x.beginPath();x.arc(a+da,v+dv,rr,0,7);x.fill()}
    for(let i=0;i<4;i++){const an=al()*6.3,q0=r*(.75+al()*.6),l=(1+al()*4)*px,d=an+1.2+al()*.8;x.strokeStyle=al()<.6?'rgba(255,250,238,.10)':'rgba(15,12,8,.12)';x.lineWidth=(.05+al()*.07)*px;x.beginPath();x.moveTo(a+q0*Math.cos(an),v+q0*Math.sin(an));x.lineTo(a+q0*Math.cos(an)+l*Math.cos(d),v+q0*Math.sin(an)+l*Math.sin(d));x.stroke()}}
   for(let i=0;i<(w+h)/px/9;i++){const c4=al()*(2*w+2*h),B=c4<w?[c4,0]:c4<w+h?[w,c4-w]:c4<2*w+h?[c4-w-h,h]:[0,c4-2*w-h],r=(.15+al()*al()*.7)*px;x.fillStyle='rgba(205,200,188,'+(.10+al()*.25)+')';x.beginPath();x.ellipse(R.x+B[0],R.y+B[1],r*(1+al()),r*.7,al()*3,0,7);x.fill()}}
  else if(R.genre=='touche'){const o=x.createRadialGradient(R.x+w/2,R.y+h/2,0,R.x+w/2,R.y+h/2,Math.max(w,h)*.6);o.addColorStop(0,'rgba(120,116,108,.10)');o.addColorStop(.6,'rgba(120,116,108,.03)');o.addColorStop(1,'rgba(0,0,0,.12)');x.fillStyle=o;x.fillRect(R.x,R.y,w,h)}
  if(R.genre=='plaque'){x.save();x.translate(.05*px,.07*px);x.globalAlpha=.35;x.filter='brightness(0)';dessine(x,R,px,'col');x.restore()}
  dessine(x,R,px,'col');x.restore();zone(y);dessine(y,R,px,'emi');y.restore();
  const N=S['n'+mo+s]||(S['n'+mo+s]=await norm(mo,Math.min(s,1024)));N.k=s/N.width;zone(z,N);z.restore();const Q=S['r'+mo+s+ru]||(S['r'+mo+s+ru]=await rough(mo,ru,Math.min(s,1024)));Q.k=s/Q.width;zone(q,Q);
  if(R.genre=='plaque')for(const T of R.trous){const[a,v]=P((T[0]+T[2])/2,(T[1]+T[3])/2),r=Math.hypot(T[2]-T[0],T[3]-T[1])/2*px,o=q.createRadialGradient(a,v,r*.5,a,v,r*1.5);o.addColorStop(0,'rgba(255,95,0,.35)');o.addColorStop(1,'rgba(255,95,0,0)');q.fillStyle=o;q.fillRect(a-r*1.5,v-r*1.5,3*r,3*r)}
  dessine(q,R,px,'rug');q.restore()}
 await env(c,f.nom+'_col.png');await env(e,f.nom+'_emi.png');await env(n,f.nom+'_nrm.png');await env(b,f.nom+'_roughmet.png')}</script>`;
const srv=http.createServer((q,r)=>{for(const h of['Origin','Headers','Methods'])r.setHeader('Access-Control-Allow-'+h,'*');r.setHeader('Access-Control-Allow-Private-Network','true');if(q.method!='POST'){r.end();return}const n=decodeURIComponent(q.url.slice(1));if(!/^[A-Z][A-Z0-9_a-z]+\.png$/.test(n)){r.statusCode=400;return r.end()}q.pipe(fs.createWriteStream(F+n)).on('finish',()=>r.end())});await new Promise(r=>srv.listen(0,'127.0.0.1',r));
const nav=await ouvrir();await nav.page(page.replace('const S={}',`const URL0='http://127.0.0.1:${srv.address().port}/',S={}`),100,100,false);
for(const[n,a]of Object.entries(MATIERES))if(filtre.test(n)){await nav.js(`unie(${[n,...a.slice(0,4)].map(v=>JSON.stringify(v)).join(',')})`);console.log(n)}
for(const f of fs.readdirSync(J))if(f.endsWith('.json')&&filtre.test(f)){await nav.js(`feuille(${fs.readFileSync(J+f,'utf8')},${JSON.stringify(FOND)},${JSON.stringify(MES)})`);console.log(f)}
await nav.fermer();srv.close();process.exit(0);
