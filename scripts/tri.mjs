import {ray} from './mesure.mjs';
const dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
function tri(l,...o){const A=[[0,0,0],[0,0,0],[0,0,0]],B=[0,0,0];const R=[];for(const[v,u,w]of o){const[p,d0]=ray(v,u,w);const n=Math.hypot(...d0),d=d0.map(e=>e/n);R.push([p,d]);for(let i=0;i<3;i++)for(let j=0;j<3;j++){const m=(i==j?1:0)-d[i]*d[j];A[i][j]+=m;B[i]+=m*p[j];}}
 const det=m=>m[0][0]*(m[1][1]*m[2][2]-m[1][2]*m[2][1])-m[0][1]*(m[1][0]*m[2][2]-m[1][2]*m[2][0])+m[0][2]*(m[1][0]*m[2][1]-m[1][1]*m[2][0]);const D=det(A);
 const X=[0,1,2].map(k=>det(A.map((r,i)=>r.map((e,j)=>j==k?B[i]:e)))/D);const e=Math.max(...R.map(([p,d])=>{const v=X.map((q,i)=>q-p[i]),t=dot(v,d);return Math.hypot(...v.map((q,i)=>q-t*d[i]));}));console.log(l.padEnd(20),X.map(q=>q.toFixed(2)).join(' '),' écart',e.toFixed(2));}
tri('PB ext haut',['v5',1787,243],['v6',1690,814]);tri('PB ext bas',['v5',1793,258],['v6',1702,843]);tri('lat av haut',['v5',1771,242],['v6',1688,818]);tri('lat av bas',['v5',1781,258],['v6',1697,843]);tri('lat ar haut',['v5',1748,242],['v6',1625,807]);tri('lat ar bas',['v5',1750,258],['v6',1622,836]);
tri('hublot av',['v5',1648,262],['v6',1479,790]);tri('hublot ar',['v5',1326,262],['v6',1066,645]);
tri('finlet haut D',['v5',660,18],['v6',257,177]);tri('finlet bas D',['v5',664,159],['v6',288,320]);
tri('porte G bas av',['v3',250,838],['v4',160,318]);tri('porte G bas ar',['v3',286,829],['v4',200,331]);
tri('quille bas av D',['v5',1002,351],['v2',720,590]);tri('echapp D',['v5',868,262],['v3',1409,606]);
tri('bout pod av D',['v5',1031,297],['v6',300,1050],['v2',267,14]);tri('bout pod ar D',['v5',908,297],['v6',183,998],['v2',156,74]);
tri('rail a bout D',['v2',395,203],['v6',427,909]);tri('rail b bout D',['v2',580,296],['v6',608,829]);tri('rail c bout D',['v2',707,395],['v6',731,757]);
