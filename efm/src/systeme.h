// Ordre des calculs à chaque pas, dégâts, pannes, départs. Rien ici ne dépend de DCS : le banc d'essai utilise le même code.
#pragma once
#include "affichage.h"
#include "dcs_entrees.h"

struct Coeur { double w = -1, x = 0, y = 0, z = 0; };
extern bool equilibre_a_faire; extern bool susp_connue;

// Réglage de décollage : avion équilibré vers 150 kt, volets 16, poussée de décollage (banc : trim). À 4° il cabrait fort dès 180 kt (Luke, 29/12/2026).
inline double stab_decollage() { return borner(2.0 + (MASSE_VIDE + total_carb() - 32000) / 9000, 1.5, 3.5); }
inline void remise_a_zero(int depart) {
	bool sl = A.sans_limite, im = A.immortel; double c[4]; std::copy(A.carb, A.carb + 4, c); Etat e = A.e; double axe[2] = {A.gaz_axe[0], A.gaz_axe[1]};
	A = Avion(); P = Pilote(); bord = Poste(); std::copy(c, c + 4, A.carb); A.sans_limite = sl; A.immortel = im; A.e = e; A.e.t = 0; A.gaz_axe[0] = axe[0]; A.gaz_axe[1] = axe[1];
	for (Aile& a : ailes) { a = Aile(); a.x = depart == 2 ? 0.5 : 0; }
	A.depart = depart; A.fige = true; partie++; poste_pret = false;
	if (depart) for (int i : {0, 1}) { Moteur& m = A.m[i]; m.tourne = true; m.n1 = N1_RAL; m.n2 = N2_RAL; m.itt = 450; m.huile_p = 54; m.huile_t = 90; A.gen[2 * i] = A.gen[2 * i + 1] = true; A.bp[i] = 1; A.air[i] = 36; }
	for (double& h : A.hyd) h = depart ? 207 : 0;
	if (depart == 2) { for (double& j : A.jambe) j = 0; A.sol = A.sol_g = A.sol_d = A.sol_av = false; A.yd = 1; A.t_vol = 100; equilibre_a_faire = true; }
	else { A.volets = 0; A.stab = stab_decollage(); if (depart) { A.cran = 0; A.yd = 1; } }
	ECRIRE("DEPART", depart); ECRIRE("BOUTEILLES", 2);
}
inline void repos_consignes() {                   // consignes du pilote auto prises sur l'état présent
	P.qnh = round(P.qnh_mer); P.alt_baro = 44330.77 * (1 - pow(A.e.p / (P.qnh * 100), 0.190263)) * FT;
	P.cap = round(P.cap_mag); P.alt = A.depart == 2 ? round(P.alt_baro / 100) * 100 : 5000; P.vit = A.depart == 2 ? round(A.e.cas * KT) : 160; P.qnh = round(P.qnh_mer); P.crs1 = P.crs2 = P.cap;
	if (A.depart == 2 && A.e.alt > 5500) { P.std = true; P.qnh = 1013.25; }
}

// ---- incendies et extincteurs
inline void feux(double dt) {
	static double avant = 0; double b = LIRE("BOUTEILLES"); bool tir = OUI("EXTINCTEUR_BOUTEILLE"), front = tir && avant < 0.5; avant = tir;
	if (front && b > 0) { bool g = A.m[0].coupe, d = A.m[1].coupe, ap = OUI("EXTINCTEUR_APU"); if (g || d || ap) { ECRIRE("BOUTEILLES", b - 1); if (g) A.m[0].feu = false; if (d) A.m[1].feu = false; if (ap) A.apu_feu = false; } }
	for (int i : {0, 1}) if (A.m[i].feu && !A.immortel) { A.m[i].sante = std::max(0.0, A.m[i].sante - dt / 90); if (A.m[i].coupe) { static double r[2] = {}; r[i] += dt; if (r[i] > 25) { r[i] = 0; A.m[i].feu = false; } } }
}
// ---- givre sur les ailes, dans les nuages par temps froid
inline void givre(double dt) {
	static double g = 0; static int p = -1; if (p != partie) { p = partie; g = 0; }
	bool n = LIRE("NUAGE") > 0.5 && A.e.temp < 275 && A.e.temp > 250, ch;
	// SOURCE : air chaud du moteur gauche, des deux, ou du droit. MODE : arrêt, AUTO (le détecteur de givre décide en vol), marche forcée
	double mode = CDE("DEGIVRAGE_MODE"), src = CDE("DEGIVRAGE_SOURCE"); int air = (src < 0.15 && A.air[0] > 20) + (src > 0.05 && A.air[1] > 20);
	ch = !A.fige && air && mode > 0.05 && (OUI("DEGIVRAGE_AILES") || (n && !A.sol) || mode > 0.15); bord.degivre_ailes = ch;
	g = borner(g + (n && !ch ? dt / 420 : -dt / (ch ? (air > 1 ? 25 : 50) : 300)), 0, 1); ECRIRE("GIVRE_AILE", g);
}

