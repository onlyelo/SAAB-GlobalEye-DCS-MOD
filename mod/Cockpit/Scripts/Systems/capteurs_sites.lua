-- Sites entendus par l'écoute radar : un radar au sol ou un navire ne donne qu'une direction, fausse d'un degré environ.
-- On le situe en croisant ses directions pendant que l'avion avance : d'abord une grande ellipse d'erreur, qui se resserre. Même méthode que le HTS du F-16.
-- Repère : grille du jeu (x nord, z est, mètres), secondes. Aucune position vraie n'entre ici, sauf celle d'un site vu à la caméra (confirmer).
-- etat : 1 direction seule, 2 zone large, 3 position utilisable, 4 vu et reconnu à la caméra.
local T, NM = TRIANGULATION, 1852
local F = {MAX = 8, cases = {}}
local sites, ecartes = F.cases, {} -- ecartes : ce qui bouge trop pour être au sol
local rad, deg, sqrt, abs = math.rad, math.deg, math.sqrt, math.abs
local function ecart(a) return (a + 180) % 360 - 180 end
local function distance(a, b) return sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) end
local function gauss() return sqrt(-2 * math.log(1 - math.random())) * math.cos(2 * math.pi * math.random()) end
local function sigma() return math.max(T.bruit, 0.05) end

