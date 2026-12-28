// Audit des boutons du poste : node outils/essai/audit_boutons.mjs [dossier de travail] [relire | expression]     (environ 7 minutes, sans DCS)
// Pour chaque commande : deux avions identiques tournent ensemble (vrais scripts + vrai modèle de vol), on n'actionne la commande que sur l'un, on relève ce qui diffère.
// Écrit docs/BOUTONS.md. « relire » : refait le document à partir des derniers essais, sans les relancer ; une expression (^PA_ par exemple) : ne relance que ces commandes. Le travail se fait sur une copie : le dépôt peut changer pendant l'essai.
import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os'; import { execFile, execFileSync } from 'node:child_process'; import { fileURLToPath } from 'node:url';
const DEPOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'), D = path.resolve(process.argv[2] ?? path.join(os.tmpdir(), 'globaleye_boutons')), COPIE = path.join(D, 'copie'), RELIRE = process.argv[3] === 'relire', SEUL = !RELIRE && process.argv[3] ? new RegExp(process.argv[3]) : null;
const LUAE = 'G:/DCS World/bin/luae.exe', VC = 'C:\\Program Files (x86)\\Microsoft Visual Studio\\2019\\BuildTools\\VC\\Auxiliary\\Build\\vcvars64.bat';

// ---- certaines commandes n'agissent que dans une situation précise : on la prépare d'abord, pareil sur les deux avions (syntaxe : audit_boutons.lua)
const DESCENTE = 'PA_AP,PA_VS,VOLANT_G_TRIM=-1,@attendre=1.1,VOLANT_G_TRIM=0,PA_AT', GEN = 'GENERATEUR_1=0,GENERATEUR_2=0,GENERATEUR_3=0,GENERATEUR_4=0', APU = 'APU_MARCHE=0,APU_MARCHE=1,@attendre=1,APU_MARCHE=0,@attendre=60';
const CAP = Array(10).fill('PA_HDG=1').join(), LENT = Array(6).fill('PA_SPD=-1').join(), ARRET_G = 'MOTEUR_G_MARCHE=0,@attendre=40,MOTEUR_G_MARCHE=1';
const CONTEXTES = {
	PHARE_NEZ: ['sol', ''], AUTOBRAKE: ['roule', '@ordre2004=-1,@attendre=2,@ordre2004=1,@attendre=1'], NOSE_STEER: ['sol', 'FREIN_PARC=0,@ordre2003=0.6'], CVR_EFFACER: ['sol', '@attendre=62'],
	PA_HDG_APPUI: ['vol', 'PA_HDG=1,PA_HDG=1'], PA_BANK: ['vol', 'PA_AP,PA_HDG_SEL,' + CAP], PA_SPD_MAN: ['vol', 'PA_AP,PA_AT,PA_VNAV'], PA_VS_MOLETTE: ['vol', 'PA_AP,PA_VS'], PA_HDG_SEL: ['vol', 'PA_AP,' + CAP], PA_SPD: ['vol', 'PA_AP,PA_AT'], PA_HDG: ['vol', 'PA_AP,PA_HDG_SEL'],
	STAB_CANAL: ['vol', 'STAB_COUPURE_G=1,TRIM_STAB=1'], STAB_COUPURE_G: ['vol', 'STAB_COUPURE_D=1,TRIM_STAB=1'], STAB_COUPURE_D: ['vol', 'STAB_COUPURE_G=1,TRIM_STAB=1'], HYDRAULIQUE_SECOURS: ['vol', 'RAT=1,@attendre=4'],
	DEGIVRAGE_SOURCE: ['vol', '@poser_NUAGE=1,DEGIVRAGE_MODE=0,@attendre=60,DEGIVRAGE_MODE=0.2,DEGIVRAGE_AILES=1'], DEGIVRAGE_SONDES: ['vol', '@poser_NUAGE=1'], DEGIVRAGE_CAPOT_G: ['vol', '@poser_NUAGE=1'], DEGIVRAGE_CAPOT_D: ['vol', '@poser_NUAGE=1'],
	AIR_MOTEUR_G: ['vol', 'INTERCOMMUNICATION=0'], AIR_MOTEUR_D: ['vol', 'INTERCOMMUNICATION=0'], INTERCOMMUNICATION: ['vol', 'AIR_MOTEUR_G=0'], AIR_APU: ['sol', 'INTERCOMMUNICATION=0,AIR_MOTEUR_G=0,' + APU],
	BUS_LIAISON: ['vol', 'GENERATEUR_1=0'], BUS_SECOURS: ['sol', GEN], GENERATEUR_SECOURS: ['sol', GEN], GENERATEUR_APU: ['froid', 'BATT_MASTER=1,' + APU], DISJONCTEURS: ['vol', '@panne=gen_1'], PRESSURISATION_MANUEL: ['vol', 'PRESSURISATION_MODE=0.2'],
	FD_REVERSION_G: ['vol', 'PA_FD2'], FD_REVERSION_D: ['vol', 'PA_FD1'], VOLANT_G_SYNC: ['vol', 'PA_FD1,@ordre2001=0.15,@attendre=3'], VOLANT_D_SYNC: ['vol', 'PA_FD1,@ordre2001=0.15,@attendre=3'], BRT_PLUS: ['vol', 'BRT_MOINS,BRT_MOINS,BRT_MOINS'],
	EXTINCTEUR_BOUTEILLE: ['vol', '@panne=feu_g,EXTINCTEUR_MOTEUR_G=1'], EXTINCTEUR_APU: ['sol', APU], DEMARRAGE_G: ['sol', ARRET_G], DEMARRAGE_D: ['sol', ARRET_G.replaceAll('_G_', '_D_')], ALLUMAGE: ['sol', ARRET_G + ',@apres=DEMARRAGE_G'], VENTILATION_MOTEUR: ['sol', ARRET_G + ',@apres=DEMARRAGE_G'],
	GPWS_TERRAIN: ['bas', DESCENTE + ',@attendre=38'], ALARME_TRAIN_MUTE: ['bas', DESCENTE + ',@attendre=38'], GPWS_VOLETS: ['bas', DESCENTE + ',LEVIER_TRAIN=0,' + LENT + ',@attendre=44'], GPWS_PENTE: ['bas', DESCENTE + ',LEVIER_TRAIN=0,@poser_ILS_VU=1,@poser_ILS_GS=-1,@attendre=30'],
	SYSTEME_30: ['vol', 'SYSTEME_05'], SYSTEME_31: ['sol', 'PA_YD,GPWS_TERRAIN=1,ALLUMAGE=1,VENTILATION_MOTEUR=1,ELT=1,BALISE_SECOURS=1,STAB_COUPURE_G=1,NOSE_STEER=0,ISSUES_SECOURS=1,LARGAGE_CARB=1,DEGIVRAGE_SONDES=0,CALAGE_IRS_1=0,ESSUIE_GLACE_G=1,POMPE_CARB_G=0,LIAISON_DONNEES,RAT=1,@attendre=8'],
	SYSTEME_32: ['vol', 'BALISE_SECOURS=1'], ALARME_AMBRE_G: ['vol', 'BALISE_SECOURS=1'], ALARME_AMBRE_D: ['vol', 'BALISE_SECOURS=1'], ALARME_ROUGE_G: ['vol', '@panne=feu_g,@attendre=2'], ALARME_ROUGE_D: ['vol', '@panne=feu_g,@attendre=2'],
	CABINE_VOL: ['vol', '@apres=APPEL_CABINE'], SATCOM_VOL: ['vol', 'AUDIO_G_06,AUDIO_G_20,@apres=APPEL_CABINE'], OXYGENE_EQUIPAGE: ['vol', 'MASQUES=1'], OXYGENE_PASSAGERS: ['vol', 'MASQUES_LARGAGE=1'], REFROIDISSEMENT_MISSION: ['vol', '@monde_disa=30,@attendre=60'],
	RADIO_G_COM: ['vol', 'RADIO_G_NAV'], RADIO_D_COM2: ['vol', 'RADIO_D_NAV'], AUDIO_G_15: ['vol', 'AUDIO_G_16'], AUDIO_D_16: ['vol', 'AUDIO_D_15'], AUDIO_D_18: ['vol', 'AUDIO_D_15'],
	CURSEUR_G_RETOUR: ['vol', 'CURSEUR_G_MENU'], CURSEUR_D_RETOUR: ['vol', 'CURSEUR_G_MENU'],
};
for (const c of 'GD') {
	const autre = c === 'G' ? 'D' : 'G'; // écoutes : un même poste de radio sert aux deux côtés, il faut donc que l'autre côté n'écoute plus
	Object.assign(CONTEXTES, { [`AUDIO_${c}_01`]: ['vol', `AUDIO_${autre}_01,AUDIO_G_16,AUDIO_D_16`], [`AUDIO_${c}_02`]: ['vol', `AUDIO_${autre}_02,AUDIO_${autre}_04,AUDIO_G_15,AUDIO_D_15,AUDIO_${c}_04`], [`AUDIO_${c}_04`]: ['vol', `AUDIO_${autre}_02,AUDIO_${autre}_04,AUDIO_G_15,AUDIO_D_15,AUDIO_${c}_02`],
		[`CLAVIER_${c}_01`]: ['vol', 'SYSTEME_05'], [`CLAVIER_${c}_08`]: ['vol', 'CLAVIER_G_11,CLAVIER_G_03'], [`CLAVIER_${c}_09`]: ['vol', 'CLAVIER_G_11,CLAVIER_G_12'] });
}
for (const n of ['NAV', 'APPR', 'VS', 'FLC', 'VNAV', 'ALT_HOLD', 'ALT']) CONTEXTES['PA_' + n] = ['vol', 'PA_AP'];
for (let i = 1; i <= 5; i++) for (const [n, p] of [['RAD_CANAL_APPUI', 'RAD_CANAL=0.05'], ['RAD_DATA', 'RAD_NAV'], ['INT_L1', 'INT_L2'], ['CHRONO_RAZ', 'CHRONO'], ['AUD_VEILLE', 'AUD_EMISSION']]) CONTEXTES[`OP${i}_${n}`] = ['vol', `OP${i}_${p}`];
for (let i = 1; i <= 5; i++) for (const n of ['AIR', 'MER', 'ESM', 'OPTRO', 'LIAISON']) CONTEXTES[`OP${i}_PAGE_${n}`] = ['vol', `OP${i}_PAGE_${n === 'AIR' ? 'MER' : 'AIR'}`]; // chaque poste démarre sur une page différente : on part d'une autre

