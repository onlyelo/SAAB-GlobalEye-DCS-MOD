-- Pages définitives ; les autres écrans montrent la page d'essai.
local PAGES = {ECRAN_1 = "Ecrans/pfd.lua", ECRAN_2 = "Ecrans/eicas.lua", ECRAN_3 = "Ecrans/pfd.lua", ECRAN_4 = "Ecrans/navigation.lua", ECRAN_SECOURS = "Ecrans/secours.lua", VERRE_VISEUR = "Ecrans/vth.lua", VERRE_VISEUR_D = "Ecrans/vth.lua",
	AFF_PA_1 = "Ecrans/petits.lua", AFF_PA_2 = "Ecrans/petits.lua", AFF_PA_3 = "Ecrans/petits.lua", AFF_PA_4 = "Ecrans/petits.lua", AFF_RADIO_G = "Ecrans/petits.lua", AFF_RADIO_D = "Ecrans/petits.lua", ECRAN_LAT_G = "Ecrans/petits.lua", ECRAN_LAT_D = "Ecrans/petits.lua"}
if ECRAN:find("^ECRAN_TABLETTE") then PAGES[ECRAN] = "Ecrans/tablette.lua" elseif ECRAN:find("^ECRAN_OP_") then PAGES[ECRAN] = "Ecrans/operateur.lua" elseif ECRAN:find("^AFF_OP_") then PAGES[ECRAN] = "Ecrans/operateur_petits.lua" end
-- une vue : un fichier dessiné seulement quand VUE_<écran> vaut k (réversions, Systems/ecrans.lua) ; n distingue les noms des pièces
local function vue(k, fichier, n) VUE = {"VUE_"..ECRAN, k - 0.5, k + 0.5, n = n} dofile(LockOn_Options.script_path..fichier) VUE = nil end
if ECRAN == "ECRAN_1" or ECRAN == "ECRAN_3" then
	vue(0, "Ecrans/pfd.lua", 0) vue(1, "Ecrans/eicas.lua", 1) vue(2, "Ecrans/navigation.lua", 2)
	-- moitié-moitié : l'écran de vol en hauteur côté pilote (à l'extérieur), une fenêtre haute de l'autre, qui peut montrer la carte
	local g = ECRAN == "ECRAN_1"
	DEMI = {x = g and 0 or 680, e = 0.8} vue(0, "Ecrans/pfd.lua", 5) DEMI = nil
	vue(0, "Ecrans/fenetres.lua", 4) -- fenêtres au choix par-dessus la page, quand le pilote coupe l'écran
	local r = dofile(LockOn_Options.script_path.."Ecrans/reglages_fenetres.lua").REDUIT
	local cx = (g and 0.07675 or -0.07675) * r
	DEMI = {cx = cx, dx = cx + 0.0418, l = 0.07675 * r, y1 = -0.1150 * r, y2 = 0.1019 * r, si = {{"FEN_"..(g and 1 or 3), 1.5, 2.5}, {"FEN_"..(g and 1 or 3).."_3", 10.5, 11.5}}} vue(0, "Ecrans/navigation.lua", 6) DEMI = nil
elseif ECRAN == "ECRAN_2" then
	dofile(LockOn_Options.script_path.."Ecrans/eicas.lua") vue(0, "Ecrans/fenetres.lua", 4)
elseif ECRAN == "ECRAN_4" then
	vue(0, "Ecrans/navigation.lua", 0) vue(0, "Ecrans/operateur.lua", 3) vue(0, "Ecrans/fenetres.lua", 4)
	DEMI = {cx = -0.07675, dx = -0.03495, y1 = -0.1015, y2 = 0.1015, si = {{"FEN_4", 2.5, 3.5}, {"FEN_4_7", 10.5, 11.5}, {"PAGE_BAS", -0.5, 0.5}}} vue(0, "Ecrans/navigation.lua", 6) DEMI = nil
	vue(0, "Ecrans/systemes.lua", 1) -- pages systèmes par-dessus la carte
	FENETRES_DESSUS = true vue(0, "Ecrans/fenetres.lua", 5) FENETRES_DESSUS = nil
	vue(1, "Ecrans/pfd.lua", 2)
else dofile(LockOn_Options.script_path..(PAGES[ECRAN] or "Ecrans/commun_essai.lua")) end
if not ECRAN:find("^ECRAN_TABLETTE") then dofile(LockOn_Options.script_path.."Ecrans/demarrage.lua") end -- mise en route : mire et autotest
if ECRAN:find("^ECRAN_[1-4]$") or ECRAN:find("^ECRAN_OP_") then dofile(LockOn_Options.script_path.."Ecrans/noel.lua") end -- surprise du feu TAXI
-- luminosité de l'écran : un voile noir par-dessus tout, plus ou moins opaque (VOILE_<écran>, 0 = plein éclat ; Systems/eclairage.lua et operateurs.lua)
if ECRAN:find("^ECRAN_[1-4]$") or ECRAN:find("^ECRAN_TABLETTE") or ECRAN:find("^ECRAN_LAT_") or ECRAN:find("^ECRAN_OP_") or ECRAN:find("^AFF_PA_") or ECRAN:find("^AFF_RADIO_") or ECRAN:find("^AFF_OP_RADIO") or ECRAN:find("^AFF_OP_INTER") then
	local v, l, a = CreateElement "ceMeshPoly", DALLE_L / 2 + 0.002, DALLE_H / 2 + 0.002 -- en mètres : l'échelle choisie vaut pour toute la page, ne pas en changer ici
	v.name = ECRAN.."_voile"
	v.primitivetype = "triangles"
	v.material = MakeMaterial("arcade.tga", {0, 0, 0, 255})
	v.vertices = {{-l, a}, {l, a}, {l, -a}, {-l, -a}}
	v.indices = {0, 1, 2, 0, 2, 3}
	v.h_clip_relation = h_clip_relations.COMPARE
	v.level = 8
	v.additive_alpha = false
	v.element_params = {"VOILE_"..ECRAN}
	v.controllers = {{"opacity_using_parameter", 0}}
	Add(v)
end
-- écrans qui sautent au-delà de 2,3 G (Systems/vue.lua) : coupure brève de toute la dalle, et une barre sombre qui descend
if ECRAN:find("^ECRAN_[1-4]$") or ECRAN == "ECRAN_SECOURS" or ECRAN:find("^ECRAN_OP_") then
	for i, q in ipairs({{"MB_SAUT", 1}, {"MB_SAUT_BARRE", 0.09}}) do
		local v, l, a = CreateElement "ceMeshPoly", DALLE_L / 2 + 0.002, (DALLE_H / 2 + 0.002) * q[2]
		v.name = ECRAN.."_saut_"..i
		v.primitivetype = "triangles"
		v.material = MakeMaterial("arcade.tga", {0, 0, 0, 255})
		v.vertices = {{-l, a}, {l, a}, {l, -a}, {-l, -a}}
		v.indices = {0, 1, 2, 0, 2, 3}
		v.h_clip_relation = h_clip_relations.COMPARE
		v.level = 8
		v.additive_alpha = false
		v.element_params = {q[1], q[1], "MB_SAUT_Y"}
		v.controllers = {{"parameter_in_range", 0, 0.004, 2}, {"opacity_using_parameter", 1}, i == 2 and {"move_up_down_using_parameter", 2, DALLE_H / 2} or nil}
		Add(v)
	end
end
