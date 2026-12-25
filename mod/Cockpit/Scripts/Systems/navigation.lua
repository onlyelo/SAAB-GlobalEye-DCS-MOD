-- Système NAVIGATION : lit la route de la mission et prépare tout ce qu'affiche la page de navigation (paramètres NAV_*).
-- Repère du jeu : x vers le nord, z vers l'est (mètres). Écran : cap en haut, en mètres sur la dalle.
SYSTEME = "NAVIGATION"
dofile(LockOn_Options.script_path.."Ecrans/reglages_navigation.lua")
local NM, KT, FT = 1852, 1.943844, 3.28084
local deg = math.deg
local capteurs = get_base_data()
local P = setmetatable({}, {__index = function(t, k) local h = get_param_handle("NAV_"..k) rawset(t, k, h) return h end})
local route, suivi = {}, {x = nil, z = nil, t = 0, vn = 0, ve = 0}
local pret = false
-- L'écran se dessine avant le premier calcul : un texte encore vide (donc un nombre) fait planter le jeu.
-- De même, le jeu range "035" comme le nombre 35 : une valeur faite de chiffres s'affiche avec un format de nombre, jamais %s.
for _, k in ipairs({"LAT", "LON", "HEURE", "NOM", "ARRIVEE", "TEMPS"}) do P[k]:set("---") end
for i = 1, CARTE.points do P["PT_NOM"..i]:set("---") end
local GRILLE_N, GRILLE_E, GRILLE_R = get_param_handle("CARTE_N"), get_param_handle("CARTE_E"), get_param_handle("CARTE_R")
local MRQ = {} for k = 1, CARTE.marques do MRQ[k] = {get_param_handle("MRQ"..k), get_param_handle("MRQ"..k.."_X"), get_param_handle("MRQ"..k.."_Z")} end

local function deux(n) return string.format("%02d", n) end
local function heure(s) s = math.floor(s % 86400) return deux(math.floor(s / 3600))..":"..deux(math.floor(s / 60) % 60) end
local function angle(a) a = math.floor(a % 360 + 0.5) return a == 0 and 360 or a > 360 and a - 360 or a end
local function position(v, pos, neg, n)
	local s = v < 0 and neg or pos
	v = math.abs(v)
	local d = math.floor(v)
	local m = (v - d) * 60
	if m >= 59.995 then d, m = d + 1, 0 end
	return string.format("%s%0"..n.."d %05.2f", s, d, m)
end
local function majuscules(s, n) -- la police de l'écran n'a pas d'accents
	for a, b in pairs({["é"] = "E", ["è"] = "E", ["ê"] = "E", ["à"] = "A", ["ç"] = "C", ["ô"] = "O", ["î"] = "I", ["É"] = "E", ["È"] = "E"}) do s = s:gsub(a, b) end
	return s:upper():gsub("[^%w %-/]", ""):sub(1, n or 10)
end

-- plan de vol : quatorze lignes autour du point visé
local FPL = setmetatable({}, {__index = function(t, k) local h = get_param_handle("FPL_"..k) rawset(t, k, h) return h end})
local function plan(actif, x, z, ecart)
	local n = #route
	local premier = math.max(1, math.min(actif - 4, n - 13))
	local total = 0
	for i = 1, premier + 13 do
		local v, q = route[i], route[i - 1]
		local li = i - premier + 1
		local d, c = 0, 0
		if v then
			if i == actif then q = {x = x, z = z} end -- étape en cours : distance depuis l'avion
			if q then d, c = math.sqrt((v.x - q.x) ^ 2 + (v.z - q.z) ^ 2) / NM, angle(deg(math.atan2(v.z - q.z, v.x - q.x)) + ecart) end
			if i >= actif then total = total + d end
		end
		if li >= 1 then
			FPL[li]:set(not v and 0 or i == actif and 2 or 1)
			if v then FPL["NOM"..li]:set(v.nom) FPL["CAP"..li]:set(c) FPL["NM"..li]:set(d) FPL["TOTAL"..li]:set(i >= actif and total or 0) FPL["ALT"..li]:set(math.floor(v.alt * FT / 10 + 0.5) * 10) end
		end
	end
