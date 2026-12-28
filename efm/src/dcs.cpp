// Liaison avec DCS : le jeu appelle ces fonctions à chaque pas de calcul.
#define NOMINMAX
#include <windows.h>
#include "FM/wHumanCustomPhysicsAPI.h"
#include "Cockpit/ccParametersAPI.h"
#include "systeme.h"
#define SORTIE extern "C" __declspec(dllexport)

Avion A; Pilote P; std::vector<Force> forces; Vec moment; int partie = 0; bool poste_pret = false, equilibre_a_faire = false, susp_connue = false; Tableau* tableau = nullptr;
struct Jeu : Tableau {
	cockpit_param_api api = ed_get_cockpit_param_api();
	void* prendre(const char* n) override { return api.pfn_ed_cockpit_get_parameter_handle ? api.pfn_ed_cockpit_get_parameter_handle(n) : nullptr; }
	double lire(void* h) override { double v = 0; return api.pfn_ed_cockpit_parameter_value_to_number(h, v, false) && v == v ? v : 0; }
	void ecrire(void* h, double v) override { api.pfn_ed_cockpit_update_parameter_with_number(h, v); }
	void ecrire(void* h, const char* v) override { api.pfn_ed_cockpit_update_parameter_with_string(h, v); }
};
static Jeu* jeu = nullptr; static size_t i_force = 0; static double t_susp = 0;
static void demarrer(int d) { if (!jeu) jeu = new Jeu; tableau = jeu; remise_a_zero(d); susp_connue = false; }

