-- Tablette d'un pilote : les pages du bloc-notes, une à la fois (MB_TAB_G ou MB_TAB_D). Sur sa propre batterie : toujours allumée.
DALLE_L, DALLE_H, LARGEUR = 0.174, 0.236, 768
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
local PAGES, P = dofile(LockOn_Options.script_path.."Ecrans/tablette_liste.lua"), "MB_TAB_"..ECRAN:sub(-1)
local BAS = 26 -- bandeau du bas : numéro de page
local H = DALLE_H / K
for i, f in ipairs(PAGES) do
	SI(P, i - 0.5, i + 0.5, function()
		local e, l, h = CreateElement "ceTexPoly", LARGEUR * K, (H - BAS) * K
		e.material = MakeMaterial(f, {130, 130, 126, 255}) -- blanc baissé : une page claire éblouit dans le poste
		e.vertices, e.indices, e.tex_coords = {{0, 0}, {l, 0}, {l, -h}, {0, -h}}, {0, 1, 2, 0, 2, 3}, {{0, 0}, {1, 0}, {1, 1}, {0, 1}}
		poser(e, {x = 0, y = 0})
		TEXTE("gris", LARGEUR / 2, H - BAS / 2, 20, "m", i.." / "..#PAGES)
	end)
end
vider()
