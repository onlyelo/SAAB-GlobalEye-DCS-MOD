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
		local k = ECRAN == "AFF_RADIO_G" and "1" or "2"
		TEXTE("gris", 20, 40, 46, "g", "COM "..k) SI("RADIO"..k.."_EMISSION", 0.5, 1.5, function() TEXTE("vert", 500, 40, 46, "d", "TX") end)
		VAL("vert", 500, 145, 112, "d", "%.3f", "RADIO"..k.."_ACTIVE")
		RECT("trait", 0, 225, 520, 4)
		TEXTE("gris", 20, 262, 40, "g", "STBY") VAL("cyan", 500, 355, 104, "d", "%.3f", "RADIO"..k.."_ATTENTE")
	else
		TEXTE("gris", 30, 60, 56, "g", "TIME") VAL("vert", 870, 60, 72, "d", "%s", "NAV_HEURE")
		RECT("trait", 0, 105, 900, 4)
		for i, l in ipairs(ECRAN == "ECRAN_LAT_G" and {{"CABIN ALT", "S_CAB_ALT", "%.0f FT"}, {"FLT DECK", "S_TEMP_POSTE", "%.0f C"}, {"FUEL", "S_CARB", "%.0f KG"}, {"OAT", "S_SAT", "%.0f C"}} or {{"GND SPD", "S_SOL", "%.0f KT"}, {"WIND", "S_VENT", "%.0f KT"}, {"FROM", "S_VENT_DE", "%03.0f"}, {"WEIGHT", "S_MASSE", "%.0f KG"}}) do
			local y = 58 + i * 98
			TEXTE("gris", 30, y, 54, "g", l[1]) VAL("blanc", 870, y, 66, "d", l[3], l[2])
		end
	end
end)
