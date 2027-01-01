-- Système BOULE : tourne la boule optronique du modèle (sous l'avion) vers ce que visent les postes arrière.
-- Systems/mission.lua donne le point du monde regardé et sa vitesse (TUR_TENU, TUR_B*), ou une direction quand elle regarde le ciel (TUR_CAP, TUR_SITE_FIN).
-- La visée est recalculée ici à chaque pas, depuis la vraie place de l'avion : le mouvement de l'avion ne fait donc pas trembler l'image.
-- Quand le point change (piste corrigée par un capteur, main, nouvelle cible), l'image y glisse au lieu de sauter. MB_VUE_* : direction réellement montrée, pour les repères (operateurs.lua).
-- Donne aussi la visée de la vraie caméra (MB_CAM_*, Systems/camera_toile.lua) et l'image à montrer, propre à chaque joueur, jamais partagée :
-- au poste si sa page EO TURRET est affichée, ou la caméra à côté du radar du sol, la tourelle en marche.
local dt = 0.01
make_default_activity(dt)
dofile(LockOn_Options.script_path.."camera_boule.lua")
local rad, deg, sin, cos = math.rad, math.deg, math.sin, math.cos
local LISSAGE = {main = 0.12, piste = 0.7, zoom = 0.12, glisse = 0.18} -- secondes ; glisse : écart de plus d'un quart de l'image
local ALLURE = 60 -- degrés par seconde au plus
local capteurs = get_base_data()
local P = setmetatable({}, {__index = function(t, k) local p = get_param_handle(k) rawset(t, k, p) return p end})
local function lire(k) return tonumber(P[k]:get()) or 0 end
local function ecart(a) return (a + 180) % 360 - 180 end
local cap, site, champ, ecap, esite, point = nil, 0, 40, 0, 0, nil -- montré ; reste de glissade ; point visé
local function vers(p, x, y, z) local a, b = p.x - x, p.z - z return deg(math.atan2(b, a)), deg(math.atan2(p.y - y, math.max(1, math.sqrt(a * a + b * b)))) end

-- Image montrée (MB_CAM_IMAGE, numéro dans CAMERA_BOULE.images) : 0 rien (la caméra démarre ou manque, MB_CAM_ETAT dit pourquoi).
-- MB_PETIT : petite image, l'autre infrarouge (2, 3) ; 1 : en couleurs, le milieu de la même image, grossi. MB_AVANT_IMAGE : 1 quand la VTH a la sienne.
local assis, attente, vie, vie_t = nil, 0, nil, 0
-- Nuit et lumière automatique (méthode du Tigre) : MB_CAM_NUIT, 0 le jour (soleil à 5 degrés ou plus), 1 en nuit noire (12 degrés sous l'horizon), d'après le vrai soleil de la mission ; à défaut, l'heure (MB_NUIT).
-- MB_CAM_LUM et MB_PETIT_LUM : lumière de chaque image, réglage du joueur (TUR_LUM, partagé, 0 = AUTO) plus celui de la nuit. L'image elle-même ne peut pas être mesurée par le mod.
local soleil, soleil_t = nil, 0 -- azimut (quadrillage du jeu) et site, en radians
local function borner(v, a, b) return math.max(a, math.min(b, v)) end
local function lumiere(image, nuit) return image > 0 and borner(math.floor((lire("TUR_LUM") + CAMERA_BOULE.images[image].nuit * nuit) * 2 + 0.5) / 2, -3, 3) or 0 end
local function choisir()
	local place, n = get_player_crew_index(), lire("MB_CAM_NATIVE")
	if lire("MB_CAM_VIE") ~= vie then vie, vie_t = lire("MB_CAM_VIE"), 0 else vie_t = vie_t + dt end
	local vivante = vie_t <= 0.5 -- système de la caméra arrêté : on ne compte plus sur elle
	local page = place >= 2 and (lire("PAGE_OP"..(place - 1)) == 4 or lire("EOP"..(place - 1).."_CAM") > 0.5) and lire("TUR_MODE") > 1.5
	if place ~= assis then assis, attente = place, 0.3 end
	attente = attente - dt -- le temps que le changement de place soit fini
	n = vivante and page and n or 0
	P.MB_CAM_IMAGE:set(n)
	local nuit, petite, m = soleil and borner((5 - deg(soleil.site)) / 17, 0, 1) or lire("MB_NUIT"), (n < 1 or lire("TUR_PIP") < 0.5) and 0 or n > 1 and 5 - n or 1, CAMERA_BOULE.images[n]
	P.MB_CAM_NUIT:set(nuit)
	P.MB_CAM_VOILE:set(m and 1 - (1 - m.voile) ^ (nuit * (1 - (m.rappel or 0) * borner(lire("TUR_LUM") / 3, 0, 1))) or 0)
	P.MB_PETIT:set(petite) P.MB_CAM_LUM:set(lumiere(n, nuit)) P.MB_PETIT_LUM:set(lumiere(petite, nuit))
	P.MB_IMAGE:set(page and attente <= 0 and 1 or 0)
	P.MB_AVANT_IMAGE:set(vivante and (place == 0 or place == 1) and lire(place == 1 and "S_CAMERA_D" or "S_CAMERA") > 0.5 and lire("MB_AVANT_PRETE") > 0.5 and 1 or 0)
	P.MB_VTH_AILLEURS:set(place > 0 and 1 or 0) P.MB_VTH_AILLEURS_D:set(place ~= 1 and 1 or 0) -- 1 : ce viseur n'est pas celui du joueur, on ne le dessine pas (Ecrans/briques.lua)
end
local function en_avion(a, d, h, q, r) -- avant, droite, haut : de l'horizon vers les axes de l'avion ; tangage (+ à cabrer), roulis (+ à droite)
	a, h = a * cos(q) + h * sin(q), h * cos(q) - a * sin(q)
	return a, d * cos(r) - h * sin(r), h * cos(r) + d * sin(r)
end

-- Soleil dans l'image : le jeu le rend si fort qu'il déborde de l'écran sur tout le poste. L'écran pose donc un disque blanc dessus, comme une caméra saturée
-- (Ecrans/operateur.lua) : MB_SOLEIL_X, MB_SOLEIL_Y en pixels depuis le centre de l'image, MB_SOLEIL = taille du disque (0 : hors de l'image).
dofile(LockOn_Options.script_path.."Ecrans/reglages_operateur.lua")
local bon_terrain, Terrain = pcall(require, "terrain")
local function calculer_soleil()
	local D = LockOn_Options.date
	if not D or not D.year then return end
	local bon, fuseau = pcall(function() return Terrain.GetTerrainConfig("SummerTimeDelta") end)
	local x, _, z = capteurs.getSelfCoordinates()
	local ici, nord = lo_to_geo_coords(x, z), lo_to_geo_coords(x + 10000, z)
	fuseau = bon_terrain and bon and tonumber(fuseau) or math.floor(ici.lon / 15 + 0.5)
	local a, m = D.year, D.month
	local j = 367 * a - math.floor(7 * (a + math.floor((m + 9) / 12)) / 4) + math.floor(275 * m / 9) + D.day - 730531.5 + get_absolute_model_time() / 86400 - fuseau / 24
	local g = rad((357.529 + 0.98560028 * j) % 360)
	local l, o = rad((280.459 + 0.98564736 * j + 1.915 * sin(g) + 0.020 * sin(2 * g)) % 360), rad(23.439)
	local ascension, dec = math.atan2(cos(o) * sin(l), cos(l)), math.asin(sin(o) * sin(l))
	local h, f = rad((280.46062 + 360.98564737 * j + ici.lon) % 360) - ascension, rad(ici.lat)
	local site = math.asin(sin(f) * sin(dec) + cos(f) * cos(dec) * cos(h))
	local az = math.atan2(-cos(dec) * sin(h), (sin(dec) - sin(site) * sin(f)) / cos(f))
	return {az = az - math.atan2((nord.lon - ici.lon) * cos(f), nord.lat - ici.lat), site = site}
end
local DISQUES = OP.soleil
local function cacher_soleil(g, v) -- g : azimut de la visée depuis le nord du quadrillage, v : son site
	soleil_t = soleil_t - dt
	if soleil_t <= 0 then local bon, s = pcall(calculer_soleil) soleil, soleil_t = bon and s or nil, 20 end
	local taille = 0
	if soleil and soleil.site > -0.03 then
		local a, s = soleil.az - g, soleil.site
		local devant = cos(s) * cos(a) * cos(v) + sin(s) * sin(v)
		if devant > 0.1 then
			local I, r = OP.image, math.pi * lire("MB_ROULIS_VU")
			local k = I.l / math.tan(rad(champ / 2))
			local x, y = cos(s) * sin(a) * k / devant, -(sin(s) * cos(v) - cos(s) * cos(a) * sin(v)) * k / devant
			x, y = x * cos(r) - y * sin(r), x * sin(r) + y * cos(r)
			taille = #DISQUES
			for n = #DISQUES, 1, -1 do if DISQUES[n] >= 0.07 * k then taille = n end end
			local bord = DISQUES[taille] * 1.35
			if math.abs(x) > I.l + bord or math.abs(y) > I.h + bord then taille = 0 else P.MB_SOLEIL_X:set(x) P.MB_SOLEIL_Y:set(y) end
		end
	end
	P.MB_SOLEIL:set(taille)
end

function update()
	local c, s = lire("TUR_CAP"), lire("TUR_SITE_FIN")
	if lire("TUR_MODE") < 1.5 then c, s = 360 - deg(capteurs.getHeading()), 0 end -- arrêtée : droit devant
	if not cap then cap, site = c, s end
	local vise = math.max(0.5, lire("TUR_CHAMP"))
	if lire("TUR_MODE") > 1.5 and lire("TUR_TENU") > 0.5 then
		local x, y, z = capteurs.getSelfCoordinates()
		local bx, by, bz = lire("TUR_BX"), lire("TUR_BY"), lire("TUR_BZ")
		if not point then point = {x = bx, y = by, z = bz} c, s = vers(point, x, y, z) ecap, esite = ecart(cap - c), site - s
		else
			point.x, point.z = point.x + lire("TUR_BVX") * dt, point.z + lire("TUR_BVZ") * dt
			c, s = vers(point, x, y, z)
			if bx ~= point.bx or by ~= point.by or bz ~= point.bz then -- nouvelle valeur : l'écart devient une glissade
				local a, b = c, s
				point.x, point.y, point.z = bx, by, bz
				c, s = vers(point, x, y, z)
				ecap, esite = ecart(ecap + a - c), esite + b - s
			end
		end
		point.bx, point.by, point.bz = bx, by, bz
		local loin = math.max(math.abs(ecap) * cos(rad(s)), math.abs(esite))
		local tau = loin > 0.25 * champ and LISSAGE.glisse or lire("TUR_PISTE") > 0 and LISSAGE.piste or LISSAGE.main
		local r = math.min(1, dt / tau, loin > 0 and ALLURE * dt / loin or 1)
		ecap, esite = ecap * (1 - r), esite * (1 - r)
		cap, site = c + ecap, s + esite
	else point = nil cap, site = cap + ecart(c - cap) * dt / LISSAGE.main, site + (s - site) * dt / LISSAGE.main end
	local g, e = rad(cap) + capteurs.getHeading(), rad(site)
	P.MB_VUE_AZ:set(ecart(deg(g))) P.MB_VUE_SITE:set(site)
	P.MB_CALE:set(point and math.max(math.abs(ecap) * cos(e), math.abs(esite)) < 0.3 * champ and 1 or 0)
	local q, r = capteurs.getPitch(), capteurs.getRoll()
	local a, d, h = en_avion(cos(e) * cos(g), cos(e) * sin(g), sin(e), q, r)
	local az, el = deg(math.atan2(d, a)), deg(math.asin(math.max(-1, math.min(1, h))))
	P.MB_CAM_AZ:set(-az) P.MB_CAM_SITE:set(el) -- pour la vraie caméra : degrés, positif à gauche et vers le haut
	-- pièces EO_AZIMUT (positif à gauche) et EO_BOULE (0 à 1 : jusqu'à 90 degrés vers le bas ; 0 à -1 : 20 degrés vers le haut)
	set_aircraft_draw_argument_value(1702, -az / 180)
	set_aircraft_draw_argument_value(1703, math.max(-1, el < 0 and -el / 90 or -el / 20))
	champ = champ * (vise / champ) ^ (dt / LISSAGE.zoom) -- zoom progressif
	P.MB_CHAMP:set(champ)
	-- roulis de la caméra, en degrés, positif vers la droite : garde l'horizon droit. MB_ROULIS_VU : inclinaison qui reste dans l'image, pour les repères (operateurs.lua)
	az = deg(math.atan2(d, a)) el = deg(math.atan2(h, math.sqrt(a * a + d * d)))
	local ha, hd, hh = en_avion(-sin(e) * cos(g), -sin(e) * sin(g), cos(e), q, r)
	local A, E = rad(az), rad(el)
	local roulis = math.atan2(hd * cos(A) - ha * sin(A), hh * cos(E) - sin(E) * (ha * cos(A) + hd * sin(A))) / math.pi
	P.MB_CAM_ROULIS:set(CAMERA_BOULE.stabilisee and 180 * CAMERA_BOULE.sens_roulis * roulis or 0)
	P.MB_ROULIS_VU:set(CAMERA_BOULE.stabilisee and 0 or roulis)
	cacher_soleil(g, e)
	choisir()
end
function post_initialize() end
need_to_be_closed = false
