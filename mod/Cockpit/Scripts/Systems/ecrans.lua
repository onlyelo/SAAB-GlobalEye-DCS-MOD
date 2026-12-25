-- Système ECRANS : alimente les écrans et reçoit les boutons des pages.
SYSTEME = "ECRANS"
dofile(LockOn_Options.script_path.."Ecrans/reglages_navigation.lua")
-- barre électrique de chaque écran : secours (batterie), gauche, droite, mission. L'horizon de secours marche sur batterie.
local BARRE = {ECRAN_1 = "SEC", ECRAN_2 = "SEC", ECRAN_3 = "2", ECRAN_4 = "1", ECRAN_SECOURS = "SEC", ECRAN_LAT_G = "1", ECRAN_LAT_D = "2", AFF_PA_1 = "SEC", AFF_PA_2 = "SEC", AFF_PA_3 = "SEC", AFF_PA_4 = "SEC", AFF_RADIO_G = "SEC", AFF_RADIO_D = "2", VERRE_VISEUR = "1", ECRAN_TABLETTE_G = "1", ECRAN_TABLETTE_D = "2",
	ECRAN_OP_1 = "M", ECRAN_OP_2 = "M", ECRAN_OP_3 = "M", ECRAN_OP_4 = "M", ECRAN_OP_5 = "M"}
local alim = {}
for e, b in pairs(BARRE) do alim[#alim + 1] = {get_param_handle("ALIM_"..e), get_param_handle(b == "M" and "ALIM_MISSION" or "ALIM_BARRE_"..b)} end
-- Réversions : ce que montre chaque grand écran. ECRAN_1 et 3 : 0 PFD, 1 EICAS, 2 carte. ECRAN_4 : 0 carte et pages, 1 PFD du côté en panne.
local vue1, vue3, vue4, viseur, assiette = get_param_handle("VUE_ECRAN_1"), get_param_handle("VUE_ECRAN_3"), get_param_handle("VUE_ECRAN_4"), get_param_handle("ALIM_VERRE_VISEUR"), get_param_handle("S_ATT_OK_G")
function sur_temps()
	for _, q in ipairs(alim) do q[1]:set(q[2]:get()) end
	local e, m = lire("REV_EICAS"), lire("REV_MFD")
	vue1:set(e < 0.05 and 1 or m < 0.05 and 2 or 0)
	vue3:set(e > 0.15 and 1 or m > 0.15 and 2 or 0)
	vue4:set((lire("REV_ECRAN_G") > 0.5 or lire("REV_ECRAN_D") > 0.5) and 1 or 0)
	if lire("VISEUR_BRAS") > 0.5 or assiette:get() < 0.5 then viseur:set(0) end -- bras relevé, ou plus d'assiette à gauche : viseur éteint
end
-- Un texte encore vide compte comme un nombre et fait planter le jeu : on les remplit tous dès le chargement.
for _, k in ipairs({"NAV_LAT", "NAV_LON", "NAV_HEURE", "NAV_NOM", "S_FMA_AT", "S_FMA_LAT", "S_FMA_VER", "S_FMA_LAT_ARME", "S_FMA_VER_ARME"}) do get_param_handle(k):set(" ") end
for i = 1, 14 do get_param_handle("CAS_T"..i):set("-") get_param_handle("FPL_NOM"..i):set("-") end
local page = get_param_handle("PAGE_BAS")
local portee, voulu = get_param_handle("NAV_PORTEE"), get_param_handle("NAV_ACTIF_VOULU")
local fond, force = get_param_handle("NAV_FOND"), get_param_handle("NAV_FOND_L")
fond:set(1) force:set(FONDS_NAV[1])
local touches_fms = get_param_handle("FMS_N") -- file lue par Systems/fms.lua
touches_fms:set(0)
-- Menu des pages de l'écran du bas : curseurs du pylône. MENU_CHOIX = numéro du bouton de page (16 = carte).
local menu, choix = get_param_handle("MENU_BAS"), get_param_handle("MENU_CHOIX")
menu:set(0) choix:set(16)
local function en_cours() return page:get() == 0 and 16 or page:get() end
local function aller(n) page:set(n == 16 and 0 or n) menu:set(0) end
local function suivre(n, k) return (n - 1 + k) % 26 + 1 end
local function curseur(t)
	local ouvert = menu:get() > 0.5
	if t == "MENU" or t == "VALIDE" and not ouvert then choix:set(en_cours()) menu:set(ouvert and 0 or 1)
	elseif t == "VALIDE" then aller(choix:get())
	elseif t == "ECRAN" then if ouvert then choix:set(suivre(choix:get(), 1)) else aller(suivre(en_cours(), 1)) end
	elseif t == "RETOUR" then if ouvert then menu:set(0) else page:set(0) end end
end
function sur_commande(nom, v)
	if v < 0.5 then return end
	local touche = tonumber(nom:match("^CLAVIER_[GD]_(%d+)$") or "")
	if touche then
		local k = touches_fms:get() + 1
		get_param_handle("FMS_T"..(k % 16)):set(touche)
		touches_fms:set(k)
		return
	end
	if nom == "CURSEUR_D_MENU" then fond:set((fond:get() + 1) % 3) force:set(FONDS_NAV[fond:get()]) return end -- carte aéronautique derrière la page de navigation
	if nom:find("^CURSEUR_") then curseur(nom:match("(%a+)$")) return end
	local cote, k = nom:match("^LAT_([GD])_(%d)$") -- écrans latéraux : quatre pages, même bouton pour revenir au résumé
	if cote then local p = get_param_handle("PAGE_LAT_"..cote) p:set(p:get() == tonumber(k) and 0 or tonumber(k)) return end
	if nom == "SYSTEME_29" then curseur("VALIDE") return end
	if menu:get() > 0.5 and (nom == "SYSTEME_27" or nom == "SYSTEME_28") then choix:set(suivre(choix:get(), nom == "SYSTEME_28" and 1 or -1)) return end
	local n = tonumber(nom:match("^SYSTEME_(%d+)$") or "")
	if n and n <= 30 then menu:set(0) end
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
