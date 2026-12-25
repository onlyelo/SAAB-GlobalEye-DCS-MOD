-- Page NAVIGATION / ROUTE : carte cap en haut, route de la mission, point suivant, vitesses, position.
-- Le calcul est dans Systems/navigation.lua ; ici on ne fait que dessiner. Magenta = route, cyan = valeur choisie, vert = avion.
dofile(LockOn_Options.common_script_path.."elements_defs.lua")
dofile(LockOn_Options.script_path.."Ecrans/reglages_navigation.lua")
SetCustomScale(1.0) -- tout est en mètres
local C = {blanc = {240, 244, 246, 255}, gris = {143, 166, 180, 255}, trait = {58, 90, 108, 255}, pan = {12, 21, 28, 255}, haut = {20, 34, 44, 255},
	noir = {5, 9, 13, 255}, vert = {65, 227, 116, 255}, cyan = {65, 205, 245, 255}, mag = {242, 112, 232, 255}, rouge = {255, 74, 61, 255}, ambre = {255, 178, 46, 255}}
local M, F = {}, {}
for k, c in pairs(C) do
	-- le jeu éclaircit les teintes à l'affichage : on les donne assombries d'autant pour retrouver la couleur voulue
	for i = 1, 3 do c[i] = math.floor(255 * (c[i] / 255) ^ 2.2 + 0.5) end
	M[k] = MakeMaterial("arcade.tga", c)
	F[k] = MakeFont({used_DXUnicodeFontData = "font_cockpit_usa"}, c)
