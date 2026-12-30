// Messages d'équipage, alarmes générales et avertissements sonores. Textes affichés en anglais, comme sur les vrais écrans.
#pragma once
#include "pilote.h"

enum { STATUT = 1, AVIS = 2, AMBRE = 3, ROUGE = 4 };
struct Alerte { const char* texte; int niveau; bool (*vrai)(); double delai; double t = 0; bool on = false; double depuis = 0; bool vue = false; };
inline bool m_marche() { return A.m[0].tourne || A.m[1].tourne; }
inline bool en_haut() { return !A.sol && A.e.hsol > 120; }
inline bool gaz_decollage() { return A.sol && (A.levier[0] > 0.55 || A.levier[1] > 0.55) && A.e.sol < 45; }
inline double vmo() { double p = A.e.p, qc = p * (pow(1 + 0.2 * 0.85 * 0.85, 3.5) - 1), mmo = 340.294 * sqrt(5 * (pow(qc / 101325 + 1, 2 / 7.0) - 1)) * KT, v = std::min(340.0, mmo); if (A.volets > 1) v = std::min(v, A.volets > 17 ? 185.0 : A.volets > 7 ? 210.0 : 225.0); if (A.jambe[1] > 0.02) v = std::min(v, 250.0); return v; }

inline std::vector<Alerte>& alertes_liste() {
	static std::vector<Alerte> l = {
		{"L ENGINE FIRE", ROUGE, [] { return A.m[0].feu; }, 0}, {"R ENGINE FIRE", ROUGE, [] { return A.m[1].feu; }, 0}, {"APU FIRE", ROUGE, [] { return A.apu_feu; }, 0},
		{"CABIN ALTITUDE", ROUGE, [] { return A.cab_alt > 3050 && A.e.alt > 3200; }, 1},
		{"DUAL ENGINE FAIL", ROUGE, [] { return !A.sol && !A.m[0].tourne && !A.m[1].tourne; }, 1},
		{"HYD 1-2-3 LO PRESS", ROUGE, [] { return A.hyd[0] < 90 && A.hyd[1] < 90 && A.hyd[2] < 90 && (!A.sol || m_marche()); }, 3},
		{"L ENG OIL PRESS", ROUGE, [] { return A.m[0].tourne && A.m[0].n2 > 50 && A.m[0].huile_p < 25; }, 4}, {"R ENG OIL PRESS", ROUGE, [] { return A.m[1].tourne && A.m[1].n2 > 50 && A.m[1].huile_p < 25; }, 4},
		{"BATTERY ONLY", ROUGE, [] { return !A.sol && A.dc_bat && !A.dc[0] && !A.dc[1] && (!A.ac_sec || bord.onduleur); }, 2},
		{"DON OXY MASKS", ROUGE, [] { return !bord.protege && bord.hypoxie > 0.06; }, 0},
		{"CONFIG FLAPS", ROUGE, [] { return gaz_decollage() && (A.volets < 5 || A.volets > 17); }, 0.3}, {"CONFIG STAB TRIM", ROUGE, [] { return gaz_decollage() && (A.stab < 0.5 || A.stab > 6.5); }, 0.3},
		{"CONFIG SPOILERS", ROUGE, [] { return gaz_decollage() && LIRE("CDE_LEVIER_SPOILERS") > 0.05; }, 0.3}, {"PARKING BRAKE ON", ROUGE, [] { return gaz_decollage() && LIRE("CDE_FREIN_PARC") > 0.5; }, 0.3},
		{"GEAR DISAGREE", ROUGE, [] { double v = LIRE("CDE_LEVIER_TRAIN") > 0.5 ? 0 : 1; return !A.sol && (fabs(A.jambe[0] - v) > 0.02 || fabs(A.jambe[1] - v) > 0.02 || fabs(A.jambe[2] - v) > 0.02); }, 25},
		{"L ENG FAIL", AMBRE, [] { return !A.m[0].tourne && A.m[1].tourne && !A.sol; }, 1}, {"R ENG FAIL", AMBRE, [] { return !A.m[1].tourne && A.m[0].tourne && !A.sol; }, 1},
		{"L ENG VIB", AMBRE, [] { return A.m[0].vib > 1.4; }, 3}, {"R ENG VIB", AMBRE, [] { return A.m[1].vib > 1.4; }, 3},
		{"L COWL ICE", AMBRE, [] { return A.m[0].glace > 0.25; }, 2}, {"R COWL ICE", AMBRE, [] { return A.m[1].glace > 0.25; }, 2},
		{"HYD 1 LO PRESS", AMBRE, [] { return A.hyd[0] < 90 && m_marche() && !(A.hyd[1] < 90 && A.hyd[2] < 90); }, 5}, {"HYD 2 LO PRESS", AMBRE, [] { return A.hyd[1] < 90 && m_marche() && !(A.hyd[0] < 90 && A.hyd[2] < 90); }, 5},
		{"HYD 3 LO PRESS", AMBRE, [] { return A.hyd[2] < 90 && m_marche() && !(A.hyd[1] < 90 && A.hyd[0] < 90); }, 5}, {"HYD LO QTY", AMBRE, [] { return A.hyd_q[0] < 0.35 || A.hyd_q[1] < 0.35 || A.hyd_q[2] < 0.35; }, 2},
		{"GEN 1 OFF", AMBRE, [] { return A.m[0].n2 > 55 && !A.gen[0]; }, 8}, {"GEN 2 OFF", AMBRE, [] { return A.m[0].n2 > 55 && !A.gen[1]; }, 8}, {"GEN 3 OFF", AMBRE, [] { return A.m[1].n2 > 55 && !A.gen[2]; }, 8}, {"GEN 4 OFF", AMBRE, [] { return A.m[1].n2 > 55 && !A.gen[3]; }, 8},
		{"BATT LO CHARGE", AMBRE, [] { return A.dc_sec && std::max(A.bat[0], A.bat[1]) < 0.3; }, 3}, {"BATT MASTER OFF", AMBRE, [] { return m_marche() && LIRE("CDE_BATTERIE_AV") < 0.5 && LIRE("CDE_BATTERIE_AR") < 0.5; }, 5},
		{"L FUEL LO PRESS", AMBRE, [] { return A.m[0].n2 > 20 && LIRE("CDE_MOTEUR_G_MARCHE") > 0.5 && A.bp[0] < 0.5; }, 1}, {"R FUEL LO PRESS", AMBRE, [] { return A.m[1].n2 > 20 && LIRE("CDE_MOTEUR_D_MARCHE") > 0.5 && A.bp[1] < 0.5; }, 1},
		{"FUEL LO QTY", AMBRE, [] { return total_carb() < 1500; }, 3}, {"FUEL IMBALANCE", AMBRE, [] { return fabs(A.carb[0] - A.carb[1]) > 450; }, 4},
		{"L FUEL PUMP OFF", AMBRE, [] { return A.m[0].tourne && !A.pompe_c[0]; }, 3}, {"R FUEL PUMP OFF", AMBRE, [] { return A.m[1].tourne && !A.pompe_c[1]; }, 3},
		{"L PACK OFF", AMBRE, [] { return en_haut() && !A.pack[0]; }, 6}, {"R PACK OFF", AMBRE, [] { return en_haut() && !A.pack[1]; }, 6}, {"CABIN DIFF PRESS", AMBRE, [] { return A.cab_dp > 10.6 || A.cab_dp < -0.6; }, 2},
		{"FLAP OVERSPEED", AMBRE, [] { return !A.sol && A.volets > 1 && A.e.cas * KT > vmo() + 2; }, 0.5}, {"GEAR OVERSPEED", AMBRE, [] { return !A.sol && A.volets <= 1 && A.jambe[0] + A.jambe[1] + A.jambe[2] > 0.05 && A.e.cas * KT > vmo() + 2; }, 0.5}, {"FLAPS FAIL", AMBRE, [] { return fabs(A.volets - CRANS_VOLETS[A.cran]) > 1; }, 30}, {"STAB TRIM FAIL", AMBRE, [] { return !stab_libre(); }, 0.5},
		{"BRAKES OVHT", AMBRE, [] { return A.frein_t[0] > 420 || A.frein_t[1] > 420; }, 1}, {"SPOILERS EXTENDED", AMBRE, [] { return !A.sol && LIRE("CDE_LEVIER_SPOILERS") > 0.05 && ((A.e.hsol > 0 && A.e.hsol < 245) || A.levier[0] > 0.25 || A.levier[1] > 0.25); }, 3},
		{"YAW DAMPER OFF", AMBRE, [] { return en_haut() && A.yd < 0.5; }, 3}, {"LO SPEED ADD THRUST", AMBRE, [] { double p = LIRE("S_PROT"); return p > 1.5 && p < 3.5; }, 0}, {"HI SPD USE SPOILERS", AMBRE, [] { return P.at && !P.to() && !A.sol && A.e.hsol > 250 && A.levier[0] < 0.05 && A.levier[1] < 0.05 && A.e.cas * KT > consigne_cas() + 12 && P.vdot > -0.25 && LIRE("CDE_LEVIER_SPOILERS") < 0.05; }, 5}, {"CLIMB ADD THRUST", AVIS, [] { return LIRE("S_PROT") == 1; }, 2}, {"AP DISCONNECT", AMBRE, [] { return A.e.t - P.coupure_t < 6 && P.coupure_t > 0; }, 0},
		{"CONFIG PITOT COVER", ROUGE, [] { return gaz_decollage() && A.protege[SOL_SONDES]; }, 0.3}, {"CONFIG CHOCKS", ROUGE, [] { return gaz_decollage() && A.protege[SOL_CALES]; }, 0.3},   // l'équipe au sol a laissé ses protections (sol.h)
		{"PITOT COVERS ON", AMBRE, [] { return A.protege[SOL_SONDES] && m_marche() && !gaz_decollage(); }, 2}, {"ENG COVERS ON", AMBRE, [] { return A.protege[SOL_MOTEURS] && A.refus_cache > 0; }, 0},
		{"PITOT COVERS ON", AVIS, [] { return A.protege[SOL_SONDES] && !m_marche(); }, 2}, {"ENG COVERS ON", AVIS, [] { return A.protege[SOL_MOTEURS] && A.refus_cache <= 0; }, 2}, {"CHOCKS IN", STATUT, [] { return A.protege[SOL_CALES] && !gaz_decollage(); }, 2},
		{"PITOT HEAT OFF", AMBRE, [] { return m_marche() && LIRE("CDE_DEGIVRAGE_SONDES") < 0.5; }, 6}, {"DOOR OPEN", AMBRE, [] { return LIRE("PORTE_OUVERTE") > 0.5 && m_marche(); }, 2},
		{"WING ICE", AMBRE, [] { return LIRE("GIVRE_AILE") > 0.25; }, 2}, {"RAT DEPLOYED", AMBRE, [] { return A.rat > 0.05; }, 0},
		{"MISSION OVHT", AMBRE, [] { return bord.baie_coupee || bord.t_baie > 50; }, 1}, {"MISSION COOL OFF", AVIS, [] { return LIRE("MISSION_ALIM") > 0.5 && LIRE("CDE_REFROIDISSEMENT_MISSION") < 0.5; }, 4},
		{"MISSION PWR SHED", AVIS, [] { return m_marche() && LIRE("CDE_SERVITUDE_MISSION") > 0.5 && LIRE("MISSION_ALIM") < 0.5; }, 4}, {"FUEL JETTISON ON", AVIS, [] { return LIRE("CDE_LARGAGE_CARB") > 0.5; }, 0}, {"FUEL XFER ON", AVIS, [] { double v = LIRE("CDE_TRANSFERT_CARB"); return v < 0.05 || v > 0.15; }, 1},
		{"HYD PUMPS NOT AUTO", AVIS, [] { return m_marche() && (LIRE("CDE_POMPE_HYD_1B") < 0.05 || LIRE("CDE_POMPE_HYD_2B") < 0.05 || LIRE("CDE_POMPE_HYD_3A") < 0.05 || LIRE("CDE_POMPE_HYD_3B") < 0.05); }, 5},
		{"NOSE STEER OFF", AVIS, [] { return A.sol && m_marche() && LIRE("CDE_NOSE_STEER") < 0.05; }, 3}, {"GPWS TERR INHIB", AVIS, [] { return LIRE("CDE_GPWS_TERRAIN") > 0.5; }, 0},
		{"APU ON", STATUT, [] { return A.apu > 95; }, 0}, {"APU START", STATUT, [] { return A.apu_marche && A.apu <= 95; }, 0}, {"PARK BRAKE SET", STATUT, [] { return LIRE("CDE_FREIN_PARC") > 0.5 && !gaz_decollage(); }, 0},
		{"EXT POWER ON", STATUT, [] { return A.ext; }, 0}, {"L ENG START", STATUT, [] { return A.m[0].demarreur; }, 0}, {"R ENG START", STATUT, [] { return A.m[1].demarreur; }, 0},
		{"GND SPOILERS OUT", STATUT, [] { return A.sol_spo > 0.5; }, 0}, {"AUTOBRAKE ON", STATUT, [] { return A.autofrein; }, 0}, {"SEAT BELTS ON", STATUT, [] { return bord.ceinture; }, 0}, {"NO SMOKING ON", STATUT, [] { return bord.fumee; }, 0},
		{"L COWL A/I ON", STATUT, [] { return bord.degivre_capot[0]; }, 0}, {"R COWL A/I ON", STATUT, [] { return bord.degivre_capot[1]; }, 0}, {"WING A/I ON", STATUT, [] { return bord.degivre_ailes; }, 0},
		// centrales, données air
		{"IRS 1 FAIL", AMBRE, [] { return bord.irs[0].panne; }, 1}, {"IRS 2 FAIL", AMBRE, [] { return bord.irs[1].panne; }, 1}, {"IRS 3 FAIL", AMBRE, [] { return bord.irs[2].panne; }, 1},
		{"IRS 1 OFF", AMBRE, [] { return m_marche() && bord.irs[0].mode == IRS_OFF; }, 3}, {"IRS 2 OFF", AMBRE, [] { return m_marche() && bord.irs[1].mode == IRS_OFF; }, 3}, {"IRS 3 OFF", AMBRE, [] { return m_marche() && bord.irs[2].mode == IRS_OFF; }, 3},
		{"IRS 1 ATT MODE", AVIS, [] { return bord.irs[0].mode == IRS_ATT; }, 2}, {"IRS 2 ATT MODE", AVIS, [] { return bord.irs[1].mode == IRS_ATT; }, 2}, {"IRS 3 ATT MODE", AVIS, [] { return bord.irs[2].mode == IRS_ATT; }, 2},
		{"IRS ALIGNING", STATUT, [] { for (auto& c : bord.irs) if (c.mode == IRS_NAV && !c.cap && !c.panne) return true; return false; }, 0},
		{"ADC 1 FAIL", AMBRE, [] { return !bord.adc[0]; }, 1}, {"ADC 2 FAIL", AMBRE, [] { return !bord.adc[1]; }, 1}, {"ADC 3 FAIL", AMBRE, [] { return !bord.adc[2]; }, 1},
		// oxygène, vitres, air chaud
		{"CREW OXY OFF", AMBRE, [] { return m_marche() && LIRE("CDE_OXYGENE_EQUIPAGE") < 0.5; }, 6}, {"CREW OXY LO PRESS", AMBRE, [] { return bord.oxy < 0.3; }, 1}, {"PAX MASKS DOWN", AMBRE, [] { return bord.masques_cabine; }, 0}, {"PAX OXY OFF", AVIS, [] { return en_haut() && LIRE("CDE_OXYGENE_PASSAGERS") < 0.5; }, 5},
		{"L WSHLD ICE", AMBRE, [] { return bord.glace_pb[0] > 0.3; }, 1}, {"R WSHLD ICE", AMBRE, [] { return bord.glace_pb[1] > 0.3; }, 1}, {"L WSHLD HEAT OFF", AVIS, [] { return en_haut() && !bord.chauffe_pb[0]; }, 8}, {"R WSHLD HEAT OFF", AVIS, [] { return en_haut() && !bord.chauffe_pb[1]; }, 8},
		{"L BLEED LEAK", AMBRE, [] { return bord.fuite_air[0] || bord.essai_fuite; }, 0.8}, {"R BLEED LEAK", AMBRE, [] { return bord.fuite_air[1] || bord.essai_fuite; }, 0.8}, {"WIPER SPEED", AVIS, [] { return bord.essuie_vite; }, 0.5}, {"WIPERS ON", STATUT, [] { return bord.essuie_marche[0] || bord.essuie_marche[1]; }, 0},
		// électricité, moteurs, stabilisateur
		{"GEN OVERLOAD", AMBRE, [] { for (double c : A.charge) if (c > 144) return true; return false; }, 3}, {"EMER GEN ON", AVIS, [] { return bord.gen_secours; }, 0}, {"EMER BUS ON BATT", AVIS, [] { return bord.onduleur; }, 0},
		{"STAB CH 1 OFF", AVIS, [] { return LIRE("CDE_STAB_COUPURE_G") > 0.5 && stab_libre(); }, 0.5}, {"STAB CH 2 OFF", AVIS, [] { return LIRE("CDE_STAB_COUPURE_D") > 0.5 && stab_libre(); }, 0.5},
		{"CONT IGNITION ON", STATUT, [] { return LIRE("CDE_ALLUMAGE") > 0.5; }, 0}, {"ENG CRANK ON", STATUT, [] { return LIRE("CDE_VENTILATION_MOTEUR") > 0.5; }, 0},
		// cabine et mission
		{"ELT ON", AMBRE, [] { return bord.elt; }, 0}, {"LOCATOR BEACON ON", AMBRE, [] { return bord.balise; }, 0}, {"EMER LTS OFF", AMBRE, [] { return m_marche() && LIRE("CDE_ISSUES_SECOURS") < -0.5; }, 5}, {"EMER LTS ON", STATUT, [] { return bord.issues; }, 0},
		{"CKPT DOOR OPEN", AVIS, [] { return m_marche() && bord.porte > 0.02; }, 1}, {"CKPT DOOR UNLKD", STATUT, [] { return !A.sol && !bord.porte_verrou && bord.porte < 0.02; }, 3}, {"DATALINK OFF", AVIS, [] { return LIRE("MISSION_ALIM") > 0.5 && LIRE("CDE_LIAISON_16") > 0.5 && !bord.liaison_voulue; }, 1},
	};
	return l;
}
const int LIGNES_CAS = 14;
extern int son_carillon;                          // compteur : +1 rouge = 100, +1 ambre = 1 (lu par les scripts pour jouer le son)
inline void alertes(double dt) {
	auto& l = alertes_liste(); double t = A.e.t; static int n_rouge = 0, n_ambre = 0, page = 0; static int part = -1; static bool mr = false, ma = false;
	if (part != partie) { part = partie; for (auto& a : l) { a.t = 0; a.on = false; } mr = ma = false; page = 0; }
	bool alim = A.dc_sec && !A.fige;
	for (auto& a : l) {
		bool v = alim && a.vrai(); a.t = v ? a.t + dt : 0;
		bool on = v && a.t >= a.delai;
		if (on && !a.on) { a.depuis = t; a.vue = false; if (a.niveau == ROUGE) { mr = true; n_rouge++; } if (a.niveau == AMBRE && !(A.sol && A.e.sol > 40)) { ma = true; n_ambre++; } }
		if (!on && a.on) { bool r = false, m = false; for (auto& b : l) if (&b != &a && b.on && !b.vue) { r |= b.niveau == ROUGE; m |= b.niveau == AMBRE; } mr = mr && r; ma = ma && m; }
		a.on = on;
	}
	if (APPUI("SYSTEME_32")) { mr = ma = false; for (auto& a : l) if (a.on) a.vue = true; }      // EFFACER ALARMES : acquitte tout
	if (APPUI("ALARME_ROUGE_G") + APPUI("ALARME_ROUGE_D")) { mr = false; for (auto& a : l) if (a.on && a.niveau == ROUGE) a.vue = true; }
	if (APPUI("ALARME_AMBRE_G") + APPUI("ALARME_AMBRE_D")) { ma = false; for (auto& a : l) if (a.on && a.niveau == AMBRE) a.vue = true; }
	bool essai = OUI("ESSAI_ALARMES") || OUI("ESSAI_LAMPES"), clig = fmod(t, 0.7) < 0.42;
	ECRIRE("VOY_ALARME_ROUGE_G", (mr && clig) || essai); ECRIRE("VOY_ALARME_ROUGE_D", (mr && clig) || essai);
	ECRIRE("VOY_ALARME_AMBRE_G", ma || essai); ECRIRE("VOY_ALARME_AMBRE_D", ma || essai);
	ECRIRE("S_ALARME_ROUGE", mr); ECRIRE("S_ALARME_AMBRE", ma); ECRIRE("SON_ROUGE", n_rouge); ECRIRE("SON_AMBRE", n_ambre);
	// liste affichée : les plus graves en haut, puis les plus récents
	static double att = 0; if ((att -= dt) > 0) return; att = 0.1;
	std::vector<Alerte*> v; for (auto& a : l) if (a.on) v.push_back(&a);
	std::stable_sort(v.begin(), v.end(), [](Alerte* a, Alerte* b) { return a->niveau != b->niveau ? a->niveau > b->niveau : a->depuis > b->depuis; });
	static Param *pt[LIGNES_CAS] = {}, *pn[LIGNES_CAS] = {}; int nb[5] = {};
	for (auto* a : v) nb[a->niveau]++;
	if (APPUI("SYSTEME_31")) page++; const int L = suivi_demarrage() ? 10 : LIGNES_CAS;   // le suivi du démarrage prend la place des quatre dernières lignes : la suite passe en page 2
	if (page * L >= (int)v.size()) page = 0;
	for (int i = 0; i < LIGNES_CAS; i++) {
		if (!pt[i]) { pt[i] = &param("CAS_T" + std::to_string(i + 1)); pn[i] = &param("CAS_N" + std::to_string(i + 1)); }
		int k = i + page * L; bool ok = i < L && k < (int)v.size(); pt[i]->ecrire(ok ? v[k]->texte : "-"); pn[i]->ecrire(ok ? v[k]->niveau : 0);
	}
	ECRIRE("CAS_ROUGES", nb[ROUGE]); ECRIRE("CAS_AMBRES", nb[AMBRE]); ECRIRE("CAS_AVIS", nb[AVIS] + nb[STATUT]); ECRIRE("CAS_PAGE", page + 1);
}

