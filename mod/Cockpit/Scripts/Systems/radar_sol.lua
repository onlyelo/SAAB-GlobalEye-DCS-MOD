-- Radar du sol, calculé à chaque place à partir de la vraie carte du jeu (Terrain), un peu à chaque pas.
-- Éventail (RBM et HRM) : antenne électronique. Toutes les directions partent ensemble et l'image se refait du plus près au plus loin, un anneau de distance après l'autre.
--   Mode ORD_SOL_MODE, portée ORD_SOL_P, côté ORD_SOL_AXE, largeur ORD_SOL_W. Place et cap de l'avion au départ du passage : EOP_SOLPX, EOP_SOLPZ (grille), EOP_SOLPCAP (degrés, grille) ; EOP_SOLPOSE = 1 quand ils valent.
-- Image carrée (SOL_PATCH = 1) : première image d'une zone (SOL_ZONE change), un jet grossier puis le fin ; ensuite chaque reprise recouvre la précédente. Toujours en s'éloignant de l'avion.
-- ORD_SOL_FRZ = 1 : le passage en cours finit, puis l'écran garde ce qu'il montre. ORD_SOL_ORI : sens de l'écran.
-- Ordre reçu de Systems/mission.lua : SOL_N (n° d'image), SOL_X, SOL_Z (centre), SOL_L (côté, mètres), SOL_AX, SOL_AZ, SOL_ALT, SOL_CAP (avion au moment de l'image ; cap dans la grille, pour la bande aveugle), SOL_E<k> (échos).
-- Résultat : EOP_SOL<j> (éventail) et EOP_SOI<j> (image), j = 1 en bas de l'écran ; EOP_SOIV (image prête), EOP_SOLT (secondes avant la fin de la première image), EOP_SOLFAIT (n° de la dernière image finie), EOP_SOLK (rang de l'arc où en est l'écho, -1 entre deux passages).
-- Le plus lent est de demander au jeu s'il y a un bâtiment (4,5 millionièmes de seconde, dix fois une hauteur) : les réponses sont gardées, le passage suivant va dix fois plus vite.
dofile(LockOn_Options.script_path.."radar_sol.lua")
local ok, Terrain = pcall(require, "terrain")
if not ok then Terrain = nil end
local N, G, COL, NIV = RADAR_IMAGE.points, RADAR_IMAGE.lignes, RADAR_IMAGE.colonnes, RADAR_IMAGE.niveaux
local ln, sin, cos, atan, atan2, abs, floor, sqrt, hasard = math.log, math.sin, math.cos, math.atan, math.atan2, math.abs, math.floor, math.sqrt, math.random
local min, max = math.min, math.max
local H = setmetatable({}, {__index = function(t, nom) local p = get_param_handle(nom) rawset(t, nom, p) return p end})
local function lu(nom) return tonumber(H[nom]:get()) or 0 end
local lettre = {} for k, c in ipairs(RADAR_IMAGE.lettres) do lettre[k - 1] = string.char(c) end
local heure = os and os.clock or function() return 0 end
local avion = get_base_data and get_base_data()
local EAU = {sea = true, lake = true, river = true}
local HORIZON = 4120 -- mètres, comme Systems/mission.lua
local fin = 0 -- heure où le calcul de ce pas doit s'arrêter
local function noter(s) if log and log.write then log.write("GLOBALEYE", log.INFO, s) end end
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

