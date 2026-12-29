// Petits systèmes du poste avant : centrales à inertie, données air, instrument de secours, oxygène, vitres, essuie-glaces,
// signaux cabine, enregistreurs, balises de détresse, radar météo (réglages) et liaison de données (état).
#pragma once
#include "avion.h"

enum { IRS_OFF, IRS_NAV, IRS_ATT };
const double IRS_T_ATT = 20, IRS_T_NAV = 120;     // secondes : assiette utilisable, puis cap et position (alignement rapide, avion arrêté)
struct Centrale { int mode = IRS_OFF; double t = 0, noir = 0; bool panne = false, att = false, cap = false; };
struct Poste {
	// centrales et données air : 1 à gauche, 2 à droite, 3 en secours (boutons de réversion)
	Centrale irs[3]; int src_irs[2] = {0, 1}, src_adc[2] = {0, 1}; double glace_sonde[3] = {}; bool adc_panne[3] = {}, adc[3] = {true, true, true};
	bool att_ok[2] = {true, true}, cap_ok[2] = {true, true}, air_ok[2] = {true, true};
	bool att() const { return att_ok[0] || att_ok[1]; } bool cap() const { return cap_ok[0] || cap_ok[1]; } bool air() const { return air_ok[0] || air_ok[1]; }
	// instrument de secours
	double isis_qnh = 1013.25, isis_t = 0, isis_cage = 0, isis_dt = 0, isis_dg = 0; bool isis_std = false, isis_pouces = false; int isis_lum = 8;
	// oxygène et hypoxie
	double oxy = 1, oxy_cabine = 1, hypoxie = 0, eveil = 1; bool protege = false, masques_cabine = false;
	// vitres, essuie-glaces, protection contre le givre
	double glace_pb[2] = {}, buee[2] = {}, essuie[2] = {}, essuye[2][8] = {}; bool chauffe_pb[2] = {}, degivre_ailes = false, degivre_capot[2] = {}, essuie_marche[2] = {}, essuie_vite = false;
	// air : température des sièges, fuite d'air chaud ; électricité : générateur et barre de secours
	double t_siege = 20, t_baie = 24; bool baie_coupee = false; bool fuite_air[2] = {}, essai_fuite = false, gen_secours = false, onduleur = false;
	// cabine
	bool ceinture = false, fumee = false, issues = false; double bat_issues = 1;
	bool enregistre = false, enreg_manuel = false, cvr_essai = false; double cvr_min = 0, t_essai = 0, t_efface = 0, efface_vu = 0, repere = 0; int reperes = 0;
	bool elt = false, impact = false, balise = false, porte_verrou = false; double porte = 0; int porte_but = 0; double appel = 0;
	// radar météo et liaison de données
	int wxr = 0, liaison = 0; double wxr_site = 0, wxr_gain = 0, t_liaison = 0; bool liaison_voulue = true;
};
inline Poste bord;

