-- Système BOULE : tourne la boule optronique du modèle (sous l'avion) vers ce que visent les postes arrière.
-- La direction vient de Systems/mission.lua, comptée depuis l'horizon et le nord de la grille (TUR_CAP, TUR_SITE_FIN) ; ici elle est lissée,
-- puis ramenée dans les axes de l'avion à chaque pas : la boule reste pointée sur sa cible quand l'avion bouge.
-- Oriente aussi le miroir qui fait l'image des postes (camera_boule.lua, MB_*) et allume les miroirs du jeu (commande 1625, sans état lisible : suivi ici) :
-- au poste si sa page EO TURRET est affichée, ou la caméra à côté du radar du sol, et la tourelle en marche ; devant si la caméra de la VTH est demandée (S_CAMERA). Propre à chaque joueur, jamais partagé.
local dt = 0.02
make_default_activity(dt)
dofile(LockOn_Options.script_path.."camera_boule.lua")
local rad, deg, sin, cos = math.rad, math.deg, math.sin, math.cos
local LISSAGE = 0.15 -- secondes
local AVANCE = 0.1 -- secondes : la direction voulue n'arrive que cinq fois par seconde, elle a donc 0,1 s de retard en moyenne
local capteurs = get_base_data()
local P = setmetatable({}, {__index = function(t, k) local p = get_param_handle(k) rawset(t, k, p) return p end})
local function lire(k) return tonumber(P[k]:get()) or 0 end
local function ecart(a) return (a + 180) % 360 - 180 end
local cap, site, champ, vcap, vsite = nil, 0, 40, 0, 0

local allumee, assis, attente = {}, nil, 0 -- le jeu garde un état allumé ou éteint par place, et l'image se fige quand c'est éteint
local function allumer(place)
	if allumee[place] == nil then allumee[place] = (LockOn_Options.cockpit and LockOn_Options.cockpit.mirrors) and true or false end -- option « rétroviseurs » de DCS
	local image = place >= 2 and (lire("PAGE_OP"..(place - 1)) == 4 or lire("EOP"..(place - 1).."_CAM") > 0.5) and lire("TUR_MODE") > 1.5
	local voulue = image or place < 2 and lire("S_CAMERA") > 0.5
	if place ~= assis then assis, attente = place, 0.3 end
	if attente > 0 then attente = attente - dt image = false -- le temps que le changement de place soit fini
	elseif voulue ~= allumee[place] then dispatch_action(nil, 1625) allumee[place] = voulue end
	P.MB_IMAGE:set(image and 1 or 0)
end
local function en_avion(a, d, h, q, r) -- avant, droite, haut : de l'horizon vers les axes de l'avion ; tangage (+ à cabrer), roulis (+ à droite)
	a, h = a * cos(q) + h * sin(q), h * cos(q) - a * sin(q)
	return a, d * cos(r) - h * sin(r), h * cos(r) + d * sin(r)
end

function update()
	local c, s = lire("TUR_CAP"), lire("TUR_SITE_FIN")
	if lire("TUR_MODE") < 1.5 then c, s = 360 - deg(capteurs.getHeading()), 0 end -- arrêtée : droit devant
	if not cap then cap, site = c, s end
	local k = dt / LISSAGE
	if lire("TUR_MODE") > 1.5 and lire("ORD_TUR_AZ") == 0 and lire("ORD_TUR_SITE") == 0 then -- suivi ou point gardé : sans retard sur une cible qui défile
		local e, f = ecart(c - cap), s - site
		vcap, vsite = vcap + 25 * e * dt, vsite + 25 * f * dt
		cap, site = cap + (vcap + 10 * e) * dt, site + (vsite + 10 * f) * dt
	else vcap, vsite, cap, site = 0, 0, cap + ecart(c - cap) * k, site + (s - site) * k end
	local g, e = rad(cap + vcap * AVANCE) + capteurs.getHeading(), rad(site + vsite * AVANCE)
	local q, r = capteurs.getPitch(), capteurs.getRoll()
	local a, d, h = en_avion(cos(e) * cos(g), cos(e) * sin(g), sin(e), q, r)
	local az, el = deg(math.atan2(d, a)), deg(math.asin(math.max(-1, math.min(1, h))))
	-- pièces EO_AZIMUT (positif à gauche) et EO_BOULE (0 à 1 : jusqu'à 90 degrés vers le bas ; 0 à -1 : 20 degrés vers le haut)
	set_aircraft_draw_argument_value(1702, -az / 180)
	set_aircraft_draw_argument_value(1703, math.max(-1, el < 0 and -el / 90 or -el / 20))
	-- bras de la caméra : azimut positif à gauche, site positif vers le bas, longueur selon le champ
	champ = champ * (math.max(0.5, lire("TUR_CHAMP")) / champ) ^ k -- zoom progressif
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
