// Fabrique la page à publier (export/partage/) à partir de la visionneuse : index.html et modele.json.
// À publier : index.html, modele.json, textures.json, textures_4k.json.
// Le modèle est publié en données lisibles (JSON) : claude.ai ne livre pas les .glb aux visiteurs d'un lien public.
// Les autres fichiers à publier avec elle : visionneuse/lib/** (republier lib/lumieres.js quand il change).
import fs from 'node:fs';import path from 'node:path';import {fileURLToPath} from 'node:url';
const R=path.join(path.dirname(fileURLToPath(import.meta.url)),'..'),fg=path.join(R,'export/globaleye.glb'),info=fs.statSync(fg),P=path.join(R,'export/partage');
fs.mkdirSync(P,{recursive:true});fs.cpSync(path.join(R,'visionneuse/lib'),path.join(P,'lib'),{recursive:true});
// --- modele.json : une ligne par tableau de nombres
const g=fs.readFileSync(fg),lj=g.readUInt32LE(12),G=JSON.parse(g.subarray(20,20+lj)),bin=g.subarray(20+lj+8);
const T={5120:Int8Array,5121:Uint8Array,5122:Int16Array,5123:Uint16Array,5125:Uint32Array,5126:Float32Array},NC={SCALAR:1,VEC2:2,VEC3:3,VEC4:4};
const ech=new Map(),uv=true; // les textures sont chargées à part (tex/)
for(const m of G.meshes)for(const p of m.primitives){for(const k of Object.keys(p.attributes)){if(k.startsWith('TEXCOORD')&&!uv){delete p.attributes[k];continue}ech.set(p.attributes[k],k==='POSITION'?20000:k==='NORMAL'?250:k.startsWith('TEXCOORD')?8192:1)}if(p.indices!=null)ech.set(p.indices,1)}
const lignes=[],neuf=[],id=new Map();
for(const[i,e]of ech){const a=G.accessors[i],v=G.bufferViews[a.bufferView],C=T[a.componentType],n=a.count*NC[a.type],o=(v.byteOffset||0)+(a.byteOffset||0);
 if(v.byteStride&&v.byteStride!==C.BYTES_PER_ELEMENT*NC[a.type])throw 'entrelacé';
 const d=new C(bin.buffer.slice(bin.byteOffset+o,bin.byteOffset+o+n*C.BYTES_PER_ELEMENT)),pas=NC[a.type],s=new Array(n);
 // écart avec la valeur précédente de la même colonne : plus court à transmettre
 const av=new Array(pas).fill(0);for(let k=0;k<n;k++){const q=Math.round(d[k]*e),c=k%pas;s[k]=q-av[c];av[c]=q}
 const b={...a};delete b.bufferView;delete b.byteOffset;id.set(i,neuf.length);neuf.push(b);lignes.push(`[${e},${s.join(',')}]`)}
