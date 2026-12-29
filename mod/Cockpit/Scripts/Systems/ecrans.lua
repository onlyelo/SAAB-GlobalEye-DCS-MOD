-- Système ECRANS : alimente les écrans et reçoit les boutons des pages.
SYSTEME = "ECRANS"
dofile(LockOn_Options.script_path.."Ecrans/reglages_navigation.lua")
-- barre électrique de chaque écran : secours (batterie), gauche, droite, mission. L'écran du bas est sur batterie : il montre le démarrage de l'APU. L'horizon de secours marche sur batterie.
local BARRE = {ECRAN_1 = "SEC", ECRAN_2 = "SEC", ECRAN_3 = "2", ECRAN_4 = "SEC", ECRAN_SECOURS = "SEC", ECRAN_LAT_G = "1", ECRAN_LAT_D = "2", AFF_PA_1 = "SEC", AFF_PA_2 = "SEC", AFF_PA_3 = "SEC", AFF_PA_4 = "SEC", AFF_RADIO_G = "SEC", AFF_RADIO_D = "2", VERRE_VISEUR = "1", VERRE_VISEUR_D = "2",
	ECRAN_OP_1 = "M", ECRAN_OP_2 = "M", ECRAN_OP_3 = "M", ECRAN_OP_4 = "M", ECRAN_OP_5 = "M"}
