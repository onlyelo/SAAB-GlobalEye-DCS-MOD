-- Système RESEAU : partage du poste entre les joueurs d'un même avion (reglages_reseau.lua).
-- La place 1 calcule tout et envoie l'état du poste ; les autres places l'affichent et envoient leurs gestes.
-- Voie « jeu » : GlobalEyePasserelle.lua (Saved Games\DCS\Scripts\Hooks, source outils/passerelle/GlobalEyePartage.lua) dit qui est à bord et porte les messages par DCS. Voie « direct » : UDP vers l'adresse du pilote.
-- Messages en texte : GE3|version|code|genre|contenu.
--   B (équipier) : place|session|dernier message reçu|1 si le poste est complet. G : session|numéro du premier geste|commande=valeur;...
--   T (équipier) : tête du joueur, lacet|tangage|côté|avant (-1 à 1).
--   E (pilote) : session|numéro|rang=valeur;valeur suivante;... K : session|dernier geste fait. V : « nous n'avons pas la même version ou le même code ».
--   W (pilote, au copilote seulement) : session|numéro|valeurs de vol, dix fois par seconde (Systems/vol_partage.lua).
--   M (copilote) : numéro|tangage|roulis|lacet|gaz, tant qu'il a les commandes. D (copilote) : numéro, il demande les commandes ou accepte de les rendre.
-- Tant qu'un équipier n'a pas tout reçu, son poste calcule seul, comme sans partage. Rien de reçu n'est exécuté : numéros connus et valeurs vérifiées seulement.
dofile(LockOn_Options.script_path.."devices.lua")
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."commandes.lua")
dofile(LockOn_Options.script_path.."reglages_reseau.lua")
dofile(LockOn_Options.script_path.."reseau_liste.lua") -- LISTE_RESEAU : noms des valeurs partagées, même ordre partout
local dt = 0.025 -- quarante fois par seconde : l'horizon et la VTH du copilote glissent sans à-coups
make_default_activity(dt)
local N = #LISTE_RESEAU
-- débit (octets par seconde et par équipier), taille d'un message, temps entre deux relevés, octets à réunir avant d'envoyer des aiguilles, messages en route au plus
local V = RESEAU.voie == "direct" and {debit = 60000, total = 240000, taille = 1100, pas = 0.05, lot = 0, route = 200} or {debit = RESEAU.debit, total = 16000, taille = 850, pas = 0.2, lot = RESEAU.debit / 5, route = 40}
local SILENCE = 8 -- secondes sans rien recevoir : liaison perdue
local invite = get_param_handle("INVITE")
-- Qui pilote. QUI_PILOTE : 0 commandant, 1 copilote ; QUI_DEMANDE : 0 rien, 1 le copilote demande, 2 le commandant demande. Décidé à la place 1, partagé.
-- Un seul manche est écouté : celui du copilote arrive par le message M (MB_COPI_*, lu par efm/src/dcs_entrees.h) et remplace alors celui du commandant.
local qui, demande = get_param_handle("QUI_PILOTE"), get_param_handle("QUI_DEMANDE")
local COPI = {} for k, n in ipairs({"T", "R", "L", "G"}) do COPI[k] = get_param_handle("MB_COPI_"..n) end
local copi_ok, copi_t, copi_n = get_param_handle("MB_COPI_OK"), -99, 0
local AXE_JEU, axe_lua, axe_n = {[2001] = 1, [2002] = 2, [2003] = 3, [2004] = 4, [2005] = 4, [2006] = 4}, {0, 0, 0, -1}, 0 -- axes du joueur entendus par ce script ; le modèle de vol les entend aussi (MB_LOC_*)
local LOC = {} for k, n in ipairs({"T", "R", "L", "G", "N"}) do LOC[k] = get_param_handle("MB_LOC_"..n) end
local equipage = get_param_handle("MB_EQUIPAGE") -- 1 : au moins un autre joueur relié (Systems/radio.lua)
local voisin = {[0] = get_param_handle("MB_PILOTE_G"), [1] = get_param_handle("MB_PILOTE_D"), [2] = get_param_handle("MB_PILOTE_A1"), [3] = get_param_handle("MB_PILOTE_A2"), [4] = get_param_handle("MB_PILOTE_A3"), [5] = get_param_handle("MB_PILOTE_A4"), [6] = get_param_handle("MB_PILOTE_A5")} -- 1 : un autre joueur est assis à cette place (avant, ou postes arrière 1, 2 et 5), son personnage se montre
-- tête de chacun (Systems/corps.lua) : MB_REGARD_* celle du joueur de ce PC, TETE_<place>_* celle de tous, partagée ; PARLE : 1 quand il parle à la radio (Systems/radio.lua), sa bouche bouge
local REGARD, TETES, tete_vue = {}, {}, {}
for k, m in ipairs({"LACET", "TANGAGE", "COTE", "AVANT", "PARLE"}) do
	REGARD[k] = get_param_handle("MB_REGARD_"..m)
	for p, n in pairs({[0] = "G", "D", "A1", "A2", "A3", "A4", "A5"}) do TETES[p] = TETES[p] or {} TETES[p][k] = get_param_handle("TETE_"..n.."_"..m) end