-- ---------------------------------------------------------------- ce qu'il y a au sol, gardé en mémoire par cases : L'EAU, LE NU, sinon l'orientation du bâtiment (radians)
local MOUILLE, NU = -100, -50
local function memoire(pas, essais)
	local M, nb = {}, 0
	local function exact(a, b)
		local c = M[a]
		if not c then c = {} M[a] = c end
		local v = c[b]
		if v then return v end
		local x, z = (a + 0.5) * pas, (b + 0.5) * pas
		if EAU[Terrain.GetSurfaceType(x, z)] then v = MOUILLE
		else
			v = NU
			for _ = 1, essais do -- grandes cases : plusieurs points au hasard dedans, pour ne pas manquer les villages
				if essais > 1 then x, z = (a + hasard()) * pas, (b + hasard()) * pas end
				local l = Terrain.getObjectsAtMapPoint(x, z)
				local o = l and l[1]
				if o then v = tonumber(o.rotation) or 0 break end
			end
		end
		c[b], nb = v, nb + 1
		return v
	end
	local function proche(a, b) -- petites cases : une sur quatre est demandée au jeu ; entre des voisines pareilles, la réponse est la même
		local c = M[a]
		local v = c and c[b]
		if v then return v end
		local a0, b0 = a - a % 2, b - b % 2
		v = exact(a0, b0)
		if a == a0 and b == b0 then return v end
		if a > a0 and exact(a0 + 2, b0) ~= v or b > b0 and exact(a0, b0 + 2) ~= v or a > a0 and b > b0 and exact(a0 + 2, b0 + 2) ~= v then return exact(a, b) end
		return v
	end
	return {pas = pas, exact = exact, lire = essais == 1 and pas < 12 and proche or exact, taille = function() return nb end}
end
-- ce que renvoie un bâtiment : les murs perpendiculaires au radar brillent le plus ; vers : direction du faisceau
local function mur(rotation, vers) local c = abs(cos(2 * (rotation - vers))) return 2.2 + 2.2 * c * c * c end

-- ---------------------------------------------------------------- image carrée
local L, T, attente, tete, queue, sale, curseur = {}, {}, {}, 1, 0, 0, 0 -- L : lignes de points (1 = la plus proche) ; T : lettres de chaque rangée d'écran ; file des lignes à poser ; rangées à envoyer
for k = 1, N do T[k] = {} for c = 1, N / 2 do T[k][c] = lettre[0] end end
local tour_pose = 0
local function a_poser(j) queue = queue + 1 attente[queue] = j end
local function tout_poser() tete, queue = 1, 0 for j = 1, N do if L[j] then a_poser(j) end end end
local function poser_ligne(j)
	local paire = j + j % 2
	local a, b = L[paire - 1] or L[paire], L[paire] or L[paire - 1]
	if tour_pose == 90 then local c = paire / 2 for k = 1, N do local i = N + 1 - k T[k][c] = lettre[a[i] * NIV + b[i]] end -- le loin est à droite
	elseif tour_pose == -90 then local c = (N + 2 - paire) / 2 for k = 1, N do T[k][c] = lettre[b[k] * NIV + a[k]] end
	else local v, t = L[j], T[j] for c = 1, N / 2 do t[c] = lettre[v[2 * c - 1] * NIV + v[2 * c]] end end
end
local function envoyer() -- les lettres vers l'écran, 160 rangées par pas
	local nb = 0
	while tete <= queue and nb < 40 do poser_ligne(attente[tete]) attente[tete] = nil tete, nb, sale = tete + 1, nb + 1, N end
	if tete > queue then tete, queue = 1, 0 end
	if sale == 0 then return end
	for _ = 1, 160 do
		curseur = curseur % N + 1
		H["EOP_SOI"..curseur]:set(table.concat(T[curseur]))
		sale = sale - 1
		if sale == 0 then H.EOP_SOIV:set(1) break end
	end
end
local function effacer_image()
	L, tete, queue, sale = {}, 1, 0, N
	for k = 1, N do local t = T[k] for c = 1, N / 2 do t[c] = lettre[0] end end
	H.EOP_SOIV:set(0)
end

