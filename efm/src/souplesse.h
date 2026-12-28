// Souplesse des ailes : chaque aile est un ressort amorti, tiré vers le haut par sa portance et vers le bas par son propre poids.
// Résultat en mètres au saumon, 0 = avion au sol à mi-carburant (forme du modèle 3D). Montré par les arguments 1721 (gauche) et 1722 (droite), voir scripts/edm/aile_souple.py.
// Pas de valeur publiée pour le Global 6500 : environ 0,5 m en croisière et 1,4 m à 2,5 g sont une estimation, d'après des avions de cette taille.
#pragma once
#include "vol.h"

const double AILE_COURSE = 1.4;                   // mètres pour un argument de 1
const double QUEUE_COURSE = 0.35;                 // de même pour le bout du stabilisateur, arguments 1726 (gauche) et 1727 (droite)
struct Aile { double x = 0, v = 0, bruit = 0; }; inline Aile ailes[2], queue[2];
inline double hasard() { static unsigned s = 2463534242u; s ^= s << 13; s ^= s >> 17; s ^= s << 5; return s / 2147483648.0 - 1; }
inline void souplesse(double dt) {
	Etat& e = A.e; double ref = 34000 * G0 / 2, moment_air = 0, L = 0; static double calme = 0;
	if (!forces.empty() && e.tas > 3) { Vec f = forces[0].f; L = f.y; moment_air = moment.x; }   // première force : l'aérodynamique (aero est appelé juste avant)
	double n = borner(e.nz, -2, 4), rafale = 0; calme = filtre(calme, L, 1.0, dt); rafale = borner(fabs(L - calme) / (2 * ref), 0, 0.5);
	for (int i : {0, 1}) {
		Aile& a = ailes[i]; double carb = A.carb[i] / 6900;
		a.bruit = filtre(a.bruit, hasard() * 6, 0.06, dt);                                         // les deux ailes ne frémissent pas ensemble : rafales, décrochage, spoilers
		double porte = (L / 2 + (i ? -1 : 1) * moment_air / 12) / ref * (0.4 + 0.6 * A.aile[i]);
		double but = 0.60 * porte - (0.06 + 0.08 * carb) * n + 0.10 + a.bruit * (rafale * 0.12 + A.secousse * 0.10) * borner(e.q / 3000, 0, 1);
		double w = 2 * PI * (2.7 - 0.6 * carb), z = 0.10 + 0.14 * borner(e.tas / 200, 0, 1);          // l'aile pleine bat plus lentement ; l'air amortit
		int k = std::max(1, (int)ceil(dt / 0.01)); double p = dt / k; for (int j = 0; j < k; j++) { a.v += (w * w * (but - a.x) - 2 * z * w * a.v) * p; a.x += a.v * p; }
		a.x = borner(a.x, -1.2, 1.4); if (a.x <= -1.2 || a.x >= 1.4) a.v = 0;
	}
	// stabilisateur et profondeur : même ressort, plus court et plus raide. Il porte ce que l'équilibre de l'avion lui demande (coefficients de vol.h), le plus souvent vers le bas.
	// Environ 5 cm au bout en tirant 2,5 g : estimation un peu forcée pour rester visible. Le sillage des spoilers et du décrochage le fait trembler.
	double F = e.tas > 3 ? (0.34 * 5 * borner(e.alpha, -0.2, 0.3) - 2.9 * A.stab * RAD * A.empennage - 1.25 * A.prof * RAD * A.profondeur) * e.q * SURF * CORDE / 14.5 : 0;
	for (int i : {0, 1}) {
		Aile& a = queue[i]; a.bruit = filtre(a.bruit, hasard() * 6, 0.03, dt);
		double cote = (i ? 1 : -1) * borner(e.beta, -0.2, 0.2) * e.q * 0.8, but = 4.5e-6 * (F / 2 + cote) - 0.018 * (n - 1) + a.bruit * (rafale * 0.05 + A.secousse * 0.08 + (A.spo_g + A.spo_d) * 0.004) * borner(e.q / 3000, 0, 1);
		double w = 2 * PI * 4.8, z = 0.06 + 0.10 * borner(e.tas / 200, 0, 1);
		int k = std::max(1, (int)ceil(dt / 0.005)); double p = dt / k; for (int j = 0; j < k; j++) { a.v += (w * w * (but - a.x) - 2 * z * w * a.v) * p; a.x += a.v * p; }
		a.x = borner(a.x, -QUEUE_COURSE, QUEUE_COURSE); if (fabs(a.x) >= QUEUE_COURSE) a.v = 0;
	}
}
