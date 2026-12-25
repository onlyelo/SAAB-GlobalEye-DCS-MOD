-- Passerelle du mod GlobalEye (GlobalEye_FR) : donne à notre radar la position des véhicules et des navires de la mission.
-- Fichier du projet GLOBALEYE-DCS (outils/passerelle), posé dans Saved Games\DCS\Scripts\Hooks. Le supprimer suffit à tout retirer.
-- Pose aussi la tache du laser de la boule là où le mod le demande (GEL1|code|x|altitude|z, port 10317), et l'enlève dès qu'il ne demande plus rien.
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
			if d < PORTEE ^ 2 then l[#l + 1] = {d = d, t = string.format("%d,%d,%.0f,%.0f,%.0f,%d,%s", id, n == 3 and 2 or 3, o.Position.x, o.Position.z, o.Position.y,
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
local ecoute, demande, recue, posee, fait, moi_nom, etat_laser = nil, nil, 0, false, 0, nil, nil
local function mission(code) -- dans les scripts de la mission ; ne répond que chez l'hôte ou en solo
	local bon, r = pcall(net.dostring_in, "scripting", code)
	if bon and (r == "1" or r == "0") then return r == "1" end
	bon, r = pcall(net.dostring_in, "mission", "return a_do_script("..string.format("%q", code)..")")
	return bon and r == "1"
end
local function dire_laser(t) if etat_laser ~= t then etat_laser = t log.write("GLOBALEYE", log.INFO, "laser : "..t) end end
local function mon_nom()
	local moi = Export.LoGetSelfData()
	if not moi or moi.Name ~= "GlobalEye_FR" then return end
	local id = tostring(DCS.getPlayerUnit() or ""):match("^(%d+)")
	return id and DCS.getUnitProperty(id, DCS.UNIT_NAME)
end
local function laser(t)
	for _ = 1, 10 do
		local m = ecoute:receive()
		if not m then break end
		recue = t
		local c, x, y, z = m:match("^GEL1|(1[1-7][1-8][1-8])|(%-?%d+%.%d)|(%-?%d+%.%d)|(%-?%d+%.%d)$")
		if c then demande = {tonumber(c), tonumber(x), tonumber(y), tonumber(z)} elseif m == "GEL1|0" then demande = nil end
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

local rappels = {}
function rappels.onSimulationFrame()
	local t = DCS.getRealTime()
	if ecoute and prise then
		local bon, e = pcall(laser, t)
		if not bon then dire_laser("erreur, arrêt : "..tostring(e)) ecoute:close() ecoute = nil end
	end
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
	if not ecoute and ok then ecoute = socket.udp() if ecoute then ecoute:settimeout(0) if not ecoute:setsockname(ADRESSE, PORT_LASER) then ecoute:close() ecoute = nil end end end
end
function rappels.onSimulationStop() if ecoute then ecoute:close() ecoute = nil end if prise then prise:close() prise = nil end end
DCS.setUserCallbacks(rappels)
