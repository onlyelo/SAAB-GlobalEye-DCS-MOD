// Copie propre du dépôt avant passage en public : node outils/github/nettoyer_historique.mjs <dépôt source> <dossier neuf> [branche[:nouveau nom] ...]
// Le dépôt source est seulement lu. La copie n'a aucun lien (remote) vers GitHub : rien ne peut partir sans un geste de plus.
// Retire des fichiers de tout l'historique, ne garde que la dernière notice PDF, remplace les traces personnelles dans les textes et les messages.
import fs from 'node:fs'; import { spawn, execFileSync } from 'node:child_process'; import { once } from 'node:events';
const [source, sortie, ...b] = process.argv.slice(2);
if (!source || !sortie) throw new Error('usage : nettoyer_historique.mjs <dépôt source> <dossier neuf> [branche[:nouveau nom] ...]');
if (fs.existsSync(sortie)) throw new Error('le dossier existe déjà : ' + sortie);
const BRANCHES = (b.length ? b : ['propre-1.1:main']).map(x => { const [de, vers = de] = x.split(':'); return { de, vers } });

const RETIRER = [                                  // un dossier finit par /
	'docs/photos_ecartees/',                       // photo d'un tiers (F-16)
	'docs/EDM_Blender_Plugin_Manual.pdf',          // manuel d'Eagle Dynamics
	'docs/archives/',                              // vieux correctif, avec une adresse du réseau local
	'outils/github/nettoyer_historique.mjs',        // il cite ce qu'il cherche
	'docs/TEASER_SCENARIO.md', 'docs/LICENCE_A_CHOISIR.md',   // notes de travail
	'docs/notice/GlobalEye_notice_nouvelle.pdf',   // double périmé de la notice
];
const DERNIERE_SEULEMENT = ['docs/notice/GlobalEye_notice.pdf'];   // lourd : les anciennes versions partent, celle du bout de chaque branche reste
const REMPLACER = [                                // [à remplacer, par quoi, recherche équivalente pour git grep]
	[/C:(\\\\|\\|\/)Users\1lukem/gi, 'C:$1Users$1JOUEUR', 'Users.{1,2}lukem'],
	[/- \*\*Serveur SRS priv[^\n]*\n?/g, '', 'Serveur SRS pri[v]'],
	[/46\.225\.6\.183/g, '192.0.2.1', '46\\.225\\.6\\.183'],
	[/192\.168\.\d{1,3}\.\d{1,3}/g, '192.0.2.1', '192\\.168\\.[0-9]+\\.[0-9]+'],
];

const git = (d, ...a) => execFileSync('git', ['-C', d, '-c', 'core.quotepath=false', ...a], { encoding: 'utf8', maxBuffer: 1 << 28, stdio: ['ignore', 'pipe', 'ignore'] }).trim();
const gardes = new Set(); for (const { de } of BRANCHES) for (const f of DERNIERE_SEULEMENT) try { gardes.add(git(source, 'rev-parse', `refs/heads/${de}:${f}`)) } catch { }
const retire = c => RETIRER.some(r => r.endsWith('/') ? c.startsWith(r) : c === r), bilan = { textes: 0, retires: 0, commits: 0 };
const nettoyer = d => { if (d.includes(0) || d.subarray(0, 5).toString('latin1') === '%PDF-') return d; const t = d.toString('latin1'); let n = t; for (const [r, v] of REMPLACER) n = n.replace(r, v); return n === t ? d : (bilan.textes++, Buffer.from(n, 'latin1')) };

execFileSync('git', ['init', '-q', '-b', BRANCHES[0].vers, sortie]);
const ex = spawn('git', ['-C', source, '-c', 'core.quotepath=false', 'fast-export', '--show-original-ids', '--signed-tags=strip', '--reencode=no', ...BRANCHES.map(x => 'refs/heads/' + x.de)], { stdio: ['ignore', 'pipe', 'inherit'] });
const im = spawn('git', ['-C', sortie, 'fast-import', '--quiet', '--force'], { stdio: ['pipe', 'ignore', 'inherit'] });
const ecrire = async d => { if (!im.stdin.write(d)) await once(im.stdin, 'drain') };