// ---- jugement : ce que l'essai ne peut pas dire tout seul. Le reste est REEL si l'essai a vu un effet, SANS EFFET sinon.
const MOBILIER = [[/_CACHE$/, 'Caches de sécurité : ils se soulèvent.'], [/^ACCOUDOIR_/, 'Accoudoirs.'], [/^PARE_SOLEIL_/, 'Pare-soleil.'], [/^TABLETTE_/, 'Tablettes des postes de mission.'], [/^FAUTEUIL_/, 'Fauteuils des postes de mission.'], [/^STORE_LATERAL_|^VITRE_LATERALE_/, 'Stores et poignées des vitres du poste.'], [/^COMPAS_TRAPPE$/, 'Trappe du compas de secours : elle montre le compas.'], [/^VISEUR_BRAS_/, 'Bras du viseur : relevé, l\'image s\'éteint.'], [/^PLANCHETTE_/, 'Planchettes de genou : montrées ou cachées.'], [/^CAFE_|^CIGARE_|^BOITE_CIGARES_/, 'Tasses et cigares : ils demandent un geste au personnage.']];
// effet réel que cet essai ne mesure pas, prouvé par un autre essai du dépôt
const PROUVE = [[/^CM_/, 'outils/essai_contre_mesures.lua'], [/^LAT_[GD]_[1-4]$/, 'page des écrans latéraux, PAGE_LAT_G et _D'], [/^GPWS_VOLETS$|^ALARME_TRAIN_MUTE$/, 'efm/src/alertes.h, coupe une voix ou une alarme']];
const INDICATEUR = [
	[/^AUDIO_[GD]_(03|0[5-9]|1[0-2])$/, 'Écoute de VHF 3, HF, SATCOM, interphone, NAV, DME, MKR, ADF : le voyant du bouton change, aucun son derrière.'],
	[/^AUDIO_[GD]_(17|19|20|21)$/, 'Émission sur VHF 3, HF, SATCOM, cabine : la sélection s\'affiche et coupe l\'émission sur COM 1 et COM 2, mais rien ne part.'],
	[/^AUDIO_[GD]_1[34]$|^LAT_[GD]_(MICRO_MASQUE|HAUT_PARLEUR)$/, 'Haut-parleur et micro du masque : mots SPKR et MASK à l\'écran.'],
	[/^RADIO_[GD]_ATC2?$|^TCAS$/, 'Transpondeur et TCAS : page, code et mode ; transmis aux autres joueurs par SRS (mod/SRS/autoload.lua), ATC2 : modes militaires.'],
	[/^APPEL_CABINE$/, 'Appel de la cabine : carillon et voyant ; personne ne répond.'],
	[/^RADAR_METEO_/, 'Radar météo : réglages affichés, aucune image de pluie.'],
	[/^SIGNE_|^ISSUES_SECOURS$/, 'Signaux passagers et issues de secours : ligne sur la liste d\'alertes.'],
	[/^MASQUES_LARGAGE$|^OXYGENE_PASSAGERS$/, 'Masques et oxygène des passagers : alerte et réserve affichées.'],
	[/^LAT_[GD]_INTERCOM$/, 'Interphone des pilotes : ALL (tout l\'avion) ou COCKPIT (pilotes seulement). Voix transmise par SRS.'],
	[/^ELT$|^BALISE_SECOURS$/, 'Balises de détresse : alerte à l\'écran, aucun signal dans DCS.'],
	[/^ENREGISTREUR$|^CVR_/, 'Enregistreurs : voyants, minutes et repères comptés ; rien n\'est enregistré.'],
	[/^PORTE_POSTE_/, 'Porte du poste : état affiché, la porte ne bouge pas.'],
	[/^ESSUIE_GLACE_/, 'Essuie-glaces : alerte à l\'écran, pas de balai animé.'],
	[/^SATCOM_VOL$/, 'Volume SATCOM : barre à l\'écran RADIOS ; DCS n\'a pas de SATCOM.'],
	[/^ESSAI_/, 'Boutons d\'essai : ils allument les voyants ou font parler la voix, c\'est leur rôle.'],
	[/^OP\d_AUD_ESSAI$/, 'Essai des voyants du poste de mission.'],
	[/^OP\d_AUD_(VHF[123]|UHF[12]|HF|L16|SATCOM|INT[12]|CABINE|PILOTE)$/, 'Choix des écoutes du poste de mission : seul le voyant du bouton change.'],
	[/^OP\d_AUD_(ECOUTE|EMISSION|VEILLE)$/, 'Mode audio du poste : texte et barre de niveau, pas de voix transmise.'],
	[/^OP\d_INT_L[1-4]$/, 'Interphone, à qui le poste parle : voix transmise par SRS.'],
	[/^OP\d_(RAD_VOL|RAD_SQL|INT_VOL|INT_MICRO|INT_SONNERIE|AUD_VOL|AUD_SQL|HAUT_VOL)$/, 'Volumes et silencieux du poste : barres à l\'écran, aucun son réglé.'],
	[/^OP\d_OXYGENE$/, 'Oxygène du poste de mission : texte à l\'écran.'],
];
const TITRES = JSON.parse(fs.readFileSync(path.join(DEPOT, 'cockpit/commandes.json'), 'utf8')).commandes.filter(c => /\(sans effet\)/.test(c.titre)), VOULUS = new Set(TITRES.map(c => c.nom));
const SANS_EFFET = [ // [nom, cause, correction] : les 22 du 25/12/2026 ont été réparées
	[{ test: n => /^SANS_EFFET_/.test(n) || VOULUS.has(n) }, 'Bouton du vrai avion dont le mod ne simule pas la fonction ; il bouge, et sa bulle dit « (sans effet) ».', 'Voulu.'],
];
const RESUME = { NAVIGATION: 'calage altimétrique, minima, instrument de secours, centrales, voix GPWS', ECRANS: 'pages, menus, curseurs, clavier FMS, écrans de secours', TRAIN: 'train, freins, freinage automatique, roulette de nez', ECLAIRAGE: 'lampes et rétroéclairage du poste', RADIO: 'COM 1 et COM 2 du jeu, NAV, appel de la mission',
	PILOTE_AUTO: 'pilote auto, automanette, directeurs de vol, consignes', ALARMES: 'acquittement des alarmes', MOTEURS: 'manettes, inverseurs, démarrage, APU', COMMANDES_VOL: 'volets, aérofreins, compensateurs, coupures, alternat', AIR: 'prélèvements d\'air, pressurisation, températures, masques', CABINE: 'compte rendu de vol imprimé', ELECTRIQUE: 'générateurs, batteries, barres, éolienne', HYDRAULIQUE: 'pompes et coupure',
	MISSION: 'radar, optronique, liaison 16, autoprotection', FEUX_EXT: 'feux et phares extérieurs', DEGIVRAGE: 'ailes, pare-brise, sondes', FEU: 'extincteurs', CARBURANT: 'pompes, transfert, vidange en vol', OPERATEURS: 'pages, pistes, choix radio, caméra, alerte, appel, lampes, alimentation' };

