// Pilote automatique, directeur de vol et manettes automatiques.
#pragma once
#include "vol.h"

enum { LAT_RIEN, LAT_ROLL, LAT_HDG, LAT_NAV, LAT_LOC };
enum { VER_RIEN, VER_PIT, VER_ALT, VER_VS, VER_FLC, VER_ALTS, VER_VNAV, VER_GS, VER_TO, VER_GA };
enum { VN_TIENT, VN_MONTE, VN_PENTE, VN_DESCEND };   // ce que fait VNAV : palier, montée, descente sur la pente du prochain point, descente vers l'altitude choisie
struct Pilote {
	bool ap = false, at = false, fd1 = false, fd2 = false; int lat = 0, ver = 0; bool arme_nav = false, arme_loc = false, arme_gs = false, demi = false;
	double cap = 0, vit = 250, mach = 0.76, alt = 5000, vs = 0, crs1 = 0, crs2 = 0, crs_n = 0; bool en_mach = false, vit_man = true;
	double assiette = 0, gite = 0, i_prof = 0, i_gau = 0, tang_cde = 0, gite_cde = 0, pente_cde = 0, fd_t = 0, fd_r = 0;
	double pot = 0, vdot = 0, v_av = -1, alt_tenue = 0; bool at_poussee = false; int ver_avant = 0; double pente_avant = 0; bool pris = false; int vn = VN_TIENT; double vn_but = 0; bool vn_palier = false, vn_butee = false; double qnh = 1013.25, qnh_mer = 1013.25; bool std = false; double minima = 200, mda = 500; bool minima_baro = false;
	double cap_mag = 0, alt_baro = 0, vs_f = 0; double coupure_t = -9;
	double v_basse = 0, alpha = 0; bool depart = false, trop_vite = false; int prot = 0; double prot_t = 0;   // vitesse plancher, incidence ; phase de montée volets sortis ; prot : 1 pousser les gaz, 2 nez baissé et pousser, 3 nez baissé, gaz déjà à fond
	bool to() const { return ver == VER_TO || ver == VER_GA; }
	bool plein() const { return to() || (ver == VER_FLC && alt - alt_baro > 200) || (ver == VER_VNAV && vn == VN_MONTE && vn_but - alt_baro > 200); }   // automanette : poussée de montée
	bool mini() const { return ver == VER_FLC && alt - alt_baro < -200; }                                                                             // automanette : ralenti
};
extern Pilote P;
inline const char* NOM_LAT[] = {"", "ROLL", "HDG", "FMS", "LOC"};
inline const char* NOM_VER[] = {"", "PITCH", "ALT", "VS", "FLC", "ALTS", "VNAV", "GS", "TO", "GA"};
inline const char* NOM_VN[] = {"VALT", "VFLC", "VPTH", "VPTH"};
inline double vmo();

