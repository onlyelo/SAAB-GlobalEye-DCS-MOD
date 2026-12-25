-- Mise en route d'un écran : mire de calibrage puis autotest, dessinés tant que BOOT_<écran> va de 0 à 1 (Systems/ecrans.lua).
-- Les lignes qui ont un paramètre montrent le VRAI état de l'avion ; les autres (PASS) sont un décor.
local P = "BOOT_"..ECRAN
local genre = HUD and "vth" or ECRAN:match("^ECRAN_OP") and "op" or ECRAN:match("^ECRAN_%d") and "grand" or ECRAN == "ECRAN_SECOURS" and "secours" or ECRAN:match("^AFF_PA") and "pa" or ECRAN:match("^AFF_RADIO") and "radio" or "petit"
VUE, SANS_FOND = {P, 0, 1, n = "BOOT"}, not HUD or nil
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
VUE, SANS_FOND = nil, nil
local L, H = LARGEUR, DALLE_H / K
local function de(a, b, dessin) SI(P, a, b, dessin) end
local OK, ALIGN = {"VALID", "vert", 0.5, 1e9}, {"ALIGN", "ambre", -1e9, 0.5}
local MARCHE = {{"ON", "vert", 0.5, 1e9}, {"OFF", "ambre", -1e9, 0.5}}
local HYD = {{"PRESS", "vert", 100, 1e9}, {"LOW", "ambre", -1e9, 100}}
local NOMS = {ECRAN_1 = "DISPLAY UNIT 1", ECRAN_2 = "DISPLAY UNIT 2", ECRAN_3 = "DISPLAY UNIT 3", ECRAN_4 = "DISPLAY UNIT 4"}
local VOL = function(c) return {{"PROCESSOR"}, {"MEMORY"}, {"GRAPHICS"}, {"DATA BUS A / B"}, {"AIR DATA", "S_ADC_OK_"..c, {OK, {"NO DATA", "ambre", -1e9, 0.5}}}, {"ATTITUDE", "S_ATT_OK_"..c, {OK, ALIGN}}, {"HEADING", "S_CAP_OK_"..c, {OK, ALIGN}}} end
local TESTS = {ECRAN_1 = VOL("G"), ECRAN_3 = VOL("D"),
	ECRAN_2 = {{"PROCESSOR"}, {"MEMORY"}, {"GRAPHICS"}, {"ENGINE DATA"}, {"HYDRAULIC 1", "S_HYD_P1", HYD}, {"HYDRAULIC 2", "S_HYD_P2", HYD}, {"HYDRAULIC 3", "S_HYD_P3", HYD}},
	ECRAN_4 = {{"PROCESSOR"}, {"MEMORY"}, {"GRAPHICS"}, {"NAVIGATION DATABASE"}, {"CHART DATABASE"}, {"FLIGHT PLAN"}, {"HEADING", "S_CAP_OK_G", {OK, ALIGN}}}}
local MISSION = {{"PROCESSOR"}, {"MEMORY"}, {"GRAPHICS"}, {"TRACK DATABASE"}, {"MAIN RADAR", "CDE_RADAR_MISSION", MARCHE}, {"ESM RECEIVER", "CDE_AUTOPROTECTION", MARCHE}, {"EO TURRET", "CDE_OPTRONIQUE_MISSION", MARCHE},
	{"LINK 16", "L16_ETAT", {{"OFF", "ambre", -0.5, 0.5}, {"ENTRY", "ambre", 0.5, 1.5}, {"IN NET", "vert", 1.5, 2.5}}}}
-- lignes d'autotest qui arrivent une à une : TEST, puis le résultat
local function lignes(l, x, y, w, pas, h, a, b)
	local d = (b - a) / #l
	for i, q in ipairs(l) do
		local t, yy = a + (i - 1) * d, y + (i - 1) * pas
		de(t, 1, function() TEXTE("gris", x, yy, h, "g", q[1]) RECT("pan2", x, yy + pas * 0.44, w, 2) end)
		de(t, t + d * 0.8, function() TEXTE("ambre", x + w, yy, h, "d", "TEST") end)
		de(t + d * 0.8, 1, function() if q[2] then ETAT(x + w, yy, h, "d", q[2], q[3]) else TEXTE("vert", x + w, yy, h, "d", "PASS") end end)
	end
