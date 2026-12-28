-- Écrit la mission d'essai à partir d'une mission vide du Caucase : arg[1] = mission modèle, arg[2] = sortie
dofile(arg[1])
local AX, AY = -284860.5, 683839.4 -- Kutaisi
local function pt(t) t.alt_type = "BARO"; t.speed_locked = true; t.ETA_locked = t.ETA_locked or false; t.ETA = 0; t.formation_template = ""; t.task = t.task or {id = "ComboTask", params = {tasks = {}}}; return t end
local function tour(x, y, alt, v) return {id = "ComboTask", params = {tasks = {{number = 1, auto = false, id = "Orbit", enabled = true, params = {altitude = alt, pattern = "Circle", speed = v}}}}} end
local function unite(id, nom, x, y, alt, v, cap) return {type = "GlobalEye_FR", unitId = id, name = nom, x = x, y = y, alt = alt, alt_type = "BARO", speed = v, heading = cap, psi = -cap, skill = "High", livery_id = "AAE", onboard_num = "010",
	payload = {pylons = {}, fuel = 9000, flare = 120, chaff = 120, gun = 100}, callsign = {1, 1, id, name = "Overlord1" .. id}} end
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
-- "pluie" : prêt à décoller sous une pluie soutenue (gouttes sur le pare-brise, essuie-glaces)
if arg[4] == "pluie" then
	mission.weather.clouds.preset, mission.weather.clouds.base, mission.weather.visibility.distance = "RainyPreset2", 1500, 80000
	arg[4] = "piste"
