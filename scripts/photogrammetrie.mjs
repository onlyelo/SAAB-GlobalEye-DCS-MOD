// Retrouve caméras + points 3D depuis les captures (ajustement de faisceaux).
// Repère : X avant, Y gauche, Z haut ; nez = (0,0,0). Points R/L symétriques.
import fs from 'fs';
const P={ // nom:[x,|y|,z] départ ; sym = hors plan médian
 nose:[0,0,0],tail:[-25.3,0,.9],wtip:[-22.3,14.3,1.8],stab:[-29.8,4.8,4.9],bullet:[-27.6,0,5.7],
 radF:[-7.1,0,3.5],inl:[-17.7,2.6,1.3],exh:[-22.8,2.3,1.0],nw:[-2.3,.25,-1.7],mwo:[-15,2.4,-1.7],mwi:[-15,1.7,-1.7],
 leT:[-19.9,13.2,.1],leR:[-9.8,2.2,-.4],teR:[-17,1.4,-.7],teK:[-18,4,-.5],teT:[-21.6,13.2,.1],sLE:[-23.6,.3,4.9]};
const O=[ // vue, point, côté(-1 droite,+1 gauche), u, v
['v5','nose',0,1903,307],['v5','tail',0,755,266],['v5','wtip',-1,891,226],['v5','stab',-1,536,84],['v5','stab',1,618,113],['v5','bullet',0,650,48],['v5','radF',0,1579,146],['v5','inl',-1,1099,249],['v5','exh',-1,868,262],['v5','nw',-1,1800,385],['v5','mwo',-1,1224,383],['v5','leT',-1,1002,303],['v5','leR',-1,1458,325],['v5','sLE',-1,832,82],
['v2','nose',0,1825,110],['v2','tail',0,465,675],['v2','wtip',-1,140,18],['v2','stab',-1,160,450],['v2','stab',1,474,745],['v2','radF',0,1380,155],['v2','inl',-1,762,420],['v2','nw',-1,1690,236],['v2','mwo',-1,896,482],['v2','mwi',1,1014,611],['v2','leT',-1,262,47],['v2','leT',1,1158,996],['v2','leR',-1,1177,312],['v2','leR',1,1293,470],['v2','teK',-1,735,367],['v2','teT',-1,215,86],['v2','teT',1,1103,985],['v2','teR',-1,862,497],
['v3','nose',0,81,900],['v3','tail',0,1532,493],['v3','wtip',1,750,22],['v3','wtip',-1,1588,880],['v3','stab',1,1658,27],['v3','stab',-1,1868,360],['v3','bullet',0,1658,167],['v3','radF',0,455,608],['v3','inl',1,950,525],['v3','exh',1,1282,465],['v3','exh',-1,1409,606],['v3','nw',1,175,967],['v3','mwo',1,808,755],['v3','mwi',-1,926,843],['v3','leT',1,620,200],['v3','leR',1,527,770],['v3','teR',1,900,713],['v3','teK',1,800,583],['v3','teT',1,705,205],['v3','sLE',1,1398,281],
['v4','nose',0,38,232],['v4','tail',0,1403,541],['v4','wtip',1,307,888],['v4','stab',1,1478,462],['v4','stab',-1,1893,197],['v4','bullet',0,1577,196],['v4','radF',0,323,90],['v4','exh',1,1105,548],['v4','nw',1,142,367],['v4','mwo',1,668,596],['v4','leT',1,232,918],['v4','leR',1,415,408],['v4','teR',1,752,541],['v4','teK',1,607,612],['v4','sLE',1,1272,197],
['v6','nose',0,1869,917],['v6','tail',0,455,384],['v6','wtip',-1,143,942],['v6','wtip',1,1050,57],['v6','stab',-1,78,285],['v6','stab',1,412,25],['v6','bullet',0,321,114],['v6','radF',0,1444,580],['v6','inl',-1,762,574],['v6','inl',1,902,432],['v6','nw',-1,1703,958],['v6','leT',-1,301,1035],['v6','leT',1,1126,160],['v6','leR',-1,1205,790],['v6','teR',-1,885,673],['v6','teK',-1,772,765],['v6','teT',-1,247,1007],['v6','sLE',-1,517,215]];
const r=Math.PI/180, C0=[-14,0,.5];
const cams={v5:[-90*r,3*r,0,60,0,0,Math.log(2700)],v2:[-60*r,-30*r,0,45,0,0,Math.log(2600)],v3:[120*r,-25*r,0,45,0,0,Math.log(2600)],v4:[125*r,25*r,0,40,0,0,Math.log(2600)],v6:[-50*r,35*r,0,42,0,0,Math.log(2600)]};
const vk=Object.keys(cams), pk=Object.keys(P);
const med=new Set(['nose','tail','bullet','radF']);
let x=[];const idx={c:{},p:{}};
for(const k of vk){idx.c[k]=x.length;x.push(...cams[k]);}
for(const k of pk){idx.p[k]=x.length;x.push(...P[k]);}
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
export function proj(c,X){const [az,el,ro,d,tx,ty,lf]=c;const b=[Math.cos(el)*Math.cos(az),Math.cos(el)*Math.sin(az),Math.sin(el)];
 let R=[-Math.sin(az),Math.cos(az),0],U=cross(b,R);const cr=Math.cos(ro),sr=Math.sin(ro);
 const R2=R.map((q,i)=>cr*q+sr*U[i]),U2=U.map((q,i)=>cr*q-sr*R[i]);const v=X.map((q,i)=>q-C0[i]);
 const z=d-dot(v,b),f=Math.exp(lf);return[960+f*(dot(v,R2)-tx)/z,540-f*(dot(v,U2)-ty)/z];}
