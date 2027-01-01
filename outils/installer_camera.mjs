// Pose la version « vraie caméra » par-dessus le mod déjà installé dans DCS, et sait la retirer. DCS doit être fermé.
//   node outils/installer_camera.mjs voir      : liste ce qui changerait, sans rien écrire
//   node outils/installer_camera.mjs           : pose les fichiers Lua et DLL qui diffèrent (déjà posée : la retire d'abord)
//   node outils/installer_camera.mjs retirer   : remet exactement les fichiers d'avant
//   node outils/installer_camera.mjs retirer tout : même ceux qu'un autre programme a changés depuis
//   ajouter « quand-meme » pour poser sur un mod installé d'une autre version (déconseillé : modèle et DLL de vol ne suivraient pas)
// Un dossier en dernier argument remplace celui de DCS (essais). Modèles, textures et livrées ne sont jamais touchés. Copies gardées dans GlobalEye_FR/_avant_camera.
import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os'; import crypto from 'node:crypto'; import { execFileSync } from 'node:child_process'; import { fileURLToPath } from 'node:url';
const M = path.join(path.dirname(fileURLToPath(import.meta.url)), '../mod');
const mots = process.argv.slice(2), ordres = new Set(['voir', 'installer', 'retirer', 'tout', 'quand-meme']);
// Fichiers propres à la caméra. Si d'autres diffèrent, c'est que le mod installé n'est pas de la même version que cette copie de travail.
const CAMERA = /^(bin\/GlobalEyeCamera\.dll|Cockpit\/Scripts\/(camera_boule|reglages_camera_native|devices|device_init|Ecrans\/operateur|Ecrans\/TOILE_CAMERA\/\w+|Systems\/(boule|camera_toile|camera_native|operateurs|touches|ecran_clic|capteurs_tourelle))\.lua|Input\/commandes_globaleye\.lua)$/;
const autre = mots.filter(m => !ordres.has(m));
const arreter = t => { console.error(t); process.exit(1); };
if (autre.length > 1) arreter('Arguments non compris : ' + autre.join(' '));
const D = path.resolve(autre[0] ?? path.join(os.homedir(), 'Saved Games/DCS/Mods/aircraft/GlobalEye_FR'));
const G = path.join(D, '_avant_camera'), liste = path.join(G, 'liste.json');
if (!fs.existsSync(path.join(D, 'installe_par_le_projet.txt')) || !fs.existsSync(path.join(D, 'entry.lua'))) arreter('Pas un mod GlobalEye installé par ce projet : ' + D);

