-- Trois couches, de la vue vers l'œil : taches qui flottent, bords noirs, noir. Images : outils/voile_vue.mjs. Une couche à zéro n'est pas dessinée.
ECRAN = "VOILE_VUE"
dofile(LockOn_Options.common_script_path.."elements_defs.lua")
SetCustomScale(1.0) -- hauteur de l'image : de -1 à 1
local A, x0, y0, l, h = LockOn_Options.screen and LockOn_Options.screen.aspect or 16 / 9, 0, 0
l, h = A, 1
-- plusieurs moniteurs : seulement la vue principale
if get_UIMainView and LockOn_Options.screen then
	local x, y, w, k, e = get_UIMainView()
	local L, H = LockOn_Options.screen.width * (e or 1), LockOn_Options.screen.height * (e or 1)
	if w and k and w > 0 and k > 0 and (w < L - 1 or k < H - 1) then l, h, x0, y0 = A * w / L, k / H, A * ((2 * x + w) / L - 1), 1 - (2 * y + k) / H end
end
local images = LockOn_Options.script_path.."../Textures/"
local function couche(nom, image, param, marge, mouvement)
	local e = CreateElement(image and "ceTexPoly" or "ceMeshPoly")
	local a, b = l * marge, h * marge
	e.name = nom
	e.primitivetype = "triangles"
	e.vertices, e.indices = {{-a, b}, {a, b}, {a, -b}, {-a, -b}}, {0, 1, 2, 0, 2, 3}
	if image then e.tex_coords = {{0, 0}, {1, 0}, {1, 1}, {0, 1}} e.material = MakeMaterial(images..image, {255, 255, 255, 255}) else e.material = MakeMaterial("arcade.tga", {0, 0, 0, 255}) end
	e.init_pos = {x0, y0, 0}
	e.screenspace = ScreenType.SCREENSPACE_TRUE
	e.h_clip_relation = h_clip_relations.NULL
	e.additive_alpha = false
	e.element_params = {param, param, "MB_VUE_X", "MB_VUE_Y"}
	local c = {{"parameter_in_range", 0, 0.004, 2}, {"opacity_using_parameter", 1}} -- complétée avant d'être donnée : le jeu copie la table
	if mouvement then c[3], c[4] = {"move_left_right_using_parameter", 2, mouvement}, {"move_up_down_using_parameter", 3, mouvement} end
	e.controllers = c
	Add(e)
end
couche("voile_trouble_1", "voile_trouble.tga", "MB_VUE_TROUBLE", 1.15, 1)
couche("voile_trouble_2", "voile_trouble.tga", "MB_VUE_TROUBLE", 1.9, -1.6)
couche("voile_bord", "voile_bord.tga", "MB_VUE_BORD", 1.02)
couche("voile_noir", nil, "MB_VUE_NOIR", 1.1)