-- Relevés {x, z, g (radians), n (relevés réunis)} -> x, z, demi-axes à 95 % (mètres), axe (degrés depuis le nord de la grille), résidu (environ 1 si la cible est immobile)
function F.calculer(R)
	local s, a, b, c, u, v = rad(sigma()), 0, 0, 0, 0, 0
	for _, r in ipairs(R) do -- départ : le point le plus proche de toutes les droites
		local nx, nz = -math.sin(r.g), math.cos(r.g)
		local k = nx * r.x + nz * r.z
		a, b, c, u, v = a + nx * nx, b + nx * nz, c + nz * nz, u + nx * k, v + nz * k
	end
	local D = a * c - b * b
	if D < 1e-9 then return end
	local x, z, chi = (c * u - b * v) / D, (a * v - b * u) / D, 0
	for i = 1, 7 do -- puis on corrige : une même erreur d'angle pèse moins de près que de loin
		a, b, c, u, v, chi = 0, 0, 0, 0, 0, 0
		for _, r in ipairs(R) do
			local dx, dz = x - r.x, z - r.z
			local d = math.max(1000, sqrt(dx * dx + dz * dz))
			local f = s / sqrt(r.n)
			local nx, nz, w = -dz / d, dx / d, 1 / (f * d)
			local e = (r.g - math.atan2(dz, dx) + math.pi) % (2 * math.pi) - math.pi
			a, b, c = a + w * w * nx * nx, b + w * w * nx * nz, c + w * w * nz * nz
			u, v, chi = u + w * nx * e / f, v + w * nz * e / f, chi + (e / f) ^ 2
		end
		D = a * c - b * b
		if D <= 0 then return end
		if i < 7 then
			local px, pz = (c * u - b * v) / D, (a * v - b * u) / D
			local l, m = sqrt(px * px + pz * pz), distance({x = x, z = z}, R[#R])
			if l > m / 2 then px, pz = px * m / 2 / l, pz * m / 2 / l end
			x, z = x + px, z + pz
		end
	end
	local xx, xz, zz = c / D, -b / D, a / D
	local m, q = (xx + zz) / 2, sqrt(((xx - zz) / 2) ^ 2 + xz * xz)
	local grand = 2.4477 * sqrt(m + q)
	if x ~= x or grand ~= grand then return end
	return x, z, grand, 2.4477 * sqrt(math.max(0, m - q)), deg(0.5 * math.atan2(2 * xz, xx - zz)), chi / math.max(1, #R - 2)
end

local function silence(s, t) return math.max(0, t - s.vu) end
function F.emet(s, t) return silence(s, t) < T.silence end
-- une fois éteint, un site mobile a pu repartir : l'erreur grandit avec le temps
local function grandi(s, t)
	local d = silence(s, t)
	if d < T.silence or s.nature == "fixe" then return 0 end
	return (s.nature == "mer" and d or math.max(0, d - T.reste)) / 60 * T.derive * NM
end
function F.erreur(s, t) if s.etat < 2 or s.etat > 3 then return 0, 0 end local g = grandi(s, t) return s.grand + g, s.petit + g end
-- ce point est-il dans l'ellipse ? un demi-mille de marge
function F.dedans(s, p, t)
	if s.etat < 2 then return false end
	if s.etat == 4 then return distance(s, p) < NM end
	local a, b = F.erreur(s, t)
	local dx, dz, c, q = p.x - s.x, p.z - s.z, math.cos(rad(s.axe)), math.sin(rad(s.axe))
	return ((dx * c + dz * q) / (a + NM / 2)) ^ 2 + ((dz * c - dx * q) / (b + NM / 2)) ^ 2 <= 1
end

local function oublier_position(s) s.x, s.z, s.num, s.etat, s.ailleurs, s.confirme = nil, nil, nil, 1, 0, nil end
local function resserrer(s) -- trop de relevés : réunis deux par deux, on garde tout ce qu'ils disent
	local l, k, R = {}, 1, s.R
	while k <= #R do
		local a, b = R[k], R[k + 1]
		if b and distance(a, b) < 12000 and abs(ecart(deg(b.g - a.g))) < 12 then
			local n = a.n + b.n
			l[#l + 1] = {x = (a.x * a.n + b.x * b.n) / n, z = (a.z * a.n + b.z * b.n) / n, g = a.g + rad(ecart(deg(b.g - a.g))) * b.n / n, n = n, t = b.t}
			k = k + 2
		else l[#l + 1] = a k = k + 1 end
	end
	while #l > T.releves * 0.75 do table.remove(l, 1) end
	s.R, s.pas = l, math.min(40, s.pas * 2)
end
local function relever(s, e, t, moi)
	local g = rad(moi.cap + e.rel + (T.bruit > 0 and T.bruit * gauss() or 0))
	if s.x then -- trois directions de suite loin de l'endroit connu : il a déménagé
		local d = math.max(1000, distance(s, moi))
		local large = s.etat == 4 and 0 or deg(math.atan((s.grand + grandi(s, t)) / 2.4477 / d))
		local faute = abs(ecart(deg(g - math.atan2(s.z - moi.z, s.x - moi.x))))
		s.ailleurs = faute > 3 * sqrt(sigma() ^ 2 + large ^ 2) and s.ailleurs + 1 or 0
		if s.ailleurs >= 3 then s.R = {s.R[#s.R - 1], s.R[#s.R]} s.pas = T.pas oublier_position(s) end
	end
	local R = s.R
	R[#R + 1] = {x = moi.x, z = moi.z, g = g, n = 1, t = t}
	if s.nature == "mer" then while t - R[1].t > T.navire do table.remove(R, 1) end end
	if #R >= T.releves then resserrer(s) R = s.R end
	s.suivant = t + s.pas
	if s.etat == 4 or #R < 6 then return end
	local x, z, grand, petit, axe, residu = F.calculer(R)
	if not x or distance({x = x, z = z}, moi) > T.portee then if not s.x then return end s.etat, s.x = 1, nil return end
	if residu > (s.nature and 3 or 1 + 3 * sqrt(2 / math.max(1, #R - 2))) then -- les directions ne se croisent pas au même endroit
		s.mauvais = (s.mauvais or 0) + 1
		if s.mauvais < 3 then return end
		if not s.nature then ecartes[s.cle] = t + 120 s.fini = true return end -- nom inconnu et ça bouge : un avion
		s.mauvais = 0 for _ = 1, math.floor(#R / 2) do table.remove(R, 1) end
		return
	end
	s.mauvais = 0
	if s.nature == "mer" then grand = math.max(grand, 0.06 * distance({x = x, z = z}, moi)) end
	s.x, s.z, s.grand, s.petit, s.axe = x, z, grand, petit, axe
end
local function juger(s, t, moi) -- un type inconnu peut être un avion : six minutes avant de le croire immobile
	if s.confirme then s.etat = 4 return end
	if not s.x then s.etat = 1 return end
	local avant = s.etat
	s.etat = 2
	local g = F.erreur(s, t) / NM
	if avant < 2 then
		if g > T.grossier or g > 0.35 * distance(s, moi) / NM or not s.nature and t - s.ne < 360 then s.etat = 1 return end
	elseif g > T.grossier * 1.25 then s.etat = 1 return end
	if g <= T.precis * (avant >= 3 and 1.25 or 1) then s.etat = 3 end
end

local function place(poids) -- case libre, sinon la moins utile
	for k = 1, F.MAX do if not sites[k] then return k end end
	local choix
	for k = 1, F.MAX do local s = sites[k] local p = s.etat + (s.emis and 10 or 0) if p < poids then choix, poids = k, p end end
	return choix
end
local function creer(s, t, poids)
	local k = place(poids)
	if not k then return end
	s.R, s.pas, s.etat, s.ailleurs, s.ne, s.vu, s.ligne = {}, T.pas, 1, 0, t, t, 0
	sites[k] = s
	return s
end
-- un radar entendu maintenant. zone : ZONE_SAM(e.nom), nil si le type est inconnu ; nom : celui à afficher
function F.entendre(e, zone, nom, ligne, t, moi)
	local cle = tostring(e.cle).."/"..tostring(e.nom)
	if ecartes[cle] then if t < ecartes[cle] then return end ecartes[cle] = nil end
	local s
	for k = 1, F.MAX do local q = sites[k] if q and q.cle == cle then s = q end end
	if not s then -- le même qui se rallume sous un autre numéro : même type, éteint, dans cette direction
		for k = 1, F.MAX do local q = sites[k] if q and q.x and q.brut == e.nom and not F.emet(q, t) then
			local large = deg(math.atan(math.max(F.erreur(q, t), NM) / math.max(1000, distance(q, moi))))
			if abs(ecart(deg(math.atan2(q.z - moi.z, q.x - moi.x)) - moi.cap - e.rel)) < 3 * T.bruit + large then s = q s.cle = cle break end
		end end
	end
	s = s or creer({cle = cle, brut = e.nom, nom = nom, famille = zone and zone.famille or nom, portee = zone and zone.portee or 0, nature = zone and zone.nature}, t, 10 + e.etat)
	if not s then return end
	s.vu, s.ligne, s.emis = t, ligne, true
	if t >= (s.suivant or 0) and abs(moi.roulis) <= T.roulis then relever(s, e, t, moi) end
	return s
end
-- reconnu à la caméra : sa vraie place, celle de la piste p
function F.confirmer(s, p) s.confirme, s.etat, s.x, s.z, s.num = true, 4, p.x, p.z, p.num end
function F.vu_camera(p, zone, t) -- un site trouvé à la caméra, sans l'avoir entendu
	local s = creer({cle = "V"..p.num, brut = p.nom, nom = zone.nom or p.nom, famille = zone.famille, portee = zone.portee, nature = zone.nature}, t, 9)
	if s then s.vu = t - T.silence F.confirmer(s, p) end
end
function F.vieillir(t, moi)
	for k = 1, F.MAX do
		local s = sites[k]
		if s then
			s.emis, s.ligne = F.emet(s, t), F.emet(s, t) and s.ligne or 0
			juger(s, t, moi)
			local d = silence(s, t)
			if s.fini or s.nature ~= "fixe" and d > T.oubli or s.etat < 2 and d > 300 then sites[k] = nil end
		end
	end
	-- une batterie a plusieurs radars au même endroit : seul le mieux situé se dessine
	for k = 1, F.MAX do if sites[k] then sites[k].double = false end end
	for i = 1, F.MAX - 1 do local a = sites[i] if a and a.etat > 1 then for j = i + 1, F.MAX do local b = sites[j]
		if b and b.etat > 1 and a.famille == b.famille and not a.double and not b.double and a.nature ~= "mer" and distance(a, b) < math.max(3 * NM, F.erreur(a, t) + F.erreur(b, t)) then
			local moins = a.etat ~= b.etat and (a.etat < b.etat and a or b) or F.erreur(a, t) > F.erreur(b, t) and a or b
			moins.double = true
		end
	end end end
end
function F.vider() for k = 1, F.MAX do sites[k] = nil end ecartes = {} end
return F
