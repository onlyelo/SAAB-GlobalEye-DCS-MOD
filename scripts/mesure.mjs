import fs from 'fs';
const K=JSON.parse(fs.readFileSync('../docs/cameras.json'));const C0=K.C0;export const cams=K.cams;
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
function base(c){const [az,el,ro]=c;const b=[Math.cos(el)*Math.cos(az),Math.cos(el)*Math.sin(az),Math.sin(el)];let R=[-Math.sin(az),Math.cos(az),0],U=cross(b,R);const cr=Math.cos(ro),sr=Math.sin(ro);return[R.map((q,i)=>cr*q+sr*U[i]),U.map((q,i)=>cr*q-sr*R[i]),b];}
export function proj(c,X){const[R,U,b]=base(c);const v=X.map((q,i)=>q-C0[i]),z=c[3]-dot(v,b),f=Math.exp(c[6]);return[960+f*(dot(v,R)-c[4])/z,540-f*(dot(v,U)-c[5])/z];}
export function ray(vn,u,w){const c=cams[vn],[R,U,b]=base(c),f=Math.exp(c[6]);const o=C0.map((q,i)=>q+c[3]*b[i]+c[4]*R[i]*0);
 // u-960=f*(vR-tx)/z -> vR=(u-960)z/f+tx
 const a=(u-960)/f,e=(540-w)/f;const p0=C0.map((q,i)=>q+c[4]*R[i]+c[5]*U[i]+c[3]*b[i]);const d=[0,1,2].map(i=>a*R[i]+e*U[i]-b[i]);return[p0,d];}
export function hit(v,u,w,n,k){const[p,d]=ray(v,u,w);const t=(k-dot(n,p))/dot(n,d);return p.map((q,i)=>q+t*d[i]);} // n.X=k
function pose(name,c0,pts){let x=c0.slice();const F=x=>pts.flatMap(([X,u,w])=>{const q=proj(x,X);return[q[0]-u,q[1]-w].map(e=>Math.abs(e)<10?e:Math.sign(e)*Math.sqrt(20*Math.abs(e)-100));}).concat([(x[6]-c0[6])*8]);
 let lam=.1,r=F(x),s=r.reduce((a,e)=>a+e*e,0);for(let it=0;it<300;it++){const J=x.map((q,k)=>{const y=x.slice();y[k]+=1e-5;return F(y).map((e,i)=>(e-r[i])/1e-5);});let done=true;
 for(let t=0;t<15;t++){const A=J.map((a,i)=>J.map((b,j)=>a.reduce((s,e,q)=>s+e*b[q],0)*(i==j?1+lam:1))),g=J.map(a=>-a.reduce((s,e,q)=>s+e*r[q],0));const n=7;for(let i=0;i<n;i++){let p=i;for(let j=i;j<n;j++)if(Math.abs(A[j][i])>Math.abs(A[p][i]))p=j;[A[i],A[p]]=[A[p],A[i]];[g[i],g[p]]=[g[p],g[i]];for(let j=0;j<n;j++)if(j!=i){const f=A[j][i]/A[i][i];for(let k=i;k<n;k++)A[j][k]-=f*A[i][k];g[j]-=f*g[i];}}
 const y=x.map((e,i)=>e+g[i]/A[i][i]),q=F(y),z=q.reduce((a,e)=>a+e*e,0);if(z<s){done=s-z<1e-7*s;x=y;r=q;s=z;lam/=5;break;}lam*=4;}if(done)break;}
 cams[name]=x;console.log(name,'rms',Math.sqrt(s/pts.length/2).toFixed(1),x.map(q=>q.toFixed(2)).join(' '),r.map(e=>e.toFixed(0)).join(' '));}
