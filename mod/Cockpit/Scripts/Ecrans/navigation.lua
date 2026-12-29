-- Page NAVIGATION / ROUTE : carte cap en haut, route de la mission, point suivant, vitesses, position.
-- Le calcul est dans Systems/navigation.lua ; ici on ne fait que dessiner. Magenta = route, cyan = valeur choisie, vert = avion.
dofile(LockOn_Options.common_script_path.."elements_defs.lua")
dofile(LockOn_Options.script_path.."Ecrans/reglages_navigation.lua")
SetCustomScale(1.0) -- tout est en mètres
local C = {blanc = {240, 244, 246, 255}, gris = {143, 166, 180, 255}, trait = {58, 90, 108, 255}, pan = {12, 21, 28, 255}, haut = {18, 46, 150, 255}, plaque = {6, 14, 40, 244},
	noir = {5, 9, 13, 255}, vert = {65, 227, 116, 255}, cyan = {65, 205, 245, 255}, mag = {242, 112, 232, 255}, rouge = {255, 74, 61, 255}, ambre = {255, 178, 46, 255}, bleu = {92, 200, 255, 255},
	r1 = {226, 44, 32, 255}, r2 = {240, 132, 26, 255}, r3 = {226, 204, 44, 255}, r4 = {58, 146, 60, 255}, r5 = {40, 72, 46, 255}}
local M, F = {}, {}
for k, c in pairs(C) do
	-- le jeu éclaircit les teintes à l'affichage : on les donne assombries d'autant pour retrouver la couleur voulue
	for i = 1, 3 do c[i] = math.floor(255 * (c[i] / 255) ^ 2.2 + 0.5) end
	M[k] = MakeMaterial("arcade.tga", c)
	F[k] = MakeFont({used_DXUnicodeFontData = "font_cockpit_usa"}, c)
