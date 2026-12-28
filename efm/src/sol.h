// Protections au sol : caches de sondes, caches moteur, cales. L'équipe au sol les met ou les enlève en quelques secondes (menu F8/F10 ou touches : NB_SOL_*).
// Présentes au départ à froid seulement ; impossibles en vol. Le modèle extérieur les montre par les arguments 1728, 1729 et 1730 (scripts/edm/sol.py).
#pragma once
#include "poste.h"

enum { SOL_SONDES, SOL_MOTEURS, SOL_CALES };
enum { REFUS_ROULE = 1, REFUS_TOURNE = 2, REFUS_CACHE = 3 };                // avion qui bouge ou en vol ; moteur qui tourne ; démarrage avec un cache en place
const double SOL_DELAI = 4;                                              // secondes de travail de l'équipe au sol
inline double serre(int i) { return A.protege[SOL_CALES] && A.sol ? 1 : A.frein[i]; }   // effort sur la roue principale i : les cales la bloquent
inline void refus_sol(int quoi) { static double n = 0; ECRIRE("S_SOL_REFUS", quoi); ECRIRE("S_SOL_REFUS_N", ++n); }
inline void protections(double dt) {
	Etat& e = A.e; bool* p = A.protege; A.refus_cache = std::max(0.0, A.refus_cache - dt); static double reste[3] = {}; static bool but[3] = {}; static int q = -1; if (q != partie) { q = partie; for (double& r : reste) r = 0; }
	bool tout_non = APPUI("SOL_ENLEVER"), tout_oui = APPUI("SOL_METTRE"), un[3] = {APPUI("SOL_SONDES"), APPUI("SOL_MOTEURS"), APPUI("SOL_CALES")};
	if (muet) { p[0] = LIRE("S_SOL_SONDES") > 0.5; p[1] = LIRE("S_SOL_MOTEURS") > 0.5; p[2] = LIRE("S_SOL_CALES") > 0.5; return; }   // équipier : l'état vient de la place 1
	if (A.fige) { for (int i : {0, 1, 2}) { p[i] = A.depart == 0; reste[i] = 0; } }
	else {
		bool arret = A.sol && e.sol < 0.5, tourne = false; for (Moteur& m : A.m) tourne = tourne || m.tourne || m.demarreur || m.n1 > 8;
		int refuse = 0;
		for (int i : {0, 1, 2}) {
			if (!tout_non && !tout_oui && !un[i]) continue;
			bool v = tout_non ? false : tout_oui ? true : !(reste[i] > 0 ? but[i] : p[i]);
			if (!arret) refuse = REFUS_ROULE; else if (v && i == SOL_MOTEURS && tourne) refuse = REFUS_TOURNE; else { but[i] = v; reste[i] = v == p[i] ? 0 : SOL_DELAI; }
		}
		if (refuse) refus_sol(refuse);
		for (int i : {0, 1, 2}) {
			if (reste[i] <= 0) continue;
			if (but[i] && (!arret || (i == SOL_MOTEURS && tourne))) { reste[i] = 0; refus_sol(arret ? REFUS_TOURNE : REFUS_ROULE); } else if ((reste[i] -= dt) <= 0) p[i] = but[i];
		}
		if (!A.sol && (e.hsol > 1 || A.t_vol > 0.5)) for (int i : {0, 1, 2}) { p[i] = false; reste[i] = 0; }   // en vol, jamais
	}
	ECRIRE("S_SOL_SONDES", p[0]); ECRIRE("S_SOL_MOTEURS", p[1]); ECRIRE("S_SOL_CALES", p[2]);
}
