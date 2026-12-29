-- Écran d'un poste opérateur : 5 pages choisies par les touches AIR, MER, ESM, OPTRO et LIAISON de la console.
-- À gauche la carte (ou la vue de la tourelle), à droite la piste choisie et un volet qui suit le menu COM / NAV / DATA / MENU, en bas l'audio et l'aide.
-- Tout est calculé dans Systems/operateurs.lua (EOP*, OPS*) ; ici on ne fait que dessiner. Sans piste reçue, l'écran le dit.
-- AVANT : la même chose en répétiteur sur l'écran du bas des pilotes (pages 19 et 22 à 26), sous le numéro de poste 6, sans audio ni menus.
local AVANT = ECRAN == "ECRAN_4"
if AVANT then DALLE_L, DALLE_H, LARGEUR, SANS_FOND = 0.307, 0.23, 1360, true else DALLE_L, DALLE_H, LARGEUR = 0.64, 0.42, 1360 end
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
SANS_FOND = nil
dofile(LockOn_Options.script_path.."camera_boule.lua")
dofile(LockOn_Options.script_path.."Ecrans/reglages_operateur.lua")
dofile(LockOn_Options.script_path.."radar_sol.lua")
dofile(LockOn_Options.script_path.."reglages_contre_mesures.lua")
dofile(LockOn_Options.script_path.."Ecrans/carte_fond.lua")
local N = AVANT and "6" or ECRAN:sub(-1)
local E, O, C, PAGE_OP, MENU = "EOP"..N.."_", "OPS"..N.."_", "CDE_OP"..N.."_", "PAGE_OP"..N, "OPS"..N.."_MENU"
local CX, CY, R = OP.cx, OP.cy, OP.r
local VIA = {{"BY GAME: SIDE ONLY", "gris", 0.5, 1.5}, {"BY SRS", "vert", 1.5, 2.5}, {"BY GLOBALEYE", "vert", 2.5, 3.5}, {"BY MISSION", "vert", 3.5, 4.5}}
local COULEURS = {"jaune", "bleu", "rouge", "vert"} -- inconnu, ami, hostile, neutre
local NOMS = {"UNKNOWN", "FRIEND", "HOSTILE", "NEUTRAL"}
local function est(p, n, dessin) SI(p, n - 0.5, n + 0.5, dessin) end
-- réponse au mode 4 (Systems/operateurs.lua, iff) : pas de réponse reste gris, ce n'est pas un hostile
local MODE4 = {{"M4 VALID", "vert", 0.5, 1.5}, {"M4 NO REPLY", "gris", 1.5, 2.5}, {"M4 BAD REPLY", "ambre", 2.5, 3.5}, {"M4 NO KEY", "ambre", 3.5, 4.5}, {"IFF RANGE", "gris", 4.5, 5.5}, {"IFF BLIND SIDE", "gris", 5.5, 6.5}, {"IFF MASKED", "gris", 6.5, 7.5}}
local function ligne(x, y, l, titre, f, p, coul) TEXTE("gris", x, y, 23, "g", titre) VAL(coul or "blanc", x + l, y, 27, "d", f, p) end

-- zone vue par le radar du sol : quatre bords et le trait depuis l'avion (carre, Systems/operateurs.lua)
local function carre(coul, p, x, y, e, seul) REPERE(x, y, {}, function() for b = 1, seul and 4 or 5 do TRAIT_MOBILE(coul, p..b, b == 5 and e * 0.6 or e, K) end end) end
local function avion(x, y) RECT("vert", x - 2, y - 20, 4, 38) POLY("vert", {{x, y - 8}, {x + 22, y + 5}, {x + 22, y + 9}, {x - 22, y + 9}, {x - 22, y + 5}}) RECT("vert", x - 9, y + 14, 18, 4) end
-- vers où vole l'avion : une grande flèche qui part de son nez, lisible sur l'image comme sur la carte
local function sens(x, y, l)
	for _, q in ipairs({{"noir", 3}, {"vert", 0}}) do local m = q[2]
		RECT(q[1], x - 2 - m, y - 20 - l + 14, 4 + 2 * m, l - 14)
		POLY(q[1], {{x, y - 24 - l - 1.8 * m}, {x + 13 + 1.6 * m, y - 20 - l + 18 + m}, {x - 13 - 1.6 * m, y - 20 - l + 18 + m}})
	end
end
local function graduations(r) -- rose tournée au cap
	for a = 0, 350, 10 do local l = a % 30 == 0 and 16 or 8 local x1, y1 = POL(0, 0, r, a) local x2, y2 = POL(0, 0, r - l, a) TRAIT("blanc", x1, y1, x2, y2, 2) end
	for a = 0, 330, 30 do local x, y = POL(0, 0, r - 32, a) TEXTE("gris", x, y, 22, "m", ({[0] = "N", [90] = "E", [180] = "S", [270] = "W"})[a] or tostring(a / 10), {rot = -a}) end
end
local function axe_tourelle(x, y, r) SI("TUR_MODE", 1.5, 4.5, function() REPERE(x, y, {rot = {"EOP_TURR", 1}}, function() for q = -r, -60, 30 do RECT("cyan", -1, q, 2, 14) end end) end) end
-- carte réduite à un côté (DCLT) : avion au bord, à gauche, à droite ou en bas
local Q, R2 = OP.demi, 2 * R
local CARRE = BORDS(CX - Q, CY - Q, 2 * Q, 2 * Q)
local function un_cote()
	FENETRE(CARRE, function() REPERE(CX, CY, {dx = {E.."AX", 1}, dy = {E.."AY", 1}}, function()
		for k = 1, 4 do CERCLE(k % 2 == 0 and "gris" or "trait", 0, 0, R2 * k / 4, 2) end
		REPERE(0, 0, {rot = {E.."NEZ", 1}}, function()
			REPERE(0, 0, {rot = {"NAV_CAP", 1}}, function() graduations(R) end)
			est("CDE_RADAR_MISSION", 1, function() for _, a in ipairs({15, 165, -15, -165}) do local x1, y1 = POL(0, 0, 60, a) local x2, y2 = POL(0, 0, R2, a) TRAIT("vtf", x1, y1, x2, y2, 3) end end)
			axe_tourelle(0, 0, R2)
			avion(0, 0) sens(0, 0, 74)
		end)
	end) end)
	CADRE("trait", CARRE[1][1], CARRE[1][2], 2 * Q, 2 * Q, 2)
	for _, b in ipairs({{20, 62, 170, AVANT and 100 or 178}, {622, 62, 186, 154}, {20, 574, 118, AVANT and 0 or 110}, {20, AVANT and 706 or 676, 186, AVANT and 60 or 90}, {630, 676, 178, 90}, {722, 574, 86, AVANT and 0 or 60}}) do RECT("fond", b[1], b[2], b[3], b[4]) end -- place des textes
	for d = 1, 2 do est(E.."DCLT", d, function()
		local s = d == 1 and 1 or -1
		est(O.."ORI", 1, function() VAL("cyan", CX + s * R - s * (R - 6), CY + 16, 22, s > 0 and "d" or "g", "%.0f", E.."DEMI") VAL("cyan", CX - s * (Q - 8), CY + 16, 22, s > 0 and "g" or "d", "%.0f NM", O.."PORTEE") end)
	end) end
	est(O.."ORI", 2, function() VAL("cyan", CX + 8, CY + 14, 22, "g", "%.0f", E.."DEMI") VAL("cyan", CX + 8, CY - Q + 46, 22, "g", "%.0f NM", O.."PORTEE") end)
