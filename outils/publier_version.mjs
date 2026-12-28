// Paquets de l'installeur : node outils/publier_version.mjs <version> [dossier de sortie] [notes : une par argument]
// Fait export/installeur/<version>/ : version.json, un ou plusieurs .gepak et GlobalEye_Installeur.exe. N'envoie rien en ligne.
// Un fichier déjà publié (même empreinte, export/installeur/publies.json) n'est pas refait : version.json renvoie au paquet de la version où il était.
//   « --complet » ignore ce qui a déjà été publié : à donner de la main à la main, tout est dans le dossier.
//   « --publiee » (après l'envoi en ligne) note les paquets de cette version comme disponibles pour les suivantes.
import fs from 'node:fs'; import path from 'node:path'; import zlib from 'node:zlib'; import os from 'node:os'; import { createHash } from 'node:crypto'; import { promisify } from 'node:util';
import { lister, passerelle, R } from './liste_mod.mjs';
const A = process.argv.slice(2), opt = o => { const i = A.indexOf(o); return i >= 0 && !!A.splice(i, 1) }, complet = opt('--complet'), publiee = opt('--publiee');
const [version, sortie = path.join(R, 'export/installeur', version), ...notes] = A; if (!/^\d+(\.\d+){1,3}$/.test(version || '')) throw new Error('version attendue, par exemple 0.3.0');
const REGISTRE = path.join(R, 'export/installeur/publies.json'), DEPOT = 'https://github.com/onlyelo/SAAB-GlobalEye-DCS-MOD/releases/download', PLAFOND = 1.4e9;   // GitHub : 2 Go par fichier au plus
const registre = fs.existsSync(REGISTRE) ? JSON.parse(fs.readFileSync(REGISTRE, 'utf8')) : { paquets: {}, blocs: {} };
if (publiee) {
	const v = JSON.parse(fs.readFileSync(path.join(sortie, 'version.json'), 'utf8')); Object.assign(registre.paquets, v.paquets);
	for (const f of v.fichiers) registre.blocs[f.sha256] = { paquet: f.paquet, debut: f.debut, stocke: f.stocke }; fs.writeFileSync(REGISTRE, JSON.stringify(registre)); console.log('notée comme publiée :', version); process.exit(0);
}
const MOD = 'Mods/aircraft/GlobalEye_FR/', S = lister().map(([r, a]) => [MOD + r.replace(/\\/g, '/'), () => fs.readFileSync(a), fs.statSync(a).size]);
const un = (c, a) => S.push([c, () => fs.readFileSync(a), fs.statSync(a).size]);
un(MOD + 'Doc/GlobalEye_notice.pdf', path.join(R, 'docs/notice/GlobalEye_notice.pdf'));
const hook = Buffer.from(passerelle()); if (hook.includes('MESURE')) throw new Error('passerelle de mesure'); S.push(['Scripts/Hooks/GlobalEyePasserelle.lua', () => hook, hook.length]);
const mis = path.join(os.homedir(), 'Saved Games/DCS/Missions'); for (const n of ['CAPTEURS', 'FROID', 'ILS', 'PANNES', 'PISTE']) un(`Missions/GLOBALEYE_ESSAI_${n}.miz`, path.join(mis, `GLOBALEYE_ESSAI_${n}.miz`));
S.sort((a, b) => a[0] < b[0] ? -1 : 1); fs.mkdirSync(sortie, { recursive: true }); for (const f of fs.readdirSync(sortie)) if (f.endsWith('.gepak')) fs.rmSync(path.join(sortie, f));
const presser = promisify(zlib.deflateRaw), t0 = Date.now(), fichiers = [], paquets = {}; let nom, fd, ou = Infinity, num = 0, ecrit = 0, repris = 0;
const neuf = () => { if (fd) fs.closeSync(fd); nom = `GlobalEye_${version}_${++num}.gepak`; paquets[nom] = `${DEPOT}/v${version}/${nom}`; fd = fs.openSync(path.join(sortie, nom), 'w'); ou = 0 };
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
fs.writeFileSync(path.join(sortie, 'version.json'), JSON.stringify({ format: 1, version, date: new Date().toLocaleDateString('sv'), notes, paquets, fichiers }));
const exe = path.join(R, 'installeur/build/GlobalEye_Installeur.exe'); if (fs.existsSync(exe)) fs.copyFileSync(exe, path.join(sortie, 'GlobalEye_Installeur.exe')); else console.log("ATTENTION : installeur pas encore fabriqué (outils/fabriquer_installeur.mjs)");
console.log(`${fichiers.length} fichiers, ${(fichiers.reduce((a, f) => a + f.taille, 0) / 1e9).toFixed(2)} Go -> ${num} paquet(s), ${(ecrit / 1e6).toFixed(0)} Mo ; ${repris} repris d'une version publiée ; ${((Date.now() - t0) / 1000).toFixed(0)} s -> ${sortie}`);
