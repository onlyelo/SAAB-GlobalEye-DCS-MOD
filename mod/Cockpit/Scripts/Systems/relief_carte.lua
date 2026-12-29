-- Carte du relief : lit la hauteur du sol dans la carte du jeu et prépare deux images, à plat (cap en haut) et vue de l'avion (fond de l'horizon artificiel). Calculée sur chaque PC, un peu à chaque pas.
-- Demandes : NAV_FOND (3 hauteur par rapport à l'avion, 4 altitude), NAV_PORTEE (milles). plat, vue : vrai si un écran montre l'image (Systems/ecrans.lua).
-- Sorties : RCP_<j> (carte), RCR_<j> (même carte réduite de moitié, pour la rose), RCV_<j> (vue de l'avion), j = 1 en haut. RCP_M, RCV_M : police (1 ou 2 ; 0, pas d'image). RCV_DX (radians) : cap de l'image moins cap de l'avion.
--   RCP_DX, RCP_DY (mètres sur la dalle), RCP_R (radians) : déplacement de l'avion depuis le calcul de l'image à plat, elle glisse d'autant.
dofile(LockOn_Options.script_path.."relief_carte.lua")
local C = RELIEF_CARTE
if not C.actif then get_param_handle("RCP_M"):set(0) get_param_handle("RCV_M"):set(0) return function() end end -- coupé : rien n'est lu dans la carte du jeu, aucun texte écrit
local ok, Terrain = pcall(require, "terrain")
if not ok or type(Terrain) ~= "table" or not Terrain.GetHeight then Terrain = nil end
local floor, sin, cos, sqrt, abs, min, max, concat = math.floor, math.sin, math.cos, math.sqrt, math.abs, math.min, math.max, table.concat
local heure = os and os.clock or function() return 0 end
local H = setmetatable({}, {__index = function(t, nom) local p = get_param_handle(nom) rawset(t, nom, p) return p end})
local function lu(nom) return tonumber(H[nom]:get()) or 0 end
local lettre = {} for k, c in ipairs(C.lettres) do lettre[k - 1] = string.char(c) end
local function noter(s) if log and log.write then log.write("GLOBALEYE", log.INFO, s) end end
local MER = {sea = true, lake = true, river = true}
local TRAME = {{0, 8, 2, 10}, {12, 4, 14, 6}, {3, 11, 1, 9}, {15, 7, 13, 5}} -- points alternés : adoucit le passage d'une nuance à l'autre
for _, l in ipairs(TRAME) do for i = 1, 4 do l[i] = (l[i] + 0.5) / 16 end end
local fin = 0

-- ---------------------------------------------------------------- sol, gardé en mémoire : une valeur par case, hauteur et pente ensemble
local LIGNE = 1048576
local function sol(pas, force)
	local t, hs, nb, S = {}, {}, 0, {pas = pas}
	local GetHeight, Surface = Terrain.GetHeight, Terrain.GetSurfaceType
	local raide = 127 * (force or 1.9) * (pas / 100) ^ 0.35 -- vues de loin, les pentes sont plus douces : on les force d'autant
	local function hauteur(i, j) -- les pentes se servent des cases voisines : une lecture par case au lieu de trois
		local cle = i * LIGNE + j
		local h = hs[cle]
		if not h then h = GetHeight(i * pas, j * pas) or 0 hs[cle] = h end
		return h
	end
	function S.lire(i, j) -- i vers le nord, j vers l'est ; -1 : eau
		local cle = i * LIGNE + j
		local v = t[cle]
		if v then return v end
		local h, n, e = hauteur(i, j), hauteur(i + 1, j), hauteur(i, j + 1)
		if abs(n - h) < 0.3 and abs(e - h) < 0.3 and Surface and MER[Surface(i * pas, j * pas)] then v = -1
		else
			local a, b = floor((n - h) / pas * raide + 128.5), floor((e - h) / pas * raide + 128.5)
			v = floor(max(0, min(9000, h))) * 65536 + max(0, min(255, a)) * 256 + max(0, min(255, b))
		end
		t[cle], nb = v, nb + 1
		return v
	end
	S.t = t
	function S.taille() return nb end
	return S
end
-- couleur d'une hauteur : première nuance de sa famille (hauteur par rapport à l'avion), ou famille selon l'altitude
local function famille(mode, alt)
	local s, t = C.seuils, {}
	if mode == 1 then
		local a, b, c, d = alt + s[1], alt + s[2], alt + s[3], alt + s[4]
		return function(h) return h >= a and 4 or h >= b and 16 or h >= c and 28 or h >= d and 40 or 52 end, 12
	end
	-- table toute prête, une case tous les 20 m : palier et avancée vers le suivant
	local p = C.paliers
	for k = 0, 451 do
		local h, i = k * 20, 1
		while p[i + 1] and h >= p[i + 1] do i = i + 1 end
		t[k] = i - 1 + (p[i + 1] and (h - p[i]) / (p[i + 1] - p[i]) or 0)
	end
	return function(h, trame) return 4 + 5 * min(11, floor(t[floor(h / 20)] + trame)) end, 5
