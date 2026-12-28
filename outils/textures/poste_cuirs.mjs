// Peint les peaux du poste (cuirs, mouton, tresse) avec leurs coutures, plis et usure. node outils/textures/poste_cuirs.mjs [filtre]
// Entree : outils/textures/poste_cuirs/<NOM>.json, ecrit par scripts/blender/poste/{sieges,volant}.py (classe Peau). Sortie : textures/finales/<NOM>_{col,nrm,roughmet}.png
// Chaque carte est en millimetres ; le relief est calcule en millimetres puis converti en normale OpenGL.
import fs from'fs';import{RACINE}from'./glb.mjs';import{ecrirePNG}from'./png.mjs';import{perlin,fbm,cellules,lim,mix,marche}from'./bruit.mjs';
const D=RACINE+'outils/textures/poste_cuirs/',F=RACINE+'textures/finales/',filtre=new RegExp(process.argv[2]||'.'),N=2048,M=N-1;
const hex=c=>[1,3,5].map(i=>parseInt(c.slice(i,i+2),16)/255);
const GENRES={ // col : cuir neuf ; use : cuir use ; r0, r1 : rugosite neuf, use ; g : relief du grain (mm) ; cel : taille du grain (mm)
 cuir_beige:{col:'#c6bba6',use:'#a99d88',r0:.60,r1:.36,g:.075,cel:1.7,fil:'#a89d88',trou:.55},
 cuir_noir:{col:'#1f2023',use:'#474440',r0:.56,r1:.27,g:.085,cel:1.35,fil:'#b9b6ad',trou:.35},
 mouton:{col:'#404146',use:'#4e4c4b',r0:.95,r1:.80},tresse:{col:'#141516',r0:.55}};
const cache={};const memo=(k,f)=>cache[k]||(cache[k]=f());
// laine : bruit blanc etire le long d'un champ de direction (fibres couchees), et touffes de quelques millimetres
function laine(px){const D1=fbm(N,N,Math.round(N/px/15),Math.round(N/px/15),2,71),D2=fbm(N,N,Math.round(N/px/7),Math.round(N/px/7),2,73),T1=fbm(N,N,Math.round(N/px/4.1),Math.round(N/px/4.1),3,79),B=new Float32Array(N*N),o=new Float32Array(N*N);let s=12345;for(let i=0;i<N*N;i++){s=Math.imul(s,1664525)+1013904223|0;B[i]=(s>>>0)/4294967296}
 const l=Math.round(2.2*px);for(let y=0;y<N;y++)for(let x=0;x<N;x++){let v=0;for(const d of[1,-1]){let a=x+.5,b=y+.5;for(let k=0;k<l;k++){const i=(b&M)*N+(a&M);v+=B[i];const g=D1[i]*7+D2[i]*5;a+=d*Math.cos(g);b+=d*Math.sin(g)}}o[y*N+x]=(v/(2*l)-.5)*Math.sqrt(2*l)*1.9}
 return{f:o,t:T1}}