for(const m of G.meshes)for(const p of m.primitives){for(const k in p.attributes)p.attributes[k]=id.get(p.attributes[k]);if(p.indices!=null)p.indices=id.get(p.indices)}
G.accessors=neuf;delete G.bufferViews;delete G.buffers;
const J=`{"scene":${JSON.stringify(G)},\n"tableaux":[\n${lignes.join(',\n')}\n]}`;fs.writeFileSync(path.join(P,'modele.json'),J);
// --- page
let s=fs.readFileSync(path.join(R,'visionneuse/index.html'),'utf8');
const r=(a,b)=>{if(s.split(a).length!==2)throw 'introuvable : '+a.slice(0,60);s=s.replace(a,()=>b)};
r('<!doctype html>','<!DOCTYPE html>');
r('</title>','</title><meta name="claude:search" content="Visionneuse 3D interactive de l’avion GlobalEye : extérieur, poste de pilotage cliquable et cabine. On tourne autour, on entre dans l’avion, on actionne les commandes et on bouge les pièces mobiles. Fond gris, panneau de boutons sombre à droite.">');
const lire=`// Lit modele.json et le remet dans la forme attendue par GLTFLoader
async function maquette(){const q=await fetch('modele.json');if(!q.ok)throw Error('modele.json '+q.status);const l=q.body.getReader(),m=[];let n=0;for(;;){const{done,value}=await l.read();if(done)break;m.push(value);n+=value.length;$('info').textContent='Chargement : '+Math.min(99,Math.round(n/${Buffer.byteLength(J)}*100))+' %'}
 const d=JSON.parse(await new Blob(m).text()),G=d.scene,T={5121:Uint8Array,5123:Uint16Array,5125:Uint32Array,5126:Float32Array},N={SCALAR:1,VEC2:2,VEC3:3,VEC4:4};let o=0;G.bufferViews=[];const B=[];
 d.tableaux.forEach((t,i)=>{const a=G.accessors[i],k=N[a.type],e=t[0],r=new T[a.componentType](t.length-1),v=[0,0,0,0];for(let j=0;j<r.length;j++)r[j]=(v[j%k]+=t[j+1])/e;const x=new Uint8Array(r.buffer),L=x.length+3&~3;a.bufferView=i;G.bufferViews.push({buffer:0,byteOffset:o,byteLength:x.length});B.push([o,x]);o+=L});
 G.buffers=[{byteLength:o}];let j=new TextEncoder().encode(JSON.stringify(G));const p=j.length+3&~3,b=new Uint8Array(28+p+o).fill(32,20,20+p),w=new DataView(b.buffer);[0x46546C67,2,b.length,p,0x4E4F534A].forEach((x,i)=>w.setUint32(i*4,x,true));b.set(j,20);w.setUint32(20+p,o,true);w.setUint32(24+p,0x004E4942,true);for(const[q,x]of B)b.set(x,28+p+q);return b.buffer}
`;
r("const h=await fetch('modele.glb',{method:'HEAD'}),d=h.headers.get('last-modified')+h.headers.get('content-length');if(!h.ok||d===der)return;","const d=1;if(M)return;");
r("await new GLTFLoader().loadAsync('modele.glb?'+Date.now())","await new GLTFLoader().parseAsync(await maquette(),'')");
r("async function charge(){",lire+"async function charge(){");
r("new Date(h.headers.get('last-modified')).toLocaleTimeString('fr',{hour:'2-digit',minute:'2-digit'})",JSON.stringify(info.mtime.toLocaleString('fr',{day:'numeric',month:'long',hour:'2-digit',minute:'2-digit'})));
r("mis à jour à ","version du ");
// textures regroupées en deux fichiers : textures.json (tout) et textures_4k.json (peinture fine, ordinateur seulement)
r("function image(nom,","const PAQ={};const paquet=n=>PAQ[n]??=fetch(n).then(q=>{if(!q.ok)throw Error(n+' '+q.status);return q.json()});\nfunction image(nom,");
r("const h=await fetch('tex/'+cle+'.webp');if(!h.ok)throw Error(cle+' '+h.status);","const x=(await paquet(cle.endsWith('_4k')?'textures_4k.json':'textures.json'))[cle];if(!x)throw Error(cle+' absente');const h=new Blob([Uint8Array.from(atob(x),c=>c.charCodeAt(0))],{type:'image/webp'});");
r("await h.blob()","h");r("await(await fetch('tex/matieres.json')).json()","(await paquet('textures.json')).fiche");
fs.writeFileSync(path.join(P,'index.html'),s);console.log('page',s.length,'modele',(Buffer.byteLength(J)/1048576).toFixed(1),'Mio');

// --- textures : seulement celles que la page demande, les images identiques une seule fois
import crypto from 'node:crypto';
const W=path.join(R,'textures/finales/web'),F=JSON.parse(fs.readFileSync(path.join(R,'textures/finales/matieres.json'),'utf8')),vu=new Map(),util=new Set(G.materials.map(m=>m.name.replace(/_(RADOME|POLI)$/,''))),A={fiche:F},B4={};
const sans=[...util].filter(n=>!F[n]);if(sans.length)console.log('matières sans fiche :',sans.join(' '));
for(const n in F){if(!util.has(n)){delete F[n];continue}for(const q of['col','nrm','roughmet','emi']){const a=F[n][q];if(!a)continue;const b=fs.readFileSync(path.join(W,a+'.webp')),h=crypto.createHash('md5').update(b).digest('hex');if(!vu.has(h)){vu.set(h,a);A[a]=b.toString('base64')}F[n][q]=vu.get(h);if(q==='col'&&n.startsWith('PEAU'))B4[F[n][q]+'_4k']=fs.readFileSync(path.join(W,a+'_4k.webp')).toString('base64')}}
for(const[n,o]of[['textures.json',A],['textures_4k.json',B4]]){const j=JSON.stringify(o);fs.writeFileSync(path.join(P,n),j);console.log(n,Object.keys(o).length,(j.length/1048576).toFixed(1),'Mio')}
