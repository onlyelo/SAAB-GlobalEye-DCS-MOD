// Tout ce que les écrans, la VTH et les voyants affichent. Les scripts du poste ne font que dessiner ces valeurs.
#pragma once
#include "alertes.h"
#include "souplesse.h"

inline double v_dec(double cz) { return sqrt(2 * A.e.masse * G0 / (1.225 * SURF * cz)) * KT; }   // vitesse de décrochage pour ce Cz
inline void ecrans_alimentes() {
	bool dcs = A.dc_sec, dc1 = A.dc[0], dc2 = A.dc[1], f = A.fige && A.depart; bool g = dc1 || f, d = dc2 || f, s = dcs || f;
	ECRIRE("ALIM_BARRE_SEC", s); ECRIRE("ALIM_BARRE_1", g); ECRIRE("ALIM_BARRE_2", d); ECRIRE("ALIM_MISSION", LIRE("MISSION_ALIM") > 0.5 || f);
}
inline void sorties() {
	Etat& e = A.e; const bool bouche = A.protege[SOL_SONDES]; double cas = bouche ? 0 : e.cas * KT, ra = std::max(0.0, e.hsol * FT);   // caches de sondes en place : aucune vitesse air
	ecrans_alimentes();
	// ---- pilotage
	ECRIRE("S_CAS", std::max(cas, 0.0)); ECRIRE("S_MACH", bouche ? 0 : e.mach); ECRIRE("S_TAS", bouche ? 0 : e.tas * KT); ECRIRE("S_SOL", e.sol * KT); ECRIRE("S_TAS_KMH", bouche ? 0 : e.tas * 3.6); ECRIRE("S_SOL_KMH", e.sol * 3.6);
	ECRIRE("S_ALT", P.alt_baro); ECRIRE("S_VS", e.vz * FT * 60); ECRIRE("S_TANG", e.assiette * RAD); ECRIRE("S_ROULIS", e.gite * RAD); ECRIRE("S_CAP", P.cap_mag * RAD); ECRIRE("S_CAP_DEG", P.cap_mag);
	ECRIRE("S_AOA", A.sol && e.tas < 25 ? 0 : e.alpha * DEG); ECRIRE("S_PENTE", (e.sol > 15 ? e.pente : 0) * RAD); ECRIRE("S_DERIVE", (e.sol > 15 ? angle180(e.route - e.cap) : 0) * RAD); ECRIRE("S_ROUTE", angle360(e.route - e.cap + P.cap_mag));
	static double bille = 0; bille = filtre(bille, A.sol && e.sol < 5 ? 0 : borner(-e.beta * DEG / 5, -1, 1), 0.3, 0.02); ECRIRE("S_BILLE", bille);
	ECRIRE("S_RA", ra); ECRIRE("S_RA_VU", ra < 2500); ECRIRE("S_TEND", borner(P.vdot * KT * 10, -60, 60)); ECRIRE("S_ACC", P.vdot / G0); ECRIRE("S_POT", P.pot * RAD); ECRIRE("S_NZ", e.nz);
	double cz = cz_max(), vs1 = v_dec(cz) * sqrt(std::max(1.0, e.nz)); ECRIRE("S_VMO", vmo()); ECRIRE("S_VSW", A.sol ? 0 : vs1 * 1.03); ECRIRE("S_VLS", A.sol ? 0 : vs1 * 1.2); ECRIRE("S_ALPHA_MAX", A.alpha_max);
	double vr = std::max(105.0, v_dec(1.85) * 1.06), v1 = vr - 4, v2 = vr + 9, vref = v_dec(2.45) * 1.23;
	ECRIRE("S_V1", round(v1)); ECRIRE("S_VR", round(vr)); ECRIRE("S_V2", round(v2)); ECRIRE("S_VREF", round(vref)); ECRIRE("S_VVUES", A.sol || A.t_vol < 60 ? 1 : A.volets > 2 ? 2 : 0);
	ECRIRE("S_SOL_VOL", A.sol);
	// ---- consignes et modes
	ECRIRE("S_SEL_VIT", consigne_cas()); ECRIRE("S_SEL_IAS", P.vit); ECRIRE("S_SEL_MACH", P.mach); ECRIRE("S_EN_MACH", P.en_mach); ECRIRE("S_VIT_FMS", !P.vit_man); ECRIRE("S_SEL_ALT", P.alt); ECRIRE("S_EN_METRES", CDE("PA_ALT_UNITE") > 0.05); ECRIRE("S_SEL_ALT_M", round(P.alt / FT)); ECRIRE("S_ALT_M", round(P.alt_baro / FT / 5) * 5); ECRIRE("S_SEL_CAP", P.cap < 0.5 ? 360 : P.cap); ECRIRE("S_SEL_CAP_RAD", P.cap * RAD); ECRIRE("S_SEL_VS", P.vs); ECRIRE("S_CRS1", P.crs1 < 0.5 ? 360 : P.crs1); ECRIRE("S_CRS2", P.crs2 < 0.5 ? 360 : P.crs2);
	ECRIRE("S_QNH", P.qnh); ECRIRE("S_STD", P.std); ECRIRE("S_MINIMA", P.minima_baro ? P.mda : P.minima); ECRIRE("S_MINIMA_BARO", P.minima_baro); ECRIRE("S_MINIMA_VU", !A.sol && (P.minima_baro ? P.alt_baro < P.mda : ra < P.minima) && A.t_vol > 40);
	bool fd = (P.fd1 || P.fd2) && P.ver && P.lat && bord.att(); ECRIRE("S_FD", fd);
	// directeur de vol de chaque côté ; réversion : ce côté montre celui de l'autre
	{ bool g = fd && (OUI("FD_REVERSION_G") ? P.fd2 : P.fd1), d = fd && (OUI("FD_REVERSION_D") ? P.fd1 : P.fd2), cote = OUI("REV_ECRAN_G");
		// ILS reçu mais aucun mode choisi : la croix ne suivrait que l'inclinaison et la pente du moment, pas la piste ; on ne garde que les losanges
		if (LIRE("ILS_VU") > 0.5 && !P.ap && P.lat == LAT_ROLL && P.ver == VER_PIT && !P.arme_loc && !P.arme_gs) g = d = false;
		ECRIRE("S_FD_G", g); ECRIRE("S_FD_D", d); ECRIRE("S_FD_B", cote ? g : d);
		double c1 = P.crs1 < 0.5 ? 360 : P.crs1, c2 = P.crs2 < 0.5 ? 360 : P.crs2; ECRIRE("S_CRS_G", c1); ECRIRE("S_CRS_D", c2); ECRIRE("S_CRS_B", cote ? c1 : c2); } ECRIRE("S_FD_T", P.fd_t * RAD); ECRIRE("S_FD_R", P.fd_r * RAD);
	ECRIRE("S_AP", P.ap); ECRIRE("S_AT", P.at); ECRIRE("S_YD", A.yd > 0.5); ECRIRE("S_AP_ALERTE", e.t - P.coupure_t < 4 && P.coupure_t > 0 && fmod(e.t, 0.6) < 0.35);
	auto txt = [](Param& p, const char* t) { p.ecrire(*t ? t : " "); };
	txt(PARAM("S_FMA_LAT"), NOM_LAT[P.lat]); txt(PARAM("S_FMA_VER"), P.ver == VER_VNAV ? NOM_VN[P.vn] : NOM_VER[P.ver]); txt(PARAM("S_FMA_LAT_ARME"), P.arme_loc ? "LOC" : ""); txt(PARAM("S_FMA_VER_ARME"), P.arme_gs ? "GS" : (P.ver == VER_FLC || P.ver == VER_VS || P.ver == VER_VNAV || P.ver == VER_PIT || P.to()) ? "ALTS" : "");
	bool plein = P.at && P.plein() && !P.trop_vite, mini = P.at && P.mini();
	txt(PARAM("S_FMA_AT"), !P.at ? "" : plein ? "THRUST" : mini ? "IDLE" : P.en_mach ? "MACH" : "SPEED");
	ECRIRE("VOY_PA_AP", P.ap); ECRIRE("VOY_PA_AT", P.at); ECRIRE("VOY_PA_YD", A.yd > 0.5); ECRIRE("VOY_PA_FD1", P.fd1); ECRIRE("VOY_PA_FD2", P.fd2);
	ECRIRE("VOY_PA_HDG_SEL", P.lat == LAT_HDG); ECRIRE("VOY_PA_NAV", P.lat == LAT_NAV); ECRIRE("VOY_PA_APPR", P.arme_loc || P.lat == LAT_LOC || P.ver == VER_GS); ECRIRE("VOY_PA_VS", P.ver == VER_VS); ECRIRE("VOY_PA_ALT_HOLD", P.ver == VER_ALT || P.ver == VER_ALTS); ECRIRE("VOY_PA_FLC", P.ver == VER_FLC); ECRIRE("VOY_PA_VNAV", P.ver == VER_VNAV); ECRIRE("VOY_PA_BANK", P.demi); ECRIRE("VOY_PA_SPD_MAN", P.vit_man);
	// ---- moteurs
	static const char* C[2] = {"_G", "_D"}; static Param* pm[2][14] = {};
	static const char* N[14] = {"S_N1", "S_N2", "S_ITT", "S_FF", "S_HUILE_P", "S_HUILE_T", "S_VIB", "S_N1_CDE", "S_INV", "S_MARCHE", "S_LEVIER", "S_DEM", "S_FEU", "S_ENG_ETAT"};
	for (int i : {0, 1}) { Moteur& m = A.m[i]; double v[14] = {m.n1, m.n2, m.itt, m.debit * 3600, m.huile_p, m.huile_t, m.vib, m.n1_cde, m.inv, (double)m.tourne, A.levier[i], (double)m.demarreur, (double)m.feu, m.tourne ? (m.n2 < N2_RAL - 3 ? 1.0 : 2.0) : 0.0};
		for (int k = 0; k < 14; k++) { if (!pm[i][k]) pm[i][k] = &param(std::string(N[k]) + C[i]); pm[i][k]->ecrire(v[k]); } }
	double n1max = borner(98 + (288 - e.temp) * 0.06, 90, 101); ECRIRE("S_N1_MAX", n1max); ECRIRE("S_POUSSEE", (A.m[0].poussee + A.m[1].poussee) / 1000);
	ECRIRE("S_APU", A.apu); ECRIRE("S_APU_EGT", A.apu_itt);
	// ---- carburant, volets, train
	ECRIRE("S_CARB", total_carb()); static Param* pc[4]; for (int i = 0; i < 4; i++) { if (!pc[i]) pc[i] = &param("S_CARB" + std::to_string(i + 1)); pc[i]->ecrire(A.carb[i]); }
	ECRIRE("S_CONSO", A.conso * 3600); ECRIRE("S_MASSE", e.masse); ECRIRE("S_AUTONOMIE", A.conso > 0.01 ? borner(total_carb() / A.conso / 3600, 0, 20) : 0);
	ECRIRE("S_POMPE_C1", A.pompe_c[0]); ECRIRE("S_POMPE_C2", A.pompe_c[1]);
	ECRIRE("S_VOLETS", A.volets); ECRIRE("S_VOLETS_CDE", CRANS_VOLETS[A.cran]); ECRIRE("S_BECS", A.becs); ECRIRE("S_SPO_G", A.spo_g); ECRIRE("S_SPO_D", A.spo_d); ECRIRE("S_STAB", A.stab); ECRIRE("S_TRIM_R", A.trim_g); ECRIRE("S_TRIM_L", A.trim_d);
	ECRIRE("S_PROF", A.prof); ECRIRE("S_GAU", A.gau); ECRIRE("S_DIR", A.dir);
	static Param* pt[3]; for (int i = 0; i < 3; i++) { if (!pt[i]) pt[i] = &param("S_TRAIN" + std::to_string(i + 1)); pt[i]->ecrire(A.jambe[i]); }
	ECRIRE("S_FREIN_G", A.frein[0]); ECRIRE("S_FREIN_D", A.frein[1]); ECRIRE("S_PEDALE_FREIN_G", A.pedale[0]); ECRIRE("S_PEDALE_FREIN_D", A.pedale[1]); ECRIRE("S_FREIN_TG", A.frein_t[0]); ECRIRE("S_FREIN_TD", A.frein_t[1]); ECRIRE("S_ROUE", A.roue);
	// ---- électricité, hydraulique, air
	static Param* pe[4][3]; for (int i = 0; i < 4; i++) { if (!pe[i][0]) { auto s = std::to_string(i + 1); pe[i][0] = &param("S_AC" + s); pe[i][1] = &param("S_GEN" + s); pe[i][2] = &param("S_CHARGE" + s); } pe[i][0]->ecrire(A.ac[i]); pe[i][1]->ecrire(A.gen[i]); pe[i][2]->ecrire(A.charge[i]); }
	ECRIRE("S_AC_SEC", A.ac_sec); ECRIRE("S_DC1", A.dc[0]); ECRIRE("S_DC2", A.dc[1]); ECRIRE("S_DC_SEC", A.dc_sec); ECRIRE("S_GEN_APU", A.gen_apu); ECRIRE("S_EXT", A.ext); ECRIRE("S_RAT", A.rat); ECRIRE("S_RAT_GEN", A.rat_gen); ECRIRE("S_BAT1", A.bat[0] * 100); ECRIRE("S_BAT2", A.bat[1] * 100); ECRIRE("S_BAT_V", A.volt_bat);
	static Param* ph[3][2]; for (int i = 0; i < 3; i++) { if (!ph[i][0]) { ph[i][0] = &param("S_HYD_P" + std::to_string(i + 1)); ph[i][1] = &param("S_HYD_Q" + std::to_string(i + 1)); } ph[i][0]->ecrire(round(A.hyd[i] * 14.5038 / 10) * 10); ph[i][1]->ecrire(A.hyd_q[i] * 100); }
	static Param* pp[6]; for (int i = 0; i < 6; i++) { if (!pp[i]) pp[i] = &param("S_HYD_POMPE" + std::to_string(i + 1)); pp[i]->ecrire(A.pompe[i] && !A.pompe_panne[i]); }
	ECRIRE("S_AIR_G", A.air[0]); ECRIRE("S_AIR_D", A.air[1]); ECRIRE("S_PACK_G", A.pack[0]); ECRIRE("S_PACK_D", A.pack[1]); ECRIRE("S_CAB_ALT", A.cab_alt * FT); ECRIRE("S_CAB_VS", A.cab_vs * FT * 60); ECRIRE("S_CAB_DP", A.cab_dp);
	ECRIRE("S_TEMP_POSTE", A.temp_cab[0]); ECRIRE("S_TEMP_MISSION", A.temp_cab[1]); ECRIRE("S_TEMP_ARRIERE", A.temp_cab[2]); ECRIRE("S_TEMP_REPOS", A.temp_cab[3]);
	ECRIRE("S_SAT", e.temp - 273.15); ECRIRE("S_TAT", e.temp * (1 + 0.2 * e.mach * e.mach) - 273.15);
	double vn = e.vent.x, ve = e.vent.z, vf = sqrt(vn * vn + ve * ve); ECRIRE("S_VENT", vf * KT); ECRIRE("S_VENT_DE", vf > 0.5 ? angle360(atan2(-ve, -vn) * DEG - e.cap + P.cap_mag) : 0); ECRIRE("S_VENT_REL", vf > 0.5 ? -angle180(atan2(ve, vn) * DEG - e.cap) * RAD : 0);
	// ---- voyants du poste
	#define PANNE(nom, k) ECRIRE("VOY_" nom, k)
	PANNE("GENERATEUR_1", A.gen[0]); PANNE("GENERATEUR_2", A.gen[1]); PANNE("GENERATEUR_3", A.gen[2]); PANNE("GENERATEUR_4", A.gen[3]); PANNE("GENERATEUR_APU", A.gen_apu); PANNE("SERVITUDE_EXT_AC", A.ext); PANNE("RAT", A.rat > 0.99);
	PANNE("DEMARRAGE_G", A.m[0].demarreur); PANNE("DEMARRAGE_D", A.m[1].demarreur);
	bool ef = OUI("ESSAI_FEU"); PANNE("EXTINCTEUR_MOTEUR_G", A.m[0].feu || ef); PANNE("EXTINCTEUR_MOTEUR_D", A.m[1].feu || ef); PANNE("EXTINCTEUR_APU", A.apu_feu || ef); PANNE("EXTINCTEUR_BOUTEILLE", LIRE("BOUTEILLES") > 0.5 && (A.m[0].coupe || A.m[1].coupe || OUI("EXTINCTEUR_APU")));
	PANNE("TRAIN_SECOURS", OUI("TRAIN_SECOURS")); PANNE("SERVITUDE_MISSION", LIRE("MISSION_ALIM") > 0.5);
	ECRIRE("GAZ_G_VU", A.levier[0]); ECRIRE("GAZ_D_VU", A.levier[1]); ECRIRE("MANCHE_T", A.tangage); ECRIRE("MANCHE_R", A.roulis); ECRIRE("MANCHE_L", A.lacet);
	ECRIRE("COURANT", A.dc_sec);
	sorties_poste();
}
// pièces mobiles extérieures
inline void arguments(float* d, size_t n) {
	auto s = [&](size_t i, double v) { if (i < n) d[i] = (float)v; }; double t = A.e.t;
	s(0, A.jambe[0]); s(5, A.jambe[1]); s(3, A.jambe[2]); s(2, borner(A.roue / 65, -1, 1));
	const size_t AM[3] = {1, 6, 4}; for (int i = 0; i < 3; i++) { if (AM[i] < n) A.arg_susp[i] = d[AM[i]]; s(AM[i], borner(1 - A.susp[i], -0.4, 1)); } // le jeu donne une fraction de course ; sur ce modèle : 1 = détendu, 0 = course pleine
	double v = A.volets / 30; s(9, v); s(10, v); s(13, A.becs); s(14, A.becs);
	// sur le modèle, 1 lève l'aileron gauche et baisse le droit, et 1 met la gouverne de direction à gauche : signe inverse du nôtre
	s(11, borner(-A.gau / 25, -1, 1)); s(12, borner(-A.gau / 25, -1, 1)); s(15, borner(A.prof / 20, -1, 1)); s(16, borner(A.prof / 20, -1, 1)); s(17, borner(-A.dir / 30, -1, 1)); s(1723, borner(A.stab / 12, -1, 1)); for (int i : {0, 1}) { s(1721 + i, borner(ailes[i].x / AILE_COURSE, -1, 1)); s(1726 + i, borner(queue[i].x / QUEUE_COURSE, -1, 1)); } s(120, A.spo_d); s(123, A.spo_g);
	static double r[2] = {}, a[3] = {}, av = 0; double dt = borner(t - av, 0, 0.2); av = t;
	for (int i : {0, 1}) { r[i] = fmod(r[i] + A.m[i].n1 / 100 * 7.3 * dt, 1); s(1700 + i, r[i]); }
	const double R[3] = {0.27, 0.43, 0.43}; for (int i = 0; i < 3; i++) { a[i] = fmod(a[i] + A.vroue[i] / (2 * PI * R[i]) * dt, 1); if (a[i] < 0) a[i] += 1; }
	s(101, a[0]); s(102, a[2]); s(103, a[1]);
	s(1724, bord.essuie[0]); s(1725, bord.essuie[1]);
	for (int i : {0, 1, 2}) s(1728 + i, A.protege[i]);   // protections au sol : sondes, moteurs, cales
}
