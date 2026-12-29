-- Pages systèmes de l'écran du bas, par-dessus la carte. PAGE_BAS = numéro du bouton du pylône (0 = carte).
DALLE_L, DALLE_H, LARGEUR, SANS_FOND = 0.307, 0.23, 1360, true
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
SANS_FOND = nil
local OUI, NON = {0.5, 1e9}, {-1e9, 0.5}
-- conduite ou câble : vert si le paramètre dépasse le seuil, gris sinon
local function flux(points, p, seuil)
	LIGNES("trait", points, 6)
	SI(p, seuil or 0.5, 1e9, function() LIGNES("vert", points, 6) end)
end
-- organe : cadre vert et ON s'il marche
local function organe(x, y, w, h, titre, p, o)
	o = o or {}
	local s = o.seuil or 0.5
	RECT("pan", x, y, w, h)
	SI(p, s, 1e9, function() CADRE("vert", x, y, w, h, 4) end)
	SI(p, -1e9, s, function() CADRE(o.arret or "gris", x, y, w, h, 3) end)
	TEXTE("blanc", x + w / 2, y + (o.val and 24 or h / 2 - (o.etat == false and 0 or 14)), 25, "m", titre)
	if o.val then for i, v in ipairs(o.val) do VALC(v.z or {{"vert", -1e9, 1e9}}, x + w / 2, y + 24 + i * 34, 30, "m", v[2], v[1]) end
	elseif o.etat ~= false then
		SI(p, s, 1e9, function() TEXTE("vert", x + w / 2, y + h / 2 + 18, 26, "m", o.oui or "ON") end)
		SI(p, -1e9, s, function() TEXTE(o.arret or "gris", x + w / 2, y + h / 2 + 18, 26, "m", o.non or "OFF") end)
	end
end
local function ligne(x, y, w, titre, p, f, zones, taille)
	TEXTE("gris", x, y, 27, "g", titre) VALC(zones or {{"vert", -1e9, 1e9}}, x + w, y, taille or 32, "d", f, p)
end
local function etat(x, y, w, titre, p, oui, non, cn)
	TEXTE("gris", x, y, 27, "g", titre) ETAT(x + w, y, 30, "d", p, {{oui or "ON", "vert", 0.5, 1e9}, {non or "OFF", cn or "blanc", -1e9, 0.5}})
