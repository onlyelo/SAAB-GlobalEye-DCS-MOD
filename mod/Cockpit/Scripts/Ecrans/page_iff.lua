-- Page « XPDR / IFF » de l'écran du bas (PAGE_BAS = 27). Appelée par systemes.lua, dont elle utilise les outils de dessin :
--   page(27, "XPDR / IFF", dofile(LockOn_Options.script_path.."Ecrans/page_iff.lua"))
-- À gauche ce que notre transpondeur répond, à droite le mode 4 et notre interrogateur. Les réglages se font au panneau radio, touche ATC2 (Systems/transpondeur.lua).
return function()
	BLOC(24, 80, 640, 640, "OUR TRANSPONDER")
	SI("XPDR_URG", -0.5, 0.5, function() ETAT(344, 170, 64, "m", "XPDR_ETAT", {{"STANDBY", "gris", -0.5, 0.5}, {"ON", "vert", 0.5, 1.5}, {"IDENT", "ambre", 1.5, 2.5}}) end)
	SI("XPDR_URG", 0.5, 1.5, function() TEXTE("rouge", 344, 170, 64, "m", "EMERGENCY") end)
	TEXTE("gris", 400, 236, 24, "d", "SENT") TEXTE("gris", 636, 236, 24, "d", "NEXT")
	for i, t in ipairs({"MODE 4", "MODE 1", "MODE 2", "MODE 3/A", "MODE C", "EMERGENCY"}) do
		local y = 280 + (i - 1) * 74
		SI("XPDR_LIGNE", i - 0.5, i + 0.5, function() BOITE("choix", "cyan", 36, y - 33, 616, 66, 3) end) -- ligne que règle la molette du panneau radio
		TEXTE("blanc", 56, y, 32, "g", t)
	end
	local function y(i) return 280 + (i - 1) * 74 end
	for v, t in ipairs({"OFF", "ON", "HOLD", "ZERO"}) do
		SI("XPDR_SEL4", v - 0.5, v + 0.5, function() TEXTE(v == 2 and "vert" or "ambre", 400, y(1), 46, "d", t) end)
		SI("XPDR_ATT4", v - 0.5, v + 0.5, function() TEXTE("cyan", 636, y(1), 40, "d", t) end)
	end
	for k = 1, 3 do
		local f = k == 1 and "%02.0f" or "%04.0f"
		SI("XPDR_ON"..k, 0.5, 1.5, function() VAL("vert", 400, y(k + 1), 46, "d", f, k == 3 and "ATC1_ACTIF" or "XPDR_ACT"..k) end)
		SI("XPDR_ON"..k, -0.5, 0.5, function() TEXTE("gris", 400, y(k + 1), 40, "d", "OFF") end)
		VAL("cyan", 636, y(k + 1), 40, "d", f, k == 3 and "ATC1_ATTENTE" or "XPDR_ATT"..k)
	end
	SI("XPDR_ONC", -0.5, 0.5, function() TEXTE("gris", 400, y(5), 40, "d", "OFF") end)
	SI("XPDR_ONC", 0.5, 1.5, function()
		SI("XPDR_MC", 0.5, 1.5, function() VAL("vert", 400, y(5), 46, "d", "%.0f", "S_ALT") end)
		SI("XPDR_MC", -0.5, 0.5, function() TEXTE("ambre", 636, y(5), 26, "d", "SET TCAS TO ALT") end)
	end)
	ETAT(400, y(6), 46, "d", "XPDR_URG", {{"7700", "rouge", 0.5, 1.5}, {"OFF", "gris", -0.5, 0.5}})

	BLOC(696, 80, 640, 260, "MODE 4")
	ETAT(1016, 178, 54, "m", "XPDR_ALERTE", {{"NOT READY", "rouge", 0.5, 1.5}, {"NOT ANSWERING", "ambre", 1.5, 2.5}})
	SI("XPDR_ALERTE", -0.5, 0.5, function() ETAT(1016, 178, 54, "m", "XPDR_M4", {{"OFF", "gris", -0.5, 0.5}, {"READY", "vert", 0.5, 1.5}, {"LOADING KEY", "cyan", 1.5, 2.5}}) end)
	TEXTE("gris", 720, 248, 30, "g", "KEY") ETAT(1310, 248, 34, "d", "XPDR_CLE", {{"LOADED", "vert", 0.5, 1.5}, {"ERASED", "ambre", -0.5, 0.5}})
	TEXTE("gris", 720, 304, 24, "g", "LOADED ON GROUND. HOLD SAVES IT")

	BLOC(696, 360, 640, 360, "OUR INTERROGATOR")
	TEXTE("gris", 720, 440, 30, "g", "STATUS") ETAT(1310, 440, 34, "d", "IFF_MARCHE", {{"RADAR OFF", "ambre", -0.5, 0.5}, {"AUTOMATIC", "vert", 0.5, 1.5}, {"ON REQUEST", "cyan", 1.5, 2.5}})
	TEXTE("gris", 720, 500, 30, "g", "MODE 4 VALID") VAL("vert", 1310, 500, 38, "d", "%.0f TRACKS", "IFF_AMIS")
	TEXTE("gris", 720, 560, 30, "g", "NO MODE 4 REPLY") VAL("blanc", 1310, 560, 38, "d", "%.0f TRACKS", "IFF_MUETS")
	TEXTE("gris", 720, 620, 30, "g", "OTHER CREWS CODES") ETAT(1310, 620, 34, "d", "IFF_SOURCE", {{"NOT RECEIVED", "ambre", -0.5, 0.5}, {"MISSION ONLY", "cyan", 0.5, 1.5}, {"RECEIVED", "vert", 1.5, 2.5}})
	TEXTE("gris", 720, 684, 24, "g", "NO REPLY DOES NOT MEAN HOSTILE")

	BLOC(24, 740, 1312, 250, "RADIO PANEL, KEY ATC2")
	for i, q in ipairs({{"ATC2", "NEXT LINE"}, {"KNOB", "PREPARE THE BLUE VALUE"}, {"SHORT PUSH", "SEND IT. SAME CODE AGAIN: MODE ON / OFF"}, {"LONG PUSH", "IDENT"}}) do
		TEXTE("cyan", 56, 794 + i * 42, 28, "g", q[1]) TEXTE("blanc", 270, 794 + i * 42, 28, "g", q[2])
	end
end
