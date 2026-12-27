-- EICAS : moteurs, alertes, configuration, carburant, résumé des circuits.
DALLE_L, DALLE_H, LARGEUR = 0.307, 0.23, 1360
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
local ANG, A0, A1 = 260, -130, 130
local function part(v, maxi) return A0 + ANG * v / maxi end
local function cadran(x, y, r, p, valeur, f, maxi, alerte, rouge, o)
	ARC("blanc", x, y, r, A0, part(alerte, maxi), 5)
	ARC("ambre", x, y, r, part(alerte, maxi), part(rouge, maxi), 7)
	ARC("rouge", x, y, r, part(rouge, maxi), A1, 9)
	REPERE(x, y, {angle = -A0}, function()
		if o.max then REPERE(0, 0, {rot = {o.max, 1}}, function() RECT("vert", -3, -r - 20, 6, 24) end) end
		if o.cde then SI(o.cde_vu, 0.5, 1.5, function() REPERE(0, 0, {rot = {o.cde, 1}}, function() POLY("cyan", {{0, -r + 2}, {-9, -r - 16}, {9, -r - 16}}) end) end) end
		REPERE(0, 0, {rot = {p, 1}}, function() RECT("blanc", -4, -r + 8, 8, r - 8) end)
	end)
	DISQUE("blanc", x, y, 9)
	BOITE("noir", "gris", x + 2, y + 50, r + 30, 50, 2)
	VALC({{"vert", -9, alerte}, {"ambre", alerte, rouge}, {"rouge", rouge, 9999}}, x + r + 24, y + 76, 42, "d", f, valeur)
