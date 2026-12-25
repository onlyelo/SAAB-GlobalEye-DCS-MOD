-- Fond de l'écran : délimite la zone visible (tout ce qui dépasse est coupé).
dofile(LockOn_Options.common_script_path.."elements_defs.lua")
SetScale(FOV)
local a = GetAspect()
local z = CreateElement "ceMeshPoly"
z.name = ECRAN.."_zone"
z.primitivetype = "triangles"
z.vertices = {{-1, a}, {1, a}, {1, -a}, {-1, -a}}
z.indices = {0, 1, 2, 0, 2, 3}
z.material = MakeMaterial("arcade.tga", HUD and {0, 0, 0, 0} or {0, 0, 1, 255})
z.h_clip_relation = h_clip_relations.REWRITE_LEVEL
z.level = 8
z.isdraw = true
z.isvisible = not HUD
z.change_opacity = false
Add(z)