end
-- mire : quadrillage, cercle, coins, couleurs, dégradé de gris ; une barre descend et une aiguille tourne
local function mire(a, b)
	de(a, b, function()
		local cx, cy, r, e = L / 2, H / 2, H * 0.36, math.max(2, L / 680)
		for i = 1, 15 do TRAIT("pan2", L * i / 16, 0, L * i / 16, H, e) end
		for i = 1, 11 do TRAIT("pan2", 0, H * i / 12, L, H * i / 12, e) end
		CADRE("blanc", e, e, L - 2 * e, H - 2 * e, e)
		TRAIT("blanc", cx - r * 1.15, cy, cx + r * 1.15, cy, e) TRAIT("blanc", cx, cy - r * 1.15, cx, cy + r * 1.15, e)
		CERCLE("blanc", cx, cy, r, e) CERCLE("gris", cx, cy, r / 2, e)
		for _, q in ipairs({{0.09, 0.12}, {0.91, 0.12}, {0.09, 0.88}, {0.91, 0.88}}) do CERCLE("gris", L * q[1], H * q[2], H * 0.07, e) end
		for i, c in ipairs({"blanc", "jaune", "cyan", "vert", "mag", "rouge", "bleu"}) do RECT(c, L * (0.255 + 0.07 * (i - 1)), H * 0.66, L * 0.07, H * 0.075) end
		for i, c in ipairs({"noir", "fond", "pan", "pan2", "trait", "gris", "blanc"}) do RECT(c, L * (0.255 + 0.07 * (i - 1)), H * 0.735, L * 0.07, H * 0.045) end
		REPERE(cx, cy, {rot = {P, -80}}, function() TRAIT("cyan", 0, 0, 0, -r, e * 2) end)
		REPERE(0, -H * a / (b - a), {dy = {P, H / (b - a)}}, function() RECT("cyan", 0, 0, L, e * 2) RECT("pan2", 0, -H * 0.02, L, H * 0.02) end)
		BOITE("fond", "blanc", cx - L * 0.17, H * 0.27, L * 0.34, H * 0.075, e)
		TEXTE("blanc", cx, H * 0.307, H * 0.036, "m", "GEOMETRY AND COLOUR")
	end)
end
local function curseur(b, h) for i = 0, 2 do local d = b / 3 de(i * d, (i + 0.55) * d, function() RECT("blanc", L * 0.03, H * 0.05, h * 0.6, h * 0.12) end) end end
if genre == "grand" or genre == "op" then
	local op = genre == "op"
	curseur(0.07, 60)
	mire(0.07, 0.34)
	de(0.35, 1, function()
		TEXTE("cyan", L * 0.08, H * 0.1, 58, "g", "GLOBALEYE")
		TEXTE("blanc", L * 0.92, H * 0.1, 36, "d", op and "MISSION STATION "..ECRAN:sub(-1) or NOMS[ECRAN])
		TEXTE("gris", L * 0.08, H * 0.165, 28, "g", "POWER UP SELF TEST") RECT("cyan", L * 0.08, H * 0.2, L * 0.84, 3)
		REPERE(L * 0.79, H * 0.5, {rot = {P, 60}}, function() ARC("cyan", 0, 0, H * 0.13, 0, 250, 8) end)
		REPERE(L * 0.79, H * 0.5, {rot = {P, -45}}, function() ARC("trait", 0, 0, H * 0.1, 40, 330, 8) end)
	end)
	lignes(op and MISSION or TESTS[ECRAN], L * 0.08, H * 0.28, L * 0.5, H * (op and 0.068 or 0.077), 32, 0.38, 0.92)
	de(0.35, 1, function() BARRE("cyan", L * 0.08, H * 0.88, L * 0.84, 18, P, 0.94) end)
	de(0.35, 0.94, function() TEXTE("gris", L * 0.08, H * 0.845, 28, "g", "LOADING") end)
	de(0.94, 1, function() TEXTE("vert", L * 0.08, H * 0.845, 28, "g", "SELF TEST COMPLETE") end)
