-- Système COMMANDES_VOL : le modèle de vol calcule tout ; ici, les volants, colonnes et palonniers suivent ce qu'il a compris du manche.
SYSTEME = "COMMANDES_VOL"
local p = {}
for a, b in pairs({VOLANT_ROULIS = "MANCHE_R", VOLANT_TANGAGE = "MANCHE_T", PALONNIER = "MANCHE_L"}) do p[get_param_handle(a)] = get_param_handle(b) end
local roue, vu = get_param_handle("ROUE_AVANT"), get_param_handle("S_ROUE")
function sur_temps()
	for a, b in pairs(p) do a:set(b:get()) end
	roue:set(math.max(-1, math.min(1, vu:get() / 65)))
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