end
local function poser_tete(p, a, b, c, d, e) if TETES[p] then for k, v in ipairs({a or 0, b or 0, c or 0, d or 0, e or 0}) do TETES[p][k]:set(math.max(-1, math.min(1, tonumber(v) or 0))) end end end
local prise, role, temps, siege_depart = nil, nil, 0, 0
local poignee, est_commande, gestes, numero_t, par_nom = {}, {}, {}, {}, {}
for id, c in pairs(COMMANDES) do gestes[id] = c if not par_nom[c.nom] then par_nom[c.nom] = id end end
for nom, id in pairs(device_commands) do if nom:find("^T_") and nom ~= "T_PLACE" and nom ~= "T_DEMANDE_COMMANDES" then numero_t[id] = nom end end
for i, nom in ipairs(LISTE_RESEAU) do poignee[i] = get_param_handle(nom) local c = nom:match("^CDE_(.+)") est_commande[i] = c and par_nom[c] or nil end
-- ordres de pilotage : seul celui qui a les commandes les donne. Ceux du copilote vont droit au modèle de vol (T_x -> ENT_x) ; ceux du commandant sont filtrés dans Systems/touches.lua.
local PILOTAGE = {T_ROULIS = true, T_TANGAGE = true, T_LACET = true, T_GAZ = true, T_GAZ_G = true, T_GAZ_D = true, T_TRIM_ROULIS = true, T_TRIM_TANGAGE = true, T_TRIM_LACET = true}
local CRANS = {T_GAZ_CRAN = {"G", "D"}, T_GAZ_CRAN_G = {"G"}, T_GAZ_CRAN_D = {"D"}}
local AXES = {T_ROULIS = true, T_TANGAGE = true, T_LACET = true, T_GAZ = true, T_GAZ_G = true, T_GAZ_D = true} -- seule la dernière position compte

