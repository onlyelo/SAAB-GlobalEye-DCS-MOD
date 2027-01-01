-- Tourelle optronique : angles, butées, zoom continu, suivi d'une piste, distance et point visé au sol. Pas de vidéo.
-- Site compté depuis l'horizon (tourelle stabilisée), azimut depuis le nez, sans butée. Sans ordre, elle garde le dernier point du sol visé.
-- À la main, l'ordre déplace la visée par rapport à ce point du sol : l'image ne glisse pas pendant que l'avion avance.
-- T.vise : point du monde regardé (x, z, alt, vitesse vx, vz). Systems/boule.lua s'en sert pour viser à chaque image, sans saccade.
local rad, deg, sin, cos = math.rad, math.deg, math.sin, math.cos
local T = {az = 0, site = 0, champ = TOURELLE.champ_depart, mode = 1, piste = 0, dist = 0}
local ordre_vu, sol, calcul, dernier = 0, nil, 0, nil -- dernier : place de la piste suivie
local menee, cap_vu, libre = false, nil, false -- menée à la main au pas d'avant ; cap de l'avion alors ; déjà menée à la main une fois
local function ecart(a) return (a + 180) % 360 - 180 end
local function borner(v, a, b) return math.max(a, math.min(b, v)) end
-- vers un point du monde : azimut, site, distance
local function viser(moi, x, z, alt)
	local dx, dz, dy = x - moi.x, z - moi.z, alt - moi.alt
	local plat = math.sqrt(dx * dx + dz * dz)
	return ecart(deg(math.atan2(dz, dx)) - moi.cap), deg(math.atan2(dy, math.max(plat, 1))), math.sqrt(plat * plat + dy * dy)
end
-- le rayon descend jusqu'au relief : pas réglé sur la hauteur au-dessus du sol (méthode du Tigre), puis dichotomie. Un pas fixe de 500 m sautait les crêtes étroites
local function toucher(moi, hauteur)
	if T.site > -0.3 then return end
	local c, s, p = rad(moi.cap + T.az), sin(rad(T.site)), cos(rad(T.site))
	local function reste(r) return moi.alt + r * s - hauteur(moi.x + r * p * cos(c), moi.z + r * p * sin(c)) end
	local function dessous(r) return reste(r) <= 0 end
	local a, b, h = 0, 0, reste(0)
	for _ = 1, 600 do
		if h <= 0 then break end
		if b >= TOURELLE.portee_sol then return end
		a, b = b, math.min(TOURELLE.portee_sol, b + math.max(4 + b * 0.006, 0.6 * h / math.max(0.25, 0.25 - s)))
		h = reste(b)
	end
	if h > 0 or b == 0 then return end
	for _ = 1, 16 do local m = (a + b) / 2 if dessous(m) then b = m else a = m end end
	local x, z = moi.x + b * p * cos(c), moi.z + b * p * sin(c)
	return {x = x, z = z, alt = hauteur(x, z)}, b
end
-- entre deux calculs du relief : la même ligne de visée, à l'altitude du dernier point
local function a_plat(moi)
	if not sol or T.site > -0.3 or sol.alt >= moi.alt then return end
	local r = (sol.alt - moi.alt) / sin(rad(T.site))
	if r > TOURELLE.portee_sol then return end
	local c, p = rad(moi.cap + T.az), r * cos(rad(T.site))
	return {x = moi.x + p * cos(c), z = moi.z + p * sin(c), alt = sol.alt}, r