end
local n, NIVEAU = 0, 8
local function poser(e, o)
	n = n + 1
	e.name = o.nom or ("NAV_"..n)
	e.h_clip_relation = o.decoupe or h_clip_relations.COMPARE
	e.level = NIVEAU -- 8 : le même que le fond (commun_base.lua), sinon rien ne se voit
	e.use_mipfilter = true
	e.additive_alpha = false
	e.collimated = false
	if o.parent then e.parent_element = o.parent.name end
	if o.x or o.y then e.init_pos = {o.x or 0, o.y or 0, 0} end
	if o.rot then e.init_rot = {o.rot, 0, 0} end
	local p, c = {}, {}
	for _, v in ipairs(o.p or {}) do p[#p + 1] = v end
	for _, v in ipairs(o.c or {}) do c[#c + 1] = v end
	p[#p + 1] = "ALIM_"..ECRAN -- écran noir sans courant
	c[#c + 1] = {"parameter_in_range", #p - 1, 0.5, 1.5}
	if VUE then p[#p + 1] = VUE[1] c[#c + 1] = {"parameter_in_range", #p - 1, VUE[2], VUE[3]} end
	e.element_params = p
	e.controllers = c
	Add(e)
	return e
end
local function groupe(o) return poser(CreateElement "ceSimple", o) end
local function forme(coul, points, o)
	local e = CreateElement "ceMeshPoly"
	e.primitivetype = "triangles"
	e.material = M[coul]
	e.vertices = points
	-- Le jeu lit une valeur au moment où on la donne à l'élément : liste complète d'abord, ensuite seulement on la donne.
	local suite = {}
	for i = 2, #points - 1 do for _, k in ipairs({0, i - 1, i}) do suite[#suite + 1] = k end end
	e.indices = suite
	return poser(e, o or {})
end
local function rect(coul, x1, y1, x2, y2, o) return forme(coul, {{x1, y2}, {x2, y2}, {x2, y1}, {x1, y1}}, o) end
local function cadre(coul, x1, y1, x2, y2, o)
	local t = 0.0004
	rect(coul, x1, y1, x2, y1 + t, o) rect(coul, x1, y2 - t, x2, y2, o) rect(coul, x1, y1, x1 + t, y2, o) rect(coul, x2 - t, y1, x2, y2, o)
end
local function trait(coul, x1, y1, x2, y2, larg, o)
	local dx, dy = x2 - x1, y2 - y1
	local d = math.sqrt(dx * dx + dy * dy)
	local px, py = -dy / d * larg / 2, dx / d * larg / 2
	return forme(coul, {{x1 + px, y1 + py}, {x2 + px, y2 + py}, {x2 - px, y2 - py}, {x1 - px, y1 - py}}, o)
end
local function cercle(coul, r, larg, o)
	local e = CreateElement "ceMeshPoly"
	e.primitivetype = "triangles"
	e.material = M[coul]
	set_circle(e, r + larg / 2, r - larg / 2, 360, 96)
	return poser(e, o or {})
end
-- texte fixe (v) ou lu dans un paramètre (p = {"NOM"}, f = "%s")
local function texte(coul, taille, ancre, v, o)
	local e = CreateElement "ceStringPoly"
	e.material = F[coul]
	e.stringdefs = {taille, taille * 0.82, 0, 0}
	e.alignment = ancre.."Center"
	if o.f then
		e.formats = {o.f}
		o.c = o.c or {}
		table.insert(o.c, 1, {"text_using_parameter", 0, 0})
	else e.value = v end
	return poser(e, o)
end

-- ---------------------------------------------------------------- carte
local av = {x = CARTE.x, y = CARTE.y}
-- fond : cartes aéronautiques du jeu, coupées au cadre
if ECRAN == "ECRAN_4" then
	dofile(LockOn_Options.script_path.."Ecrans/carte_fond.lua")
	local function masque(relation)
		local e = CreateElement "ceMeshPoly"
		e.primitivetype, e.material, e.isvisible = "triangles", M.noir, false
		e.vertices, e.indices = {{CARTE.x1, CARTE.y2}, {CARTE.x2, CARTE.y2}, {CARTE.x2, CARTE.y1}, {CARTE.x1, CARTE.y1}}, {0, 1, 2, 0, 2, 3}
		poser(e, {decoupe = relation})
	end
	masque(h_clip_relations.INCREASE_IF_LEVEL)
	NIVEAU = 9
	FOND_CARTE({poser = function(e, x, y, dans, p, c) return poser(e, {x = x, y = y, parent = dans, p = p, c = c}) end, x = av.x, y = av.y, r = CARTE.rayon, portees = PORTEES, portee = "NAV_PORTEE", force = "NAV_FOND_L", cap = "CARTE_R", loin = 1.6})
	masque(h_clip_relations.DECREASE_IF_LEVEL)
	NIVEAU = 8
end
cercle("trait", CARTE.rayon / 2, 0.0004, {x = av.x, y = av.y})
cercle("gris", CARTE.rayon, 0.0005, {x = av.x, y = av.y})
local rose = groupe({nom = "NAV_rose", x = av.x, y = av.y, p = {"NAV_CAP"}, c = {{"rotate_using_parameter", 0, 1}}})
for a = 0, 355, 5 do
	local l = a % 30 == 0 and 0.0050 or a % 10 == 0 and 0.0038 or 0.0022
	rect("blanc", -0.0003, CARTE.rayon - l, 0.0003, CARTE.rayon, {parent = rose, rot = -a})
	if a % 30 == 0 then
		local g = groupe({nom = "NAV_rose_"..a, parent = rose, rot = -a})
		texte("blanc", 0.0050, "Center", ({[0] = "N", [90] = "E", [180] = "S", [270] = "W"})[a] or tostring(a / 10), {parent = g, y = CARTE.rayon - 0.0092})
	end
end
-- route de la mission
for i = 1, CARTE.points do
	for j, coul in ipairs({"blanc", "mag"}) do
		local e = CreateElement "ceSimpleLineObject"
		e.material = MakeMaterial(nil, C[coul])
		e.width = j == 1 and 0.0006 or 0.0011
		e.vertices = {{0, 0}, {0, 0.001}}
		e.tex_params = {{0, 0}, {1, 0}, {1, 1}} -- obligatoire, et matière sans image : sinon la ligne est invisible ou en dégradé
		poser(e, {p = {"NAV_TR"..i, "NAV_TR_X1_"..i, "NAV_TR_Y1_"..i, "NAV_TR_X2_"..i, "NAV_TR_Y2_"..i},
			c = {{"parameter_in_range", 0, j - 0.5, j + 0.5}, {"line_object_set_point_using_parameters", 0, 1, 2, 1, 1}, {"line_object_set_point_using_parameters", 1, 3, 4, 1, 1}}})
	end
end
for i = 1, CARTE.points do
	for j, coul in ipairs({"blanc", "mag"}) do
		local g = groupe({nom = "NAV_pt_"..i.."_"..j, p = {"NAV_PT"..i, "NAV_PT_X"..i, "NAV_PT_Y"..i},
			c = {{"parameter_in_range", 0, j - 0.5, j + 0.5}, {"move_left_right_using_parameter", 1, 1}, {"move_up_down_using_parameter", 2, 1}}})
		-- étoile à quatre branches, vide au centre
		local vu = {{"parameter_in_range", 0, j - 0.5, j + 0.5}}
		local a, b = 0.0034, 0.0011
		for _, t in ipairs({{0, a, b, b, -b, b}, {a, 0, b, -b, b, b}, {0, -a, -b, -b, b, -b}, {-a, 0, -b, b, -b, -b}}) do
			forme(coul, {{t[1], t[2]}, {t[3], t[4]}, {t[5], t[6]}}, {parent = g, p = {"NAV_PT"..i}, c = vu})
		end
		forme("noir", {{-b, b}, {b, b}, {b, -b}, {-b, -b}}, {parent = g, p = {"NAV_PT"..i}, c = vu})
		texte(coul, 0.0044, "Left", nil, {parent = g, x = 0.0048, y = 0.0030, f = "%s", p = {"NAV_PT_NOM"..i, "NAV_PT"..i}, c = {{"parameter_in_range", 1, j - 0.5, j + 0.5}}})
	end
end
-- points marqués par les postes arrière : une épingle et son numéro
for k = 1, CARTE.marques do
	local function vu() return {p = {"NAV_MQ"..k}, c = {{"parameter_in_range", 0, 0.5, 1.5}}} end
	local g = groupe({p = {"NAV_MQ"..k, "NAV_MQ_X"..k, "NAV_MQ_Y"..k}, c = {{"parameter_in_range", 0, 0.5, 1.5}, {"move_left_right_using_parameter", 1, 1}, {"move_up_down_using_parameter", 2, 1}}})
	local a, b, t = vu(), vu(), vu() a.parent, b.parent, t.parent, t.y = g, g, g, 0.0058
	forme("noir", {{0, -0.0008}, {0.0036, 0.0094}, {-0.0036, 0.0094}}, a) forme("ambre", {{0, 0}, {0.0030, 0.0088}, {-0.0030, 0.0088}}, b)
	texte("noir", 0.0042, "Center", tostring(k), t)
end
-- direction du point visé sur la rose, route au sol
local vise = groupe({nom = "NAV_vise", x = av.x, y = av.y, p = {"NAV_RELEVEMENT_ECRAN"}, c = {{"rotate_using_parameter", 0, 1}}})
forme("mag", {{0, CARTE.rayon - 0.0006}, {0.0030, CARTE.rayon + 0.0052}, {-0.0030, CARTE.rayon + 0.0052}}, {parent = vise, p = {"NAV_POINT"}, c = {{"parameter_in_range", 0, 0.5, 1.5}}})
local sol = groupe({nom = "NAV_sol", x = av.x, y = av.y, p = {"NAV_ROUTE_SOL"}, c = {{"rotate_using_parameter", 0, 1}}})
for y = 0.0100, CARTE.rayon - 0.0160, 0.0070 do rect("vert", -0.0003, y, 0.0003, y + 0.0036, {parent = sol}) end
-- avion : fuselage, ailes, empennage
rect("vert", -0.0007, -0.0062, 0.0007, 0.0058, {x = av.x, y = av.y})
forme("vert", {{0, 0.0020}, {0.0072, -0.0018}, {0.0072, -0.0030}, {-0.0072, -0.0030}, {-0.0072, -0.0018}}, {x = av.x, y = av.y})
forme("vert", {{0, -0.0044}, {0.0028, -0.0062}, {-0.0028, -0.0062}}, {x = av.x, y = av.y})
-- valeurs des cercles
for _, q in ipairs({{0.5, "NAV_PORTEE_DEMI"}, {1, "NAV_PORTEE"}}) do
	local x, y = av.x - CARTE.rayon * q[1] * 0.7071, av.y + CARTE.rayon * q[1] * 0.7071
	rect("noir", x - 0.0062, y - 0.0032, x + 0.0062, y + 0.0032)
	texte("cyan", 0.0042, "Center", nil, {x = x, y = y, f = "%.0f", p = {q[2]}})
end

-- ---------------------------------------------------------------- caches autour de la carte, puis bandeau et colonne
local B = 0.0945
rect("noir", CARTE.x2, -DALLE.h, DALLE.l, DALLE.h)
rect("haut", -DALLE.l, B, DALLE.l, DALLE.h)
rect("trait", -DALLE.l, B - 0.0004, DALLE.l, B)
texte("blanc", 0.0062, "Left", "NAVIGATION", {x = -0.1480, y = 0.1045})
texte("gris", 0.0050, "Left", "MAP", {x = -0.0880, y = 0.1045})
-- cap, au-dessus de l'index
rect("noir", av.x - 0.0120, 0.0740, av.x + 0.0120, 0.0850)
cadre("blanc", av.x - 0.0120, 0.0740, av.x + 0.0120, 0.0850)
texte("vert", 0.0076, "Center", nil, {x = av.x, y = 0.0795, f = "%03.0f", p = {"NAV_CAP_TXT"}})
do -- plus aucune centrale ne donne le cap : drapeau rouge
	local function vu() return {p = {"S_CAP_OK"}, c = {{"parameter_in_range", 0, -0.5, 0.5}}} end
	rect("noir", av.x - 0.0120, 0.0740, av.x + 0.0120, 0.0850, vu()) cadre("rouge", av.x - 0.0120, 0.0740, av.x + 0.0120, 0.0850, vu())
	local o = vu() o.x, o.y = av.x, 0.0795 texte("rouge", 0.0076, "Center", "HDG", o)
end
-- radar météo : mode, site de l'antenne et gain choisis au pylône (réglages seulement, pas d'échos)
for i, m in ipairs({{"WX OFF", "gris"}, {"WX STBY", "cyan"}, {"WX TEST", "ambre"}, {"WX", "vert"}, {"WX+TURB", "vert"}, {"WX STBY", "cyan"}}) do
	texte(m[2], 0.0046, "Left", m[1], {x = CARTE.x1 + 0.0020, y = 0.0880, p = {"S_WXR_MODE"}, c = {{"parameter_in_range", 0, i - 1.5, i - 0.5}}})
end
texte("cyan", 0.0042, "Left", nil, {x = CARTE.x1 + 0.0020, y = 0.0815, f = "TILT %+.1f", p = {"S_WXR_SITE", "S_WXR_MODE"}, c = {{"parameter_in_range", 1, 0.5, 9}}})
texte("cyan", 0.0042, "Left", nil, {x = CARTE.x1 + 0.0020, y = 0.0755, f = "GAIN %+.0f", p = {"S_WXR_GAIN", "S_WXR_MODE"}, c = {{"parameter_in_range", 1, 0.5, 9}}})
forme("blanc", {{av.x, 0.0640}, {av.x + 0.0030, 0.0700}, {av.x - 0.0030, 0.0700}})
texte("gris", 0.0050, "Right", "RANGE", {x = 0.0350, y = 0.1045})
texte("cyan", 0.0056, "Right", nil, {x = 0.0660, y = 0.1045, f = "%.0f NM", p = {"NAV_PORTEE"}})
texte("blanc", 0.0062, "Right", nil, {x = 0.1480, y = 0.1045, f = "%s", p = {"NAV_HEURE"}})

-- ligne de saisie du FMS, montrée dès qu'on tape
do
	local vu = {{"parameter_in_range", 1, 0.5, 1.5}}
	rect("noir", CARTE.x1, CARTE.y1, CARTE.x2 - 0.0010, CARTE.y1 + 0.0130, {p = {"FMS_VU"}, c = {{"parameter_in_range", 0, 0.5, 1.5}}})
	rect("cyan", CARTE.x1, CARTE.y1 + 0.0126, CARTE.x2 - 0.0010, CARTE.y1 + 0.0130, {p = {"FMS_VU"}, c = {{"parameter_in_range", 0, 0.5, 1.5}}})
	texte("cyan", 0.0058, "Left", nil, {x = CARTE.x1 + 0.0030, y = CARTE.y1 + 0.0062, f = "%s", p = {"FMS_SAISIE", "FMS_VU"}, c = vu})
	texte("mag", 0.0052, "Right", nil, {x = CARTE.x2 - 0.0040, y = CARTE.y1 + 0.0062, f = "%s", p = {"FMS_MSG", "FMS_VU"}, c = {{"parameter_in_range", 1, 0.5, 1.5}}})
end

local X1, X2 = 0.0705, 0.1510
local function bloc(titre, y1, y2)
	rect("pan", X1, y1, X2, y2) cadre("trait", X1, y1, X2, y2)
	texte("gris", 0.0042, "Left", titre, {x = X1 + 0.0030, y = y2 - 0.0052})
end
local function ligne(y, titre, coul, f, p, vu)
	texte("gris", 0.0044, "Left", titre, {x = X1 + 0.0030, y = y})
	texte(coul, 0.0056, "Right", nil, {x = X2 - 0.0030, y = y, f = f, p = {p, vu and "NAV_POINT" or nil}, c = vu and {{"parameter_in_range", 1, 0.5, 1.5}} or nil})
end
bloc("NEXT WAYPOINT", 0.0080, 0.0920)
texte("mag", 0.0084, "Left", nil, {x = X1 + 0.0030, y = 0.0755, f = "%s", p = {"NAV_NOM", "NAV_POINT"}, c = {{"parameter_in_range", 1, 0.5, 1.5}}})
ligne(0.0620, "DISTANCE", "mag", "%.1f NM", "NAV_DIST", true)
ligne(0.0510, "COURSE", "mag", "%03.0f", "NAV_RELEVEMENT", true)
ligne(0.0400, "ETE", "mag", "%s", "NAV_TEMPS", true)
ligne(0.0290, "ETA", "mag", "%s", "NAV_ARRIVEE", true)
ligne(0.0180, "ALTITUDE", "mag", "%.0f FT", "NAV_ALT_POINT", true)
bloc("AIRCRAFT", -0.0530, 0.0050)
ligne(-0.0120, "GND SPEED", "blanc", "%.0f KT", "NAV_SOL")
ligne(-0.0230, "TAS", "blanc", "%.0f KT", "NAV_VRAIE")
ligne(-0.0340, "ALTITUDE", "blanc", "%.0f FT", "NAV_ALT")
bloc("POSITION", -0.1130, -0.0560)
texte("blanc", 0.0060, "Left", nil, {x = X1 + 0.0030, y = -0.0760, f = "%s", p = {"NAV_LAT"}})
texte("blanc", 0.0060, "Left", nil, {x = X1 + 0.0030, y = -0.0890, f = "%s", p = {"NAV_LON"}})
