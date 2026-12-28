-- Système RADIO : afficheurs de fréquences, vraies radios du jeu (COM 1 et COM 2, dossier Radios/), NAV, transpondeur, panneaux audio et appels.
-- Afficheur : touches COM/COM2/NAV/NAV2/ATC/ATC2 = page ; la même touche une 2e fois = émission sur cette radio, ou transpondeur en service.
--   Molette = valeur en attente (vite : par MHz). Appui court = échange. Appui long = canaux de la mission (COM), réglage automatique (NAV), IDENT (ATC).
--   ATC2 = page IFF militaire : la même touche passe à la ligne suivante, la molette prépare, l'appui valide (Systems/transpondeur.lua). ACARS : page COM / NAV, puis page XPDR / IFF, puis la carte.
-- Panneau audio : 01 à 12 écoute, 13 haut-parleur, 14 micro du masque, 15 à 21 émission (une seule par côté).
-- Alternat du volant : tenu = voix entre joueurs ; coup bref = menu radio du jeu.
-- Publie, k = 1 ou 2 et c = G ou D : RADIOk_ACTIVE, _ATTENTE (MHz), _EMISSION, _MARCHE, _VOLUME, _CANAL (0 = aucun), _PAROLE ; NAVk_ACTIVE, _ATTENTE, _MANUEL ;
--   XPDR_* : Systems/transpondeur.lua ; MB_SRS_* : ce que ce joueur entend et où il parle, pour SRS (mod/SRS/autoload.lua) ;
--   ATCk_ACTIF, _ATTENTE, ATC_CHOIX, ATC_CODE, ATC_MODE (0 veille, 1 XPDR, 2 ALT, 3 TA, 4 TA/RA), ATC_IDENT ; RADIO_c_PAGE (1 à 6), EMIS_c (1 à 7, rang des touches 15 à 21), EMIS_c_COM ;
--   ECOUTE_c_<nom>, HP_c, MASQUE_c, VOLUME_SATCOM, VOLUME_CABINE, APPEL_COMPTE, APPEL_POSTE.
SYSTEME = "RADIO"
dofile(LockOn_Options.script_path.."devices.lua")
dofile(LockOn_Options.script_path.."Radios/reglages_radio.lua")
dofile(LockOn_Options.script_path.."reglages_reseau.lua")
local P = setmetatable({}, {__index = function(t, k) local h = get_param_handle(k) rawset(t, k, h) return h end})
local COTES = {"G", "D"}
local PAGES = {COM = 1, COM2 = 2, NAV = 3, NAV2 = 4, ATC = 5, ATC2 = 6}
local ECOUTES = {"VHF1", "VHF2", "VHF3", "UHF", "HF", "SATCOM", "INTERPHONE", "NAV1", "NAV2", "DME", "MKR", "ADF"} -- touches AUDIO_c_01 à 12
local EMIS_COM = {1, 2, 0, 2, 0, 0, 0} -- touches 15 à 21 : VHF1, VHF2, VHF3, UHF, HF, SATCOM, CABINE. COM 2 couvre VHF 2 et UHF.
local function publier(nom, v) if P[nom]:get() ~= v then P[nom]:set(v) end end
local function dire(t) if log and log.write then log.write("GLOBALEYE", log.INFO, "radio : "..t) end end

-- ---------------------------------------------------------------- fréquences
local total = {} -- nombre de pas de chaque bande COM
for i, b in ipairs(BANDES_COM) do total[i] = (b[2] - b[1]) / PAS_COM + 1 end
local function dans_bande(f) for _, b in ipairs(BANDES_COM) do if f >= b[1] and f <= b[2] then return true end end return false end
local function pas_com(f, n) -- n pas plus loin ; après la VHF vient l'UHF, puis retour au début
	local rang = f >= BANDES_COM[2][1] and total[1] + math.floor((f - BANDES_COM[2][1]) / PAS_COM + 0.5) or math.floor((f - BANDES_COM[1][1]) / PAS_COM + 0.5)
	rang = (rang + n) % (total[1] + total[2])
	return rang < total[1] and BANDES_COM[1][1] + rang * PAS_COM or BANDES_COM[2][1] + (rang - total[1]) * PAS_COM