end
local TITRES = {[16] = "NAVIGATION MAP"}
local function page(n, titre, dessin) TITRES[n] = titre SI("PAGE_BAS", n - 0.5, n + 0.5, function()
	RECT("fond", 0, 0, LARGEUR, 1020) RECT("pan2", 0, 0, LARGEUR, 54) RECT("trait", 0, 54, LARGEUR, 3)
	TEXTE("gris", 24, 28, 30, "g", "SYSTEMS") TEXTE("blanc", 190, 28, 34, "g", titre)
	VAL("blanc", 1336, 28, 34, "d", "%s", "NAV_HEURE")
	dessin()
end) end
local MOT = {{"_G", "LEFT ENGINE"}, {"_D", "RIGHT ENGINE"}}
PAGE(function()
	page(1, "STATUS", function()
		BLOC(24, 80, 640, 420, "AIRCRAFT")
		for i, l in ipairs({{"GROSS WEIGHT", "S_MASSE", "%.0f KG", {{"vert", -1, 45360}, {"rouge", 45360, 1e9}}}, {"FUEL ON BOARD", "S_CARB", "%.0f KG", {{"ambre", -1, 1500}, {"vert", 1500, 1e9}}}, {"FUEL FLOW", "S_CONSO", "%.0f KG/H"}, {"ENDURANCE", "S_AUTONOMIE", "%.1f H"}, {"OUTSIDE AIR", "S_SAT", "%.0f C"}, {"WIND", "S_VENT", "%.0f KT"}, {"VREF", "S_VREF", "%.0f KT"}}) do ligne(48, 110 + i * 50, 592, l[1], l[2], l[3], l[4]) end
		BLOC(696, 80, 640, 420, "CABIN")
		for i, l in ipairs({{"CABIN ALTITUDE", "S_CAB_ALT", "%.0f FT", {{"vert", -9999, 8500}, {"ambre", 8500, 10000}, {"rouge", 10000, 1e9}}}, {"CABIN RATE", "S_CAB_VS", "%.0f FPM"}, {"DIFF PRESSURE", "S_CAB_DP", "%.1f PSI"}, {"FLIGHT DECK", "S_TEMP_POSTE", "%.0f C"}, {"MISSION CABIN", "S_TEMP_MISSION", "%.0f C"}, {"AFT EQUIPMENT", "S_TEMP_ARRIERE", "%.0f C"}, {"CREW REST", "S_TEMP_REPOS", "%.0f C"}}) do ligne(720, 110 + i * 50, 592, l[1], l[2], l[3], l[4]) end
		BLOC(24, 520, 1312, 470, "SYSTEMS AVAILABLE")
		for i, l in ipairs({{"L ENGINE", "S_MARCHE_G"}, {"R ENGINE", "S_MARCHE_D"}, {"APU", "S_APU", 95, "gris"}, {"AC BUS 1", "S_AC1"}, {"AC BUS 2", "S_AC2"}, {"AC BUS 3", "S_AC3"}, {"AC BUS 4", "S_AC4"}, {"AC ESS", "S_AC_SEC"}, {"DC BUS 1", "S_DC1"}, {"DC BUS 2", "S_DC2"}, {"DC ESS", "S_DC_SEC"}, {"MISSION PWR", "ALIM_MISSION"}, {"HYD 1", "S_HYD_P1", 1800}, {"HYD 2", "S_HYD_P2", 1800}, {"HYD 3", "S_HYD_P3", 1800}, {"L PACK", "S_PACK_G", 0.1}, {"R PACK", "S_PACK_D", 0.1}, {"YAW DAMPER", "S_YD"}}) do
			organe(48 + (i - 1) % 6 * 212, 580 + math.floor((i - 1) / 6) * 134, 200, 112, l[1], l[2], {seuil = l[3], arret = l[4] or "ambre", oui = "NORMAL", non = "OFF"})
		end
	end)
	page(2, "ENGINES", function()
		for i, m in ipairs(MOT) do
			local x, c = i == 1 and 24 or 696, m[1]
			BLOC(x, 80, 640, 910, m[2])
			for k, l in ipairs({{"N1", "S_N1", "%.1f %%", {{"vert", -9, 100.5}, {"ambre", 100.5, 103}, {"rouge", 103, 999}}}, {"N1 COMMAND", "S_N1_CDE", "%.1f %%", {{"cyan", -9, 999}}}, {"N2", "S_N2", "%.1f %%"}, {"ITT", "S_ITT", "%.0f C", {{"vert", -99, 850}, {"ambre", 850, 900}, {"rouge", 900, 9999}}}, {"FUEL FLOW", "S_FF", "%.0f KG/H"}, {"OIL PRESSURE", "S_HUILE_P", "%.0f PSI", {{"rouge", -9, 25}, {"vert", 25, 999}}}, {"OIL TEMP", "S_HUILE_T", "%.0f C"}, {"VIBRATION", "S_VIB", "%.1f", {{"vert", -1, 1.4}, {"ambre", 1.4, 99}}}}) do ligne(x + 40, 110 + k * 66, 560, l[1], l[2]..c, l[3], l[4], 42) end
			for k, l in ipairs({{"RUNNING", "S_MARCHE", "vert"}, {"STARTER", "S_DEM", "cyan"}, {"REVERSER", "S_INV", "ambre"}, {"FIRE", "S_FEU", "rouge"}}) do
				local bx = x + 24 + (k - 1) * 150
				CADRE("trait", bx, 730, 142, 70, 3) TEXTE("inactif", bx + 71, 766, 24, "m", l[1])
				SI(l[2]..c, 0.05, 1.5, function() BOITE("pan2", l[3], bx, 730, 142, 70, 4) TEXTE(l[3], bx + 71, 766, 24, "m", l[1]) end)
			end
			ligne(x + 40, 860, 560, "THRUST LEVER", "S_LEVIER"..c, "%.2f", nil, 36)
		end
		TEXTE("gris", 400, 940, 27, "d", "N1 LIMIT") VAL("cyan", 620, 940, 36, "d", "%.1f %%", "S_N1_MAX")
		TEXTE("gris", 1070, 940, 27, "d", "TOTAL THRUST") VAL("vert", 1300, 940, 36, "d", "%.0f KN", "S_POUSSEE")
	end)
	page(3, "ELECTRICAL AC", function()
		for i = 1, 4 do
			local x = 40 + (i - 1) * 330
			flux({{x + 140, 770}, {x + 140, 590}}, "S_GEN"..i) flux({{x + 140, 500}, {x + 140, 400}}, "S_AC"..i)
			organe(x, 770, 280, 140, "GEN "..i, "S_GEN"..i, {arret = "ambre", val = {{"S_CHARGE"..i, "%.0f %% LOAD"}}})
			TEXTE("gris", x + 140, 936, 24, "m", i <= 2 and "L ENGINE" or "R ENGINE")
			organe(x, 500, 280, 90, "AC BUS "..i, "S_AC"..i, {arret = "ambre", oui = "POWERED"})
		end
		RECT("trait", 180, 397, 990, 6)
		organe(530, 300, 300, 100, "AC ESSENTIAL", "S_AC_SEC", {arret = "rouge", oui = "POWERED"})
		for i, q in ipairs({{"APU GEN", "S_GEN_APU"}, {"EXTERNAL", "S_EXT"}, {"RAT GEN", "S_RAT_GEN"}, {"EMER GEN", "S_GEN_SECOURS"}, {"EMER INV", "S_ONDULEUR"}, {"MISSION PWR", "ALIM_MISSION", {arret = "cyan", non = "SHED"}}}) do organe(28 + (i - 1) * 220, 120, 204, 100, q[1], q[2], q[3]) end
	end)
	page(4, "ELECTRICAL DC", function()
		for i, x in ipairs({120, 920}) do
			flux({{x + 160, 640}, {x + 160, 500}}, "S_DC"..i) flux({{x + 160, 400}, {x + 160, 300}}, "S_DC"..i)
			organe(x, 400, 320, 100, "DC BUS "..i, "S_DC"..i, {arret = "ambre", oui = "POWERED"})
			organe(x, 640, 320, 130, "TRU "..i, "S_DC"..i, {arret = "ambre"})
			organe(x, 830, 320, 130, i == 1 and "FWD BATTERY" or "AFT BATTERY", i == 1 and "CDE_BATTERIE_AV" or "CDE_BATTERIE_AR", {arret = "ambre", val = {{"S_BAT"..i, "%.0f %% CHARGE", z = {{"rouge", -1, 20}, {"ambre", 20, 50}, {"vert", 50, 101}}}}})
		end
		flux({{280, 300}, {1080, 300}}, "S_DC_SEC")
		organe(500, 160, 360, 110, "DC ESSENTIAL", "S_DC_SEC", {arret = "rouge", oui = "POWERED"})
		BLOC(500, 420, 360, 200, "BATTERY VOLTAGE") VALC({{"ambre", -1, 24}, {"vert", 24, 40}}, 680, 540, 64, "m", "%.1f V", "S_BAT_V")
	end)
	page(5, "HYDRAULICS", function()
		for i, s in ipairs({{{"1A L ENG", 1}, {"1B ELEC", 3}}, {{"2A R ENG", 2}, {"2B ELEC", 4}}, {{"3A ELEC", 5}, {"3B ELEC", 6}}}) do
			local x = 24 + (i - 1) * 444
			BLOC(x, 80, 424, 700, "SYSTEM "..i)
			for k, q in ipairs(s) do
				local bx = x + 22 + (k - 1) * 196
				organe(bx, 540, 184, 110, q[1], "S_HYD_POMPE"..q[2])
				flux({{bx + 92, 540}, {bx + 92, 420}}, "S_HYD_POMPE"..q[2])
			end
			organe(x + 62, 250, 300, 170, "PRESSURE", "S_HYD_P"..i, {seuil = 1800, arret = "ambre", val = {{"S_HYD_P"..i, "%.0f", z = {{"ambre", -1, 1800}, {"vert", 1800, 9999}}}, {"S_HYD_Q"..i, "QTY %.0f %%", z = {{"ambre", -1, 40}, {"vert", 40, 101}}}}})
			TEXTE("gris", x + 212, 210, 24, "m", "PSI")
			BARRE("cyan", x + 62, 700, 300, 26, "S_HYD_Q"..i, 100) TEXTE("gris", x + 212, 746, 24, "m", "RESERVOIR")
		end
		BLOC(24, 800, 1312, 190, "USERS")
		for i, t in ipairs({"ELEVATOR   RUDDER   AILERON   L REVERSER", "ELEVATOR   AILERON   SPOILERS   R REVERSER", "ELEVATOR   RUDDER   GEAR   FLAPS   STEERING"}) do TEXTE("cyan", 48, 822 + i * 42, 27, "g", tostring(i)) TEXTE("blanc", 90, 822 + i * 42, 26, "g", t) end
		organe(1050, 850, 260, 120, "RAT", "S_RAT", {seuil = 0.95, oui = "DEPLOYED", non = "STOWED"})
	end)
	page(6, "FUEL", function()
		POLY("pan", {{40, 640}, {520, 330}, {600, 330}, {600, 560}, {40, 720}}) POLY("pan", {{1320, 640}, {840, 330}, {760, 330}, {760, 560}, {1320, 720}})
		LIGNES("gris", {{40, 640}, {520, 330}, {840, 330}, {1320, 640}, {1320, 720}, {760, 560}, {600, 560}, {40, 720}}, 4, true)
		BOITE("pan", "gris", 600, 330, 160, 230, 4) BOITE("pan", "gris", 600, 640, 160, 170, 4)
		for i, t in ipairs({{"LEFT", 400}, {"RIGHT", 960}, {"CENTER", 680}, {"AFT", 680}}) do
			local y = i == 4 and 690 or i == 3 and 420 or 480
			TEXTE("gris", t[2], y, 26, "m", t[1]) VAL("vert", t[2], y + 44, 42, "m", "%.0f", "S_CARB"..i)
		end
		flux({{400, 330}, {400, 220}}, "S_POMPE_C1") flux({{960, 330}, {960, 220}}, "S_POMPE_C2")
		organe(290, 110, 220, 110, "L ENGINE", "S_MARCHE_G", {arret = "ambre"}) organe(850, 110, 220, 110, "R ENGINE", "S_MARCHE_D", {arret = "ambre"})
		organe(420, 236, 130, 80, "PUMP", "S_POMPE_C1", {etat = false, arret = "ambre"}) organe(980, 236, 130, 80, "PUMP", "S_POMPE_C2", {etat = false, arret = "ambre"})
		SI("CDE_LARGAGE_CARB", 0.5, 1.5, function() BOITE("rgf", "ambre", 580, 110, 200, 60, 4) TEXTE("ambre", 680, 141, 32, "m", "JETTISON") end)
		BLOC(24, 850, 1312, 140, "TOTALS")
		for i, l in ipairs({{"FUEL KG", "S_CARB", "%.0f"}, {"FLOW KG/H", "S_CONSO", "%.0f"}, {"ENDURANCE H", "S_AUTONOMIE", "%.1f"}, {"WEIGHT KG", "S_MASSE", "%.0f"}}) do TEXTE("gris", 190 + (i - 1) * 326, 912, 24, "m", l[1]) VAL("vert", 190 + (i - 1) * 326, 954, 42, "m", l[3], l[2]) end
	end)
	page(7, "BLEED / PRESSURE", function()
		flux({{230, 780}, {230, 560}}, "S_AIR_G", 5) flux({{1130, 780}, {1130, 560}}, "S_AIR_D", 5) flux({{680, 780}, {680, 510}}, "S_APU", 95)
		RECT("trait", 330, 507, 700, 6)
		organe(130, 780, 200, 120, "L ENGINE", "S_MARCHE_G") organe(1030, 780, 200, 120, "R ENGINE", "S_MARCHE_D") organe(580, 780, 200, 120, "APU", "S_APU", {seuil = 95})
		organe(110, 460, 240, 100, "L BLEED", "S_AIR_G", {seuil = 5, arret = "ambre", val = {{"S_AIR_G", "%.0f PSI"}}}) organe(1010, 460, 240, 100, "R BLEED", "S_AIR_D", {seuil = 5, arret = "ambre", val = {{"S_AIR_D", "%.0f PSI"}}})
		flux({{230, 460}, {230, 340}}, "S_PACK_G", 0.1) flux({{1130, 460}, {1130, 340}}, "S_PACK_D", 0.1)
		organe(110, 230, 240, 110, "L PACK", "S_PACK_G", {seuil = 0.1, arret = "ambre"}) organe(1010, 230, 240, 110, "R PACK", "S_PACK_D", {seuil = 0.1, arret = "ambre"})
		BLOC(410, 90, 540, 406, "CABIN")
		for i, l in ipairs({{"ALTITUDE", "S_CAB_ALT", "%.0f FT", {{"vert", -9999, 8500}, {"ambre", 8500, 10000}, {"rouge", 10000, 1e9}}}, {"RATE", "S_CAB_VS", "%.0f FPM"}, {"DIFF", "S_CAB_DP", "%.1f PSI"}, {"FLIGHT DECK", "S_TEMP_POSTE", "%.0f C"}, {"MISSION", "S_TEMP_MISSION", "%.0f C"}, {"AFT", "S_TEMP_ARRIERE", "%.0f C"}, {"CREW REST", "S_TEMP_REPOS", "%.0f C"}, {"MISSION RACKS", "S_TEMP_BAIE", "%.0f C", {{"vert", -99, 40}, {"ambre", 40, 60}, {"rouge", 60, 999}}}}) do ligne(436, 106 + i * 46, 488, l[1], l[2], l[3], l[4]) end
	end)
	page(8, "ANTI-ICE", function()
		POLY("pan", {{60, 620}, {560, 380}, {800, 380}, {1300, 620}, {1300, 690}, {800, 560}, {560, 560}, {60, 690}})
		for _, k in ipairs({-1, 1}) do
			flux({{680 + k * 620, 620}, {680 + k * 120, 380}}, "S_DEGIVRE_AILES", 0.05)
			organe(680 + k * 330 - 130, 730, 260, 120, k < 0 and "L COWL" or "R COWL", k < 0 and "S_DEGIVRE_CAPOT_G" or "S_DEGIVRE_CAPOT_D", {seuil = 0.05})
			organe(680 + k * 330 - 130, 870, 260, 110, k < 0 and "L WINDSHIELD" or "R WINDSHIELD", k < 0 and "S_PB_CHAUD_G" or "S_PB_CHAUD_D", {seuil = 0.05})
		end
		TEXTE("gris", 60, 230, 27, "g", "MODE") ETAT(440, 230, 30, "d", "CDE_DEGIVRAGE_MODE", {{"OFF", "ambre", -1, 0.05}, {"AUTO", "vert", 0.05, 0.15}, {"ON", "vert", 0.15, 1}})
		TEXTE("gris", 60, 280, 27, "g", "BLEED SOURCE") ETAT(440, 280, 30, "d", "CDE_DEGIVRAGE_SOURCE", {{"LEFT", "cyan", -1, 0.05}, {"BOTH", "vert", 0.05, 0.15}, {"RIGHT", "cyan", 0.15, 1}})
		for i, q in ipairs({{"L WINDSHIELD ICE", "S_PB_GLACE_G"}, {"R WINDSHIELD ICE", "S_PB_GLACE_D"}}) do ligne(960, 180 + i * 50, 340, q[1], q[2], "%.0f %%", {{"vert", -1, 30}, {"ambre", 30, 101}}) end
		organe(550, 180, 260, 120, "WING", "S_DEGIVRE_AILES", {seuil = 0.05}) organe(550, 730, 260, 120, "PROBES", "CDE_DEGIVRAGE_SONDES", {seuil = 0.05, arret = "ambre"})
		ligne(60, 130, 380, "OUTSIDE AIR", "S_SAT", "%.0f C") ligne(60, 180, 380, "TOTAL AIR", "S_TAT", "%.0f C")
		SI("GIVRE_AILE", 0.05, 99, function() BOITE("pan", "ambre", 960, 110, 340, 80, 4) TEXTE("ambre", 1130, 151, 36, "m", "ICE DETECTED") end)
	end)
	page(9, "FLIGHT CONTROLS", function()
		local function gouverne(x, y, titre, p, maxi, vertical, sens)
			TEXTE("gris", x, y - 128, 24, "m", titre)
			if vertical then RECT("pan2", x - 12, y - 100, 24, 200) CADRE("trait", x - 12, y - 100, 24, 200, 2) RECT("gris", x - 22, y - 2, 44, 4) REPERE(x, y, {dy = {p, (sens or -1) * 95 / maxi}}, function() POLY("vert", {{-14, 0}, {-42, -14}, {-42, 14}}) RECT("vert", -14, -4, 28, 8) end)
			else RECT("pan2", x - 160, y - 12, 320, 24) CADRE("trait", x - 160, y - 12, 320, 24, 2) RECT("gris", x - 2, y - 22, 4, 44) REPERE(x, y, {dx = {p, (sens or 1) * 150 / maxi}}, function() POLY("vert", {{0, -14}, {-14, -42}, {14, -42}}) RECT("vert", -4, -14, 8, 28) end) end
		end
		gouverne(200, 260, "L AILERON", "S_GAU", 25, true, 1) gouverne(1160, 260, "R AILERON", "S_GAU", 25, true, -1)
		gouverne(500, 260, "L SPOILER", "S_SPO_G", 1, true, -1) gouverne(860, 260, "R SPOILER", "S_SPO_D", 1, true, -1)
		gouverne(420, 620, "L ELEVATOR", "S_PROF", 25, true, -1) gouverne(940, 620, "R ELEVATOR", "S_PROF", 25, true, -1)
		gouverne(680, 620, "RUDDER", "S_DIR", 30, false, 1)
		BLOC(24, 770, 640, 220, "TRIM") ligne(48, 840, 592, "STABILIZER", "S_STAB", "%.1f") ligne(48, 890, 592, "AILERON", "S_TRIM_R", "%.1f") ligne(48, 940, 592, "RUDDER", "S_TRIM_L", "%.1f")
		BLOC(696, 770, 640, 220, "FLAPS / SLATS") ligne(720, 840, 592, "FLAPS", "S_VOLETS", "%.0f") ligne(720, 890, 592, "SELECTED", "S_VOLETS_CDE", "%.0f", {{"cyan", -1, 99}}) ligne(720, 940, 592, "SLATS", "S_BECS", "%.0f")
	end)
	page(10, "DOORS", function()
		POLY("pan", {{680, 90}, {740, 170}, {760, 260}, {760, 820}, {700, 960}, {660, 960}, {600, 820}, {600, 260}, {620, 170}}) LIGNES("gris", {{680, 90}, {740, 170}, {760, 260}, {760, 820}, {700, 960}, {660, 960}, {600, 820}, {600, 260}, {620, 170}}, 4, true)
		SI("PORTE_OUVERTE", 0.02, 2, function() RECT("ambre", 570, 270, 34, 90) TEXTE("ambre", 540, 316, 34, "d", "MAIN DOOR OPEN") end)
		SI("PORTE_OUVERTE", -1, 0.02, function() RECT("vert", 594, 270, 12, 90) TEXTE("vert", 570, 316, 34, "d", "MAIN DOOR CLOSED") end)
		for i, t in ipairs({"EMERGENCY EXIT", "EQUIPMENT BAY", "AFT BAGGAGE"}) do local y = 400 + i * 120 RECT("vert", 754, y - 30, 12, 60) TEXTE("vert", 796, y, 30, "g", t.." CLOSED") end
		SI("S_PORTE_POSTE", 0.02, 2, function() RECT("ambre", 640, 236, 80, 8) TEXTE("ambre", 796, 240, 30, "g", "COCKPIT DOOR OPEN") end)
		SI("S_PORTE_POSTE", -1, 0.02, function() RECT("vert", 616, 236, 128, 8) SI("S_PORTE_VERROU", 0.5, 1.5, function() TEXTE("vert", 796, 240, 30, "g", "COCKPIT DOOR LOCKED") end) SI("S_PORTE_VERROU", -0.5, 0.5, function() TEXTE("blanc", 796, 240, 30, "g", "COCKPIT DOOR CLOSED") end) end)
		SI("S_PORTE_APPEL", 0.5, 1.5, function() TEXTE("cyan", 796, 290, 30, "g", "CALL") end)
	end)
	page(11, "LANDING GEAR / BRAKES", function()
		for i, x in ipairs({680, 340, 1020}) do
			local y, p = i == 1 and 200 or 470, "S_TRAIN"..i
			TEXTE("gris", x, y - 80, 28, "m", ({"NOSE", "LEFT", "RIGHT"})[i])
			SI(p, 0.99, 1.5, function() BOITE("vtf", "vert", x - 90, y - 50, 180, 100, 5) TEXTE("vert", x, y, 40, "m", "DOWN") end)
			SI(p, 0.01, 0.99, function() BOITE("pan", "ambre", x - 90, y - 50, 180, 100, 5) TEXTE("ambre", x, y, 34, "m", "TRANSIT") end)
			SI(p, -1, 0.01, function() BOITE("pan", "gris", x - 90, y - 50, 180, 100, 3) TEXTE("blanc", x, y, 40, "m", "UP") end)
		end
		for i, c in ipairs({"G", "D"}) do
			local x = i == 1 and 340 or 1020
			TEXTE("gris", x, 570, 26, "m", "BRAKE") BARRE("vert", x - 150, 596, 300, 30, "S_FREIN_"..c, 1)
			VALC({{"vert", -99, 300}, {"ambre", 300, 450}, {"rouge", 450, 9999}}, x, 670, 44, "m", "%.0f C", "S_FREIN_T"..c)
		end
		BLOC(24, 760, 1312, 230, "STATUS")
		etat(60, 840, 560, "PARKING BRAKE", "CDE_FREIN_PARC", "SET", "RELEASED") ligne(60, 900, 560, "NOSE WHEEL", "S_ROUE", "%.0f DEG") etat(740, 840, 560, "STEERING", "CDE_NOSE_STEER", "ARMED", "OFF") etat(740, 900, 560, "WEIGHT ON WHEELS", "S_SOL_VOL", "GROUND", "AIR")
	end)
	page(12, "OXYGEN / CABIN", function()
		BLOC(24, 90, 640, 420, "CREW OXYGEN") VALC({{"rouge", -1, 200}, {"ambre", 200, 555}, {"vert", 555, 9999}}, 344, 200, 64, "m", "%.0f PSI", "S_OXY")
		etat(60, 290, 570, "CREW SUPPLY", "CDE_OXYGENE_EQUIPAGE", "ON", "OFF", "ambre") etat(60, 340, 570, "CREW MASKS", "CDE_MASQUES", "ON", "STOWED") etat(60, 390, 570, "PAX SUPPLY", "CDE_OXYGENE_PASSAGERS", "ARMED", "OFF", "ambre")
		TEXTE("gris", 60, 440, 27, "g", "PAX MASKS") ETAT(630, 440, 30, "d", "S_MASQUES_CABINE", {{"DOWN", "ambre", 0.5, 1.5}, {"STOWED", "vert", -0.5, 0.5}})
		BLOC(696, 90, 640, 420, "CABIN") ligne(730, 200, 570, "ALTITUDE", "S_CAB_ALT", "%.0f FT", {{"vert", -9999, 8500}, {"ambre", 8500, 10000}, {"rouge", 10000, 1e9}}, 42) ligne(730, 280, 570, "DIFF PRESSURE", "S_CAB_DP", "%.1f PSI", nil, 42) ligne(730, 360, 570, "CABIN OXYGEN", "S_OXY_CABINE", "%.0f %%", {{"ambre", -1, 30}, {"vert", 30, 101}}, 42) ligne(730, 440, 570, "PILOT SEATS", "S_TEMP_SIEGES", "%.0f C", nil, 42)
		SI("S_CAB_ALT", 10000, 99999, function() BOITE("rgf", "rouge", 240, 600, 880, 130, 6) TEXTE("blanc", 680, 668, 60, "m", "USE OXYGEN MASKS") end)
	end)
	page(13, "APU", function()
		RECT("pan", 440, 110, 480, 180)
		for _, k in ipairs({{"gris", -0.5, 0.5}, {"cyan", 0.5, 1.5}, {"vert", 1.5, 2.5}, {"blanc", 2.5, 3.5}, {"ambre", 3.5, 4.5}}) do SI("S_APU_PHASE", k[2], k[3], function() CADRE(k[1], 440, 110, 480, 180, 4) end) end
		TEXTE("blanc", 680, 152, 34, "m", "APU")
		ETAT(680, 204, 44, "m", "S_APU_PHASE", {{"OFF", "gris", -0.5, 0.5}, {"STARTING", "cyan", 0.5, 1.5}, {"AVAILABLE", "vert", 1.5, 2.5}, {"SHUTDOWN", "blanc", 2.5, 3.5}, {"FAIL", "ambre", 3.5, 4.5}})
		SI("S_APU_PHASE", 0.5, 1.5, function() VAL("cyan", 680, 256, 30, "m", "READY IN %.0f S", "S_APU_RESTE") end)
		SI("S_APU_PHASE", -0.5, 0.5, function() SI("S_BAT_V", 20, 40, function() TEXTE("gris", 680, 256, 26, "m", "APU SWITCH TO START") end) end)
		BLOC(240, 340, 880, 400, "PARAMETERS")
		TEXTE("gris", 280, 440, 32, "g", "N") VALC({{"cyan", -1, 95}, {"vert", 95, 101}}, 490, 440, 36, "d", "%.1f %%", "S_APU") BARRE("vert", 520, 420, 560, 40, "S_APU", 100) RECT("blanc", 520 + 560 * 0.95 - 2, 412, 4, 56) -- trait à 95 % : prêt
		ligne(280, 530, 800, "EGT", "S_APU_EGT", "%.0f C", {{"vert", -99, 700}, {"ambre", 700, 750}, {"rouge", 750, 9999}}, 46)
		etat(280, 610, 800, "GENERATOR", "S_GEN_APU") ligne(280, 690, 800, "BATTERY", "S_BAT_V", "%.1f V", {{"ambre", -1, 24}, {"vert", 24, 40}}, 36)
	end)
	page(14, "COM / NAV", function()
		for i, x in ipairs({24, 696}) do BLOC(x, 90, 640, 250, "COM "..i) TEXTE("gris", x + 40, 180, 30, "g", "ACTIVE") VAL("vert", x + 600, 180, 56, "d", "%.3f", "RADIO"..i.."_ACTIVE") TEXTE("gris", x + 40, 270, 30, "g", "STANDBY") VAL("cyan", x + 600, 270, 48, "d", "%.3f", "RADIO"..i.."_ATTENTE")
			SI("RADIO"..i.."_MARCHE", -0.5, 0.5, function() TEXTE("ambre", x + 180, 180, 36, "g", "OFF") end) SI("RADIO"..i.."_MARCHE", 0.5, 1.5, function() SI("RADIO"..i.."_EMISSION", 0.5, 1.5, function() TEXTE("vert", x + 180, 180, 36, "g", "TX") end) end) end
		BLOC(24, 370, 1312, 330, "ILS")
		SI("ILS_VU", 0.5, 1.5, function() TEXTE("gris", 60, 460, 30, "g", "IDENT") VAL("vert", 640, 460, 46, "d", "%s", "ILS_INDICATIF") TEXTE("gris", 60, 540, 30, "g", "FREQUENCY") VAL("vert", 640, 540, 46, "d", "%.2f", "ILS_FREQ") TEXTE("gris", 60, 620, 30, "g", "COURSE") VAL("vert", 640, 620, 46, "d", "%03.0f", "E_ILS_CAP") TEXTE("gris", 740, 460, 30, "g", "AIRPORT") VAL("vert", 1300, 460, 46, "d", "%s", "ILS_NOM") TEXTE("gris", 740, 540, 30, "g", "DISTANCE") VAL("vert", 1300, 540, 46, "d", "%.1f NM", "E_ILS_NM") end)
		SI("ILS_VU", -0.5, 0.5, function() TEXTE("gris", 680, 500, 42, "m", "NO SIGNAL") TEXTE("cyan", 60, 580, 26, "g", "FMS KEY DEP / ARR: CHOOSE AN ILS OR A TACAN") end)
		TEXTE("gris", 740, 620, 30, "g", "XPDR CODE") VAL("vert", 1300, 620, 46, "d", "%04.0f", "ATC_CODE")
		BLOC(24, 730, 1312, 260, "POSITION") VAL("vert", 660, 840, 50, "d", "%s", "NAV_LAT") VAL("vert", 1260, 840, 50, "d", "%s", "NAV_LON") TEXTE("gris", 60, 840, 30, "g", "GPS") 
		for i = 1, 3 do local x = 60 + (i - 1) * 420 TEXTE("gris", x, 930, 30, "g", "IRS "..i)
			ETAT(x + 340, 930, 34, "d", "S_IRS"..i, {{"OFF", "ambre", -0.5, 0.5}, {"ATT", "vert", 2.5, 3.5}, {"NAV", "cyan", 3.5, 4.5}, {"FAIL", "rouge", 4.5, 5.5}}) SI("S_IRS"..i, 0.5, 2.5, function() VAL("ambre", x + 340, 930, 34, "d", "ALIGN %.0f S", "S_IRS_RESTE"..i) end)
		end
	end)
	page(15, "CHECKLIST", function()
		local function liste(x, y, titre, l)
			BLOC(x, y, 640, 60 + #l * 46, titre)
			for i, q in ipairs(l) do
				local Y = y + 36 + i * 46 - 10
				CADRE("gris", x + 20, Y - 15, 30, 30, 3) TEXTE("blanc", x + 68, Y, 27, "g", q[1]) TEXTE("cyan", x + 616, Y, 27, "d", q[2])
				SI(q[3], q[4], q[5], function() RECT("fond", x + 60, Y - 20, 570, 40) RECT("vert", x + 26, Y - 9, 18, 18) TEXTE("vert", x + 68, Y, 27, "g", q[1]) TEXTE("vert", x + 616, Y, 27, "d", q[2]) end)
			end
		end
		liste(24, 76, "BEFORE START", {{"PARKING BRAKE", "SET", "CDE_FREIN_PARC", 0.5, 2}, {"BATTERIES", "ON", "S_DC_SEC", 0.5, 2}, {"APU", "RUNNING", "S_APU", 95, 101}, {"APU GENERATOR", "ON", "S_GEN_APU", 0.5, 2}, {"FUEL PUMPS", "ON", "S_POMPE_C1", 0.5, 2}, {"SEAT BELTS", "ON", "S_CEINTURE", 0.5, 2}, {"MAIN DOOR", "CLOSED", "PORTE_OUVERTE", -1, 0.02}})
		liste(24, 506, "AFTER START", {{"LEFT ENGINE", "RUNNING", "S_MARCHE_G", 0.5, 2}, {"RIGHT ENGINE", "RUNNING", "S_MARCHE_D", 0.5, 2}, {"GENERATORS", "ON", "S_GEN1", 0.5, 2}, {"HYDRAULICS", "3000 PSI", "S_HYD_P3", 2500, 9999}, {"PROBE HEAT", "ON", "CDE_DEGIVRAGE_SONDES", 0.05, 2}, {"APU", "OFF", "S_APU", -1, 5}, {"NOSE STEERING", "ARMED", "CDE_NOSE_STEER", 0.05, 2}})
		liste(696, 76, "TAKEOFF", {{"FLAPS", "6 OR 16", "S_VOLETS", 5, 17}, {"SPOILERS", "RETRACTED", "S_SPO_G", -1, 0.03}, {"STABILIZER", "GREEN BAND", "S_STAB", 2, 8}, {"PARKING BRAKE", "RELEASED", "CDE_FREIN_PARC", -1, 0.5}, {"YAW DAMPER", "ON", "S_YD", 0.5, 2}, {"FLIGHT DIRECTOR", "ON", "VOY_PA_FD1", 0.5, 2}, {"WARNINGS", "NONE", "CAS_ROUGES", -1, 0.5}})
		liste(696, 506, "LANDING", {{"LANDING GEAR", "DOWN", "S_TRAIN1", 0.99, 2}, {"FLAPS", "30", "S_VOLETS", 29, 31}, {"HYDRAULICS", "3000 PSI", "S_HYD_P3", 2500, 9999}, {"PARKING BRAKE", "RELEASED", "CDE_FREIN_PARC", -1, 0.5}, {"AUTOTHROTTLE", "AS REQUIRED", "S_AT", -1, 2}, {"SEAT BELTS", "ON", "S_CEINTURE", 0.5, 2}, {"WARNINGS", "NONE", "CAS_ROUGES", -1, 0.5}})
	end)
	page(17, "FLIGHT PLAN", function()
		-- FMS_VUE : 0 liste, 1 actions sur la ligne, 2 formulaire, 3 effacer ? (Systems/fms.lua)
		local function touche(x, y, nom, effet, coul) TEXTE("cyan", x, y, 26, "g", nom) TEXTE(coul or "blanc", x + 18 + #nom * 17, y, 26, "g", effet) end
		SI("FMS_VUE", 1.5, 2.5, function()
			VAL("blanc", 48, 100, 40, "g", "%s", "FMS_TITRE")
			local function case(n, y, titre, exemple, p)
				SI("FMS_CASE", n - 0.5, n + 0.5, function()
					SI("FMS_NEUF", 0.5, 1.5, function() RECT("choix", 260, y - 36, 1052, 72) end)
					SI("FMS_ERR", -0.5, 0.5, function() CADRE("cyan", 260, y - 36, 1052, 72, 5) TEXTE("cyan", 48, y, 34, "g", titre) end)
					SI("FMS_ERR", 0.5, 1.5, function() CADRE("rouge", 260, y - 36, 1052, 72, 5) TEXTE("rouge", 48, y, 34, "g", titre) end)
				end)
				for _, q in ipairs({{-0.5, n - 0.5}, {n + 0.5, 9}}) do SI("FMS_CASE", q[1], q[2], function() CADRE("trait", 260, y - 36, 1052, 72, 2) TEXTE("gris", 48, y, 34, "g", titre) end) end
				VAL("blanc", 284, y, 42, "g", "%s", p)
				TEXTE("gris", 1312, y + 56, 25, "d", exemple)
			end
			case(1, 190, "NAME", "LETTER FIRST, 10 CHARACTERS MAX   E.G. ALPHA", "FMS_V_NOM")
			SI("FMS_FORMAT", -0.5, 0.5, function()
				case(2, 320, "LAT", "DEGREES, MINUTES   E.G. N 42 10.50 OR N4210.50", "FMS_V_LAT")
				case(3, 450, "LON", "DEGREES, MINUTES   E.G. E 042 24.30 OR E 42 24.30", "FMS_V_LON")
			end)
			SI("FMS_FORMAT", 0.5, 1.5, function() case(4, 385, "MGRS", "2 TO 10 DIGITS, SPACES OPTIONAL   E.G. 38T KM 62345 67890", "FMS_V_MGRS") end)
			case(5, 580, "ALT", "OPTIONAL, FOLLOWED BY VNAV   E.G. 8000 OR FL180", "FMS_V_ALT")
			SI("FMS_ERR", 0.5, 1.5, function() BOITE("rgf", "rouge", 24, 676, 1312, 76, 4) VAL("blanc", 680, 714, 40, "m", "%s", "FMS_ERREUR") end)
			SI("FMS_ERR", -0.5, 0.5, function() SI("FMS_NEUF", 0.5, 1.5, function() TEXTE("cyan", 680, 714, 32, "m", "EXEC KEEPS THIS VALUE, TYPE TO REPLACE IT") end) end)
			BLOC(24, 776, 1312, 214, "KEYS")
			SI("FMS_CASE", -0.5, 4.5, function() touche(60, 850, "EXEC", "NEXT BOX") end) SI("FMS_CASE", 4.5, 5.5, function() touche(60, 850, "EXEC", "SAVE THE WAYPOINT", "vert") end)
			touche(60, 900, "CLR", "ERASE, THEN PREVIOUS BOX") touche(60, 950, "FPL", "CANCEL")
			SI("FMS_FORMAT", -0.5, 0.5, function() touche(700, 850, "NAV DATA", "SWITCH TO MGRS") end) SI("FMS_FORMAT", 0.5, 1.5, function() touche(700, 850, "NAV DATA", "SWITCH TO LAT / LON") end)
			touche(700, 900, "SP", "SPACE")
		end)
		local function liste()
			RECT("pan2", 24, 70, 1312, 44) for _, c in ipairs({{"WAYPOINT", 110, "g"}, {"COURSE", 660, "d"}, {"LEG NM", 860, "d"}, {"TOTAL NM", 1080, "d"}, {"ALT FT", 1310, "d"}}) do TEXTE("gris", c[2], 93, 26, c[3], c[1]) end
			for i = 1, 14 do
				local y = 140 + (i - 1) * 46
				for k, coul in ipairs({"blanc", "mag"}) do SI("FPL_"..i, k - 0.5, k + 0.5, function()
					if k == 2 then RECT("pan2", 24, y - 22, 1312, 44) POLY("mag", {{44, y - 12}, {66, y}, {44, y + 12}}) end
					VAL(coul, 110, y, 34, "g", "%s", "FPL_NOM"..i) VAL(coul, 660, y, 32, "d", "%03.0f", "FPL_CAP"..i) VAL(coul, 860, y, 32, "d", "%.1f", "FPL_NM"..i) VAL(coul, 1080, y, 32, "d", "%.0f", "FPL_TOTAL"..i)
					VAL(coul, 1310, y, 32, "d", "%.0f", "FPL_ALT"..i, {si = {{"FPL_ALT"..i, -9000, 1e6}}}) TEXTE(coul, 1310, y, 32, "d", "- - -", {si = {{"FPL_ALT"..i, -1e6, -9000}}})
				end) end
				SI("FPL_SEL", i - 0.5, i + 0.5, function() CADRE("cyan", 24, y - 23, 1312, 46, 4) end)
			end
			SI("NAV_POINT", -0.5, 0.5, function() TEXTE("gris", 680, 420, 44, "m", "NO FLIGHT PLAN") TEXTE("cyan", 680, 490, 32, "m", "PRESS EXEC TO ADD A WAYPOINT") end)
			RECT("pan", 24, 770, 1312, 48) VAL("blanc", 48, 795, 30, "g", "%s", "FPL_POS") VAL("gris", 1312, 795, 26, "d", "%s", "FPL_RANG")
			BOITE("fond", "cyan", 24, 826, 1312, 56, 3) VAL("cyan", 48, 855, 36, "g", "%s", "FMS_SAISIE") VAL("ambre", 1312, 855, 32, "d", "%s", "FMS_MSG")
			touche(48, 904, "PREV / NEXT WPT", "CHOOSE A LINE") touche(560, 904, "EXEC", "ACTIONS ON IT") touche(920, 904, "LEGS", "NEW POINT AT END")
			TEXTE("gris", 48, 937, 26, "g", "OR TYPE A NAME, THEN") touche(560, 937, "EXEC", "DIRECT TO IT") touche(920, 937, "LEGS", "ADD IT AT END")
			TEXTE("gris", 48, 970, 26, "g", "OR TYPE FEET, THEN") touche(560, 970, "VNAV", "SET ITS ALTITUDE") touche(920, 970, "NAV DATA", "NEAREST AIRPORT")
			TEXTE("gris", 48, 1003, 26, "g", "TO LAND OR TO USE A TACAN") touche(560, 1003, "DEP / ARR", "LIST OF AIRPORTS, ILS AND TACAN")
		end
		SI("FMS_VUE", -0.5, 1.5, liste) SI("FMS_VUE", 2.5, 3.5, liste)
		SI("FMS_VUE", 0.5, 1.5, function()
			BOITE("pan", "cyan", 700, 122, 610, 634, 4) RECT("pan2", 704, 126, 602, 54) TEXTE("blanc", 1005, 154, 32, "m", "ACTIONS ON THIS LINE")
			for i, t in ipairs({"NEW POINT AFTER", "NEW POINT BEFORE", "EDIT: NAME, POSITION, ALT", "DELETE", "DIRECT TO", "FOLLOW ROUTE FROM HERE", "MOVE UP", "MOVE DOWN"}) do TEXTE("cyan", 730, 212 + (i - 1) * 56, 32, "g", tostring(i).." ") TEXTE("blanc", 780, 212 + (i - 1) * 56, 30, "g", t) end
			TEXTE("cyan", 730, 660, 32, "g", "9 ")
			SI("FMS_FORMAT", -0.5, 0.5, function() TEXTE("blanc", 780, 660, 30, "g", "POSITIONS IN MGRS") end) SI("FMS_FORMAT", 0.5, 1.5, function() TEXTE("blanc", 780, 660, 30, "g", "POSITIONS IN LAT / LON") end)
			for i = 1, 9 do SI("FMS_CHOIX", i - 0.5, i + 0.5, function() CADRE("cyan", 714, 186 + (i - 1) * 56, 582, 52, 3) end) end
			TEXTE("gris", 1005, 726, 24, "m", "PRESS THE NUMBER, OR EXEC.   CLR CLOSES")
		end)
		-- ILS et TACAN (Systems/fms_approche.lua) : 4 terrains, 5 pistes, 7 stations ; 6 ILS réglé, 8 TACAN réglé
		local function choix()
			VAL("blanc", 48, 100, 38, "g", "%s", "FMS_L_TITRE") VAL("gris", 1312, 100, 26, "d", "%s", "FMS_L_RANG")
			RECT("pan2", 24, 136, 1312, 46)
			for n, t in pairs({[4] = {"AIRPORT", "ILS", "DISTANCE NM", "BEARING"}, [5] = {"RUNWAY", "ILS", "HEADWIND KT", "CROSSWIND KT"}, [7] = {"IDENT", "NAME", "DISTANCE NM", "BEARING"}}) do SI("FMS_VUE", n - 0.5, n + 0.5, function()
				TEXTE("gris", 48, 160, 26, "g", t[1]) TEXTE("gris", 430, 160, 26, "g", t[2]) TEXTE("gris", 1090, 160, 26, "d", t[3]) TEXTE("gris", 1312, 160, 26, "d", t[4])
				if n == 7 then TEXTE("gris", 760, 160, 26, "g", "CHANNEL") end
			end) end
			for i = 1, 10 do
				local y = 212 + (i - 1) * 54
				SI("FMS_L_VU"..i, 0.5, 1.5, function()
					SI("FMS_L_SEL", i - 0.5, i + 0.5, function() RECT("choix", 24, y - 26, 1312, 52) CADRE("cyan", 24, y - 26, 1312, 52, 4) end)
					VAL("blanc", 48, y, 36, "g", "%s", "FMS_L_A"..i) VAL("vert", 430, y, 32, "g", "%s", "FMS_L_B"..i) VAL("cyan", 760, y, 28, "g", "%s", "FMS_L_C"..i)
					SI("FMS_VUE", 4.5, 5.5, function() VAL("blanc", 1090, y, 34, "d", "%.0f", "FMS_L_D"..i) VAL("blanc", 1312, y, 34, "d", "%.0f", "FMS_L_E"..i) end)
					for _, q in ipairs({{3.5, 4.5}, {6.5, 7.5}}) do SI("FMS_VUE", q[1], q[2], function() VAL("blanc", 1090, y, 34, "d", "%.0f", "FMS_L_D"..i) VAL("blanc", 1312, y, 34, "d", "%03.0f", "FMS_L_E"..i) end) end
				end)
			end
			VAL("gris", 48, 766, 28, "g", "%s", "FMS_L_AIDE") VAL("ambre", 1312, 766, 30, "d", "%s", "FMS_MSG")
			BLOC(24, 800, 1312, 190, "KEYS")
			touche(60, 872, "PREV / NEXT WPT", "CHOOSE A LINE")
			SI("FMS_VUE", 3.5, 4.5, function() touche(60, 922, "EXEC", "SHOW ITS RUNWAYS", "vert") end) SI("FMS_VUE", 4.5, 5.5, function() touche(60, 922, "EXEC", "SET EVERYTHING FOR THIS RUNWAY", "vert") end) SI("FMS_VUE", 6.5, 7.5, function() touche(60, 922, "EXEC", "TUNE THIS STATION", "vert") end)
			touche(60, 966, "CLR", "BACK")
			SI("FMS_VUE", 3.5, 5.5, function() touche(760, 872, "NAV DATA", "TACAN") end) SI("FMS_VUE", 6.5, 7.5, function() touche(760, 872, "DEP / ARR", "AIRPORTS AND ILS") end)
			SI("FMS_VUE", 3.5, 4.5, function() TEXTE("gris", 760, 922, 26, "g", "OR TYPE A NAME, THEN DEP / ARR") end) SI("FMS_VUE", 6.5, 7.5, function() TEXTE("gris", 760, 922, 26, "g", "OR TYPE 53X, THEN EXEC") end)
		end
		local function regle(ils)
			VAL("blanc", 48, 110, 46, "g", "%s", "FMS_E_TITRE") VAL("blanc", 48, 180, 38, "g", "%s", "FMS_E_RADIO")
			for k, c in ipairs({"ambre", "vert"}) do SI("FMS_E_COULEUR", k - 0.5, k + 0.5, function() CADRE(c, 24, 226, 1312, 84, 5) VAL(c, 680, 268, 44, "m", "%s", "FMS_E_SIGNAL") end) end
			BLOC(24, 336, 1312, 270, ils and "RUNWAY" or "STATION")
			if ils then
				TEXTE("gris", 60, 440, 32, "g", "FINAL COURSE") VAL("blanc", 620, 440, 56, "d", "%03.0f", "FMS_E_CRS") TEXTE("gris", 740, 440, 32, "g", "DISTANCE") VAL("blanc", 1300, 440, 56, "d", "%.1f NM", "FMS_E_DIST")
				SI("E_ILS", 0.5, 1.5, function() SI("ILS_FMS", 0.5, 1.5, function() TEXTE("gris", 60, 540, 32, "g", "PFD AND HUD") TEXTE("vert", 620, 540, 40, "d", "ON ILS") end) end)
			else
				TEXTE("gris", 60, 420, 32, "g", "BEARING") TEXTE("gris", 740, 420, 32, "g", "DISTANCE") TEXTE("gris", 60, 530, 32, "g", "COURSE") VAL("blanc", 620, 530, 50, "d", "%03.0f", "FMS_E_CRS") VAL("gris", 470, 530, 32, "d", "%s", "FMS_E_SENS")
				SI("FMS_E_COULEUR", 1.5, 2.5, function() VAL("blanc", 620, 420, 56, "d", "%03.0f", "FMS_E_BRG") VAL("blanc", 1300, 420, 56, "d", "%.1f NM", "FMS_E_DIST") VAL("cyan", 740, 530, 36, "g", "%s", "FMS_E_COTE") VAL("blanc", 1300, 530, 50, "d", "%.0f DEG", "FMS_E_ECART") end)
				SI("FMS_E_COULEUR", 0.5, 1.5, function() TEXTE("ambre", 620, 420, 56, "d", "- - -") TEXTE("ambre", 1300, 420, 56, "d", "- - -") end)
			end
			TEXTE("gris", 48, 656, 32, "g", "WHAT TO DO NOW") BOITE("pan2", "cyan", 24, 686, 1312, 90, 5) VAL("blanc", 680, 731, 46, "m", "%s", "FMS_E_SUITE")
			BLOC(24, 800, 1312, 190, "KEYS")
			if ils then touche(60, 872, "DEP / ARR", "ANOTHER AIRPORT") else touche(60, 872, "EXEC", "DIRECT TO THE STATION", "vert") touche(60, 922, "DEP / ARR", "AIRPORTS AND ILS") end
			touche(760, 872, "NAV DATA", ils and "TACAN" or "ANOTHER STATION") touche(760, 922, "CLR", "FLIGHT PLAN")
			VAL("ambre", 1312, 966, 28, "d", "%s", "FMS_MSG")
		end
		SI("FMS_VUE", 3.5, 5.5, choix) SI("FMS_VUE", 6.5, 7.5, choix)
		SI("FMS_VUE", 5.5, 6.5, function() regle(true) end) SI("FMS_VUE", 7.5, 8.5, function() regle(false) end)
		SI("FMS_VUE", 2.5, 3.5, function()
			BOITE("rgf", "rouge", 260, 300, 840, 250, 5) TEXTE("blanc", 680, 356, 42, "m", "DELETE THIS WAYPOINT ?") VAL("blanc", 680, 426, 32, "m", "%s", "FPL_POS") TEXTE("ambre", 520, 500, 36, "m", "EXEC  YES") TEXTE("blanc", 840, 500, 36, "m", "CLR  NO")
		end)
	end)
	page(18, "WEATHER RADAR", function()
		BLOC(240, 200, 880, 420, "SETTINGS")
		TEXTE("gris", 290, 300, 34, "g", "MODE") ETAT(1070, 300, 44, "d", "S_WXR_MODE", {{"OFF", "gris", -0.5, 0.5}, {"STANDBY", "cyan", 0.5, 1.5}, {"TEST", "ambre", 1.5, 2.5}, {"WEATHER", "vert", 2.5, 3.5}, {"WEATHER + TURB", "vert", 3.5, 4.5}, {"FORCED STANDBY", "cyan", 4.5, 5.5}})
		ligne(290, 400, 780, "ANTENNA TILT", "S_WXR_SITE", "%+.1f DEG", {{"cyan", -99, 99}}, 44) ligne(290, 500, 780, "GAIN", "S_WXR_GAIN", "%+.0f DB", {{"cyan", -99, 99}}, 44)
		SI("S_WXR_MODE", 4.5, 5.5, function() TEXTE("cyan", 680, 580, 28, "m", "TRANSMITTER INHIBITED ON GROUND") end)
		TEXTE("gris", 680, 720, 40, "m", "NO WEATHER RETURNS DISPLAYED")
	end)
	page(20, "TERRAIN", function()
		dofile(LockOn_Options.script_path.."Ecrans/adi.lua") -- grand horizon artificiel sur le relief
		FENETRE(BORDS(0, 57, 1360, 1020 - 57), function() ADI({x = 680, y = 500, rayon = 300, px = 15, bas = 640, cote = "_G"}) end)
		RECT("plaque", 12, 72, 400, 176)
		TEXTE("gris", 28, 104, 26, "g", "ALTITUDE") VAL("vert", 396, 104, 36, "d", "%.0f FT", "S_ALT")
		TEXTE("gris", 28, 160, 26, "g", "ABOVE GROUND")
		SI("S_RA_VU", 0.5, 1.5, function() VAL("vert", 396, 160, 36, "d", "%.0f FT", "E_RA") end)
		SI("S_RA_VU", -0.5, 0.5, function() TEXTE("gris", 396, 160, 30, "d", "> 2500 FT") end)
		TEXTE("gris", 28, 216, 26, "g", "HEADING") VAL("vert", 396, 216, 36, "d", "%03.0f", "NAV_CAP_TXT")
		SI("RCV_M", -0.5, 0.5, function() TEXTE("gris", 680, 960, 28, "m", RELIEF_CARTE.vue_3d and "TERRAIN LOADING" or "3D TERRAIN OFF") end)
	end)
	page(21, "CAMERA", function()
		BLOC(240, 200, 880, 400, "FORWARD CAMERA")
		etat(290, 310, 780, "IMAGE IN HUD", "S_CAMERA") etat(290, 410, 780, "SYNTHETIC RUNWAY", "PISTE_VUE", "SHOWN", "NOT IN VIEW") etat(290, 510, 780, "INFRARED CAMERA", "MB_AVANT_IMAGE", "READY", "NO PICTURE")
	end)
	-- pages 19 et 22 à 26 : dessinées par operateur.lua
	for i, t in pairs({[19] = "TRAFFIC", [22] = "ERIEYE RADAR", [23] = "ELECTRO-OPTICAL", [24] = "ESM", [25] = "LINK 16", [26] = "SELF PROTECTION"}) do TITRES[i] = t end
	page(27, "XPDR / IFF", dofile(LockOn_Options.script_path.."Ecrans/page_iff.lua"))
	-- menu des pages, par-dessus tout : curseurs du pylône
	SI("MENU_BAS", 0.5, 1.5, function()
		BOITE("pan", "cyan", 150, 170, 1060, 670, 4) RECT("pan2", 154, 174, 1052, 56) TEXTE("blanc", 680, 203, 34, "m", "PAGE SELECT")
		for i = 1, 27 do
			local x, y = 170 + math.floor((i - 1) / 9) * 340, 270 + (i - 1) % 9 * 60 -- mêmes places dans reglages_fenetres.lua, MENU : chaque ligne se clique
			BOITE("fond", "trait", x + 4, y - 26, 332, 52, 2)
			SI("MENU_CHOIX", i - 0.5, i + 0.5, function() BOITE("choix", "cyan", x + 4, y - 26, 332, 52, 4) end)
			TEXTE("gris", x + 44, y, 22, "d", tostring(i)) TEXTE("blanc", x + 56, y, #TITRES[i] > 18 and 20 or 24, "g", TITRES[i])
		end
		TEXTE("gris", 680, 810, 24, "m", "CLICK A PAGE     DISPLAY NEXT   ENTER SELECT   BACK CLOSE")
	end)
end)
