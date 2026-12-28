-- Cartes du mod GlobalEye (GlobalEye_FR) : donne au poste le bullseye de notre camp et les dessins faits dans l'éditeur de mission.
-- Ajouté à la suite de GlobalEyePasserelle.lua par outils/installer_passerelle.mjs. Lit la mission en cours, ne la change pas.
-- Seulement ce que la carte F10 montrerait au joueur : le calque de son camp et le calque commun, sauf ceux que l'auteur a cachés aux pilotes.
-- Le poste demande (GEZD|numéro déjà reçu, 0 sinon, port 10322) ; réponse vers 127.0.0.1:10323 : GEZ1|numéro|partie|parties|objet;objet;...
--   B,x,z : bullseye. P,couleur,fermé,x1,z1,x2,z2... : trait. T,couleur,x,z,texte. Mètres de la grille du jeu ; couleur : 1 bleu, 2 rouge, 3 vert, 4 ambre, 5 blanc.
local AVION, ADRESSE, PORT, PORT_POSTE, POINTS_MAX, TEXTES_MAX = "GlobalEye_FR", "127.0.0.1", 10322, 10323, 900, 60
local ok, socket = pcall(require, "socket")
local prise, lot, numero, dit = nil, nil, 0, nil
local function dire(t) if dit ~= t then dit = t log.write("GLOBALEYE", log.INFO, "zones : "..t) end end
local function nombre(v) v = tonumber(v) return v and v == v and math.abs(v) < 5e6 and v or nil end
local function couleur(s)
	local r, g, b = tostring(s):match("^0x(%x%x)(%x%x)(%x%x)")
	if not r then return 5 end
	r, g, b = tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
	local h, l = math.max(r, g, b), math.min(r, g, b)
	if h - l < 0.25 * math.max(h, 60) then return 5 end -- gris, noir ou blanc : blanc sur nos écrans noirs
	local t = h == r and (g - b) / (h - l) % 6 or h == g and (b - r) / (h - l) + 2 or (r - g) / (h - l) + 4
	return (t < 0.35 or t > 5.6) and 2 or t < 1.17 and 4 or t < 2.75 and 3 or t < 4.6 and 1 or 5
