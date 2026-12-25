-- Écran d'un poste opérateur : 5 pages choisies par les touches AIR, MER, ESM, OPTRO et LIAISON de la console.
-- Position, route, veille et courant sont réels. Les capteurs ne montrent encore aucune piste : l'écran le dit, rien n'est inventé.
DALLE_L, DALLE_H, LARGEUR = 0.64, 0.42, 1360
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
dofile(LockOn_Options.script_path.."Ecrans/reglages_navigation.lua")
local N = ECRAN:sub(-1)
local PAGE_OP, CX, CY, R = "PAGE_OP"..N, 440, 484, 372
local G = R / CARTE.rayon -- la carte du pilote est en mètres sur sa dalle ; ici en pixels
local function ligne(y, titre, f, p, coul) TEXTE("gris", 934, y, 25, "g", titre) VAL(coul or "vert", 1314, y, 28, "d", f, p) end
local function choix(y, titre, p, oui, non) TEXTE("gris", 934, y, 25, "g", titre) ETAT(1314, y, 28, "d", p, {{oui, "vert", 0.5, 1e9}, {non, "ambre", -1e9, 0.5}}) end
local function page(n, titre, dessin) SI(PAGE_OP, n - 0.5, n + 0.5, function() TEXTE("blanc", 250, 29, 34, "g", titre) dessin() end) end
local function avion()
	RECT("vert", CX - 2, CY - 20, 4, 38) POLY("vert", {{CX, CY - 8}, {CX + 22, CY + 5}, {CX + 22, CY + 9}, {CX - 22, CY + 9}, {CX - 22, CY + 5}}) RECT("vert", CX - 9, CY + 14, 18, 4)
end
local function rose(crans)
	CERCLE("gris", CX, CY, R, 2) CERCLE("trait", CX, CY, R / 2, 2)
	REPERE(CX, CY, {rot = {"NAV_CAP", 1}}, function()
		for a = 0, 355, crans do local l = a % 30 == 0 and 16 or 8 local x1, y1 = POL(0, 0, R, a) local x2, y2 = POL(0, 0, R - l, a) TRAIT("blanc", x1, y1, x2, y2, 2) end
		for a = 0, 330, 30 do local x, y = POL(0, 0, R - 32, a) TEXTE("blanc", x, y, 24, "m", ({[0] = "N", [90] = "E", [180] = "S", [270] = "W"})[a] or tostring(a / 10), {rot = -a}) end
	end)
	BOITE("fond", "vert", CX - 42, 62, 84, 38, 3) VAL("vert", CX, 82, 30, "m", "%03.0f", "NAV_CAP_TXT")
end
local function route()
	FENETRE(BORDS(20, 104, 850, 760), function()
		for i = 1, CARTE.points do for j, c in ipairs({"blanc", "mag"}) do SI("NAV_PT"..i, j - 0.5, j + 0.5, function()
			REPERE(CX, CY + (CARTE.y) * 0, {dx = {"NAV_PT_X"..i, G}, dy = {"NAV_PT_Y"..i, -G}}, function()
				-- les points sont donnés depuis le centre de la dalle du pilote : on revient à l'avion
				local x, y = -CARTE.x * G, CARTE.y * G
				LIGNES(c, {{x, y - 10}, {x + 10, y}, {x, y + 10}, {x - 10, y}}, 3, true) VAL(c, x + 16, y - 10, 24, "g", "%s", "NAV_PT_NOM"..i)
			end)
		end) end end
	end)
end
local function porteur()
	BLOC(914, 72, 422, 316, "OWN SHIP")
	ligne(136, "HEADING", "%03.0f", "NAV_CAP_TXT") ligne(174, "GROUND SPEED", "%.0f KT", "S_SOL") ligne(212, "ALTITUDE", "%.0f FT", "S_ALT")
	VAL("vert", 1314, 256, 26, "d", "%s", "NAV_LAT") VAL("vert", 1314, 290, 26, "d", "%s", "NAV_LON") TEXTE("gris", 934, 272, 25, "g", "POSITION")
	SI("NAV_POINT", 0.5, 999, function() TEXTE("gris", 934, 338, 25, "g", "NEXT") VAL("mag", 1060, 338, 28, "g", "%s", "NAV_NOM") VAL("mag", 1314, 338, 28, "d", "%.0f NM", "NAV_DIST") end)
end
local function carte(mode)
	rose(10) route() avion()
	-- couverture du radar : 150 degrés de chaque côté, angles morts devant et derrière
	SI("CDE_RADAR_MISSION", 0.5, 1.5, function() for _, k in ipairs({1, -1}) do
		ARC("vert", CX, CY, R - 6, k > 0 and 15 or -165, k > 0 and 165 or -15, 4)
		for _, a in ipairs({15, 165}) do local x1, y1 = POL(CX, CY, 60, a * k) local x2, y2 = POL(CX, CY, R - 6, a * k) TRAIT("vtf", x1, y1, x2, y2, 3) end
	end end)
	VAL("cyan", CX + R / 2 + 8, CY + 18, 24, "g", "%.0f", "NAV_PORTEE_DEMI") VAL("cyan", CX + R + 8, CY + 18, 24, "g", "%.0f NM", "NAV_PORTEE")
	porteur()
	BLOC(914, 404, 422, 250, "RADAR") choix(468, "TRANSMITTER", "CDE_RADAR_MISSION", "ON", "OFF")
	TEXTE("gris", 934, 510, 25, "g", "MODE") TEXTE("cyan", 1314, 510, 28, "d", mode) TEXTE("gris", 934, 552, 25, "g", "COVERAGE") TEXTE("blanc", 1314, 552, 28, "d", "2 X 150 DEG")
	TEXTE("gris", 934, 594, 25, "g", "TRACKS") TEXTE("blanc", 1314, 594, 28, "d", "0")
	BLOC(914, 670, 422, 200, "TRACK LIST") TEXTE("gris", 1125, 780, 28, "m", "NO TRACK")
