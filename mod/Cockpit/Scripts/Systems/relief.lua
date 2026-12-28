-- Crêtes du relief devant l'avion, pour la vision synthétique (VTH de nuit et écrans de vol). Appelé par navigation.lua à chaque pas.
-- Le tour d'horizon est coupé en 180 secteurs de 2 degrés (cap vrai). Dans chacun, trois distances : pour chacune, le point du sol qui se voit le plus haut depuis l'avion.
-- Sorties, repère du jeu en mètres : RL<couche>_<secteur>V (1 : crête vue), X, Y, Z. Le modèle de vol (efm/src/relief.h) les projette à chaque image.
local COUCHES, DEMI, PAS = {{600, 7000}, {7000, 22000}, {22000, 70000}}, 24, 3 -- distances (m), secteurs de chaque côté du nez, secteurs calculés à chaque pas
local ok, Terrain = pcall(require, "terrain")
local GetHeight = ok and type(Terrain) == "table" and Terrain.GetHeight
local floor, sin, cos, rad = math.floor, math.sin, math.cos, math.rad
local P = setmetatable({}, {__index = function(t, k) local h = get_param_handle(k) rawset(t, k, h) return h end})
-- distances essayées : de plus en plus espacées
local ESSAIS = {}
for i, c in ipairs(COUCHES) do
	local r, l = c[1], {}
	while r < c[2] do l[#l + 1] = r r = r * 1.12 end
	ESSAIS[i] = l
end
local montre, curseur = {}, -DEMI
local function secteur(s, x, alt, z)
	local c, d, haut = cos(rad(2 * s)), sin(rad(2 * s)), -1 -- haut : pente la plus haute déjà vue, plus près
	for i, l in ipairs(ESSAIS) do
		local m, mr, mh, n = -1, nil, nil, #l
		for k = 1, n do
			local r = l[k]
			local h = GetHeight(x + c * r, z + d * r) or 0
			local p = (h - alt) / r
			if p > m then m, mr, mh = p, k, h end
		end
		-- une vraie crête : elle dépasse ce qui est devant elle, et (sauf au loin) le sol redescend derrière
		local vue = m > haut + 0.0005 and (i == #ESSAIS or mr < n)
		local q = "RL"..i.."_"..s
		if vue then P[q.."X"]:set(x + c * l[mr]) P[q.."Y"]:set(mh) P[q.."Z"]:set(z + d * l[mr]) end
		P[q.."V"]:set(vue and 1 or 0)
		haut = math.max(haut, m)
	end
	montre[s] = true
end
return function(x, alt, z, cap)
	if not GetHeight then return end
	local nez = floor(cap / 2 + 0.5)
	for _ = 1, PAS do
		secteur((nez + curseur) % 180, x, alt, z)
		curseur = curseur + 1
		if curseur > DEMI then
			curseur = -DEMI
			for s in pairs(montre) do -- secteurs sortis du champ : leur crête est vieille, on l'oublie
				local e = (s - nez + 90) % 180 - 90
				if e < -DEMI - 3 or e > DEMI + 3 then for i = 1, #COUCHES do P["RL"..i.."_"..s.."V"]:set(0) end montre[s] = nil end
			end
		end
	end
end
