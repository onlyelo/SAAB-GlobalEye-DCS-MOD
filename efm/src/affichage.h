// Positions prêtes à dessiner pour les écrans et la VTH (E_*, H_*) : calculées ici pour bouger sans à-coups.
#pragma once
#include "sorties.h"
#include "piste.h"
#include "relief.h"
inline void affichage() {
	Etat& e = A.e; double cas = A.protege[SOL_SONDES] ? 0 : std::max(0.0, e.cas * KT), alt = P.alt_baro, PV = 5, PA = 0.42, PXR = 15 * DEG;
	auto lim = [](double v, double m) { return borner(v, -m, m); };
	double tang = e.assiette * RAD, gite = e.gite * RAD, pente = (e.sol > 15 ? e.pente : 0) * RAD, der = (e.sol > 15 ? angle180(e.route - e.cap) : 0) * RAD, cg = cos(gite), sg = sin(gite);
	ECRIRE("E_TANG", tang); ECRIRE("E_GITE_FORTE", fabs(e.gite) > 35);
	// ---- vitesse
	double vls = LIRE("S_VLS"), vsw = LIRE("S_VSW"), vm = vmo();
	ECRIRE("E_CAS", std::max(40.0, cas)); ECRIRE("E_CAS_DIZ", floor(cas / 10)); ECRIRE("E_CAS_UNI", fmod(cas, 10)); ECRIRE("E_CAS_ETAT", cas > vm + 2 || (!A.sol && cas < vsw) ? 2 : !A.sol && cas < vls ? 1 : 0);
	auto yv = [&](double v) { return lim((cas - v) * PV, 400); };
	ECRIRE("E_VMO_Y", yv(vm)); ECRIRE("E_VLS_Y", yv(vls)); ECRIRE("E_VSW_Y", yv(vsw)); ECRIRE("E_SEL_VIT_Y", lim((cas - consigne_cas()) * PV, 238));
	ECRIRE("E_V1_Y", yv(LIRE("S_V1"))); ECRIRE("E_VR_Y", yv(LIRE("S_VR"))); ECRIRE("E_V2_Y", yv(LIRE("S_V2"))); ECRIRE("E_VREF_Y", yv(LIRE("S_VREF")));
	double te = LIRE("S_TEND"); ECRIRE("E_TEND_HAUT", te > 1.5 && cas > 45); ECRIRE("E_TEND_BAS", te < -1.5 && cas > 45);
	ECRIRE("E_DECRO", !A.sol && e.hsol > 10 && A.alpha_max > 0 && e.alpha * DEG > A.alpha_max - 0.5);
	// ---- altitude
	double b = floor(alt / 200) * 200; ECRIRE("E_ALT_RESTE", alt - b); static Param* pa[8]; for (int i = 0; i < 8; i++) { if (!pa[i]) pa[i] = &param("E_ALT_" + std::to_string(i + 1)); pa[i]->ecrire(b + (i - 3) * 200); }
	ECRIRE("E_ALT_CENT", floor(alt / 100)); ECRIRE("E_ALT_DIZ", (alt - floor(alt / 100) * 100) / 20); ECRIRE("E_SEL_ALT_Y", lim((alt - P.alt) * PA, 238)); ECRIRE("E_ALT_10", round(alt / 10) * 10);
	double vs = P.vs_f * 60; ECRIRE("E_VS_SENS", vs > 40 ? 1 : vs < -40 ? -1 : 0); ECRIRE("E_VS_Y", -(vs < 0 ? -1 : 1) * sqrt(std::min(4400.0, fabs(vs)) / 4000) * 210); ECRIRE("E_VS_GRAND", fabs(vs) >= 100); ECRIRE("E_VS_TXT", round(fabs(vs) / 50) * 50); ECRIRE("E_VS_SIGNE", round(vs / 50) * 50);
	double ra = std::max(0.0, e.hsol * FT); ECRIRE("E_RA", ra > 200 ? round(ra / 10) * 10 : ra > 50 ? round(ra / 5) * 5 : round(ra));
	// ---- directeur de vol, vecteur vitesse (écran : x à droite, y vers le bas)
	ECRIRE("E_FD_Y", lim(-P.fd_t * RAD * PXR, 190)); ECRIRE("E_FD_X", lim(P.fd_r * 5, 125));
	double dv = pente - tang; ECRIRE("E_VECTEUR", e.sol * KT > 40); ECRIRE("E_FPV_X", lim((der * cg - dv * sg) * PXR, 190)); ECRIRE("E_FPV_Y", lim(-(der * sg + dv * cg) * PXR, 210));
	ECRIRE("E_SEL_MACH100", round(P.mach * 100)); ECRIRE("E_VS_MODE", P.ver == VER_VS);
	// ---- ILS et rose
	bool ils = LIRE("ILS_VU") > 0.5, src = ils && (LIRE("ILS_FMS") > 0.5 || P.arme_loc || P.lat == LAT_LOC || P.ver == VER_GS); double mag = LIRE("NAV_ECART_MAG"), loc = LIRE("ILS_LOC"), gs = LIRE("ILS_GS");
	ECRIRE("E_ILS", ils); ECRIRE("E_SOURCE_ILS", src); ECRIRE("E_LOC", lim(-loc / 2.5, 1.15)); ECRIRE("E_GS", lim(gs / 0.7, 1.15)); ECRIRE("E_ILS_NM", LIRE("ILS_DIST") / 1852);
	auto t360 = [](double a) { a = round(angle360(a)); return a < 1 ? 360.0 : a; };
	double ci = angle360(LIRE("ILS_CAP") + mag), cn = angle360(LIRE("NAV_AXE") + mag); ECRIRE("E_ILS_CAP", t360(ci)); ECRIRE("E_DTK", t360(cn)); ECRIRE("E_CAP", t360(P.cap_mag));
	ECRIRE("E_BUG_CAP", angle180(P.cap_mag - P.cap) * RAD); ECRIRE("E_ROUTE_SOL", -der);
	ECRIRE("E_CDI_VU", src || LIRE("NAV_POINT") > 0.5); ECRIRE("E_CDI_ROT", angle180(P.cap_mag - (src ? ci : cn)) * RAD); ECRIRE("E_CDI", lim(src ? -loc / 1.25 : -LIRE("NAV_XTK") / 1852, 2.3));
	// ---- moteurs : aiguilles (radians, sens des aiguilles d'une montre négatif)
	const double A0 = 260 * RAD; double nm = LIRE("S_N1_MAX");
	static Param* pm[2][3]; for (int i : {0, 1}) { if (!pm[i][0]) { std::string c = i ? "_D" : "_G"; pm[i][0] = &param("E_N1" + c); pm[i][1] = &param("E_ITT" + c); pm[i][2] = &param("E_N1C" + c); } pm[i][0]->ecrire(-borner(A.m[i].n1 / 110, 0, 1) * A0); pm[i][1]->ecrire(-borner(A.m[i].itt / 1000, 0, 1) * A0); pm[i][2]->ecrire(-borner(A.m[i].n1_cde / 110, 0, 1) * A0); }
	ECRIRE("E_N1_MAX", -borner(nm / 110, 0, 1) * A0);
	// ---- VTH : tout est en milliradians autour de l'axe de l'avion, x à droite, y vers le haut
	double fx = (der * cg - dv * sg) * 1000, fy = (der * sg + dv * cg) * 1000, LX = 210, LY = 200;
	ECRIRE("H_TANG", tang * 1000); ECRIRE("H_FPV_X", lim(fx, LX)); ECRIRE("H_FPV_Y", borner(fy, -LY, LY)); ECRIRE("H_FPV_LIM", fabs(fx) > LX || fabs(fy) > LY);
	double gx = P.fd_r * RAD * 160, gy = P.fd_t * RAD * 1000; ECRIRE("H_FD_X", lim(lim(fx, LX) + lim(gx, 60), LX)); ECRIRE("H_FD_Y", borner(borner(fy, -LY, LY) + lim(gy, 90), -LY, LY));
	ECRIRE("H_ACC", lim(P.vdot / G0 * 1000 * 0.5, 60)); ECRIRE("H_VIT_ERR", lim((cas - consigne_cas()) * 1.6, 32)); ECRIRE("H_VIT_HAUT", cas - consigne_cas() > 1); ECRIRE("H_VIT_BAS", cas - consigne_cas() < -1);
	ECRIRE("H_CAP", e.cap * RAD * 1000); double base = floor(P.cap_mag / 5) * 5; ECRIRE("H_CAP_RESTE", -(P.cap_mag - base) * RAD * 1000); static Param* pc[11]; for (int i = 0; i < 11; i++) { if (!pc[i]) pc[i] = &param("H_CAP_" + std::to_string(i + 1)); double v = angle360(floor(P.cap_mag / 10) * 10 + (i - 5) * 10); pc[i]->ecrire(v < 1 ? 36 : v / 10); }
	ECRIRE("H_CAP_RESTE10", -(P.cap_mag - floor(P.cap_mag / 10) * 10) * RAD * 1000); ECRIRE("H_BUG_CAP", lim(angle180(P.cap - P.cap_mag) * RAD * 1000, 150));
	// piste dessinée sur le monde réel, repères de pente à 3°
	piste_synthetique(); relief_synthetique(tang, cg, sg, PXR);
	// rubans de la VTH : vitesse de 10 en 10, altitude de 500 en 500 ; incidence de 0 à 1 ; limite du prochain cran de volets
	{ double bv = floor(cas / 10) * 10, ba = floor(alt / 500) * 500, inc = A.sol || A.alpha_max < 1 ? 0 : borner(e.alpha * DEG / A.alpha_max, 0, 1); ECRIRE("H_VIT_RESTE", cas - bv); ECRIRE("H_ALT_RESTE", alt - ba);
		static Param *pv[11], *pl[4]; char t[8]; for (int i = 0; i < 11; i++) { if (!pv[i]) pv[i] = &param("H_VIT_" + std::to_string(i + 1)); double v = bv + (i - 5) * 10; snprintf(t, sizeof t, v < 30 ? " " : "%.0f", v); pv[i]->ecrire((const char*)t); }
		for (int i = 0; i < 4; i++) { if (!pl[i]) pl[i] = &param("H_ALT_" + std::to_string(i + 1)); pl[i]->ecrire(ba + (i - 1) * 500); }
		ECRIRE("H_INC", !A.sol && e.sol > 15); ECRIRE("H_INC_ROT", -inc * 90 * RAD); snprintf(t, sizeof t, inc >= 1 ? "1.00" : ".%02d", (int)(inc * 100)); PARAM("H_INC_T").ecrire((const char*)t);
		const double VFE[4] = {225, 210, 185, 0}; double vfe = A.cran < 3 ? VFE[A.cran] : 0; ECRIRE("H_VFE", vfe); ECRIRE("H_VFE_VU", vfe > 0 && !A.sol && cas < 260); }
	ECRIRE("H_PENTE3", ils && !A.sol && (P.arme_loc || P.lat == LAT_LOC || P.ver == VER_GS || A.volets > 10));
}
