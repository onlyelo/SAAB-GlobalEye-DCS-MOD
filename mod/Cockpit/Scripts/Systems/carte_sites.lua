-- Page ESM des postes (sur la carte, nord en haut) et SELF PROTECTION des pilotes : les sites situés à l'écoute, à l'échelle, avec leur ellipse d'erreur et leur zone d'engagement.
-- Lit SIT1 à SIT8 (Systems/mission.lua) ; dessin : Ecrans/operateur.lua, ecoute(). Chargé par Systems/operateurs.lua, calculé à chaque place.
--   EOPi_Uj, j de 1 à 4 : 0 rien, 2 zone large, 3 position utilisable, 4 reconnu ; _V symbole dans la carte, _S couleur, _X _Y sa place, _N et _D ses deux lignes.
--   _P ellipse, _Q ellipse pleine, _E1 à _E12 ses points ; _R zone d'engagement, _T zone sûre (trait plein), _Z1 à _Z24 ses points (pixels depuis le centre, y vers le haut).
--   EOPi_Q1 à Q4 : ce qu'on sait de l'émetteur choisi ; EOPi_QD : nous sommes dans une zone, laquelle dans QDT.
local C = {MAX = 4, ELLIPSE = 12, ZONE = 24, sites = {}}
local NM = 1852
local floor, sin, cos, rad, sqrt, max, min = math.floor, math.sin, math.cos, math.rad, math.sqrt, math.max, math.min
-- lire(nom) : nombre ; ecart(dx, dz) : mètres vers l'est et le nord vrais ; x, z : place de l'avion
function C.recevoir(lire, texte, ecart, x, z)
	C.sites = {}
	for k = 1, 8 do
		local q = "SIT"..k.."_"
		local v = lire(q.."ETAT")
		if v >= 1 then
			local l = lire(q.."ELL")
			local s = {etat = v % 10, emis = floor(v / 10) % 10 == 1, ligne = floor(v / 100), nom = texte(q.."NOM"), zone = lire(q.."ZONE") / 10, age = lire(q.."AGE") * 10, piste = lire(q.."PISTE"),
				a = floor(l / 10000) / 10, b = floor(l / 100) % 100 / 10, axe = l % 100 * 2 + lire("PST_CONV")}
			if s.etat >= 2 then s.e, s.n = ecart(lire(q.."X") - x, lire(q.."Z") - z) s.dist = sqrt(s.e * s.e + s.n * s.n) / NM end
			C.sites[#C.sites + 1] = s
		end
	end
end
function C.de(k) for _, s in ipairs(C.sites) do if s.ligne == k then return s end end end
-- sommes-nous à portée de tir ? l'erreur compte contre nous
local function dedans(s) return s.etat >= 2 and s.zone > 0 and s.dist - s.a < s.zone and s.a <= math.max(5, s.zone) end
local function quart(d) return d < 20 and string.format("%.1f", d) or string.format("%.0f", d) end
-- E : préfixe de l'écran ; por : portée (milles) ; choisi : émetteur choisi ; rend, pour chaque ligne d'écoute dessinée à sa place, x et y
-- vue (postes arrière, Systems/carte_surv.lua) : {x, y : place de l'avion depuis le centre ; bords {gauche, haut et bas, droite}} ; sans elle, l'avion est au centre et r borne tout
function C.montrer(E, por, choisi, emetteurs, cap, r, mettre, vue)
	local signal, places, l = {}, {}, {}
	for _, e in ipairs(emetteurs) do signal[e.k] = e.etat end
	local ca, sa, ech, danger = cos(rad(cap)), sin(rad(cap)), r / por, nil
	local X, Y, B = vue and vue[1] or 0, vue and vue[2] or 0, vue and vue[3]
	local function visible(s) -- son cercle ou son ellipse touche-t-il ce qui est montré ?
		if not vue then return s.dist - s.a - s.zone < por end
		local x, y, d = X + (s.e * ca - s.n * sa) / NM * ech, Y - (s.e * sa + s.n * ca) / NM * ech, (s.a + s.zone) * ech
		return x + d > -B[1] and x - d < B[3] and y + d > -B[2] and y - d < B[2]
	end
	for _, s in ipairs(C.sites) do if s.etat >= 2 and visible(s) then
		s.rang = (signal[s.ligne] or 0) * 1000 - (s.dist - s.zone)
		l[#l + 1] = s
	end end
	table.sort(l, function(a, b) return a.rang > b.rang end)
	for j = 1, C.MAX do
		local s, U = l[j], E.."U"..j
		mettre(U, s and s.etat or 0)
		local ell, zone = s and s.etat < 4, s and s.zone > 0 and s.a <= math.max(5, s.zone)
		mettre(U.."P", ell and 1 or 0) mettre(U.."Q", ell and s.etat == 3 and 1 or 0)
		mettre(U.."R", zone and 1 or 0) mettre(U.."T", zone and (s.etat == 4 or s.a <= 1) and 1 or 0)
		if s then
			local e0, n0, az = s.e / NM, s.n / NM, rad(s.axe)
			local function point(nom, u, v) -- u le long du grand axe, v en travers, en milles ; ce qui dépasse suit le bord de la carte
				local e, n = e0 + u * sin(az) + v * cos(az), n0 + u * cos(az) - v * sin(az)
				local x, y = (e * ca - n * sa) * ech, (e * sa + n * ca) * ech
				local d = sqrt(x * x + y * y)
				if vue then x, y = max(-B[1], min(B[3], X + x)), max(-B[2], min(B[2], y - Y)) elseif d > r then x, y = x * r / d, y * r / d end
				if nom then mettre(nom.."X", floor(x * 10 + 0.5) / 10) mettre(nom.."Y", floor(y * 10 + 0.5) / 10) end
				return x, y
			end
			if ell then for q = 1, C.ELLIPSE do local f = 2 * math.pi * q / C.ELLIPSE point(U.."E"..q, s.a * cos(f), s.b * sin(f)) end end
			if zone then for q = 1, C.ZONE do -- le cercle de tir, gonflé de l'erreur
				local f = 2 * math.pi * q / C.ZONE
				local h = math.max(1e-6, sqrt((s.a * cos(f)) ^ 2 + (s.b * sin(f)) ^ 2))
				point(U.."Z"..q, s.a * s.a * cos(f) / h + s.zone * cos(f), s.b * s.b * sin(f) / h + s.zone * sin(f))
			end end
			local vu = s.dist <= por
			if vue then local x, y = X + (e0 * ca - n0 * sa) * ech, Y - (e0 * sa + n0 * ca) * ech vu = x > -B[1] and x < B[3] and math.abs(y) < B[2] end
			mettre(U.."V", vu and 1 or 0) mettre(U.."S", s.emis and (signal[s.ligne] or 1) + 1 or 1)
			if vu then
				local x, y = point(nil, 0, 0)
				mettre(U.."X", x) mettre(U.."Y", -y)
				if s.ligne > 0 then places[s.ligne] = {x, -y} end
				mettre(U.."N", s.nom)
				mettre(U.."D", s.etat == 4 and "IDENTIFIED" or not s.emis and (s.age < 60 and "SILENT" or string.format("SILENT %d MIN", floor(s.age / 60))) or string.format("ERR %s NM", quart(s.a)))
			end
		end
	end
	for _, s in ipairs(C.sites) do if (s.emis or s.etat == 4) and dedans(s) and (not danger or s.zone - s.dist > danger.zone - danger.dist) then danger = s end end
	mettre(E.."QD", danger and 1 or 0) mettre(E.."QDT", danger and "INSIDE "..danger.nom.." ZONE" or "---")
	-- l'émetteur choisi, en quatre lignes
	local e for _, q in ipairs(emetteurs) do if q.k == choisi then e = q end end
	mettre(E.."Q", e and 1 or 0)
	if e then
		local s = C.de(e.k)
		mettre(E.."Q1", e.nom)
		mettre(E.."Q2", not s and (e.dist > 0 and string.format("RADAR FIX %.0f NM", e.dist) or "BEARING ONLY") or s.etat < 2 and "BEARING ONLY" or s.etat == 4 and "IDENTIFIED" or string.format("ERROR %s NM", quart(s.a)))
		mettre(E.."Q3", s and s.zone > 0 and string.format("ENGAGES %s NM", quart(s.zone)) or s and "RANGE UNKNOWN" or e.ami and "FRIENDLY" or "AIRBORNE")
		mettre(E.."Q4", not s and " " or s.etat == 4 and " " or s.etat == 3 and s.a <= 2 and (s.dist <= 18 and "CAMERA READY" or "GET CLOSER") or s.etat == 3 and "TRY CAMERA" or "FLY STRAIGHT")
	end
	return places
end
function C.depart(mettre) for i = 1, 6 do local E = "EOP"..i.."_" for j = 1, C.MAX do mettre(E.."U"..j, 0) mettre(E.."U"..j.."N", "---") mettre(E.."U"..j.."D", "---") end for q = 1, 4 do mettre(E.."Q"..q, "---") end mettre(E.."QDT", "---") end end
return C
