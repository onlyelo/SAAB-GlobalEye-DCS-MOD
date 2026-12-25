// Pont entre le vrai modèle de vol et l'essai Lua (audit_boutons.lua) : même code que dans DCS, monde simplifié du banc d'essai.
// Fabriqué par audit_boutons.mjs, en deux exemplaires : un avion témoin et un avion où l'on actionne la commande.
#define main banc_main
#include "../../efm/banc/banc.cpp"
#undef main
#define NOMINMAX
#include <windows.h>
#include <deque>
struct lua_State; typedef int (*Fonction)(lua_State*);
template <class T> static T lua(const char* n) { return (T)GetProcAddress(GetModuleHandleA("lua.dll"), n); }
static auto nombre = lua<double (*)(lua_State*, int)>("lua_tonumber"); static auto pose_nombre = lua<void (*)(lua_State*, double)>("lua_pushnumber");
static auto genre = lua<int (*)(lua_State*, int)>("lua_type"); static auto texte = lua<const char* (*)(lua_State*, int, size_t*)>("lua_tolstring"); static auto pose_texte = lua<void (*)(lua_State*, const char*)>("lua_pushstring");
static auto pose_fonction = lua<void (*)(lua_State*, Fonction, int)>("lua_pushcclosure"); static auto table_neuve = lua<void (*)(lua_State*, int, int)>("lua_createtable"); static auto pose_champ = lua<void (*)(lua_State*, int, const char*)>("lua_setfield"); static auto range = lua<void (*)(lua_State*, int, int)>("lua_rawseti");

// ---- paramètres partagés : un nombre ou un texte, comme dans le jeu (un texte fait de chiffres redevient un nombre)
struct Case { char nom[64] = ""; double v = 0; bool est_texte = false; char s[96] = ""; double ecart = 0, t = -1, va = 0, vb = 0; char ta[96] = "", tb[96] = ""; Case* jumelle = nullptr; };
struct Vrai : Tableau {
	std::deque<Case> l; std::unordered_map<std::string, Case*> t;
	Case* trouver(const char* n) { auto& c = t[n]; if (!c) { l.emplace_back(); c = &l.back(); strncpy_s(c->nom, n, 63); } return c; }
	void* prendre(const char* n) override { return trouver(n); }
	double lire(void* h) override { Case* c = (Case*)h; return c->v; }
	void ecrire(void* h, double v) override { Case* c = (Case*)h; c->v = v; c->est_texte = false; }
	void ecrire(void* h, const char* v) override { Case* c = (Case*)h; char* f; double x = strtod(v, &f); c->est_texte = f == v || *f; c->v = c->est_texte ? 0 : x; strncpy_s(c->s, v, 95); }
};
static Vrai& T = *new Vrai;