local alim = {}
for i = 1, 5 do for _, g in ipairs({"HAUT", "CHRONO", "RADIO", "INTER"}) do BARRE["AFF_OP_"..g.."_"..i] = "P" end end
-- Mise en route (Ecrans/demarrage.lua) : durée en secondes, retard au départ. BOOT_<écran> va de 0 à 1 ; -1 = pas de mise en route.
local DUREES = {ECRAN_1 = {9, 0.6}, ECRAN_2 = {8, 0}, ECRAN_3 = {9, 1.1}, ECRAN_4 = {10, 0.4}, ECRAN_SECOURS = {6, 0}, ECRAN_LAT_G = {5, 0.3}, ECRAN_LAT_D = {5, 0.8}, VERRE_VISEUR = {8, 1}, VERRE_VISEUR_D = {8, 1.4}}
local COUPURE = 1 -- une coupure plus courte (changement de générateur) ne relance pas l'autotest
for e, b in pairs(BARRE) do
	local d, i = DUREES[e] or e:find("^AFF_PA") and {2.5, 0} or {3.5, 0.2}, tonumber(e:match("OP_%a*_?(%d)$") or "")
	if b == "M" then d = {13 + i * 0.7, 0.3 * i} elseif b == "P" then d = {4, 0.3 * i} end
	alim[#alim + 1] = {p = get_param_handle("ALIM_"..e), barre = get_param_handle(b == "M" and "ALIM_MISSION" or b == "P" and "ALIM_OP"..i or "ALIM_BARRE_"..b), poste = b == "M" and get_param_handle("ALIM_OP"..i), boot = get_param_handle("BOOT_"..e), d = d, t = nil, coupe = 1e9}
end
local vecu, forcer, lire_clics = 0, nil, nil
local function allumer(q, dt)
	local barre = q.barre:get() > 0.5 and not (q.poste and q.poste:get() < 0.5) -- grand écran d'un poste : son interrupteur compte aussi
	if not barre then
		q.coupe = q.coupe + dt q.t = nil
	else
		if q.coupe > COUPURE and vecu > 2 then q.t = -q.d[2] end -- déjà sous tension au début du vol : pas d'autotest
		q.coupe = 0
	end
	if q.t then q.t = q.t + dt if q.t >= q.d[1] then q.t = nil end end
	q.p:set(barre and not q.t and 1 or 0)
	q.boot:set(q.t and math.max(0.001, q.t / q.d[1]) or -1)
end
-- Réversions : ce que montre chaque grand écran. ECRAN_1 et 3 : 0 PFD, 1 EICAS, 2 carte. ECRAN_4 : 0 carte et pages, 1 PFD du côté en panne.
get_param_handle("VUE_ECRAN_2"):set(0)
local FENETRES -- Systems/fenetres.lua : écrans coupés, clics dans l'écran
local vue1, vue3, vue4 = get_param_handle("VUE_ECRAN_1"), get_param_handle("VUE_ECRAN_3"), get_param_handle("VUE_ECRAN_4")
local VISEURS = {}
for c, a in pairs({[""] = "G", _D = "D"}) do VISEURS[#VISEURS + 1] = {bras = "VISEUR_BRAS"..c, alim = get_param_handle("ALIM_VERRE_VISEUR"..c), boot = get_param_handle("BOOT_VERRE_VISEUR"..c), assiette = get_param_handle("S_ATT_OK_"..a)} end
function sur_temps(dt)
	dt = dt or 0.05 vecu = vecu + dt
	for _, q in ipairs(alim) do allumer(q, dt) end
	forcer() lire_clics() FENETRES.temps(dt)
	local e, m = lire("REV_EICAS"), lire("REV_MFD")
	vue1:set(e < 0.05 and 1 or m < 0.05 and 2 or 0)
	vue3:set(e > 0.15 and 1 or m > 0.15 and 2 or 0)
	vue4:set((lire("REV_ECRAN_G") > 0.5 or lire("REV_ECRAN_D") > 0.5) and 1 or 0)
	for _, v in ipairs(VISEURS) do if lire(v.bras) > 0.5 or v.assiette:get() < 0.5 then v.alim:set(0) v.boot:set(-1) end end -- bras relevé, ou plus d'assiette de ce côté : viseur éteint
end
-- Un texte encore vide compte comme un nombre et fait planter le jeu : on les remplit tous dès le chargement.
for _, k in ipairs({"NAV_LAT", "NAV_LON", "NAV_HEURE", "NAV_NOM", "S_FMA_AT", "S_FMA_LAT", "S_FMA_VER", "S_FMA_LAT_ARME", "S_FMA_VER_ARME"}) do get_param_handle(k):set(" ") end
for i = 1, 11 do get_param_handle("H_VIT_"..i):set(" ") end get_param_handle("H_INC_T"):set(" ")
for i = 1, 14 do get_param_handle("CAS_T"..i):set("-") get_param_handle("FPL_NOM"..i):set("-") end
local page = get_param_handle("PAGE_BAS")
local portee, voulu = get_param_handle("NAV_PORTEE"), get_param_handle("NAV_ACTIF_VOULU")
local fond, force = get_param_handle("NAV_FOND"), get_param_handle("NAV_FOND_L")
dofile(LockOn_Options.script_path.."relief_carte.lua")
local NB_FONDS = RELIEF_CARTE.actif and #FONDS_NAV or 2 -- relief coupé : cartes papier seulement
fond:set(RELIEF_CARTE.actif and 3 or 1) force:set(FONDS_NAV[fond:get()])
local touches_fms = get_param_handle("FMS_N") -- file lue par Systems/fms.lua
touches_fms:set(0)
-- Menu des pages de l'écran du bas : curseurs du pylône. MENU_CHOIX = numéro du bouton de page (16 = carte).
local menu, choix = get_param_handle("MENU_BAS"), get_param_handle("MENU_CHOIX")
menu:set(0) choix:set(16)
local function en_cours() return page:get() == 0 and 16 or page:get() end
local function aller(n) page:set(n == 16 and 0 or n) menu:set(0) end
forcer = dofile(LockOn_Options.script_path.."Systems/ecran_force.lua")(function() return page:get() end, function(n) page:set(n) menu:set(0) end, 26) -- menace : page SELF PROTECTION
local function suivre(n, k) return (n - 1 + k) % 27 + 1 end
local function curseur(t)
	local ouvert = menu:get() > 0.5
	if t == "MENU" or t == "VALIDE" and not ouvert then choix:set(en_cours()) menu:set(ouvert and 0 or 1)
	elseif t == "VALIDE" then aller(choix:get())
	elseif t == "ECRAN" then if ouvert then choix:set(suivre(choix:get(), 1)) else aller(suivre(en_cours(), 1)) end
	elseif t == "RETOUR" then if ouvert then menu:set(0) else page:set(0) end end
end
local function changer_fond()
	fond:set((fond:get() + 1) % (NB_FONDS + 1)) force:set(FONDS_NAV[fond:get()])
end
FENETRES = dofile(LockOn_Options.script_path.."Systems/fenetres.lua")({aller = aller, page = function() return page:get() end, menu = function() curseur("MENU") end, menu_ouvert = function() return menu:get() > 0.5 end, fond = changer_fond,
	portee = function(s) -- un cran de plus ou de moins ; 0 : la suivante, en boucle
		local k = 1
		for i, p in ipairs(PORTEES) do if p == portee:get() then k = i end end
		portee:set(PORTEES[s == 0 and k % #PORTEES + 1 or math.max(1, math.min(#PORTEES, k + s))])
	end})
-- clics et molette dans les écrans avant, déposés par Systems/touches.lua
local clic_face, molette_face, clics_dits = get_param_handle("FACE_CLIC"), get_param_handle("FACE_MOLETTE"), 0
clic_face:set(0) molette_face:set(0)
lire_clics = function()
	local r, m = clic_face:get(), molette_face:get()
	if r > 0.5 then
		clic_face:set(0) FENETRES.clic(r)
		if clics_dits < 5 and log and log.write then clics_dits = clics_dits + 1 log.write("GLOBALEYE", log.INFO, "écran avant "..(math.floor((r - 1) / 340) + 1).." : clic reçu, zone "..((r - 1) % 340 + 1)) end
	end
	if m ~= 0 then molette_face:set(0) for _ = 1, math.min(8, math.abs(m)) do FENETRES.molette(m > 0 and 1 or -1) end end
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
	local sens = nom:match("^CLAVIER_[GD]_(%a+)$") -- touches larges du clavier : point précédent ou suivant, menu des pages ouvert ou non
	if sens then voulu:set(sens == "NEXT" and 1 or -1) return end
	local vers = nom:match("^PORTEE_(%u+)_[GD]$") -- bandeau, touches RANGE : portée de la carte, un cran de plus ou de moins
	if vers then
		local k = 1
		for i, p in ipairs(PORTEES) do if p == portee:get() then k = i end end
		portee:set(PORTEES[math.max(1, math.min(#PORTEES, k + (vers == "PLUS" and 1 or -1)))])
		return
	end
	if nom == "CURSEUR_D_MENU" then changer_fond() return end -- carte aéronautique derrière la page de navigation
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
-- Carte du relief (Systems/relief_carte.lua), sur chaque PC, même chez le copilote : calculée seulement si un écran allumé la montre.
local relief = dofile(LockOn_Options.script_path.."Systems/relief_carte.lua")
local a1, a3, a4 = get_param_handle("ALIM_ECRAN_1"), get_param_handle("ALIM_ECRAN_3"), get_param_handle("ALIM_ECRAN_4")
local f1, f3 = get_param_handle("PFD_FOND_1"), get_param_handle("PFD_FOND_3")
local nuit = get_param_handle("MB_NUIT")
function sur_pas(dt)
	force:set((FONDS_NAV[fond:get()] or 0) * (1 - 0.93 * nuit:get())) -- cartes papier claires : baissées la nuit
	local vue = a4:get() > 0.5 and page:get() == 20
	if f1:get() > 0.5 and (a1:get() > 0.5 or a4:get() > 0.5) or f3:get() > 0.5 and (a3:get() > 0.5 or a4:get() > 0.5) then vue = true end -- fond de l'horizon d'un écran de vol ; écran 4 : page de vol reportée
	relief(dt, fond:get() > 2.5 and (a1:get() > 0.5 or a3:get() > 0.5 or a4:get() > 0.5), vue)
end
PAS_TEMPS = 0.025
dofile(LockOn_Options.script_path.."Systems/commun.lua")
