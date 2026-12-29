// Essai du rattrapage (src/retard.h) sur un vol fictif : la caméra doit rester calée sur l'avion dessiné, même quand la durée des images varie et que le jeu avance le poste entre deux demandes.
#include "../src/retard.h"
#include <stdio.h>
#include <stdlib.h>
static double al() { return rand() / (double)RAND_MAX; }
struct Ancien { double p[3] = {}, pas[3] = {}; bool la = false; void corriger(double *q) { double d = 0; for (int i = 0; i < 3; i++) d += fabs(q[i] - p[i]); if (!la) la = true; else if (d > 1e-3) { bool z = pas[0] == 0; for (int i = 0; i < 3; i++) pas[i] += (z ? 1 : .3) * (q[i] - p[i] - pas[i]); } memcpy(p, q, sizeof p); for (int i = 0; i < 3; i++) q[i] += pas[i]; } };
int main() {
	int fautes = 0;
	const struct { const char *nom; double ms, var, partB, ecartB, v; } CAS[] = {{"150 im/s, seconde demande 1 fois sur 3", 6.8, .15, .35, 3.2, 200}, {"toujours deux demandes", 6.8, .15, 1, 3.2, 200}, {"jamais deux", 6.8, .15, 0, 3, 200}, {"60 im/s", 16.6, .2, .4, 5, 220}, {"images tres irregulieres", 11, .45, .4, 3, 220}, {"seconde rare", 9, .2, .08, 3.5, 150}, {"piste, 70 m/s", 9, .2, .4, 3.5, 70}, {"40 im/s", 25, .25, .4, 6, 230}};
	for (auto &k : CAS) {
		srand(7); Retard R; Ancien O; double T = 100, sim = 0, x = 0, en = 0, eo = 0, mn = 0, mo = 0; int n = 0;
		for (int im = 0; im < 6000; im++) {
			double dt = k.ms * (1 + k.var * (2 * al() - 1)) / 1000; if (al() < .004) dt *= 3;
			T += dt; sim += dt; double avant = x; x = k.v * sim; double vit[3] = {k.v * (1 + .004 * (al() - .5)), 0, 0};
			double qa = T + (1.5 + .5 * al()) / 1000, qb = qa + (k.ecartB + 1 * (al() - .5)) / 1000;
			for (int b = 0; b < 2; b++) {
				if (b && al() >= k.partB) continue;
				double lu = 50 + (b ? x : avant), a[3] = {lu, 0, 0}, o[3] = {lu, 0, 0};
				R.corriger(a, b ? qb : qa, vit, 1); O.corriger(o);
				if (im > 100) { double e = fabs(a[0] - 50 - x), f = fabs(o[0] - 50 - x); en += e * e; eo += f * f; if (e > mn) mn = e; if (f > mo) mo = f; n++; }
			}
		}
		en = sqrt(en / n); eo = sqrt(eo / n); double pasm = k.v * k.ms / 1000;
		bool bon = en < .22 * pasm && en <= eo * 1.02; if (!bon) fautes++;
		printf("%s %-42s pas %.2f m : ecart moyen %.3f m (avant %.3f), pire %.2f (avant %.2f), a jour %d, en retard %d\n", bon ? "ok   " : "FAUTE", k.nom, pasm, en, eo, mn, mo, R.frais, R.vieux);
	}
	{ Retard R; double z[3] = {}, a[3] = {5, 5, 5}; for (int i = 0; i < 500; i++) { double b[3] = {5, 5, 5}; R.corriger(b, i * .01, z, 1); if (b[0] != 5) { fautes++; break; } } } // arrêté : rien ne bouge
	printf("%d fautes\n", fautes); return fautes > 0;
}
