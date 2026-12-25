-- Vraies pistes de la carte, pour la piste synthétique de la VTH. Appelé par navigation.lua à chaque pas.
-- Choisit la piste où l'avion se présente et donne son axe (repère du jeu, mètres) : PISTE_X1/Y1/Z1 seuil proche, PISTE_X2/Y2/Z2 bout, PISTE_LARGEUR.
-- Le modèle de vol (efm/src/piste.h) en fait le dessin vu de l'œil du pilote, à chaque image.
local NM, LARGEUR = 1852, 45 -- le jeu ne donne pas la largeur des pistes, et GetSurfaceType y répond « land »
local ok, Terrain = pcall(require, "terrain")
local P = setmetatable({}, {__index = function(t, k) local h = get_param_handle("PISTE_"..k) rawset(t, k, h) return h end})
P.NOM:set("---")
local pistes, attente = nil, 0
local function charger()
	pistes = {}
	if not ok or not Terrain or not Terrain.GetTerrainConfig then return end
	for _, a in pairs(Terrain.GetTerrainConfig("Airdromes") or {}) do
		local bon, liste = pcall(Terrain.getRunwayList, a.roadnet)
		for _, r in pairs(bon and liste or {}) do
			if r.edge1x and r.edge2x then
				local dx, dz = r.edge2x - r.edge1x, r.edge2y - r.edge1y
				local l = math.sqrt(dx * dx + dz * dz)
				if l > 400 then
					local y1, y2 = Terrain.GetHeight(r.edge1x, r.edge1y), Terrain.GetHeight(r.edge2x, r.edge2y)
					local n = "RWY "
					pistes[#pistes + 1] = {x1 = r.edge1x, y1 = y1, z1 = r.edge1y, x2 = r.edge2x, y2 = y2, z2 = r.edge2y, l = l, cx = dx / l, cz = dz / l, nom = n..tostring(r.edge1name or "--"), w = tonumber(r.width)}
					pistes[#pistes + 1] = {x1 = r.edge2x, y1 = y2, z1 = r.edge2y, x2 = r.edge1x, y2 = y1, z2 = r.edge1y, l = l, cx = -dx / l, cz = -dz / l, nom = n..tostring(r.edge2name or "--"), w = tonumber(r.width)}
				end
			end
		end
	end
	if log and log.write then log.write("GLOBALEYE", log.INFO, "pistes lues : "..#pistes) end
	P.NOMBRE:set(#pistes)
end
return function(dt, x, alt, z, cap, ils)
	attente = attente - dt
	if attente > 0 then return end
	attente = 1
	if not pistes then charger() end
	local note, choix
	for _, p in ipairs(pistes) do
		local dx, dz = x - p.x1, z - p.z1
		local devant, droite = -(dx * p.cx + dz * p.cz), math.abs(-dx * p.cz + dz * p.cx)
		local tourne = math.abs((math.deg(math.atan2(p.cz, p.cx)) - cap + 180) % 360 - 180)
		if devant > -p.l and devant < 15 * NM and droite < 1500 + math.max(0, devant) * 0.6 and tourne < 60 and alt - p.y1 < 3000 then
			local n = math.abs(devant) + droite * 3 + tourne * 60
			-- celle de l'ILS réglé passe devant les autres
			if ils and math.abs((ils.cap - math.deg(math.atan2(p.cz, p.cx)) + 180) % 360 - 180) < 6 and math.abs(-(p.x2 - ils.x) * p.cz + (p.z2 - ils.z) * p.cx) < 100 and math.abs((p.x2 - ils.x) * p.cx + (p.z2 - ils.z) * p.cz) < 2500 then n = n - 60000 end
			if not note or n < note then note, choix = n, p end
		end
	end
	P.VUE:set(choix and 1 or 0)
	if choix then
		for _, k in ipairs({"x1", "y1", "z1", "x2", "y2", "z2"}) do P[k:upper()]:set(choix[k]) end
		P.LARGEUR:set(choix.w and choix.w > 15 and choix.w < 120 and choix.w or LARGEUR)
		P.NOM:set(choix.nom)
	end
end