const empreinte = f => fs.existsSync(f) ? crypto.createHash('sha256').update(fs.readFileSync(f)).digest('hex') : null;
const texte = f => fs.readFileSync(f, 'latin1').replaceAll('\r\n', '\n');
const pareils = (a, b) => a.endsWith('.lua') ? texte(a) === texte(b) : empreinte(a) === empreinte(b); // les fins de ligne ne comptent pas
function dcs_ouvert() {
	let t; try { t = execFileSync('tasklist', ['/FO', 'CSV', '/NH'], { encoding: 'latin1' }); } catch { arreter('Impossible de savoir si DCS est ouvert : rien n\'est fait.'); }
	return /^"DCS(_server)?\.exe"/im.test(t);
}
function differents(r = '') {
	const l = [];
	for (const e of fs.readdirSync(path.join(M, r), { withFileTypes: true })) {
		const p = path.join(r, e.name);
		if (e.isDirectory()) { if (!/^(Shapes|Textures|Liveries)$/i.test(e.name)) l.push(...differents(p)); }
		else if (/\.(lua|dll)$/i.test(e.name) && !(fs.existsSync(path.join(D, p)) && pareils(path.join(M, p), path.join(D, p)))) l.push(p);
	}
	return l;
}
const etrangers = l => l.filter(p => !CAMERA.test(p.replaceAll('\\', '/')));
const AVERTIR = 'Le mod installé n\'est pas de la même version que cette copie : lancer d\'abord outils/installer_mod.mjs du dépôt principal, puis celui-ci. Fichiers en cause :\n  ';
const ecrire = l => fs.writeFileSync(liste, JSON.stringify(l, null, 1));
function retirer(tout) {
	if (!fs.existsSync(liste)) return console.log('Version caméra pas installée : rien à retirer.');
	const l = JSON.parse(fs.readFileSync(liste, 'utf8')), reste = [];
	for (const f of l.fichiers) {
		const ici = path.join(D, f.p), e = empreinte(ici);
		if (e !== f.avant && e !== f.pose && !tout) { reste.push(f); continue; } // changé depuis par autre chose
		if (f.avant === null) fs.rmSync(ici, { force: true });
		else if (e !== f.avant) { fs.mkdirSync(path.dirname(ici), { recursive: true }); fs.copyFileSync(path.join(G, f.p), ici); }
	}
	for (const d of [...l.dossiers].reverse()) { const p = path.join(D, d); if (fs.existsSync(p) && !fs.readdirSync(p).length) fs.rmdirSync(p); }
	console.log((l.fichiers.length - reste.length) + ' fichier(s) remis comme avant -> ' + D);
	if (!reste.length) return fs.rmSync(G, { recursive: true });
	ecrire({ ...l, fichiers: reste });
	arreter('Changés depuis la pose, laissés tels quels (« retirer tout » pour remettre les anciens) :\n  ' + reste.map(f => f.p).join('\n  '));
}
function installer() {
	if (fs.existsSync(liste)) { console.log('Déjà posée : retirée d\'abord.'); retirer(false); }
	const l = differents(), dossiers = [];
	if (!l.length) return console.log('Rien à poser : tout est déjà pareil.');
	const autres = etrangers(l);
	if (autres.length && !mots.includes('quand-meme')) arreter(AVERTIR + autres.join('\n  ') + '\nRien n\'a été posé.');
	if (!fs.existsSync(path.join(M, 'Cockpit/Scripts/Systems/camera_native.lua')) || !fs.existsSync(path.join(M, 'bin/GlobalEyeCamera.dll'))) console.log('Attention : camera_native.lua ou GlobalEyeCamera.dll manque, il n\'y aura pas d\'image.');
	for (const p of l) { const aFaire = []; for (let d = path.dirname(p); d !== '.' && !fs.existsSync(path.join(D, d)) && !dossiers.includes(d); d = path.dirname(d)) aFaire.unshift(d); dossiers.push(...aFaire); }
	// d'abord toutes les copies et leur liste, ensuite seulement les remplacements : une pose interrompue se retire aussi
	const fichiers = l.map(p => ({ p, avant: empreinte(path.join(D, p)), pose: empreinte(path.join(M, p)) }));
	fs.mkdirSync(G, { recursive: true });
	for (const f of fichiers) if (f.avant !== null) { const ici = path.join(D, f.p), la = path.join(G, f.p); fs.mkdirSync(path.dirname(la), { recursive: true }); fs.copyFileSync(ici, la); } // Windows garde la date du fichier copié
	ecrire({ dossiers, fichiers });
	for (const f of fichiers) { const ici = path.join(D, f.p); fs.mkdirSync(path.dirname(ici), { recursive: true }); fs.copyFileSync(path.join(M, f.p), ici); }
	console.log(fichiers.map(f => (f.avant === null ? '  nouveau   ' : '  remplacé  ') + f.p).join('\n') + '\n' + fichiers.length + ' fichier(s) posé(s) -> ' + D);
}
if (mots.includes('voir')) { const l = differents(); console.log(l.map(p => (fs.existsSync(path.join(D, p)) ? '  à remplacer  ' : '  nouveau      ') + p).join('\n') + '\n' + l.length + ' fichier(s) différent(s), rien n\'a été écrit.'); const a = etrangers(l); if (a.length) console.log(AVERTIR + a.join('\n  ')); }
else if (dcs_ouvert()) arreter('DCS est ouvert : le fermer d\'abord. Rien n\'a été fait.');
else if (mots.includes('retirer')) retirer(mots.includes('tout'));
else installer();