end
T.viser = viser
function T.fixer(x, z, alt) T.piste, sol, calcul, menee = 0, {x = x, z = z, alt = alt}, 0.4, false T.point = sol end -- garder ce point du sol
function T.regler(champ) T.champ = borner(champ, TOURELLE.champ_min, TOURELLE.champ_max) end
function T.zoom(n) T.regler(T.champ / TOURELLE.cran ^ n) end -- crans de molette
function T.arreter() T.mode, T.az, T.site, T.dist, T.piste, T.point, T.vise, sol, menee, libre = 1, 0, 0, 0, 0, nil, nil, nil, false, false end
-- ordres : az, site (-1 à 1), zoom (-1 à 1, touche tenue), piste (numéro voulu, 0 = lâcher) ; hauteur(x, z) = altitude du sol
function T.maj(dt, t, moi, o, pistes, hauteur)
	if T.mode == 1 then T.mode = 2 end
	if o.piste ~= ordre_vu then
		ordre_vu, T.piste = o.piste, pistes.par_numero(o.piste) and o.piste or 0
	end
	if o.zoom and o.zoom ~= 0 then T.regler(T.champ * math.exp(-TOURELLE.zoom * o.zoom * dt)) end
	local main = math.abs(o.az) > 0.001 or math.abs(o.site) > 0.001
	if main and T.piste > 0 then T.piste, sol = 0, dernier end -- la main reprend, de là où elle regardait
	local cible = T.piste > 0 and pistes.par_numero(T.piste)
	if T.piste > 0 and not cible then T.piste, sol = 0, dernier end -- véhicule ou navire perdu : elle garde l'endroit
	T.mode = cible and 3 or 2
	if libre and not cible and not sol and cap_vu then T.az = ecart(T.az - ecart(moi.cap - cap_vu)) end -- vers le ciel : la direction reste, même en virage
	cap_vu = moi.cap
	if main then
		libre = true
		if sol and T.cale then T.az, T.site = viser(moi, sol.x, sol.z, sol.alt) end
		local v = math.min(TOURELLE.vitesse, T.champ * TOURELLE.allure) * dt -- plus le champ est serré, plus elle bouge doucement
		T.az = ecart(T.az + borner(o.az, -1, 1) * v / math.max(0.2, cos(rad(T.site)))) -- près de la verticale, l'azimut compte moins dans l'image
		T.site = borner(T.site + borner(o.site, -1, 1) * v, TOURELLE.bas, TOURELLE.haut)
		local p, r = a_plat(moi)
		calcul = calcul - dt
		if calcul <= 0 or sol and not p then calcul = 0.4 p, r = toucher(moi, hauteur) end
		if p or sol then sol = p T.dist = r or 0 end
		T.point, T.cale, menee = sol, true, true
	else
		if menee then menee, calcul = false, 0 end
		if not cible and (not sol or calcul == 0) then -- lâchée : le vrai relief sous la croix, puis elle le garde
			calcul = calcul - dt
			if calcul <= 0 then
				calcul = 0.4
				local p, r = toucher(moi, hauteur)
				sol, T.dist, T.point = p, r or 0, p
			end
		end
		local az, site, d
		if cible then
			local x, z, alt = pistes.prevoir(cible, t)
			local u = cible.vue_exacte -- l'image la montre : sa vraie place, sans le bruit du radar
			if u then x, z, alt = u.x + u.vx * (t - u.t), u.z + u.vz * (t - u.t), u.alt end
			az, site, d = viser(moi, x, z, alt)
			T.vise = {x = x, z = z, alt = alt, vx = u and u.vx or cible.vx, vz = u and u.vz or cible.vz}
			T.point, sol, dernier = {x = x, z = z}, nil, cible.cat ~= 1 and {x = x, z = z, alt = alt} or nil
		elseif sol then az, site, d = viser(moi, sol.x, sol.z, sol.alt) end
		if az then
			local vite = TOURELLE.vitesse * dt
			T.az = ecart(T.az + borner(ecart(az - T.az), -vite, vite))
			T.site = borner(T.site + borner(site - T.site, -vite, vite), TOURELLE.bas, TOURELLE.haut)
			T.cale = math.abs(ecart(az - T.az)) < 0.5 and math.abs(site - T.site) < 0.5
			T.dist = T.cale and d or 0
		end
	end
	if not cible then T.vise = sol and {x = sol.x, z = sol.z, alt = sol.alt, vx = 0, vz = 0} or nil end
	if not cible and not sol then T.point, T.dist = nil, 0 end
	if not cible and sol then T.mode = 4 end
end
return T
