local res = external_profile("Config/Input/Aircrafts/base_keyboard_binding.lua")
join(res.keyCommands, dofile(folder.."../commandes_globaleye.lua")(folder, _, true, getfenv(1)))
-- Flèches : elles passent aussi par les commandes de vol électriques, à mi-course.
local fleches = {[iCommandPlaneUpStart] = {"VOL_TANGAGE", -0.5}, [iCommandPlaneDownStart] = {"VOL_TANGAGE", 0.5},
	[iCommandPlaneLeftStart] = {"VOL_ROULIS", -0.5}, [iCommandPlaneRightStart] = {"VOL_ROULIS", 0.5}}
for _, a in ipairs(res.keyCommands) do
	local ordre = a.down and fleches[a.down]
	if ordre then
		a.down, a.up, a.cockpit_device_id = device_commands[ordre[1].."_CLAVIER"], device_commands[ordre[1].."_CLAVIER"], devices["COMMANDES_VOL"]
		a.value_down, a.value_up = ordre[2], 0
	end
end
return res