static void physique() {
	auto e = [](const std::string& n, double v) { T.ecrire(T.trouver(("PHY_" + n).c_str()), v); }; Etat& s = A.e;
	e("x", s.pos.x); e("y", s.pos.y); e("z", s.pos.z); e("cas", s.cas); e("tas", s.tas); e("vz", s.vz); e("assiette", s.assiette); e("gite", s.gite); e("cap", s.cap); e("nz", s.nz); e("alpha", s.alpha * DEG); e("route", s.route); e("sol", s.sol); e("au_sol", A.sol);
	e("profondeur", A.prof); e("ailerons", A.gau); e("direction", A.dir); e("stabilisateur", A.stab); e("amortisseur_lacet", A.yd); e("volets", A.volets); e("becs", A.becs); e("spoiler_g", A.spo_g); e("spoiler_d", A.spo_d); e("spoilers_sol", A.sol_spo); e("autorite", A.autorite); e("pousseur", A.pousseur);
	for (int i : {0, 1}) { Moteur& m = A.m[i]; std::string k = i ? "_d" : "_g"; e("levier" + k, A.levier[i]); e("n1" + k, m.n1); e("n2" + k, m.n2); e("itt" + k, m.itt); e("poussee" + k, m.poussee); e("debit" + k, m.debit); e("inverseur" + k, m.inv); e("feu" + k, m.feu); e("tourne" + k, m.tourne); e("coupe" + k, m.coupe); e("demarreur" + k, m.demarreur); e("glace_moteur" + k, m.glace); e("sante" + k, m.sante); e("bp" + k, A.bp[i]); e("pompe_carb" + k, A.pompe_c[i]); e("air" + k, A.air[i]); e("pack" + k, A.pack[i]); e("frein" + k, A.frein[i]); e("dc" + k, A.dc[i]); e("batterie" + k, A.bat[i]); e("glace_vitre" + k, bord.glace_pb[i]); e("buee" + k, bord.buee[i]); }
	e("apu", A.apu); e("apu_feu", A.apu_feu); e("ac_sec", A.ac_sec); e("dc_sec", A.dc_sec); e("dc_bat", A.dc_bat); e("gen_apu", A.gen_apu); e("groupe_sol", A.ext); e("eolienne", A.rat); e("volts_batterie", A.volt_bat); e("conso", A.conso); e("cabine_alt", A.cab_alt); e("cabine_dp", A.cab_dp); e("roue_avant", A.roue); e("frein_auto", A.autofrein); e("accu_frein", A.accu); e("oxygene", bord.oxy); e("oxygene_cabine", bord.oxy_cabine); e("protege", bord.protege); e("hypoxie", bord.hypoxie); e("sieges", bord.t_siege);
	for (int i = 0; i < 4; i++) { std::string k = "_" + std::to_string(i + 1); e("ac" + k, A.ac[i]); e("gen" + k, A.gen[i]); e("charge" + k, A.charge[i]); e("carburant" + k, A.carb[i]); e("temp_cabine" + k, A.temp_cab[i]); }
	for (int i = 0; i < 3; i++) { std::string k = "_" + std::to_string(i + 1); e("hydraulique" + k, A.hyd[i]); e("jambe" + k, A.jambe[i]); e("glace_sonde" + k, bord.glace_sonde[i]); }
	for (int i = 0; i < 6; i++) e("pompe_hyd_" + std::to_string(i + 1), A.pompe[i]);
	static std::vector<float> d(2000); std::fill(d.begin(), d.end(), 0.f); arguments(d.data(), d.size()); static std::vector<bool> vu(2000); for (int i = 0; i < 2000; i++) if (d[i] || vu[i]) { vu[i] = true; T.ecrire(T.trouver(("EXT_" + std::to_string(i)).c_str()), d[i]); }
}
static int l_prendre(lua_State* L) { union { void* p; double d; } u{}; u.p = T.trouver(texte(L, 1, nullptr)); pose_nombre(L, (double)(size_t)u.p); return 1; }
static Case* case_de(lua_State* L) { return (Case*)(size_t)nombre(L, 1); }
static int l_lire(lua_State* L) { Case* c = case_de(L); if (c->est_texte) pose_texte(L, c->s); else pose_nombre(L, c->v); return 1; }
static int l_ecrire(lua_State* L) { if (genre(L, 2) == 4) T.ecrire(case_de(L), texte(L, 2, nullptr)); else T.ecrire(case_de(L), nombre(L, 2)); return 0; }
static int l_debut(lua_State* L) {                // situation (0 froid, 1 au sol, 2 en vol), altitude (m), vitesse (m/s), cap, carburant (kg)
	int d = (int)nombre(L, 1); double alt = nombre(L, 2), v = nombre(L, 3), cap = nombre(L, 4); tableau = &T; A = Avion(); repartir(nombre(L, 5)); remise_a_zero(d); Etat& e = A.e; wv = {};
	double c = -cap * RAD / 2; q[0] = cos(c); q[1] = 0; q[2] = sin(c); q[3] = 0; e.pos = {0, d == 2 ? alt : sol_y + 2.76, 0}; e.vs = {v * cos(cap * RAD), 0, v * sin(cap * RAD)}; e.route = cap; physique(); return 0;
}
static int l_pas(lua_State* L) { for (int i = (int)nombre(L, 1); i > 0; i--) pas(0.00625); physique(); return 0; }   // 8 pas = 0,05 s
static int l_panne(lua_State* L) { panne(texte(L, 1, nullptr)); return 0; }
static int l_ordre(lua_State* L) { ordre((int)nombre(L, 1), nombre(L, 2)); return 0; }
static int l_monde(lua_State* L) { std::string n = texte(L, 1, nullptr); double v = nombre(L, 2); if (n == "disa") disa = v; if (n == "itt_g") A.m[0].itt = v; if (n == "cabine") A.cab_p = v; return 0; }
static int l_cases(lua_State* L) { pose_nombre(L, (double)(size_t)&T); return 1; }
// Compare toutes les valeurs à celles de l'avion témoin et garde le plus grand écart de chacune.
static int l_comparer(lua_State* L) {
	Vrai& R = *(Vrai*)(size_t)nombre(L, 1); double t = nombre(L, 2);
	for (Case& c : T.l) { if (!c.jumelle) { auto i = R.t.find(c.nom); if (i == R.t.end() || !i->second) continue; c.jumelle = i->second; } Case& r = *c.jumelle; double k;
		if (c.est_texte || r.est_texte) k = c.est_texte == r.est_texte && !strcmp(c.s, r.s) ? 0 : 1e9; else k = fabs(c.v - r.v); if (!(k > 0)) continue;
		if (c.t < 0) c.t = t; if (k > c.ecart) { c.ecart = k; c.va = r.v; c.vb = c.v; strcpy_s(c.ta, r.est_texte ? r.s : ""); strcpy_s(c.tb, c.est_texte ? c.s : ""); } }
	return 0;
}
static int l_bilan(lua_State* L) {                // { {nom, écart, instant, témoin, essai}, ... }
	table_neuve(L, 0, 0); int i = 0; for (Case& c : T.l) if (c.ecart > 0) { table_neuve(L, 5, 0); pose_texte(L, c.nom); range(L, -2, 1); pose_nombre(L, c.ecart); range(L, -2, 2); pose_nombre(L, c.t); range(L, -2, 3); if (*c.ta || *c.tb) { pose_texte(L, c.ta); range(L, -2, 4); pose_texte(L, c.tb); range(L, -2, 5); } else { pose_nombre(L, c.va); range(L, -2, 4); pose_nombre(L, c.vb); range(L, -2, 5); } range(L, -2, ++i); } return 1;
}
extern "C" __declspec(dllexport) int ouvrir(lua_State* L) {
	table_neuve(L, 0, 0); struct { const char* n; Fonction f; } l[] = {{"prendre", l_prendre}, {"lire", l_lire}, {"ecrire", l_ecrire}, {"debut", l_debut}, {"pas", l_pas}, {"panne", l_panne}, {"ordre", l_ordre}, {"monde", l_monde}, {"cases", l_cases}, {"comparer", l_comparer}, {"bilan", l_bilan}};
	for (auto& x : l) { pose_fonction(L, x.f, 0); pose_champ(L, -2, x.n); } return 1;
}
