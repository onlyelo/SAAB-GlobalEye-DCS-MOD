-- Système ECRANS : alimente les écrans et reçoit les boutons des pages.
SYSTEME = "ECRANS"
dofile(LockOn_Options.script_path.."Ecrans/reglages_navigation.lua")
-- barre électrique de chaque écran : secours (batterie), gauche, droite, mission. L'horizon de secours marche sur batterie.
local BARRE = {ECRAN_1 = "SEC", ECRAN_2 = "SEC", ECRAN_3 = "2", ECRAN_4 = "1", ECRAN_SECOURS = "SEC", ECRAN_LAT_G = "1", ECRAN_LAT_D = "2", AFF_PA_1 = "SEC", AFF_PA_2 = "SEC", AFF_PA_3 = "SEC", AFF_PA_4 = "SEC", AFF_RADIO_G = "SEC", AFF_RADIO_D = "2", VERRE_VISEUR = "1", ECRAN_TABLETTE_G = "1", ECRAN_TABLETTE_D = "2",
	ECRAN_OP_1 = "M", ECRAN_OP_2 = "M", ECRAN_OP_3 = "M", ECRAN_OP_4 = "M", ECRAN_OP_5 = "M"}
local alim = {}
for e, b in pairs(BARRE) do alim[#alim + 1] = {get_param_handle("ALIM_"..e), get_param_handle(b == "M" and "ALIM_MISSION" or "ALIM_BARRE_"..b)} end
function sur_temps() for _, q in ipairs(alim) do q[1]:set(q[2]:get()) end end
-- Un texte encore vide compte comme un nombre et fait planter le jeu : on les remplit tous dès le chargement.
for _, k in ipairs({"NAV_LAT", "NAV_LON", "NAV_HEURE", "NAV_NOM", "S_FMA_AT", "S_FMA_LAT", "S_FMA_VER", "S_FMA_LAT_ARME", "S_FMA_VER_ARME"}) do get_param_handle(k):set(" ") end
for i = 1, 14 do get_param_handle("CAS_T"..i):set("-") get_param_handle("FPL_NOM"..i):set("-") end
local page = get_param_handle("PAGE_BAS")
local portee, voulu = get_param_handle("NAV_PORTEE"), get_param_handle("NAV_ACTIF_VOULU")
local touches_fms = get_param_handle("FMS_N") -- file lue par Systems/fms.lua
touches_fms:set(0)
function sur_commande(nom, v)
	if v < 0.5 then return end
	local touche = tonumber(nom:match("^CLAVIER_[GD]_(%d+)$") or "")
	if touche then
		local k = touches_fms:get() + 1
		get_param_handle("FMS_T"..(k % 16)):set(touche)
		touches_fms:set(k)
		return
	end
	local n = tonumber(nom:match("^SYSTEME_(%d+)$") or "")
	if n and n <= 26 and (n ~= 16 or page:get() ~= 0) then page:set(n == 16 and 0 or page:get() == n and 0 or n) -- même bouton : retour à la carte
	elseif nom == "SYSTEME_30" then page:set(0)
	elseif nom == "SYSTEME_16" then -- touche CARTE du pylône : portée suivante
		local k = 0
		for i, p in ipairs(PORTEES) do if p == portee:get() then k = i end end
		portee:set(PORTEES[k % #PORTEES + 1])
	elseif nom == "SYSTEME_28" then voulu:set(1)  -- PAGE SUIVANTE : point suivant
	elseif nom == "SYSTEME_27" then voulu:set(-1) -- PAGE PRECEDENTE : point précédent
	end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
