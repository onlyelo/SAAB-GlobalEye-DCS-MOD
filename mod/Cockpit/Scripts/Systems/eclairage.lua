-- Système ECLAIRAGE : chaque molette règle ses lampes (argument de la molette + 2000), sans à-coup, et le rétroéclairage de sa zone.
-- Sans courant sur la barre de secours, tout s'éteint.
SYSTEME = "ECLAIRAGE"
local ZONES = {PLANCHE_G = "LAT_G_ECLAIRAGE_PLANCHE", PLANCHE_D = "LAT_D_ECLAIRAGE_PLANCHE", BANDEAU = "ECLAIRAGE_BANDEAU", PLAFOND = "ECLAIRAGE_PLAFOND", PYLONE = "ECLAIRAGE_PYLONE"}
-- molettes ÉCRANS : voile sombre posé sur les écrans du côté (Ecrans/commun_page.lua) ; jamais tout à fait noir
local VOILES = {ECRAN_1 = "G", ECRAN_2 = "G", ECRAN_LAT_G = "G", ECRAN_TABLETTE_G = "G", ECRAN_TABLETTE_D = "D", ECRAN_3 = "D", ECRAN_4 = "D", ECRAN_LAT_D = "D"}
local niveau, sortie, retro = {}, {}, {}
local alim = get_param_handle("ALIM_BARRE_SEC")
for z in pairs(ZONES) do retro[z] = get_param_handle("RETRO_"..z) end
-- Capteur de lumière, comme dans un vrai poste : la nuit, écrans, tablettes et VTH baissent tout seuls ; les molettes ÉCRANS gardent la main en dessous.
local NUIT = {ecran = 0.72, tablette = 0.9, vth = 0.5} -- part d'éclat retirée en pleine nuit
-- Les deux VTH, chacune avec ses commandes : c = suffixe des paramètres et début du nom des commandes
local VTH = {}
for _, c in ipairs({"", "_D"}) do
	VTH[#VTH + 1] = {cde = "VTH"..c.."_", eclat = get_param_handle("ECLAT_VTH"..c), image = get_param_handle("S_CAMERA"..c), niveau = get_param_handle("VTH_ST_NIVEAU"..c), opaque = get_param_handle("VTH_ST_OPAQUE"..c), alim = get_param_handle("ALIM_VERRE_VISEUR"..c)}
end
local TITRES = {LUM = "HUD BRT", CTR = "HUD CTRST", ST_LUM = "SEE THRU BRT", ST_CTR = "SEE THRU CTRST"}
local assombri = get_param_handle("MB_NUIT") -- 0 le jour, 1 la nuit : pour l'image des caméras
local cran_nuit = get_param_handle("MB_NUIT_CRAN") -- le même, de 0 à 8, pour celle de la VTH
local vecu, message, delai = 0, nil, 0 -- valeur affichée quand la molette s'arrête
function sur_commande(nom, valeur)
	local t = TITRES[nom:match("^VTH_D_(.+)$") or nom:match("^VTH_(.+)$") or ""]
	if t and vecu > 2 then message, delai = string.format("%s  %.0f %%", t, valeur * 100), 0.18 end
end
local function nuit() -- 0 le jour, 1 la nuit, passage en une heure et demie
	local h = (get_absolute_model_time() / 3600) % 24
	return math.max(0, math.min(1, h > 12 and (h - 19) / 1.5 or (6.5 - h) / 1.5))
end
function sur_temps(dt)
	local noir = nuit()
	assombri:set(noir) cran_nuit:set(math.floor(noir * 8 + 0.5))
	vecu, delai = vecu + dt, delai - dt
	if message and delai <= 0 then print_message_to_user(message, 1.5) message = nil end
	for _, v in ipairs(VTH) do
		v.eclat:set((1 - NUIT.vth * noir) * lire(v.cde.."LUM"))
		v.niveau:set(math.floor(lire(v.cde.."ST_LUM") * 20 + 0.5)) -- 21 teintes (Ecrans/vth.lua)
		v.opaque:set(lire(v.cde.."ST_CTR") ^ 2) -- course étalée : l'œil ne voyait plus de différence au-dessus de 10 %
		v.image:set(lire(v.cde.."ST_ON") > 0.5 and v.alim:get() > 0.5 and 1 or 0) -- verre éteint ou relevé : pas d'image à calculer
	end
	local courant = alim:get() > 0.5 and 1 or 0
	for id, c in pairs(COMMANDES) do
		if c.systeme == SYSTEME and c.typ == "AXE" and not c.nom:find("^VTH_") then
			sortie[c.nom] = sortie[c.nom] or get_param_handle("LUM_"..c.nom)
			local n, but = niveau[c.nom] or 0, lire(c.nom) * courant
			n = n + (but - n) * math.min(1, dt * 8)
			if math.abs(but - n) < 0.005 then n = but end
			niveau[c.nom] = n
			sortie[c.nom]:set(n)
		end
	end
	for e, c in pairs(VOILES) do
		local n = e:match("^ECRAN_(%d)$") -- écran avant : son propre réglage en plus, touché dans l'écran (Systems/fenetres.lua)
		get_param_handle("VOILE_"..e):set((1 - (n and get_param_handle("ECL_"..n):get() or 1) * lire("LAT_"..c.."_ECLAIRAGE_ECRANS") * (1 - NUIT[e:find("TABLETTE") and "tablette" or "ecran"] * noir)) * 0.94)
	end
	for k = 1, 4 do get_param_handle("VOILE_AFF_PA_"..k):set((1 - lire("PA_LUM")) * 0.94) end -- molettes DIM du bandeau et BRT des écrans radio
	for _, c in ipairs({"G", "D"}) do get_param_handle("VOILE_AFF_RADIO_"..c):set(1 - lire("RADIO_LUM_"..c)) end
	for z, molette in pairs(ZONES) do retro[z]:set(lire("MASTER_INTEG") > -0.5 and niveau[molette] or 0) end -- MASTER INTEG sur OFF : toutes les inscriptions éteintes
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
