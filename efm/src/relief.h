// Vision synthétique : projette les crêtes du relief (RL*, Systems/relief.lua) vues de l'œil du pilote.
// VTH : H_RL<couche>_<j>X, Y en milliradians autour de l'axe de l'avion, H_RS<couche>_<j> (1 : trait j vers j + 1 à dessiner). Écrans de vol : E_RL<j>X, Y en pixels, E_RS<j> ; E_RB<j> (visible, X1, Y1, X2, Y2) : la barre pleine sous la crête.
#pragma once
#include "piste.h"
constexpr int RL_VTH = 14, RL_PFD = 23;   // secteurs de 2 degrés de chaque côté du nez
constexpr double RL_BANDE = 1.2;          // écran de vol : épaisseur du trait de crête, en degrés ; une barre verticale remplit le dessous
struct Crete { bool vue; double x, y, z; };
inline Crete crete(int couche, int s) {
	static Param* p[3][180][4]; static const char* f[4] = {"V", "X", "Y", "Z"};
	if (!p[couche][s][0]) for (int i = 0; i < 4; i++) p[couche][s][i] = &param("RL" + std::to_string(couche + 1) + "_" + std::to_string(s) + f[i]);
	Param** q = p[couche][s]; if (q[0]->lire() < 0.5) return {false, 0, 0, 0};
	return {true, q[1]->lire(), q[2]->lire(), q[3]->lire()};
}
inline void relief_synthetique(double tang, double cg, double sg, double pxr) {
	const Etat& e = A.e; Vec oeil = oeil_pilote(); int nez = (int)floor(e.cap / 2 + 0.5); auto sect = [&](int j) { return ((nez + j) % 180 + 180) % 180; };
	static Param *hx[3][2 * RL_VTH + 1][3], *ex[2 * RL_PFD + 1][3], *eb[2 * RL_PFD][5];
	if (!ex[0][0]) {
		for (int c = 0; c < 3; c++) for (int j = 0; j <= 2 * RL_VTH; j++) { std::string n = std::to_string(c + 1) + "_" + std::to_string(j); hx[c][j][0] = &param("H_RL" + n + "X"); hx[c][j][1] = &param("H_RL" + n + "Y"); hx[c][j][2] = &param("H_RS" + n); }
		for (int j = 0; j <= 2 * RL_PFD; j++) { std::string n = std::to_string(j); ex[j][0] = &param("E_RL" + n + "X"); ex[j][1] = &param("E_RL" + n + "Y"); ex[j][2] = &param("E_RS" + n); }
		for (int j = 0; j < 2 * RL_PFD; j++) { const char* f[5] = {"", "X1", "Y1", "X2", "Y2"}; for (int i = 0; i < 5; i++) eb[j][i] = &param("E_RB" + std::to_string(j) + f[i]); }
	}
	bool vth = !A.sol && (LIRE("S_CAMERA") > 0.5 || LIRE("S_CAMERA_D") > 0.5); ECRIRE("H_RELIEF", vth);
	if (vth) for (int c = 0; c < 3; c++) {
		bool avant = false;
		for (int j = 0; j <= 2 * RL_VTH; j++) {
			Crete k = crete(c, sect(j - RL_VTH)); bool v = false;
			if (k.vue) {
				Vec q = Vec{k.x, k.y, k.z} - oeil; double x = point(q, e.av), y = point(q, e.ht), z = point(q, e.dr);
				if (x > 300) { v = true; hx[c][j][0]->ecrire(borner(z / x * 1000, -900, 900)); hx[c][j][1]->ecrire(borner(y / x * 1000, -900, 900)); }
			}
			if (j) hx[c][j - 1][2]->ecrire(v && avant);
			avant = v;
		}
	}
	// écrans de vol : la ligne la plus haute des trois distances, l'écran compte en angles
	bool avant = false; double el0 = 0, az0 = 0; auto ecran = [&](Param* x, Param* y, double az, double el) { double dv = el - tang; x->ecrire((az * cg - dv * sg) * pxr); y->ecrire((az * sg + dv * cg) * pxr); };
	for (int j = 0; j <= 2 * RL_PFD; j++) {
		double el = -9, az = 0;
		for (int c = 0; c < 3; c++) { Crete k = crete(c, sect(j - RL_PFD)); if (!k.vue) continue; double dx = k.x - oeil.x, dz = k.z - oeil.z, h = atan2(k.y - oeil.y, sqrt(dx * dx + dz * dz)); if (h > el) { el = h; az = angle180(atan2(dz, dx) * DEG - e.cap) * RAD; } }
		bool v = el > -8; if (v) ecran(ex[j][0], ex[j][1], az, el - RL_BANDE / 2 * RAD);
		if (j) { double bas = std::min(el, el0) - 0.1 * RAD, m = (az + az0) / 2; bool b = v && avant && bas > 0; ex[j - 1][2]->ecrire(v && avant); eb[j - 1][0]->ecrire(b); if (b) { ecran(eb[j - 1][1], eb[j - 1][2], m, bas); ecran(eb[j - 1][3], eb[j - 1][4], m, -0.3 * RAD); } }
		avant = v; el0 = el; az0 = az;
	}
}
