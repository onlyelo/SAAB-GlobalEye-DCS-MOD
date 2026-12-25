// Petit encodeur / decodeur PNG 8 bits sans dependance.
import zlib from 'zlib';import fs from 'fs';
const T=new Uint32Array(256).map((_,n)=>{for(let k=0;k<8;k++)n=n&1?0xedb88320^(n>>>1):n>>>1;return n>>>0});
const crc=b=>{let c=0xffffffff;for(let i=0;i<b.length;i++)c=T[(c^b[i])&255]^(c>>>8);return(c^0xffffffff)>>>0};
const bloc=(t,d)=>{const h=Buffer.alloc(8);h.writeUInt32BE(d.length);h.write(t,4,'latin1');const c=Buffer.alloc(4);c.writeUInt32BE(crc(Buffer.concat([h.slice(4),d])));return Buffer.concat([h,d,c])};
export function encoder(w,h,n,data){ // n = 1, 3 ou 4 canaux
 const L=w*n,raw=Buffer.alloc((L+1)*h);
 for(let y=0;y<h;y++){const o=y*(L+1);raw[o]=y?2:1; // filtre Up (Sub sur la 1re ligne)
  for(let i=0;i<L;i++){const v=data[y*L+i],p=y?data[(y-1)*L+i]:i>=n?data[i-n]:0;raw[o+1+i]=v-p}}
 const ih=Buffer.alloc(13);ih.writeUInt32BE(w);ih.writeUInt32BE(h,4);ih[8]=8;ih[9]={1:0,3:2,4:6}[n];
 return Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),bloc('IHDR',ih),bloc('IDAT',zlib.deflateSync(raw,{level:7})),bloc('IEND',Buffer.alloc(0))])}
export const ecrirePNG=(f,w,h,n,d)=>fs.writeFileSync(f,encoder(w,h,n,d));
export function lirePNG(f){const b=Buffer.isBuffer(f)?f:fs.readFileSync(f);let o=8,w,h,ct,id=[];while(o<b.length){const l=b.readUInt32BE(o),t=b.toString('latin1',o+4,o+8),d=b.slice(o+8,o+8+l);if(t=='IHDR'){w=d.readUInt32BE(0);h=d.readUInt32BE(4);ct=d[9]}else if(t=='IDAT')id.push(d);o+=12+l}
 const n={0:1,2:3,6:4,4:2}[ct],r=zlib.inflateSync(Buffer.concat(id)),L=w*n,out=new Uint8Array(L*h);
 for(let y=0;y<h;y++){const f=r[y*(L+1)];for(let i=0;i<L;i++){const a=i>=n?out[y*L+i-n]:0,u=y?out[(y-1)*L+i]:0,c=y&&i>=n?out[(y-1)*L+i-n]:0;let p=0;if(f==1)p=a;else if(f==2)p=u;else if(f==3)p=(a+u)>>1;else if(f==4){const q=a+u-c,pa=Math.abs(q-a),pb=Math.abs(q-u),pc=Math.abs(q-c);p=pa<=pb&&pa<=pc?a:pb<=pc?u:c}out[y*L+i]=r[y*(L+1)+1+i]+p}}
 return{w,h,n,d:out}}
