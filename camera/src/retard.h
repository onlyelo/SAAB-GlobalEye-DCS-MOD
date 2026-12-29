// Retard de la place du poste. Le jeu demande la caméra plusieurs fois par image ; entre deux demandes, il fait avancer le poste.
// La même lecture vaut donc tantôt l'image d'avant (il faut ajouter un pas), tantôt l'image en cours (il ne faut rien ajouter).
// Ajouter le pas à chaque fois faisait sauter la caméra d'un pas (1 à 3 m) devant l'avion une image sur trois.
// Ici : y = heure de la demande - heure de vol de la place lue. Une place à jour donne un petit y, une place en retard un y plus grand de presque une image.
// Le poste avance une seule fois par image : il ne peut pas y avoir plus de places à jour que de demandes en trop (demandes - avances). Le seuil est le plus grand trou parmi celles-là.
#pragma once
#include <math.h>
#include <string.h>
#include <stdlib.h>
struct Retard {
	enum { N = 128 };
	double p[3] = {}, tau = 0, per = 0, seuil = -1e9, stable = 0, y[N] = {}; bool change[N] = {}; int n = 0, vieux = 0, frais = 0; bool lance = false;
	void partir(const double *place, double q) { *this = Retard(); lance = true; memcpy(p, place, sizeof p); tau = q; }
	static int __cdecl ordre(const void *a, const void *b) { double d = *(const double *)a - *(const double *)b; return d < 0 ? -1 : d > 0; }
	void chercher() {
		int m = n < N ? n : N, avances = 0; double t[N];
		for (int i = 0; i < m; i++) { t[i] = y[i]; avances += change[i]; }
		qsort(t, m, sizeof *t, ordre);
		double trou = 0.12 * per; seuil = -1e9;
		for (int i = 2; i < m - 4 && i <= m - avances + 2; i++) if (t[i] - t[i - 1] > trou) { trou = t[i] - t[i - 1]; seuil = (t[i] + t[i - 1]) / 2; }
	}
	// place : lue, puis corrigée ; q : heure (s) ; vit : vitesse (m/s) ; force : 0 rien, 1 tout le retard
	void corriger(double *place, double q, const double *vit, double force) {
		double v = sqrt(vit[0] * vit[0] + vit[1] * vit[1] + vit[2] * vit[2]), d = 0;
		for (int i = 0; i < 3; i++) d += (place[i] - p[i]) * (place[i] - p[i]);
		d = sqrt(d);
		if (!lance || d > 40 || v < 3 || q - tau > 1) { partir(place, q); return; }
		bool avance = d > 1e-3;
		if (avance) {
			double t = d / v; if (t > 0.25) { partir(place, q); return; }
			tau += t; per = per > 0 ? per + 0.1 * ((t > 2 * per ? 2 * per : t) - per) : t; memcpy(p, place, sizeof p);
		}
		if (per <= 0) return;
		double yy = q - tau; if (yy < -0.5) { partir(place, q); return; } // temps accéléré
		y[n % N] = yy; change[n % N] = avance; n++;
		if (n >= 16 && n % 8 == 0) chercher();
		if (yy < seuil) { frais++; return; }
		vieux++; stable = vieux > 1 ? stable + 0.05 * (yy - stable) : yy;
		double t = per + (yy - stable); t = t < 0 ? 0 : t > 3 * per ? 3 * per : t;
		for (int i = 0; i < 3; i++) place[i] += vit[i] * t * force;
	}
};