function res(x){const o=[];for(const[v,p,s,u,w]of O){const c=x.slice(idx.c[v],idx.c[v]+7),i=idx.p[p];const X=[x[i],s*x[i+1],x[i+2]];const q=proj(c,X);
  for(const e of[q[0]-u,q[1]-w]){const a=Math.abs(e),h=8;o.push(a<h?e:Math.sign(e)*Math.sqrt(2*h*a-h*h));}}
 const W=300;const g=(p,k)=>x[idx.p[p]+k];
 for(const p of med)o.push(W*g(p,1)); o.push(W*g('nose',0),W*g('nose',2),W*(g('tail',0)+25.31),W*(g('tail',2)-.905));
 for(const v of vk)o.push((x[idx.c[v]+6]-Math.log(2600))*6); return o;}
function solve(A,b){const n=b.length;for(let i=0;i<n;i++){let p=i;for(let j=i+1;j<n;j++)if(Math.abs(A[j][i])>Math.abs(A[p][i]))p=j;[A[i],A[p]]=[A[p],A[i]];[b[i],b[p]]=[b[p],b[i]];
 for(let j=i+1;j<n;j++){const f=A[j][i]/A[i][i];if(f){for(let k=i;k<n;k++)A[j][k]-=f*A[i][k];b[j]-=f*b[i];}}}
 for(let i=n-1;i>=0;i--){for(let k=i+1;k<n;k++)b[i]-=A[i][k]*b[k];b[i]/=A[i][i];}return b;}
const S=o=>o.reduce((a,e)=>a+e*e,0);let lam=1e-1,ro=res(x),s=S(ro);
for(let it=0;it<400;it++){const n=x.length,m=ro.length,J=[];for(let k=0;k<n;k++){const h=1e-5*Math.max(1,Math.abs(x[k]));const y=x.slice();y[k]+=h;const q=res(y);J.push(q.map((e,i)=>(e-ro[i])/h));}
 const A=J.map((a,i)=>J.map((b)=>{let t=0;for(let q=0;q<m;q++)t+=a[q]*b[q];return t;})),g=J.map(a=>{let t=0;for(let q=0;q<m;q++)t-=a[q]*ro[q];return t;});
 let ok=false;for(let t=0;t<12;t++){const B=A.map((a,i)=>{const c=a.slice();c[i]+=lam*(a[i]+1e-6);return c;});const d=solve(B,g.slice());const y=x.map((e,i)=>e+d[i]);const q=res(y),z=S(q);if(z<s){const dl=s-z;x=y;ro=q;s=z;lam=Math.max(lam/5,1e-9);ok=dl>1e-5*s;break;}lam*=4;}
 if(!ok)break;}
console.log('erreur RMS px',Math.sqrt(S(ro.slice(0,O.length*2))/(O.length*2)).toFixed(2));
for(const v of vk){const c=x.slice(idx.c[v],idx.c[v]+7);console.log(v,'az',(c[0]/r).toFixed(1),'el',(c[1]/r).toFixed(1),'roll',(c[2]/r).toFixed(1),'d',c[3].toFixed(1),'t',c[4].toFixed(2),c[5].toFixed(2),'f',Math.exp(c[6]).toFixed(0));}
for(const p of pk)console.log(p.padEnd(7),x.slice(idx.p[p],idx.p[p]+3).map(q=>q.toFixed(2)).join('  '));
for(const[v,p,sd,u,w]of O){const c=x.slice(idx.c[v],idx.c[v]+7),i=idx.p[p],q=proj(c,[x[i],sd*x[i+1],x[i+2]]);const e=Math.hypot(q[0]-u,q[1]-w);if(e>9)console.log('écart',v,p,sd,(q[0]-u).toFixed(0),(q[1]-w).toFixed(0));}
fs.writeFileSync('../docs/cameras.json',JSON.stringify({C0,cams:Object.fromEntries(vk.map(v=>[v,x.slice(idx.c[v],idx.c[v]+7)])),pts:Object.fromEntries(pk.map(p=>[p,x.slice(idx.p[p],idx.p[p]+3)]))},null,1));
