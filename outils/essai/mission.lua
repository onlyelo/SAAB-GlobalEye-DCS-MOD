-- Écrit la mission d'essai à partir d'une mission vide du Caucase : arg[1] = mission modèle, arg[2] = sortie
dofile(arg[1])
local AX, AY = -284860.5, 683839.4 -- Kutaisi
local function pt(t) t.alt_type = "BARO"; t.speed_locked = true; t.ETA_locked = t.ETA_locked or false; t.ETA = 0; t.formation_template = ""; t.task = t.task or {id = "ComboTask", params = {tasks = {}}}; return t end
local function tour(x, y, alt, v) return {id = "ComboTask", params = {tasks = {{number = 1, auto = false, id = "Orbit", enabled = true, params = {altitude = alt, pattern = "Circle", speed = v}}}}} end
local function unite(id, nom, x, y, alt, v, cap) return {type = "GlobalEye_FR", unitId = id, name = nom, x = x, y = y, alt = alt, alt_type = "BARO", speed = v, heading = cap, psi = -cap, skill = "High", livery_id = "AAE", onboard_num = "010",
	payload = {pylons = {}, fuel = 9000, flare = 0, chaff = 0, gun = 100}, callsign = {1, 1, id, name = "Overlord1" .. id}} end
local function groupe(id, nom, u, pts) return {groupId = id, name = nom, task = "AWACS", uncontrolled = false, communication = true, start_time = 0, frequency = 251, modulation = 0, hidden = false, x = u.x, y = u.y, units = {u}, route = {points = pts}, tasks = {}} end
local g1 = groupe(1, "DECOLLAGE", unite(1, "DECOLLAGE-1", AX, AY, 45, 70, 1.29), {
	pt{type = "TakeOff", action = "From Runway", airdromeId = 25, x = AX, y = AY, alt = 45, speed = 70, ETA_locked = true},
	pt{type = "Turning Point", action = "Turning Point", x = AX + 3000, y = AY + 12000, alt = 600, speed = 110},
	pt{type = "Turning Point", action = "Turning Point", x = AX - 8000, y = AY + 10000, alt = 1200, speed = 130, task = tour(0, 0, 1200, 130)}})
local g2 = groupe(2, "EN VOL", unite(2, "EN VOL-1", AX - 6000, AY, 1500, 150, 0), {
	pt{type = "Turning Point", action = "Turning Point", x = AX - 6000, y = AY, alt = 1500, speed = 150, ETA_locked = true, task = tour(0, 0, 1500, 150)},
	pt{type = "Turning Point", action = "Turning Point", x = AX + 20000, y = AY, alt = 1500, speed = 150}})
local sx, sy = AX - 160, AY + 60
local st = {groupId = 3, name = "AU SOL", hidden = false, heading = 1.29, x = sx, y = sy, dead = false,
	units = {{type = "GlobalEye_FR", unitId = 3, name = "AU SOL-1", x = sx, y = sy, heading = 1.29, category = "Planes", livery_id = "AAE", rate = 100, onboard_num = "011"}},
	route = {points = {{x = sx, y = sy, alt = 45, type = "", name = "", action = "", speed = 0, formation_template = "", ETA = 0}}}}
-- avion du joueur : en vol au-dessus de Kutaisi, route de cinq points vers la côte puis retour
local ux, uy = AX - 9000, AY + 4000
local u4 = unite(4, "PILOTE-1", ux, uy, 2500, 150, -1.9)
u4.skill = "Player"
local function etape(nom, dx, dy, alt) return pt{type = "Turning Point", action = "Turning Point", name = nom, x = AX + dx, y = AY + dy, alt = alt, speed = 150} end
local g4 = groupe(4, "PILOTE", u4, {pt{type = "Turning Point", action = "Turning Point", x = ux, y = uy, alt = 2500, speed = 150, ETA_locked = true},
	etape("SENAKI", 3000, -36000, 3000), etape("KOBULETI", -33000, -48000, 4000), etape("BATUMI", -71000, -66000, 4000), etape("VANI", -22000, -14000, 3000), etape("KUTAISI", 0, 0, 1500)})
-- avion du joueur au sol : "froid" (à l'arrêt sur le parking) ou "piste" (moteurs en marche, prêt à décoller)
if arg[4] == "froid" or arg[4] == "piste" then
	local fr = arg[4] == "froid"
	local x, y = fr and sx or AX, fr and sy or AY
	u4.x, u4.y, u4.alt, u4.speed, u4.heading, u4.psi = x, y, 45, 0, 1.29, -1.29
	g4.x, g4.y = x, y
	g4.route.points[1] = fr and pt{type = "TakeOffGround", action = "From Ground Area", x = x, y = y, alt = 45, speed = 0, ETA_locked = true}
		or pt{type = "TakeOff", action = "From Runway", airdromeId = 25, x = x, y = y, alt = 45, speed = 70, ETA_locked = true}
	arg[4] = "pilote"
	g1, st = nil, nil
end
-- "ils" : à 22 km de la piste 07 de Kutaisi, 2,5 km à droite de l'axe, en palier sous le plan de descente, cap convergent
if arg[4] == "ils" then
	local c, r, l = math.rad(74), 22000, 2500
	u4.x, u4.y = -285264 - r * math.cos(c) - l * math.sin(c), 682978 - r * math.sin(c) + l * math.cos(c)
	u4.alt, u4.speed, u4.heading, u4.psi = 850, 90, c - 0.45, 0.45 - c
	g4.x, g4.y = u4.x, u4.y
	g4.route.points = {pt{type = "Turning Point", action = "Turning Point", x = u4.x, y = u4.y, alt = 850, speed = 90, ETA_locked = true}, pt{type = "Turning Point", action = "Turning Point", name = "AXE", x = -285264 - 15500 * math.cos(c), y = 682978 - 15500 * math.sin(c), alt = 850, speed = 90}, etape("KUTAISI", 0, 0, 100)}
	arg[4] = "pilote"
	g1 = nil
end
for _, c in pairs(mission.coalition) do c.country = {} end
mission.coalition.blue.country = {{id = 5, name = "France", plane = {group = arg[4] == "pilote" and {g4, g1} or {g1, g2}}, static = st and {group = {st}} or nil}}
for _, l in pairs(mission.coalitions) do for i = #l, 1, -1 do if l[i] == 5 then table.remove(l, i) end end end
table.insert(mission.coalitions.blue, 5)
mission.start_time = tonumber(arg[3] or 36000); mission.maxDictId = 5
mission.requiredModules = {["GlobalEye_FR"] = "GlobalEye_FR"}
mission.map = {centerX = AX, centerY = AY, zoom = 20000}
local f = io.open(arg[2], "wb")
local function ecrire(v, r)
	if type(v) == "table" then f:write("{\n"); for k, x in pairs(v) do f:write(r, "\t[", type(k) == "number" and tostring(k) or string.format("%q", k), "] = "); ecrire(x, r .. "\t"); f:write(",\n") end f:write(r, "}")
	elseif type(v) == "string" then f:write((string.format("%q", v)))
	else f:write(tostring(v)) end
end
f:write("mission = "); ecrire(mission, ""); f:write("\n"); f:close()
