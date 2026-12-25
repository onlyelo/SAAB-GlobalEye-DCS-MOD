local res = external_profile("Config/Input/Aircrafts/base_joystick_binding.lua")
join(res.keyCommands, dofile(folder.."../commandes_globaleye.lua")(folder, _, false, getfenv(1)))
-- Commandes de vol électriques : le manche va au calculateur du poste (Systems/commandes_vol.lua), qui commande l'avion.
for _, a in ipairs(res.axisCommands) do
	local ordre = a.action == iCommandPlaneRoll and "VOL_ROULIS" or a.action == iCommandPlanePitch and "VOL_TANGAGE"
	if ordre then a.action = device_commands[ordre] a.cockpit_device_id = devices["COMMANDES_VOL"] end
end
return res
