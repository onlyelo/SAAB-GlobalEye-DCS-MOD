// Piste synthétique de la VTH : contour et axe de la vraie piste, vus de l'œil du pilote (paramètres PISTE_* de Systems/pistes.lua).
// Sorties : H_PISTE (1 : à dessiner), puis pour chaque trait k H_PI<k> (visible) et H_PI<k>X1, Y1, X2, Y2 en milliradians autour de l'axe de l'avion.
#pragma once
#include "avion.h"
constexpr double PI_X = 480, PI_BAS = -245, PI_HAUT = 290, PI_PRES = 15;   // partie du verre où l'on dessine ; distance mini (m)
inline bool piste_couper(Vec a, Vec b, double s[4]) {
	// repère de l'œil : x devant, y haut, z droite
	if (a.x < PI_PRES && b.x < PI_PRES) return false;
	auto pres = [](Vec p, Vec q) { double t = (PI_PRES - p.x) / (q.x - p.x); return Vec{PI_PRES, p.y + (q.y - p.y) * t, p.z + (q.z - p.z) * t}; };
	if (a.x < PI_PRES) a = pres(a, b); else if (b.x < PI_PRES) b = pres(b, a);
	double x1 = a.z / a.x * 1000, y1 = a.y / a.x * 1000, dx = b.z / b.x * 1000 - x1, dy = b.y / b.x * 1000 - y1, t0 = 0, t1 = 1;
	const double p[4] = {-dx, dx, -dy, dy}, q[4] = {x1 + PI_X, PI_X - x1, y1 - PI_BAS, PI_HAUT - y1};
	for (int i = 0; i < 4; i++) {
		if (fabs(p[i]) < 1e-9) { if (q[i] < 0) return false; continue; }
		double t = q[i] / p[i]; if (p[i] < 0) t0 = fmax(t0, t); else t1 = fmin(t1, t);
	}
	if (t0 >= t1) return false;
	s[0] = x1 + dx * t0; s[1] = y1 + dy * t0; s[2] = x1 + dx * t1; s[3] = y1 + dy * t1; return true;
}
// œil du pilote : place gauche, ou droite si c'est la VTH du copilote qui est dessinée
inline Vec oeil_pilote() { const Etat& e = A.e; return e.pos + e.av * 11.10 + e.ht * 0.61 + e.dr * (LIRE("MB_VTH_AILLEURS") > 0.5 && LIRE("MB_VTH_AILLEURS_D") < 0.5 ? 0.53 : -0.53); }
inline void piste_synthetique() {
	static Param* ps[5][5];
	if (!ps[0][0]) for (int k = 0; k < 5; k++) { std::string n = "H_PI" + std::to_string(k + 1); const char* f[5] = {"", "X1", "Y1", "X2", "Y2"}; for (int i = 0; i < 5; i++) ps[k][i] = &param(n + f[i]); }
	const Etat& e = A.e;
	Vec s1{LIRE("PISTE_X1"), LIRE("PISTE_Y1"), LIRE("PISTE_Z1")}, s2{LIRE("PISTE_X2"), LIRE("PISTE_Y2"), LIRE("PISTE_Z2")}, d = s2 - s1;
	double l = sqrt(d.x * d.x + d.z * d.z); bool vue = LIRE("PISTE_VUE") > 0.5 && !A.sol && l > 100;
	Vec oeil = oeil_pilote();
	// effacée en courte finale (moins de 50 ft) : le pilote voit la vraie
	if (vue && oeil.y - s1.y < 20) vue = false;
	ECRIRE("H_PISTE", vue); if (!vue) return;
	Vec c{-d.z / l, 0, d.x / l}; c = c * (borner(LIRE("PISTE_LARGEUR"), 20, 100) / 2);
	auto vu = [&](Vec p) { p = p - oeil; return Vec{point(p, e.av), point(p, e.ht), point(p, e.dr)}; };
	Vec g1 = vu(s1 - c), d1 = vu(s1 + c), g2 = vu(s2 - c), d2 = vu(s2 + c), t[5][2] = {{g1, d1}, {d1, d2}, {d2, g2}, {g2, g1}, {vu(s1), vu(s2)}};
	for (int k = 0; k < 5; k++) { double s[4]; bool ok = piste_couper(t[k][0], t[k][1], s); ps[k][0]->ecrire(ok); if (ok) for (int i = 0; i < 4; i++) ps[k][i + 1]->ecrire(s[i]); }
}
