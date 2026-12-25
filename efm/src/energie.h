// Carburant, électricité, hydraulique, air et pressurisation.
#pragma once
#include "poste.h"

inline double total_carb() { return A.carb[0] + A.carb[1] + A.carb[2] + A.carb[3]; }
inline void repartir(double kg) {                 // ailes d'abord, puis central, puis arrière
	for (int i : {0, 1}) A.carb[i] = std::min(CAPA[i], kg / 2);
	double r = kg - A.carb[0] - A.carb[1]; A.carb[2] = borner(r, 0, CAPA[2]); A.carb[3] = borner(r - A.carb[2], 0, CAPA[3]);
}
inline void carburant(double dt) {
	double avant = total_carb();
	double cg = A.fige ? 0.1 : CDE("POMPE_CARB_G"), cd = A.fige ? 0.1 : CDE("POMPE_CARB_D"), tr = A.fige ? 0.1 : CDE("TRANSFERT_CARB");
	A.pompe_c[0] = cg > 0.05 && (A.dc_sec || A.dc_bat); A.pompe_c[1] = cd > 0.05 && (A.dc_sec || A.dc_bat);
	for (int i : {0, 1}) {
		// en altitude, sans pompe, le moteur n'aspire plus assez (au-dessus de 25 000 pieds)
		A.bp[i] = A.carb[i] > 5 && (A.pompe_c[i] || A.e.alt < 7600 || (A.m[i].n2 > 50 && A.e.alt < 9500)) ? 1 : 0;
		A.carb[i] -= A.m[i].debit * dt;
	}
	if (A.apu > 5) A.carb[1] -= 0.03 * dt;
	// central et arrière se vident dans les ailes dès qu'il y a de la place
	double debit = (A.ac[0] || A.ac[2] || A.fige) ? 1.6 * dt : 0;
	for (int s : {2, 3}) for (int i : {0, 1}) { double d = std::min({debit / 2, A.carb[s], std::max(0.0, CAPA[i] * 0.985 - A.carb[i])}); A.carb[s] -= d; A.carb[i] += d; }
	if (tr < 0.05 || tr > 0.15) { int de = tr < 0.05 ? 1 : 0; double d = std::min({A.ac[1] ? 0.9 * dt : 0.0, std::max(0.0, A.carb[de] - 100), CAPA[1 - de] - A.carb[1 - de]}); A.carb[de] -= d; A.carb[1 - de] += d; }
	if (OUI("LARGAGE_CARB") && !A.sol) for (int i : {0, 1}) A.carb[i] = std::max(std::min(A.carb[i], 1500.0), A.carb[i] - 7 * dt);
	for (int i = 0; i < 4; i++) A.carb[i] = std::max(0.0, A.carb[i] - A.fuite_c[i] * dt);
	A.conso = A.m[0].debit + A.m[1].debit;
	double d = total_carb() - avant;
	if (A.sans_limite) { double k = avant / std::max(1.0, total_carb()); for (double& c : A.carb) c *= k; } else A.masse_due += d;
}

