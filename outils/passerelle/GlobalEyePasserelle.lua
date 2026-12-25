-- Passerelle du mod GlobalEye (GlobalEye_FR) : donne à notre radar la position des véhicules et des navires de la mission.
-- Fichier du projet GLOBALEYE-DCS (outils/passerelle), posé dans Saved Games\DCS\Scripts\Hooks. Le supprimer suffit à tout retirer.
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

local rappels = {}
function rappels.onSimulationFrame()
	local t = DCS.getRealTime()
	if t < prochain then return end
	prochain = t + 1
	if not prise then return end
	local bon, e = pcall(envoyer)
	if not bon then dire("erreur, arrêt : "..tostring(e)) prise:close() prise = nil end
end
function rappels.onSimulationStart()
	prochain, etat = 0, nil
	if not prise and ok then prise = socket.udp() if prise then prise:settimeout(0) end end
end
function rappels.onSimulationStop() if prise then prise:close() prise = nil end end
DCS.setUserCallbacks(rappels)