// ---------------------------------------------------------------- centrales à inertie et données air
inline void centrales(double dt) {
	Etat& e = A.e; int n[3] = {CRANS("CALAGE_IRS_1"), CRANS("CALAGE_IRS_2"), CRANS("CALAGE_IRS_3")}; bool jus = A.dc_sec || A.dc_bat;
	static bool jus_av = false; bool allume = jus && !jus_av && !A.fige; jus_av = jus;   // batterie sur ON : les centrales coupées partent seules en NAV (demande de Luke, plus de bouton)
	for (int i = 0; i < 3; i++) {
		Centrale& c = bord.irs[i];
		if (A.fige) { c.mode = A.depart ? IRS_NAV : IRS_OFF; c.t = A.depart ? IRS_T_NAV : 0; }
		else {
			if (allume && c.mode == IRS_OFF) c.mode = IRS_NAV;
			for (int k = 0; k < n[i]; k++) c.mode = c.mode == IRS_OFF ? IRS_NAV : c.mode == IRS_NAV ? IRS_ATT : IRS_OFF;  // OFF, NAV, ATT, OFF…
			c.noir = jus ? 0 : c.noir + dt;                                   // dix secondes de réserve interne
			if (c.mode == IRS_OFF || c.noir > 10) c.t = 0; else c.t += dt * (c.t > IRS_T_ATT && e.sol > 1 ? 0.5 : 1);  // en mouvement : deux fois plus long
			c.t = std::min(c.t, c.mode == IRS_ATT ? IRS_T_ATT : IRS_T_NAV);
		}
		c.att = !c.panne && c.mode != IRS_OFF && c.t >= IRS_T_ATT; c.cap = c.att && c.mode == IRS_NAV && c.t >= IRS_T_NAV;
	}
	// sondes : sans réchauffage, elles givrent dans les nuages froids ; la troisième, abritée, tient plus longtemps
	bool froid = !A.sol && LIRE("NUAGE") > 0.5 && e.temp < 275, chaud = OUI("DEGIVRAGE_SONDES") && jus; const double T[3] = {120, 150, 300};
	for (int i = 0; i < 3; i++) { bord.glace_sonde[i] = A.fige ? 0 : borner(bord.glace_sonde[i] + (froid && !chaud ? dt / T[i] : -dt / (chaud ? 20 : 90)), 0, 1); bord.adc[i] = A.fige || (!bord.adc_panne[i] && bord.glace_sonde[i] < 0.99 && jus); }
	bool ri = OUI("REV_IRS"), ra = OUI("REV_ADC");
	for (int i : {0, 1}) { bord.src_irs[i] = ri ? 2 : i; bord.src_adc[i] = ra ? 2 : i; bord.att_ok[i] = bord.irs[bord.src_irs[i]].att; bord.cap_ok[i] = bord.irs[bord.src_irs[i]].cap; bord.air_ok[i] = bord.adc[bord.src_adc[i]]; }
}

// ---------------------------------------------------------------- instrument de secours : ses propres gyroscopes, son propre calage, sur batterie
inline void secours(double dt) {
	Etat& e = A.e; bool jus = A.dc_sec || A.dc_bat; double mer = e.p / 100 / pow(1 - e.alt / 44330.77, 5.25588);
	int c = CRANS("SECOURS_REGLAGE"), lum = CRANS("BRT_PLUS") - CRANS("BRT_MOINS"); bool std = APPUI("SECOURS_REGLAGE_APPUI"), unite = APPUI("SECOURS_BARO"), cage = APPUI("SECOURS_CAGE");
	if (A.fige) { bord.isis_t = A.depart ? 30 : 0; bord.isis_qnh = round(mer); bord.isis_std = A.depart == 2 && e.alt > 5500; return; }
	if (c) { bord.isis_std = false; bord.isis_qnh = borner(bord.isis_qnh + c * (bord.isis_pouces ? 0.338639 : 1), 940, 1060); }
	if (std) bord.isis_std = !bord.isis_std;                                  // appui sur la molette : calage standard
	if (unite) bord.isis_pouces = !bord.isis_pouces;                          // BARO : hectopascals ou pouces de mercure
	bord.isis_lum = (int)borner(bord.isis_lum + lum, 1, 8);
	auto caler = [&] { bord.isis_dt = A.sol ? 0 : e.assiette; bord.isis_dg = A.sol ? 0 : e.gite; };
	double av = bord.isis_t; bord.isis_t = jus ? std::min(30.0, bord.isis_t + dt) : 0; if (av < 30 && bord.isis_t >= 30) caler();
	if (cage && bord.isis_t >= 30) bord.isis_cage = 10;                       // CAGE : dix secondes de calage ; l'assiette du moment devient le zéro
	if (bord.isis_cage > 0 && (bord.isis_cage -= dt) <= 0) { bord.isis_cage = 0; caler(); }
	bord.isis_dt = vers(bord.isis_dt, 0, 0.05 * dt); bord.isis_dg = vers(bord.isis_dg, 0, 0.05 * dt);   // calé de travers : il se redresse de 3° par minute
}

