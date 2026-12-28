// Fonctions publiées (exportées) par le jeu dont la caméra se sert. Le nom complet contient la signature : si elle change, le nom change et tout s'arrête là.
// Rien n'est lié à la compilation : tout est cherché dans le jeu déjà chargé, et vérifié avant usage.
#pragma once
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#include <cstddef>

struct Pose { double x[4], y[4], z[4], p[4]; }; // wPosition3<double> du jeu : avant, haut, droite, position (128 octets, contrôlé au palier 2)
struct Liste { void **debut, **fin, **reserve; }; // ed::vector du jeu, contrôlé avant lecture

struct Jeu {
	Liste *cibles;                      // affichages qui ont une image à eux, rangés par numéro d'image
	void **table_affichage;             // table des fonctions d'un ccIndicator ordinaire
	void *camera_base, *ecran_base, *point_base; // get_camera, get_screen_condition et get_camera_point d'origine
	void *(*contexte)(const void *);
	Pose *(*poste)(void *, Pose *);
	int (*technique_ir)();
	void *(*creer)(void *, int, int);
	void (*detruire)(void *);
	void (*placer)(void *, const Pose *);
	void (*origine)(void *, const double *); // le jeu range la place par rapport à elle, calée tous les 32 m
	void (*angle)(void *, float);       // demi-champ horizontal, en degrés
	void (*format)(void *, float);
	void (*bornes)(void *, float, float);
	const void *(*camera)(void *);
	float (*lire_format)(const void *);
	float (*lire_proche)(const void *);
	float (*lire_loin)(const void *);
	int cases, case_camera, case_ecran, case_point; // place des trois fonctions dans la table, retrouvée en comparant les adresses
};

struct Besoin { const char *module, *nom; size_t place; bool code; };
#define B(m, champ, code, nom) {m, nom, offsetof(Jeu, champ), code}
static const Besoin BESOINS[] = {
	B("CockpitBase.dll", cibles, false, "?render_targets@ccDrawable@cockpit@@2V?$vector@PEAVccDrawable@cockpit@@V?$allocator@PEAVccDrawable@cockpit@@@ed@@@ed@@A"),
	B("CockpitBase.dll", table_affichage, false, "??_7ccIndicator@cockpit@@6BccContextRelatedObject@1@@"),
	B("CockpitBase.dll", camera_base, true, "?get_camera@ccIndicator@cockpit@@UEAAAEBVCamera@Graphics@@XZ"),
	B("CockpitBase.dll", ecran_base, true, "?get_screen_condition@ccIndicator@cockpit@@UEAA?AW4TVScreenCondition@@XZ"),
	B("CockpitBase.dll", point_base, true, "?get_camera_point@ccIndicator@cockpit@@UEAA?AVVec3d@osg@@XZ"), // le point du monde d'où le jeu dessine : sans elle, c'est l'œil du pilote
	B("CockpitBase.dll", contexte, true, "?get_context@ccContextRelatedObject@cockpit@@QEBAPEAVccCockpitContext@2@XZ"),
	B("CockpitBase.dll", poste, true, "?get_cockpit_position_world_space@ccCockpitContext@cockpit@@QEAA?AV?$wPosition3@N@@XZ"),
	B("CockpitBase.dll", technique_ir, true, "?GET_FLIR_TECHNIQUE@cockpit@@YA?AW4TVScreenCondition@@XZ"),
	B("Visualizer.dll", creer, true, "??0smCamera_Implement@@QEAA@W4vCameraType_e@@W4vCameraSubType_e@@@Z"),
	B("Visualizer.dll", detruire, true, "??1smCamera_Implement@@UEAA@XZ"),
	B("Visualizer.dll", placer, true, "?SetPosition@smCamera_Implement@@UEAAXAEBV?$wPosition3@N@@@Z"),
	B("Visualizer.dll", origine, true, "?SetOrigin@smCamera_Implement@@UEAAXAEBVVec3d@osg@@@Z"),
	B("Visualizer.dll", angle, true, "?SetHorAngle@smCamera_Implement@@UEAAXM@Z"),
	B("Visualizer.dll", format, true, "?SetAspect@smCamera_Implement@@UEAAXM@Z"),
	B("Visualizer.dll", bornes, true, "?SetClipDistances@smCamera_Implement@@UEAAXMM@Z"),
	B("Visualizer.dll", camera, true, "?GetCamera@smCamera_Implement@@UEAAAEBVCamera@Graphics@@XZ"),
	B("Visualizer.dll", lire_format, true, "?GetAspect@smCamera_Implement@@UEBAMXZ"),
	B("Visualizer.dll", lire_proche, true, "?GetNearClip@smCamera_Implement@@UEBAMXZ"),
	B("Visualizer.dll", lire_loin, true, "?GetFarClip@smCamera_Implement@@UEBAMXZ"),
};
#undef B
