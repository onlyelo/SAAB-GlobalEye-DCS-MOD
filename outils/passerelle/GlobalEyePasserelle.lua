-- Passerelle du mod GlobalEye (GlobalEye_FR) : donne à notre radar la position des véhicules et des navires de la mission.
-- Fichier du projet GLOBALEYE-DCS (outils/passerelle), posé dans Saved Games\DCS\Scripts\Hooks. Le supprimer suffit à tout retirer.
-- Pose aussi la tache du laser de la boule là où le mod le demande (GEL1|code|x|altitude|z, port 10317), et l'enlève dès qu'il ne demande plus rien.
-- Missiles qui nous visent (GEM1|1 reçu : détecteur de départ missile en marche) : réponse GEM1|nombre|type,distance,x,z;... quatre fois par seconde, chez l'hôte ou en solo seulement.
-- Met aussi le profil de touches qui va avec la place occupée (GEI1|place, 0 et 1 à l'avant) : « GlobalEye_FR » ou « GlobalEye_FR_ARRIERE ».
-- N'agit que si le joueur est dans un GlobalEye_FR et si le serveur permet d'exporter les objets. Envoie une fois par seconde, à ce PC seulement
-- (127.0.0.1), du texte lu par Systems/capteurs_passerelle.lua : GEP1|n° d'envoi|partie|parties|id,nature,x,z,altitude,ami,nom;...
local ADRESSE, PORT, PORTEE, MAX = "127.0.0.1", 10318, 370000, 300
local ok, socket = pcall(require, "socket")
local prise, prochain, envoi, etat = nil, 0, 0, nil
local function dire(t) if etat ~= t then etat = t log.write("GLOBALEYE", log.INFO, "passerelle : "..t) end end

local function envoyer()
	local moi = Export.LoGetSelfData()
	if not moi or moi.Name ~= "GlobalEye_FR" then return end
	if not Export.LoIsObjectExportAllowed() then return dire("refusée par le serveur") end
	local x, z, l = moi.Position.x, moi.Position.z, {}
	for id, o in pairs(Export.LoGetWorldObjects() or {}) do
		local n = o.Type and o.Type.level1 -- 2 sol, 3 navire
		if (n == 2 or n == 3) and o.Position then
			local d = (o.Position.x - x) ^ 2 + (o.Position.z - z) ^ 2
			if d < PORTEE ^ 2 then l[#l + 1] = {d = d, t = string.format("%d,%d,%.1f,%.1f,%.0f,%d,%s", id, n == 3 and 2 or 3, o.Position.x, o.Position.z, o.Position.y,
				o.CoalitionID == moi.CoalitionID and 1 or 0, tostring(o.Name):gsub("[,;|%c]", " "):sub(1, 24))} end
		end
	end
	table.sort(l, function(a, b) return a.d < b.d end)
	local nb = math.min(#l, MAX)
	local parties = math.max(1, math.ceil(nb / 40))
	envoi = envoi + 1
	for p = 1, parties do
		local lot = {}
		for i = (p - 1) * 40 + 1, math.min(nb, p * 40) do lot[#lot + 1] = l[i].t end
		prise:sendto(string.format("GEP1|%d|%d|%d|", envoi, p, parties)..table.concat(lot, ";"), ADRESSE, PORT)
	end
	dire("en marche")
end

-- Laser : rien de reçu n'est exécuté, seulement quatre nombres vérifiés, mis dans un texte fixe.
local PORT_LASER, POSER, ENLEVER = 10317, [[
local u = Unit.getByName(%q)
local s = GLOBALEYE_LASER
if not u then return "0" end
local p = {x = %.1f, y = %.1f, z = %.1f}
if s and s.code == %d then s.tache:setPoint(p) return "1" end
if s then s.tache:destroy() end
GLOBALEYE_LASER = {code = %d, tache = Spot.createLaser(u, {x = 0, y = -1.5, z = 0}, p, %d)}
return GLOBALEYE_LASER.tache and "1" or "0"]], "if GLOBALEYE_LASER then GLOBALEYE_LASER.tache:destroy() GLOBALEYE_LASER = nil end return \"1\""
-- Missiles : la mission note chaque tir (événement SHOT) ; on garde ceux dont la cible est notre avion. Rien d'autre n'est lu ni changé.
local MISSILES = [[
if not GLOBALEYE_TIRS then
	GLOBALEYE_TIRS = {}
	world.addEventHandler({onEvent = function(_, e) if e.id == world.event.S_EVENT_SHOT and e.weapon then GLOBALEYE_TIRS[#GLOBALEYE_TIRS + 1] = e.weapon end end})
end
local u = Unit.getByName(%q)
if not u then return "GEM0" end
local p, l = u:getPoint(), {}
for i = #GLOBALEYE_TIRS, 1, -1 do
	local w = GLOBALEYE_TIRS[i]
	if not w:isExist() then table.remove(GLOBALEYE_TIRS, i) else
		local bon, c = pcall(w.getTarget, w)
		if bon and c and c.getName and c:getName() == u:getName() and #l < 8 then
			local q, g = w:getPoint(), w:getDesc().guidance
			l[#l + 1] = string.format("%%d,%%.0f,%%.0f,%%.0f", g == 2 and 1 or (g == 3 or g == 4 or g == 8) and 2 or 0, ((q.x - p.x) ^ 2 + (q.y - p.y) ^ 2 + (q.z - p.z) ^ 2) ^ 0.5, q.x, q.z)
		end
	end
end
return "GEM1|"..#l.."|"..table.concat(l, ";")]]
local place, place_t, verif, etat_touches = nil, 0, 0, nil -- place occupée, reçue avec les messages du laser
local ecoute, demande, recue, posee, fait, moi_nom, etat_laser = nil, nil, 0, false, 0, nil, nil
local function mission(code) -- dans les scripts de la mission ; ne répond que chez l'hôte ou en solo
	local bon, r = pcall(net.dostring_in, "scripting", code)
	if bon and (r == "1" or r == "0") then return r == "1" end
	bon, r = pcall(net.dostring_in, "mission", "return a_do_script("..string.format("%q", code)..")")
	return bon and r == "1"
end
local function mission_texte(code) -- la même voie, pour une réponse en texte ; nil si le jeu refuse
	local bon, r = pcall(net.dostring_in, "scripting", code)
	if bon and type(r) == "string" and r:find("^GEM") then return r end
	bon, r = pcall(net.dostring_in, "mission", "return a_do_script("..string.format("%q", code)..")")
	return bon and type(r) == "string" and r:find("^GEM") and r or nil
end
local function dire_laser(t) if etat_laser ~= t then etat_laser = t log.write("GLOBALEYE", log.INFO, "laser : "..t) end end
local function mon_nom()
	local moi = Export.LoGetSelfData()
	if not moi or moi.Name ~= "GlobalEye_FR" then return end
	local id = tostring(DCS.getPlayerUnit() or ""):match("^(%d+)")
	return id and DCS.getUnitProperty(id, DCS.UNIT_NAME)
end
local veille_t, missile_t, nom_ici, etat_missile = -9, 0, nil, nil
local function dire_missile(t) if etat_missile ~= t then etat_missile = t log.write("GLOBALEYE", log.INFO, "détecteur missile : "..t) end end
local function missiles(t)
	if t - veille_t > 2.5 then nom_ici = nil return end -- plus demandé
	if t < missile_t then return end
	missile_t = t + 0.25
	nom_ici = nom_ici or mon_nom()
	if not nom_ici then return end
	local r = mission_texte(string.format(MISSILES, nom_ici))
	if r and r:find("^GEM1|%d|[%d,;%-]*$") then prise:sendto(r, ADRESSE, PORT) dire_missile("en marche") -- rien d'autre que des nombres
	else missile_t = t + 3 dire_missile(r and "avion introuvable" or "refusé par ce jeu") if r then nom_ici = nil end end
end
local function laser(t)
	for _ = 1, 10 do
		local m = ecoute:receive()
		if not m then break end
		local c, x, y, z = m:match("^GEL1|(1[1-7][1-8][1-8])|(%-?%d+%.%d)|(%-?%d+%.%d)|(%-?%d+%.%d)$")
		if m:find("^GEL1") then recue = t end
		if c then demande = {tonumber(c), tonumber(x), tonumber(y), tonumber(z)} elseif m == "GEL1|0" then demande = nil end
		if m == "GEM1|1" then veille_t = t end
		local p = m:match("^GEI1|([0-6])$")
		if p then p = tonumber(p) if p ~= place then verif = 0 end place, place_t = p, t GLOBALEYE_PLACE = p end
	end
	if demande and t - recue > 1.5 then demande = nil end
	if not demande then
		if posee then posee = false mission(ENLEVER) dire_laser("éteint") end
		moi_nom = nil
	elseif t - fait > 0.1 then
		fait = t
		moi_nom = moi_nom or mon_nom()
		if not moi_nom then return end
		local c, x, y, z = demande[1], demande[2], demande[3], demande[4]
		posee = mission(string.format(POSER, moi_nom, x, y, z, c, c, c))
		if not posee then fait = t + 1 end -- refusé : on redemande plus rarement
		dire_laser(posee and "tache posée, code "..c or "refusé par ce jeu")
		if posee then prise:sendto("GEL1|1", ADRESSE, PORT) end
	end
end

-- Profils de touches : DCS empile des calques ; on remplace celui de l'avion par celui de la place, et rien d'autre. Menu de réglages ouvert : pas de calque de l'avion, on attend.
local AVANT, ARRIERE = "GlobalEye_FR", "GlobalEye_FR_ARRIERE"
local function dire_touches(t) if etat_touches ~= t then etat_touches = t log.write("GLOBALEYE", log.INFO, "touches : "..t) end end
local function profil_menu(nom) pcall(function() local f = setCustomInputProfileName or require("GameMenu").setCustomInputProfileName f(nom) end) end -- page ouverte par « Régler les commandes »
local pret, fait_ici, refaire = false, {}, false -- réglages du joueur lus ; calques faits par nous ; réglages peut-être changés depuis
local function profil(voulu)
	local Input, Donnees = require("Input"), require("Input.Data")
	local marque = Donnees.getUnitMarker()
	local pile, rang = Input.getLayerStack(), nil
	for i, nom in ipairs(pile) do if nom == marque..AVANT or nom == marque..ARRIERE then rang = i end end
	if not rang then refaire = true return dire_touches("calque de l'avion absent, on attend") end
	if pile[rang] == marque..voulu and not (refaire and fait_ici[voulu]) then refaire = false return true end
	local charge = false
	for _, nom in ipairs(Input.getLoadedLayers()) do charge = charge or nom == marque..voulu end
	if not charge or voulu == ARRIERE and (refaire or not fait_ici[voulu]) then
		local chemin = (DCS.getInputProfiles() or {})[voulu]
		if type(chemin) == "table" then chemin = chemin.path or chemin[2] or chemin[1] end
		if type(chemin) ~= "string" then return dire_touches("profil "..voulu.." introuvable") end
		if not pret then Donnees.initialize(require("lfs").writedir().."Config/Input/", "./Config/Input/") pret = true end -- comme Scripts/Input/LoadInput.lua ; sans cela, calque vide
		if fait_ici[voulu] then Donnees.unloadProfile(fait_ici[voulu]) end -- relit les réglages du joueur
		require("Input.Loader").createUnitLayer(voulu, chemin)
		fait_ici[voulu] = Donnees.getProfileNameByUnitName(voulu) or voulu
	end
	refaire = false
	pile[rang] = marque..voulu
	Input.setLayerStack(pile)
	profil_menu(voulu)
	local n = 0
	pcall(function() n = #Donnees.getProfileKeyCommands(fait_ici[voulu] or voulu) end)
	dire_touches((voulu == ARRIERE and "profil arrière" or "profil avant")..(n > 0 and ", "..n.." commandes" or ""))
	return true
end
local function touches(t)
	if not place or t < verif then return end
	verif = t + 0.5
	if t - place_t > 5 then place, GLOBALEYE_PLACE = nil, nil return end -- plus dans l'avion
	profil(place >= 2 and ARRIERE or AVANT)
end

local rappels = {}
local images, images_t = 0, nil -- fluidité, dans le journal toutes les 30 s
function rappels.onSimulationFrame()
	local t = DCS.getRealTime()
	images = images + 1
	if not images_t or t - images_t > 40 or t < images_t then images, images_t = 0, t
	elseif t - images_t >= 30 then log.write("GLOBALEYE", log.INFO, string.format("fluidité : %.0f images par seconde", images / (t - images_t))) images, images_t = 0, t end
	if ecoute and prise then
		local bon, e = pcall(laser, t)
		if not bon then dire_laser("erreur, arrêt : "..tostring(e)) ecoute:close() ecoute = nil end
	end
	if ecoute and prise then local bon, e = pcall(missiles, t) if not bon then dire_missile("erreur : "..tostring(e)) veille_t = -9 end end
	local bon, e = pcall(touches, t)
	if not bon then dire_touches("erreur : "..tostring(e)) place = nil end
	if t < prochain then return end
	prochain = t + 1
	if not prise then return end
	local bon, e = pcall(envoyer)
	if not bon then dire("erreur, arrêt : "..tostring(e)) prise:close() prise = nil end
end
function rappels.onSimulationStart()
	prochain, etat = 0, nil
	if not prise and ok then prise = socket.udp() if prise then prise:settimeout(0) end end
	demande, posee, moi_nom, etat_laser = nil, false, nil, nil
	veille_t, missile_t, nom_ici, etat_missile = -9, 0, nil, nil
	if not ecoute and ok then ecoute = socket.udp() if ecoute then ecoute:settimeout(0) if not ecoute:setsockname(ADRESSE, PORT_LASER) then ecoute:close() ecoute = nil end end end
end
function rappels.onSimulationStop() GLOBALEYE_PLACE = nil place, etat_touches, refaire = nil, nil, true profil_menu(nil) if ecoute then ecoute:close() ecoute = nil end if prise then prise:close() prise = nil end end
DCS.setUserCallbacks(rappels)
