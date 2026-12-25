-- Radar du jeu (classe avSimpleRadar) : il ne sert qu'à trouver les avions et navires du monde, sur 360°.
-- Il publie RADAR_CONTACT_01_AZIMUTH, _ELEVATION, _RANGE, _TIME, _FRIENDLY… ; Systems/capteurs_source.lua les lit, Systems/mission.lua applique nos vrais radars.
dofile(LockOn_Options.script_path.."reglages_capteurs.lua")
local radar = GetSelf()
device_timer_dt = 0.05
make_default_activity(0.2)
range_scale, TDC_range_carret_size = RADAR_JEU.portee, 5000
render_debug_info = false
local az, site = math.rad(RADAR_JEU.azimut), math.rad(RADAR_JEU.site)
perfomance = { -- orthographe du jeu
	roll_compensation_limits = {-math.pi, math.pi},
	pitch_compensation_limits = {-math.rad(60), math.rad(60)},
	tracking_azimuth = {-az, az},
	tracking_elevation = {-site, site},
	scan_volume_azimuth = 2 * az,
	scan_volume_elevation = 2 * site,
	scan_beam = 2 * site, -- une seule ligne de balayage
	scan_speed = 2 * az / RADAR_JEU.tour,
	max_available_distance = RADAR_JEU.portee,
	dead_zone = 300,
	ground_clutter = {sea = {0, 0, 0}, land = {0, 0, 0}, artificial = {0, 0, 0}, rays_density = 0.01, max_distance = 1000}, -- pas d'échos du sol
}
local function h(nom) return get_param_handle(nom) end
local MISSION, MARCHE, INVITE, IFF_JEU = h("MISSION_ALIM"), h("CAPTEURS_MARCHE"), h("INVITE"), h("IFF_INTERROGATOR_STATUS")
local etat
function post_initialize()
	h("RADAR_PITCH_BANK_STABILIZATION"):set(1) h("RADAR_PITCH_STABILIZATION"):set(1) h("RADAR_BANK_STABILIZATION"):set(1)
	h("SCAN_ZONE_ORIGIN_AZIMUTH"):set(0) h("SCAN_ZONE_ORIGIN_ELEVATION"):set(0)
	h("SCAN_ZONE_VOLUME_AZIMUTH"):set(2 * az) h("SCAN_ZONE_VOLUME_ELEVATION"):set(2 * site)
end
function update()
	local oui = MISSION:get() > 0.5 and MARCHE:get() > 0.5 and INVITE:get() < 0.5 -- places invitées : tout vient de la place 1
	IFF_JEU:set(oui and 1 or 0)
	if oui == etat then return end
	etat = oui
	local ok, e = pcall(function() radar:set_power(oui) end)
	if log and log.write then log.write("GLOBALEYE", log.INFO, "capteurs : radar du jeu "..(ok and (oui and "allumé" or "éteint") or "refusé, "..tostring(e))) end
end
function SetCommand() end
need_to_be_closed = false
