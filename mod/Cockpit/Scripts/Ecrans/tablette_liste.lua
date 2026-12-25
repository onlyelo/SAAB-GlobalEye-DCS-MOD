-- Pages des tablettes des pilotes, dans l'ordre : fiches du mod, images personnelles (Saved Games\DCS\KNEEBOARD\GlobalEye_FR puis KNEEBOARD), carte générale de la région.
-- Lu par l'écran (Ecrans/tablette.lua) et par Systems/touches.lua : les deux doivent trouver la même liste.
local MAXI = 30 -- chaque page occupe la mémoire de la carte graphique
local lfs = require("lfs")
local pages, vues = {}, {}
local function dossier(d, filtre)
	if not d or not lfs.attributes(d) then return end
	local l = {}
	for f in lfs.dir(d) do
		local bas = f:lower()
		if (bas:match("%.png$") or bas:match("%.jpg$") or bas:match("%.dds$") or bas:match("%.bmp$") or bas:match("%.tga$")) and (not filtre or bas:find(filtre)) then l[#l + 1] = f end
	end
	table.sort(l)
	for _, f in ipairs(l) do if #pages < MAXI and not vues[f] then vues[f] = true pages[#pages + 1] = d.."/"..f end end
end
dossier(LockOn_Options.script_path.."KNEEBOARD/pages")
dossier(lfs.writedir().."KNEEBOARD/GlobalEye_FR")
dossier(lfs.writedir().."KNEEBOARD")
local ok, region = pcall(function() return get_terrain_related_data("KNEEBOARD") end)
if ok and type(region) == "string" then dossier(region, "general_map") end
return pages
