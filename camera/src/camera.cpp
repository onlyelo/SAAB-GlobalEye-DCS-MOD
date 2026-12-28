// GlobalEyeCamera.dll : vraie image du monde (TV, puis infrarouge du jeu) dans une toile du poste.
// La toile est un ccIndicator vide (Ecrans/TOILE_CAMERA). On lui donne une copie de sa table de fonctions où deux réponses sont les nôtres :
// « où est ta caméra ? » et « quel genre d'écran es-tu ? ». Le jeu fait tout le dessin. À l'arrêt, sa table d'origine est remise.
// Le code et les fichiers du jeu ne sont jamais modifiés. Au moindre doute : état « indisponible », et rien n'est branché.
// Méthode décrite par l'auteur du SYNTAX Typhoon, avec son accord ; code écrit pour ce mod. Voir docs/CAMERA_NATIVE.md.
#include "jeu.h"
#include <cmath>
#include <cstdio>
#include <cstdarg>
#include <cstring>
#pragma comment(lib, "version.lib")

// ---- Lua du jeu (lua.dll), cherché à l'exécution
struct lua_State;
static struct {
	int (*gettop)(lua_State *); void (*settop)(lua_State *, int); int (*type)(lua_State *, int);
	double (*tonumber)(lua_State *, int); const char *(*tolstring)(lua_State *, int, size_t *);
	void (*pushnumber)(lua_State *, double); void (*pushstring)(lua_State *, const char *); void (*pushboolean)(lua_State *, int);
	void (*pushcclosure)(lua_State *, int (*)(lua_State *), int); void (*getfield)(lua_State *, int, const char *); void (*setfield)(lua_State *, int, const char *);
	void (*createtable)(lua_State *, int, int); void *(*newuserdata)(lua_State *, size_t); int (*setmetatable)(lua_State *, int);
} L;
static bool chercher_lua() {
	HMODULE m = GetModuleHandleA("lua.dll");
	if (!m) return false;
	bool bon = true;
	#define F(n) bon = (*(void **)&L.n = (void *)GetProcAddress(m, "lua_" #n)) != nullptr && bon
	F(gettop); F(settop); F(type); F(tonumber); F(tolstring); F(pushnumber); F(pushstring); F(pushboolean); F(pushcclosure); F(getfield); F(setfield); F(createtable); F(newuserdata); F(setmetatable);
	#undef F
	return bon;
}

// ---- état
enum Etat { COUPEE, INDISPONIBLE, PRETE, ACTIVE };
static const char *const NOMS[] = {"coupee", "indisponible", "prete", "active"};
struct Reglages { int mfd, palier, tv, ir, ir_noir; double format, proche, loin, essai_s; char version[48], retirer[64]; };
struct Visee { double t, q, pos[3], vit[3], dir[3], rot[3], haut[3], boule[3], oeil[3]; bool valide; };
static const int CAMERAS = 3, TAILLE = 65536, CASES = 128;

static Jeu J;
static Reglages R;
static Etat etat = COUPEE;
static char raison[160] = "pas démarrée";
static char journal[MAX_PATH] = "", interrupteur[MAX_PATH] = "";
static void *copie[CASES + 1];              // case 0 : description de la classe, puis les fonctions
static unsigned char *cameras[CAMERAS];
static bool camera_faite[CAMERAS];
static void *volatile toile;                // branchée
static SRWLOCK verrou = SRWLOCK_INIT;
static Visee V;                             // sous verrou, comme les quatre suivants
static double champ_voulu = 24, champ_vu = 24, champ_q = 0;
static int tour = 0;
static double image_q = -1;
static volatile LONG ecran = 0, demandes = 0, pannes = 0;
static void *volatile contexte = nullptr;
static volatile LONG origine = 0;           // d'où part la position donnée par le poste : 1 l'avion, 2 l'œil du pilote, 0 pas sûr (position calculée)
static int voie_voulue = 0, essai = 0, votes[3];
static double essai_q, recherche_q, attente_q, off_q, active_q, mesure[3];
static LONG demandes_vues = 0, demandes_essai = 0;
static bool en_marche = false;