end
local com, nav = {}, {{act = 110300, att = 109300}, {act = 110300, att = 111300}} -- kHz
for i, r in ipairs(RADIOS) do com[i] = {act = r.act, att = r.att, canaux = r.canaux, canal = 0} end
local atc = {{act = 1024, att = 3584}, {act = 1024, att = 3584}} -- codes 2000 et 7000, en base 10
local xpdr = dofile(LockOn_Options.script_path.."Systems/transpondeur.lua")
local secours = nil -- fréquences d'avant l'appui sur RADIO SECOURS
local ident = 0
local function octal(c) return math.floor(c / 512) * 1000 + math.floor(c / 64) % 8 * 100 + math.floor(c / 8) % 8 * 10 + c % 8 end
local function montrer()
	for i = 1, 2 do
		publier("RADIO"..i.."_ACTIVE", com[i].act / 1000) publier("RADIO"..i.."_ATTENTE", com[i].att / 1000) publier("RADIO"..i.."_CANAL", com[i].canal)
		publier("NAV"..i.."_ACTIVE", nav[i].act / 1000) publier("NAV"..i.."_ATTENTE", nav[i].att / 1000) publier("NAV"..i.."_MANUEL", nav[i].manuel and 1 or 0)
		publier("ATC"..i.."_ACTIF", octal(atc[i].act)) publier("ATC"..i.."_ATTENTE", octal(atc[i].att))
	end
