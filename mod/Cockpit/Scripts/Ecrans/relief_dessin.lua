-- Dessin des images du relief préparées par Systems/relief_carte.lua : une ligne de texte par rangée de points, dans une police faite de couleurs.
dofile(LockOn_Options.script_path.."relief_carte.lua")
local C = RELIEF_CARTE
fontdescription = fontdescription or {}
local polices = {}
local function police(m)
	if not polices[m] then fontdescription["font_relief_"..m] = C.police(m) polices[m] = MakeFont(fontdescription["font_relief_"..m], {255, 255, 255, 255}) end
	return polices[m]
end
local function rangees(poser, dans, x, y, pas, nom, nb, etat, seule)
	if not C.actif then return end
	for m = seule or 1, seule or 2 do for j = 1, nb do
		local e = CreateElement "ceStringPoly"
		e.material = police(m)
		e.stringdefs = {4 * pas, 4 * pas, 0, 0} -- une case de la police = 4 points de côté, le dessin en occupe un
		e.alignment = "LeftCenter"
		e.formats = {"%s"}
		poser(e, x, y - (j - 0.5) * pas, dans, {nom..j, etat}, {{"text_using_parameter", 0, 0}, {"parameter_in_range", 1, m - 0.5, m + 0.5}})
	end end
end
-- carte à plat. poser : comme pour FOND_CARTE ; x, y : avion ; k : taille de l'image (1 : celle de la page de navigation) ; petite : image réduite, pour une rose
function RELIEF_PLAT(poser, x, y, k, petite)
	local g = CreateElement "ceSimple"
	poser(g, x, y, nil, {"RCP_DX", "RCP_DY", "RCP_R"}, {{"move_left_right_using_parameter", 0, k}, {"move_up_down_using_parameter", 1, k}, {"rotate_using_parameter", 2, 1}})
	rangees(poser, g, -C.gauche * k, C.haut * k, C.pas * k * (petite and 2 or 1), petite and "RCR_" or "RCP_", petite and C.rose or C.rangees, "RCP_M")
end
-- Fond de l'horizon artificiel, à poser dans un repère déjà tourné et monté comme l'horizon (y = 0) : ciel, relief, et un léger voile pour garder les chiffres lisibles.
function RELIEF_HORIZON(pxr)
	if not C.vue_3d then return end
	SI("RCV_M", 0.5, 2.5, function()
		RECT("relief_ciel", -1400, -1900, 2800, 1900)
		for i = 1, 5 do RECT("relief_ciel"..i, -1400, (i - 6) * 46, 2800, 46) end
		RECT("sol_uni", -1400, 0, 2800, 1900) -- plus bas ou plus loin que l'image : du sol uni
	end)
	REPERE(0, 0, {dx = {"RCV_DX", pxr}}, function()
		rangees(poser_metres, nil, -C.vue_c / 2 * C.vue_pas * K, C.horizon * C.vue_pas * K, C.vue_pas * K, "RCV_", C.vue_r, "RCV_M", 2)
	end)
	SI("RCV_M", 0.5, 2.5, function() RECT("voile", -1400, -1900, 2800, 3800) end)
end