static double secondes() { static LARGE_INTEGER f; LARGE_INTEGER n; if (!f.QuadPart) QueryPerformanceFrequency(&f); QueryPerformanceCounter(&n); return double(n.QuadPart) / double(f.QuadPart); }
static void noter(const char *format, ...) {
	if (!*journal) return;
	char t[512]; SYSTEMTIME h; GetLocalTime(&h);
	int n = _snprintf_s(t, sizeof t, _TRUNCATE, "%02d/%02d %02d:%02d:%02d ", h.wDay, h.wMonth, h.wHour, h.wMinute, h.wSecond);
	va_list a; va_start(a, format); _vsnprintf_s(t + n, sizeof t - n - 2, _TRUNCATE, format, a); va_end(a);
	strcat_s(t, "\r\n");
	HANDLE f = CreateFileA(journal, FILE_APPEND_DATA, FILE_SHARE_READ | FILE_SHARE_WRITE, nullptr, OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
	if (f == INVALID_HANDLE_VALUE) return;
	LARGE_INTEGER taille; DWORD ecrit;
	if (GetFileSizeEx(f, &taille) && taille.QuadPart < 200000) WriteFile(f, t, (DWORD)strlen(t), &ecrit, nullptr);
	CloseHandle(f);
}
static bool dire(Etat e, const char *format, ...) { // change d'état et le note, une seule fois ; rend faux pour les refus
	char t[sizeof raison]; va_list a; va_start(a, format); _vsnprintf_s(t, sizeof t, _TRUNCATE, format, a); va_end(a);
	if (e != etat || strcmp(t, raison)) { etat = e; strcpy_s(raison, t); noter("%s : %s", NOMS[e], t); }
	return e >= PRETE;
}
static bool coupee_par_fichier() { return *interrupteur && GetFileAttributesA(interrupteur) != INVALID_FILE_ATTRIBUTES; }

// Côté Lua on n'attend jamais longtemps : pendant le calcul d'une image, le jeu peut lui-même attendre ce que Lua tient.
static bool prendre(int essais) { while (!TryAcquireSRWLockExclusive(&verrou)) { if (--essais <= 0) return false; Sleep(1); } return true; }

// ---- contrôles
static bool lisible(const void *p, size_t n, bool code = false) {
	MEMORY_BASIC_INFORMATION m;
	const char *a = (const char *)p, *fin = a + n;
	if (!p || fin < a) return false;
	while (a < fin) {
		if (!VirtualQuery(a, &m, sizeof m) || m.State != MEM_COMMIT || (m.Protect & (PAGE_NOACCESS | PAGE_GUARD))) return false;
		if (code && !(m.Protect & (PAGE_EXECUTE | PAGE_EXECUTE_READ | PAGE_EXECUTE_READWRITE | PAGE_EXECUTE_WRITECOPY))) return false;
		a = (const char *)m.BaseAddress + m.RegionSize;
	}
	return true;
}
static bool version_de(HMODULE m, char *t, size_t n) {
	char f[MAX_PATH]; DWORD x; static char b[8192]; VS_FIXEDFILEINFO *v; UINT l;
	if (!GetModuleFileNameA(m, f, MAX_PATH)) return false;
	DWORD taille = GetFileVersionInfoSizeA(f, &x);
	if (!taille || taille > sizeof b || !GetFileVersionInfoA(f, 0, taille, b) || !VerQueryValueA(b, "\\", (void **)&v, &l)) return false;
	_snprintf_s(t, n, _TRUNCATE, "%u.%u.%u.%u", HIWORD(v->dwFileVersionMS), LOWORD(v->dwFileVersionMS), HIWORD(v->dwFileVersionLS), LOWORD(v->dwFileVersionLS));
	return true;
}
static int seule_case(const Jeu &N, void *fonction) { // une seule fois dans la table, sinon -1
	int k = -1;
	for (int i = 0; i < N.cases; i++) if (N.table_affichage[i] == fonction) { if (k >= 0) return -1; k = i; }
	return k;
}
static bool verifier_() {
	HMODULE poste = GetModuleHandleA("CockpitBase.dll");
	if (!poste) return dire(INDISPONIBLE, "CockpitBase.dll absente : hors de DCS");
	char v[48] = "?";
	if (!version_de(poste, v, sizeof v) || strcmp(v, R.version)) return dire(INDISPONIBLE, "version du jeu %s, contrôlée pour %s", v, R.version);
	Jeu N; // ne remplace celui en service qu'une fois tout contrôlé
	memset(&N, 0, sizeof N);
	int n = 0;
	for (const Besoin &b : BESOINS) {
		HMODULE m = GetModuleHandleA(b.module), chez = nullptr;
		void *p = m ? (void *)GetProcAddress(m, b.nom) : nullptr;
		if (*R.retirer && strstr(b.nom, R.retirer)) p = nullptr; // essai : fait comme si le jeu ne l'avait plus
		if (!p) return dire(INDISPONIBLE, "fonction absente : %.70s", b.nom);
		if (!GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCSTR)p, &chez) || chez != m || !lisible(p, 8, b.code))
			return dire(INDISPONIBLE, "fonction douteuse : %.70s", b.nom);
		*(void **)((char *)&N + b.place) = p;
		n++;
	}
	if (!lisible(N.table_affichage - 1, 8)) return dire(INDISPONIBLE, "table d'affichage illisible");
	while (N.cases < CASES && lisible(N.table_affichage + N.cases, 8) && lisible(N.table_affichage[N.cases], 8, true)) N.cases++;
	N.case_camera = seule_case(N, N.camera_base);
	N.case_ecran = seule_case(N, N.ecran_base);
	if (N.cases >= CASES || N.case_camera < 0 || N.case_ecran < 0) return dire(INDISPONIBLE, "table d'affichage inattendue (%d cases)", N.cases);
	noter("jeu %s : %d fonctions trouvées, table de %d cases (caméra %d, écran %d)", v, n, N.cases, N.case_camera, N.case_ecran);
	J = N;
	return true;
}
static bool verifier() { __try { return verifier_(); } __except (EXCEPTION_EXECUTE_HANDLER) { return dire(INDISPONIBLE, "erreur %08lx pendant les vérifications", GetExceptionCode()); } }