-- ce qui bouge sous les yeux des équipiers part à chaque envoi, avant les aiguilles : visée de la caméra, têtes, manche
local PRESSES = {}
for i, nom in ipairs(LISTE_RESEAU) do if nom:find("^TETE_") or nom:find("^TUR_B") or nom:find("^MANCHE_") or nom == "TUR_CAP" or nom == "TUR_SITE_FIN" or nom == "TUR_CHAMP" then PRESSES[#PRESSES + 1] = i end end

-- version : empreinte des deux listes, elle change dès qu'une valeur ou un bouton change ; premier nombre : à augmenter quand le sens d'une valeur change
local version = 10
do
	local l = {}
	for id, c in pairs(COMMANDES) do l[#l + 1] = id..c.nom end
	for id, nom in pairs(numero_t) do l[#l + 1] = id..nom end
	table.sort(l)
	for _, t in ipairs({table.concat(LISTE_RESEAU, ","), table.concat(l, ",")}) do for k = 1, #t do version = (version * 31 + t:byte(k)) % 2147483647 end end
end
local CODE = tostring(RESEAU.code):gsub("[^%w_%-]", ""):sub(1, 24)
local TETE = string.format("GE3|%08x|%s|", version, CODE)

local function dire(t) if log and log.write then log.write("GLOBALEYE", log.INFO, "partage : "..t) end end
local dit = nil
local function annoncer(t) if dit ~= t then dit = t dire(t) print_message_to_user("Partage du poste : "..t, 8) end end -- jamais deux fois de suite le même
local function ecrire(v)
	if type(v) == "string" then return "~"..v:gsub("[;|\r\n]", " "):sub(1, 40) end
	return v == 0 and "0" or string.format("%.7g", v)
end
local function ecrire_court(v) -- aiguilles : cinq chiffres suffisent, le renvoi régulier donne la valeur exacte
	if type(v) == "string" or v == 0 then return ecrire(v) end
	return string.format(math.abs(v) >= 1e4 and "%.0f" or "%.5g", v)
end
local function lire_valeur(t)
	if t:sub(1, 1) == "~" then -- texte vide ou tout en chiffres : le jeu en ferait un nombre, et l'écran qui l'attend en texte planterait (copilote, 29/12/2026)
		local s = t:sub(2, 41)
		return s == "" and " " or tonumber(s) and s.."'" or s
	end
	local n = tonumber(t)
	if n and n == n and math.abs(n) < 1e9 then return n end
end
-- genre et contenu ; ou nil, et ce qui ne va pas
local function lire_tete(m)
	if #m > 2000 then return end
	if m:sub(1, #TETE) == TETE then return m:sub(#TETE + 1, #TETE + 1), m:sub(#TETE + 3) end
	local v = m:match("^GE3|(%x+)|[%w_%-]*|%u|")
	if v then return nil, v == TETE:sub(5, 12) and "code d'équipage différent" or "version du mod différente" end
end

-- ---------------------------------------------------------------- voies : envoyer(à qui, message), recevoir() -> de qui, message
local bord, voie, voie_vue = {}, nil, nil -- équipage donné par le jeu : joueur -> place ; état de la voie ; dernière nouvelle du fichier Hooks
local envoyer, recevoir
local function ouvrir()
	local s, raison = dofile(LockOn_Options.script_path.."Systems/brique_reseau.lua")
	if not s then return nil, raison end
	local u, r, e = s.udp()
	u:settimeout(0)
	if RESEAU.voie ~= "direct" then
		r, e = u:setpeername("127.0.0.1", RESEAU.port_jeu)
		envoyer = function(a, m) u:send("GEL3|M|"..a.."|"..m) end
		recevoir = function()
			local m = u:receive()
			if not m then return end
			local de, t = m:match("^GEL3|M|(%d+)|(.*)$")
			if de then return de, t end
			local etat, moi, place, l = m:match("^GEL3|E|(%l+)|(%d+)|(%-?%d+)|([%d:,]*)$")
			if etat then
				voie, voie_vue, bord = etat, temps, {}
				for id, p in l:gmatch("(%d+):(%d+)") do bord[id] = tonumber(p) end
				place = tonumber(place)
				role = etat == "ok" and place >= 0 and (RESEAU.role ~= "auto" and RESEAU.role or place == 0 and "pilote" or "invite") or nil
			end
			return "", ""
		end
	elseif role == "pilote" then
		if RESEAU.ecoute ~= "127.0.0.1" and CODE == "" then u:close() return nil, "voie directe entre deux PC : mettre un code d'équipage" end
		r, e = u:setsockname(RESEAU.ecoute, RESEAU.port)
		envoyer = function(a, m) local ip, port = a:match("^(.+):(%d+)$") u:sendto(m, ip, tonumber(port)) end
		recevoir = function() local m, ip, port = u:receivefrom() if m then return ip..":"..port, m end end
	else
		-- en chiffres seulement : chercher un nom sur Internet arrêterait le jeu plusieurs secondes
		if not RESEAU.adresse_pilote:match("^%d+%.%d+%.%d+%.%d+$") then u:close() return nil, "adresse du pilote : la donner en chiffres" end
		r, e = u:setpeername(RESEAU.adresse_pilote, RESEAU.port)
		envoyer = function(_, m) u:send(m) end
		recevoir = function() local m = u:receive() if m then return "pilote", m end end
	end
	if not r then u:close() return nil, "port "..RESEAU.port.." : "..tostring(e) end
	return u, s.gettime and s.gettime() or 0
end

local VOL = dofile(LockOn_Options.script_path.."Systems/vol_partage.lua")(LISTE_RESEAU, V.taille)

-- ---------------------------------------------------------------- place 1
local clients, session, graine = {}, "0", 0
local vue, vif, sale, envoye = {}, {}, {}, {} -- dernière valeur vue, changements récents, à envoyer, dernier texte envoyé
local balai, balai_i, balai_t, du, tour, credit, numero, releve, seconde, envoi_t = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 -- balai : valeurs de l'état complet à envoyer tout de suite ; du : celles du renvoi régulier
local function stable(id) return gestes[id] and tostring(gestes[id].typ):find("^BASCULE") end -- interrupteur : refaire la même position ne sert à rien
local function appliquer(id, v, du_copilote)
	local nom = numero_t[id]
	if du_copilote and nom and (PILOTAGE[nom] or CRANS[nom]) then
		if v ~= 0 and qui:get() < 0.5 then return end
		if PILOTAGE[nom] then get_param_handle("ENT_"..nom:sub(3)):set(v)
		else for _, c in ipairs(CRANS[nom]) do local h = get_param_handle("MB_CRANS_"..c) h:set(h:get() + v) end end
		return
	end
	if stable(id) and math.abs((tonumber(get_param_handle("CDE_"..gestes[id].nom):get()) or 0) - v) < 0.001 then return end
	if gestes[id] then GetDevice(devices[gestes[id].systeme]):performClickableAction(id, v, true)
	elseif numero_t[id] then GetDevice(devices["TOUCHES"]):SetCommand(id, v) end
end
local function oublier(a) -- parti : ce qu'il tenait encore est relâché
	for id in pairs(clients[a].tenus) do appliquer(id, 0, clients[a].place == 1) end
	poser_tete(clients[a].place)
	clients[a] = nil
	annoncer("un équipier n'est plus relié") dit = nil
end
local function rappel(id) -- commande qui revient seule à zéro quand on la lâche ; un POUSSOIR reste enfoncé (batteries, générateurs, radar…) : il ne se relâche pas au départ de l'équipier
	if gestes[id] then return gestes[id].typ == "BOUTON" end
	return not numero_t[id]:find("^T_GAZ")
end
-- passage des commandes : celui qui ne les a pas demande, l'autre accepte (clic au centre du volant). Sans réponse, la demande tombe ; celle du commandant, elle, aboutit.
local ATTENTE, demande_t = 12, 0
local function copilote() for _, c in pairs(clients) do if c.place == 1 then return true end end return false end
local function demander(p) -- p : 0 commandant, 1 copilote
	local q = qui:get() > 0.5 and 1 or 0
	if not copilote() then qui:set(0) demande:set(0) if p == 0 then print_message_to_user("Pas de copilote à bord : tu as les commandes", 6) end return end
	if p == q then
		if demande:get() == p + 1 then if temps - demande_t > 0.8 then qui:set(1 - p) demande:set(0) end -- plus tôt, ce n'est pas une réponse : c'est le clic du demandeur, renvoyé par le jeu
		elseif p == 0 then print_message_to_user("Tu as déjà les commandes", 6) end
	elseif demande:get() ~= 2 - p then demande:set(2 - p) demande_t = temps end
end
local function surveiller_commandes()
	if not copilote() then if qui:get() ~= 0 or demande:get() ~= 0 then qui:set(0) demande:set(0) end
	elseif demande:get() > 0 and temps - demande_t > ATTENTE then
		if demande:get() == 2 then qui:set(0) end
		demande:set(0)
	end
	copi_ok:set(qui:get() > 0.5 and temps - copi_t < 1 and 1 or 0)
end
local function ecouter_equipier(a, genre, reste)
	if genre == "B" then
		local place, s, recu, complet = reste:match("^(%d)|(%w+)|(%d+)|([01])$")
		if not place then return end
		local c, nb = clients[a], 0
		for _ in pairs(clients) do nb = nb + 1 end
		if not c then
			if nb >= 6 then return end
			if nb == 0 then for i = 1, N do vue[i], vif[i], sale[i] = poignee[i]:get(), 0, nil end end -- l'état complet part de toute façon
			c = {geste = 0, tenus = {}, recu = numero, sonde = 0} clients[a] = c balai = N
			annoncer("équipier relié, place "..(tonumber(place) + 1)) dit = nil
		end
		if c.place and c.place ~= tonumber(place) then poser_tete(c.place) end -- siège quitté : sa tête revient droite
		c.vu, c.place = temps, tonumber(place)
		if s == session then
			c.recu = math.max(c.recu, math.min(numero, tonumber(recu)))
			if complet == "0" and balai == 0 and temps - balai_t > 2 or c.trou and numero - c.recu < V.route then balai, c.trou = N, nil end
		end
	elseif genre == "T" and clients[a] and (clients[a].place or 0) > 0 then
		local l, t, x, y, q = reste:match("^(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|([01])$")
		if q then poser_tete(clients[a].place, l, t, x, y, q) end
	elseif genre == "M" and clients[a] and clients[a].place == 1 then -- manche du copilote
		local n, x, y, z, g = reste:match("^(%d+)|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)|(%-?[%d%.]+)$")
		n = tonumber(n)
		if n and (n > copi_n or temps - copi_t > 3) then
			copi_n, copi_t = n, temps
			for k, v in ipairs({x, y, z, g}) do COPI[k]:set(math.max(-1, math.min(1, tonumber(v) or 0))) end
		end
	elseif genre == "D" and clients[a] and clients[a].place == 1 then
		local n = tonumber(reste:match("^(%d+)$"))
		if n and n ~= clients[a].demande then clients[a].demande = n demander(1) end
	elseif genre == "G" and clients[a] then
		local c = clients[a]
		local s, n, l = reste:match("^(%w+)|(%d+)|(.*)$")
		if s ~= session then return end
		n = tonumber(n)
		for id, v in l:gmatch("(%d+)=([^;]+)") do
			id, v = tonumber(id), lire_valeur(v)
			if n > c.geste then -- déjà fait : on n'y revient pas
				c.geste = n
				if type(v) == "number" and (gestes[id] or numero_t[id] and (c.place == 1 or RESEAU.role ~= "auto")) then
					v = math.max(-1, math.min(1, v))
					c.tenus[id] = v ~= 0 and rappel(id) or nil
					appliquer(id, v, c.place == 1 and RESEAU.role == "auto")
				end
			end
			n = n + 1
		end
		envoyer(a, TETE.."K|"..session.."|"..c.geste)
	end
end
-- D'abord ce qui bouge rarement (boutons, modes, textes), puis un morceau de l'état complet, puis les aiguilles à tour de rôle.
local function composer(presse, arriere)
	local passe = arriere and VOL.ecran or VOL.rang -- parties à part vers le copilote ; les opérateurs n'ont pas ces écrans sous les yeux
	local lot, taille, avant = {}, 0, -1
	local function mettre(i, forcer, court)
		local v = (court and ecrire_court or ecrire)(vue[i])
		if not forcer and v == envoye[i] then sale[i] = nil return true end
		local x = i == avant + 1 and v or i.."="..v
		if taille + #x + 1 > V.taille then return false end
		lot[#lot + 1], taille, avant = x, taille + #x + 1, i
		sale[i], envoye[i] = nil, v
		return true
	end
	for i = 1, N do if sale[i] and vif[i] < 4 and not mettre(i) then return lot, taille end end
	for _, i in ipairs(PRESSES) do if sale[i] and not mettre(i, false, true) then return lot, taille end end
	if #lot == 0 and not presse then return lot, 0 end
	while presse and (balai > 0 or du >= 1) do
		if not mettre(balai_i + 1, true) then return lot, taille end
		balai_i = (balai_i + 1) % N
		if balai > 0 then balai = balai - 1 balai_t = temps else du = du - 1 end
	end
	if presse then
		for _ = 1, N do
			local i = tour + 1
			if sale[i] and not passe[i] and not mettre(i, false, true) then break end
			tour = i % N
		end
	end
	return lot, taille
end
local function diffuser(lot)
	numero, envoi_t = numero + 1, temps
	local m = TETE.."E|"..session.."|"..numero.."|"..table.concat(lot, ";")
	for a, c in pairs(clients) do
		if numero - c.recu <= V.route then envoyer(a, m)
		else -- il ne suit plus : on n'insiste pas, un message par seconde ; le poste complet repart ensuite
			c.trou = true
			if temps - c.sonde > 1 then c.sonde = temps envoyer(a, m) end
		end
	end
	return #m + 60 -- avec l'emballage du transport
end
local function pilote()
	for a, c in pairs(clients) do if temps - c.vu > SILENCE then oublier(a) end end
	local nb = 0
	for _ in pairs(clients) do nb = nb + 1 end
	surveiller_commandes()
	if nb == 0 then credit = 0 return end
	local arriere, w = false, copilote() and VOL.composer(dt)
	for a, c in pairs(clients) do
		if c.place ~= 1 then arriere = true elseif w and numero - c.recu <= V.route then envoyer(a, TETE.."W|"..session.."|"..w) end
	end
	credit = math.min(V.taille * 2, credit + math.min(V.debit, V.total / nb) * dt)
	releve = releve + dt
	if releve < V.pas - 0.001 then return end
	releve = 0
	if get_player_crew_index() == 0 then poser_tete(0, REGARD[1]:get(), REGARD[2]:get(), REGARD[3]:get(), REGARD[4]:get(), REGARD[5]:get()) end
	for i = 1, N do local v = poignee[i]:get() if v ~= vue[i] then vue[i] = v vif[i] = vif[i] + 1 sale[i] = true end end
	if temps - seconde >= 1 then seconde = temps for i = 1, N do vif[i] = vif[i] * 0.6 end end
	du = math.min(N, du + N * V.pas / math.max(2, RESEAU.renvoi))
	for _ = 1, 8 do
		if credit <= 0 then break end
		local lot = composer(credit >= V.lot, arriere)
		if #lot == 0 then break end
		credit = credit - diffuser(lot)
	end
	if temps - envoi_t > 2 then diffuser({}) end -- signe de vie
end

-- ---------------------------------------------------------------- autres places
local maitre, sa_session, recus, rangs, nb_recus, entier, vu, dernier_recu = nil, "0", {}, {}, 0, false, -99, 0
local attendu, file, premier, parti_n, file_t = {}, {}, 1, 0, 0 -- gestes pas encore confirmés ; numéro du premier ; dernier numéro envoyé
local bonjour, essais, raison, depuis = 0, 0, nil, 0
local voulu = {} -- dernière position demandée ici pour un interrupteur, et quand
local demande_n, demande_reste, demande_att = math.random(1, 9999), 0, 0 -- demande des commandes : envoyée trois fois, comptée une fois
local manche_m, manche_t, manche_n = nil, 0, 0
local vol_dit = 0
local function envoyer_manche() -- vingt fois par seconde au plus, tant que le copilote a les commandes
	manche_t = manche_t + dt
	if qui:get() < 0.5 or get_player_crew_index() ~= 1 then manche_m = nil return end
	local v = axe_lua
	if axe_n == 0 then if (tonumber(LOC[5]:get()) or 0) == 0 then return end v = {LOC[1]:get(), LOC[2]:get(), LOC[3]:get(), LOC[4]:get()} end -- rien entendu : on ne prétend pas tenir le manche
	local m = string.format("%.3f|%.3f|%.3f|%.3f", v[1], v[2], v[3], v[4])
	if m ~= manche_m or manche_t > 0.35 then manche_m, manche_t, manche_n = m, 0, manche_n + 1 envoyer(maitre, TETE.."M|"..manche_n.."|"..m) end
end
local function poser(i, v, avant)
	local id = est_commande[i]
	if id and avant ~= v and type(v) == "number" and gestes[id].typ ~= "MOLETTE_P" and math.abs((tonumber(poignee[i]:get()) or 0) - v) > 0.001 then
		attendu[id] = {v, temps} -- le bouton bouge ici aussi, sans repartir vers la place 1
		GetDevice(devices[gestes[id].systeme]):performClickableAction(id, v, true)
	end
	poignee[i]:set(v)
end
local function ecouter_pilote(a, genre, reste)
	if genre == "E" then
		local s, n, l = reste:match("^(%w+)|(%d+)|(.*)$")
		if not s or maitre and maitre ~= a and temps - vu < SILENCE then return end
		if s ~= sa_session or maitre ~= a then
			if s ~= sa_session then recus, rangs, nb_recus, entier, dernier_recu = {}, {}, 0, false, 0 end -- pilote revenu : on reprend tout
			maitre, sa_session, file, bonjour = a, s, {}, 0
		end
		vu, n = temps, tonumber(n)
		dernier_recu = math.max(dernier_recu, n)
		local i = 0
		for t in l:gmatch("[^;]+") do
			local rang, x = t:match("^(%d+)=(.*)$")
			i = rang and tonumber(rang) or i + 1
			local v = lire_valeur(x or t)
			if poignee[i] and v ~= nil and n > (rangs[i] or 0) then -- message en retard ou en double : la valeur plus récente reste
				local avant = recus[i]
				rangs[i], recus[i] = n, v
				if avant == nil then nb_recus = nb_recus + 1 end
				if entier and not VOL.tient(i) then poser(i, v, avant) end
			end
		end
		if not entier and nb_recus == N then
			entier = true invite:set(1)
			for k = 1, N do poser(k, recus[k]) end
			dire("poste reçu en entier")
		end
		if entier then raison = nil annoncer("relié au pilote") end
	elseif genre == "W" then
		local s, n, l = reste:match("^(%w+)|(%d+)|(.*)$")
		if s == sa_session and a == maitre and entier then VOL.recevoir(tonumber(n), l, lire_valeur) end
	elseif genre == "K" then
		local s, n = reste:match("^(%w+)|(%d+)$")
		if s == sa_session and a == maitre then vu = temps while #file > 0 and premier <= tonumber(n) do table.remove(file, 1) premier = premier + 1 end end
	end
end
local function equipier()
	local relie = temps - vu < SILENCE
	-- gestes : répétés jusqu'à la réponse du pilote ; trop vieux, ils sont abandonnés (un ordre ne doit pas partir dix secondes après)
	while #file > 0 and (temps - file[1].t > 2.5 or not relie) do table.remove(file, 1) premier = premier + 1 end
	if #file > 0 and (premier + #file - 1 > parti_n and temps - file_t >= V.pas - 0.001 or temps - file_t > 0.6) then
		local l = {}
		for k, g in ipairs(file) do l[k] = g.id.."="..string.format("%.4g", g.v) end
		parti_n, file_t = premier + #file - 1, temps
		envoyer(maitre, TETE.."G|"..sa_session.."|"..premier.."|"..table.concat(l, ";"))
	end
	if relie and entier then
		VOL.avancer(dt)
		if temps - vol_dit > 60 and get_player_crew_index() == 1 then vol_dit = temps dire("vol chez le copilote : "..VOL.bilan()) end
		envoyer_manche()
		demande_att = demande_att - dt
		if demande_reste > 0 and demande_att <= 0 then demande_reste, demande_att = demande_reste - 1, 0.3 envoyer(maitre, TETE.."D|"..demande_n) end
	end
	-- tête du joueur : cinq fois par seconde quand elle bouge, sinon toutes les deux secondes ; perdu en route, le suivant suffit
	tete_vue.t = (tete_vue.t or 0) + dt
	if relie and entier and TETES[get_player_crew_index()] and tete_vue.t >= V.pas - 0.001 then
		local m = string.format("%.2f|%.2f|%.2f|%.2f|%d", REGARD[1]:get(), REGARD[2]:get(), REGARD[3]:get(), REGARD[4]:get(), REGARD[5]:get() > 0.5 and 1 or 0)
		if m ~= tete_vue.m or tete_vue.t > 2 then tete_vue.m, tete_vue.t = m, 0 envoyer(maitre, TETE.."T|"..m) end
	end
	bonjour = bonjour - dt
	if bonjour <= 0 then
		essais = relie and 0 or essais + 1
		bonjour = relie and 0.5 or essais < 8 and 1 or essais < 30 and 3 or 10 -- pas de réponse : de moins en moins souvent
		local m = TETE.."B|"..math.max(0, math.min(6, get_player_crew_index())).."|"..sa_session.."|"..dernier_recu.."|"..(entier and 1 or 0)
		if RESEAU.voie == "direct" then envoyer("pilote", m)
		else for id, p in pairs(bord) do if relie and id == maitre or not relie and (p == 0 or CODE ~= "") then envoyer(id, m) end end end
	end
	if temps - math.max(vu, depuis) > (vu < 0 and 15 or SILENCE) then
		annoncer(raison or entier and "liaison perdue avec le pilote, écrans figés" or "pilote sans réponse, chaque place calcule de son côté")
	end
end
-- position d'une manette de caméra (Systems/touches.lua, axe) : son numéro d'axe ; seule la dernière position pas encore partie compte
local MANETTE = {}
for id, c in pairs(COMMANDES) do if c.nom:find("^OP%d_RAD_CANAL_APPUI$") then MANETTE[id] = true end end
local function axe_de(id, v) return MANETTE[id] and v < -0.05 and math.floor(-v / 0.1 + 1e-6) or nil end
-- gestes faits à cette place (Systems/commun.lua les envoie ici)
function SetCommand(id, v)
	if AXE_JEU[id] then -- axes du joueur de ce PC
		local k = AXE_JEU[id]
		axe_lua[k], axe_n = k == 4 and math.max(0, math.min(1, 0.5 * (1 - v) / 0.98)) or v, axe_n + 1
		return
	end
	if id == device_commands["T_DEMANDE_COMMANDES"] then
		if role == "pilote" then demander(0)
		elseif role == "invite" and entier and temps - vu < SILENCE then
			if qui:get() > 0.5 and demande:get() == 0 then print_message_to_user("Tu as déjà les commandes", 6)
			else demande_n, demande_reste, demande_att = demande_n + 1, 3, 0 end
		elseif role == "invite" then dispatch_action(nil, 1672) print_message_to_user("Poste pas encore relié : demande envoyée par le jeu", 6) -- comme avant
		else print_message_to_user("Seul à bord : tu as les commandes", 6) end
		return
	end
	if role ~= "invite" or not entier then return end
	local a = attendu[id]
	attendu[id] = nil
	if a and temps - a[2] < 1 and math.abs(a[1] - v) < 0.001 then return end
	if stable(id) then -- interrupteur déjà dans cette position (écho d'un geste fait ailleurs) : ne pas le renvoyer, il annulerait un geste plus récent
		local w = voulu[id]
		local actuel = w and temps - w[2] < 2 and w[1] or tonumber(get_param_handle("CDE_"..gestes[id].nom):get())
		if actuel and math.abs(actuel - v) < 0.001 then return end
		voulu[id] = {v, temps}
	end
	-- les commandes de vol ne partent que de la place du copilote
	if numero_t[id] and RESEAU.role == "auto" and get_player_crew_index() ~= 1 then return end
	if temps - vu >= SILENCE then return end
	local k = axe_de(id, v)
	if k then
		for q = #file, math.max(1, parti_n - premier + 2), -1 do
			local g = file[q]
			if not axe_de(g.id, g.v) then break end
			if g.id == id and axe_de(id, g.v) == k then g.v, g.t = v, temps return end
		end
	end
	local d = file[#file]
	if d and d.id == id and AXES[numero_t[id]] and premier + #file - 1 > parti_n then d.v, d.t = v, temps
	elseif #file < 40 then file[#file + 1] = {id = id, v = v, t = temps} end
end

local ancien, seconde_p = nil, 0
-- messages et journal du passage des commandes, sur chaque PC des deux pilotes
local qui_vu, demande_vue, bilan_t = nil, 0, 0
local function annoncer_commandes()
	local ici, q, d = get_player_crew_index(), qui:get() > 0.5 and 1 or 0, demande:get()
	local a_deux = role == "pilote" and copilote() or role == "invite" and entier
	if not a_deux then if q ~= qui_vu then qui_vu = q end demande_vue = d return end
	if ici > 1 then return end
	if qui_vu == nil then qui_vu = q end
	if d ~= demande_vue then
		demande_vue = d
		if d > 0 then print_message_to_user(d - 1 == 1 - ici and "Demande envoyée : attends la réponse" or (d == 1 and "Le copilote" or "Le commandant").." demande les commandes : clique au centre du volant pour accepter", d - 1 == 1 - ici and 5 or 12)
		elseif q == qui_vu then print_message_to_user("Demande des commandes sans réponse", 5) end
	end
	if q ~= qui_vu then
		qui_vu = q
		print_message_to_user(q == ici and "À TOI LES COMMANDES" or "À LUI LES COMMANDES", 6)
		dire("commandes : "..(q == 1 and "copilote" or "commandant"))
		-- la demande du jeu : pour le copilote, seulement si son manche n'est entendu par rien ici (elle mélange les deux manches chez le commandant)
		if q == ici and (ici == 0 or axe_n == 0 and (tonumber(LOC[5]:get()) or 0) == 0) then dispatch_action(nil, 1672) end
	end
	if q == 1 and temps - bilan_t > 20 then -- pour comprendre un essai entre deux PC : ce que chacun entend
		bilan_t = temps
		dire(string.format("manche du copilote : relayé %d, entendu ici par le script %d fois, par le modèle de vol %d fois", copi_ok:get(), axe_n, tonumber(LOC[5]:get()) or 0))
	end
end
local function changer_role() -- au départ, ou si le jeu change le joueur de place
	for a in pairs(clients) do oublier(a) end
	ancien, clients, maitre, vu, depuis, entier, essais, bonjour, file = role, {}, nil, -99, temps, false, 0, 0, {}
	recus, rangs, nb_recus, sa_session, dernier_recu = {}, {}, 0, "0", 0
	invite:set(0) VOL.oublier() vol_dit = temps - 40
	if role == "pilote" then
		graine = graine + 1
		session = string.format("%x%x", graine, math.random(1, 2 ^ 30))
		numero, balai, balai_t, du, vue, envoye, sale = 0, 0, temps, 0, {}, {}, {}
		for i = 1, N do vif[i] = 0 end
	end
	dire("rôle "..tostring(role))
end
local prevenus = {}
local function tour_de_role()
	for _ = 1, 80 do
		local a, m = recevoir()
		if not a then break end
		if role and a ~= "" and (RESEAU.voie == "direct" or bord[a]) then
			local genre, reste = lire_tete(m)
			if role ~= ancien then changer_role() end
			if genre and role == "pilote" then ecouter_equipier(a, genre, reste)
			elseif genre then if bord[a] == 0 or CODE ~= "" or RESEAU.voie == "direct" then ecouter_pilote(a, genre, reste) end
			elseif reste and role == "invite" then raison = reste
			elseif reste and temps - (prevenus[a] or -99) > 5 then prevenus[a] = temps annoncer("équipier non relié, "..reste) envoyer(a, TETE.."V|") end
		end
	end
	if role ~= ancien then changer_role() end
	if RESEAU.voie ~= "direct" then
		if temps >= seconde_p then seconde_p = temps + 1 prise:send("GEL3|P|"..CODE) end
		-- assis à une place arrière dès le départ : le joueur est à plusieurs, on lui dit ce qui manque
		if siege_depart > 0 and temps > 15 and (not voie_vue or voie == "absente") then annoncer(voie_vue and "cette version de DCS ne transmet pas les messages" or "fichier GlobalEyePasserelle.lua absent ou ancien dans Saved Games\\DCS\\Scripts\\Hooks") end
	end
	if role == "pilote" then pilote() elseif role == "invite" then equipier() end
	annoncer_commandes()
	local assis = {}
	for _, p in pairs(bord) do assis[math.max(0, p - 1)] = true end -- places du serveur : 0 pilote, 2 copilote, 3 à 7 opérateurs
	for _, c in pairs(clients) do assis[c.place or -1] = true end
	for p, h in pairs(voisin) do h:set(assis[p] and p ~= get_player_crew_index() and 1 or 0) end
	equipage:set((role == "pilote" and next(clients) or role == "invite" and entier) and 1 or 0)
end
function post_initialize()
	invite:set(0) qui:set(0) demande:set(0)
	if GetSelf then pcall(function() for id in pairs(AXE_JEU) do GetSelf():listen_command(id) end end) end
	if not RESEAU.actif then return end
	siege_depart = get_player_crew_index()
	if RESEAU.voie == "direct" then role = RESEAU.role ~= "auto" and RESEAU.role or siege_depart == 0 and "pilote" or "invite" end
	local e
	prise, e = ouvrir()
	if not prise then dire("coupé, "..e) return end
	math.randomseed(math.floor(e * 1000) % 2 ^ 30) math.random()
	dire("actif, voie "..RESEAU.voie)
end
function update()
	if not prise then return end
	temps = temps + dt
	local ok, e = pcall(tour_de_role)
	if not ok then dire("arrêté, "..tostring(e)) pcall(function() prise:close() end) prise = nil invite:set(0) equipage:set(0) end
end
need_to_be_closed = false
