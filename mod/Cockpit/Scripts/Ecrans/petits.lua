-- Petits afficheurs : fenêtres du pilote auto, fréquences radio, écrans latéraux.
local genre = ECRAN:match("^AFF_PA") and "pa" or ECRAN:match("^AFF_RADIO") and "radio" or "lat"
if genre == "pa" then DALLE_L, DALLE_H, LARGEUR = 0.052, 0.0142, 520 elseif genre == "radio" then DALLE_L, DALLE_H, LARGEUR = 0.070, 0.070, 520 else DALLE_L, DALLE_H, LARGEUR = 0.09, 0.055, 900 end
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
PAGE(function()
	-- fenêtres du bandeau : nom puis valeur, en chiffres à segments (police_afficheur.lua)
	local A = genre == "pa" and dofile(LockOn_Options.script_path.."Ecrans/police_afficheur.lua")
	local police = A and MakeFont(A.police, {223, 232, 236, 255})
	local function nom(t) -- lettres hautes de 48 pixels, centrées sur la ligne
		local e = 48 / A.haut
		for k = 1, #t do for _, p in ipairs(A.traces[t:byte(k)]) do
			local q = {} for i, s in ipairs(p) do q[i] = {8 + (s[1] + (k - 1) * A.avance) * e, 71 + (s[2] - A.unites / 2) * e} end
			POLY("blanc", q)
		end end
	end
	local function valeur(f, p) -- chiffres hauts de 84 pixels ; sans paramètre : texte fixe
		local e = CreateElement "ceStringPoly"
		local t = 84 / A.haut * A.unites * K
		e.material, e.stringdefs, e.alignment = police, {t, t, 0, 0}, "RightCenter"
		if p then e.formats = {f} poser(e, {x = 514, y = 71, p = {p}, c = {{"text_using_parameter", 0, 0}}}) else e.value = f poser(e, {x = 514, y = 71}) end
	end
	if ECRAN == "AFF_PA_1" then
		SI("S_EN_MACH", -0.5, 0.5, function() nom("SPD") valeur("%.0f", "S_SEL_IAS") end) SI("S_EN_MACH", 0.5, 1.5, function() nom("MACH") valeur(".%02.0f", "E_SEL_MACH100") end)
	elseif ECRAN == "AFF_PA_2" then nom("HDG") valeur("%03.0f", "S_SEL_CAP")
	elseif ECRAN == "AFF_PA_3" then nom("V/S")
		SI("E_VS_MODE", 0.5, 1.5, function() valeur("%+05.0f", "S_SEL_VS") end) SI("E_VS_MODE", -0.5, 0.5, function() valeur("----") end)
	elseif ECRAN == "AFF_PA_4" then -- couronne FT / M du bandeau
		SI("S_EN_METRES", -0.5, 0.5, function() nom("ALT") valeur("%.0f", "S_SEL_ALT") end) SI("S_EN_METRES", 0.5, 1.5, function() nom("M") valeur("%.0f", "S_SEL_ALT_M") end)
	elseif genre == "radio" then
		-- six pages choisies par les touches du poste (Systems/radio.lua) ; "TX" : ce côté émet sur cette radio, ambre quand l'alternat est tenu
		local c = ECRAN == "AFF_RADIO_G" and "G" or "D"
		local function feuille(p, dessin) SI("RADIO_"..c.."_PAGE", p - 0.5, p + 0.5, dessin) end
		SI("RADIO_"..c.."_PAGE", 0.5, 5.5, function() RECT("trait", 0, 225, 520, 4) TEXTE("gris", 20, 262, 40, "g", "STBY") end)
		RECT("trait", 0, 466, 520, 3) TEXTE("blanc", 20, 493, 36, "g", "NEXT PAGE") -- touche en face
		SI("RADIO_"..c.."_PAGE", 0.5, 5.5, function() SI("XPDR_ALERTE", 0.5, 2.5, function() TEXTE("ambre", 250, 40, 40, "m", "M4") end) end) -- mode 4 pas prêt : le détail est page IFF (touche ATC2)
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
			if k == 1 then feuille(5, function()
				TEXTE("gris", 20, 40, 46, "g", "XPDR") VAL("vert", 500, 145, 112, "d", "%04.0f", a.."_ACTIF") VAL("cyan", 500, 355, 104, "d", "%04.0f", a.."_ATTENTE")
				SI("ATC_CHOIX", k - 0.5, k + 0.5, function()
					for m, t in ipairs({"STBY", "XPDR", "ALT", "TA ONLY", "TA/RA"}) do SI("ATC_MODE", m - 1.5, m - 0.5, function() TEXTE(m == 1 and "gris" or "vert", 500, 40, 40, "d", t) end) end
					SI("ATC_IDENT", 0.5, 1.5, function() TEXTE("ambre", 500, 262, 40, "d", "IDENT") end)
				end)
			end) end
		end
		-- page IFF militaire (touche ATC2) : à gauche ce qui est émis, à droite en bleu ce que l'appui de la molette va envoyer
		feuille(6, function()
			TEXTE("gris", 20, 34, 44, "g", "IFF")
			SI("XPDR_URG", -0.5, 0.5, function() ETAT(500, 34, 40, "d", "XPDR_ETAT", {{"STBY", "gris", -0.5, 0.5}, {"ON", "vert", 0.5, 1.5}, {"IDENT", "ambre", 1.5, 2.5}}) end)
			SI("XPDR_URG", 0.5, 1.5, function() TEXTE("rouge", 500, 34, 40, "d", "EMERGENCY") end)
			SI("XPDR_CLE", -0.5, 0.5, function() TEXTE("ambre", 190, 34, 40, "m", "NO KEY") end)
			RECT("trait", 0, 62, 520, 4)
			for i, t in ipairs({"M4", "M1", "M2", "M3", "C", "EMER"}) do
				local y = 96 + (i - 1) * 61
				SI("XPDR_LIGNE", i - 0.5, i + 0.5, function() RECT("choix", 4, y - 30, 512, 60) end)
				TEXTE("gris", 20, y, 44, "g", t)
			end
			local function y(i) return 96 + (i - 1) * 61 end
			local SEL = {"OFF", "ON", "HOLD", "ZERO"}
			for v, t in ipairs(SEL) do
				SI("XPDR_SEL4", v - 0.5, v + 0.5, function() TEXTE(v == 2 and "vert" or "ambre", 300, y(1), 46, "d", t) end)
				SI("XPDR_ATT4", v - 0.5, v + 0.5, function() TEXTE("cyan", 500, y(1), 46, "d", t) end)
			end
			for k = 1, 3 do
				local f, act, att = k == 1 and "%02.0f" or "%04.0f", k == 3 and "ATC1_ACTIF" or "XPDR_ACT"..k, k == 3 and "ATC1_ATTENTE" or "XPDR_ATT"..k
				VALC({{"vert", 0.5, 1.5}, {"gris", -0.5, 0.5}}, 300, y(k + 1), 46, "d", f, act, "XPDR_ON"..k)
				if k < 3 then VAL("cyan", 500, y(k + 1), 46, "d", f, att) end
				SI("XPDR_ON"..k, -0.5, 0.5, function() TEXTE("gris", 110, y(k + 1), 34, "g", "OFF") end)
			end
			ETAT(300, y(5), 46, "d", "XPDR_ONC", {{"ON", "vert", 0.5, 1.5}, {"OFF", "gris", -0.5, 0.5}})
			SI("XPDR_ONC", 0.5, 1.5, function() SI("XPDR_MC", -0.5, 0.5, function() TEXTE("ambre", 500, y(5), 34, "d", "TCAS: ALT") end) end) -- le bouton TCAS doit être sur ALT ou plus
			ETAT(300, y(6), 46, "d", "XPDR_URG", {{"7700", "rouge", 0.5, 1.5}, {"OFF", "gris", -0.5, 0.5}})
		end)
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
