// Pièces et réglages du GlobalEye (base Global 6500), et tout ce que les systèmes se disent entre eux.
#pragma once
#include "base.h"

const double SURF = 95, ENV = 28.7, CORDE = 3.7;  // aile : surface, envergure, corde moyenne
const double POUSSEE = 67300, N1_RAL = 24, N2_RAL = 62;
const double CAPA[4] = {6900, 6900, 4400, 800};   // réservoirs gauche, droit, central, arrière (kg)
const double MASSE_VIDE = 26000;
const Vec POS_MOT[2] = {{-6.5, 0.40, -2.35}, {-6.5, 0.40, 2.35}};
const double Y_ROUES = -2.75;                     // bas des roues, amortisseurs chargés

struct Moteur {
	double n1 = 0, n2 = 0, itt = 15, debit = 0, huile_p = 0, huile_t = 15, vib = 0, brute = 0, poussee = 0, inv = 0, n1_cde = 0;
	bool tourne = false, noye = false, demarreur = false, feu = false, coupe = false, panne = false; double sante = 1, t_dem = 0, glace = 0;
};
const double APU_MONTEE = 4.2;   // régime de l’APU au démarrage, en % par seconde (23 s de 0 à 95 %)
struct Avion {
	Etat e;
	bool fige = true;                              // vrai tant que le poste n'est pas prêt : systèmes gardés dans l'état de départ
	int depart = 0;                                // 0 froid, 1 chaud au sol, 2 en vol
	bool sol = true, sol_g = true, sol_d = true, sol_av = true; double t_sol = 0, t_vol = 0;
	// ordres du joueur
	double m_tan = 0, m_rou = 0, m_lac = 0, c_tan = 0, c_rou = 0, c_lac = 0; // manche et clavier
	double p_frein[2] = {0, 0}; double pedale[2] = {}; double gaz_axe[2] = {-1, -1}; bool gaz_bouge[2] = {false, false};
	double levier[2] = {0, 0};                     // manettes de gaz, 0 à 1
	// commandes de vol
	double tangage = 0, roulis = 0, lacet = 0;     // demandes finales −1 à 1
	double prof = 0, gau = 0, dir = 0, stab = 0;   // gouvernes (degrés) ; prof et stab positifs = cabrer, gau positif = à droite, dir positif = nez à droite
	double trim_g = 0, trim_d = 0, yd = 0;
	double volets = 0, becs = 0, spo_g = 0, spo_d = 0, sol_spo = 0; int cran = 0;
	double autorite = 1; bool decrochage = false, pousseur = false; double alpha_max = 14;
	double pa_prof = 0, pa_gau = 0, pa_dir = 0;    // ordres du pilote auto (degrés)
	bool volets_panne = false;
	// moteurs
	Moteur m[2]; double apu = 0 /* régime en %, 0 à 100 */, apu_itt = 15; bool apu_marche = false, apu_feu = false, apu_panne = false;
	// électrique
	bool ac[4] = {}, ac_sec = false, dc[2] = {}, dc_sec = false, dc_bat = false, gen[4] = {}, gen_apu = false, ext = false, rat_gen = false;
	bool gen_panne[4] = {}; double bat[2] = {1, 1}, volt_bat = 25, charge[4] = {}, rat = 0;
	// hydraulique (bar)
	double hyd[3] = {}, hyd_q[3] = {1, 1, 1}, fuite_h[3] = {}; bool pompe[6] = {}; bool pompe_panne[6] = {};
	// carburant (kg)
	double carb[4] = {3000, 3000, 2000, 400}, bp[2] = {}, conso = 0, fuite_c[4] = {}; bool sans_limite = false; double masse_due = 0;
	bool pompe_c[2] = {};
	// air
	double air[2] = {}, cab_p = 101325, cab_alt = 0, cab_vs = 0, cab_dp = 0, temp_cab[4] = {21, 21, 20, 21}; bool pack[2] = {};
	// train
	double jambe[3] = {1, 1, 1}, frein[2] = {}, roue = 0, frein_t[2] = {20, 20}, accu = 1; bool jambe_panne[3] = {}, autofrein = false; double arg_susp[3] = {}, susp[3] = {}, vroue[3] = {};
	double frein_axe[2] = {}, ordre_frein = 0;
	bool protege[3] = {}; double refus_cache = 0;    // posés par l'équipe au sol : caches de sondes, caches moteur, cales (sol.h)
	// dégâts
	double intact[60]; Avion() { std::fill(intact, intact + 60, 1.0); }   // état de chaque pièce, par numéro de cellule du jeu : 1 intacte, 0 perdue
	// ce qu'il en reste pour le vol (calculé par bilan_degats) : portance de chaque aile, ailerons, stabilisateur, profondeur, dérive, gouverne de direction
	double aile[2] = {1, 1}, aileron[2] = {1, 1}, empennage = 1, profondeur = 1, derive = 1, direction = 1, bascule[2] = {0, 0}, bascule_volets[2] = {0, 0}; bool immortel = false;
	double secousse = 0;
};
extern Avion A;