end
local function charger()
	route = {}
	local r = get_mission_route()
	for i, w in ipairs(r or {}) do
		local nom = (w.name and w.name ~= "") and majuscules(tostring(w.name)) or ""
		if nom == "" then nom = i == 1 and "START" or "WP"..deux(i - 1) end
		if tonumber(nom) then nom = "WP "..nom end
		route[i] = {x = w.x, z = w.y, alt = w.alt or 0, nom = nom}
	end
	pret = true
	P.ACTIF:set(math.min(2, #route))
	P.ACTIF_VOULU:set(0)
	if P.PORTEE:get() == 0 then P.PORTEE:set(40) end
end

-- ILS : balises réelles de la carte. Celui de la piste qui se présente devant l'avion est réglé tout seul.
local ILS = setmetatable({}, {__index = function(t, k) local h = get_param_handle("ILS_"..k) rawset(t, k, h) return h end})
for _, k in ipairs({"INDICATIF", "NOM"}) do ILS[k]:set("---") end
local balises, choisie, recherche = nil, nil, 0
local NAV_POSTE = {} -- NAV 1 et NAV 2 (Systems/radio.lua) : une fréquence réglée à la main passe avant le choix automatique
for i = 1, 2 do NAV_POSTE[i] = {manuel = get_param_handle("NAV"..i.."_MANUEL"), freq = get_param_handle("NAV"..i.."_ACTIVE")} end
local points = {} -- balises et terrains de la carte, pour le clavier du FMS
local function charger_ils()
	balises = {}
	local fichier = get_terrain_related_data("beacons") or get_terrain_related_data("beaconsFile")
	local f = fichier and loadfile(fichier)
	if not f then return end
	local monde = setmetatable({_ = function(s) return s end}, {__index = function(_, k) return type(k) == "string" and k:find("^BEACON_TYPE") and k or _G[k] end})
	setfenv(f, monde)
	if not pcall(f) then return end
	local plans = {}
	for _, b in pairs(monde.beacons or {}) do
		local ty = tostring(b.type)
		if b.position and not ty:find("GLIDESLOPE") then
			local long = majuscules(tostring(b.display_name or ""), 24)
			points[#points + 1] = {id = majuscules(tostring(b.callsign or "")), nom = long, x = b.position[1], z = b.position[3], terrain = long ~= "" and tostring(b.beaconId or ""):find("^airfield") ~= nil}
		end
	end
	for _, b in pairs(monde.beacons or {}) do if tostring(b.type):find("ILS_GLIDESLOPE") then plans[#plans + 1] = b end end
	for _, b in pairs(monde.beacons or {}) do if tostring(b.type):find("ILS_LOCALIZER") then
		local c = math.rad(b.direction + 180)
		local o = {x = b.position[1], z = b.position[3], cx = math.cos(c), cz = math.sin(c), cap = (b.direction + 180) % 360, freq = (b.frequency or 0) / 1e6, id = majuscules(tostring(b.callsign or "ILS")), nom = majuscules(tostring(b.display_name or ""))}
		if tonumber(o.id) or o.id == "" then o.id = "ILS" end
		if tonumber(o.nom) or o.nom == "" then o.nom = "ILS" end
		local mieux = 6000
		for _, g in ipairs(plans) do
			local dx, dz = g.position[1] - o.x, g.position[3] - o.z
			local d = math.sqrt(dx * dx + dz * dz)
			if d < mieux and math.abs((g.frequency or 0) - (b.frequency or 0)) < 1 and dx * o.cx + dz * o.cz < 200 then mieux, o.gx, o.gy, o.gz = d, g.position[1], g.position[2], g.position[3] end
		end
		if not o.gx then o.gx, o.gy, o.gz = o.x - 2700 * o.cx, b.position[2], o.z - 2700 * o.cz end -- piste sans plan de descente : la même pente, calculée
		balises[#balises + 1] = o
	end end
end
local function ils(dt, x, alt, z, cap)
	if not balises then charger_ils() end
	recherche = recherche - dt
	local function vu(o) -- distance devant la balise, écart à droite
		local dx, dz = x - o.x, z - o.z
		return -(dx * o.cx + dz * o.cz), -dx * o.cz + dz * o.cx
	end
	if recherche <= 0 then
		recherche = 2
		choisie = nil
		local function chercher(freq) -- freq en MHz, ou rien : la piste qui se présente
			local note
			for _, o in ipairs(balises) do if not freq or math.abs(o.freq - freq) < 0.02 then
				local devant, droite = vu(o)
				local d = math.sqrt(devant ^ 2 + droite ^ 2)
				local tourne = math.abs((o.cap - cap + 180) % 360 - 180)
				if devant > 0 and d < 25 * NM and math.abs(droite) < devant * 0.7 and (freq or tourne < 110) then
					local n = d + math.abs(droite) * 2 + tourne * 60
					if not note or n < note then note, choisie = n, o end
				end
			end end
		end
		local poste, auto = 0, nil
		for i = 1, 2 do
			if NAV_POSTE[i].manuel:get() < 0.5 then auto = auto or i
			elseif not choisie then chercher(NAV_POSTE[i].freq:get()) if choisie then poste = i end end
		end
		if not choisie and auto then chercher() if choisie then poste = auto end end
		ILS.POSTE:set(poste) -- le poste NAV qui reçoit
		if choisie then ILS.INDICATIF:set(choisie.id) ILS.NOM:set(choisie.nom) ILS.FREQ:set(choisie.freq) ILS.CAP:set(choisie.cap) end
	end
	local o = choisie
	ILS.VU:set(o and 1 or 0)
	if not o then return end
	local devant, droite = vu(o)
	local g = -((x - o.gx) * o.cx + (z - o.gz) * o.cz)
	ILS.LOC:set(deg(math.atan2(droite, math.max(devant, 50))))
	ILS.DIST:set(math.max(0, g))
	ILS.GS:set(deg(math.atan2(alt - o.gy, math.max(g, 50))) - 3)
end

local pistes = dofile(LockOn_Options.script_path.."Systems/pistes.lua") -- piste synthétique de la VTH
local ecart_mag = 0
local fms = dofile(LockOn_Options.script_path.."Systems/fms.lua")({
	route = function() return route end, actif = function() return P.ACTIF:get() end,
	aller = function(k) P.ACTIF:set(k) P.ACTIF_VOULU:set(0) P.DIRECT:set(k) end,
	position = function() local x, _, z = capteurs.getSelfCoordinates() return x, z end,
	ecart = function() return ecart_mag end, angle = angle,
	balises = function() return balises or {} end, ils = function() return choisie end, points = function() -- plus les points marqués à l'arrière : MARK1 à MARK9
		local l = {}
		for k, m in ipairs(MRQ) do if m[1]:get() > 0.5 then l[#l + 1] = {id = "MARK"..k, nom = "MARK "..k, x = m[2]:get(), z = m[3]:get()} end end
		if #l == 0 then return points end
		for _, b in ipairs(points) do l[#l + 1] = b end
		return l
	end,
})

-- garde la partie du segment qui tombe dans la carte
local function couper(x1, y1, x2, y2)
	local a, b, dx, dy = 0, 1, x2 - x1, y2 - y1
	for _, q in ipairs({{-dx, x1 - CARTE.x1}, {dx, CARTE.x2 - x1}, {-dy, y1 - CARTE.y1}, {dy, CARTE.y2 - y1}}) do
		if q[1] == 0 then if q[2] < 0 then return end
		else
			local t = q[2] / q[1]
			if q[1] < 0 then a = math.max(a, t) else b = math.min(b, t) end
		end
	end
	if a > b then return end
	return x1 + a * dx, y1 + a * dy, x1 + b * dx, y1 + b * dy
end

function sur_temps(dt)
	if not pret then charger() end
	local x, alt, z = capteurs.getSelfCoordinates()
	local cap = (360 - deg(capteurs.getHeading())) % 360          -- par rapport à la grille du jeu
	local cap_mag = deg(capteurs.getMagneticHeading()) % 360
	local ecart = cap_mag - cap                                    -- passe de la grille au nord magnétique

	ecart_mag = (ecart + 180) % 360 - 180
	fms()
	-- place dans la grille du jeu (km) et angle, pour le fond de carte de tous les écrans
	GRILLE_N:set(x / 1000) GRILLE_E:set(z / 1000) GRILLE_R:set(math.rad(cap))

	-- vitesse et route au sol, mesurées sur le déplacement réel toutes les demi-secondes
	suivi.t = suivi.t + dt
	if not suivi.x then suivi.x, suivi.z, suivi.t = x, z, 0
	elseif suivi.t >= 0.5 then
		suivi.vn, suivi.ve = (x - suivi.x) / suivi.t, (z - suivi.z) / suivi.t
		suivi.x, suivi.z, suivi.t = x, z, 0
	end
	local vs = math.sqrt(suivi.vn ^ 2 + suivi.ve ^ 2)
	local vers = vs > 5 and deg(math.atan2(suivi.ve, suivi.vn)) or cap

	-- point visé : choix du pilote, sinon passage automatique à moins de 1,5 NM
	local n, actif = #route, P.ACTIF:get()
	local voulu = P.ACTIF_VOULU:get()
	if voulu ~= 0 and n > 0 then actif = (actif - 1 + voulu) % n + 1 P.ACTIF_VOULU:set(0) P.DIRECT:set(actif) end
	local w = route[actif]
	local d = w and math.sqrt((w.x - x) ^ 2 + (w.z - z) ^ 2) or 0
	if w and d < 1.5 * NM and actif < n and vs > 40 and voulu == 0 then
		actif = actif + 1
		w = route[actif]
		d = math.sqrt((w.x - x) ^ 2 + (w.z - z) ^ 2)
	end
	P.ACTIF:set(actif)

	P.CAP:set(math.rad(cap_mag))
	P.CAP_TXT:set(angle(cap_mag))
	P.ROUTE_SOL:set(math.rad(cap - vers))                          -- angle à l'écran, positif vers la gauche
	P.SOL:set(math.floor(vs * KT + 0.5))
	P.VRAIE:set(math.floor(capteurs.getTrueAirSpeed() * KT + 0.5))
	P.ALT:set(math.floor(capteurs.getBarometricAltitude() * FT / 10 + 0.5) * 10)
	local g = lo_to_geo_coords(x, z)
	P.LAT:set(position(g.lat, "N", "S", 2))
	P.LON:set(position(g.lon, "E", "W", 3))
	P.ECART_MAG:set((ecart + 180) % 360 - 180)
	ils(dt, x, alt, z, cap)
	pistes(dt, x, alt, z, cap, choisie)
	local maintenant = get_absolute_model_time()
	P.HEURE:set(heure(maintenant))
	local portee = P.PORTEE:get()
	P.PORTEE_DEMI:set(portee / 2)

	P.POINT:set(w and 1 or 0)
	plan(actif, x, z, ecart)
	if w then
		local rel = deg(math.atan2(w.z - z, w.x - x))
		-- route voulue : du point précédent au point visé, écart de l'avion compté à droite (pilote auto, mode FMS)
		local q = route[actif - 1]
		local dx, dz = q and w.x - q.x or 0, q and w.z - q.z or 0
		local l = math.sqrt(dx * dx + dz * dz)
		if P.DIRECT:get() ~= actif and l > 500 then
			P.AXE:set(deg(math.atan2(dz, dx)) % 360)
			P.XTK:set((-(x - q.x) * dz + (z - q.z) * dx) / l)
		else
			P.AXE:set(rel % 360)
			P.XTK:set(0)
		end
		P.NOM:set(w.nom)
		P.DIST:set(math.min(9999, d / NM))
		P.RELEVEMENT:set(angle(rel + ecart))
		P.RELEVEMENT_ECRAN:set(math.rad(cap - rel))
		P.ALT_POINT:set(math.floor(w.alt * FT / 10 + 0.5) * 10)
		if vs > 15 and d / vs < 36000 then
			local s = d / vs
			P.ARRIVEE:set(heure(maintenant + s))
			P.TEMPS:set(s < 3600 and deux(math.floor(s / 60))..":"..deux(math.floor(s % 60)) or math.floor(s / 3600).."H"..deux(math.floor(s / 60) % 60))
		else P.ARRIVEE:set("--:--") P.TEMPS:set("--:--") end
	end

	get_param_handle("EOP_RTE_N"):set(math.min(n, 40)) -- pour la caméra des postes (place 1 seulement)
	for k = 1, math.min(n, 40) do local e = "EOP_RTE"..k get_param_handle(e.."_X"):set(route[k].x) get_param_handle(e.."_Z"):set(route[k].z) get_param_handle(e.."_NOM"):set(route[k].nom) end
	-- carte : les points de la route autour du point visé, tournés dans le sens de l'avion
	local ech, c, s = CARTE.rayon / (portee * NM), math.cos(math.rad(cap)), math.sin(math.rad(cap))
	for k, m in ipairs(MRQ) do
		local dn, de = m[2]:get() - x, m[3]:get() - z
		local ex, ey = CARTE.x + (de * c - dn * s) * ech, CARTE.y + (dn * c + de * s) * ech
		local vu = m[1]:get() > 0.5 and ex > CARTE.x1 + 0.003 and ex < CARTE.x2 - 0.003 and ey > CARTE.y1 and ey < CARTE.y2 - 0.012
		P["MQ"..k]:set(vu and 1 or 0)
		if vu then P["MQ_X"..k]:set(ex) P["MQ_Y"..k]:set(ey) end
	end
	local premier = math.max(1, math.min(actif - 3, n - CARTE.points + 1))
	local avant_x, avant_y
	if premier > 1 then
		local v = route[premier - 1]
		avant_x, avant_y = CARTE.x + ((v.z - z) * c - (v.x - x) * s) * ech, CARTE.y + ((v.x - x) * c + (v.z - z) * s) * ech
	end
	for i = 1, CARTE.points do
		local k = premier + i - 1
		local v = route[k]
		local vu, trait = 0, 0
		if v then
			local dn, de = v.x - x, v.z - z
			local ex, ey = CARTE.x + (de * c - dn * s) * ech, CARTE.y + (dn * c + de * s) * ech
			if ex > CARTE.x1 and ex < CARTE.x2 and ey > CARTE.y1 and ey < CARTE.y2 then
				vu = k == actif and 2 or 1
				P["PT_X"..i]:set(ex) P["PT_Y"..i]:set(ey) P["PT_NOM"..i]:set(v.nom)
			end
			if k == actif and P.DIRECT:get() == k then avant_x, avant_y = CARTE.x, CARTE.y end -- « direct » : le trait part de l'avion
			if avant_x then
				local x1, y1, x2, y2 = couper(avant_x, avant_y, ex, ey)
				if x1 then
					trait = k == actif and 2 or 1
					P["TR_X1_"..i]:set(x1) P["TR_Y1_"..i]:set(y1) P["TR_X2_"..i]:set(x2) P["TR_Y2_"..i]:set(y2)
				end
			end
			avant_x, avant_y = ex, ey
		end
		P["PT"..i]:set(vu)
		P["TR"..i]:set(trait)
	end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