SORTIE void ed_fm_add_local_force(double& x, double& y, double& z, double& px, double& py, double& pz) {
	Vec f; for (auto& k : forces) f = f + k.f; x = f.x; y = f.y; z = f.z; px = A.e.cg.x; py = A.e.cg.y; pz = A.e.cg.z;
}
SORTIE void ed_fm_add_local_moment(double& x, double& y, double& z) {
	Vec m = moment; for (auto& k : forces) m = m + croix(k.pos - A.e.cg, k.f); x = m.x; y = m.y; z = m.z;
}
// Relevé d'essai : si %TEMP%\globaleye_trace.on existe, une ligne par demi-seconde dans globaleye_trace.csv.
static double f_susp[3] = {}, integ[3] = {};
static void releve() {
	static int actif = -1, p = -1; static double suivant = 0; static FILE* f = nullptr; char d[MAX_PATH]; Etat& e = A.e;
	if (p != partie) { p = partie; suivant = 0; if (f) { fclose(f); f = nullptr; } GetTempPathA(MAX_PATH, d); std::string t = d; actif = GetFileAttributesA((t + "globaleye_trace.on").c_str()) != INVALID_FILE_ATTRIBUTES; if (actif) { f = fopen((t + "globaleye_trace.csv").c_str(), "w"); if (f) fprintf(f, "t,depart,fige,cas,alt,hsol,vs,assiette,gite,cap,aoa,beta,nz,masse,cgx,cgy,Iz,lev_g,lev_d,n1_g,n1_d,prof,gau,dir,stab,volets,jambe0,jambe1,susp0,susp1,susp2,roue,frein,sol,hyd1,hyd3,dcsec,ac1,ap,at,carb,x,z,m_tan,m_rou,m_lac,arg0,arg1,arg2,fx1,fy1,fz1,integ0,integ1,integ2\n"); } }
	if (!f || e.t < suivant) return; suivant = e.t + 0.5;
	fprintf(f, "%.1f,%d,%d,%.1f,%.0f,%.2f,%.0f,%.2f,%.2f,%.1f,%.2f,%.2f,%.2f,%.0f,%.2f,%.2f,%.0f,%.2f,%.2f,%.1f,%.1f,%.1f,%.1f,%.1f,%.2f,%.1f,%.2f,%.2f,%.3f,%.3f,%.3f,%.1f,%.2f,%d%d%d,%.0f,%.0f,%d,%d,%d,%d,%.0f,%.0f,%.0f,%.2f,%.2f,%.2f,%.3f,%.3f,%.3f,%.0f,%.0f,%.0f,%.2f,%.2f,%.2f\n", e.t, A.depart, A.fige, e.cas * KT, e.pos.y * FT, e.hsol, e.vz * 196.85, e.assiette, e.gite, e.cap, e.alpha * DEG, e.beta * DEG, e.nz, e.masse, e.cg.x, e.cg.y, e.I.z, A.levier[0], A.levier[1], A.m[0].n1, A.m[1].n1, A.prof, A.gau, A.dir, A.stab, A.volets, A.jambe[0], A.jambe[1], A.susp[0], A.susp[1], A.susp[2], A.roue, A.frein[0], A.sol_av, A.sol_g, A.sol_d, A.hyd[0], A.hyd[2], (int)A.dc_sec, (int)A.ac[0], (int)P.ap, (int)P.at, total_carb(), e.pos.x, e.pos.z, A.m_tan, A.m_rou, A.m_lac, A.arg_susp[0], A.arg_susp[1], A.arg_susp[2], f_susp[0], f_susp[1], f_susp[2], integ[0], integ[1], integ[2]); fflush(f);
}
SORTIE void ed_fm_simulate(double dt) { if (dt > 0 && dt < 0.5) { if (A.e.t - t_susp > 3) susp_connue = false; simuler(dt); releve(); } }
SORTIE void ed_fm_set_atmosphere(double h, double t, double a, double ro, double p, double wx, double wy, double wz) { Etat& e = A.e; e.alt = h; e.temp = t; e.son = a; e.rho = ro; e.p = p; e.vent = {wx, wy, wz}; }
static double y_sol = 0;
SORTIE void ed_fm_set_surface(double h, double ho, unsigned, double, double, double) { y_sol = std::max(h, ho); A.e.hsol = A.e.pos.y + Y_ROUES - y_sol; }
SORTIE void ed_fm_set_current_mass_state(double m, double x, double y, double z, double ix, double iy, double iz) { A.e.masse = m; A.e.cg = {x, y, z}; A.e.I = {ix, iy, iz}; }
SORTIE void ed_fm_set_current_state(double, double, double, double vx, double vy, double vz, double px, double py, double pz, double, double, double, double, double, double, double qx, double qy, double qz, double qw) {
	Etat& e = A.e; e.vs = {vx, vy, vz}; e.pos = {px, py, pz}; etat_quaternion(qx, qy, qz, qw); e.hsol = py + Y_ROUES * e.ht.y - y_sol;
}
SORTIE void ed_fm_set_current_state_body_axis(double, double, double, double, double, double, double, double, double, double, double, double, double wx, double wy, double wz, double, double, double, double, double) { A.e.w = {wx, wy, wz}; }
SORTIE void ed_fm_set_command(int c, float v) { ordre(c, v); }
SORTIE bool ed_fm_change_mass(double& d, double& x, double& y, double& z, double& ix, double& iy, double& iz) {
	// Le jeu ne connaît que la masse à vide : le carburant est ajouté ici, puis suivi par petites corrections (réparties dans les ailes).
	static double attente = 0; static int p = -1; if (p != partie) { p = partie; attente = -1; }
	if (A.e.t < attente || A.e.masse < 1000) return false; d = MASSE_VIDE + total_carb() - A.e.masse; if (fabs(d) < 2) return false; attente = A.e.t + 0.5;
	x = A.e.cg.x; y = A.e.cg.y; z = 0; ix = d * 25; iy = d * 27; iz = d * 3; return true;
}
SORTIE void ed_fm_set_internal_fuel(double f) { repartir(f); A.masse_due = 0; }
SORTIE double ed_fm_get_internal_fuel() { return total_carb(); }
SORTIE void ed_fm_set_external_fuel(int, double, double, double, double) {}
SORTIE double ed_fm_get_external_fuel() { return 0; }
SORTIE void ed_fm_refueling_add_fuel(double f) { double t = total_carb() + f; repartir(borner(t, 0, 19000)); }
SORTIE void ed_fm_set_draw_args_v2(float* d, size_t n) { arguments(d, n); }
SORTIE double ed_fm_get_shake_amplitude() { return A.secousse; }
SORTIE void ed_fm_configure(const char*) {}
SORTIE void ed_fm_release() {}
SORTIE void ed_fm_cold_start() { demarrer(0); }
SORTIE void ed_fm_hot_start() { demarrer(1); }
SORTIE void ed_fm_hot_start_in_air() { demarrer(2); }
SORTIE void ed_fm_suspension_feedback(int i, const ed_fm_suspension_info* s) {
	if (i < 0 || i > 2 || !s) return; susp_connue = true; t_susp = A.e.t; A.susp[i] = s->struct_compression; A.vroue[i] = s->wheel_speed_X; if (i == 1) for (int k : {0, 1, 2}) f_susp[k] = s->acting_force[k]; integ[i] = s->integrity_factor; bool c = s->struct_compression > 0.002; (i == 0 ? A.sol_av : i == 1 ? A.sol_g : A.sol_d) = c;
}
SORTIE double ed_fm_get_param(unsigned n) {
	const unsigned M = ED_FM_ENGINE_1_RPM - ED_FM_ENGINE_0_RPM, S = ED_FM_SUSPENSION_1_RELATIVE_BRAKE_MOMENT - ED_FM_SUSPENSION_0_RELATIVE_BRAKE_MOMENT;
	if (n == ED_FM_ENGINE_0_RPM || n == ED_FM_ENGINE_0_CORE_RPM) return A.apu / 100 * 40000;
	if (n == ED_FM_ENGINE_0_RELATED_RPM || n == ED_FM_ENGINE_0_CORE_RELATED_RPM) return A.apu / 100 * 0.35;   // le jeu en tire le bruit de l'APU : a 1, elle couvrait les reacteurs
	if (n >= ED_FM_ENGINE_1_RPM && n < ED_FM_ENGINE_1_RPM + 2 * M) {
		Moteur& m = A.m[(n - ED_FM_ENGINE_1_RPM) / M]; switch (ED_FM_ENGINE_1_RPM + (n - ED_FM_ENGINE_1_RPM) % M) {
			case ED_FM_ENGINE_1_RPM: return m.n1 * 70; case ED_FM_ENGINE_1_RELATED_RPM: return m.n1 / 100; case ED_FM_ENGINE_1_CORE_RPM: return m.n2 * 160; case ED_FM_ENGINE_1_CORE_RELATED_RPM: return m.n2 / 100;
			case ED_FM_ENGINE_1_THRUST: case ED_FM_ENGINE_1_CORE_THRUST: return m.brute; case ED_FM_ENGINE_1_RELATED_THRUST: case ED_FM_ENGINE_1_CORE_RELATED_THRUST: return m.brute / POUSSEE;
			case ED_FM_ENGINE_1_TEMPERATURE: return m.itt; case ED_FM_ENGINE_1_OIL_PRESSURE: return m.huile_p; case ED_FM_ENGINE_1_FUEL_FLOW: return m.debit; case ED_FM_ENGINE_1_COMBUSTION: return m.tourne ? 1 : 0;
		} return 0;
	}
	if (n >= ED_FM_SUSPENSION_0_RELATIVE_BRAKE_MOMENT && n < ED_FM_SUSPENSION_0_RELATIVE_BRAKE_MOMENT + 3 * S) {
		unsigned i = (n - ED_FM_SUSPENSION_0_RELATIVE_BRAKE_MOMENT) / S; double j = A.jambe[i]; switch (ED_FM_SUSPENSION_0_RELATIVE_BRAKE_MOMENT + (n - ED_FM_SUSPENSION_0_RELATIVE_BRAKE_MOMENT) % S) {
			case ED_FM_SUSPENSION_0_RELATIVE_BRAKE_MOMENT: return i ? A.frein[i - 1] : 0; case ED_FM_SUSPENSION_0_GEAR_POST_STATE: return j; case ED_FM_SUSPENSION_0_UP_LOCK: return j < 0.01; case ED_FM_SUSPENSION_0_DOWN_LOCK: return j > 0.99;
			case ED_FM_SUSPENSION_0_WHEEL_YAW: return i ? 0 : -A.roue * RAD; case ED_FM_SUSPENSION_0_WHEEL_SELF_ATTITUDE: return i ? 0 : (A.hyd[2] > 40 && CDE("NOSE_STEER") > 0.05 ? 0 : 1);
		} return 0;
	}
	switch (n) {
		case ED_FM_ANTI_SKID_ENABLE: return A.dc_sec; case ED_FM_FUEL_INTERNAL_FUEL: case ED_FM_FUEL_TOTAL_FUEL: return total_carb(); case ED_FM_FUEL_LOW_SIGNAL: return total_carb() < 1500;
		case ED_FM_FUEL_FUEL_TANK_GROUP_0_LEFT: return A.carb[0]; case ED_FM_FUEL_FUEL_TANK_GROUP_0_RIGHT: return A.carb[1];
		case ED_FM_OXYGEN_SUPPLY: return A.cab_alt > 3050 && !bord.protege && !A.fige ? 0 : 101325; case ED_FM_FLOW_VELOCITY: return 0; case ED_FM_CAN_ACCEPT_FUEL_FROM_TANKER: return 0;
		case ED_FM_COCKPIT_PRESSURIZATION_OVER_EXTERNAL: return std::max(0.0, A.cab_p - A.e.p);
		case ED_FM_STICK_FORCE_CENTRAL_PITCH: case ED_FM_STICK_FORCE_CENTRAL_ROLL: return 0; case ED_FM_STICK_FORCE_FACTOR_PITCH: case ED_FM_STICK_FORCE_FACTOR_ROLL: return 1;
		case ED_FM_STICK_FORCE_SHAKE_AMPLITUDE_PITCH: return A.alpha_max > 0 && !A.sol && A.e.alpha * DEG > A.alpha_max - 1.8 ? 0.3 : 0; case ED_FM_STICK_FORCE_SHAKE_FREQUENCY_PITCH: return 14;
	}
	return 0;
}
SORTIE void ed_fm_on_damage(int e, double k) { degat(e, k); }
SORTIE void ed_fm_on_planned_failure(const char* n) { if (n) panne(n); }
SORTIE void ed_fm_repair() { reparer(); }
SORTIE bool ed_fm_need_to_be_repaired() { return A.m[0].sante < 1 || A.m[1].sante < 1 || *std::min_element(A.intact, A.intact + 60) < 1; }
SORTIE void ed_fm_set_immortal(bool v) { A.immortel = v; }
SORTIE void ed_fm_unlimited_fuel(bool v) { A.sans_limite = v; }
SORTIE void ed_fm_set_easy_flight(bool) {}
SORTIE bool ed_fm_enable_debug_info() { return false; }
static bool feu_dit[2] = {};
SORTIE bool ed_fm_pop_simulation_event(ed_fm_simulation_event& o) {
	for (int i : {0, 1}) if (A.m[i].feu != feu_dit[i]) { feu_dit[i] = A.m[i].feu; memset(&o, 0, sizeof o); o.event_type = ED_FM_EVENT_FIRE; float v[9] = {(float)(i + 1), (float)POS_MOT[i].x, (float)POS_MOT[i].y, (float)POS_MOT[i].z, -1, 0, 0, 40, feu_dit[i] ? 1.2f : 0.f}; memcpy(o.event_params, v, sizeof v); return true; }
	return false;
}
SORTIE bool ed_fm_push_simulation_event(const ed_fm_simulation_event&) { return false; }
BOOL APIENTRY DllMain(HMODULE, DWORD, LPVOID) { return TRUE; }
