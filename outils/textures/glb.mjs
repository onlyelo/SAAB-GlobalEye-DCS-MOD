// Lecture de export/globaleye.glb, rendu en repere Blender (x avant, y gauche, z haut). Les doublons de nom sont ignores.
// extras "axe" et "glisse" sont deja en repere Blender.
import fs from 'fs';
// PROJET : dossier d'un autre projet (textures/bibliotheque/METHODE.md) ; sinon celui-ci. GLB : autre modele a lire.
export const RACINE=process.env.PROJET?process.env.PROJET.replace(/\\/g,'/').replace(/\/?$/,'/'):decodeURIComponent(new URL('../../',import.meta.url).pathname.slice(1));
// Matieres fines du modele -> familles connues des generateurs
export const famille=m=>!m?m:/^PEAU_.*_RADOME$/.test(m)?"GE_RADOME":/^PEAU_.*_POLI$/.test(m)?"GE_METAL_POLI":/^PEAU_/.test(m)?"GE_PEINTURE":/^PL_.*_GRIS$/.test(m)?"INT_PAROI_GRIS":/^PL_/.test(m)?"INT_PANNEAU":({INT_TOUCHES:"INT_BOUTON",INT_POUSSOIRS:"INT_BOUTON",INT_PAROI_POSTE:"INT_PAROI_GRIS",INT_CHROME:"INT_METAL",GE_TITANE:"GE_METAL_BRUT",GE_CHROME:"GE_REFLECTEUR",GE_CONDUIT:"GE_BLANC",GE_PNEU_BANDE:"GE_PNEU",GE_VERRE_POSTE:"GE_VERRE",GE_VERRE_HUBLOT:"GE_VERRE",GE_VERRE_OPTIQUE:"GE_VERRE",GE_VERRE_PHARE:"GE_PHARE",GE_ECLAT:"GE_FEU_BLANC",GE_ANTICOLLISION:"GE_FEU_ROUGE"})[m]||m;
export function charger(f=process.env.GLB||RACINE+'export/globaleye.glb'){
 const b=fs.readFileSync(f);const jl=b.readUInt32LE(12);const j=JSON.parse(b.slice(20,20+jl));const off=20+jl+8;
 const acc=(i)=>{const a=j.accessors[i],bv=j.bufferViews[a.bufferView],n={SCALAR:1,VEC2:2,VEC3:3,VEC4:4}[a.type];const o=off+(bv.byteOffset||0)+(a.byteOffset||0);
  const C={5126:[Float32Array,4],5123:[Uint16Array,2],5125:[Uint32Array,4],5121:[Uint8Array,1],5120:[Int8Array,1],5122:[Int16Array,2]}[a.componentType];
  const st=bv.byteStride||C[1]*n;const r=new Float64Array(a.count*n);const dv=new DataView(b.buffer,b.byteOffset);
  const g={5126:'getFloat32',5123:'getUint16',5125:'getUint32',5121:'getUint8',5120:'getInt8',5122:'getInt16'}[a.componentType];
  for(let k=0;k<a.count;k++)for(let c=0;c<n;c++)r[k*n+c]=dv[g](o+k*st+c*C[1],true);return {d:r,n,count:a.count}};
 const mul=(a,b)=>{const r=new Array(16).fill(0);for(let i=0;i<4;i++)for(let k=0;k<4;k++)for(let c=0;c<4;c++)r[c*4+i]+=a[k*4+i]*b[c*4+k];return r};
 const loc=(n)=>{if(n.matrix)return n.matrix;const[x,y,z,w]=n.rotation||[0,0,0,1],[a,b2,c]=n.scale||[1,1,1],t=n.translation||[0,0,0];
  return[(1-2*(y*y+z*z))*a,(2*(x*y+z*w))*a,(2*(x*z-y*w))*a,0,(2*(x*y-z*w))*b2,(1-2*(x*x+z*z))*b2,(2*(y*z+x*w))*b2,0,(2*(x*z+y*w))*c,(2*(y*z-x*w))*c,(1-2*(x*x+y*y))*c,0,t[0],t[1],t[2],1]};
 const I=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1];const parent={};j.nodes.forEach((n,i)=>(n.children||[]).forEach(c=>parent[c]=i));
 const wm=i=>{const m=loc(j.nodes[i]);return parent[i]!==undefined?mul(wm(parent[i]),m):m};
 // glTF (x,y,z) -> Blender (x,-z,y)
 const objets=new Map();
 j.nodes.forEach((n,i)=>{if(objets.has(n.name))return;const m=wm(i);const tr=(x,y,z)=>{const X=m[0]*x+m[4]*y+m[8]*z+m[12],Y=m[1]*x+m[5]*y+m[9]*z+m[13],Z=m[2]*x+m[6]*y+m[10]*z+m[14];return[X,-Z,Y]};
  const o={nom:n.name,i,parent:parent[i]!==undefined?j.nodes[parent[i]].name:null,extras:n.extras||{},origine:tr(0,0,0),prims:()=>n.mesh===undefined?[]:j.meshes[n.mesh].primitives.map(p=>{const a=acc(p.attributes.POSITION);const v=[];for(let k=0;k<a.count;k++)v.push(tr(a.d[3*k],a.d[3*k+1],a.d[3*k+2]));const id=p.indices===undefined?[...v.keys()]:Array.from(acc(p.indices).d);const b=p.attributes.NORMAL===undefined?null:acc(p.attributes.NORMAL),t0=tr(0,0,0),nn=b?v.map((_,k)=>{const q=tr(b.d[3*k],b.d[3*k+1],b.d[3*k+2]).map((c,i)=>c-t0[i]),l=Math.hypot(...q)||1;return q.map(c=>c/l)}):null;const t=p.attributes.TEXCOORD_0===undefined?null:acc(p.attributes.TEXCOORD_0),mo=j.materials[p.material]?.name;return{mat:famille(mo),matiere:mo,v,id,n:nn,uv:t?v.map((_,k)=>[t.d[2*k],1-t.d[2*k+1]]):null}})};
  if(o.extras.axe){const a=o.extras.axe;const q=parent[i]!==undefined?wm(parent[i]):I;const X=q[0]*a[0]+q[4]*a[1]+q[8]*a[2],Y=q[1]*a[0]+q[5]*a[1]+q[9]*a[2],Z=q[2]*a[0]+q[6]*a[1]+q[10]*a[2];o.axe=a}
  if(o.extras.glisse){const a=o.extras.glisse;o.glisse=a}
  objets.set(n.name,o)});
 return{j,objets}}
