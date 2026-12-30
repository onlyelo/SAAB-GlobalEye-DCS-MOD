// Ordres reçus du jeu : manche, palonnier, gaz. Les boutons arrivent par les paramètres CDE_ et NB_ (scripts du poste).
#pragma once
#include "pilote.h"
inline double pedale(int i, double v) {           // axe de frein : la première valeur reçue dit de quel côté est le repos
	static double repos[3] = {0, 0, 0}; if (!repos[i]) repos[i] = v > 0 ? 1 : -1; return borner(0.5 * (1 - v * repos[i]), 0, 1);
}
inline double depart_axe[2] = {-1, -1}; inline bool vraie[2] = {false, false}; inline int vraie_part = -1;
// Axe des gaz du joueur. Automanette en marche : un axe qui tremble ne touche plus aux manettes ; un vrai geste (plus de 4 % de la course) lui rend la main.
inline void axe_gaz(int i, double g) {
	static double repos[2] = {0, 0}, pic[2] = {0, 0}; pic[i] = P.to() && P.at ? std::max(pic[i], g) : g; bool tenu = P.at && !A.fige; if (!tenu || P.to() || A.gaz_axe[i] < 0) repos[i] = g;
	if (fabs(g - A.gaz_axe[i]) <= 0.002) return;
	A.gaz_axe[i] = g; if (tenu && (fabs(g - repos[i]) > 0.04 || g < pic[i] - 0.15)) A.gaz_bouge[i] = true;   // décollage : pousser les gaz accompagne l'automanette, les reculer la coupe (arrêt du décollage)
	if (!A.fige && (!tenu || A.gaz_bouge[i])) A.levier[i] = g;
}
// Un seul pilote : QUI_PILOTE = 1 et MB_COPI_OK = 1 (Systems/reseau.lua), le manche et les gaz viennent du copilote par MB_COPI_* ; ceux de ce PC sont notés mais pas suivis.
struct Mains { double ici[3] = {}, tenu[3] = {}, fondu = 0, gaz_ref = -2, gaz_vu = -1, locaux = 0; bool copi = false, reprise[2] = {}; double ref[2] = {}; int p = -1; };
inline Mains mains;
inline void mains_neuves() { if (mains.p != partie) { mains = Mains(); mains.p = partie; } }
// Axe des gaz de ce PC : pas suivi quand le copilote pilote ; quand la main revient, il faut le bouger de 4 % pour reprendre les manettes (pas de saut).
inline bool gaz_ignore(int i, double g) {
	if (mains.copi) { A.gaz_axe[i] = g; return true; }
	if (!mains.reprise[i]) return false;
	if (fabs(g - mains.ref[i]) < 0.04) { A.gaz_axe[i] = g; return true; }
	mains.reprise[i] = false; return false;
}
inline void suivre_mains(double dt) {
	mains_neuves(); bool c = LIRE("QUI_PILOTE") > 0.5 && LIRE("MB_COPI_OK") > 0.5 && LIRE("INVITE") < 0.5;
	if (c != mains.copi) { mains.copi = c; mains.fondu = 0.6; mains.gaz_ref = -2; for (int i : {0, 1}) { mains.reprise[i] = !c; mains.ref[i] = A.gaz_axe[i]; } double m[3] = {A.m_tan, A.m_rou, A.m_lac}; for (int i = 0; i < 3; i++) mains.tenu[i] = m[i]; }
	if (!c && mains.fondu <= 0) return;                // cas ordinaire : le manche de ce PC, tel quel
	double but[3] = {mains.ici[0], mains.ici[1], mains.ici[2]};
	if (c) { but[0] = LIRE("MB_COPI_T"); but[1] = LIRE("MB_COPI_R"); but[2] = LIRE("MB_COPI_L"); }
	mains.fondu -= dt;
	double t = mains.fondu > 0 ? 0.2 : c ? 0.05 : 0;   // passage adouci ; le manche du copilote arrive par à-coups, 20 fois par seconde
	for (int i = 0; i < 3; i++) mains.tenu[i] = t > 0 ? mains.tenu[i] + (but[i] - mains.tenu[i]) * borner(dt / t, 0, 1) : but[i];
	A.m_tan = mains.tenu[0]; A.m_rou = mains.tenu[1]; A.m_lac = mains.tenu[2];
	if (!c || A.fige) return;
	double g = LIRE("MB_COPI_G"); if (g < 0) return;    // négatif : pas de manette des gaz chez lui
	if (mains.gaz_ref < -1) { mains.gaz_ref = mains.gaz_vu = g; return; }
	if (mains.gaz_ref >= 0) { if (fabs(g - mains.gaz_ref) < 0.04) return; mains.gaz_ref = -1; }
	if (fabs(g - mains.gaz_vu) > 0.002) { mains.gaz_vu = g; A.levier[0] = A.levier[1] = g; if (P.at) P.at = false; }
}
inline void ordre(int c, double v) {
	mains_neuves();
	if (c >= 2001 && c <= 2006) {                  // entendu sur ce PC : Systems/reseau.lua l'envoie si c'est le copilote qui pilote
		if (c == 2001) ECRIRE_ICI("MB_LOC_T", v) else if (c == 2002) ECRIRE_ICI("MB_LOC_R", v) else if (c == 2003) ECRIRE_ICI("MB_LOC_L", v) else ECRIRE_ICI("MB_LOC_G", borner(0.5 * (1 - v) / 0.98, 0, 1))
		mains.locaux++; ECRIRE_ICI("MB_LOC_N", mains.locaux)
		if (c > 2003) { double g = borner(0.5 * (1 - v) / 0.98, 0, 1); if (c == 2004) { bool a = gaz_ignore(0, g), b = gaz_ignore(1, g); if (a || b) return; } else if (gaz_ignore(c - 2005, g)) return; }
	}
	switch (c) {
		case 2001: case 2002: case 2003: mains.ici[c - 2001] = v; if (!mains.copi && mains.fondu <= 0) (c == 2001 ? A.m_tan : c == 2002 ? A.m_rou : A.m_lac) = v; break;
		case 2004: for (int i : {0, 1}) { double g = borner(0.5 * (1 - v) / 0.98, 0, 1); if (fabs(g - A.gaz_axe[i]) > 0.002) ECRIRE("GAZ_AXE", 1); axe_gaz(i, g); } break;
		case 2101: case 2111: A.p_frein[0] = A.p_frein[1] = pedale(0, v); break; case 2112: A.p_frein[0] = pedale(1, v); break; case 2113: A.p_frein[1] = pedale(2, v); break;
		// une manette par moteur. Tant que l'autre n'a pas bougé depuis le début, la première commande les deux moteurs.
		case 2005: case 2006: { int i = c - 2005; double g = borner(0.5 * (1 - v) / 0.98, 0, 1); if (vraie_part != partie) { vraie_part = partie; for (int k : {0, 1}) { depart_axe[k] = -1; vraie[k] = false; } }
			if (depart_axe[i] < 0) depart_axe[i] = g; if (fabs(g - depart_axe[i]) > 0.04) vraie[i] = true; bool bouge = fabs(g - A.gaz_axe[i]) > 0.002; axe_gaz(i, g);
			if (vraie[i] && !vraie[1 - i] && !A.fige && bouge && (!P.at || A.gaz_bouge[i])) { A.gaz_bouge[1 - i] = A.gaz_bouge[i]; A.levier[1 - i] = g; } break; }
	}
}
inline void entrees(double dt) {
	suivre_mains(dt);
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
