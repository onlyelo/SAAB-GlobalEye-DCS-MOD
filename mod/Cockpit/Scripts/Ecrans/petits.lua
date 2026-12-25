-- Petits afficheurs : fenêtres du pilote auto, fréquences radio, écrans latéraux.
local genre = ECRAN:match("^AFF_PA") and "pa" or ECRAN:match("^AFF_RADIO") and "radio" or "lat"
if genre == "pa" then DALLE_L, DALLE_H, LARGEUR = 0.046, 0.013, 460 elseif genre == "radio" then DALLE_L, DALLE_H, LARGEUR = 0.052, 0.044, 520 else DALLE_L, DALLE_H, LARGEUR = 0.09, 0.055, 900 end
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
PAGE(function()
	if ECRAN == "AFF_PA_1" then
		SI("S_EN_MACH", -0.5, 0.5, function() VAL("ambre", 230, 65, 118, "m", "%.0f", "S_SEL_IAS") end) SI("S_EN_MACH", 0.5, 1.5, function() VAL("ambre", 230, 65, 112, "m", ".%02.0f", "E_SEL_MACH100") end)
	elseif ECRAN == "AFF_PA_2" then VAL("ambre", 230, 65, 118, "m", "%03.0f", "S_SEL_CAP")
	elseif ECRAN == "AFF_PA_3" then
		SI("E_VS_MODE", 0.5, 1.5, function() VAL("ambre", 230, 65, 112, "m", "%+.0f", "S_SEL_VS") end) SI("E_VS_MODE", -0.5, 0.5, function() TEXTE("ambre", 230, 65, 112, "m", "----") end)
	elseif ECRAN == "AFF_PA_4" then VAL("ambre", 230, 65, 118, "m", "%.0f", "S_SEL_ALT")
	elseif genre == "radio" then
		-- six pages choisies par les touches du poste (Systems/radio.lua) ; "TX" : ce côté émet sur cette radio, ambre quand l'alternat est tenu
		local c = ECRAN == "AFF_RADIO_G" and "G" or "D"
		local function feuille(p, dessin) SI("RADIO_"..c.."_PAGE", p - 0.5, p + 0.5, dessin) end
		RECT("trait", 0, 225, 520, 4) TEXTE("gris", 20, 262, 40, "g", "STBY")
		for k = 1, 2 do
			local r, n, a = "RADIO"..k, "NAV"..k, "ATC"..k
			feuille(k, function()
				TEXTE("gris", 20, 40, 46, "g", "COM "..k) VAL("vert", 500, 145, 112, "d", "%.3f", r.."_ACTIVE") VAL("cyan", 500, 355, 104, "d", "%.3f", r.."_ATTENTE")
				SI(r.."_MARCHE", -0.5, 0.5, function() TEXTE("ambre", 500, 40, 46, "d", "OFF") end)
				SI(r.."_MARCHE", 0.5, 1.5, function() SI("EMIS_"..c.."_COM", k - 0.5, k + 0.5, function()
					SI(r.."_PAROLE", -0.5, 0.5, function() TEXTE("vert", 500, 40, 46, "d", "TX") end) SI(r.."_PAROLE", 0.5, 1.5, function() TEXTE("ambre", 500, 40, 46, "d", "TX") end)
				end) end)
				SI(r.."_CANAL", 0.5, 99, function() VAL("blanc", 160, 262, 40, "g", "CH %.0f", r.."_CANAL") end)
				SI("HP_"..c, 0.5, 1.5, function() TEXTE("blanc", 500, 262, 32, "d", "SPKR") end) SI("MASQUE_"..c, 0.5, 1.5, function() TEXTE("blanc", 390, 262, 32, "d", "MASK") end)
			end)
			feuille(k + 2, function()
				TEXTE("gris", 20, 40, 46, "g", "NAV "..k) VAL("cyan", 500, 355, 104, "d", "%.2f", n.."_ATTENTE")
				SI(n.."_MANUEL", 0.5, 1.5, function() TEXTE("blanc", 500, 40, 40, "d", "MANUAL") VAL("vert", 500, 145, 112, "d", "%.2f", n.."_ACTIVE") end)
				SI(n.."_MANUEL", -0.5, 0.5, function() TEXTE("cyan", 500, 40, 40, "d", "AUTO")
					SI("ILS_VU", 0.5, 1.5, function() VAL("vert", 500, 145, 112, "d", "%.2f", "ILS_FREQ") end) SI("ILS_VU", -0.5, 0.5, function() TEXTE("gris", 500, 145, 112, "d", "---.--") end) end)
				SI("ILS_VU", 0.5, 1.5, function() SI("ILS_POSTE", k - 0.5, k + 0.5, function() VAL("vert", 500, 262, 40, "d", "%s", "ILS_INDICATIF") end) end)
			end)
			feuille(k + 4, function()
				TEXTE("gris", 20, 40, 46, "g", "XPDR "..k) VAL("vert", 500, 145, 112, "d", "%04.0f", a.."_ACTIF") VAL("cyan", 500, 355, 104, "d", "%04.0f", a.."_ATTENTE")
				SI("ATC_CHOIX", 2.5 - k, 3.5 - k, function() TEXTE("gris", 500, 40, 40, "d", "STBY") end)
				SI("ATC_CHOIX", k - 0.5, k + 0.5, function()
					for m, t in ipairs({"STBY", "XPDR", "ALT", "TA ONLY", "TA/RA"}) do SI("ATC_MODE", m - 1.5, m - 0.5, function() TEXTE(m == 1 and "gris" or "vert", 500, 40, 40, "d", t) end) end
					SI("ATC_IDENT", 0.5, 1.5, function() TEXTE("ambre", 500, 262, 40, "d", "IDENT") end)
				end)
			end)
		end
	else
		local P = "PAGE_LAT_"..ECRAN:match("[GD]$") -- 0 : résumé ; 1 à 4 : boutons à côté de l'écran
		VAL("vert", 870, 60, 72, "d", "%s", "NAV_HEURE") RECT("trait", 0, 105, 900, 4)
		local function choix(x, y, p, l) for _, q in ipairs(l) do SI(p, q[3], q[4], function() TEXTE(q[2], x, y, 60, "d", q[1]) end) end end
		for k, g in ipairs({
			{"LIGHTS", {{"SIDE PANEL", "LUM_LAT_"..ECRAN:match("[GD]$").."_ECLAIRAGE_PLANCHE"}, {"DISPLAY", "LUM_LAT_"..ECRAN:match("[GD]$").."_ECLAIRAGE_ECRANS"}, {"FLOOR", "LUM_LAT_"..ECRAN:match("[GD]$").."_ECLAIRAGE_SOL"}, {"PEDESTAL", "LUM_ECLAIRAGE_PYLONE"}}},
			{"OXYGEN", {{"CREW", "S_OXY", "%.0f PSI"}, {"CREW MASKS", "S_OXY_PROTEGE", {{"ON", "vert", 0.5, 1.5}, {"OFF", "blanc", -0.5, 0.5}}}, {"CABIN MASKS", "S_MASQUES_CABINE", {{"DOWN", "ambre", 0.5, 1.5}, {"STOWED", "vert", -0.5, 0.5}}}, {"CABIN OXY", "S_OXY_CABINE", "%.0f %%"}}},
			{"RADIOS", {{"COM 1", "RADIO1_ACTIVE", "%.3f"}, {"COM 2", "RADIO2_ACTIVE", "%.3f"}, {"XPDR", "ATC_CODE", "%04.0f"}, {"SATCOM VOL", "VOLUME_SATCOM"}, {"COURSE", "S_CRS_"..ECRAN:match("[GD]$"), "%03.0f"}}},
			{"FLIGHT", {{"FLT TIME", "S_VOL_MIN", "%.0f MIN"}, {"NEXT WPT", "NAV_DIST", "%.1f NM"}, {"ENDURANCE", "S_AUTONOMIE", "%.1f H"}, {"MACH", "S_MACH", "%.3f"}}}}) do
			SI(P, k - 0.5, k + 0.5, function() TEXTE("cyan", 30, 60, 56, "g", g[1])
				for i, l in ipairs(g[2]) do local y = 58 + i * (#g[2] > 4 and 88 or 98) TEXTE("gris", 30, y, 54, "g", l[1]) if not l[3] then BARRE("cyan", 420, y - 20, 450, 40, l[2], 1) elseif type(l[3]) == "table" then choix(870, y, l[2], l[3]) else VAL("blanc", 870, y, 66, "d", l[3], l[2]) end end
			end)
		end
		SI(P, -0.5, 0.5, function() TEXTE("gris", 30, 60, 56, "g", "TIME")
		for i, l in ipairs(ECRAN == "ECRAN_LAT_G" and {{"CABIN ALT", "S_CAB_ALT", "%.0f FT"}, {"FLT DECK", "S_TEMP_POSTE", "%.0f C"}, {"FUEL", "S_CARB", "%.0f KG"}, {"OAT", "S_SAT", "%.0f C"}} or {{"GND SPD", "S_SOL", "%.0f KT"}, {"WIND", "S_VENT", "%.0f KT"}, {"FROM", "S_VENT_DE", "%03.0f"}, {"WEIGHT", "S_MASSE", "%.0f KG"}}) do
			local y = 58 + i * 98
			TEXTE("gris", 30, y, 54, "g", l[1]) VAL("blanc", 870, y, 66, "d", l[3], l[2])
		end
		end)
	end
end)