end
PAGE(function()
	RECT("pan2", 0, 0, LARGEUR, 54) RECT("trait", 0, 54, LARGEUR, 3)
	TEXTE("cyan", 24, 29, 30, "g", "STATION "..N) VAL("blanc", 1336, 29, 32, "d", "%s", "NAV_HEURE")
	SI("CHRONO_OP"..N, 0.5, 1e9, function() VAL("cyan", 1150, 29, 28, "d", "CHR %.0f S", "CHRONO_OP"..N) end)
	SI("APPEL_OP"..N, 0.5, 1.5, function() TEXTE("ambre", 880, 29, 30, "g", "CALL") end) SI("APPEL_POSTE", 0.5, 1.5, function() TEXTE("ambre", 620, 29, 30, "g", "COCKPIT CALL") end)
	SI(PAGE_OP, -0.5, 0.5, function() TEXTE("gris", 680, 470, 40, "m", "DISPLAY OFF") end)
	SI(PAGE_OP, 0.5, 2.5, function() carte("SEARCH") end)
	page(1, "AIR PICTURE", function() end) page(2, "SURFACE PICTURE", function() end)
	page(3, "ELECTRONIC SUPPORT", function()
		rose(10) avion() porteur()
		SI("CDE_AUTOPROTECTION", 0.5, 1.5, function() CERCLE("vert", CX, CY, R * 0.75, 3) end)
		BLOC(914, 404, 422, 250, "RECEIVER") choix(468, "WARNING SET", "CDE_AUTOPROTECTION", "ON", "OFF")
		TEXTE("gris", 934, 510, 25, "g", "BANDS") TEXTE("blanc", 1314, 510, 28, "d", "C TO K") TEXTE("gris", 934, 552, 25, "g", "EMITTERS") TEXTE("blanc", 1314, 552, 28, "d", "0")
		BLOC(914, 670, 422, 200, "EMITTER LIST") TEXTE("gris", 1125, 780, 28, "m", "NO EMITTER")
	end)
	page(4, "ELECTRO OPTICAL TURRET", function()
		BOITE("noir", "trait", 24, 72, 866, 798, 3)
		for _, k in ipairs({-1, 1}) do RECT("blanc", CX + 17 + (k < 0 and -90 or 30), 470, 60, 3) RECT("blanc", CX + 16, k < 0 and 382 or 502, 3, 60) end
		SI("CDE_OPTRONIQUE_MISSION", -0.5, 0.5, function() TEXTE("ambre", CX + 17, 620, 40, "m", "TURRET OFF") end)
		SI("CDE_OPTRONIQUE_MISSION", 0.5, 1.5, function() TEXTE("vert", CX + 17, 620, 40, "m", "TURRET READY") TEXTE("gris", CX + 17, 670, 28, "m", "NO VIDEO") end)
		porteur() BLOC(914, 404, 422, 466, "TURRET") choix(468, "POWER", "CDE_OPTRONIQUE_MISSION", "ON", "OFF")
		for i, l in ipairs({{"AZIMUTH", "0"}, {"ELEVATION", "0"}, {"FIELD OF VIEW", "WIDE"}, {"LASER", "SAFE"}}) do TEXTE("gris", 934, 468 + i * 42, 25, "g", l[1]) TEXTE("blanc", 1314, 468 + i * 42, 28, "d", l[2]) end
	end)
	page(5, "LINK 16", function()
		BLOC(24, 72, 866, 798, "NETWORK")
		TEXTE("gris", 60, 150, 28, "g", "TERMINAL") ETAT(850, 150, 32, "d", "CDE_LIAISON_16", {{"IN NET", "vert", 0.5, 1e9}, {"OFF", "ambre", -1e9, 0.5}})
		TEXTE("gris", 60, 206, 28, "g", "NET TIME") VAL("blanc", 850, 206, 32, "d", "%s", "NAV_HEURE") TEXTE("gris", 60, 262, 28, "g", "ROLE") TEXTE("blanc", 850, 262, 32, "d", "C2 / AEW")
		RECT("trait", 60, 306, 790, 3) TEXTE("blanc", 60, 344, 28, "g", "PARTICIPANTS") TEXTE("blanc", 850, 344, 32, "d", "1") TEXTE("vert", 60, 400, 30, "g", "OWN SHIP") VAL("vert", 850, 400, 30, "d", "%.0f FT", "S_ALT")
		TEXTE("gris", 457, 640, 30, "m", "NO OTHER PARTICIPANT") porteur()
		BLOC(914, 404, 422, 466, "DATALINK") choix(468, "POWER", "CDE_LIAISON_16", "ON", "OFF")
	end)
end)