end
local function propre(s) return (tostring(s or ""):gsub("[\r\n].*", ""):gsub("[,;|%c\128-\255]", " "):gsub("  +", " "):gsub("^ ", ""):sub(1, 18):gsub(" $", "")) end
-- un tracé à main levée a des centaines de points : on garde ceux qui comptent
local function alleger(p, ecart)
	if #p < 3 then return p end
	local garde = {[1] = true, [#p] = true}
	local function couper(a, b)
		local x, z = p[b][1] - p[a][1], p[b][2] - p[a][2]
		local l, loin, k = math.sqrt(x * x + z * z), 0, nil
		for i = a + 1, b - 1 do
			local u, w = p[i][1] - p[a][1], p[i][2] - p[a][2]
			local d = l > 1 and math.abs(u * z - w * x) / l or math.sqrt(u * u + w * w)
			if d > loin then loin, k = d, i end
		end
		if loin > ecart then garde[k] = true couper(a, k) couper(k, b) end
	end
	couper(1, #p)
	local r = {} for i, q in ipairs(p) do if garde[i] then r[#r + 1] = q end end
	return r
end
local function forme(o, x, z) -- points du contour, et s'il est fermé
	local p, a = {}, math.rad(nombre(o.angle) or 0)
	local function mettre(n, e) p[#p + 1] = {x + n * math.cos(a) - e * math.sin(a), z + n * math.sin(a) + e * math.cos(a)} end
	local m = o.primitiveType == "Polygon" and o.polygonMode
	if m == "circle" or m == "oval" then
		local r1 = nombre(m == "circle" and o.radius or o.r1) local r2 = m == "circle" and r1 or nombre(o.r2)
		if not r1 or not r2 or r1 < 50 then return end
		for k = 0, 23 do mettre(r1 * math.cos(k * math.pi / 12), r2 * math.sin(k * math.pi / 12)) end
		return p, true
	elseif m == "rect" then
		local l, h = nombre(o.width), nombre(o.height)
		if not l or not h then return end
		for _, c in ipairs({{1, -1}, {1, 1}, {-1, 1}, {-1, -1}}) do mettre(c[1] * h / 2, c[2] * l / 2) end
		return p, true
	end
	if m ~= "arrow" then a = 0 end
	for _, q in ipairs(type(o.points) == "table" and o.points or {}) do local n, e = nombre(q.x), nombre(q.y) if n and e then mettre(n, e) end end
	if #p < 2 then return end
	local x1, x2, z1, z2 = 1e9, -1e9, 1e9, -1e9
	for _, q in ipairs(p) do x1, x2, z1, z2 = math.min(x1, q[1]), math.max(x2, q[1]), math.min(z1, q[2]), math.max(z2, q[2]) end
	return alleger(p, math.max(x2 - x1, z2 - z1) / 150), m and true or o.closed == true
end
local function lire(mission, camp) -- camp : « blue », « red » ou « neutrals »
	local l, points, textes = {}, 0, 0
	local b = camp and type(mission.coalition) == "table" and mission.coalition[camp]
	b = b and b.bullseye
	if b and nombre(b.x) and nombre(b.y) then l[1] = string.format("B,%.0f,%.0f", b.x, b.y) end
	local d = type(mission.drawings) == "table" and mission.drawings or {}
	local cache = d.options and d.options.hiddenOnF10Map and d.options.hiddenOnF10Map.Pilot or {}
	local mien = ({blue = "Blue", red = "Red", neutrals = "Neutral"})[camp or ""]
	for _, c in pairs(type(d.layers) == "table" and d.layers or {}) do
		if (c.name == "Common" or mien and c.name == mien and not cache[mien]) and c.visible ~= false then
			for _, o in ipairs(type(c.objects) == "table" and c.objects or {}) do
				local x, z = nombre(o.mapX), nombre(o.mapY)
				if x and z and o.visible ~= false then
					if o.primitiveType == "TextBox" then
						local t = propre(o.text)
						if t ~= "" and textes < TEXTES_MAX then textes = textes + 1 l[#l + 1] = string.format("T,%d,%.0f,%.0f,%s", couleur(o.colorString), x, z, t) end
					elseif o.primitiveType == "Line" or o.primitiveType == "Polygon" then
						local p, ferme = forme(o, x, z)
						if p and points + #p <= POINTS_MAX then
							points = points + #p
							local t = {} for k, q in ipairs(p) do t[k] = string.format("%.0f,%.0f", q[1], q[2]) end
							l[#l + 1] = string.format("P,%d,%d,%s", couleur(o.colorString), ferme and 1 or 0, table.concat(t, ","))
						end
					end
				end
			end
		end
	end
	return l, points, textes
end
local function mon_camp()
	local moi = Export.LoGetSelfData()
	if not moi or moi.Name ~= AVION then return end
	local id, c = tostring(DCS.getPlayerUnit() or ""):match("^(%d+)"), nil
	if id then local bon, v = pcall(DCS.getUnitProperty, id, DCS.UNIT_COALITION) c = bon and tostring(v):lower() end
	if c == "blue" or c == "red" then return c elseif c and c:find("^neutral") then return "neutrals" end
	local bon, n = pcall(net.get_player_info, net.get_my_player_id(), "side")
	return bon and ({"red", "blue", "neutrals"})[tonumber(n) or 0] or ""
end
local function preparer()
	local camp = mon_camp()
	if not camp then return end
	local m = DCS.getCurrentMission()
	m = type(m) == "table" and m.mission
	if type(m) ~= "table" then return dire("mission illisible") end
	local l, points, textes = lire(m, camp)
	numero, lot = numero + 1, {}
	local t, long = {}, 0
	for _, x in ipairs(l) do -- un tracé ne se coupe jamais entre deux messages
		if long + #x > 6000 and #t > 0 then lot[#lot + 1] = table.concat(t, ";") t, long = {}, 0 end
		t[#t + 1], long = x, long + #x + 1
	end
	lot[#lot + 1] = table.concat(t, ";")
	dire(string.format("camp %s, bullseye %s, %d points de tracé, %d textes", camp ~= "" and camp or "inconnu", l[1] and l[1]:find("^B") and "oui" or "non", points, textes))
end
local function tour()
	for _ = 1, 5 do
		local m = prise:receive()
		if not m then return end
		local n = m:match("^GEZD|(%d+)$")
		if n then
			if not lot then preparer() end
			if lot and tonumber(n) ~= numero then for k, t in ipairs(lot) do prise:sendto(string.format("GEZ1|%d|%d|%d|", numero, k, #lot)..t, ADRESSE, PORT_POSTE) end end
		end
	end
end
local rappels, arret = {}, false
function rappels.onSimulationFrame()
	if arret or not prise then return end
	local bon, e = pcall(tour)
	if not bon then arret = true dire("erreur, arrêt : "..tostring(e)) prise:close() prise = nil end
end
function rappels.onSimulationStart()
	lot, dit, arret, numero = nil, nil, false, math.random(1, 9000) * 100
	if prise or not ok then return end
	prise = socket.udp()
	prise:settimeout(0)
	if not prise:setsockname(ADRESSE, PORT) then prise:close() prise = nil dire("port "..PORT.." déjà pris") end
end
function rappels.onPlayerChangeSlot(id) if id == net.get_my_player_id() then lot = nil end end -- autre camp, peut-être
function rappels.onSimulationStop() if prise then prise:close() prise = nil end lot = nil end
DCS.setUserCallbacks(rappels)
GLOBALEYE_ZONES = lire -- pour l'essai hors jeu
