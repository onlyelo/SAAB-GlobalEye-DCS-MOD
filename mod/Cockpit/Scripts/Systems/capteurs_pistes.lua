-- Fusion : une seule piste par avion ou navire, toutes sources réunies. Repère : grille du jeu (x nord, z est, mètres), secondes.
-- Une détection : {cle, x, z, alt, t, cat, nom}. Capteurs : 1 radar principal, 2 radar ventral, 4 écoute, 8 Liaison 16.
local MAX = 32
local F = {cases = {}, MAX = MAX}
local cases, numero, ici = F.cases, 100, {x = 0, z = 0}

local function pris(n) for k = 1, MAX do if cases[k] and cases[k].num == n then return true end end end
local function nouveau_numero() repeat numero = numero < 999 and numero + 1 or 101 until not pris(numero) return numero end
local function loin(p) return math.sqrt((p.x - ici.x) ^ 2 + (p.z - ici.z) ^ 2) end
function F.prevoir(p, t) local d = t - p.t return p.x + p.vx * d, p.z + p.vz * d, p.alt + p.va * d end
function F.par_numero(n) for k = 1, MAX do if cases[k] and cases[k].num == n then return cases[k] end end end

-- point regardé par la tourelle : les véhicules autour passent avant les autres
local function interet(p) local r = F.regard return r and math.min(loin(p), 8 * math.sqrt((p.x - r.x) ^ 2 + (p.z - r.z) ^ 2)) or loin(p) end
local function place_libre(d)
	if d.unite and d.cat == 3 then -- véhicules : quelques places seulement, les moins utiles laissent la leur
		local n, k, l = 0, nil, interet(d) * 1.2
		for i = 1, MAX do local p = cases[i] if p and p.cat == 3 then
			n = n + 1
			if not p.manuel and not p.suivie and p.id ~= 3 and interet(p) > l then k, l = i, interet(p) end
		end end
		if n >= RADAR_SOL.pistes then return k end
		for i = 1, MAX do if not cases[i] then return i end end
		return k
	end
	for k = 1, MAX do if not cases[k] then return k end end
	-- tout est plein : la piste la plus lointaine laisse sa place, sauf si elle est suivie, hostile ou classée à la main
	local k, l = nil, math.sqrt((d.x - ici.x) ^ 2 + (d.z - ici.z) ^ 2) * 1.1
	for i = 1, MAX do local p = cases[i] if not p.manuel and not p.suivie and p.id ~= 3 and loin(p) > l then k, l = i, loin(p) end end
	return k
end

function F.voisine(d, porte) -- avion connu le plus proche de cet écho
	local choix
	for k = 1, MAX do local p = cases[k] if p and p.cat == 1 then
		local x, z = F.prevoir(p, d.t)
		local e = math.sqrt((x - d.x) ^ 2 + (z - d.z) ^ 2)
		if e < porte then choix, porte = p, e end
	end end
	return choix
