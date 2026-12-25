-- Système BOULE : tourne la boule optronique du modèle (sous l'avion) vers ce que visent les postes arrière.
-- La direction vient de Systems/mission.lua, comptée depuis l'horizon et le nord de la grille (TUR_CAP, TUR_SITE_FIN) ; ici elle est lissée,
-- puis ramenée dans les axes de l'avion à chaque pas : la boule reste pointée sur sa cible quand l'avion bouge.
local dt = 0.02
make_default_activity(dt)
local rad, deg, sin, cos = math.rad, math.deg, math.sin, math.cos
local LISSAGE = 0.15 -- secondes
local capteurs = get_base_data()
local P = setmetatable({}, {__index = function(t, k) local p = get_param_handle(k) rawset(t, k, p) return p end})
local function lire(k) return tonumber(P[k]:get()) or 0 end
local function ecart(a) return (a + 180) % 360 - 180 end
local cap, site = nil, 0

function update()
	local c, s = lire("TUR_CAP"), lire("TUR_SITE_FIN")
	if lire("TUR_MODE") < 1.5 then c, s = 360 - deg(capteurs.getHeading()), 0 end -- arrêtée : droit devant
	if not cap then cap, site = c, s end
	local k = dt / LISSAGE
	cap, site = cap + ecart(c - cap) * k, site + (s - site) * k
	-- avant, droite, haut ; puis tangage (+ à cabrer) et roulis (+ à droite)
	local g, e = rad(cap) + capteurs.getHeading(), rad(site)
	local a, d, h = cos(e) * cos(g), cos(e) * sin(g), sin(e)
	local q, r = capteurs.getPitch(), capteurs.getRoll()
	a, h = a * cos(q) + h * sin(q), h * cos(q) - a * sin(q)
	d, h = d * cos(r) - h * sin(r), h * cos(r) + d * sin(r)
	local az, el = deg(math.atan2(d, a)), deg(math.asin(math.max(-1, math.min(1, h))))
	-- pièces EO_AZIMUT (positif à gauche) et EO_BOULE (0 à 1 : jusqu'à 90 degrés vers le bas ; 0 à -1 : 20 degrés vers le haut)
	set_aircraft_draw_argument_value(1702, -az / 180)
	set_aircraft_draw_argument_value(1703, math.max(-1, el < 0 and -el / 90 or -el / 20))
end
function post_initialize() end
need_to_be_closed = false