end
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
-- "soleil" : en palier au-dessus des nuages à 19 h 30, soleil bas (12 degrés) droit derrière les écrans des postes arrière (à gauche de l'avion)
if arg[4] == "soleil" then
	local c = math.rad(20.6)
	u4.alt, u4.heading, u4.psi, g4.route.points[1].alt = 5000, c, -c, 5000
	g4.route.points = {g4.route.points[1], pt{type = "Turning Point", action = "Turning Point", name = "LOIN", x = ux + 90000 * math.cos(c), y = uy + 90000 * math.sin(c), alt = 5000, speed = 150}}
	arg[4] = "pilote"
	g1, st = nil, nil
end
-- "pannes" : avion en vol, trois pannes de l'éditeur de mission tombent dans la première minute
if arg[4] == "pannes" then
	mission.failures = {}
	for _, id in ipairs({"feu_g", "hyd_2", "gen_3"}) do mission.failures[id] = {id = id, enable = true, prob = 100, hh = 0, mm = 0, mmint = 1, hidden = false} end
	arg[4] = "pilote"
	g1, st = nil, nil
end
-- "degats" : avion en vol ; de petites charges de plus en plus fortes éclatent près de l'aile droite, de l'empennage, du moteur gauche puis du fuselage
if arg[4] == "degats" or arg[4] == "missile" then -- "missile" : un seul coup, une charge de 9 kg sous l'aile droite
	mission.initScript = [[
local n, lieux = 0, {{-3, 1, 11, "RIGHT WING"}, {-14, 1.5, -4, "LEFT ENGINE"}, {-19, 6, 1.5, "TAIL"}, {5, 0, 2.5, "FUSELAGE"}}
timer.scheduleFunction(function(_, t)
	local u = coalition.getPlayers(2)[1]
	if not u or not u:isExist() then return t + 1 end
	n = n + 1
	local l, p, kg = lieux[(n - 1) % 4 + 1], u:getPosition(), 2 * 3 ^ math.floor((n - 1) / 4)
	local q = {x = p.p.x + p.x.x * l[1] + p.y.x * l[2] + p.z.x * l[3], y = p.p.y + p.x.y * l[1] + p.y.y * l[2] + p.z.y * l[3], z = p.p.z + p.x.z * l[1] + p.y.z * l[2] + p.z.z * l[3]}
	trigger.action.explosion(q, kg)
	local d = "DAMAGE TEST "..n.." "..l[4].." "..kg.." kg, life "..math.floor(u:getLife() * 10) / 10 .." / "..u:getLife0()
	trigger.action.outText(d, 6) env.info(d)
	return t + 4
end, nil, timer.getTime() + 12)
]]
	if arg[4] == "missile" then mission.initScript = mission.initScript:gsub("2 %* 3 ^ math%.floor%(%(n %- 1%) / 4%)", "9"):gsub("return t %+ 4", "return nil") end
	arg[4] = "pilote"
	g1, st = nil, nil
end
-- "capteurs" : avion du joueur à 7000 m, chasseurs amis et hostiles, navires et radar au sol autour de lui
local capteurs = arg[4] == "capteurs"
if capteurs then
	u4.alt, u4.speed = 7000, 200
	for _, p in ipairs(g4.route.points) do p.alt, p.speed = 7000, 200 end
	arg[4] = "pilote"
	g1, st = nil, nil
end
local nb = 20
local function autre(typ, x, y, alt, v, cap, tache)
	nb = nb + 1
	local a = typ:gsub("[^%w]", "")
	local u = {type = typ, unitId = nb, name = a..nb.."-1", x = x, y = y, alt = alt, alt_type = "BARO", speed = v, heading = cap, psi = -cap, skill = "High", onboard_num = tostring(nb), payload = {pylons = {}, fuel = 4000, flare = 0, chaff = 0, gun = 100}, callsign = {1, 1, 1, name = "Enfield11"}}
	local g = groupe(nb, a..nb, u, {pt{type = "Turning Point", action = "Turning Point", x = x, y = y, alt = alt, speed = v, ETA_locked = true, task = tour(0, 0, alt, v)}, pt{type = "Turning Point", action = "Turning Point", x = x + 40000 * math.cos(cap), y = y + 40000 * math.sin(cap), alt = alt, speed = v}})
	g.task, g.frequency = tache or "CAP", 260
	return g
end
local function pose(typ, x, y, cap, v) -- navire ou véhicule
	nb = nb + 1
	local n = typ:gsub("[^%w]", "")..nb
	return {groupId = nb, name = n, visible = false, hidden = false, start_time = 0, x = x, y = y, task = "Ground Nothing", tasks = {},
		units = {{type = typ, unitId = nb, name = n.."-1", x = x, y = y, heading = cap, skill = "High", transportable = {randomTransportable = false}}},
		route = {points = {{x = x, y = y, type = "Turning Point", action = v and "Turning Point" or "Off Road", alt = 0, alt_type = "BARO", speed = v or 0, ETA = 0, ETA_locked = true, speed_locked = true, formation_template = "", name = "", task = {id = "ComboTask", params = {tasks = {}}}}, v and {x = x + 30000 * math.cos(cap), y = y + 30000 * math.sin(cap), type = "Turning Point", action = "Turning Point", alt = 0, alt_type = "BARO", speed = v, ETA = 0, ETA_locked = false, speed_locked = true, formation_template = "", name = "", task = {id = "ComboTask", params = {tasks = {}}}} or nil}}}
end
for _, c in pairs(mission.coalition) do c.country = {} end
mission.coalition.blue.country = {{id = 5, name = "France", plane = {group = arg[4] == "pilote" and {g4, g1} or {g1, g2}}, static = st and {group = {st}} or nil}}
if capteurs then
	-- un ravitailleur qui vole droit devant à droite, pour voir le suivi à la caméra
	local c, s = math.cos(u4.heading), math.sin(u4.heading)
	local proche = autre("KC-135", u4.x + 5500 * c - 2500 * s, u4.y + 5500 * s + 2500 * c, 6500, 205, u4.heading, "Transport")
	proche.route.points[1].task = {id = "ComboTask", params = {tasks = {}}}
	proche.route.points[2].x, proche.route.points[2].y = u4.x + 300000 * c, u4.y + 300000 * s
	-- véhicules silencieux, vus seulement par la passerelle : devant, puis à gauche (km)
	local function colonne(types, avant, gauche, v)
		local x, y = u4.x + 1000 * (avant * c + gauche * s), u4.y + 1000 * (avant * s - gauche * c)
		local g = pose(types[1], x, y, u4.heading, v)
		for i = 2, #types do nb = nb + 1 g.units[i] = {type = types[i], unitId = nb, name = g.name.."-"..i, x = x - 30 * (i - 1) * c, y = y - 30 * (i - 1) * s, heading = u4.heading, skill = "High", transportable = {randomTransportable = false}} end
		return g
	end
	mission.coalition.blue.country[2] = {id = 2, name = "USA", vehicle = {group = {colonne({"M1A2 Abrams", "M1A2 Abrams", "M-2 Bradley", "Hummer"}, 25, 20)}}, plane = {group = {autre("F-16C_50", AX + 60000, AY - 20000, 7500, 220, 1.5), proche, autre("FA-18C_hornet", AX - 50000, AY - 60000, 6000, 220, 0)}}, ship = {group = {pose("PERRY", AX - 15000, AY - 105000, 0, 8)}}}
	mission.coalition.red.country[1] = {id = 0, name = "Russia", plane = {group = {autre("Su-27", AX + 110000, AY + 20000, 8000, 230, 1.5), autre("MiG-29S", AX + 95000, AY - 70000, 5000, 220, 1.5)}}, ship = {group = {pose("MOSCOW", AX + 60000, AY - 140000, 3, 8)}},
		vehicle = {group = {pose("Kub 1S91 str", AX + 45000, AY - 45000, 0), colonne({"T-72B", "T-72B", "T-72B", "Ural-375", "Ural-375", "BMP-2"}, 18, 14), colonne({"Ural-375", "Ural-375", "Ural-375"}, 30, 10, 12),
			colonne({"Ural-375"}, 14, -27)}}} -- camion seul, arrêté : il passe à 20 km à droite après une minute de vol
end
for _, l in pairs(mission.coalitions) do for i = #l, 1, -1 do if l[i] == 5 or capteurs and (l[i] == 0 or l[i] == 2) then table.remove(l, i) end end end
table.insert(mission.coalitions.blue, 5)
if capteurs then table.insert(mission.coalitions.blue, 2) table.insert(mission.coalitions.red, 0) end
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
