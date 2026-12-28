-- Fond de l'écran : délimite la zone visible (tout ce qui dépasse est coupé).
dofile(LockOn_Options.common_script_path.."elements_defs.lua")
SetScale(FOV)
local a = GetAspect()
local z = CreateElement "ceMeshPoly"
z.name = ECRAN.."_zone"
z.primitivetype = "triangles"
z.vertices = {{-1, a}, {1, a}, {1, -a}, {-1, -a}}
z.indices = {0, 1, 2, 0, 2, 3}
if HUD then -- viseur : le contour arrondi du verre
	dofile(LockOn_Options.script_path.."Ecrans/reglages_vth.lua")
	local v, t = {}, {} -- remplies avant d'être données : le jeu copie la table
	-- seul ce masque est solidaire de la vitre, le dessin reste à l'infini. Verre : 340 x 194 mm, plus grand que l'indicateur (242 x 162), penché (son haut est 25 mm plus vers le nez que son milieu)
	z.collimated = false
	for i, q in ipairs(CONTOUR_VTH) do v[i] = {q[1] * 1.38, q[2] * 1.18 * a, -q[2] * 1.18 * 25 / 121.1} end
	for i = 1, #v - 2 do for _, k in ipairs({0, i, i + 1}) do t[#t + 1] = k end end
	z.vertices = v
	z.indices = t
end
z.material = MakeMaterial("arcade.tga", HUD and {0, 0, 0, 0} or {0, 0, 1, 255})
z.h_clip_relation = h_clip_relations.REWRITE_LEVEL
z.level = 8
z.isdraw = true
z.isvisible = not HUD
z.change_opacity = false
Add(z)
