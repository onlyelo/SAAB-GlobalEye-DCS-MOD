-- Formulaire guidé du FMS : créer ou modifier un point, une case après l'autre. Appelé par Systems/fms.lua, dessiné par la page 17 de Ecrans/systemes.lua.
-- EXEC : contrôle la case puis passe à la suivante, enregistre à la dernière.   CLR : efface une lettre ; case vide : revient à la case d'avant.
-- NAVDATA : change le format de la position, ce qui est déjà rempli est converti.   FPL : abandonne.   Une erreur ne vide jamais une case.
local FT = 3.28084
local CASES = {[0] = {"nom", "lat", "lon", "alt"}, [1] = {"nom", "mgrs", "alt"}}
local NUMERO = {nom = 1, lat = 2, lon = 3, mgrs = 4, alt = 5} -- numéro de la case à l'écran (FMS_CASE)
-- o : route(), chercher(nom) ; C : Systems/fms_coord.lua ; format : paramètre 0 degrés-minutes, 1 MGRS ; fini(f, point), abandon()
return function(o, C, format, fini, abandon)
	local h = {} for _, k in ipairs({"NOM", "LAT", "LON", "MGRS", "ALT"}) do h[k:lower()] = get_param_handle("FMS_V_"..k) h[k:lower()]:set(" ") end
	local h_titre, h_case, h_erreur, h_err, h_neuf = get_param_handle("FMS_TITRE"), get_param_handle("FMS_CASE"), get_param_handle("FMS_ERREUR"), get_param_handle("FMS_ERR"), get_param_handle("FMS_NEUF")
	h_titre:set(" ") h_erreur:set(" ")
	local f -- formulaire en cours : t = textes, lat / lon = position lue, x / z = place exacte si elle n'a pas été retapée
	local M = {}
	local function liste() return CASES[format:get()] or CASES[0] end
	local function case() return liste()[f.i] end
	local function ecrire_position() f.t.lat, f.t.lon, f.t.mgrs = C.ecrire_lat(f.lat), C.ecrire_lon(f.lon), (C.ecrire_mgrs(f.lat, f.lon)) end
	local function placer(x, z) local g = lo_to_geo_coords(x, z) f.lat, f.lon, f.x, f.z = g.lat, g.lon, x, z ecrire_position() end
	local function montrer()
		local c = f and case()
		for k, p in pairs(h) do
			local s = f and f.t[k] or ""
			if k == c then s = "> "..s -- jamais seulement des chiffres : le jeu en ferait un nombre
			elseif k == "alt" and s ~= "" then s = tonumber(s) and s.." FT" or s
			elseif tonumber(s) then s = "> "..s end
			p:set(s == "" and " " or s)
		end
		h_titre:set(f and f.titre or " ") h_case:set(c and NUMERO[c] or 0) h_erreur:set(f and f.erreur or " ") h_err:set(f and f.erreur and 1 or 0) h_neuf:set(f and f.neuf and f.t[c] ~= "" and 1 or 0)
	end
	-- contrôles : rendent nil si la case est bonne, sinon ce qu'il faut corriger
	local controle = {}
	function controle.nom()
		local s = f.t.nom:gsub("^ +", ""):gsub(" +$", "")
		f.t.nom = s
		if s == "" then return "TYPE A NAME, E.G. ALPHA" end
		if not s:find("^%a") then return "NAME MUST START WITH A LETTER" end
		if s:find("[^%w %-]") then return "ONLY LETTERS, DIGITS, SPACE AND -" end
		if #s > 10 then return "NAME: 10 CHARACTERS MAXIMUM" end
		if s == "DEL" or tonumber(s) then return "NAME NOT ALLOWED" end
		for k, w in ipairs(o.route()) do if w.nom == s and w ~= f.w then return "NAME ALREADY USED ON LINE "..k end end
		local b = f.t.lat == "" and f.t.lon == "" and f.t.mgrs == "" and o.chercher(s, true)
		if b then placer(b.x, b.z) f.neuves = true end -- nom connu de la carte : la position est proposée
	end
	local function position(lire, k)
		return function()
			if f.lat and f.lon or k and f[k] then return end -- pas retapée depuis le dernier contrôle
			local tout = C.lire_tout(f.t[case()] or "") -- position complète tapée dans une seule case
			if tout then f.lat, f.lon = tout.lat, tout.lon ecrire_position() return end
			local v, e = lire(f.t[k or "mgrs"])
			if not v then return e end
			if k then f[k] = v f.t[k] = k == "lat" and C.ecrire_lat(v) or C.ecrire_lon(v) else f.lat, f.lon = v.lat, v.lon end
			if f.lat and f.lon then ecrire_position() end
		end
	end
	controle.lat, controle.lon, controle.mgrs = position(C.lire_lat, "lat"), position(C.lire_lon, "lon"), position(C.lire_mgrs)
	function controle.alt() local v, e = M.altitude(f.t.alt) if e then return e end f.alt = v end
	function M.altitude(s) -- en pieds ; vide ou zéro : pas d'altitude
		s = s:gsub(" ", ""):gsub("FT$", "")
		local n = s:match("^FL(%d+)$")
		n = n and tonumber(n) * 100 or s:match("^%d+$") and tonumber(s)
		if s == "" or n == 0 then return nil end
		if not n then return nil, "FEET OR LEVEL: 8000 OR FL180" end
		if n > 51000 then return nil, "51000 FT MAXIMUM" end
		return n
	end
	local function aller(i) f.i = i f.erreur = nil f.neuf = (f.w or f.neuves) and f.t[case()] ~= "" end
	local function valider()
		local i, l = f.i, liste()
		f.erreur = controle[l[i]]()
		if f.erreur then f.neuf = false return end
		while l[i] ~= "alt" and i < #l do i = i + 1 if not (l[i] == "lon" and f.lat and f.lon and not f.w and not f.neuves) then break end end
		if i ~= f.i then return aller(i) end
		for k, c in ipairs(l) do f.i = k f.erreur = controle[c]() if f.erreur then f.neuf = false return end end -- tout est relu avant d'enregistrer
		local x, z = f.x, f.z
		if not x then local p = geo_to_lo_coords(f.lat, f.lon) x, z = p.x, p.z end
		local alt = f.alt and f.alt / FT
		if f.w and f.w.alt and f.t.alt == f.alt0 then alt = f.w.alt end -- pas touchée : pas d'arrondi
		local fait = f
		f = nil
		fini(fait, {nom = fait.t.nom, x = x, z = z, alt = alt})
	end
	local function changer_format()
		local c, un = case(), format:get() > 0.5
		if not (f.lat and f.lon) then -- lit ce qui est tapé, sans rien dire si c'est incomplet
			if un then local p = C.lire_mgrs(f.t.mgrs) if p then f.lat, f.lon = p.lat, p.lon end
			else local a, b = f.lat or C.lire_lat(f.t.lat), f.lon or C.lire_lon(f.t.lon) if a and b then f.lat, f.lon = a, b end end
			if f.lat and f.lon then ecrire_position() end
		end
		format:set(un and 0 or 1)
		aller(c == "nom" and 1 or c == "alt" and #liste() or 2)
	end
	-- ouvre le formulaire. q : titre, k (place dans la route), w (point à modifier), nom (déjà tapé), direct (y aller une fois créé)
	function M.ouvrir(q)
		f = q
		f.t, f.i = {nom = q.nom or "", lat = "", lon = "", mgrs = "", alt = ""}, 1
		if q.w then
			f.t.nom = q.w.nom placer(q.w.x, q.w.z)
			f.t.alt = q.w.alt and string.format("%.0f", q.w.alt * FT) or ""
			f.alt0 = f.t.alt
		end
		aller(1)
		if q.nom then valider() end
		montrer()
	end
	function M.ouvert() return f ~= nil end
	function M.touche(t)
		local c = case()
		if #t == 1 or t == "CLR" then
			local s = f.neuf and "" or f.t[c]
			if t == "CLR" and s == "" and not f.neuf then if f.i > 1 then aller(f.i - 1) f.neuf = false end return montrer() end
			if t == "CLR" then s = s:sub(1, -2) elseif #s < 24 then s = s..t end
			f.t[c], f.neuf, f.erreur = s, false, nil
			if c == "lat" or c == "lon" then f[c], f.x, f.z = nil, nil, nil elseif c == "mgrs" then f.lat, f.lon, f.x, f.z = nil, nil, nil, nil end
		elseif t == "EXEC" or t == "LEGS" then valider()
		elseif t == "NAVDATA" then changer_format()
		elseif t == "FPL" then f = nil abandon()
		elseif t ~= "MSG" then f.erreur = "FINISH WITH EXEC OR CANCEL WITH FPL" end
		montrer()
	end
	montrer()
	return M
end