// ---- copie, compilation, essais
if (!RELIRE && !SEUL) {
	fs.mkdirSync(D, { recursive: true }); fs.rmSync(COPIE, { recursive: true, force: true });
	for (const d of ['mod/Cockpit/Scripts', 'mod/Cockpit/Shapes', 'mod/Shapes/GlobalEye_FR.edm', 'efm/src', 'efm/banc', 'outils/essai', 'outils/ecrans/lfs_faux.lua']) fs.cpSync(path.join(DEPOT, d), path.join(COPIE, d), { recursive: true });
	fs.writeFileSync(path.join(D, 'c.cmd'), `@echo off\r\ncall "${VC}" >nul\r\ncl /nologo /std:c++17 /O2 /EHsc /MT /utf-8 /fp:precise /LD /Fo:"${D}\\pont.obj" outils\\essai\\audit_boutons.cpp /Fe:"${D}\\pont_1.dll" && copy /y "${D}\\pont_1.dll" "${D}\\pont_2.dll"\r\n`);
	execFileSync('cmd', ['/c', path.join(D, 'c.cmd')], { cwd: COPIE, stdio: 'pipe' });
}
const lire = f => fs.readFileSync(path.join(COPIE, f)), COMMANDES = [...lire('mod/Cockpit/Scripts/commandes.lua').toString().matchAll(/nom = "([A-Z0-9_]+)", systeme = "(\w+)"/g)].map(m => [m[1], m[2]]);
const essai = (...a) => new Promise(r => execFile(LUAE, ['outils/essai/audit_boutons.lua', D, ...a], { cwd: COPIE, maxBuffer: 1e8, timeout: 120000 }, (e, so, se) => r(so + (e ? '\nERREUR\t' + (se || e.message).slice(0, 300) : ''))));
if (!RELIRE) {
	const J = [], out = SEUL ? JSON.parse(fs.readFileSync(path.join(D, 'essais.json'))) : {}; let i = 0;
	for (const [n, s] of COMMANDES) { if (SEUL) { if (!SEUL.test(n)) continue; delete out[n]; } for (const c of s === 'OPERATEURS' ? ['vol'] : ['vol', 'sol', 'froid']) J.push([n, c, '']); if (CONTEXTES[n]) J.push([n, ...CONTEXTES[n]]); }
	if (!SEUL) for (const c of ['vol', 'sol', 'froid']) J.push(['-', c, '']); // rien d'actionné : les deux avions doivent rester identiques
	const un = async () => { while (i < J.length) { const [n, c, p] = J[i++]; (out[n] ??= []).push([c, p, await essai(c, n, p)]); } };
	await Promise.all(Array.from({ length: Math.max(2, os.cpus().length - 2) }, un));
	fs.writeFileSync(path.join(D, 'essais.json'), JSON.stringify(out)); fs.writeFileSync(path.join(D, 'lecteurs.txt'), await essai('lecteurs'));
}
const ESSAIS = JSON.parse(fs.readFileSync(path.join(D, 'essais.json'))), L = fs.readFileSync(path.join(D, 'lecteurs.txt'), 'utf8').split(/\r?\n/).map(l => l.split('\t'));