inline void electrique(double dt) {
	Etat& e = A.e; bool f = A.fige, chaud = f && A.depart > 0;
	bool sg[4] = {OUI("GENERATEUR_1"), OUI("GENERATEUR_2"), OUI("GENERATEUR_3"), OUI("GENERATEUR_4")};
	for (int i = 0; i < 4; i++) A.gen[i] = (chaud || sg[i]) && A.m[i / 2].n2 > 52 && !A.gen_panne[i] && !A.m[i / 2].coupe;
	A.gen_apu = OUI("GENERATEUR_APU") && A.apu > 95;
	bool gare = A.sol && e.sol < 0.6;
	A.ext = gare && OUI("SERVITUDE_EXT_AC");
	// éolienne de secours : sortie à la main, ou seule si tout le courant alternatif est perdu en vol
	bool plus_rien = !A.gen[0] && !A.gen[1] && !A.gen[2] && !A.gen[3] && !A.gen_apu && !A.ext;
	if (!f && (OUI("RAT") || (plus_rien && !A.sol && e.cas * KT > 100))) A.rat = std::min(1.0, A.rat + dt / 2);
	A.rat_gen = A.rat > 0.99 && e.cas * KT > 125;
	bool lien = !OUI("BUS_LIAISON");               // enfoncé : barres isolées
	int nb = 0; for (bool g : A.gen) nb += g;
	for (int i = 0; i < 4; i++) A.ac[i] = A.gen[i] || (lien && (A.ext || A.gen_apu || A.gen[i ^ 1] || nb >= 2 || (nb == 1 && i % 2 == 0)));
	bool b1 = (chaud || OUI("BATTERIE_AV")) && A.bat[0] > 0.02, b2 = (chaud || OUI("BATTERIE_AR")) && A.bat[1] > 0.02;
	// générateur de secours : entraîné par l'hydraulique des moteurs ; barre de secours : onduleur sur les batteries, qui se vident plus vite
	bord.gen_secours = !f && OUI("GENERATEUR_SECOURS") && std::max(A.hyd[0], A.hyd[1]) > 150;
	A.ac_sec = A.ac[0] || A.ac[2] || A.ac[1] || A.rat_gen || bord.gen_secours;
	bord.onduleur = !f && !A.ac_sec && OUI("BUS_SECOURS") && (b1 || b2); if (bord.onduleur) A.ac_sec = true;
	bool extdc = gare && OUI("SERVITUDE_EXT_DC");
	A.dc[0] = A.ac[0] || A.ac[1] || extdc; A.dc[1] = A.ac[2] || A.ac[3] || extdc;
	A.dc_bat = b1 || b2 || extdc;
	A.dc_sec = A.dc[0] || A.dc[1] || A.ac_sec || A.dc_bat;
	bool charge = A.dc[0] || A.dc[1];
	for (int i : {0, 1}) { bool b = i ? b2 : b1; if (b) A.bat[i] = borner(A.bat[i] + (charge ? dt / 2400 : -dt / 2100 * (A.apu_marche && A.apu < 95 ? 6 : bord.gen_secours ? 0 : bord.onduleur ? 2.5 : 1)), 0, 1); }
	double q = std::max(b1 ? A.bat[0] : 0, b2 ? A.bat[1] : 0);
	A.volt_bat = filtre(A.volt_bat, charge ? 28.0 : (b1 || b2) ? 21 + 4.4 * pow(q, 0.35) : 0, 0.5, dt);
	bool delest = OUI("DELESTAGE") || nb < 2;
	double total = 0; for (int i = 0; i < 4; i++) if (A.ac[i]) total += 9;
	// baie électronique de la mission : sans refroidissement elle chauffe (environ six minutes), se coupe à 60 degrés et revient à 45
	bool mission = A.ac[1] && !delest && (chaud || OUI("SERVITUDE_MISSION")) && !bord.baie_coupee, frais = chaud || OUI("REFROIDISSEMENT_MISSION");
	if (!f) bord.t_baie = filtre(bord.t_baie, mission ? (frais ? 24 : 85) : frais ? 22 : std::min(45.0, A.temp_cab[1] + 5), mission && !frais ? 420 : 200, dt);
	bord.baie_coupee = bord.t_baie > (bord.baie_coupee ? 45.5 : 60);
	if (mission) total += 55;
	for (int p = 2; p < 6; p++) if (A.pompe[p]) total += 5;
	for (bool c : bord.chauffe_pb) if (c) total += 3;                         // pare-brise chauffants
	total += CDE("CHAUFFAGE_SIEGES") + 2 * CDE("CHAUFFAGE_POSTE");
	double src = std::max(1, nb + (A.gen_apu && nb < 4) + A.ext);
	for (int i = 0; i < 4; i++) A.charge[i] = filtre(A.charge[i], A.gen[i] ? total / src / 40 * 100 : 0, 0.6, dt);
	// un générateur surchargé (plus de 144 %, une minute) finit par disjoncter : délester la mission ; DISJONCTEURS réarme, si la machine est saine
	static double surcharge[4] = {}; bool rearme = APPUI("DISJONCTEURS");
	for (int i = 0; i < 4; i++) { surcharge[i] = !f && A.charge[i] > 144 ? surcharge[i] + dt : 0; if (surcharge[i] > 60) { A.gen_panne[i] = true; surcharge[i] = 0; } if (rearme && A.m[i / 2].sante > 0.7) A.gen_panne[i] = false; }
	if (rearme) for (bool& p : A.pompe_panne) p = false;
	ECRIRE("MISSION_ALIM", mission ? 1 : 0);
}