// ---------------------------------------------------------------- oxygène : temps de conscience utile selon l'altitude de la cabine
inline void oxygene(double dt) {
	bool f = A.fige, jus = A.dc_sec || A.dc_bat, eq = OUI("OXYGENE_EQUIPAGE"), porte = OUI("MASQUES");
	double ft = A.cab_alt * FT; static const double V[9][2] = {{10000, 0}, {15000, 1 / 1800.}, {18000, 1 / 1200.}, {22000, 1 / 420.}, {25000, 1 / 240.}, {30000, 1 / 75.}, {35000, 1 / 45.}, {40000, 1 / 18.}, {45000, 1 / 12.}};
	bord.protege = eq && porte && bord.oxy > 0.01;
	if (f) { bord.hypoxie = 0; bord.eveil = 1; return; }
	if (bord.protege) bord.oxy = std::max(0.0, bord.oxy - dt / 7200);        // deux heures de réserve, tout l'équipage branché
	bord.hypoxie = borner(bord.hypoxie + (bord.protege || ft < 10000 ? -dt / 25 : table(V, ft) * dt), 0, 1);
	bord.eveil = borner((1 - bord.hypoxie) / 0.5, 0, 1);                       // au-delà de la moitié, les gestes faiblissent, puis plus rien
	// masques de la cabine : seuls au-dessus de 14 000 pieds si l'oxygène passagers est armé, ou à la main
	if (!bord.masques_cabine && jus && (OUI("MASQUES_LARGAGE") || (OUI("OXYGENE_PASSAGERS") && ft > 14000))) bord.masques_cabine = true;
	if (bord.masques_cabine && OUI("OXYGENE_PASSAGERS")) bord.oxy_cabine = std::max(0.0, bord.oxy_cabine - dt / 1320);   // 22 minutes
}

// ---------------------------------------------------------------- pare-brise et essuie-glaces
inline void vitres(double dt) {
	Etat& e = A.e; bool nuage = LIRE("NUAGE") > 0.5, ch[2] = {OUI("DEGIVRAGE_PB_G") && (A.ac[0] || A.ac[2]), OUI("DEGIVRAGE_PB_D") && (A.ac[1] || A.ac[3])}; double cd[2] = {CDE("ESSUIE_GLACE_G"), CDE("ESSUIE_GLACE_D")}; static double ph[2] = {};
	bord.essuie_vite = false;
	for (int i : {0, 1}) {
		bord.chauffe_pb[i] = ch[i];
		if (A.fige) { bord.glace_pb[i] = bord.buee[i] = 0; continue; }
		bool gele = nuage && e.temp < 275 && e.temp > 245 && !A.sol;
		bord.glace_pb[i] = borner(bord.glace_pb[i] + (ch[i] ? -dt / 40 : gele ? dt / 200 : e.temp > 276 ? -dt / 60 : -dt / 600), 0, 1);
		bord.buee[i] = borner(bord.buee[i] + (ch[i] || e.temp > 283 ? -dt / 60 : e.temp < 258 && !A.sol ? dt / 400 : 0), 0, 1);
		// moteurs électriques : bloqués par le vent au-dessus de 250 nœuds ; les balais reviennent se ranger à l'arrêt
		double avant = bord.essuie[i];
		bool veut = cd[i] > -0.5 && (i ? A.dc[1] : A.dc_sec) && poste_pret, trop = e.cas * KT > 250, vite = cd[i] > 0.5; bord.essuie_marche[i] = veut && !trop; bord.essuie_vite |= veut && trop;
		// équipier : la marche vient du pilote, le mouvement est calculé ici ; il est ainsi le même au poste et dehors, et sans à-coups
		if (muet) { double m = param(i ? "S_ESSUIE_M_D" : "S_ESSUIE_M_G").lire(); bord.essuie_marche[i] = m > 0.5; vite = m > 1.5; }
		else param(i ? "S_ESSUIE_M_D" : "S_ESSUIE_M_G").ecrire(bord.essuie_marche[i] ? vite ? 2 : 1 : 0);
		if (bord.essuie_marche[i] || ph[i] > 0.01) { ph[i] += dt * (vite ? 1.1 : 0.65); if (ph[i] >= 1) ph[i] = bord.essuie_marche[i] ? ph[i] - 1 : 0; }
		bord.essuie[i] = 0.5 - 0.5 * cos(2 * PI * ph[i]);
		// chaque tranche reste sans gouttes un moment après le passage du balai, puis la pluie la recouvre
		for (int k = 0; k < 8; ++k) { double& r = bord.essuye[i][k]; r = std::max(0.0, r - dt); if (ph[i] > 0.01 && std::max(avant, bord.essuie[i]) >= k / 8.0 && std::min(avant, bord.essuie[i]) <= (k + 1) / 8.0) r = 1.15 + 0.05 * k; }
	}
}

