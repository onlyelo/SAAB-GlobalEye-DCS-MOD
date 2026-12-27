// Outils communs : calcul, paramètres partagés avec le poste (Lua), état de l'avion donné par le jeu.
// Repère de l'avion : x avant, y haut, z droite. Rotations positives : roulis à droite, nez à gauche, nez en haut.
#pragma once
#include <cmath>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>
#include <unordered_map>
#include <algorithm>

const double PI = 3.14159265358979, DEG = 180 / PI, RAD = PI / 180, G0 = 9.80665, KT = 1.943844, FT = 3.28084, NM = 1852;
inline double borner(double v, double a, double b) { return v < a ? a : v > b ? b : v; }
inline double vers(double v, double but, double pas) { return v + borner(but - v, -pas, pas); }           // avance à vitesse limitée
inline double filtre(double v, double but, double tau, double dt) { return v + (but - v) * (dt / (tau + dt)); }
inline double mix(double a, double b, double k) { return a + (b - a) * k; }
inline double angle180(double a) { a = fmod(a + 180, 360); return (a < 0 ? a + 360 : a) - 180; }
inline double angle360(double a) { a = fmod(a, 360); return a < 0 ? a + 360 : a; }
struct Vec { double x = 0, y = 0, z = 0; };
inline Vec operator+(Vec a, Vec b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
inline Vec operator-(Vec a, Vec b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
inline Vec operator*(Vec a, double k) { return {a.x * k, a.y * k, a.z * k}; }
inline Vec croix(Vec a, Vec b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
inline double point(Vec a, Vec b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
// table de points (x croissants), interpolation droite
template <int N> double table(const double (&t)[N][2], double x) {
	if (x <= t[0][0]) return t[0][1];
	for (int i = 1; i < N; i++) if (x <= t[i][0]) return mix(t[i - 1][1], t[i][1], (x - t[i - 1][0]) / (t[i][0] - t[i - 1][0]));
	return t[N - 1][1];
}

// ---------------------------------------------------------------- paramètres du poste
struct Tableau {                                  // vrai jeu (dcs.cpp) ou banc d'essai (banc.cpp)
	virtual void* prendre(const char* nom) = 0;
	virtual double lire(void* h) = 0;
	virtual void ecrire(void* h, double v) = 0;
	virtual void ecrire(void* h, const char* v) = 0;
};
extern Tableau* tableau;
extern int partie;                                // change à chaque début de mission : les poignées sont redemandées
inline bool muet = false;                         // poste d'un équipier : les valeurs viennent de la place 1 (Systems/reseau.lua)
struct Param {
	std::string nom; void* h = nullptr; int p = -1; double der = 1e300; std::string texte = "\x01";
	Param(std::string n) : nom(std::move(n)) {}
	void* poignee() { if (p != partie) { p = partie; h = tableau ? tableau->prendre(nom.c_str()) : nullptr; der = 1e300; texte = "\x01"; } return h; }
	double lire() { void* q = poignee(); return q ? tableau->lire(q) : 0; }
	void ecrire(double v) { void* q = poignee(); if (!muet && q && v == v && v != der) { der = v; tableau->ecrire(q, v); } }
	void ecrire(int v) { ecrire((double)v); } void ecrire(bool v) { ecrire(v ? 1.0 : 0.0); }
	void ecrire(const char* v) { void* q = poignee(); if (!muet && q && texte != v) { texte = v; tableau->ecrire(q, v); } }
};
inline Param& param(const std::string& nom) {
	static std::unordered_map<std::string, Param*> t; auto& p = t[nom]; if (!p) p = new Param(nom); return *p;
}
#define PARAM(n) ([]() -> Param& { static Param& p = param(n); return p; }())
#define LIRE(n) (PARAM(n).lire())
#define ECRIRE(n, v) (PARAM(n).ecrire(v))
#define ECRIRE_ICI(n, v) { bool m_ = muet; muet = false; PARAM(n).ecrire(v); muet = m_; }   // calculé sur ce PC, même à une place d'équipier
#define CDE(n) (poste_pret ? PARAM("CDE_" n).lire() : 0.0)   // position d'une commande du poste
#define OUI(n) (CDE(n) > 0.5)
extern bool poste_pret;                           // faux tant que les scripts du poste n'ont pas posé leurs commandes
struct Compteur {                                 // appuis sur un bouton ou crans d'une molette depuis la dernière lecture
	Param& p; double vu = 0; int n = -1;
	Compteur(const char* nom) : p(param(std::string("NB_") + nom)) {}
	int crans() { double v = p.lire(); if (n != partie) { n = partie; vu = v; } int d = (int)lround(v - vu); vu = v; return d; }
	bool appui() { return crans() > 0; }
};
#define CRANS(n) ([]() -> Compteur& { static Compteur c(n); return c; }().crans())
#define APPUI(n) (CRANS(n) > 0)

// ---------------------------------------------------------------- état donné par le jeu
struct Etat {
	double t = 0, dt = 0.006;                     // temps depuis le début
	double temp = 288, son = 340, rho = 1.225, p = 101325, alt = 0;
	double masse = 36000; Vec cg, I;
	Vec vent, vs, w, a, pos;                      // vent (monde), vitesse sol (monde), rotation (avion), accélération (avion, sans la pesanteur)
	Vec vb;                                       // vitesse par rapport à l'air, repère avion
	Vec av, ht, dr{0, 0, 1};                      // axes de l'avion dans le monde
	double tas = 0, mach = 0, q = 0, cas = 0, alpha = 0, beta = 0;
	double assiette = 0, gite = 0, cap = 0, pente = 0, route = 0, sol = 0, vz = 0; // degrés, m/s
	double hsol = 0;                              // hauteur des roues au-dessus du sol
	double nz = 1;                                // facteur de charge normal
};
