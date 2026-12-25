-- Radar du sol, calculé à chaque place à partir de la vraie carte du jeu (Terrain), un peu à chaque pas.
-- Éventail (RBM et HRM) : rayon par rayon depuis l'avion, SOL_VX, SOL_VZ, SOL_VALT, SOL_VCAP ; mode ORD_SOL_MODE, portée ORD_SOL_P, côté ORD_SOL_AXE, largeur ORD_SOL_W.
-- Image carrée (SOL_PATCH = 1) : comptée pendant SOL_DUREE, puis montrée d'un coup.
-- Ordre reçu de Systems/mission.lua : SOL_N (n° d'image), SOL_X, SOL_Z (centre), SOL_L (côté, mètres), SOL_AX, SOL_AZ, SOL_ALT (avion au moment de l'image), SOL_E<k> (échos).
-- Résultat : EOP_SOL<j> (ligne j, 1 = la plus proche, en bas), EOP_SOLT (secondes restantes), EOP_SOLK (direction de l'antenne, degrés depuis l'axe).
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
local HORIZON = 4120 -- mètres, comme Systems/mission.lua
local I -- image en cours
local function commencer(n)
	local cx, cz, l = lu("SOL_X"), lu("SOL_Z"), math.max(100, lu("SOL_L"))
	local ax, az = lu("SOL_AX"), lu("SOL_AZ")
	local d = math.max(1, sqrt((cx - ax) ^ 2 + (cz - az) ^ 2))
	I = {n = n, j = 0, pas = l / N, d = d, alt = lu("SOL_ALT"), ux = (cx - ax) / d, uz = (cz - az) / d, cx = cx, cz = cz, pente = {}, h = {}, pistes = {}, echos = {}, texte = {}, duree = math.max(1, lu("SOL_DUREE"))}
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
end
-- ce que renvoie un bâtiment : les murs perpendiculaires au radar brillent le plus
local function batiment(x, z, ux, uz)
	local l = Terrain.getObjectsAtMapPoint(x, z)
	local o = l and l[1]
	if not o then return 0 end
	local a = (tonumber(o.rotation) or 0) - math.atan2(uz, ux)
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
		if vue < I.pente[i] - 0.0005 or r > HORIZON * (sqrt(math.max(0, I.alt)) + sqrt(math.max(0, h))) then n = -1 -- dans l'ombre du relief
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
				n = n + batiment(x, z, I.ux, I.uz)
				if I.pas > 20 then n = math.max(n, 2.3 + batiment(x + (hasard() - 0.5) * I.pas, z + (hasard() - 0.5) * I.pas, I.ux, I.uz) * 0.9) end
			end
			for _, e in ipairs(I.echos) do if e.i == i and e.j == j then n = 8 end end
		end
		I.h[i] = h
		n = n + (hasard() + hasard() - 1) * (n < 0 and 0.6 or n < 0.5 and 0.9 or 1.3) -- grain du radar
		v[i] = math.max(0, math.min(NIV - 1, floor(n + 0.5)))
	end
	local t = {}
	for k = 1, N / 2 do t[k] = lettre[v[2 * k - 1] * NIV + v[2 * k]] end
	I.texte[j] = table.concat(t)
end

-- ---------------------------------------------------------------- écriture des lignes : seulement celles qui changent
local ecrit = {}
local function ecrire(j, s) if ecrit[j] ~= s then ecrit[j] = s H["EOP_SOL"..j]:set(s) end end
local function effacer() for j = 1, N do ecrire(j, VIDE) end end

-- ---------------------------------------------------------------- éventail
local DEMI, PIED, RAYON = RADAR_IMAGE.demi[1], RADAR_IMAGE.pied, RADAR_IMAGE.rayon
local FORMES = {[1] = {n = 50, b = 80, dup = 2}, [3] = {n = 160, b = 160, dup = 1}} -- rayons, points par rayon, points d'écran par case
local function preparer(F) -- pour chaque case de l'écran : son rayon et son rang dessus (0 : hors de l'éventail)
	local pas, m = 2 * OP.sol / N * F.dup, N / F.dup
	F.m, F.r, F.k = m, {}, {}
	for j = 1, m do
		F.r[j], F.k[j] = {}, {}
		for i = 1, m do
			local x, y = (i - m / 2 - 0.5) * pas, PIED - (OP.sol - (j - 0.5) * pas)
			local d, a = sqrt(x * x + y * y) / RAYON, math.deg(math.atan2(x, y))
			local r, b = floor((a + DEMI) / (2 * DEMI) * F.n) + 1, floor(d * F.b) + 1
			if y <= 0 or r < 1 or r > F.n or b > F.b then r = 0 end
			F.r[j][i], F.k[j][i] = r, b
		end
	end