// ---------------------------------------------------------------- cabine : signaux, enregistreurs, balises, porte du poste
inline void cabine(double dt) {
	Etat& e = A.e; bool dc = A.dc_sec, marche = A.m[0].tourne || A.m[1].tourne;
	double sc = CDE("SIGNE_CEINTURE"), sf = CDE("SIGNE_FUMEE"), si = CDE("ISSUES_SECOURS"); bool bas = A.jambe[1] > 0.02, haut = A.cab_alt > 3050;
	bord.ceinture = dc && (sc > 0.5 || (sc > -0.5 && (bas || A.cran > 0 || haut))); bord.fumee = dc && (sf > 0.5 || (sf > -0.5 && (bas || haut || bord.masques_cabine)));
	// issues de secours : armées, elles s'allument seules quand les barres continues tombent, dix minutes sur leur propre batterie
	bool veut = poste_pret && (si > 0.5 || (si > -0.5 && !A.dc[0] && !A.dc[1] && (marche || !A.sol))); bord.issues = veut && bord.bat_issues > 0;
	bord.bat_issues = borner(bord.bat_issues + (bord.issues && !A.dc[0] && !A.dc[1] ? -dt / 600 : A.dc[0] || A.dc[1] ? dt / 3600 : 0), 0, 1);
	// enregistreurs : seuls dès qu'un moteur tourne ; au sol moteurs coupés, le bouton les lance ; en marche, il pose un repère
	bool b = APPUI("ENREGISTREUR"); if (marche || !A.sol) { bord.enreg_manuel = false; if (b) { bord.reperes++; bord.repere = 2; } } else if (b) bord.enreg_manuel = !bord.enreg_manuel;
	bord.repere = std::max(0.0, bord.repere - dt); bord.enregistre = dc && (marche || !A.sol || bord.enreg_manuel); if (bord.enregistre) bord.cvr_min = std::min(120.0, bord.cvr_min + dt / 60);
	bord.t_essai = OUI("CVR_ESSAI") && dc ? bord.t_essai + dt : 0; bord.cvr_essai = bord.t_essai > 0.7;
	bord.t_efface = OUI("CVR_EFFACER") && dc && A.sol && OUI("FREIN_PARC") ? bord.t_efface + dt : 0; bord.efface_vu = std::max(0.0, bord.efface_vu - dt); if (bord.t_efface > 2 && bord.cvr_min > 0) { bord.cvr_min = 0; bord.efface_vu = 3; }
	// balises : sur leur propre batterie ; l'ELT part aussi toute seule sur un choc violent
	if (APPUI("ELT")) bord.impact = false; if (!A.fige && A.sol && e.nz > 5.5) bord.impact = true;
	bord.elt = OUI("ELT") || bord.impact; bord.balise = OUI("BALISE_SECOURS");
	// porte du poste : l'appel l'ouvre ou la referme, sauf si elle est verrouillée
	bord.porte_verrou = OUI("PORTE_POSTE_VERROU") && dc && bord.porte < 0.02; bord.appel = std::max(0.0, bord.appel - dt);
	if (APPUI("PORTE_POSTE_APPEL") && dc) { bord.appel = 3; if (!bord.porte_verrou) bord.porte_but = 1 - bord.porte_but; }
	bord.porte = vers(bord.porte, bord.porte_but, dt / 1.5);
}

// ---------------------------------------------------------------- radar météo (réglages seulement) et liaison de données (état seulement)
inline void capteurs(double dt) {
	double m = CDE("RADAR_METEO_MODE"); int q = !(A.ac[0] || A.ac[2]) || m < 0.05 ? 0 : (int)lround(m * 10);
	bord.wxr = q >= 3 && A.sol ? 5 : q;                                        // 1 attente, 2 essai, 3 pluie, 4 turbulence, 5 attente forcée au sol
	bord.wxr_site = CDE("RADAR_METEO_SITE") * 15; bord.wxr_gain = round((CDE("RADAR_METEO_GAIN") - 0.5) * 40); 
	if (APPUI("LIAISON_DONNEES")) bord.liaison_voulue = !bord.liaison_voulue;
	bool ok = bord.liaison_voulue && LIRE("MISSION_ALIM") > 0.5 && OUI("LIAISON_16"); bord.t_liaison = ok ? bord.t_liaison + dt : 0; bord.liaison = !ok ? 0 : bord.t_liaison < 15 ? 1 : 2;
}
inline void suivre_demarrage(double dt);
inline void poste(double dt) { centrales(dt); suivre_demarrage(dt); secours(dt); oxygene(dt); vitres(dt); cabine(dt); capteurs(dt); }

