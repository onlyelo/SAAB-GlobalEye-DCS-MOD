// Prépare le fond de carte : liste les feuilles aéronautiques de chaque théâtre DCS installé (nom et place, en mètres de la grille du jeu)
// et choisit l'échelle à montrer pour chaque portée. Aucune image n'est copiée : le mod affiche celles du jeu (get_terrain_related_data("name")).
// Usage : node outils/cartes/lister.mjs [dossier de DCS]  ->  mod/Cockpit/Scripts/cartes/<théâtre>.lua
import fs from 'node:fs';
import path from 'node:path';
const jeu = process.argv[2] ?? 'G:/DCS World';
const racine = path.join(jeu, 'Mods/terrains'), sortie = 'mod/Cockpit/Scripts/cartes';
const PORTEES = [5, 10, 20, 40, 80, 120, 160, 240, 320], PIXELS = 330, MAXI = 170, TOTAL = 1100; // portées des écrans (NM), pixels par portée, feuilles au plus par portée et par écran
const NOMS = {16: '1:250K', 32: '1:500K', 64: '1:1M', 128: '1:2M', 256: '1:5M'};
function lire(t) {
	const b = fs.readFileSync(path.join(racine, t, 'RasterCharts/rasterCharts.sup5')), s = b.toString('latin1'), vues = new Map();
	for (const m of s.matchAll(/([0-9]{2,3})m[ -~]{4,50}\.tif/gi)) {
		const k = s.lastIndexOf('NODEFINITIONS', m.index); // la place d'une feuille est écrite juste avant son nom
		if (k < 0) continue;
		const f = i => b.readFloatLE(k + 17 + i * 4); // après la matrice : boîte min x, y, z puis max x, y, z
		for (let i = 14; i < 24; i++) if (f(i + 1) === 0 && f(i + 4) === 0 && [0, 3, 2, 5].every(j => Math.abs(f(i + j)) < 5e6) && Math.abs((f(i + 3) - f(i)) / (m[1] * 1024) - 1) < 0.01 && Math.abs((f(i + 5) - f(i + 2)) / (m[1] * 1024) - 1) < 0.01) {
			vues.set(m[0], {nom: m[0], m: +m[1], x: Math.round((f(i) + f(i + 3)) / 2), z: Math.round((f(i + 2) + f(i + 5)) / 2), l: Math.round(f(i + 3) - f(i))});
			break;
		}
	}
	return [...vues.values()];
}
fs.mkdirSync(sortie, {recursive: true});
for (const t of fs.readdirSync(racine)) {
	if (!fs.existsSync(path.join(racine, t, 'RasterCharts/rasterCharts.sup5'))) continue;
	const T = lire(t);
	// région où l'on vole : celle des balises, plus une marge
	const balises = fs.readdirSync(path.join(racine, t)).find(f => /^beacons\.lua$/i.test(f));
	const P = [...fs.readFileSync(path.join(racine, t, balises), 'latin1').matchAll(/position\s*=\s*\{\s*(-?[\d.]+)\s*,\s*-?[\d.]+\s*,\s*(-?[\d.]+)/g)].map(m => [+m[1], +m[2]]);
	const X = P.map(p => p[0]), Z = P.map(p => p[1]), B = [Math.min(...X), Math.max(...X), Math.min(...Z), Math.max(...Z)];
	// une feuille sert si une balise ou un terrain est à moins de g mètres : on garde ainsi les abords de toute la région, sans les coins vides
	const pres = m => { const g = m >= 256 ? 400e3 : m >= 128 ? 150e3 : m >= 64 ? 90e3 : 25e3; return T.filter(f => f.m === m && P.some(p => Math.hypot(Math.max(0, Math.abs(f.x - p[0]) - f.l / 2), Math.max(0, Math.abs(f.z - p[1]) - f.l / 2)) < g)); };
	const jeux = {}, choix = [];
	let pose = 0;
	for (const p of PORTEES) {
		const mpp = p * 1852 / PIXELS; // mètres par pixel : la feuille la plus fine qui reste lisible, sinon la plus proche
		const possibles = [16, 32, 64, 128, 256].map(m => [m, pres(m).length]).filter(q => q[1] > 0 && q[1] <= (T.every(f => f.m === q[0]) ? TOTAL / 2 : MAXI) && mpp / q[0] < 16 && mpp / q[0] > 0.3);
		const m = (possibles.find(q => mpp / q[0] <= 1.8) ?? possibles.at(-1))?.[0];
		const garde = m && pose + pres(m).length <= TOTAL;
		choix.push(garde ? m : 0);
		if (garde) { jeux[m] ??= pres(m); pose += jeux[m].length; }
	}
	const total = choix.reduce((s, m) => s + (m ? jeux[m].length : 0), 0);
	console.log(t, 'région', B.map(v => Math.round(v / 1000)).join(' '), '|', PORTEES.map((p, i) => p + ' NM ' + (choix[i] ? NOMS[choix[i]] + ' (' + jeux[choix[i]].length + ')' : 'rien')).join(', '), '| pièces par écran', total);
	if (!total) continue;
	const L = ['-- Fichier généré par outils/cartes/lister.mjs : ne pas modifier à la main. Feuilles de carte fournies par DCS avec cette région (aucune image dans le mod).', '-- echelles[portée en NM] = mètres par point ; feuilles[mètres par point] = {côté en mètres, {nom, x nord, z est}, ...}', 'CARTES = {echelles = {' + PORTEES.map((p, i) => choix[i] ? `[${p}] = ${choix[i]}` : '').filter(Boolean).join(', ') + '}, noms = {' + Object.keys(jeux).map(m => `[${m}] = "${NOMS[m]}"`).join(', ') + '}, feuilles = {'];
	for (const [m, f] of Object.entries(jeux)) L.push(`\t[${m}] = {${f[0].l},`, ...f.map(q => `\t\t{"${q.nom}.dds", ${q.x}, ${q.z}},`), '\t},');
	fs.writeFileSync(path.join(sortie, t + '.lua'), L.join('\n') + '\n}}\n');
}
