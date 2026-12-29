-- Fenêtres des écrans avant : une partie d'un grand écran montre un système au choix. Places : Ecrans/reglages_fenetres.lua ; clics : Systems/fenetres.lua.
DALLE_L, DALLE_H, LARGEUR, SANS_FOND = 0.307, 0.23, 1360, true
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
SANS_FOND = nil
local F = dofile(LockOn_Options.script_path.."Ecrans/reglages_fenetres.lua")
local E = tonumber(ECRAN:match("%d$"))
local W, D = F.ECRANS[E], "FEN_"..E
local VERT = {{"vert", -1e9, 1e9}}
local function est(p, n, f) SI(p, n - 0.5, n + 0.5, f) end
local ON, NORMAL = {{"ON", "vert", 0.5, 1e9}, {"OFF", "blanc", -1e9, 0.5}}, {{"NORMAL", "vert", 0.5, 1e9}, {"OFF", "ambre", -1e9, 0.5}}
-- Une vue est une liste de lignes, réparties sur la hauteur de la fenêtre :
--   {"TITRE", format, paramètre, zones}  une valeur ; {"TITRE", format, {p1, p2, …}, zones}  plusieurs ; {"TITRE", cas = …, p}  un état ; fonction (x, y, l, t)  dessin libre
local ALT_CAB = {{"vert", -9999, 8500}, {"ambre", 8500, 10000}, {"rouge", 10000, 1e9}}
local HYD = {{"ambre", -1, 1800}, {"vert", 1800, 1e9}}
local function moteur(titre, f, p, z) return {titre, f, {p.."_G", p.."_D"}, z} end
local function gen(a, b) return function(x, y, l, t)
	TEXTE("gris", x, y, t * 0.8, "g", "GEN "..a.." / "..b)
	for i, g in ipairs({a, b}) do
		local bx = x + l * (i == 1 and 0.74 or 1)
		SI("S_GEN"..g, 0.5, 1.5, function() VAL("vert", bx, y, t, "d", "%.0f %%", "S_CHARGE"..g) end)
		SI("S_GEN"..g, -0.5, 0.5, function() TEXTE("ambre", bx, y, t * 0.9, "d", "OFF") end)
	end
end end
local function points(n) return function(x, y, l, t)
	for k, coul in ipairs({"blanc", "mag"}) do est("FPL_"..n, k, function()
		VAL(coul, x, y, t, "g", "%s", "FPL_NOM"..n) VAL(coul, x + l * 0.72, y, t, "d", "%03.0f", "FPL_CAP"..n) VAL(coul, x + l, y, t, "d", "%.0f", "FPL_NM"..n)
	end) end
end end
local COUL_ID = {"ambre", "cyan", "rouge", "vert"} -- inconnue, amie, ennemie, neutre
local function piste(n) return function(x, y, l, t)
	for k, coul in ipairs(COUL_ID) do est("FEN_P"..n, k, function()
		VAL(coul, x, y, t, "g", "%s", "FEN_PT"..n) VAL(coul, x + l * 0.60, y, t, "d", "%03.0f", "FEN_PC"..n) VAL(coul, x + l * 0.79, y, t, "d", "%.0f", "FEN_PD"..n) VAL(coul, x + l, y, t, "d", "%.0f", "FEN_PA"..n)
	end) end
end end
local function titres(...)
	local q = {...}
	return function(x, y, l, t) for i, v in ipairs(q) do TEXTE("gris", x + l * v[2], y, t * 0.72, i == 1 and "g" or "d", v[1]) end end
