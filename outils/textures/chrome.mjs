// Chrome sans fenetre, pilote par CDP (WebSocket integre a node). Profil temporaire, ferme a la fin.
import{spawn}from'child_process';import fs from'fs';import os from'os';import path from'path';import{pathToFileURL}from'url';
const EXE=['C:/Program Files/Google/Chrome/Application/chrome.exe','C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe'].find(f=>fs.existsSync(f));
export async function ouvrir(){
 const dir=fs.mkdtempSync(path.join(process.env.TEXTURES_TMP||os.tmpdir(),'chrome_textures_'));
 const pr=spawn(EXE,['--headless=new','--remote-debugging-port=0','--user-data-dir='+dir,'--no-first-run','--no-default-browser-check','--allow-file-access-from-files','--hide-scrollbars','--force-color-profile=srgb','--use-angle=d3d11','--ignore-gpu-blocklist','about:blank'],{stdio:'ignore'});
 process.on('exit',()=>{try{pr.kill()}catch{}});
 const fp=path.join(dir,'DevToolsActivePort');for(let i=0;i<200&&!fs.existsSync(fp);i++)await new Promise(r=>setTimeout(r,100));await new Promise(r=>setTimeout(r,200));
 const port=fs.readFileSync(fp,'utf8').split('\n')[0];const L=await(await fetch(`http://127.0.0.1:${port}/json`)).json();
 const ws=new WebSocket(L.find(t=>t.type=='page').webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);let id=0;const att=new Map();const ev=[];
 ws.onmessage=m=>{const d=JSON.parse(m.data);if(d.id){const a=att.get(d.id);att.delete(d.id);d.error?a[1](Error(JSON.stringify(d.error))):a[0](d.result)}else ev.forEach(f=>f(d))};
 const cdp=(method,params={})=>new Promise((r,j)=>{att.set(++id,[r,j]);ws.send(JSON.stringify({id,method,params}))});
 await cdp('Page.enable');await cdp('Runtime.enable');
 ev.push(d=>{if(d.method=='Runtime.exceptionThrown')console.error('[page]',d.params.exceptionDetails.exception?.description||d.params.exceptionDetails.text);if(d.method=='Runtime.consoleAPICalled')console.log('[page]',...d.params.args.map(a=>a.value??a.description))});
 const nav={cdp,
  async taille(w,h){await cdp('Emulation.setDeviceMetricsOverride',{width:w,height:h,deviceScaleFactor:1,mobile:false})},
  async page(html,w,h,transparent=true){const f=path.join(dir,'p'+(++id)+'.html');fs.writeFileSync(f,html);await nav.taille(w,h);await cdp('Emulation.setDefaultBackgroundColorOverride',transparent?{color:{r:0,g:0,b:0,a:0}}:{});
   const fin=new Promise(r=>{const g=d=>{if(d.method=='Page.loadEventFired'){ev.splice(ev.indexOf(g),1);r()}};ev.push(g)});await cdp('Page.navigate',{url:pathToFileURL(f).href});await fin;await nav.js('document.fonts.ready.then(()=>1)')},
  async js(x){const r=await cdp('Runtime.evaluate',{expression:x,awaitPromise:true,returnByValue:true});if(r.exceptionDetails)throw Error(r.exceptionDetails.exception?.description||r.exceptionDetails.text);return r.result.value},
  async photo(f,w,h){const r=await cdp('Page.captureScreenshot',{format:'png',clip:{x:0,y:0,width:w,height:h,scale:1},captureBeyondViewport:true});const b=Buffer.from(r.data,'base64');if(f)fs.writeFileSync(f,b);return b},
  async fermer(){try{await cdp('Browser.close')}catch{}await new Promise(r=>{pr.on('exit',r);setTimeout(r,3000)});try{fs.rmSync(dir,{recursive:true,force:true})}catch{}}};
 return nav}
