// Commandes de vol, aérodynamique et train. Coefficients choisis pour coller aux chiffres publiés du Global 6500 :
// approche vers 110-120 nœuds, croisière Mach 0,74-0,78 entre 35 000 et 43 000 pieds (le radar dorsal traîne), maximum 850 km/h, environ 1,5 t de carburant à l'heure.
#pragma once
#include "moteurs.h"
#include "energie.h"

struct Force { Vec f, pos; };
extern std::vector<Force> forces; extern Vec moment;
const double CRANS_VOLETS[4] = {0, 6, 16, 30};

// ---------------------------------------------------------------- commandes
inline double courbe(double v) { return 0.55 * v + 0.45 * v * v * v; }
inline double adouci(double q) { return borner(3000 / std::max(q, 1.0), 0.16, 1); }   // les gouvernes braquent moins quand la vitesse monte
// deux canaux de stabilisateur : le 1 sur les barres de secours (coupure gauche), le 2 sur la barre continue 2 (coupure droite). AUTO prend celui qui marche.
inline bool canal_stab(int i) { return i ? !OUI("STAB_COUPURE_D") && (A.dc[1] || A.ac_sec) : !OUI("STAB_COUPURE_G") && (A.ac_sec || A.dc_sec); }
inline bool stab_libre() { double c = CDE("STAB_CANAL"); return (c < 0.15 && canal_stab(0)) || (c > 0.05 && canal_stab(1)); }
inline void commandes(double dt) {
	Etat& e = A.e;
	// flèches du clavier : le manche va doucement jusqu'à mi-course et revient
	static double kt = 0, kr = 0, kl = 0;
	kt = vers(kt, A.c_tan * 0.45, dt * (A.c_tan ? 0.7 : 1.8)); kr = vers(kr, A.c_rou * 0.75, dt * (A.c_rou ? 1.3 : 2.5)); kl = vers(kl, A.c_lac * 0.7, dt * (A.c_lac ? 1.2 : 2.5));
	double ev = bord.eveil;                        // pilote en manque d'oxygène : gestes de plus en plus faibles
	A.tangage = borner(A.m_tan + kt, -1, 1) * ev; A.roulis = borner(A.m_rou + kr, -1, 1) * ev; A.lacet = borner(A.m_lac + kl, -1, 1) * ev;
	// énergie disponible : circuits 1, 2 et 3 en parallèle
	double h = std::max({A.hyd[0], A.hyd[1], A.hyd[2]}) / 207; A.autorite = A.fige ? 1 : borner((h - 0.15) / 0.5, 0, 1);
	double k = adouci(e.q), pas = dt * (4 + 41 * A.autorite), au = A.autorite;
	double prof = courbe(A.tangage) * 20 * k + A.pa_prof, gau = courbe(A.roulis) * 25 * mix(std::min(1.0, k * mix(1, 1.3, borner((e.cas * KT - 150) / 90, 0, 1)) * mix(1, 0.8, borner((e.mach - 0.5) / 0.3, 0, 1))), 1, borner(fabs(A.bascule[0] - A.bascule[1]) / 0.04, 0, 1)) + A.pa_gau;   // roulis : environ 20 à 25 degrés par seconde manche à fond
	// amortisseur de lacet et virage coordonné
	double yd = 0; if (A.yd > 0.5 && !A.sol) { double r_but = e.tas > 40 ? G0 / e.tas * sin(e.gite * RAD) * cos(e.assiette * RAD) : 0; yd = borner((r_but + e.w.y) * DEG * 0.9 + e.beta * DEG * 0.8, -8, 8) * borner(k * 2, 0, 1); }
	double dir = courbe(A.lacet) * 28 * borner(k * 1.15, 0, 1) + yd + A.pa_dir;
	// compensateurs : direct sur le stabilisateur ; les deux coupures gardées l'immobilisent
	double tr = CDE("VOLANT_G_TRIM") + CDE("VOLANT_D_TRIM") - CDE("TRIM_STAB") - CDE("TRIM_STAB_SECOURS") + LIRE("ENT_TRIM_TANGAGE");
	if (LIRE("PA_ENGAGE") > 0.5) tr = LIRE("PA_TRIM");
	if (stab_libre() || A.fige) A.stab = borner(A.stab + borner(tr, -1, 1) * (A.volets > 3 ? 0.45 : mix(0.45, 0.18, borner((e.cas * KT - 200) / 80, 0, 1))) * dt, -2.5, 12);
	A.trim_g = borner(A.trim_g + borner(CDE("TRIM_AILERON") + LIRE("ENT_TRIM_ROULIS"), -1, 1) * 0.8 * dt, -6, 6);
	A.trim_d = borner(A.trim_d + borner(CDE("TRIM_DIRECTION") + LIRE("ENT_TRIM_LACET"), -1, 1) * 1.0 * dt, -8, 8);
	A.pousseur = A.alpha_max > 0 && e.alpha * DEG > A.alpha_max + 0.2 && !A.sol && e.hsol > 60 && (A.dc_sec || A.fige);
	if (A.pousseur) prof = std::min(prof, -4 - borner((e.alpha * DEG - A.alpha_max) * 2, 0, 10));   // pousse d'autant plus que l'aile est au-delà
	A.prof = vers(A.prof, borner(prof, -20, 25) * au, pas); A.gau = vers(A.gau, borner(gau + A.trim_g, -25, 25) * au, pas * 1.3); A.dir = vers(A.dir, borner(dir + A.trim_d, -30, 30) * au, pas);
	// volets et becs : moteurs électriques et hydrauliques, 30° en 18 s
	double lev = CDE("LEVIER_VOLETS"); int cran = lev > 0.83 ? 3 : lev > 0.5 ? 2 : lev > 0.17 ? 1 : 0; if (A.fige) cran = A.cran; A.cran = cran;
	double fv = A.volets_panne ? 0 : borner(std::max(A.hyd[1], A.hyd[2]) / 120, 0, 1) * (A.dc_sec ? 1 : 0); if (A.fige) fv = 1;
	A.volets = vers(A.volets, CRANS_VOLETS[cran], 1.7 * fv * dt); A.becs = vers(A.becs, cran ? 1 : 0, 0.12 * fv * dt);
	// spoilers : aide au roulis, aérofrein, et sortie complète au sol manettes réduites
	bool ral = A.levier[0] < 0.08 && A.levier[1] < 0.08;                 // une manette de jeu ne revient pas toujours tout à fait à zéro
	static bool arme = false; if (!A.sol && A.jambe[1] > 0.95) arme = true; if (A.sol && e.cas * KT > 70 && !ral) arme = true; if (e.sol < 15 && A.sol) arme = false;
	double but_sol = A.sol && ral && arme && A.t_sol > 0.3 && !A.fige ? 1 : 0; A.sol_spo = vers(A.sol_spo, but_sol, dt * 2.2 * au);
	double lv = A.fige ? 0 : borner(CDE("LEVIER_SPOILERS"), 0, 1), aide = borner(fabs(A.gau) - 3, 0, 22) / 22;
	double g = std::max({A.sol_spo, lv * 0.7 + (A.gau < 0 ? aide * 0.6 : -aide * 0.3 * lv), 0.0}), d = std::max({A.sol_spo, lv * 0.7 + (A.gau > 0 ? aide * 0.6 : -aide * 0.3 * lv), 0.0});
	A.spo_g = vers(A.spo_g, std::min(g, 1.0) * au, dt * 2.2); A.spo_d = vers(A.spo_d, std::min(d, 1.0) * au, dt * 2.2);
}

