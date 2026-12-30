-- PFD : écran principal de vol. Calculs dans la DLL (S_*) et dans Systems/ecrans.lua (E_*).
DALLE_L, DALLE_H, LARGEUR = 0.307, 0.23, 1360
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
dofile(LockOn_Options.script_path.."Ecrans/adi.lua")
local rad = math.rad
-- DEMI (Ecrans/briques.lua) : écran de vol en hauteur, dans une moitié d'écran : 850 x 1275 pixels à lui, rubans rapprochés, rose sous l'horizon
local L, HT, DY = DEMI and 850 or LARGEUR, DEMI and 1275 or 1020, DEMI and 100 or 0
local CX, CY, PX = DEMI and 366 or 680, 372 + DY, 15 -- centre de l'horizon, pixels par degré
local RG = DEMI and 206 or 240 -- rayon de l'échelle de gîte
local PXR = math.deg(PX)        -- pixels par radian
local COTE = ({ECRAN_1 = "_G", ECRAN_3 = "_D"})[ECRAN] or "_B" -- centrale, données air, directeur de vol et course de ce côté ; _B : côté reporté sur l'écran du bas
local function valide(p, dessin) SI(p..COTE, 0.5, 1.5, dessin) end
local function drapeau(p, x, y, t) SI(p..COTE, -0.5, 0.5, function() BOITE("noir", "rouge", x - 50, y - 25, 100, 50, 4) TEXTE("rouge", x, y, 36, "m", t) end) end

