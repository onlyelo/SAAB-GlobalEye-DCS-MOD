// Banc hors jeu : charge les DLL du jeu dans ce programme (DCS n'est pas lancé), fabrique une vraie toile vide et lance camera/banc/essai.lua.
// L'image elle-même ne peut pas être essayée ici : aucun dessin n'est fait. Usage : banc.exe <dossier bin du jeu> <script Lua>
#include "../src/jeu.h"
#include <psapi.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <malloc.h>
#include <initializer_list>
#pragma comment(lib, "psapi.lib")
struct lua_State;
static HMODULE poste, lua;
template <class F> static F de(HMODULE m, const char *n) { F f = (F)(void *)GetProcAddress(m, n); if (!f) { printf("ABSENT %s\n", n); exit(3); } return f; }
#define LUA(ret, nom, ...) de<ret (*)(__VA_ARGS__)>(lua, "lua_" #nom)
static unsigned char *toiles[2], *toile; // celle dont on parle, choisie par b_choisir(0 ou 1)
static int laquelle = 0, numeros[2];
static void **table_jeu;
static int l_toile(lua_State *l) { // toile(numero) : crée un ccIndicator du jeu et l'inscrit comme image « mfdN »
	int n = (int)LUA(double, tonumber, lua_State *, int)(l, 1);
	bool bon = false;
	__try {
		toile = (unsigned char *)_aligned_malloc(65536, 64); memset(toile, 0, 65536); toiles[laquelle] = toile; numeros[laquelle] = n;
		de<void *(*)(void *)>(poste, "??0ccIndicator@cockpit@@QEAA@XZ")(toile);
		de<void (*)(void *, int)>(poste, "?assign_as_render_target_source@ccDrawable@cockpit@@IEAAXH@Z")(toile, n); // rang n de la liste
		table_jeu = *(void ***)toile;
		bon = true;
	} __except (EXCEPTION_EXECUTE_HANDLER) { printf("toile : erreur %08lx\n", GetExceptionCode()); }
	LUA(void, pushboolean, lua_State *, int)(l, bon);
	return 1;
}
static int l_choisir(lua_State *l) { laquelle = LUA(double, tonumber, lua_State *, int)(l, 1) > 0.5; toile = toiles[laquelle]; return 0; }
static int l_detruire(lua_State *) { de<void (*)(void *, int)>(poste, "?release_render_target_source@ccDrawable@cockpit@@IEAAXH@Z")(toile, numeros[laquelle]); de<void (*)(void *)>(poste, "??1ccIndicator@cockpit@@UEAA@XZ")(toile); memset(toile, 0xDD, 65536); return 0; }
static int l_branchee(lua_State *l) { LUA(void, pushboolean, lua_State *, int)(l, *(void ***)toile != table_jeu); return 1; }
static int l_image(lua_State *l) { // fait ce que fait le jeu à chaque image : genre d'écran, puis caméra
	void **t = *(void ***)toile, **o = (void **)de<void *>(poste, "??_7ccIndicator@cockpit@@6BccContextRelatedObject@1@@");
	void *fc = de<void *>(poste, BESOINS[2].nom), *fe = de<void *>(poste, BESOINS[3].nom);
	int c = -1, e = -1;
	for (int i = 0; i < 41; i++) { if (o[i] == fc) c = i; if (o[i] == fe) e = i; }
	auto nb = LUA(void, pushnumber, lua_State *, double);
	if (t == o) { nb(l, 0); return 1; } // non branchée : sans avion, les réponses d'origine ne marchent pas
	int genre = ((int (*)(void *))t[e])(toile);
	const char *cam = (const char *)((const void *(*)(void *))t[c])(toile);
	const float *k = (const float *)(cam + 560); // place relevée ici, au banc seulement
	const float *o0 = de<const float *(*)(const void *)>(GetModuleHandleA("Visualizer.dll"), "?GetOrigin@smCamera_Implement@@UEBAAEBVVec3f@osg@@XZ")(cam - 1520); // le jeu range la place par rapport à elle
	nb(l, genre);
	for (int i : {0, 1, 2, 4, 5, 6, 8, 9, 10, 12, 13, 14, 32, 33, 34, 35, 36}) nb(l, i >= 12 && i <= 14 ? double(k[i]) + o0[i - 12] : k[i]); // avant, haut, droite, position, champs, format, bornes
	return 18;
}
static int l_point(lua_State *l) { // point du monde donné au jeu
	void **t = *(void ***)toile, **o = table_jeu;
	void *f = (void *)GetProcAddress(poste, "?get_camera_point@ccIndicator@cockpit@@UEAA?AVVec3d@osg@@XZ"); int c = 0;
	while (o[c] != f) c++;
	if (t == o) return 0;
	double r[4] = {0, 0, 0, 12345}; void *rendu = ((void *(*)(void *, double *))t[c])(toile, r);
	if (rendu != r || r[3] != 12345) return 0;
	for (int i = 0; i < 3; i++) LUA(void, pushnumber, lua_State *, double)(l, r[i]);
	return 3;
}
static int l_memoire(lua_State *l) { PROCESS_MEMORY_COUNTERS_EX m; GetProcessMemoryInfo(GetCurrentProcess(), (PROCESS_MEMORY_COUNTERS *)&m, sizeof m); LUA(void, pushnumber, lua_State *, double)(l, double(m.PrivateUsage) / 1024); return 1; }
static int l_attendre(lua_State *l) { Sleep((DWORD)LUA(double, tonumber, lua_State *, int)(l, 1)); return 0; }
int main(int n, char **a) {
	setvbuf(stdout, nullptr, _IONBF, 0);
	SetErrorMode(SEM_FAILCRITICALERRORS | SEM_NOGPFAULTERRORBOX);
	if (n < 3) return 2;
	char f[MAX_PATH];
	const DWORD ou = LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_DEFAULT_DIRS;
	sprintf_s(f, "%s\\CockpitBase.dll", a[1]); poste = LoadLibraryExA(f, nullptr, ou);
	sprintf_s(f, "%s\\lua.dll", a[1]); lua = LoadLibraryExA(f, nullptr, ou);
	if (!poste || !lua) { printf("DLL du jeu non chargées\n"); return 2; }
	lua_State *l = de<lua_State *(*)()>(lua, "luaL_newstate")();
	de<void (*)(lua_State *)>(lua, "luaL_openlibs")(l);
	const struct { const char *nom; int (*f)(lua_State *); } F[] = {{"b_toile", l_toile}, {"b_choisir", l_choisir}, {"b_detruire", l_detruire}, {"b_branchee", l_branchee}, {"b_image", l_image}, {"b_point", l_point}, {"b_memoire", l_memoire}, {"b_attendre", l_attendre}};
	for (auto &x : F) { LUA(void, pushcclosure, lua_State *, int (*)(lua_State *), int)(l, x.f, 0); LUA(void, setfield, lua_State *, int, const char *)(l, -10002, x.nom); }
	int r = de<int (*)(lua_State *, const char *)>(lua, "luaL_loadfile")(l, a[2]);
	if (!r) r = LUA(int, pcall, lua_State *, int, int, int)(l, 0, 0, 0);
	if (r) printf("ERREUR %s\n", LUA(const char *, tolstring, lua_State *, int, size_t *)(l, -1, nullptr));
	LUA(void, close, lua_State *)(l); // le système Lua se ferme sans arreter() : la toile doit être rendue
	for (unsigned char *t : toiles) if (t && *(void ***)t != table_jeu && *t != 0xDD) { printf("FAUTE toile pas rendue\n"); r = 1; }
	printf("fin %d\n", r);
	fflush(stdout);
	TerminateProcess(GetCurrentProcess(), r ? 1 : 0); // sans les fermetures des DLL du jeu, jamais démarrées ici
}