// ---- modèles 3D : arguments animés (numéro, nombre de clés, première clé entre -1 et 1) et connecteurs cliquables
const args = b => { const s = new Set(); for (let i = 0; i < b.length - 16; i++) { if (b[i + 2] || b[i + 3] || b[i + 5] || b[i + 6] || b[i + 7] || b[i + 4] < 1 || b[i + 4] > 64 || b[i + 1] > 0x27) continue; const f = b.readDoubleLE(i + 8); if (f === 0 || (Math.abs(f) <= 1 && Math.abs(f) > 1e-6)) s.add(b.readUInt32LE(i)); } return s; };
const poste = lire('mod/Cockpit/Shapes/Cockpit_GlobalEye.edm'), ARGS = args(poste), DEHORS = args(lire('mod/Shapes/GlobalEye_FR.edm')), POINTS = new Set(poste.toString('latin1').match(/PTR_[A-Z0-9_]+/g));
const ecran = new Set(L.filter(l => l[0] === 'ECRAN').map(l => l[1])), JAUGES = L.filter(l => l[0] === 'JAUGE'), jauge = new Set(JAUGES.filter(l => ARGS.has(+l[2])).map(l => l[1])), CLICS = L.filter(l => l[0] === 'CLIC');

// ---- effets visibles d'une commande, en dehors de sa position et de son propre voyant
function effets(n) {
	const e = { modele: new Map(), jeu: new Set(), son: new Set(), ecran: new Map(), lampe: new Set(), interne: new Set(), erreur: '' };
	for (const [c, , t] of ESSAIS[n] ?? []) for (const l of t.split(/\r?\n/)) {
		const [p, ecart, , a, b] = l.split('\t');
		if (p === 'ERREUR' || p.startsWith('ERREUR')) e.erreur += `${c} : ${l.slice(0, 160)} `;
		else if (p === 'EVT') (/^(SON|MESSAGE)/.test(a ?? l.split('\t')[2]) ? e.son : e.jeu).add(l.split('\t')[2]);
		else if (b === undefined || new RegExp(`^(CDE|NB|LAMPE|VOY)_${n}$`).test(p) || (/^PHY_|^EXT_/.test(p) && +ecart < 1e-6)) continue;
		else if (/^PHY_|^EXT_/.test(p) || (/^DES_/.test(p) && DEHORS.has(+p.slice(4)))) e.modele.set(p, `${a} → ${b}`);
		else if (/^DCS_/.test(p)) e.jeu.add(p);
		else if (ecran.has(p)) e.ecran.set(p, `${a} → ${b}`);
		else if (jauge.has(p)) e.lampe.add(p);
		else if (!/^(CDE|NB)_/.test(p)) e.interne.add(p);
	}
	return e;
}
const RIEN = effets('-'); if (RIEN.modele.size + RIEN.ecran.size + RIEN.jeu.size) throw new Error('les deux avions divergent sans rien toucher : essai non valable');
const F = [], revoir = [];
for (const [n, s] of COMMANDES) {
	const e = effets(n), fort = e.modele.size + e.jeu.size + e.son.size, vu = fort + e.ecran.size + e.lampe.size, c = MOBILIER.find(x => x[0].test(n)), b = INDICATEUR.find(x => x[0].test(n)), d = SANS_EFFET.find(x => x[0].test(n));
	const f = { n, s, e, k: c ? 'C' : d ? 'D' : b ? 'B' : vu || PROUVE.some(x => x[0].test(n)) ? 'A' : 'D', r: c ?? b ?? d ?? null }; if (d) f.r = d; F.push(f);
	const utiles = [...e.ecran.keys()].filter(p => !/^CAS_/.test(p)).length;
	if (e.erreur) revoir.push(`${n} : ${e.erreur}`); if (c && vu) revoir.push(`${n} : mobilier, mais un effet est mesuré`); if (d && fort) revoir.push(`${n} : classé sans effet, mais ${[...e.modele.keys(), ...e.jeu, ...e.son].slice(0, 4)}`);
	if (b && (e.modele.size || e.jeu.size)) revoir.push(`${n} : indicateur, mais ${[...e.modele.keys(), ...e.jeu].slice(0, 5)}`); if (f.k === 'A' && !fort && !e.lampe.size && !utiles) revoir.push(`${n} : réel, mais seulement des lignes d'alerte`); if (f.k === 'D' && !d) revoir.push(`${n} : aucun effet mesuré, cause à écrire (interne : ${[...e.interne].slice(0, 4)})`);
}
// ---- souris et modèle
const clic = { sans: COMMANDES.filter(([n]) => !CLICS.some(l => l[2] === n)).map(x => x[0]), point: [...new Set(CLICS.filter(l => !POINTS.has(l[1])).map(l => l[1]))], arg: [...new Set(CLICS.filter(l => !ARGS.has(+l[3])).map(l => l[2]))], systeme: [...new Set(CLICS.filter(l => l[6] !== '1').map(l => l[2]))], lampe: JAUGES.filter(l => !ARGS.has(+l[2])).map(l => l[1]) };