// Ce que les pièces abîmées ou perdues enlèvent au vol. Une pièce partie emporte celles qu'elle porte.
// Parts de portance d'une demi-aile (répartition elliptique) : emplanture 45 %, milieu 35 %, bout 20 % ; bras depuis l'axe, en demi-envergures : 0,18, 0,50, 0,83.
inline void bilan_degats() {
	auto v = [](int c) { double k = borner(A.intact[c], 0, 1); return k < 0.02 ? 0.0 : mix(0.8, 1, k); };
	for (int i : {0, 1}) {
		double in = v(35 + i), mi = in > 0 ? v(29 + i) : 0, bout = mi > 0 ? v(23 + i) : 0; if (in <= 0) in = 0.4; else if (mi <= 0) mi = 0.3;   // il reste un moignon
		A.aile[i] = 0.45 * in + 0.35 * mi + 0.20 * bout; A.bascule[i] = 0.25 * (0.45 * 0.18 * (1 - in) + 0.35 * 0.50 * (1 - mi) + 0.20 * 0.83 * (1 - bout));
		A.aileron[i] = bout > 0 ? v(25 + i) : 0; A.bascule_volets[i] = 0.036 * (1 - v(37 + i)) + 0.048 * (1 - v(31 + i));
	}
	double bas = v(41), haut = bas > 0 ? v(39) : 0, st = 0, pr = 0;                                        // empennage en T : sans le haut de la dérive, plus de stabilisateur
	for (int i : {0, 1}) { double in = v(47 + i), ex = in > 0 ? v(45 + i) : 0; st += (0.6 * in + 0.4 * ex) / 2; pr += in > 0 && ex > 0 ? std::min(v(51 + i), v(49 + i)) / 2 : 0; }
	A.empennage = haut > 0 ? st : 0; A.profondeur = haut > 0 ? pr : 0; A.derive = bas <= 0 ? 0.1 : haut <= 0 ? 0.45 : (bas + haut) / 2; A.direction = haut > 0 ? v(53) : 0;
}
inline void degat(int el, double k) {             // k : 1 intact, 0 détruit
	if (A.immortel) return; double p = 1 - k; if (el >= 0 && el < 60) { A.intact[el] = std::min(A.intact[el], k); bilan_degats(); }
	auto fuite = [&](int r) { if (k < 0.7) A.fuite_c[r] = std::max(A.fuite_c[r], p * 3.5); };
	switch (el) {
		case 35: case 29: case 23: fuite(0); if (k < 0.02) A.fuite_c[0] = 40; if (k < 0.5) A.fuite_h[0] = 0.01; break;
		case 36: case 30: case 24: fuite(1); if (k < 0.02) A.fuite_c[1] = 40; if (k < 0.5) A.fuite_h[1] = 0.01; break;
		case 37: case 38: case 31: case 32: if (k < 0.4) A.volets_panne = true; break;
		case 45: case 46: case 47: case 48: case 51: case 52: if (k < 0.5) A.fuite_h[2] = 0.012; break;
		case 11: case 12: { Moteur& m = A.m[el - 11]; m.sante = std::min(m.sante, k); if (k < 0.55) m.feu = true; if (k < 0.7) { A.gen_panne[2 * (el - 11)] = true; } break; }
		case 82: fuite(2); if (k < 0.5) A.fuite_h[2] = 0.015; break;
		case 8: if (k < 0.4) A.jambe_panne[0] = true; break;
		case 15: if (k < 0.4) A.jambe_panne[1] = true; break;
		case 16: if (k < 0.4) A.jambe_panne[2] = true; break;
		case 56: case 57: case 58: case 55: case 100: if (k < 0.5) A.apu_panne = true; break;
	}
}
inline void panne(const std::string& n) {         // pannes choisies dans l'éditeur de mission
	if (n == "moteur_g") A.m[0].sante = 0.1; else if (n == "moteur_d") A.m[1].sante = 0.1; else if (n == "feu_g") A.m[0].feu = true; else if (n == "feu_d") A.m[1].feu = true;
	else if (n == "gen_1") A.gen_panne[0] = true; else if (n == "gen_2") A.gen_panne[1] = true; else if (n == "gen_3") A.gen_panne[2] = true; else if (n == "gen_4") A.gen_panne[3] = true;
	else if (n == "hyd_1") A.fuite_h[0] = 0.02; else if (n == "hyd_2") A.fuite_h[1] = 0.02; else if (n == "hyd_3") A.fuite_h[2] = 0.02; else if (n == "volets") A.volets_panne = true; else if (n == "train") A.jambe_panne[1] = true; else if (n == "carburant") A.fuite_c[0] = 2; else if (n == "apu") A.apu_panne = true;
	else if (n == "irs_1") bord.irs[0].panne = true; else if (n == "irs_2") bord.irs[1].panne = true; else if (n == "irs_3") bord.irs[2].panne = true; else if (n == "adc_1") bord.adc_panne[0] = true; else if (n == "adc_2") bord.adc_panne[1] = true;
}
inline void reparer() { double c[4]; std::copy(A.carb, A.carb + 4, c); for (auto& m : A.m) { m.sante = 1; m.feu = false; } for (int i = 0; i < 4; i++) { A.gen_panne[i] = false; A.fuite_c[i] = 0; } for (int i = 0; i < 3; i++) { A.fuite_h[i] = 0; A.hyd_q[i] = 1; A.jambe_panne[i] = false; } A.volets_panne = A.apu_panne = A.apu_feu = false; std::fill(A.intact, A.intact + 60, 1.0); bilan_degats(); ECRIRE("BOUTEILLES", 2); for (int i = 0; i < 3; i++) { bord.irs[i].panne = bord.adc_panne[i] = false; } for (bool& p : A.pompe_panne) p = false; bord.oxy = bord.oxy_cabine = bord.bat_issues = 1; bord.masques_cabine = bord.impact = false; }