// La toile dans la liste du jeu : le seul ccIndicator ordinaire qui ait une image. « mfdN » y est au rang N ou N + 1 (le jeu compte de 0 ou de 1 selon l'endroit).
static void *chercher_toile(int mfd, bool noter_liste) {
	__try {
		if (!lisible(J.cibles, sizeof(Liste))) return nullptr;
		Liste l = *J.cibles;
		size_t n = l.fin - l.debut;
		if (!l.debut || l.fin < l.debut || l.reserve < l.fin || n > 256 || !lisible(l.debut, n * 8)) { if (noter_liste) noter("liste des images vide ou illisible"); return nullptr; }
		void *trouvee = nullptr; int nb = 0, rang = -1;
		for (size_t k = 0; k < n; k++) {
			void *o = l.debut[k];
			if (!o || !lisible(o, 8)) continue;
			void **t = *(void ***)o;
			bool ordinaire = t == J.table_affichage || t == copie + 1;
			if (noter_liste) noter("image %d : %s", (int)k, ordinaire ? "affichage simple" : "autre");
			if (ordinaire && o != trouvee) { trouvee = o; rang = (int)k; nb++; }
		}
		if (nb != 1 || (rang != mfd && rang != mfd + 1)) return nullptr;
		if (noter_liste) noter("toile au rang %d", rang);
		return trouvee;
	} __except (EXCEPTION_EXECUTE_HANDLER) { return nullptr; }
}
static bool presente(void *o) { // encore dans la liste du jeu, sans rien appeler
	__try {
		Liste l = *J.cibles;
		size_t n = l.fin - l.debut;
		if (!l.debut || l.fin < l.debut || n > 256 || !lisible(l.debut, n * 8)) return false;
		for (size_t i = 0; i < n; i++) if (l.debut[i] == o) return true;
	} __except (EXCEPTION_EXECUTE_HANDLER) {}
	return false;
}

