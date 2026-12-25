import {hit,ray} from './mesure.mjs';
// profil du fuselage (repère mesuré) : X, dessus, dessous, demi-largeur, z de la plus grande largeur
export const F=[[0,0,0,.0,0],[-.05,.11,-.10,.10,0],[-.15,.20,-.18,.20,.01],[-.51,.46,-.33,.43,.05],[-.86,.66,-.44,.60,.09],[-1.21,.86,-.55,.76,.15],[-1.56,1.05,-.62,.89,.22],[-1.91,1.27,-.66,1.0,.29],[-2.26,1.54,-.675,1.09,.36],[-2.61,1.72,-.68,1.16,.43],[-2.96,1.87,-.68,1.22,.50],[-3.31,1.96,-.68,1.27,.56],[-3.66,2.0,-.68,1.305,.61],[-4.2,2.01,-.68,1.335,.65],[-4.8,2.01,-.68,1.345,.665],[-18,2.01,-.68,1.345,.665],[-19,1.97,-.60,1.31,.68],[-20,1.88,-.42,1.21,.73],[-21,1.75,-.24,1.05,.77],[-22.1,1.59,-.07,.85,.80],[-23.2,1.42,.165,.62,.82],[-24.3,1.28,.44,.39,.86],[-24.95,1.11,.67,.20,.89],[-25.31,.905,.905,.0,.905]];
export function sec(X){let i=0;while(i<F.length-2&&F[i+1][0]>X)i++;const a=F[i],b=F[i+1],t=(X-a[0])/(b[0]-a[0]);return a.map((q,k)=>q+t*(b[k]-q));}
export function inside(p){const s=sec(p[0]);if(p[0]>0||p[0]<-25.31)return 1;const h=p[2]>s[4]?s[1]-s[4]:s[4]-s[2];return Math.hypot(p[1]/s[3],(p[2]-s[4])/h)-1;}
export function onF(v,u,w){const[p,d]=ray(v,u,w);let t0=null;const n=Math.hypot(...d);for(let s=20;s<90;s+=.02){const q=p.map((e,i)=>e+d[i]/n*s);if(q[0]<=0&&q[0]>=-25.3&&inside(q)<0)return q;}return null;}
const S=(l,v,u,w)=>{const q=onF(v,u,w);console.log(l.padEnd(24),q?q.map(e=>e.toFixed(2)).join(' '):'raté');};
S('PB int haut','face',975,266);S('PB ext haut','face',1112,283);S('PB ext bas','face',1132,342);S('PB int bas','face',975,322);S('PB milieu bas','face',1050,328);S('PB milieu haut','face',1045,272);
for(const[u,w]of[[1787,243],[1800,243],[1822,258],[1793,258]])S('PB cote v5','v5',u,w);
for(const[u,w]of[[1748,242],[1771,242],[1781,258],[1750,258]])S('lat v5','v5',u,w);
for(const[u,w]of[[1625,807],[1688,818],[1697,843],[1622,836]])S('lat v6','v6',u,w);
for(const[u,w]of[[1690,814],[1741,801],[1767,833],[1702,843]])S('PB v6','v6',u,w);
for(const[u,w]of[[300,727],[262,735],[243,790],[250,838],[286,829],[283,780]])S('porte v3','v3',u,w);
for(const[u,w]of[[165,197],[199,205],[185,250],[200,331],[160,318],[150,250]])S('porte v4','v4',u,w);
for(const[u,w]of[[331,743],[369,734],[410,723]])S('hublot G v3','v3',u,w);
for(const[u,w]of[[1066,645],[1294,725],[1479,790]])S('hublot D v6','v6',u,w);
for(const[u,w]of[[345,208],[390,186],[460,222],[632,283],[692,256]])S('pied v4','v4',u,w);
for(const[u,w]of[[1385,670],[1052,560],[1296,620]])S('pied v6','v6',u,w);
for(const[u,w]of[[298,212],[395,240],[575,285],[688,308]])S('karman v4','v4',u,w);
for(const[u,w]of[[1313,655],[1435,700],[990,545],[1103,588]])S('karman v6','v6',u,w);
for(const[u,w]of[[800,520],[553,445]])S('pylone v6','v6',u,w);
S('pylone bas v3','v3',1330,510);S('SATCOM v6 a','v6',1556,695);S('SATCOM v6 b','v6',1617,713);S('SATCOM v6 c','v6',1606,735);
for(const[u,w]of[[1422,652],[1213,582],[983,504],[882,473],[795,444],[1146,568]])S('antennes dos v6','v6',u,w);
