-- Système ECRANS : alimente les écrans et reçoit les boutons des pages.
SYSTEME = "ECRANS"
dofile(LockOn_Options.script_path.."Ecrans/reglages_navigation.lua")
for _, e in ipairs({"ECRAN_1", "ECRAN_2", "ECRAN_3", "ECRAN_4", "ECRAN_SECOURS", "ECRAN_LAT_G", "ECRAN_LAT_D", "AFF_PA_1", "AFF_PA_2", "AFF_PA_3", "AFF_PA_4", "AFF_RADIO_G", "AFF_RADIO_D", "VERRE_VISEUR", "ECRAN_TABLETTE_G", "ECRAN_TABLETTE_D", "ECRAN_OP_1", "ECRAN_OP_2", "ECRAN_OP_3", "ECRAN_OP_4", "ECRAN_OP_5"}) do get_param_handle("ALIM_"..e):set(1) end
local portee, voulu = get_param_handle("NAV_PORTEE"), get_param_handle("NAV_ACTIF_VOULU")
function sur_commande(nom, v)
	if v < 0.5 then return end
	if nom == "SYSTEME_16" then -- touche CARTE du pylône : portée suivante
		local k = 0
		for i, p in ipairs(PORTEES) do if p == portee:get() then k = i end end
		portee:set(PORTEES[k % #PORTEES + 1])
	elseif nom == "SYSTEME_28" then voulu:set(1)  -- PAGE SUIVANTE : point suivant
	elseif nom == "SYSTEME_27" then voulu:set(-1) -- PAGE PRECEDENTE : point précédent
	end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