local I -- image en cours
local souvenirs = {} -- mémoire du sol de la zone, par taille de case
local function preparer_passe(n) -- n points par côté
	I.N, I.pas, I.j, I.pente, I.h, I.echos = n, I.l / n, 0, {}, {}, {}
	souvenirs[n] = souvenirs[n] or memoire(I.pas, I.pas > 20 and 2 or 1)
	I.sol = souvenirs[n]
	local f = N / n
	for k = 1, RADAR_IMAGE.echos do
		local e = lu("SOL_E"..k) -- négatif : morceau de navire
		if e ~= 0 then
			local q, i, j = e < 0 and 7.5 or 3, math.ceil(floor(abs(e) / 1000) / f), math.ceil(abs(e) % 1000 / f)
			local m = math.max(I.pas < 4 and 2 or I.pas < 60 and f == 1 and 1 or 0, floor(q / I.pas + 0.5)) -- le véhicule entier, plus une traînée en croix comme sur les vrais radars
			for a = -m, m do for b = -m, m do I.echos[(j + b) * 1000 + i + a] = 8 end end
			if I.pas < 12 and f == 1 then for a = 1, 3 do local v = 6.5 - 1.3 * a for _, c in ipairs({(j + m + a) * 1000 + i, (j - m - a) * 1000 + i, j * 1000 + i + m + a, j * 1000 + i - m - a}) do I.echos[c] = math.max(I.echos[c] or 0, v) end end end
		end
	end
	-- relief entre l'avion et la zone : il peut déjà cacher le premier plan
	local devant, r0 = math.min(I.d - I.l / 2 - 500, 25000), I.d - I.l / 2
	local m
	for i = 1, n do
		local s = (i - n / 2 - 0.5) * I.pas
		if i % 4 == 1 then m = -9 end -- une colonne sur quatre suffit
		if devant > 0 and i % 4 == 1 then for k = 1, 30 do
			local r = r0 - devant * k / 30
			m = math.max(m, (Terrain.GetHeight(I.ax + I.ux * r - I.uz * s, I.az + I.uz * r + I.ux * s) - I.alt) / r)
		end end
		I.pente[i] = m
		I.h[i] = Terrain.GetHeight(I.ax + I.ux * r0 - I.uz * s, I.az + I.uz * r0 + I.ux * s)
	end