end
local E = {val = {}} -- éventail en cours : ce que chaque rayon a renvoyé
-- un rayon ; rel : degrés depuis l'axe. Rend une fonction qui en calcule un morceau, et dit vrai quand il est fini : le terrain lointain, lu la première fois, est lent.
local function rayon(F, mode, r, rel)
	local v = {}
	E.val[r] = v
	local axe = RADAR_IMAGE.axes[math.max(1, lu("ORD_SOL_AXE"))] or 0
	local nez = math.abs((axe + rel + 180) % 360 - 180)
	if mode == 3 and (nez < RADAR_IMAGE.aveugle or nez > 180 - RADAR_IMAGE.aveugle) then return function() return true end end -- fenêtre vide
	local a = math.rad(lu("SOL_VCAP") + axe + rel)
	local ux, uz, ax, az, alt = cos(a), sin(a), lu("SOL_VX"), lu("SOL_VZ"), lu("SOL_VALT")
	local pas = (RADAR_IMAGE.portees[lu("ORD_SOL_P")] or 40) * 1852 / F.b
	local pente, hp = -1.75, Terrain.GetHeight(ax, az) -- trop à la verticale : rien
	local base, gain, seuil = 2.1, 1.4, 5.8
	if mode == 1 then base, gain, seuil = 1.9, 2.6, 6 end -- faisceau large : seulement les masses
	local debut = 1
	return function()
		for b = debut, math.min(F.b, debut + 9) do
			local d = (b - 0.5) * pas
			local x, z = ax + ux * d, az + uz * d
			local h = Terrain.GetHeight(x, z)
			local vue, n = (h - alt) / d, 0
			if d > HORIZON * (sqrt(math.max(0, alt)) + sqrt(math.max(0, h))) then return true end
			if vue >= pente - 0.0005 then
				pente = math.max(vue, pente)
				if EAU[Terrain.GetSurfaceType(x, z)] then n = 0.1
				else
					local rasant = atan((alt - h) / d)
					n = base + gain * ln(math.max(0.02, sin(math.max(0.02, math.min(1.5, rasant + atan((h - hp) / pas))))) / math.max(0.05, sin(rasant)))
					n = math.max(0.2, math.min(n, seuil)) + batiment(x + (hasard() - 0.5) * pas, z + (hasard() - 0.5) * pas, ux, uz) * (mode == 1 and 0.7 or 0.9)
				end
				n = n + (hasard() + hasard() - 1) * (n < 0.5 and 0.7 or mode == 1 and 0.8 or 1.2)
			end
			hp = h
			v[b] = math.max(0, math.min(NIV - 1, floor(n + 0.5)))
		end
		debut = debut + 10
		return debut > F.b
	end
end
local function rangee(F, j) -- une rangée de cases, donc une ou deux lignes de texte
	local t, R, K, val = {}, F.r[j], F.k[j], E.val
	if F.dup == 2 then
		for i = 1, F.m do local c = R[i] > 0 and val[R[i]] t[i] = lettre[(c and c[K[i]] or 0) * (NIV + 1)] end
		local s = table.concat(t) ecrire(2 * j - 1, s) ecrire(2 * j, s)
	else
		for i = 1, F.m, 2 do
			local c, d = R[i] > 0 and val[R[i]], R[i + 1] > 0 and val[R[i + 1]]
			t[(i + 1) / 2] = lettre[(c and c[K[i]] or 0) * NIV + (d and d[K[i + 1]] or 0)]
		end
		ecrire(j, table.concat(t))
	end
