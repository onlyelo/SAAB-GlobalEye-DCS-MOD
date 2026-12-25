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

local function place_libre(d)
	for k = 1, MAX do if not cases[k] then return k end end
	-- tout est plein : la piste la plus lointaine laisse sa place, sauf si elle est suivie, hostile ou classée à la main
	local k, l = nil, math.sqrt((d.x - ici.x) ^ 2 + (d.z - ici.z) ^ 2) * 1.1
	for i = 1, MAX do local p = cases[i] if not p.manuel and not p.suivie and p.id ~= 3 and loin(p) > l then k, l = i, loin(p) end end
	return k
end

-- d.libre : écho daté du radar du jeu, qui repasse plusieurs fois par balayage ; 0,5 s au moins entre deux échos du même avion.
-- tour : numéro du balayage. Une piste ne reçoit qu'une détection par balayage d'un même capteur : deux avions proches gardent deux pistes.
function F.detecter(d, capteur, tour)
	local choix, note
	for k = 1, MAX do
		local p = cases[k]
		local neuf = p and (d.libre and (not p.src[capteur] or d.t - p.src[capteur] > 0.5) or not d.libre and p.tour[capteur] ~= tour)
		if neuf and (not d.cat or not p.cat_sure or d.cat == p.cat) then
			local dt = math.max(0, d.t - p.t)
			local x, z = F.prevoir(p, d.t)
			local e = math.sqrt((x - d.x) ^ 2 + (z - d.z) ^ 2)
			-- porte : large pour une piste neuve (vitesse inconnue), serrée ensuite
			local porte = 800 + 0.006 * loin(p) + (not p.vitesse_connue and 750 or (p.n or 0) < 6 and 300 or 60) * math.min(dt, 30)
			if e < porte then
				if d.cle and p.cle == d.cle then e = e * 0.2 end
				if not note or e < note then choix, note = p, e end
			end
		end
	end
	local p = choix
	if not p then
		local k = place_libre(d)
		if not k then return end
		p = {num = nouveau_numero(), x = d.x, z = d.z, alt = d.alt, t = d.t, vx = 0, vz = 0, va = 0, cat = d.cat or 1, cat_sure = d.cat_sure, id = 1, src = {}, tour = {}, ne = d.t}
		cases[k] = p
	else
		local dt = d.t - p.t
		if dt > 0.9 then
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
	p.tour[capteur], p.src[capteur], p.cle = tour, d.t, d.cle
	if d.nom then p.nom = d.nom end
	if d.ami ~= nil then p.reponse = d.ami end -- réponse IFF possible : lue seulement quand on interroge
	p.vrai_nom = d.vrai_nom or p.vrai_nom
	return p
end

function F.vieillir(t, moi)
	ici = moi
	for k = 1, MAX do
		local p = cases[k]
		if p and t - p.t > OUBLI[p.cat] then cases[k] = nil end
	end
end
function F.vider() for k = 1, MAX do cases[k] = nil end end
function F.sources(p, t) local s = 0 for c, vu in pairs(p.src) do if t - vu < 15 then s = s + c end end return s end
return F
