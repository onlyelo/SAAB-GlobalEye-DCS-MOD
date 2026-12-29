-- ILS et TACAN choisis dans une liste, depuis le FMS. Appelé par Systems/fms.lua, dessiné par la page 17 de Ecrans/systemes.lua.
-- DEP/ARR : terrains (destination, puis le plus proche) ; EXEC : ses pistes (celle qui convient au vent d'abord) ; EXEC : fréquence, course et points d'approche se règlent seuls.
-- NAV DATA, depuis ces listes : stations TACAN de la plus proche à la plus loin ; EXEC : la règle ; EXEC encore : droit vers elle.
-- Tout vient de la carte chargée : pistes et terrains du module « terrain », balises de beacons.lua. Rien d'inventé : ce qui manque est dit.
local NM, FT, LIGNES = 1852, 3.28084, 10
local TERRAINS, PISTES, ILS, STATIONS, TACAN = 4, 5, 6, 7, 8 -- FMS_VUE
local bon, Terrain = pcall(require, "terrain")
local function propre(s, n) s = tostring(s or ""):sub(1, n or 24):gsub(" +$", "") return s == "" and " " or tonumber(s) and "> "..s or s end -- jamais vide ni seulement des chiffres
local function ecart180(a) return (a + 180) % 360 - 180 end
-- o : route(), actif(), aller(k), inserer(k, w), oter(k), position() x, z, alt, ecart(), angle(a), balises(), points(), regler(ils ou nil), etat_ils(), nom(s, n), dire(m), ouvrir(vue), vue()
return function(o)
	local function h(n) return get_param_handle("FMS_"..n) end
	local function v(n) return get_param_handle(n):get() end
	local cases = {}
	for i = 1, LIGNES do cases[i] = {vu = h("L_VU"..i), a = h("L_A"..i), b = h("L_B"..i), c = h("L_C"..i), d = h("L_D"..i), e = h("L_E"..i)} for _, k in ipairs({"a", "b", "c"}) do cases[i][k]:set(" ") end end
	local h_sel, h_rang, h_titre, h_aide = h("L_SEL"), h("L_RANG"), h("L_TITRE"), h("L_AIDE")
	local E = {} for _, k in ipairs({"TITRE", "RADIO", "SIGNAL", "SUITE", "COTE", "SENS"}) do E[k] = h("E_"..k) E[k]:set(" ") end -- état de l'ILS ou du TACAN réglé
	for _, k in ipairs({"COULEUR", "CRS", "BRG", "DIST", "ECART"}) do E[k] = h("E_"..k) end
	h_rang:set(" ") h_titre:set(" ") h_aide:set(" ")
	local h_crs, h_crs_n = h("CRS"), h("CRS_N") -- course donnée au pilote auto (efm/src/pilote.h) : elle change quand FMS_CRS_N change
	local function course(a) h_crs:set(o.angle(a)) h_crs_n:set(h_crs_n:get() + 1) end
	local M, l, sel, terrain, approche, station, attente = {}, {}, 1, nil, nil, nil, 0

	-- ------------------------------------------------ terrains et pistes
	local terrains, tout, nb_points
	local function numero(cap) local n = math.floor(((cap + o.ecart()) % 360) / 10 + 0.5) return string.format("%02d", n == 0 and 36 or n) end
	local function bout(nom, x1, z1, x2, z2, y) -- une piste vue par celui qui s'y pose : seuil, sens
		local dx, dz = x2 - x1, z2 - z1
		local long = math.sqrt(dx * dx + dz * dz)
		local p = {x = x1, z = z1, y = y, cx = dx / long, cz = dz / long, cap = math.deg(math.atan2(dz, dx)) % 360, long = long}
		local n = tonumber(tostring(nom or ""):match("%d+"))
		p.nom = n and math.abs(ecart180(n * 10 - p.cap - o.ecart())) < 25 and string.format("%02d", n)..(tostring(nom):match("[LRC]$") or "") or numero(p.cap)
		return p
	end
	local function charger()
		terrains = {}
		local config = bon and type(Terrain) == "table" and Terrain.GetTerrainConfig and Terrain.GetTerrainConfig("Airdromes")
		for _, a in pairs(config or {}) do
			local r = a.reference_point
			if r and a.abandoned ~= true then
				local t = {nom = o.nom(tostring(a.display_name or a.names and a.names.en or ""), 16), x = r.x, z = r.y, pistes = {}}
				local lu, liste = pcall(Terrain.getRunwayList, a.roadnet)
				for _, q in pairs(lu and type(liste) == "table" and liste or {}) do
					if q.edge1x and q.edge2x and (q.edge2x - q.edge1x) ^ 2 + (q.edge2y - q.edge1y) ^ 2 > 400 ^ 2 then
						t.pistes[#t.pistes + 1] = bout(q.edge1name, q.edge1x, q.edge1y, q.edge2x, q.edge2y, Terrain.GetHeight(q.edge1x, q.edge1y))
						t.pistes[#t.pistes + 1] = bout(q.edge2name, q.edge2x, q.edge2y, q.edge1x, q.edge1y, Terrain.GetHeight(q.edge2x, q.edge2y))
					end
				end
				if t.nom ~= "" and #t.pistes > 0 then terrains[#terrains + 1] = t end
			end
		end
		for _, b in ipairs(o.balises()) do
			local piste, mieux, pres = nil, 200, nil
			for _, t in ipairs(terrains) do
				local d = math.sqrt((t.x - b.x) ^ 2 + (t.z - b.z) ^ 2)
				if d < 8000 and (not t.balise or t.nom == b.long) and (not pres or d < pres.d) then pres = {d = d, t = t} end
				for _, p in ipairs(t.pistes) do -- la balise est au bout de la piste, dans l'axe
					local dx, dz = b.x - p.x, b.z - p.z
					local devant, cote = dx * p.cx + dz * p.cz, math.abs(-dx * p.cz + dz * p.cx)
					if math.abs(ecart180(b.cap - p.cap)) < 6 and devant > p.long - 600 and devant < p.long + 2500 and cote < mieux then mieux, piste = cote, p end
				end
			end
			if piste then
				piste.ils = b
				for _, t in ipairs(terrains) do for _, p in ipairs(t.pistes) do if p == piste then b.nom = t.nom:sub(1, 10) end end end -- sur certaines cartes la balise n'a pas de nom
			else -- piste absente des données du terrain : tirée de l'ILS lui-même, seuil à 300 m avant l'antenne de pente
				if not pres then pres = {t = {nom = b.long, x = b.x, z = b.z, pistes = {}, balise = true}} terrains[#terrains + 1] = pres.t end
				local d = (b.gx - b.x) * b.cx + (b.gz - b.z) * b.cz - 300
				local x, z = b.x + d * b.cx, b.z + d * b.cz
				local p = bout(nil, x, z, b.x, b.z, b.gy)
				p.ils = b
				pres.t.pistes[#pres.t.pistes + 1] = p
			end
		end
	end
	local function distance(q) local x, z = o.position() return math.sqrt((q.x - x) ^ 2 + (q.z - z) ^ 2) / NM, o.angle(math.deg(math.atan2(q.z - z, q.x - x)) + o.ecart()) end
	local function destination() -- terrain le plus près du dernier point du plan de vol (l'approche ne compte pas), et ce point
		local r, dest, note, fin = o.route(), nil, 1e9, nil
		for k = #r, 1, -1 do if not r[k].approche then fin = r[k] break end end
		for _, t in ipairs(fin and terrains or {}) do local f = math.sqrt((t.x - fin.x) ^ 2 + (t.z - fin.z) ^ 2) if f < note then note, dest = f, t end end
		return dest, note
	end
	local function liste_terrains()
		if not terrains then charger() end
		local dest = destination()
		l = {}
		for i, t in ipairs(terrains) do
			local d, a = distance(t)
			l[i] = {t = t, d = d, a = a}
		end
		table.sort(l, function(a, b) return a.d < b.d end)
		if l[1] then l[1].tag = "NEAREST" end
		for i, q in ipairs(l) do if q.t == dest then q.tag = "DESTINATION" table.insert(l, 1, table.remove(l, i)) break end end
		return #l > 0
	end
	local function vent() return v("S_VENT_DE"), v("S_VENT") end -- magnétique et nœuds, là où est l'avion
	local function liste_pistes(t)
		local de, force = vent()
		l = {}
		for i, p in ipairs(t.pistes) do
			local a = math.rad(de - p.cap - o.ecart())
			local face = force * math.cos(a)
			l[i] = {p = p, face = face, travers = math.abs(force * math.sin(a)), d = distance({x = p.x - 9 * NM * p.cx, z = p.z - 9 * NM * p.cz})}
			l[i].rang = (face < -5 and 1000 or 0) + (p.ils and 0 or 500) - (force >= 3 and face or 0) + l[i].d / 1000 -- vent arrière au-delà de 5 kt en dernier, puis avec ILS, puis face au vent
		end
		table.sort(l, function(a, b) return a.rang < b.rang end)
	end

	-- ------------------------------------------------ réglage
	local function choisir(t, p)
		local r = o.route()
		for k = #r, 1, -1 do if r[k].approche then o.oter(k) end end -- l'approche d'avant
		local k = math.max(1, math.min(o.actif(), #r + 1))
		local x, z = o.position()
		-- terrain marqué DESTINATION : l'approche se met au bout du plan de vol, l'avion garde sa route. Sinon il y va tout droit.
		local dest, ecart = destination()
		local avant, garde = ecart < 5 * NM and #r - 1 or #r, false -- le dernier point est le terrain lui-même : l'approche passe avant lui
		if dest == t and avant >= k then garde, k, x, z = true, avant + 1, r[avant].x, r[avant].z end
		local dx, dz = x - p.x, z - p.z -- d'où l'on arrive : l'avion, ou le dernier point de la route
		local devant, cote, loin = -(dx * p.cx + dz * p.cz), math.abs(-dx * p.cz + dz * p.cx), math.sqrt(dx * dx + dz * dz)
		local id = p.ils and p.ils.id or p.nom
		approche = {t = t, p = p}
		local function axe(nm, nom, ft) approche.fa = approche.fa or nom o.inserer(k, {x = p.x - p.cx * nm * NM, z = p.z - p.cz * nm * NM, alt = p.y + ft / FT, nom = nom, approche = true}) k = k + 1 end
		local premier = k
		if not (devant > NM and devant < 9.5 * NM and cote < devant * 0.1) then -- déjà en finale : pas de détour
			-- premier point dans l'axe : à 25 NM si l'on vient de plus loin, sinon à 15 ; aucun si l'on est déjà devant la piste, entre les deux. Altitudes sous la pente de 3 degrés.
			if loin > 25 * NM then axe(25, "IF "..id, 6000) elseif not (devant > 9.5 * NM and devant < 16 * NM and cote < 5 * NM) then axe(15, "IF "..id, 3500) end
			axe(9, "FA "..id, 2500)
		end
		o.inserer(k, {x = p.x, z = p.z, alt = p.y + 50 / FT, nom = "RW"..p.nom, piste = true, approche = true}) -- 50 ft au seuil
		if not garde then o.aller(premier) end
		o.regler(p.ils)
		course(p.cap + o.ecart())
		o.ouvrir(ILS)
		o.dire((t.nom:sub(1, 10)).." RW"..p.nom..(p.ils and "" or " NO ILS")..(garde and " AFTER ROUTE" or ""))
	end
	local function regler_station(b)
		station = b
		local _, a = distance(b)
		course(a)
		o.ouvrir(TACAN)
	end
	local function liste_stations()
		l = {}
		for _, b in ipairs(o.points()) do if b.canal then local d, a = distance(b) l[#l + 1] = {b = b, d = d, a = a} end end
		table.sort(l, function(a, b) return a.d < b.d end)
		return #l > 0
	end

	-- ------------------------------------------------ écran
	local function remplir()
		local vue, n = o.vue(), #l
		sel = math.max(1, math.min(sel, n))
		local premier = math.max(1, math.min(sel - 4, n - LIGNES + 1))
		h_sel:set(sel - premier + 1)
		h_rang:set(n > LIGNES and "LINES "..premier.."-"..(premier + LIGNES - 1).." OF "..n or " ")
		for i, c in ipairs(cases) do
			local q = l[premier + i - 1]
			c.vu:set(q and 1 or 0)
			if q and vue == TERRAINS then
				local ils = 0
				for _, p in ipairs(q.t.pistes) do if p.ils then ils = ils + 1 end end
				c.a:set(propre(q.t.nom, 16)) c.b:set(ils > 0 and ils.." ILS" or "NO ILS") c.c:set(q.tag or " ") c.d:set(q.d) c.e:set(q.a)
			elseif q and vue == PISTES then
				c.a:set("RW"..q.p.nom) c.b:set(q.p.ils and "ILS "..q.p.ils.id..string.format("  %.2f", q.p.ils.freq) or "NO ILS") c.c:set(premier + i == 2 and "SUGGESTED" or " ") c.d:set(q.face) c.e:set(q.travers)
			elseif q then c.a:set(propre(q.b.id, 6)) c.b:set(propre(q.b.nom, 16)) c.c:set(q.b.canal) c.d:set(q.d) c.e:set(q.a) end
		end
		local de, force = vent()
		h_titre:set(vue == PISTES and terrain.nom.."   CHOOSE A RUNWAY" or vue == STATIONS and "CHOOSE A TACAN STATION" or "CHOOSE AN AIRPORT")
		h_aide:set(vue == STATIONS and "SHIPS AND TANKERS: NOT AVAILABLE" or vue == TERRAINS and " " or force < 3 and "WIND CALM AT AIRCRAFT" or string.format("WIND AT AIRCRAFT %03.0f / %.0f KT", de, force))
	end
	local function montrer_ils()
		local p, i = approche.p, approche.p.ils
		local lat, arme, ver = v("S_FMA_LAT"), v("S_FMA_LAT_ARME") == "LOC", v("S_FMA_VER")
		local etat, d = o.etat_ils(), i and distance(i) or 0 -- 0 rendu à la main, 1 loin, 2 hors du faisceau, 3 reçu
		E.TITRE:set(approche.t.nom.."   RW"..p.nom)
		E.CRS:set(o.angle(p.cap + o.ecart())) E.DIST:set((distance(p)))
		E.RADIO:set(i and string.format("ILS %s   %.2f   NAV 1", i.id, i.freq) or "NO ILS ON THIS RUNWAY")
		local w = o.route()[o.actif()]
		local vers = w and not w.piste and w.nom or approche.fa -- le point que NAV suivra
		local signal, coul, suite = "VISUAL APPROACH ONLY", 1, lat == "FMS" and "FLY THE ROUTE, LAND VISUALLY" or "PRESS NAV, THEN LAND VISUALLY"
		if i and etat == 0 then signal, suite = "NAV 1 WAS CHANGED BY HAND", "PRESS DEP/ARR TO CHOOSE AGAIN"
		elseif i then
			if etat == 3 then signal, coul = "SIGNAL RECEIVED", 2
			elseif etat == 1 then signal = string.format("NO SIGNAL YET: %.0f NM, NEEDS 25", d)
			else signal = "NO SIGNAL YET: NOT IN FRONT OF RUNWAY" end
			if lat == "LOC" and etat == 3 then signal = ver == "GS" and "LOCALIZER AND GLIDE CAPTURED" or "LOCALIZER CAPTURED" end
			suite = lat == "LOC" and (ver == "GS" and "NOTHING: MONITOR AND LAND" or "NOTHING: WAIT FOR THE GLIDE")
				or etat ~= 3 and lat ~= "FMS" and (vers and "PRESS NAV TO FLY TO "..vers or "PRESS NAV") or arme and "NOTHING: APPR ARMED, WILL CAPTURE" or "PRESS APPR"
		end
		if suite:find("^NOTHING") and v("S_AP") < 0.5 then suite = "FOLLOW THE BARS, OR PRESS AP" end
		E.SIGNAL:set(signal) E.COULEUR:set(coul) E.SUITE:set(suite)
	end
	local function montrer_tacan()
		local b = station
		local d, a = distance(b)
		local _, _, alt = o.position()
		local haut = (alt - (b.y or 0)) * FT
		local horizon = math.min(200, 1.23 * (math.sqrt(math.max(0, haut) + 33) + math.sqrt(33))) -- portée optique, comme un vrai TACAN
		local recu = d < horizon
		local w = o.route()[o.actif()]
		local vers = w and math.abs(w.x - b.x) < 1 and math.abs(w.z - b.z) < 1
		E.TITRE:set(propre(b.id, 6)..(b.nom ~= "" and "   "..b.nom:sub(1, 16) or "")) E.RADIO:set("TACAN   CH "..b.canal)
		E.COULEUR:set(recu and 2 or 1)
		E.SIGNAL:set(recu and "SIGNAL RECEIVED" or horizon < 200 and string.format("NO SIGNAL: %.0f NM, %.0f AT THIS ALT", d, horizon) or string.format("NO SIGNAL: %.0f NM, 200 MAXIMUM", d))
		local crs = v("S_CRS_G")
		local e = ecart180(a - crs)
		local vient = math.abs(e) > 90
		if vient then e = ecart180(crs - a - 180) end
		E.CRS:set(crs) E.BRG:set(a) E.DIST:set(math.sqrt(d * d + (haut / FT / NM) ^ 2)) E.ECART:set(math.abs(e))
		E.SENS:set(vient and "FROM" or "TO") E.COTE:set(math.abs(e) < 0.5 and "ON COURSE" or e > 0 and "FLY RIGHT" or "FLY LEFT")
		E.SUITE:set(not vers and "EXEC: DIRECT TO "..propre(b.id, 6) or v("S_FMA_LAT") == "FMS" and "NOTHING: NAV IS FLYING TO IT" or "PRESS NAV TO FLY TO IT")
	end
	local function montrer()
		local vue = o.vue()
		if vue == TERRAINS or vue == PISTES or vue == STATIONS then remplir() elseif vue == ILS then montrer_ils() elseif vue == TACAN then montrer_tacan() end
	end

	-- ------------------------------------------------ touches
	local function aux_terrains() sel = 1 if liste_terrains() then o.ouvrir(TERRAINS) else o.ouvrir(0) o.dire("NO AIRPORT DATA ON THIS MAP") end end
	local function aux_stations() sel = 1 if liste_stations() then o.ouvrir(STATIONS) else o.dire("NO TACAN ON THIS MAP") end end
	local function aux_pistes(t) terrain, sel = t, 1 liste_pistes(t) o.ouvrir(PISTES) end
	function M.ouvrir() if approche then o.ouvrir(ILS) montrer() else aux_terrains() montrer() end end -- DEP/ARR, rien de tapé
	function M.canal(s) -- 53X tapé au clavier : rend vrai si c'est un canal
		local n, xy = s:match("^(%d+)([XY])$")
		if not n then return false end
		local canal = tonumber(n)..xy
		if tonumber(n) < 1 or tonumber(n) > 126 then o.dire("TACAN CHANNEL: 1 TO 126, X OR Y") return true, false end
		liste_stations()
		for _, q in ipairs(l) do if q.b.canal == canal then regler_station(q.b) montrer() return true, true end end
		o.dire("NO STATION ON "..canal..": DEP, NAV DATA")
		return true, false
	end
	function M.nom(s) -- terrain ou indicatif d'ILS tapé : meilleure piste avec ILS. Rend vrai si trouvé
		liste_terrains()
		for _, exact in ipairs({true, false}) do for _, q in ipairs(l) do
			local vu = not exact and #s >= 2 and q.t.nom:sub(1, #s) == s or q.t.nom == s
			for _, p in ipairs(q.t.pistes) do if p.ils and p.ils.id == s then choisir(q.t, p) montrer() return true end end
			if vu then
				local t = q.t
				liste_pistes(t)
				if l[1].p.ils then choisir(t, l[1].p) else local ils = false for _, p in ipairs(t.pistes) do ils = ils or p.ils ~= nil end aux_pistes(t) o.dire(ils and "WIND: NO ILS, CHOOSE A RUNWAY" or "NO ILS HERE: CHOOSE A RUNWAY") end
				montrer()
				return true
			end
		end end
		return false
	end
	function M.touche(t) -- rend vrai si la touche est prise
		local vue = o.vue()
		if vue < TERRAINS then return false end
		if #t == 1 or t == "MENU" or t == "PERF" or t == "LEGS" or t == "VNAV" or t == "MSG" then if #t == 1 then o.ouvrir(0) end return false end
		o.dire()
		if t == "FPL" then o.ouvrir(0)
		elseif t == "CLR" then if vue == PISTES then aux_terrains() else o.ouvrir(0) end
		elseif t == "DEP" then aux_terrains()
		elseif t == "NAVDATA" then if station and vue ~= TACAN and vue ~= STATIONS then o.ouvrir(TACAN) else aux_stations() end
		elseif vue == TERRAINS then aux_pistes(l[sel].t)
		elseif vue == PISTES then choisir(terrain, l[sel].p)
		elseif vue == STATIONS then regler_station(l[sel].b)
		elseif vue == TACAN then
			local r, k = o.route(), nil
			for i, w in ipairs(r) do if math.abs(w.x - station.x) < 1 and math.abs(w.z - station.z) < 1 then k = i end end
			if not k then k = math.max(1, math.min(o.actif(), #r + 1)) o.inserer(k, {x = station.x, z = station.z, nom = propre(station.id ~= "" and station.id or station.nom, 10)}) end
			o.aller(k)
			local _, a = distance(station)
			course(a)
		else o.ouvrir(0) end
		montrer()
		return true
	end
	function M.points() -- balises, plus les terrains de la carte qui n'en ont pas : pour le clavier du FMS
		if not tout or #o.points() ~= nb_points then
			if not terrains then charger() end
			tout, nb_points = {}, #o.points()
			for _, b in ipairs(o.points()) do tout[#tout + 1] = b end
			for _, t in ipairs(terrains) do if not t.balise then tout[#tout + 1] = {id = "", nom = t.nom, x = t.x, z = t.z, terrain = true} end end
		end
		return tout
	end
	function M.cran(k) if #l > 0 and (o.vue() == TERRAINS or o.vue() == PISTES or o.vue() == STATIONS) then sel = (sel - 1 + k) % #l + 1 montrer() end end
	function M.pas() attente = attente + 1 if attente >= 5 then attente = 0 montrer() end end
	return M
end