// ---------------------------------------------------------------- aérodynamique
struct Coef { double cl, cd, cm, cy, croul, clac; };
inline double cz_max() { return mix(mix(1.35, 1.62, A.becs), 2.45, borner(A.volets / 30, 0, 1) * A.becs) * borner(1 - pow(std::max(0.0, A.e.mach - 0.35), 1.5) * 1.0, 0.55, 1); }
inline Coef coefficients(double al, double be, Vec w, double prof, double stab, double gau, double dir) {
	Etat& e = A.e; double V = std::max(e.tas, 15.0), M = std::min(e.mach, 0.95), pg = 1 / sqrt(1 - pow(std::min(M, 0.82) * 0.86, 2));
	double sol = borner(1 - e.hsol / (ENV * 0.5), 0, 1), a = 5.0 * pg * (1 + 0.08 * sol);                  // pente de portance, effet de sol
	double hv = A.volets / 30, sp = (A.spo_g + A.spo_d) / 2, lin = 0.10 + 0.95 * pow(hv, 0.8) + a * al - sp * 0.42;
	double cmax = cz_max() * (1 - sp * 0.25), cmin = -0.9;
	// décrochage progressif : la portance plafonne puis chute
	double cl = lin; double genou = cmax * 0.88;
	if (lin > genou) { double x = (lin - genou) / (cmax * 0.12); cl = genou + cmax * 0.12 * (x < 2 ? x - x * x / 4 : 1 - std::min(0.35 * cmax / (cmax * 0.12), (x - 2) * 0.45)); }
	if (cl < cmin) cl = cmin;
	double perdu = std::max(0.0, lin - cmax) ; A.decrochage = lin > cmax * 1.02;
	double q2 = CORDE / (2 * V), b2 = ENV / (2 * V);
	Coef c;
	double ma = std::max(0.0, M - 0.765 - 0.02 * (0.5 - cl)), induit = 0.044 * (1 - 0.45 * sol);
	// 0,0235 : environ 0,020 pour l'avion d'affaires, le reste pour le radar dorsal et les carénages (estimation, vitesse maximale voulue 850 km/h)
	c.cd = 0.0235 + induit * cl * cl + 260 * ma * ma * ma + 0.018 * hv + 0.034 * hv * hv + 0.004 * A.becs + 0.018 * (A.jambe[0] + A.jambe[1] + A.jambe[2]) / 3 + 0.075 * sp + 0.9 * be * be + perdu * 0.35 + 0.006 * A.rat * 0.4;
	c.cd += 0.03 * ((1 - A.aile[0]) + (1 - A.aile[1]) + (1 - A.empennage)) + 0.0008 * fabs(dir) / 5;
	double prf = prof * RAD, stb = stab * RAD;
	// centrage : marge statique 20 % ; le stabilisateur et la gouverne de profondeur cabrent quand ils sont positifs
	// sans stabilisateur, l'aile seule pique (son profil) puis diverge : c'est lui qui rend l'avion stable et qui amortit
	c.cm = 0.02 - 0.20 * a * al - 0.05 * hv + (1 - A.empennage) * (0.34 * a * al - 0.10) - 24 * w.z * q2 * pg * mix(0.12, 1, A.empennage) + (2.9 * stb * A.empennage + 1.25 * prf * A.profondeur) * (1 - 0.35 * std::max(0.0, M - 0.5)) + 0.05 * sp - 0.25 * perdu - 0.6 * ma;
	c.cl = cl - (0.35 * prf * A.profondeur + 0.8 * stb * A.empennage) * 0.35;                                                   // cabrer appuie sur l’arrière
	double drc = dir * RAD * A.direction, gd = gau * RAD * (A.aileron[0] + A.aileron[1]) / 2;
	c.cy = -0.75 * be * mix(0.4, 1, A.derive) + 0.17 * drc;
	double lp = -0.46 * w.x * b2, lr = -(0.07 + 0.22 * cl) * w.y * b2;                                       // w.y positif = nez à gauche
	c.croul = -(0.075 + 0.055 * cl) * be + lp * (perdu > 0 ? 0.35 : 1) + lr + 0.076 * gd + (A.spo_d * A.aile[1] - A.spo_g * A.aile[0]) * 0.030 + 0.006 * drc;
	c.croul += (A.bascule[1] - A.bascule[0]) * cl + (A.bascule_volets[1] - A.bascule_volets[0]) * hv;   // portance perdue d'un côté : l'avion bascule vers ce côté
	if (perdu > 0) c.croul += sin(e.t * 1.7) * 0.02 * std::min(1.0, perdu * 3);
	double cn = 0.115 * be * mix(-0.35, 1, A.derive) + 0.19 * w.y * b2 * mix(0.2, 1, A.derive) + 0.085 * drc - 0.05 * cl * w.x * b2 - 0.006 * cl * gd + 0.006 * (A.aile[0] - A.aile[1]);
	c.clac = -cn;                                                                                          // repère du jeu : positif = nez à gauche
	return c;
}
inline void aero(double) {
	Etat& e = A.e; if (e.tas < 3) return;
	double al = borner(e.alpha, -0.7, 1.2), be = borner(e.beta, -0.6, 0.6), qs = e.q * SURF;
	Coef c = coefficients(al, be, e.w, A.prof, A.stab, A.gau, A.dir);
	double L = c.cl * qs, D = c.cd * qs, Y = c.cy * qs;
	Vec f{L * sin(e.alpha) - D * cos(e.alpha) * cos(be), L * cos(e.alpha) + D * sin(e.alpha), Y - D * sin(be)};
	double el = (A.aile[0] + A.aile[1]) / 2; f.y *= el;
	forces.push_back({f, e.cg});
	moment = moment + Vec{c.croul * qs * ENV, c.clac * qs * ENV, c.cm * qs * CORDE};
	// vibrations : approche du décrochage, volets ou train sortis trop vite, aérofreins
	double m = cz_max(), pres = borner((c.cl / m - 0.9) * 4, 0, 1);
	A.secousse = filtre(A.secousse, pres * 0.35 + (A.spo_g + A.spo_d) * 0.03 * borner(e.q / 8000, 0, 1) + (e.mach > 0.9 ? 0.15 : 0) + (A.sol ? e.sol / 80 * 0.04 : borner((e.nz - 2) / 2, 0, 1) * 0.12), 0.2, e.dt);   // au-delà de 2 G, tout vibre
	// angle de décrochage, pour les alarmes et les échelles de vitesse
	double M = std::min(e.mach, 0.82), a = 5.0 / sqrt(1 - pow(M * 0.86, 2)), hv = A.volets / 30;
	A.alpha_max = (m * 0.98 - 0.10 - 0.95 * pow(hv, 0.8) + (A.spo_g + A.spo_d) / 2 * 0.42) / a * DEG;
}
inline void poussees() { for (int i : {0, 1}) { forces.push_back({{A.m[i].poussee * cos(2 * RAD), A.m[i].poussee * sin(2 * RAD), 0}, POS_MOT[i]}); }
	if (A.protege[SOL_CALES] && A.sol) forces.push_back({{-(A.m[0].poussee + A.m[1].poussee) * cos(2 * RAD), 0, 0}, {-1.223, -2.6, 0}}); }   // les cales rendent la poussée aux roues

