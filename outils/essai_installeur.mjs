// Essais de l'installeur sans fenêtre, sur un petit paquet et un serveur local, dans un dossier temporaire : node outils/essai_installeur.mjs (DCS fermé)
import{R}from'./liste_mod.mjs';import fs from 'node:fs';import path from 'node:path';import http from 'node:http';import zlib from 'node:zlib';import{createHash}from'node:crypto';import{execFile,execFileSync}from'node:child_process';import{promisify}from'node:util';
const X=promisify(execFile),T=path.join(process.env.TEMP,'gi/t'),sha=b=>createHash('sha256').update(b).digest('hex');
fs.rmSync(T,{recursive:true,force:true});const srv=path.join(T,'srv'),dcs=path.join(T,'dcs'),ici=path.join(T,'exe');for(const d of[srv,ici,path.join(dcs,'Config'),path.join(dcs,'Missions')])fs.mkdirSync(d,{recursive:true});
fs.writeFileSync(path.join(dcs,'Config/options.lua'),'');fs.writeFileSync(path.join(dcs,'Missions/A_MOI.miz'),'x');
const exe=path.join(ici,'GlobalEye_Installeur.exe'),bon=fs.readFileSync(R+'/installeur/build/GlobalEye_Installeur.exe');fs.writeFileSync(exe,bon);
const M='Mods/aircraft/GlobalEye_FR/',S={[M+'entry.lua']:'entree',[M+'a/b.lua']:'bb'.repeat(500),'Missions/GLOBALEYE_ESSAI_ILS.miz':'ils','Missions/GLOBALEYE_ESSAI_FROID.miz':'froid'};
const fichiers=[];let ou=0,blocs=[];for(const[c,t]of Object.entries(S)){const b=Buffer.from(t),z=zlib.deflateRawSync(b);fichiers.push({chemin:c,taille:b.length,sha256:sha(b),paquet:'p.gepak',debut:ou,stocke:z.length});ou+=z.length;blocs.push(z)}
const paquet=Buffer.concat(blocs);let v={format:1,version:'0.9.0',date:'d',notes:['n'],paquets:{'p.gepak':'p.gepak'},fichiers},fichiersSrv={};
// faux nouvel installeur : le même code, numéro 1.2
const inf=fs.readFileSync(R+'/installeur/Infos.cs','utf8');fs.writeFileSync(path.join(T,'Infos.cs'),inf.replaceAll('1.1.1.0','1.2.0.0'));const W='C:/Windows/Microsoft.NET/Framework64/v4.0.30319/',I=R+'/installeur/';
execFileSync('C:/Program Files (x86)/Microsoft Visual Studio/2019/BuildTools/MSBuild/Current/Bin/Roslyn/csc.exe',['/nologo','/target:winexe','/platform:x64','/utf8output','/out:'+path.join(T,'neuf.exe'),...['WPF/PresentationFramework','WPF/PresentationCore','WPF/WindowsBase','System.Xaml','System.Web.Extensions','System','System.Core'].map(r=>'/r:'+W+r+'.dll'),...['Fenetre.xaml','fond.jpg','icone.png','adresse.txt'].map(f=>`/resource:${I}${f},${f}`),I+'Moteur.cs',I+'Fenetre.cs',path.join(T,'Infos.cs')]);
const neuf=fs.readFileSync(path.join(T,'neuf.exe'));
const s=http.createServer((q,r)=>{const u=decodeURIComponent(q.url.slice(1));let b=u==='version.json'?Buffer.from(JSON.stringify(v)):u==='p.gepak'?paquet:u==='neuf.exe'?neuf:null;if(!b){r.writeHead(404);return r.end()}const m=/bytes=(\d+)-(\d+)/.exec(q.headers.range||'');if(m){b=b.subarray(+m[1],+m[2]+1);r.writeHead(206,{'Content-Length':b.length})}else r.writeHead(200,{'Content-Length':b.length});r.end(b)}).listen(0,'127.0.0.1');await new Promise(z=>s.on('listening',z));
const src=`http://127.0.0.1:${s.address().port}/version.json`;let n=0,f=0;const dit=(t,ok,x)=>{n++;if(!ok)f++;console.log(ok?'ok   ':'FAUTE',t,ok?'':x)};
const go=async(...a)=>{try{return(await X(exe,['--dcs',dcs,'--paquets',ici,'--source',src,...a])).stdout.trim()}catch(e){return'code '+e.code+' '+e.stdout}};
const la=c=>fs.existsSync(path.join(dcs,c)),I1='Missions/GLOBALEYE_ESSAI_ILS.miz',I2='Missions/GLOBALEYE_ESSAI_FROID.miz';let o;
const ouvert=/DCS\.exe/.test(execFileSync('tasklist',{encoding:'latin1'}));console.log('DCS ouvert :',ouvert);if(ouvert)process.exit(2);
o=await go('--installer');dit('installation par défaut : sans missions',la(M+'entry.lua')&&!la(I1)&&!la(I2),o);
o=await go('--installer');dit('relance : rien à refaire',/^0 fichier/.test(o),o);
o=await go('--installer','--missions');dit('case cochée : seulement les 2 missions',/^2 fichier/.test(o)&&la(I1),o);
o=await go('--etat');dit('le choix est retenu',/avec missions/.test(o),o);
v.version='0.9.1';o=await go('--installer');dit('mise à jour : missions gardées',la(I1)&&la(I2),o);
fs.writeFileSync(path.join(dcs,I2),'modifiée');o=await go('--installer','--sans-missions');dit('décochée : retirée si intacte, gardée si modifiée, celles du joueur intouchées',!la(I1)&&la(I2)&&la('Missions/A_MOI.miz'),o);
v.installeur={version:'1.2.0.0',sha256:'0'.repeat(64),taille:neuf.length,fichier:'neuf.exe'};o=await go('--outil');dit('nouvel installeur abîmé : refusé, rien ne change',/ECHEC/.test(o)&&fs.readFileSync(exe).equals(bon)&&fs.readdirSync(ici).length===1,o);
v.installeur.sha256=sha(neuf);v.format=2;o=await go('--outil');dit('format futur : demande un installeur plus récent',/plus récent/.test(o),o);v.format=1;
v.installeur.fichier='http://exemple.invalid/x.exe';o=await go('--outil');dit('adresse sans https : refusée',/Adresse refus/.test(o),o);v.installeur.fichier='neuf.exe';
o=await go('--etat');dit('nouvel installeur annoncé',/1\.1\.1\.0, nouveau 1\.2\.0\.0/.test(o),o);
o=await go('--outil');dit('se remplace lui-même',/remplace/.test(o)&&fs.readFileSync(exe).equals(neuf),o);
o=await go('--apres','999999','--etat');dit('relancé : nouvelle version, ancien effacé, plus rien à proposer',/1\.2\.0\.0 ;/.test(o)&&fs.readdirSync(ici).length===1,o);
o=await go('--retirer');dit('désinstallation propre',!la(M+'entry.lua')&&la('Missions/A_MOI.miz'),o);console.log(n+' essais, '+f+' faute(s)');s.close();
