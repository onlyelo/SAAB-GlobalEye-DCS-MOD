// Petit serveur de la visionneuse : ce PC seulement (127.0.0.1). Pour tablette et téléphone : lien privé, voir outils/partager.mjs.
import http from 'node:http'; import fs from 'node:fs'; import path from 'node:path'; import {fileURLToPath} from 'node:url';
const ici=path.dirname(fileURLToPath(import.meta.url)), glb=path.join(ici,'..','export','globaleye.glb'), tex=path.join(ici,'..','textures','finales');
const T={'.html':'text/html; charset=utf-8','.js':'text/javascript','.glb':'model/gltf-binary','.json':'application/json','.webp':'image/webp'};
const rep=(q,r)=>{
  let u;try{u=decodeURIComponent(new URL(q.url,'http://x').pathname)}catch{r.writeHead(400);return r.end()}
  let f=u==='/modele.glb'?glb:path.join(ici,u==='/'?'index.html':u);
  if(u==='/tex/matieres.json')f=path.join(tex,'matieres.json');else if(/^\/tex\/[\w-]+\.webp$/.test(u))f=path.join(tex,'web',u.slice(5));
  if(f!==glb&&!f.startsWith(ici+path.sep)&&!f.startsWith(tex+path.sep)){r.writeHead(403);return r.end()}
  fs.stat(f,(e,s)=>{ if(e||!s.isFile()){r.writeHead(404);return r.end()}
    r.writeHead(200,{'Content-Type':T[path.extname(f)]||'application/octet-stream','Content-Length':s.size,'Last-Modified':s.mtime.toUTCString(),'Cache-Control':'no-store'});
    q.method==='HEAD'?r.end():fs.createReadStream(f).pipe(r)})
};
http.createServer(rep).listen(3040,'127.0.0.1',()=>console.log('Visionneuse : http://localhost:3040'));