end
local function commencer(n, premiere)
	local cx, cz, l = lu("SOL_X"), lu("SOL_Z"), math.max(100, lu("SOL_L"))
	local ax, az = lu("SOL_AX"), lu("SOL_AZ")
	local d = math.max(1, sqrt((cx - ax) ^ 2 + (cz - az) ^ 2))
	I = {n = n, t = 0, l = l, d = d, alt = lu("SOL_ALT"), ax = ax, az = az, ux = (cx - ax) / d, uz = (cz - az) / d, cx = cx, cz = cz, pistes = {}, cout = 0, total = 0}
	I.vers = atan2(I.uz, I.ux)
	I.nez, I.duree, I.grain = math.deg(I.vers) - lu("SOL_CAP"), RADAR_IMAGE.duree(RADAR_IMAGE.rang(l), d), RADAR_IMAGE.grain(d)
	if not pistes then lire_pistes() end
	for _, p in ipairs(pistes) do if abs(p.x - cx) < l + p.l and abs(p.z - cz) < l + p.l then I.pistes[#I.pistes + 1] = p end end
	preparer_passe(premiere and RADAR_IMAGE.apercu or N)
end
local function ligne(j)
	local v, n, pas, alt, sol, cote = {}, I.N, I.pas, I.alt, I.sol, I.sol.pas
	local r = I.d + (j - n / 2 - 0.5) * pas
	local ux, uz = I.ux, I.uz
	local bx, bz = I.cx + ux * (r - I.d), I.cz + uz * (r - I.d)
	for i = 1, n do
		local s = (i - n / 2 - 0.5) * pas
		local x, z = bx - uz * s, bz + ux * s
		local h = Terrain.GetHeight(x + ux * pas / 2, z + uz * pas / 2)
		local vue = (h - alt) / math.max(r, 1)
		local e
		local nez = abs((I.nez + math.deg(atan2(s, r)) + 180) % 360 - 180)
		if nez < RADAR_IMAGE.aveugle or nez > 180 - RADAR_IMAGE.aveugle or vue < I.pente[i] - 0.0005 or r > HORIZON * (sqrt(math.max(0, alt)) + sqrt(math.max(0, h))) then e = -1 -- bande aveugle, ou dans l'ombre du relief
		else
			I.pente[i] = vue
			local c = sol.lire(floor(x / cote), floor(z / cote))
			if c == MOUILLE then e = 0.1
			else
				local rasant = atan((alt - h) / math.max(r, 1))
				local face = math.max(0.02, sin(math.max(0.02, math.min(1.5, rasant + atan((h - I.h[i]) / pas)))))
				e = 2.3 + 1.4 * ln(face / math.max(0.05, sin(rasant)))
				for _, p in ipairs(I.pistes) do -- béton lisse : l'écho repart de l'autre côté
					local dx, dz = x - p.x, z - p.z
					local le, tr = dx * p.cx + dz * p.cz, abs(-dx * p.cz + dz * p.cx)
					if le > 0 and le < p.l and tr < 25 + pas / 2 then e = e - 2.6 * math.min(1, 50 / pas) end
				end
				e = math.max(0.2, math.min(e, 5.8))
				if c ~= NU then e = e + mur(c, I.vers) end
			end
			local q = I.echos[j * 1000 + i] if q then e = math.max(e, q) end
		end
		I.h[i] = h
		e = e + (hasard() + hasard() - 1) * (e < 0 and 0.6 or e < 0.5 and 0.9 or 1.3) * I.grain -- grain du radar
		e = floor(e + 0.5)
		v[i] = e < 0 and 0 or e > NIV - 1 and NIV - 1 or e
	end
	local f = N / n
	if f > 1 then local w = {} for i = 1, N do w[i] = v[math.ceil(i / f)] end v = w end
	for k = (j - 1) * f + 1, j * f do L[k] = v a_poser(k) end
end
local affinage -- les cases devinées sont demandées au jeu pour de bon, une fois l'image montrée : les petits objets paraissent au passage suivant
local function affiner()
	local A = affinage
	while A.j < N do
		A.j = A.j + 1
		local r = (A.j - N / 2 - 0.5) * A.pas
		for i = 1, N do
			local s = (i - N / 2 - 0.5) * A.pas
			A.sol.exact(floor((A.cx + A.ux * r - A.uz * s) / A.sol.pas), floor((A.cz + A.uz * r + A.ux * s) / A.sol.pas))
		end
		if heure() >= fin then return end
	end
	affinage = nil
end

-- ---------------------------------------------------------------- éventail
local DEMI, PIED, RAYON, DIR, DIST = RADAR_IMAGE.demi[1], RADAR_IMAGE.pied, RADAR_IMAGE.rayon, RADAR_IMAGE.rayons, RADAR_IMAGE.distances
local E, V, Vsale, plans = {}, {}, {}, {} -- passage en cours ; lettres de chaque rangée ; rangées à envoyer ; par sens d'écran : où va chaque point de chaque anneau
for j = 1, G do V[j] = {} for c = 1, COL / 2 do V[j][c] = lettre[0] end Vsale[j] = true end
local function effacer() for j = 1, G do local t = V[j] for c = 1, COL / 2 do t[c] = lettre[0] end Vsale[j] = true end end
local function envoyer_eventail() for j = 1, G do if Vsale[j] then Vsale[j] = false H["EOP_SOL"..j]:set(table.concat(V[j])) end end end
local function preparer(tour) -- vrai quand le plan est prêt ; une rangée de cases à la fois
	local P = plans[tour]
	if not P then P = {j = 0} for b = 1, DIST do P[b] = {} end plans[tour] = P end
	local pas = 2 * OP.sol / G
	while P.j < G do
		if heure() >= fin then return false end
		P.j = P.j + 1
		local r1, b1
		for i = 1, COL do
			local x, y = RADAR_IMAGE.depuis_ecran((i - COL / 2 - 0.5) * pas, OP.sol - (P.j - 0.5) * pas, tour)
			y = PIED - y
			local a = math.deg(atan2(x, y))
			local r, b = floor((a + DEMI) / (2 * DEMI) * DIR) + 1, floor(sqrt(x * x + y * y) / RAYON * DIST) + 1
			if y <= 0 or r < 1 or r > DIR or b > DIST then r, b = 1, 0 end -- hors de l'éventail
			if i % 2 == 1 then r1, b1 = r, b
			elseif b1 > 0 or b > 0 then
				local q = P[math.max(b1, b)] -- deux cases par lettre
				local n = #q
				q[n + 1], q[n + 2], q[n + 3], q[n + 4], q[n + 5], q[n + 6] = P.j, i / 2, r1, b1, r, b
			end
		end
	end
	return true
end
local val = {} for r = 1, DIR do val[r] = {[0] = 0} end
local function demarrer(mode) -- un passage : tout part de la place qu'a l'avion maintenant
	local x, alt, z = avion.getSelfCoordinates()
	local cap = (360 - math.deg(avion.getHeading())) % 360
	E.x, E.z, E.alt, E.b, E.r, E.t, E.marche = x, z, alt, 1, nil, 0, true
	H.EOP_SOLPX:set(x) H.EOP_SOLPZ:set(z) H.EOP_SOLPCAP:set(cap) H.EOP_SOLPOSE:set(1)
	E.f = RADAR_IMAGE.faisceau[mode]
	if E.f == 0 then return end
	E.ux, E.uz, E.vers, E.vif, E.pente, E.hp = {}, {}, {}, {}, {}, {}
	local h0 = Terrain.GetHeight(x, z)
	for r = E.r1, E.r2, E.f do
		local rel = (r - 1 + E.f / 2) / DIR * 2 * DEMI - DEMI
		local nez, a = abs((E.axe + rel + 180) % 360 - 180), math.rad(cap + E.axe + rel)
		E.ux[r], E.uz[r], E.vers[r], E.pente[r], E.hp[r] = cos(a), sin(a), atan2(sin(a), cos(a)), -1.75, h0 -- trop à la verticale : rien
		E.vif[r] = not (mode == 3 and (nez < RADAR_IMAGE.aveugle or nez > 180 - RADAR_IMAGE.aveugle)) -- fenêtre vide
	end
end
local function anneau(mode) -- l'anneau E.b, direction par direction ; faux si le temps manque
	local b, f, pas, alt, sol = E.b, E.f, E.pas, E.alt, E.sol
	local d = (b - 0.5) * pas
	local base, gain, seuil, bati, grain = 2.1, 1.4, 5.8, 0.9, 1.2
	if mode == 1 then base, gain, seuil, bati, grain = 1.9, 2.6, 6, 0.7, 0.8 end -- faisceau large : seulement les masses
	grain = grain * RADAR_IMAGE.grain(d)
	local eau = 0.7 * RADAR_IMAGE.grain(d)
	local portee, GetHeight = HORIZON * sqrt(math.max(0, alt)), Terrain.GetHeight
	local depart, fin_r = E.r or E.r1, E.r2
	local vif, ux, uz, pente, hp, vers, ex, ez, lire = E.vif, E.ux, E.uz, E.pente, E.hp, E.vers, E.x, E.z, sol.lire
	local haut = portee < d and 0 or nil -- sous l'horizon même au niveau de la mer : pas de racine à calculer
	for r = depart, fin_r, f do
		if r % 16 < f and r > depart and heure() >= fin then E.r = r return false end
		local e = 0
		if vif[r] then
			local x, z = ex + ux[r] * d, ez + uz[r] * d
			local h = GetHeight(x, z)
			local vue = (h - alt) / d
			if haut and d > portee + HORIZON * sqrt(math.max(0, h)) then vif[r] = false
			elseif vue >= pente[r] - 0.0005 then
				if vue > pente[r] then pente[r] = vue end
				local c = lire(floor(x / pas), floor(z / pas))
				if c == MOUILLE then e = 0.1
				else
					local rasant = atan((alt - h) / d)
					e = base + gain * ln(max(0.02, sin(max(0.02, min(1.5, rasant + atan((h - hp[r]) / pas))))) / max(0.05, sin(rasant)))
					e = max(0.2, min(e, seuil))
					if c ~= NU then e = e + mur(c, vers[r]) * bati end
				end
				e = floor(e + (hasard() + hasard() - 1) * (e < 0.5 and eau or grain) + 0.5)
				e = e < 0 and 0 or e > NIV - 1 and NIV - 1 or e
			end
			hp[r] = h
		end
		for q = r, r + f - 1 do val[q][b] = e end
	end
	E.r = nil
	-- l'anneau est complet : il paraît à l'écran
	local q = plans[E.tour][b]
	for n = 1, #q, 6 do
		local j = q[n]
		V[j][q[n + 1]], Vsale[j] = lettre[(val[q[n + 2]][q[n + 3]] or 0) * NIV + (val[q[n + 4]][q[n + 5]] or 0)], true
	end
	return true
end
local function balayer(dt, mode, gel)
	local tour, axe, p = RADAR_IMAGE.tour_eventail(lu("ORD_SOL_AXE"), lu("ORD_SOL_ORI")), RADAR_IMAGE.axes[math.max(1, lu("ORD_SOL_AXE"))] or 0, lu("ORD_SOL_P")
	local demi = RADAR_IMAGE.demi[math.max(1, lu("ORD_SOL_W"))] or DEMI
	local milieu = demi < DEMI and math.max(demi - DEMI, math.min(DEMI - demi, lu("ORD_SOL_AZ"))) or 0
	local cle = table.concat({mode, p, axe, demi, floor(milieu), tour}, "/")
	if cle ~= E.cle then
		local pas = (RADAR_IMAGE.portees[p] or 40) * 1852 / DIST
		local sol = E.sol and E.sol.pas == pas and E.sol or memoire(pas, pas > 100 and 2 or 1)
		effacer()
		for r = 1, DIR do val[r] = {[0] = 0} end
		local r1 = math.max(1, floor((milieu - demi + DEMI) / (2 * DEMI) * DIR / 2) * 2 + 1)
		E = {cle = cle, tour = tour, axe = axe, pas = pas, sol = sol, r1 = r1, r2 = math.min(DIR, floor((milieu + demi + DEMI) / (2 * DEMI) * DIR / 2 + 0.5) * 2), repos = 0, finis = 0, duree = 0}
	end
	if not preparer(tour) then return end
	if not E.marche then
		if gel and E.finis > 0 then return end
		E.repos = E.repos - dt
		if E.repos > 0 then return end
		if E.sol.taille() > 150000 then E.sol = memoire(E.pas, E.pas > 100 and 2 or 1) end
		demarrer(mode)
	end
	E.t = E.t + dt
	local vise = math.min(DIST, math.ceil(DIST * E.t / (RADAR_IMAGE.passage[mode] * (1 + (RADAR_IMAGE.portees[p] or 40) / 80))))
	if E.f == 0 then E.b = vise + 1 -- GMT : pas d'image, seulement les échos mobiles
	else while E.b <= vise and anneau(mode) do E.b = E.b + 1 if heure() >= fin then break end end end
	H.EOP_SOLK:set(math.min(RADAR_IMAGE.arcs, math.ceil(E.b / DIST * RADAR_IMAGE.arcs)))
	if E.b > DIST then
		E.marche, E.repos, E.finis = false, RADAR_IMAGE.attente[mode], E.finis + 1
		H.EOP_SOLK:set(-1)
		if E.finis <= 2 and mode ~= 2 then noter(string.format("radar du sol, éventail %s, passage %d : %.2f s, %.0f ms de calcul", RADAR_IMAGE.modes[mode], E.finis, E.t, ((E.cout or 0) + heure() - (fin - E.permis)) * 1000)) end
		E.cout = 0
	end
end

effacer()
envoyer_eventail()
H.EOP_SOLT:set(0) H.EOP_SOLK:set(-1) H.EOP_SOIV:set(0) H.EOP_SOLFAIT:set(0) H.EOP_SOLAGE:set(0) H.EOP_SOLMAJ:set(0) H.EOP_SOLPOSE:set(0) H.EOP_SOLPX:set(0) H.EOP_SOLPZ:set(0) H.EOP_SOLPCAP:set(0)
for j = 1, N do H["EOP_SOI"..j]:set(string.rep(lettre[0], N / 2)) end
local faite, zone, finie, age, montre = 0, 0, false, 0, nil
local function former(dt) -- image carrée : des lignes entières, sans dépasser le temps permis
	I.t, I.total = I.t + dt, I.total + dt
	local vise = math.ceil(I.N * I.t / (I.duree * (I.N < N and 0.15 or 0.85))) -- le vrai temps de prise, même si le calcul est plus rapide
	if I.j >= vise then return end
	local debut = heure()
	repeat
		I.j = I.j + 1
		local bon, e = pcall(ligne, I.j)
		if not bon then noter("image radar, ligne : "..tostring(e)) I = nil return end
	until I.j >= I.N or I.j >= vise or heure() >= fin
	I.cout = I.cout + heure() - debut
	if I.j < I.N then return end
	noter(string.format("image radar du sol : %.1f km de côté, %d points, %.0f ms de calcul en %.1f s", I.l / 1000, I.N, I.cout * 1000, I.t))
	if I.N < N then preparer_passe(N) I.t, I.cout = 0, 0 return end
	if not finie and I.sol.lire ~= I.sol.exact then affinage = {j = 0, sol = I.sol, pas = I.pas, cx = I.cx, cz = I.cz, ux = I.ux, uz = I.uz} end
	finie, age = true, 0
	H.EOP_SOLFAIT:set(I.n) I = nil
end
return function(dt, au_poste) -- à chaque pas, même invité ; au_poste : quelqu'un est assis à un poste sur ce PC
	if not Terrain or not avion then return end
	local gel, vu = lu("ORD_SOL_FRZ") > 0.5, false
	for i = 1, 5 do vu = vu or lu("OPS"..i.."_SOL") > 0.5 end
	local carree = lu("SOL_PATCH") > 0.5
	local vif = carree and not finie or not carree and (E.finis or 0) == 0
	local permis = au_poste == false and RADAR_IMAGE.budget_loin or vif and RADAR_IMAGE.budget_vif or RADAR_IMAGE.budget
	local n = lu("SOL_N")
	fin = heure() + permis
	if n ~= faite then
		faite, I = n, nil
		local neuve = lu("SOL_ZONE") ~= zone
		if neuve then zone, finie, affinage, souvenirs = lu("SOL_ZONE"), false, nil, {} effacer_image() end -- autre zone : l'ancienne image ne vaut plus rien
		if n > 0 then
			local bon, e = pcall(commencer, n, not finie)
			if not bon then I = nil noter("image radar : "..tostring(e)) end
		end
	elseif I and not (gel and finie) then former(dt)
	elseif affinage and carree then local bon, e = pcall(affiner) if not bon then affinage = nil noter("image radar, affinage : "..tostring(e)) end end
	if finie then age = age + dt end
	local tour = RADAR_IMAGE.tour_image(lu("SOL_COTE"), lu("ORD_SOL_ORI"))
	if tour ~= tour_pose then tour_pose = tour tout_poser() end
	if vu and carree then envoyer() end
	H.EOP_SOLT:set(I and not finie and math.min(98, math.max(1, math.ceil(I.duree - I.total))) or 0)
	H.EOP_SOLMAJ:set(I and finie and 1 or 0) H.EOP_SOLAGE:set(floor(age))
	-- éventail
	local mode = vu and not carree and lu("SOL_MARCHE") > 0.5 and lu("ORD_SOL_MODE") or 0
	if mode ~= montre then montre = mode H.EOP_SOLK:set(-1) if mode > 0 then effacer() E = {sol = E.sol} else H.EOP_SOLPOSE:set(0) end end
	if mode == 0 then return envoyer_eventail() end
	fin = heure() + permis
	E.permis = permis
	local avant = heure()
	local bon, e = pcall(balayer, dt, mode, gel)
	E.cout = (E.cout or 0) + heure() - avant
	if not bon then if E.erreur ~= e then E.erreur = e noter("éventail radar : "..tostring(e)) end E.marche = false E.repos = 1 end
	envoyer_eventail()
end
