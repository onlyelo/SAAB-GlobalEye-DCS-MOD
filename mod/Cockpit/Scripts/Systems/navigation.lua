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
for k = 1, 8 do get_param_handle("RTC"..k.."_NOM"):set("---") end
local GRILLE_N, GRILLE_E, GRILLE_R = get_param_handle("CARTE_N"), get_param_handle("CARTE_E"), get_param_handle("CARTE_R")
local MRQ = {} for k = 1, CARTE.marques do MRQ[k] = {get_param_handle("MRQ"..k), get_param_handle("MRQ"..k.."_X"), get_param_handle("MRQ"..k.."_Z")} end

local function deux(n) return string.format("%02d", n) end
local function heure(s) s = math.floor(s % 86400) return deux(math.floor(s / 3600))..":"..deux(math.floor(s / 60) % 60) end
local function angle(a) a = math.floor(a % 360 + 0.5) return a == 0 and 360 or a > 360 and a - 360 or a end
local function majuscules(s, n) -- la police de l'écran n'a pas d'accents
	for a, b in pairs({["é"] = "E", ["è"] = "E", ["ê"] = "E", ["à"] = "A", ["ç"] = "C", ["ô"] = "O", ["î"] = "I", ["É"] = "E", ["È"] = "E"}) do s = s:gsub(a, b) end
	return s:upper():gsub("[^%w %-/]", ""):sub(1, n or 10)
end