// ---- caméras du jeu
static bool contient(const unsigned char *b, size_t n, const float *v, int nb) {
	for (size_t i = 0; i + nb * 4 <= n; i += 4) {
		int k = 0;
		while (k < nb && fabsf(*(const float *)(b + i + k * 4) - v[k]) <= 1e-5f * (1 + fabsf(v[k]))) k++;
		if (k == nb) return true;
	}
	return false;
}
static bool creer_cameras() { // elles servent d'une mission à l'autre
	__try {
		for (int i = 0; i < CAMERAS; i++) {
			if (camera_faite[i]) continue;
			// Taille inconnue : place large remplie d'un motif, puis on regarde jusqu'où le jeu a écrit.
			if (!cameras[i]) cameras[i] = (unsigned char *)VirtualAlloc(nullptr, TAILLE, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE);
			if (!cameras[i]) return dire(INDISPONIBLE, "mémoire refusée");
			memset(cameras[i], 0xA7, TAILLE);
			J.creer(cameras[i], 0, 0); // genres 0 et 0 : contrôlés juste après sur l'image obtenue
			int ecrit = TAILLE;
			while (ecrit && cameras[i][ecrit - 1] == 0xA7) ecrit--;
			if (ecrit < 512 || ecrit > TAILLE / 2) return dire(INDISPONIBLE, "caméra du jeu de taille inattendue (%d)", ecrit);
			// Essai avec des valeurs connues, relues dans la caméra que le jeu emploiera.
			Pose p = {{0.6, 0, 0.8, 0}, {0, 1, 0, 0}, {-0.8, 0, 0.6, 0}, {1000.5, 200.25, 3000.75, 1}};
			J.placer(cameras[i], &p); J.angle(cameras[i], 5.0f); J.format(cameras[i], 1.25f); J.bornes(cameras[i], 2.0f, 50000.0f);
			const unsigned char *c = (const unsigned char *)J.camera(cameras[i]);
			if (c < cameras[i] || c >= cameras[i] + ecrit) return dire(INDISPONIBLE, "caméra du jeu ailleurs que prévu");
			const float avant[] = {0.6f, 0, 0.8f}, lieu[] = {1000.5f, 200.25f, 3000.75f}, champ[] = {0.17453293f, 0.13975394f, 1.25f, 2.0f, 50000.0f}; // 10 degrés de large, hauteur selon le format, bornes
			size_t n = cameras[i] + ecrit - c;
			if (!contient(c, n, avant, 3) || !contient(c, n, lieu, 3) || !contient(c, n, champ, 5) || J.lire_format(cameras[i]) != 1.25f || J.lire_proche(cameras[i]) != 2.0f || J.lire_loin(cameras[i]) != 50000.0f)
				return dire(INDISPONIBLE, "la caméra du jeu ne rend pas les valeurs données");
			camera_faite[i] = true;
			if (!i) noter("caméra du jeu créée (%d octets), position et champ relus", ecrit);
		}
		return true;
	} __except (EXCEPTION_EXECUTE_HANDLER) { return dire(INDISPONIBLE, "erreur %08lx à la création de la caméra", GetExceptionCode()); }
}

