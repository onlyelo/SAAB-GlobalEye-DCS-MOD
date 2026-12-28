// Deux Rolls-Royce Pearl 15 et l'APU : allumage, régimes, température, consommation, poussée, inverseurs.
#pragma once
#include "sol.h"

inline double poussee_max() {                     // par moteur, selon altitude et Mach
	double s = A.e.rho / 1.225, M = A.e.mach;
	return POUSSEE * pow(s, 0.75) * (1 - 0.58 * M + 0.20 * M * M) * borner(1 - (A.e.temp - 303) * 0.008, 0.7, 1);
}
// pleine manette (environ 98 % de N1) = toute la poussée annoncée
inline double part_poussee(double n1) { n1 = std::min(n1 * 1.02, 101.0); return n1 < N1_RAL ? 0.04 * n1 / N1_RAL * n1 / N1_RAL : 0.04 + 0.96 * pow((n1 - N1_RAL) / (100 - N1_RAL), 1.9); }

inline void moteurs(double dt) {
	Etat& e = A.e; double fm = poussee_max();
	for (int i = 0; i < 2; i++) {
		Moteur& m = A.m[i];
		bool marche = i ? OUI("MOTEUR_D_MARCHE") : OUI("MOTEUR_G_MARCHE");
		bool coupe_feu = i ? OUI("EXTINCTEUR_MOTEUR_D") : OUI("EXTINCTEUR_MOTEUR_G");
		bool appui = i ? APPUI("DEMARRAGE_D") : APPUI("DEMARRAGE_G");
		if (A.fige) { marche = m.tourne; coupe_feu = appui = false; }
		bool fadec = A.dc_sec || A.dc_bat || m.n2 > 35;
		bool allumage = !A.fige && OUI("ALLUMAGE"), ventile = !A.fige && OUI("VENTILATION_MOTEUR") && !m.tourne; // ventilation : le démarreur brasse le moteur sans l'allumer
		bool carbu = marche && !coupe_feu && A.bp[i] > 0.5 && fadec && !ventile;
		m.coupe = coupe_feu;
		// démarreur pneumatique : pousse jusqu'à 45 % ; un nouvel appui l'arrête
		if (appui) { if (m.demarreur) m.demarreur = false; else if (A.protege[SOL_MOTEURS]) { A.refus_cache = 20; refus_sol(REFUS_CACHE); } else if (A.air[i] > 25 && A.dc_sec && m.n2 < 45) { m.demarreur = true; m.t_dem = 0; } }   // cache moteur en place : démarrage refusé
		if (m.demarreur) { m.t_dem += dt; if (m.n2 > 45 || A.air[i] < 15 || m.t_dem > (ventile ? 90 : 60)) m.demarreur = false; }
		double moulinet = borner(e.cas * KT / 250 * 14, 0, 22);
		// glace avalée : le moteur s'éteint, sauf allumage continu ; il ne repart qu'avec l'allumage, le démarreur, ou manette de marche coupée puis remise
		if (m.tourne && m.glace > 0.85 && !allumage && !A.immortel) { m.tourne = false; m.noye = true; }
		if (allumage || m.demarreur || !marche) m.noye = false;
		if (!m.tourne && carbu && !m.noye && m.sante > 0.3 && m.n2 > (allumage ? 8 : e.cas * KT > 200 ? 9 : 20)) m.tourne = true;      // allumage
		if (m.tourne && (!carbu || m.sante <= 0.3)) m.tourne = false;
		if (m.tourne) {
			bool lance = m.n2 >= N2_RAL - 3;
			double ral = N1_RAL + (A.sol ? 0 : borner(e.alt / 12000 * 22, 0, 26)), maxi = borner(98 + (288 - e.temp) * 0.06, 90, 101);
			double L = A.levier[i];
			if (m.inv > 0.95) L = borner(0.15 + L, 0, 0.55); else if (m.inv > 0.05) L = 0;
			m.n1_cde = ral + (maxi - ral) * pow(L, 0.8);
			m.n1_cde = std::min(m.n1_cde, 60 + 41 * m.sante);
			if (lance) {
				double r = mix(3.5, 13, borner((m.n1 - 24) / 40, 0, 1));                                  // %/s : lent au ralenti
				m.n1 += borner((m.n1_cde - m.n1) * 1.8, -r * 1.3, r) * dt;
				m.n2 = filtre(m.n2, N2_RAL + (m.n1 - N1_RAL) * 0.46, 0.4, dt);
			} else { m.n2 += (m.demarreur ? 2.6 : 1.7) * dt; m.n1 = filtre(m.n1, N1_RAL * pow(m.n2 / N2_RAL, 2.2), 0.8, dt); }
			double itt = lance ? 400 + 430 * pow(m.n1 / 100, 1.6) + (e.temp - 288) * 1.5 : 640 - 170 * pow(borner((m.n2 - 25) / 34, 0, 1), 2);
			m.itt = filtre(m.itt, itt + (1 - m.sante) * 160, lance ? 1.6 : 3.5, dt);
			double sfc = (0.41 + 0.21 * e.mach) / 36000;                                                 // kg/s par newton
			m.brute = fm * part_poussee(m.n1) * m.sante;
			m.debit = filtre(m.debit, lance ? std::max(0.055 * (0.35 + 0.65 * e.rho / 1.225), sfc * m.brute * (1 + 0.1 * (1 - m.sante))) : 0.04, 0.4, dt);
		} else {
			m.n2 = m.demarreur ? m.n2 + (27 - m.n2) * 0.16 * dt : filtre(m.n2, moulinet, m.n2 > 30 ? 6 : 14, dt);
			m.n1 = filtre(m.n1, m.demarreur ? 5 : moulinet * 1.3, m.n1 > 20 ? 5 : 12, dt);
			m.itt = filtre(m.itt, e.temp - 273, ventile && m.demarreur ? 12 : 45, dt); m.debit = 0; m.brute = 0; m.n1_cde = 0;
		}
		// inverseurs : seulement au sol, manette au ralenti, avec de la pression hydraulique
		bool inv = (i ? OUI("INVERSEUR_D") : OUI("INVERSEUR_G")) && A.sol && A.levier[i] < 0.6 && m.tourne;
		if (!A.fige && A.hyd[i] > 80) m.inv = vers(m.inv, inv, dt / 1.5);
		double trainee = fm * 0.06 * e.mach * (m.tourne ? 1 - m.n1 / 100 : 1);                           // air avalé sans poussée
		m.poussee = m.brute * (1 - m.inv * 1.45) - trainee;
		m.huile_p = filtre(m.huile_p, m.n2 < 5 ? 0 : 20 + 0.55 * m.n2 * (m.sante > 0.6 ? 1 : 0.4), 1.5, dt);
		m.huile_t = filtre(m.huile_t, m.tourne ? 45 + 0.75 * m.n2 : e.temp - 273, 60, dt);
		m.vib = filtre(m.vib, m.n1 / 100 * 0.4 + (1 - m.sante) * 4 + m.glace * 2, 1, dt);
		bool givre = e.temp < 278 && e.temp > 248 && LIRE("NUAGE") > 0.5; double mode = CDE("DEGIVRAGE_MODE");   // ARRÊT, AUTO (détecteur de givre), MARCHE
		bool chauffe = !A.fige && m.tourne && ((i ? OUI("DEGIVRAGE_CAPOT_D") : OUI("DEGIVRAGE_CAPOT_G")) || (mode > 0.05 && givre) || mode > 0.15); bord.degivre_capot[i] = chauffe;
		m.glace = borner(m.glace + (givre && !chauffe ? dt / 240 : -dt / 40), 0, 1);
	}
	// APU
	double cle = CDE("APU_MARCHE"); if (A.fige) cle = A.apu_marche ? 0 : -1;
	bool peut = (A.dc_bat || A.dc_sec) && !OUI("EXTINCTEUR_APU") && A.carb[1] > 50 && !A.apu_panne;
	// démarre sur DÉMARRAGE, et aussi dès que le bouton quitte ARRÊT : un clic qui saute le cran à rappel suffit
	static double cle_av = 0; static int p_apu = -1; if (p_apu != partie) { p_apu = partie; cle_av = cle; }
	bool quitte = cle_av < -0.5 && cle > -0.5, sans_jus = cle > -0.5 && !A.dc_bat && !A.dc_sec; if (!sans_jus) cle_av = cle;   // mis sur ON avant les batteries : il part quand elles arrivent
	if ((cle > 0.5 || quitte) && peut && e.alt < 13700) A.apu_marche = true;
	if (cle < -0.5 || !peut) A.apu_marche = false;
	A.apu = A.apu_marche ? std::min(100.0, A.apu + (A.apu < 95 ? APU_MONTEE : 1) * dt) : std::max(0.0, A.apu - 6 * dt);
	A.apu_itt = filtre(A.apu_itt, A.apu_marche ? (A.apu < 90 ? 620 : 430) : e.temp - 273, A.apu_marche ? 3 : 30, dt);
}