end
PAGE(function()
	for _, m in ipairs({{172, "_G"}, {508, "_D"}}) do
		local x, c = m[1], m[2]
		cadran(x, 158, 104, "E_N1"..c, "S_N1"..c, "%.1f", 110, 100.5, 103, {max = "E_N1_MAX", cde = "E_N1C"..c, cde_vu = "S_MARCHE"..c})
		cadran(x, 400, 104, "E_ITT"..c, "S_ITT"..c, "%.0f", 1000, 850, 900, {})
		SI("S_INV"..c, 0.05, 0.95, function() BOITE("noir", "ambre", x - 44, 30, 88, 38, 3) TEXTE("ambre", x, 49, 30, "m", "REV") end)
		SI("S_INV"..c, 0.95, 1.05, function() BOITE("noir", "vert", x - 44, 30, 88, 38, 3) TEXTE("vert", x, 49, 30, "m", "REV") end)
		SI("S_DEM"..c, 0.5, 1.5, function() TEXTE("cyan", x - 60, 236, 28, "m", "START") end)
		SI("S_FEU"..c, 0.5, 1.5, function() RECT("rouge", x - 64, 128, 128, 48) TEXTE("blanc", x, 152, 38, "m", "FIRE") end)
		SI("S_MARCHE"..c, -0.5, 0.5, function() TEXTE("ambre", x - 60, 270, 28, "m", "OFF") end)
	end
	TEXTE("gris", 340, 64, 28, "m", "N1 %") TEXTE("gris", 340, 306, 28, "m", "ITT C")
	VAL("cyan", 340, 98, 30, "m", "%.1f", "S_N1_MAX")
	VAL("vert", 340, 24, 30, "m", "%s", "S_FMA_AT")
	for i, l in ipairs({{"N2 %", "S_N2", "%.1f", 99, 102}, {"FF KG/H", "S_FF", "%.0f", 9000, 9999}, {"OIL C", "S_HUILE_T", "%.0f", 130, 150}, {"OIL PSI", "S_HUILE_P", "%.0f", 90, 110}, {"VIB", "S_VIB", "%.1f", 1.4, 3}}) do
		local y = 540 + i * 44
		TEXTE("gris", 340, y, 26, "m", l[1])
		for _, m in ipairs({{215, "_G"}, {545, "_D"}}) do VALC({{"vert", -999, l[4]}, {"ambre", l[4], l[5]}, {"rouge", l[5], 99999}}, m[1], y, 34, "d", l[3], l[2]..m[2]) end
	end
	-- carburant : ailes, centre, arrière
	BLOC(24, 792, 632, 206, "FUEL KG")
	VALC({{"ambre", -1, 1500}, {"vert", 1500, 99999}}, 636, 813, 32, "d", "TOTAL %.0f", "S_CARB")
	for i, t in ipairs({{"LEFT", 130}, {"RIGHT", 550}, {"CENTER", 340}, {"AFT", 340}}) do
		local y = i == 4 and 914 or 846
		TEXTE("gris", t[2], y, 23, "m", t[1]) VAL("vert", t[2], y + 32, 34, "m", "%.0f", "S_CARB"..i)
	end
	TEXTE("gris", 48, 972, 23, "g", "GW") VAL("blanc", 96, 972, 28, "g", "%.0f", "S_MASSE")
	TEXTE("gris", 412, 972, 23, "g", "ENDUR") VAL("blanc", 636, 972, 28, "d", "%.1f H", "S_AUTONOMIE")
	RECT("trait", 680, 20, 3, 980)

	-- alertes
	BOITE("pan", "trait", 704, 20, 632, 548, 2)
	for i = 1, 14 do
		local y, n, t = 42 + (i - 1) * 38, "CAS_N"..i, "CAS_T"..i
		RECT("rgf", 708, y - 17, 624, 35, {si = {{n, 3.5, 4.5}}, p = {n}, c = {{"parameter_in_range", 0, 3.5, 4.5}}})
		for _, c in ipairs({{"rouge", 4}, {"ambre", 3}, {"cyan", 2}, {"blanc", 1}}) do VAL(c[1], 724, y, 32, "g", "%s", t, {si = {{n, c[2] - 0.5, c[2] + 0.5}}}) end
	end
	SI("CAS_PAGE", 1.5, 9, function()
		SI("S_SUIVI", -0.5, 0.5, function() VAL("blanc", 1322, 548, 26, "d", "PAGE %.0f", "CAS_PAGE") end)
		SI("S_SUIVI", 0.5, 1.5, function() VAL("blanc", 1322, 384, 26, "d", "PAGE %.0f", "CAS_PAGE") end)
	end)

	-- suivi du démarrage : APU et décompte des trois centrales. Le modèle de vol libère les lignes 11 à 14 de la liste (S_SUIVI)
	SI("S_SUIVI", 0.5, 1.5, function()
		BOITE("fond", "cyan", 712, 404, 616, 156, 2)
		TEXTE("blanc", 726, 428, 28, "g", "APU")
		ETAT(800, 428, 28, "g", "S_APU_PHASE", {{"OFF", "gris", -0.5, 0.5}, {"AVAILABLE", "vert", 1.5, 2.5}, {"SHUTDOWN", "blanc", 2.5, 3.5}, {"FAIL", "ambre", 3.5, 4.5}})
		SI("S_APU_PHASE", 0.5, 1.5, function() VAL("cyan", 800, 428, 28, "g", "START %.0f S", "S_APU_RESTE") end)
		VALC({{"cyan", -1, 95}, {"vert", 95, 101}}, 1140, 428, 30, "d", "%.0f %%", "S_APU")
		VALC({{"vert", -99, 700}, {"ambre", 700, 750}, {"rouge", 750, 9999}}, 1316, 428, 30, "d", "%.0f C", "S_APU_EGT")
		BARRE("cyan", 726, 448, 588, 14, "S_APU", 100)
		for i = 1, 3 do
			local x, p, m = 726 + (i - 1) * 200, "S_IRS"..i, "S_IRS_RESTE"..i
			TEXTE("blanc", x, 490, 28, "g", "IRS "..i)
			ETAT(x + 188, 490, 26, "d", "S_IRS_MODE"..i, {{"OFF", "gris", -0.5, 0.5}, {"NAV", "cyan", 0.5, 1.5}, {"ATT", "vert", 1.5, 2.5}})
			BOITE("noir", "trait", x, 508, 188, 44, 2)
			SI(p, 0.5, 2.5, function() VAL("blanc", x + 94, 531, 38, "m", "%.0f S", m) end)
			ETAT(x + 94, 531, 30, "m", p, {{"READY", "vert", 2.5, 4.5}, {"FAIL", "ambre", 4.5, 5.5}})
		end
	end)

	-- Paramètres APU dans une ligne libre, sans recouvrir une alerte.
 SI("CAS_N14", -0.5, 0.5, function()
  SI("CAS_PAGE", -0.5, 1.5, function()
   SI("S_APU", .1, 101, function() SI("S_SUIVI", -0.5, 0.5, function()
    VAL("cyan", 724, 536, 29, "g", "APU %.0f %%", "S_APU")
    VAL("blanc", 990, 536, 29, "g", "EGT %.0f C", "S_APU_EGT")
   end) end)
  end)
 end)
	-- configuration
	BLOC(704, 584, 632, 196, "CONFIGURATION")
	TEXTE("gris", 720, 646, 26, "g", "FLAPS")
	for i, a in ipairs({0, 6, 16, 30}) do
		local x = 818 + (i - 1) * 60
		CADRE("trait", x, 628, 54, 36, 2) TEXTE("gris", x + 27, 646, 26, "m", tostring(a))
		SI("S_VOLETS_CDE", a - 1, a + 1, function() BOITE("vtf", "vert", x, 628, 54, 36, 3) TEXTE("vert", x + 27, 646, 26, "m", tostring(a)) end)
	end
	BARRE("vert", 818, 674, 234, 14, "S_VOLETS", 30)
	TEXTE("gris", 720, 716, 26, "g", "STAB") VAL("vert", 890, 716, 32, "d", "%.1f", "S_STAB")
	TEXTE("gris", 910, 716, 24, "g", "SPLR") VALC({{"gris", -1, 0.03}, {"cyan", 0.03, 2}}, 1050, 716, 26, "d", "%.2f", "S_SPO_G")
	TEXTE("gris", 720, 756, 26, "g", "RUD") VAL("vert", 850, 756, 28, "d", "%.1f", "S_TRIM_L") TEXTE("gris", 910, 756, 26, "g", "AIL") VAL("vert", 1050, 756, 28, "d", "%.1f", "S_TRIM_R")
	TEXTE("gris", 1204, 644, 26, "m", "GEAR")
	for i, x in ipairs({1204, 1124, 1284}) do
		local y, p = i == 1 and 690 or 736, "S_TRAIN"..i
		SI(p, 0.99, 1.5, function() BOITE("vtf", "vert", x - 34, y - 20, 68, 40, 3) TEXTE("vert", x, y, 28, "m", "DN") end)
		SI(p, 0.01, 0.99, function() for k = 0, 4 do RECT("ambre", x - 32 + k * 14, y - 18, 7, 36) end end)
		SI(p, -1, 0.01, function() BOITE("fond", "trait", x - 34, y - 20, 68, 40, 2) TEXTE("blanc", x, y, 28, "m", "UP") end)
	end

	-- électricité, hydraulique, cabine
	BLOC(704, 792, 308, 206, "ELECTRICAL")
	for i = 1, 4 do
		local y = 822 + i * 30
		TEXTE("gris", 720, y, 25, "g", "GEN "..i)
		SI("S_GEN"..i, 0.5, 1.5, function() VAL("vert", 996, y, 27, "d", "%.0f %%", "S_CHARGE"..i) end)
		SI("S_GEN"..i, -0.5, 0.5, function() TEXTE("ambre", 996, y, 27, "d", "OFF") end)
	end
	TEXTE("gris", 720, 974, 24, "g", "BATT") VALC({{"ambre", -1, 24}, {"vert", 24, 40}}, 996, 974, 27, "d", "%.1f V", "S_BAT_V")
	BLOC(1028, 792, 308, 206, "HYD / CABIN")
	for i = 1, 3 do
		local y = 822 + i * 30
		TEXTE("gris", 1044, y, 25, "g", "SYS "..i) VALC({{"ambre", -1, 1800}, {"vert", 1800, 9999}}, 1320, y, 27, "d", "%.0f PSI", "S_HYD_P"..i)
	end
	TEXTE("gris", 1044, 944, 24, "g", "ALT") VALC({{"vert", -9999, 8500}, {"ambre", 8500, 10000}, {"rouge", 10000, 99999}}, 1320, 944, 27, "d", "%.0f FT", "S_CAB_ALT")
	TEXTE("gris", 1044, 974, 24, "g", "DIFF") VAL("vert", 1320, 974, 27, "d", "%.1f PSI", "S_CAB_DP")
end)