// ---- calcul, à chaque image
static double norme(const double *a) { return sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]); }
static void croix(const double *a, const double *b, double *r) { r[0] = a[1] * b[2] - a[2] * b[1]; r[1] = a[2] * b[0] - a[0] * b[2]; r[2] = a[0] * b[1] - a[1] * b[0]; }
static bool sain(const double *a, int n, double limite) { for (int i = 0; i < n; i++) if (!(fabs(a[i]) < limite)) return false; return true; }
static bool lire_poste(double *p) { // place du poste dans le monde, donnée par le jeu pour l'image en cours
	Pose q; memset(&q, 0, sizeof q);
	void *c = contexte;
	if (!c) return false;
	__try { J.poste(c, &q); } __except (EXCEPTION_EXECUTE_HANDLER) { contexte = nullptr; return false; }
	if (!sain(q.p, 3, 1e8) || !sain(q.x, 3, 1.01) || fabs(norme(q.x) - 1) > 0.01) return false;
	memcpy(p, q.p, 24);
	return true;
}
static const void *image() { // sous verrou ; rend la caméra à jour, ou nullptr
	double q = secondes();
	if (!V.valide) return nullptr;
	if (image_q >= 0 && q - image_q < 0.002) return J.camera(cameras[tour]); // même image : même réponse
	double t = q - V.q; t = t < 0 ? 0 : t > 0.06 ? 0.06 : t; // au-delà (pause), on n'avance plus
	double p[3], d[3], k[3];
	Pose m; memset(&m, 0, sizeof m); m.p[3] = 1;
	for (int i = 0; i < 3; i++) { p[i] = V.pos[i] + V.vit[i] * t; d[i] = V.dir[i] + V.rot[i] * t; }
	if (origine && lire_poste(k)) {
		double e[3]; for (int i = 0; i < 3; i++) { if (origine == 2) k[i] -= V.oeil[i]; e[i] = k[i] - p[i]; }
		if (norme(e) < 30) memcpy(p, k, sizeof p);
	}
	double n = norme(d), droite[3], haut[3];
	if (!(n > 0.1)) return nullptr;
	for (double &x : d) x /= n;
	croix(d, V.haut, droite);
	n = norme(droite);
	if (!(n > 1e-6)) return nullptr;
	for (double &x : droite) x /= n;
	croix(droite, d, haut);
	for (int i = 0; i < 3; i++) { m.x[i] = d[i]; m.y[i] = haut[i]; m.z[i] = droite[i]; m.p[i] = p[i] + V.boule[i]; }
	if (!sain(m.p, 3, 1e8)) return nullptr;
	champ_vu *= pow(champ_voulu / champ_vu, 1 - exp(-(champ_q ? q - champ_q : 1) / 0.05));
	champ_q = image_q = q;
	tour = (tour + 1) % CAMERAS; // l'image d'avant garde sa caméra intacte
	J.placer(cameras[tour], &m); J.angle(cameras[tour], (float)(champ_vu / 2)); J.format(cameras[tour], (float)R.format); J.bornes(cameras[tour], (float)R.proche, (float)R.loin);
	return J.camera(cameras[tour]);
}
static const void *image_sure() {
	const void *c = nullptr;
	AcquireSRWLockExclusive(&verrou);
	__try { c = image(); } __except (EXCEPTION_EXECUTE_HANDLER) { InterlockedIncrement(&pannes); c = nullptr; }
	ReleaseSRWLockExclusive(&verrou);
	return c;
}
// Nos deux réponses, appelées par le jeu. En cas de doute, c'est la fonction d'origine qui répond.
static const void *notre_camera(void *soi) {
	if (soi == toile && !pannes) { const void *c = image_sure(); if (c) { InterlockedIncrement(&demandes); return c; } }
	return ((const void *(*)(void *))J.camera_base)(soi);
}
static int notre_ecran(void *soi) {
	LONG e = ecran;
	if (soi == toile && !pannes && e > 0) return e;
	return ((int (*)(void *))J.ecran_base)(soi);
}

// ---- branchement
static bool brancher(void *o) {
	__try {
		if (*(void ***)o != J.table_affichage) return dire(INDISPONIBLE, "la toile n'est plus celle du jeu");
		memcpy(copie, J.table_affichage - 1, (J.cases + 1) * 8);
		copie[1 + J.case_camera] = (void *)notre_camera;
		copie[1 + J.case_ecran] = (void *)notre_ecran;
		toile = o;
		InterlockedExchangePointer((void *volatile *)o, copie + 1);
		return true;
	} __except (EXCEPTION_EXECUTE_HANDLER) { toile = nullptr; return dire(INDISPONIBLE, "erreur %08lx au branchement", GetExceptionCode()); }
}
static void debrancher() {
	void *o = toile;
	InterlockedExchange(&ecran, 0);
	contexte = nullptr;
	if (!o) return;
	bool remise = false;
	if (presente(o)) __try { remise = InterlockedCompareExchangePointer((void *volatile *)o, J.table_affichage, copie + 1) == copie + 1; } __except (EXCEPTION_EXECUTE_HANDLER) {}
	toile = nullptr;
	noter(remise ? "toile rendue au jeu" : "toile déjà détruite par le jeu");
}
static void arreter(const char *pourquoi) {
	bool marchait = toile || etat >= PRETE;
	debrancher();
	bool pris = prendre(20);
	V.valide = false; image_q = -1; champ_q = 0;
	if (pris) ReleaseSRWLockExclusive(&verrou);
	if (marchait) noter("arrêt : %s, %ld images demandées par le jeu", pourquoi, demandes);
	en_marche = false;
}

