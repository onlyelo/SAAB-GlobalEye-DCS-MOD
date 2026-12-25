local res = external_profile("Config/Input/Aircrafts/base_keyboard_binding.lua")
dofile(folder.."../commandes_globaleye.lua")(folder, _, true, getfenv(1), res)
return res