end
local function vide(p, texte) return function(x, y, l, t) est(p, 0, function() TEXTE("gris", x + l / 2, y, t * 0.9, "m", texte) end) end end
local AIR = {titres({"TRACK", 0}, {"BRG", 0.60}, {"NM", 0.79}, {"FL", 1})}
local PLAN = {titres({"WAYPOINT", 0}, {"CRS", 0.72}, {"NM", 1})}
local VUES = {
	{titres({"", 0}, {"LEFT", 0.74}, {"RIGHT", 1}),
		moteur("N1 %", "%.1f", "S_N1", {{"vert", -9, 100.5}, {"ambre", 100.5, 103}, {"rouge", 103, 1e9}}), moteur("ITT C", "%.0f", "S_ITT", {{"vert", -99, 850}, {"ambre", 850, 900}, {"rouge", 900, 1e9}}), moteur("N2 %", "%.1f", "S_N2", {{"vert", -9, 99}, {"ambre", 99, 102}, {"rouge", 102, 1e9}}),
		moteur("FF KG/H", "%.0f", "S_FF"), moteur("OIL PSI", "%.0f", "S_HUILE_P"), moteur("VIB", "%.1f", "S_VIB", {{"vert", -9, 1.4}, {"ambre", 1.4, 3}, {"rouge", 3, 1e9}})},
	{{"TOTAL KG", "%.0f", "S_CARB", {{"ambre", -1, 1500}, {"vert", 1500, 1e9}}}, {"L / R WING", "%.0f", {"S_CARB1", "S_CARB2"}}, {"CENTER / AFT", "%.0f", {"S_CARB3", "S_CARB4"}}, {"FLOW KG/H", "%.0f", "S_CONSO"}, {"ENDURANCE H", "%.1f", "S_AUTONOMIE"}, {"WEIGHT KG", "%.0f", "S_MASSE", {{"vert", -1, 45360}, {"rouge", 45360, 1e9}}}},
	{gen(1, 2), gen(3, 4), {"AC / DC ESS", cas = NORMAL, {"S_AC_SEC", "S_DC_SEC"}}, {"BATTERY V", "%.1f", "S_BAT_V", {{"ambre", -1, 24}, {"vert", 24, 1e9}}}, {"APU GEN", cas = ON, "S_GEN_APU"}, {"MISSION PWR", cas = ON, "ALIM_MISSION"}},
	{{"SYS 1 PSI", "%.0f", "S_HYD_P1", HYD}, {"SYS 2 PSI", "%.0f", "S_HYD_P2", HYD}, {"SYS 3 PSI", "%.0f", "S_HYD_P3", HYD}, {"QTY % 1 2 3", "%.0f", {"S_HYD_Q1", "S_HYD_Q2", "S_HYD_Q3"}, {{"ambre", -1, 40}, {"vert", 40, 1e9}}}, {"RAT", cas = {{"DEPLOYED", "ambre", 0.95, 1e9}, {"STOWED", "vert", -1e9, 0.95}}, "S_RAT"}, {"PARK BRAKE", cas = {{"SET", "ambre", 0.5, 1e9}, {"OFF", "vert", -1e9, 0.5}}, "CDE_FREIN_PARC"}},
	{{"CABIN ALT FT", "%.0f", "S_CAB_ALT", ALT_CAB}, {"RATE FPM", "%.0f", "S_CAB_VS"}, {"DIFF PSI", "%.1f", "S_CAB_DP"}, {"PACKS L / R", cas = ON, {"S_PACK_G", "S_PACK_D"}}, {"COCKPIT C", "%.0f", "S_TEMP_POSTE"}, {"MISSION C", "%.0f", "S_TEMP_MISSION"}},
	{{"FLAPS", "%.0f", "S_VOLETS"}, {"SELECTED", "%.0f", "S_VOLETS_CDE", {{"cyan", -1e9, 1e9}}}, {"STAB TRIM", "%.1f", "S_STAB"}, {"RUD / AIL TRIM", "%.1f", {"S_TRIM_L", "S_TRIM_R"}},
		{"SPOILERS", cas = {{"RETRACTED", "vert", -1, 0.03}, {"EXTENDED", "cyan", 0.03, 2}}, "S_SPO_G"}, {"GEAR L N R", cas = {{"DN", "vert", 0.99, 2}, {"- -", "ambre", 0.01, 0.99}, {"UP", "blanc", -1, 0.01}}, {"S_TRAIN2", "S_TRAIN1", "S_TRAIN3"}}},
	{{"TAS / GS KT", "%.0f", {"S_TAS", "S_SOL"}}, {"MACH", "%.3f", "S_MACH"}, {"WIND", "%03.0f", "S_VENT_DE"}, {"WIND KT", "%.0f", "S_VENT"}, {"SAT / TAT C", "%.0f", {"S_SAT", "S_TAT"}}, {"VREF KT", "%.0f", "S_VREF"}},
	PLAN, AIR,
	{{"MODE", cas = {{"OFF", "gris", -0.5, 0.5}, {"MAN", "blanc", 0.5, 1.5}, {"SEMI", "cyan", 1.5, 2.5}, {"AUTO", "vert", 2.5, 3.5}}, "CM_MODE"}, {"FLARES", "%.0f", "CM_LEURRES", {{"rouge", -1, 0.5}, {"vert", 0.5, 1e9}}}, {"CHAFF", "%.0f", "CM_PAILLETTES", {{"rouge", -1, 0.5}, {"vert", 0.5, 1e9}}}, {"JAMMER", cas = {{"OFF", "gris", -1, 0.5}, {"ON", "vert", 0.5, 2}}, "CM_BROUILLEUR"},
		function(x, y, l, t)
			SI("CM_ALERTE", 0.5, 2.5, function() RECT("rouge", x - 8, y - t * 0.75, l + 16, t * 1.5) VAL("blanc", x + l / 2, y, t * 0.9, "m", "%s", "CM_ALERTE_T") end)
			SI("CM_ALERTE", -0.5, 0.5, function() est("CM_VERROU", 1, function() VAL("ambre", x + l / 2, y, t * 0.9, "m", "%s", "CM_VERROU_T") end) est("CM_VERROU", 0, function() TEXTE("gris", x + l / 2, y, t * 0.8, "m", "NO THREAT") end) end)
		end},
}
-- lignes : autant que la hauteur en montre ; les listes longues s'arrêtent où la fenêtre finit
local function vue(n, x, y, l, h)
	local v, grand = VUES[n], h > 330 and F.PISTES or 6
	if not v then return end -- MAP : Ecrans/navigation.lua
	if v == PLAN then for i = #v, grand do v[i + 1] = points(i) end
	elseif v == AIR then for i = #v, grand do v[i + 1] = piste(i) end end
	local nb = (v == PLAN or v == AIR) and grand + 1 or #v
	local haut = h > 800 -- moitié d'écran : lignes plus grandes
	local pas = math.min(haut and 100 or 66, h / nb)
	local t = math.min(l < 500 and 30 or haut and 46 or 38, pas * 0.74)
	for i = 1, nb do
		local q, cy = v[i], y + (i - 0.5) * pas
		if type(q) == "function" then q(x, cy, l, t)
		else
			TEXTE("gris", x, cy, t * 0.8, "g", q[1])
			local p = q.cas and q[2] or q[3]
			if type(p) ~= "table" then p = {p} end
			for k, nom in ipairs(p) do
				local bx = x + l * (1 - (#p - k) * (#p == 3 and 0.18 or 0.26))
				if q.cas then ETAT(bx, cy, t * 0.92, "d", nom, q.cas) else VALC(q[4] or VERT, bx, cy, t, "d", q[2], nom) end
			end
		end
	end
	if n == 9 then vide("FEN_PN", "NO TRACK")(x, y + 1.6 * pas, l, t) elseif n == 8 then vide("FPL_1", "NO FLIGHT PLAN")(x, y + 1.6 * pas, l, t) end
end
local function fleche(x, y, s) POLY("cyan", {{x + s * 13, y}, {x - s * 9, y - 15}, {x - s * 9, y + 15}}) end
local function fenetre(q)
	local n, x, y, l, h, ht = unpack(q)
	local p, m = D.."_"..n, 8
	RECT("fond", x, y, l, E == 4 and h or 1020 - y) BOITE("pan", "trait", x + m / 2, y + m / 2, l - m, h - m, 2) RECT("pan2", x + m / 2 + 2, y + m / 2 + 2, l - m - 4, ht - m / 2 - 2)
	local cy = y + ht / 2 + 2
	for k = 1, F.nombre(q) do local titre = F.VUES[k] est(p, k, function() TEXTE("blanc", x + l / 2, cy, l < 500 and 28 or 32, "m", titre) vue(k, x + 22, y + ht + 4, l - 44, h - ht - m - 4) end) end
	SI(p, 0.5, 99, function()
		fleche(x + 36, cy, -1) fleche(x + l - 36, cy, 1)
		for i = 1, q.titre or 0 do local b = F.TITRE[i] BOITE("choix", "cyan", x + b[2], y + 8, b[3] - b[2], ht - 12, 2) TEXTE("blanc", x + (b[2] + b[3]) / 2, cy, 24, "m", b[1]) end
	end)
	est(p, 0, function() -- liste de choix
		for _, b in ipairs(F.choix(l)) do BOITE("choix", "cyan", x + b[2] + 6, y + 8, b[3] - b[2] - 12, ht - 10, 2) TEXTE("blanc", x + (b[2] + b[3]) / 2, cy, 27, "m", b[1]) end
		local nr = F.rangees(q)
		local pas = (h - ht - m) / nr
		for k = 1, F.nombre(q) do
			local titre, bx, by = F.VUES[k], x + (k > nr and l / 2 or 0) + 8, y + ht + (k - 1) % nr * pas + 4
			BOITE("fond", "trait", bx, by, l / 2 - 16, pas - 8, 2) TEXTE("blanc", bx + l / 4 - 8, by + pas / 2 - 3, l < 500 and 22 or 29, "m", titre)
		end
	end)
end
local function bouton(b)
	if b.geste == "FOND" then return end
	if b.geste == "3D" then -- fond de l'horizon : relief ou couleurs unies
		BOITE("pan2", "cyan", b.x, b.y, b.l, b.h, 2)
		for v, c in pairs({[0] = "blanc", [1] = "vert"}) do SI("PFD_FOND_"..E, v - 0.5, v + 0.5, function() TEXTE(c, b.x + b.l / 2, b.y + b.h / 2 + 1, 24, "m", v == 1 and "3D ON" or "3D") end) end
		return
	end
	BOITE("pan2", "cyan", b.x, b.y, b.l, b.h, 2) TEXTE("blanc", b.x + b.l / 2, b.y + b.h / 2 + 1, b.l < 80 and 20 or 24, "m", b.geste) end
local function boutons(d, p) for _, b in ipairs(F.BOUTONS) do if b.e == E and b.d == d and b.p == p then bouton(b) end end end
PAGE(function()
	if FENETRES_DESSUS then SI("PAGE_BAS", 0.5, 99, function() boutons(nil, 1) end) return end -- par-dessus les pages systèmes de l'écran du bas
	local function dessin()
	for d = 1, #W do est(D, d, function()
		if E == 4 and d >= 2 then RECT("fond", 0, 960, 1360, 60) VAL("blanc", 680, 984, 34, "m", "%s", "NAV_HEURE") end
		for _, q in ipairs(W[d]) do fenetre(q) end
	end) end
	for d = 0, #W do est(D, d, function() boutons(d, E == 4 and 0 or nil) end) end
	if E ~= 4 then boutons(nil, nil) end
	end
	if E == 4 then est("PAGE_BAS", 0, dessin) else dessin() end
end)
