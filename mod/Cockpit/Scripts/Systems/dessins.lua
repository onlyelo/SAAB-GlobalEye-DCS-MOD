-- Bullseye et dessins de l'éditeur de mission sur les cartes : postes des opérateurs (1 à 5) et carte de navigation avant (7). Chargé par Systems/operateurs.lua, à chaque place.
-- Reçus de outils/passerelle/GlobalEyeZones.lua (127.0.0.1:10323). Sans ce fichier : rien n'est dessiné. Rien de reçu n'est exécuté : nombres vérifiés, texte nettoyé.
-- Écrit EOP_BULL_ON, _X, _Z ; EOP_DZ_N (objets reçus) ; par carte i : EOP<i>_D<couleur><k> et X1, Y1, X2, Y2 (traits), EOP<i>_DT<k> (couleur) et X, Y, T (textes). OPS<i>_DZ : 1, dessins cachés à ce poste.
-- PLACES : traits que chaque écran sait montrer, par couleur (bleu, rouge, vert, ambre, blanc) ; les plus proches d'abord.
return function(O)
	local M = {PLACES = {30, 30, 20, 20, 24}, TEXTES = 10}
	local h, mettre, lire = O.h, O.mettre, O.lire_param
	local floor, sqrt, max, min, abs = math.floor, math.sqrt, math.max, math.min, math.abs
	local traits, textes, numero, lots, prise = {}, {}, 0, {}, nil
	local function nombre(s) local n = tonumber(s) return n and n == n and abs(n) < 5e6 and n or nil end

	function M.lire(m)
		local n, k, nb, corps = m:match("^GEZ1|(%d+)|(%d+)|(%d+)|(.*)$")
		n, k, nb = tonumber(n), tonumber(k), tonumber(nb)
		if not n or nb < 1 or nb > 20 or k < 1 or k > nb or n == numero then return end
		if lots.n ~= n then lots = {n = n, recus = 0} end
		if not lots[k] then lots[k], lots.recus = corps, lots.recus + 1 end
		if lots.recus < nb then return end
		traits, textes, numero = {}, {}, n
		h("EOP_BULL_ON"):set(0)
		for q = 1, nb do for t in lots[q]:gmatch("[^;]+") do
			local genre, reste = t:match("^(%u),(.*)$")
			if genre == "B" then
				local x, z = reste:match("^(%-?%d+),(%-?%d+)$") x, z = nombre(x), nombre(z)
				if x and z then h("EOP_BULL_X"):set(x) h("EOP_BULL_Z"):set(z) h("EOP_BULL_ON"):set(1) end
			elseif genre == "P" then
				local c, f, l = reste:match("^([1-5]),([01]),(.+)$")
				local p = {}
				for x, z in (l or ""):gmatch("(%-?%d+),(%-?%d+)") do x, z = nombre(x), nombre(z) if x and z then p[#p + 1] = {x, z} end end
				if f == "1" and #p > 2 then p[#p + 1] = p[1] end
				if #p > 1 and #p < 1600 then
					local o = {c = tonumber(c), p = p, x1 = 1e9, x2 = -1e9, z1 = 1e9, z2 = -1e9}
					for _, w in ipairs(p) do o.x1, o.x2, o.z1, o.z2 = min(o.x1, w[1]), max(o.x2, w[1]), min(o.z1, w[2]), max(o.z2, w[2]) end
					traits[#traits + 1] = o
				end
			elseif genre == "T" then
				local c, x, z, s = reste:match("^([1-5]),(%-?%d+),(%-?%d+),(.+)$") x, z = nombre(x), nombre(z)
				if x and z and #textes < 60 then textes[#textes + 1] = {c = tonumber(c), x = x, z = z, t = O.texte(s, 18)} end
			end
		end end
		lots = {}
		h("EOP_DZ_N"):set(#traits + #textes)
	end

	-- segment coupé au bord : cercle de rayon b, ou rectangle b = {x1, y1, x2, y2}
	local function couper(x1, y1, x2, y2, b)
		local dx, dy, t0, t1 = x2 - x1, y2 - y1, 0, 1
		if type(b) == "number" then
			local A, B, C = dx * dx + dy * dy, x1 * dx + y1 * dy, x1 * x1 + y1 * y1 - b * b
			if A < 1e-12 then return C <= 0 and x1, y1, x2, y2 end
			local q = B * B - A * C
			if q <= 0 then return end
			q = sqrt(q) t0, t1 = max(0, (-B - q) / A), min(1, (-B + q) / A)
		else
			for _, s in ipairs({{-dx, x1 - b[1]}, {dx, b[3] - x1}, {-dy, y1 - b[2]}, {dy, b[4] - y1}}) do
				if abs(s[1]) < 1e-12 then if s[2] < 0 then return end
				else local r = s[2] / s[1] if s[1] < 0 then t0 = max(t0, r) else t1 = min(t1, r) end end
			end
		end
		if t0 >= t1 then return end
		return x1 + dx * t0, y1 + dy * t0, x1 + dx * t1, y1 + dy * t1
	end
	M.couper = couper
	local vus = {} -- traits montrés au dernier passage, par carte et par couleur
	-- proj : point de la grille du jeu (x, z) vers l'écran, y vers le haut ; bord : voir couper ; x, z, loin : seulement ce qui est à cette distance ; proj nil : rien
	function M.carte(i, proj, bord, x, z, loin)
		local E, v = "EOP"..i.."_D", vus[i]
		if not v then v = {0, 0, 0, 0, 0, t = 0} vus[i] = v end
		local n, nt = {0, 0, 0, 0, 0}, 0
		if proj then
			local pres = {}
			for _, o in ipairs(traits) do
				local a, b = max(o.x1 - x, 0, x - o.x2), max(o.z1 - z, 0, z - o.z2)
				if a * a + b * b < loin * loin then o.d = a * a + b * b pres[#pres + 1] = o end
			end
			table.sort(pres, function(a, b) if a.d ~= b.d then return a.d < b.d end return #a.p < #b.p end)
			for _, o in ipairs(pres) do
				local c, max_c = o.c, M.PLACES[o.c]
				local ax, ay
				for _, q in ipairs(o.p) do
					local bx, by = proj(q[1], q[2])
					if ax and n[c] < max_c then
						local x1, y1, x2, y2 = couper(ax, ay, bx, by, bord)
						if x1 then
							n[c] = n[c] + 1
							local P = E..c.."_"..n[c]
							mettre(P, 1) mettre(P.."X1", x1) mettre(P.."Y1", y1) mettre(P.."X2", x2) mettre(P.."Y2", y2)
						end
					end
					ax, ay = bx, by
				end
			end
			local u, poses = type(bord) == "number" and bord or (bord[3] - bord[1]) / 2, {} -- une étiquette ne se pose jamais sur une autre : la première gagne, zoomer montre les suivantes
			for _, o in ipairs(textes) do if nt < M.TEXTES then
				local a, b = proj(o.x, o.z)
				local dans if type(bord) == "number" then dans = a * a + b * b < (bord * 0.94) ^ 2 else dans = a > bord[1] and a < bord[3] and b > bord[2] and b < bord[4] end
				local demi = #o.t * 0.017 * u
				for _, q in ipairs(dans and poses or {}) do if abs(a - q[1]) < demi + q[3] and abs(b - q[2]) < 0.075 * u then dans = false break end end
				if dans then poses[#poses + 1] = {a, b, demi} end
				if dans then nt = nt + 1 local P = E.."T"..nt mettre(P, o.c) mettre(P.."X", a) mettre(P.."Y", b) mettre(P.."T", o.t) end
			end end
		end
		for c = 1, 5 do for k = n[c] + 1, v[c] do mettre(E..c.."_"..k, 0) end v[c] = n[c] end
		for k = nt + 1, v.t do mettre(E.."T"..k, 0) end v.t = nt
	end

	local demande_t = 0
	function M.maj(dt)
		if not prise then return end
		for _ = 1, 25 do local m = prise:receive() if not m then break end M.lire(m) end
		demande_t = demande_t - dt
		if demande_t <= 0 then demande_t = numero == 0 and 2 or 6 prise:sendto("GEZD|"..numero, "127.0.0.1", 10322) end
	end
	function M.depart()
		h("EOP_BULL_ON"):set(0) h("EOP_BULL_X"):set(0) h("EOP_BULL_Z"):set(0) h("EOP_DZ_N"):set(0)
		for _, i in ipairs({1, 2, 3, 4, 5, 7}) do for k = 1, M.TEXTES do h("EOP"..i.."_DT"..k.."T"):set("---") end end
		local s = dofile(LockOn_Options.script_path.."Systems/brique_reseau.lua")
		if not s then return end
		local u = s.udp()
		u:settimeout(0)
		if u:setsockname("127.0.0.1", 10323) then prise = u else u:close() end
	end
	return M
end
