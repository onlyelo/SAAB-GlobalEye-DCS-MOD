// Joints de toles, rivets, trappes et salissures : planches de detail de l'exterieur. node outils/textures/exterieur.mjs
import fs from'fs';import{RACINE}from'./glb.mjs';import{fbm,perlin,blanc,sortir,lim,mix,marche,alea}from'./bruit.mjs';
const D=RACINE+'textures/exterieur/';const g2=(d,s)=>Math.exp(-d*d/s/s);
// --- tete de rivet fraise : leger creux annulaire, bombe au centre. d en mm, r rayon
const rivet=(d,r)=>-.10*g2(d-r,.55)+(d<r?.025*(1-d*d/r/r):0);const rivC=(d,r)=>.28*g2(d-r,.7);
const vis=(dx,dy,r)=>{const d=Math.hypot(dx,dy);const f=d<r*.62?Math.max(g2(dx,.55),g2(dy,.55)):0;return[-.16*g2(d-r,.6)-f*.35-(d<r?.03:0),.6*g2(d-r,.8)+f*.55]};
// ---------- bandes de joint : 2048 x 2048, 0,5 mm par pixel, 16 bandes de 128 px (64 mm), raccord selon U (1,024 m)
{const W=2048,H=2048,B=128,p=.5;const h=new Float32Array(W*H),a=new Float32Array(W*H),ru=new Float32Array(W*H),me=new Float32Array(W*H),cl=new Float32Array(W*H);
const n=fbm(W,H,16,64,5,501),n2=fbm(W,H,10,128,4,502),r=alea(503);
const J=[['joint_simple','joint affleurant de 1,5 mm'],['joint_rivets_1','joint avec un rang de rivets de chaque cote'],['joint_rivets_2','joint avec deux rangs decales de chaque cote'],['rivets_1','rang de rivets sans joint (lisse ou nervure)'],['rivets_2','double rang de rivets sans joint (cadre)'],['joint_mastic','joint large au mastic sombre : bords d attaque, vitres'],['recouvrement','tole en recouvrement et un rang de rivets'],['joint_vis','panneau demontable, vis cruciformes tous les 64 mm'],['joint_gouverne','fente de gouverne ou de volet, 9 mm'],['charniere','charniere a piano'],['joint_use','joint simple a peinture ecaillee'],['bande_scellement','ruban de protection en relief leger']];
const rang=(x,y0,pas,dec,f,y)=>{const u=((x-dec)/pas);const k=Math.round(u);f((u-k)*pas,y-y0,((k%(1024/pas))+1024/pas)%(1024/pas))};
J.forEach(([nom],b)=>{const tir=Array.from({length:200},()=>r());for(let y=0;y<B;y++)for(let x=0;x<W;x++){const i=(b*B+y)*W+x,X=x*p,Y=(y+.5)*p-32;let z=0,s=0,R=0,M=0,C=0;
 const joint=(w,prof,noir)=>{const d=Math.abs(Y)-w/2;const c=1-marche(-.35,.35,d);z-=prof*c;s=Math.max(s,noir*c,.28*g2(Math.max(d,0),2.2+n2[i]*.6)*(1+n[i]*.4));R+=c*.25};
 const riv=(y0,pas,dec,ra=2.4)=>rang(X,y0,pas,dec,(dx,dy,k)=>{const d=Math.hypot(dx,dy);if(d<ra+2.5){z+=rivet(d,ra);s=Math.max(s,rivC(d,ra)*(.6+.7*tir[(k*7+(y0*3|0)+99)%200]));}},Y);
 if(nom=='joint_simple')joint(1.5,.5,.80);
 if(nom=='joint_rivets_1'){joint(1.5,.5,.80);riv(-12,25.6,0);riv(12,25.6,0)}
 if(nom=='joint_rivets_2'){joint(1.5,.5,.80);riv(-11,25.6,0);riv(-23,25.6,12.8);riv(11,25.6,0);riv(23,25.6,12.8)}
 if(nom=='rivets_1')riv(0,25.6,0);
 if(nom=='rivets_2'){riv(-9,25.6,0);riv(9,25.6,12.8)}
 if(nom=='joint_mastic'){joint(5+n[i]*.35,.35,.86);R=lim(R)*1.3;riv(-13,20.48,0);riv(13,20.48,0)}
 if(nom=='recouvrement'){z+=(1-marche(-.5,.5,Y))*.9-.45*0;s=Math.max(s,.75*g2(Y,.9),Y>0?.30*g2(Y,5)*(1+n[i]*.4):0);riv(-13,25.6,0)}
 if(nom=='joint_vis'){joint(1.8,.6,.85);for(const y0 of[-10])rang(X,y0,64,0,(dx,dy,k)=>{const t=tir[k]*3.14,c=Math.cos(t),q=Math.sin(t),v=vis(dx*c+dy*q,-dx*q+dy*c,4.2);if(Math.hypot(dx,dy)<7){z+=v[0];s=Math.max(s,v[1]);const f=Math.hypot(dx,dy)<4?.5*lim(n[i]+tir[k+30]-.3):0;M=f;C=f}},Y)}
 if(nom=='joint_gouverne'){joint(9,2.4,.94)}
 if(nom=='charniere'){const d=Math.abs(Y);if(d<4){z+=Math.sqrt(Math.max(0,1-(d/4)**2))*2.4;const u=X%32;const f=g2(Math.min(u,32-u),.8);z-=f*1.4;s=Math.max(s,f*.8);M=.55*(1-f);C=.35}s=Math.max(s,.7*g2(d-4.4,.9));riv(-15,32,16);riv(15,32,16)}
 if(nom=='joint_use'){joint(1.6,.5,.85);const e=marche(.35,.75,n[i]*.55+g2(Y,5)*.75+n2[i]*.2-.12);z-=e*.05*(Math.abs(Y)>1?1:0);C=e*.85*(Math.abs(Y)>1?1:0);M=C*.9;R-=C*.1}
 if(nom=='bande_scellement'){const d=Math.abs(Y)-22;const c=1-marche(-.5,.5,d);z+=c*.12;s=Math.max(s,.35*g2(d,.9));R-=c*.06}
 const bord=marche(0,6,32-Math.abs(Y));h[i]=z*bord;a[i]=lim(s*bord);ru[i]=R*bord;me[i]=M*bord;cl[i]=C*bord}});
sortir('exterieur','joints',{W,H,metres:[1.024,1.024],period:[1,0],rgb:i=>{const c=cl[i]/(cl[i]+a[i]+1e-4);return[mix(.028,.50,c),mix(.027,.50,c),mix(.026,.49,c)]},alpha:i=>lim(a[i]+cl[i]),h,rug:i=>.42+ru[i]*.9+a[i]*.25,metal:i=>me[i],occ:i=>1-lim(a[i])*.45});
fs.writeFileSync(D+'joints.json',JSON.stringify({fichiers:['joints_col.png','joints_nrm.png','joints_roughmet.png'],pixels:[W,H],mm_par_pixel:.5,longueur_m:1.024,largeur_m:.064,usage:'Bande n : V de 1-(n+1)/16 a 1-n/16, centre du joint au milieu. U avance le long du joint, 1 tour = 1,024 m. L alpha de la couleur melange le noir du joint par-dessus la peinture ; la normale se combine (somme des pentes) avec celle du motif. Bande recouvrement : la tole du dessus est cote V haut.'.replace('cote V haut','du cote V haut'),bandes:Object.fromEntries(J.map(([k,d],i)=>[k,{indice:i,v:[1-(i+1)/16,1-i/16],description:d}]))},null,1))}
// ---------- trappes : 4096 x 4096, 0,5 mm par pixel, 16 cases de 512 mm
{const W=4096,H=4096,C=1024,p=.5;const h=new Float32Array(W*H),a=new Float32Array(W*H),me=new Float32Array(W*H),cl=new Float32Array(W*H),ru=new Float32Array(W*H),de=new Float32Array(W*H);const n=fbm(W,H,32,32,5,521),r=alea(522);
const sdR=(x,y,w,q,c)=>{const X=Math.abs(x)-w/2+c,Y=Math.abs(y)-q/2+c;return Math.hypot(Math.max(X,0),Math.max(Y,0))+Math.min(Math.max(X,Y),0)-c};const sdE=(x,y,w,q)=>{const k=Math.hypot(x/(w/2),y/(q/2)),m=Math.hypot(x/(w/2)**2,y/(q/2)**2);return m<1e-9?-Math.min(w,q)/2:k*(k-1)/m};
const visRect=(w,q,c,m,pas)=>{const L=[];const nx=Math.max(1,Math.round((w-2*m)/pas)),ny=Math.max(1,Math.round((q-2*m)/pas));for(let i=0;i<=nx;i++){const x=-w/2+m+(w-2*m)*i/nx;L.push([x,-q/2+m],[x,q/2-m])}for(let i=1;i<ny;i++){const y=-q/2+m+(q-2*m)*i/ny;L.push([-w/2+m,y],[w/2-m,y])}return L};const visEll=(w,q,m,k)=>Array.from({length:k},(_,i)=>{const t=i/k*6.2832;return[Math.cos(t)*(w/2-m),Math.sin(t)*(q/2-m)]});
const T=[['panneau_vis_300x200',300,200,{c:18,v:[11,46]}],['panneau_vis_200x150',200,150,{c:14,v:[10,44]}],['panneau_avionique_460x420',460,420,{c:24,v:[13,55]}],['trappe_loquets_400x260',400,260,{c:20,l:2,ch:1}],['carburant_pression_220',220,220,{c:26,l:1,ch:1}],['prise_de_parc_260x180',260,180,{c:20,l:2,ch:1}],['trappe_huile_200x160',200,160,{c:40,l:1,ch:1}],['ovale_vis_260x160',260,160,{e:1,ve:16}],['rond_vis_140',140,140,{e:1,ve:10}],['bouchon_carburant_90',90,90,{e:1,b:1}],['purge_40',40,40,{e:1,pu:1}],['plaque_statique_110',110,110,{e:1,st:1}],['trappe_oxygene_170x130',170,130,{c:16,l:1,ch:1}],['ouies_300x160',300,160,{c:12,ou:6}],['prise_naca_260x120',260,120,{na:1}],['trappe_service_300x360',300,360,{c:30,l:3,ch:1}]];
T.forEach(([nom,w,q,o],k)=>{const V=o.v?visRect(w,q,o.c,...o.v):o.ve?visEll(w,q,10,o.ve):[];const al=V.map(()=>[r()*3.14,r()]);const cx=k%4,cy=k>>2;for(let y=0;y<C;y++)for(let x=0;x<C;x++){const i=(cy*C+y)*W+cx*C+x,X=(x+.5)*p-256,Y=256-(y+.5)*p;let z=0,s=0,M=0,K=0,R=0,d;
 if(o.na){const t=lim((X+w/2)/w),wl=(8+52*t*t*(3-2*t)*.9);d=Math.max(Math.abs(Y)-wl,Math.abs(X)-w/2);const c=1-marche(-1,1,d);z=-c*t*22;s=Math.max(.6*g2(d,1.2),c*t*t*.9);const f=g2(X-w/2,2)*(Math.abs(Y)<wl?1:0);s=Math.max(s,f)}
 else{d=o.e?sdE(X,Y,w,q):sdR(X,Y,w,q,o.c);const j=g2(d,.85);z-=j*.55;s=Math.max(s,.85*j,.22*g2(d,4)*(1+n[i]*.5));R+=j*.2;
 if(o.ch){const y0=q/2-3;const e=Math.abs(Y-y0),L=Math.abs(X)<w/2-o.c-6;if(L&&e<3){z+=Math.sqrt(1-(e/3)**2)*1.2;const u=((X%26)+26)%26,f=g2(Math.min(u,26-u),.7);z-=f;s=Math.max(s,f*.7,.6*g2(e-3,.7))}}
 if(o.l)for(let m=0;m<o.l;m++){const x0=(m-(o.l-1)/2)*w/(o.l+.4),dx=X-x0,dy=Y+q/2-17,b=sdR(dx,dy,18,30,3),g=g2(b,.7);z-=g*.35;s=Math.max(s,g*.75);const t=sdR(dx,dy+7,12,9,2);const e=g2(t,.6);z-=e*.25+(t<0?.12:0);s=Math.max(s,e*.6);if(b<0){M=.35*lim(.6+n[i]);K=.30}}
 if(o.b){const b=sdE(X,Y,62,62);z-=g2(b,.8)*.4;s=Math.max(s,g2(b,.8)*.75);const f=sdR(X,Y,36,9,4);z-=(1-marche(-1,1,f))*2.2;s=Math.max(s,(1-marche(-.6,.6,f))*.75);if(d<0){M=.8;K=.7}}
 if(o.pu){const f=Math.hypot(X,Y);z-=(1-marche(6,7.5,f))*3;s=Math.max(s,(1-marche(6,7.5,f))*.95);if(d<0){M=.8;K=.6}}
 if(o.st){if(d<0){M=.95;K=.92;R=-.14}for(const[dx,dy]of[[0,0],[16,0],[-16,0],[0,16],[0,-16]]){const f=Math.hypot(X-dx,Y-dy);const t=1-marche(1.6,2.6,f);z-=t*2;s=Math.max(s,t)}for(let m=0;m<4;m++){const t=m*1.5708+.785,v=vis(X-Math.cos(t)*44,Y-Math.sin(t)*44,4);if(Math.hypot(X-Math.cos(t)*44,Y-Math.sin(t)*44)<7){z+=v[0];s=Math.max(s,v[1])}}}
 if(o.ou)for(let m=0;m<o.ou;m++){const y0=(m-(o.ou-1)/2)*22;const f=sdR(X,Y-y0,w-50,14,6);if(f<1){const t=lim((Y-y0+7)/14);z+=(1-marche(-1.2,1,f))*t*5;s=Math.max(s,(1-marche(-.5,.5,f))*marche(.55,0,t)*0,g2(Y-y0-7,1.4)*(Math.abs(X)<w/2-28?1:0)*.95)}}
 V.forEach(([vx,vy],m)=>{const dx=X-vx,dy=Y-vy;if(Math.abs(dx)<7&&Math.abs(dy)<7){const t=al[m][0],c=Math.cos(t),e=Math.sin(t),v=vis(dx*c+dy*e,-dx*e+dy*c,4);z+=v[0];s=Math.max(s,v[1]);if(Math.hypot(dx,dy)<4){const f=.55*lim(al[m][1]*1.4-.5+n[i]*.4);M=Math.max(M,f);K=Math.max(K,f)}}});
 // usure fine de la peinture au bord de la trappe
 const us=marche(.62,1.05,n[i]*.45+g2(d,3)*.62);if(!o.st&&!o.b){K=Math.max(K,us*.75);M=Math.max(M,us*.7)}}
 const bo=marche(0,12,Math.min(256-Math.abs(X),256-Math.abs(Y)));h[i]=z*bo;a[i]=lim(s)*bo;me[i]=M*bo;cl[i]=K*bo;ru[i]=R;de[i]=d<0?1:0}});
sortir('exterieur','trappes',{W,H,metres:[2.048,2.048],period:[0,0],rgb:i=>{const c=cl[i]*(1-a[i])/(cl[i]*(1-a[i])+a[i]+1e-4);return[mix(.028,.55,c),mix(.027,.55,c),mix(.026,.54,c)]},alpha:i=>lim(a[i]+cl[i]*(1-a[i])),h,rug:i=>.42+ru[i]+a[i]*.25-me[i]*.1,metal:i=>me[i],occ:i=>1-a[i]*.45});
fs.writeFileSync(D+'trappes.json',JSON.stringify({fichiers:['trappes_col.png','trappes_nrm.png','trappes_roughmet.png'],pixels:[W,H],case_m:.512,usage:'Chaque case fait 512 mm : poser un carre de 0,512 m, la trappe est a sa vraie taille au milieu. Haut de l image = charniere. Meme melange que les joints.',cases:Object.fromEntries(T.map(([k,w,q],i)=>[k,{uv:[(i%4)/4,1-((i>>2)+1)/4,(i%4+1)/4,1-(i>>2)/4],taille_mm:[w,q]}]))},null,1))}
// ---------- salissures : 2048 x 2048, 8 bandes de 256 px. U = sens de l'ecoulement, depart a gauche
{const W=2048,H=2048,B=256;const a=new Float32Array(W*H),t=new Float32Array(W*H);const f=fbm(W,H,8,256,4,541),g=fbm(W,H,6,40,5,542),m=fbm(W,H,20,60,5,543);
const S=[['trainee_fine',3,.05,.55],['trainee_moyenne',2.2,.14,.5],['trainee_large',1.6,.34,.42],['coulure_huile',2.6,.10,.75],['suie_echappement',1.1,.44,.85],['usure_marche',0,.40,.35],['poussiere_roue',.9,.44,.55],['voile_rivets',2,.30,.30]];
S.forEach(([nom,ch,l,F],b)=>{for(let y=0;y<B;y++)for(let x=0;x<W;x++){const i=(b*B+y)*W+x,u=(x+.5)/W,v=((y+.5)/B-.5)+g[i]*.018*u;let q;if(nom=='usure_marche'){q=marche(0,.12,u)*marche(0,.12,1-u)*marche(0,.12,.5-Math.abs((y+.5)/B-.5))*lim(.5+m[i]*.55)}else{const la=l*(.35+.65*Math.sqrt(u));q=marche(0,.012,u)*Math.exp(-u*ch)*marche(0,.18,1-u)*g2(v,la)*lim(.75+f[i]*.38+g[i]*.22)}const bo=marche(0,.06,.5-Math.abs((y+.5)/B-.5));a[i]=lim(q*F*bo);t[i]=b}});
const C=[[.10,.09,.075],[.10,.09,.075],[.12,.11,.095],[.045,.032,.018],[.022,.02,.019],[.20,.19,.175],[.11,.095,.075],[.10,.095,.085]];
sortir('exterieur','salissures',{W,H,metres:[1,1],period:[0,0],rgb:i=>C[t[i]],alpha:i=>a[i]});
fs.writeFileSync(D+'salissures.json',JSON.stringify({fichiers:['salissures_col.png'],pixels:[W,H],usage:'Calques transparents a poser en multiplier leger ou melange normal (opacite conseillee 0,4 a 0,8). U = sens de l ecoulement, depart a gauche. Etirer librement.',bandes:Object.fromEntries(S.map(([k],i)=>[k,{indice:i,v:[1-(i+1)/8,1-i/8]}]))},null,1))}
console.log('ok');
