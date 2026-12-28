-- Système ELECTRIQUE
SYSTEME = "ELECTRIQUE"
-- function sur_commande(nom, valeur) end   -- appelée à chaque commande du système
-- BATT MASTER, un seul interrupteur : OFF (-1), EMS (0, batterie avant seule), ON (1). Le modèle de vol garde ses deux batteries.
local avant, arriere = get_param_handle("CDE_BATTERIE_AV"), get_param_handle("CDE_BATTERIE_AR")
-- EXT AC : AVAIL en bleu quand le groupe de parc est là (avion arrêté au sol) et pas encore branché
local DISPO, SOL, VITESSE, BRANCHEE, SECOURS = get_param_handle("LAMPE_SERVITUDE_DISPO"), get_param_handle("S_SOL_VOL"), get_param_handle("S_SOL"), get_param_handle("S_EXT"), get_param_handle("ALIM_BARRE_SEC")
function sur_temps(dt)
	local v = lire("BATT_MASTER")
	avant:set(v > -0.5 and 1 or 0) arriere:set(v > 0.5 and 1 or 0)
	DISPO:set(SOL:get() > 0.5 and VITESSE:get() < 1 and BRANCHEE:get() < 0.5 and SECOURS:get() > 0.5 and 1 or 0)
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