static void choisir_ecran(double q) { // genre d'écran donné au jeu
	int e = R.tv;
	if (voie_voulue == 1 && R.palier >= 4) e = R.ir;
	if (voie_voulue == 2 && R.palier >= 4) e = R.ir_noir;
	if (e <= 0) { // genre TV pas encore connu : on montre l'un après l'autre ceux qui précèdent l'infrarouge
		int nb = R.ir - 1;
		if (!essai || q - essai_q > R.essai_s) {
			if (essai) noter("essai du genre d'écran %d fini : %ld images demandées", essai, demandes - demandes_essai);
			essai = essai % nb + 1; essai_q = q; demandes_essai = demandes;
			noter("essai du genre d'écran %d sur %d", essai, nb); // écrit avant : après un plantage, la dernière ligne dit lequel
		}
		e = essai;
	} else essai = 0;
	if (e != ecran) { if (!essai) noter("genre d'écran %d", e); InterlockedExchange(&ecran, e); }
}
static void situer() { // d'où part la position donnée par le poste ? 50 mesures, puis on n'y revient plus
	if (origine || votes[0] < 0 || !V.valide) return;
	double k[3], e[3], f[3];
	if (!lire_poste(k)) { if (++votes[0] > 200) { votes[0] = -1; noter("place du poste illisible : position calculée"); } return; }
	for (int i = 0; i < 3; i++) { e[i] = k[i] - V.pos[i]; f[i] = e[i] - V.oeil[i]; mesure[i] = e[i]; }
	int c = norme(e) < norme(f) ? 1 : 2;
	if ((c == 1 ? norme(e) : norme(f)) > 6) c = 0;
	votes[c]++;
	if (votes[0] + votes[1] + votes[2] < 50) return;
	LONG o = votes[1] >= 45 ? 1 : votes[2] >= 45 ? 2 : 0;
	noter("place du poste : %s (écart à l'avion %.1f %.1f %.1f m)", o == 1 ? "part de l'avion" : o == 2 ? "part de l'oeil du pilote" : "pas sûre, position calculée", mesure[0], mesure[1], mesure[2]);
	origine = o; votes[0] = -1;
}
static void pas() {
	double q = secondes();
	if (q - off_q > 1) { off_q = q; if (coupee_par_fichier() && en_marche) { arreter("fichier camera_native.off"); dire(COUPEE, "fichier camera_native.off"); } }
	if (!en_marche) return;
	if (pannes) { debrancher(); en_marche = false; dire(INDISPONIBLE, "erreur pendant le calcul de l'image"); return; }
	if (toile && !presente(toile)) { debrancher(); dire(PRETE, "toile perdue, recherche"); }
	void *o = toile;
	if (!o) {
		if (q - recherche_q < 0.5) return;
		recherche_q = q;
		o = chercher_toile(R.mfd, false);
		if (!o) {
			dire(R.palier < 2 ? INDISPONIBLE : PRETE, "attend la toile mfd%d", R.mfd);
			if (attente_q > 0 && q - attente_q > 5) { attente_q = 0; noter("toile introuvable, images du jeu :"); chercher_toile(R.mfd, true); }
			return;
		}
		if (R.palier < 2) { en_marche = false; dire(INDISPONIBLE, "palier 1 : vérifications bonnes, toile mfd%d trouvée, rien de branché", R.mfd); return; }
	}
	__try { contexte = J.contexte(o); } __except (EXCEPTION_EXECUTE_HANDLER) { contexte = nullptr; }
	situer();
	if (R.palier < 3) { recherche_q = q - 0.48; dire(PRETE, "palier 2 : caméra créée, rien de branché"); return; }
	if (!V.valide) { dire(PRETE, "attend la visée"); return; }
	if (!toile) { chercher_toile(R.mfd, true); noter("branchement sur mfd%d", R.mfd); if (!brancher(o)) { en_marche = false; return; } active_q = 0; }
	choisir_ecran(q);
	if (demandes != demandes_vues) { demandes_vues = demandes; active_q = q; }
	if (active_q && q - active_q < 1) dire(ACTIVE, "image demandée par le jeu"); else dire(PRETE, "le jeu ne demande pas l'image");
}

