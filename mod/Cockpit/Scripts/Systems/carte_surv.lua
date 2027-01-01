-- Carte des postes arrière (pages SURV, SURFACE, ESM et LINK 16) : nord en haut, zoom, déplacement libre, étiquettes, traînées, lignes vers les hostiles, route, villes et terrains.
-- Chargé par Systems/operateurs.lua, qui lui prête ses fonctions (table O). Dessiné par Ecrans/carte_surv.lua. Page CAMERA, écran du radar du sol et répétiteur des pilotes : ailleurs.
-- Choix de chaque poste, partagés : OPSi_LIB (0 : l'avion reste au centre, 1 : centre fixe OPSi_GX, OPSi_GZ, grille du jeu en mètres), OPSi_MASQ (sortes cachées, somme de 1 inconnu, 2 ami, 4 hostile, 8 neutre, 16 navire, 32 véhicule),
--   OPSi_ETIQ (0 rien, 1 noms, 2 noms et altitudes), OPSi_TRAI, OPSi_LIGN (0 rien, 1 piste choisie, 2 et tous les hostiles), OPSi_RTEV, OPSi_GRIL, OPSi_DETA, OPSi_PANN (1 : panneau de droite caché), OPSi_BAND (1 : bandeau audio ouvert).
return function(O)
	local M = {TRACES = 72, ROUGES = 8, VILLES = 14, TERRAINS = 10, COURBE = 9}
	local h, lire, mettre, dire, page, OP = O.h, O.lire_param, O.mettre, O.dire, O.page, O.OP
	local floor, abs, sqrt, rad, deg, sin, cos, atan2, max, min = math.floor, math.abs, math.sqrt, math.rad, math.deg, math.sin, math.cos, math.atan2, math.max, math.min
	local NM, S = 1852, OP.surv
	local DEPART = {LIB = 0, GX = 0, GZ = 0, MASQ = 0, ETIQ = 2, TRAI = 1, LIGN = 2, RTEV = 1, GRIL = 1, DETA = 1, PANN = 0, BAND = 0}
	local function p(i, n) return "OPS"..i.."_"..n end
	local temps = 0

	-- ------------------------------------------------------------ vue
	function M.active(i, pg) pg = pg or page[i] return i and i < 6 and (pg == 1 or pg == 2 and lire(p(i, "SOL")) < 0.5 or pg == 3 or pg == 5) or false end
	local function conv() return rad(lire("PST_CONV")) end
	local function vers_grille(e, n) local c, s = cos(conv()), sin(conv()) return e * s + n * c, e * c - n * s end -- est et nord vrais vers la grille : x (nord), z (est)
	local function centre(i) if lire(p(i, "LIB")) > 0.5 then return lire(p(i, "GX")), lire(p(i, "GZ")) end return O.ici() end
	local function echelle(i) return S.h / (max(1, lire(p(i, "PORTEE"))) * NM) end -- pixels par mètre
	local function droite(i) return lire(p(i, "PANN")) > 0.5 and S.large or S.l end
	-- comme vue_poste : place de l'avion, longueur de la portée, direction du nez comptée depuis le haut, bords {gauche, haut et bas, droite} depuis le centre
	function M.vue(i)
		local x, z = O.ici()
		local gx, gz = centre(i)
		local k = echelle(i)
		return (z - gz) * k, -(x - gx) * k, S.h, O.cap() - lire("PST_CONV"), {S.l, S.h, droite(i)}
	end
	M.vers_monde = O.vers_monde -- pour les essais
	function M.dedans(b, x, y) return x > -b[1] and x < b[3] and abs(y) < b[2] end

	-- ------------------------------------------------------------ déplacement
	local function poser_centre(i, x, z)
		h(p(i, "GX")):set(floor(x + 0.5)) h(p(i, "GZ")):set(floor(z + 0.5)) h(p(i, "LIB")):set(1)
	end
	function M.moi(i) O.changer_vue(i, function() h(p(i, "LIB")):set(0) end) dire(i, "MAP CENTERED ON US") end
	function M.vers(i, e, n) -- point en mètres vrais depuis l'avion
		local x, z = O.ici()
		local dx, dz = vers_grille(e, n)
		O.changer_vue(i, function() poser_centre(i, x + dx, z + dz) end)
	end
	function M.point(i) -- le curseur, sinon la piste choisie
		O.recevoir()
		if lire(p(i, "CUR")) > 0.5 then M.vers(i, O.vers_monde(i, lire(p(i, "CX")), lire(p(i, "CY")))) return dire(i, "MAP CENTERED ON CURSOR") end
		local q = O.trouver(lire(p(i, "SEL")))
		if not q then return dire(i, "SELECT A TRACK OR TOUCH THE MAP") end
		M.vers(i, q.X, q.Y) dire(i, "MAP CENTERED ON TRK "..q.NUM)
	end
	function M.glisser(i, px, py) -- la vue part de tant de pixels, à droite et vers le bas ; le curseur garde sa place à l'écran
		local x, z = centre(i)
		local k = echelle(i)
		poser_centre(i, x - py / k, z + px / k)
	end
	local function pas(dx, dy) return function(i) if M.active(i) then O.recevoir() O.changer_vue(i, function() M.glisser(i, dx * S.h / 2, dy * S.h / 2) end) end end end

	-- ------------------------------------------------------------ réglages
	local function tourne(nom, titre, noms) return function(i)
		local v = (lire(p(i, nom)) + 1) % #noms
		h(p(i, nom)):set(v) dire(i, titre.." "..noms[v + 1])
	end end
	local OUI = {"OFF", "ON"}
	local function filtre(bit, nom) return function(i)
		local m = lire(p(i, "MASQ"))
		local cache = floor(m / bit) % 2 == 1
		h(p(i, "MASQ")):set(cache and m - bit or m + bit) dire(i, nom..(cache and " SHOWN" or " HIDDEN"))
	end end
	M.ORDRES = { -- à partir de 73 dans la table des ordres directs
		M.moi, M.point, tourne("ETIQ", "LABELS", {"OFF", "NAMES", "FULL"}), tourne("TRAI", "TRAILS", OUI), tourne("LIGN", "LINES", {"OFF", "TRACK", "HOSTILE"}), tourne("RTEV", "ROUTE", OUI), tourne("GRIL", "GRID", OUI), tourne("DETA", "TOWNS AND AIRFIELDS", OUI),
		pas(0, -1), pas(0, 1), pas(1, 0), pas(-1, 0),
		filtre(4, "HOSTILE"), filtre(2, "FRIEND"), filtre(1, "UNKNOWN"), filtre(8, "NEUTRAL"), filtre(16, "SEA"), filtre(32, "GROUND"),
		function(i) h(p(i, "PANN")):set(1 - lire(p(i, "PANN"))) end, function(i) h(p(i, "BAND")):set(1 - lire(p(i, "BAND"))) end,
		function(i) -- hostile suivant, du plus proche au plus loin
			O.recevoir()
			local l, k = {}, 0
			for _, q in ipairs(O.de_page(page[i], i)) do if q.id == 3 then l[#l + 1] = q if q.NUM == lire(p(i, "SEL")) then k = #l end end end
			if #l == 0 then return dire(i, "NO HOSTILE TRACK") end
			local q = l[k % #l + 1]
			h(p(i, "SEL")):set(q.NUM) dire(i, "HOSTILE TRK "..q.NUM)
			if M.active(i) and not O.placer(q, page[i], max(1, lire(p(i, "PORTEE"))), nil, i) then M.vers(i, q.X, q.Y) end
		end,
		function(i) O.referencer(i) end,
	}
	function M.cachee(i, q) -- page SURV : sorte cachée par ce poste
		local m = lire(p(i, "MASQ"))
		if m == 0 then return false end
		return floor(m / ({1, 2, 4, 8})[q.id]) % 2 == 1 or q.CAT == 2 and floor(m / 16) % 2 == 1 or q.CAT == 3 and floor(m / 32) % 2 == 1
	end

	-- ------------------------------------------------------------ mémoire des pistes : traînées et courbe d'altitude
	local PAS_T, GARDE, passe, prochain = 10, 31, {}, 0
	function M.temps(dt, pistes)
		temps = temps + dt
		if temps < prochain then return end
		prochain = temps + PAS_T
		local x, z = O.ici()
		for _, q in ipairs(pistes) do
			local f = passe[q.NUM]
			if not f then f = {} passe[q.NUM] = f end
			local dx, dz = vers_grille(q.X, q.Y)
			table.insert(f, 1, {x + dx, z + dz, q.ALT, q.dist})
			f[GARDE + 1], f.vu = nil, temps
		end
		for n, f in pairs(passe) do if temps - f.vu > 45 then passe[n] = nil end end
	end

	-- ------------------------------------------------------------ villes et terrains
	local terrains
	local function charger()
		terrains = {}
		local bon, T = pcall(require, "terrain")
		local lu, config = pcall(function() return T.GetTerrainConfig("Airdromes") end)
		for _, a in pairs(bon and lu and type(config) == "table" and config or {}) do
			local r = a.reference_point
			local nom = O.texte(tostring(a.display_name or a.names and a.names.en or ""), 14)
			if r and a.abandoned ~= true and nom ~= "---" then terrains[#terrains + 1] = {nom, r.x, r.y} end
		end
		table.sort(terrains, function(a, b) return a[1] < b[1] end)
	end
	local villes = {}
	pcall(function() dofile(LockOn_Options.script_path.."cartes/fond_"..get_terrain_related_data("name")..".lua") end)
	for _, v in ipairs(FOND_NB and FOND_NB.villes or {}) do villes[#villes + 1] = {O.texte(v[1], 14), v[2] * 1000, v[3] * 1000, v[4]} end
	FOND_NB = nil

	-- ------------------------------------------------------------ étiquettes : jamais l'une sur l'autre
	local function libre(pris, x1, y1, x2, y2) for _, b in ipairs(pris) do if x1 < b[3] and x2 > b[1] and y1 < b[4] and y2 > b[2] then return false end end return true end
	local function largeur(t, t_h) return #t * t_h * 0.62 end
	local PLACES = {function(l) return 17, -18 end, function(l) return -17 - l, -18 end, function(l) return -l / 2, 17 end, function(l) return -l / 2, -52 end, function(l) return 15, 8 end, function(l) return -15 - l, 8 end, function(l) return 15, -44 end, function(l) return -15 - l, -44 end}
	local tenues = {} -- par poste : place gardée par chaque piste, villes et terrains choisis
	local function etiquettes(i, E, poses, sel, bords, pris)
		local mode, t = lire(p(i, "ETIQ")), tenues[i]
		local refaire = temps >= t.quand or temps < t.quand - 1
		if refaire then t.quand, t.cote = temps + 0.25, t.cote or {} end
		local ordre = {}
		for _, q in ipairs(poses) do ordre[#ordre + 1] = q q.rang = q.p.NUM == sel and 0 or q.p.id == 3 and 1 or 2 pris[#pris + 1] = {q.x - 12, q.y - 12, q.x + 12, q.y + 12, q} end
		if refaire then table.sort(ordre, function(a, b) if a.rang ~= b.rang then return a.rang < b.rang end return a.p.NUM < b.p.NUM end) end
		for _, q in ipairs(ordre) do
			local c, k = q.p, nil
			local a = (c.nom == "UNK" or c.nom == "---") and "TRK "..c.NUM or c.nom
			local b = mode > 1.5 and (c.CAT == 1 and O.altitude(c)..string.format(" %.0fK", c.VIT) or O.altitude(c)..string.format(" %.0f KT", c.VIT)) or " "
			local l = max(largeur(a, 17), largeur(b, 15))
			if mode < 0.5 and c.NUM ~= sel then k = 0
			elseif not refaire then k = t.cote[c.NUM] or 0
			else
				for n = 0, #PLACES do
					local essai = n == 0 and t.cote[c.NUM] or n
					if essai and essai > 0 then
						local x, y = PLACES[essai](l)
						x, y = q.x + x, q.y + y
						if x > -bords[1] and x + l < bords[3] and y > -bords[2] and y + 34 < bords[2] and libre(pris, x, y, x + l, y + 34) then k = essai break end
					end
				end
				if not k then k = q.rang < 2 and 1 or 0 end -- pas de place : la piste choisie et les hostiles gardent la leur
				t.cote[c.NUM] = k
			end
			mettre(q.S.."L", k > 0 and (mode > 1.5 and 2 or 1) or 0)
			if k > 0 then
				local x, y = PLACES[k](l)
				mettre(q.S.."LX", x) mettre(q.S.."LY", y) mettre(q.S.."T1", a) mettre(q.S.."T2", b)
				pris[#pris + 1] = {q.x + x, q.y + y, q.x + x + l, q.y + y + 34}
			end
		end
	end
	-- lieux : les premiers de la liste qui trouvent de la place
	local function lieux(i, E, P, liste, nb, cle, proj, bords, pris, montre)
		local t = tenues[i]
		if temps >= (t[cle.."t"] or 0) or temps < t[cle.."t"] - 1 or t[cle.."p"] ~= lire(p(i, "PORTEE")) then
			t[cle.."t"], t[cle.."p"], t[cle] = temps + 0.4, lire(p(i, "PORTEE")), {}
			if montre then
				local avant = {} for _, b in ipairs(pris) do avant[#avant + 1] = b end
				for _, v in ipairs(liste) do
					if #t[cle] >= nb then break end
					if montre == true or v[4] <= montre then
						local x, y = proj(v[2], v[3])
						local l = largeur(v[1], 15) + 14
						if x > -bords[1] + 10 and x + l < bords[3] and abs(y) < bords[2] - 12 and libre(avant, x - 8, y - 10, x + l, y + 10) then t[cle][#t[cle] + 1] = v avant[#avant + 1] = {x - 8, y - 10, x + l, y + 10} end
					end
				end
			end
		end
		for k = 1, nb do
			local v, x, y = t[cle][k], nil, nil
			if v and montre then x, y = proj(v[2], v[3]) if not (x > -bords[1] and x < bords[3] and abs(y) < bords[2]) then x = nil end end
			mettre(E..P..k, x and 1 or 0)
			if x then
				mettre(E..P..k.."X", x) mettre(E..P..k.."Y", y) mettre(E..P..k.."T", v[1])
				local l = largeur(v[1], 15) + 14
				pris[#pris + 1] = {x - 8, y - 10, x + l, y + 10}
			end
		end
	end

	-- ------------------------------------------------------------ tout ce que la carte montre en plus
	local function trait(P, x1, y1, x2, y2, bord) -- pixels, y vers le bas
		local a, b, c, d
		if x1 then a, b, c, d = O.couper(x1, -y1, x2, -y2, bord) end
		mettre(P, a and 1 or 0)
		if a then mettre(P.."X1", a) mettre(P.."Y1", b) mettre(P.."X2", c) mettre(P.."Y2", d) return (a + c) / 2, -(b + d) / 2 end
	end
	local function aspect(q)
		if q.VIT < 50 then return "---" end
		local a = abs((deg(atan2(-q.X, -q.Y)) - q.RTE + 180) % 360 - 180)
		return a <= 30 and "HOT" or a <= 70 and "FLANK" or a <= 110 and "BEAM" or "DRAG"
	end
	-- page ESM. Émetteurs : à leur place s'ils sont situés, sinon un trait qui part de l'avion dans leur direction (on n'a que cela), leur nom au bout. Menaces : autour de l'avion.
	-- EOPi_BLk : le trait ; EOPi_Kk : 0 rien à écrire (son site est dessiné), sinon son état ; _KkX _KkY sa place. EOPi_MEkX et Y : étiquette d'une menace. places : sites déjà posés (Systems/carte_sites.lua), complété ici.
	function M.esm(i, emetteurs, places)
		local E = "EOP"..i.."_"
		local ax, ay, _, _, B = M.vue(i)
		local k0, tour, bord, vus = echelle(i) * NM, O.cap() - lire("PST_CONV"), {-B[1], -B[2], B[3], B[2]}, {}
		for k = 1, 12 do vus[k] = false end
		for _, e in ipairs(emetteurs) do
			vus[e.k] = true
			local a = rad(e.rel + tour)
			local s, loin = places[e.k], e.dist > 0 and e.dist * k0 or 4000
			mettre(E.."K"..e.k, s and 0 or e.etat)
			local a1, b1, x, y
			if not s then a1, b1, x, y = O.couper(ax, -ay, ax + loin * sin(a), -ay + loin * cos(a), bord) end
			mettre(E.."BL"..e.k, a1 and 1 or 0)
			if a1 then
				mettre(E.."BL"..e.k.."X1", a1) mettre(E.."BL"..e.k.."Y1", b1) mettre(E.."BL"..e.k.."X2", x) mettre(E.."BL"..e.k.."Y2", y)
				y = -y
				for _ = 1, 8 do -- en retrait du bord, et jamais sur un autre
					local trop = abs(x) > B[1] - 70 and x < 0 or x > B[3] - 70 or abs(y) > B[2] - 40
					for _, q in pairs(places) do if abs(q[1] - x) < 84 and abs(q[2] - y) < 34 then trop = true end end
					if not trop then break end
					x, y = x - 36 * sin(a), y + 36 * cos(a)
				end
				x, y = max(-B[1] + 50, min(B[3] - 115, x)), max(-B[2] + 24, min(B[2] - 34, y))
				mettre(E.."K"..e.k.."X", x) mettre(E.."K"..e.k.."Y", y) places[e.k] = {x, y}
			elseif not s then mettre(E.."K"..e.k, 0) end
		end
		for k = 1, 12 do if not vus[k] then mettre(E.."K"..k, 0) mettre(E.."BL"..k, 0) end end
		for k = 1, 6 do if lire("CM_M"..k.."_ETAT") > 0 then
			local d = lire("CM_M"..k.."_DIST")
			local r = lire("CM_M"..k.."_ETAT") == 3 and max(60, min(220, d > 0 and d * 25 or 150)) or 180 -- un missile se rapproche de l'avion ; pas à l'échelle, sinon il serait dessus
			local a = rad(lire("CM_M"..k.."_REL") + tour)
			mettre(E.."ME"..k.."X", r * sin(a)) mettre(E.."ME"..k.."Y", -r * cos(a))
		end end
		return places
	end
	function M.montrer(i, poses, cible) -- poses : {S = nom du symbole, p = piste, x, y} ; cible, page ESM : l'émetteur choisi {x, y, rel, dist}
		local E = "EOP"..i.."_"
		tenues[i] = tenues[i] or {quand = 0}
		local por, k = max(1, lire(p(i, "PORTEE"))), echelle(i)
		local gx, gz = centre(i)
		local ax, ay, _, _, bords = M.vue(i)
		local bord = {-bords[1], -bords[2], bords[3], bords[2]}
		local function proj(x, z) return (z - gz) * k, -(x - gx) * k end
		local sel = lire(p(i, "SEL"))
		mettre(E.."CN", gx / 1000) mettre(E.."CE", gz / 1000) mettre(E.."R3", por * 1.5) mettre(E.."ECHB", por / 4)
		local maille = S.h / 2 -- quadrillage : une demi-portée, posé sur la grille du jeu
		mettre(E.."GQX", (-gz * k) % maille) mettre(E.."GQY", (gx * k) % maille)
		for b = 0, 5 do mettre(E.."F"..(b + 1), 1 - floor(lire(p(i, "MASQ")) / 2 ^ b) % 2) end
		-- lignes vers la piste choisie et vers les hostiles
		local lignes, pris, n, mx, my = lire(p(i, "LIGN")), {}, 0, nil, nil
		local q = O.trouver(sel)
		local sx, sy
		local but = q -- ce que montre le trait
		if page[i] == 3 then but = cible if cible then sx, sy = cible.x, cible.y end
		elseif q then local x, z = O.ici() local dx, dz = vers_grille(q.X, q.Y) sx, sy = proj(x + dx, z + dz) end
		for _, id in ipairs({"LA", "LH"}) do
			local oui = lignes > 0.5 and but and (but.id == 3) == (id == "LH")
			local a, b = trait(E..id, oui and ax or nil, ay, sx, sy, bord)
			if a then mx, my = a, b end
		end
		mettre(E.."LB", mx and 1 or 0)
		if mx then
			mettre(E.."LBX", mx) mettre(E.."LBY", my) mettre(E.."LBT", string.format("%03d/%.0f", O.cap360(but.rel + O.cap() + O.ecart()), but.dist)) mettre(E.."LBC", page[i] == 3 and 3 or but.id == 3 and 1 or 2)
			pris[1] = {mx - 46, my - 14, mx + 46, my + 14}
		end
		for _, o in ipairs(poses) do if lignes > 1.5 and o.p.id == 3 and o.p.NUM ~= sel and n < M.ROUGES then n = n + 1 trait(E.."LR"..n, ax, ay, o.x, o.y, bord) end end
		for r = n + 1, M.ROUGES do mettre(E.."LR"..r, 0) end
		pris[#pris + 1] = {ax - 26, ay - 30, ax + 26, ay + 26}
		for _, s in pairs(O.places(i)) do pris[#pris + 1] = {s[1] - 46, s[2] - 14, s[1] + 90, s[2] + 34} end
		-- étiquettes des pistes, puis terrains et villes dans la place qui reste
		etiquettes(i, E, poses, sel, bords, pris)
		if not terrains then charger() end
		local detail = lire(p(i, "DETA")) > 0.5
		lieux(i, E, "AP", terrains, M.TERRAINS, "ap", proj, bords, pris, detail)
		lieux(i, E, "VI", villes, M.VILLES, "vi", proj, bords, pris, detail and (por >= 240 and 3 or por >= 160 and 5 or por >= 80 and 7 or 99))
		-- traînées : six points derrière chaque piste, d'autant plus espacés que la carte est large
		n = 0
		local saut = max(1, min(5, floor(por / 40 + 0.5)))
		if lire(p(i, "TRAI")) > 0.5 then for _, o in ipairs(poses) do
			local f = passe[o.p.NUM]
			for r = 1, f and 6 or 0 do
				local c = f[1 + (r - 1) * saut]
				if c and n < M.TRACES then
					local x, y = proj(c[1], c[2])
					if M.dedans(bords, x, y) and (x - o.x) ^ 2 + (y - o.y) ^ 2 > 80 then n = n + 1 mettre(E.."TP"..n, 1) mettre(E.."TP"..n.."X", x) mettre(E.."TP"..n.."Y", y) end
				end
			end
		end end
		for r = n + 1, tenues[i].traces or M.TRACES do mettre(E.."TP"..r, 0) end tenues[i].traces = n
		-- route du FMS : points, branches, branche en cours depuis l'avion
		local px, py
		for r = 1, OP.points do
			local vu, x, y = lire(p(i, "RTEV")) > 0.5 and lire("RTC"..r) or 0, nil, nil
			if vu > 0 then x, y = proj(lire("RTC"..r.."_X"), lire("RTC"..r.."_Z")) end
			local dans = x and M.dedans(bords, x, y)
			mettre(E.."R"..r, dans and vu or 0)
			if dans then mettre(E.."R"..r.."X", x) mettre(E.."R"..r.."Y", y) mettre(E.."RN"..r, O.texte(h("RTC"..r.."_NOM"):get(), 8)) end
			trait(E.."RL"..r, x and (vu > 1.5 and ax or px) or nil, vu > 1.5 and ay or py, x, y, bord)
			mettre(E.."RLA"..r, vu > 1.5 and 1 or 0)
			px, py = x, y
		end
		-- piste choisie : rapprochement, présentation, altitude des cinq dernières minutes
		local f = q and passe[q.NUM]
		local ancien = f and (f[3] or f[2])
		mettre(E.."DFER", ancien and string.format("%+.0fK", (ancien[4] - q.dist) / (max(1, temps - f.vu) + (f[3] and 2 or 1) * PAS_T) * 3600) or "---") mettre(E.."DASP", q and aspect(q) or "---")
		local bas, haut = 1e9, -1e9
		for _, c in ipairs(f or {}) do bas, haut = min(bas, c[3]), max(haut, c[3]) end
		local milieu, demi = (bas + haut) / 2, max(1000, (haut - bas) / 2 * 1.15)
		for r = 1, M.COURBE do
			local a, b = f and f[(r - 1) * 3 + 1], f and f[r * 3 + 1]
			mettre(E.."AL"..r, a and b and 1 or 0)
			if a and b then mettre(E.."AL"..r.."X1", -(r - 1)) mettre(E.."AL"..r.."Y1", (a[3] - milieu) / demi) mettre(E.."AL"..r.."X2", -r) mettre(E.."AL"..r.."Y2", (b[3] - milieu) / demi) end
		end
	end
	function M.depart()
		for i = 1, 5 do
			for n, v in pairs(DEPART) do h(p(i, n)):set(v) end
			local E, k = "EOP"..i.."_", 0
			for _, nb in ipairs(OP.places) do for _ = 1, nb do k = k + 1 mettre(E.."S"..k.."T1", "---") mettre(E.."S"..k.."T2", "---") end end
			for r = 1, M.VILLES do mettre(E.."VI"..r.."T", "---") end
			for r = 1, M.TERRAINS do mettre(E.."AP"..r.."T", "---") end
			for r = 1, OP.points do mettre(E.."RN"..r, "---") end
			for r = 1, OP.lignes_avant do mettre(E.."L"..r.."TIT", "---") end
			mettre(E.."LBT", "---") mettre(E.."QBR", 0) mettre(E.."QNM", -1) mettre(E.."DFER", "---") mettre(E.."DASP", "---")
		end
	end
	return M
end