// Équilibre en vol horizontal : trouve assiette, stabilisateur et manettes (départ en vol).
inline void equilibrer() {
	Etat& e = A.e; double qs = e.q * SURF, cz = e.masse * G0 / qs, al = 0.03, st = 1, d = 0; Vec w0;
	for (int i = 0; i < 40; i++) {
		Coef c = coefficients(al, 0, w0, 0, st, 0, 0); d = c.cd * qs;
		double cm = c.cm * qs * CORDE - d * 0 - (d * (POS_MOT[0].y - e.cg.y));                               // la poussée, au-dessus du centre, pique un peu
		al += (cz - c.cl) / 5.5 * 0.7; st = borner(st - cm / (qs * CORDE) / 2.6 * DEG * 0.7, -2.5, 12);
	}
	A.stab = st;
	double part = borner((d + 2 * poussee_max() * 0.06 * e.mach * 0.4) / (2 * poussee_max()), 0.05, 1), n1 = N1_RAL + (100 - N1_RAL) * pow(std::max(0.0, (part - 0.04) / 0.96), 1 / 1.9);
	double ral = N1_RAL + borner(e.alt / 12000 * 22, 0, 26), maxi = borner(98 + (288 - e.temp) * 0.06, 90, 101);
	double L = pow(borner((n1 - ral) / (maxi - ral), 0, 1), 1.25);
	for (int i : {0, 1}) { Moteur& m = A.m[i]; m.n1 = n1; m.n2 = N2_RAL + (n1 - N1_RAL) * 0.46; m.itt = 560; m.huile_t = 95; m.huile_p = 60; m.tourne = true; A.levier[i] = L; }
}