// Lecture du flux de fast-export : des lignes, et des blocs « data <longueur> » recopiés à l'octet près
const flux = ex.stdout[Symbol.asyncIterator](); let m = [], total = 0;
const encore = async () => { const { value, done } = await flux.next(); if (done) return false; m.push(value); total += value.length; return true };
const uni = () => { if (m.length > 1) m = [Buffer.concat(m, total)]; return m[0] || Buffer.alloc(0) }, reste = t => { m = [t]; total = t.length };
const ligne = async () => { for (let vu = 0; ;) { const t = uni(), i = t.indexOf(10, vu); if (i >= 0) { reste(t.subarray(i + 1)); return t.subarray(0, i).toString('latin1') } vu = t.length; if (!await encore()) { reste(Buffer.alloc(0)); return t.length ? t.toString('latin1') : null } } };
const octets = async n => { while (total < n) if (!await encore()) throw new Error('flux coupé'); const t = uni(); reste(t.subarray(n)); return Buffer.from(t.subarray(0, n)) };
const lat = s => Buffer.from(s, 'latin1'), chemin = s => { const c = lat(s).toString('utf8'); return c.startsWith('"') ? JSON.parse(c) : c }, origine = new Map(); let marque, genre;
for (let l; (l = await ligne()) !== null;) {
	if (l === 'blob') genre = 'blob';
	else if (/^(commit|reset|tag) /.test(l)) { genre = l.split(' ')[0]; if (genre === 'commit') bilan.commits++; for (const { de, vers } of BRANCHES) if (l === `${genre} refs/heads/${de}`) { l = `${genre} refs/heads/${vers}`; break } }
	else if (l.startsWith('mark ')) marque = l.slice(5);
	else if (l.startsWith('original-oid ')) { if (genre === 'blob') origine.set(marque, l.slice(13)); continue }
	else if (l.startsWith('data ')) { const d = nettoyer(await octets(+l.slice(5))); await ecrire(lat(`data ${d.length}\n`)); await ecrire(d); continue }
	else if (l.startsWith('M ')) { const [, , ref, ...r] = l.split(' '), c = chemin(r.join(' ')); if (retire(c) || (DERNIERE_SEULEMENT.includes(c) && !gardes.has(origine.get(ref)))) { bilan.retires++; continue } }
	else if (l.startsWith('D ') && retire(chemin(l.slice(2)))) continue;
	await ecrire(lat(l + '\n'));
}
im.stdin.end(); if (im.exitCode === null) await once(im, 'close'); if (im.exitCode) throw new Error('fast-import : ' + im.exitCode);
git(sortie, 'reset', '--hard', '-q'); git(sortie, 'reflog', 'expire', '--expire=now', '--all'); git(sortie, 'gc', '--prune=now', '--quiet');

// Contrôle : plus rien à retirer dans aucun commit ni message, et au bout de chaque branche seulement les différences voulues
const fautes = git(sortie, 'log', '--all', '--format=', '--name-only').split('\n').filter(retire);
for (const [, , g] of REMPLACER) for (const c of git(sortie, 'rev-list', '--all').split('\n')) try { fautes.push(...git(sortie, 'grep', '-IlE', g, c).split('\n')) } catch { }
if (REMPLACER.some(([r]) => new RegExp(r.source, 'i').test(git(sortie, 'log', '--all', '--format=%B')))) fautes.push('message de commit');
console.log(`${bilan.commits} commits, ${bilan.retires} ajouts de fichiers retirés, ${bilan.textes} textes ou messages modifiés`);
for (const { de, vers } of BRANCHES) {
	const lire = (d, r) => new Map(git(d, 'ls-tree', '-r', 'refs/heads/' + r).split('\n').map(x => { const [a, f] = x.split('\t'); return [f, a.split(' ')[2]] })), A = lire(source, de), B = lire(sortie, vers);
	const liste = l => l.join(', ') || 'aucun', plus = [...B.keys()].filter(f => !A.has(f)); if (plus.length) fautes.push('en trop : ' + plus);
	console.log(`${de} -> ${vers} : ${git(source, 'rev-list', '--count', 'refs/heads/' + de)} -> ${git(sortie, 'rev-list', '--count', 'refs/heads/' + vers)} commits, ${A.size} -> ${B.size} fichiers\n  retirés : ${liste([...A.keys()].filter(f => !B.has(f)))}\n  modifiés : ${liste([...B].filter(([f, o]) => A.has(f) && A.get(f) !== o).map(x => x[0]))}`);
}
console.log('taille : ' + git(sortie, 'count-objects', '-vH').split('\n').find(x => x.startsWith('size-pack')).slice(11)); console.log(fautes.length ? 'ÉCHEC, il reste : ' + [...new Set(fautes)].join(', ') : 'Contrôle bon : plus rien à retirer.'); process.exitCode = fautes.length ? 1 : 0;
