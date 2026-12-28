-- Système PILOTE_AUTO
SYSTEME = "PILOTE_AUTO"
-- function sur_commande(nom, valeur) end   -- appelée à chaque commande du système
local fms, ecart = get_param_handle("S_VIT_FMS"), 0
-- Sélecteur FMS / MAN du bandeau : il suit le modèle de vol (tourner la molette de vitesse repasse en MAN)
function sur_temps(dt)
	local manuel = fms:get() < 0.5
	ecart = (lire("PA_SPD_MAN") > 0.05) ~= manuel and ecart + dt or 0
	if ecart > 0.3 then ecart = 0 geste("PA_SPD_MAN", manuel and 0.1 or 0) end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
