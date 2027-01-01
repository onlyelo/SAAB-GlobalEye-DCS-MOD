-- Système TOUCHES : clavier et manettes. Chaque ordre devient un geste dans le poste ou une demande au modèle de vol (ENT_*).
-- Démarrage et arrêt automatiques : une suite d'étapes, avec les mêmes boutons que le pilote.
SYSTEME = "TOUCHES"
local dt = 0.05
local function h(nom) return get_param_handle(nom) end
local suite, etape, attente, relache = nil, 0, 0, {}
local crans, frein, aerofreins, porte, depart = {G = 0, D = 0}, 0, nil, 0, 0

local function bascule(nom) geste(nom, lire(nom) > 0.5 and 0 or 1) end
local function appui(nom) geste(nom, 1) relache[#relache + 1] = {nom = nom, t = 0.25} end
local function tous(v, ...) for _, n in ipairs({...}) do if math.abs(lire(n) - v) > 0.01 then geste(n, v) end end end
local function compteur(nom) h(nom):set(h(nom):get() + 1) end
local function volets(k) -- 0, 6, 16, 30 degrés
	local n = math.floor(lire("LEVIER_VOLETS") * 3 + 0.5) + k
	geste("LEVIER_VOLETS", math.max(0, math.min(3, n)) / 3)
end
local function eclairage(v) tous(v, "ECLAIRAGE_PYLONE", "ECLAIRAGE_PLAFOND", "ECLAIRAGE_BANDEAU", "LAT_G_ECLAIRAGE_PLANCHE", "LAT_D_ECLAIRAGE_PLANCHE") end
local function dire(t) print_message_to_user(t, 6) end
local function mode_feu(n) local k = (math.floor(lire(n) * 10 + 0.5) + 1) % 4 geste(n, k / 10) dire("Feux : mode "..("ABCD"):sub(k + 1, k + 1)) end

-- Une étape : faire(), puis attendre {pret() ou durée}, limite en secondes.
local POMPES = {"POMPE_CARB_G", "POMPE_CARB_D", "POMPE_HYD_1B", "POMPE_HYD_2B", "POMPE_HYD_3A", "POMPE_HYD_3B"}
local function protege(...) for _, n in ipairs({...}) do if h("S_SOL_"..n):get() > 0.5 then return true end end return false end -- caches et cales de l'équipe au sol (efm/src/sol.h)
local function moteur(c)
	local nom = c == "G" and "gauche" or "droit"
	return {
		{faire = function() if protege("MOTEURS") then dire("Démarrage auto : l'équipe au sol enlève les caches moteur") compteur("NB_SOL_MOTEURS") end end, pret = function() return not protege("MOTEURS") end, limite = 12},
		{faire = function() if h("S_N2_"..c):get() < 50 then dire("Démarrage auto : moteur "..nom) geste("MOTEUR_"..c.."_MARCHE", 0) appui("DEMARRAGE_"..c) end end, pret = function() return h("S_N2_"..c):get() > 18 end, limite = 25},
		{faire = function() tous(1, "MOTEUR_"..c.."_MARCHE") end, pret = function() return h("S_N2_"..c):get() > 55 end, limite = 70},
		{duree = 3},
	}
end
local function preparation()
	return {
		{faire = function() dire("Démarrage auto : casque, batteries") tous(1, get_player_crew_index() == 1 and "CASQUE_D" or "CASQUE_G", "BATT_MASTER", "FREIN_PARC", "FEU_NAV") tous(0, "MANETTE_GAZ_G", "MANETTE_GAZ_D") end, duree = 3},
		{faire = function() if protege("SONDES", "MOTEURS", "CALES") then dire("Démarrage auto : l'équipe au sol enlève les caches et les cales") compteur("NB_SOL_ENLEVER") end end, pret = function() return not protege("SONDES", "MOTEURS", "CALES") end, limite = 12},
		{faire = function()
			tous(1, "OXYGENE_EQUIPAGE", "OXYGENE_PASSAGERS", "PORTE_POSTE_VERROU") tous(0, "SIGNE_CEINTURE", "SIGNE_FUMEE", "ISSUES_SECOURS")
		end, duree = 0.5},
		{faire = function() if h("S_APU"):get() < 90 then dire("Démarrage auto : groupe auxiliaire (APU)") geste("APU_MARCHE", 1) end end, duree = 0.7},
		{faire = function() geste("APU_MARCHE", 0) end, pret = function() return h("S_APU"):get() > 95 end, limite = 90},
		{faire = function() tous(1, "GENERATEUR_APU", "FEU_BALISE") for _, p in ipairs(POMPES) do tous(0.1, p) end end, duree = 4},
	}
end
local function joindre(...) local r = {} for _, l in ipairs({...}) do for _, e in ipairs(l) do r[#r + 1] = e end end return r end
local function demarrage_auto()
	return joindre(preparation(), moteur("D"), moteur("G"), {
		{faire = function()
			tous(1, "GENERATEUR_1", "GENERATEUR_2", "GENERATEUR_3", "GENERATEUR_4", "DEGIVRAGE_SONDES", "DEGIVRAGE_PB_G", "DEGIVRAGE_PB_D", "SERVITUDE_MISSION", "RADAR_MISSION", "OPTRONIQUE_MISSION", "LIAISON_16", "AUTOPROTECTION", "REFROIDISSEMENT_MISSION", "PHARE_ROULAGE", "FEU_ECLAT")
			tous(0.1, "NOSE_STEER", "RADAR_METEO_MODE") tous(0.4, "TCAS")
			if h("S_YD"):get() < 0.5 then appui("PA_YD") end
		end, duree = 4},
		{faire = function() if lire("ECLAIRAGE_PYLONE") < 0.05 then eclairage(0.6) end tous(0, "GENERATEUR_APU") geste("APU_MARCHE", -1) tous(0.6667, "LEVIER_VOLETS") dire("Démarrage auto terminé. Volets 16, frein de parc serré.") end, duree = 1},
	})
end
local function arret_auto()
	local function centrales() for i = 1, 3 do if h("S_IRS"..i):get() > 0.5 then appui("CALAGE_IRS_"..i) end end end -- NAV, ATT, OFF : deux appuis au plus
	return {
		{faire = function() dire("Arrêt auto") tous(1, "FREIN_PARC") tous(0, "MANETTE_GAZ_G", "MANETTE_GAZ_D", "LEVIER_VOLETS", "LEVIER_SPOILERS", "INVERSEUR_G", "INVERSEUR_D", "PHARE_G", "PHARE_D", "PHARE_NEZ", "PHARE_ROULAGE", "FEU_ECLAT") end, duree = 3},
		{faire = function() tous(0, "RADAR_MISSION", "OPTRONIQUE_MISSION", "LIAISON_16", "AUTOPROTECTION", "SERVITUDE_MISSION", "DEGIVRAGE_SONDES", "DEGIVRAGE_PB_G", "DEGIVRAGE_PB_D", "OXYGENE_EQUIPAGE", "OXYGENE_PASSAGERS", "MOTEUR_G_MARCHE", "MOTEUR_D_MARCHE") tous(-1, "SIGNE_CEINTURE", "SIGNE_FUMEE", "ISSUES_SECOURS") end, duree = 12},
		{faire = centrales, duree = 0.6}, {faire = centrales, duree = 0.6},
		{faire = function() for _, p in ipairs(POMPES) do tous(0, p) end tous(0, "NOSE_STEER", "GENERATEUR_1", "GENERATEUR_2", "GENERATEUR_3", "GENERATEUR_4", "GENERATEUR_APU", "FEU_BALISE", "FEU_NAV") geste("APU_MARCHE", -1) end, duree = 3},
		{faire = function() tous(-1, "BATT_MASTER") dire("Arrêt terminé.") end, duree = 1},
	}
end
local function lancer(s) suite, etape, attente = s, 0, 0 end
local function au_sol() return h("S_SOL_VOL"):get() > 0.5 end

local ORDRES = {
	T_TANGAGE = function(v) h("ENT_TANGAGE"):set(v) end,
	T_ROULIS = function(v) h("ENT_ROULIS"):set(v) end,
	T_LACET = function(v) h("ENT_LACET"):set(v) end,
	T_GAZ = function(v) h("ENT_GAZ"):set(v) end,
	T_GAZ_G = function(v) h("ENT_GAZ_G"):set(v) end,
	T_GAZ_D = function(v) h("ENT_GAZ_D"):set(v) end,
	T_GAZ_CRAN = function(v) crans.G, crans.D = crans.G + v, crans.D + v end,
	T_GAZ_CRAN_G = function(v) crans.G = crans.G + v end,
	T_GAZ_CRAN_D = function(v) crans.D = crans.D + v end,
	T_TRIM_TANGAGE = function(v) h("ENT_TRIM_TANGAGE"):set(v) end,
	T_TRIM_ROULIS = function(v) h("ENT_TRIM_ROULIS"):set(v) end,
	T_TRIM_LACET = function(v) h("ENT_TRIM_LACET"):set(v) end,
	T_PARLER_INTER = function(v) h("MB_PARLER"):set(v > 0.5 and 1 or 0) end, -- propres à ce joueur (Systems/radio.lua)
	T_PARLER_RADIO = function(v) h("MB_PARLER"):set(v > 0.5 and 2 or 0) end,
	T_FREIN = function(v) h("ENT_FREIN"):set(v) if v > 0.5 and lire("FREIN_PARC") > 0.5 then geste("FREIN_PARC", 0) end end,
}
local APPUIS = {
	T_CASQUE = function() local n = ({[0] = "G", "D", "OP1", "OP2", "OP3", "OP4", "OP5"})[get_player_crew_index()] if n then bascule("CASQUE_"..n) end end, -- le sien : mettre ou reposer
	T_INTER_CHOIX = function() -- à qui je parle à l'interphone : pilotes, l'interrupteur ; arrière, touche suivante (coupé sauté)
		local p = get_player_crew_index()
		if p < 2 then
			local n = "LAT_"..(p == 1 and "D" or "G").."_INTERCOM"
			dire(lire(n) > 0.5 and "Interphone : tout l'avion" or "Interphone : pilotes seulement") bascule(n)
		elseif p <= 6 then
			local n, k = "OP"..(p - 1).."_INT_L", 3
			for j = 1, 4 do if lire(n..j) > 0.5 then k = j end end
			k = k >= 3 and 1 or k + 1
			geste(n..k, 1) dire("Interphone : "..({"cabine arrière", "poste de pilotage", "tout l'avion"})[k])
		end
	end,
	T_PLACE = function() dispatch_action(nil, 1602, (get_player_crew_index() + 1) % 7 + 1) end, -- place suivante
	T_DEMANDE_COMMANDES = function() -- clic au centre du volant : un seul pilote a les commandes, Systems/reseau.lua fait le passage
		if get_player_crew_index() > 1 then dire("Demander les commandes : réservé aux deux pilotes") return end
		GetDevice(devices["RESEAU"]):SetCommand(device_commands["T_DEMANDE_COMMANDES"], 1) -- demander, ou accepter la demande de l'autre
	end,
	T_TRAIN = function() bascule("LEVIER_TRAIN") end,
	T_TRAIN_RENTRER = function() geste("LEVIER_TRAIN", 1) end,
	T_TRAIN_SORTIR = function() geste("LEVIER_TRAIN", 0) end,
	T_VOLETS_PLUS = function() volets(1) end,
	T_VOLETS_MOINS = function() volets(-1) end,
	T_VOLETS_PLEIN = function() volets(3) end,
	T_AEROFREINS = function() aerofreins = lire("LEVIER_SPOILERS") > 0.05 and 0 or 1 end,
	T_AEROFREINS_SORTIR = function() aerofreins = 1 end,
	T_AEROFREINS_RENTRER = function() aerofreins = 0 end,
	T_FREIN_PARC = function() bascule("FREIN_PARC") end,
	T_INVERSEURS = function() local v = lire("INVERSEUR_G") > 0.5 and 0 or 1 geste("INVERSEUR_G", v) geste("INVERSEUR_D", v) end,
	T_PA = function() compteur("NB_ENT_AP") end,
	T_AUTOMANETTE = function() compteur("NB_ENT_AT") end,
	T_PA_COUPURE = function() compteur("NB_ENT_PA_COUPURE") end,
	T_TOGA = function() compteur("NB_ENT_TOGA") end,
	T_MOTEURS_DEMARRER = function() lancer(demarrage_auto()) end,
	T_MOTEURS_ARRETER = function() geste("MOTEUR_G_MARCHE", 0) geste("MOTEUR_D_MARCHE", 0) suite = nil end,
	T_MOTEUR_G_DEMARRER = function() lancer(moteur("G")) end,
	T_MOTEUR_G_ARRETER = function() geste("MOTEUR_G_MARCHE", 0) suite = nil end,
	T_MOTEUR_D_DEMARRER = function() lancer(moteur("D")) end,
	T_MOTEUR_D_ARRETER = function() geste("MOTEUR_D_MARCHE", 0) suite = nil end,
	T_BATTERIES = function() geste("BATT_MASTER", lire("BATT_MASTER") > 0.5 and -1 or 1) end,
	-- fonctions absentes du vrai poste, au clavier seulement
	T_ESSUIE_GLACE = function() local v = lire("ESSUIE_GLACE_G") v = v > 0.5 and -1 or v + 1 geste("ESSUIE_GLACE_G", v) geste("ESSUIE_GLACE_D", v) dire(({"Essuie-glaces : arrêt", "Essuie-glaces : lents", "Essuie-glaces : rapides"})[v + 2]) end,
	T_LARGAGE_CARB = function() bascule("LARGAGE_CARB") dire(lire("LARGAGE_CARB") > 0.5 and "Largage carburant : ouvert" or "Largage carburant : fermé") end,
	T_FEU_FORMATION = function() local v = lire("FEU_FORMATION") geste("FEU_FORMATION", v > 0.95 and 0 or v + 0.25) end,
	T_FEU_NAV_MODE = function() mode_feu("FEU_NAV_MODE") end, T_FEU_BALISE_MODE = function() mode_feu("FEU_BALISE_MODE") end, T_FEU_ECLAT_MODE = function() mode_feu("FEU_ECLAT_MODE") end,
	T_FEUX_NAV = function() bascule("FEU_NAV") end,
	T_PHARES = function() -- éteints, roulage, atterrissage
		local r, a = lire("PHARE_ROULAGE") > 0.5, lire("PHARE_G") > 0.5
		local n = a and 0 or r and 2 or 1
		tous(n > 0 and 1 or 0, "PHARE_ROULAGE") tous(n > 1 and 1 or 0, "PHARE_G", "PHARE_D", "PHARE_NEZ")
	end,
	T_ECLAIRAGE = function() eclairage(lire("ECLAIRAGE_PYLONE") > 0.05 and 0 or 0.6) end,
	T_ACQUITTER = function() appui("ALARME_ROUGE_G") appui("ALARME_AMBRE_G") end,
	T_PORTE = function() if au_sol() then h("PORTE_OUVERTE"):set(h("PORTE_OUVERTE"):get() > 0.5 and 0 or 1) end end,
	T_DEMARRAGE_AUTO = function() if suite then suite = nil dire("Démarrage auto interrompu") else lancer(demarrage_auto()) end end,
	T_ARRET_AUTO = function() if au_sol() then lancer(arret_auto()) end end,
}
local baro, numeros = 0, {}
local PILOTAGE = {T_ROULIS = true, T_TANGAGE = true, T_LACET = true, T_GAZ = true, T_GAZ_G = true, T_GAZ_D = true, T_TRIM_ROULIS = true, T_TRIM_TANGAGE = true, T_TRIM_LACET = true, T_GAZ_CRAN = true, T_GAZ_CRAN_G = true, T_GAZ_CRAN_D = true}
ORDRES.T_BARO = function(v) baro = v end
function sur_ordre(id, v)
	local nom = numeros[id]
	if not nom then return end
	if v ~= 0 and PILOTAGE[nom] and h("QUI_PILOTE"):get() > 0.5 and h("INVITE"):get() < 0.5 and get_player_crew_index() == 0 then return end -- le copilote a les commandes
	if ORDRES[nom] then ORDRES[nom](v) elseif v > 0.5 then APPUIS[nom]() end
end

-- Hauteur du siège : on déplace le point de vue par petites impulsions (484 monte, 485 descend, 483 arrête), tant que la touche est tenue.
local siege, pas = 0, 0
ORDRES.T_SIEGE_HAUT = function(v) siege = v > 0.5 and 1 or 0 end
ORDRES.T_SIEGE_BAS = function(v) siege = v > 0.5 and -1 or 0 end
local function bouger_siege()
	if siege ~= 0 and h("ALIM_BARRE_SEC"):get() > 0.5 then
		if pas % 4 == 0 then dispatch_action(nil, siege > 0 and 484 or 485) elseif pas % 4 == 1 then dispatch_action(nil, 483) end
		pas = pas + 1
	elseif pas > 0 then dispatch_action(nil, 483) pas = 0 end
end

-- Tablettes des pilotes : page montrée. Au clavier, celle du pilote assis (gauche, ou droite pour le copilote).
local PAGES_TABLETTE = #dofile(LockOn_Options.script_path.."Ecrans/tablette_liste.lua")
local function feuilleter(c, k) local p = h("MB_TAB_"..c) p:set((p:get() - 1 + k) % math.max(1, PAGES_TABLETTE) + 1) end
h("MB_TAB_G"):set(1) h("MB_TAB_D"):set(math.min(2, PAGES_TABLETTE))
for _, c in ipairs({"G", "D"}) do APPUIS["T_TAB_"..c.."_SUIV"] = function() feuilleter(c, 1) end APPUIS["T_TAB_"..c.."_PREC"] = function() feuilleter(c, -1) end end
APPUIS.T_TABLETTE_SUIV = function() feuilleter(get_player_crew_index() == 1 and "D" or "G", 1) end
APPUIS.T_TABLETTE_PREC = function() feuilleter(get_player_crew_index() == 1 and "D" or "G", -1) end

-- Caméra avant de la VTH, éteinte au départ (elle coûte des images par seconde). S_CAMERA = demandée ; Systems/boule.lua allume et éteint l'image.
h("S_CAMERA"):set(0)
APPUIS.T_CAMERA = function() bascule(get_player_crew_index() == 1 and "VTH_D_ST_ON" or "VTH_ST_ON") end -- la VTH de sa place
-- Menu des pages de l'écran du bas : la première flèche l'ouvre, les suivantes déplacent le choix (mêmes boutons que la souris).
local function menu_ouvert() return h("MENU_BAS"):get() > 0.5 end
APPUIS.T_PAGE_BAS = function() appui(menu_ouvert() and "SYSTEME_28" or "CURSEUR_G_MENU") end
APPUIS.T_PAGE_HAUT = function() appui(menu_ouvert() and "SYSTEME_27" or "CURSEUR_G_MENU") end
APPUIS.T_PAGE_OUVRIR = function() appui("CURSEUR_G_VALIDE") end
APPUIS.T_PAGE_RETOUR = function() appui("CURSEUR_G_RETOUR") end

local pret = false
function sur_temps()
	bouger_siege()
	if not pret then pret = true h("POSTE_PRET"):set(1) end
	for i = #relache, 1, -1 do
		local r = relache[i]
		r.t = r.t - dt
		if r.t <= 0 then geste(r.nom, 0) table.remove(relache, i) end
	end
	for _, c in ipairs({"G", "D"}) do local k = h("MB_CRANS_"..c) local n = k:get() if n ~= 0 then crans[c] = crans[c] + n k:set(0) end end -- crans du copilote (Systems/reseau.lua)
	for c, n in pairs(crans) do -- un cran de gaz : 5 % de la course
		if n ~= 0 then
			local p = h("GAZ_"..c.."_VU"):get() + n * 0.05
			geste("MANETTE_GAZ_"..c, math.max(0, math.min(1, p)))
			crans[c] = 0
		end
	end
	if aerofreins then
		local v = lire("LEVIER_SPOILERS")
		if math.abs(v - aerofreins) < 0.09 then geste("LEVIER_SPOILERS", aerofreins) aerofreins = nil
		else geste("LEVIER_SPOILERS", v + (aerofreins > v and 0.08 or -0.08)) end
	end
	if baro ~= 0 then h("NB_BARO_G"):set(h("NB_BARO_G"):get() + (baro > 0 and 1 or -1)) baro = 0 end
	local but = h("PORTE_OUVERTE"):get()
	if porte ~= but then porte = but > porte and math.min(but, porte + dt / 5) or math.max(but, porte - dt / 5) set_aircraft_draw_argument_value(38, porte) end
	if suite then
		local e = suite[etape]
		attente = attente + dt
		if not e or (e.pret and (e.pret() or attente > e.limite)) or (e.duree and attente >= e.duree) then
			if e and e.pret and not e.pret() then dire("Démarrage auto arrêté : une étape n'a pas abouti") suite = nil return end
			etape, attente = etape + 1, 0
			if suite[etape] then if suite[etape].faire then suite[etape].faire() end else suite = nil end
		end
	end
end

dofile(LockOn_Options.script_path.."Systems/commun.lua")
-- transpondeur (Systems/transpondeur.lua), place 1 : IDENT, mode 4 ON / HOLD, détresse, page XPDR / IFF
for k, n in ipairs({"IDENT", "M4", "URGENCE", "PAGE"}) do if device_commands["T_XPDR_"..n] then APPUIS["T_XPDR_"..n] = function() h("NB_XPDR_DEMANDE"):set(k) end end end
-- contre-mesures (Systems/contre_mesures.lua), même ordre que ses numéros
for k, n in ipairs({"LARGUER", "LEURRE", "PAILLETTE", "MODE", "PROG", "BROUILLEUR"}) do APPUIS["T_CM_"..n] = function() h("NB_CM_DEMANDE"):set(k) end end
-- équipe au sol (efm/src/sol.h) : tout enlever, tout mettre, ou une seule chose ; mêmes ordres depuis le menu radio (comm.lua)
for _, n in ipairs({"ENLEVER", "METTRE", "SONDES", "MOTEURS", "CALES"}) do if device_commands["T_SOL_"..n] then APPUIS["T_SOL_"..n] = function() compteur("NB_SOL_"..n) end end end
local PROTECTIONS = {{"SONDES", "caches des sondes"}, {"MOTEURS", "caches moteur"}, {"CALES", "cales"}}
local REFUS_SOL = {"impossible, l'avion bouge ou vole", "pas de cache sur un moteur qui tourne", "démarrage refusé, les caches moteur sont en place"}
local sol_vu, sol_attente = nil, 2 -- les premières secondes ne comptent pas : le modèle de vol pose l'état de départ
local function equipe_au_sol()
	if sol_attente > 0 then sol_attente = sol_attente - dt return end
	local e = {refus = h("S_SOL_REFUS_N"):get(), raison = h("S_SOL_REFUS"):get()} for _, p in ipairs(PROTECTIONS) do e[p[1]] = h("S_SOL_"..p[1]):get() > 0.5 end
	if sol_vu and get_player_crew_index() <= 1 then
		if e.refus ~= sol_vu.refus then dire("Équipe au sol : "..(REFUS_SOL[e.raison] or "impossible")) end
		local mis, otes = {}, {}
		for _, p in ipairs(PROTECTIONS) do if e[p[1]] ~= sol_vu[p[1]] then local l = e[p[1]] and mis or otes l[#l + 1] = p[2] end end
		if #otes > 0 and au_sol() then dire("Équipe au sol, enlevé : "..table.concat(otes, ", ")) end
		if #mis > 0 then dire("Équipe au sol, en place : "..table.concat(mis, ", ")) end
	end
	sol_vu = e
end
local temps_commun = sur_temps
function sur_temps() temps_commun() equipe_au_sol() end
for _, l in ipairs({ORDRES, APPUIS}) do
	for nom in pairs(l) do numeros[device_commands[nom]] = nom GetSelf():listen_command(device_commands[nom]) end
end

-- Postes opérateurs : la touche agit sur le poste occupé (places 3 à 7), par l'appui de sa molette CANAL avec un numéro d'ordre x 0,01 (liste DIRECTS de Systems/operateurs.lua).
-- Passer par un bouton du poste suffit pour que l'ordre voyage aussi depuis une place invitée.
local OPERATEUR, poste_tenu = {}, nil
for k, n in pairs({"PORTEE_PLUS", "PORTEE_MOINS", "PISTE_SUIVANTE", "PISTE_PRECEDENTE", "IFF", "AMI", "HOSTILE", "NEUTRE", "INCONNU", "TOURELLE_PISTE", "ZOOM_PLUS", "ZOOM_MOINS", "TOURELLE_G", "TOURELLE_D", "TOURELLE_H", "TOURELLE_B", "RADAR", "", "", "", "", "", "CONTRASTE_PLUS", "CONTRASTE_MOINS", "LUM_PLUS", "LUM_MOINS",
	[39] = "LASER_ARMER", [41] = "N0", [42] = "N1", [43] = "N2", [44] = "N3", [45] = "N4", [46] = "N5", [47] = "N6", [48] = "N7", [49] = "N8", [50] = "N9", [51] = "SAISIE_EFFACER", [52] = "SAISIE_VALIDER", [53] = "CAMERA_ROUTE", [54] = "CAMERA_MARQUE",
	[66] = "CM_LARGUER", [67] = "CM_LEURRE", [68] = "CM_PAILLETTE", [69] = "CM_MODE", [70] = "CM_PROG", [71] = "CM_BROUILLEUR"}) do
	local id = device_commands["T_OP_"..n]
	if id then OPERATEUR[id] = k GetSelf():listen_command(id) end
end
-- Cartes : X l'avion au centre, Z le curseur ou la piste choisie au centre (écran du radar : côté regardé, sens de l'écran), B marquer, G geler l'écran du radar, N fond de carte ; écran du radar : P caméra à côté, O largeur de sol qu'elle montre, Espace la prendre en main, H la demander ou la rendre.
-- Cartes (pages 1, 2 et 5) : Z Q S D déplacent le curseur, A E changent la portée, T piste suivante, F y envoie la caméra. Page 2 : R écran du radar du sol, C son mode, V image fine. Écoute (page 3) : T et F seulement.
local SUR_CARTE = {[3] = 3, [10] = 10, [11] = 2, [12] = 1, [22] = 22, [27] = 27, [28] = 28, [29] = 29, [30] = 30, [31] = 31, [32] = 32, [33] = 33, [34] = 34, [35] = 35, [36] = 36, [37] = 37, [39] = 39, [40] = 40, [63] = 63, [64] = 64, [65] = 65}
-- Page tourelle affichée : les touches de vol servent à la caméra (Z Q S D bouger, A E zoomer, R changer de voie, C petite image, V échanger, T piste suivante, F suivre la piste). Ailleurs, elles gardent leur rôle.
local EO, tenues, poste_eo = {T_CM_LARGUER = 12, T_CM_BROUILLEUR = 11, T_FREIN = {0, 1}, T_EO_BAS = {0, -1}, T_PA = {-1, 0}, T_EO_DROITE = {1, 0}, T_EO_ZOOM_PLUS = 11, T_EO_ZOOM_MOINS = 12, T_EO_VOIE = 22, T_EO_INCRUSTER = 27, T_EO_ECHANGER = 28, T_LACET = 29, T_EO_PISTE = 3, T_VOLETS_PLUS = 10, T_AEROFREINS = 31, T_TRAIN = 32, T_EO_FOND = 33, T_EO_CAMERA = 34, T_EO_CHAMP = 35, T_EO_MAIN = 36, T_EO_PRENDRE = 37, T_ECLAIRAGE = 40, T_PHARES = 39,
	-- profil de touches des postes arrière (mod/InputArriere) : chaque ordre a sa propre commande ; celles de vol ci-dessus ne servent que si DCS a gardé le profil de l'avant
	T_EO_HAUT = {0, 1}, T_EO_GAUCHE = {-1, 0}, T_EO_SUIVRE = 10, T_EO_DCLT = 29, T_EO_SENS = 30, T_EO_MARQUER = 31, T_EO_GELER = 32, T_EO_LASER = 40, T_EO_TAILLE_MOINS = 63, T_EO_TAILLE_PLUS = 64, T_EO_SURF = 65,
	T_EO_LENT_G = {-1, 0, true}, T_EO_LENT_D = {1, 0, true}, T_EO_LENT_H = {0, 1, true}, T_EO_LENT_B = {0, -1, true}}, {}, nil
local SENS = {["-1,0"] = 13, ["1,0"] = 14, ["0,1"] = 15, ["0,-1"] = 16, ["-1,1"] = 18, ["1,1"] = 19, ["-1,-1"] = 20, ["1,-1"] = 21}
local LENT = {[13] = 55, [14] = 56, [15] = 57, [16] = 58, [18] = 59, [19] = 60, [20] = 61, [21] = 62}
local EO_ID = {}
for nom, x in pairs(EO) do EO_ID[device_commands[nom]] = {nom, x} if nom:find("^T_EO") then GetSelf():listen_command(device_commands[nom]) end end
local function camera(e, v) -- vrai si la touche a servi à la caméra
	local nom, x, poste = e[1], e[2], get_player_crew_index() - 1
	if x == 33 and poste < 1 then if v > 0.5 then appui("CURSEUR_D_MENU") end return true end -- pilotes : le fond de leur carte
	if nom == "T_TRAIN" and poste >= 1 and v < 0.5 then return true end
	local pg = poste >= 1 and poste <= 5 and tonumber(h("PAGE_OP"..poste):get()) or 0
	local ici = pg > 0 and (pg ~= 3 or x == 3 or x == 10 or x == 37)
	if ici and pg ~= 4 and type(x) == "number" then x = SUR_CARTE[x] or 0 end
	if pg == 4 and x == 22 and h("MB_CAM_IR"):get() > 0.5 then x = 72 end -- infrarouge possible sur ce PC : trois voies
	if v > 0.5 and not ici or v <= 0.5 and not tenues[nom] then return nom:find("^T_EO") or nom == "T_TRAIN" and poste >= 1 or v <= 0.5 and nom == "T_PA" end
	if v > 0.5 then poste_eo = "OP"..poste.."_RAD_CANAL_APPUI" end
	if type(x) == "number" then
		tenues[nom] = v > 0.5 or nil
		if v > 0.5 then geste(poste_eo, x * 0.01) elseif x == 1 or x == 2 or x == 11 or x == 12 then geste(poste_eo, -0.01) end -- zoom relâché
		return true
	end
	tenues[nom] = v > 0.5 and x or nil
	local a, b, lent = 0, 0, false
	for _, d in pairs(tenues) do if type(d) == "table" then a, b, lent = a + d[1], b + d[2], lent or d[3] end end
	local n = SENS[math.max(-1, math.min(1, a))..","..math.max(-1, math.min(1, b))] or -2 -- -2 : direction relâchée, le zoom continue s'il est tenu
	geste(poste_eo, (lent and LENT[n] or n) * 0.01)
	return true
end
-- axes de manette (caméra) : la position voyage par le même bouton, en négatif (décodage : manette, Systems/operateurs.lua)
local AXES, axe_vu = {}, {0, 0, 0}
for k, n in ipairs({"AZ", "SITE", "ZOOM"}) do local id = device_commands["T_EO_AXE_"..n] AXES[id] = k GetSelf():listen_command(id) end
local function axe(k, v, poste)
	poste = poste or get_player_crew_index() - 1
	if poste < 1 or poste > 5 then return end
	v = math.max(-1, math.min(1, v))
	if math.abs(v) < 0.05 then v = 0 end
	if v == axe_vu[k] or v ~= 0 and math.abs(v - axe_vu[k]) < 0.01 then return end
	axe_vu[k] = v
	geste("OP"..poste.."_RAD_CANAL_APPUI", -(k * 0.1 + (v + 1) * 0.045))
end
-- Profil de l'avant gardé à l'arrière (GlobalEyePasserelle.lua absent) : ces touches du pilote servent aussi au poste, les autres ordres de vol sont coupés.
local FLECHES = {[device_commands.T_TANGAGE] = {{"T_EO_HAUT", EO.T_EO_HAUT}, {"T_EO_BAS", EO.T_EO_BAS}}, [device_commands.T_ROULIS] = {{"T_EO_GAUCHE", EO.T_EO_GAUCHE}, {"T_EO_DROITE", EO.T_EO_DROITE}}}
local LENTES = {[device_commands.T_AUTOMANETTE] = {"T_EO_LENT_G", EO.T_EO_LENT_G}, [device_commands.T_FREIN_PARC] = {"T_EO_LENT_H", EO.T_EO_LENT_H}}
local VOL = {}
for nom, id in pairs(device_commands) do for _, m in ipairs({"TANGAGE", "ROULIS", "LACET", "GAZ", "TRIM", "FREIN", "VOLETS", "TRAIN", "AEROFREINS", "INVERSEURS", "PA$", "PA_COUPURE", "AUTOMANETTE", "TOGA", "MOTEUR", "BATTERIES", "DEMARRAGE_AUTO", "ARRET_AUTO", "CM_"}) do
	if type(nom) == "string" and nom:find("^T_"..m) then VOL[id] = true end
end end
local ordre_commun = SetCommand
function SetCommand(id, v)
	if AXES[id] then return axe(AXES[id], v) end
	if id == device_commands.T_LACET and v < -0.5 and camera({"T_LACET_G", 30}, 1) then return end -- W, gouverne gauche
	local arriere = get_player_crew_index() >= 2
	if arriere and FLECHES[id] then local f = FLECHES[id] -- flèches : un seul ordre de vol par axe, dont le signe donne le sens
		if math.abs(v) > 0.5 then camera(v < 0 and f[1] or f[2], 1) else camera(f[1], 0) camera(f[2], 0) end return
	end
	if arriere and LENTES[id] then return camera(LENTES[id], v) end
	if EO_ID[id] and camera(EO_ID[id], v) then return end
	if arriere and VOL[id] then return end -- depuis l'arrière, aucune touche de pilotage
	local k = OPERATEUR[id]
	if not k then return ordre_commun(id, v) end
	if v > 0.5 then
		local poste = get_player_crew_index() - 1
		if poste < 1 or poste > 5 then dire("Touche réservée aux postes opérateurs (places 3 à 7)") return end
		poste_tenu = "OP"..poste.."_RAD_CANAL_APPUI"
		geste(poste_tenu, k * 0.01)
	elseif poste_tenu then geste(poste_tenu, 0) poste_tenu = nil end
end
-- Place quittée : ce poste rend la caméra (ordre 38), pour que les autres n'attendent pas une place vide.
local pas_commun, place_vue = update, nil
-- La place occupée part vers GlobalEyePasserelle.lua (Saved Games\DCS\Scripts\Hooks), qui met le profil de touches de l'avant ou de l'arrière.
local prise, prochain, dite = nil, 0, nil
do
	dofile(LockOn_Options.script_path.."reglages_capteurs.lua")
	local s = PASSERELLE.marche and dofile(LockOn_Options.script_path.."Systems/brique_reseau.lua")
	if s then prise = s.udp() prise:settimeout(0) end
end
-- Écrans et claviers cliquables des postes arrière (scripts/edm/ecran_clic.py) : une zone touchée part sur le bouton du poste, comme une touche (code : Systems/ecran_clic.lua).
local CLICS = {[device_commands.T_ECRAN_CLIC] = {2000, 0}, [device_commands.T_ECRAN_CLIC_D] = {2000, 1100}, [device_commands.T_CLAVIER_CLIC] = {100, 2200}}
for id in pairs(CLICS) do GetSelf():listen_command(id) end GetSelf():listen_command(device_commands.T_ECRAN_MOLETTE)
local ordre_clavier = SetCommand
local FACE = {[device_commands.T_FACE_CLIC] = true, [device_commands.T_FACE_MOLETTE] = true} for id in pairs(FACE) do GetSelf():listen_command(id) end -- écrans avant : Systems/fenetres.lua
-- Boutons portés par les manettes de gaz (clickabledata.lua) : rang 1401 à 1465, une zone par cran de la course. Le clic ne compte que là où se trouve la manette.
local appui_toga = {}
local function clic_manette(n)
	local at, c, k = n > 1440, (n - 1401) % 40 < 20 and "G" or "D", (n - 1401) % 20
	local dernier = at and 4 or 12
	if math.abs(k - h("S_LEVIER_"..c):get() * dernier) > (at and 0.95 or 1.6) then return end
	if not at then h("TOGA_APPUI_"..c):set(1) appui_toga[c] = 0.25 end
	ordre_clavier(at and device_commands.T_AUTOMANETTE or device_commands.T_TOGA, 1)
end
function SetCommand(id, v)
	if FACE[id] then
		if math.abs(v) < 0.0001 then return end
		if id == device_commands.T_FACE_CLIC and v * 2000 > 1400.5 then return clic_manette(math.floor(v * 2000 + 0.5)) end
		if h("INVITE"):get() > 0.5 then return ordre_clavier(id, v) end -- équipier : le geste part chez le pilote
		-- boîte aux lettres lue par Systems/ecrans.lua ; la molette cumule ses crans
		if id == device_commands.T_FACE_CLIC then h("FACE_CLIC"):set(math.floor(v * 2000 + 0.5)) else h("FACE_MOLETTE"):set(h("FACE_MOLETTE"):get() + (v > 0 and 1 or -1)) end
		return
	end
	local c, i = CLICS[id], get_player_crew_index() - 1
	if not c and id ~= device_commands.T_ECRAN_MOLETTE then return ordre_clavier(id, v) end
	if i < 1 or i > 5 or math.abs(v) < 0.001 then return end
	local n = "OP"..i.."_RAD_CANAL_APPUI"
	if c then geste(n, -(0.5 + (c[2] + math.floor(v * c[1] + 0.5)) * 0.0002))
	elseif h("PAGE_OP"..i):get() == 4 then geste(n, -(0.5 + (v > 0 and 2290 or 2291) * 0.0002)) -- molette : un cran de zoom de la caméra
	else geste(n, v > 0 and 0.02 or 0.01) end -- ou portée
	geste(n, 0)
end
function dire_place(p)
	prochain = prochain - dt
	if prise and (p ~= dite or prochain <= 0) then dite, prochain = p, 1 pcall(prise.sendto, prise, "GEI1|"..p, "127.0.0.1", PASSERELLE.port_laser) end
end
function update()
	pas_commun()
	for c, t in pairs(appui_toga) do appui_toga[c] = t > dt and t - dt or nil if t <= dt then h("TOGA_APPUI_"..c):set(0) end end -- le bouton remonte
	local p = get_player_crew_index() - 1
	if place_vue and p ~= place_vue and place_vue >= 1 and place_vue <= 5 then
		local n = "OP"..place_vue.."_RAD_CANAL_APPUI"
		for k = 1, 3 do axe(k, 0, place_vue) end
		tenues, poste_tenu = {}, nil
		geste(n, 0.38) geste(n, 0)
	end
	if place_vue and p ~= place_vue then for _, n in ipairs({"TANGAGE", "ROULIS", "LACET", "GAZ", "GAZ_G", "GAZ_D", "TRIM_TANGAGE", "TRIM_ROULIS", "TRIM_LACET", "FREIN"}) do h("ENT_"..n):set(0) end end -- touche encore tenue en changeant de profil
	place_vue = p
	dire_place(p + 1)
end
-- Caméra : arrêt sûr (méthode du Tigre, vue en jeu le 31/12/2026). Le jeu répète la commande tant que la touche est tenue (« pressed »). Sans nouvelle, elle est tenue pour lâchée, même si le relâché s'est perdu.
-- 0,3 s sans nouvelle quand les répétitions arrivent ; 3 s au plus si elles n'arrivent pas. Autres arrêts : page changée, place quittée ; il faut alors rappuyer. Seuls le premier appui et l'arrêt partent vers le poste.
-- Axes : une manette ne compte qu'après être passée près du centre, sinon une manette posée en butée ferait tourner la caméra dès qu'on s'assoit.
do
	local envoyer, passer, TETE, centre, ici, page_vue = SetCommand, update, {}, {}, nil, nil
	for _, n in ipairs({"HAUT", "BAS", "GAUCHE", "DROITE", "LENT_H", "LENT_B", "LENT_G", "LENT_D", "ZOOM_PLUS", "ZOOM_MOINS"}) do TETE[device_commands["T_EO_"..n]] = {nom = n, v = 0, t = -99} end
	local function page(p) return p >= 1 and p <= 5 and tonumber(h("PAGE_OP"..p):get()) or 0 end
	local function arreter(id, k, pourquoi)
		if k.v == 0 then return end
		k.v = 0 envoyer(id, 0)
		if pourquoi and log and log.write then log.write("GLOBALEYE", log.INFO, "caméra, touche "..k.nom.." : arrêt, "..pourquoi) end
	end
	function SetCommand(id, v)
		if AXES[id] then
			if math.abs(v) < 0.25 then centre[id] = true end
			if centre[id] then envoyer(id, v) end
			return
		end
		local k, t = TETE[id], get_absolute_model_time()
		if not k then return envoyer(id, v) end
		if v <= 0.5 then k.bloque = nil return arreter(id, k) end
		k.rapide = t > k.t and t - k.t < 0.25
		if not k.rapide then k.bloque = nil end
		k.t = t
		if k.bloque or k.v == 1 then return end
		k.v = 1 envoyer(id, 1)
	end
	function update()
		local p = get_player_crew_index() - 1
		if p ~= ici then ici, centre, page_vue = p, {}, page(p) for _, k in pairs(TETE) do k.v, k.bloque = 0, k.v == 1 or k.bloque end end -- l'arrêt lui-même : update précédent, à l'ancien poste
		passer()
		local t, pg = get_absolute_model_time(), page(p)
		for id, k in pairs(TETE) do
			if pg ~= page_vue and k.v == 1 then arreter(id, k, "page changée") k.bloque = true end
			if t < k.t or t - k.t > (k.rapide and 0.3 or 3) then arreter(id, k, "relâché non reçu") end
		end
		page_vue = pg
	end
end
