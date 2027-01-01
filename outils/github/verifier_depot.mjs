// Contrôle rapide de ce qui est suivi par git, avant un envoi : node outils/github/verifier_depot.mjs [dossier du dépôt]
// Fichiers interdits ou trop lourds, traces personnelles, clés, et syntaxe des scripts .mjs (et .lua si luac est là). Lit seulement.
import fs from 'node:fs'; import path from 'node:path'; import { execFileSync, spawnSync } from 'node:child_process';
const D = process.argv[2] || '.', fautes = [], F = execFileSync('git', ['-C', D, '-c', 'core.quotepath=false', 'ls-files', '-z'], { encoding: 'utf8' }).split('\0').filter(f => f && fs.existsSync(path.join(D, f)));
const INTERDITS = /\.(edm|dds|blend\d*|obj|fbx|glb|exe|dll|gepak|zip|7z|rar|patch|pfx|pem|key|env)$/i, PDF = ['docs/notice/GlobalEye_notice.pdf', 'docs/notice/GlobalEye_tuto_arriere.pdf'], LOURD = 15e6;
const TRACES = [
	['jeton ou clé', /ghp_[A-Za-z0-9]{30}|gho_[A-Za-z0-9]{30}|github_pat_[A-Za-z0-9_]{30}|sk-(ant-)?[A-Za-z0-9_-]{24}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}|-----BEGIN [A-Z ]*PRIVATE KEY|discord(app)?\.com\/api\/webhooks\/\d/],
	['chemin personnel', /Users[\\/]{1,2}lukem/i],
	['adresse du réseau local', /\b192\.168\.\d+\.\d+|\b10\.\d+\.\d+\.\d+\b/],
	['adresse mail', /\b[a-z0-9._-]+@(gmail|outlook|hotmail|live|yahoo|orange|free|sfr|laposte|proton|protonmail|icloud)\.[a-z]{2,3}\b/i],
];
const luac = ['luac5.1', 'luac'].find(c => spawnSync(c, ['-v']).status === 0); let lua = 0, js = 0;
for (const f of F) {
	const p = path.join(D, f), t = fs.statSync(p).size; if (INTERDITS.test(f) || (/\.pdf$/i.test(f) && !PDF.includes(f))) fautes.push('fichier interdit : ' + f); if (t > LOURD) fautes.push(`trop lourd (${(t / 1e6).toFixed(0)} Mo) : ${f}`);
	const b = fs.readFileSync(p); if (!b.includes(0) && f !== 'outils/github/nettoyer_historique.mjs' && f !== 'outils/github/verifier_depot.mjs') { const s = b.toString('utf8'); for (const [n, r] of TRACES) if (r.test(s)) fautes.push(`${n} : ${f}:${s.slice(0, s.search(r)).split('\n').length}`) }   // jamais le texte trouvé, seulement sa place
	if (f.endsWith('.mjs')) { js++; if (spawnSync(process.execPath, ['--check', p]).status) fautes.push('syntaxe : ' + f) }
	if (luac && f.endsWith('.lua')) { lua++; if (spawnSync(luac, ['-p', p]).status) fautes.push('syntaxe : ' + f) }
}
console.log(`${F.length} fichiers, ${js} scripts .mjs${luac ? `, ${lua} .lua` : ' (luac absent : .lua non contrôlés)'}\n` + (fautes.length ? fautes.map(x => '- ' + x).join('\n') : 'Rien à signaler.')); process.exitCode = fautes.length ? 1 : 0;