end
-- DEMI : la même carte, glissée dans une fenêtre haute (moitié d'écran) et coupée à ses bords. {dx, y1, y2, si = conditions} en mètres
local n, NIVEAU, PREF = 0, 8, VUE and "V"..VUE.n.."_" or ""
local SIX = DEMI and DEMI.si or ECRAN == "ECRAN_4" and {{"FEN_4", -0.5, 1.5}} or {} -- carte entière : cachée quand des fenêtres prennent tout l'écran
local function poser(e, o)
	n = n + 1
	e.name = PREF..(o.nom or ("NAV_"..n))
	e.h_clip_relation = o.decoupe or h_clip_relations.COMPARE
	e.level = NIVEAU -- 8 : le même que le fond (commun_base.lua), sinon rien ne se voit
	e.use_mipfilter = true
	e.additive_alpha = false
	e.collimated = false
	if o.parent then e.parent_element = o.parent.name end
	if DEMI and not o.parent then e.init_pos = {(o.x or 0) + DEMI.dx, o.y or 0, 0}
	elseif o.x or o.y then e.init_pos = {o.x or 0, o.y or 0, 0} end
	if o.rot then e.init_rot = {o.rot, 0, 0} end
	local p, c = {}, {}
	for _, v in ipairs(o.p or {}) do p[#p + 1] = v end
	for _, v in ipairs(o.c or {}) do c[#c + 1] = v end
	p[#p + 1] = "ALIM_"..ECRAN -- écran noir sans courant
	c[#c + 1] = {"parameter_in_range", #p - 1, 0.5, 1.5}
	if VUE then p[#p + 1] = VUE[1] c[#c + 1] = {"parameter_in_range", #p - 1, VUE[2], VUE[3]} end
	for _, s in ipairs(SIX) do p[#p + 1] = s[1] c[#c + 1] = {"parameter_in_range", #p - 1, s[2], s[3]} end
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

-- texte posé sur la carte : bordé de noir, lisible sur toutes les couleurs du fond. o est refait à chaque fois : la pose le garde
local function texte_carte(coul, taille, ancre, v, o)
	local m = 0.00042
	local function copie(dx, dy) local q = {} for k, x in pairs(o) do q[k] = x end q.c = {} for i, x in ipairs(o.c or {}) do q.c[i] = x end q.x, q.y = (o.x or 0) + dx, (o.y or 0) + dy return q end
	for _, d in ipairs({{-m, -m}, {m, -m}, {-m, m}, {m, m}}) do texte("noir", taille, ancre, v, copie(d[1], d[2])) end
	return texte(coul, taille, ancre, v, copie(0, 0))
end
-- ---------------------------------------------------------------- carte
local av = {x = CARTE.x, y = CARTE.y}
-- fond : cartes aéronautiques du jeu, coupées au cadre
local X1, X2, Y1, Y2 = CARTE.x1, CARTE.x2, CARTE.y1, CARTE.y2
if DEMI then X1, X2, Y1, Y2 = -(DEMI.l or DALLE.l / 2) - DEMI.dx + DEMI.cx, (DEMI.l or DALLE.l / 2) - DEMI.dx + DEMI.cx, DEMI.y1, DEMI.y2 end
if ECRAN == "ECRAN_4" or DEMI then
	dofile(LockOn_Options.script_path.."Ecrans/carte_fond.lua")
	function MASQUE_NAV(relation)
		local e = CreateElement "ceMeshPoly"
		e.primitivetype, e.material, e.isvisible = "triangles", M.noir, false
		e.vertices, e.indices = {{X1, Y2}, {X2, Y2}, {X2, Y1}, {X1, Y1}}, {0, 1, 2, 0, 2, 3}
		poser(e, {decoupe = relation})
	end
	MASQUE_NAV(h_clip_relations.INCREASE_IF_LEVEL)
	NIVEAU = 9
	if DEMI then rect("noir", X1, Y1, X2, Y2) end
	FOND_CARTE({poser = function(e, x, y, dans, p, c) return poser(e, {x = x, y = y, parent = dans, p = p, c = c}) end, x = av.x, y = av.y, r = CARTE.rayon, portees = PORTEES, portee = "NAV_PORTEE", force = "NAV_FOND_L", cap = "CARTE_R", loin = 1.9, teinte = {132, 140, 128, 255}}) -- couleurs du relief presque naturelles
	dofile(LockOn_Options.script_path.."Ecrans/relief_dessin.lua")
	RELIEF_PLAT(function(e, x, y, dans, p, c) return poser(e, {x = x, y = y, parent = dans, p = p, c = c}) end, av.x, av.y, 1)
	if not DEMI then MASQUE_NAV(h_clip_relations.DECREASE_IF_LEVEL) NIVEAU = 8 end -- moitié d'écran : tout reste coupé, jusqu'à la fin
end
cercle("blanc", CARTE.rayon / 2, 0.0004, {x = av.x, y = av.y})
cercle("blanc", CARTE.rayon, 0.0007, {x = av.x, y = av.y})
local rose = groupe({nom = "NAV_rose", x = av.x, y = av.y, p = {"NAV_CAP"}, c = {{"rotate_using_parameter", 0, 1}}})
for a = 0, 355, 5 do
	local l = a % 30 == 0 and 0.0050 or a % 10 == 0 and 0.0038 or 0.0022
	rect("blanc", -0.0003, CARTE.rayon - l, 0.0003, CARTE.rayon, {parent = rose, rot = -a})
	if a % 30 == 0 then
		local g = groupe({nom = "NAV_rose_"..a, parent = rose, rot = -a})
		texte_carte("blanc", 0.0050, "Center", ({[0] = "N", [90] = "E", [180] = "S", [270] = "W"})[a] or tostring(a / 10), {parent = g, y = CARTE.rayon - 0.0092})
	end
end
-- zones, lignes et textes dessinés dans l'éditeur de mission (Systems/dessins.lua)
for c, n in ipairs({30, 30, 20, 20, 24}) do
	local coul = C[({"bleu", "rouge", "vert", "ambre", "gris"})[c]] -- le blanc devient gris : le blanc est à la route
	for k = 1, n do
		local e, P = CreateElement "ceSimpleLineObject", "EOP7_D"..c.."_"..k
		e.material = MakeMaterial(nil, coul)
		e.width = 0.0005
		e.vertices = {{0, 0}, {0, 0.001}}
		e.tex_params = {{0, 0}, {1, 0}, {1, 1}}
		poser(e, {x = av.x, y = av.y, p = {P, P.."X1", P.."Y1", P.."X2", P.."Y2"}, c = {{"parameter_in_range", 0, 0.5, 1.5}, {"line_object_set_point_using_parameters", 0, 1, 2, 1, 1}, {"line_object_set_point_using_parameters", 1, 3, 4, 1, 1}}})
	end
end
for k = 1, 10 do
	local P = "EOP7_DT"..k
	local g = groupe({nom = "NAV_dessin_"..k, x = av.x, y = av.y, p = {P, P.."X", P.."Y"}, c = {{"parameter_in_range", 0, 0.5, 5.5}, {"move_left_right_using_parameter", 1, 1}, {"move_up_down_using_parameter", 2, 1}}})
	texte_carte("gris", 0.0040, "Center", nil, {parent = g, f = "%s", p = {P.."T", P}, c = {{"parameter_in_range", 1, 0.5, 5.5}}})
end
-- route de la mission
for i = 1, CARTE.points do
	for k, coul in ipairs({"noir", "noir", "blanc", "mag"}) do -- d'abord un trait noir plus large : la route se détache du relief
		local j = (k - 1) % 2 + 1
		local e = CreateElement "ceSimpleLineObject"
		e.material = MakeMaterial(nil, C[coul])
		e.width = (j == 1 and 0.0009 or 0.0014) + (k < 3 and 0.0009 or 0)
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
		texte_carte(coul, 0.0046, "Left", nil, {parent = g, x = 0.0048, y = 0.0030, f = "%s", p = {"NAV_PT_NOM"..i, "NAV_PT"..i}, c = {{"parameter_in_range", 1, j - 0.5, j + 0.5}}})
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

local function bouton_fond(x, y) for i = 0, #NOMS_FONDS do texte("cyan", 0.0044, "Center", NOMS_FONDS[i], {x = x, y = y, p = {"NAV_FOND"}, c = {{"parameter_in_range", 0, i - 0.5, i + 0.5}}}) end end -- bouton du fond de carte
if DEMI then -- moitié d'écran : cap, point suivant, portée et vitesses posés sur la carte
	local g, d, h, b = X1 + 0.0030, X2 - 0.0030, Y2, Y1
	rect("plaque", X1, h - 0.0270, X2, h)
	texte("mag", 0.0062, "Left", nil, {x = g, y = h - 0.0075, f = "%s", p = {"NAV_NOM", "NAV_POINT"}, c = {{"parameter_in_range", 1, 0.5, 1.5}}})
	texte("mag", 0.0052, "Left", nil, {x = g, y = h - 0.0195, f = "%.1f NM", p = {"NAV_DIST", "NAV_POINT"}, c = {{"parameter_in_range", 1, 0.5, 1.5}}})
	texte("mag", 0.0052, "Center", nil, {x = (X1 + X2) / 2, y = h - 0.0195, f = "ETE %s", p = {"NAV_TEMPS", "NAV_POINT"}, c = {{"parameter_in_range", 1, 0.5, 1.5}}})
	rect("haut", d - 0.0390, h - 0.0250, d + 0.0010, h - 0.0020) cadre("cyan", d - 0.0390, h - 0.0250, d + 0.0010, h - 0.0020)
	texte("blanc", 0.0044, "Center", "RANGE", {x = d - 0.0190, y = h - 0.0075}) texte("cyan", 0.0056, "Center", nil, {x = d - 0.0190, y = h - 0.0180, f = "%.0f NM", p = {"NAV_PORTEE"}})
	rect("haut", d - 0.0390, h - 0.0400, d + 0.0010, h - 0.0275) cadre("cyan", d - 0.0390, h - 0.0400, d + 0.0010, h - 0.0275) bouton_fond(d - 0.0190, h - 0.0338)
	for _, q in ipairs({{-0.0555, "ZOOM -"}, {-0.0260, "ZOOM +"}}) do -- portée plus grande, plus petite
		rect("haut", d + q[1], h - 0.0555, d + q[1] + 0.0270, h - 0.0425) cadre("cyan", d + q[1], h - 0.0555, d + q[1] + 0.0270, h - 0.0425)
		texte("blanc", 0.0044, "Center", q[2], {x = d + q[1] + 0.0135, y = h - 0.0490})
	end
	forme("blanc", {{av.x, CARTE.y + CARTE.rayon + 0.0004}, {av.x + 0.0026, CARTE.y + CARTE.rayon + 0.0054}, {av.x - 0.0026, CARTE.y + CARTE.rayon + 0.0054}})
	rect("plaque", X1, b, X2, b + 0.0120)
	texte("blanc", 0.0050, "Left", nil, {x = g, y = b + 0.0060, f = "GS %.0f", p = {"NAV_SOL"}}) texte("vert", 0.0060, "Center", nil, {x = (X1 + X2) / 2, y = b + 0.0060, f = "HDG %03.0f", p = {"NAV_CAP_TXT"}}) texte("blanc", 0.0050, "Right", nil, {x = d, y = b + 0.0060, f = "TAS %.0f", p = {"NAV_VRAIE"}})
	MASQUE_NAV(h_clip_relations.DECREASE_IF_LEVEL)
	return
end
-- ---------------------------------------------------------------- caches autour de la carte, puis bandeau et colonne
local B = 0.0945
rect("haut", -DALLE.l, B, DALLE.l, DALLE.h)
rect("trait", -DALLE.l, B - 0.0004, DALLE.l, B)
texte("blanc", 0.0062, "Left", "NAVIGATION", {x = -0.1480, y = 0.1045})
-- cap, au-dessus de l'index
rect("noir", av.x - 0.0120, 0.0740, av.x + 0.0120, 0.0850)
cadre("blanc", av.x - 0.0120, 0.0740, av.x + 0.0120, 0.0850)
texte("vert", 0.0076, "Center", nil, {x = av.x, y = 0.0795, f = "%03.0f", p = {"NAV_CAP_TXT"}})
do -- plus aucune centrale ne donne le cap : drapeau rouge
	local function vu() return {p = {"S_CAP_OK"}, c = {{"parameter_in_range", 0, -0.5, 0.5}}} end
	rect("noir", av.x - 0.0120, 0.0740, av.x + 0.0120, 0.0850, vu()) cadre("rouge", av.x - 0.0120, 0.0740, av.x + 0.0120, 0.0850, vu())
	local o = vu() o.x, o.y = av.x, 0.0795 texte("rouge", 0.0076, "Center", "HDG", o)
end
rect("plaque", CARTE.x1, 0.0720, CARTE.x1 + 0.0290, 0.0920)
-- radar météo : mode, site de l'antenne et gain choisis au pylône (réglages seulement, pas d'échos)
for i, m in ipairs({{"WX OFF", "gris"}, {"WX STBY", "cyan"}, {"WX TEST", "ambre"}, {"WX", "vert"}, {"WX+TURB", "vert"}, {"WX STBY", "cyan"}}) do
	texte(m[2], 0.0046, "Left", m[1], {x = CARTE.x1 + 0.0020, y = 0.0880, p = {"S_WXR_MODE"}, c = {{"parameter_in_range", 0, i - 1.5, i - 0.5}}})
end
texte("cyan", 0.0042, "Left", nil, {x = CARTE.x1 + 0.0020, y = 0.0815, f = "TILT %+.1f", p = {"S_WXR_SITE", "S_WXR_MODE"}, c = {{"parameter_in_range", 1, 0.5, 9}}})
texte("cyan", 0.0042, "Left", nil, {x = CARTE.x1 + 0.0020, y = 0.0755, f = "GAIN %+.0f", p = {"S_WXR_GAIN", "S_WXR_MODE"}, c = {{"parameter_in_range", 1, 0.5, 9}}})
forme("blanc", {{av.x, 0.0640}, {av.x + 0.0030, 0.0700}, {av.x - 0.0030, 0.0700}})
texte("blanc", 0.0050, "Right", "RANGE", {x = 0.0350, y = 0.1045})
texte("cyan", 0.0056, "Right", nil, {x = 0.0660, y = 0.1045, f = "%.0f NM", p = {"NAV_PORTEE"}})
texte("blanc", 0.0062, "Right", nil, {x = 0.1480, y = 0.1045, f = "%s", p = {"NAV_HEURE"}})

-- fond de carte : bouton (Ecrans/reglages_fenetres.lua) et légende du relief
do
	local m = DALLE.l * 2 / 1360
	local function px(x, y) return x * m - DALLE.l, DALLE.h - y * m end
	local x1, y2 = px(6, 896) local x2, y1 = px(198, 948)
	rect("haut", x1, y1, x2, y2) cadre("cyan", x1, y1, x2, y2) bouton_fond((x1 + x2) / 2, (y1 + y2) / 2)
	local function vu() return {p = {"NAV_FOND"}, c = {{"parameter_in_range", 0, 2.5, 3.5}}} end
	local a, b = px(6, 716) local c, d = px(150, 888)
	rect("plaque", a, d, c, b, vu())
	for i, q in ipairs({{"r1", "+2000"}, {"r2", "0"}, {"r3", "-1000"}, {"r4", "-2000"}, {"r5", "BELOW"}}) do
		local e, f = px(14, 722 + (i - 1) * 32) local g, h = px(46, 750 + (i - 1) * 32)
		rect(q[1], e, h, g, f, vu())
		local o = vu() o.x, o.y = g + 0.0018, (f + h) / 2 texte("blanc", 0.0040, "Left", q[2], o)
	end
end
-- ligne de saisie du FMS, montrée dès qu'on tape
do
	local vu = {{"parameter_in_range", 1, 0.5, 1.5}}
	rect("noir", CARTE.x1, CARTE.y1, 0.0680, CARTE.y1 + 0.0130, {p = {"FMS_VU"}, c = {{"parameter_in_range", 0, 0.5, 1.5}}})
	rect("cyan", CARTE.x1, CARTE.y1 + 0.0126, 0.0680, CARTE.y1 + 0.0130, {p = {"FMS_VU"}, c = {{"parameter_in_range", 0, 0.5, 1.5}}})
	texte("cyan", 0.0058, "Left", nil, {x = CARTE.x1 + 0.0030, y = CARTE.y1 + 0.0062, f = "%s", p = {"FMS_SAISIE", "FMS_VU"}, c = vu})
	texte("mag", 0.0052, "Right", nil, {x = 0.0650, y = CARTE.y1 + 0.0062, f = "%s", p = {"FMS_MSG", "FMS_VU"}, c = {{"parameter_in_range", 1, 0.5, 1.5}}})
end

local X1, X2 = 0.0705, 0.1510
rect("noir", X1 - 0.0015, -DALLE.h, DALLE.l, 0.0940) -- colonne opaque : le relief ne passe pas entre les encadrés
local function bloc(titre, y1, y2)
	rect("plaque", X1, y1, X2, y2) cadre("bleu", X1, y1, X2, y2)
	texte("blanc", 0.0042, "Left", titre, {x = X1 + 0.0030, y = y2 - 0.0052})
end
local function ligne(y, titre, coul, f, p, vu)
	texte("blanc", 0.0044, "Left", titre, {x = X1 + 0.0030, y = y})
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