// Voix et alarmes : un numéro par annonce (les sons sont joués par les scripts du poste) ; le compteur change à chaque nouvelle annonce.
enum { V_DECROCHAGE = 1, V_SURVITESSE, V_TERRAIN, V_TAUX, V_TRAIN, V_VOLETS, V_PENTE, V_GITE, V_PA, V_ALTITUDE, V_MINIMA, V_DESCENTE,
	V_1000 = 20, V_500, V_400, V_300, V_200, V_100, V_50, V_40, V_30, V_20, V_10, V_RETARD };
inline void voix(double dt) {
	Etat& e = A.e; static double repos[40] = {}; static int n = 0; static double ra_av = 0; static bool haut = false; static int part = -1;
	if (part != partie) { part = partie; for (double& r : repos) r = 0; haut = false; ra_av = e.hsol * FT; }
	for (double& r : repos) r = std::max(0.0, r - dt);
	double ra = std::max(0.0, e.hsol * FT), vs = e.vz * FT * 60, cas = e.cas * KT; int dit = 0; double pause = 3;
	bool ok = A.dc_sec && !A.fige, sorti = A.jambe[0] > 0.98 && A.jambe[1] > 0.98 && A.jambe[2] > 0.98;
	auto dire = [&](int v, double p) { if (!dit && repos[v] <= 0) { dit = v; pause = p; } };
	if (ra > 1200) haut = true; if (A.sol) haut = false;
	static bool muet_train = false; if (APPUI("ALARME_TRAIN_MUTE")) muet_train = !muet_train; if (sorti || ra > 1200) muet_train = false; // touche MUTE de l'alarme de train, oubliée dès que le train est sorti
	ECRIRE("VOY_ALARME_TRAIN_MUTE", muet_train);
	if (ok && OUI("ESSAI_DECROCHAGE")) dire(V_DECROCHAGE, 1.6);
	if (ok && OUI("ESSAI_GPWS")) dire(V_TERRAIN, 2.2);
	if (ok && !A.sol && A.t_vol > 4) {
		if (A.pousseur || e.alpha * DEG > A.alpha_max - 0.6) dire(V_DECROCHAGE, 1.6);
		if (cas > vmo() + 4) dire(V_SURVITESSE, 2);
		if (!OUI("GPWS_TERRAIN")) {
			if (ra < 2450 && vs < -(1500 + ra * 1.9)) dire(V_TERRAIN, 2.2); else if (ra < 2450 && vs < -(1100 + ra * 1.3)) dire(V_TAUX, 2.5);
			if (haut && ra < 500 && cas < 190 && !sorti && !muet_train) dire(V_TRAIN, 4);
			if (haut && ra < 230 && cas < 170 && A.volets < 14 && sorti && !OUI("GPWS_VOLETS")) dire(V_VOLETS, 4);
			if (LIRE("ILS_VU") > 0.5 && ra < 1000 && ra > 60 && LIRE("ILS_GS") < -0.45 && sorti && !OUI("GPWS_PENTE")) dire(V_PENTE, 4);
			if (!haut && A.t_vol < 60 && ra < 700 && vs < -250 && !sorti) dire(V_DESCENTE, 3);
		}
		if (fabs(e.gite) > (ra > 150 ? 40 : 15)) dire(V_GITE, 4);
		const int H[] = {1000, 500, 400, 300, 200, 100, 50, 40, 30, 20, 10};
		if (haut || ra_av < 1100) for (int i = 0; i < 11; i++) if (ra_av > H[i] && ra <= H[i] && vs < -60 && A.t_vol > 40) dire(V_1000 + i, 8);
		static double alt_av = 0; double h = P.minima_baro ? P.alt_baro : ra, hav = P.minima_baro ? alt_av : ra_av, mini = P.minima_baro ? P.mda : P.minima; alt_av = P.alt_baro;
		if (hav > mini && h <= mini && vs < -60 && mini > 0 && A.t_vol > 40) dire(V_MINIMA, 20);
		if (ra < 18 && A.levier[0] > 0.1 && sorti && vs < 0 && A.t_vol > 40 && !P.to()) dire(V_RETARD, 1.5);
		static double err_av = 0; double err = fabs(P.alt - P.alt_baro); if (err_av > 1000 && err <= 1000 && P.ver != VER_GS) dire(V_ALTITUDE, 5); if (err_av < 200 && err >= 200 && (P.ver == VER_ALT || P.ver == VER_ALTS)) dire(V_ALTITUDE, 5); err_av = err;
	}
	static double cp = -9; if (ok && P.coupure_t > 0 && P.coupure_t != cp) { cp = P.coupure_t; dit = V_PA; }
	ra_av = ra;
	if (dit) { repos[dit] = pause; ECRIRE("VOIX_NUMERO", dit); ECRIRE("VOIX_COMPTE", ++n); }
}