end
-- d.libre : écho daté du radar du jeu, qui repasse plusieurs fois par balayage ; 0,5 s au moins entre deux échos du même avion.
-- tour : numéro du balayage. Une piste ne reçoit qu'une détection par balayage d'un même capteur : deux avions proches gardent deux pistes.
function F.detecter(d, capteur, tour)
	local choix, note, redite
	if d.unite then for k = 1, MAX do local p = cases[k] if p and p.unite == d.unite then if p.tour[capteur] == tour then return p end choix = p end end end -- unité connue : sa piste, sans hésiter
	local connue = choix -- d.seule : toujours une piste neuve ; p.estime : place calculée à l'écoute, aucun écho ne s'y mélange (Systems/mission.lua, pister)
	for k = 1, (connue or d.seule) and 0 or MAX do
		local p = cases[k]
		local neuf = p and not p.estime and (d.libre and (not p.src[capteur] or d.t - p.src[capteur] > 0.5) or not d.libre and p.tour[capteur] ~= tour)
		if neuf and not (d.unite and p.unite) and (not d.cat or not p.cat_sure or d.cat == p.cat) then
			local dt = math.max(0, d.t - p.t)
			local x, z = F.prevoir(p, d.t)
			local e = math.sqrt((x - d.x) ^ 2 + (z - d.z) ^ 2)
			-- porte : large pour une piste neuve (vitesse inconnue), serrée ensuite
			local porte = 800 + 0.006 * loin(p) + (not p.vitesse_connue and 750 or (p.n or 0) < 6 and 300 or 60) * math.min(dt, 30)
			if e < porte then
				if d.cle and p.cle == d.cle then e = e * 0.2 end
				if not note or e < note then choix, note = p, e end
			end
		elseif p and d.libre and p.cat == 1 and not p.estime and p.src[capteur] and math.abs(d.t - p.src[capteur]) <= 0.5 then
			local x, z = F.prevoir(p, d.t)
			if math.sqrt((x - d.x) ^ 2 + (z - d.z) ^ 2) < 400 + 0.015 * loin(p) then redite = p end
		end
	end
	if not choix and redite then return redite end -- le faisceau a touché deux fois le même avion au même passage : pas une piste de plus
	local p = choix
	if not p then
		local k = place_libre(d)
		if not k then return end
		p = {num = nouveau_numero(), x = d.x, z = d.z, alt = d.alt, t = d.t, vx = d.vx or 0, vz = d.vz or 0, va = 0, cat = d.cat or 1, cat_sure = d.cat_sure, id = 1, src = {}, tour = {}, ne = d.t}
		cases[k] = p
	else
		local dt = d.t - p.t
		if d.unite then -- la passerelle donne position et vitesse exactes
			if dt > 0 then p.x, p.z, p.alt, p.vx, p.vz, p.va, p.t, p.vitesse_connue = d.x, d.z, d.alt, d.vx, d.vz, 0, d.t, true end
		elseif dt > 0.9 then
			local x, z, alt = F.prevoir(p, d.t)
			local a, b = p.vitesse_connue and 0.8 or 1, p.vitesse_connue and 0.5 or 1
			p.x, p.z, p.alt = x + a * (d.x - x), z + a * (d.z - z), alt + 0.5 * (d.alt - alt)
			p.vx, p.vz = p.vx + b * (d.x - x) / dt, p.vz + b * (d.z - z) / dt
			p.va = math.max(-150, math.min(150, p.va + 0.15 * (d.alt - alt) / dt))
			p.t, p.vitesse_connue, p.n = d.t, true, (p.n or 0) + 1
		end
		if d.cat and d.cat_sure then p.cat, p.cat_sure = d.cat, true end
		if not p.cat_sure and p.vitesse_connue then -- le jeu ne dit pas la nature : la vitesse tranche
			local v = math.sqrt(p.vx ^ 2 + p.vz ^ 2)
			if v > 40 then p.cat = 1 elseif d.cat == 2 or (d.cat and v < 25) then p.cat = d.cat end
		end
	end
	if capteur > 2 then p.sure = true elseif p.tour[capteur] ~= tour then p.vus = (p.vus or 0) + 1 p.sure = p.sure or p.vus >= RADAR_PRINCIPAL.passages end -- un écho seul n'est pas encore une piste
	p.tour[capteur], p.src[capteur], p.cle = tour, d.t, d.cle
	if d.unite then p.unite, p.noms, p.groupe = d.unite, d.noms, d.nombre end
	if d.nom then p.nom = d.nom end -- type certain ; nom_esm : type supposé d'après son radar
	p.nom_esm = p.nom_esm or d.nom_esm
	if d.ami ~= nil then p.reponse = d.ami end -- réponse IFF possible : lue seulement quand on interroge
	p.vrai_nom = d.vrai_nom or p.vrai_nom
	return p
end

-- Un avion perdu, puis retrouvé trop loin de l'endroit prévu (il a tourné) : la piste neuve reprend le numéro de l'ancienne.
-- Seulement sans hésitation : une ancienne et une neuve qui vont ensemble, à une distance que l'avion a pu parcourir.
local PERDUE = 12
local function compatibles(p, q, t)
	if q == p or q.cat ~= 1 or q.estime or q.unite or not q.sure or not q.vitesse_connue or q.ne < p.t - 1 or t - q.t > PERDUE then return false end
	if p.id ~= 1 and q.id ~= 1 and p.id ~= q.id then return false end
	local a, b = p.nom or p.nom_esm, q.nom or q.nom_esm
	if a and b and a ~= b or math.abs(p.alt - q.alt) > 2000 then return false end
	local v = math.max(150, math.sqrt(p.vx ^ 2 + p.vz ^ 2), math.sqrt(q.vx ^ 2 + q.vz ^ 2)) * 1.2
	return math.sqrt((p.x - q.x) ^ 2 + (p.z - q.z) ^ 2) < 1000 + 0.006 * loin(p) + v * math.max(0, q.t - p.t)
end
local GARDE = {num = true, ne = true, id = true, manuel = true, suivie = true}
local function recoller(t)
	local couples, prises = {}, {}
	for i = 1, MAX do
		local p = cases[i]
		if p and p.cat == 1 and p.sure and not p.estime and not p.unite and t - p.t > PERDUE then
			local n, seule = 0, nil
			for k = 1, MAX do if cases[k] and compatibles(p, cases[k], t) then n, seule = n + 1, k prises[k] = (prises[k] or 0) + 1 end end
			if n == 1 then couples[#couples + 1] = {i, seule} end
		end
	end
	for _, c in ipairs(couples) do
		local p, q = cases[c[1]], cases[c[2]]
		if prises[c[2]] == 1 then
			if (q.suivie or q.manuel) and not (p.suivie or p.manuel) then cases[c[1]] = nil -- l'équipage travaille déjà avec la neuve
			else
				for nom, v in pairs(q) do if not GARDE[nom] then p[nom] = v end end
				if p.id == 1 then p.id = q.id end
				cases[c[2]] = nil
			end
		end
	end
end

function F.vieillir(t, moi)
	ici = moi
	recoller(t)
	for k = 1, MAX do
		local p = cases[k]
		if p and t - p.t > (p.sure and OUBLI[p.cat] or 20) then cases[k] = nil end
	end
end
function F.oublier(p) for k = 1, MAX do if cases[k] == p then cases[k] = nil end end end
function F.vider() for k = 1, MAX do cases[k] = nil end end
function F.sources(p, t) local s = 0 for c, vu in pairs(p.src) do if t - vu < 15 then s = s + c end end return s end
return F