const lit=(T,x,y)=>{const i=Math.floor(x),j=Math.floor(y),a=x-i,b=y-j,p=(j&M)*N,q=((j+1)&M)*N;return mix(mix(T[p+(i&M)],T[p+((i+1)&M)],a),mix(T[q+(i&M)],T[q+((i+1)&M)],a),b)};
function dansPoly(P,x,y){let r=false;for(let i=0,j=P.length-1;i<P.length;j=i++){const[a,b]=P[i],[c,d]=P[j];if((b>y)!=(d>y)&&x<(c-a)*(y-b)/(d-b)+a)r=!r}return r}
function peau(f){const{W,H,px}=f,n=W*H,col=new Uint8Array(n*3).fill(30),nrm=new Uint8Array(n*3),rgh=new Uint8Array(n*3);for(let i=0;i<n;i++){nrm[i*3]=nrm[i*3+1]=128;nrm[i*3+2]=255;rgh[i*3]=255;rgh[i*3+1]=150}
 const gros=memo('gros',()=>fbm(N,N,7,7,4,11)),moyen=memo('moyen'+px,()=>fbm(N,N,Math.round(N/px/9),Math.round(N/px/9),3,23)),fin=memo('fin'+px,()=>perlin(N,N,Math.round(N/px/1.1),Math.round(N/px/1.1),31)),ride=memo('ride',()=>perlin(N,N,64,64,47)),ride2=memo('ride2',()=>fbm(N,N,20,20,3,53));
 f.cartes.forEach((c,ci)=>{const G=GENRES[c.genre],w=Math.round(c.w*px),h=Math.round(c.h*px),m=w*h,ox=(ci*397)&M,oy=(ci*811)&M,Z=new Float32Array(m),R=new Float32Array(m),A=new Float32Array(m).fill(1),C=new Float32Array(m*3),U=new Float32Array(m);
  const base=hex(c.col||G.col),X=i=>c.x0+(i+.5)/px,Y=j=>c.y0+c.h-(j+.5)/px;
  // usure : taches douces, cassees par le bruit
  for(const u of c.usure||[]){const ca=Math.cos((u.rot||0)*Math.PI/180),sa=Math.sin((u.rot||0)*Math.PI/180);for(let j=0;j<h;j++)for(let i=0;i<w;i++){const a=X(i)-u.x,b=Y(j)-u.y,p=(a*ca+b*sa)/u.rx,q=(-a*sa+b*ca)/u.ry,d=p*p+q*q;if(d>7)continue;const k=j*w+i,t=((j+oy)&M)*N+((i+ox)&M);const v=u.f*Math.exp(-d)*(1+.55*moyen[t]+.4*gros[t]);U[k]=U[k]+v-U[k]*lim(v)}}
  // plis : rides etirees le long d'un angle, dans une zone douce
  const PL=new Float32Array(m);for(const u of c.plis||[]){const a0=(u.ang||0)*Math.PI/180,ca=Math.cos(a0),sa=Math.sin(a0),e=u.pas||7;for(let j=0;j<h;j++)for(let i=0;i<w;i++){const a=X(i)-u.x,b=Y(j)-u.y,p=a*ca+b*sa,q=-a*sa+b*ca,d=(p/u.rx)**2+(q/u.ry)**2;if(d>5)continue;const k=j*w+i,g=lit(ride2,(X(i)+300)*3,(Y(j)+300)*3)*6;const v=lit(ride,(p+g+500+ci*70)*32/(e*6),(q+g*.8+500)*32/e);const r=Math.max(0,1-Math.abs(v)*3.2)**2,z=lit(ride2,(p+900)*1.4,(q+900)*1.4);PL[k]=Math.max(PL[k],r*Math.exp(-d)*(u.f||1)*lim(.55+z*.9))}}
  if(c.genre=='mouton'){const T=memo('laine'+px,()=>laine(px)),us=hex(G.use);
   for(let j=0;j<h;j++)for(let i=0;i<w;i++){const k=j*w+i,q=((j+oy)&M)*N+((i+ox)&M),u=lim(U[k]),f=T.f[q],t=T.t[q]*1.25,g=moyen[q];
    Z[k]=t*mix(1.5,.75,u)+f*mix(.42,.26,u)+g*.8;const cl=1+mix(.27,.15,u)*t+mix(.17,.12,u)*f+.09*g+.04*gros[q];for(let a=0;a<3;a++)C[k*3+a]=mix(base[a],us[a],u*.6)*lim(cl,.45,1.35);R[k]=mix(G.r0,G.r1,u);A[k]=lim(.86+.35*t+.10*f,.45,1)}}
  else if(c.genre=='tresse'){const cl=hex('#5c6164');for(let j=0;j<h;j++)for(let i=0;i<w;i++){const k=j*w+i,x=X(i),y=Y(j)+100,l=Math.floor(y/4.2),e0=y/4.2-l,m0=(x+(l&1?y:-y)*.9)/3.3,o=((Math.floor(m0)%2)+2)%2,r=m0-Math.floor(m0),z=Math.sqrt(Math.max(0,1-(2*r-1)**2)),b=z*marche(0,.16,Math.min(e0,1-e0)),v=o?.80:.08;Z[k]=b*.7;for(let a=0;a<3;a++)C[k*3+a]=mix(base[a]*.5,cl[a],v*b*b);R[k]=o?.42:.6;A[k]=.4+.6*b}}
  else{const T=memo('grain'+G.cel+'_'+px,()=>{const q=Math.round(N/(px*G.cel));return cellules(N,N,q,q,61,.9)}),us=hex(c.use||G.use),noir=c.genre=='cuir_noir';
   const d1=T.d1||T[0],d2=T.d2||T[1],id=T.id||T[2];
   for(let j=0;j<h;j++)for(let i=0;i<w;i++){const k=j*w+i,t=((j+oy)&M)*N+((i+ox)&M),u=lim(U[k]),g=marche(.02,.30,d2[t]-d1[t]),p=PL[k];
    Z[k]=(g+(id[t]-.5)*.35)*G.g*(1-.72*u)*(1-.4*p)+moyen[t]*.10+gros[t]*.35-p*.5;
    const cl=1+.055*gros[t]+.04*moyen[t]+(g-.75)*(noir?.14:.07)*(1-.6*u)-(noir?.30:.13)*p+.03*fin[t];for(let a=0;a<3;a++)C[k*3+a]=mix(base[a],us[a],u*(noir?.72:.42))*cl;R[k]=mix(G.r0,G.r1,u)+(1-g)*.10+.05*moyen[t]+.10*p;A[k]=1-.35*p}}
  // coutures
  for(const s of c.coutures||[]){const B=new Float32Array(m).fill(99),S=new Float32Array(m),mg=13;let L=0;const P=s.ferme?[...s.p,s.p[0]]:s.p;
   for(let a=0;a<P.length-1;a++){const[x0,y0]=P[a],[x1,y1]=P[a+1],l=Math.hypot(x1-x0,y1-y0);if(l<1e-6)continue;const tx=(x1-x0)/l,ty=(y1-y0)/l,i0=Math.max(0,Math.floor((Math.min(x0,x1)-mg-c.x0)*px)),i1=Math.min(w-1,Math.ceil((Math.max(x0,x1)+mg-c.x0)*px)),j0=Math.max(0,Math.floor((c.y0+c.h-Math.max(y0,y1)-mg)*px)),j1=Math.min(h-1,Math.ceil((c.y0+c.h-Math.min(y0,y1)+mg)*px));
    for(let j=j0;j<=j1;j++)for(let i=i0;i<=i1;i++){const a2=X(i)-x0,b2=Y(j)-y0,q=a2*tx+b2*ty,z=lim(q,0,l),d=Math.hypot(a2-tx*z,b2-ty*z);if(d<Math.abs(B[j*w+i])){B[j*w+i]=(a2*ty-b2*tx>0?1:-1)*Math.max(d,1e-4);S[j*w+i]=L+z}}L+=l}
   const pr=s.prof??1.1,rg=s.rangs||[],pas=s.pas||5,fi=hex(s.fil||G.fil||'#999999'),ep=s.ep||.45;
   for(let k=0;k<m;k++){const d=B[k],e=Math.abs(d);if(e>mg)continue;const v=S[k];
    if(pr){const cr=Math.exp(-((e/1.7)**2)),bo=Math.exp(-(((e-4.2)/2.6)**2));Z[k]+=-pr*cr+pr*.28*bo*(1+.55*Math.sin(v*6.2832/(pas*2.3)+Math.sin(v*.21)*2))-.35*pr*Math.exp(-((e/7)**2));const li=Math.exp(-((e/.55)**2)),q=1-.62*li-.16*cr;for(let a=0;a<3;a++)C[k*3+a]*=q;A[k]*=1-.55*li-.15*cr}
    else if(s.jonc){Z[k]+=0}
    for(const o of rg){const t=(d-o)/ep;if(Math.abs(t)<2.1){const ph=((v/pas)%1+1)%1,on=ph<.74;if(Math.abs(t)<1&&on){const b=Math.sqrt(1-t*t),q=Math.min(1,Math.sin(Math.PI*ph/.74)*2.2),to=1+.16*Math.sin((v*1.9+t*.7)*6.2832);Z[k]+=.42*b*q;const cl=(.55+.45*b)*to*(.7+.3*q);for(let a=0;a<3;a++)C[k*3+a]=mix(C[k*3+a],fi[a]*cl,Math.min(1,b*2.2));R[k]=.62}
      else{const f1=Math.exp(-t*t*1.1);if(on){Z[k]-=.14*f1;for(let a=0;a<3;a++)C[k*3+a]*=1-.28*f1}else{Z[k]-=.30*f1;for(let a=0;a<3;a++)C[k*3+a]*=1-(1-(G.trou||.4))*f1}}}}}}
  // lettres en creux : polygones, bord adouci par 3x3 echantillons
  if(c.lettres){const E=new Float32Array(m);for(const l of c.lettres){let a=1e9,b=-1e9,p=1e9,q=-1e9;for(const P of l)for(const[x,y]of P){a=Math.min(a,x);b=Math.max(b,x);p=Math.min(p,y);q=Math.max(q,y)}const i0=Math.max(0,Math.floor((a-c.x0)*px)-1),i1=Math.min(w-1,Math.ceil((b-c.x0)*px)+1),j0=Math.max(0,Math.floor((c.y0+c.h-q)*px)-1),j1=Math.min(h-1,Math.ceil((c.y0+c.h-p)*px)+1);for(let j=j0;j<=j1;j++)for(let i=i0;i<=i1;i++){let s=0;for(let u=0;u<9;u++){const x=X(i)+((u%3)-1)/3/px,y=Y(j)+((u/3|0)-1)/3/px;let r=false;for(const P of l)if(dansPoly(P,x,y))r=!r;s+=r}E[j*w+i]=Math.max(E[j*w+i],s/9)}}
   let g=E;const r=Math.max(1,Math.round(.55*px));for(let t=0;t<2;t++){const o=new Float32Array(m);for(let j=0;j<h;j++)for(let i=0;i<w;i++){let s=0,q=0;for(let b=-r;b<=r;b++){const jj=t?j:j+b,ii=t?i+b:i;if(jj<0||ii<0||jj>=h||ii>=w)continue;s+=g[jj*w+ii];q++}o[j*w+i]=s/q}g=o}
   for(let k=0;k<m;k++){Z[k]-=(c.creux||1.4)*g[k];const b=4*g[k]*(1-g[k]);for(let a=0;a<3;a++)C[k*3+a]*=1-.10*g[k]-.22*b;R[k]-=.10*g[k];A[k]*=1-.30*b}}
  // ecriture, bord de 2 pixels prolonge
  const mp=3;for(let j=-mp;j<h+mp;j++)for(let i=-mp;i<w+mp;i++){const gx=Math.round(c.x)+i,gy=Math.round(c.y)+j;if(gx<0||gy<0||gx>=W||gy>=H)continue;const a=lim(i,0,w-1),b=lim(j,0,h-1),k=b*w+a,o=(gy*W+gx)*3;
   for(let q=0;q<3;q++)col[o+q]=lim(Math.round(C[k*3+q]*255+(((gx*7+gy*13+q*5)%8)/8-.5)),0,255);
   const nx=-(Z[b*w+Math.min(w-1,a+1)]-Z[b*w+Math.max(0,a-1)])/2*px,ny=(Z[Math.min(h-1,b+1)*w+a]-Z[Math.max(0,b-1)*w+a])/2*px,l=1/Math.sqrt(nx*nx+ny*ny+1);nrm[o]=Math.round((nx*l*.5+.5)*255);nrm[o+1]=Math.round((ny*l*.5+.5)*255);nrm[o+2]=Math.round((l*.5+.5)*255);
   rgh[o]=Math.round(lim(A[k])*255);rgh[o+1]=Math.round(lim(R[k],.05,1)*255);rgh[o+2]=0}});
 ecrirePNG(F+f.nom+'_col.png',W,H,3,col);ecrirePNG(F+f.nom+'_nrm.png',W,H,3,nrm);ecrirePNG(F+f.nom+'_roughmet.png',W,H,3,rgh)}
for(const f of fs.readdirSync(D))if(f.endsWith('.json')&&filtre.test(f)){const t=Date.now();peau(JSON.parse(fs.readFileSync(D+f,'utf8')));console.log(f,((Date.now()-t)/1000).toFixed(1)+' s')}
