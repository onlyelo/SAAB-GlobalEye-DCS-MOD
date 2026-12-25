-- Écoute radar du jeu (classe avSimpleRWR) : publie RWR_CONTACT_01_AZIMUTH, _SIGNAL (1 recherche, 2 poursuite, 3 tir), _POWER, _UNIT_TYPE…, lus par Systems/capteurs_source.lua.
dofile(LockOn_Options.script_path.."reglages_capteurs.lua")
local ecoute = GetSelf()
make_default_activity(0.2)
device_timer_dt = 0.1
MaxThreats = ECOUTE_JEU.contacts
EmitterLiveTime = 12
EmitterSoundTime = 0.1
LaunchSoundDelay = 40
RWR_detection_coeff = 0.85
DefaultType = 100
eyes = {}
for i, a in ipairs({45, -45, 135, -135}) do -- quatre antennes : nez et queue
	eyes[i] = {position = {x = i <= 2 and 13 or -13, y = 0.5, z = a > 0 and 1 or -1}, orientation = {azimuth = math.rad(a), elevation = 0}, field_of_view = math.rad(120)}
end
local MISSION, BOUTON, INVITE = get_param_handle("MISSION_ALIM"), get_param_handle("CDE_AUTOPROTECTION"), get_param_handle("INVITE")
local etat
function post_initialize() end
function update()
	local oui = MISSION:get() > 0.5 and BOUTON:get() > 0.5 and INVITE:get() < 0.5
	if oui == etat then return end
	etat = oui
	local ok, e = pcall(function() ecoute:set_power(oui) end)
	if log and log.write then log.write("GLOBALEYE", log.INFO, "capteurs : écoute du jeu "..(ok and (oui and "allumée" or "éteinte") or "refusée, "..tostring(e))) end
end
function SetCommand() end
need_to_be_closed = false
