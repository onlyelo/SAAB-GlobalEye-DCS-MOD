-- Tourelle optronique : angles, butées, champs, suivi d'une piste, distance et point visé au sol. Pas de vidéo.
-- Site compté depuis l'horizon (tourelle stabilisée), azimut depuis le nez, sans butée. Sans ordre, elle garde le dernier point du sol visé.
local rad, deg, sin, cos = math.rad, math.deg, math.sin, math.cos
local T = {az = 0, site = 0, rang = TOURELLE.rang_depart or 1, mode = 1, piste = 0, dist = 0}
local ordre_vu, sol, calcul, dernier = 0, nil, 0, nil -- dernier : place de la piste suivie
local function ecart(a) return (a + 180) % 360 - 180 end
local function borner(v, a, b) return math.max(a, math.min(b, v)) end
-- vers un point du monde : azimut, site, distance
local function viser(moi, x, z, alt)
	local dx, dz, dy = x - moi.x, z - moi.z, alt - moi.alt
	local plat = math.sqrt(dx * dx + dz * dz)
	return ecart(deg(math.atan2(dz, dx)) - moi.cap), deg(math.atan2(dy, math.max(plat, 1))), math.sqrt(plat * plat + dy * dy)
end
-- le rayon descend jusqu'au relief : pas de 500 m puis dichotomie
local function toucher(moi, hauteur)
	if T.site > -0.3 then return end
	local c, s, p = rad(moi.cap + T.az), sin(rad(T.site)), cos(rad(T.site))
	local function dessous(r) return moi.alt + r * s <= hauteur(moi.x + r * p * cos(c), moi.z + r * p * sin(c)) end
	local r, pas = 0, 500
	repeat r = r + pas until r > TOURELLE.portee_sol or dessous(r)
	if r > TOURELLE.portee_sol then return end
	local a, b = r - pas, r
	for _ = 1, 8 do local m = (a + b) / 2 if dessous(m) then b = m else a = m end end
	local x, z = moi.x + b * p * cos(c), moi.z + b * p * sin(c)
	return {x = x, z = z, alt = hauteur(x, z)}, b
end
T.viser = viser
function T.fixer(x, z, alt) T.piste, sol = 0, {x = x, z = z, alt = alt} T.point = sol end -- garder ce point du sol
function T.zoom(n) T.rang = borner(T.rang + (n > 0 and 1 or -1), 1, #TOURELLE.champs) end
function T.arreter() T.mode, T.az, T.site, T.dist, T.piste, T.point, sol = 1, 0, 0, 0, 0, nil, nil end
-- ordres : az, site (-1 à 1), piste (numéro voulu, 0 = lâcher) ; hauteur(x, z) = altitude du sol
function T.maj(dt, t, moi, o, pistes, hauteur)
	if T.mode == 1 then T.mode = 2 end
	if o.piste ~= ordre_vu then
		ordre_vu, T.piste = o.piste, pistes.par_numero(o.piste) and o.piste or 0
	end
	if math.abs(o.az) > 0.02 or math.abs(o.site) > 0.02 then T.piste, sol = 0, nil end -- la main reprend
	local cible = T.piste > 0 and pistes.par_numero(T.piste)
	if T.piste > 0 and not cible then T.piste, sol = 0, dernier end -- véhicule ou navire perdu : elle garde l'endroit
	T.mode = cible and 3 or 2
	T.champ = TOURELLE.champs[T.rang]
	local az, site, d
	if cible then
		local x, z, alt = pistes.prevoir(cible, t)
		az, site, d = viser(moi, x, z, alt)
		T.point, sol, dernier = {x = x, z = z}, nil, cible.cat ~= 1 and {x = x, z = z, alt = alt} or nil
	elseif sol then az, site, d = viser(moi, sol.x, sol.z, sol.alt) end
	if az then
		local vite = TOURELLE.vitesse * dt
		T.az = ecart(T.az + borner(ecart(az - T.az), -vite, vite))
		T.site = borner(T.site + borner(site - T.site, -vite, vite), TOURELLE.bas, TOURELLE.haut)
		T.cale = math.abs(ecart(az - T.az)) < 0.5 and math.abs(site - T.site) < 0.5
		T.dist = T.cale and d or 0
	else
		local v = math.min(TOURELLE.vitesse, T.champ * 0.8) * dt -- plus le champ est serré, plus elle bouge doucement
		T.az, T.site = ecart(T.az + borner(o.az, -1, 1) * v), borner(T.site + borner(o.site, -1, 1) * v, TOURELLE.bas, TOURELLE.haut)
		calcul = calcul - dt
		if calcul <= 0 then
			calcul = 0.4
			local p, r = toucher(moi, hauteur)
			T.point, T.dist = p, r or 0
			if p and o.az == 0 and o.site == 0 then sol = p end
		end
	end
	if not cible and not sol and T.dist == 0 then T.point = nil end
	if not cible and sol then T.mode = 4 end
end
return T