// ---- document
const N = k => F.filter(f => f.k === k).length, SYS = [...new Set(F.map(f => f.s))], court = l => l.map(n => '`' + n + '`').join(', ');
const plier = l => { const g = new Map(); for (const n of l) { const m = n.match(/^OP\d_(.*)/), q = n.match(/^(AUDIO|CLAVIER|RADIO|LAT|VOLANT)_[GD]_(.*)/), k = m ? 'OP1 à 5_' + m[1] : q ? `${q[1]}_G/D_${q[2]}` : n; g.set(k, [...(g.get(k) ?? []), n]); } return [...g].map(([k, v]) => v.length > 1 ? k : v[0]); };
const groupes = (k, T) => SYS.flatMap(s => T.map(x => [s, x, F.filter(f => f.k === k && f.s === s && f.r === x).map(f => f.n)]).filter(x => x[2].length));
const T = [`# Boutons du poste : ce qu'ils font vraiment`, '', `Écrit par \`node outils/essai/audit_boutons.mjs\` le ${new Date().toLocaleDateString('fr-FR')}. Ne pas modifier à la main. ${COMMANDES.length} commandes essayées une par une, hors du jeu, dans toutes leurs positions.`, '',
	'- **A. Réel** : change le vol, l\'énergie, un capteur, une radio ou un ordre de DCS, l\'éclairage, une page ou une information utile.', '- **B. Indicateur** : ne change qu\'un texte, un voyant ou une alerte ; rien derrière.', '- **C. Mobilier** : bouge, et c\'est tout.', '- **D. Sans effet** : à réparer, sauf « Voulu ».', '',
	'## Totaux', '', '| Système | A | B | C | D | Total |', '|---|---:|---:|---:|---:|---:|', ...SYS.map(s => `| ${s} | ${['A', 'B', 'C', 'D'].map(k => F.filter(f => f.s === s && f.k === k).length || '').join(' | ')} | ${F.filter(f => f.s === s).length} |`), `| **Total** | **${N('A')}** | **${N('B')}** | **${N('C')}** | **${N('D')}** | **${F.length}** |`, '',
	'## D. Sans effet', '', '| Système | Commandes | Cause | Correction conseillée |', '|---|---|---|---|', ...groupes('D', SANS_EFFET).map(([s, x, l]) => `| ${s} | ${court(plier(l))} | ${x[1]} | ${x[2]} |`), ...F.filter(f => f.k === 'D' && !f.r).map(f => `| ${f.s} | \`${f.n}\` | Aucun effet mesuré. | À étudier. |`), '',
	'## Boutons « (sans effet) », tous', '', TITRES.length + ' boutons : ' + TITRES.map(c => c.titre.replace(' (sans effet)', '')).join(' ; ') + '.', '',
	'## B. Indicateurs', '', '| Système | Commandes | Ce qui se passe |', '|---|---|---|', ...groupes('B', INDICATEUR).map(([s, x, l]) => `| ${s} | ${court(plier(l))} | ${x[1]} |`), '',
	'## C. Mobilier', '', '| Système | Commandes | |', '|---|---|---|', ...groupes('C', MOBILIER).map(([s, x, l]) => `| ${s} | ${court(l)} | ${x[1]} |`), '',
	'## A. Réels, par système', '', '| Système | Nombre | Quoi | Vol ou énergie | Radio ou ordre DCS | Son ou message | Écran | Lampes |', '|---|---:|---|---:|---:|---:|---:|---:|', ...SYS.map(s => [s, F.filter(f => f.s === s && f.k === 'A')]).filter(x => x[1].length).map(([s, l]) => `| ${s} | ${l.length} | ${RESUME[s] ?? ''} | ${['modele', 'jeu', 'son', 'ecran', 'lampe'].map(k => l.filter(f => f.e[k].size || f.e[k].length).length || '').join(' | ')} |`), '', 'Les colonnes de droite comptent les commandes où cet effet a été mesuré ; une commande peut en avoir plusieurs.', '',
	'## Souris et modèle 3D', '', `- Commandes sans élément cliquable : ${clic.sans.length ? court(clic.sans) : 'aucune'}.`, `- Éléments sans point cliquable dans le modèle : ${clic.point.length ? court(clic.point) : 'aucun'}. Élément envoyé au mauvais système : ${clic.systeme.length ? court(clic.systeme) : 'aucun'}.`, `- Commandes qui marchent mais dont le bouton ne bouge pas (argument absent du modèle) : ${clic.arg.length ? court(plier(clic.arg)) : 'aucune'}.`, `- Voyants et lampes déclarés mais absents du modèle, donc jamais allumés : ${clic.lampe.length ? court(plier(clic.lampe)) : 'aucun'}.`, '',
	'## Ce que cet essai ne prouve pas', '', '- Il tourne hors de DCS : les fonctions du jeu (radios, sons, ordres) sont imitées. On sait que l\'ordre part, pas que DCS y répond.', '- Le rendu n\'est pas vu : une valeur lue par une page compte comme affichée ; un argument trouvé dans le modèle compte comme animé.', '- Les commandes conditionnelles sont essayées dans une situation préparée (tableau CONTEXTES de l\'outil), un seul joueur à bord. Le multijoueur n\'est pas couvert. Très rarement un essai isolé donne un faux écart sur les pistes radar : l\'outil le signale, relancer la commande suffit.', '- Le classement en B, C et les causes de D sont un jugement écrit dans l\'outil ; l\'outil signale les contradictions avec les mesures.', ''];
fs.writeFileSync(path.join(DEPOT, 'docs/BOUTONS.md'), T.join('\n'));
fs.writeFileSync(path.join(D, 'detail.txt'), F.map(f => `${f.k} ${f.n} | ${[...f.e.modele].slice(0, 5).map(x => x.join(' '))} | ${[...f.e.jeu].slice(0, 4)} | ${[...f.e.son].slice(0, 2)} | ${[...f.e.ecran].slice(0, 5).map(x => x.join(' '))} | ${[...f.e.lampe].slice(0, 4)} | interne ${[...f.e.interne].slice(0, 4)}`).join('\n'));
console.log(`${COMMANDES.length} commandes : A ${N('A')}, B ${N('B')}, C ${N('C')}, D ${N('D')}. Détail : ${path.join(D, 'detail.txt')}`); if (revoir.length) console.log('À revoir :\n' + revoir.join('\n'));
