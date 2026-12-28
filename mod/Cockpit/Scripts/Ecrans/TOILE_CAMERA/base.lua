-- Rien à dessiner : un repère sans forme, pour que la page existe sans rien poser sur l'image.
dofile(LockOn_Options.common_script_path.."elements_defs.lua")
local e = CreateElement "ceSimple"
e.name = "TOILE_CAMERA_repere"
Add(e)
