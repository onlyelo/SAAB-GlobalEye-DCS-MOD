local res = external_profile("Config/Input/Aircrafts/base_keyboard_binding.lua")
dofile(folder.."../../Input/commandes_globaleye.lua")(folder, _, true, getfenv(1), res, true)
return res
