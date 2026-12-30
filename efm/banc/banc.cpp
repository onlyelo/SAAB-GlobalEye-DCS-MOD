// Banc d'essai hors jeu : fait voler l'avion avec le même code que dans DCS et imprime les chiffres à comparer aux valeurs attendues.
#include "../src/systeme.h"
#include <map>
#include <random>
Avion A; Pilote P; std::vector<Force> forces; Vec moment; int partie = 0; bool poste_pret = false, equilibre_a_faire = false, susp_connue = false; Tableau* tableau = nullptr;
struct Faux : Tableau {
	struct Val { double v = 0; std::string s; }; std::map<std::string, Val> t;
	void* prendre(const char* n) override { return &t[n]; }
	double lire(void* h) override { return ((Val*)h)->v; }
	void ecrire(void* h, double v) override { ((Val*)h)->v = v; }
	void ecrire(void* h, const char* v) override { char* fin; strtod(v, &fin); if (fin == v + strlen(v)) { printf("FAUTE texte vide ou en chiffres « %s » : il fait planter le jeu du copilote\n", v); exit(9); } ((Val*)h)->s = v; }
} F;
static void met(const std::string& n, double v) { F.t[n].v = v; }
static void cde(const std::string& n, double v) { met("CDE_" + n, v); }
static void clic(const std::string& n, int k = 1) { F.t["NB_" + n].v += k; }
static double val(const std::string& n) { return F.t[n].v; }
static std::string cas() { std::string s; for (int i = 1; i <= LIGNES_CAS; i++) { auto n = std::to_string(i); if (F.t["CAS_N" + n].v > 0) s += "[" + std::to_string((int)F.t["CAS_N" + n].v) + "]" + F.t["CAS_T" + n].s + " "; } return s; }

// ---- monde simplifié
static double q[4] = {1, 0, 0, 0}, sol_y = 0, disa = 0; static Vec wv; static double rebond = 0;
static void atmosphere(double h) { Etat& e = A.e; double T = h < 11000 ? 288.15 - 0.0065 * h : 216.65, p = h < 11000 ? 101325 * pow(1 - 0.0065 * h / 288.15, 5.25588) : 22632 * exp(-(h - 11000) / 6341.6); T += disa; e.temp = T; e.p = p; e.rho = p / 287.05 / T; e.son = sqrt(1.4 * 287.05 * T); e.alt = h; }
static Vec monde(Vec b) { Etat& e = A.e; return e.av * b.x + e.ht * b.y + e.dr * b.z; }
static void pas(double dt) {
	Etat& e = A.e; atmosphere(e.pos.y); e.masse = MASSE_VIDE + total_carb(); e.cg = {-0.18, -0.15, 0}; e.I = {5.5e5, 1.6e6, 1.15e6};
	etat_quaternion(q[1], q[2], q[3], q[0]); e.hsol = e.pos.y + Y_ROUES * e.ht.y - sol_y; e.w = wv;
	simuler(dt);
	Vec f, m = moment; for (auto& k : forces) { f = f + k.f; m = m + croix(k.pos - e.cg, k.f); }
	Vec w = monde(f); w.y -= e.masse * G0;
	// trois roues
	const Vec R[3] = {{12.02, -2.88, 0}, {-1.223, -2.891, -1.846}, {-1.223, -2.891, 1.846}}; const double K[3] = {4.5e5, 1.15e6, 1.15e6};
	bool c[3]; for (int i = 0; i < 3; i++) {
		Vec p = monde(R[i]); double y = e.pos.y + p.y, enf = sol_y - y; c[i] = enf > 0 && A.jambe[i] > 0.9; A.susp[i] = c[i] ? enf : 0; if (!c[i]) { A.vroue[i] *= 0.999; continue; }
		Vec v = e.vs + monde(croix(e.w, R[i] - e.cg)); double n = std::max(0.0, K[i] * enf - K[i] * 0.16 * v.y);
		double a = i ? 0 : A.roue * RAD; Vec av = monde({cos(a), 0, sin(a)}), la = monde({-sin(a), 0, cos(a)}); double vx = point(v, av), vz = point(v, la); A.vroue[i] = vx;
		double fx = -n * (0.018 + (i ? 0.45 * serre(i - 1) : 0)) * borner(vx * 3, -1, 1), fz = -n * 0.7 * borner(vz * 1.2, -1, 1);
		Vec ff = av * fx + la * fz; ff.y = n; w = w + ff; Vec fb{point(ff, e.av), point(ff, e.ht), point(ff, e.dr)}; m = m + croix(R[i] - e.cg, fb);
	}
	susp_connue = true; A.sol_av = c[0]; A.sol_g = c[1]; A.sol_d = c[2];
	e.vs = e.vs + w * (dt / e.masse); e.pos = e.pos + e.vs * dt;
	Vec Iw{e.I.x * wv.x, e.I.y * wv.y, e.I.z * wv.z}, g = croix(wv, Iw); wv = wv + Vec{(m.x - g.x) / e.I.x, (m.y - g.y) / e.I.y, (m.z - g.z) / e.I.z} * dt;
	double* a = q; double d[4] = {-a[1] * wv.x - a[2] * wv.y - a[3] * wv.z, a[0] * wv.x + a[2] * wv.z - a[3] * wv.y, a[0] * wv.y - a[1] * wv.z + a[3] * wv.x, a[0] * wv.z + a[1] * wv.y - a[2] * wv.x};
	double s = 0; for (int i = 0; i < 4; i++) { a[i] += d[i] * dt / 2; s += a[i] * a[i]; } s = sqrt(s); for (int i = 0; i < 4; i++) a[i] /= s;
}
static void ligne(const char* t = "") {
	Etat& e = A.e; printf("%7.1fs %-10s alt %6.0fft vs %6.0f cas %4.0f M%.2f | ass %5.1f gite %6.1f cap %5.1f aoa %4.1f nz %.2f | prof %5.1f stab %4.1f gau %5.1f dir %5.1f | n1 %5.1f/%5.1f lev %.2f ff %5.0f | v%2.0f t%.1f %s/%s/%s\n", e.t, t, e.pos.y * FT, e.vz * FT * 60, e.cas * KT, e.mach, e.assiette, e.gite, e.cap, e.alpha * DEG, e.nz, A.prof, A.stab, A.gau, A.dir, A.m[0].n1, A.m[1].n1, A.levier[0], A.conso * 3600, A.volets, A.jambe[1], F.t["S_FMA_LAT"].s.c_str(), F.t["S_FMA_VER"].s.c_str(), F.t["S_FMA_AT"].s.c_str());
}
static void vole(double duree, double chaque = 0, const char* t = "") { double fin = A.e.t + duree, pro = A.e.t + chaque; while (A.e.t < fin) { pas(0.006); if (chaque && A.e.t >= pro) { pro += chaque; ligne(t); } } }
static void positions_chaud() {
	for (auto n : {"BATTERIE_AV", "BATTERIE_AR", "GENERATEUR_1", "GENERATEUR_2", "GENERATEUR_3", "GENERATEUR_4", "MOTEUR_G_MARCHE", "MOTEUR_D_MARCHE", "SERVITUDE_MISSION", "REFROIDISSEMENT_MISSION", "DEGIVRAGE_SONDES", "OXYGENE_EQUIPAGE", "OXYGENE_PASSAGERS", "DEGIVRAGE_PB_G", "DEGIVRAGE_PB_D", "PORTE_POSTE_VERROU"}) cde(n, 1);
	for (auto n : {"POMPE_CARB_G", "POMPE_CARB_D", "POMPE_HYD_1B", "POMPE_HYD_2B", "POMPE_HYD_3A", "POMPE_HYD_3B", "NOSE_STEER", "TRANSFERT_CARB", "AIR_MOTEUR_G", "AIR_MOTEUR_D", "AIR_APU", "INTERCOMMUNICATION", "CONDITIONNEMENT_G", "CONDITIONNEMENT_D", "DEGIVRAGE_SOURCE", "DEGIVRAGE_MODE", "STAB_CANAL", "REV_EICAS", "REV_MFD"}) cde(n, 0.1);
	cde("ESSUIE_GLACE_G", -1); cde("ESSUIE_GLACE_D", -1); cde("TEMP_REPOS", 0.4); cde("APU_MARCHE", -1); cde("TEMP_POSTE", 0.4); cde("TEMP_MISSION", 0.4); cde("TEMP_ARRIERE", 0.4);
}
static void depart(int d, double alt, double v, double carb, double cap = 0) {
	F.t.clear(); tableau = &F; A = Avion(); repartir(carb); remise_a_zero(d); Etat& e = A.e; wv = {}; double c = -cap * RAD / 2; q[0] = cos(c); q[1] = 0; q[2] = sin(c); q[3] = 0;
	e.pos = {0, d == 2 ? alt : sol_y + 2.76, 0}; e.vs = {v * cos(cap * RAD), 0, v * sin(cap * RAD)}; e.route = cap; positions_chaud(); if (d == 0) for (auto& k : F.t) if (k.first.rfind("CDE_", 0) == 0 && k.second.v == 1) k.second.v = 0; if (d == 0) for (auto n : {"POMPE_CARB_G", "POMPE_CARB_D", "POMPE_HYD_1B", "POMPE_HYD_2B", "POMPE_HYD_3A", "POMPE_HYD_3B"}) cde(n, 0);
	if (d == 2) cde("LEVIER_TRAIN", 1); met("POSTE_PRET", 1); vole(2);   // comme en jeu : le poste est pret avant le premier calcul
	for (bool& b : A.protege) b = false;            // les autres essais partent sans caches ni cales (essai_sol les remet)
}
static void titre(const char* t) { printf("\n=== %s\n", t); }