// ---- état de l'avion : axes, vent, angles
inline void etat_quaternion(double x, double y, double z, double w) {
	Etat& e = A.e;
	e.av = {1 - 2 * (y * y + z * z), 2 * (x * y + w * z), 2 * (x * z - w * y)}; e.ht = {2 * (x * y - w * z), 1 - 2 * (x * x + z * z), 2 * (y * z + w * x)}; e.dr = {2 * (x * z + w * y), 2 * (y * z - w * x), 1 - 2 * (x * x + y * y)};
	e.assiette = asin(borner(e.av.y, -1, 1)) * DEG; e.cap = angle360(atan2(e.av.z, e.av.x) * DEG); e.gite = atan2(-e.dr.y, e.ht.y) * DEG;
}
inline void preparer(double dt) {
	Etat& e = A.e; e.dt = dt; e.t += dt; Vec r = e.vs - e.vent; e.vb = {point(r, e.av), point(r, e.ht), point(r, e.dr)};
	e.tas = sqrt(point(r, r)); e.mach = e.tas / std::max(200.0, e.son); e.q = 0.5 * e.rho * e.tas * e.tas;
	e.alpha = e.tas > 1 ? atan2(-e.vb.y, e.vb.x) : 0; e.beta = e.tas > 1 ? asin(borner(e.vb.z / e.tas, -1, 1)) : 0;
	double qc = e.p * (pow(1 + 0.2 * e.mach * e.mach, 3.5) - 1); e.cas = 340.294 * sqrt(5 * (pow(qc / 101325 + 1, 2 / 7.0) - 1)); if (fabs(e.alpha) > 1.2 && e.tas < 30) e.cas = 0;
	e.sol = sqrt(e.vs.x * e.vs.x + e.vs.z * e.vs.z); e.vz = e.vs.y; e.pente = atan2(e.vz, std::max(e.sol, 5.0)) * DEG; if (e.sol > 1) e.route = angle360(atan2(e.vs.z, e.vs.x) * DEG); else e.route = e.cap;
	static Vec va; static int p = -1; if (p != partie) { p = partie; va = e.vs; } Vec ac = (e.vs - va) * (1 / dt); va = e.vs; ac.y += G0; e.nz = filtre(e.nz, borner(point(ac, e.ht) / G0, -3, 6), 0.08, dt);
	ac.y -= G0; e.a.x = filtre(e.a.x, borner(point(ac, e.av), -20, 20), 0.15, dt);
}
inline void systemes(double dt) {
	Etat& e = A.e; static double gele = 0, regler = 0; static int p = -1; if (p != partie) { p = partie; gele = 0; poste_pret = false; }
	if (A.fige) {
		gele += dt; poste_pret = LIRE("POSTE_PRET") > 0.5;
		if ((poste_pret && gele > 0.1) || (gele > 25 && e.t > 25)) { A.fige = false; poste_pret = true; if (A.depart == 1) for (int i : {0, 1}) A.levier[i] = 0; regler = 1; }
	}
	if (regler > 0 && (regler -= dt) <= 0) repos_consignes(); // une seconde plus tard : altitude et cap magnétique sont alors connus
	if (equilibre_a_faire && e.tas > 60 && (fabs(MASSE_VIDE + total_carb() - e.masse) < 300 || e.t > 1)) { equilibrer(); equilibre_a_faire = false; }
	bool s = susp_connue ? (A.sol_g || A.sol_d) : e.hsol < 0.25 && A.jambe[1] > 0.5; A.sol = s;
	if (s) { A.t_sol += dt; A.t_vol = 0; } else { A.t_vol += dt; A.t_sol = 0; }
	for (double& v : A.vroue) if (!susp_connue) v = s ? e.sol : v * 0.99;
	muet = LIRE("INVITE") > 0.5;                    // place d'équipier : les écrans suivent la place 1
	entrees(dt); protections(dt); electrique(dt); hydraulique(dt); carburant(dt); air(dt); moteurs(dt); feux(dt); givre(dt); poste(dt); pilote(dt); commandes(dt); train(dt); alertes(dt); voix(dt);
	static double att = 0; if ((att -= dt) <= 0) { att = 0.012; sorties(); affichage(); }
}
inline void simuler(double dt) {                  // forces et moments, puis systèmes
	forces.clear(); moment = {}; preparer(dt); systemes(dt); aero(dt); souplesse(dt); poussees();
}
