// Ordres reçus du jeu : manche, palonnier, gaz. Les boutons arrivent par les paramètres CDE_ et NB_ (scripts du poste).
#pragma once
#include "pilote.h"
inline double pedale(int i, double v) {           // axe de frein : la première valeur reçue dit de quel côté est le repos
	static double repos[3] = {0, 0, 0}; if (!repos[i]) repos[i] = v > 0 ? 1 : -1; return borner(0.5 * (1 - v * repos[i]), 0, 1);
}
inline double depart_axe[2] = {-1, -1}; inline bool vraie[2] = {false, false}; inline int vraie_part = -1;
// Axe des gaz du joueur. Automanette en marche : un axe qui tremble ne touche plus aux manettes ; un vrai geste (plus de 4 % de la course) lui rend la main.
inline void axe_gaz(int i, double g) {
	static double repos[2] = {0, 0}; bool tenu = P.at && !A.fige; if (!tenu || P.to() || A.gaz_axe[i] < 0) repos[i] = g;
	if (fabs(g - A.gaz_axe[i]) <= 0.002) return;
	A.gaz_axe[i] = g; if (tenu && fabs(g - repos[i]) > 0.04) A.gaz_bouge[i] = true;
	if (!A.fige && (!tenu || A.gaz_bouge[i])) A.levier[i] = g;
}
inline void ordre(int c, double v) {
	switch (c) {
		case 2001: A.m_tan = v; break;
		case 2002: A.m_rou = v; break;
		case 2003: A.m_lac = v; break;
		case 2004: for (int i : {0, 1}) { double g = borner(0.5 * (1 - v) / 0.98, 0, 1); if (fabs(g - A.gaz_axe[i]) > 0.002) ECRIRE("GAZ_AXE", 1); axe_gaz(i, g); } break;
		case 2101: case 2111: A.p_frein[0] = A.p_frein[1] = pedale(0, v); break; case 2112: A.p_frein[0] = pedale(1, v); break; case 2113: A.p_frein[1] = pedale(2, v); break;
		// une manette par moteur. Tant que l'autre n'a pas bougé depuis le début, la première commande les deux moteurs.
		case 2005: case 2006: { int i = c - 2005; double g = borner(0.5 * (1 - v) / 0.98, 0, 1); if (vraie_part != partie) { vraie_part = partie; for (int k : {0, 1}) { depart_axe[k] = -1; vraie[k] = false; } }
			if (depart_axe[i] < 0) depart_axe[i] = g; if (fabs(g - depart_axe[i]) > 0.04) vraie[i] = true; bool bouge = fabs(g - A.gaz_axe[i]) > 0.002; axe_gaz(i, g);
			if (vraie[i] && !vraie[1 - i] && !A.fige && bouge && (!P.at || A.gaz_bouge[i])) { A.gaz_bouge[1 - i] = A.gaz_bouge[i]; A.levier[1 - i] = g; } break; }
	}
}
inline void entrees(double dt) {
	A.c_tan = LIRE("ENT_TANGAGE"); A.c_rou = LIRE("ENT_ROULIS"); A.c_lac = LIRE("ENT_LACET");
	if (A.fige) return;
	// gaz : touches (vitesse demandée) et leviers cliqués dans le poste
	double g[2] = {LIRE("ENT_GAZ") + LIRE("ENT_GAZ_G"), LIRE("ENT_GAZ") + LIRE("ENT_GAZ_D")};
	static double vu[2] = {-1, -1}; static int n = -1;
	double l[2] = {LIRE("CDE_MANETTE_GAZ_G"), LIRE("CDE_MANETTE_GAZ_D")};
	int ng = CRANS("MANETTE_GAZ_G"), nd = CRANS("MANETTE_GAZ_D"); int nn[2] = {ng, nd};
	for (int i : {0, 1}) {
		if (n == partie && nn[i] != 0) { A.levier[i] = l[i]; if (P.at && fabs(l[i] - vu[i]) > 0.05) P.at = false; }
		vu[i] = l[i];
		if (g[i]) { A.levier[i] = borner(A.levier[i] + borner(g[i], -1, 1) * 0.25 * dt, 0, 1); if (P.at) P.at = false; }
	}
	n = partie;
}