end

-- ---------------------------------------------------------------- à plat
local A, faite = nil, nil -- image en cours, image montrée
local memoire = {plat = {}, ordre = {}}
-- sol d'une portée : gardé pour les dernières portées vues, un zoom déjà fait ne relit rien. grossier : cases quatre fois plus larges, pour une première image tout de suite
local function sol_plat(portee, pas)
	local M, o = memoire.plat[portee], memoire.ordre
	if not M or M.fin.taille() > 260000 then M = {fin = sol(pas), gros = sol(pas * 4)} memoire.plat[portee] = M end
	for i, p in ipairs(o) do if p == portee then table.remove(o, i) break end end
	o[#o + 1] = portee
	if #o > C.portees_gardees then memoire.plat[table.remove(o, 1)] = nil end
	return M
end
local function image(x, alt, z, cap, portee, mode, grossier)
	local g = CARTE.rayon / (portee * 1852)         -- mètres de dalle par mètre de sol
	local M = sol_plat(portee, C.pas / g * (portee >= C.loin and 1 or 0.75))
	grossier = grossier or not M.complet
	local large = memoire.plat[portee * 2] -- zoom avant : le sol déjà lu à la portée au-dessus sert de première image, sans rien relire
	local gros = large and large.complet and large.fin or M.gros
	local c, s = cos(cap), sin(cap)
	local f, nb = famille(mode, alt)
	return {x = x, alt = alt, z = z, cap = cap, c = c, s = s, portee = portee, mode = mode, g = g, j = 0, k = 0, M = M, grossier = grossier, sol = grossier and gros or M.fin, f = f, nb = nb, cout = 0, rangees = {}, petites = {},
		ln = (c + s) * 0.7071 / 128, le = (s - c) * 0.7071 / 128} -- lumière du haut à gauche de l'écran
end
local function commencer_plat(...) A = image(...) end
local function rangee_plate(I)
	local j, p, S = I.j + 1, I.sol.pas, I.sol
	local t, lire, f, nb, ln, le = S.t, S.lire, I.f, I.nb, I.ln, I.le
	local X, Y = 0.5 * C.pas - C.gauche, C.haut - (j - 0.5) * C.pas
	local n, e = (I.x + (Y * I.c - X * I.s) / I.g) / p, (I.z + (Y * I.s + X * I.c) / I.g) / p
	local dn, de = -C.pas * I.s / I.g / p, C.pas * I.c / I.g / p
	local r, tr, milieu = I.r or {}, TRAME[j % 4 + 1], nb * 0.5
	n, e = n + dn * I.k, e + de * I.k
	for k = I.k + 1, C.colonnes do
		local a, b = floor(n), floor(e)
		local v = t[a * LIGNE + b]
		if not v then -- sol jamais lu : le jeu peut devoir le charger, on s'arrête au milieu de la rangée si le temps est écoulé
			if heure() >= fin and I.pose then I.r, I.k, I.pose = r, k - 1, false return false end
			v, I.pose = lire(a, b), true
		end
		if v < 0 then r[k] = lettre[2]
		else
			local reste = v % 65536
			local ge = reste % 256
			local gn = (reste - ge) / 256
			local h, d = (v - reste) / 65536, tr[k % 4 + 1]
			local q = floor(milieu - ((gn - 128) * ln + (ge - 128) * le) * milieu + d)
			r[k] = lettre[f(h, d) + (q < 0 and 0 or q >= nb and nb - 1 or q)]
		end
		n, e = n + dn, e + de
	end
	I.j, I.k, I.r = j, 0, nil
	I.rangees[j] = concat(r)
	if j % 2 == 1 and #I.petites < C.rose then
		local q = {}
		for k = 1, C.colonnes, 2 do q[#q + 1] = r[k] end
		I.petites[#I.petites + 1] = concat(q)
	end
	return true
end
local ecrit = {}
local function ecrire(nom, l) for j, s in ipairs(l) do local n = nom..j if ecrit[n] ~= s then ecrit[n] = s H[n]:set(s) end end end
-- temps calme : la première image des portées au-dessus se prépare d'avance ; le zoom arrière est alors immédiat
local B = nil
local function avancer_suite(x, alt, z, cap, portee, mode)
	if B and (B.portee <= portee or B.portee > portee * 4) then B = nil end
	if not B then
		local p = portee * 2
		while p <= C.portee_max and memoire.plat[p] and memoire.plat[p].pret and abs(memoire.plat[p].pret.x - x) + abs(memoire.plat[p].pret.z - z) < p * 300 do p = p * 2 end -- à refaire quand l'avion s'est éloigné
		if p > C.portee_max or p > portee * 4 then return end
		B = image(x, alt, z, cap, p, mode, true) B.sol = B.M.gros
	end
	fin = min(fin, heure() + C.budget)
	repeat until not rangee_plate(B) or B.j >= C.rangees or heure() >= fin
	if B.j >= C.rangees then B.M.pret, B = {x = B.x, z = B.z}, nil end
end
local function plat(x, alt, z, cap)
	local portee, mode = lu("NAV_PORTEE"), lu("NAV_FOND") - 2
	if portee <= 0 then return end
	if faite and (faite.portee ~= portee or faite.mode ~= mode) then faite = nil H.RCP_M:set(0) end
	if A and (A.portee ~= portee or A.mode ~= mode) then A = nil end
	if faite then -- l'image suit l'avion
		local n, e = faite.x - x, faite.z - z
		local c, s = cos(cap), sin(cap)
		local dx, dy, r = (e * c - n * s) * faite.g, (n * c + e * s) * faite.g, (cap - faite.cap + math.pi) % (2 * math.pi) - math.pi
		H.RCP_DX:set(dx) H.RCP_DY:set(dy) H.RCP_R:set(r)
		if not A and (faite.grossier or abs(r) > 0.012 or abs(dx) + abs(dy) > 0.003 or mode == 1 and abs(alt - faite.alt) > 20) then
			commencer_plat(x, alt, z, cap, portee, mode, false)
			if faite.grossier then A.grossier, A.sol = false, A.M.fin end -- l'image fine se prépare derrière la première
		elseif A and not A.grossier and (abs(r) > (faite.grossier and 0.12 or 0.25) or abs(dx) + abs(dy) > 0.02) then commencer_plat(x, alt, z, cap, portee, mode, true) end -- virage pendant ce temps : l'image grossière est refaite d'abord, rien n'est perdu
	elseif not A then commencer_plat(x, alt, z, cap, portee, mode, true) end
	if not A then return avancer_suite(x, alt, z, cap, portee, mode) end
	local debut, nb = heure(), 0
	repeat nb = nb + 1 until not rangee_plate(A) or A.j >= C.rangees or heure() >= fin or nb >= 40
	A.cout = A.cout + heure() - debut
	if A.j < C.rangees then return end
	ecrire("RCP_", A.rangees) ecrire("RCR_", A.petites)
	if not A.grossier then A.M.complet = true end
	if not faite or faite.grossier ~= A.grossier then noter(string.format("carte du relief, %d NM, image %s : %.0f ms de calcul, %d cases de sol", portee, A.grossier and "rapide" or "fine", A.cout * 1000, A.sol.taille())) end
	faite, A = A, nil
	local n, e = faite.x - x, faite.z - z
	local c, s = cos(cap), sin(cap)
	H.RCP_DX:set((e * c - n * s) * faite.g) H.RCP_DY:set((n * c + e * s) * faite.g) H.RCP_R:set((cap - faite.cap + math.pi) % (2 * math.pi) - math.pi)
	H.RCP_M:set(faite.mode)
end

-- ---------------------------------------------------------------- en perspective, fond de l'horizon artificiel : chaque colonne regarde dans sa direction, avance vers l'horizon et ne dessine que ce qui dépasse du relief déjà vu
local V, attente, vues, faite_vue = nil, 0, 0, nil
local atan, brume = math.atan, 800
memoire.vue = {}
local function commencer_vue(x, alt, z, cap)
	local haut = max(3, alt - (Terrain.GetHeight(x, z) or 0))
	local c, s = cos(cap), sin(cap)
	local f, nb = famille(2, alt)
	V = {brume = lettre[f(brume, 0) + floor(nb * 0.5)], somme = 0, c = c, s = s, x = x, z = z, y = alt, cap = cap, f = f, nb = nb, col = 0, r = {}, d = {}, cout = 0, ln = (c + s) * 0.7071 / 128, le = (s - c) * 0.7071 / 128}
	for j = 1, C.vue_r do V.r[j] = {} end
	-- distances essayées, et finesse du sol à chacune
	local d = max(60, haut / math.tan((C.vue_r - C.horizon) / C.focale) * 0.85)
	while d < C.vue_loin do
		local m = 15 * 2 ^ max(0, floor(math.log(d / C.focale / 15) / math.log(2) + 0.7))
		local S = memoire.vue[m]
		if not S or S.taille() > 90000 then S = sol(m, 3.4) memoire.vue[m] = S end
		V.d[#V.d + 1] = {d, S}
		d = d * 1.045
	end
end
local function colonne(I)
	I.col = I.col + 1
	local col, r, f, nb, ln, le, y, F = I.col, I.r, I.f, I.nb, I.ln, I.le, I.y, C.focale
	local a = (col - C.vue_c / 2 - 0.5) / F -- direction de la colonne : un angle, comme les graduations de cap et de tangage
	local ca, sa = cos(a), sin(a)
	local un, ue = I.c * ca - I.s * sa, I.s * ca + I.c * sa
	local bas, x, z, hz, milieu = C.vue_r, I.x, I.z, C.horizon, nb * 0.5 -- bas : première rangée libre, en partant du bas
	local avant, fin_h = 0, 0
	for _, q in ipairs(I.d) do
		local d, S = q[1], q[2]
		local p = S.pas
		local a, b = floor((x + un * d) / p), floor((z + ue * d) / p)
		local v = S.t[a * LIGNE + b] or S.lire(a, b)
		local reste = v < 0 and 0 or v % 65536
		local h = v < 0 and 0 or (v - reste) / 65536
		local t = (y - h) / d
		if t > 0.15 or t < -0.15 then t = atan(t) end
		local j = floor(hz + t * F) + 1
		if j <= bas then
			if j < 1 then j = 1 end
			if v < 0 then local l = lettre[2] for k = j, bas do r[k][col] = l end
			else
				local ge = reste % 256
				local gn = (reste - ge) / 256
				local clair = milieu - ((gn - 128) * ln + (ge - 128) * le) * milieu
				for k = j, bas do
					local tr = 0.35 + 0.3 * TRAME[k % 4 + 1][col % 4 + 1] -- trame légère : ces points sont gros, elle ferait un quadrillage
					local n = floor(clair + tr)
					r[k][col] = lettre[f(h, tr) + (n < 0 and 0 or n >= nb and nb - 1 or n)]
				end
				if avant > 2 then r[j][col] = lettre[f(h, 0) + max(0, floor(clair * 0.45))] end -- crête qui sort de derrière une autre : un trait sombre la détache
			end
			fin_h = h
			bas, avant = j - 1, 0
			if bas < 1 then break end
		else avant = avant + 1 end
	end
	I.somme = I.somme + fin_h
	for k = 1, bas do r[k][col] = k > hz and I.brume or lettre[0] end -- au-delà de la dernière distance : une bande unie jusqu'à l'horizon
end
local function perspective(dt, x, alt, z, cap)
	attente = attente - dt
	if faite_vue then H.RCV_DX:set((faite_vue - cap + math.pi) % (2 * math.pi) - math.pi) end -- entre deux images, le relief glisse avec le cap ; tangage et gîte : au dessin
	if not V then if attente > 0 and faite_vue then return end commencer_vue(x, alt, z, cap) end
	local debut, nb = heure(), 0
	repeat colonne(V) nb = nb + 1 until V.col >= C.vue_c or heure() >= fin or nb >= 40
	V.cout = V.cout + heure() - debut
	if V.col < C.vue_c then return end
	local l = {}
	for j = 1, C.vue_r do l[j] = concat(V.r[j]) end
	ecrire("RCV_", l)
	faite_vue, brume = V.cap, V.somme / C.vue_c -- hauteur moyenne du lointain : teinte de la bande à l'image suivante
	H.RCV_DX:set((faite_vue - cap + math.pi) % (2 * math.pi) - math.pi)
	H.RCV_M:set(2)
	vues = vues + 1
	if vues == 1 or vues == 20 then noter(string.format("relief en perspective, image %d : %.0f ms de calcul, %d distances", vues, V.cout * 1000, #V.d)) end
	V, attente = nil, C.repos_vue
end

local rien = string.rep(lettre[0], C.colonnes) -- un texte vide au départ ferait planter le jeu
for j = 1, C.rangees do H["RCP_"..j]:set(rien) end
for j = 1, C.rose do H["RCR_"..j]:set(rien) end
if C.vue_3d then for j = 1, C.vue_r do H["RCV_"..j]:set(rien) end end
for _, n in ipairs({"RCP_M", "RCV_M", "RCV_DX", "RCP_DX", "RCP_DY", "RCP_R"}) do H[n]:set(0) end
local avion, erreur = get_base_data and get_base_data(), nil
return function(dt, a_plat, vue)
	if not Terrain or not avion then return end
	vue = vue and C.vue_3d
	if not a_plat and (faite or A) then faite, A = nil, nil H.RCP_M:set(0) end
	if not vue and (faite_vue or V) then V, faite_vue = nil, nil H.RCV_M:set(0) end
	if not a_plat and not vue then return end
	local x, alt, z = avion.getSelfCoordinates()
	local cap = -(avion.getHeading() or 0) % (2 * math.pi)
	if not x or not alt or not z or x ~= x or alt ~= alt or z ~= z or cap ~= cap or abs(x) + abs(z) > 1e7 then return end -- position pas encore connue : ne rien demander à la carte du jeu
	fin = heure() + ((a_plat and (not faite or faite.grossier) or vue and lu("RCV_M") == 0) and C.budget_vif or C.budget)
	local bon, e = pcall(function() if a_plat then plat(x, alt, z, cap) end if vue then perspective(dt, x, alt, z, cap) end end)
	if not bon and erreur ~= e then erreur = e noter("carte du relief : "..tostring(e)) A, V = nil, nil end
end
