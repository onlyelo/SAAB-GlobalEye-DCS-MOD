// Joints de toles, rivets, trappes et salissures : planches de detail de l'exterieur. node outils/textures/exterieur.mjs
import fs from'fs';import{RACINE}from'./glb.mjs';import{fbm,perlin,blanc,sortir,lim,mix,marche,alea}from'./bruit.mjs';
const D=RACINE+'textures/exterieur/';const g2=(d,s)=>Math.exp(-d*d/s/s),plein=(d,l=.5)=>1-marche(-l,l,d);
// Toutes les cotes en mm, relief h en mm. Une image cuite fait 1,6 a 2 mm par pixel : rien d'utile sous 1,5 mm de large.
// --- fente : coeur noir net, levre de peinture de chaque cote, une tole tres legerement plus haute que l'autre. y signe, l largeur
const fente=(y,l,prof,noir,e=1,saut=.14)=>{const d=Math.abs(y)-l/2,c=plein(d);return[-prof*c+.10*g2(d-1.3,1)+(y>0?saut*Math.exp(-Math.max(d,0)/9):0)*(1-c),Math.max(noir*c*e,.13*g2(Math.max(d,0),2.6)*e),c]};
// --- rivet fraise : tete a peine creusee (ou bombee) et cerne fin. d distance au centre, r rayon de tete, q 0..1 tirage
const rivet=(d,r,q)=>[(q>.78?.13:-.10-.14*q)*(1-marche(r*.30,r+1.3,d)),(.13+.13*q)*g2(d-r,.95)+.035*plein(d-r)];
// --- vis fraisee a empreinte cruciforme
const vis=(dx,dy,r)=>{const d=Math.hypot(dx,dy),f=d<r*.62?Math.max(g2(dx,.75),g2(dy,.75)):0;return[-.24*(1-marche(r*.5,r+1.1,d))-f*.22,Math.max(.50*g2(d-r,.95),f*.62,.07*plein(d-r)),d<r?1:0]};
// ---------- bandes de joint : 2048 x 2048, 0,5 mm par pixel, 16 bandes de 128 px (64 mm), raccord selon U (1,024 m)
{const W=2048,H=2048,B=128,p=.5;const h=new Float32Array(W*H),a=new Float32Array(W*H),ru=new Float32Array(W*H),me=new Float32Array(W*H),cl=new Float32Array(W*H);
const n=fbm(W,H,16,64,5,501),n2=fbm(W,H,10,128,4,502),r=alea(503);
// l'ordre compte : cuire_peau.mjs traite a part les bandes 3 et 4 (rivets seuls) et fait couler les rivets des bandes 1 a 6
const J=[['joint_simple','joint bout a bout affleurant, fente de 1,8 mm'],['joint_rivets_1','joint bout a bout, un rang de rivets de chaque cote'],['joint_rivets_2','joint bout a bout, deux rangs decales de chaque cote'],['rivets_1','rang de rivets sans joint (lisse ou nervure)'],['rivets_2','double rang decale sans joint (cadre ou longeron)'],['joint_mastic','cordon de mastic gris entre deux filets sombres : bords d attaque, radomes'],['recouvrement','tole en recouvrement, arete franche et deux rangs de rivets'],['joint_vis','panneau demontable : fente et vis cruciformes tous les 64 mm d un cote'],['joint_gouverne','fente de gouverne ou de volet, 9 mm'],['charniere','charniere a piano'],['joint_vis_2','panneau de carenage : fente et vis tous les 128 mm des deux cotes'],['bande_scellement','ruban de protection en relief leger'],['joint_capot','capot ouvrant : fente profonde de 3 mm, sans rivet'],['joint_peint','joint mastique puis peint : simple arete, presque sans noir'],['joint_serre','joint de section : deux rangs serres (16 mm) de chaque cote'],['joint_antenne','panneau composite : fente fine et rang de vis tous les 42,7 mm de chaque cote']];
J.forEach(([nom],b)=>{const tir=Array.from({length:400},()=>r());for(let y=0;y<B;y++)for(let x=0;x<W;x++){const i=(b*B+y)*W+x,X=x*p,Y=32-(y+.5)*p;let z=0,s=0,R=0,M=0,C=0;
 const e=.84+.16*marche(-.8,.5,n2[i]+n[i]*.3);
 const joint=(l,prof,noir,saut)=>{const f=fente(Y,l,prof,noir,e,saut);z+=f[0];s=Math.max(s,f[1]);R+=f[2]*.22};
 const rang=(y0,nb,dec,f)=>{const pas=1024/nb,k=Math.round((X-dec)/pas);f(X-dec-k*pas,Y-y0,(k%nb+nb)%nb)};
 const riv=(y0,nb=40,dec=0,ra=3.7)=>rang(y0,nb,dec,(dx,dy,k)=>{const d=Math.hypot(dx,dy);if(d<ra+4){const q=tir[(k*7+(y0*3|0)+199)%400],v=rivet(d,ra,q);z+=v[0];s=Math.max(s,v[1]);if(q>.985&&d<ra+.4)C=Math.max(C,.30*marche(-.1,.5,n[i]+.2-d/ra*.4))}});
 const vv=(y0,nb,dec=0,ra=4.6)=>rang(y0,nb,dec,(dx,dy,k)=>{if(Math.hypot(dx,dy)<ra+3){const t=tir[k+30]*3.14,c=Math.cos(t),q=Math.sin(t),v=vis(dx*c+dy*q,-dx*q+dy*c,ra);z+=v[0];s=Math.max(s,v[1]);if(v[2]&&tir[k+90]>.72){C=Math.max(C,.32*lim(.6+n[i]));M=Math.max(M,.35)}}});
 if(nom=='joint_simple')joint(1.8,.7,.86);
 if(nom=='joint_rivets_1'){joint(1.9,.7,.90);riv(-13);riv(13)}
 if(nom=='joint_rivets_2'){joint(1.9,.7,.92);riv(-12);riv(-25,40,12.8);riv(12);riv(25,40,12.8)}
 if(nom=='rivets_1')riv(0);
 if(nom=='rivets_2'){riv(-9);riv(9,40,12.8)}
 if(nom=='joint_mastic'){const d=Math.abs(Y),c=plein(d-3.4);z+=.22*c;s=Math.max(s,.55*c,.80*g2(d-3.7,.8)*e);C=Math.max(C,.30*c);R+=c*.35;riv(-14);riv(14)}
 if(nom=='recouvrement'){z+=marche(-.7,.7,Y)*.9*Math.exp(-Math.max(Y,0)/14);s=Math.max(s,.86*g2(Y+.7,1.1)*e,Y<0?.16*g2(Y,5):0);riv(12);riv(26,40,12.8)}
 if(nom=='joint_vis'){joint(2,.8,.90);vv(-12,16)}
 if(nom=='joint_gouverne')joint(9,2.4,.96,0);
 if(nom=='charniere'){const d=Math.abs(Y);if(d<3.6){z+=Math.sqrt(Math.max(0,1-(d/3.6)**2))*1.6;const u=X%32,f=g2(Math.min(u,32-u),.9);z-=f*1.2;s=Math.max(s,f*.75);M=.35*(1-f);C=.22*(1-f)}s=Math.max(s,.80*g2(d-4.2,.9));riv(-14,32,16,3.2);riv(14,32,16,3.2)}
 if(nom=='joint_vis_2'){joint(2.2,.8,.90);vv(-16,8);vv(16,8,64)}
 if(nom=='bande_scellement'){const d=Math.abs(Y)-22,c=plein(d);z+=c*.12;s=Math.max(s,.35*g2(d,.9));R-=c*.06}
 if(nom=='joint_capot')joint(3,1.6,.97,.22);
 if(nom=='joint_peint'){z+=.30*g2(Y,2.4)+(Y>0?.10*Math.exp(-Y/12):0);s=Math.max(s,.22*g2(Y+2.2,1.1)*e)}
 if(nom=='joint_serre'){joint(2,.7,.92);riv(-10,64,0,3.3);riv(-21,64,8,3.3);riv(10,64,0,3.3);riv(21,64,8,3.3)}
 if(nom=='joint_antenne'){joint(1.8,.6,.82,0);vv(-11,24,0,3.8);vv(11,24,0,3.8)}
 const bord=marche(0,4,32-Math.abs(Y));h[i]=z*bord;a[i]=lim(s*bord);ru[i]=R*bord;me[i]=M*bord;cl[i]=C*bord}});
sortir('exterieur','joints',{W,H,metres:[1.024,1.024],period:[1,0],rgb:i=>{const c=cl[i]/(cl[i]+a[i]+1e-4);return[mix(.026,.50,c),mix(.025,.50,c),mix(.024,.49,c)]},alpha:i=>lim(a[i]+cl[i]*(1-a[i])),h,rug:i=>.42+ru[i]*.9+a[i]*.25,metal:i=>me[i],occ:i=>1-lim(a[i])*.45});
fs.writeFileSync(D+'joints.json',JSON.stringify({fichiers:['joints_col.png','joints_nrm.png','joints_roughmet.png'],pixels:[W,H],mm_par_pixel:.5,longueur_m:1.024,largeur_m:.064,usage:'Bande n : V de 1-(n+1)/16 a 1-n/16, centre du joint au milieu. U avance le long du joint, 1 tour = 1,024 m. L alpha de la couleur melange le noir du joint par-dessus la peinture ; la normale se combine (somme des pentes) avec celle du motif. Cote V haut = cote ou pointe la normale de la ligne : tole du dessus d un recouvrement, dormant (non visse) d un joint_vis.',bandes:Object.fromEntries(J.map(([k,d],i)=>[k,{indice:i,v:[1-(i+1)/16,1-i/16],description:d}]))},null,1))}
// ---------- trappes : 4096 x 4096, 1 mm par pixel, cases de tailles diverses rangees par etageres (uv et pose_m dans trappes.json)
{const W=4096,H=4096;const h=new Float32Array(W*H),a=new Float32Array(W*H),me=new Float32Array(W*H),cl=new Float32Array(W*H),ru=new Float32Array(W*H);const n=fbm(W,H,64,64,5,521),r=alea(522);
const sdR=(x,y,w,q,c)=>{const X=Math.abs(x)-w/2+c,Y=Math.abs(y)-q/2+c;return Math.hypot(Math.max(X,0),Math.max(Y,0))+Math.min(Math.max(X,Y),0)-c};const sdE=(x,y,w,q)=>{const k=Math.hypot(x/(w/2),y/(q/2)),m=Math.hypot(x/(w/2)**2,y/(q/2)**2);return m<1e-9?-Math.min(w,q)/2:k*(k-1)/m};
// points regulierement espaces le long d'un rectangle arrondi (demi-cotes A,B, rayon c), pas voulu en mm
const tourR=(w,q,c,pas)=>{const A=w/2,Q=q/2,S=[];const seg=(x0,y0,x1,y1)=>S.push({l:Math.hypot(x1-x0,y1-y0),f:t=>[x0+(x1-x0)*t,y0+(y1-y0)*t]}),arc=(x,y,t0)=>S.push({l:c*1.5708,f:t=>[x+c*Math.cos(t0-t*1.5708),y+c*Math.sin(t0-t*1.5708)]});seg(-A+c,Q,A-c,Q);arc(A-c,Q-c,1.5708);seg(A,Q-c,A,-Q+c);arc(A-c,-Q+c,0);seg(A-c,-Q,-A+c,-Q);arc(-A+c,-Q+c,-1.5708);seg(-A,-Q+c,-A,Q-c);arc(-A+c,Q-c,3.1416);
 const T=S.reduce((k,x)=>k+x.l,0),N=Math.max(4,Math.round(T/pas)),P=[];for(let k=0;k<N;k++){let u=(k+.5)*T/N;for(const x of S){if(u<=x.l){P.push(x.f(x.l?u/x.l:0));break}u-=x.l}}return P};
const tourE=(w,q,k)=>Array.from({length:k},(_,i)=>{const t=(i+.5)/k*6.2832;return[Math.cos(t)*w/2,Math.sin(t)*q/2]});
// ligne brisee : distance signee non, simple distance au trace
const dSeg=(x,y,P)=>{let m=1e9;for(let i=0;i+1<P.length;i++){const[a0,b0]=P[i],[a1,b1]=P[i+1],u=a1-a0,v=b1-b0,t=lim(((x-a0)*u+(y-b0)*v)/(u*u+v*v));m=Math.min(m,Math.hypot(x-a0-u*t,y-b0-v*t))}return m};
const courbe=(P,k=8)=>{const o=[];for(let i=0;i+1<P.length;i++){const p0=P[Math.max(i-1,0)],p1=P[i],p2=P[i+1],p3=P[Math.min(i+2,P.length-1)];for(let j=0;j<k;j++){const t=j/k,c=q=>.5*(2*p1[q]+(p2[q]-p0[q])*t+(2*p0[q]-5*p1[q]+4*p2[q]-p3[q])*t*t+(3*p1[q]-p0[q]-3*p2[q]+p3[q])*t*t*t);o.push([c(0),c(1)])}}o.push(P.at(-1));return o};
// w,q taille ; c rayon des coins ; e ellipse ; v points de vis ; vr rayon ; r points de rivets ; l loquets [x,y,sens] ; ch charniere ('h' haut, 'g' gauche) ; f largeur de fente
const T=[];const cas=(nom,w,q,o={})=>T.push({nom,w,q,o});const bas=(w,q,k,m=24)=>Array.from({length:k},(_,i)=>[(i-(k-1)/2)*w/(k+.35),-q/2+m,0]);
for(const[w,q,c]of[[300,200,18],[200,150,14]])cas('panneau_vis_'+w+'x'+q,w,q,{c,v:tourR(w-24,q-24,c,46)});
cas('panneau_avionique_460x420',460,420,{c:26,v:tourR(434,394,18,54)});
cas('trappe_loquets_400x260',400,260,{c:22,l:bas(400,260,3),ch:'h'});cas('carburant_pression_220',220,220,{c:28,l:bas(220,220,1),ch:'h',f:2.4});cas('prise_de_parc_260x180',260,180,{c:22,l:bas(260,180,2),ch:'h'});cas('trappe_huile_200x160',200,160,{c:42,l:bas(200,160,1),ch:'h'});cas('trappe_oxygene_170x130',170,130,{c:18,l:bas(170,130,2,22),ch:'h'});cas('trappe_service_300x360',300,360,{c:34,l:[...bas(300,360,2),[-124,40,1]],ch:'h'});
cas('ovale_vis_260x160',260,160,{e:1,v:tourE(236,136,16)});cas('ovale_reservoir_460x270',460,270,{e:1,v:tourE(430,240,30),j2:16});cas('rond_vis_140',140,140,{e:1,v:tourE(118,118,10)});
cas('bouchon_carburant_90',90,90,{e:1,b:1});cas('purge_40',40,40,{e:1,pu:1});cas('plaque_statique_110',110,110,{e:1,st:1});cas('masse_30',30,30,{e:1,ma:1});cas('point_levage_70',70,70,{e:1,pl:1});cas('bouton_porte_60',60,60,{e:1,bp:1});
cas('ouies_300x160',300,160,{c:14,ou:6,v:tourR(280,140,8,70)});cas('prise_naca_260x120',260,120,{na:1});cas('drain_ouies_120x60',120,60,{c:12,ou:3});
cas('entourage_hublot',330,420,{c:96,sans:1,r:tourR(372,462,117,25.6)});cas('entourage_issue',730,1060,{c:150,sans:1,r:tourR(774,1104,172,25.6)});cas('entourage_porte',790,1860,{c:165,sans:1,r:tourR(838,1908,189,25.6)});
cas('visite_nez_330x470',330,470,{c:150,v:tourR(374,514,172,92)});
cas('porte_soute_700x1000',700,1000,{c:90,ch:'h',l:[[-318,120,1],[-318,-160,1],[318,120,1],[318,-160,1],...bas(700,1000,2)],in:[0,150,190,150,16]});
cas('grille_vissee_440x230',440,230,{c:16,gr:1,v:[...tourR(420,210,8,42),...[-70,70].flatMap(x=>[-63,-21,21,63].map(y=>[x,y]))]});cas('trappe_3_loquets_340x130',340,130,{c:14,l:[[-110,-30,0],[0,-30,0],[110,-30,0]],ch:'h'});
cas('trappe_queue_1500x620',1500,620,{c:92,ch:'h',l:bas(1500,620,5,30)});
cas('loquet_nez',34,120,{ln:1});cas('verrou_capot',26,190,{vc:1});
cas('porte_inverseur',1060,560,{inv:1});cas('cadre_lance_leurres',880,440,{c:46,v:[...tourR(908,468,60,52)],sansint:1});
cas('panneau_long_620x170',620,170,{c:14,v:tourR(596,146,8,52)});cas('panneau_340x240',340,240,{c:20,v:tourR(314,214,12,50)});cas('embase_antenne_430x130',430,130,{c:64,v:tourR(404,104,52,72),fin:1});cas('embase_antenne_230x90',230,90,{c:44,v:tourR(208,68,34,64),fin:1});
cas('panneau_rond_verrou_110',110,110,{e:1,tv:1});cas('trappe_visite_150x110',150,110,{c:50,v:tourR(128,88,40,40)});
// rangement
const MG=26,ar=v=>Math.ceil(v/32)*32;T.forEach(t=>{const m=t.o.r||t.o.vc||t.o.ln||(t.o.v&&/nez|leurres/.test(t.nom))?50:MG;t.cw=ar(t.w+2*m);t.chh=ar(t.q+2*m)});{let x=0,y=0,l=0;for(const t of[...T].sort((p,q)=>q.chh-p.chh)){if(x+t.cw>W){x=0;y+=l;l=0}if(y+t.chh>H)throw Error('planche des trappes pleine : '+t.nom);t.x=x;t.y=y;x+=t.cw;l=Math.max(l,t.chh)}console.log('trappes :',T.length,'cases, hauteur utilisee',y+l)}
const bout1=courbe([[-520,235],[-505,-235]]),onde=courbe([[-524,-245],[-524,150],[-516,214],[-486,242],[-430,246],[-180,232],[40,222],[88,212],[112,184],[136,150],[180,136],[226,150],[254,186],[290,208],[340,206],[392,182],[440,130],[478,60],[500,-20],[508,-110],[508,-245]],10);
for(const{nom,w,q,o,x:x0,y:y0,cw,chh}of T){const V=(o.v||[]).map(k=>[...k,r()*3.14,r()]),RV=(o.r||[]).map(k=>[...k,r()]);for(let y=0;y<chh;y++)for(let x=0;x<cw;x++){const i=(y0+y)*W+x0+x,X=x+.5-cw/2,Y=chh/2-y-.5;let z=0,s=0,M=0,K=0,R=0,d;const met=(m,k)=>{M=Math.max(M,m);K=Math.max(K,k)};
 const fen=(dd,l,prof,noir)=>{const f=fente(dd,l,prof,noir,.86+.14*marche(-.8,.6,n[i]),0);z+=f[0];s=Math.max(s,f[1]);R+=f[2]*.2};
 // loquet affleurant a poussoir : plaque metallique, bouton separe
 const loquet=(lx,ly,c)=>{let dx=X-lx,dy=Y-ly;if(c)[dx,dy]=[dy,-dx];const b=sdR(dx,dy,20,44,3);if(b>4)return;s=Math.max(s,.82*g2(b,1));z-=g2(b,1)*.3;if(b<-.5){met(.55,.34*lim(.8+n[i]*.4));z-=.12;const t=Math.abs(dy+9);s=Math.max(s,.75*g2(t,.9));z+=dy<-9?-.18:0;R-=.06}};
 if(o.na){const t=lim((X+w/2)/w),wl=8+46*t*t*(3-2*t);d=Math.max(Math.abs(Y)-wl,Math.abs(X)-w/2);const c=plein(d,1);z=-c*t*16;s=Math.max(.7*g2(d,1.1),c*t*t*.85);if(X>w/2-12&&d<0)s=.96}
 else if(o.inv){d=99;const k=dSeg(X,Y,onde);fen(k,2.4,1,.93);const b=sdR(X+210,Y-40,150,110,34),b2=sdR(X-60,Y+90,120,90,26);z+=.10*g2(b,2)+.10*g2(b2,2);s=Math.max(s,.24*g2(b,1.1),.24*g2(b2,1.1))}
 else if(o.vc){d=sdR(X,Y,16,150,3);s=Math.max(s,.88*g2(d,1.1));z-=.4*g2(d,1.2);if(d<-.8){met(.30,.16);z-=.25;s=Math.max(s,.42,.85*g2(Y-18,1.1),.7*g2(Y+52,1));const c=Math.hypot(X,Y-52);s=Math.max(s,.8*g2(c-3.4,1))}}
 else if(o.ln){d=sdR(X,Y,30,104,4);s=Math.max(s,.80*g2(d,1));z-=.35*g2(d,1.2);if(d<-.8){met(.65,.62);R-=.10;if(Y<-22){s=Math.max(s,.72);K*=.3}s=Math.max(s,.75*g2(Math.abs(Y-16)-16,.9)*(Math.abs(X)<9?1:0),.75*g2(Math.abs(X)-9,.9)*(Math.abs(Y-16)<16?1:0),.8*g2(Y+22,1),.6*g2(Math.hypot(X,Y-42)-3.5,1))}}
 else{d=o.e?sdE(X,Y,w,q):sdR(X,Y,w,q,o.c);if(!o.sans){fen(d,o.f||(o.fin?1.3:2),o.fin?.4:.8,o.fin?.55:.90);if(d<0&&!o.sansint)z-=.10*(1-Math.exp(d/6));if(o.fin&&d<0)z+=.5*(1-Math.exp(d/2.5))}
  if(o.j2)s=Math.max(s,.20*g2(d+o.j2*2,1.2));
  if(o.ch){const g=o.ch=='h'?[Y-(q/2-7),X,w/2-o.c-4]:[X+(w/2-7),Y,q/2-o.c-4],e=Math.abs(g[0]);if(Math.abs(g[1])<g[2]&&e<5){if(e<2.8){z+=Math.sqrt(1-(e/2.8)**2)*.9;const u=((g[1]%30)+30)%30,f=g2(Math.min(u,30-u),1);z-=f*.7;s=Math.max(s,f*.7);met(.25*(1-f),.15*(1-f))}s=Math.max(s,.62*g2(e-3.3,.9))}}
  for(const[lx,ly,c]of o.l||[])if(Math.abs(X-lx)<30&&Math.abs(Y-ly)<30)loquet(lx,ly,c);
  if(o.in){const[ix,iy,iw,iq,ic]=o.in,b=sdR(X-ix,Y-iy,iw,iq,ic);fen(b,1.6,.6,.8);loquet(ix,iy-iq/2+26,0)}
  if(o.b){const b=sdE(X,Y,64,64);s=Math.max(s,g2(b,1)*.8);z-=g2(b,1)*.4;const f=sdR(X,Y,38,9,4);z-=plein(f,1)*2;s=Math.max(s,plein(f,.6)*.8);if(d<-1)met(.75,.62)}
  if(o.pu){const f=Math.hypot(X,Y)-6.5;z-=plein(f,1)*2.5;s=Math.max(s,plein(f,.8)*.95);if(d<-1)met(.7,.55)}
  if(o.ma){const f=Math.hypot(X,Y);if(d<-1)met(.85,.70);z-=plein(f-4.5,.8)*1.5;s=Math.max(s,plein(f-4.5,.7)*.9,.5*g2(f-9.5,.9))}
  if(o.pl){const f=Math.hypot(X,Y);if(d<-1)met(.45,.30);z-=plein(f-14,1)*3;s=Math.max(s,plein(f-14,.9)*.93);for(let m=0;m<3;m++){const t=m*2.094+.52,v=vis(X-Math.cos(t)*25,Y-Math.sin(t)*25,4);z+=v[0];s=Math.max(s,v[1])}}
  if(o.bp){const b=Math.hypot(X,Y)-15;s=Math.max(s,.75*g2(b,1));z-=.3*g2(b,1);if(b<0)met(.35,.25)}
  if(o.tv){const b=sdR(X*.707+Y*.707,Y*.707-X*.707,60,9,3);s=Math.max(s,.75*plein(b,.7),.35*g2(Math.hypot(X,Y)-38,1));z-=.6*plein(b,.7)}
  if(o.st){if(d<-1){met(.95,.92);R-=.14}for(const[dx,dy]of[[0,0],[16,0],[-16,0],[0,16],[0,-16]]){const t=plein(Math.hypot(X-dx,Y-dy)-2.2,.7);z-=t*2;s=Math.max(s,t)}for(let m=0;m<4;m++){const t=m*1.5708+.785,v=vis(X-Math.cos(t)*44,Y-Math.sin(t)*44,4);z+=v[0];s=Math.max(s,v[1])}}
  if(o.ou)for(let m=0;m<o.ou;m++){const yo=(m-(o.ou-1)/2)*(q-20)/o.ou,f=sdR(X,Y-yo,w-54,13,6);if(f<1){const t=lim((Y-yo+6.5)/13);z+=plein(f,1)*t*3.5;s=Math.max(s,.95*g2(Y-yo-5.5,2)*plein(f+1,1))}}
  if(o.gr&&d<-14){const u=((X%14)+14)%14-7,v=((Y%14)+14)%14-7;if(!V.some(([vx,vy])=>Math.hypot(X-vx,Y-vy)<11)&&Math.abs(Math.abs(X)-70)>9){const f=Math.hypot(u,v)-3.6;s=Math.max(s,plein(f,.9)*.92);z-=plein(f,.9)*.8}}
  for(const[vx,vy,q0]of RV){const f=Math.hypot(X-vx,Y-vy);if(f<8){const v=rivet(f,3.7,q0);z+=v[0];s=Math.max(s,v[1])}}
  // peinture usee par endroits sur l'arete des trappes manipulees
  if(o.l&&d<0){const us=marche(.62,.95,n[i]*.5+g2(d+1.5,2.6)*.62);met(us*.45,us*.5)}}
 for(const[vx,vy,t,q0]of V){const dx=X-vx,dy=Y-vy;if(Math.abs(dx)<9&&Math.abs(dy)<9){const c=Math.cos(t),e=Math.sin(t),v=vis(dx*c+dy*e,-dx*e+dy*c,o.fin?3.8:4.6);z+=v[0];s=Math.max(s,v[1]);if(v[2]&&q0>.7)met(.35,.34)}}
 const bo=marche(0,6,Math.min(cw/2-Math.abs(X),chh/2-Math.abs(Y)));h[i]=z*bo;a[i]=lim(s)*bo;me[i]=M*bo;cl[i]=K*bo;ru[i]=R}}
sortir('exterieur','trappes',{W,H,metres:[4.096,4.096],period:[0,0],rgb:i=>{const c=cl[i]*(1-a[i])/(cl[i]*(1-a[i])+a[i]+1e-4);return[mix(.026,.52,c),mix(.025,.52,c),mix(.024,.51,c)]},alpha:i=>lim(a[i]+cl[i]*(1-a[i])),h,rug:i=>.42+ru[i]+a[i]*.25-me[i]*.1,metal:i=>me[i],occ:i=>1-a[i]*.45});
fs.writeFileSync(D+'trappes.json',JSON.stringify({fichiers:['trappes_col.png','trappes_nrm.png','trappes_roughmet.png'],pixels:[W,H],mm_par_pixel:1,usage:'Poser un rectangle de pose_m metres : la trappe est a sa vraie taille (taille_mm) au milieu. Haut de l image = charniere. Meme melange que les joints.',cases:Object.fromEntries(T.map(t=>[t.nom,{uv:[t.x/W,1-(t.y+t.chh)/H,(t.x+t.cw)/W,1-t.y/H],taille_mm:[t.w,t.q],pose_m:[t.cw/1000,t.chh/1000]}]))},null,1))}
// ---------- salissures : 2048 x 4096, 16 bandes de 256 px. U = sens de l'ecoulement, depart a gauche
{const W=2048,H=4096,B=256;const a=new Float32Array(W*H),t=new Uint8Array(W*H);const f=fbm(W,H,8,512,4,541),g=fbm(W,H,6,80,5,542),m=fbm(W,H,20,120,5,543),fi=fbm(W,H,3,400,3,544),gr=fbm(W,H,512,1024,1,545),bl=blanc(W*H,546);
const N=['trainee_fine','trainee_moyenne','trainee_large','coulure_huile','suie_echappement','usure_marche','poussiere_roue','voile_rivets','coulures_a','coulures_b','coulures_c','film_gras','panache','pas','antiderapant','usure_seuil'];
const P={trainee_fine:[3,.05,.60],trainee_moyenne:[2.2,.14,.58],trainee_large:[1.6,.34,.50],coulure_huile:[2.4,.10,.85],suie_echappement:[1.1,.44,.85],poussiere_roue:[.9,.44,.6],voile_rivets:[2,.30,.35],film_gras:[1.3,.36,.62],panache:[1.7,.20,.95]};
N.forEach((nom,b)=>{const r=alea(560+b);
 // coulures : filets de longueurs inegales sur toute la largeur
 const fl=[];if(/^coulures/.test(nom))for(let k=0;k<26;k++)fl.push({v:.06+.88*r(),l:.10+.85*r()**2.2,w:.004+.012*r()**2,f:.25+.75*r(),p:r()*6.28,o:.006*r()});
 const pa=[];if(nom=='pas')for(let k=0;k<11;k++)pa.push({x:.08+.84*r(),y:.18+.64*r(),a:(r()-.5)*1.2+(r()<.5?0:3.14),f:.35+.65*r()});
 const ec=[];if(nom=='usure_seuil')for(let k=0;k<90;k++)ec.push({x:r(),y:.5+(r()+r()-1)*.42,l:.01+.10*r()**2,w:.004+.010*r(),a:(r()-.5)*.35,f:.3+.7*r()});
 for(let y=0;y<B;y++)for(let x=0;x<W;x++){const i=(b*B+y)*W+x,u=(x+.5)/W,V=(y+.5)/B;let q=0;const ev=marche(0,.08,.5-Math.abs(V-.5)),eu=marche(0,.10,1-u);
 if(P[nom]){const[ch,l,F]=P[nom],v=V-.5+g[i]*.02*u,la=l*(.35+.65*Math.sqrt(u));const fil=.35+.65*marche(-1,1.3,fi[i]+f[i]*.35);const dep=/panache|film|suie|poussiere|voile/.test(nom)?marche(0,.16,u-.02*(1+fi[i])):marche(0,.012,u);q=dep*Math.exp(-u*ch)*marche(0,.22,1-u)*g2(v,la)*lim(.72+f[i]*.30+g[i]*.22)*fil*1.25*F}
 else if(fl.length){for(const k of fl){if(u>k.l)continue;const d=V-k.v-Math.sin(u*9+k.p)*k.o,w=k.w*(1-.45*u/k.l);q=Math.max(q,k.f*g2(d,w)*(1-u/k.l)**.7*(.75+.35*lim(.5+f[i]*.5)),k.f*.35*g2(d,w*3.4)*(1-u/k.l))}q=q*marche(0,.006,u)*.85+.22*Math.exp(-u*5.5)*lim(.6+fi[i]*.5)*marche(0,.006,u)}
 else if(nom=='usure_marche')q=marche(0,.12,u)*marche(0,.12,1-u)*marche(0,.12,.5-Math.abs(V-.5))*lim(.42+m[i]*.55)*.38;
 else if(nom=='pas'){q=.16*lim(.35+m[i]*.7)*marche(0,.2,Math.min(u,1-u));for(const k of pa){const dx=(u-k.x)*1.5,dy=(V-k.y)*.62,c=Math.cos(k.a),s=Math.sin(k.a),X=dx*c+dy*s,Y=-dx*s+dy*c;if(Math.abs(X)>.17||Math.abs(Y)>.07)continue;const w=X>.02?.047:.036,e=Math.max(Math.hypot(Math.max(Math.abs(X)-.10,0),Y*(X>.02?1:1.15))-w,-9);const s0=1-marche(-.004,.006,e),tal=1-marche(.006,.012,Math.abs(X+.025));const cr=.45+.55*marche(-.3,.3,Math.sin(X*420)+.4*Math.sin(Y*300));q=Math.max(q,k.f*s0*(1-tal*.9)*cr*lim(.45+m[i]*.6)*.62)}}
 else if(nom=='antiderapant'){const e=Math.min(u*1.5,(1-u)*1.5,V*.7,(1-V)*.7);q=marche(.010,.014,e)*lim(.80+gr[i]*.14+bl[i]*.10-marche(.6,1.5,m[i])*.38)}
 else if(nom=='usure_seuil'){for(const k of ec){const c=Math.cos(k.a),s=Math.sin(k.a),X=(u-k.x)*c+(V-k.y)*.28*s,Y=-(u-k.x)*s+(V-k.y)*.28*c;if(Math.abs(X)<k.l&&Math.abs(Y)<k.w)q=Math.max(q,k.f*(1-marche(k.w*.12,k.w*.30,Math.abs(Y)))*marche(0,.25,1-Math.abs(X)/k.l)*marche(-.4,.6,m[i]+f[i]*.4))}q=Math.max(q*.8,.10*lim(.4+m[i]*.6)*g2(V-.5,.25))}
 const bo=nom=='antiderapant'?1:ev*(nom=='pas'||nom=='usure_seuil'?1:eu);a[i]=lim(q*bo);t[i]=b}});
const C=[[.105,.095,.08],[.105,.095,.08],[.12,.11,.095],[.040,.028,.016],[.022,.02,.019],[.20,.19,.175],[.11,.095,.075],[.10,.095,.085],[.085,.076,.062],[.085,.076,.062],[.085,.076,.062],[.060,.048,.034],[.018,.016,.015],[.085,.078,.068],[.135,.140,.145],[.50,.51,.49]];
sortir('exterieur','salissures',{W,H,metres:[1,1],period:[0,0],rgb:i=>C[t[i]],alpha:i=>a[i]});
fs.writeFileSync(D+'salissures.json',JSON.stringify({fichiers:['salissures_col.png'],pixels:[W,H],usage:'Calques transparents a poser en melange normal (opacite conseillee 0,3 a 0,8). U = sens de l ecoulement, depart a gauche. Etirer librement. rugosite : valeur visee la ou le calque est opaque.',bandes:Object.fromEntries(N.map((k,i)=>[k,{indice:i,v:[1-(i+1)/16,1-i/16],rugosite:({coulure_huile:.24,film_gras:.26,antiderapant:.90,usure_seuil:.30,panache:.80,suie_echappement:.78,pas:.62})[k]??.60}]))},null,1))}
console.log('ok');