-- plan de vol : quatorze lignes autour de la ligne choisie (le point visé tant que le pilote n'en choisit pas une autre)
local SANS_ALT = -99999 -- point sans altitude : la page montre des tirets
local FPL = setmetatable({}, {__index = function(t, k) local h = get_param_handle("FPL_"..k) rawset(t, k, h) return h end})
FPL.RANG:set(" ")
local function plan(actif, choisie, x, z, ecart)
	local n = #route
	local premier = math.max(1, math.min((choisie or actif) - 4, n - 13))
	local total = 0
	FPL.SEL:set(choisie and choisie - premier + 1 or 0)
	FPL.RANG:set(n > 14 and "LINES "..premier.."-"..(premier + 13).." OF "..n or " ")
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
			if v then FPL["NOM"..li]:set(v.nom) FPL["CAP"..li]:set(c) FPL["NM"..li]:set(d) FPL["TOTAL"..li]:set(i >= actif and total or 0) FPL["ALT"..li]:set(v.alt and math.floor(v.alt * FT / 10 + 0.5) * 10 or SANS_ALT) end
		end
	end
end
-- altitude d'un point de la mission, en mètres au-dessus de la mer ; rien au décollage, à l'atterrissage et à zéro : VNAV n'y mène jamais l'avion
local bon_terrain, Terrain = pcall(require, "terrain")
local function altitude(w)
	local a, genre = tonumber(w.alt) or 0, tostring(w.type or "")
	if a <= 0 or genre:find("^Land") or genre:find("^TakeOff") then return nil end
	if w.alt_type == "RADIO" then -- hauteur au-dessus du sol
		if not bon_terrain or type(Terrain) ~= "table" or not Terrain.GetHeight then return nil end
		a = a + Terrain.GetHeight(w.x, w.y)
	end
	return a
end
local function charger()
	route = {}
	local r = get_mission_route()
	for i, w in ipairs(r or {}) do
		local nom = (w.name and w.name ~= "") and majuscules(tostring(w.name)) or ""
		if nom == "" then nom = i == 1 and "START" or "WP"..deux(i - 1) end
		if tonumber(nom) then nom = "WP "..nom end
		route[i] = {x = w.x, z = w.y, alt = altitude(w), nom = nom}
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
local voulue, reglee, loin = nil, 0, 0 -- ILS choisi dans la liste du FMS : réglé sur NAV 1 par Systems/radio.lua ; rendu dès que NAV 1 est changé à la main
local h_demande = get_param_handle("NAV1_DEMANDE")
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
			local c, mhz = ty:find("TACAN") or ty:find("VORTAC"), (tonumber(b.frequency) or 0) / 1e6
			c = c and tonumber(b.channel) -- canal Y : fréquence de réponse décalée, ou VOR jumelé en ,x5 ; sans fréquence dans la carte : X, comme toutes les stations au sol du jeu
			local y = c and (mhz > 900 and math.abs(mhz - c - (c < 64 and 961 or 1087)) > 1 or mhz > 100 and mhz < 140 and math.floor(mhz * 20 + 0.5) % 2 == 1)
			points[#points + 1] = {id = majuscules(tostring(b.callsign or "")), nom = long, x = b.position[1], y = b.position[2], z = b.position[3], canal = c and c..(y and "Y" or "X"), terrain = long ~= "" and tostring(b.beaconId or ""):find("^airfield") ~= nil}
		end
	end
	for _, b in pairs(monde.beacons or {}) do if tostring(b.type):find("ILS_GLIDESLOPE") then plans[#plans + 1] = b end end
	for _, b in pairs(monde.beacons or {}) do if tostring(b.type):find("ILS_LOCALIZER") and (b.frequency or 0) >= 108e6 and b.frequency < 118e6 then -- la carte de Syrie en a deux à 330 MHz : aucune radio NAV ne les reçoit
		local c = math.rad(b.direction + 180)
		local o = {x = b.position[1], z = b.position[3], cx = math.cos(c), cz = math.sin(c), cap = (b.direction + 180) % 360, freq = (b.frequency or 0) / 1e6, id = majuscules(tostring(b.callsign or "ILS")), nom = majuscules(tostring(b.display_name or ""))}
		if tonumber(o.id) or o.id == "" then o.id = "ILS" end
		if tonumber(o.nom) or o.nom == "" then o.nom = "ILS" end
		o.long = majuscules(tostring(b.display_name or ""), 16)
		if tonumber(o.long) or o.long == "" then o.long = "ILS "..o.id end -- la carte ne donne pas le nom du terrain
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
	if voulue then
		if NAV_POSTE[1].manuel:get() > 0.5 and math.abs(NAV_POSTE[1].freq:get() - voulue.freq) < 0.02 then reglee = 2
		elseif reglee > 1 then voulue, recherche = nil, 0 -- changé à la main
		else reglee = reglee + dt end -- une seconde pour que la radio obéisse
	end
	ILS.FMS:set(voulue and 1 or 0)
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
		if voulue then
			local devant, droite = vu(voulue)
			local d = math.sqrt(devant ^ 2 + droite ^ 2)
			loin = d >= 25 * NM and 1 or (devant <= 0 or math.abs(droite) >= devant * 0.7) and 2 or 3
			poste, choisie, auto = loin == 3 and 1 or 0, loin == 3 and voulue or nil, nil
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
local relief = dofile(LockOn_Options.script_path.."Systems/relief.lua") -- crêtes de la vision synthétique
local ecart_mag = 0
-- avancement sur la branche qui mène au point k : chemin fait, longueur, écart de côté (mètres) ; rien si elle n'existe pas
local function le_long(k, x, z)
	local q, w = route[k - 1], route[k]
	if not q or not w then return end
	local dx, dz = w.x - q.x, w.z - q.z
	local l = math.sqrt(dx * dx + dz * dz)
	if l < 500 then return end
	return ((x - q.x) * dx + (z - q.z) * dz) / l, l, (-(x - q.x) * dz + (z - q.z) * dx) / l
end
-- virage pris avant le point k (mètres) pour sortir sur la branche suivante sans la dépasser : rayon à 20 degrés d'inclinaison ; 1,5 NM au moins. Même calcul au banc (efm/banc/banc.cpp, essai_route).
local function anticipe(k, x, z, v)
	v = math.min(v, capteurs.getTrueAirSpeed() * 1.4) -- un saut de position (début de partie) ne compte pas
	local w, s = route[k], route[k + 1]
	local q = P.DIRECT:get() ~= k and route[k - 1] or {x = x, z = z}
	local mini = 1.5 * NM
	if not w or not s then return mini end
	local l1, l2 = math.sqrt((w.x - q.x) ^ 2 + (w.z - q.z) ^ 2), math.sqrt((s.x - w.x) ^ 2 + (s.z - w.z) ^ 2)
	if l1 < 500 or l2 < 500 then return mini end
	local virage = math.abs((deg(math.atan2(s.z - w.z, s.x - w.x)) - deg(math.atan2(w.z - q.z, w.x - q.x)) + 180) % 360 - 180)
	local a = v * v / (9.81 * math.tan(math.rad(20))) * math.tan(math.rad(math.min(virage, 100) / 2)) + v * 4
	return math.max(mini, math.min(a, l2 * 0.5, P.DIRECT:get() == k and 10 * NM or l1 * 0.5))
end
local branche_voulue, en_nav = 0, false -- point dont la branche a été demandée au FMS ; mode NAV déjà engagé
local fms = dofile(LockOn_Options.script_path.."Systems/fms.lua")({
	route = function() return route end, actif = function() return P.ACTIF:get() end,
	aller = function(k) P.ACTIF:set(k) P.ACTIF_VOULU:set(0) P.DIRECT:set(k) end,
	reprendre = function(k) -- suivre la route qui mène au point k ; vrai s'il reste une branche devant l'avion, sinon on y va tout droit
		local x, _, z = capteurs.getSelfCoordinates()
		local d, l = le_long(k, x, z)
		local oui = d ~= nil and d < l
		P.ACTIF:set(k) P.ACTIF_VOULU:set(0) P.DIRECT:set(oui and 0 or k) branche_voulue = oui and k or 0
		return oui
	end,
	suivre = function(k, direct) if direct or P.DIRECT:get() == P.ACTIF:get() then P.DIRECT:set(k) else P.DIRECT:set(0) end P.ACTIF:set(k) end, -- même point, nouveau numéro
	position = function() local x, y, z = capteurs.getSelfCoordinates() return x, z, y end,
	ecart = function() return ecart_mag end, angle = angle,
	balises = function() return balises or {} end, nom = majuscules,
	regler = function(b) if b then h_demande:set(b.freq) elseif voulue then h_demande:set(-1) end voulue, reglee, recherche = b, 0, 0 end, etat_ils = function() return voulue and loin or 0 end, points = function() -- plus les points marqués à l'arrière : MARK1 à MARK9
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

-- Voyants des trois centrales : bleu = NAV, vert = ATT, éteint = OFF (sans lueur de rétroéclairage). L'essai des lampes allume les deux.
local COURANT, ESSAI, IRS = get_param_handle("ALIM_BARRE_SEC"), get_param_handle("ESSAI_LAMPES"), {}
for i = 1, 3 do IRS[i] = {mode = get_param_handle("S_IRS_MODE"..i), nav = get_param_handle("LAMPE_CALAGE_IRS_"..i), att = get_param_handle("LAMPE_CALAGE_IRS_"..i.."_ATT")} end
local function voyants_irs()
	local jus, tous = COURANT:get() > 0.5, ESSAI:get() > 0.5
	for _, c in ipairs(IRS) do
		local m = c.mode:get()
		c.nav:set(jus and (tous or m == 1) and 1 or 0) c.att:set(jus and (tous or m == 2) and 1 or 0)
	end
end

-- Compas de secours, derrière sa trappe du plafond : sans courant ni centrale. La rose flotte (elle suit avec un léger balancement) et se trompe un peu en virage près du nord et du sud, comme un vrai.
local rose, elan, ROSE, ROULIS = nil, 0, get_param_handle("COMPAS_ROSE"), get_param_handle("S_ROULIS")
local function compas(dt, cap_mag)
	local vrai = cap_mag - math.max(-20, math.min(20, deg(ROULIS:get()) * 0.5 * math.cos(math.rad(cap_mag))))
	rose = rose or vrai
	local e = (vrai - rose + 180) % 360 - 180
	if math.abs(e) > 60 then rose, elan, e = vrai, 0, 0 end
	elan = elan + (e * 6 - elan * 2.4) * math.min(dt, 0.1)
	rose = (rose + elan * math.min(dt, 0.1)) % 360
	ROSE:set(rose / 360)
end
function sur_temps(dt)
	voyants_irs()
	if not pret then charger() end
	local x, alt, z = capteurs.getSelfCoordinates()
	local cap = (360 - deg(capteurs.getHeading())) % 360          -- par rapport à la grille du jeu
	local cap_mag = deg(capteurs.getMagneticHeading()) % 360
	compas(dt, cap_mag)
	local ecart = cap_mag - cap                                    -- passe de la grille au nord magnétique

	ecart_mag = (ecart + 180) % 360 - 180
	fms.pas()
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

	-- point visé : choix du pilote, sinon passage automatique avant le point, selon la vitesse et le virage à prendre
	local n, actif = #route, P.ACTIF:get()
	local voulu = P.ACTIF_VOULU:get()
	if voulu ~= 0 and fms.cran(voulu) then P.ACTIF_VOULU:set(0) voulu = 0 end -- page FLIGHT PLAN : choisit une ligne au lieu de changer de point
	if voulu ~= 0 and n > 0 then actif = (actif - 1 + voulu) % n + 1 P.ACTIF_VOULU:set(0) P.DIRECT:set(actif) end
	local w = route[actif]
	local d = w and math.sqrt((w.x - x) ^ 2 + (w.z - z) ^ 2) or 0
	local fait, long_b, cote = le_long(actif, x, z)
	local travers = fait and P.DIRECT:get() ~= actif and fait > long_b and math.abs(cote) < 10 * NM -- dépassé par le travers en suivant la route
	local proche = w and (d < 1.5 * NM or P.DIRECT:get() == actif and d < anticipe(actif, x, z, vs) or P.DIRECT:get() ~= actif and fait and math.abs(cote) < 3 * NM and long_b - fait < anticipe(actif, x, z, vs))
	if w and (proche or travers) and actif < n and not w.piste and vs > 40 and voulu == 0 then
		actif = actif + 1
		w = route[actif]
		d = math.sqrt((w.x - x) ^ 2 + (w.z - z) ^ 2)
	end
	-- NAV engagé loin de la route : droit vers le point, au lieu de couper d'abord vers la ligne. Pas en approche (il faut l'axe de la piste) ni si le pilote a demandé la branche au FMS.
	local nav = get_param_handle("S_FMA_LAT"):get() == "FMS"
	if nav and not en_nav and w and not w.approche and branche_voulue ~= actif then
		local _, _, c = le_long(actif, x, z)
		if c and math.abs(c) > NM then P.DIRECT:set(actif) end
	end
	en_nav = nav
	P.ACTIF:set(actif)

	P.CAP:set(math.rad(cap_mag))
	P.CAP_TXT:set(angle(cap_mag))
	P.ROUTE_SOL:set(math.rad(cap - vers))                          -- angle à l'écran, positif vers la gauche
	P.SOL:set(math.floor(vs * KT + 0.5))
	P.VRAIE:set(math.floor(capteurs.getTrueAirSpeed() * KT + 0.5))
	P.ALT:set(math.floor(capteurs.getBarometricAltitude() * FT / 10 + 0.5) * 10)
	local g = lo_to_geo_coords(x, z)
	if fms.format() > 0.5 then local _, carre, suite = fms.coord.ecrire_mgrs(g.lat, g.lon) P.LAT:set(carre) P.LON:set(suite)
	else P.LAT:set(fms.coord.ecrire_lat(g.lat)) P.LON:set(fms.coord.ecrire_lon(g.lon)) end
	P.ECART_MAG:set((ecart + 180) % 360 - 180)
	ils(dt, x, alt, z, cap)
	pistes(dt, x, alt, z, cap, choisie)
	relief(x, alt, z, cap)
	local maintenant = get_absolute_model_time()
	P.HEURE:set(heure(maintenant))
	local portee = P.PORTEE:get()
	P.PORTEE_DEMI:set(portee / 2)

	P.POINT:set(w and 1 or 0)
	plan(actif, fms.ligne(), x, z, ecart)
	-- VNAV du pilote auto (efm/src/pilote.h) : prochain point qui a une altitude, distance le long de la route.
	-- L'altitude est atteinte un peu avant le point : 1,2 NM pour l'arrondi, plus la distance à laquelle le point suivant est pris. Au seuil d'une piste : juste dessus.
	local k, long = actif, d
	while route[k] and not route[k].alt do
		if route[k + 1] then long = long + math.sqrt((route[k + 1].x - route[k].x) ^ 2 + (route[k + 1].z - route[k].z) ^ 2) end
		k = k + 1
	end
	local v = route[k]
	P.VNAV_OK:set(v and 1 or 0)
	if v then P.VNAV_ALT:set(v.alt * FT) P.VNAV_DIST:set(math.max(0, long - (v.piste and 0 or 1.2 * NM + (k < n and anticipe(k, x, z, vs) or 0)))) end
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
		P.ALT_POINT:set(math.floor((w.alt or 0) * FT / 10 + 0.5) * 10)
		if vs > 15 and d / vs < 36000 then
			local s = d / vs
			P.ARRIVEE:set(heure(maintenant + s))
			P.TEMPS:set(s < 3600 and deux(math.floor(s / 60))..":"..deux(math.floor(s % 60)) or math.floor(s / 3600).."H"..deux(math.floor(s / 60) % 60))
		else P.ARRIVEE:set("--:--") P.TEMPS:set("--:--") end
	end

	get_param_handle("EOP_RTE_N"):set(math.min(n, 40)) -- pour la caméra des postes (place 1 seulement)
	for k = 1, math.min(n, 40) do local e = "EOP_RTE"..k get_param_handle(e.."_X"):set(route[k].x) get_param_handle(e.."_Z"):set(route[k].z) get_param_handle(e.."_NOM"):set(route[k].nom) end
	for k = 1, 8 do -- partagés : la route dans l'image de la caméra, à chaque place (Systems/points_camera.lua)
		local j, r = math.max(1, math.min(actif, n - 7)) + k - 1, "RTC"..k
		local q = route[j]
		get_param_handle(r):set(not q and 0 or j == actif and 2 or 1)
		get_param_handle(r.."_X"):set(q and math.floor(q.x + 0.5) or 0) get_param_handle(r.."_Z"):set(q and math.floor(q.z + 0.5) or 0) get_param_handle(r.."_NOM"):set(q and q.nom or "---")
	end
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
