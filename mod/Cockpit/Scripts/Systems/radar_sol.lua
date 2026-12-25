-- Image radar du sol, calculée à chaque place à partir de la vraie carte du jeu (Terrain), quelques lignes à la fois.
-- Ordre reçu de Systems/mission.lua : SOL_N (n° d'image), SOL_X, SOL_Z (centre), SOL_L (côté, mètres), SOL_AX, SOL_AZ, SOL_ALT (avion au moment de l'image), SOL_E<k> (échos).
-- Résultat : EOP_SOL<j> (ligne j, 1 = la plus proche, en bas), EOP_SOLP (avancement, 0 à 100).
-- Le haut de l'image est le côté opposé à l'avion : les ombres montent toujours.
dofile(LockOn_Options.script_path.."radar_sol.lua")
local ok, Terrain = pcall(require, "terrain")
if not ok then Terrain = nil end
local N, NIV = RADAR_IMAGE.points, RADAR_IMAGE.niveaux
local ln, sin, cos, atan, floor, sqrt, hasard = math.log, math.sin, math.cos, math.atan, math.floor, math.sqrt, math.random
local H = setmetatable({}, {__index = function(t, nom) local p = get_param_handle(nom) rawset(t, nom, p) return p end})
local function lu(nom) return tonumber(H[nom]:get()) or 0 end
local lettre = {} for k, c in ipairs(RADAR_IMAGE.lettres) do lettre[k - 1] = string.char(c) end
local VIDE = string.rep(lettre[0], N / 2)
local EAU = {sea = true, lake = true, river = true}
local pistes -- toutes les pistes de la carte, lues une fois
local function lire_pistes()
	pistes = {}
	for _, a in pairs(Terrain.GetTerrainConfig and Terrain.GetTerrainConfig("Airdromes") or {}) do
		local bon, l = pcall(Terrain.getRunwayList, a.roadnet)
		for _, r in pairs(bon and l or {}) do if r.edge1x and r.edge2x then
			local dx, dz = r.edge2x - r.edge1x, r.edge2y - r.edge1y
			local d = sqrt(dx * dx + dz * dz)
			if d > 400 then pistes[#pistes + 1] = {x = r.edge1x, z = r.edge1y, l = d, cx = dx / d, cz = dz / d} end
		end end
	end
end
local I -- image en cours
local function commencer(n)
	local cx, cz, l = lu("SOL_X"), lu("SOL_Z"), math.max(100, lu("SOL_L"))
	local ax, az = lu("SOL_AX"), lu("SOL_AZ")
	local d = math.max(1, sqrt((cx - ax) ^ 2 + (cz - az) ^ 2))
	I = {n = n, j = 0, pas = l / N, d = d, alt = lu("SOL_ALT"), ux = (cx - ax) / d, uz = (cz - az) / d, cx = cx, cz = cz, pente = {}, h = {}, pistes = {}, echos = {}, duree = 8}
	for k, v in ipairs(RADAR_IMAGE.largeurs) do if math.abs(v * 1852 - l) < 50 then I.duree = RADAR_IMAGE.durees[k] end end
	if not pistes then lire_pistes() end
	for _, p in ipairs(pistes) do if math.abs(p.x - cx) < l + p.l and math.abs(p.z - cz) < l + p.l then I.pistes[#I.pistes + 1] = p end end
	for k = 1, RADAR_IMAGE.echos do local e = lu("SOL_E"..k) if e > 0 then I.echos[#I.echos + 1] = {i = floor(e / 1000), j = e % 1000} end end
	-- relief entre l'avion et la zone : il peut déjà cacher le premier plan
	local devant = math.min(d - l / 2 - 500, 25000)
	local r0 = d - l / 2
	for i = 1, N do
		local s, m = (i - N / 2 - 0.5) * I.pas, -9
		if devant > 0 then for k = 1, 30 do
			local r = r0 - devant * k / 30
			m = math.max(m, (Terrain.GetHeight(ax + I.ux * r - I.uz * s, az + I.uz * r + I.ux * s) - I.alt) / r)
		end end
		I.pente[i] = m
		I.h[i] = Terrain.GetHeight(ax + I.ux * r0 - I.uz * s, az + I.uz * r0 + I.ux * s)
	end
	for j = 1, N do H["EOP_SOL"..j]:set(VIDE) end
end
-- ce que renvoie un bâtiment : les murs perpendiculaires au radar brillent le plus
local function batiment(x, z)
	local l = Terrain.getObjectsAtMapPoint(x, z)
	local o = l and l[1]
	if not o then return 0 end
	local a = (tonumber(o.rotation) or 0) - math.atan2(I.uz, I.ux)
	return 2.2 + 2.2 * math.abs(cos(2 * a)) ^ 3
end
local function ligne(j)
	local v = {}
	local r = I.d + (j - N / 2 - 0.5) * I.pas
	local bx, bz = I.cx + I.ux * (r - I.d), I.cz + I.uz * (r - I.d)
	for i = 1, N do
		local s = (i - N / 2 - 0.5) * I.pas
		local x, z = bx - I.uz * s, bz + I.ux * s
		local h = Terrain.GetHeight(x + I.ux * I.pas / 2, z + I.uz * I.pas / 2)
		local vue = (h - I.alt) / math.max(r, 1)
		local n
		if vue < I.pente[i] - 0.0005 then n = -1 -- dans l'ombre du relief
		else
			I.pente[i] = vue
			if EAU[Terrain.GetSurfaceType(x, z)] then n = 0.1
			else
				local rasant = atan((I.alt - h) / math.max(r, 1))
				local face = math.max(0.02, sin(math.max(0.02, math.min(1.5, rasant + atan((h - I.h[i]) / I.pas)))))
				n = 2.3 + 1.4 * ln(face / math.max(0.05, sin(rasant)))
				for _, p in ipairs(I.pistes) do -- béton lisse : l'écho repart de l'autre côté
					local dx, dz = x - p.x, z - p.z
					local le, tr = dx * p.cx + dz * p.cz, math.abs(-dx * p.cz + dz * p.cx)
					if le > 0 and le < p.l and tr < 25 + I.pas / 2 then n = n - 2.6 * math.min(1, 50 / I.pas) end
				end
				n = math.max(0.2, math.min(n, 5.8))
				n = n + batiment(x, z)
				if I.pas > 20 then n = math.max(n, 2.3 + batiment(x + (hasard() - 0.5) * I.pas, z + (hasard() - 0.5) * I.pas) * 0.9) end
			end
			for _, e in ipairs(I.echos) do if e.i == i and e.j == j then n = 8 end end
		end
		I.h[i] = h
		n = n + (hasard() + hasard() - 1) * (n < 0 and 0.6 or n < 0.5 and 0.9 or 1.3) -- grain du radar
		v[i] = math.max(0, math.min(NIV - 1, floor(n + 0.5)))
	end
	local t = {}
	for k = 1, N / 2 do t[k] = lettre[v[2 * k - 1] * NIV + v[2 * k]] end
	H["EOP_SOL"..j]:set(table.concat(t))
end
for j = 1, N do H["EOP_SOL"..j]:set(VIDE) end
H.EOP_SOLP:set(0)
local faite = 0
return function(dt) -- à chaque pas, même invité
	if not Terrain then return end
	local n = lu("SOL_N")
	if n ~= faite then
		faite, I = n, nil
		if n > 0 then
			local bon, e = pcall(commencer, n)
			if not bon then I = nil if log and log.write then log.write("GLOBALEYE", log.INFO, "image radar : "..tostring(e)) end end
		end
		H.EOP_SOLP:set(0)
	elseif I then
		I.reste = (I.reste or 0) + N * dt / I.duree
		while I and I.reste >= 1 do
			I.reste, I.j = I.reste - 1, I.j + 1
			local avant = os and os.clock and os.clock() or 0
			local bon, e = pcall(ligne, I.j)
			I.cout = (I.cout or 0) + (os and os.clock and os.clock() or 0) - avant
			if not bon then if log and log.write then log.write("GLOBALEYE", log.INFO, "image radar, ligne : "..tostring(e)) end I = nil break end
			if I.j >= N then
				H.EOP_SOLP:set(100)
				if log and log.write then log.write("GLOBALEYE", log.INFO, string.format("image radar du sol : %.1f km de côté, %d échos, %.0f ms de calcul en %d s", I.pas * N / 1000, #I.echos, I.cout * 1000, I.duree)) end
				I = nil
			end
		end
		if I then H.EOP_SOLP:set(floor(I.j / N * 99)) end
	end
end
