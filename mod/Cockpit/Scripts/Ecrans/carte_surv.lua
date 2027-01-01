-- Dessin de la carte des postes arrière (la même à toutes les pages) et des panneaux de droite. Tout est calculé dans Systems/carte_surv.lua et operateurs.lua ; appelé par Ecrans/operateur.lua.
-- D : E, O, PAGE_OP (débuts des noms du poste), est, carre, axe_tourelle, MODE4. a_qui. Rend fond_et_carte(), dessus(), messages(), panneaux().
return function(D)
	local E, O, PAGE_OP, est, S, ZONE = D.E, D.O, D.PAGE_OP, D.est, OP.surv, OP.zone
	local CX, CY, GAUCHE, HAUT, BAS = S.x, S.y, S.x - S.l, S.y - S.h, S.y + S.h
	local COULEURS, NOMS = {"jaune", "bleu", "rouge", "vert"}, {"UNKNOWN", "FRIEND", "HOSTILE", "NEUTRAL"}
	-- une seule découpe, la grande : le panneau de droite, opaque, couvre ce qui dépasse quand il est montré
	local LARGE = BORDS(GAUCHE, HAUT, S.l + S.large, 2 * S.h)
	local function en(P, dessin, sens) REPERE(CX, CY, {dx = {P.."X", 1}, dy = {P.."Y", sens or 1}}, dessin) end
	local function libre(coul, p, e) TRAIT_MOBILE(coul, p, e, K) end

	-- fond noir et blanc : images du mod (outils/cartes/tuiles.mjs), une série par niveau de zoom, seules celles qui se voient sont dessinées
	local function fond()
		RECT("svs_mer", GAUCHE, HAUT, S.l + S.large, 2 * S.h)
		if FOND_NB == nil then FOND_NB = false pcall(function() dofile(LockOn_Options.script_path.."cartes/fond_"..get_terrain_related_data("name")..".lua") end) end
		if not FOND_NB then return end
		vider()
		local base = CreateElement "ceSimple"
		poser(base, {x = CX, y = CY})
		for _, niveau in ipairs(FOND_NB.niveaux) do for _, portee in ipairs(niveau[1]) do
			local g, demi = S.h * K / (portee * 1.852), niveau[2] / 2 -- mètres d'écran par kilomètre ; demi-côté d'une image en kilomètres
			local tapis = CreateElement "ceSimple"
			poser_metres(tapis, 0, 0, base, {E.."CE", E.."CN"}, {{"move_left_right_using_parameter", 0, -g}, {"move_up_down_using_parameter", 1, -g}})
			local d, u = demi * g, 0.5 / 2048
			local haut, large = demi + portee * 1.852, demi + portee * 1.852 * S.large / S.h
			for k = 3, #niveau do
				local e, n, z = CreateElement "ceTexPoly", niveau[k][2], niveau[k][3]
				e.material = MakeMaterial(LockOn_Options.script_path.."../Textures/fond/"..niveau[k][1]..".dds", {136, 136, 136, 255})
				e.vertices = {{-d, d}, {d, d}, {d, -d}, {-d, -d}}
				e.indices, e.tex_coords = {0, 1, 2, 0, 2, 3}, {{u, u}, {1 - u, u}, {1 - u, 1 - u}, {u, 1 - u}}
				poser_metres(e, z * g, n * g, tapis, {O.."PORTEE", E.."CN", E.."CE", E.."FOND"}, {{"parameter_in_range", 0, portee - 0.4, portee + 0.4}, {"parameter_in_range", 1, n - haut, n + haut}, {"parameter_in_range", 2, z - large, z + large},
					{"parameter_in_range", 3, 0.01, 2}, {"opacity_using_parameter", 3}})
			end
		end end
	end
	local function grille()
		local m = S.h / 2
		REPERE(CX, CY, {dx = {E.."GQX", 1}}, function() for k = -4, 4 do RECT("trait", k * m - 0.5, -S.h, 1, 2 * S.h) end end)
		REPERE(CX, CY, {dy = {E.."GQY", 1}}, function() for k = -3, 2 do RECT("trait", -S.l, k * m - 0.5, S.l + S.large, 1) end end)
	end
	local function nous() -- cercles de distance, couverture du radar, axe de la caméra, notre avion
		en(E.."A", function()
			est(O.."GRIL", 1, function()
				for k = 1, 3 do for a = 0, 355, 5 do ARC("inactif", 0, 0, S.h * k / 2, a, a + 2.2, 1.5) end end
				for k, v in ipairs({E.."DEMI", O.."PORTEE", E.."R3"}) do for _, c in ipairs({-1, 1}) do VAL("cyan", 0, c * S.h * k / 2 - 11 * c, 16, "m", "%.0f", v) end end
			end)
			REPERE(0, 0, {rot = {E.."NEZ", 1}}, function()
				est("CDE_RADAR_MISSION", 1, function() for _, a in ipairs({15, 165, -15, -165}) do local x1, y1 = POL(0, 0, 50, a) local x2, y2 = POL(0, 0, 3 * S.h, a) TRAIT("vtf", x1, y1, x2, y2, 2) end end)
				D.axe_tourelle(0, 0, S.h)
				SILHOUETTE("noir", nil, 0, 0, 66) SILHOUETTE("vert", "noir", 0, 0, 58) -- un bord noir : elle se lit sur le relief clair
			end)
		end)
	end
	local function traits()
		REPERE(CX, CY, {}, function()
			for k = 1, 8 do libre("rouge", E.."LR"..k, 1.2) end
			libre("blanc", E.."LA", 1.5) libre("noir", E.."LH", 5) libre("rouge", E.."LH", 2.8)
			for k = 1, OP.points do est(E.."RLA"..k, 0, function() libre("blanc", E.."RL"..k, 1.5) end) est(E.."RLA"..k, 1, function() libre("mag", E.."RL"..k, 2.2) end) end
		end)
		for k = 1, OP.points do local P = E.."R"..k SI(P, 0.5, 2.5, function() en(P, function()
			for j, c in ipairs({"blanc", "mag"}) do est(P, j, function() POLY("noir", {{0, -8}, {8, 0}, {0, 8}, {-8, 0}}) LIGNES(c, {{0, -8}, {8, 0}, {0, 8}, {-8, 0}}, 2, true) VAL(c, 12, 12, 15, "g", "%s", E.."RN"..k) end) end
		end) end) end
	end
	local function lieux()
		for k = 1, 14 do local P = E.."VI"..k est(P, 1, function() en(P, function() RECT("gris", -2.5, -2.5, 5, 5) VAL("gris", 8, 0, 15, "g", "%s", P.."T") end) end) end
		for k = 1, 10 do local P = E.."AP"..k est(P, 1, function() en(P, function() CERCLE("cyan", 0, 0, 5.5, 1.8) RECT("cyan", -8, -1, 16, 2) VAL("cyan", 11, 0, 15, "g", "%s", P.."T") end) end) end
	end
	-- symboles : ami dôme, hostile pointe, inconnu carré, neutre losange ; navire coque, véhicule bloc
	local AIR = {{{-9, -9}, {9, -9}, {9, 9}, {-9, 9}}, {{-9, 7}, {-9, -1}, {-6, -7}, {0, -10}, {6, -7}, {9, -1}, {9, 7}}, {{-9, 9}, {-9, -2}, {0, -11}, {9, -2}, {9, 9}}, {{0, -11}, {11, 0}, {0, 11}, {-11, 0}}}
	local NAVIRE, SOL = {{-13, -4}, {13, -4}, {7, 7}, {-7, 7}}, {{-9, -5}, {9, -5}, {9, 7}, {-9, 7}}
	local function symboles()
		for k = 1, 72 do local P = E.."TP"..k est(P, 1, function() en(P, function() RECT("gris", -1.5, -1.5, 3, 3) end) end) end
		local k = 0
		for id, nb in ipairs(OP.places) do for _ = 1, nb do
			k = k + 1
			local P, c = E.."S"..k, COULEURS[id]
			SI(P, 0.5, 3.5, function() en(P, function()
				libre(c, P.."V", 2)
				for f, pts in ipairs({AIR[id], NAVIRE, SOL}) do est(P, f, function() POLY("noir", pts) LIGNES(c, pts, 2.4, true) if f == 3 then RECT(c, -3, -10, 6, 5) else RECT(c, -1.5, -1.5, 3, 3) end end) end
				SI(P.."L", 0.5, 2.5, function() REPERE(0, 0, {dx = {P.."LX", 1}, dy = {P.."LY", 1}}, function()
					VAL("blanc", 0, 9, 17, "g", "%s", P.."T1") est(P.."L", 2, function() VAL(c, 0, 25, 15, "g", "%s", P.."T2") end)
				end) end)
			end) end)
		end end
		est(E.."SELV", 1, function() en(E.."SEL", function() for _, a in ipairs({-1, 1}) do for _, b in ipairs({-1, 1}) do LIGNES("blanc", {{17 * a, 9 * b}, {17 * a, 17 * b}, {9 * a, 17 * b}}, 2.5) end end end) end)
		est(E.."LB", 1, function() en(E.."LB", function() for q, c in ipairs({"rouge", "cyan", "ambre"}) do est(E.."LBC", q, function() BOITE("fond", c, -42, -12, 84, 24, 1.5) end) end VAL("blanc", 0, 1, 17, "m", "%s", E.."LBT") end) end)
	end
	-- couche ESM : zones de tir en rouge, erreur de place en ambre ; un émetteur pas encore situé est un trait qui part de nous
	local SIGNAL = {"vert", "ambre", "rouge"}
	local function losange(c, e, g) POLY("noir", {{0, -g}, {g, 0}, {0, g}, {-g, 0}}) LIGNES(c, {{0, -g}, {g, 0}, {0, g}, {-g, 0}}, e, true) end
	local function ecoute() est(E.."EC", 1, function()
		REPERE(CX, CY, {}, function() for j = 1, 4 do local U = E.."U"..j
			for q = 1, 24 do SEGMENT("rouge", q % 2 == 1 and U.."R" or U.."T", U.."Z"..q, U.."Z"..q % 24 + 1, 2, K) end
			for q = 1, 12 do SEGMENT("ambre", q % 2 == 1 and U.."P" or U.."Q", U.."E"..q, U.."E"..q % 12 + 1, 1.8, K) end
		end end)
		for k = 1, 12 do local p = E.."K"..k
			for j, c in ipairs(SIGNAL) do est(p, j, function()
				REPERE(CX, CY, {}, function() libre(c, E.."BL"..k, 1.4) end)
				en(p, function() losange(c, 2.4, 9) VAL("blanc", 13, -5, 15, "g", "%s", "EOP_E"..k.."NOM") TEXTE("ambre", 13, 11, 13, "g", "BEARING ONLY") end)
			end) end
		end
		for j = 1, 4 do local U = E.."U"..j SI(U, 1.5, 4.5, function() est(U.."V", 1, function() en(U, function()
			for n, c in ipairs({"gris", "vert", "ambre", "rouge"}) do est(U.."S", n, function() losange(c, 2.6, 10) end) end
			VAL("blanc", 14, -5, 16, "g", "%s", U.."N") SI(U, 1.5, 3.5, function() VAL("ambre", 14, 12, 14, "g", "%s", U.."D") end) est(U, 4, function() VAL("vert", 14, 12, 14, "g", "%s", U.."D") end)
		end) end) end) end
	end) end
	-- d'où vient la menace, à toutes les pages : ambre, un radar nous verrouille ; rouge, on nous tire dessus ; le missile vu avance vers l'avion
	local function menaces() for k = 1, 6 do local p = "EOP_M"..k SI(p, 0.5, 3.5, function() en(E.."A", function()
		for j, c in ipairs({"ambre", "rouge", "rouge"}) do est(p, j, function()
			REPERE(0, 0, {rot = {E.."NEZ", 1}}, function() REPERE(0, 0, {rot = {p.."R", 1}}, function() if j == 1 then for q = 40, 150, 22 do RECT(c, -1.5, -q - 12, 3, 12) end else RECT(c, -2, -166, 4, 126) end end) end)
			REPERE(0, 0, {dx = {E.."ME"..k.."X", 1}, dy = {E.."ME"..k.."Y", 1}}, function()
				if j < 3 then POLY(c, {{0, -10}, {10, 8}, {-10, 8}}) else CERCLE(c, 0, 0, 13, 3) POLY("blanc", {{0, -8}, {8, 0}, {0, 8}, {-8, 0}}) end
				est(p.."V", 1, function() VAL(c, 18, 0, 17, "g", "%s", p.."T") end)
			end)
		end) end
	end) end) end end
	local function surface() est(PAGE_OP, 2, function() -- zones du radar du sol : dernière image, zones à fouiller, prochaine image
		est(E.."W", 1, function() D.carre("cyan", E.."W", CX, CY, 1.5, true) end)
		for k = 1, 4 do local P = E.."RZ"..k est(P, 1, function() D.carre("jaune", P, CX, CY, 2, true) en(P, function() VAL("jaune", 0, 0, 16, "m", "%s", P.."T") end) end) end
		for k, c in ipairs({"mag", "ambre"}) do est(E.."Z", k, function() D.carre(c, E.."Z", CX, CY, 2) end) end
	end) end
	local function curseur()
		est(E.."T", 1, function() en(E.."T", function() LIGNES("noir", {{0, -13}, {13, 0}, {0, 13}, {-13, 0}}, 5, true) LIGNES("cyan", {{0, -13}, {13, 0}, {0, 13}, {-13, 0}}, 2.4, true) end) end) -- là où regarde la caméra
		est(E.."CUR", 1, function() en(E.."C", function() for _, a in ipairs({-1, 1}) do RECT("mag", a < 0 and -26 or 10, -1, 16, 2) RECT("mag", -1, a < 0 and -26 or 10, 2, 16) end end) end)
	end

	local M = {}
	function M.fond_et_carte(milieu, haut) -- milieu : dessins de mission et BRAA, au-dessus du fond ; haut : points marqués
		FENETRE(LARGE, function()
			fond() est(O.."GRIL", 1, grille) lieux() milieu() nous() ecoute() traits() surface() haut() symboles() menaces() curseur()
		end)
		est(O.."PANN", 0, function() RECT("noir", CX + S.l, HAUT - 1, S.large - S.l + 1, 2 * S.h + 2) CADRE("trait", GAUCHE, HAUT, 2 * S.l, 2 * S.h, 2) end) est(O.."PANN", 1, function() CADRE("trait", GAUCHE, HAUT, S.l + S.large, 2 * S.h, 2) end)
	end
	-- ce qui reste fixe sur la carte : nord, échelle, curseur, message
	function M.dessus()
		POLY("blanc", {{GAUCHE + 22, HAUT + 14}, {GAUCHE + 30, HAUT + 38}, {GAUCHE + 22, HAUT + 33}, {GAUCHE + 14, HAUT + 38}}) TEXTE("blanc", GAUCHE + 40, HAUT + 27, 18, "g", "N")
		est(E.."BANDE", 0, function()
			LIGNES("blanc", {{GAUCHE + 14, BAS - 20}, {GAUCHE + 14, BAS - 12}, {GAUCHE + 14 + S.h / 4, BAS - 12}, {GAUCHE + 14 + S.h / 4, BAS - 20}}, 2) VAL("blanc", GAUCHE + 14 + S.h / 8, BAS - 25, 16, "m", "%.0f NM", E.."ECHB")
			VAL("gris", GAUCHE + 130, BAS - 14, 16, "g", "%.0f TRACKS", E.."PIS") SI(E.."CACHES", 0.5, 999, function() VAL("ambre", GAUCHE + 240, BAS - 14, 16, "g", "%.0f HIDDEN", E.."CACHES") end)
			est(E.."CUR", 1, function() BOITE("fond", "mag", CX + S.l - 176, BAS - 60, 168, 52, 1.5) VAL("mag", CX + S.l - 92, BAS - 46, 17, "m", "%s", E.."CURT") est(E.."BUC", 1, function() VAL("cyan", CX + S.l - 92, BAS - 24, 17, "m", "%s", E.."BUCT") end) est(E.."BUC", 0, function() TEXTE("gris", CX + S.l - 92, BAS - 24, 15, "m", "NO BULLSEYE") end) end)
		end)
		est(E.."QD", 1, function() est(E.."EC", 1, function() BOITE("rgf", "rouge", CX - 150, BAS - 44, 300, 30, 1.5) VAL("blanc", CX, BAS - 28, 19, "m", "%s", E.."QDT") end) end)
		est(E.."EC", 1, function() est("CDE_AUTOPROTECTION", 0, function() TEXTE("ambre", CX, CY + 90, 24, "m", "ESM RECEIVER OFF") end) end)
		est(PAGE_OP, 2, function() for k, c in ipairs({"mag", "ambre"}) do est(E.."Z", k, function() VAL(c, GAUCHE + 80, HAUT + 20, 17, "g", "%s", E.."ZT") VAL(c, GAUCHE + 80, HAUT + 40, 17, "g", "%s", E.."ZC") end) end end)
	end
	function M.messages() -- à toutes les pages
		est(E.."BANDE", 0, function()
			est(E.."DIT", 1, function() BOITE("fond", "ambre", CX - 210, HAUT + 58, 420, 30, 1.5) VAL("ambre", CX, HAUT + 74, 20, "m", "%s", O.."MSG") end)
			SI(E.."PARLE", 0.5, 5.5, function() VAL("ambre", CX, HAUT + 106, 18, "m", "STATION %.0f TALKS", E.."PARLE") end) SI(E.."PARLE", 5.5, 7.5, function() TEXTE("ambre", CX, HAUT + 106, 18, "m", "COCKPIT TALKS") end)
		end)
	end

	-- panneaux de droite : 246 pixels de large
	local X, L = S.px, S.pl
	local A, B, F = X + 12, X + L / 2, X + L - 12
	local function entete(y) for k, c in ipairs(COULEURS) do est(E.."D", k, function() -- piste choisie, sur sa couleur
		RECT(c, X + 2, y + 2, L - 4, 42) VAL("noir", A, y + 15, 21, "g", "%s", E.."DNOM") VAL("noir", F, y + 15, 18, "d", "TRK %.0f", E.."DNUM") TEXTE("noir", A, y + 34, 15, "g", NOMS[k]) VAL("noir", F, y + 34, 15, "d", "%s", E.."DSRC")
	end) end end
	local function lignes(titre, r0, n)
		VAL("gris", A, (r0 + 0.5) * ZONE + 1, 15, "g", titre.."  %s", E.."LISTE")
		for r = 1, n do local y, P = (r0 + 0.5 + r) * ZONE, E.."L"..r
			est(E.."RANG", r, function() BOITE("choix", "cyan", X + 4, y - ZONE / 2 + 1, L - 8, ZONE - 2, 1.5) end)
			for k, c in ipairs(COULEURS) do est(P, k, function() RECT(c, X + 9, y - 8, 7, 16) end) end
			SI(P, 0.5, 4.5, function() VAL("blanc", X + 22, y + 1, 16, "g", "%s", P.."TIT") VAL("blanc", X + 176, y + 1, 15, "d", "%s", P.."POS") VAL("gris", F + 3, y + 1, 15, "d", "%s", P.."FIN") end)
		end
	end
	local function trois(y, q) for k, x in ipairs({X + L / 6, B, X + L * 5 / 6}) do TEXTE("gris", x, y, 14.5, "m", q[k][1]) VAL(q[k][4] or "blanc", x, y + 20, 20, "m", q[k][2], q[k][3]) end RECT("trait", X + 8, y + 34, L - 16, 1) end
	local function suivi() -- sous la caméra ou l'image du radar : piste choisie, liste
		est(E.."D", 0, function() TEXTE("gris", B, 336, 19, "m", "NO TRACK SELECTED") end)
		entete(289) SI(E.."D", 0.5, 4.5, function() trois(346, {{"BEARING", "%03.0f", E.."DBRG"}, {"RANGE NM", "%.0f", E.."DDIST"}, {"ALTITUDE", "%s", E.."DALT"}}) end)
		lignes("CONTACTS", 19, OP.lignes_etroites)
	end
	local function panneau_camera()
		BOITE("pan", "trait", X, HAUT, L, 2 * S.h, 2) RECT("pan2", X + 2, HAUT + 2, L - 4, 34) TEXTE("blanc", A, HAUT + 20, 19, "g", "EO CAMERA") D.a_qui(F, HAUT + 20, 16, "d")
		ETAT(A, 110, 18, "g", "TUR_MODE", {{"STOWED", "gris", 0.5, 1.5}, {"MANUAL", "cyan", 1.5, 2.5}, {"TRACKING", "vert", 2.5, 3.5}, {"GROUND POINT", "vert", 3.5, 4.5}})
		SI("TUR_PISTE", 0.5, 1e6, function() VAL("vert", F, 110, 18, "d", "TRK %.0f", "TUR_PISTE") end)
		local function paire(y, t1, f1, p1, t2, f2, p2) TEXTE("gris", A, y, 14.5, "g", t1) VAL("blanc", B - 10, y, 18, "d", f1, p1) TEXTE("gris", B + 6, y, 14.5, "g", t2) VAL("blanc", F, y, 18, "d", f2, p2) end
		paire(134, "FIELD", "%.1f", "TUR_CHAMP", "NM", "%.1f", "TUR_DIST") paire(157, "AZ", "%+.1f", "TUR_AZ", "EL", "%+.1f", "TUR_SITE")
		VAL("vert", A, 181, 15, "g", "%s", "EOP_TURLAT") VAL("vert", F, 181, 15, "d", "%s", "EOP_TURLON")
		RECT("trait", X + 8, 195, L - 16, 1) TEXTE("gris", A, 215, 14.5, "g", "LASER") VAL("blanc", F, 215, 17, "d", "CODE %.0f", "ORD_LAS_CODE")
		ETAT(A + 56, 215, 17, "g", "LAS_ETAT", {{"SAFE", "gris", -0.5, 0.5}, {"ARMED", "ambre", 0.5, 2.5}, {"LASING", "rouge", 2.5, 3.5}, {"NO SPOT", "ambre", 3.5, 4.5}})
		suivi()
	end
	local function panneau_sol() BOITE("pan", "trait", X, 281, L, BAS - 281, 2) suivi() end
	-- écoute : émetteur choisi, contre-mesures (Systems/contre_mesures.lua), liste
	local function panneau_esm()
		BOITE("pan", "trait", X, HAUT, L, 2 * S.h, 2)
		est(E.."QE", 0, function() TEXTE("gris", B, 130, 19, "m", "NO EMITTER SELECTED") TEXTE("gris", B, 158, 16, "m", "TOUCH ONE ON THE MAP") end)
		SI(E.."QE", 0.5, 3.5, function()
			for k, c in ipairs(SIGNAL) do est(E.."QE", k, function() RECT(c, X + 2, HAUT + 2, L - 4, 42) VAL(k == 3 and "blanc" or "noir", A, HAUT + 15, 21, "g", "%s", E.."Q1") TEXTE(k == 3 and "blanc" or "noir", A, HAUT + 34, 15, "g", ({"SEARCHING", "TRACKING", "LAUNCHING"})[k]) end) end
			TEXTE("gris", X + L / 4, 114, 14.5, "m", "BEARING") VAL("blanc", X + L / 4, 134, 21, "m", "%03.0f", E.."QBR") TEXTE("gris", X + L * 3 / 4, 114, 14.5, "m", "RANGE NM") SI(E.."QNM", 0, 1e6, function() VAL("blanc", X + L * 3 / 4, 134, 21, "m", "%.0f", E.."QNM") end) SI(E.."QNM", -2, -0.5, function() TEXTE("blanc", X + L * 3 / 4, 134, 21, "m", "--") end) RECT("trait", X + 8, 150, L - 16, 1)
			VAL("cyan", A, 168, 16, "g", "%s", E.."Q2") VAL("rouge", A, 191, 16, "g", "%s", E.."Q3") VAL("vert", A, 214, 16, "g", "%s", E.."Q4")
		end)
		RECT("pan2", X + 2, 291, L - 4, 24) TEXTE("blanc", A, 304, 15, "g", "DEFENCE")
		ETAT(F, 304, 15, "d", "CM_ETAT", {{"NO POWER", "ambre", -0.5, 0.5}, {"GROUND SAFE", "gris", 0.5, 1.5}, {"READY", "vert", 1.5, 2.5}, {"RELEASING", "blanc", 2.5, 3.5}, {"CONFIRM ?", "ambre", 3.5, 4.5}, {"EMPTY", "rouge", 4.5, 5.5}, {"MODE OFF", "gris", 5.5, 6.5}})
		for k, q in ipairs({{"FLR", "CM_LEURRES"}, {"CHF", "CM_PAILLETTES"}}) do local x = k == 1 and A or A + 74 TEXTE("gris", x, 328, 14.5, "g", q[1]) VALC({{"rouge", -1, 0.5}, {"ambre", 0.5, CONTRE_MESURES.bas + 0.5}, {"vert", CONTRE_MESURES.bas + 0.5, 1e6}}, x + 62, 328, 17, "d", "%.0f", q[2]) end
		ETAT(F, 328, 14.5, "d", "MAW_ETAT", {{"NO MAW", "ambre", -1.5, -0.5}, {"MAW OFF", "gris", -0.5, 0.5}, {"MAW ON", "vert", 0.5, 1.5}, {"MISSILE", "rouge", 1.5, 2.5}})
		SI("CM_ALERTE", -0.5, 0.5, function() est("CM_VERROU", 0, function() TEXTE("gris", B, 352, 15, "m", "NO LAUNCH DETECTED") end) est("CM_VERROU", 1, function() CADRE("ambre", X + 6, 340, L - 12, 24, 2) VAL("ambre", B, 353, 16, "m", "%s", "CM_VERROU_T") end) end)
		SI("CM_ALERTE", 0.5, 2.5, function() BOITE("rgf", "rouge", X + 6, 340, L - 12, 24, 2) VAL("blanc", B, 353, 16, "m", "%s", "CM_ALERTE_T") end)
		SI("CM_CONSEIL", 0.5, 3.5, function()
			for _, q in ipairs({{1, "vert", "USE %s"}, {0, "ambre", "SET %s"}, {-1, "rouge", "NO %s LEFT"}}) do est("CM_CONSEIL_OK", q[1], function() VAL(q[2], A, 378, 16, "g", q[3], "CM_CONSEIL_T") end) end
			SI("CM_CONSEIL", 0.5, 2.5, function() VAL("gris", F, 378, 13.5, "d", "%s", "CM_CONSEIL_R") end)
		end)
		est(E.."NB", 0, function() TEXTE("gris", B, 560, 17, "m", "NOTHING RECEIVED") end)
		lignes("EMITTERS", 19, OP.lignes_etroites)
	end
	local function panneau()
		BOITE("pan", "trait", X, HAUT, L, 2 * S.h, 2)
		est(E.."D", 0, function() TEXTE("gris", B, 150, 21, "m", "NO TRACK SELECTED") TEXTE("gris", B, 180, 16, "m", "TOUCH ONE ON THE MAP") end)
		SI(E.."D", 0.5, 4.5, function()
			entete(HAUT)
			trois(114, {{"BEARING", "%03.0f", E.."DBRG"}, {"RANGE NM", "%.0f", E.."DDIST"}, {"COURSE", "%03.0f", E.."DRTE"}})
			trois(161, {{"ALTITUDE", "%s", E.."DALT"}, {"SPEED KT", "%.0f", E.."DVIT"}, {"CLOSING", "%s", E.."DFER"}})
			TEXTE("gris", A, 206, 14.5, "g", "ASPECT") VAL("blanc", A + 62, 206, 17, "g", "%s", E.."DASP") TEXTE("gris", F - 58, 206, 14.5, "d", "SEEN") VALC({{"vert", -1, 15}, {"ambre", 15, 1e6}}, F, 206, 17, "d", "%.0f S", E.."DAGE")
			est(E.."BUS", 1, function() VAL("cyan", A, 226, 16, "g", "%s", E.."BUST") end) for _, m in ipairs(D.MODE4) do est(E.."DM4", (m[3] + m[4]) / 2, function() TEXTE(m[2], F, 226, 15, "d", m[1]) end) end
			-- altitude des cinq dernières minutes, maintenant à droite
			TEXTE("gris", A, 246, 14.5, "g", "ALTITUDE 5 MIN") RECT("fond", A, 256, L - 24, 54)
			REPERE(F, 283, {}, function() for k = 1, 9 do local P, l = E.."AL"..k, CreateElement "ceSimpleLineObject"
				l.material, l.width, l.vertices, l.tex_params = MakeMaterial(nil, COULEUR_TRAIT("cyan")), 2 * K, {{0, 0}, {0, 1}}, {{0, 0}, {1, 0}, {1, 1}}
				poser(l, {p = {P, P.."X1", P.."Y1", P.."X2", P.."Y2"}, c = {{"parameter_in_range", 0, 0.5, 1.5}, {"line_object_set_point_using_parameters", 0, 1, 2, (L - 24) / 9 * K, 24 * K}, {"line_object_set_point_using_parameters", 1, 3, 4, (L - 24) / 9 * K, 24 * K}}})
			end end)
		end)
		-- liste
		lignes("CONTACTS", 18, OP.lignes_surv)
		est(E.."BR", 1, function() -- BRAA entre deux pistes : à la place du bas de la liste
			local y = 23 * ZONE
			BOITE("fond", "cyan", X + 4, y + 2, L - 8, 5 * ZONE - 6, 1.5) VAL("cyan", A, y + 17, 15, "g", "%s", E.."BRT")
			VAL("blanc", A, y + 45, 27, "g", "%s", E.."BRV") VAL("blanc", F, y + 45, 16, "d", "%s", E.."BRA")
			est(E.."ITE", 1, function() VAL("vert", A, y + 76, 17, "g", "INTERCEPT %03.0f", E.."ITC") VAL("vert", F, y + 76, 17, "d", "%s", E.."ITM") VAL("gris", A, y + 102, 15, "g", "AT %.0f KT", E.."ITV") VAL("vert", F, y + 102, 15, "d", "%.0f NM TO GO", E.."ITD") end)
			est(E.."ITE", 2, function() VAL("ambre", A, y + 80, 15, "g", "NO INTERCEPT AT %.0f KT", E.."ITV") end)
		end)
	end
	function M.panneaux()
		est(E.."PAN", 1, function() est(O.."PANN", 0, panneau) end) est(E.."PAN", 2, function() est(O.."PANN", 0, panneau_esm) end) est(E.."PAN", 3, panneau_camera) est(E.."PAN", 4, panneau_sol)
	end
	return M
end