inline void hydraulique(double dt) {
	// pompes : 1A et 2A sur les moteurs, 1B 2B 3A 3B électriques (AUTO : en renfort quand il faut)
	bool besoin = A.cran > 0 || fabs(A.volets - 0) > 0.5 || A.jambe[0] > 0.01, f = A.fige;
	double s[4] = {CDE("POMPE_HYD_1B"), CDE("POMPE_HYD_2B"), CDE("POMPE_HYD_3A"), CDE("POMPE_HYD_3B")};
	if (f) for (double& x : s) x = A.depart ? 0.1 : 0;
	bool coupure = OUI("HYD_COUPURE");
	A.pompe[0] = A.m[0].n2 > 30 && !A.m[0].coupe && !coupure; A.pompe[1] = A.m[1].n2 > 30 && !A.m[1].coupe && !coupure;
	auto elec = [&](double k, bool jus, bool auto_) { return jus && (k > 0.15 || (k > 0.05 && auto_)); };
	bool vie = A.m[0].tourne || A.m[1].tourne;
	A.pompe[2] = elec(s[0], A.ac[2], (besoin && vie) || (vie && A.hyd[0] < 120));
	A.pompe[3] = elec(s[1], A.ac[0], (besoin && vie) || (vie && A.hyd[1] < 120));
	A.pompe[4] = elec(s[2], A.ac[1], vie);
	A.pompe[5] = elec(s[3], A.ac[3], vie && (besoin || A.hyd[2] < 120)) || ((A.rat_gen) && (OUI("HYDRAULIQUE_SECOURS") || A.hyd[2] < 120));
	const int circuit[6] = {0, 1, 0, 1, 2, 2};
	double but[3] = {};
	for (int i = 0; i < 6; i++) if (A.pompe[i] && !A.pompe_panne[i]) but[circuit[i]] = std::max(but[circuit[i]], i < 2 ? borner(A.m[i].n2 / 55, 0, 1) * 207 : 205.0);
	for (int i = 0; i < 3; i++) {
		A.hyd_q[i] = borner(A.hyd_q[i] - A.fuite_h[i] * dt * (A.hyd[i] / 207), 0, 1);
		if (A.hyd_q[i] < 0.08) but[i] = 0;
		A.hyd[i] = filtre(A.hyd[i], but[i], but[i] > A.hyd[i] ? 1.2 : 5, dt);
	}
}