const p=K.pts,m=(q,s)=>[q[0],s*Math.abs(q[1]),q[2]],r=Math.PI/180;
pose('face',[0,3*r,0,45,0,0,Math.log(2600)],[[p.nose,962,508],[m(p.stab,-1),560,350],[m(p.stab,1),1366,350],[m(p.mwo,-1),717,890],[m(p.mwo,1),1207,890],[m(p.nw,-1),921,925],[m(p.nw,1),1001,925],[p.radF,962,40],[m(p.inl,-1),703,567],[m(p.inl,1),1222,567],[m(p.leR,1),1222,735],[m(p.leR,-1),702,735]]);
const T=a=>a.map(q=>q.toFixed(2)).join(' ');
const cy=(l,v,u,w,y)=>console.log(l.padEnd(26),T(hit(v,u,w,[0,1,0],y)));
if(process.argv[1].endsWith('mesure.mjs')){
// plans
const wn=[0,-0.0407,1],wk=-.44-.0407*1.79; // approx plan aile gauche (z=-.51+.0407y)
const wing=(l,v,u,w,s)=>{const q=hit(v,u,w,[0,-s*.0407,1],-.51);console.log(l.padEnd(26),T(q));};
wing('LE bout D','v6',301,1035,-1);wing('LE root D','v6',1205,790,-1);wing('TE root D','v6',885,673,-1);wing('TE kink D','v6',772,765,-1);wing('TE mid D','v6',500,898,-1);wing('TE tip D','v6',247,1007,-1);
wing('TE root G','v4',752,541,1);wing('TE kink G','v4',607,612,1);wing('TE mid G','v4',480,740,1);wing('TE tip G','v4',300,962,1);wing('LE root G','v4',415,408,1);
wing('rails D v2 a','v2',395,203,-1);wing('rails b','v2',580,296,-1);wing('rails c','v2',707,395,-1);wing('rails a av','v2',497,155,-1);wing('rails b av','v2',705,236,-1);wing('rails c av','v2',852,330,-1);
wing('bec double fin','v2',1027,312,-1);wing('ligne volet/ail D v6','v6',610,840,-1);
const st=(l,v,u,w,s)=>console.log(l.padEnd(26),T(hit(v,u,w,[0,s*.087,1],4.94)));
st('stab LE root D','v6',517,215,-1);st('stab LE fin D','v6',175,298,-1);st('stab coin D','v6',150,307,-1);st('stab TE tip D','v6',78,285,-1);st('stab TE root D','v6',355,175,-1);
st('stab TE root G v4','v4',1497,250,1);st('stab LE fin G','v4',1350,405,1);st('stab TE tip G','v4',1478,462,1);st('finlet LE base D','v6',306,248,-1);st('finlet TE base D','v6',262,238,-1);st('finlet LE base G','v4',1335,318,1);st('finlet TE base G','v4',1412,328,1);st('elev root v4','v4',1450,240,1);
cy('finlet haut LE','v5',667,19,-2.9);cy('finlet haut TE','v5',653,18,-2.9);cy('finlet bas TE','v5',656,159,-2.9);cy('finlet bas LE','v5',672,158,-2.9);cy('finlet base LE','v5',699,78,-2.9);cy('finlet base TE','v5',659,78,-2.9);
cy('winglet tip TE','v5',891,226,-13.75);cy('winglet tip LE','v5',915,225,-13.75);cy('winglet base LE','v5',990,302,-13.2);cy('winglet base TE','v5',936,293,-13.2);cy('pod av','v5',1031,297,-13.45);cy('pod ar','v5',908,297,-13.45);cy('pod haut','v5',970,293,-13.45);cy('pod bas','v5',970,301,-13.45);
for(const[l,u,w]of[['fin karman av',1023,202],['fin LE1',977,197],['fin LE2',945,176],['fin LE3',858,98],['fin LE4',830,71],['fin LE5',800,50],['bulb top',755,46],['bulb ar haut',651,48],['bulb ar bas',672,92],['fin TE haut',700,100],['fin TE bas',802,248],['rad ht av',1557,135],['rad bout av',1579,146],['rad bas av',1571,172],['rad ht ar',1158,104],['rad bout ar',1144,129],['rad bas ar',1168,142],['pied av haut',1552,174],['pied av bas',1553,214],['contrefiche haut',1540,176],['contrefiche bas',1475,215],['pied ar haut',1299,158],['pied ar bas',1296,214],['boule',1732,351],['boule haut',1732,345],['boule bas',1732,358],['EO av',1748,337],['EO bas',1708,359],['EO ar',1656,338],['quille av',1023,325],['quille bas av',1002,351],['quille bas ar',906,332],['quille ar',909,311],['parebrise bas av',1826,259],['parebrise haut av',1797,242],['vitre lat ar haut',1748,242],['vitre lat ar bas',1752,257],['montant',1785,257],['montant h',1775,242],['EVS',1850,267],['sol',1500,400],['sol av',1799,398],['sol roue p',1223,403],['SATCOM av',1711,213],['SATCOM ar',1664,213],['prise dorsale',1022,211]])cy(l,'v5',u,w,0);
for(const x of [1326,1362,1403,1438,1474,1507,1544,1579,1615,1648])cy('hublot '+x,'v5',x,262,-1.3);
cy('porte iss av','v5',1379,262,-1.3);cy('porte iss ar','v5',1347,262,-1.3);cy('porte h','v5',1362,238,-1.3);cy('porte b','v5',1362,287,-1.3);
cy('nac lip haut','v5',1096,215,-2.25);cy('nac lip bas','v5',1096,284,-2.25);cy('nac max h','v5',1040,211,-2.25);cy('nac max b','v5',1040,299,-2.25);cy('nac exh h','v5',868,240,-2.25);cy('nac exh b','v5',868,282,-2.25);cy('nac 950h','v5',950,219,-2.25);cy('nac 950b','v5',950,292,-2.25);
const cx=(l,u,w,x)=>console.log(l.padEnd(26),T(hit('face',u,w,[1,0,0],x)));
cx('fus demi larg','703',480,-6);cx('fus D',1224,480,-6);cx('radar larg',931,60,-7.2);cx('radar larg',993,60,-7.2);cx('pied av',925,192,-8);cx('ventre G',868,860,-9);cx('ventre bas',885,898,-9);cx('ventre D',1060,860,-9);cx('nac ext',616,567,-17.7);cx('nac bas',700,680,-19);cx('fan G',640,567,-18.3);cx('karman aile',680,720,-10);cx('PB montant bas',797,340,-2.9);cx('PB haut ext',818,282,-3.5);cx('PB centre',949,322,-2);cx('vitre lat ar',735,365,-4);
}
