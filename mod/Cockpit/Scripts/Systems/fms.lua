-- Clavier du FMS : ligne de saisie, recherche des points, modification de la route. Appelé par Systems/navigation.lua.
-- Les touches arrivent de Systems/ecrans.lua par une petite file (FMS_T0 à FMS_T15, FMS_N = nombre de touches).
-- Saisies : SENAKI | N4210.50E04224.30 | KTS/090/25 ou /090/25 (point, ou avion : relèvement magnétique, distance en NM) | DEL
--   EXEC : aller droit au point (inséré s'il est nouveau)   LEGS : l'ajouter en fin de route   VNAV : altitude du point actif, en pieds
--   DEP/ARR : approche ILS (piste saisie, sinon la plus proche)   NAVDATA : terrain suivant, du plus proche au plus loin
local TOUCHES = {"MENU", "FPL", "LEGS", "DEP", "PERF", "VNAV", "NAVDATA", "MSG", "CLR", "EXEC", "A", "B", "C", "D", "E", "F", "G", "1", "2", "3", "H", "I", "J", "K", "L", "M", "N", "4", "5", "6",
	"O", "P", "Q", "R", "S", "T", "U", "7", "8", "9", "V", "W", "X", "Y", "Z", "/", " ", "-", "0", "."}
local NM, FT = 1852, 3.28084
-- o : route(), actif(), aller(k), position(), ecart(), balises(), ils(), points() , majuscules(s), angle(a)
return function(o)
	local saisie, tour, lu = "", 0, nil
	local h_n, h_saisie, h_msg, h_vu, page = get_param_handle("FMS_N"), get_param_handle("FMS_SAISIE"), get_param_handle("FMS_MSG"), get_param_handle("FMS_VU"), get_param_handle("PAGE_BAS")
	local message, passe = false, nil
	local function dire(m) message = m ~= nil passe = m or passe h_msg:set(m or " ") end
	local function montrer() h_saisie:set("> "..saisie) h_vu:set((saisie ~= "" or message) and 1 or 0) end -- jamais seulement des chiffres : le jeu en ferait un nombre
	dire() montrer()
	local function nom_libre(base)
		local n = 1
		while true do
			local nom, pris = base..string.format("%02d", n), false
			for _, w in ipairs(o.route()) do if w.nom == nom then pris = true end end
			if not pris then return nom end
			n = n + 1
		end
	end
	local function chercher(s) -- point de la route, puis balises et terrains : nom exact, sinon début du nom ; le plus proche
		for k, w in ipairs(o.route()) do if w.nom == s then return w, k end end
		local x, z = o.position()
		local mieux, note
		for _, b in ipairs(o.points()) do
			local r = (b.id == s or b.nom == s) and 0 or #s >= 3 and b.nom:sub(1, #s) == s and 1e7 or nil
			if r then
				local n = r + math.sqrt((b.x - x) ^ 2 + (b.z - z) ^ 2)
				if not note or n < note then mieux, note = b, n end
			end
		end
		if mieux then return {x = mieux.x, z = mieux.z, alt = 0, nom = (mieux.id == s and mieux.id or mieux.nom):sub(1, 10)} end
	end
	local function lire(s)
		local serre = s:gsub(" ", "")
		local ns, d1, m1, ew, d2, m2 = serre:match("^([NS])(%d%d)(%d%d%.?%d*)/?([EW])(%d%d%d)(%d%d%.?%d*)$")
		if ns then
			d1, m1, d2, m2 = tonumber(d1), tonumber(m1), tonumber(d2), tonumber(m2)
			if d1 > 89 or m1 >= 60 or d2 > 179 or m2 >= 60 then return nil, "FORMAT ERROR" end
			local p = geo_to_lo_coords((d1 + m1 / 60) * (ns == "S" and -1 or 1), (d2 + m2 / 60) * (ew == "W" and -1 or 1))
			return {x = p.x, z = p.z, alt = 0, nom = nom_libre("LL")}
		end
		local base, cap, dist = s:match("^(.-)/(%d+)/(%d+%.?%d*)$")
		if base then
			cap, dist = tonumber(cap), tonumber(dist)
			if cap > 360 or dist > 999 then return nil, "FORMAT ERROR" end
			local x, z = o.position()
			if base ~= "" then
				local b = chercher(base)
				if not b then return nil, "NOT IN DATABASE" end
				x, z = b.x, b.z
			end
			local a = math.rad(cap - o.ecart())
			return {x = x + math.cos(a) * dist * NM, z = z + math.sin(a) * dist * NM, alt = 0, nom = nom_libre("PBD")}
		end
		if s:find("/") then return nil, "FORMAT ERROR" end
		local w, k = chercher(s)
		if not w then return nil, "NOT IN DATABASE" end
		return w, k
	end
	local function direct(w, k)
		local r = o.route()
		if not k then k = math.max(1, math.min(o.actif(), #r + 1)) table.insert(r, k, w) end
		o.aller(k)
		dire("DIRECT "..w.nom)
	end
	local function approche(s)
		local x, z = o.position()
		local b, note = nil, nil
		if s == "" then b = o.ils() end
		if not b then for _, q in ipairs(o.balises()) do
			if s == "" or q.id == s or q.nom:sub(1, #s) == s then
				local n = math.sqrt((q.x - x) ^ 2 + (q.z - z) ^ 2)
				if not note or n < note then b, note = q, n end
			end
		end end
		if not b then return dire("NO ILS FOUND") end
		local r, k = o.route(), math.max(1, math.min(o.actif(), #o.route() + 1))
		local piste = math.floor(((b.cap + o.ecart()) % 360) / 10 + 0.5)
		piste = "RW"..string.format("%02d", piste == 0 and 36 or piste)
		table.insert(r, k, {x = b.gx - b.cx * 9 * NM, z = b.gz - b.cz * 9 * NM, alt = b.gy + 2500 / FT, nom = "FA "..b.id})
		table.insert(r, k + 1, {x = b.gx, z = b.gz, alt = b.gy, nom = piste})
		o.aller(k)
		saisie = ""
		dire((b.nom:sub(1, 10)).." "..piste)
	end
	local function terrain()
		local x, z = o.position()
		local vus, l = {}, {}
		for _, b in ipairs(o.points()) do
			local d = math.sqrt((b.x - x) ^ 2 + (b.z - z) ^ 2)
			if b.terrain then
				if not vus[b.nom] then vus[b.nom] = {nom = b.nom, d = d, b = b} l[#l + 1] = vus[b.nom]
				elseif d < vus[b.nom].d then vus[b.nom].d, vus[b.nom].b = d, b end
			end
		end
		if #l == 0 then return dire("NO DATABASE") end
		table.sort(l, function(a, b) return a.d < b.d end)
		tour = tour % #l + 1
		local q = l[tour]
		saisie = q.nom:sub(1, 18)
		dire(string.format("%.0f NM  %03.0f DEG", q.d / NM, o.angle(math.deg(math.atan2(q.b.z - z, q.b.x - x)) + o.ecart())))
	end
	local function touche(t)
		if t ~= "NAVDATA" then tour = 0 end
		if #t == 1 then
			if message then dire() end
			if #saisie < 22 then saisie = saisie..t end
			if page:get() ~= 0 and page:get() ~= 17 then page:set(17) end -- la saisie doit se voir
			return
		end
		local s = saisie:gsub("^ +", ""):gsub(" +$", "")
		if t == "MSG" then if message then dire() else local p = passe dire(p or "NO MESSAGE") passe = p end -- rappelle le dernier message, un second appui l'efface
		elseif t == "CLR" then if message then dire() else saisie = saisie:sub(1, -2) end
		elseif t == "MENU" then page:set(0)
		elseif t == "FPL" then page:set(page:get() == 17 and 0 or 17)
		elseif t == "PERF" then page:set(page:get() == 1 and 0 or 1)
		elseif t == "NAVDATA" then terrain()
		elseif t == "DEP" then approche(s)
		elseif t == "VNAV" then
			local w, v = o.route()[o.actif()], tonumber(s)
			if not v or v < 0 or v > 51000 then dire("ENTER ALTITUDE FT")
			elseif not w then dire("NO WAYPOINT")
			else w.alt = v / FT saisie = "" dire(w.nom.." "..string.format("%.0f", v).." FT") end
		elseif t == "EXEC" or t == "LEGS" then
			local r, a = o.route(), o.actif()
			if s == "" then return dire("ENTER WAYPOINT") end
			if s == "DEL" then
				saisie = ""
				if not r[a] then return dire("NO WAYPOINT") end
				local nom = table.remove(r, a).nom
				if #r > 0 then o.aller(math.min(a, #r)) else o.aller(0) end
				return dire(nom.." DELETED")
			end
			local w, k = lire(s)
			if not w then return dire(k) end -- la saisie reste, pour la corriger
			saisie = ""
			if t == "EXEC" then direct(w, k)
			else
				r[#r + 1] = {x = w.x, z = w.z, alt = w.alt, nom = w.nom}
				if #r == 1 then o.aller(1) end
				dire(w.nom.." ADDED")
			end
		end
	end
	return function()
		local n = h_n:get()
		if not lu then lu = n end
		if n == lu then return end
		for i = math.max(lu + 1, n - 15), n do
			local t = TOUCHES[get_param_handle("FMS_T"..(i % 16)):get()]
			if t then touche(t) end
		end
		lu = n
		montrer()
	end
end