inline void couper_ap() { if (P.ap) { P.ap = false; P.coupure_t = A.e.t; } }
inline double consigne_cas() {                    // vitesse demandée, en nœuds de vitesse indiquée
	if (!P.en_mach) return P.vit;
	double qc = A.e.p * (pow(1 + 0.2 * P.mach * P.mach, 3.5) - 1);
	return 340.294 * sqrt(5 * (pow(qc / 101325 + 1, 2 / 7.0) - 1)) * KT;
}
// Vitesse que le pilote auto s'autorise à viser : au-dessus du plancher, sous la limite (volets, train, vitesse maximale).
inline double consigne_sure() { return std::max(std::min(consigne_cas(), vmo() - 8), P.v_basse + 5); }
// SPD MAN éteint : le calculateur choisit la vitesse. Volets sortis : après le décollage V2 + 15, puis dès 1000 ft du sol 195 kt au plus pour rentrer les volets ; en approche, vitesse d'approche plus une marge ; sous 10 000 ft : 250 kt ; au-dessus : 300 kt puis Mach 0,80.
inline void vitesse_fms() {
	if (P.vit_man || A.sol || !bord.air()) return;
	Etat& e = A.e; const double marge[4] = {40, 35, 15, 5};
	bool sortis = A.cran > 0 || A.volets > 2;
	if (!sortis || P.ver == VER_GS || P.arme_gs || P.alt < P.alt_baro - 300) P.depart = false;
	else if (P.to() || ((P.ver == VER_FLC || P.ver == VER_VNAV) && P.alt > P.alt_baro + 300)) P.depart = true;
	if (sortis && P.depart) { P.en_mach = false; P.vit = round(std::max(e.hsol < 305 ? LIRE("S_V2") + 15 : std::min(195.0, vmo() - 12), P.v_basse + 10)); return; }
	if (sortis) { P.en_mach = false; P.vit = round(LIRE("S_VREF") + marge[std::min(std::max(A.cran, 0), 3)]); return; }
	if (P.alt_baro < 10000 || (P.alt_baro < 11500 && P.vs_f < -300)) { P.en_mach = false; P.vit = 250; return; }
	double m = 300 / KT / 340.294, qc = 101325 * (pow(1 + 0.2 * m * m, 3.5) - 1), mach = sqrt(5 * (pow(qc / e.p + 1, 2 / 7.0) - 1));   // Mach que feraient 300 kt ici
	P.en_mach = mach > (P.en_mach ? 0.75 : 0.76); if (P.en_mach) P.mach = 0.76; else P.vit = 300;
}
inline void boutons_pilote() {
	Etat& e = A.e; double cas = e.cas * KT;
	int c;
	if ((c = CRANS("PA_SPD"))) { P.vit_man = true; if (P.en_mach) P.mach = borner(P.mach + c * 0.005, 0.4, 0.83); else P.vit = borner(P.vit + c, 100, 340); }
	if (APPUI("PA_SPD_APPUI")) { P.vit_man = true; P.en_mach = !P.en_mach; if (P.en_mach) P.mach = borner(round(e.mach * 200) / 200, 0.4, 0.83); else P.vit = borner(round(cas), 100, 340); }
	if ((c = CRANS("PA_HDG"))) P.cap = angle360(P.cap + c);
	if (APPUI("PA_HDG_APPUI")) P.cap = round(P.cap_mag);
	bool metres = CDE("PA_ALT_UNITE") > 0.05;                // couronne FT / M : la molette compte par 100 mètres
	if ((c = CRANS("PA_ALT"))) P.alt = borner(metres ? (round(P.alt / FT / 100) + c) * 100 * FT : P.alt + c * 100, 0, 51000);
	if (APPUI("PA_ALT_APPUI")) P.alt = metres ? round(P.alt / FT / 500) * 500 * FT : round(P.alt / 1000) * 1000;
	if ((c = CRANS("PA_CRS1"))) P.crs1 = angle360(P.crs1 + c);
	if ((c = CRANS("PA_CRS2"))) P.crs2 = angle360(P.crs2 + c);
	if ((c = CRANS("BARO_G") + CRANS("BARO_D"))) { P.std = false; P.qnh = borner(P.qnh + c, 940, 1060); }
	if (APPUI("BARO_G_APPUI") || APPUI("BARO_D_APPUI")) { P.std = !P.std; if (P.std) P.qnh = 1013.25; else P.qnh = round(P.qnh_mer); }
	if ((c = CRANS("MINIMA_G") + CRANS("MINIMA_D"))) { if (P.minima_baro) P.mda = borner(P.mda + c * 10, 0, 15000); else P.minima = borner(P.minima + c * 10, 0, 2000); }
	if (APPUI("MINIMA_G_APPUI") + APPUI("MINIMA_D_APPUI")) P.minima_baro = !P.minima_baro;       // hauteur radiosonde ou altitude barométrique
	// appui sur les molettes de course : droit vers la balise (axe de l'ILS s'il est reçu, sinon point suivant)
	auto direct = [&](double& crs) { if (LIRE("ILS_VU") > 0.5) crs = round(angle360(LIRE("ILS_CAP") + LIRE("NAV_ECART_MAG"))); else if (LIRE("NAV_POINT") > 0.5) crs = round(angle360(LIRE("NAV_RELEVEMENT"))); };
	if (LIRE("FMS_CRS_N") != P.crs_n) { P.crs_n = LIRE("FMS_CRS_N"); if (P.crs_n > 0) P.crs1 = P.crs2 = angle360(LIRE("FMS_CRS")); } // ILS ou TACAN choisi au FMS
	if (APPUI("PA_CRS1_APPUI")) direct(P.crs1);
	if (APPUI("PA_CRS2_APPUI")) direct(P.crs2);
	bool alim = (A.dc_sec && bord.att() && bord.air()) || A.fige;
	auto base = [&] { if (!P.lat) { P.lat = LAT_ROLL; P.gite = fabs(e.gite) < 6 ? 0 : borner(e.gite, -30, 30); P.assiette = 0; } if (!P.ver) { P.ver = VER_PIT; P.pente_cde = e.pente; } };
	if (APPUI("PA_FD1")) { P.fd1 = !P.fd1; if (P.fd1) base(); }
	if (APPUI("PA_FD2")) { P.fd2 = !P.fd2; if (P.fd2) base(); }
	if (APPUI("PA_AP") || APPUI("ENT_AP")) { if (P.ap) couper_ap(); else if (alim && !A.sol && fabs(e.gite) < 45 && A.autorite > 0.4) { P.ap = true; A.yd = 1; P.i_prof = A.prof; P.i_gau = A.gau; if (P.to()) { P.ver = VER_FLC; P.vit = std::max(P.vit, round(cas)); } base(); P.fd1 = P.fd2 = true; } }
	if (APPUI("PA_YD")) A.yd = A.yd > 0.5 ? 0 : 1;
	if (APPUI("PA_AT") || APPUI("ENT_AT")) P.at = !P.at && alim;
	if (APPUI("VOLANT_G_PA_COUPURE") || APPUI("VOLANT_D_PA_COUPURE") || APPUI("ENT_PA_COUPURE")) { couper_ap(); P.coupure_t = e.t - (P.coupure_t > e.t - 60 ? 99 : 0); }
	bool cds = P.ap || P.fd1 || P.fd2;
	auto allume = [&] { P.fd1 = P.fd2 = true; base(); };
	if (APPUI("PA_HDG_SEL")) { allume(); if (P.lat == LAT_HDG) { P.lat = LAT_ROLL; P.gite = 0; } else P.lat = LAT_HDG; P.arme_nav = P.arme_loc = P.arme_gs = false; }
	if (APPUI("PA_NAV")) { allume(); if (LIRE("NAV_POINT") > 0.5) P.lat = LAT_NAV; }
	if (APPUI("PA_APPR")) { allume(); if (P.arme_loc || P.lat == LAT_LOC) { P.arme_loc = P.arme_gs = false; if (P.lat == LAT_LOC) P.lat = LAT_HDG; if (P.ver == VER_GS) { P.ver = VER_VS; P.vs = round(e.vz * FT * 60 / 100) * 100; } } else P.arme_loc = P.arme_gs = true; }
	if (APPUI("PA_ALT_HOLD")) { allume(); P.ver = VER_ALT; P.alt_tenue = P.alt_baro + P.vs_f * 60 * 0.06; }
	if (APPUI("PA_VS")) { allume(); if (P.ver == VER_VS) { P.ver = VER_PIT; P.pente_cde = e.pente; } else { P.ver = VER_VS; P.vs = round(P.vs_f * 60 / 100) * 100; } }   // second appui : retour à la tenue d'assiette
	if ((c = CRANS("PA_VS_MOLETTE")) && P.ver == VER_VS) P.vs = borner(P.vs + c * 100, -8000, 6000);   // molette du bandeau : 100 pieds par minute par cran, montée ou descente
	if (APPUI("PA_FLC")) { allume(); P.ver = P.ver == VER_FLC ? VER_PIT : VER_FLC; if (!P.en_mach) P.vit = round(cas); else P.mach = round(e.mach * 200) / 200; if (P.ver == VER_PIT) P.pente_cde = e.pente; }
	if (APPUI("PA_VNAV")) { allume(); P.ver = P.ver == VER_VNAV ? VER_PIT : VER_VNAV; }
	if (APPUI("PA_BANK")) P.demi = !P.demi;
	{ static double choix = -1; double s = CDE("PA_SPD_MAN"); if (s != choix) { if (choix >= 0 || s > 0.05) P.vit_man = s > 0.05; if (choix >= 0 || s > 0.05) choix = s; } }   // sélecteur FMS (0) / MAN (0,1) ; tourner la vitesse repasse en MAN, le sélecteur suit (Systems/pilote_auto.lua)
	vitesse_fms();
	if (APPUI("ENT_TOGA")) { P.fd1 = P.fd2 = true; P.lat = LAT_HDG; P.cap = round(P.cap_mag); P.ver = A.sol ? VER_TO : VER_GA; P.at_poussee = true; P.at = P.at || alim; P.trop_vite = false; if (!A.sol) couper_ap(); P.arme_loc = P.arme_gs = false; }
	// SYNC du volant : les consignes tenues deviennent ce que fait l'avion à cet instant, sans couper le pilote auto
	if ((APPUI("VOLANT_G_SYNC") + APPUI("VOLANT_D_SYNC")) && cds) {
		if (P.lat == LAT_ROLL) P.gite = fabs(e.gite) < 3 ? 0 : borner(e.gite, -30, 30);
		if (P.ver == VER_PIT) P.pente_cde = e.pente; else if (P.ver == VER_VS) P.vs = borner(round(P.vs_f * 60 / 100) * 100, -8000, 6000); else if (P.ver == VER_ALT || P.ver == VER_ALTS) { P.ver = VER_ALT; P.alt_tenue = P.alt_baro; }
		else if (P.ver == VER_FLC || P.ver == VER_VNAV) { if (P.en_mach) P.mach = borner(round(e.mach * 200) / 200, 0.4, 0.83); else P.vit = borner(round(cas), 100, 340); }
	}
	// la commande de compensateur du volant change la consigne verticale quand le pilote auto tient l'avion
	double tr = CDE("VOLANT_G_TRIM") + CDE("VOLANT_D_TRIM") - CDE("TRIM_STAB") + LIRE("ENT_TRIM_TANGAGE"); static double att = 0;
	if (P.ap && fabs(tr) > 0.5 && (att -= e.dt) <= 0) { att = 0.18; if (P.ver == VER_VS) P.vs = borner(P.vs + (tr > 0 ? 100 : -100), -8000, 6000); else if (P.ver == VER_PIT) P.pente_cde = borner(P.pente_cde + (tr > 0 ? 0.25 : -0.25), -12, 15); else if (P.ver == VER_ALT || P.ver == VER_ALTS) { P.ver = VER_VS; P.vs = tr > 0 ? 100 : -100; } }
	if (fabs(tr) < 0.1) att = 0;
	if (!cds) { P.arme_loc = P.arme_gs = false; }
	if (!P.ap && !P.fd1 && !P.fd2) { P.lat = P.ver = 0; }
}

