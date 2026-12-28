-- Système BOULE : tourne la boule optronique du modèle (sous l'avion) vers ce que visent les postes arrière.
-- Systems/mission.lua donne le point du monde regardé et sa vitesse (TUR_TENU, TUR_B*), ou une direction quand elle regarde le ciel (TUR_CAP, TUR_SITE_FIN).
-- La visée est recalculée ici à chaque pas, depuis la vraie place de l'avion : le mouvement de l'avion ne fait donc pas trembler l'image.
-- Quand le point change (piste corrigée par un capteur, main, nouvelle cible), l'image y glisse au lieu de sauter. MB_VUE_* : direction réellement montrée, pour les repères (operateurs.lua).
-- Oriente aussi le miroir qui fait l'image des postes (camera_boule.lua, MB_*) et allume les miroirs du jeu (commande 1625, sans état lisible : suivi ici) :
-- au poste si sa page EO TURRET est affichée, ou la caméra à côté du radar du sol, la tourelle en marche, et si la vraie caméra (Systems/camera_toile.lua) ne suffit pas ; devant si la caméra de la VTH de sa place est demandée (S_CAMERA, S_CAMERA_D) et que la sienne (infrarouge, fixe) ne suffit pas. Propre à chaque joueur, jamais partagé.
local dt = 0.01
make_default_activity(dt)
dofile(LockOn_Options.script_path.."camera_boule.lua")
dofile(LockOn_Options.script_path.."camera_avant.lua")
local rad, deg, sin, cos = math.rad, math.deg, math.sin, math.cos
local LISSAGE = {main = 0.12, piste = 0.7, zoom = 0.12, glisse = 0.18} -- secondes ; glisse : écart de plus d'un quart de l'image
local ALLURE = 60 -- degrés par seconde au plus
local capteurs = get_base_data()
local P = setmetatable({}, {__index = function(t, k) local p = get_param_handle(k) rawset(t, k, p) return p end})
local function lire(k) return tonumber(P[k]:get()) or 0 end
local function ecart(a) return (a + 180) % 360 - 180 end
local cap, site, champ, ecap, esite, point = nil, 0, 40, 0, 0, nil -- montré ; reste de glissade ; point visé
local function vers(p, x, y, z) local a, b = p.x - x, p.z - z return deg(math.atan2(b, a)), deg(math.atan2(p.y - y, math.max(1, math.sqrt(a * a + b * b)))) end

local allumee, assis, attente = {}, nil, 0 -- le jeu garde un état allumé ou éteint par place, et l'image se fige quand c'est éteint
-- Image montrée (MB_CAM_IMAGE, numéro dans CAMERA_BOULE.images) : la vraie caméra, pour toutes les voies et pour la petite image (MB_PETIT).
-- Le miroir filme de bien plus loin en arrière : il ne sert que si elle est en panne ou absente. Pendant qu'elle démarre, 4 secondes au plus : pas d'image (0).
local PATIENCE = 4
local montree, miroir_t, vie, vie_t, avant_t, attend, attend_avant = false, 0, nil, 0, 0, 0, 0
local function choisir_image(page) -- page : l'image est affichée à la place du joueur. Rend vrai s'il faut le miroir
	local v, n, petite, etat = math.max(1, lire("TUR_VOIE")), lire("MB_CAM_NATIVE"), lire("TUR_PETIT"), lire("MB_CAM_ETAT")
	if lire("MB_CAM_VIE") ~= vie then vie, vie_t = lire("MB_CAM_VIE"), 0 else vie_t = vie_t + dt end
	if vie_t > 0.5 or not page then n = 0 end -- système de la caméra arrêté : on ne compte plus sur elle
	montree = n > 0
	attend = page and not montree and attend + dt or 0
	local demarre = page and not montree and CAMERA_BOULE.native and vie_t <= 0.5 and attend < PATIENCE and (etat == 0 or etat > 3.5)
	miroir_t = page and not montree and not demarre and 1 or miroir_t - dt
	local repli = v < 3 and v or lire("TUR_LUM") > 0 and 2 or 1 -- infrarouge demandé mais absent sur ce PC : image amplifiée si la lumière l'est, sinon couleurs
	P.MB_CAM_IMAGE:set(montree and CAMERA_BOULE.native_de[n] or demarre and 0 or repli)
	P.MB_PETIT:set(petite < 1 and 0 or montree and (n < 3 and CAMERA_BOULE.native_de[petite] or -1) or demarre and 0 or petite) -- -1 : une seule caméra, donc rien à côté de l'infrarouge
	return page and miroir_t > 0
end
local function choisir_avant(demandee) -- VTH : pareil, MB_AVANT_IMAGE (0 miroir, 1 vraie caméra, 2 elle démarre). À appeler après choisir_image, qui surveille le système de la caméra
	local prete = demandee and vie_t <= 0.5 and lire("MB_AVANT_PRETE") > 0.5
	attend_avant = demandee and not prete and attend_avant + dt or 0
	local demarre = demandee and not prete and CAMERA_AVANT.native and vie_t <= 0.5 and attend_avant < PATIENCE and lire("MB_AVANT_ESPOIR") > 0.5
	avant_t = demandee and not prete and not demarre and 1 or avant_t - dt
	P.MB_AVANT_IMAGE:set(prete and 1 or demarre and 2 or 0)
	return demandee and avant_t > 0
end
local function allumer(place)
	if allumee[place] == nil then allumee[place] = (LockOn_Options.cockpit and LockOn_Options.cockpit.mirrors) and true or false end -- option « rétroviseurs » de DCS
	local image = place >= 2 and (lire("PAGE_OP"..(place - 1)) == 4 or lire("EOP"..(place - 1).."_CAM") > 0.5) and lire("TUR_MODE") > 1.5
	local voulue = choisir_image(image)
	voulue = choisir_avant((place == 0 or place == 1) and lire(place == 1 and "S_CAMERA_D" or "S_CAMERA") > 0.5) or voulue
	if place ~= assis then assis, attente = place, 0.3 end
	if attente > 0 then attente = attente - dt image = false -- le temps que le changement de place soit fini
	elseif voulue ~= allumee[place] then dispatch_action(nil, 1625) allumee[place] = voulue end
	P.MB_IMAGE:set(image and 1 or 0)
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
local soleil, soleil_t = nil, 0 -- azimut (quadrillage du jeu) et site, en radians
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
	-- bras de la caméra : azimut positif à gauche, site positif vers le bas, longueur selon le champ
	champ = champ * (vise / champ) ^ (dt / LISSAGE.zoom) -- zoom progressif
	P.MB_CHAMP:set(champ)
	local long = CAMERA_BOULE.longueur(champ)
	P.MB_LONG:set(long)
	d, h = d - CAMERA_BOULE.oeil.gauche / (long * CAMERA_BOULE.bras), h + CAMERA_BOULE.oeil.haut / (long * CAMERA_BOULE.bras) -- l'œil n'est pas au départ du bras
	az, el = deg(math.atan2(d, a)), deg(math.atan2(h, math.sqrt(a * a + d * d)))
	P.MB_AZ:set(-az / 180) P.MB_SITE:set(-el / 90)
	-- roulis : inclinaison de l'horizon dans l'image (négatif : il monte vers la droite). Le jeu ignore le roulis du miroir, essayé le 25/12/2026 :
	-- l'horizon penche donc en virage quand on regarde vers l'avant ; les repères sont inclinés d'autant (operateurs.lua)
	local ha, hd, hh = en_avion(-sin(e) * cos(g), -sin(e) * sin(g), cos(e), q, r)
	local A, E = rad(az), rad(el)
	P.MB_ROULIS:set(math.atan2(hd * cos(A) - ha * sin(A), hh * cos(E) - sin(E) * (ha * cos(A) + hd * sin(A))) / math.pi)
	-- la vraie caméra, elle, sait pencher : roulis en degrés, positif vers la droite. MB_ROULIS_VU : ce qui reste d'inclinaison dans l'image montrée
	local droite = CAMERA_BOULE.stabilisee
	P.MB_CAM_ROULIS:set(droite and 180 * CAMERA_BOULE.sens_roulis * lire("MB_ROULIS") or 0)
	P.MB_ROULIS_VU:set(montree and droite and 0 or lire("MB_ROULIS"))
	cacher_soleil(g, e)
	allumer(get_player_crew_index())
end
function post_initialize() end
need_to_be_closed = false
