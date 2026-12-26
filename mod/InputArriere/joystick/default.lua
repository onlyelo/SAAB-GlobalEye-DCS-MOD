local res = external_profile("Config/Input/Aircrafts/base_joystick_binding.lua")
dofile(folder.."../../Input/commandes_globaleye.lua")(folder, _, false, getfenv(1), res, true)
return res