inline void pilote(double dt) {
	Etat& e = A.e;
	P.alt_baro = 44330.77 * (1 - pow(e.p / (P.qnh * 100), 0.190263)) * FT; P.qnh_mer = e.p / 100 / pow(1 - e.alt / 44330.77, 5.25588);
	P.vs_f = filtre(P.vs_f, e.vz * FT, 0.4, dt); // pieds par seconde
	double ecart_mag = LIRE("NAV_ECART_MAG"); P.cap_mag = angle360(e.cap + ecart_mag);
	if (A.fige) return;
	boutons_pilote();
	double cas = e.cas * KT, V = std::max(e.tas, 40.0);
	if (P.v_av < 0) P.v_av = e.tas; P.vdot = filtre(P.vdot, borner((e.tas - P.v_av) / dt, -8, 8), 0.7, dt); P.v_av = e.tas;
	double nz_dispo = 1.0;
	// coupures automatiques
	bool force = fabs(A.m_tan) > 0.35 || fabs(A.m_rou) > 0.45 || fabs(A.c_tan) > 0.5 || fabs(A.c_rou) > 0.5;
	if (P.ap && (force || A.pousseur || A.autorite < 0.3 || !(A.dc_sec) || !bord.att() || !bord.air() || fabs(e.gite) > 50 || (A.sol && A.t_sol > 1))) couper_ap();

	if (!bord.cap() && P.lat > LAT_ROLL) { P.lat = LAT_ROLL; P.gite = 0; P.arme_loc = P.arme_gs = false; }   // plus de cap : retour au maintien de l'inclinaison
	// ---- latéral : gîte voulue
	double gm = P.demi ? 15 : 27, but = 0;
	bool ils = LIRE("ILS_VU") > 0.5; double loc = LIRE("ILS_LOC"), gs = LIRE("ILS_GS"), dist = LIRE("ILS_DIST"); // degrés, mètres
	if (P.arme_loc && ils && fabs(loc) < 2.2 && fabs(angle180(e.route - LIRE("ILS_CAP"))) < 95) { P.lat = LAT_LOC; P.arme_loc = false; }
	// axe : route vraie voulue ; xtk : écart en mètres, positif à droite de l'axe ; raide : ILS (serré), sinon route du FMS : rejointe en douceur, sous 30 degrés au plus
	auto suivre = [&](double axe, double xtk, bool raide) {
		double coupe = raide ? borner(xtk * 0.028 * 130 / V, -45, 45) : borner(xtk * 0.014 * 130 / V, -30, 30), err = angle180(axe - coupe - e.route); return borner(err * 1.1 * V / 130, -gm, gm); };
	switch (P.lat) {
		case LAT_ROLL: but = P.gite; break;
		case LAT_HDG: but = borner(angle180(P.cap - P.cap_mag) * 1.2, -gm, gm); break;
		case LAT_NAV: if (LIRE("NAV_POINT") < 0.5) { P.lat = LAT_ROLL; P.gite = 0; } else but = borner(suivre(LIRE("NAV_AXE"), LIRE("NAV_XTK"), false), -22, 22); break;
		case LAT_LOC: if (!ils) { P.lat = LAT_ROLL; P.gite = 0; } else { double x = dist * sin(loc * RAD); but = suivre(LIRE("ILS_CAP"), x, true); } break;
	}
	P.gite_cde = vers(P.gite_cde, but, (P.lat == LAT_NAV ? 3 : 5) * dt);

	// ---- vertical : pente voulue
	double err_alt = P.alt - P.alt_baro, vsf = P.vs_f, g = P.pente_cde;
	double pot = borner(e.pente + P.vdot / G0 * DEG, -20, 25); P.pot = filtre(P.pot, pot, 1.2, dt);
	if (P.arme_gs && P.lat == LAT_LOC && ils && gs < 0.15 && gs > -0.7) { P.ver = VER_GS; P.arme_gs = false; }
	auto flc = [&](double vc) { double a = borner((vc - cas) / KT * 0.09, -0.9, 0.9); return borner(P.pot - a / G0 * DEG, -9, 18); };
	P.v_basse = A.sol ? 0 : filtre(P.v_basse > 0 ? P.v_basse : LIRE("S_VLS"), LIRE("S_VLS"), 1.5, dt); double vc = consigne_sure(), bas = cas >= vc - 5 ? 0.3 : cas > P.v_basse + 15 ? borner(P.pot * 0.4, 0, 3) : 0;   // plus lent que voulu : 40 % de la poussée en trop pour monter, le reste pour accélérer ; vraiment lent : palier
	double vs_pente = DEG / (V * FT);                // pieds/s vers degrés
	bool capture = (P.ver == VER_FLC || P.ver == VER_VS || P.ver == VER_PIT || P.to());
	if (capture && !A.sol && e.hsol > 120 && vsf * err_alt > 0 && fabs(err_alt) < std::max(80.0, fabs(vsf) * 11)) { P.ver_avant = P.ver; P.pente_avant = P.pente_cde; P.pris = false; P.ver = VER_ALTS; P.alt_tenue = P.alt; }
	// molette tournée : pendant la prise d'altitude, l'avion reprend le mode d'avant vers la nouvelle altitude ; une fois en palier, il y reste
	if (P.ver == VER_ALTS) { if (fabs(P.alt_tenue - P.alt_baro) < 60 && fabs(vsf) < 5) P.pris = true; if (fabs(P.alt_tenue - P.alt) > 50) { P.ver = P.pris ? VER_ALT : P.ver_avant; if (P.ver == VER_PIT) P.pente_cde = P.pente_avant; } }
	// décollage ou remise des gaz : à 1500 ft du sol, montée ordinaire (FLC) à la vitesse choisie ; sans altitude choisie plus haut, on reste en TO
	if (P.to() && !A.sol && e.hsol > 457 && err_alt > 300) P.ver = VER_FLC;
	auto rejoindre = [&](double h) { return (h - P.alt_baro) * 0.07 * vs_pente; };   // pente qui rejoint une altitude en douceur
	if (P.ver != VER_VNAV) P.vn_palier = false; P.vn_butee = false;
	switch (P.ver) {
		case VER_PIT: g = P.pente_cde; break;
		case VER_ALT: case VER_ALTS: g = borner(rejoindre(P.alt_tenue), -28 * vs_pente, 28 * vs_pente); break;
		case VER_VS: g = P.vs / 60 * vs_pente; break;
		case VER_VNAV: {                              // suit l'altitude du prochain point qui en a une (Systems/navigation.lua) ; l'altitude choisie est une butée
			bool point = LIRE("NAV_VNAV_OK") > 0.5; double h = P.alt_baro, but = LIRE("NAV_VNAV_ALT"), d = LIRE("NAV_VNAV_DIST"); int vn = VN_TIENT; bool palier = false; P.vn_but = P.alt;
			if (fabs(err_alt) < 50) ;                                                           // à l'altitude choisie : palier
			else if (!point) vn = err_alt > 0 ? VN_MONTE : VN_DESCEND;                          // aucun point avec altitude : vers l'altitude choisie
			else if (err_alt > 0) { if (but > h - 200) { vn = VN_MONTE; P.vn_but = std::min(P.alt, but); } else palier = true; }   // point plus bas, mais altitude choisie plus haut : palier
			else if (but < h + 200) { vn = VN_PENTE; P.vn_but = std::max(P.alt, but); } else palier = true;
			// le point demande de monter, ou de descendre dès maintenant, et la molette ALT l'en empêche : message au PFD
			P.vn_butee = point && ((but > h + 200 && P.alt < std::min(but, h + 1000) - 60) || (but < h - 200 && P.alt > std::max(but, h - 1000) + 60 && h > but + (d + 1852) * FT * tan(3 * RAD)));
			double pente = -3;
			if (vn == VN_PENTE) { double ecart = h - (but + d * FT * tan(3 * RAD)); pente = borner(-3 - ecart * 0.01, -4.5, 0); if (pente > -0.1 && h - P.vn_but > 200) { vn = VN_TIENT; palier = true; } }   // pas encore au début de descente
			if (vn == VN_PENTE || vn == VN_DESCEND) { double trop = cas - (vmo() - 8); if (trop > 0) pente = std::min(0.0, pente + trop * 0.2); }   // jamais au-delà de la vitesse maximale
			if (palier) { if (!P.vn_palier) P.alt_tenue = h + vsf * 3.6; P.vn_but = P.alt_tenue; } P.vn_palier = palier;
			if (vn != VN_TIENT && fabs(P.vn_but - h) < 200) vn = VN_TIENT; P.vn = vn;
			g = vn == VN_MONTE ? std::min(std::max(flc(vc), bas), rejoindre(P.vn_but)) : vn == VN_TIENT ? borner(rejoindre(P.vn_but), -28 * vs_pente, 28 * vs_pente) : std::max(pente, rejoindre(P.vn_but)); break; }
		case VER_FLC: g = flc(vc); if (err_alt > 0) g = std::max(g, bas); else g = std::min(g, -0.3); break;
		case VER_GS: if (!ils) { P.ver = VER_PIT; P.pente_cde = -3; } else g = borner(-3 - gs * 4.5 * borner(dist / 3000, 0.15, 1), -6, 0.5); break; // gs positif : avion au-dessus
		case VER_TO: case VER_GA: g = A.sol ? 8 : flc(std::max(P.vit, 140.0)); g = borner(g, 1.5, 12); break;
	}
	// ---- protections, dans tous les modes, par le nez seulement : les gaz restent au pilote (ou à l'automanette)
	P.alpha = filtre(P.alpha, e.assiette - e.pente, 0.8, dt);
	double cabre = (P.ver == VER_PIT || P.ver == VER_VS ? 20 : 17.5) - P.alpha; bool limite = !A.sol && g > cabre; if (limite) g = cabre;
	// montée plein gaz : la vitesse se tient au nez. Quand il ne suffit pas (butée d'assiette, décollage limité à 12 degrés, avion mené à la main), l'automanette réduit et tient la vitesse.
	bool main = !P.ap && !A.sol && e.hsol > 120, haut = P.to() && e.hsol > 120;
	P.trop_vite = (limite && cas > vc + 6) || ((main || haut) && cas > vc + 8) ? true : cas < (main || haut ? vc - 6 : vc) ? false : P.trop_vite;
	int prot = 0; double gaz = std::max(A.levier[0], A.levier[1]);
	if (!A.sol && P.v_basse > 0 && P.ver && !(P.ver == VER_GS && e.hsol < 60)) {
		double sur = flc(P.v_basse); if (e.hsol < 120) sur = std::max(sur, 0.0);          // près du sol : jamais de descente
		if (g > sur + 0.05) { g = sur; if (cas < P.v_basse + 8) prot = gaz > 0.9 ? 3 : 2; }
		if (!prot && cas < P.v_basse + 1) prot = gaz > 0.9 ? 3 : 2;
	}
	bool monte = (P.ver == VER_FLC && err_alt > 300) || (P.ver == VER_VNAV && P.vn == VN_MONTE); if (!prot && monte && g < 0.8 && cas < vc + 3 && gaz < 0.85 && !P.at) prot = 1;   // pas assez de poussée pour monter
	P.prot_t = prot ? P.prot_t + dt : 0; if (prot && P.prot_t > 1) P.prot = prot; else if (!prot) P.prot = 0;
	ECRIRE("S_PROT", (P.ap || P.fd1 || P.fd2) ? (P.prot ? P.prot : P.vn_butee ? 4 : 0) : 0);   // 4 : molette ALT à régler
	P.pente_cde = g;

	// ---- barres du directeur de vol : écarts à annuler
	// La croix tient compte du mouvement en cours (roulis, tangage) : elle revient au centre dès que la correction suffit, on ne la poursuit plus.
	bool fd = P.fd1 || P.fd2 || P.ap, axe = P.lat == LAT_LOC || P.ver == VER_GS; P.fd_r = filtre(P.fd_r, fd ? borner(P.gite_cde - e.gite - 0.8 * e.w.x * DEG, -30, 30) : 0, axe ? 0.35 : 0.2, dt);
	P.fd_t = filtre(P.fd_t, fd ? (A.sol && P.to() ? (cas > 110 ? 12 : 0) - e.assiette : borner(g - e.pente - 0.9 * e.w.z * DEG, -10, 10)) : 0, axe ? 0.45 : 0.3, dt);

	// ---- gouvernes
	double k = adouci(e.q) * borner(2600 / std::max(e.q, 800.0), 0.6, 2.2);
	if (P.ap) {
		double p_but = borner((P.gite_cde - e.gite) * 0.7, -6, 6), p = e.w.x * DEG;
		P.i_gau = borner(P.i_gau + (p_but - p) * 0.35 * k * dt, -8, 8);
		A.pa_gau = borner(P.i_gau + (p_but - p) * 0.9 * k + p_but * 0.35 * k, -20, 20);
		double gd = borner((g - e.pente) * 0.7, -2.2, 2.2);                             // °/s de pente voulus
		double lim = nz_dispo * 0.22 * G0 / V * DEG; gd = borner(gd, -lim, lim);
		double ph = e.gite * RAD, q_but = gd * cos(ph) + G0 / V * DEG * (sin(ph) * sin(ph) / std::max(0.5, cos(ph))), qz = e.w.z * DEG;
		P.i_prof = borner(P.i_prof + (q_but - qz) * 2.2 * k * dt, -14, 14);
		A.pa_prof = borner(P.i_prof + (q_but - qz) * 1.9 * k, -16, 16);
		ECRIRE("PA_TRIM", fabs(P.i_prof) > 0.25 * k + 0.1 ? borner(P.i_prof * 0.8, -1, 1) : 0);
		static double st = A.stab; double ds = A.stab - st; st = A.stab; if (fabs(ds) < 0.05) P.i_prof -= ds * 2.32; // le stabilisateur prend le relais de la profondeur sans secouer l'avion
	} else { A.pa_prof = vers(A.pa_prof, 0, 4 * dt); A.pa_gau = vers(A.pa_gau, 0, 8 * dt); P.i_prof = P.i_gau = 0; ECRIRE("PA_TRIM", 0); }

	ECRIRE("PA_ENGAGE", P.ap);
	if (A.sol && A.t_sol > 2 && !P.to()) { P.lat = P.ver = 0; P.arme_loc = P.arme_gs = false; if (A.e.sol > 5) P.fd1 = P.fd2 = false; }
	// ---- manettes automatiques
	if (P.at && (!A.dc_sec || !bord.air() || (A.gaz_bouge[0] && A.gaz_bouge[1]))) P.at = false;   // au décollage, seul un vrai recul des gaz compte (dcs_entrees.h)
	if (!P.at) A.gaz_bouge[0] = A.gaz_bouge[1] = false;
	if (P.at) {
		static double lent = 0; double L = (A.levier[0] + A.levier[1]) / 2, but_l = L; bool plein = P.plein() && !P.trop_vite, mini = P.mini();
		if (P.ver == VER_ALTS || P.ver == VER_ALT || P.ver == VER_GS || P.ver == VER_VS || P.ver == VER_PIT) P.at_poussee = false;
		bool fond = P.to() && !P.trop_vite; if (fond) but_l = 1; else if (plein) but_l = 0.92; else if (mini) but_l = cas < consigne_cas() - 8 ? 0.3 : 0.0;
		else {                                       // poussée qu'il faut pour rejoindre la vitesse en douceur, puis manette qui la donne
			double a = borner((vc - cas) / KT * 0.10, -0.7, 0.7); lent = filtre(lent, a - P.vdot, 0.5, dt);
			double T = A.m[0].brute + A.m[1].brute + e.masse * lent * 0.8, nm = (A.m[0].tourne ? 1 : 0) + (A.m[1].tourne ? 1 : 0), part = borner(T / std::max(1.0, nm * poussee_max()), 0.0, 1);
			double n1 = N1_RAL + (100 - N1_RAL) * pow(std::max(0.0, (part - 0.04) / 0.96), 1 / 1.9), ral = N1_RAL + borner(e.alt / 12000 * 22, 0, 26), maxi = borner(98 + (288 - e.temp) * 0.06, 90, 101);
			but_l = borner(pow(borner((n1 - ral) / (maxi - ral), 0, 1), 1.25), 0, 0.97); }
		if (e.hsol < 15 && !P.to() && !A.sol && A.jambe[1] > 0.9) but_l = 0;                 // réduction à l'arrondi
		if (A.sol && !P.to()) { but_l = 0; if (A.t_sol > 3) P.at = false; }
		for (int i : {0, 1}) A.levier[i] = vers(A.levier[i], borner(but_l + (plein || mini || fond ? 0 : A.levier[i] - L), 0, 1), dt * (fond ? 0.35 : 0.14));
	}
}
