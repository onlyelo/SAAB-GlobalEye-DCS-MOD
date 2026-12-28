-- Petits afficheurs d'une console opérateur : tension (HAUT), chrono (CHRONO), radios (RADIO) et interphone (INTER).
-- Les valeurs viennent de Systems/operateurs.lua (EOP*, OPS*). Sans courant au poste, rien n'est dessiné.
local genre, N = ECRAN:match("^AFF_OP_(%a+)_(%d)$")
local T = {HAUT = {0.098, 0.043}, CHRONO = {0.118, 0.0329}, RADIO = {0.091, 0.068}, INTER = {0.0728, 0.068}}
DALLE_L, DALLE_H = T[genre][1], T[genre][2]
LARGEUR = DALLE_L * 10000
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
dofile(LockOn_Options.script_path.."Ecrans/reglages_operateur.lua")
local E, O, L = "EOP"..N.."_", "OPS"..N.."_", LARGEUR
local function est(p, n, dessin) SI(p, n - 0.5, n + 0.5, dessin) end
local function titre(t) RECT("pan2", 0, 0, L, 104) TEXTE("blanc", 30, 54, 62, "g", t) end
local DESSINS = {
	HAUT = function()
		titre("POWER")
		TEXTE("gris", 30, 190, 66, "g", "28 V") VALC({{"ambre", -1, 24}, {"vert", 24, 40}}, L - 30, 190, 74, "d", "%.1f", "S_BAT_V")
		TEXTE("gris", 30, 320, 66, "g", "115 V") ETAT(L - 30, 320, 74, "d", "ALIM_OP"..N, {{"ON", "vert", 0.5, 1.5}})
	end,
	CHRONO = function() VAL("blanc", L / 2, 168, 190, "m", "%s", E.."CHRONO") end,
	RADIO = function()
		titre("COM")
		TEXTE("gris", 30, 190, 66, "g", "SELECT")
		for k, q in ipairs(OP.radios) do est(O.."EMIS", k, function() TEXTE("cyan", L - 30, 190, 72, "d", q[2]) end) end
		TEXTE("gris", 30, 320, 66, "g", "VHF 1") VAL("vert", L - 30, 320, 74, "d", "%.3f", "RADIO1_ACTIVE")
		TEXTE("gris", 30, 450, 66, "g", "UHF 1") VAL("vert", L - 30, 450, 74, "d", "%.3f", "RADIO2_ACTIVE")
		TEXTE("gris", 30, 580, 66, "g", "LINK 16") ETAT(L - 30, 580, 66, "d", "L16_ETAT", {{"OFF", "ambre", -0.5, 0.5}, {"ENTRY", "ambre", 0.5, 1.5}, {"IN NET", "vert", 1.5, 2.5}})
	end,
	INTER = function()
		titre("INTERCOM")
		est("APPEL_POSTE", 1, function() TEXTE("ambre", L - 30, 54, 54, "d", "CALL") end)
		for k, q in ipairs({"AFT CABIN", "COCKPIT", "WHOLE AIRCRAFT", "OFF"}) do -- mêmes touches, dans l'ordre : AFT, CKPT, ALL, OFF
			local y = 168 + (k - 1) * 104
			est(E.."LIGNE", k, function() RECT("choix", 12, y - 48, L - 24, 96) TEXTE(k == 4 and "ambre" or "cyan", 30, y, 62, "g", q) end)
			SI(E.."LIGNE", -0.5, k - 0.5, function() TEXTE("gris", 30, y, 62, "g", q) end) SI(E.."LIGNE", k + 0.5, 4.5, function() TEXTE("gris", 30, y, 62, "g", q) end)
		end
		RECT("trait", 24, 536, L - 48, 3)
		est("CDE_CASQUE_OP"..N, 0, function() TEXTE("ambre", 30, 600, 50, "g", "HEADSET STOWED") end)
		est("CDE_CASQUE_OP"..N, 1, function()
			SI(E.."PARLE", -0.5, 0.5, function() VAL("blanc", 30, 600, 50, "g", "%s", E.."AVEC") end)
			SI(E.."PARLE", 0.5, 5.5, function() VAL("vert", 30, 600, 50, "g", "STATION %.0f SPEAKING", E.."PARLE") end)
			est(E.."PARLE", 6, function() TEXTE("vert", 30, 600, 50, "g", "PILOT SPEAKING") end) est(E.."PARLE", 7, function() TEXTE("vert", 30, 600, 50, "g", "COPILOT SPEAKING") end)
		end)
	end}
SI("ALIM_"..ECRAN, 0.5, 1.5, DESSINS[genre]) vider()
