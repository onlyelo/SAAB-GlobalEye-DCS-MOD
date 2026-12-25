// Dégâts et épave du modèle extérieur, tout calculé ici. node outils/textures/degats.mjs, puis node outils/textures/dds.mjs "DEGATS|EPAVE"
// Carreau raccordable de 2,8 m (scripts/edm/degats.py pose la même échelle).
// GE_DEGATS_masque : R, V, B, A = quatre niveaux de dégâts (argument 0,1 / 0,4 / 0,7 / 1) ; plus de 0,85 = trou, en dessous = suie, apprêt et métal nu.
import{fbm,cellules,alea,lim,mix,marche,sortir}from'./bruit.mjs';import{ecrirePNG}from'./png.mjs';import{RACINE}from'./glb.mjs';
const W=2048,N=W*W,M=2.8,PAS=M*1000/W,F=RACINE+'textures/finales/';
const g=fbm(W,W,3,3,5,11),fin=fbm(W,W,24,24,4,23),r=alea(77);
const trou=Array.from({length:4},()=>new Float32Array(N)),bord=Array.from({length:4},()=>new Float32Array(N)),metal=new Float32Array(N),appret=new Float32Array(N),bosse=new Float32Array(N);
// une déchirure : contour irrégulier, rayon R (mm), étirée, visible à partir du niveau n
function impact(n,R,etir){const cx=r()*W,cy=r()*W,a=r()*6.283,ca=Math.cos(a),sa=Math.sin(a),p=Array.from({length:5},(_,k)=>[r()*6.283,(k<2?.16:.13)*(R>30?1.5:.7)/(1+k*.35)]),L=Math.ceil(R*3.2*etir/PAS);
 for(let j=-L;j<=L;j++)for(let i=-L;i<=L;i++){const x=(i*ca+j*sa)*PAS/etir,y=(j*ca-i*sa)*PAS,d=Math.hypot(x,y);if(d>R*3.2)continue;const t=Math.atan2(y,x),q=((Math.round(cy)+j)%W+W)%W*W+((Math.round(cx)+i)%W+W)%W;
  let b=1;for(let k=0;k<5;k++)b+=p[k][1]*Math.sin((k*2+2)*t+p[k][0]);const e=d/(R*b)+fin[q]*.10;
  const h=1-marche(.96,1.04,e),m=1-marche(1.25,1.45,e+fin[q]*.25),ap=1-marche(1.5,1.75,e+fin[q]*.3),s=1-marche(1.2,3.1,e);
  for(let l=n;l<4;l++){if(h>trou[l][q])trou[l][q]=h;const v=Math.max(ap*.80,s*s*.62);if(v>bord[l][q])bord[l][q]=v}
  metal[q]=Math.max(metal[q],m);appret[q]=Math.max(appret[q],ap);bosse[q]+=Math.min(R,60)*.10*Math.exp(-((e-1.05)**2)/.08)}}
const serie=(n,q,a,b,et=1.5)=>{for(let k=0;k<q;k++)impact(n,mix(a,b,r()**2),1+r()*(et-1))};
serie(0,16,7,18);serie(1,26,8,26);serie(1,3,35,60,2);serie(2,40,8,30);serie(2,7,55,110,2.4);serie(3,40,10,40);serie(3,9,110,230,2.2);
const SUIE=[.10,.30,.55,.80],msk=new Uint8Array(N*4),suie=new Float32Array(N);
for(let i=0;i<N;i++){suie[i]=marche(-.55,.75,g[i]+fin[i]*.18);for(let l=0;l<4;l++){const s=SUIE[l]*mix(suie[i],1,l==3?.45:0)*(l==0?marche(.5,1,suie[i]):1);const v=Math.max(bord[l][i],Math.min(.80,s));msk[i*4+l]=Math.round(255*(trou[l][i]>.5?mix(.9,1,trou[l][i]):Math.min(.80,v)+trou[l][i]*.1))}}
ecrirePNG(F+'GE_DEGATS_masque.png',W,W,4,msk);
const couleur=i=>{const s=.018+.022*(fin[i]*.5+.5),me=.34+.10*fin[i],m=metal[i]*(1-.45*suie[i]),a=appret[i]*(1-metal[i])*(1-.6*suie[i]);return[mix(mix(s,.20,a),me,m),mix(mix(s*.95,.19,a),me*1.0,m),mix(mix(s*.9,.075,a),me*1.02,m)]};
sortir('finales','GE_DEGATS',{W,H:W,metres:[M,M],rgb:couleur,h:bosse.map((b,i)=>b+g[i]*7+fin[i]*.5)});
// épave et cassures : métal brûlé, cendre et rouille
{const w=1024,n=w*w,a=fbm(w,w,4,4,6,5),b=fbm(w,w,16,16,5,9),c=fbm(w,w,7,7,5,31),{d1,d2}=cellules(w,w,18,18,3),ce=i=>marche(.35,.95,a[i]+b[i]*.35),ro=i=>marche(.25,.8,c[i]+b[i]*.3)*.8,cl=i=>1-marche(0,.09,d2[i]-d1[i]);
 sortir('finales','GE_EPAVE',{W:w,H:w,metres:[M,M],rgb:i=>{const k=.020+.016*(b[i]*.5+.5),e=ce(i),o=ro(i)*(1-e),p=.75+.25*(1-cl(i));return[mix(mix(k,.115,o),.15,e)*p,mix(mix(k*.95,.052,o),.145,e)*p,mix(mix(k*.9,.026,o),.135,e)*p]},h:a.map((v,i)=>v*16+b[i]*2.5-cl(i)*1.2),rug:i=>lim(.78+.12*b[i]+.1*ce(i)),metal:i=>.35*(1-ce(i))*(1-ro(i))})}
console.log('degats et epave ecrits');
