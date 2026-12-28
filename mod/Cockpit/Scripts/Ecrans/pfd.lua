-- PFD : écran principal de vol. Calculs dans la DLL (S_*) et dans Systems/ecrans.lua (E_*).
DALLE_L, DALLE_H, LARGEUR = 0.307, 0.23, 1360
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
local rad = math.rad
local CX, CY, PX = 680, 372, 15 -- centre de l'horizon, pixels par degré
local PXR = math.deg(PX)        -- pixels par radian
local COTE = ({ECRAN_1 = "_G", ECRAN_3 = "_D"})[ECRAN] or "_B" -- centrale, données air, directeur de vol et course de ce côté ; _B : côté reporté sur l'écran du bas
local function valide(p, dessin) SI(p..COTE, 0.5, 1.5, dessin) end
local function drapeau(p, x, y, t) SI(p..COTE, -0.5, 0.5, function() BOITE("noir", "rouge", x - 50, y - 25, 100, 50, 4) TEXTE("rouge", x, y, 36, "m", t) end) end

PAGE(function()
	-- ------------------------------------------------ horizon
	drapeau("S_ATT_OK", CX, CY - 60, "ATT")
	valide("S_ATT_OK", function() FENETRE(BORDS(0, 0, LARGEUR, 662), function()
		REPERE(CX, CY, {rot = {"S_ROULIS", 1}}, function()
			REPERE(0, 0, {dy = {"E_TANG", PXR}}, function()
				RECT("ciel", -1100, -1900, 2200, 1900)
				RECT("terre", -1100, 0, 2200, 1900)
				RECT("blanc", -1100, -2, 2200, 4)
			end)
		end)
		-- échelle de tangage, coupée autour du centre
		FENETRE(BORDS(CX - 200, CY - 196, 400, 404), function()
			REPERE(CX, CY, {rot = {"S_ROULIS", 1}}, function()
				REPERE(0, 0, {dy = {"E_TANG", PXR}}, function()
					for a = -90, 90, 2.5 do
						local y, l = -a * PX, a % 10 == 0 and 92 or a % 5 == 0 and 50 or 24
						if a ~= 0 and (math.abs(a) <= 30 or a % 5 == 0) then RECT("blanc", -l, y - 1.5, 2 * l, 3) end
					end
					for a = 40, 80, 20 do -- chevrons : retour vers l'horizon
						for _, s in ipairs({-1, 1}) do
							local y = -s * a * PX
							LIGNES("rouge", {{-60, y - s * 60}, {0, y}, {60, y - s * 60}}, 8)
						end
					end
					for a = -90, 90, 10 do if a ~= 0 then
						for _, k in ipairs({-1, 1}) do TEXTE("blanc", k * 112, -a * PX, 27, k < 0 and "d" or "g", tostring(math.abs(a))) end
					end end
				end)
			end)
		end)
		-- arc de gîte fixe, index mobile et bille
		ARC("blanc", CX, CY, 240, -60, 60, 4)
		for _, a in ipairs({-60, -45, -30, -20, -10, 10, 20, 30, 45, 60}) do
			local x1, y1 = POL(CX, CY, 240, a) local x2, y2 = POL(CX, CY, a % 30 == 0 and 262 or 252, a)
			TRAIT("blanc", x1, y1, x2, y2, 4)
		end
		POLY("blanc", {{CX, CY - 242}, {CX - 13, CY - 264}, {CX + 13, CY - 264}})
		REPERE(CX, CY, {rot = {"S_ROULIS", 1}}, function()
			SI("E_GITE_FORTE", -0.5, 0.5, function() POLY("blanc", {{0, -237}, {-15, -212}, {15, -212}}) end)
			SI("E_GITE_FORTE", 0.5, 1.5, function() POLY("ambre", {{0, -237}, {-15, -212}, {15, -212}}) end)
			REPERE(0, 0, {dx = {"S_BILLE", 34}}, function() RECT("blanc", -16, -207, 32, 8) end)
		end)
		-- directeur de vol
		SI("S_FD"..COTE, 0.5, 1.5, function()
			REPERE(CX, CY, {dy = {"E_FD_Y", 1}}, function() RECT("mag", -130, -3, 260, 6) end)
			REPERE(CX, CY, {dx = {"E_FD_X", 1}}, function() RECT("mag", -3, -120, 6, 240) end)
		end)
		-- maquette
		for _, k in ipairs({-1, 1}) do
			POLY("ambre", {{CX + k * 208, CY - 9}, {CX + k * 74, CY - 9}, {CX + k * 74, CY + 9}, {CX + k * 208, CY + 9}})
			POLY("ambre", {{CX + k * 92, CY - 9}, {CX + k * 74, CY - 9}, {CX + k * 74, CY + 30}, {CX + k * 92, CY + 30}})
			POLY("noir", {{CX + k * 204, CY - 5}, {CX + k * 78, CY - 5}, {CX + k * 78, CY + 5}, {CX + k * 204, CY + 5}})
			POLY("noir", {{CX + k * 88, CY - 5}, {CX + k * 78, CY - 5}, {CX + k * 78, CY + 26}, {CX + k * 88, CY + 26}})
		end
		RECT("ambre", CX - 9, CY - 9, 18, 18) RECT("noir", CX - 5, CY - 5, 10, 10)
		-- vecteur vitesse
		SI("E_VECTEUR", 0.5, 1.5, function()
			REPERE(CX, CY, {dx = {"E_FPV_X", 1}, dy = {"E_FPV_Y", 1}}, function()
				CERCLE("vert", 0, 0, 13, 4)
				RECT("vert", -37, -2, 24, 4) RECT("vert", 13, -2, 24, 4) RECT("vert", -2, -29, 4, 16)
			end)
		end)
	end) end)
	FENETRE(BORDS(0, 0, LARGEUR, 662), function()
		SI("S_AP_ALERTE", 0.5, 1.5, function() BOITE("noir", "rouge", CX - 74, 210, 148, 46, 4) TEXTE("rouge", CX, 233, 34, "m", "AP OFF") end)
		SI("E_DECRO", 0.5, 1.5, function() BOITE("rgf", "rouge", CX - 110, 486, 220, 56, 5) TEXTE("blanc", CX, 514, 42, "m", "STALL") end)
		SI("CM_ALERTE", 0.5, 2.5, function() BOITE("rgf", "rouge", CX - 200, 566, 400, 52, 5) VAL("blanc", CX, 592, 34, "m", "%s", "CM_ALERTE_T")
			for v, q in pairs({[1] = {"vert", "USE %s"}, [0] = {"ambre", "SET %s"}, [-1] = {"rouge", "NO %s LEFT"}}) do SI("CM_CONSEIL", 0.5, 3.5, function() SI("CM_CONSEIL_OK", v - 0.5, v + 0.5, function() RECT("noir", CX - 200, 620, 400, 38) VAL(q[1], CX, 640, 32, "m", q[2], "CM_CONSEIL_T") end) end) end
		end)
		SI("CM_VERROU", 0.5, 1.5, function() BOITE("noir", "ambre", CX - 180, 572, 360, 44, 4) VAL("ambre", CX, 594, 30, "m", "%s", "CM_VERROU_T") end) -- missile : Systems/contre_mesures.lua
	end)

	-- ------------------------------------------------ vitesse
	local Y0, H, C, PV = 130, 484, 372, 5
	SI("S_SRC_IRS"..COTE, 2.5, 3.5, function() TEXTE("ambre", 250, 640, 26, "g", "IRS 3") end) SI("S_SRC_ADC"..COTE, 2.5, 3.5, function() TEXTE("ambre", 340, 640, 26, "g", "ADC 3") end)
	drapeau("S_ADC_OK", 123, C, "IAS") drapeau("S_ADC_OK", 1107, C, "ALT") drapeau("S_ADC_OK", 1268, C, "VS")
	valide("S_ADC_OK", function()
	RECT("ruban", 62, Y0, 122, H)
	FENETRE(BORDS(40, Y0, 160, H), function()
		REPERE(62, C, {dy = {"E_CAS", PV}}, function()
			for v = 40, 420, 10 do RECT("blanc", v % 20 == 0 and 104 or 110, -v * PV - 1.5, v % 20 == 0 and 18 or 12, 3) end
			for v = 40, 420, 20 do TEXTE("blanc", 96, -v * PV, 29, "d", tostring(v)) end
		end)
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
	POLY("blanc", {{28, C - 38}, {158, C - 38}, {158, C + 38}, {28, C + 38}}) POLY("blanc", {{158, C - 14}, {174, C}, {158, C + 14}})
	POLY("noir", {{31, C - 35}, {155, C - 35}, {155, C + 35}, {31, C + 35}}) POLY("noir", {{155, C - 11}, {169, C}, {155, C + 11}})
	VALC({{"vert", -1, 0.5}, {"ambre", 0.5, 1.5}, {"rouge", 1.5, 2.5}}, 118, C, 50, "d", "%.0f", "E_CAS_DIZ", "E_CAS_ETAT")
	TAMBOUR("vert", 119, C - 35, 34, 70, 46, 44, "E_CAS_UNI", {"0", "1", "2", "3", "4", "5", "6", "7", "8", "9"})
	BOITE("noir", "trait", 62, Y0 - 52, 122, 48)
	SI("S_EN_MACH", -0.5, 0.5, function() VALC({{"cyan", -0.5, 0.5}, {"mag", 0.5, 1.5}}, 123, Y0 - 28, 38, "m", "%.0f", "S_SEL_IAS", "S_VIT_FMS") end)
	SI("S_EN_MACH", 0.5, 1.5, function() VALC({{"cyan", -0.5, 0.5}, {"mag", 0.5, 1.5}}, 123, Y0 - 28, 38, "m", "M %.2f", "S_SEL_MACH", "S_VIT_FMS") end)
	SI("S_VIT_FMS", 0.5, 1.5, function() TEXTE("mag", 123, Y0 - 66, 24, "m", "FMS") end) SI("S_VIT_FMS", -0.5, 0.5, function() TEXTE("cyan", 123, Y0 - 66, 24, "m", "MAN") end)
	SI("S_MACH", 0.3, 2, function() VAL("vert", 123, Y0 + H + 26, 33, "m", "M %.3f", "S_MACH") end)
	SI("S_MACH", -1, 0.3, function() VAL("gris", 123, Y0 + H + 26, 28, "m", "M %.2f", "S_MACH") end)
	-- vitesse vraie et vitesse sol, à côté du ruban (qui, lui, montre la vitesse indiquée)
	BOITE("noir", "trait", 194, Y0 + H + 6, 250, 40, 2)
	TEXTE("gris", 204, Y0 + H + 27, 24, "g", "TAS") VAL("vert", 314, Y0 + H + 27, 31, "d", "%.0f", "S_TAS")
	TEXTE("gris", 330, Y0 + H + 27, 24, "g", "GS") VAL("vert", 434, Y0 + H + 27, 31, "d", "%.0f", "S_SOL")

	-- ------------------------------------------------ altitude
	local PA = 0.42 -- pixels par pied
	RECT("ruban", 1036, Y0, 142, H)
	FENETRE(BORDS(1024, Y0, 166, H), function()
		REPERE(1036, C, {dy = {"E_ALT_RESTE", PA}}, function()
			for i = -8, 9 do RECT("blanc", 0, -i * 100 * PA - 1.5, i % 2 == 0 and 16 or 10, 3) end
			for i = -3, 4 do VAL("blanc", 134, -i * 200 * PA, 29, "d", "%.0f", "E_ALT_"..(i + 4)) end
		end)
		-- sol, altitude choisie, minima
		SI("S_RA_VU", 0.5, 1.5, function() REPERE(1036, C, {dy = {"S_RA", PA}}, function() RECT("terre", 0, 0, 142, 1100) RECT("jaune", 0, 0, 142, 4) end) end)
		REPERE(1036, C, {dy = {"E_SEL_ALT_Y", 1}}, function() POLY("mag", {{14, 0}, {-2, -26}, {-12, -26}, {-12, 26}, {-2, 26}}) end)
	end)
	POLY("blanc", {{1052, C - 38}, {1206, C - 38}, {1206, C + 38}, {1052, C + 38}}) POLY("blanc", {{1052, C - 14}, {1036, C}, {1052, C + 14}})
	POLY("noir", {{1055, C - 35}, {1203, C - 35}, {1203, C + 35}, {1055, C + 35}}) POLY("noir", {{1055, C - 11}, {1041, C}, {1055, C + 11}})
	VAL("vert", 1156, C, 44, "d", "%.0f", "E_ALT_CENT")
	TAMBOUR("vert", 1157, C - 35, 45, 70, 32, 32, "E_ALT_DIZ", {"00", "20", "40", "60", "80"})
	BOITE("noir", "trait", 1036, Y0 - 52, 142, 48)
	VAL("mag", 1107, Y0 - 28, 36, "m", "%.0f", "S_SEL_ALT")
	SI("S_STD", 0.5, 1.5, function() TEXTE("cyan", 1107, Y0 + H + 26, 33, "m", "STD") end)
	SI("S_STD", -0.5, 0.5, function() VAL("cyan", 1107, Y0 + H + 26, 31, "m", "%.0f hPa", "S_QNH") end)

	-- ------------------------------------------------ vitesse verticale (échelle resserrée vers le haut)
	local function yv(v) return C - (v < 0 and -1 or 1) * math.sqrt(math.min(4000, math.abs(v)) / 4000) * 210 end
	RECT("ruban", 1226, C - 225, 84, 450)
	for _, v in ipairs({500, 1000, 2000, 4000}) do for _, s in ipairs({-1, 1}) do
		RECT("blanc", 1226, yv(s * v) - 1.5, 14, 3)
	end end
	RECT("blanc", 1226, C - 2, 24, 4)
	for _, v in ipairs({500, 1000, 2000, 4000}) do for _, s in ipairs({-1, 1}) do TEXTE("blanc", 1248, yv(s * v), 24, "g", v == 500 and ".5" or tostring(v / 1000)) end end
	SI("E_VS_SENS", 0.5, 1.5, function() FENETRE(BORDS(1290, C - 225, 14, 225), function() REPERE(1290, C, {dy = {"E_VS_Y", 1}}, function() RECT("vert", 0, 0, 12, 300) end) end) end)
	SI("E_VS_SENS", -1.5, -0.5, function() FENETRE(BORDS(1290, C, 14, 225), function() REPERE(1290, C, {dy = {"E_VS_Y", 1}}, function() RECT("vert", 0, -300, 12, 300) end) end) end)
	SI("E_VS_GRAND", 0.5, 1.5, function() VAL("vert", 1268, C - 246, 30, "m", "%.0f", "E_VS_TXT", {si = {{"E_VS_SENS", 0.5, 1.5}}}) VAL("vert", 1268, C + 248, 30, "m", "%.0f", "E_VS_TXT", {si = {{"E_VS_SENS", -1.5, -0.5}}}) end)

	end) -- fin des données air
	-- ------------------------------------------------ bandeau des modes : gaz, latéral, état, vertical
	BOITE("fond", "trait", 200, 8, 820, 92, 2)
	for i = 1, 3 do RECT("trait", 200 + i * 205, 14, 2, 80) end
	VAL("vert", 302, 34, 33, "m", "%s", "S_FMA_AT") VAL("vert", 507, 34, 33, "m", "%s", "S_FMA_LAT") VAL("vert", 917, 34, 33, "m", "%s", "S_FMA_VER")
	VAL("blanc", 507, 74, 26, "m", "%s", "S_FMA_LAT_ARME") VAL("blanc", 975, 74, 25, "m", "%s", "S_FMA_VER_ARME")
	SI("S_AP", 0.5, 1.5, function() TEXTE("vert", 712, 34, 33, "m", "AP") end)
	SI("S_AP", -0.5, 0.5, function() TEXTE("gris", 712, 34, 28, "m", "MANUAL") end)
	SI("S_AT", 0.5, 1.5, function() TEXTE("vert", 752, 74, 26, "m", "AT") end)
	SI("S_YD", 0.5, 1.5, function() TEXTE("vert", 672, 74, 26, "m", "YD") end)
	SI("S_YD", -0.5, 0.5, function() TEXTE("ambre", 672, 74, 26, "m", "YD") end)
	SI("E_VS_MODE", 0.5, 1.5, function() VAL("mag", 870, 74, 25, "m", "%.0f", "S_SEL_VS") end)

	SI("S_PROT", 1.5, 3.5, function() BOITE("fond", "ambre", 200, 106, 820, 44, 2) TEXTE("ambre", 610, 128, 30, "m", "LOW SPEED - ADD THRUST") end) -- le pilote auto baisse le nez : à toi de pousser
	-- ------------------------------------------------ ILS, radiosonde, minima
	SI("E_ILS", 0.5, 1.5, function()
		RECT("fond", CX - 172, 588, 344, 46)
		for _, d in ipairs({-140, -70, 70, 140}) do CERCLE("blanc", CX + d, 611, 8, 3.5) CERCLE("blanc", 1010, C + d, 8, 3.5) end
		RECT("blanc", CX - 2.5, 592, 5, 38)
		RECT("fond", 996, C - 170, 28, 60) RECT("blanc", 992, C - 2.5, 36, 5)
		REPERE(CX, 611, {dx = {"E_LOC", 140}}, function() POLY("fond", {{0, -23}, {27, 0}, {0, 23}, {-27, 0}}) POLY("mag", {{0, -19}, {22, 0}, {0, 19}, {-22, 0}}) end)
		REPERE(1010, C, {dy = {"E_GS", 140}}, function() POLY("fond", {{0, -27}, {23, 0}, {0, 27}, {-23, 0}}) POLY("mag", {{0, -22}, {19, 0}, {0, 22}, {-19, 0}}) end)
	end)
	SI("S_RA_VU", 0.5, 1.5, function()
		RECT("fond", CX - 70, 540, 140, 46)
		VALC({{"vert", -0.5, 0.5}, {"ambre", 0.5, 1.5}}, CX, 563, 42, "m", "%.0f", "E_RA", "S_MINIMA_VU")
	end)
	SI("S_MINIMA_VU", 0.5, 1.5, function() TEXTE("ambre", 860, 563, 32, "m", "MINIMUMS") end)

	-- ------------------------------------------------ rose des caps
	RECT("fond", 0, 662, LARGEUR, 358) RECT("trait", 0, 661, LARGEUR, 3)
	local RX, RY, Q = CX, 978, 256
	drapeau("S_CAP_OK", RX, RY - 90, "HDG")
	valide("S_CAP_OK", function()
	FENETRE(BORDS(300, 716, 760, 304), function()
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
	BOITE("noir", "blanc", RX - 50, 668, 100, 40, 3)
	VAL("vert", RX, 688, 38, "m", "%03.0f", "E_CAP")
	end)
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
	VAL("blanc", 30, 960, 28, "g", "WIND %03.0f", "S_VENT_DE") VAL("blanc", 232, 960, 28, "g", "/ %.0f", "S_VENT")
	SI("S_VENT", 2, 400, function() REPERE(330, 950, {rot = {"S_VENT_REL", 1}}, function() RECT("blanc", -2, -26, 4, 40) POLY("blanc", {{0, -34}, {-10, -14}, {10, -14}}) end) end)
	-- colonne droite
	for i, l in ipairs({{"TAS KMH", "S_TAS_KMH", "%.0f"}, {"GS KMH", "S_SOL_KMH", "%.0f"}, {"SAT", "S_SAT", "%.0f C"}, {"TAT", "S_TAT", "%.0f C"}}) do
		TEXTE("gris", 1140, 656 + i * 44, 28, "g", l[1]) VAL("blanc", 1330, 656 + i * 44, 30, "d", l[3], l[2])
	end
	TEXTE("gris", 1140, 876, 28, "g", "HDG") VAL("cyan", 1330, 876, 30, "d", "%03.0f", "S_SEL_CAP")
	ETAT(1140, 920, 28, "g", "S_MINIMA_BARO", {{"DH", "gris", -0.5, 0.5}, {"MDA", "gris", 0.5, 1.5}}) VAL("cyan", 1330, 920, 30, "d", "%.0f", "S_MINIMA")
	VAL("blanc", 1330, 964, 28, "d", "%s", "NAV_HEURE")
end)
