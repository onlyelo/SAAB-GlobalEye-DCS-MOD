// Paquets de l'installeur : node outils/publier_version.mjs <version> [notes : une par argument] [--sortie <dossier>]
// N'envoie rien en ligne. Trois formes :
//   (rien)      à donner de la main à la main ou à essayer : export/installeur/<version>/, tout dans un dossier, installeur compris.
//   --serveur   pour un serveur web simple (adresse : installeur/adresse.txt) : export/serveur/<version>/, à envoyer dans l'ordre 1_paquets, puis 2_manifeste ; 3_github = l'exe.
//   --github    en réserve, fichiers joints des Releases de GitHub : export/installeur/<version>/, adresses entières dans version.json.
// En ligne, un fichier déjà publié au même endroit (même empreinte) n'est pas refait : version.json renvoie au paquet où il est déjà.
//   « --complet » ignore ce qui a déjà été publié.
//   « --publiee » (après l'envoi, avec --serveur ou --github) note les paquets de cette version comme disponibles pour les suivantes.
import fs from 'node:fs'; import path from 'node:path'; import zlib from 'node:zlib'; import os from 'node:os'; import { createHash } from 'node:crypto'; import { promisify } from 'node:util';
import { lister, passerelle, R } from './liste_mod.mjs';
const A = process.argv.slice(2), opt = o => { const i = A.indexOf(o); return i >= 0 && !!A.splice(i, 1) }, serveur = opt('--serveur'), github = opt('--github'), complet = opt('--complet') || !(serveur || github), publiee = opt('--publiee'), iS = A.indexOf('--sortie'), [, voulue] = iS >= 0 ? A.splice(iS, 2) : [];
const [version, ...notes] = A; if (!/^\d+(\.\d+){1,3}$/.test(version || '')) throw new Error('version attendue, par exemple 0.3.0');
if (A.some(a => a.startsWith('--')) || (serveur && github) || (publiee && !serveur && !github)) throw new Error('options : --serveur ou --github, --complet, --publiee, --sortie <dossier>');
const sortie = voulue || path.join(R, serveur ? 'export/serveur' : 'export/installeur', version), dPaquets = serveur ? path.join(sortie, '1_paquets') : sortie, dIndex = serveur ? path.join(sortie, '2_manifeste') : sortie, dExe = serveur ? path.join(sortie, '3_github') : sortie;
const REGISTRE = path.join(R, serveur ? 'export/serveur/publies.json' : 'export/installeur/publies.json'), DEPOT = 'https://github.com/onlyelo/SAAB-GlobalEye-DCS-MOD/releases/download', PLAFOND = 1.4e9;   // GitHub : 2 Go par fichier au plus
const registre = fs.existsSync(REGISTRE) ? JSON.parse(fs.readFileSync(REGISTRE, 'utf8')) : { paquets: {}, blocs: {} };
if (publiee) {
	const v = JSON.parse(fs.readFileSync(path.join(dIndex, 'version.json'), 'utf8')); if (serveur) registre.paquets = {}, registre.blocs = {};   // serveur : seuls les paquets de cette liste y restent
	Object.assign(registre.paquets, v.paquets);
	for (const f of v.fichiers) registre.blocs[f.sha256] = { paquet: f.paquet, debut: f.debut, stocke: f.stocke }; fs.mkdirSync(path.dirname(REGISTRE), { recursive: true }); fs.writeFileSync(REGISTRE, JSON.stringify(registre)); console.log('notée comme publiée :', version); process.exit(0);
}
if ((serveur || github) && registre.paquets[`GlobalEye_${version}_1.gepak`]) throw new Error(`la version ${version} est déjà publiée : prendre un nouveau numéro`);
const MOD = 'Mods/aircraft/GlobalEye_FR/', S = lister().map(([r, a]) => [MOD + r.replace(/\\/g, '/'), () => fs.readFileSync(a), fs.statSync(a).size]);
const un = (c, a) => S.push([c, () => fs.readFileSync(a), fs.statSync(a).size]);
for (const n of ['notice', 'tuto_arriere']) un(MOD + `Doc/GlobalEye_${n}.pdf`, path.join(R, `docs/notice/GlobalEye_${n}.pdf`));
if (/^EQUIPAGE_TOUJOURS_VISIBLE = true/m.test(fs.readFileSync(new URL('../mod/Cockpit/Scripts/Systems/corps.lua', import.meta.url), 'utf8'))) throw new Error('corps.lua : EQUIPAGE_TOUJOURS_VISIBLE est encore à true (vérification des personnages)');
const hook = Buffer.from(passerelle()); if (hook.includes('MESURE')) throw new Error('passerelle de mesure'); S.push(['Scripts/Hooks/GlobalEyePasserelle.lua', () => hook, hook.length]);
const mis = path.join(os.homedir(), 'Saved Games/DCS/Missions'); for (const n of ['CAPTEURS', 'FROID', 'ILS', 'PANNES', 'PISTE']) un(`Missions/GLOBALEYE_ESSAI_${n}.miz`, path.join(mis, `GLOBALEYE_ESSAI_${n}.miz`));
S.sort((a, b) => a[0] < b[0] ? -1 : 1); for (const d of [dPaquets, dIndex, dExe]) fs.mkdirSync(d, { recursive: true }); for (const f of fs.readdirSync(dPaquets)) if (f.endsWith('.gepak')) fs.rmSync(path.join(dPaquets, f));
const presser = promisify(zlib.deflateRaw), t0 = Date.now(), fichiers = [], paquets = {}; let nom, fd, ou = Infinity, num = 0, ecrit = 0, repris = 0;
const neuf = () => { if (fd) fs.closeSync(fd); nom = `GlobalEye_${version}_${++num}.gepak`; paquets[nom] = github ? `${DEPOT}/v${version}/${nom}` : nom; fd = fs.openSync(path.join(dPaquets, nom), 'w'); ou = 0 };
const vus = {}, FILE = 8;   // compression sur plusieurs cœurs, écriture dans l'ordre
for (let i = 0; i < S.length;) {
	const lot = []; let gros = 0; while (i < S.length && lot.length < FILE && (gros < 4e8 || !lot.length)) { gros += S[i][2]; lot.push(S[i++]) }
	const faits = await Promise.all(lot.map(async ([chemin, lire]) => { const b = lire(), sha256 = createHash('sha256').update(b).digest('hex'), la = !complet && registre.blocs[sha256]; return { chemin, taille: b.length, sha256, la, z: la || vus[sha256] ? null : await presser(b, { level: 6 }) } }));
	for (const f of faits) {
		const e = { chemin: f.chemin, taille: f.taille, sha256: f.sha256 }, d = f.la || vus[f.sha256];
		if (d) { Object.assign(e, d); if (f.la) { paquets[d.paquet] = registre.paquets[d.paquet]; repris++ } }
		else { if (ou + f.z.length > PLAFOND) neuf(); fs.writeSync(fd, f.z); vus[f.sha256] = { paquet: nom, debut: ou, stocke: f.z.length }; Object.assign(e, vus[f.sha256]); ou += f.z.length; ecrit += f.z.length }
		fichiers.push(e);
	}
}
if (fd) fs.closeSync(fd);
const exe = path.join(R, 'installeur/build/GlobalEye_Installeur.exe'); let installeur;
if (serveur && fs.existsSync(exe)) {   // l'installeur se met à jour lui-même : exe au nom de sa version, à côté des paquets
	const b = fs.readFileSync(exe), v = /AssemblyVersion\("([\d.]+)"\)/.exec(fs.readFileSync(path.join(R, 'installeur/Infos.cs'), 'utf8'))[1], fichier = `GlobalEye_Installeur_${v}.exe`;
	if (!b.includes(Buffer.from(v, 'utf16le'))) throw new Error("exe plus ancien que Infos.cs : node outils/fabriquer_installeur.mjs");
	installeur = { version: v, sha256: createHash('sha256').update(b).digest('hex'), taille: b.length, fichier }; fs.writeFileSync(path.join(dPaquets, fichier), b);
}
fs.writeFileSync(path.join(dIndex, 'version.json'), JSON.stringify({ format: 1, version, date: new Date().toLocaleDateString('sv'), notes, installeur, paquets, fichiers }));
if (fs.existsSync(exe)) fs.copyFileSync(exe, path.join(dExe, 'GlobalEye_Installeur.exe')); else console.log("ATTENTION : installeur pas encore fabriqué (outils/fabriquer_installeur.mjs)");
console.log(`${fichiers.length} fichiers, ${(fichiers.reduce((a, f) => a + f.taille, 0) / 1e9).toFixed(2)} Go -> ${num} paquet(s), ${(ecrit / 1e6).toFixed(0)} Mo ; ${repris} repris d'une version publiée ; ${((Date.now() - t0) / 1000).toFixed(0)} s -> ${sortie}`);
if (serveur) console.log(`À garder sur le serveur : ${Object.keys(paquets).sort().join(', ')}. Les autres .gepak n'y servent plus.\nOrdre d'envoi : 1_paquets, puis 2_manifeste/version.json en dernier. Ensuite : node outils/publier_version.mjs ${version} --serveur --publiee`);
