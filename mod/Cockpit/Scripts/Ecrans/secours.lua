-- Instrument de secours : horizon, vitesse, altitude, cap, alimenté par la batterie.
DALLE_L, DALLE_H, LARGEUR = 0.058, 0.058, 512
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
local PX = 8
local PXR = math.deg(PX)
PAGE(function()
	SI("S_ISIS_PRET", -0.5, 0.5, function() BOITE("noir", "ambre", 126, 120, 260, 76, 4) TEXTE("ambre", 256, 160, 42, "m", "ALIGNING") VAL("ambre", 256, 330, 60, "m", "%.0f S", "S_ISIS_RESTE") end)
	SI("S_ISIS_PRET", 0.5, 1.5, function() FENETRE(BORDS(0, 0, 512, 440), function()
		REPERE(256, 232, {rot = {"S_ISIS_ROULIS", 1}}, function()
			REPERE(0, 0, {dy = {"S_ISIS_TANG", PXR}}, function()
				RECT("ciel", -500, -900, 1000, 900) RECT("terre", -500, 0, 1000, 900) RECT("blanc", -500, -2, 1000, 4)
				for a = -80, 80, 5 do if a ~= 0 then local l = a % 10 == 0 and 54 or 28 RECT("blanc", -l, -a * PX - 2, l * 2, 4) end end
				for a = -80, 80, 10 do if a ~= 0 then for _, k in ipairs({-1, 1}) do TEXTE("blanc", k * 64, -a * PX, 28, k < 0 and "d" or "g", tostring(math.abs(a))) end end end
			end)
			POLY("blanc", {{0, -170}, {-13, -146}, {13, -146}})
		end)
	end) end)
	ARC("blanc", 256, 232, 173, -60, 60, 4)
	for _, a in ipairs({-60, -45, -30, -20, -10, 0, 10, 20, 30, 45, 60}) do local x1, y1 = POL(256, 232, 173, a) local x2, y2 = POL(256, 232, a % 30 == 0 and 192 or 184, a) TRAIT("blanc", x1, y1, x2, y2, 4) end
	for _, k in ipairs({-1, 1}) do RECT("noir", 256 + (k < 0 and -112 or 40), 225, 72, 14) RECT("jaune", 256 + (k < 0 and -109 or 43), 228, 66, 8) end
	RECT("noir", 247, 223, 18, 18) RECT("jaune", 250, 226, 12, 12)
	BOITE("noir", "blanc", 4, 198, 116, 68, 3) BOITE("noir", "blanc", 372, 198, 136, 68, 3)
	SI("S_ISIS_ADC", 0.5, 1.5, function() VAL("blanc", 112, 232, 50, "d", "%.0f", "S_CAS") VAL("blanc", 502, 232, 42, "d", "%.0f", "S_ISIS_ALT") end)
	SI("S_ISIS_ADC", -0.5, 0.5, function() TEXTE("rouge", 62, 232, 44, "m", "SPD") TEXTE("rouge", 440, 232, 44, "m", "ALT") end)
	RECT("noir", 0, 440, 512, 72) RECT("trait", 0, 438, 512, 3)
	SI("S_CAP_OK", 0.5, 1.5, function() VAL("blanc", 256, 476, 46, "m", "%03.0f", "E_CAP") end) SI("S_CAP_OK", -0.5, 0.5, function() TEXTE("rouge", 256, 476, 40, "m", "HDG") end)
	SI("S_ISIS_STD", 0.5, 1.5, function() TEXTE("cyan", 500, 476, 34, "d", "STD") end)
	SI("S_ISIS_STD", -0.5, 0.5, function() SI("S_ISIS_POUCES", -0.5, 0.5, function() VAL("cyan", 500, 476, 34, "d", "%.0f", "S_ISIS_QNH") end) SI("S_ISIS_POUCES", 0.5, 1.5, function() VAL("cyan", 500, 476, 34, "d", "%.2f", "S_ISIS_QNH_IN") end) end)
	SI("S_MACH", 0.35, 2, function() VAL("blanc", 12, 476, 34, "g", "M %.2f", "S_MACH") end)
	for i = 1, 7 do SI("S_ISIS_LUM", 0, i + 0.5, function() RECT("voile", 0, 0, 512, 512) end) end -- luminosité (BRT) : un voile sombre par cran retiré
end)