static void essai_palier() {
	titre("Palier mains libres, 8200 ft, 150 m/s"); depart(2, 2500, 150, 9000); ligne("debut"); vole(60, 20, "libre"); A.m_rou = 0.3; vole(3, 1, "manche R"); A.m_rou = 0; vole(6, 3, "relache"); A.m_tan = 0.3; vole(3, 1, "cabrer"); A.m_tan = 0; vole(20, 5, "relache"); printf("CAS: %s\n", cas().c_str());
	titre("Dissymetrie : palonnier puis relache"); depart(2, 2500, 150, 9000); A.yd = 0; A.m_lac = 0.5; vole(3, 1, "palonnier"); A.m_lac = 0; vole(15, 3, "sans YD");
}
static void essai_pa() {
	titre("PA : altitude, cap, vitesse"); depart(2, 2500, 150, 9000); clic("PA_AP"); vole(1); clic("PA_ALT_HOLD"); clic("PA_AT"); clic("PA_HDG_SEL"); vole(20, 10, "ALT"); clic("PA_HDG", 90); vole(60, 10, "virage 90"); clic("PA_SPD", -50); vole(70, 15, "-50 kt");
	titre("Montee FLC vers FL350, puis Mach"); clic("PA_SPD", 60 + 280 - 250); clic("PA_ALT", 350 - (int)lround(P.alt / 100)); clic("PA_FLC"); P.vit = 280; for (int i = 0; i < 30 && A.e.pos.y * FT < 34990; i++) { vole(60, 60, "FLC"); if (!P.en_mach && A.e.mach > 0.75) { P.mach = 0.76; P.en_mach = true; } } vole(300, 60, "croisiere"); printf("CAS: %s\n", cas().c_str()); printf("cabine %.0f ft, dp %.1f\n", A.cab_alt * FT, A.cab_dp);
	titre("Descente VS -2000 vers 10000 ft"); clic("PA_ALT", -250); clic("PA_VS"); vole(0.1); P.vs = -2000; P.en_mach = false; P.vit = 270; for (int i = 0; i < 30 && A.e.pos.y * FT > 10100; i++) vole(60, 120, "VS"); vole(60, 30, "capture");
}
static void essai_vmax() {
	titre("Vitesse maximale en palier, manettes a fond, 38 t, puis 32 t");
	for (double m : {38000., 32000.}) for (double ft : {5000., 15000., 25000., 30000., 35000., 41000.}) { depart(2, ft / FT, 200, m == 38000 ? 13000 : 7000); clic("PA_AP"); vole(.5); clic("PA_ALT_HOLD"); A.levier[0] = A.levier[1] = 1; double v = 0; for (int i = 0; i < 60; i++) { vole(10); if (fabs(A.e.tas - v) < 0.05) break; v = A.e.tas; } printf("FL%03.0f : IAS %3.0f kt, M%.3f, TAS %3.0f kt = %3.0f km/h (VMO/MMO %.0f kt) masse %.0f\n", A.e.pos.y * FT / 100, A.e.cas * KT, A.e.mach, A.e.tas * KT, A.e.tas * 3.6, vmo(), A.e.masse); }
}
static void essai_pique() {
	titre("PA engage en pique, vire, 310 kt"); for (int v : {0, 1}) { depart(2, 3000, 175, 9000); cde("LEVIER_VOLETS", v / 3.); A.m_rou = 0.4; vole(4); A.m_rou = 0; A.m_tan = -0.25; vole(5); A.m_tan = 0; ligne("avant"); clic("PA_AP"); if (v) clic("PA_AT"); vole(30, 2, "PIT"); printf("mode %d pente voulue %.1f\n", P.ver, P.pente_cde); }
}
static int rates = 0;
static void verifie(const char* quoi, bool ok);
static void essai_vnavdec() {
	struct Q { const char* n; int cran; double gaz; bool at, fms, haut; double vit; } l[] = {{"FMS vitesse, volets 16, plein gaz", 2, 1, false, true, false, 0}, {"FMS vitesse, volets 6, plein gaz", 1, 1, false, true, false, 0}, {"250 choisi, volets 16, plein gaz", 2, 1, false, false, false, 250}, {"250 choisi, gaz 60%", 2, 0.6, false, false, false, 250}, {"250 choisi, gaz 45%", 2, 0.45, false, false, false, 250}, {"250 choisi, volets rentres, gaz 45%", 0, 0.45, false, false, false, 250}, {"FMS + automanette, volets 16", 2, 1, true, true, false, 0}, {"vitesse choisie 120, plein gaz", 2, 1, false, false, false, 120}};
	for (auto& q : l) { depart(2, 300, 80, 8000); cde("LEVIER_VOLETS", 0.6667); cde("LEVIER_TRAIN", 1); vole(8); cde("LEVIER_VOLETS", q.cran / 3.0); A.levier[0] = A.levier[1] = q.gaz; P.alt = 25000; if (q.vit) P.vit = q.vit; if (q.fms) { P.vit_man = false; } P.at = q.at; clic("PA_AP"); vole(0.1); clic("PA_VNAV"); double mx = -99, mn = 999, t0 = A.e.t, v0 = A.e.cas * KT; bool ap = true; double tc = 0;
		while (A.e.t < t0 + 120) { if (!q.at) A.levier[0] = A.levier[1] = q.gaz; pas(0.006); mx = std::max(mx, A.e.assiette); if (A.e.t > t0 + 25) mn = std::min(mn, A.e.cas * KT); if (ap && !P.ap) { ap = false; tc = A.e.t - t0; } }
		printf("%-38s depart %.0f kt, consigne %.0f, assiette max %.1f, vitesse min %.0f fin %.0f, alt %.0f, PA %s %.0fs\n", q.n, v0, P.vit, mx, mn, A.e.cas * KT, P.alt_baro, ap ? "tient" : "COUPE a", tc);
		verifie("nez a 18 degres au plus, vitesse au-dessus du plancher, PA engage", mx < 18 && mn > P.v_basse - 2 && ap); }
	auto dur = [](const char* n, double alt_ft, double v, double carb, double cran, double gaz, const char* mode, double choisie, double vz, bool panne) {
		depart(2, alt_ft / FT, v, carb); cde("LEVIER_TRAIN", 1); cde("LEVIER_VOLETS", cran / 3); A.levier[0] = A.levier[1] = 0.5; clic("PA_AP"); vole(6); P.alt = choisie; P.vit = 200; clic(mode); vole(.1); P.vs = vz; if (panne) cde("MOTEUR_G_MARCHE", 0);
		double t0 = A.e.t, mx = -99, bas = 999, sol = 1e9, marge = 99, t_al = -1; bool ap = true; std::string ms;
		while (A.e.t < t0 + 150) { A.levier[0] = A.levier[1] = gaz; pas(0.006); if (P.v_basse > 0) marge = std::min(marge, A.e.cas * KT - P.v_basse); mx = std::max(mx, A.e.assiette); bas = std::min(bas, A.e.cas * KT); sol = std::min(sol, A.e.hsol * FT); ap = ap && P.ap; if (t_al < 0 && LIRE("S_PROT") > 0.5) { t_al = A.e.t - t0; ms = cas(); } }
		printf("%-44s vitesse min %.0f (plancher %+.1f), assiette max %.1f, plus bas %.0f ft, alerte a %.0f s, PA %s, gaz %.2f\n", n, bas, marge, mx, sol, t_al, ap ? "tient" : "COUPE", A.levier[0]);
		verifie("plancher tenu a 4 kt pres, alerte donnee, gaz pas touches", marge > -4 && ap && t_al >= 0 && fabs(A.levier[0] - gaz) < 0.001); };
	dur("VNAV vers 10000, ralenti", 4000, 100, 8000, 0, 0.0, "PA_VNAV", 10000, 0, false);
	dur("ALT, ralenti", 5000, 100, 8000, 0, 0.0, "PA_ALT_HOLD", 5000, 0, false);
	dur("VS +3000, gaz 40%", 5000, 100, 8000, 0, 0.4, "PA_VS", 20000, 3000, false);
	dur("VS +4000 lourd a 38000 ft", 38000, 210, 16000, 0, 0.9, "PA_VS", 45000, 4000, false);
	dur("VNAV volets 16, lourd, moteur gauche coupe", 1500, 95, 16000, 2, 0.6, "PA_VNAV", 10000, 0, true);
	printf("%d faute(s)\n", rates);
}
static void essai_decollage() {
	titre("Decollage 34 t, volets 16"); depart(1, 0, 0, 8000); cde("LEVIER_VOLETS", 0.6667); vole(15); cde("FREIN_PARC", 0); printf("V1 %.0f VR %.0f V2 %.0f  CAS: %s\n", val("S_V1"), val("S_VR"), val("S_V2"), cas().c_str()); double x0 = A.e.pos.x, t0 = A.e.t;
	A.levier[0] = A.levier[1] = 1; while (A.e.cas * KT < val("S_VR") && A.e.t < t0 + 90) pas(0.006); ligne("rotation"); printf("roulement %.0f m en %.0f s\n", A.e.pos.x - x0, A.e.t - t0); double t1 = A.e.t;
	while (A.e.t < t1 + 12) { A.m_tan = borner((10 - A.e.assiette) * 0.06 - A.e.w.z * DEG * 0.05, -0.6, 0.6); pas(0.006); } ligne("+12s"); printf("envol a %.0f m\n", A.e.pos.x - x0);
	cde("LEVIER_TRAIN", 1); for (double f = A.e.t + 20; A.e.t < f;) { A.m_tan = borner((9 - A.e.assiette) * 0.06 - A.e.w.z * DEG * 0.05, -0.6, 0.6); pas(0.006); } A.m_tan = 0; ligne("train"); clic("PA_AP"); vole(0.1); P.vit = 200; P.alt = 5000; clic("PA_FLC"); clic("PA_AT"); vole(30, 10, "PA"); cde("LEVIER_VOLETS", 0); vole(60, 20, "rentre"); printf("CAS: %s\n", cas().c_str());
}
static void essai_ils() {
	titre("Approche ILS puis arrondi manuel, 31 t"); depart(2, 760, 85, 5000, 20); double xs = 0, dist = 0; auto balise = [&] { Etat& e = A.e; xs = 20000; double dx = xs - e.pos.x, dz = 0 - e.pos.z, d = sqrt(dx * dx + dz * dz); dist = d; met("ILS_VU", 1); met("ILS_CAP", 0); met("ILS_LOC", atan2(e.pos.z - 0, dx + 3000) * DEG); met("ILS_DIST", d); met("ILS_GS", atan2(e.pos.y - 15 + 15, d) * DEG - 3); };
	A.e.pos.z = -1500; clic("PA_AP"); vole(0.1); clic("PA_ALT_HOLD"); clic("PA_AT"); P.vit = 160; clic("PA_HDG_SEL"); vole(0.1); P.cap = 20; balise(); vole(0.1); clic("PA_APPR"); cde("LEVIER_VOLETS", 0.6667); double pr = 0; bool f1 = false;
	while (A.e.t < 400 && !A.sol) { balise(); if (dist < 13000 && !f1) { f1 = true; cde("LEVIER_TRAIN", 0); cde("LEVIER_VOLETS", 1); P.vit = round(val("S_VREF") + 5); }
		if (P.ap && A.e.hsol < 60) { clic("PA_AP"); ligne("PA coupe"); printf("ecart axe %.1f m\n", A.e.pos.z); }
		if (!P.ap && A.e.hsol < 60) { double b = A.e.hsol > 9 ? -3 : -0.5 - A.e.hsol * 0.15; A.m_tan = borner((b - A.e.pente) * 0.09 - A.e.w.z * DEG * 0.09, -0.6, 0.7); A.m_rou = borner(-A.e.gite * 0.05, -0.3, 0.3); if (A.e.hsol < 6) { P.at = false; A.levier[0] = A.levier[1] = 0; } }
		pas(0.006); if (A.e.t > pr) { pr = A.e.t + 15; ligne("ILS"); } }
	ligne("touche"); double xt = A.e.pos.x; printf("vz %.1f m/s\n", A.e.vz); A.m_rou = 0; A.m_tan = 0; cde("AUTOBRAKE", 0.2); cde("INVERSEUR_G", 1); cde("INVERSEUR_D", 1); A.levier[0] = A.levier[1] = 0; double t = A.e.t; vole(3); ligne("roule"); printf("spoilers %.1f\n", A.sol_spo); verifie("spoilers sortis tout seuls au toucher", A.sol_spo > 0.9); while (A.e.sol > 1 && A.e.t < t + 90) { if (A.e.t > t + 2 && A.e.sol > 30) A.levier[0] = A.levier[1] = 0; pas(0.006); } ligne("arret"); printf("distance %.0f m en %.0f s, freins %.0f C, spoilers %.1f\nCAS: %s\n", A.e.pos.x - xt, A.e.t - t, A.frein_t[0], A.sol_spo, cas().c_str());
}
// Approche à la main : un pilote qui ramène la croix rose au centre avec 0,35 s de retard, l'avion secoué par la turbulence.
static void essai_croix() {
	titre("Croix rose suivie a la main en approche"); depart(2, 760, 85, 5000, 20); double dist = 0; auto balise = [&] { Etat& e = A.e; double dx = 20000 - e.pos.x, dz = -e.pos.z; dist = sqrt(dx * dx + dz * dz); met("ILS_VU", 1); met("ILS_CAP", 0); met("ILS_LOC", atan2(e.pos.z, dx + 3000) * DEG); met("ILS_DIST", dist); met("ILS_GS", atan2(e.pos.y, dist) * DEG - 3); };
	A.e.pos.z = -1500; balise(); vole(0.1); verifie("ILS visible, aucun mode choisi : pas de croix, seulement les losanges", val("S_FD_G") < 0.5 && val("E_ILS") > 0.5);
	verifie("deux losanges a leur place", fabs(val("E_LOC")) > 0.05); clic("PA_AP"); vole(0.1); clic("PA_FD1"); vole(0.1); if (!P.fd1) { clic("PA_FD1"); vole(0.1); } clic("PA_ALT_HOLD"); clic("PA_AT"); P.vit = 160; clic("PA_HDG_SEL"); vole(0.1); P.cap = 20; vole(0.1); clic("PA_APPR"); vole(0.1); clic("PA_AP"); vole(0.1); cde("LEVIER_VOLETS", 0.6667);
	verifie("croix visible sans pilote automatique", !P.ap && val("S_FD_G") > 0.5); std::vector<std::pair<double, double>> file; double sx = 0, sy = 0, dx = 0, dy = 0, ax = 0, ay = 0, xm = 0, ym = 0; int n = 0, inv = 0, sens = 0; bool f1 = false; std::mt19937 g(7); auto hasard = [&] { return g() / 2147483648.0 - 1; }; double ix = 0, iy = 0; double vx = 0, vz = 0;
	while (A.e.t < 400 && A.e.hsol > 60) { balise(); if (dist < 13000 && !f1) { f1 = true; cde("LEVIER_TRAIN", 0); cde("LEVIER_VOLETS", 1); P.vit = round(val("S_VREF") + 5); }
		file.push_back({val("E_FD_X"), val("E_FD_Y")}); size_t r = 58; double x = file.size() > r ? file[file.size() - r].first : 0, y = file.size() > r ? file[file.size() - r].second : 0;
		ix = borner(ix + x * 0.008 * 0.0015, -0.2, 0.2); iy = borner(iy - y * 0.010 * 0.0015, -0.2, 0.2); A.m_rou = borner(x * 0.008 + ix, -0.5, 0.5); A.m_tan = borner(-y * 0.010 + iy, -0.5, 0.5); vx += (hasard() * 0.05 - vx * 0.01); vz += (hasard() * 0.02 - vz * 0.01); wv.x += vx * 0.006 * 0.2; wv.z += vz * 0.006 * 0.2; pas(0.006);
		if (P.lat == LAT_LOC && P.ver == VER_GS && dist < 11000) { double X = val("E_FD_X"), Y = val("E_FD_Y"); sx += X * X; sy += Y * Y; dx += fabs(X - ax); dy += fabs(Y - ay); n++; xm = std::max(xm, fabs(val("ILS_LOC"))); ym = std::max(ym, fabs(val("ILS_GS"))); int s = X > 6 ? 1 : X < -6 ? -1 : 0; if (s && s != sens) { inv++; sens = s; } } ax = val("E_FD_X"); ay = val("E_FD_Y"); }
	if (!n) n = 1; printf("croix : ecart moyen %.0f x %.0f points, trajet %.0f x %.0f points par seconde, %d inversions ; ecarts maximum LOC %.2f deg, GS %.2f deg ; a 60 m : axe %.0f m, GS %.2f deg, gite %.1f\n", sqrt(sx / n), sqrt(sy / n), dx / (n * 0.006), dy / (n * 0.006), inv, xm, ym, A.e.pos.z, val("ILS_GS"), A.e.gite);
	verifie("suivie a la main, elle mene sur l'axe et la pente", n > 1000 && fabs(A.e.pos.z) < 15 && fabs(val("ILS_GS")) < 0.25); A.m_rou = A.m_tan = 0; printf("%d faute(s)\n", rates);
}
static void essai_irs() {
	titre("IRS et APU au demarrage"); depart(0, 0, 0, 8000); vole(1); verifie("sans batterie : centrales eteintes, pas de suivi", val("S_IRS_MODE1") == 0 && val("S_IRS_MODE3") == 0 && val("S_SUIVI") == 0); auto m = [](int a, int b, int c) { return val("S_IRS_MODE1") == a && val("S_IRS_MODE2") == b && val("S_IRS_MODE3") == c; };
	depart(0, 0, 0, 8000); cde("BATTERIE_AV", 1); cde("BATTERIE_AR", 1); vole(0.5); verifie("batterie sur ON : trois centrales en NAV, toutes seules", m(1, 1, 1) && val("S_SUIVI") == 1);
	verifie("decompte des trois, vers 120 s", val("S_IRS_RESTE1") >= 119 && val("S_IRS_RESTE2") >= 119 && val("S_IRS_RESTE3") >= 119 && val("S_SUIVI") == 1);
	clic("CALAGE_IRS_2"); vole(0.05); verifie("clic : IRS 2 en ATT, les autres en NAV", m(1, 2, 1)); vole(1); verifie("decompte ATT : moins de 20 s", val("S_IRS_RESTE2") > 0 && val("S_IRS_RESTE2") <= 20);
	clic("CALAGE_IRS_2"); vole(0.05); verifie("clic : IRS 2 OFF, sans decompte", m(1, 0, 1) && val("S_IRS_RESTE2") == 0); clic("CALAGE_IRS_2", 3); vole(0.05); verifie("trois clics d'un coup : revient OFF", m(1, 0, 1)); clic("CALAGE_IRS_2"); vole(0.1); verifie("puis NAV", m(1, 1, 1));
	verifie("APU a l'arret", val("S_APU") == 0 && val("S_APU_PHASE") == 0); cde("APU_MARCHE", 1); vole(0.5); cde("APU_MARCHE", 0); vole(10); verifie("APU en demarrage : regime entre 30 et 60 %, reste 10 a 15 s", val("S_APU") > 30 && val("S_APU") < 60 && val("S_APU_PHASE") == 1 && val("S_APU_RESTE") >= 10 && val("S_APU_RESTE") <= 15);
	vole(14); verifie("APU pret au-dessus de 95 %", val("S_APU") > 95 && val("S_APU_PHASE") == 2 && val("S_APU_RESTE") == 0); vole(108); verifie("trois centrales pretes, suivi efface", val("S_IRS1") == 4 && val("S_IRS2") == 4 && val("S_IRS3") == 4 && val("S_SUIVI") == 0);
	cde("APU_MARCHE", -1); vole(3); verifie("APU qui s'arrete", val("S_APU_PHASE") == 3); vole(20); verifie("APU arrete", val("S_APU_PHASE") == 0);
}
static void essai_froid() {
	titre("Demarrage a froid"); depart(0, 0, 0, 8000); auto dit = [&](const char* t) { printf("%5.0fs %-14s apu %3.0f bat %.1fV ac%d%d%d%d dc%d%d s%d hyd %3.0f %3.0f %3.0f air %2.0f %2.0f  n2 %4.1f %4.1f itt %3.0f %3.0f | %s\n", A.e.t, t, A.apu, A.volt_bat, A.ac[0], A.ac[1], A.ac[2], A.ac[3], A.dc[0], A.dc[1], A.dc_sec, A.hyd[0], A.hyd[1], A.hyd[2], A.air[0], A.air[1], A.m[0].n2, A.m[1].n2, A.m[0].itt, A.m[1].itt, cas().c_str()); };
	dit("froid"); cde("BATTERIE_AV", 1); cde("BATTERIE_AR", 1); for (auto n : {"OXYGENE_EQUIPAGE", "OXYGENE_PASSAGERS", "PORTE_POSTE_VERROU"}) cde(n, 1); vole(3); dit("batteries"); cde("APU_MARCHE", 1); vole(0.5); cde("APU_MARCHE", 0); vole(40); dit("apu"); cde("GENERATEUR_APU", 1); vole(2); dit("gen apu"); for (auto n : {"POMPE_CARB_G", "POMPE_CARB_D", "POMPE_HYD_1B", "POMPE_HYD_2B", "POMPE_HYD_3A", "POMPE_HYD_3B"}) cde(n, 0.1); vole(3);
	for (auto s : {"D", "G"}) { std::string c = s; clic("DEMARRAGE_" + c); vole(9); cde("MOTEUR_" + c + "_MARCHE", 1); vole(11); dit("pendant"); vole(25); dit("moteur"); } for (int i = 1; i < 5; i++) cde("GENERATEUR_" + std::to_string(i), 1); cde("NOSE_STEER", 0.1); vole(5); cde("APU_MARCHE", -1); cde("GENERATEUR_APU", 0); vole(20); dit("pret");
}
static void essai_apu() {
	titre("APU : un seul geste suffit"); auto un = [](const char* t, bool bon) { printf("%s %s : apu %.0f\n", bon ? "ok   " : "FAUTE", t, A.apu); };
	depart(0, 0, 0, 8000); cde("BATTERIE_AV", 1); cde("BATTERIE_AR", 1); vole(1); cde("APU_MARCHE", 0); vole(30); un("ON sans START", A.apu > 95); cde("APU_MARCHE", -1); vole(25); un("OFF", A.apu < 1); cde("APU_MARCHE", 1); vole(0.3); cde("APU_MARCHE", 0); vole(30); un("START puis ON", A.apu > 95);
	depart(0, 0, 0, 8000); cde("APU_MARCHE", 0); vole(3); un("ON sans batteries : rien", A.apu < 1); cde("BATTERIE_AV", 1); cde("BATTERIE_AR", 1); vole(30); un("les batteries arrivent", A.apu > 95);
	titre("Survitesse volets et train"); depart(2, 1500, 145, 9000); vole(1); printf("lisse 280 kt : %s\n", cas().c_str()); cde("LEVIER_VOLETS", 0.3333); vole(8); printf("volets %.0f, %.0f kt : %s\n", A.volets, A.e.cas * KT, cas().c_str());
}
static void essai_pannes() {
	titre("Panne moteur droit en croisiere, PA et automanette"); depart(2, 6000, 180, 9000); clic("PA_AP"); vole(.1); clic("PA_ALT_HOLD"); clic("PA_AT"); vole(20); panne("moteur_d"); vole(60, 10, "1 moteur"); printf("CAS: %s\n", cas().c_str());
	titre("Deux moteurs eteints"); A.m[0].sante = 0; vole(40, 10, "plane"); printf("rat %.1f hyd %.0f %.0f %.0f bat %.2f CAS: %s\n", A.rat, A.hyd[0], A.hyd[1], A.hyd[2], A.bat[0], cas().c_str());
	titre("Decrochage lisse, moteurs reduits"); depart(2, 4000, 110, 9000); A.levier[0] = A.levier[1] = 0; double h = 4000; double pr = 0; for (double f = A.e.t + 60; A.e.t < f;) { A.m_tan = borner((h - A.e.pos.y) * 0.01 - A.e.vz * 0.03 + 0.05, -0.5, 1); pas(0.006); if (A.e.t > pr) { pr = A.e.t + 5; ligne(A.pousseur ? "POUSSE" : "ralentit"); } } printf("vsw %.0f alpha max %.1f\n", val("S_VSW"), A.alpha_max);
}
static void essai_vitesses() {
	titre("Croisieres equilibrees"); for (auto c : {std::pair<double, double>{10668, 0.76}, {12497, 0.78}, {13716, 0.74}, {3048, 0.45}}) for (double m : {38000., 32000.}) { depart(2, c.first, c.second * (c.first > 11000 ? 295.07 : 340.29 * sqrt(1 - 0.0065 * c.first / 288.15)), m - MASSE_VIDE); clic("PA_AP"); vole(.1); clic("PA_ALT_HOLD"); clic("PA_AT"); P.en_mach = true; P.mach = c.second; vole(90); printf("FL%.0f M%.2f %2.0ft : ff %4.0f kg/h, n1 %.0f, lev %.2f, aoa %.1f, ass %.1f, stab %.1f, alpha max %.1f\n", A.e.pos.y * FT / 100, A.e.mach, A.e.masse / 1000, A.conso * 3600, A.m[0].n1, A.levier[0], A.e.alpha * DEG, A.e.assiette, A.stab, A.alpha_max); }
}
// Petits systèmes du poste : chaque bouton doit avoir son effet
static void verifie(const char* quoi, bool ok) { printf("%s  %s\n", ok ? "ok   " : "FAUTE", quoi); if (!ok) rates++; }
static bool lu(const char* t) { return cas().find(t) != std::string::npos; }
static void nuage(double s) { for (double f = A.e.t + s; A.e.t < f;) { A.e.pos.y = 4000; pas(0.006); } }
static void essai_boutons() {
	titre("Boutons du poste"); auto croise = [](double alt = 6000) { depart(2, alt, 180, 9000); clic("PA_AP"); vole(.1); clic("PA_ALT_HOLD"); clic("PA_AT"); clic("PA_HDG_SEL"); vole(5); };
	croise(); verifie("centrales alignees en vol", val("S_IRS1") == 4 && val("S_ATT_OK_G") && val("S_CAP_OK_D")); clic("CALAGE_IRS_1"); vole(3); verifie("IRS 1 ATT : assiette sans cap a gauche", val("S_IRS1") == 3 && val("S_ATT_OK_G") == 1 && val("S_CAP_OK_G") == 0 && P.lat == LAT_HDG && lu("IRS 1 ATT MODE"));
	clic("CALAGE_IRS_1"); vole(4); verifie("IRS 1 OFF : plus d'horizon a gauche", val("S_ATT_OK_G") == 0 && val("S_ATT_OK_D") == 1 && P.ap && lu("IRS 1 OFF")); cde("REV_IRS", 1); vole(.1); verifie("REV IRS : centrale 3 des deux cotes", val("S_ATT_OK_G") == 1 && val("S_SRC_IRS_G") == 3); cde("REV_IRS", 0);
	clic("CALAGE_IRS_2"); vole(1); verifie("plus de cap : PA en maintien d'inclinaison", P.lat == LAT_ROLL && P.ap); clic("CALAGE_IRS_2"); vole(1); verifie("plus d'assiette : PA coupe", !P.ap && val("S_FD") == 0); clic("CALAGE_IRS_1"); vole(22); verifie("realignement : assiette d'abord", val("S_IRS1") == 2); vole(235); verifie("puis cap, en vol", val("S_IRS1") == 4);
	croise(4000); clic("SECOURS_REGLAGE_APPUI"); clic("SECOURS_BARO"); vole(.1); bool s1 = val("S_ISIS_STD") != 0; clic("SECOURS_REGLAGE", 3); vole(.1); verifie("secours : STD, pouces, molette", s1 && val("S_ISIS_STD") == 0 && val("S_ISIS_POUCES") == 1 && fabs(val("S_ISIS_QNH_IN") - 29.92 - 0.03) < 0.02); clic("BRT_MOINS", 3); clic("SECOURS_CAGE"); vole(.1); verifie("secours : luminosite, calage en cours", val("S_ISIS_LUM") == 5 && val("S_ISIS_PRET") == 0); vole(10.2); verifie("secours : assiette du moment prise pour zero", val("S_ISIS_PRET") == 1 && fabs(val("S_ISIS_TANG")) * DEG < 0.1);
	clic("MINIMA_G_APPUI"); vole(.1); clic("MINIMA_D", 10); vole(.1); verifie("minima barometriques", val("S_MINIMA_BARO") == 1 && val("S_MINIMA") == 600); clic("MINIMA_D_APPUI"); vole(.1); verifie("retour radiosonde", val("S_MINIMA") == 200);
	met("NAV_POINT", 1); met("NAV_RELEVEMENT", 123); clic("PA_CRS1_APPUI"); vole(.1); met("ILS_VU", 1); met("ILS_CAP", 28); clic("PA_CRS2_APPUI"); vole(.1); verifie("course directe : point, puis ILS", P.crs1 == 123 && P.crs2 == 28); met("ILS_VU", 0);
	clic("PA_FD2"); vole(.1); bool g = val("S_FD_G"), d = val("S_FD_D"); cde("FD_REVERSION_D", 1); vole(.1); verifie("directeur de vol par cote et reversion", g && !d && val("S_FD_D") == 1);
	clic("PA_FLC"); vole(.1); P.vit = 200; clic("VOLANT_G_SYNC"); vole(.1); verifie("SYNC : vitesse du moment", fabs(P.vit - A.e.cas * KT) < 3);
	croise(); cde("STAB_COUPURE_G", 1); vole(.2); bool li = stab_libre(); cde("STAB_CANAL", 0); vole(1); verifie("canal de stabilisateur 1 coupe : panne ; AUTO : canal 2", li && !stab_libre() && lu("STAB TRIM FAIL")); cde("STAB_CANAL", 0.2); verifie("canal 2 choisi", stab_libre());
	croise(); for (int i = 1; i < 5; i++) cde("GENERATEUR_" + std::to_string(i), 0); vole(1); A.rat = 0; bool sans = !A.ac_sec; cde("BUS_SECOURS", 1); vole(.05); bool ond = A.ac_sec && bord.onduleur; cde("GENERATEUR_SECOURS", 1); vole(.05); verifie("barre de secours puis generateur de secours", sans && ond && bord.gen_secours && !bord.onduleur && A.ac_sec);
	croise(); A.gen_panne[2] = A.gen_panne[3] = true; for (auto n : {"POMPE_HYD_1B", "POMPE_HYD_2B", "POMPE_HYD_3A", "POMPE_HYD_3B"}) cde(n, 0.2); cde("CHAUFFAGE_POSTE", 1); vole(20); bool sur = A.charge[0] > 144 && lu("GEN OVERLOAD"); printf("       charge %.0f %%\n", A.charge[0]); vole(45); bool saute = A.gen_panne[0]; clic("DISJONCTEURS"); vole(1); verifie("surcharge, disjonction, rearmement", sur && saute && A.gen[0] && A.gen[1] && A.gen[2]);
	depart(2, 12000, 230, 9000); for (auto n : {"CONDITIONNEMENT_G", "CONDITIONNEMENT_D"}) cde(n, 0); cde("PRESSURISATION_SECOURS", 1); vole(1); A.e.pos.y = 12000; for (double f = A.e.t + 170; A.e.t < f;) { A.e.pos.y = 12000; pas(0.006); } double h1 = bord.hypoxie; bool al = lu("DON OXY MASKS"), mq = bord.masques_cabine; printf("       cabine %.0f ft, hypoxie %.2f, eveil %.2f\n", A.cab_alt * FT, h1, bord.eveil); cde("MASQUES", 1); vole(20); verifie("cabine percee : alerte, masques cabine tombes, gestes faibles, puis masque", h1 > 0.7 && al && mq && bord.hypoxie < h1 && bord.oxy < 1);
	depart(2, 4000, 160, 9000); disa = -0; cde("DEGIVRAGE_PB_G", 0); cde("DEGIVRAGE_SONDES", 0); cde("DEGIVRAGE_MODE", 0); disa = -5; met("NUAGE", 1); nuage(100); verifie("givre : vitre gauche oui, droite non", lu("L WSHLD ICE") && !lu("R WSHLD ICE")); nuage(40); verifie("sondes givrees : ADC 1 perdue, reversion ADC 3", val("S_ADC_OK_G") == 0); cde("REV_ADC", 1); nuage(1); verifie("REV ADC", val("S_ADC_OK_G") == 1); nuage(80); verifie("moteurs eteints par la glace", !A.m[0].tourne && !A.m[1].tourne); cde("ALLUMAGE", 1); nuage(3); verifie("rallumage avec ALLUMAGE", A.m[0].tourne && A.m[1].tourne); cde("DEGIVRAGE_MODE", 0.1); nuage(60); verifie("degivrage AUTO", bord.degivre_ailes && bord.degivre_capot[0] && A.m[0].glace < 0.1); met("NUAGE", 0); disa = 0;
	depart(1, 0, 0, 8000); cde("FREIN_PARC", 1); cde("ESSUIE_GLACE_G", 1); double mx = 0; for (int i = 0; i < 400; i++) { pas(0.006); mx = std::max(mx, val("S_ESSUIE_G")); } verifie("essuie-glace gauche", mx > 0.9 && val("S_ESSUIE_D") < 0.01 && lu("WIPERS ON")); verifie("sa marche est partagee", val("S_ESSUIE_M_G") == 1 || val("S_ESSUIE_M_G") == 2);
	// chez un équipier : ses propres commandes sont muettes, la marche vient du pilote ; le balai du poste et celui de dehors sont le même
	cde("ESSUIE_GLACE_G", -1); vole(4); met("INVITE", 1); met("S_ESSUIE_M_G", 0); met("S_ESSUIE_M_D", 2); double gg = 0, dd = 0, ec = 0, saut = 0, pr = val("S_ESSUIE_D"); for (int i = 0; i < 400; i++) { pas(0.006); gg = std::max(gg, val("S_ESSUIE_G")); dd = std::max(dd, val("S_ESSUIE_D")); ec = std::max(ec, fabs(val("S_ESSUIE_D") - bord.essuie[1])); saut = std::max(saut, fabs(val("S_ESSUIE_D") - pr)); pr = val("S_ESSUIE_D"); }
	verifie("equipier : balais du pilote, un seul mouvement, sans a-coups", gg < 0.01 && dd > 0.9 && ec < 0.06 && saut < 0.06 && val("S_ESSUIE_M_D") == 2); met("S_ESSUIE_M_D", 0); vole(3); verifie("equipier : balai range a l'arret", val("S_ESSUIE_D") < 0.01); met("INVITE", 0); vole(.2); cde("ESSAI_FUITE", 1); vole(1.5); verifie("essai fuite", lu("L BLEED LEAK") && lu("R BLEED LEAK")); cde("ESSAI_FUITE", 0);
	bord.cvr_min = 30; cde("CVR_EFFACER", 1); vole(2.5); verifie("CVR efface au sol", bord.cvr_min < 1 && val("VOY_CVR_EFFACER") == 1); cde("CVR_ESSAI", 1); vole(1); clic("ENREGISTREUR"); vole(.1); verifie("CVR essai, repere", val("VOY_CVR_ESSAI") == 1 && val("S_REPERES") == 1); clic("PORTE_POSTE_APPEL"); vole(2); bool fermee = val("S_PORTE_POSTE") == 0; cde("PORTE_POSTE_VERROU", 0); clic("PORTE_POSTE_APPEL"); vole(2); verifie("porte du poste", fermee && val("S_PORTE_POSTE") == 1);
	cde("ELT", 1); cde("BALISE_SECOURS", 1); vole(.3); verifie("balises", lu("ELT ON") && lu("LOCATOR BEACON ON")); cde("LIAISON_16", 1); vole(1); bool c1 = val("S_LIAISON") == 1; vole(16); bool c2 = val("S_LIAISON") == 2; clic("LIAISON_DONNEES"); vole(1.3); verifie("liaison de donnees", c1 && c2 && val("S_LIAISON") == 0 && lu("DATALINK OFF"));
	cde("RADAR_METEO_MODE", 0.3); cde("RADAR_METEO_SITE", 0.5); cde("RADAR_METEO_GAIN", 0.75); vole(.1); verifie("radar meteo : attente forcee au sol, site, gain", val("S_WXR_MODE") == 5 && val("S_WXR_SITE") == 7.5 && val("S_WXR_GAIN") == 10); cde("SIGNE_CEINTURE", -1); cde("ISSUES_SECOURS", 1); vole(.1); verifie("signaux", val("S_CEINTURE") == 0 && val("S_FUMEE") == 1 && val("S_ISSUES") == 1);
	depart(0, 0, 0, 8000); cde("BATTERIE_AV", 1); cde("GENERATEUR_APU", 1); cde("AIR_APU", 0.1); cde("APU_MARCHE", 0); cde("POMPE_CARB_G", 0.1); A.apu = 100; A.apu_marche = true; cde("VENTILATION_MOTEUR", 1); cde("MOTEUR_G_MARCHE", 1); vole(5); clic("DEMARRAGE_G"); vole(25); verifie("ventilation : tourne sans s'allumer", !A.m[0].tourne && A.m[0].demarreur && A.m[0].n2 > 20); cde("VENTILATION_MOTEUR", 0); vole(1); verifie("puis allumage normal", A.m[0].tourne);
	croise(); cde("REFROIDISSEMENT_MISSION", 0); vole(5); bool avis = lu("MISSION COOL OFF") && val("MISSION_ALIM") > 0.5; for (int i = 0; i < 420; i++) electrique(1); vole(1.5); bool chaude = lu("MISSION OVHT") && val("MISSION_ALIM") < 0.5; double tb = val("S_TEMP_BAIE");
	cde("REFROIDISSEMENT_MISSION", 1); for (int i = 0; i < 300; i++) electrique(1); vole(1); printf("       baie %.0f puis %.0f degres\n", tb, val("S_TEMP_BAIE")); verifie("refroidissement mission : alerte, coupure a chaud, retour", avis && chaude && val("MISSION_ALIM") > 0.5);
	depart(2, 2000, 128, 9000); cde("PA_SPD_MAN", 0.1); vole(0.05); cde("PA_SPD_MAN", 0); vole(1); bool f1 = val("S_VIT_FMS") == 1 && !P.en_mach && P.vit == 250; depart(2, 6500, 200, 9000); cde("PA_SPD_MAN", 0.1); vole(0.05); cde("PA_SPD_MAN", 0); vole(1); bool f2 = !P.en_mach && P.vit == 300; depart(2, 12000, 235, 9000); cde("PA_SPD_MAN", 0.1); vole(0.05); cde("PA_SPD_MAN", 0); vole(1); bool f3 = P.en_mach && fabs(P.mach - 0.76) < 1e-9; clic("PA_SPD", 1); vole(.1); bool f4 = val("S_VIT_FMS") == 0 && fabs(P.mach - 0.765) < 1e-9;
	depart(2, 1000, 75, 9000); cde("LEVIER_VOLETS", 1); cde("PA_SPD_MAN", 0.1); vole(0.05); cde("PA_SPD_MAN", 0); vole(12); printf("       vitesse FMS volets 30 : %.0f, Vref %.0f\n", P.vit, val("S_VREF")); verifie("vitesse FMS : 250, 300, Mach 0,76, volets, molette = manuel", f1 && f2 && f3 && f4 && fabs(P.vit - val("S_VREF") - 5) < 1.5);
	depart(2, 5000, 170, 9000); clic("PA_AP"); clic("PA_ALT", 100); vole(1); clic("PA_VS_MOLETTE", 5); vole(.1); bool m0 = P.ver != VER_VS && P.vs == 0; clic("PA_VS"); vole(.1); double v0 = P.vs; clic("PA_VS_MOLETTE", 15); vole(.1); bool m1 = P.vs == v0 + 1500; clic("PA_VS_MOLETTE", -30); vole(.1); bool m2 = P.vs == v0 - 1500; vole(25); double vz = A.e.vz * FT * 60; printf("       molette de vario : consigne %.0f, vario %.0f\n", P.vs, vz); verifie("molette de vario : rien hors VS, montee, descente, avion qui suit", m0 && m1 && m2 && fabs(vz - P.vs) < 200);
	depart(2, 5000, 170, 9000); clic("PA_AP"); vole(1); clic("PA_VS"); vole(.1); { bool a = P.ver == VER_VS; clic("PA_VS"); vole(.1); double t = P.pente_cde; bool b = P.ver == VER_PIT && P.ap && fabs(t - A.e.pente) < 1; vole(20); bool c = P.ver == VER_PIT && fabs(A.e.pente - t) < 1.5; clic("PA_VS"); vole(.1); verifie("V/S : second appui, tenue d'assiette, puis de nouveau V/S", a && b && c && P.ver == VER_VS); }
	croise(); cde("DEGIVRAGE_MODE", 0); cde("DEGIVRAGE_CAPOT_G", 1); vole(1); verifie("antigivre capot gauche, molette sur OFF", bord.degivre_capot[0] && !bord.degivre_capot[1]);
	printf("%d faute(s)\n", rates);
}
// Décollage avec TOGA seul : l'automanette s'engage, pousse à fond, puis tient la vitesse choisie, même avion mené à la main.
static void essai_toga() {
	titre("TOGA et automanette au decollage"); auto axe = [](double g) { ordre(2004, 1 - 2 * 0.98 * g); };
	auto cabre = [](double ass, double s) { for (double f = A.e.t + s; A.e.t < f;) { A.m_tan = borner((ass - A.e.assiette) * 0.06 - A.e.w.z * DEG * 0.05, -0.6, 0.6); pas(0.006); } };
	for (int fms : {0, 1}) {
		depart(1, 0, 0, 8000); cde("LEVIER_VOLETS", 0.6667); axe(0); vole(15); cde("FREIN_PARC", 0); P.alt = 8000; P.vit = 160; P.vit_man = !fms; double x0 = A.e.t; clic("ENT_TOGA"); vole(4); bool a = P.at && A.levier[0] > 0.99 && F.t["S_FMA_AT"].s == "THRUST" && F.t["S_FMA_VER"].s == "TO";
		while (A.e.cas * KT < val("S_VR") && A.e.t < x0 + 90) pas(0.006); cabre(9, 12); cde("LEVIER_TRAIN", 1); ligne("envol"); bool b = P.at && A.levier[0] > 0.9; double mx = 0; bool speed = false, flc = false;
		for (int i = 0; i < 70; i++) { cabre(5, 1); if (i > 20) mx = std::max(mx, A.e.cas * KT - consigne_cas()); speed |= F.t["S_FMA_AT"].s == "SPEED"; flc |= P.ver == VER_FLC; if (i % 10 == 0) ligne("a la main"); } A.m_tan = 0;
		printf("       consigne %.0f, vitesse %.0f, depassement %.0f kt\n", consigne_cas(), A.e.cas * KT, mx); verifie(fms ? "vitesse FMS : TOGA engage l'automanette, qui tient la vitesse" : "160 kt choisis : TOGA engage l'automanette, qui tient la vitesse", a && b && speed && flc && P.at && mx < 14);
	}
	depart(1, 0, 0, 8000); cde("LEVIER_VOLETS", 0.6667); axe(0); vole(5); cde("FREIN_PARC", 0); P.alt = 8000; clic("ENT_TOGA"); vole(2); axe(0.5); vole(.2); axe(0.98); vole(6); bool a = P.at && A.levier[0] > 0.99; axe(0.2); vole(.5); verifie("gaz recules pendant le decollage : l'automanette rend la main", a && !P.at && A.levier[0] < 0.25);
	depart(1, 0, 0, 8000); cde("LEVIER_VOLETS", 0.6667); axe(0); vole(15); cde("FREIN_PARC", 0); P.alt = 0; double t0 = A.e.t; clic("ENT_TOGA"); while (A.e.cas * KT < val("S_VR") && A.e.t < t0 + 90) pas(0.006); cabre(9, 45); A.m_tan = 0; ligne("alt 0"); verifie("altitude choisie oubliee a 0 : jamais au ralenti", P.at && P.ver == VER_TO && A.levier[0] > 0.2 && P.alt_baro > 1500);
	depart(2, 200, 75, 7000); cde("LEVIER_VOLETS", 1); cde("LEVIER_TRAIN", 0); P.alt = 5000; P.vit = 180; A.levier[0] = A.levier[1] = 0.4; vole(5); clic("ENT_TOGA"); vole(3); verifie("remise des gaz : pousse aussitot", P.at && P.ver == VER_GA && A.levier[0] > 0.95); clic("PA_AP"); vole(60, 20, "GA"); verifie("puis montee, pilote auto engage", P.ap && P.alt_baro > 2500);
	printf("%d faute(s)\n", rates);
}
// Vitesse choisie à la molette, en palier VNAV, automanette engagée ; manettes réelles qui tremblent ou qu'on a poussées un peu.
static void essai_vitesse() {
	titre("Vitesse choisie, automanette en palier VNAV");
	auto axe = [](int i, double g) { ordre(2005 + i, 1 - 2 * 0.98 * g); };
	for (int cas_gaz = 0; cas_gaz < 4; cas_gaz++) for (double masse : {4000., 16000.}) {
		depart(2, 15000 / FT, 190, masse); clic("PA_AP"); clic("PA_AT"); vole(.1); P.alt = 15000; clic("PA_ALT_HOLD"); vole(5); P.vit_man = true; P.en_mach = false; P.vit = 280; vole(60); P.alt = 8000; met("NAV_VNAV_OK", 1); met("NAV_VNAV_ALT", 15000); met("NAV_VNAV_DIST", 37000); clic("PA_VNAV"); vole(5);
		if (cas_gaz) { axe(0, .6); axe(1, .6); vole(.1); } if (cas_gaz == 2) axe(0, .7); if (cas_gaz == 3) axe(0, .7);
		double v0 = A.e.cas * KT; P.vit = 220; for (int i = 0; i < 1200; i++) { if (cas_gaz == 1) { axe(0, .6 + .01 * (i % 3)); axe(1, .6 + .01 * (i % 2)); } if (cas_gaz == 3) axe(0, .7 + .01 * (i % 3)); vole(.1); }
		printf("       gaz %d, carburant %.0f : %.0f -> %.0f kt pour 220 (plancher %.0f), leviers %.2f %.2f, AT %d, %s %s\n", cas_gaz, masse, v0, A.e.cas * KT, P.v_basse + 5, A.levier[0], A.levier[1], P.at, F.t["S_FMA_AT"].s.c_str(), F.t["S_FMA_VER"].s.c_str());
		verifie("la vitesse descend a la consigne", !P.at || fabs(A.e.cas * KT - std::max(220., P.v_basse + 5)) < 6);
	}
	printf("%d faute(s)\n", rates);
}
// Route du FMS : rejoindre une branche et virer d'une branche à l'autre. Même anticipation que Systems/navigation.lua.
static void essai_route() {
	titre("Suivi de route : rejoindre et virer en douceur"); const double NM = 1852;
	auto depuis = [](double v, double alt) { depart(2, alt, v, 9000); P.vit = round(A.e.cas * KT); clic("PA_AP"); clic("PA_AT"); vole(.1); clic("PA_ALT_HOLD"); vole(10); P.vit = round(A.e.cas * KT); A.e.pos.x = A.e.pos.z = 0; met("NAV_POINT", 1); };
	for (double v : {130., 230.}) {
		depuis(v, v > 200 ? 9000 : 2500); A.e.pos.z = 3 * NM; met("NAV_AXE", 0); met("NAV_XTK", A.e.pos.z); clic("PA_NAV"); double g = 0, r = 0, bas = 0; for (double f = A.e.t + 260; A.e.t < f;) { met("NAV_XTK", A.e.pos.z); pas(0.012); g = std::max(g, fabs(A.e.gite)); r = std::max(r, fabs(A.e.route > 180 ? A.e.route - 360 : A.e.route)); bas = std::min(bas, A.e.pos.z); }
		printf("       %.0f m/s : gite %.0f, angle %.0f, depassement %.0f m, reste %.0f m\n", v, g, r, -bas, A.e.pos.z); verifie("rejoindre la route a 3 NM : 30 degres au plus, sans la depasser", r < 32 && g < 28 && bas > -150 && fabs(A.e.pos.z) < 60);
		for (double angle : {40., 90.}) {
			depuis(v, v > 200 ? 9000 : 2500); met("NAV_AXE", 0); met("NAV_XTK", 0); clic("PA_NAV"); vole(1); double L = 25 * NM, c = cos(angle * RAD), s = sin(angle * RAD), dehors = 0, gm = 0; bool vire = false; double R = A.e.tas * A.e.tas / (G0 * tan(20 * RAD)), avance = std::max(1.5 * NM, R * tan(angle / 2 * RAD) + A.e.tas * 4), tv = 0;
			for (double f = A.e.t + 700; A.e.t < f && A.e.t < (vire ? tv + 200 : f);) { double x = A.e.pos.x - L, z = A.e.pos.z; if (!vire && -x < avance) { vire = true; tv = A.e.t; met("NAV_AXE", angle); } double e = vire ? -x * s + z * c : z; met("NAV_XTK", e); if (vire) dehors = std::max(dehors, -e); gm = std::max(gm, fabs(A.e.gite)); pas(0.012); if (vire && A.e.t - tv > 199) { printf("       %.0f m/s, virage %.0f : anticipe %.1f NM, deborde %.0f m, gite %.0f, reste %.0f m\n", v, angle, avance / NM, dehors, gm, e); verifie("virage pris avant le point, sans deborder", vire && dehors < 400 && gm < 28 && fabs(e) < 100); break; } }
		}
	}
	printf("%d faute(s)\n", rates);
}
// FLC : la montée va jusqu'à l'altitude choisie, même si le pilote tourne la molette pendant la montée ou la prise d'altitude
static void essai_flc() {
	titre("FLC : montee jusqu'a l'altitude choisie");
	auto debut = [](double alt, double choisie, double carb = 9000, bool at = true) { depart(2, alt / FT, 135, carb); clic("PA_AP"); if (at) clic("PA_AT"); vole(.1); P.alt = choisie; clic("PA_FLC"); vole(.1); };
	auto fin = [](const char* t, double voulue, double duree) { vole(duree); ligne(); verifie(t, fabs(P.alt_baro - voulue) < 100); };
	for (double carb : {5000., 9000., 19000.}) for (double choisie : {10000., 13000., 20000.}) { debut(3000, choisie, carb); char t[80]; snprintf(t, 80, "%.0f t vers %.0f ft", A.e.masse / 1000, choisie); fin(t, choisie, 1100); }
	debut(3000, 7000); while (P.ver == VER_FLC && A.e.t < 400) pas(0.006); printf("       prise de 7000 ft commencee a %.0f ft\n", P.alt_baro); clic("PA_ALT", 30); fin("7000, puis 10000 choisi pendant la prise d'altitude", 10000, 400);
	debut(3000, 5000); while (P.alt_baro < 4000) pas(0.006); for (int i = 0; i < 50; i++) { clic("PA_ALT"); vole(0.25); } fin("molette tournee lentement de 5000 a 10000 en montant", 10000, 500);
	debut(6000, 5000); clic("PA_VS"); vole(.1); P.vs = 3000; vole(8); for (int i = 0; i < 80; i++) { clic("PA_ALT"); vole(0.1); } fin("VS +3000, molette qui traverse l'altitude de l'avion, vers 13000", 13000, 400);
	debut(3000, 7000); vole(300); clic("PA_ALT", 30); fin("7000 deja tenu : la molette seule ne fait pas partir l'avion", 7000, 60); clic("PA_FLC"); fin("puis FLC : 10000", 10000, 400);
	for (int at : {0, 1}) for (double carb : {9000., 19000.}) {   // de 30 000 a 40 000 ft, vitesse geree par le calculateur, avion plus lent que voulu
		depart(2, 30000 / FT, 235 / KT * 1.6, carb); clic("PA_AP"); vole(.2); clic("PA_ALT_HOLD"); vole(.1); if (at) clic("PA_AT"); vole(20); P.vit_man = false; P.alt = 40000; clic("PA_FLC"); vole(45); double vs = A.e.vz * FT * 60, c0 = A.e.cas * KT; int pr = P.prot; vole(120); ligne(at ? "FLC 40000" : "sans AT");
		if (at) { char t[90]; snprintf(t, 90, "FLC 30000 vers 40000, %.0f t : monte en moins d'une minute, sans perdre de vitesse", A.e.masse / 1000); verifie(t, vs > 250 && c0 > 230 && P.alt_baro > 30800 && P.ver == VER_FLC); } else verifie("FLC sans automanette ni gaz : ADD THRUST", pr == 1 && fabs(P.alt_baro - 30000) < 800);
	}
	{ depart(2, 5000, 170, 9000); P.alt = 10000; cde("PA_ALT_UNITE", 0.1); clic("PA_ALT", 1); vole(.1); bool a = fabs(P.alt - 3100 * FT) < 1 && val("S_SEL_ALT_M") == 3100 && val("S_EN_METRES") == 1; clic("PA_ALT_APPUI"); vole(.1); bool b = val("S_SEL_ALT_M") == 3000; cde("PA_ALT_UNITE", 0); vole(.1); clic("PA_ALT", 1); vole(.1); verifie("couronne FT / M : cent metres par cran, puis pieds", a && b && val("S_EN_METRES") == 0 && fabs(P.alt - 3000 * FT - 100) < 1); }
	debut(3000, 13000, 9000, false); A.levier[0] = A.levier[1] = 0.6; fin("sans automanette, manettes a 60 %", 13000, 1500);
	debut(3000, 13000, 9000, false); A.levier[0] = A.levier[1] = 0.4; vole(1500); ligne("info"); printf("       (sans automanette, manettes a 40 %% : la poussee manque, l'avion monte a peine)\n");
	debut(3000, 13000); auto axe = [](double g) { ordre(2004, 1 - 2 * 0.98 * g); }; axe(0.4); vole(0.1); clic("PA_AT"); if (P.at) vole(.1); if (!P.at) { clic("PA_AT"); vole(.1); } double mini = 1; for (double t = A.e.t + 200; A.e.t < t;) { axe(0.4 + 0.004 * sin(A.e.t * 40)); pas(0.006); if (A.e.t > t - 180 && P.ver == VER_FLC) mini = std::min(mini, A.levier[0]); } ligne("axe"); printf("       manette la plus basse %.2f, automanette %d\n", mini, P.at); verifie("manette des gaz du joueur qui tremble : l'automanette garde la poussee", P.at && mini > 0.7);
	axe(0.4); vole(.1); for (int i = 0; i < 60; i++) { axe(0.4 + i * 0.005); vole(0.02); } verifie("vrai geste lent sur les gaz : l'automanette rend la main", !P.at && fabs(A.levier[0] - 0.695) < 0.02);
	printf("%d faute(s)\n", rates);
}
static void essai_mains() {
	titre("Un seul pilote : passage des commandes au copilote et retour"); depart(2, 3000, 150, 9000); auto axe = [](double g) { ordre(2004, 1 - 2 * 0.98 * g); };
	axe(0.6); vole(0.2); ordre(2002, 0.2); verifie("commandant : son manche passe tel quel, tout de suite", A.m_rou == 0.2); double l0 = A.levier[0];
	met("MB_COPI_R", -0.8); met("MB_COPI_G", 0.1); vole(0.5); verifie("le manche du copilote est ignore tant qu'il n'a pas la main", A.m_rou == 0.2 && A.levier[0] == l0);
	met("QUI_PILOTE", 1); vole(0.5); verifie("main donnee mais liaison muette : le commandant garde le manche", A.m_rou == 0.2);
	met("MB_COPI_OK", 1); vole(1); ordre(2002, 1); ordre(2001, 1); axe(0.9); vole(0.3); verifie("copilote aux commandes : le manche et les gaz du commandant ne font plus rien", fabs(A.m_rou + 0.8) < 0.01 && fabs(A.m_tan) < 0.01 && A.levier[0] == l0);
	met("MB_COPI_G", 0.12); vole(0.2); bool sage = A.levier[0] == l0; met("MB_COPI_G", 0.3); vole(0.2); verifie("sa manette des gaz ne saute pas a la prise, puis repond", sage && fabs(A.levier[0] - 0.3) < 1e-6 && fabs(A.levier[1] - 0.3) < 1e-6);
	met("MB_COPI_R", 0); vole(0.06); double mi = A.m_rou; vole(0.4); verifie("manche du copilote lisse entre deux messages", mi < -0.05 && fabs(A.m_rou) < 0.01);
	ordre(2002, 0.5); ordre(2001, 0); met("MB_COPI_OK", 0); vole(0.06); double m1 = A.m_rou; vole(1); verifie("liaison perdue : retour au commandant, sans a-coup", m1 < 0.4 && A.m_rou == 0.5 && A.m_tan == 0); ordre(2002, 0);
	axe(0.91); vole(0.1); sage = fabs(A.levier[0] - 0.3) < 1e-6; axe(0.8); vole(0.1); verifie("ses gaz ne sautent pas au retour, puis repondent", sage && fabs(A.levier[0] - 0.8) < 0.01);
	met("QUI_PILOTE", 0); printf("%d faute(s)\n", rates);
}
// VNAV : altitudes des points suivies. Même calcul que Systems/navigation.lua : prochain point qui a une altitude, distance le long de la route.
struct Pt { double nm, alt; };   // alt < 0 : point sans altitude
static double vn_haut, vn_bas, vn_vmax; static std::vector<double> vn_passe;
static void vole_route(const std::vector<Pt>& r, double jusqu, bool dit = false) {
	size_t k = 0; vn_haut = -1e9; vn_bas = 1e9; vn_vmax = -1e9; vn_passe.clear(); double pro = A.e.t; int av = -1;
	while (A.e.pos.x / 1852 < jusqu) {
		double x = A.e.pos.x / 1852; if (k + 1 < r.size() && r[k].nm - x < 1.5) { vn_passe.push_back(P.alt_baro); k++; }
		size_t n = k; while (n < r.size() && r[n].alt < 0) n++; bool c = n < r.size(); met("NAV_VNAV_OK", c); if (c) { met("NAV_VNAV_ALT", r[n].alt); met("NAV_VNAV_DIST", std::max(0.0, fabs(r[n].nm - x) - (n + 1 < r.size() ? 2.7 : 1.2)) * 1852); }
		pas(0.012); vn_haut = std::max(vn_haut, P.alt_baro); vn_bas = std::min(vn_bas, P.alt_baro); vn_vmax = std::max(vn_vmax, A.e.cas * KT - vmo());
		if (dit && (A.e.t > pro || (P.ver == VER_VNAV ? P.vn : -1) != av)) { pro = A.e.t + 60; av = P.vn; char t[20]; snprintf(t, 20, "%.0f NM", x); ligne(t); }
	}
}
static void essai_vnav(bool dit) {
	titre("VNAV : altitude des points"); auto pres = [](double a, double b, double e = 120) { return fabs(a - b) < e; };
	auto debut = [](double alt, double choisie, double v, double vit) { depart(2, alt / FT, v, 9000); clic("PA_AP"); clic("PA_AT"); vole(.1); P.vit = vit; P.alt = alt; clic("PA_ALT_HOLD"); vole(20); P.alt = choisie; A.e.pos.x = 0; };
	auto vnav = [] { clic("PA_VNAV"); };
	debut(5000, 20000, 145, 250); vnav(); vole_route({{20, -1}, {45, 10000}, {90, 16000}, {150, -1}, {200, -1}}, 190, dit);
	printf("       passages : %.0f, %.0f, %.0f, %.0f ft, maxi %.0f\n", vn_passe[0], vn_passe[1], vn_passe[2], vn_passe[3], vn_haut); verifie("montee : 10000 et 16000 tenus, puis altitude choisie", pres(vn_passe[1], 10000) && pres(vn_passe[2], 16000) && pres(P.alt_baro, 20000) && vn_haut < 20120);
	debut(20000, 4000, 200, 280); vnav(); double h0 = P.alt_baro; vole_route({{25, -1}, {60, 10000}, {90, -1}, {110, 5000}}, 20, dit); verifie("descente : palier tant que la pente n'est pas atteinte", pres(P.alt_baro, h0) && P.ver == VER_VNAV);
	debut(20000, 4000, 200, 280); vnav(); vole_route({{25, -1}, {60, 10000}, {90, -1}, {110, 5000}}, 109.5, dit); printf("       passages : %.0f, %.0f, %.0f ft, fin %.0f, mini %.0f, vitesse maximale %+.0f kt\n", vn_passe[0], vn_passe[1], vn_passe[2], P.alt_baro, vn_bas, vn_vmax); verifie("descente : 10000 au point, 5000 au dernier, jamais plus bas", pres(vn_passe[1], 10000) && pres(P.alt_baro, 5000) && vn_bas > 4880 && vn_vmax < 0);
	vole_route({{0, 5000}}, 130, dit); verifie("apres le dernier point : son altitude reste tenue", pres(P.alt_baro, 5000));
	debut(20000, 12000, 200, 280); vnav(); vole_route({{50, 5000}, {120, -1}}, 48, dit); verifie("butee : arret a l'altitude choisie (12000) malgre un point a 5000", pres(P.alt_baro, 12000) && vn_bas > 11880);
	debut(20000, 25000, 200, 280); vnav(); vole_route({{50, 5000}, {120, -1}}, 48, dit); verifie("altitude choisie plus haute que l'avion, point plus bas : palier, pas de descente", pres(P.alt_baro, 20000, 150));
	P.alt = 5000; vole_route({{70, 5000}, {120, -1}}, 69, dit); printf("       rattrapage : %.0f ft, %+.0f kt\n", P.alt_baro, vn_vmax); verifie("molette baissee ensuite : la descente part, 4,5 degres au plus, sans survitesse", P.alt_baro < 14000 && vn_vmax < 0);
	{   // le cas du 30/12 : palier à 15000, point à 20 NM changé à 8000, molette ALT restée à 15000
		debut(15000, 15000, 200, 280); vnav(); vole_route({{60, 15000}, {120, -1}}, 40, dit); bool rien = LIRE("S_PROT") == 0; double v0 = 0; vole_route({{60, 8000}, {120, -1}}, 43, dit); bool dit4 = LIRE("S_PROT") == 4 && pres(P.alt_baro, 15000); P.alt = 8000; v0 = A.e.pos.x / 1852; vole_route({{60, 8000}, {120, -1}}, 45, dit); bool part = LIRE("S_PROT") == 0 && A.e.vz * FT * 60 < -1000; vole_route({{66, 8000}, {120, -1}}, 65, dit);
		printf("       molette baissee a %.0f NM, fin %.0f ft\n", v0, P.alt_baro); verifie("altitude du point baissee au FMS : message tant que la molette retient, puis descente", rien && dit4 && part && pres(P.alt_baro, 8000));
		debut(15000, 15000, 200, 280); vnav(); vole_route({{100, 8000}, {160, -1}}, 20, dit); verifie("descente encore loin : pas de message", LIRE("S_PROT") == 0);
	}
	debut(8000, 5000, 160, 250); vnav(); vole_route({{40, 15000}, {80, -1}}, 38, dit); verifie("point plus haut, altitude choisie plus basse : palier", pres(P.alt_baro, 8000));
	debut(9000, 6000, 160, 250); vnav(); vole_route({{30, -1}, {60, -1}}, 58, dit); verifie("aucune altitude dans la route : altitude choisie, jamais 0 ft", pres(P.alt_baro, 6000) && vn_bas > 5900);
	met("FMS_CRS", 50); met("FMS_CRS_N", 1); vole(.1); verifie("course donnee par le FMS (ILS ou TACAN choisi)", P.crs1 == 50 && P.crs2 == 50); clic("PA_CRS1"); vole(.1); verifie("puis la molette de course garde la main", P.crs1 != 50 && P.crs2 == 50);
	met("ILS_VU", 1); vole(.1); bool sans = LIRE("E_SOURCE_ILS") > 0.5; met("ILS_FMS", 1); vole(.1); verifie("ILS choisi au FMS et recu : le PFD passe sur l'ILS", !sans && LIRE("E_SOURCE_ILS") > 0.5); met("ILS_VU", 0); vole(.1); verifie("pas recu : le PFD reste sur la route", LIRE("E_SOURCE_ILS") < 0.5); met("ILS_FMS", 0);
	met("NAV_ALT_POINT", 0); debut(6000, 0, 150, 250); vnav(); vole_route({{30, 3000}, {60, -1}}, 28, dit); verifie("altitude choisie a 0 : le point a 3000 est tenu", pres(P.alt_baro, 3000));
	debut(35000, 10000, 230, 280); cde("PA_SPD_MAN", 0.1); vole(0.05); cde("PA_SPD_MAN", 0); vnav(); vole_route({{130, 10000}, {200, -1}}, 128, dit); printf("       a 128 NM : %.0f ft, vitesse maximale %+.0f kt\n", P.alt_baro, vn_vmax); verifie("de 35000 a 10000 ft, vitesse FMS, sans survitesse", pres(P.alt_baro, 10000) && vn_vmax < 0);
	debut(5000, 12000, 145, 250); vnav(); vole(40); for (int i = 0; i < 30; i++) { clic("PA_ALT"); vole(0.3); } vole_route({{300, -1}}, 90, dit); verifie("molette tournee pendant la montee VNAV : nouvelle altitude atteinte", pres(P.alt_baro, 15000));
	printf("%d faute(s)\n", rates);
}
// Sort tous les paramètres d'un moment du vol, pour dessiner les écrans hors jeu (outils/ecrans/apercu_jeu.lua)
// Arrivée complète, comme Systems/fms_approche.lua la pose : IF dans l'axe (25 ou 15 NM), FA à 9 NM, piste. NAV + VNAV, puis APPR dès que l'ILS est reçu.
static void essai_arrivee() {
	titre("Arrivee : route, altitudes, puis ILS");
	for (int loin : {1, 0}) {
		double seuil = loin ? 70 : 32, xi = seuil - (loin ? 25 : 15), h0 = loin ? 20000 : 6000, hi = loin ? 6000 : 3500; size_t k = 0; double nm[] = {xi, seuil - 9, seuil}, h[] = {hi, 2500, 50};
		depart(2, h0 / FT, loin ? 200 : 130, 7000); clic("PA_AP"); clic("PA_AT"); vole(.1); P.alt = h0; clic("PA_ALT_HOLD"); vole(20); P.vit_man = false; P.alt = 2500; A.e.pos.x = 0; A.e.pos.z = 0; met("NAV_POINT", 1); met("NAV_AXE", 0); clic("PA_NAV"); clic("PA_VNAV");
		bool appr = false, sous = false; double a_if = 0, a_fa = 0, bas = 1e9, d_gs = 0, d = seuil, pr = 0, t0 = A.e.t;
		while (d > 2 && !A.sol && A.e.t < t0 + 2400) {
			double x = A.e.pos.x / 1852, z = A.e.pos.z; d = seuil - x; if (k < 2 && nm[k] - x < 1.5) { (k ? a_fa : a_if) = P.alt_baro; k++; }
			met("NAV_XTK", z); met("NAV_VNAV_OK", 1); met("NAV_VNAV_ALT", h[k]); met("NAV_VNAV_DIST", std::max(0.0, nm[k] - x - (k == 2 ? 0 : 2.7)) * 1852);
			bool recu = d < 25; met("ILS_VU", recu); met("ILS_CAP", 0); met("ILS_LOC", atan2(z, d * 1852 + 3000) * DEG); met("ILS_DIST", d * 1852); met("ILS_GS", atan2(A.e.pos.y - 15, d * 1852) * DEG - 3);
			if (recu && !appr) { appr = true; clic("PA_APPR"); } if (d < 14) cde("LEVIER_VOLETS", 0.6667); if (d < 8) { cde("LEVIER_TRAIN", 0); cde("LEVIER_VOLETS", 1); }
			if (P.ver == VER_GS && !d_gs) d_gs = d; if (!d_gs) bas = std::min(bas, P.alt_baro); if (d_gs && fabs(val("ILS_GS")) > 0.6 && d < d_gs - 2) sous = true;
			pas(0.012); if (A.e.t > pr) { pr = A.e.t + 60; char t[20]; snprintf(t, 20, "%.0f NM", d); ligne(t); }
		}
		printf("       IF %.0f ft, FA %.0f ft, mini avant la pente %.0f ft, pente prise a %.1f NM\n", a_if, a_fa, bas, d_gs);
		verifie(loin ? "25 NM : altitude du premier point, axe et pente pris seuls" : "15 NM : altitude du premier point, axe et pente pris seuls", fabs(a_if - hi) < 250 && bas > 2350 && d_gs > 6 && P.lat == LAT_LOC && P.ver == VER_GS && !sous && fabs(val("ILS_GS")) < 0.3);
		met("ILS_VU", 0); met("NAV_POINT", 0); met("NAV_VNAV_OK", 0); cde("LEVIER_VOLETS", 0); cde("LEVIER_TRAIN", 1);
	}
}
static void essai_etat(const char* f, const std::string& quoi) {
	if (quoi == "approche" || quoi == "nuit") { depart(2, 760, 78, 5000, 20); clic("PA_AP"); clic("PA_AT"); cde("LEVIER_VOLETS", 1); cde("LEVIER_TRAIN", 0); vole(.1); P.vit = 125; met("ILS_VU", 1); met("ILS_CAP", 28); met("ILS_LOC", 0.7); met("ILS_GS", -0.2); met("ILS_DIST", 14200); vole(1); clic("PA_APPR"); vole(26); met("ILS_VU", 1);
		// piste synthétique : 2500 x 45 m, seuil à 4 km devant et 80 m à gauche, sous une pente de 3 degrés, axe décalé de 4 degrés
		double c = A.e.cap * RAD, k = c + 4 * RAD; Vec s = A.e.pos + Vec{cos(c), 0, sin(c)} * 4000 - Vec{-sin(c), 0, cos(c)} * 80; s.y -= 4000 * tan(3 * RAD);
		met("PISTE_VUE", 1); met("PISTE_LARGEUR", 45); met("PISTE_X1", s.x); met("PISTE_Y1", s.y); met("PISTE_Z1", s.z); met("PISTE_X2", s.x + cos(k) * 2500); met("PISTE_Y2", s.y); met("PISTE_Z2", s.z + sin(k) * 2500); piste_synthetique();
		// relief d'exemple : trois lignes de crêtes
		if (quoi == "nuit") met("S_CAMERA", 1);
		const double D[3] = {5000, 14000, 45000}, H[3] = {60, 420, 2300}; for (int l = 0; l < 3; l++) for (int i = 0; i < 180; i++) { double a = 2 * i * RAD, h = H[l] * (0.55 + 0.3 * sin(a * 7 + l * 2) + 0.2 * sin(a * 17 + l) + 0.12 * sin(a * 41 + 3 * l)); std::string n = "RL" + std::to_string(l + 1) + "_" + std::to_string(i);
			param(n + "V").ecrire(l > 0 || sin(a * 9) > 0.2); param(n + "X").ecrire(A.e.pos.x + cos(a) * D[l]); param(n + "Y").ecrire(s.y + h); param(n + "Z").ecrire(A.e.pos.z + sin(a) * D[l]); }
		vole(.1); }
	else if (quoi == "sol") { depart(1, 0, 0, 8000); cde("LEVIER_VOLETS", 0.6667); vole(15); }
	else if (quoi == "froid") { depart(0, 0, 0, 8000); vole(3); }
	else if (quoi == "demarrage") { depart(0, 0, 0, 8000); cde("BATTERIE_AV", 1); cde("BATTERIE_AR", 1); vole(4); clic("CALAGE_IRS_3", 1); cde("APU_MARCHE", 1); vole(0.5); cde("APU_MARCHE", 0); vole(14); }
	else { depart(2, 6000, 180, 9000); clic("PA_AP"); vole(.1); clic("PA_ALT_HOLD"); clic("PA_AT"); clic("PA_HDG_SEL"); clic("PA_HDG", 60); if (quoi == "panne") { panne("moteur_d"); panne("hyd_1"); panne("gen_1"); } vole(20); }
	FILE* o = fopen(f, "w"); for (auto& k : F.t) if (!k.second.s.empty()) fprintf(o, "%s\t%s\n", k.first.c_str(), k.second.s.c_str()); else fprintf(o, "%s\t%.9g\n", k.first.c_str(), k.second.v); fclose(o); ligne(quoi.c_str());
}
static void essai_gouvernes() {
	titre("Gouvernes : sens, course, vitesse, effet"); float d[1800] = {}; auto args = [&] { arguments(d, 1800); }; auto pose = [](std::pair<double, double> c) { depart(2, c.first, c.second < 100 ? 90 : c.second, 9000); if (c.second > 100) return vole(5); clic("PA_AP"); clic("PA_AT"); vole(.1); clic("PA_ALT_HOLD"); cde("LEVIER_VOLETS", 1); cde("LEVIER_TRAIN", 0); P.vit = 130; vole(50); clic("PA_AT"); clic("PA_AP"); vole(.1); };
	for (auto c : {std::pair<double, double>{1500, 70}, {2500, 130}, {11000, 235}}) {
		pose(c); double k = A.e.cas * KT;
		A.m_rou = 1; double t = A.e.t, t45 = 0, px = 0, aj = 0; while (A.e.t < t + 6 && fabs(A.e.gite) < 60) { pas(0.006); px = std::max(px, A.e.w.x * DEG); aj = std::max(aj, A.gau); if (!t45 && fabs(A.e.gite) > 45) t45 = A.e.t - t; } args();
		printf("%4.0f kt M%.2f | manche a droite : aileron %.1f (arg G %.2f D %.2f), spoilers G %.2f D %.2f, %.0f deg/s, 45 deg en %.1f s, gite %+.0f\n", k, A.e.mach, aj, d[12], d[11], d[123], d[120], px, t45, A.e.gite);
		pose(c); double as = A.e.assiette, nzm = 0; A.m_tan = 0.5; t = A.e.t; double q1 = 0; while (A.e.t < t + 2) { pas(0.006); q1 = std::max(q1, A.e.w.z * DEG); nzm = std::max(nzm, A.e.nz); } args(); printf("      demi-manche arriere 2 s : profondeur %.1f (arg %.2f), %.1f deg/s, nz max %.2f, assiette %+.1f\n", A.prof, d[15], q1, nzm, A.e.assiette - as);
		pose(c); double cp = A.e.cap; A.m_lac = 1; vole(3); args(); printf("      palonnier a droite 3 s : direction %.1f (arg %.2f), derapage %.1f, cap %+.1f, gite %+.1f\n", A.dir, d[17], A.e.beta * DEG, angle180(A.e.cap - cp), A.e.gite);
	}
	titre("Temps de braquage et compensateurs"); depart(2, 2500, 130, 9000); double t = A.e.t; for (int n : {1, 2, 3}) { cde("LEVIER_VOLETS", n / 3.); t = A.e.t; while (fabs(A.volets - CRANS_VOLETS[n]) > 0.05 && A.e.t < t + 60) pas(0.006); args(); printf("volets %2.0f en %.0f s, becs %.2f, args %.2f %.2f / %.2f\n", CRANS_VOLETS[n], A.e.t - t, A.becs, d[9], d[10], d[13]); }
	cde("LEVIER_VOLETS", 0); vole(20); double s0 = A.stab; cde("TRIM_STAB", -1); vole(3); cde("TRIM_STAB", 0); args(); printf("compensateur 3 s : stabilisateur %.2f -> %.2f (arg %.2f)\n", s0, A.stab, d[1723]); cde("TRIM_AILERON", 1); vole(3); cde("TRIM_AILERON", 0); cde("TRIM_DIRECTION", 1); vole(3); cde("TRIM_DIRECTION", 0); printf("compensateurs roulis %.1f, lacet %.1f\n", A.trim_g, A.trim_d);
	depart(2, 5000, 170, 9000); double v0 = A.e.vz; cde("LEVIER_SPOILERS", 1); vole(4); args(); printf("aerofreins : %.2f %.2f, vz %+.0f ft/mn\n", d[120], d[123], (A.e.vz - v0) * FT * 60);
}
static void essai_ailes() {
	titre("Souplesse des ailes (metres au saumon)"); auto dit = [](const char* t) { printf("%-34s nz %.2f  G %+.2f  D %+.2f  empennage %+.3f %+.3f\n", t, A.e.nz, ailes[0].x, ailes[1].x, queue[0].x, queue[1].x); };
	depart(1, 0, 0, 8000); vole(3); dit("au sol, 8 t"); depart(1, 0, 0, 13800); vole(3); dit("au sol, pleins"); depart(2, 11000, 235, 9000); vole(10); dit("croisiere");
	depart(2, 4000, 170, 9000); vole(5); A.m_tan = 0.75; double m = 0, z = 0, qb = 9, qh = -9; for (double f = A.e.t + 4; A.e.t < f;) { pas(0.006); qb = std::min(qb, queue[0].x); qh = std::max(qh, queue[0].x); if (ailes[0].x > m) { m = ailes[0].x; z = A.e.nz; } } printf("ressource : %.2f m a nz %.2f, empennage %.3f a %.3f m\n", m, z, qb, qh); verifie("l'empennage plie vers le bas en tirant, sans buter", qb < -0.03 && qb > -0.3); A.m_tan = -0.4; double b = 9; for (double f = A.e.t + 3; A.e.t < f;) { pas(0.006); b = std::min(b, ailes[0].x); } printf("poussee : %.2f m, nz %.2f\n", b, A.e.nz);
	depart(2, 4000, 170, 9000); vole(5); A.m_rou = 1; vole(0.4); dit("roulis franc a droite, 0,4 s"); A.m_rou = 0;
	depart(2, 4000, 170, 9000); clic("PA_AP"); vole(5); double lo = 9, hi = -9, lo2 = 9, hi2 = -9, dif = 0; qb = 9; qh = -9; for (double f = A.e.t + 20; A.e.t < f;) { A.e.vent.y = 3 * sin(A.e.t * 1.9) * sin(A.e.t * 0.7) + 1.5 * sin(A.e.t * 6.1); pas(0.006); lo = std::min(lo, ailes[0].x); hi = std::max(hi, ailes[0].x); lo2 = std::min(lo2, A.e.nz); hi2 = std::max(hi2, A.e.nz); dif = std::max(dif, fabs(ailes[0].x - ailes[1].x)); qb = std::min(qb, queue[0].x); qh = std::max(qh, queue[0].x); } printf("turbulence forte : %.2f a %.2f m, nz %.2f a %.2f, ecart gauche-droite %.2f\n", lo, hi, lo2, hi2, dif); A.e.vent.y = 0; printf("empennage %.3f a %.3f m\n", qb, qh); verifie("empennage : tremble de quelques centimetres", qh - qb > 0.01 && qh - qb < 0.25);
	// trop vite avec l'automanette : elle ne sait que reduire, le message demande les spoilers
	const char* T = "HI SPD USE SPOILERS"; depart(2, 4000, 150, 9000); clic("PA_AP"); clic("PA_AT"); vole(5); verifie("vitesse tenue : pas de message", !lu(T)); P.alt = 3000; P.ver = VER_VS; P.vs = -4500; P.vit_man = true; P.en_mach = false; P.vit = round(A.e.cas * KT); double t0 = A.e.t; while (A.e.t < t0 + 60 && !lu(T)) pas(0.006); ligne("trop vite");
	verifie("descente forte : message", lu(T)); double v0 = A.e.cas; cde("LEVIER_SPOILERS", 0.7); vole(25); ligne("spoilers"); verifie("spoilers sortis : le message part et la vitesse baisse", !lu(T) && A.e.cas < v0);
}
static void essai_decrochage() {
	titre("Decrochage a 1 g, moteurs reduits, pousseur coupe"); for (double m : {31000., 38000.}) for (int v : {0, 1, 2, 3}) { depart(2, 3000, v ? 90 : 105, m - MASSE_VIDE); cde("LEVIER_VOLETS", v / 3.); if (v == 3) cde("LEVIER_TRAIN", 0); double fin = A.e.t + (v ? 20 : 3); auto tenir = [&] { A.m_tan = borner((3000 - A.e.pos.y) * 0.01 - A.e.vz * 0.04 + 0.05, -0.5, 1); }; while (A.e.t < fin) { tenir(); A.levier[0] = A.levier[1] = v ? 0.55 : 0.3; pas(0.006); }
		double al = 0, vb = 0, vp = 0; A.levier[0] = A.levier[1] = 0; for (double f = A.e.t + 120; A.e.t < f && !A.decrochage;) { tenir(); pas(0.006); if (!vp && A.pousseur) { vp = A.e.cas * KT; al = A.e.alpha * DEG; } if (!vb && A.secousse > 0.05) vb = A.e.cas * KT; }
		printf("%.0f t volets %2.0f : tremblement %.0f kt, pousseur %.0f kt a %.1f deg, decrochage %.0f kt a %.1f deg ; calcul a 1 g %.0f kt, Cz max %.2f\n", m / 1000, CRANS_VOLETS[v], vb, vp, al, A.decrochage ? A.e.cas * KT : 0, A.e.alpha * DEG, v_dec(cz_max()), cz_max()); }
}
// Pièces perdues : un pilote simple (ailes à plat, vitesse verticale nulle, sinon le compensateur) essaie de tenir l'avion 40 s
static void essai_degats() {
	titre("Pieces perdues a 6000 m, 180 m/s : mains libres 4 s, puis avec un pilote 40 s");
	struct Cas { const char* nom; std::vector<int> pieces; double k; int attendu; };   // attendu : 1 rattrapable, 0 perdu, -1 pas de consigne
	for (const Cas& c : std::vector<Cas>{{"rien", {}, 0, 1}, {"aile droite percee (moitie)", {36, 30}, 0.5, 1}, {"aileron droit parti", {26}, 0, 1}, {"bout d'aile droit parti", {24}, 0, 1}, {"aile droite, milieu casse", {30}, 0, -1}, {"aile droite, emplanture cassee", {36}, 0, 0},
		{"profondeur gauche partie", {51}, 0, 1}, {"toute la profondeur partie", {51, 52}, 0, 1}, {"demi-stabilisateur gauche parti", {47}, 0, -1}, {"tout le stabilisateur parti", {47, 48}, 0, 0}, {"haut de derive et empennage en T", {39}, 0, 0}, {"gouverne de direction partie", {53}, 0, 1}})
		for (int pilote : {0, 1}) {
			depart(2, 6000, 180, 9000); vole(4); double h0 = A.e.pos.y; for (int p : c.pieces) degat(p, c.k);
			double t0 = A.e.t, gm = 0, am = 0, perdu = 0; double duree = pilote ? 40 : 4;
			while (A.e.t < t0 + duree) {
				if (pilote) { Etat& e = A.e; A.m_rou = borner(-e.gite * 0.03 - e.w.x * 1.2, -1, 1); double but = borner(-e.vz * 0.35, -6, 6) + 2; A.m_tan = borner((but - e.assiette) * 0.12 - e.w.z * 1.5, -1, 1); cde("TRIM_STAB", fabs(A.m_tan) > 0.15 ? (A.m_tan > 0 ? -1 : 1) : 0); }
				pas(0.006); gm = std::max(gm, fabs(A.e.gite)); am = std::max(am, fabs(A.e.assiette)); if (!perdu && (fabs(A.e.gite) > 80 || fabs(A.e.assiette) > 45 || A.e.pos.y < 500)) perdu = A.e.t - t0;
			}
			A.m_rou = A.m_tan = 0; printf("%-34s %-12s gite max %4.0f  assiette max %3.0f  altitude %+6.0f ft  %s\n", c.nom, pilote ? "avec pilote" : "mains libres", gm, am, (A.e.pos.y - h0) * FT, perdu ? ("PERDU a " + std::to_string((int)perdu) + " s").c_str() : "tenu");
			if (pilote && c.attendu >= 0) verifie("attendu", (perdu == 0) == (c.attendu == 1));
		}
}
// Palonnier à fond au sol : rayon de virage, accélération de côté, dérapage
static void essai_palonnier() {
	titre("Palonnier a fond au sol"); for (double v : {2., 5., 8., 12., 20., 30., 45.}) {
		depart(1, 0, v, 8000); cde("FREIN_PARC", 0); A.levier[0] = A.levier[1] = v < 6 ? 0.12 : 0.05; A.m_lac = 1; double c0 = A.e.cap, tour = 0, der = 0, gi = 0, lac = 0, t0 = A.e.t, vm = 1e9; while (A.e.t < t0 + 15) { pas(0.006); tour += angle180(A.e.cap - c0); c0 = A.e.cap; if (A.e.sol > 1) der = std::max(der, fabs(angle180(A.e.route - A.e.cap))); gi = std::max(gi, fabs(A.e.gite)); lac = std::max(lac, fabs(A.e.w.y * DEG)); vm = std::min(vm, A.e.sol); }
		A.m_lac = 0; printf("%4.0f kt : roue %.0f deg, tourne de %4.0f deg en 15 s (max %.0f deg/s), angle nez/route max %.0f, gite max %.1f, vitesse a la fin %.0f kt\n", v * KT, A.roue, tour, lac, der, gi, A.e.sol * KT); verifie("pas de toupie", der < 40 && gi < 8 && lac < 30);
	}
}
// Poussée : décollage à pleine charge, montée, accélération, vitesse maximale (référence Global 6000/6500 : 340 nœuds, 944 km/h, FL410 en 20 min environ)
static void tenir_pente(double pente) { Etat& e = A.e; A.m_tan = borner((pente - e.pente) * 0.10 - e.w.z * DEG * 0.12, -0.7, 0.7); static double c = 0; c += 1; cde("TRIM_STAB", fabs(A.m_tan) > 0.04 ? (A.m_tan > 0 ? -1 : 1) : 0); A.m_rou = borner(-e.gite * 0.04 - e.w.x * 1.2, -1, 1); }
static void essai_perfs() {
	titre("Performances"); struct Cas { const char* nom; double carb; double g, d; };
	for (const Cas& c : std::vector<Cas>{{"45 t, deux moteurs", 19000, 1, 1}, {"34 t, deux moteurs", 8000, 1, 1}}) {
		disa = 10; depart(1, 0, 0, c.carb); cde("LEVIER_VOLETS", 0.6667); vole(15); cde("FREIN_PARC", 0); double t0 = A.e.t, x0 = A.e.pos.x, vr = val("S_VR"), t100 = 0; A.levier[0] = c.g; A.levier[1] = c.d;
		while (A.e.cas * KT < vr && A.e.t < t0 + 120) { A.m_lac = c.d ? 0 : borner(-angle180(A.e.cap) * 0.2, -1, 1); pas(0.006); if (!t100 && A.e.cas * KT > 100) t100 = A.e.t - t0; } A.m_lac = 0;
		printf("%-26s 100 kt en %.0f s, VR %.0f a %.0f s et %.0f m\n", c.nom, t100, vr, A.e.t - t0, A.e.pos.x - x0);
		while (A.e.hsol < 12 && A.e.t < t0 + 200) { A.m_tan = borner((11 - A.e.assiette) * 0.06 - A.e.w.z * DEG * 0.05, -0.6, 0.6); pas(0.006); } cde("LEVIER_TRAIN", 1); double t1 = A.e.t, v1 = A.e.cas * KT; for (double f = A.e.t + 15; A.e.t < f;) { tenir_pente(5); pas(0.006); } double v2 = A.e.cas * KT; cde("LEVIER_VOLETS", 0.3333); double t200 = 0, t250 = 0; bool r = false;
		while (A.e.t < t1 + 240 && !t250) { tenir_pente(5); if (!r && A.e.cas * KT > 180) { r = true; cde("LEVIER_VOLETS", 0); } pas(0.006); if (!t200 && A.e.cas * KT > 200) t200 = A.e.t - t1; if (A.e.cas * KT > 250) t250 = A.e.t - t1; }
		printf("  pente tenue a 5 deg : %.0f kt a l'envol, %.0f kt apres 15 s, 200 kt en %.0f s, 250 kt en %.0f s (fin %.0f kt, %.0f ft)\n", v1, v2, t200, t250, A.e.cas * KT, A.e.pos.y * FT); cde("TRIM_STAB", 0); }
	disa = 0; for (double m : {42000., 34000.}) { depart(2, 1500, 145, m - MASSE_VIDE); A.levier[0] = A.levier[1] = 1; double t0 = A.e.t, d = 0; while (A.e.pos.y * FT < 41000 && A.e.t < t0 + 3000) { double v = A.e.mach > 0.74 ? (A.e.mach - 0.74) * 200 : (A.e.cas * KT - 280) * 0.15; d = borner(d + v * 0.004, -1, 12); tenir_pente(borner(d + v * 0.6, 0, 15)); pas(0.012); } printf("montee 280 kt / M0,74 a %.0f t : FL410 en %.0f min (%.0f ft)\n", m / 1000, (A.e.t - t0) / 60, A.e.pos.y * FT); cde("TRIM_STAB", 0); }
	for (double h : {1500., 6000., 9150., 10700., 12500.}) { depart(2, h, h < 5000 ? 140 : 220, 9000); A.levier[0] = A.levier[1] = 1; double t0 = A.e.t; while (A.e.t < t0 + 500) { tenir_pente(borner((h - A.e.pos.y) * 0.02 - 0, -3, 3)); pas(0.012); } printf("palier %5.0f ft, 35 t, plein gaz : %3.0f kt, M%.3f, %4.0f km/h ; limite %.0f kt\n", h * FT, A.e.cas * KT, A.e.mach, A.e.tas * 3.6, val("S_VMO")); cde("TRIM_STAB", 0); }
}
static void essai_sol() {
	titre("Protections au sol : caches de sondes, caches moteur, cales"); depart(0, 0, 0, 8000); for (bool& b : A.protege) b = true; vole(.1);
	auto args = [] { static float d[2000]; arguments(d, 2000); return d[1728] > .5 && d[1729] > .5 && d[1730] > .5 ? 3 : d[1728] < .5 && d[1729] < .5 && d[1730] < .5 ? 0 : 1; };
	A = Avion(); repartir(8000); remise_a_zero(0); A.e.pos = {0, sol_y + 2.76, 0}; met("POSTE_PRET", 1); vole(.05); verifie("depart a froid : tout est en place, visible dehors", A.protege[0] && A.protege[1] && A.protege[2] && val("S_SOL_CALES") > .5 && args() == 3);
	cde("BATTERIE_AV", 1); A.apu = 100; A.apu_marche = true; cde("GENERATEUR_APU", 1); cde("AIR_APU", 0.1); cde("APU_MARCHE", 0); cde("POMPE_CARB_G", 0.1); vole(5); verifie("messages au poste", lu("PITOT COVERS ON") && lu("ENG COVERS ON") && lu("CHOCKS IN"));
	cde("MOTEUR_G_MARCHE", 1); clic("DEMARRAGE_G"); vole(8); verifie("cache moteur : demarrage refuse, dit au pilote", !A.m[0].demarreur && A.m[0].n2 < 1 && val("S_SOL_REFUS") == 3 && val("S_SOL_REFUS_N") > 0);
	clic("SOL_MOTEURS"); vole(2); bool encore = A.protege[1]; vole(3); verifie("caches moteur enleves en quelques secondes, le reste non", encore && !A.protege[1] && A.protege[0] && A.protege[2]);
	clic("DEMARRAGE_G"); vole(40); verifie("sans cache : le moteur part", A.m[0].tourne); double n = val("S_SOL_REFUS_N"); clic("SOL_MOTEURS"); vole(6); verifie("moteur en marche : caches moteur refuses", !A.protege[1] && val("S_SOL_REFUS") == 2 && val("S_SOL_REFUS_N") > n);
	depart(1, 0, 0, 8000); verifie("moteurs tournants : rien en place", !A.protege[0] && !A.protege[1] && !A.protege[2] && args() == 0);
	clic("SOL_CALES"); clic("SOL_SONDES"); vole(6); cde("FREIN_PARC", 0); double x = A.e.pos.x; A.levier[0] = A.levier[1] = 1; vole(15); printf("       cales, pleins gaz 15 s : %.2f m\n", A.e.pos.x - x); bool tient = fabs(A.e.pos.x - x) < 0.3, rouge = lu("CONFIG CHOCKS") && lu("CONFIG PITOT COVER");
	A.levier[0] = A.levier[1] = 0; vole(8); clic("SOL_CALES"); vole(6); A.levier[0] = A.levier[1] = .6; vole(12); printf("       cales enlevees : %.0f m, vitesse vraie %.0f kt, affichee %.0f\n", A.e.pos.x - x, A.e.cas * KT, val("S_CAS")); verifie("cales : l'avion ne roule pas, alarme au decollage ; enlevees, il roule", tient && rouge && A.e.pos.x - x > 20);
	verifie("caches de sondes : pas de vitesse air", A.e.cas * KT > 20 && val("S_CAS") == 0 && val("S_MACH") == 0 && val("E_CAS") == 40 && lu("CONFIG PITOT COVER")); n = val("S_SOL_REFUS_N"); clic("SOL_METTRE"); vole(6); verifie("en roulant : refuse", !A.protege[2] && val("S_SOL_REFUS") == 1 && val("S_SOL_REFUS_N") > n);
	depart(2, 3000, 170, 9000); clic("SOL_METTRE"); vole(6); bool vol = !A.protege[0] && !A.protege[1] && !A.protege[2]; for (bool& b : A.protege) b = true; vole(.2); verifie("en vol : jamais", vol && !A.protege[0] && !A.protege[1] && !A.protege[2] && val("S_CAS") > 100 && args() == 0);
	depart(0, 0, 0, 8000); met("S_SOL_SONDES", 1); met("S_SOL_MOTEURS", 1); met("S_SOL_CALES", 1); met("INVITE", 1); vole(.2); verifie("equipier : etat de la place 1", A.protege[0] && A.protege[1] && A.protege[2] && args() == 3); met("INVITE", 0); printf("%d faute(s)\n", rates);
}
// Compensation : stabilisateur voulu en palier selon la vitesse, et manche à tenir après le décollage si l'on ne compense pas.
static bool lu(const char* t);
static void essai_trim() {
	titre("Compensation : stabilisateur en palier"); for (double carb : {6000.0, 15000.0}) for (int cran = 0; cran < 4; cran++) { printf("%2.0f t, volets %2.0f :", (MASSE_VIDE + carb) / 1000, CRANS_VOLETS[cran]);
		for (double kt : {130, 145, 160, 180, 200, 215, 230, 250, 300}) { depart(2, 600, kt / KT / sqrt(0.943), carb); A.volets = CRANS_VOLETS[cran]; A.becs = cran ? 1 : 0; A.stab = 0; Etat& e = A.e; e.cas = kt / KT; equilibrer(); printf(" %3.0f:%5.2f", kt, A.stab); } printf("\n"); }
	titre("Decollage, manche lache a 160 kt, volets rentres, sans compenser"); depart(1, 0, 0, 8000); cde("LEVIER_VOLETS", 0.6667); vole(15); cde("FREIN_PARC", 0); A.levier[0] = A.levier[1] = 1; double t0 = A.e.t; while (A.e.cas * KT < val("S_VR") && A.e.t < t0 + 90) pas(0.006); ligne("rotation");
	for (double but : {160, 180, 200, 215, 230, 245}) { double t1 = A.e.t; while (A.e.cas * KT < but && A.e.t < t1 + 60) { if (A.e.hsol > 30) cde("LEVIER_TRAIN", 1); if (A.e.cas * KT > 175) cde("LEVIER_VOLETS", 0); double p = A.e.cas * KT < 170 ? 10 : 5; A.m_tan = borner(A.m_tan + ((p - A.e.assiette) * 0.06 - A.e.w.z * DEG * 0.08) * 0.02, -1, 1); pas(0.006); } ligne("tenu"); printf("     manche a tenir : %.2f\n", A.m_tan); }
	A.m_tan = 0; for (int i = 0; i < 4; i++) { vole(2); ligne("lache"); }
	titre("Compensateur garde appuye a 230 kt : temps pour revenir a l'equilibre"); { depart(2, 600, 230 / KT, 9000); double but = A.stab, d = stab_decollage(); A.stab = d; double t2 = A.e.t; met("ENT_TRIM_TANGAGE", -1); while (A.stab > but && A.e.t < t2 + 60) pas(0.006); printf("       %.1f degres en %.1f s\n", d - but, A.e.t - t2); verifie("moins de 8 s", A.e.t - t2 < 8); }
	titre("Aerofreins oublies"); depart(2, 3000, 235 / KT / 0.86, 13000); clic("PA_AP"); clic("PA_AT"); vole(0.2); P.vit = 235; clic("PA_ALT"); vole(60); double a0 = A.e.alpha * DEG; ligne("rentres"); cde("LEVIER_SPOILERS", 1); vole(60); ligne("sortis"); printf("       incidence %.1f puis %.1f\n", a0, A.e.alpha * DEG); verifie("alarme SPOILERS EXTENDED en altitude", lu("SPOILERS EXTENDED")); printf("%d faute(s)\n", rates);
}
int main(int n, char** v) { if (n > 3 && std::string(v[1]) == "etat") { essai_etat(v[2], v[3]); return 0; } std::string q = n > 1 ? v[1] : "tout"; auto t = [&](const char* s) { return q == "tout" || q == s; };
	if (t("trim")) essai_trim(); if (t("vitesse")) essai_vitesse(); if (t("apu")) essai_apu(); if (t("palier")) essai_palier(); if (t("pa")) essai_pa(); if (t("vnavdec")) essai_vnavdec(); if (t("vmax")) essai_vmax(); if (t("irs")) essai_irs(); if (t("pique")) essai_pique(); if (t("decollage")) essai_decollage(); if (t("ils")) essai_ils(); if (t("froid")) essai_froid(); if (t("pannes")) essai_pannes(); if (t("gouvernes")) essai_gouvernes(); if (t("ailes")) essai_ailes(); if (t("decrochage")) essai_decrochage(); if (t("degats")) essai_degats(); if (t("palonnier")) essai_palonnier(); if (t("croisiere")) essai_vitesses(); if (t("toga")) essai_toga(); if (t("route")) essai_route(); if (t("flc")) essai_flc(); if (t("vnav")) essai_vnav(n > 2); if (t("arrivee")) essai_arrivee(); if (t("boutons")) essai_boutons(); if (t("perfs")) essai_perfs(); if (t("mains")) essai_mains(); if (t("croix")) essai_croix(); if (t("sol")) essai_sol(); }