// ---------------------------------------------------------------- train, freins, roue avant
inline void train(double dt) {
	Etat& e = A.e;
	bool rentre = OUI("LEVIER_TRAIN"), sec = OUI("TRAIN_SECOURS"); if (A.fige) { rentre = A.depart == 2; sec = false; }
	double p3 = A.fige ? 1 : borner((A.hyd[2] - 40) / 120, 0, 1); if (!A.dc_sec && !A.fige) p3 = 0;
	for (int i = 0; i < 3; i++) if (!A.jambe_panne[i]) {
		if (sec) A.jambe[i] = std::min(1.0, A.jambe[i] + dt / (11 + i * 1.3));                                 // chute libre
		else if (!(rentre && A.sol)) A.jambe[i] = vers(A.jambe[i], rentre ? 0 : 1, dt / (7.5 + i * 0.6) * p3 * (A.fige ? 50 : 1));
	}
	// freins : pédales ou touche, frein de parc, freinage automatique après l'atterrissage
	double man[2]; double k = LIRE("ENT_FREIN"); static double kf = 0; kf = vers(kf, k > 0.5 ? 0.75 : 0, dt * 1.4);
	for (int i : {0, 1}) man[i] = borner(std::max(kf, A.p_frein[i] < 0.04 ? 0 : A.p_frein[i]), 0, 1);
	for (int i : {0, 1}) A.pedale[i] = man[i];   // ce que font les pieds : ni frein de parc ni freinage automatique
	int cran = (int)lround(CDE("AUTOBRAKE") * 10); static double but = 0;
	bool ral = A.levier[0] < 0.08 && A.levier[1] < 0.08;
	if (cran && A.sol && A.t_sol > 1 && ral && e.sol > 25 && !A.autofrein && A.sol_spo > 0.5) A.autofrein = true;
	if (!cran || man[0] > 0.3 || man[1] > 0.3 || e.sol < 2 || !A.sol || !ral) { if (A.autofrein && man[0] < 0.3 && e.sol < 2) but = 0; A.autofrein = false; }
	const double DEC[4] = {0, 1.6, 2.6, 4.0}; if (A.autofrein) but = borner(but + (DEC[std::min(cran, 3)] + e.a.x) * 0.25 * dt, 0, 1); else but = vers(but, 0, dt * 2);
	bool parc = OUI("FREIN_PARC") && !A.fige; if (A.fige && A.depart != 2) parc = true;
	bool pr = A.hyd[1] > 60 || A.hyd[2] > 60 || A.fige; if (pr) A.accu = std::min(1.0, A.accu + dt / 10); else A.accu = std::max(0.0, A.accu - (man[0] + man[1]) * dt / 40);
	for (int i : {0, 1}) {
		double f = std::max({man[i], but, parc ? 1.0 : 0.0}) * (pr ? 1 : borner(A.accu * 4, 0, 1));
		A.frein[i] = vers(A.frein[i], f, dt * 4);
		if (A.sol) A.frein_t[i] += A.frein[i] * e.sol * dt * 0.5 * e.masse / 36000;
		A.frein_t[i] = filtre(A.frein_t[i], e.temp - 273, (A.jambe[1] > 0.5 ? 420 : 900) / (1 + e.tas / 80), dt);
	}
	// roue avant : palonnier, 65° à l'arrêt ; en roulant, juste de quoi tourner à 0,2 g, pour ne pas partir en toupie ni se coucher
	bool dirige = (CDE("NOSE_STEER") > 0.05 || (A.fige && A.depart)) && A.sol && A.hyd[2] > 40;
	double v = e.sol * KT, maxi = borner(atan2(0.2 * G0 * 12.5, e.sol * e.sol) * DEG, mix(4, 1, borner((v - 45) / 35, 0, 1)), 65);
	A.roue = vers(A.roue, dirige ? borner(A.lacet, -1, 1) * fabs(A.lacet) * maxi : 0, dt * 35);
}