end
-- canaux réglés dans l'éditeur de mission (MHz) ; sinon ceux de reglages_radio.lua
local function lire_mission()
	local ok, r = pcall(function() return get_aircraft_mission_data("Radio") end)
	if not ok or type(r) ~= "table" then dire("pas de canaux de mission, canaux d'origine") return end
	for i = 1, 2 do
		local lus = type(r[i]) == "table" and r[i].channels
		if type(lus) == "table" then
			local c = {}
			for k = 1, 20 do
				local f = tonumber(lus[k])
				f = f and math.floor(f * 1000 + 0.5)
				if f and dans_bande(f) then c[#c + 1] = f end
			end
			if #c > 0 then com[i].canaux, com[i].act = c, c[1] end
		end
	end
end

-- ---------------------------------------------------------------- choix et panneaux audio
local page, emis, ecoute = {G = 1, D = 2}, {G = 1, D = 4}, {G = {}, D = {}}
for _, c in ipairs(COTES) do for _, n in ipairs(ECOUTES) do ecoute[c][n] = n == "VHF1" or n == "VHF2" or n == "UHF" or n == "INTERPHONE" end end
local haut_parleur, masque, tenu = {G = false, D = false}, {G = false, D = false}, {}
local function choisir_emission(c, k) emis[c] = k end
local function entend(c, i) -- la radio où l'on émet s'entend toujours
	return EMIS_COM[emis[c]] == i or (i == 1 and ecoute[c].VHF1) or (i == 2 and (ecoute[c].VHF2 or ecoute[c].UHF)) or false
end
local function panneaux()
	for _, c in ipairs(COTES) do
		publier("RADIO_"..c.."_PAGE", page[c]) publier("EMIS_"..c, emis[c]) publier("EMIS_"..c.."_COM", EMIS_COM[emis[c]])
		for _, n in ipairs(ECOUTES) do publier("ECOUTE_"..c.."_"..n, ecoute[c][n] and 1 or 0) end
		publier("ECOUTE_"..c.."_COM1", entend(c, 1) and 1 or 0) publier("ECOUTE_"..c.."_COM2", entend(c, 2) and 1 or 0)
		publier("HP_"..c, (haut_parleur[c] or lire("LAT_"..c.."_HAUT_PARLEUR") > 0.5) and 1 or 0)
		publier("MASQUE_"..c, (masque[c] or lire("LAT_"..c.."_MICRO_MASQUE") > 0.5) and 1 or 0)
	end
	for i = 1, 2 do publier("RADIO"..i.."_EMISSION", (EMIS_COM[emis.G] == i or EMIS_COM[emis.D] == i) and 1 or 0) end
end

local function molette(c, n)
	local p = page[c]
	local k = (p - 1) % 2 + 1
	if p == 6 then return xpdr.tourner(n, atc[1]) end
	if p <= 2 then
		local r = com[k]
		if r.canal > 0 then r.canal = (r.canal - 1 + (n > 0 and 1 or -1)) % #r.canaux + 1 r.att = r.canaux[r.canal]
		else r.att = pas_com(r.att, n) end
	elseif p <= 4 then nav[k].att = 108000 + ((nav[k].att - 108000) / 50 + (math.abs(n) > 1 and (n > 0 and 20 or -20) or n)) % 200 * 50
	else atc[k].att = (atc[k].att + (math.abs(n) > 1 and (n > 0 and 64 or -64) or n)) % 4096 end
end
local function echanger(c)
	local p = page[c]
	local k = (p - 1) % 2 + 1
	if p == 6 then return xpdr.valider(atc[1]) end
	local r = (p <= 2 and com or p <= 4 and nav or atc)[k]
	if p == 3 or p == 4 then
		if r.manuel then r.act, r.att = r.att, r.act else r.manuel, r.act = true, r.att end
	else r.act, r.att = r.att, r.act end
	if p <= 2 then secours = nil end
end
local function appui_long(c)
	local p = page[c]
	local k = (p - 1) % 2 + 1
	if p <= 2 then
		com[k].canal = com[k].canal > 0 and 0 or 1
		if com[k].canal > 0 then com[k].att = com[k].canaux[1] end
	elseif p <= 4 then nav[k].manuel = false
	else ident = 18 end -- secondes
end

-- ---------------------------------------------------------------- appels cabine et mission
local appel = {CABINE = 0, MISSION = 0} -- secondes de voyant restantes
local appel_op, du_poste = {}, false -- du_poste : l'appel vers la mission est parti de l'avant
local function sonner() P.APPEL_COMPTE:set(P.APPEL_COMPTE:get() + 1) end
local function appeler(qui)
	if appel[qui] > 0 then appel[qui] = 0 else appel[qui] = 20 sonner() end
end

function sur_commande(nom, v)
	local c, suite = nom:match("^RADIO_([GD])_(%w+)")
	local a, rang = nom:match("^AUDIO_([GD])_(%d%d)$")
	if c and suite == "FREQ" then
		if not nom:find("APPUI") then molette(c, v)
		elseif v > 0.5 then tenu[c] = 0
		elseif tenu[c] then tenu[c] = nil echanger(c) end
	elseif c and PAGES[suite] and v > 0.5 then
		if page[c] ~= PAGES[suite] then page[c] = PAGES[suite]
		elseif page[c] <= 2 then choisir_emission(c, page[c] == 1 and 1 or 4)
		elseif page[c] == 6 then xpdr.suivant() end
	elseif a and v > 0.5 then
		rang = tonumber(rang)
		if rang <= 12 then ecoute[a][ECOUTES[rang]] = not ecoute[a][ECOUTES[rang]]
		elseif rang == 13 then haut_parleur[a] = not haut_parleur[a]
		elseif rang == 14 then masque[a] = not masque[a]
		else choisir_emission(a, rang - 14) end
	elseif nom:find("^RADIO_IDENT_") then if v > 0.5 then ident = 18 end -- bandeau, touche IDENT
	elseif nom:find("^RADIO_CROISE_") then -- touche 1/2 : l'autre poste du même genre
		if v > 0.5 then local d = nom:sub(-1) page[d] = page[d] % 2 == 1 and page[d] + 1 or page[d] - 1 end
	elseif c and suite == "PAGE" then if v > 0.5 then page[c] = page[c] % 6 + 1 end
	elseif nom == "RADIO_SECOURS" then
		if v > 0.5 then secours = {com[1].act, com[2].act} com[1].act, com[2].act = 121500, 243000
		elseif secours then com[1].act, com[2].act, secours = secours[1], secours[2], nil end
	elseif nom == "APPEL_CABINE" and v > 0.5 then appeler("CABINE")
	elseif nom == "APPEL_MISSION" and v > 0.5 then appeler("MISSION") du_poste = true
	elseif nom == "ACARS" and v > 0.5 then P.PAGE_BAS:set(({[14] = 27, [27] = 0})[P.PAGE_BAS:get()] or 14) end -- pages COM / NAV puis XPDR / IFF de l'écran du bas
	montrer() panneaux()
end

-- ---------------------------------------------------------------- les radios du jeu. Tout appel est protégé : une erreur est écrite une fois dans dcs.log.
local jeu, signale = {{}, {}}, {}
local function essayer(titre, f)
	local ok, r = pcall(f)
	if not ok and not signale[titre] then signale[titre] = true dire(titre.." refusé, "..tostring(r)) end
	if ok then return r end
end
local function cote_joueur() return get_player_crew_index and get_player_crew_index() == 1 and "D" or "G" end
local function appareil(i) return GetDevice(devices[RADIOS[i].appareil]) end
local function allumer(i, oui)
	local j = jeu[i]
	local function est_allumee() local r = appareil(i):is_on() return r == true or r == 1 end
	if j.marche ~= oui then j.marche, j.essais = oui, 0 end
	if j.essais >= 40 then return end -- deux secondes : le courant du jeu arrive un peu après le nôtre
	essayer("marche "..RADIOS[i].nom, function()
		if est_allumee() == oui then dire(RADIOS[i].nom..(oui and " allumée" or " éteinte")) j.essais = 40 return end
		j.essais = j.essais + 1
		-- le jeu ne dit pas s'il attend vrai/faux ou 1/0 : le premier essai se fait avec l'un, le suivant avec l'autre
		if j.essais % 2 == 1 then appareil(i):set_on_off(oui) else appareil(i):set_on_off(oui and 1 or 0) end
		if j.essais == 40 then dire(RADIOS[i].nom.." : marche/arrêt sans effet") end
	end)
end
-- Casque (CDE_CASQUE_*, un par place) : posé, ce joueur n'entend ni les radios ni l'interphone, et ne parle pas. Le haut-parleur de cabine et les alarmes restent.
local CASQUES, rappel = {[0] = "G", "D", "OP1", "OP2", "OP3", "OP4", "OP5"}, {place = nil, t = 0}
local function casque()
	local n = CASQUES[get_player_crew_index and get_player_crew_index() or 0]
	return not n or P["CDE_CASQUE_"..n]:get() > 0.5
end
local function rappeler(dt, appuie) -- une fois en s'asseyant, puis quand on cherche à parler sans casque
	local p = get_player_crew_index and get_player_crew_index() or 0
	if p ~= rappel.place then rappel.place, rappel.attente = p, 4 end
	rappel.t = rappel.t - dt
	if rappel.attente then rappel.attente = rappel.attente - dt end
	if casque() then if rappel.attente and rappel.attente <= 0 then rappel.attente = nil end return end
	if rappel.attente and rappel.attente <= 0 or appuie and rappel.t <= 0 then rappel.attente, rappel.t = nil, 10 print_message_to_user("Casque posé : clique dessus pour entendre la radio et parler.", 8) end
end
-- Le menu radio du jeu peut régler la radio tout seul (communications simplifiées) : on reprend alors sa fréquence.
local function relire(i)
	local j = jeu[i]
	local f = essayer("lecture "..RADIOS[i].nom, function() return tonumber(appareil(i):get_frequency()) end)
	if not f then return end
	f = math.floor(f / 1000 + 0.5)
	if j.lu ~= f then j.lu, j.stable = f, 0 return end
	j.stable = j.stable + 1
	if f == j.donne then j.confirme = true end
	if j.stable == 4 and not j.confirme and f ~= j.donne and not signale[i] then signale[i] = true dire(RADIOS[i].nom.." : fréquence demandée "..j.donne.." kHz, lue "..f) end
	if j.stable == 4 and j.confirme and f ~= j.donne and f ~= com[i].act and dans_bande(f) then
		com[i].att, com[i].act, j.donne, com[i].canal, secours = com[i].act, f, f, 0, nil
		montrer()
	end
end
local function radios_du_jeu(invite)
	if not RADIOS_DU_JEU then return end
	local c = cote_joueur()
	for i = 1, 2 do
		local j, marche = jeu[i], P["RADIO"..i.."_MARCHE"]:get() > 0.5
		allumer(i, marche)
		if not invite and j.donne then relire(i) end
		local f = math.floor(P["RADIO"..i.."_ACTIVE"]:get() * 1000 + 0.5)
		if f ~= j.donne and dans_bande(f) then
			j.donne, j.stable, j.lu, j.confirme = f, 0, nil, false
			essayer("fréquence "..RADIOS[i].nom, function() appareil(i):set_frequency(f * 1000) end)
		end
		local vol = P["ECOUTE_"..c.."_COM"..i]:get() > 0.5 and P["RADIO"..i.."_VOLUME"]:get() or 0
		if not casque() then vol = 0 end
		if not j.volume or math.abs(vol - j.volume) > 0.004 then
			j.volume = vol
			essayer("volume "..RADIOS[i].nom, function() appareil(i):set_volume(vol) end)
		end
	end
	local k = P["EMIS_"..c.."_COM"]:get()
	if k > 0 and k ~= jeu.communicateur then
		jeu.communicateur = k
		essayer("interphone", function() GetDevice(devices["INTERCOM"]):set_communicator(devices[RADIOS[k].appareil]) end)
	end
end

-- Alternat : ordres du jeu pour la voix entre joueurs (radio 1, radio 2) et pour le menu radio
local PAROLE, MENU_RADIO, BREF = {1731, 1732}, 179, 0.35
local parole = nil -- {radio, durée}
local function alternat(dt)
	local c = cote_joueur()
	local arriere, demande = get_player_crew_index and get_player_crew_index() >= 2, P.MB_PARLER:get()
	local oui = P["CDE_VOLANT_"..c.."_ALTERNAT"]:get() > 0.5 and not (arriere and P["MB_EQUIPAGE"]:get() > 0.5) -- à l'arrière, le volant est celui d'un autre
	if P["MB_EQUIPAGE"]:get() < 0.5 then oui = oui or P["CDE_VOLANT_"..(c == "G" and "D" or "G").."_ALTERNAT"]:get() > 0.5 end -- seul à bord : les deux volants parlent
	rappeler(dt, oui and not jeu.appuye or demande > 0 and jeu.demande == 0)
	jeu.demande = demande
	oui = oui and casque()
	local k = P["EMIS_"..c.."_COM"]:get()
	if parole then
		parole.duree = parole.duree + dt
		if not oui or P["RADIO"..parole.k.."_MARCHE"]:get() < 0.5 then
			essayer("fin de parole", function() dispatch_action(nil, PAROLE[parole.k], 0) end)
			if not oui and parole.duree < BREF then essayer("menu radio", function() dispatch_action(nil, MENU_RADIO, 1) end) end
			parole = nil
		end
	elseif oui and not jeu.appuye and k > 0 and P["RADIO"..k.."_MARCHE"]:get() > 0.5 then
		parole = {k = k, duree = 0}
		essayer("parole", function() dispatch_action(nil, PAROLE[k], 1) end)
	end
	jeu.appuye = oui
	return parole and parole.k or 0
end

-- Pour SRS (mod/SRS/autoload.lua), propre à chaque joueur : radio où il parle (0 interphone, 1 COM 1, 2 COM 2, -1 aucune), alternat, volumes.
-- Devant : panneau audio et alternat du volant. Derrière : console du poste. Partout : touches « parler » de DCS (MB_PARLER 1 interphone, 2 radio ; Systems/touches.lua) ou celles de SRS.
-- Interphone, MB_SRS_RESEAU, à qui il parle : 0 tout l'avion, 1 poste de pilotage, 2 cabine arrière, -1 coupé. Chacun entend toujours ce qui est dit à tout l'avion et à sa cabine (MB_SRS_CABINE) ;
--   un opérateur sur « poste de pilotage » entend aussi les pilotes. Casque posé (MB_SRS_CASQUE 0) : SRS n'a plus aucune radio, même sa propre touche ne parle pas.
local function pour_srs(parle)
	local place = get_player_crew_index and get_player_crew_index() or 0
	local choix, ptt, v0, v, reseau, cabine, demande = 0, 0, 1, {0, 0}, 0, 1, P.MB_PARLER:get()
	if place >= 2 and place <= 6 then
		local O, C = "OPS"..(place - 1).."_", "CDE_OP"..(place - 1).."_"
		v0, cabine = P[C.."AUD_INT1"]:get() > 0.5 and P[C.."INT_VOL"]:get() or 0, 2
		for k, q in ipairs({2, 1, 0, -1}) do if P[C.."INT_L"..k]:get() > 0.5 then reseau = q end end
		if P["ALIM_OP"..(place - 1)]:get() > 0.5 and P[C.."AUD_VEILLE"]:get() < 0.5 then
			for i, n in ipairs({"VHF1", "UHF1"}) do v[i] = P[C.."AUD_"..n]:get() > 0.5 and P[C.."RAD_VOL"]:get() * P[C.."AUD_VOL"]:get() or 0 end
			if P[C.."AUD_EMISSION"]:get() > 0.5 then choix = ({[1] = 1, [4] = 2})[P[O.."EMIS"]:get()] or -1 end
		end
		if demande == 2 then
			choix = ({[1] = 1, [4] = 2})[P[O.."EMIS"]:get()] or -1
			if choix > 0 then ptt = 1 elseif jeu.demande_radio ~= 2 and casque() then print_message_to_user("Choisis VHF 1 ou UHF 1 pour émettre : les autres radios n'existent pas dans DCS.", 8) end
		end
		jeu.demande_radio = demande
	else
		local c = cote_joueur()
		local e = P["EMIS_"..c]:get()
		for i = 1, 2 do v[i] = P["ECOUTE_"..c.."_COM"..i]:get() > 0.5 and P["RADIO"..i.."_VOLUME"]:get() or 0 end
		v0, reseau = P["ECOUTE_"..c.."_INTERPHONE"]:get() > 0.5 and 1 or 0, P["CDE_LAT_"..c.."_INTERCOM"]:get() > 0.5 and 1 or 0
		if e ~= 7 then choix = P["EMIS_"..c.."_COM"]:get() if choix < 1 then choix = -1 end end -- 7 : cabine
		ptt = (parle > 0 or e == 7 and jeu.appuye) and 1 or 0
	end
	if demande == 1 then choix, ptt = 0, 1 end
	if reseau < 0 then v0 = 0 if choix == 0 then choix, ptt = -1, 0 end end
	if not casque() then choix, ptt, v0, v = -1, 0, 0, {0, 0} end
	publier("MB_SRS_RESEAU", reseau) publier("MB_SRS_CABINE", cabine) publier("MB_SRS_CASQUE", casque() and 1 or 0)
	publier("MB_REGARD_PARLE", ptt) -- sa bouche bouge pour les autres (Systems/reseau.lua, corps.lua)
	publier("MB_SRS_CHOIX", choix) publier("MB_SRS_PTT", ptt) publier("MB_SRS_V0", v0) publier("MB_SRS_V1", v[1]) publier("MB_SRS_V2", v[2])
	publier("MB_SRS_PRET", 1)
end

function sur_temps(dt)
	for _, c in ipairs(COTES) do if tenu[c] then
		tenu[c] = tenu[c] + dt
		if tenu[c] > 0.6 then tenu[c] = nil appui_long(c) montrer() end
	end end
	for i, r in ipairs(RADIOS) do
		publier("RADIO"..i.."_MARCHE", P[r.barre]:get() > 0.5 and 1 or 0)
		publier("RADIO"..i.."_VOLUME", lire("RADIO_"..COTES[i].."_VOL")) -- molette de gauche : COM 1, de droite : COM 2
	end
	local voulue = P.NAV1_DEMANDE:get() -- ILS choisi au FMS (MHz) ; -1 : rend le réglage automatique
	if voulue ~= 0 then
		if voulue > 0 then if nav[1].manuel then nav[1].att = nav[1].act end nav[1].act = math.floor(voulue * 1000 + 0.5) end
		nav[1].manuel = voulue > 0
		P.NAV1_DEMANDE:set(0) montrer()
	end
	local mode = math.floor(lire("TCAS") * 10 + 0.5)
	local sous_tension = P.ALIM_BARRE_SEC:get() > 0.5
	ident = math.max(0, ident - dt)
	if xpdr.ordres() then ident = 18 end
	xpdr.maj(dt, sous_tension, mode, ident > 0, atc[1])
	publier("ATC_CHOIX", 1) publier("ATC_CODE", P.XPDR_URG:get() > 0.5 and 7700 or octal(atc[1].act)) publier("ATC_MODE", sous_tension and mode or 0) publier("ATC_IDENT", P.XPDR_ETAT:get() == 2 and 1 or 0)
	publier("VOLUME_SATCOM", sous_tension and lire("SATCOM_VOL") or 0) publier("VOLUME_CABINE", sous_tension and lire("CABINE_VOL") or 0)
	-- un opérateur appelle : même voyant et même carillon que l'appel vers la mission
	for i = 1, 5 do
		local oui = P["APPEL_OP"..i]:get() > 0.5
		if oui and appel_op[i] == false then appel.MISSION, du_poste = 20, false sonner() end
		appel_op[i] = oui
	end
	for q, t in pairs(appel) do
		appel[q] = math.max(0, t - dt)
		voyant("APPEL_"..q, appel[q] > 0 and appel[q] % 1 > 0.35) -- clignote
	end
	publier("APPEL_POSTE", appel.MISSION > 0 and du_poste and 1 or 0) -- écrit sur les consoles des opérateurs
	panneaux()
end

dofile(LockOn_Options.script_path.."Systems/commun.lua")
montrer()

-- Aux places invitées sur_temps ne tourne pas, mais chaque joueur a ses propres radios : elles suivent les valeurs partagées.
local depart_commun, maj_commun = post_initialize, update
local carillon, entendu, alerte_vue
function post_initialize()
	lire_mission()
	depart_commun()
	montrer() panneaux()
	essayer("carillon d'appel", function() carillon = create_sound_host("COCKPIT", "2D", 0, 0, 0):create_sound("GlobalEye_FR/carillon_ambre") end)
end
function update()
	maj_commun()
	local invite = P.INVITE:get() > 0.5
	local k = alternat(0.05)
	if not invite then for i = 1, 2 do
		publier("RADIO"..i.."_PAROLE", k == i and 1 or 0)
		local f = P["ORD_FREQ"..i]:get() -- fréquence tapée à un poste arrière (Systems/ecran_clic.lua) : l'ancienne passe en attente
		if f > 0 then P["ORD_FREQ"..i]:set(0) if dans_bande(f) and f ~= com[i].act then com[i].att, com[i].act, com[i].canal, secours = com[i].act, f, 0, nil montrer() end end
	end end
	radios_du_jeu(invite)
	pour_srs(k)
	-- mode 4 pas prêt : un carillon, à toutes les places
	local a = P.XPDR_ALERTE:get()
	if alerte_vue and a == 1 and alerte_vue ~= 1 and carillon then essayer("carillon", function() carillon:play_once() end) end
	alerte_vue = a
	local n = P.APPEL_COMPTE:get()
	if entendu and n > entendu and carillon and P.ALIM_BARRE_SEC:get() > 0.5 and P.VOLUME_CABINE:get() > 0.02 then essayer("volume du carillon", function() carillon:update(nil, P.VOLUME_CABINE:get(), nil) end) essayer("carillon", function() carillon:play_once() end) end
	entendu = n
end