// ---------------------------------------------------------------- ce que les écrans et les voyants montrent
inline double reste_suivi = 0;
inline void suivre_demarrage(double dt) {
	bool oui = A.apu_marche && A.apu <= 95; for (auto& c : bord.irs) oui |= !c.panne && c.noir <= 10 && ((c.mode == IRS_NAV && !c.cap) || (c.mode == IRS_ATT && !c.att));
	reste_suivi = A.fige ? 0 : oui ? 5 : std::max(0.0, reste_suivi - dt);
}
inline bool suivi_demarrage() { return reste_suivi > 0; }
inline void sorties_poste() {
	Etat& e = A.e; Poste& b = bord; const char* C[2] = {"_G", "_D"}; static Param *pc[2][6], *pi[3], *pa[3], *pm[3];
	for (int i : {0, 1}) {
		if (!pc[i][0]) { const char* N[6] = {"S_ATT_OK", "S_CAP_OK", "S_ADC_OK", "S_SRC_IRS", "S_SRC_ADC", "S_PB_GLACE"}; for (int k = 0; k < 6; k++) pc[i][k] = &param(std::string(N[k]) + C[i]); }
		double v[6] = {(double)b.att_ok[i], (double)b.cap_ok[i], (double)b.air_ok[i], b.src_irs[i] + 1.0, b.src_adc[i] + 1.0, std::max(b.glace_pb[i], b.buee[i]) * 100}; for (int k = 0; k < 6; k++) pc[i][k]->ecrire(v[k]);
	}
	int s = OUI("REV_ECRAN_G") ? 0 : 1;                                        // côté du PFD reporté sur l'écran du bas
	ECRIRE("S_ATT_OK_B", b.att_ok[s]); ECRIRE("S_CAP_OK_B", b.cap_ok[s]); ECRIRE("S_ADC_OK_B", b.air_ok[s]); ECRIRE("S_SRC_IRS_B", b.src_irs[s] + 1); ECRIRE("S_SRC_ADC_B", b.src_adc[s] + 1); ECRIRE("S_CAP_OK", b.cap());
	for (int i = 0; i < 3; i++) { if (!pi[i]) { auto n = std::to_string(i + 1); pi[i] = &param("S_IRS" + n); pa[i] = &param("S_IRS_RESTE" + n); pm[i] = &param("S_IRS_MODE" + n); }
		Centrale& c = b.irs[i]; pi[i]->ecrire(c.panne ? 5 : c.mode == IRS_OFF || c.noir > 10 ? 0 : c.mode == IRS_ATT ? (c.att ? 3 : 1) : c.cap ? 4 : c.att ? 2 : 1); // 0 arrêt, 1 alignement, 2 assiette seule en attendant, 3 mode ATT, 4 NAV, 5 panne
		double assiette = std::max(0.0, IRS_T_ATT - c.t), cap = (IRS_T_NAV - std::max(c.t, IRS_T_ATT)) * (e.sol > 1 ? 2 : 1);   // en mouvement, le cap met deux fois plus longtemps
		bool vit = c.mode != IRS_OFF && c.noir <= 10 && !c.panne; pa[i]->ecrire(!vit ? 0 : ceil(c.mode == IRS_ATT ? assiette : assiette + cap));   // secondes avant la fin de l'alignement
		pm[i]->ecrire(c.noir > 10 ? 0 : c.mode); }                                   // 0 OFF, 1 NAV (voyant bleu), 2 ATT (voyant vert)
	// suivi du démarrage sur l'écran moteurs : montré tant que l'APU démarre ou qu'une centrale s'aligne, puis encore 5 s
	ECRIRE("S_SUIVI", suivi_demarrage()); ECRIRE("S_APU_RESTE", A.apu_marche ? ceil(std::max(0.0, 95 - A.apu) / APU_MONTEE) : 0);
	ECRIRE("S_APU_PHASE", A.apu_panne || A.apu_feu ? 4 : A.apu_marche ? (A.apu > 95 ? 2 : 1) : A.apu > 0.5 ? 3 : 0);   // 0 arrêt, 1 démarrage, 2 prêt, 3 s'arrête, 4 panne
	// instrument de secours
	double q = b.isis_std ? 1013.25 : b.isis_qnh, h = 44330.77 * (1 - pow(e.p / (q * 100), 0.190263)) * FT;
	ECRIRE("S_ISIS_PRET", b.isis_t >= 30 && b.isis_cage <= 0); ECRIRE("S_ISIS_RESTE", ceil(b.isis_cage > 0 ? b.isis_cage : 30 - b.isis_t)); ECRIRE("S_ISIS_TANG", (e.assiette - b.isis_dt) * RAD); ECRIRE("S_ISIS_ROULIS", (e.gite - b.isis_dg) * RAD);
	ECRIRE("S_ISIS_ALT", round(h / 10) * 10); ECRIRE("S_ISIS_ADC", b.adc[2]); ECRIRE("S_ISIS_STD", b.isis_std); ECRIRE("S_ISIS_POUCES", b.isis_pouces); ECRIRE("S_ISIS_QNH", b.isis_qnh); ECRIRE("S_ISIS_QNH_IN", b.isis_qnh / 33.8639); ECRIRE("S_ISIS_LUM", b.isis_lum);
	// oxygène, vitres, air, électricité
	ECRIRE("S_OXY", round(b.oxy * 185) * 10); ECRIRE("S_OXY_CABINE", b.oxy_cabine * 100); ECRIRE("S_OXY_PROTEGE", b.protege); ECRIRE("S_HYPOXIE", b.hypoxie); ECRIRE("S_MASQUES_CABINE", b.masques_cabine);
	ECRIRE("S_PB_CHAUD_G", b.chauffe_pb[0]); ECRIRE("S_PB_CHAUD_D", b.chauffe_pb[1]); ECRIRE("S_DEGIVRE_AILES", b.degivre_ailes); ECRIRE("S_DEGIVRE_CAPOT_G", b.degivre_capot[0]); ECRIRE("S_DEGIVRE_CAPOT_D", b.degivre_capot[1]);
	ECRIRE_ICI("S_ESSUIE_G", b.essuie[0]); ECRIRE_ICI("S_ESSUIE_D", b.essuie[1]); { bool m = muet; muet = false; for (int i : {0, 1}) for (int k = 0; k < 8; ++k) param(std::string("S_ESSUYE_") + "GD"[i] + char('0' + k)).ecrire(b.essuye[i][k] > 0); muet = m; } ECRIRE("S_TEMP_SIEGES", b.t_siege); ECRIRE("S_TEMP_BAIE", b.t_baie); ECRIRE("S_GEN_SECOURS", b.gen_secours); ECRIRE("S_ONDULEUR", b.onduleur);
	ECRIRE("S_SONDE1", b.glace_sonde[0] * 100); ECRIRE("S_SONDE2", b.glace_sonde[1] * 100); ECRIRE("S_SONDE3", b.glace_sonde[2] * 100);
	// cabine
	ECRIRE("S_CEINTURE", b.ceinture); ECRIRE("S_FUMEE", b.fumee); ECRIRE("S_ISSUES", b.issues); ECRIRE("S_ENREGISTRE", b.enregistre); ECRIRE("S_CVR_MIN", floor(b.cvr_min)); ECRIRE("S_REPERES", b.reperes);
	ECRIRE("VOY_ENREGISTREUR", b.repere > 0 ? fmod(b.repere, 0.5) > 0.25 : b.enregistre); ECRIRE("VOY_CVR_ESSAI", b.cvr_essai); ECRIRE("VOY_CVR_EFFACER", b.efface_vu > 0);
	ECRIRE("S_ELT", b.elt); ECRIRE("S_BALISE", b.balise); ECRIRE("S_PORTE_POSTE", b.porte); ECRIRE("S_PORTE_VERROU", b.porte_verrou); ECRIRE("S_PORTE_APPEL", b.appel > 0);
	ECRIRE("S_WXR_MODE", b.wxr); ECRIRE("S_WXR_SITE", round(b.wxr_site * 2) / 2); ECRIRE("S_WXR_GAIN", b.wxr_gain); ECRIRE("S_LIAISON", b.liaison);
	ECRIRE("S_VOL_MIN", A.sol ? 0 : floor(A.t_vol / 60));
}