end
local function balayer(dt, mode)
	local F = FORMES[mode] or FORMES[1]
	if not F.m then preparer(F) end
	local demi = RADAR_IMAGE.demi[math.max(1, lu("ORD_SOL_W"))] or DEMI
	local milieu = demi < DEMI and math.max(demi - DEMI, math.min(DEMI - demi, lu("ORD_SOL_AZ"))) or 0
	local cle = table.concat({mode, lu("ORD_SOL_P"), lu("ORD_SOL_AXE"), demi, floor(milieu / 2)}, "/")
	if cle ~= E.cle then E = {cle = cle, val = {}, file = {}, a = milieu - demi, sens = 1, rang = 0, fait = nil} end
	local avant, attend = E.a, #E.file > 0 -- terrain pas encore lu : l'antenne attend
	if not attend then
		E.a = E.a + E.sens * 2 * DEMI / (mode == 3 and RADAR_IMAGE.balayage_hrm or RADAR_IMAGE.balayage) * dt
		if E.a > milieu + demi then if mode == 3 then E.a = milieu - demi else E.a, E.sens = milieu + demi, -1 end
		elseif E.a < milieu - demi then E.a, E.sens = milieu - demi, 1 end
	end
	H.EOP_SOLK:set(E.a)
	if mode == 2 then return end -- GMT : pas d'image, seulement les échos mobiles
	local r = math.max(1, math.min(F.n, floor((E.a + DEMI) / (2 * DEMI) * F.n) + 1))
	local de = E.fait and math.abs(E.a - avant) < 2 * DEMI / 4 and E.fait + (r > E.fait and 1 or r < E.fait and -1 or 0) or r
	if de ~= E.fait then for q = de, r, r >= de and 1 or -1 do E.file[#E.file + 1] = rayon(F, mode, q, (q - 0.5) / F.n * 2 * DEMI - DEMI) end E.fait = r end
	local heure = os and os.clock or function() return 0 end
	local debut = heure()
	while E.file[1] and heure() - debut < 0.003 do if E.file[1]() then table.remove(E.file, 1) end end
	for _ = 1, F.dup == 2 and 12 or 16 do E.rang = E.rang % F.m + 1 rangee(F, E.rang) end
end

effacer()
H.EOP_SOLT:set(0) H.EOP_SOLK:set(0)
local faite, prete, montre = 0, nil, nil
local function noter(s) if log and log.write then log.write("GLOBALEYE", log.INFO, s) end end
return function(dt) -- à chaque pas, même invité
	if not Terrain then return end
	local n = lu("SOL_N")
	if n ~= faite then
		faite, I, prete = n, nil, nil
		if n > 0 then
			local bon, e = pcall(commencer, n)
			if not bon then I = nil noter("image radar : "..tostring(e)) end
		end
	elseif I then
		I.reste = (I.reste or 0) + N * dt / I.duree
		while I and I.reste >= 1 do
			I.reste, I.j = I.reste - 1, I.j + 1
			local avant = os and os.clock and os.clock() or 0
			local bon, e = pcall(ligne, I.j)
			I.cout = (I.cout or 0) + (os and os.clock and os.clock() or 0) - avant
			if not bon then noter("image radar, ligne : "..tostring(e)) I = nil break end
			if I.j >= N then
				noter(string.format("image radar du sol : %.1f km de côté, %d échos, %.0f ms de calcul en %d s", I.pas * N / 1000, #I.echos, I.cout * 1000, I.duree))
				prete, I = I.texte, nil
			end
		end
	end
	H.EOP_SOLT:set(I and math.ceil((N - I.j) / N * I.duree) or 0)
	-- ce qui est montré : l'image carrée, l'éventail, ou rien
	local vu = false for i = 1, 5 do vu = vu or lu("OPS"..i.."_SOL") > 0.5 end
	local mode = not vu and 0 or lu("SOL_PATCH") > 0.5 and (prete and 5 or 4) or lu("SOL_MARCHE") > 0.5 and lu("ORD_SOL_MODE") or 0
	if mode ~= montre then
		montre = mode effacer() E = {val = {}}
		if mode == 5 then for j = 1, N do ecrire(j, prete[j]) end end
	end
	if mode >= 1 and mode <= 3 then
		local avant = os and os.clock and os.clock() or 0
		local bon, e = pcall(balayer, dt, mode)
		local cout = (os and os.clock and os.clock() or 0) - avant
		E.cout, E.pire, E.pas = (E.cout or 0) + cout, math.max(E.pire or 0, cout), (E.pas or 0) + 1
		if E.pas == 400 then noter(string.format("radar du sol, éventail %s : %.2f ms par pas de 50 ms, %.0f au pire", RADAR_IMAGE.modes[mode], E.cout / 400 * 1000, E.pire * 1000)) end -- une fois par réglage, après 20 s
		if not bon and E.erreur ~= e then E.erreur = e noter("éventail radar : "..tostring(e)) end
	end
end
