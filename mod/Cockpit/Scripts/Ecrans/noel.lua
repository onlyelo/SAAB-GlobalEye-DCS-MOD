-- Surprise : trois vignettes de Noël côte à côte sur les grands écrans (NOEL = 1, voir Systems/feux_ext.lua). Image faite par outils/noel.mjs.
VUE, SANS_FOND = {"NOEL", 0.5, 1.5, n = "NOEL"}, true
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
VUE, SANS_FOND = nil, nil
PAGE(function()
	local L, H = LARGEUR, DALLE_H / K
	local h = L / 2 -- image deux fois plus large que haute
	RECT("noir", 0, 0, L, H) vider()
	local e = CreateElement "ceTexPoly"
	e.material = MakeMaterial(LockOn_Options.script_path.."../Textures/globaleye_noel.dds", {255, 255, 255, 255})
	e.vertices, e.indices, e.tex_coords = {{0, 0}, {L * K, 0}, {L * K, -h * K}, {0, -h * K}}, {0, 1, 2, 0, 2, 3}, {{0, 0}, {1, 0}, {1, 1}, {0, 1}}
	poser(e, {x = 0, y = (H - h) / 2})
end)
vider()