// ---- fonctions données à Lua
static double nombre(lua_State *l, int t, const char *nom, double defaut) { L.getfield(l, t, nom); double v = L.type(l, -1) == 3 ? L.tonumber(l, -1) : defaut; L.settop(l, -2); return v; }
static void texte(lua_State *l, int t, const char *nom, char *b, size_t n) { L.getfield(l, t, nom); const char *s = L.type(l, -1) == 4 ? L.tolstring(l, -1, nullptr) : ""; strncpy_s(b, n, s, _TRUNCATE); L.settop(l, -2); }
static int l_demarrer(lua_State *l) {
	bool bon = false;
	if (L.type(l, 1) == 5) {
		arreter("redémarrage");
		texte(l, 1, "journal", journal, sizeof journal); texte(l, 1, "version", R.version, sizeof R.version); texte(l, 1, "retirer", R.retirer, sizeof R.retirer);
		R.mfd = (int)nombre(l, 1, "mfd", -1); R.palier = (int)nombre(l, 1, "palier", 0);
		R.tv = (int)nombre(l, 1, "ecran_tv", 0); R.ir = 0; R.ir_noir = (int)nombre(l, 1, "ecran_ir_noir", 0);
		R.format = nombre(l, 1, "format", 4.0 / 3); R.proche = nombre(l, 1, "proche", 1); R.loin = nombre(l, 1, "loin", 150000); R.essai_s = nombre(l, 1, "essai_s", 8);
		voie_voulue = essai = 0; votes[0] = votes[1] = votes[2] = 0; origine = 0; recherche_q = off_q = active_q = 0; attente_q = secondes(); demandes = demandes_vues = demandes_essai = pannes = 0;
		etat = COUPEE; raison[0] = 0;
		if (coupee_par_fichier()) dire(COUPEE, "fichier camera_native.off");
		else if (R.palier <= 0) dire(COUPEE, "palier 0");
		else {
			static bool vieux = true; // un journal devenu long repart de zéro, au lancement du jeu seulement
			WIN32_FILE_ATTRIBUTE_DATA d;
			if (vieux && *journal && GetFileAttributesExA(journal, GetFileExInfoStandard, &d) && (d.nFileSizeHigh || d.nFileSizeLow > 100000)) DeleteFileA(journal);
			vieux = false;
			noter("---- démarrage, palier %d, mfd%d", R.palier, R.mfd);
			if (R.mfd < 0 || R.mfd > 64 || !(R.format > 0.2 && R.format < 5) || !(R.proche > 0) || !(R.loin > R.proche)) dire(INDISPONIBLE, "réglages faux");
			else if (verifier()) {
				bon = true;
				if (R.palier >= 2) {
					bon = creer_cameras();
					__try { R.ir = J.technique_ir(); } __except (EXCEPTION_EXECUTE_HANDLER) { R.ir = 0; }
					if (bon && (R.ir < 2 || R.ir > 32)) bon = dire(INDISPONIBLE, "genre infrarouge inattendu (%d)", R.ir);
					if (bon) noter("genre d'écran infrarouge du jeu : %d", R.ir);
				}
				if (bon) dire(R.palier < 2 ? INDISPONIBLE : PRETE, "attend la toile mfd%d", R.mfd);
			}
		}
	}
	en_marche = bon;
	L.pushboolean(l, bon);
	return 1;
}
static int l_arreter(lua_State *) { arreter("demandé"); if (etat >= PRETE) dire(COUPEE, "arrêtée"); return 0; }
static int l_viser(lua_State *l) { // t, position de l'avion, direction, haut, boule et œil depuis l'avion : tout dans les axes du monde
	double a[16];
	for (int i = 0; i < 16; i++) { if (L.type(l, i + 1) != 3) return 0; a[i] = L.tonumber(l, i + 1); }
	if (!sain(a, 16, 1e9) || fabs(norme(a + 4) - 1) > 0.01) return 0;
	if (!prendre(1)) return 0; // la suivante arrive dans un instant
	double dt = a[0] - V.t;
	if (V.valide && dt <= 0) { ReleaseSRWLockExclusive(&verrou); return 0; }
	bool suite = V.valide && dt < 0.5;
	double r[3], saut[3];
	for (int i = 0; i < 3; i++) { r[i] = suite ? a[4 + i] - (V.dir[i] + V.rot[i] * dt) : 0; saut[i] = suite ? (a[1 + i] - V.pos[i]) / dt : 0; }
	if (suite && (norme(r) > 0.03 || norme(saut) > 1000)) suite = false; // nouvelle cible ou avion déplacé : on repart de zéro
	bool lancee = norme(V.vit) > 0; // les positions du jeu avancent par paliers : la vitesse est lissée
	for (int i = 0; i < 3; i++) {
		V.rot[i] = suite ? V.rot[i] + 0.3 * r[i] / dt : 0; V.vit[i] = !suite ? 0 : lancee ? V.vit[i] + 0.2 * (saut[i] - V.vit[i]) : saut[i];
		V.pos[i] = a[1 + i]; V.dir[i] = a[4 + i]; V.haut[i] = a[7 + i]; V.boule[i] = a[10 + i]; V.oeil[i] = a[13 + i];
	}
	V.t = a[0]; V.q = secondes(); V.valide = true;
	ReleaseSRWLockExclusive(&verrou);
	return 0;
}
static int l_champ(lua_State *l) {
	double c = L.type(l, 1) == 3 ? L.tonumber(l, 1) : 0;
	if (c > 0 && c < 1000 && prendre(1)) { champ_voulu = c < 0.2 ? 0.2 : c > 60 ? 60 : c; ReleaseSRWLockExclusive(&verrou); }
	return 0;
}
static int l_voie(lua_State *l) { // 0 TV, 1 blanc chaud, 2 noir chaud ; faux si refusée
	int v = L.type(l, 1) == 3 ? (int)L.tonumber(l, 1) : -1;
	bool bon = v == 0 || (R.palier >= 4 && R.tv > 0 && etat == ACTIVE && (v == 1 || (v == 2 && R.ir_noir > 0)));
	if (bon) voie_voulue = v; else if (en_marche) noter("voie %d refusée", v);
	L.pushboolean(l, bon);
	return 1;
}
static int l_pas(lua_State *l) { pas(); L.pushnumber(l, essai); return 1; }
static int l_etat(lua_State *l) { L.pushstring(l, NOMS[etat]); L.pushstring(l, raison); return 2; }
static int l_fin(lua_State *) { arreter("fin du système Lua"); return 0; }