local function page()
	-- ------------------------------------------------ horizon
	drapeau("S_ATT_OK", CX, CY - 60, "ATT")
	valide("S_ATT_OK", function() FENETRE(BORDS(0, 0, L, HT), function()
		ADI({x = CX, y = CY, rayon = RG, px = PX, bas = DEMI and 360 or 404, cote = COTE, fond = ECRAN == "ECRAN_3" and "PFD_FOND_3" or "PFD_FOND_1"})
	end) end)
	DECALER(0, DY, function() FENETRE(BORDS(0, 0, L, 662), function()
		SI("S_AP_ALERTE", 0.5, 1.5, function() BOITE("noir", "rouge", CX - 74, 210, 148, 46, 4) TEXTE("rouge", CX, 233, 34, "m", "AP OFF") end)
		SI("E_DECRO", 0.5, 1.5, function() BOITE("rgf", "rouge", CX - 110, 486, 220, 56, 5) TEXTE("blanc", CX, 514, 42, "m", "STALL") end)
		SI("CM_ALERTE", 0.5, 2.5, function() BOITE("rgf", "rouge", CX - 200, 566, 400, 52, 5) VAL("blanc", CX, 592, 34, "m", "%s", "CM_ALERTE_T")
			for v, q in pairs({[1] = {"vert", "USE %s"}, [0] = {"ambre", "SET %s"}, [-1] = {"rouge", "NO %s LEFT"}}) do SI("CM_CONSEIL", 0.5, 3.5, function() SI("CM_CONSEIL_OK", v - 0.5, v + 0.5, function() RECT("noir", CX - 200, 620, 400, 38) VAL(q[1], CX, 640, 32, "m", q[2], "CM_CONSEIL_T") end) end) end
		end)
		SI("CM_VERROU", 0.5, 1.5, function() BOITE("noir", "ambre", CX - 180, 572, 360, 44, 4) VAL("ambre", CX, 594, 30, "m", "%s", "CM_VERROU_T") end) -- missile : Systems/contre_mesures.lua
	end) end)

	-- ------------------------------------------------ vitesse
	local Y0, H, C, PV = 130, 484, 372, 5
	DECALER(DEMI and -24 or 0, DY, function()
	SI("S_SRC_IRS"..COTE, 2.5, 3.5, function() TEXTE("ambre", 210, 596, 26, "g", "IRS 3") end) SI("S_SRC_ADC"..COTE, 2.5, 3.5, function() TEXTE("ambre", 300, 596, 26, "g", "ADC 3") end)
	drapeau("S_ADC_OK", 123, C, "IAS")
	valide("S_ADC_OK", function()
	RECT("vitre", 46, Y0 - 52, 138, H + 52) RECT("bleu", 46, Y0 - 3, 138, 2)
	FENETRE(BORDS(40, Y0, 160, H), function()
		REPERE(62, C, {dy = {"H_VIT_RESTE", PV}}, function() for i = -5, 5 do
			RECT("blanc", 90, -i * 10 * PV - 1.5, 19, 3) VAL("blanc", 82, -i * 10 * PV, 32, "d", "%.0f", "H_VIT_"..(i + 6), {si = {{"H_VIT_"..(i + 6), 29, 2000}}})
		end end)
		RECT("blanc", 168, Y0, 4, H)
		-- limites : elles glissent d'après leur écart à la vitesse actuelle
		REPERE(172, C, {dy = {"E_VMO_Y", 1}}, function() for i = 0, 40 do RECT(i % 2 == 0 and "rouge" or "noir", 0, -14 * i - 14, 12, 14) end end)
		SI("S_SOL_VOL", -0.5, 0.5, function()
			REPERE(172, C, {dy = {"E_VLS_Y", 1}}, function() RECT("ambre", 0, 0, 12, 600) end)
			REPERE(172, C, {dy = {"E_VSW_Y", 1}}, function() for i = 0, 40 do RECT(i % 2 == 0 and "rouge" or "noir", 0, 14 * i, 12, 14) end end)
		end)
		-- tendance à dix secondes
		SI("E_TEND_HAUT", 0.5, 1.5, function()
			FENETRE(BORDS(156, Y0, 14, C - Y0), function() REPERE(163, C, {dy = {"S_TEND", -PV}}, function() RECT("vert", -2.5, 0, 5, 700) end) end)
		end)
		SI("E_TEND_BAS", 0.5, 1.5, function()
			FENETRE(BORDS(156, C, 14, Y0 + H - C), function() REPERE(163, C, {dy = {"S_TEND", -PV}}, function() RECT("vert", -2.5, -700, 5, 700) end) end)
		end)
		-- vitesse choisie
		REPERE(184, C, {dy = {"E_SEL_VIT_Y", 1}}, function() POLY("mag", {{-14, 0}, {2, -16}, {14, -16}, {14, 16}, {2, 16}}) end)
	end)
	FENETRE(BORDS(186, Y0, 90, H), function()
		for _, v in ipairs({{"V1", "E_V1_Y", 1}, {"VR", "E_VR_Y", 1}, {"V2", "E_V2_Y", 1}, {"REF", "E_VREF_Y", 2}}) do
			SI("S_VVUES", v[3] - 0.5, v[3] + 0.5, function()
				REPERE(186, C, {dy = {v[2], 1}}, function() RECT("cyan", 0, -2, 18, 4) TEXTE("cyan", 24, 0, 25, "g", v[1]) end)
			end)
		end
	end)
	-- compteur de vitesse : dizaines fixes, unités qui roulent
	POLY("blanc", {{28, C - 52}, {148, C - 52}, {148, C + 52}, {28, C + 52}}) POLY("blanc", {{148, C - 17}, {168, C}, {148, C + 17}})
	POLY("noir", {{31, C - 49}, {145, C - 49}, {145, C + 49}, {31, C + 49}}) POLY("noir", {{145, C - 14}, {162, C}, {145, C + 14}})
	VALC({{"vert", -1, 0.5}, {"ambre", 0.5, 1.5}, {"rouge", 1.5, 2.5}}, 108, C, 52, "d", "%.0f", "E_CAS_DIZ", "E_CAS_ETAT")
	TAMBOUR("vert", 109, C - 48, 32, 96, 50, 44, "E_CAS_UNI", {"0", "1", "2", "3", "4", "5", "6", "7", "8", "9"})
	SI("S_EN_MACH", -0.5, 0.5, function() VALC({{"cyan", -0.5, 0.5}, {"mag", 0.5, 1.5}}, 115, Y0 - 28, 38, "m", "%.0f", "S_SEL_IAS", "S_VIT_FMS") end)
	SI("S_EN_MACH", 0.5, 1.5, function() VALC({{"cyan", -0.5, 0.5}, {"mag", 0.5, 1.5}}, 115, Y0 - 28, 38, "m", "M %.2f", "S_SEL_MACH", "S_VIT_FMS") end)
	SI("S_VIT_FMS", 0.5, 1.5, function() TEXTE("mag", 115, Y0 - 66, 24, "m", "FMS") end) SI("S_VIT_FMS", -0.5, 0.5, function() TEXTE("cyan", 115, Y0 - 66, 24, "m", "MAN") end)
	SI("S_MACH", 0.3, 2, function() VAL("vert", 123, Y0 + H + 26, 33, "m", "M %.3f", "S_MACH") end)
	SI("S_MACH", -1, 0.3, function() VAL("gris", 123, Y0 + H + 26, 28, "m", "M %.2f", "S_MACH") end)
	-- vitesse vraie et vitesse sol, à côté du ruban (qui, lui, montre la vitesse indiquée)
	RECT("vitre", 46, Y0 + H + 4, 398, 44)
	TEXTE("gris", 204, Y0 + H + 27, 24, "g", "TAS") VAL("vert", 314, Y0 + H + 27, 31, "d", "%.0f", "S_TAS")
	TEXTE("gris", 330, Y0 + H + 27, 24, "g", "GS") VAL("vert", 434, Y0 + H + 27, 31, "d", "%.0f", "S_SOL")

	end) end)
	-- ------------------------------------------------ altitude
	DECALER(DEMI and -464 or 0, DY, function()
	drapeau("S_ADC_OK", 1107, C, "ALT") drapeau("S_ADC_OK", 1268, C, "VS")
	valide("S_ADC_OK", function()
	local PA = 0.42 -- pixels par pied
	RECT("vitre", 1036, Y0 - 52, 142, H + 100) RECT("bleu", 1036, Y0 - 3, 142, 2)
	FENETRE(BORDS(1024, Y0, 166, H), function()
		REPERE(1036, C, {dy = {"E_ALT_RESTE", PA}}, function()
			for i = -8, 9 do RECT("blanc", 0, -i * 100 * PA - 1.5, i % 2 == 0 and 20 or 12, 3) end
			for i = -3, 4 do VAL("blanc", 134, -i * 200 * PA, 29, "d", "%.0f", "E_ALT_"..(i + 4)) end
		end)
		-- sol, altitude choisie, minima
		SI("S_RA_VU", 0.5, 1.5, function() REPERE(1036, C, {dy = {"S_RA", PA}}, function() RECT("noir", 0, 0, 142, 1100) RECT("jaune", 0, 0, 142, 5) for i = 0, 34 do TRAIT("jaune", 0, i * 22 - 100, 142, i * 22 + 42, 4) end end) end)
		REPERE(1036, C, {dy = {"E_SEL_ALT_Y", 1}}, function() POLY("mag", {{14, 0}, {-2, -26}, {-12, -26}, {-12, 26}, {-2, 26}}) end)
	end)
	RECT("blanc", 1034, Y0, 4, H)
	POLY("blanc", {{1052, C - 44}, {1206, C - 44}, {1206, C + 44}, {1052, C + 44}}) POLY("blanc", {{1052, C - 14}, {1036, C}, {1052, C + 14}})
	POLY("noir", {{1055, C - 41}, {1203, C - 41}, {1203, C + 41}, {1055, C + 41}}) POLY("noir", {{1055, C - 11}, {1041, C}, {1055, C + 11}})
	VAL("vert", 1156, C, 44, "d", "%.0f", "E_ALT_CENT")
	SI("E_ALT_CENT", -99, 99.5, function() for i = 0, 2 do TRAIT("vert", 1060 + i * 9, C + 15, 1070 + i * 9, C - 15, 3) end end) -- hachures : moins de 10 000 pieds
	TAMBOUR("vert", 1157, C - 40, 45, 80, 34, 33, "E_ALT_DIZ", {"00", "20", "40", "60", "80"})
	VAL("mag", 1107, Y0 - 28, 36, "m", "%.0f", "S_SEL_ALT")
	SI("S_EN_METRES", 0.5, 1.5, function() -- couronne FT / M du bandeau : altitude choisie et altitude de l'avion en mètres, en plus des pieds
		RECT("noir", 1036, Y0, 142, 36) VAL("mag", 1107, Y0 + 18, 28, "m", "%.0f M", "S_SEL_ALT_M") RECT("noir", 1052, C - 80, 154, 36) VAL("vert", 1129, C - 62, 28, "m", "%.0f M", "S_ALT_M")
	end)
	SI("S_STD", 0.5, 1.5, function() TEXTE("cyan", 1107, Y0 + H + 26, 33, "m", "STD") end)
	SI("S_STD", -0.5, 0.5, function() VAL("cyan", 1107, Y0 + H + 26, 31, "m", "%.0f hPa", "S_QNH") end)

	-- ------------------------------------------------ vitesse verticale (échelle resserrée vers le haut)
	local function yv(v) return C - (v < 0 and -1 or 1) * math.sqrt(math.min(4000, math.abs(v)) / 4000) * 210 end
	RECT("vitre", 1226, C - 225, 84, 450)
	for _, v in ipairs({500, 1000, 2000, 4000}) do for _, s in ipairs({-1, 1}) do
		TRAIT("blanc", 1262, yv(s * v), 1288, C + (yv(s * v) - C) * 0.86, 4)
	end end
	RECT("blanc", 1262, C - 2, 26, 4)
	for _, v in ipairs({500, 1000, 2000, 4000}) do for _, s in ipairs({-1, 1}) do TEXTE("blanc", 1254, yv(s * v), 26, "d", v == 500 and ".5" or tostring(v / 1000)) end end
	SI("E_VS_SENS", 0.5, 1.5, function() FENETRE(BORDS(1290, C - 225, 14, 225), function() REPERE(1290, C, {dy = {"E_VS_Y", 1}}, function() RECT("vert", 0, 0, 12, 300) end) end) end)
	SI("E_VS_SENS", -1.5, -0.5, function() FENETRE(BORDS(1290, C, 14, 225), function() REPERE(1290, C, {dy = {"E_VS_Y", 1}}, function() RECT("vert", 0, -300, 12, 300) end) end) end)
	SI("E_VS_GRAND", 0.5, 1.5, function() VAL("vert", 1268, C - 246, 30, "m", "%.0f", "E_VS_TXT", {si = {{"E_VS_SENS", 0.5, 1.5}}}) VAL("vert", 1268, C + 248, 30, "m", "%.0f", "E_VS_TXT", {si = {{"E_VS_SENS", -1.5, -0.5}}}) end)

	end) end) -- fin des données air
	DECALER(DEMI and -185 or 0, 0, function()
	-- ------------------------------------------------ bandeau des modes : gaz, latéral, état, vertical
	RECT("vitre", 200, 0, 820, 98)
	for i = 1, 3 do RECT("blanc", 200 + i * 205, 4, 3, 90) end
	VAL("vert", 302, 34, 33, "m", "%s", "S_FMA_AT") VAL("vert", 507, 34, 33, "m", "%s", "S_FMA_LAT") VAL("vert", 917, 34, 33, "m", "%s", "S_FMA_VER")
	VAL("blanc", 507, 74, 26, "m", "%s", "S_FMA_LAT_ARME") VAL("blanc", 975, 74, 25, "m", "%s", "S_FMA_VER_ARME")
	SI("S_AP", 0.5, 1.5, function() TEXTE("vert", 712, 20, 28, "m", "AP1") end)
	SI("S_AP", -0.5, 0.5, function() TEXTE("blanc", 712, 20, 24, "m", "MANUAL") end)
	RECT("blanc", 676, 47, 74, 4) POLY("blanc", {{662, 49}, {680, 41}, {680, 57}}) -- côté qui commande : pilote
	SI("S_AT", 0.5, 1.5, function() TEXTE("vert", 742, 78, 26, "m", "AT1") end)
	SI("S_YD", 0.5, 1.5, function() TEXTE("vert", 676, 78, 26, "m", "YD") end)
	SI("S_YD", -0.5, 0.5, function() TEXTE("ambre", 676, 78, 26, "m", "YD") end)
	SI("S_FD"..COTE, -0.5, 0.5, function() TEXTE("blanc", 214, 124, 28, "g", "FD OFF") end)
	RECT("noir", 962, 108, 60, 32) TEXTE("blanc", 992, 125, 28, "m", "SVS")
	SI("E_VS_MODE", 0.5, 1.5, function() VAL("mag", 870, 74, 25, "m", "%.0f", "S_SEL_VS") end)

	SI("S_PROT", 0.5, 1.5, function() BOITE("fond", "ambre", 200, 106, 820, 44, 2) TEXTE("ambre", 610, 128, 30, "m", "ADD THRUST TO CLIMB") end) -- FLC ou VNAV sans automanette : la poussée manque
	SI("S_PROT", 1.5, 3.5, function() BOITE("fond", "ambre", 200, 106, 820, 44, 2) TEXTE("ambre", 610, 128, 30, "m", "LOW SPEED - ADD THRUST") end) -- le pilote auto baisse le nez : à toi de pousser
	SI("S_PROT", 3.5, 4.5, function() BOITE("fond", "ambre", 200, 106, 820, 44, 2) TEXTE("ambre", 610, 128, 30, "m", "VNAV HELD - RESET ALT KNOB") end) -- VNAV voudrait monter ou descendre, l'altitude choisie à la molette l'arrête
	end)
	-- ------------------------------------------------ ILS, radiosonde, minima
	SI("E_ILS", 0.5, 1.5, function()
		local YL = DEMI and 796 or 611
		RECT("vitre", CX - 172, YL - 23, 344, 46)
		for _, d in ipairs({-140, -70, 70, 140}) do CERCLE("blanc", CX + d, YL, 8, 3.5) end
		RECT("blanc", CX - 2.5, YL - 19, 5, 38)
		REPERE(CX, YL, {dx = {"E_LOC", 140}}, function() POLY("fond", {{0, -23}, {27, 0}, {0, 23}, {-27, 0}}) POLY("mag", {{0, -19}, {22, 0}, {0, 19}, {-22, 0}}) end)
		DECALER(DEMI and -464 or 0, DY, function()
		RECT("vitre", 992, C - 166, 36, 332) RECT("blanc", 992, C - 2.5, 36, 5)
		for _, d in ipairs({-140, -70, 70, 140}) do CERCLE("blanc", 1010, C + d, 8, 3.5) end
		REPERE(1010, C, {dy = {"E_GS", 140}}, function() POLY("fond", {{0, -27}, {23, 0}, {0, 27}, {-23, 0}}) POLY("mag", {{0, -22}, {19, 0}, {0, 22}, {-19, 0}}) end)
		end)
	end)
	SI("S_RA_VU", 0.5, 1.5, function()
		RECT("vitre", CX - 70, 540 + DY, 140, 46)
		VALC({{"vert", -0.5, 0.5}, {"ambre", 0.5, 1.5}}, CX, 563 + DY, 42, "m", "%.0f", "E_RA", "S_MINIMA_VU")
	end)
	SI("S_MINIMA_VU", 0.5, 1.5, function() TEXTE("ambre", DEMI and CX or 860, DEMI and 706 or 563, 32, "m", "MINIMUMS") end)

	-- ------------------------------------------------ rose des caps
	if not DEMI then RECT("vitre", 12, 672, 344, 340) RECT("vitre", 1120, 632 + 42, 228, 338) end
	local RX, RY, Q = DEMI and 425 or CX, DEMI and 1194 or 978, 256
	drapeau("S_CAP_OK", RX, RY - 90, "HDG")
	valide("S_CAP_OK", function()
	FENETRE(DEMI and BORDS(140, 912, 570, 304) or BORDS(300, 700, 760, 320), function()
		do local q = {} for i = 0, 47 do q[#q + 1] = {POL(RX, RY, 276, i * 7.5)} end POLY("vitre", q) end
		-- relief sous la rose, comme sur la carte : le bord de la rose est à la portée choisie
		dofile(LockOn_Options.script_path.."Ecrans/relief_dessin.lua")
		SI("RCP_M", 0.5, 2.5, function()
			do local q = {} for i = 0, 47 do q[#q + 1] = {POL(RX, RY, Q, i * 7.5)} end FENETRE(q, function() RELIEF_PLAT(poser_metres, RX * K, -RY * K, Q * K / 0.1250, true) end) end
			VAL("cyan", RX - 132, RY - 132, 26, "m", "%.0f", "NAV_PORTEE_DEMI")
			CERCLE("trait", RX, RY, Q / 2, 2)
		end)
		REPERE(RX, RY, {rot = {"S_CAP", 1}}, function()
			for a = 0, 355, 5 do
				local x1, y1 = POL(0, 0, Q, a) local x2, y2 = POL(0, 0, Q - (a % 10 == 0 and 20 or 11), a)
				TRAIT("blanc", x1, y1, x2, y2, 3)
			end
			for a = 0, 330, 30 do
				local x, y = POL(0, 0, Q - 42, a)
				TEXTE("blanc", x, y, 32, "m", ({[0] = "N", [90] = "E", [180] = "S", [270] = "W"})[a] or tostring(a / 10), {rot = -a})
			end
		end)
		-- cap choisi
		REPERE(RX, RY, {rot = {"E_BUG_CAP", 1}}, function() for _, k in ipairs({-1, 1}) do POLY("cyan", {{k * 22, -Q - 13}, {k * 22, -Q + 3}, {k * 9, -Q + 3}, {0, -Q - 8}, {0, -Q - 13}}) end end)
		-- route au sol
		REPERE(RX, RY, {rot = {"E_ROUTE_SOL", 1}}, function() for y = 60, Q - 80, 30 do RECT("vert", -2, -y - 16, 4, 16) end POLY("vert", {{0, -Q + 2}, {9, -Q + 16}, {0, -Q + 30}, {-9, -Q + 16}}) end)
		-- aiguille de route et barre d'écart
		SI("E_CDI_VU", 0.5, 1.5, function()
			REPERE(RX, RY, {rot = {"E_CDI_ROT", 1}}, function()
				RECT("mag", -3, -Q + 74, 6, 74) POLY("mag", {{0, -Q + 52}, {-15, -Q + 80}, {15, -Q + 80}})
				RECT("mag", -3, 108, 6, 74)
				for _, d in ipairs({-90, -45, 45, 90}) do CERCLE("blanc", d, 0, 6, 3) end
				REPERE(0, 0, {dx = {"E_CDI", 45}}, function() RECT("mag", -3, -98, 6, 196) end)
			end)
		end)
		-- avion
		RECT("blanc", RX - 3, RY - 28, 6, 52) RECT("blanc", RX - 28, RY - 10, 56, 6) RECT("blanc", RX - 12, RY + 14, 24, 5)
	end)
	POLY("blanc", {{RX, RY - Q - 2}, {RX - 10, RY - Q - 16}, {RX + 10, RY - Q - 16}})
	BOITE("noir", "blanc", RX - 50, RY - 310, 100, 40, 3)
	VAL("vert", RX, RY - 290, 38, "m", "%03.0f", "E_CAP")
	end)
	if DEMI then -- l'essentiel, de part et d'autre de la rose
		RECT("vitre", 8, 846, 236, 112) RECT("vitre", 606, 846, 236, 112)
		SI("E_SOURCE_ILS", -0.5, 0.5, function() TEXTE("mag", 20, 866, 27, "g", "FMS 1") SI("NAV_POINT", 0.5, 1.5, function() VAL("mag", 20, 902, 29, "g", "%s", "NAV_NOM") VAL("mag", 20, 938, 27, "g", "%.1f NM", "NAV_DIST") end) end)
		SI("E_SOURCE_ILS", 0.5, 1.5, function() VAL("vert", 20, 866, 27, "g", "ILS %s", "ILS_INDICATIF") VAL("vert", 20, 902, 27, "g", "CRS %03.0f", "E_ILS_CAP") VAL("vert", 20, 938, 27, "g", "%.1f NM", "E_ILS_NM") end)
		TEXTE("blanc", 618, 866, 27, "g", "HDG") VAL("cyan", 830, 866, 29, "d", "%03.0f", "S_SEL_CAP")
		ETAT(618, 902, 27, "g", "S_MINIMA_BARO", {{"DH", "blanc", -0.5, 0.5}, {"MDA", "blanc", 0.5, 1.5}}) VAL("cyan", 830, 902, 29, "d", "%.0f", "S_MINIMA")
		TEXTE("blanc", 618, 938, 27, "g", "WIND") VAL("blanc", 758, 938, 27, "d", "%03.0f", "S_VENT_DE") VAL("blanc", 830, 938, 27, "d", "/%.0f", "S_VENT")
		return
	end
	-- colonne gauche : source, route, point suivant
	SI("E_SOURCE_ILS", -0.5, 0.5, function()
		TEXTE("mag", 30, 700, 32, "g", "FMS 1")
		SI("NAV_POINT", 0.5, 1.5, function()
			VAL("mag", 30, 744, 30, "g", "DTK %03.0f", "E_DTK")
			VAL("mag", 30, 788, 32, "g", "%s", "NAV_NOM") VAL("mag", 30, 832, 30, "g", "%.1f NM", "NAV_DIST") VAL("mag", 30, 876, 28, "g", "ETE %s", "NAV_TEMPS")
		end)
	end)
	SI("E_SOURCE_ILS", 0.5, 1.5, function()
		VAL("vert", 30, 700, 32, "g", "ILS %s", "ILS_INDICATIF") VAL("vert", 30, 744, 30, "g", "%.2f", "ILS_FREQ") VAL("vert", 30, 788, 30, "g", "CRS %03.0f", "E_ILS_CAP") VAL("vert", 30, 832, 30, "g", "%.1f NM", "E_ILS_NM")
		VAL("blanc", 30, 876, 26, "g", "%s", "ILS_NOM")
	end)
	VAL("cyan", 30, 918, 28, "g", "CRS %03.0f", "S_CRS"..COTE)
	VAL("blanc", 30, 954, 28, "g", "WIND %03.0f", "S_VENT_DE") VAL("blanc", 232, 954, 28, "g", "/ %.0f", "S_VENT")
	SI("S_VENT", 2, 400, function() REPERE(330, 950, {rot = {"S_VENT_REL", 1}}, function() RECT("blanc", -2, -26, 4, 40) POLY("blanc", {{0, -34}, {-10, -14}, {10, -14}}) end) end)
	-- colonne droite
	for i, l in ipairs({{"TAS KMH", "S_TAS_KMH", "%.0f"}, {"GS KMH", "S_SOL_KMH", "%.0f"}, {"SAT", "S_SAT", "%.0f C"}, {"TAT", "S_TAT", "%.0f C"}}) do
		TEXTE("blanc", 1132, 656 + i * 44, 28, "g", l[1]) VAL("blanc", 1330, 656 + i * 44, 30, "d", l[3], l[2])
	end
	TEXTE("blanc", 1132, 876, 28, "g", "HDG") VAL("cyan", 1330, 876, 30, "d", "%03.0f", "S_SEL_CAP")
	ETAT(1132, 920, 28, "g", "S_MINIMA_BARO", {{"DH", "blanc", -0.5, 0.5}, {"MDA", "blanc", 0.5, 1.5}}) VAL("cyan", 1330, 920, 30, "d", "%.0f", "S_MINIMA")
	VAL("blanc", 1330, 954, 28, "d", "%s", "NAV_HEURE")
end
local e = ECRAN:match("^ECRAN_([13])$")
PAGE(function() if e then SI("FEN_"..e, DEMI and 1.5 or -0.5, DEMI and 2.5 or 1.5, page) else page() end end)