elseif genre == "secours" then
	de(0.08, 0.5, function() CERCLE("blanc", L / 2, H / 2, L * 0.4, 4) TRAIT("blanc", 0, H / 2, L, H / 2, 3) TRAIT("blanc", L / 2, 0, L / 2, H, 3)
		REPERE(L / 2, H / 2, {rot = {P, -40}}, function() TRAIT("cyan", 0, 0, 0, -L * 0.4, 6) end) end)
	de(0.5, 1, function() TEXTE("blanc", L / 2, H * 0.3, 44, "m", "STANDBY") TEXTE("gris", L / 2, H * 0.45, 36, "m", "SELF TEST") BARRE("cyan", L * 0.15, H * 0.6, L * 0.7, 16, P, 0.92) end)
	de(0.92, 1, function() TEXTE("vert", L / 2, H * 0.76, 40, "m", "PASS") end)
elseif genre == "pa" then
	de(0.1, 0.7, function() TEXTE("ambre", L / 2, H / 2, 118, "m", "88888") end) de(0.75, 1, function() TEXTE("ambre", L / 2, H / 2, 112, "m", "----") end)
elseif genre == "radio" then
	de(0.1, 0.6, function() TEXTE("vert", L - 20, 145, 112, "d", "888.888") TEXTE("cyan", L - 20, 355, 104, "d", "888.888") TEXTE("blanc", 20, 40, 46, "g", "TEST") RECT("trait", 0, 225, L, 4) end)
	de(0.65, 1, function() TEXTE("gris", L / 2, H * 0.4, 60, "m", "SELF TEST") TEXTE("vert", L / 2, H * 0.62, 70, "m", "PASS") end)
elseif genre == "petit" then
	mire(0.05, 0.35)
	de(0.38, 1, function() TEXTE("blanc", L * 0.06, H * 0.13, H * 0.11, "g", "SELF TEST") RECT("cyan", L * 0.06, H * 0.22, L * 0.88, 5) end)
	lignes({{"DISPLAY"}, {"MEMORY"}, {"DATA BUS"}}, L * 0.06, H * 0.36, L * 0.88, H * 0.17, H * 0.1, 0.4, 0.9)
	de(0.38, 1, function() BARRE("cyan", L * 0.06, H * 0.85, L * 0.88, H * 0.05, P, 0.94) end)
else -- viseur : zéro au centre, milliradians ; le cadre se resserre sur l'axe, l'échelle défile
	de(0.12, 0.62, function()
		TRAIT("vert", -150, 0, -20, 0, 1.2) TRAIT("vert", 20, 0, 150, 0, 1.2) TRAIT("vert", 0, -80, 0, -20, 1.2) TRAIT("vert", 0, 20, 0, 80, 1.2) CERCLE("vert", 0, 0, 14, 1.2)
		for i = -4, 4 do if i ~= 0 then TRAIT("vert", i * 35, -5, i * 35, 5, 1.2) TRAIT("vert", -5, i * 19, 5, i * 19, 1.2) end end
		for _, q in ipairs({{-1, -1}, {1, -1}, {-1, 1}, {1, 1}}) do local x, y = q[1] * 170, q[2] * 95 TRAIT("vert", x, y, x - q[1] * 25, y, 2) TRAIT("vert", x, y, x, y - q[2] * 25, 2) end
		TEXTE("vert", 0, -94, 12, "m", "HUD ALIGNMENT")
	end)
	for i = 0, 5 do de(0.14 + i * 0.07, 0.21 + i * 0.07, function() local r = 90 - i * 14 CERCLE("vert", 0, 0, r, 1.2) end) end
	de(0.66, 1, function() TEXTE("vert", 0, -28, 14, "m", "HUD SELF TEST") CERCLE("vert", 0, 0, 5, 1.2) end)
	de(0.66, 0.85, function() TEXTE("vert", 0, 28, 13, "m", "TEST") end) de(0.85, 1, function() TEXTE("vert", 0, 28, 13, "m", "BORESIGHT OK") end)
end
vider()