extern "C" __declspec(dllexport) int luaopen_GlobalEyeCamera(lua_State *l) {
	HMODULE soi;
	if (!chercher_lua()) return 0;
	// Reste chargée jusqu'à la fermeture du jeu : ses fonctions ne doivent jamais disparaître sous lui.
	if (!GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_PIN, (LPCSTR)&luaopen_GlobalEyeCamera, &soi)) return 0;
	if (GetModuleFileNameA(soi, interrupteur, MAX_PATH)) { // <mod>\bin\GlobalEyeCamera.dll -> <mod>\camera_native.off
		for (int i = 0; i < 2; i++) if (char *b = strrchr(interrupteur, '\\')) *b = 0;
		strcat_s(interrupteur, "\\camera_native.off");
	}
	static const struct { const char *nom; int (*f)(lua_State *); } F[] = {{"demarrer", l_demarrer}, {"arreter", l_arreter}, {"viser", l_viser}, {"champ", l_champ}, {"voie", l_voie}, {"pas", l_pas}, {"etat", l_etat}};
	L.createtable(l, 0, 8);
	for (auto &f : F) { L.pushcclosure(l, f.f, 0); L.setfield(l, -2, f.nom); }
	L.newuserdata(l, 1); L.createtable(l, 0, 1); L.pushcclosure(l, l_fin, 0); L.setfield(l, -2, "__gc"); L.setmetatable(l, -2); L.setfield(l, -2, "gardien"); // rend la toile si le système Lua se ferme
	return 1;
}
