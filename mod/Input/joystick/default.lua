local res = external_profile("Config/Input/Aircrafts/base_joystick_binding.lua")
dofile(folder.."../commandes_globaleye.lua")(folder, _, false, getfenv(1), res)
return res