inline double alt_pression(double p) { return 44330.77 * (1 - pow(p / 101325, 0.190263)); }
inline double pression_alt(double h) { return 101325 * pow(1 - h / 44330.77, 5.25588); }
inline void air(double dt) {
	Etat& e = A.e; bool f = A.fige;
	double s[3] = {CDE("AIR_MOTEUR_G"), CDE("AIR_MOTEUR_D"), CDE("AIR_APU")}, inter = CDE("INTERCOMMUNICATION");
	if (f) { s[0] = s[1] = s[2] = inter = 0.1; }
	double src[2]; bool demarre = A.m[0].demarreur || A.m[1].demarreur;
	for (int i : {0, 1}) src[i] = s[i] > 0.05 && A.m[i].tourne && A.m[i].n2 > 50 && !A.m[i].coupe ? 34 + 0.12 * (A.m[i].n2 - 50) : 0;
	bord.essai_fuite = OUI("ESSAI_FUITE") && A.dc_sec;                        // fuite d'air chaud : moteur abîmé, tant que sa vanne reste ouverte
	for (int i : {0, 1}) { bord.fuite_air[i] = A.m[i].sante < 0.5 && src[i] > 0; if (bord.fuite_air[i]) src[i] *= 0.6; if (bord.degivre_ailes) src[i] = std::max(0.0, src[i] - 3); }
	double apu = s[2] > 0.05 && A.apu > 95 && e.alt < 9100 ? 42 : 0;
	src[0] = std::max(src[0], apu);                                                        // l'APU souffle dans le côté gauche
	bool ouvre = inter > 0.15 || (inter > 0.05 && (demarre || (src[0] > 20) != (src[1] > 20)));
	double d0 = src[0], d1 = src[1]; if (ouvre) d0 = d1 = std::max(src[0], src[1]);
	A.air[0] = filtre(A.air[0], d0 - (A.m[0].demarreur ? 6 : 0), 0.8, dt); A.air[1] = filtre(A.air[1], d1 - (A.m[1].demarreur ? 6 : 0), 0.8, dt);
	double c[2] = {CDE("CONDITIONNEMENT_G"), CDE("CONDITIONNEMENT_D")}; if (f) c[0] = c[1] = 0.1;
	for (int i : {0, 1}) A.pack[i] = c[i] > 0.05 && A.air[i] > 15 && !(demarre && c[i] < 0.15) && (A.ac_sec || A.dc_sec);
	// cabine : 5 000 pieds en croisière, écart de pression maximal 10,3 psi
	double h = alt_pression(e.p), but = A.sol ? h : borner(h * 0.11, 0, 1830);
	double mini = alt_pression(std::min(101325.0 * 1.03, e.p + 71000)); but = std::max(but, mini);
	bool ouvert = OUI("PRESSURISATION_SECOURS") || OUI("VANNE_1") || OUI("VANNE_2") || LIRE("PORTE_OUVERTE") > 0.5;
	double av = A.cab_alt, vit;
	if (CDE("PRESSURISATION_MODE") > 0.15) { vit = CDE("PRESSURISATION_MANUEL") * 6; but = vit >= 0 ? h : 0; vit = fabs(vit); } else vit = but > av ? 2.5 : 1.8;
	if (!A.pack[0] && !A.pack[1]) { but = h; vit = std::max(0.8, fabs(h - av) * 0.002); }
	if (ouvert) { but = h; vit = 60; }
	if (A.sol) vit = std::max(vit, 5.0);
	A.cab_alt = f ? but : vers(av, but, vit * dt); A.cab_vs = filtre(A.cab_vs, (A.cab_alt - av) / dt, 1, dt);
	A.cab_p = pression_alt(A.cab_alt); A.cab_dp = (A.cab_p - e.p) / 6894.76;
	double dehors = e.temp - 273, cons[4] = {18 + 10 * CDE("TEMP_POSTE"), 18 + 10 * CDE("TEMP_MISSION"), 18 + 10 * CDE("TEMP_ARRIERE"), 18 + 10 * CDE("TEMP_REPOS")};
	double appoint = A.ac_sec ? CDE("CHAUFFAGE_POSTE") : 0; bord.t_siege = filtre(bord.t_siege, A.temp_cab[0] + (A.ac_sec ? 18 * CDE("CHAUFFAGE_SIEGES") : 0), 90, dt);   // chauffage électrique du poste et des sièges
	bool n = A.pack[0] || A.pack[1]; for (int i = 0; i < 4; i++) A.temp_cab[i] = f ? 21 : filtre(A.temp_cab[i], (n ? cons[i] + 3 : mix(21, dehors, 0.6)) + (i ? 0 : appoint * (n ? 4 : 12)), n ? 120 : 900, dt);
}
