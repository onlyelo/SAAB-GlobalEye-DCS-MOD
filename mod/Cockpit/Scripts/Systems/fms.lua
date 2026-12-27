-- Clavier du FMS : ligne de saisie, recherche des points, modification de la route. Appelé par Systems/navigation.lua.
-- Les touches arrivent de Systems/ecrans.lua par une petite file (FMS_T0 à FMS_T15, FMS_N = nombre de touches).
-- Saisies rapides : SENAKI | N4210.50E04224.30 | 38TKM6234567890 | KTS/090/25 ou /090/25 (point, ou avion : relèvement magnétique, distance en NM) | DEL
--   EXEC : aller droit au point (inséré s'il est nouveau)   LEGS : l'ajouter en fin de route   VNAV : altitude du point choisi, en pieds (0 : aucune)
-- ILS et TACAN : DEP/ARR sans rien taper ouvre la liste des terrains (Systems/fms_approche.lua) ; KUTAISI puis DEP/ARR, ou 53X puis EXEC, vont plus vite.
--     NAVDATA : terrain suivant, du plus proche au plus loin
-- Page FLIGHT PLAN, rien de tapé : PAGE PREV / NEXT du pylône choisit une ligne, EXEC ouvre ses actions, LEGS ouvre le formulaire d'un nouveau point.
local TOUCHES = {"MENU", "FPL", "LEGS", "DEP", "PERF", "VNAV", "NAVDATA", "MSG", "CLR", "EXEC", "A", "B", "C", "D", "E", "F", "G", "1", "2", "3", "H", "I", "J", "K", "L", "M", "N", "4", "5", "6",
	"O", "P", "Q", "R", "S", "T", "U", "7", "8", "9", "V", "W", "X", "Y", "Z", "/", " ", "-", "0", "."}
local NM, FT = 1852, 3.28084
local LISTE, ACTIONS, FORMULAIRE, EFFACER, APPROCHE = 0, 1, 2, 3, 4 -- FMS_VUE : ce que montre la page 17 ; 4 et plus : ILS et TACAN
local C = dofile(LockOn_Options.script_path.."Systems/fms_coord.lua")
-- o : route(), actif(), aller(k) : droit vers k, reprendre(k) : rejoindre la route qui mène à k, suivre(k, direct) : le point suivi a changé de numéro, position(), ecart(), balises(), points(), angle(a), nom(s, n), regler(ils), etat_ils()
return function(o)
	local saisie, tour, lu, inconnu = "", 0, nil, nil
	local ligne = nil -- ligne choisie sur la page 17 ; rien : le point actif
	local h_n, h_saisie, h_msg, h_vu, page = get_param_handle("FMS_N"), get_param_handle("FMS_SAISIE"), get_param_handle("FMS_MSG"), get_param_handle("FMS_VU"), get_param_handle("PAGE_BAS")
	local vue, choix, format, h_pos = get_param_handle("FMS_VUE"), get_param_handle("FMS_CHOIX"), get_param_handle("FMS_FORMAT"), get_param_handle("FPL_POS")
	vue:set(LISTE) choix:set(1) format:set(0) h_pos:set(" ")
	local message, passe = false, nil
	local function dire(m) message = m ~= nil passe = m or passe h_msg:set(m or " ") end
	local function montrer() h_saisie:set("> "..saisie) h_vu:set((saisie ~= "" or message) and 1 or 0) end -- jamais seulement des chiffres : le jeu en ferait un nombre
	dire() montrer()
	local function choisie() local n = #o.route() return n > 0 and math.max(1, math.min(ligne or o.actif(), n)) or nil end
	-- toute la route se modifie par ces deux fonctions : le point suivi reste le même, sauf s'il est effacé
	local function inserer(k, w)
		local a = o.actif()
		table.insert(o.route(), k, w)
		if ligne and k <= ligne then ligne = ligne + 1 end
		if #o.route() == 1 then o.aller(1) elseif k <= a then o.suivre(a + 1, k == a) end -- juste avant le point suivi : l'axe partirait du nouveau point, on continue tout droit
	end
	local function oter(k)
		local r, a = o.route(), o.actif()
		local nom = table.remove(r, k).nom
		if ligne then ligne = #r > 0 and math.min(k < ligne and ligne - 1 or ligne, #r) or nil end
		if #r == 0 then o.aller(0) elseif k == a then o.aller(math.min(a, #r)) elseif k < a then o.suivre(a - 1, k == a - 1) end
		return nom
	end
	local function deplacer(k, sens) -- la ligne monte ou descend d'un rang ; le point suivi reste le même
		local r, a, v = o.route(), o.actif(), k + sens
		if v < 1 or v > #r then return dire(r[k].nom..(sens < 0 and " IS ALREADY FIRST" or " IS ALREADY LAST")) end
		local cible, avant = r[a], r[a - 1]
		r[k], r[v] = r[v], r[k]
		ligne = v
		for i, w in ipairs(r) do if w == cible then o.suivre(i, r[i - 1] ~= avant) end end -- branche changée : droit vers le point suivi, sans crochet
		dire(r[v].nom..(sens < 0 and " MOVED UP" or " MOVED DOWN"))
	end
	local function retirer(k) dire(oter(k).." DELETED") end
	local function nom_libre(base)
		local n = 1
		while true do
			local nom, pris = base..string.format("%02d", n), false
			for _, w in ipairs(o.route()) do if w.nom == nom then pris = true end end
			if not pris then return nom end
			n = n + 1
		end
	end
	local app -- ILS et TACAN
	local function chercher(s, exact) -- point de la route, puis balises et terrains : nom exact, sinon début du nom ; le plus proche
		if not exact then for k, w in ipairs(o.route()) do if w.nom == s then return w, k end end end
		local x, z = o.position()
		local mieux, note
		for _, b in ipairs(app.points()) do
			local r = (b.id == s or b.nom == s) and 0 or not exact and #s >= 3 and b.nom:sub(1, #s) == s and 1e7 or nil
			if r then
				local n = r + math.sqrt((b.x - x) ^ 2 + (b.z - z) ^ 2)
				if not note or n < note then mieux, note = b, n end
			end
		end
		if mieux then return {x = mieux.x, z = mieux.z, nom = (mieux.id == s and mieux.id or mieux.nom):sub(1, 10)} end
	end
	local function lire(s)
		local g, e = C.lire_tout(s)
		if g then local p = geo_to_lo_coords(g.lat, g.lon) return {x = p.x, z = p.z, nom = nom_libre("LL")} end
		local w, k = chercher(s)
		if w then return w, k end
		if e then return nil, e end
		if s:find("^[NS] ?%d%d") then return nil, "ADD LONGITUDE: E 042 24.30" end
		local base, cap, dist = s:match("^(.-)/(%d+)/(%d+%.?%d*)$")
		if base then
			cap, dist = tonumber(cap), tonumber(dist)
			if cap > 360 then return nil, "HEADING: 360 MAXIMUM" elseif dist > 999 then return nil, "DISTANCE: 999 NM MAXIMUM" end
			local x, z = o.position()
			if base ~= "" then
				local b = chercher(base)
				if not b then return nil, base:sub(1, 10).." UNKNOWN: CHECK THE NAME" end
				x, z = b.x, b.z
			end
			local a = math.rad(cap - o.ecart())
			return {x = x + math.cos(a) * dist * NM, z = z + math.sin(a) * dist * NM, nom = nom_libre("PBD")}
		end
		if s:find("/") then return nil, "USE NAME/HEADING/NM: KTS/090/25" end
		inconnu = s
		return nil
	end
	local function direct(w, k)
		if not k then k = math.max(1, math.min(o.actif(), #o.route() + 1)) inserer(k, w) end
		o.aller(k)
		ligne = nil
		dire("DIRECT "..w.nom)
	end
	app = dofile(LockOn_Options.script_path.."Systems/fms_approche.lua")({route = o.route, actif = o.actif, aller = o.aller, inserer = inserer, oter = oter, position = o.position, ecart = o.ecart, angle = o.angle, balises = o.balises, points = o.points,
		regler = o.regler, etat_ils = o.etat_ils, nom = o.nom, dire = dire, ouvrir = function(n) ligne = nil page:set(17) vue:set(n) end, vue = function() return vue:get() end})
	local function terrain()
		local x, z = o.position()
		local vus, l = {}, {}
		for _, b in ipairs(app.points()) do
			local d = math.sqrt((b.x - x) ^ 2 + (b.z - z) ^ 2)
			if b.terrain then
				if not vus[b.nom] then vus[b.nom] = {nom = b.nom, d = d, b = b} l[#l + 1] = vus[b.nom]
				elseif d < vus[b.nom].d then vus[b.nom].d, vus[b.nom].b = d, b end
			end
		end
		if #l == 0 then return dire("NO AIRPORT LIST ON THIS MAP") end
		table.sort(l, function(a, b) return a.d < b.d end)
		tour = tour % #l + 1
		local q = l[tour]
		saisie = q.nom:sub(1, 18)
		dire(string.format("%.0f NM  %03.0f DEG", q.d / NM, o.angle(math.deg(math.atan2(q.b.z - z, q.b.x - x)) + o.ecart())))
	end
	local form = dofile(LockOn_Options.script_path.."Systems/fms_formulaire.lua")({route = o.route, chercher = chercher}, C, format, function(f, w)
		vue:set(LISTE)
		if f.w then -- modifié sur place
			local bouge, a = f.w.x ~= w.x or f.w.z ~= w.z, o.actif()
			for _, c in ipairs({"nom", "x", "z", "alt"}) do f.w[c] = w[c] end
			if bouge then f.w.piste = nil if f.k == a or f.k == a - 1 then o.suivre(a, true) end end
			return dire(w.nom.." SAVED")
		end
		inserer(f.k, w)
		ligne = f.k
		if f.direct then o.aller(f.k) return dire("DIRECT "..w.nom) end
		dire(w.nom..(f.k < o.actif() and " ADDED, STILL TO "..o.route()[o.actif()].nom or " ADDED")) -- placé avant le point suivi : il ne sera pas survolé
	end, function() vue:set(LISTE) dire("CANCELLED") end)
	local function nouveau(k, titre, nom, vite) saisie = "" dire() page:set(17) vue:set(FORMULAIRE) form.ouvrir({k = k, titre = titre, nom = nom, direct = vite}) end
	local function agir(n)
		local k = choisie()
		local w = o.route()[k]
		vue:set(LISTE)
		if n == 1 then nouveau(k + 1, "NEW WAYPOINT AFTER "..w.nom)
		elseif n == 2 then nouveau(k, "NEW WAYPOINT BEFORE "..w.nom)
		elseif n == 3 then dire() vue:set(FORMULAIRE) form.ouvrir({k = k, titre = "EDIT "..w.nom, w = w})
		elseif n == 4 then vue:set(EFFACER)
		elseif n == 5 then direct(w, k)
		elseif n == 6 then -- le pilote engage lui-même NAV
			local branche = o.reprendre(k)
			ligne = nil
			local engage = get_param_handle("S_FMA_LAT"):get() == "FMS"
			dire((branche and "ROUTE TO " or "DIRECT ")..w.nom..(branche and "" or ", THEN ROUTE")..(engage and "" or ": PRESS NAV"))
		elseif n == 7 or n == 8 then deplacer(k, n == 7 and -1 or 1) vue:set(ACTIONS) -- le menu reste ouvert : EXEC encore pour un rang de plus
		else format:set(1 - format:get()) dire(format:get() > 0.5 and "POSITIONS IN MGRS" or "POSITIONS IN DEGREES, MINUTES") end
	end
	local function touche(t)
		if t ~= "NAVDATA" then tour = 0 end
		local v = vue:get()
		if v == FORMULAIRE and (page:get() == 17 or #t == 1) and t ~= "MENU" and t ~= "PERF" then
			page:set(17)
			return form.touche(t)
		elseif v == ACTIONS then
			local n = tonumber(t)
			if n and n >= 1 and n <= 9 then choix:set(n) return agir(n) elseif t == "EXEC" then return agir(choix:get()) end
			vue:set(LISTE)
			if t == "CLR" or t == "FPL" or n then return end
		elseif v == EFFACER then
			if t == "EXEC" then vue:set(LISTE) return retirer(choisie()) end
			if t == "CLR" or t == "FPL" then vue:set(LISTE) return dire("NOT DELETED") end
			if t ~= "MENU" and t ~= "PERF" then return end
		end
		if v >= APPROCHE and app.touche(t) then return end
		if #t == 1 then
			if message then dire() end
			inconnu = nil
			if #saisie < 22 then saisie = saisie..t end
			if page:get() ~= 0 and page:get() ~= 17 then page:set(17) end -- la saisie doit se voir
			return
		end
		local s = saisie:gsub("^ +", ""):gsub(" +$", "")
		if t == "MSG" then if message then dire() else local p = passe dire(p or "NO MESSAGE") passe = p end -- rappelle le dernier message, un second appui l'efface
		elseif t == "CLR" then inconnu = nil if message then dire() else saisie = saisie:sub(1, -2) end
		elseif t == "MENU" then page:set(0)
		elseif t == "FPL" then page:set(page:get() == 17 and 0 or 17)
		elseif t == "PERF" then page:set(page:get() == 1 and 0 or 1)
		elseif t == "NAVDATA" then terrain()
		elseif t == "DEP" then
			if s == "" then dire() return app.ouvrir() end
			local canal, bon = app.canal(s)
			if canal and bon or not canal and app.nom(s) then saisie = "" elseif not canal then dire("UNKNOWN AIRPORT: CLR, THEN DEP/ARR") end
		elseif t == "VNAV" then
			local w, ft, e = o.route()[choisie()], form.altitude(s)
			if s == "" then dire("TYPE FEET FIRST, E.G. 8000")
			elseif e then dire(e)
			elseif not w then dire("NO WAYPOINT IN THE ROUTE")
			else w.alt = ft and ft / FT saisie = "" dire(w.nom..(ft and string.format(" %.0f FT", ft) or " NO ALTITUDE")) end
		elseif t == "EXEC" or t == "LEGS" then
			local r = o.route()
			if s == "" then
				if page:get() ~= 17 then return dire("TYPE A NAME, OR PRESS FPL") end
				if t == "LEGS" or #r == 0 then return nouveau(#r + 1, #r == 0 and "NEW WAYPOINT" or "NEW WAYPOINT AT END OF ROUTE") end
				dire() choix:set(1) vue:set(ACTIONS)
				return
			end
			if s == "DEL" then
				saisie = ""
				if #r == 0 then return dire("NO WAYPOINT IN THE ROUTE") end
				return retirer(choisie())
			end
			local canal, bon = app.canal(s) -- 53X : TACAN
			if canal then if bon then saisie = "" end return end
			if inconnu == s then -- second appui sur un nom inconnu : on le crée
				inconnu = nil
				if t == "LEGS" or #r == 0 then return nouveau(#r + 1, "NEW WAYPOINT AT END OF ROUTE", s) end
				return nouveau(math.max(1, math.min(o.actif(), #r + 1)), "NEW WAYPOINT, THEN DIRECT TO IT", s, true)
			end
			local w, k = lire(s)
			if not w then return dire(k or "UNKNOWN: "..t.." AGAIN TO CREATE") end -- la saisie reste, pour la corriger
			saisie = ""
			if t == "EXEC" then direct(w, k)
			else inserer(#r + 1, {x = w.x, z = w.z, alt = w.alt, nom = w.nom}) dire(w.nom.." ADDED") end
		end
	end
	local vu_x, vu_z, vu_f, vu_nom
	local M = {coord = C, ligne = choisie}
	function M.format() return format:get() end
	-- PAGE PREV / NEXT du pylône : rend vrai si la page FLIGHT PLAN s'en sert
	function M.cran(k)
		if page:get() ~= 17 then return false end
		local v, n = vue:get(), #o.route()
		if v == ACTIONS then choix:set((choix:get() - 1 + k) % 9 + 1)
		elseif v >= APPROCHE then app.cran(k)
		elseif v == LISTE and n > 0 then ligne = (choisie() - 1 + k) % n + 1 end
		return true
	end
	function M.pas()
		local n = h_n:get()
		if not lu then lu = n end
		if n ~= lu then
			for i = math.max(lu + 1, n - 15), n do
				local t = TOUCHES[get_param_handle("FMS_T"..(i % 16)):get()]
				if t then touche(t) end
			end
			lu = n
			montrer()
		end
		if page:get() ~= 17 then ligne = nil if vue:get() ~= FORMULAIRE then vue:set(LISTE) end end -- ailleurs, tout s'applique au point actif
		app.pas()
		local w, f = o.route()[choisie()], format:get()
		if not w then if vu_x then vu_x = nil h_pos:set(" ") end
		elseif w.x ~= vu_x or w.z ~= vu_z or f ~= vu_f or w.nom ~= vu_nom then
			vu_x, vu_z, vu_f, vu_nom = w.x, w.z, f, w.nom
			local g = lo_to_geo_coords(w.x, w.z)
			h_pos:set(w.nom.."   "..(f > 0.5 and (C.ecrire_mgrs(g.lat, g.lon)) or C.ecrire_lat(g.lat).."  "..C.ecrire_lon(g.lon)))
		end
	end
	return M
end