end
-- vraie carte aéronautique derrière les pistes ; ECH : portée qu'aurait la carte entière à la même échelle
local function fond_carte()
	if not CARTES then return end
	local rond = {} for a = 0, 354, 6 do rond[#rond + 1] = {POL(CX, CY, R, a)} end
	FENETRE(nil, function()
		FOND_CARTE({poser = poser_metres, x = CX * K, y = -CY * K, r = R * K, portees = {5, 10, 20, 40, 80, 120, 160, 240, 320}, portee = E.."ECH", force = E.."FOND", cap = "CARTE_R", loin = 2.3, place = {E.."AX", E.."AY", K}, nez = E.."NEZ"})
	end, {{rond, {E.."VUE", -0.5, 0.5}}, {CARRE, {E.."VUE", 0.5, 1.5}}})
	SI(E.."FOND", 0.01, 2, function() for p, m in pairs(CARTES.echelles) do SI(E.."ECH", p - 0.4, p + 0.4, function() TEXTE("gris", 800, 652, 20, "d", "CHART "..CARTES.noms[m]) end) end end)
end
-- points marqués : une épingle juste au-dessus du point, pour ne pas cacher l'écho
local function marques() for k = 1, OP.marques do local M = E.."M"..k est(M, 1, function() REPERE(CX, CY, {dx = {M.."X", 1}, dy = {M.."Y", 1}}, function()
	POLY("noir", {{0, -9}, {-15, -48}, {15, -48}}) POLY("ambre", {{0, -12}, {-12, -45}, {12, -45}}) TEXTE("noir", 0, -35, 21, "m", tostring(k))
end) end) end end
local function rose()
	est(E.."VUE", 1, un_cote)
	est(E.."VUE", 0, function()
	CERCLE("gris", CX, CY, R, 2) CERCLE("trait", CX, CY, R / 2, 2)
	REPERE(CX, CY, {rot = {"NAV_CAP", 1}}, function() graduations(R) end)
	axe_tourelle(CX, CY, R) avion(CX, CY) sens(CX, CY, 74)
	end)
	BOITE("fond", "vert", CX - 42, 62, 84, 36, 3) VAL("vert", CX, 81, 30, "m", "%03.0f", "NAV_CAP_TXT")
	ligne(24, 84, 190, "GS", "%.0f KT", "S_SOL", "vert") ligne(24, 114, 190, "ALT", "%.0f FT", "S_ALT", "vert")
	VAL("vert", 24, 722, 22, "g", "%s", "NAV_LAT") VAL("vert", 24, 750, 22, "g", "%s", "NAV_LON")
	est(E.."BUM", 1, function() VAL("cyan", 24, 692, 23, "g", "%s", E.."BUMT") end) -- où nous sommes, compté depuis le bullseye
end
-- zones à fouiller : des véhicules arrêtés quelque part dedans
local function zones_sol(x, y) for k = 1, 4 do local P = E.."RZ"..k est(P, 1, function()
	carre("jaune", P, x, y, 2.5, true)
	REPERE(x, y, {dx = {P.."X", 1}, dy = {P.."Y", 1}}, function() VAL("jaune", 0, 0, 20, "m", "%s", P.."T") end)
end) end end
-- bullseye, et BRAA d'une piste à l'autre (Systems/ecran_clic.lua)
local function braa()
	est(E.."BU", 1, function() REPERE(CX, CY, {dx = {E.."BUX", 1}, dy = {E.."BUY", 1}}, function()
		for _, q in ipairs({{"noir", 7}, {"cyan", 3}}) do CERCLE(q[1], 0, 0, 16, q[2]) end
		CERCLE("cyan", 0, 0, 8, 2.5) RECT("cyan", -2, -2, 4, 4)
	end) end)
	REPERE(CX, CY, {}, function() -- un bord noir : les traits restent lisibles sur la carte claire
		for _, q in ipairs({{"noir", 6}, {"cyan", 3}}) do TRAIT_MOBILE(q[1], E.."BT", q[2], K) end
		for _, q in ipairs({{"noir", 6}, {"vert", 3}}) do TRAIT_MOBILE(q[1], E.."IT", q[2], K) end
	end)
	est(E.."IP", 1, function() REPERE(CX, CY, {dx = {E.."IPX", 1}, dy = {E.."IPY", 1}}, function() -- point de rencontre
		for _, q in ipairs({{"noir", 7}, {"vert", 3.5}}) do LIGNES(q[1], {{-10, -10}, {10, 10}}, q[2]) LIGNES(q[1], {{-10, 10}, {10, -10}}, q[2]) end
	end) end)
	est(E.."RF", 1, function() REPERE(CX, CY, {dx = {E.."RFX", 1}, dy = {E.."RFY", 1}}, function() CERCLE("noir", 0, 0, 22, 7) CERCLE("cyan", 0, 0, 22, 3) end) end)
	est(E.."BTM", 1, function() REPERE(CX, CY, {dx = {E.."BTMX", 1}, dy = {E.."BTMY", 1}}, function() BOITE("fond", "cyan", -56, -16, 112, 32, 2) VAL("blanc", 0, 1, 24, "m", "%s", E.."BRV") end) end)
end
-- zones, lignes et textes dessinés dans l'éditeur de mission (Systems/dessins.lua)
local TEINTES_DESSINS = {"bleu", "rouge", "vert", "ambre", "gris"} -- le blanc devient gris : les pistes doivent rester ce qui se voit le mieux
local function dessins()
	REPERE(CX, CY, {}, function() for c, n in ipairs({30, 30, 20, 20, 24}) do for k = 1, n do TRAIT_MOBILE(TEINTES_DESSINS[c], E.."D"..c.."_"..k, 2, K) end end end)
	for k = 1, 10 do local P = E.."DT"..k for c, t in ipairs(TEINTES_DESSINS) do est(P, c, function() REPERE(CX, CY, {dx = {P.."X", 1}, dy = {P.."Y", -1}}, function() VAL(t, 0, 0, 18, "m", "%s", P.."T") end) end) end end
end
local function carte()
	if not AVANT then
		est(E.."BUC", 1, function() VAL("mag", 800, 720, 22, "d", "%s", E.."BUCT") end)
	end
	for k = 1, OP.points do REPERE(CX, CY, {dx = {E.."R"..k.."X", 1}, dy = {E.."R"..k.."Y", 1}}, function()
		for j, c in ipairs({"blanc", "mag"}) do est(E.."R"..k, j, function() LIGNES(c, {{0, -8}, {8, 0}, {0, 8}, {-8, 0}}, 2, true) end) end
	end) end
	-- couverture du radar : 150 degrés de chaque côté, angles morts devant et derrière
	est(E.."VUE", 0, function() est("CDE_RADAR_MISSION", 1, function() for _, k in ipairs({1, -1}) do
		ARC("vert", CX, CY, R - 5, k > 0 and 15 or -165, k > 0 and 165 or -15, 3)
		for _, a in ipairs({15, 165}) do local x1, y1 = POL(CX, CY, 60, a * k) local x2, y2 = POL(CX, CY, R - 6, a * k) TRAIT("vtf", x1, y1, x2, y2, 3) end
	end end)
	VAL("cyan", CX + R / 2 + 6, CY + 16, 22, "g", "%.0f", E.."DEMI") VAL("cyan", CX + R - 6, CY + 16, 22, "d", "%.0f NM", O.."PORTEE") end)
	if AVANT then TEXTE("gris", 800, 84, 22, "d", "RADAR") ETAT(800, 112, 24, "d", "CDE_RADAR_MISSION", {{"OFF", "ambre", -1, 0.5}})
	est("CDE_RADAR_MISSION", 1, function() ETAT(800, 112, 24, "d", "ORD_RADAR_MODE", {{"AIR", "cyan", 0.5, 1.5}, {"SURF", "cyan", 1.5, 2.5}, {"MIXED", "cyan", 2.5, 3.5}}) end) end
	est(E.."CUR", 1, function() VAL("mag", 800, 124, 24, "d", "%s", E.."CURT") end)
	est(PAGE_OP, 2, function()
		est(E.."W", 1, function() carre("cyan", E.."W", CX, CY, 2, true) end) -- dernière image faite
		zones_sol(CX, CY)
		for k, c in ipairs({"mag", "ambre"}) do est(E.."Z", k, function() carre(c, E.."Z", CX, CY, 3) VAL(c, 800, 152, 24, "d", "%s", E.."ZT") VAL(c, 800, 180, 24, "d", "%s", E.."ZC") end) end -- prochaine image : ce que prendra R
	end)
	VAL("blanc", 800, 750, 24, "d", "%.0f TRACKS", E.."NB") SI(E.."CACHES", 0.5, 99, function() VAL("ambre", 800, AVANT and 720 or 692, 22, "d", "%.0f NOT DRAWN", E.."CACHES") end)
end
local FORMES = {{{0, -12}, {10, 8}, {-10, 8}}, {{-13, -3}, {13, -3}, {7, 8}, {-7, 8}}, {{-9, -9}, {9, -9}, {9, 9}, {-9, 9}}} -- avion, navire, sol
local function symboles() -- mêmes pièces pour la carte et pour la vue de la tourelle
	local k = 0
	for id, nb in ipairs(OP.places) do for _ = 1, nb do
		k = k + 1
		local S, c = E.."S"..k, COULEURS[id]
		REPERE(CX, CY, {dx = {S.."X", 1}, dy = {S.."Y", 1}}, function()
			local function forme() for f, pts in ipairs(FORMES) do est(S, f, function() LIGNES(c, pts, 3, true) end) end end
			if AVANT then forme() else est(E.."CHEVRON", 0, forme) est(E.."CHEVRON", 1, function() SI(S, 0.5, 3.5, function() LIGNES(c, {{-10, 34}, {0, 26}, {10, 34}}, 3) end) end) end -- sur l'image : un chevron dessous, la cible reste visible
			SI(S, 0.5, 3.5, function() VAL(c, 15, -14, 20, "g", "%.0f", S.."N") end)
			TRAIT_MOBILE(c, S.."V", 2.5, K)
		end)
	end end
	if not AVANT then est(E.."CUR", 1, function() REPERE(CX, CY, {dx = {E.."CX", 1}, dy = {E.."CY", 1}}, function()
		for _, a in ipairs({-1, 1}) do RECT("mag", a < 0 and -30 or 12, -1.5, 18, 3) RECT("mag", -1.5, a < 0 and -30 or 12, 3, 18) end
	end) end) end
	if not AVANT then est(E.."T", 1, function() REPERE(CX, CY, {dx = {E.."TX", 1}, dy = {E.."TY", 1}}, function() -- là où regarde la caméra
		for _, q in ipairs({{"noir", 6}, {"cyan", 3}}) do LIGNES(q[1], {{0, -15}, {15, 0}, {0, 15}, {-15, 0}}, q[2], true) end
	end) end) end
	est(E.."SELV", 1, function() REPERE(CX, CY, {dx = {E.."SELX", 1}, dy = {E.."SELY", 1}}, function()
		for _, a in ipairs({-1, 1}) do for _, b in ipairs({-1, 1}) do LIGNES("blanc", {{20 * a, 10 * b}, {20 * a, 20 * b}, {10 * a, 20 * b}}, 3) end end
	end) end)
end
-- nom donné par un opérateur, sous le symbole
local function noms_pistes() for k = 1, OP.noms do local J = E.."J"..k est(J, 1, function() REPERE(CX, CY, {dx = {J.."X", 1}, dy = {J.."Y", 1}}, function() VAL("blanc", 15, 7, 19, "g", "%s", J.."T") end) end) end end
-- points de la route dans l'image de la caméra : bord noir pour rester lisibles (Systems/points_camera.lua)
local function route_camera() for k = 1, OP.points do local P = E.."R"..k REPERE(CX, CY, {dx = {P.."X", 1}, dy = {P.."Y", 1}}, function()
	for j, c in ipairs({"blanc", "mag"}) do est(P, j, function()
		for _, q in ipairs({{"noir", 7}, {c, 3}}) do LIGNES(q[1], {{0, -13}, {13, 0}, {0, 13}, {-13, 0}}, q[2], true) end
		RECT("noir", -88, -42, 176, 25) VAL(c, 0, -29, 21, "m", "%s", E.."RT"..k)
	end) end
end) end end
-- sites situés à l'écoute (Systems/carte_sites.lua) : en ambre l'ellipse où il se trouve, tirets tant qu'elle est large ; en rouge jusqu'où il tire, tirets tant que sa place n'est pas sûre
local function sites()
	for j = 1, 4 do
		local U = E.."U"..j
		REPERE(CX, CY, {}, function()
			for q = 1, 24 do SEGMENT("rouge", q % 2 == 1 and U.."R" or U.."T", U.."Z"..q, U.."Z"..q % 24 + 1, 3, K) end
			for q = 1, 12 do SEGMENT("ambre", q % 2 == 1 and U.."P" or U.."Q", U.."E"..q, U.."E"..q % 12 + 1, 2.5, K) end
		end)
		SI(U, 1.5, 4.5, function() est(U.."V", 1, function() REPERE(CX, CY, {dx = {U.."X", 1}, dy = {U.."Y", 1}}, function()
			for n, c in ipairs({"gris", "vert", "ambre", "rouge"}) do est(U.."S", n, function() LIGNES(c, {{0, -11}, {11, 0}, {0, 11}, {-11, 0}}, 4, true) end) end
			VAL("blanc", 18, -10, 22, "g", "%s", U.."N") SI(U, 1.5, 3.5, function() VAL("ambre", 18, 13, 19, "g", "%s", U.."D") end) est(U, 4, function() VAL("vert", 18, 13, 19, "g", "%s", U.."D") end)
		end) end) end)
	end
	est(E.."Q", 1, function() for n, c in ipairs({"blanc", "cyan", "rouge", "vert"}) do VAL(c, 800, 56 + n * 28, n == 1 and 27 or 23, "d", "%s", E.."Q"..n) end end)
	est(E.."QD", 1, function() RECT("noir", CX - 170, CY + 130, 340, 36) VAL("rouge", CX, CY + 148, 28, "m", "%s", E.."QDT") end)
end
local function ecoute()
	VAL("cyan", CX + R / 2 + 6, CY + 16, 22, "g", "%.0f", E.."DEMI") VAL("cyan", CX + R - 6, CY + 16, 22, "d", "%.0f NM", O.."PORTEE")
	sites()
	est("CDE_AUTOPROTECTION", 0, function() TEXTE("ambre", CX, CY + 90, 32, "m", "RECEIVER OFF") end)
	for k = 1, 12 do
		local p = "EOP_E"..k
		SI(E.."K"..k, 0.5, 3.5, function()
			REPERE(CX, CY, {rot = {p.."R", 1}}, function() RECT("gris", -1.5, -R, 3, R * 0.2) end)
			REPERE(CX, CY, {dx = {p.."X", 1}, dy = {p.."Y", 1}}, function()
				VAL("blanc", 16, 0, 20, "g", "%s", p.."NOM")
				for j, c in ipairs({"vert", "ambre", "rouge"}) do est(E.."K"..k, j, function() LIGNES(c, {{0, -11}, {11, 0}, {0, 11}, {-11, 0}}, 4, true) end) end
			end)
		end)
	end
	VAL("blanc", 800, 750, 24, "d", "%.0f EMITTERS", E.."NB")
	-- d'où vient la menace : ambre, un radar nous verrouille ; rouge, on nous tire dessus ; un missile vu avance vers le centre
	for k = 6, 1, -1 do
		local p = "EOP_M"..k
		SI(p, 0.5, 3.5, function()
			REPERE(CX, CY, {rot = {p.."R", 1}}, function()
				for j, c in ipairs({"ambre", "rouge", "rouge"}) do est(p, j, function()
					ARC(c, 0, 0, R - 9, -13, 13, 14)
					if j == 1 then for q = 70, R - 50, 40 do RECT(c, -1.5, -q - 24, 3, 24) end else RECT(c, -2.5, -R + 20, 5, R - 80) end
					local function fleche(m) POLY(c, {{0, -R + 74 - m}, {-30 + m, -R + 16}, {30 - m, -R + 16}}) end
					if j == 1 then fleche(6) else est("EOP_CLI", 1, function() fleche(0) end) end
				end) end
			end)
			REPERE(CX, CY, {dx = {p.."X", 1}, dy = {p.."Y", 1}}, function()
				est(p, 3, function() CERCLE("rouge", 0, 0, 20, 4) POLY("blanc", {{0, -11}, {11, 0}, {0, 11}, {-11, 0}}) end)
				est(p.."V", 1, function() RECT("noir", 26, -16, 150, 32) SI(p, 1.5, 3.5, function() VAL("rouge", 32, 0, 24, "g", "%s", p.."T") end) est(p, 1, function() VAL("ambre", 32, 0, 24, "g", "%s", p.."T") end) end)
			end)
		end)
	end
end
local function tourelle_avant() -- répétiteur des pilotes : dessin seul, l'image de la boule est réservée aux postes arrière
	BOITE("noir", "trait", 24, 64, 782, 702, 3)
	local v = OP.vue
	for _, a in ipairs({-1, 1}) do
		for _, b in ipairs({-1, 1}) do LIGNES("blanc", {{CX + v * a, CY + (v - 40) * b}, {CX + v * a, CY + v * b}, {CX + (v - 40) * a, CY + v * b}}, 3) end
		RECT("blanc", CX + (a < 0 and -90 or 30), CY - 1, 60, 3) RECT("blanc", CX - 1, CY + (a < 0 and -90 or 30), 3, 60)
	end
	est("CDE_OPTRONIQUE_MISSION", 0, function() TEXTE("ambre", CX, CY + 130, 38, "m", "TURRET OFF") end)
	est("CDE_OPTRONIQUE_MISSION", 1, function()
		TEXTE("gris", 40, 90, 23, "g", "AZ") VAL("vert", 200, 90, 28, "d", "%+.1f", "TUR_AZ") TEXTE("gris", 40, 122, 23, "g", "EL") VAL("vert", 200, 122, 28, "d", "%+.1f", "TUR_SITE")
		TEXTE("gris", 620, 90, 23, "g", "FOV") VAL("vert", 790, 90, 28, "d", "%.1f", "TUR_CHAMP")
		ETAT(CX, 90, 28, "m", "TUR_MODE", {{"STOWED", "gris", 0.5, 1.5}, {"MANUAL", "cyan", 1.5, 2.5}, {"TRACKING", "vert", 2.5, 3.5}, {"GROUND POINT", "vert", 3.5, 4.5}})
		SI("TUR_PISTE", 0.5, 1e6, function() VAL("vert", CX, 122, 26, "m", "TRK %.0f", "TUR_PISTE") end)
		SI("TUR_DIST", 0.01, 1e6, function() VAL("vert", 790, 122, 28, "d", "%.1f NM", "TUR_DIST") end)
		VAL("vert", 40, 746, 24, "g", "%s", "EOP_TURLAT") VAL("vert", 230, 746, 24, "g", "%s", "EOP_TURLON")
		TEXTE("gris", 790, 746, 22, "d", "SYMBOLIC VIEW")
		-- direction vue de dessus, et site à droite
		CERCLE("trait", 78, 660, 40, 2) REPERE(78, 660, {rot = {"EOP_TURR", 1}}, function() RECT("cyan", -1.5, -40, 3, 40) end) RECT("vert", 75, 655, 6, 12)
		RECT("trait", 780, 200, 3, 440) for s = -90, 20, 30 do RECT("gris", 768, 280 - s * 4, 12, 2) end
		SI("TUR_SITE", -90.5, 20.5, function() REPERE(780, 280, {dy = {"TUR_SITE", -4}}, function() POLY("cyan", {{-4, 0}, {-20, -9}, {-20, 9}}) end) end)
	end)
end
-- page tourelle des postes : grande image de la boule (vraie caméra du jeu, camera_boule.lua) et colonne étroite
local function croix(x, y, l, e) for _, c in ipairs({{"noir", e + 3, 2}, {"blanc", e, 0}}) do for _, a in ipairs({-1, 1}) do
	RECT(c[1], x + (a < 0 and -l or 28) - c[3], y - c[2] / 2, l - 28 + 2 * c[3], c[2]) RECT(c[1], x - c[2] / 2, y + (a < 0 and -l or 28) - c[3], c[2], l - 28 + 2 * c[3])
end end end
-- boutons à toucher (Ecrans/boutons_operateur.lua)
local CASE, ZONE = OP.CASE, OP.zone
local LETTRE = 0.65 -- largeur d'une lettre, en part de sa hauteur
local function bouton(b)
	if b.muet then return end
	local x, y, x2, y2 = OP.place(b)
	local l, h = x2 - x, y2 - y
	local m, deux, bas = x + l / 2, b.e or b.v or b.s, h < 30
	local function tient(t, maxi) return math.min(maxi, (l - 10) / (#t * LETTRE)) end
	local function nom(p) return OP.parametre(N, p) end
	local function titre(coul)
		if b.cote then TEXTE(coul, x + 12, y + h / 2 + 1, 21, "g", b.t)
		elseif deux then TEXTE(coul, m, y + h * 0.28, tient(b.t, 18), "m", b.t)
		else TEXTE(coul, m, y + h / 2 + 1, b.grand or tient(b.t, bas and 21 or 25), "m", b.t) end
	end
	if not b.plat then
		BOITE("pan2", "trait", x, y, l, h, 2)
		if b.on then SI(nom(b.on[1]), b.on[2], b.on[3], function() BOITE("choix", "cyan", x, y, l, h, 3) end) end
	end
	local g = b.gris
	if b.gris_sauf and tonumber(N) ~= b.gris_sauf then BOITE("pan", "trait", x, y, l, h, 2) titre("inactif")
	elseif g then
		SI(nom(g[1]), g[2], g[3], function() BOITE("pan", "trait", x, y, l, h, 2) titre("inactif") end)
		SI(nom(g[1]), -1e9, g[2], function() titre(b.coul or "blanc") end) SI(nom(g[1]), g[3], 1e9, function() titre(b.coul or "blanc") end)
	else titre((deux and not b.plat) and "gris" or b.coul or (b.plat and "gris") or "blanc") end
	if b.e then for _, c in ipairs(b.e[2]) do SI(nom(b.e[1]), c[3], c[4], function() TEXTE(c[2], m, y + h * 0.7, tient(c[1], 23), "m", c[1]) end) end
	elseif b.v then VAL(b.v[3], m, y + h * 0.7, 23, "m", b.v[1], nom(b.v[2]))
	elseif b.s then TEXTE("blanc", m, y + h * 0.7, tient(b.s, b.grand or 23), "m", b.s) end
	if b.cote then VAL(b.cote[3], x2 - 12, y + h / 2 + 1, 21, "d", b.cote[1], b.cote[2]) end
	for _, q in ipairs(b.feu or {}) do SI(nom(q[1]), q[2], q[3], function()
		RECT(q[4], x, y, l, h) TEXTE(q[4] == "rouge" and "blanc" or "noir", m, y + h / 2 + 1, tient(q[5], 25), "m", q[5])
	end) end
end
-- groupes dessinés entre deux couches : ceux dont le premier paramètre est dans la liste
local function boutons(choix) for _, g in ipairs(OP.groupes) do if choix(g) and #g.boutons > 0 then
	local function suite(k) local q = g.si[k] if not q then for _, b in ipairs(g.boutons) do bouton(b) end return end SI(OP.parametre(N, q[1]), q[2], q[3], function() suite(k + 1) end) end
	local montre for _, b in ipairs(g.boutons) do montre = montre or not b.muet end
	if montre then suite(1) end
end end end
-- colonne étroite : piste choisie (rangée r, deux lignes) et liste (à la rangée suivante)
local function pistes_etroites(x, l, r)
	local g, d, y = x + 14, x + l - 14, r * ZONE
	est(E.."D", 0, function() TEXTE("gris", x + l / 2, y + 27, 24, "m", "NO TRACK SELECTED") end)
	SI(E.."D", 0.5, 4.5, function()
		for k, c in ipairs(COULEURS) do est(E.."D", k, function() VAL(c, g, y + 14, 25, "g", "%.0f", E.."DNUM") TEXTE(c, d, y + 14, 22, "d", NOMS[k]) end) end
		VAL("blanc", g + 66, y + 14, 23, "g", "%s", E.."DNOM") VAL("blanc", g, y + 40, 23, "g", "%03.0f", E.."DBRG") VAL("blanc", x + l * 0.49, y + 40, 23, "d", "%.1f NM", E.."DDIST") VAL("blanc", d, y + 40, 23, "d", "%s", E.."DALT")
	end)
	RECT("trait", x + 6, y + 2 * ZONE, l - 12, 2)
	for k = 1, OP.lignes_etroites do
		local q, p = y + (k + 1.5) * ZONE, E.."L"..k
		est(E.."RANG", k, function() RECT("choix", x + 4, q - 12, l - 8, 24) end)
		for n, c in ipairs(COULEURS) do est(p, n, function() RECT(c, x + 10, q - 8, 8, 17) end) end
		SI(p, 0.5, 4.5, function() VAL("blanc", x + 68, q, 22, "d", "%.0f", p.."N") VAL("blanc", x + 78, q, 22, "g", "%s", p.."NOM") VAL("blanc", d, q, 22, "d", "%s", p.."POS") end)
	end
end
local function rond(coul, r) local t = {} for i = 0, 47 do t[#t + 1] = {POL(0, 0, r, i * 7.5)} end POLY(coul, t) end
local function entre(t, n) local k = math.floor(n) return n == k and t[k] or math.sqrt(t[k] * t[k + 1]) end -- demi-cran entre deux réglages
-- voile noir de la nuit sur l'image, comme celui des autres écrans (MB_CAM_VOILE, Systems/boule.lua)
local function voile(x, y, l)
	local f, L, H = CreateElement "ceMeshPoly", l * K, l * 0.75 * K
	f.primitivetype, f.material, f.vertices, f.indices = "triangles", MakeMaterial("arcade.tga", {0, 0, 0, 255}), {{-L, H}, {L, H}, {L, -H}, {-L, -H}}, {0, 1, 2, 0, 2, 3}
	poser(f, {x = x, y = y, p = {"MB_CAM_VOILE"}, c = {{"opacity_using_parameter", 0}}})
end
-- une image de la boule, demi-largeur l : p donne son numéro dans CAMERA_BOULE.images ; sauf : numéros à passer
-- L'image est mélangée à moitié avec un fond uni, qui peut être négatif : cela décale le niveau, et une couleur négative inverse l'image (noir chaud).
local function vue(x, y, l, p, sauf, zoom)
	local z = zoom or 1 -- grossit le milieu de l'image
	local haut, B = l * 0.75, CAMERA_BOULE
	local coins, faces = {{-l * K, haut * K}, {l * K, haut * K}, {l * K, -haut * K}, {-l * K, -haut * K}}, {0, 1, 2, 0, 2, 3}
	for v, m in ipairs(B.images) do if not (sauf and sauf[v]) then est(p, v, function()
		for n = 1, #B.pentes, 0.5 do SI("TUR_CONTRASTE", n - 0.25, n + 0.25, function()
			local pente = m.sens * entre(B.pentes, n)
			local f, fond = CreateElement "ceMeshPoly", 2 * (m.gris - pente * m.niveau)
			f.primitivetype, f.material, f.vertices, f.indices = "triangles", MakeMaterial("arcade.tga", {255, 255, 255, 255}), coins, faces
			poser(f, {x = x, y = y, p = {p}, c = {{"change_color_when_parameter_equal_to_number", 0, v, fond, fond, fond}}})
			local e = CreateElement "ceTexPoly"
			e.material = MakeMaterial("mfd"..B.toile, {255, 255, 255, 127.5})
			e.vertices, e.indices, e.tex_coords = coins, faces, {{0.5 - 0.5 / z, 0.5 - 0.5 / z}, {0.5 + 0.5 / z, 0.5 - 0.5 / z}, {0.5 + 0.5 / z, 0.5 + 0.5 / z}, {0.5 - 0.5 / z, 0.5 + 0.5 / z}}
			local c = {}
			for lum = -3, 3, 0.5 do local g = 2 * pente * entre(m.lumieres, lum + 4) c[#c + 1] = {"change_color_when_parameter_equal_to_number", 0, lum, g, g, g} end
			poser(e, {x = x, y = y, p = {"TUR_LUM"}, c = c})
		end) end
		-- le soleil, trop fort pour l'écran : disque opaque par-dessus (Systems/boule.lua)
		if m.soleil then FENETRE(BORDS(x - l, y - haut, 2 * l, 2 * haut), function()
			local q, fin = l / OP.image.l * z, m.soleil
			for n, r in ipairs(OP.soleil) do est("MB_SOLEIL", n, function()
				REPERE(x, y, {dx = {"MB_SOLEIL_X", q}, dy = {"MB_SOLEIL_Y", q}}, function()
					for k = 3, 1, -1 do rond("halo"..fin, r * q * (1 + 0.1 * k)) end
					rond("eclat"..fin, r * q)
				end)
			end) end
		end) end
	end) end end
end
-- laser sous la croix : rouge quand il éclaire vraiment
local function laser_vu(x, y, t)
	SI("LAS_ETAT", 2.5, 3.5, function() VAL("rouge", x, y, t, "m", "LASER %.0f", "ORD_LAS_CODE") end)
	ETAT(x, y, t, "m", "LAS_ETAT", {{"LASER ARMED", "ambre", 0.5, 1.5}, {"LASER: NO TARGET", "ambre", 1.5, 2.5}, {"LASER: NO SPOT", "ambre", 3.5, 4.5}})
end
local function tourelle()
	local I, x, l = OP.image, 972, 366
	RECT("noir", I.x - I.l, I.y - I.h, 2 * I.l, 2 * I.h)
	est("CDE_OPTRONIQUE_MISSION", 0, function() TEXTE("ambre", I.x, I.y, 44, "m", "TURRET OFF") end)
	SI("MB_IMAGE", 0.5, 1.5, function()
		vue(I.x, I.y, I.l, "MB_CAM_IMAGE") voile(I.x, I.y, I.l)
		est("MB_CAM_IMAGE", 0, function() ETAT(I.x, I.y - 60, 30, "m", "MB_CAM_ETAT", {{"CAMERA NOT INSTALLED", "ambre", 0.5, 1.5}, {"CAMERA OFF", "ambre", 1.5, 2.5}, {"CAMERA UNAVAILABLE", "ambre", 2.5, 3.5}, {"CAMERA STARTING", "gris", 3.5, 5.5}}) end)
		SI("MB_PETIT", 0.5, 3.5, function() -- petite image, en bas à droite : l'autre infrarouge, ou de jour le milieu de l'image grossi
			local l = OP.petite.l
			RECT("noir", OP.petite.x - l - 3, OP.petite.y - l * 0.75 - 3, 2 * l + 6, l * 1.5 + 6) vue(OP.petite.x, OP.petite.y, l, "MB_PETIT", {true}) vue(OP.petite.x, OP.petite.y, l, "MB_PETIT", {[2] = true, [3] = true}, OP.petite.zoom) voile(OP.petite.x, OP.petite.y, l)
			croix(OP.petite.x, OP.petite.y, 50, 2) CADRE("blanc", OP.petite.x - l, OP.petite.y - l * 0.75, 2 * l, l * 1.5, 2)
			est("MB_PETIT", 1, function() TEXTE("ambre", OP.petite.x - l + 10, OP.petite.y - l * 0.75 + 16, 21, "g", "DAY TV  x"..OP.petite.zoom) end)
			for v = 2, 3 do est("MB_PETIT", v, function() TEXTE("ambre", OP.petite.x - l + 10, OP.petite.y - l * 0.75 + 16, 21, "g", CAMERA_BOULE.voies[v]) end) end
		end)
		croix(I.x, I.y, 100, 3)
		-- verrouillée : quatre coins autour de la croix ; point du sol tenu : petit losange au centre
		est("TUR_MODE", 3, function() for _, a in ipairs({-1, 1}) do for _, b in ipairs({-1, 1}) do LIGNES("vert", {{I.x + 44 * a, I.y + 24 * b}, {I.x + 44 * a, I.y + 44 * b}, {I.x + 24 * a, I.y + 44 * b}}, 4) end end end)
		est("TUR_MODE", 4, function() LIGNES("vert", {{I.x, I.y - 11}, {I.x + 11, I.y}, {I.x, I.y + 11}, {I.x - 11, I.y}}, 3, true) end)
		SI("TUR_IDENT", 0.5, 99.5, function() VAL("vert", I.x, 90, 28, "m", "IDENTIFYING %.0f", "TUR_IDENT") end)
		ETAT(I.x, 90, 28, "m", "TUR_IDENT", {{"ZOOM IN TO IDENTIFY", "ambre", -1.5, -0.5}, {"TOO FAR TO IDENTIFY", "ambre", -2.5, -1.5}})
	end)
	laser_vu(I.x, I.y + 135, 30)
	CADRE("trait", I.x - I.l, I.y - I.h, 2 * I.l, 2 * I.h, 3)
	est("CDE_OPTRONIQUE_MISSION", 1, function()
		CERCLE("cyan", 78, 706, 40, 2) REPERE(78, 706, {rot = {"EOP_TURR", 1}}, function() RECT("cyan", -2, -40, 4, 40) end) RECT("vert", 75, 700, 6, 12) -- direction vue de dessus
		RECT("cyan", 936, 200, 3, 440) for s = -90, 20, 30 do RECT("cyan", 924, 280 - s * 4, 12, 2) end
		SI("TUR_SITE", -90.5, 20.5, function() REPERE(936, 280, {dy = {"TUR_SITE", -4}}, function() POLY("cyan", {{-4, 0}, {-20, -9}, {-20, 9}}) end) end)
	end)
	BOITE("pan", "trait", x, 56, l, 707, 2)
	local g, d, m, y, pas = x + 14, x + l - 14, x + 178, 116, 21.5
	ETAT(g, y, 24, "g", "TUR_MODE", {{"STOWED", "gris", 0.5, 1.5}, {"MANUAL", "cyan", 1.5, 2.5}, {"TRACKING", "vert", 2.5, 3.5}, {"GROUND POINT", "vert", 3.5, 4.5}})
	SI("TUR_PISTE", 0.5, 1e6, function() VAL("vert", d, y, 24, "d", "TRK %.0f", "TUR_PISTE") end)
	local function paire(k, t1, f1, p1, t2, f2, p2) local q = y + pas * k TEXTE("gris", g, q, 21, "g", t1) VAL("vert", m, q, 24, "d", f1, p1) TEXTE("gris", m + 18, q, 21, "g", t2) VAL("vert", d, q, 24, "d", f2, p2) end
	paire(1, "FOV", "%.1f", "TUR_CHAMP", "NM", "%.1f", "TUR_DIST") paire(2, "AZ", "%+.1f", "TUR_AZ", "EL", "%+.1f", "TUR_SITE")
	local q = y + 3 * pas
	TEXTE("gris", g, q, 21, "g", "LASER") VAL("vert", d, q, 24, "d", "CODE %.0f", "ORD_LAS_CODE")
	ETAT(g + 82, q, 24, "g", "LAS_ETAT", {{"SAFE", "gris", -0.5, 0.5}, {"ARMED", "ambre", 0.5, 2.5}, {"LASING", "rouge", 2.5, 3.5}, {"NO SPOT", "ambre", 3.5, 4.5}})
	VAL("vert", g, y + 4 * pas, 22, "g", "%s", "EOP_TURLAT") VAL("vert", d, y + 4 * pas, 22, "d", "%s", "EOP_TURLON")
	pistes_etroites(x, l, 18)
end
local function liaison()
	ETAT(24, 150, 26, "g", "L16_ETAT", {{"L16 OFF", "ambre", -0.5, 0.5}, {"NET ENTRY", "ambre", 0.5, 1.5}, {"IN NET", "vert", 1.5, 2.5}})
	SI("L16_ETAT", 1.5, 2.5, function() VAL("vert", 24, 180, 24, "g", "%.0f UNITS", "L16_NB") end)
end

-- éventail vu de dessus, avion en bas : RBM (carte large), GMT (ce qui roule), HRM (haute résolution)
local function eventail_du_sol()
	local s, r, X0, Y0 = OP.sol, RADAR_IMAGE.rayon, OP.eventail_x, OP.sol_y
	local g, d, bas, haut = X0 - OP.sol_l + 12, X0 + OP.sol_l - 12, Y0 + s - 20, Y0 - s + 19
	local function tourne(dessin) REPERE(X0, Y0, {dx = {"EOP_SOLDEC", 1}, rot = {"EOP_SOLTOUR", 1}}, dessin) end -- dessiné avion en bas, puis tourné selon le sens de l'écran
	local y0, demi = RADAR_IMAGE.pied, RADAR_IMAGE.demi[1]
	local function arc(coul, q, e, l) local a = math.min(demi, math.deg(math.asin(math.min(1, l / q)))) ARC(coul, 0, y0, q, -a, a, e) end
	local function traits(l) tourne(function() -- l : demi-place de part et d'autre de l'axe
		for k = 1, 4 do arc("trait", r * k / 4, k % 2 == 0 and 2.5 or 1.5, l) end
		for _, a in ipairs({-demi, demi}) do local x, y = POL(0, y0, math.min(r, l / math.sin(math.rad(demi))), a) TRAIT("trait", 0, y0, x, y, 2) end
		RECT("trait", -1, y0 - r, 2, r - 24)
		for k, p in ipairs(RADAR_IMAGE.portees) do if p > RADAR_IMAGE.portee_mobile then est("ORD_SOL_P", k, function() est("ORD_SOL_MODE", 2, function() arc("cyan", r * RADAR_IMAGE.portee_mobile / p, 2, l) end) end) end end -- au-delà, rien n'est vu rouler
		-- l'écho qui revient : du plus près au plus loin
		est("SOL_MARCHE", 1, function() est("ORD_SOL_W", 1, function() for k = 2, RADAR_IMAGE.arcs do est("EOP_SOLK", k, function() arc("vert", r * k / RADAR_IMAGE.arcs, 2.5, l) end) end end) end)
	end) end
	SI("EOP_SOLDEC", -1, 1, function() traits(OP.sol_l) end)
	for _, q in ipairs({-OP.glisse, OP.glisse}) do SI("EOP_SOLDEC", q - 1, q + 1, function() traits(s) end) end
	VAL("cyan", d, bas, 28, "d", "%.4g NM", "EOP_SOLPNM") VAL("gris", d, bas - 64, 22, "d", "RES %.0f M", "EOP_SOLRES")
	REPERE(X0, Y0, {dx = {"EOP_SOLDX", 1}, dy = {"EOP_SOLDY", 1}}, function() VAL("cyan", 0, 0, 20, "m", "%.4g", "EOP_SOLDEMI") end)
	est("ORD_SOL_FRZ", 1, function() BOITE("fond", "ambre", X0 - 50, Y0 - s, 100, 36, 3) TEXTE("ambre", X0, haut, 28, "m", "FRZ") end)
	-- véhicules qui roulent
	for k = 1, RADAR_IMAGE.mobiles do est("EOP_G"..k, 1, function() REPERE(X0, Y0, {dx = {"EOP_G"..k.."X", 1}, dy = {"EOP_G"..k.."Y", 1}}, function() RECT("noir", -9, -3.5, 18, 7) RECT("noir", -3.5, -9, 7, 18) RECT("jaune", -8, -1.5, 16, 3) RECT("jaune", -1.5, -8, 3, 16) end) end) end
	est("SOL_MARCHE", 0, function() BOITE("fond", "ambre", X0 - 150, Y0 - 60, 300, 50, 2) TEXTE("ambre", X0, Y0 - 34, 34, "m", "SURF RADAR OFF") end)
	for k, a in ipairs(RADAR_IMAGE.axes) do est("ORD_SOL_AXE", k, function()
		tourne(function() REPERE(0, y0, {angle = a}, function() avion(0, 0) sens(0, 0, 60) end) end)
		TEXTE(k == 1 and "cyan" or "ambre", g, bas - 32, 26, "g", RADAR_IMAGE.noms_axes[k])
	end) end
	VAL("vert", g, bas - 64, 24, "g", "HDG %03.0f", "NAV_CAP_TXT")
	for k, n in ipairs(RADAR_IMAGE.modes) do est("ORD_SOL_MODE", k, function() TEXTE("cyan", g, bas, 28, "g", n) end) end
	for k, n in ipairs(RADAR_IMAGE.noms_demi) do est("ORD_SOL_W", k, function() TEXTE("cyan", d, bas - 32, 24, "d", n) end) end
	est(E.."CUR", 1, function() VAL("mag", g, haut, 24, "g", "%s", E.."CURT") end)
	est(E.."W", 1, function() carre("cyan", E.."W", X0, Y0, 2, true) end)
	zones_sol(X0, Y0)
	for k, c in ipairs({"mag", "ambre"}) do est(E.."Z", k, function() carre(c, E.."Z", X0, Y0, 3, true) VAL(c, d, haut, 24, "d", "%s", E.."ZT") end) end -- ce que prendra V
end
-- image carrée d'une zone, en haute résolution ; à sa droite, un volet étroit
local function image_fine()
	local s, X0, Y0 = OP.sol, OP.carre_x, OP.sol_y
	local x0, l, haut, bas = X0 + s + 7, 181, Y0 - s, Y0 + s
	local m, g, d = x0 + l / 2, x0 + 12, x0 + l - 12
	BOITE("fond", "trait", x0, haut, l, 96, 2) VAL("cyan", m, haut + 19, 24, "m", "HRM %.3g NM", "EOP_SOLL") VAL("cyan", m, haut + 48, 22, "m", "RES %.1f M", "EOP_SOLRES")
	SI("EOP_SOLFAIT", 0.5, 1e9, function() -- âge de l'image ; gelée, en cours de reprise, ou à jour
		est("ORD_SOL_FRZ", 1, function() VAL("ambre", m, haut + 77, 24, "m", "FRZ   %.0f S", "EOP_SOLAGE") end)
		est("ORD_SOL_FRZ", 0, function() est("EOP_SOLMAJ", 1, function() VAL("vert", m, haut + 77, 22, "m", "UPDATING %.0f S", "EOP_SOLAGE") end) est("EOP_SOLMAJ", 0, function() VAL("vert", m, haut + 77, 22, "m", "AGE %.0f S", "EOP_SOLAGE") end) end)
	end)
	SI("EOP_SOLT", 0.5, 99, function() est("EOP_SOLFAIT", 0, function() TEXTE("ambre", X0, haut + 28, 34, "m", "MAPPING") end) end)
	for k, c in ipairs({"mag", "ambre"}) do est(E.."Z", k, function() carre(c, E.."Z", X0, Y0, 2, true) BOITE("fond", "trait", x0, haut + 146, l, 36, 2) VAL(c, m, haut + 165, 23, "m", "%s", E.."ZT") end) end -- ce que prendra E
	-- petit plan : l'avion au centre, son avant en haut, la zone et les angles morts
	local x, y = m, bas - 84
	BOITE("fond", "trait", x0, bas - 272, l, 272, 2)
	TEXTE("gris", g, bas - 250, 21, "g", "BRG") VAL("cyan", d, bas - 250, 25, "d", "%03.0f", "EOP_SOLB")
	TEXTE("gris", g, bas - 220, 21, "g", "NM") VAL("cyan", d, bas - 220, 25, "d", "%.1f", "EOP_SOLD")
	VAL("cyan", d, bas - 190, 25, "d", "%s", "EOP_SOLC")
	CERCLE("trait", x, y, OP.plan + 6, 2)
	for _, a in ipairs({-1, 1}) do for _, b in ipairs({0, 180}) do local x1, y1 = POL(x, y, 14, b + a * RADAR_IMAGE.aveugle) local x2, y2 = POL(x, y, OP.plan + 5, b + a * RADAR_IMAGE.aveugle) TRAIT("gris", x1, y1, x2, y2, 1.5) end end
	carre("cyan", "EOP_SOLV", x, y, 3)
	POLY("vert", {{x, y - 11}, {x + 8, y + 9}, {x - 8, y + 9}})
	-- notre place, au bord de l'image du côté de l'avion, dans le sens où il vole
	REPERE(X0, Y0, {dx = {"EOP_SOLX", 1}, dy = {"EOP_SOLY", 1}, rot = {"EOP_SOLN", 1}}, function()
		for _, q in ipairs({{"noir", 3}, {"vert", 0}}) do local c, m = q[1], q[2] RECT(c, -2.5 - m, -20 - m, 5 + 2 * m, 38 + 2 * m) RECT(c, -20 - m, -3 - m, 40 + 2 * m, 6 + 2 * m) RECT(c, -9 - m, 12 - m, 18 + 2 * m, 5 + 2 * m) end
		sens(0, 0, 50)
	end)
	VAL("vert", m, haut + 205, 24, "m", "HDG %03.0f", "NAV_CAP_TXT")
	est(E.."CUR", 1, function() BOITE("fond", "trait", x0, haut + 103, l, 36, 2) VAL("mag", m, haut + 122, 23, "m", "%s", E.."CURT") end)
end

-- à qui est la caméra
local function a_qui(x, y, t, cote) for k, c in ipairs({"gris", "vert", "ambre"}) do est(E.."CAMS", k, function() VAL(c, x, y, t, cote, "%s", E.."CAMT") end) end end
-- image de la caméra dans un cadre de largeur l, coin haut gauche x, y ; en main : grande, cadre ambre
local function cadre_camera(x, y0, l, main)
	local dl = l / 2 - 2
	local m, y = x + l / 2, y0 + 38 + dl * 0.75
	BLOC(x, y0, l, 40 + 1.5 * dl, "")
	if main then est(E.."CAMS", 2, function() TEXTE("blanc", x + 14, y0 + 21, 24, "g", "CAMERA BY HAND") end) est(E.."CAMS", 3, function() VAL("ambre", x + 14, y0 + 21, 24, "g", "%s", E.."CAMT") end) else a_qui(x + 14, y0 + 21, 24, "g") end
	RECT("noir", m - dl, y - dl * 0.75, 2 * dl, 1.5 * dl)
	est("CDE_OPTRONIQUE_MISSION", 0, function() TEXTE("ambre", m, y, 34, "m", "TURRET OFF") end)
	SI("MB_IMAGE", 0.5, 1.5, function() vue(m, y, dl, "MB_CAM_IMAGE") croix(m, y, main and 80 or 62, 2) end)
	est("CDE_OPTRONIQUE_MISSION", 1, function()
		ETAT(x + l - 14, y0 + 21, 22, "d", "TUR_MODE", {{"STOWED", "gris", 0.5, 1.5}, {"MANUAL", "cyan", 1.5, 2.5}, {"GROUND POINT", "vert", 3.5, 4.5}})
		est("TUR_MODE", 3, function()
			VAL("vert", x + l - 14, y0 + 21, 24, "d", "TRK %.0f", "TUR_PISTE")
			for _, a in ipairs({-1, 1}) do for _, b in ipairs({-1, 1}) do LIGNES("vert", {{m + 32 * a, y + 18 * b}, {m + 32 * a, y + 32 * b}, {m + 18 * a, y + 32 * b}}, 3) end end
		end)
		local bas, h = y + dl * 0.75 - 14, y0 + 53
		RECT("noir", m - dl, bas - 15, 2 * dl, 29) VAL("vert", x + 12, bas, 22, "g", "%.1f NM", "TUR_DIST") VAL("vert", x + l - 12, bas, 22, "d", "FOV %.1f", "TUR_CHAMP")
		laser_vu(m, bas - 34, 22)
		if main then est("TUR_MODE", 3, function() SI(E.."D", 0.5, 4.5, function() VAL("blanc", m, bas, 22, "m", "%s", E.."DNOM") end) end) end
		for _, q in ipairs({{0.5, 99.5}, {-2.5, -1.5}}) do SI("TUR_IDENT", q[1], q[2], function() RECT("noir", m - dl, h - 15, 2 * dl, 30) end) end
		SI("TUR_IDENT", 0.5, 99.5, function() VAL("vert", m, h, 22, "m", "IDENTIFYING %.0f", "TUR_IDENT") end)
		ETAT(m, h, 22, "m", "TUR_IDENT", {{"TOO FAR TO IDENTIFY", "ambre", -2.5, -1.5}})
	end)
	if main then CADRE("ambre", x, y0, l, 40 + 1.5 * dl, 4) end
end
-- à côté du radar : la caméra de la boule, qui va voir ce que l'on désigne (P), la piste choisie, la liste, l'audio en une ligne
local function a_cote()
	local x, l = OP.colonne.x, OP.colonne.l
	est(E.."CAM", 0, function() BLOC(x, 62, l, 292, "EO CAMERA") TEXTE("gris", x + l / 2, 206, 24, "m", "TOUCH TO SHOW IT") TEXTE("gris", x + l / 2, 238, 22, "m", "IT FOLLOWS THE CURSOR") end)
	est(E.."CAM", 1, function() cadre_camera(x, 62, l) end)
	BOITE("pan", "trait", x, 358, l, 481, 2) pistes_etroites(x, l, 22)
	est(E.."DIT", 1, function() BOITE("fond", "ambre", 216, 800, 580, 34, 2) VAL("ambre", 506, 818, 24, "m", "%s", O.."MSG") end)
end

-- écran du radar du sol (Systems/radar_sol.lua) : une ligne de texte par ligne de points, avec une police faite de nuances
local function image_du_sol()
	local s, h = OP.sol, OP.sol_y
	fontdescription = fontdescription or {}
	fontdescription["font_radar_sol"] = RADAR_IMAGE.police()
	local police = MakeFont(fontdescription["font_radar_sol"], {55, 255, 75, 255})
	local function lignes(x, points, nom) local pas = 2 * s / points for j = 1, points do
		local e = CreateElement "ceStringPoly"
		e.material = police
		e.stringdefs = {4 * pas * K, 4 * pas * K, 0, 0} -- une case de la police = 4 points de côté, le dessin en occupe 2 x 1
		e.alignment = "LeftCenter"
		e.formats = {"%s"}
		poser(e, {net = true, x = x, y = h + s - (j - 0.5) * pas, p = {nom..j}, c = {{"text_using_parameter", 0, 0}}})
	end end
	local function nord(x, y) REPERE(x, y, {rot = {"EOP_SOLR", -1}}, function() LIGNES("cyan", {{0, 26}, {0, -26}}, 3) LIGNES("cyan", {{-8, -14}, {0, -28}, {8, -14}}, 3) TEXTE("cyan", 0, -42, 22, "m", "N") end) end
	SI("EOP_SOLVUE", 0.5, 3.5, function()
		local x, l = OP.eventail_x - OP.sol_l, 2 * OP.sol_l
		RECT("noir", x, h - s, l, 2 * s)
		lignes(x, RADAR_IMAGE.lignes, "EOP_SOL")
		CADRE("trait", x - 2, h - s - 2, l + 4, 2 * s + 4, 2)
		eventail_du_sol() nord(x + 44, h + s - 130)
	end)
	est("EOP_SOLVUE", 4, function()
		local x = OP.carre_x - s
		RECT("noir", x, h - s, 2 * s, 2 * s)
		est("EOP_SOIV", 1, function() lignes(x, RADAR_IMAGE.points, "EOP_SOI") end)
		CADRE("trait", x - 2, h - s - 2, 2 * s + 4, 2 * s + 4, 2)
		image_fine() nord(x + 44, h + s - 60)
	end)
	a_cote()
end

local X, L = 822, 516 -- colonne de droite
-- contre-mesures (Systems/contre_mesures.lua) : page SELF PROTECTION des pilotes, page ESM des postes, à la place de la piste choisie
local function contre_mesures()
	BLOC(X, 64, L, 254, "COUNTERMEASURES")
	local a, b, m = X + 14, X + L - 14, X + 272
	ETAT(b, 85, 25, "d", "CM_ETAT", {{"NO POWER", "ambre", -0.5, 0.5}, {"GROUND SAFE", "gris", 0.5, 1.5}, {"READY", "vert", 1.5, 2.5}, {"RELEASING", "blanc", 2.5, 3.5}, {"CONFIRM ?", "ambre", 3.5, 4.5}, {"EMPTY", "rouge", 4.5, 5.5}, {"MODE OFF", "gris", 5.5, 6.5}})
	TEXTE("gris", a, 126, 23, "g", "MODE") ETAT(a + 226, 126, 32, "d", "CM_MODE", {{"OFF", "gris", -0.5, 0.5}, {"MAN", "blanc", 0.5, 1.5}, {"SEMI", "cyan", 1.5, 2.5}, {"AUTO", "vert", 2.5, 3.5}})
	ligne(m, 126, 230, "PROG", "%s", "CM_PROG_NOM")
	for k, q in ipairs({{"FLARES", "CM_LEURRES"}, {"CHAFF", "CM_PAILLETTES"}}) do local x = k == 1 and a or m
		TEXTE("gris", x, 166, 23, "g", q[1]) VALC({{"rouge", -1, 0.5}, {"ambre", 0.5, CONTRE_MESURES.bas + 0.5}, {"vert", CONTRE_MESURES.bas + 0.5, 1e6}}, x + (k == 1 and 226 or 230), 166, 32, "d", "%.0f", q[2])
	end
	TEXTE("gris", a, 206, 23, "g", "JAMMER") ETAT(a + 226, 206, 27, "d", "CM_BROUILLEUR", {{"OFF", "gris", -0.5, 0.5}, {"ON", "vert", 0.5, 1.5}})
	TEXTE("gris", m, 206, 23, "g", "MSL WARNER") ETAT(m + 230, 206, 25, "d", "MAW_ETAT", {{"N/A", "ambre", -1.5, -0.5}, {"OFF", "gris", -0.5, 0.5}, {"ON", "vert", 0.5, 1.5}, {"MSL", "rouge", 1.5, 2.5}})
	-- alerte, puis ce qu'il faut lancer : vert, le programme choisi convient ; ambre, il faut en changer
	SI("CM_ALERTE", -0.5, 0.5, function()
		est("CM_VERROU", 0, function() TEXTE("gris", X + L / 2, 268, 26, "m", "NO LAUNCH DETECTED") end)
		est("CM_VERROU", 1, function() CADRE("ambre", X + 8, 228, L - 16, 40, 4) VAL("ambre", X + L / 2, 249, 28, "m", "%s", "CM_VERROU_T") end)
	end)
	SI("CM_ALERTE", 0.5, 2.5, function() BOITE("rgf", "rouge", X + 8, 228, L - 16, 40, 4) VAL("blanc", X + L / 2, 249, 29, "m", "%s", "CM_ALERTE_T") end)
	SI("CM_CONSEIL", 0.5, 3.5, function()
		est("CM_CONSEIL_OK", 1, function() VAL("vert", a, 293, 32, "g", "USE %s", "CM_CONSEIL_T") end)
		est("CM_CONSEIL_OK", 0, function() VAL("ambre", a, 293, 32, "g", "SET %s", "CM_CONSEIL_T") end)
		est("CM_CONSEIL_OK", -1, function() VAL("rouge", a, 293, 32, "g", "NO %s LEFT", "CM_CONSEIL_T") end)
		SI("CM_CONSEIL", 0.5, 2.5, function() VAL("gris", b, 294, 23, "d", "%s", "CM_CONSEIL_R") end) -- les deux : la phrase prend toute la ligne
	end)
end
local function piste_avant()
	BLOC(X, 64, L, 254, "SELECTED TRACK")
	est(E.."D", 0, function() TEXTE("gris", X + L / 2, 200, 30, "m", "NO TRACK SELECTED") end)
	SI(E.."D", 0.5, 4.5, function()
		for k, c in ipairs(COULEURS) do est(E.."D", k, function() VAL(c, X + 14, 121, 32, "g", "TRK %.0f", E.."DNUM") TEXTE(c, X + L - 14, 121, 28, "d", NOMS[k]) end) end
		VAL("blanc", X + 184, 121, 24, "g", "%s", E.."DNOM")
		local a, b = X + 14, X + 272
		ligne(a, 153, 226, "BEARING", "%03.0f", E.."DBRG") ligne(b, 153, 230, "RANGE", "%.1f NM", E.."DDIST")
		ligne(a, 182, 226, "COURSE", "%03.0f", E.."DRTE") ligne(b, 182, 230, "SPEED", "%.0f KT", E.."DVIT")
		ligne(a, 211, 226, "LEVEL", "%s", E.."DALT") TEXTE("gris", b, 211, 23, "g", "AGE") VALC({{"vert", -1, 15}, {"ambre", 15, 1e6}}, b + 230, 211, 27, "d", "%.0f S", E.."DAGE")
		ligne(a, 240, L - 28, "SOURCE", "%s", E.."DSRC")
		TEXTE("gris", a, 271, 23, "g", "IFF") VAL("blanc", X + L - 14, 271, 24, "d", "%s", E.."DIFF")
		ETAT(a, 300, 25, "g", E.."DM4", MODE4)
		ETAT(X + L - 14, 300, 21, "d", E.."DVIA", VIA)
	end)
end
local function piste() -- postes arrière ; en bas, les boutons IFF, FRIEND, HOSTILE…
	BOITE("pan", "trait", X, 58, L, 259, 2) RECT("pan2", X + 2, 60, L - 4, 46)
	est(E.."D", 0, function() TEXTE("blanc", X + 14, 83, 25, "g", "SELECTED TRACK") TEXTE("gris", X + L / 2, 170, 29, "m", "NO TRACK SELECTED") TEXTE("gris", X + L / 2, 212, 23, "m", "TOUCH ONE ON THE MAP OR IN THE LIST") end)
	SI(E.."D", 0.5, 4.5, function()
		local a, b, d = X + 14, X + 272, X + L - 14
		for k, c in ipairs(COULEURS) do est(E.."D", k, function() VAL(c, a, 83, 33, "g", "TRK %.0f", E.."DNUM") TEXTE(c, d, 94, 23, "d", NOMS[k]) end) end
		VAL("blanc", d, 71, 25, "d", "%s", E.."DNOM")
		ligne(a, 121, 226, "BEARING", "%03.0f", E.."DBRG") ligne(b, 121, 230, "RANGE", "%.1f NM", E.."DDIST")
		ligne(a, 146, 226, "COURSE", "%03.0f", E.."DRTE") ligne(b, 146, 230, "SPEED", "%.0f KT", E.."DVIT")
		ligne(a, 171, 226, "LEVEL", "%s", E.."DALT") TEXTE("gris", b, 171, 23, "g", "AGE") VALC({{"vert", -1, 15}, {"ambre", 15, 1e6}}, b + 230, 171, 27, "d", "%.0f S", E.."DAGE")
		TEXTE("gris", a, 196, 23, "g", "SOURCE") VAL("blanc", a + 104, 196, 24, "g", "%s", E.."DSRC") est(E.."BUS", 1, function() VAL("cyan", d, 196, 24, "d", "%s", E.."BUST") end)
		TEXTE("gris", a, 221, 23, "g", "IFF") VAL("blanc", d, 221, 24, "d", "%s", E.."DIFF")
		ETAT(a, 246, 23, "g", E.."DM4", MODE4) ETAT(d, 246, 21, "d", E.."DVIA", VIA)
	end)
end
-- page ESM des postes : le même bloc, avec les boutons à la place des lignes MODE, PROG et JAMMER
local function contre_mesures_poste()
	BOITE("pan", "trait", X, 58, L, 259, 2) RECT("pan2", X + 2, 60, L - 4, 40) TEXTE("blanc", X + 14, 81, 24, "g", "COUNTERMEASURES")
	local a, b, m = X + 14, X + L - 14, X + 272
	ETAT(b, 81, 25, "d", "CM_ETAT", {{"NO POWER", "ambre", -0.5, 0.5}, {"GROUND SAFE", "gris", 0.5, 1.5}, {"READY", "vert", 1.5, 2.5}, {"RELEASING", "blanc", 2.5, 3.5}, {"CONFIRM ?", "ambre", 3.5, 4.5}, {"EMPTY", "rouge", 4.5, 5.5}, {"MODE OFF", "gris", 5.5, 6.5}})
	for k, q in ipairs({{"FLARES", "CM_LEURRES"}, {"CHAFF", "CM_PAILLETTES"}}) do local x = k == 1 and a or m
		TEXTE("gris", x, 122, 23, "g", q[1]) VALC({{"rouge", -1, 0.5}, {"ambre", 0.5, CONTRE_MESURES.bas + 0.5}, {"vert", CONTRE_MESURES.bas + 0.5, 1e6}}, x + (k == 1 and 226 or 230), 122, 32, "d", "%.0f", q[2])
	end
	TEXTE("gris", a, 154, 23, "g", "MISSILE WARNER") ETAT(b, 154, 25, "d", "MAW_ETAT", {{"NOT FITTED", "ambre", -1.5, -0.5}, {"OFF", "gris", -0.5, 0.5}, {"ON", "vert", 0.5, 1.5}, {"MISSILE", "rouge", 1.5, 2.5}})
	SI("CM_ALERTE", -0.5, 0.5, function()
		est("CM_VERROU", 0, function() TEXTE("gris", X + L / 2, 194, 26, "m", "NO LAUNCH DETECTED") end)
		est("CM_VERROU", 1, function() CADRE("ambre", X + 8, 174, L - 16, 40, 4) VAL("ambre", X + L / 2, 195, 28, "m", "%s", "CM_VERROU_T") end)
	end)
	SI("CM_ALERTE", 0.5, 2.5, function() BOITE("rgf", "rouge", X + 8, 174, L - 16, 40, 4) VAL("blanc", X + L / 2, 195, 29, "m", "%s", "CM_ALERTE_T") end)
	SI("CM_CONSEIL", 0.5, 3.5, function()
		for _, q in ipairs({{1, "vert", "USE %s"}, {0, "ambre", "SET %s"}, {-1, "rouge", "NO %s LEFT"}}) do est("CM_CONSEIL_OK", q[1], function() VAL(q[2], a, 239, 30, "g", q[3], "CM_CONSEIL_T") end) end
		SI("CM_CONSEIL", 0.5, 2.5, function() VAL("gris", b, 240, 23, "d", "%s", "CM_CONSEIL_R") end)
	end)
end
local Y, H = 326, 440
local LISTES = {{0.5, 1.5, "AIR TRACKS"}, {1.5, 2.5, "SURFACE"}, {2.5, 3.5, "EMITTERS"}, {3.5, 4.5, "ALL TRACKS"}, {4.5, 5.5, "LINK 16"}, {5.5, 6.5, "ALL TRACKS"}}
local function liste_avant()
	BLOC(X, Y, L, H) RECT("pan2", X + 2, Y + 2, L - 4, 36)
	for _, q in ipairs(LISTES) do SI(PAGE_OP, q[1], q[2], function() TEXTE("blanc", X + 14, Y + 21, 24, "g", q[3]) end) end
	est(E.."NB", 0, function() TEXTE("gris", X + L / 2, Y + 200, 28, "m", "NOTHING RECEIVED") end)
	for r = 1, OP.lignes_avant do
		local y, p = Y + 22 + r * 39, E.."L"..r
		est(E.."RANG", r, function() RECT("choix", X + 4, y - 18, L - 8, 36) end)
		for k, c in ipairs(COULEURS) do est(p, k, function() RECT(c, X + 12, y - 11, 12, 22) end) end
		SI(p, 0.5, 4.5, function() VAL("blanc", X + 88, y, 25, "d", "%.0f", p.."N") VAL("blanc", X + 104, y, 25, "g", "%s", p.."NOM") VAL("blanc", X + 376, y, 25, "d", "%s", p.."POS") VAL("gris", X + L - 14, y, 25, "d", "%s", p.."FIN") end)
	end
end
local HAUT = 12 * ZONE + 4 -- haut du volet de droite ; onglets sur les rangées 12 et 13, contenu de 14 à 28
local function volet() BOITE("pan", "trait", X, HAUT, L, 29 * ZONE - HAUT + 2, 2) end
local function bloc_braa() -- à la place du bas de la liste
	local y, a, b = 22 * ZONE, X + 14, X + L - 14
	BOITE("pan", "cyan", X, y + 2, L, 7 * ZONE, 2) RECT("pan2", X + 2, y + 4, L - 4, 30)
	TEXTE("cyan", a, y + 20, 24, "g", "BRAA") VAL("blanc", b, y + 20, 23, "d", "%s", E.."BRT")
	VAL("blanc", a, y + 58, 40, "g", "%s", E.."BRV") VAL("blanc", b, y + 58, 30, "d", "%s", E.."BRA")
	est(E.."BRB", 1, function() VAL("cyan", a, y + 92, 23, "g", "FROM  %s", E.."BRB1") VAL("cyan", b, y + 92, 23, "d", "TO  %s", E.."BRB2") end)
	est(E.."BRB", 0, function() TEXTE("gris", a, y + 92, 22, "g", "NO BULLSEYE - SET ONE IN ACTIONS") end)
	est(E.."ITE", 1, function()
		VAL("vert", a, y + 121, 26, "g", "INTERCEPT  HDG %03.0f", E.."ITC") VAL("vert", b, y + 121, 26, "d", "%s", E.."ITM")
		VAL("gris", a, y + 150, 22, "g", "AT %.0f KT", E.."ITV") VAL("vert", X + 350, y + 150, 23, "d", "%.0f NM TO GO", E.."ITD")
	end)
	est(E.."ITE", 2, function() VAL("ambre", a, y + 125, 24, "g", "NO INTERCEPT AT %.0f KT", E.."ITV") end)
end
local function liste()
	volet()
	est(E.."NB", 0, function() TEXTE("gris", X + L / 2, 20 * ZONE, 28, "m", "NOTHING RECEIVED") end)
	for r = 1, OP.lignes do
		local y, p = (13 + 2 * r) * ZONE, E.."L"..r
		if r > 1 then RECT("trait", X + 10, y - ZONE, L - 20, 1) end
		est(E.."RANG", r, function() BOITE("choix", "cyan", X + 4, y - ZONE + 3, L - 8, 2 * ZONE - 6, 2) end)
		for k, c in ipairs(COULEURS) do est(p, k, function() RECT(c, X + 12, y - 17, 12, 34) end) end
		SI(p, 0.5, 4.5, function() VAL("blanc", X + 96, y + 1, 29, "d", "%.0f", p.."N") VAL("blanc", X + 112, y + 1, 29, "g", "%s", p.."NOM") VAL("blanc", X + 384, y + 1, 28, "d", "%s", p.."POS") VAL("gris", X + L - 14, y + 1, 25, "d", "%s", p.."FIN") end)
	end
	est(E.."BR", 0, function()
		for _, q in ipairs(LISTES) do SI(PAGE_OP, q[1], q[2], function() TEXTE("gris", X + 14, 26.5 * ZONE, 22, "g", q[3]) end) end
		VAL("gris", X + L - 14, 26.5 * ZONE, 22, "d", "%s", E.."LISTE")
	end)
	est(E.."BR", 1, bloc_braa)
end
local function comms() volet() VAL("vert", X + L - 14, 26.5 * ZONE, 22, "d", "%s", E.."AVEC") VAL("gris", X + 14, 26.5 * ZONE, 22, "g", "HEARD AT %.0f", E.."NIVEAU") end
local function station() volet() TEXTE("vert", X + 14, 26.5 * ZONE, 21, "g", "GREEN: SOUND") TEXTE("jaune", X + 200, 26.5 * ZONE, 21, "g", "YELLOW: LIGHTS") end
local function actions()
	volet()
	for _, q in ipairs(OP.categories) do if q[1] == "DEFENCE" and tonumber(N) ~= OP.poste_cm then SI(O.."ACTION", q.debut - 0.5, q.fin + 0.5, function() TEXTE("ambre", X + L / 2, 26 * ZONE, 24, "m", "STATION "..OP.poste_cm.." HAS THE COUNTERMEASURES") end) end end
end
local function nommer_piste() -- clavier NAME (Systems/ecran_clic.lua)
	volet() VAL("cyan", X + 14, 14.5 * ZONE + 1, 26, "g", "%s", O.."MSG") VAL("blanc", X + L - 14, 14.5 * ZONE + 1, 23, "d", "TRK %.0f", E.."DNUM")
end
local function bandeau()
	BOITE("pan", "trait", 24, 764, 1314, 122, 2)
	VAL("cyan", 38, 29.5 * ZONE + 1, 22, "g", "%s", E.."AIDE") est(E.."DIT", 1, function() VAL("ambre", 1324, 29.5 * ZONE + 1, 25, "d", "%s", O.."MSG") end)
	SI(E.."PARLE", 0.5, 5.5, function() VAL("ambre", 27 * CASE - 12, 31 * ZONE + 1, 24, "m", "STATION %.0f TALKS", E.."PARLE") end)
	est(E.."PARLE", 6, function() TEXTE("ambre", 27 * CASE - 12, 31 * ZONE + 1, 24, "m", "PILOT TALKS") end) est(E.."PARLE", 7, function() TEXTE("ambre", 27 * CASE - 12, 31 * ZONE + 1, 24, "m", "COPILOT TALKS") end)
	est(E.."PARLE", 0, function() TEXTE("gris", 27 * CASE - 12, 31 * ZONE + 1, 21, "m", "TOUCH TO LISTEN") end)
end

if AVANT then PAGE(function() SI(PAGE_OP, 0.5, 6.5, function()
	RECT("fond", 0, 0, LARGEUR, 1020) RECT("pan2", 0, 0, LARGEUR, 54) RECT("trait", 0, 54, LARGEUR, 3)
	TEXTE("gris", 24, 28, 30, "g", "MISSION") VAL("blanc", 1336, 28, 34, "d", "%s", "NAV_HEURE")
	for n, t in pairs(OP.titres) do est("PAGE_BAS", n, function() TEXTE("blanc", 190, 28, 34, "g", t) end) end
	est(PAGE_OP, 3, ecoute) est(PAGE_OP, 4, tourelle_avant) est(PAGE_OP, 5, liaison)
	est(E.."ROSE", 1, rose) est(E.."CARTE", 1, carte)
	marques() symboles() liste_avant()
	SI("PAGE_BAS", 0, 25.5, piste_avant) est("PAGE_BAS", 26, contre_mesures)
	BLOC(24, 782, 1314, 210, "SENSORS")
	for k, q in ipairs({{"MAIN RADAR", "CDE_RADAR_MISSION"}, {"ESM RECEIVER", "CDE_AUTOPROTECTION"}, {"EO TURRET", "CDE_OPTRONIQUE_MISSION"}}) do
		local x = 60 + (k - 1) * 430
		TEXTE("gris", x, 866, 27, "g", q[1]) ETAT(x + 360, 866, 32, "d", q[2], {{"ON", "vert", 0.5, 1e9}, {"OFF", "ambre", -1e9, 0.5}})
	end
	TEXTE("gris", 60, 942, 27, "g", "TRACKS ARE MANAGED AT THE REAR STATIONS")
end) end) return end
PAGE(function()
	RECT("pan2", 0, 0, LARGEUR, 54) RECT("trait", 0, 54, LARGEUR, 3)
	TEXTE("cyan", 8, 29, 27, "g", "STN "..N) TEXTE("gris", 3.5 * CASE, 29, 20, "m", "BRT") VAL("blanc", 1336, 29, 32, "d", "%s", "NAV_HEURE")
	SI("CHRONO_OP"..N, 0.5, 1e9, function() VAL("cyan", 1220, 29, 26, "d", "CHR %.0f S", "CHRONO_OP"..N) end)
	est("APPEL_OP"..N, 1, function() TEXTE("ambre", 1010, 29, 28, "g", "CALL") end) est("APPEL_POSTE", 1, function() TEXTE("ambre", 826, 29, 26, "g", "COCKPIT CALL") end)
	est(PAGE_OP, 0, function() TEXTE("gris", 680, 470, 40, "m", "DISPLAY OFF") end)
	est(PAGE_OP, 3, ecoute) est(PAGE_OP, 4, tourelle) est(PAGE_OP, 5, liaison) est(E.."IMAGE", 1, image_du_sol)
	SI(PAGE_OP, 0.5, 5.5, function()
		est(E.."CARTE", 1, fond_carte) est(E.."ROSE", 1, rose) est(E.."CARTE", 1, carte)
		est(E.."CARTE", 1, function() dessins() braa() end) est(PAGE_OP, 4, route_camera) marques() symboles() noms_pistes() est(E.."IMAGE", 0, bandeau)
		est(E.."IMAGE", 1, function() BOITE("pan", "trait", 24, 842, 1314, 44, 2) end)
		est(E.."CAM", 2, function() cadre_camera(OP.colonne.x + OP.colonne.l - OP.en_main, 62, OP.en_main, true) end) -- par-dessus le radar
		est(E.."DROITE", 1, piste) est(E.."DROITE", 2, contre_mesures_poste) est(E.."LARGE", 0, function() SI(MENU, 1.5, 3.5, liste) end)
		local function menu(g) for _, q in ipairs(g.si) do if q[1] == "O:MENU" and q[2] ~= 1.5 then return true end end end
		boutons(function(g) return not menu(g) end)
		est(MENU, 1, comms) est(MENU, 4, actions) est(MENU, 5, nommer_piste) est(MENU, 6, station)
		boutons(menu)
	end)
	SI("ALERTE_OP", 0.5, 5.5, function() RECT("rouge", 0, 0, LARGEUR, 57) VAL("blanc", 680, 30, 36, "m", "GENERAL ALERT  -  STATION %.0f", "ALERTE_OP") end)
end)
