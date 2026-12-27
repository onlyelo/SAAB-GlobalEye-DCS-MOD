-- Système BOULE : tourne la boule optronique du modèle (sous l'avion) vers ce que visent les postes arrière.
-- Systems/mission.lua donne le point du monde regardé et sa vitesse (TUR_TENU, TUR_B*), ou une direction quand elle regarde le ciel (TUR_CAP, TUR_SITE_FIN).
-- La visée est recalculée ici à chaque pas, depuis la vraie place de l'avion : le mouvement de l'avion ne fait donc pas trembler l'image.
-- Quand le point change (piste corrigée par un capteur, main, nouvelle cible), l'image y glisse au lieu de sauter. MB_VUE_* : direction réellement montrée, pour les repères (operateurs.lua).
-- Oriente aussi le miroir qui fait l'image des postes (camera_boule.lua, MB_*) et allume les miroirs du jeu (commande 1625, sans état lisible : suivi ici) :
-- au poste si sa page EO TURRET est affichée, ou la caméra à côté du radar du sol, et la tourelle en marche ; devant si la caméra de la VTH de sa place est demandée (S_CAMERA, S_CAMERA_D). Propre à chaque joueur, jamais partagé.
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

local allumee, assis, attente = {}, nil, 0 -- le jeu garde un état allumé ou éteint par place, et l'image se fige quand c'est éteint
local function allumer(place)
	if allumee[place] == nil then allumee[place] = (LockOn_Options.cockpit and LockOn_Options.cockpit.mirrors) and true or false end -- option « rétroviseurs » de DCS
	local image = place >= 2 and (lire("PAGE_OP"..(place - 1)) == 4 or lire("EOP"..(place - 1).."_CAM") > 0.5) and lire("TUR_MODE") > 1.5
	local voulue = image or place < 2 and lire(place == 1 and "S_CAMERA_D" or "S_CAMERA") > 0.5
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
	allumer(get_player_crew_index())
end
function post_initialize() end
need_to_be_closed = false
