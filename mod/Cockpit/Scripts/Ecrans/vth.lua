-- VTH de base : tout est posé sur le monde réel (horizon, vecteur vitesse, pente). Milliradians, x à droite, y vers le bas.
DALLE_L, DALLE_H, LARGEUR = 1180, 600, 1180
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
dofile(LockOn_Options.script_path.."Ecrans/reglages_vth.lua") -- CALAGE_X, CALAGE_Y : axe de l'avion vu dans le verre
dofile(LockOn_Options.script_path.."camera_avant.lua")
-- Mise en page : rubans de part et d'autre, centrés un peu sous l'axe de l'avion pour laisser le ciel libre au-dessus
local RX, RY, RH, PV, PA = 212, 60, 84, 2.4, 0.132 -- bord des rubans, milieu, demi-hauteur, mrad par nœud, mrad par pied
local V, DEG = "vert", 1000 * math.rad(1)
local CDE = "CDE_VTH"..COTE_VTH.."_" -- commandes de ce côté
PAGE(function() REPERE(CALAGE_X, CALAGE_Y, {}, function()
	-- contraste des symboles : assombrit le fond du verre
	SI(CDE.."CTR", 0.01, 1.5, function()
		local fond = CreateElement "ceMeshPoly"
		fond.primitivetype = "triangles"
		fond.vertices, fond.indices = {{-700 * K, -600 * K}, {700 * K, -600 * K}, {700 * K, 600 * K}, {-700 * K, 600 * K}}, {0, 1, 2, 0, 2, 3}
		fond.material = MakeMaterial("arcade.tga", {0, 0, 0, 105})
		poser(fond, {plein = true, p = {CDE.."CTR"}, c = {{"opacity_using_parameter", 0}}})
	end)
	-- image de la caméra : luminosité en 21 teintes de vert, serrées en bas de la course (l'œil y est le plus sensible), contraste = part de l'image devant le vrai paysage
	SI("S_CAMERA"..COTE_VTH, 0.5, 1.5, function() SI("MB_AVANT_IMAGE", 0.5, 1.5, function() -- 1 : elle est prête (Systems/boule.lua)
		for cran = 0, 8 do SI("MB_NUIT_CRAN", cran - 0.5, cran + 0.5, function() -- du jour à la nuit (Systems/eclairage.lua)
			local A, teintes = CAMERA_AVANT, {}
			local eclat = A.eclat * (A.eclat_nuit / A.eclat) ^ (cran / 8)
			for i = 0, 20 do local n = eclat * (i / 20) ^ 2.5 teintes[i + 1] = {0.068 * n, n, 0.235 * n} end
			IMAGE_GRILLE("mfd"..A.toile, CAMERA_BORDS, camera_uv, 12, 8, "VTH_ST_OPAQUE"..COTE_VTH, "VTH_ST_NIVEAU"..COTE_VTH, teintes, A.seuil + (A.seuil_nuit - A.seuil) * cran / 8)
		end) end
	end) end)
	-- relief : lignes de crêtes à trois distances (calcul : Systems/relief.lua et efm/src/relief.h), avec l'image de nuit
	SI("H_RELIEF", 0.5, 1.5, function() SI("S_CAMERA"..COTE_VTH, 0.5, 1.5, function()
		for c, e in ipairs({0.9, 1.1, 1.5}) do for j = 0, 27 do SEGMENT(V, "H_RS"..c.."_"..j, "H_RL"..c.."_"..j, "H_RL"..c.."_"..(j + 1), e, GAIN_TRAIT) end end
	end) end)
	-- horizon : trait plein entre les rubans, gradué en cap, et deux morceaux au dehors
	local function horizon(dessin) REPERE(0, 0, {rot = {"S_ROULIS", 1}}, function() REPERE(0, 0, {dy = {"H_TANG", 1}}, dessin) end) end
	FENETRE(BORDS(-RX + 9, -148, 2 * RX - 38, 292), function() horizon(function()
		RECT(V, -700, -0.8, 1400, 1.6)
		REPERE(0, 0, {dx = {"H_CAP_RESTE10", 1}}, function() for i = -3, 4 do
			local x = i * 10 * DEG
			RECT(V, x - 0.6, -6, 1.2, 6) RECT(V, x + 5 * DEG - 0.6, -4, 1.2, 4)
			VAL(V, x, -13, 12, "m", "%02.0f", "H_CAP_"..(i + 6))
		end end)
		REPERE(0, 0, {dx = {"H_BUG_CAP", 1}}, function() LIGNES(V, {{-4, -8}, {4, -8}, {0, -1}}, 1.2, true) end) -- cap choisi
	end) end)
	for _, k in ipairs({-1, 1}) do FENETRE(BORDS(k < 0 and -345 or 285, -200, 60, 344), function() horizon(function() RECT(V, -700, -0.8, 1400, 1.6) end) end) end
	-- échelle de tangage
	FENETRE(BORDS(-RX + 9, -122, 2 * RX - 38, 262), function() horizon(function()
		for _, k in ipairs({-1, 1}) do
			for a = -90, 90, 5 do if a ~= 0 then
				local y = -a * DEG
				if a > 0 then RECT(V, k < 0 and -76 or 30, y - 0.7, 46, 1.4)
				else for i = 0, 2 do RECT(V, (k < 0 and -76 or 30) + i * 17, y - 0.7, 12, 1.4) end end
				RECT(V, k * 76 - 0.7, a > 0 and y or y - 6, 1.4, 6)
				TEXTE(V, k * 81, y, 12, k < 0 and "d" or "g", tostring(a))
			end end
			-- pente de 3 degrés pour l'approche
			SI("H_PENTE3", 0.5, 1.5, function() for i = 0, 5 do RECT(V, k * (38 + i * 13) - 4, 3 * DEG - 0.7, 8, 1.4) end TEXTE(V, k * 113, 3 * DEG, 12, k < 0 and "d" or "g", "-3.0") end)
		end
	end) end)
	-- piste synthétique : contour et axe de la vraie piste, posés sur le monde (calcul : efm/src/piste.h)
	SI("H_PISTE", 0.5, 1.5, function() for k = 1, 5 do TRAIT_MOBILE(V, "H_PI"..k, k == 5 and 0.9 or 1.8, GAIN_TRAIT) end end)
	-- axe de l'avion
	LIGNES(V, {{-22, 0}, {-6, 0}, {0, 5}, {6, 0}, {22, 0}}, 1.5)
	-- vecteur vitesse, accélération, écart de vitesse, directeur
	SI("E_VECTEUR", 0.5, 1.5, function() REPERE(0, 0, {dx = {"H_FPV_X", 1}, dy = {"H_FPV_Y", -1}}, function()
		CERCLE(V, 0, 0, 10, 1.6)
		RECT(V, -33, -0.8, 23, 1.6) RECT(V, 10, -0.8, 23, 1.6) RECT(V, -0.8, -20, 1.6, 10)
		REPERE(-46, 0, {dy = {"H_ACC", -1}}, function() LIGNES(V, {{-7, -8}, {0, 0}, {-7, 8}}, 1.7) end)
		for _, s in ipairs({{"H_VIT_HAUT", -36, -1}, {"H_VIT_BAS", 0, 1}}) do SI(s[1], 0.5, 1.5, function() FENETRE(BORDS(-30, s[2], 8, 36), function() -- bande creuse : trop vite au-dessus de l'aile, trop lent au-dessous
			REPERE(-26, 0, {dy = {"H_VIT_ERR", -1}}, function() LIGNES(V, {{-2.5, -s[3] * 45}, {-2.5, 0}, {2.5, 0}, {2.5, -s[3] * 45}}, 1.3) end)
		end) end) end
	end) end)
	SI("S_FD", 0.5, 1.5, function() SI("E_VECTEUR", 0.5, 1.5, function() REPERE(0, 0, {dx = {"H_FD_X", 1}, dy = {"H_FD_Y", -1}}, function() CERCLE(V, 0, 0, 5.5, 1.6) end) end) end)

	-- ---------------------------------------------------------------- le reste n'est pas posé sur le monde
	-- modes : gaz, approche et latéral, pilote auto, vertical ; plus petits, les modes armés
	VAL(V, -214, -196, 16, "g", "%s", "S_FMA_AT")
	SI("VOY_PA_APPR", 0.5, 1.5, function() TEXTE(V, -116, -196, 16, "m", "APPR") end)
	VAL(V, -60, -196, 16, "m", "%s", "S_FMA_LAT") VAL(V, -60, -181, 12, "m", "%s", "S_FMA_LAT_ARME")
	SI("S_AP", 0.5, 1.5, function() TEXTE(V, 0, -197, 13, "m", "AP1") end)
	SI("S_FD", 0.5, 1.5, function() RECT(V, -8, -184.7, 16, 1.4) LIGNES(V, {{-4, -188}, {-8, -184}, {-4, -180}}, 1.4) end)
	SI("S_AT", 0.5, 1.5, function() TEXTE(V, 0, -171, 13, "m", "AT1") end)
	VAL(V, 58, -196, 16, "g", "%s", "S_FMA_VER") VAL(V, 58, -181, 12, "g", "%s", "S_FMA_VER_ARME")
	-- d'où vient l'image : caméra et relief calculé (CVS), caméra seule (EVS), piste calculée (SVS)
	SI("MB_AVANT_IMAGE", 0.5, 1.5, function() SI("S_CAMERA"..COTE_VTH, 0.5, 1.5, function()
		SI("H_RELIEF", 0.5, 1.5, function() TEXTE(V, 146, -160, 15, "m", "CVS") end) SI("H_RELIEF", -0.5, 0.5, function() TEXTE(V, 146, -160, 15, "m", "EVS") end)
	end) end)
	SI("S_CAMERA"..COTE_VTH, -0.5, 0.5, function() SI("H_PISTE", 0.5, 1.5, function() TEXTE(V, 146, -160, 15, "m", "SVS") end) end)
	-- gîte : traits seuls, repère fixe en haut, triangle mobile et bille dessous
	for _, a in ipairs({-30, -20, -10, 10, 20, 30}) do local x1, y1 = POL(0, -58, 93, a) local x2, y2 = POL(0, -58, a % 30 == 0 and 109 or 102, a) TRAIT(V, x1, y1, x2, y2, 1.6) end
	LIGNES(V, {{-6, -159}, {6, -159}, {0, -151.5}}, 1.5, true)
	FENETRE(BORDS(-100, -160, 200, 90), function() REPERE(0, -58, {rot = {"S_ROULIS", 1}}, function()
		LIGNES(V, {{0, -92}, {-10, -75}, {10, -75}}, 1.6, true)
		REPERE(0, 0, {dx = {"S_BILLE", 22}}, function() LIGNES(V, {{-10, -72}, {10, -72}, {11.5, -68}, {-11.5, -68}}, 1.4, true) end)
	end) end)

	-- ruban de vitesse : ouvert à gauche, chiffres devant le trait, repères derrière
	local HAUT, BAS = RY - RH, RY + RH
	for _, z in ipairs({{HAUT, RH - 14}, {RY + 14, RH - 14}}) do FENETRE(BORDS(-RX - 58, z[1], 64, z[2]), function() REPERE(-RX, RY, {dy = {"H_VIT_RESTE", PV}}, function()
		for i = -4, 4 do RECT(V, -5, -i * 10 * PV - 0.7, 9, 1.4) VAL(V, -7, -i * 10 * PV, 13, "d", "%.0f", "H_VIT_"..(i + 6), {si = {{"H_VIT_"..(i + 6), 29, 2000}}}) end
	end) end) end
	RECT(V, -RX - 0.8, HAUT, 1.6, 2 * RH) RECT(V, -RX - 52, HAUT - 0.7, 52, 1.4) RECT(V, -RX - 52, BAS - 0.7, 52, 1.4)
	LIGNES(V, {{-RX - 52, RY - 13}, {-RX - 9, RY - 13}, {-RX - 9, RY - 7}, {-RX - 2, RY}, {-RX - 9, RY + 7}, {-RX - 9, RY + 13}, {-RX - 52, RY + 13}}, 1.6, true)
	VAL(V, -RX - 24, RY, 18, "d", "%.0f", "E_CAS_DIZ") TAMBOUR(V, -RX - 24, RY - 12, 14, 24, 18, 18, "E_CAS_UNI", {"0", "1", "2", "3", "4", "5", "6", "7", "8", "9"})
	-- repères : vitesse choisie, mini (LO), décrochage (pointillé), V1 VR V2 REF, tendance à dix secondes
	FENETRE(BORDS(-RX - 1, HAUT, 44, 2 * RH), function()
		REPERE(-RX, RY, {dy = {"E_SEL_VIT_Y", PV / 5}}, function() LIGNES(V, {{0, 0}, {5, -5}, {5, 5}}, 1.4, true) end)
		SI("S_SOL_VOL", -0.5, 0.5, function()
			REPERE(-RX, RY, {dy = {"E_VLS_Y", PV / 5}}, function() RECT(V, 0, -0.7, 8, 1.4) RECT(V, 3.5, 0, 1.4, 200) TEXTE(V, 11, 8, 13, "g", "LO") end)
			REPERE(-RX, RY, {dy = {"E_VSW_Y", PV / 5}}, function() for i = 0, 22 do RECT(V, 0, 8 * i, 6, 4) end end)
		end)
		for _, v in ipairs({{"V1", "E_V1_Y", 1}, {"VR", "E_VR_Y", 1}, {"V2", "E_V2_Y", 1}, {"REF", "E_VREF_Y", 2}}) do
			SI("S_VVUES", v[3] - 0.5, v[3] + 0.5, function() REPERE(-RX, RY, {dy = {v[2], PV / 5}}, function() RECT(V, 0, -0.7, 9, 1.4) TEXTE(V, 11, 0, 13, "g", v[1]) end) end)
		end
	end)
	SI("E_TEND_HAUT", 0.5, 1.5, function() FENETRE(BORDS(-RX + 1, HAUT, 5, RH), function() REPERE(-RX + 3, RY, {dy = {"S_TEND", -PV}}, function() RECT(V, -0.8, 0, 1.6, 200) end) end) end)
	SI("E_TEND_BAS", 0.5, 1.5, function() FENETRE(BORDS(-RX + 1, RY, 5, RH), function() REPERE(-RX + 3, RY, {dy = {"S_TEND", -PV}}, function() RECT(V, -0.8, -200, 1.6, 200) end) end) end)
	RECT(V, -RX - 52, HAUT - 11, 48, 1.4) RECT(V, -RX - 5.4, HAUT - 24, 1.4, 14)
	SI("S_EN_MACH", -0.5, 0.5, function() VAL(V, -RX - 9, HAUT - 18, 14, "d", "%.0f", "S_SEL_IAS") end) SI("S_EN_MACH", 0.5, 1.5, function() VAL(V, -RX - 9, HAUT - 18, 14, "d", "M%.2f", "S_SEL_MACH") end)
	SI("H_VFE_VU", 0.5, 1.5, function() LIGNES(V, {{-RX - 52, HAUT - 38}, {-RX - 46, HAUT - 42}, {-RX - 46, HAUT - 34}}, 1.3, true) VAL(V, -RX - 43, HAUT - 38, 14, "g", "F%.0f", "H_VFE") end) -- vitesse maximale du cran de volets suivant

	-- ruban d'altitude : ouvert à droite
	for _, z in ipairs({{HAUT, RH - 14}, {RY + 14, RH - 14}}) do FENETRE(BORDS(RX - 5, z[1], 72, z[2]), function() REPERE(RX, RY, {dy = {"H_ALT_RESTE", PA}}, function()
		for i = -7, 12 do RECT(V, 0, -i * 100 * PA - 0.6, i % 5 == 0 and 8 or 5, 1.2) end
		for i = -1, 2 do VAL(V, 58, -i * 500 * PA, 13, "d", "%.0f", "H_ALT_"..(i + 2)) end
	end) end) end
	RECT(V, RX - 0.8, HAUT, 1.6, 2 * RH) RECT(V, RX, HAUT - 0.7, 62, 1.4) RECT(V, RX, BAS - 0.7, 62, 1.4)
	LIGNES(V, {{RX + 2, RY}, {RX + 9, RY - 7}, {RX + 9, RY - 13}, {RX + 66, RY - 13}, {RX + 66, RY + 13}, {RX + 9, RY + 13}, {RX + 9, RY + 7}}, 1.6, true)
	VAL(V, RX + 43, RY, 18, "d", "%.0f", "E_ALT_CENT") TAMBOUR(V, RX + 43, RY - 12, 21, 24, 13, 13, "E_ALT_DIZ", {"00", "20", "40", "60", "80"})
	SI("E_ALT_CENT", -99, 99.5, function() for i = 0, 1 do TRAIT(V, RX + 11 + i * 4, RY + 7, RX + 15 + i * 4, RY - 7, 1.2) end end) -- hachures : moins de 10 000 pieds
	FENETRE(BORDS(RX - 14, HAUT, 15, 2 * RH), function() REPERE(RX - 1, RY, {dy = {"E_SEL_ALT_Y", PA / 0.42}}, function() LIGNES(V, {{0, 0}, {-6, -5}, {-10, -5}, {-10, 5}, {-6, 5}}, 1.4, true) end) end)
	RECT(V, RX + 5, HAUT - 11, 57, 1.4) RECT(V, RX + 4, HAUT - 24, 1.4, 14) VAL(V, RX + 9, HAUT - 18, 14, "g", "%.0f", "S_SEL_ALT")
	SI("S_STD", 0.5, 1.5, function() TEXTE(V, RX - 4, BAS + 12, 14, "g", "STD") end) SI("S_STD", -0.5, 0.5, function() VAL(V, RX - 4, BAS + 12, 14, "g", "%.0f HPA", "S_QNH") end)
	SI("S_MINIMA_BARO", -0.5, 0.5, function() VAL(V, RX - 4, BAS + 27, 14, "g", "%.0f RA", "S_MINIMA") end) SI("S_MINIMA_BARO", 0.5, 1.5, function() VAL(V, RX - 4, BAS + 27, 14, "g", "%.0f BARO", "S_MINIMA") end)
	VAL(V, RX - 10, BAS + 42, 14, "g", "VS %.0f", "E_VS_SIGNE")

	-- bas gauche : vitesse sol, cap et course choisis, source de navigation, incidence
	VAL(V, -RX - 30, BAS + 14, 14, "g", "GS %.0f", "S_SOL")
	VAL(V, -108, BAS + 10, 12, "m", "HDG %03.0f", "S_SEL_CAP") VAL(V, -108, BAS + 22, 12, "m", "CRS %03.0f", "S_CRS1")
	SI("E_SOURCE_ILS", 0.5, 1.5, function() TEXTE(V, -RX + 2, BAS + 36, 16, "g", "LOC1") VAL(V, -RX + 2, BAS + 52, 13, "g", "%.1f NM", "E_ILS_NM") end)
	SI("E_SOURCE_ILS", -0.5, 0.5, function() SI("NAV_POINT", 0.5, 999, function() TEXTE(V, -RX - 10, BAS + 30, 14, "g", "FMS1") VAL(V, -RX - 10, BAS + 43, 12, "g", "%s", "NAV_NOM") VAL(V, -RX + 2, BAS + 56, 13, "g", "%.1f NM", "NAV_DIST") end) end)
	SI("H_INC", 0.5, 1.5, function()
		local x, y = -108, BAS + 58
		ARC(V, x, y, 17, -90, 0, 1.4) TEXTE(V, x - 23, y, 11, "m", "0") TEXTE(V, x + 1, y - 24, 11, "m", "1") VAL(V, x + 8, y, 13, "g", ".%02.0f", "H_INC_T", {si = {{"H_INC_T", -0.5, 99.5}}}) TEXTE(V, x + 8, y, 13, "g", "1.00", {si = {{"H_INC_T", 99.5, 200}}})
		REPERE(x, y, {rot = {"H_INC_ROT", 1}}, function() LIGNES(V, {{-16, 0}, {-8, -4}, {-8, 4}}, 1.3, true) end)
	end)
	-- radiosonde, minima, vent
	SI("S_RA_VU", 0.5, 1.5, function() VAL(V, 0, BAS + 4, 16, "m", "%.0f", "E_RA") end)
	SI("S_MINIMA_VU", 0.5, 1.5, function() CADRE(V, 32, BAS - 7, 36, 22, 1.5) TEXTE(V, 50, BAS + 4, 16, "m", "MIN") end)
	SI("S_VENT", 2, 400, function() VAL(V, 118, BAS + 28, 12, "m", "%.0f", "S_VENT") REPERE(118, BAS + 46, {rot = {"S_VENT_REL", 1}}, function() RECT(V, -0.7, -9, 1.4, 18) LIGNES(V, {{-4, -4}, {0, -10}, {4, -4}}, 1.4) end) end)
	-- ILS
	SI("E_ILS", 0.5, 1.5, function()
		for _, d in ipairs({-46, -23, 23, 46}) do CERCLE(V, d, BAS + 21, 3.4, 1.5) CERCLE(V, RX - 24, RY + d * 1.2, 3.4, 1.5) end
		RECT(V, -0.7, BAS + 16, 1.4, 10) RECT(V, RX - 29, RY - 0.7, 10, 1.4)
		REPERE(0, BAS + 21, {dx = {"E_LOC", 46}}, function() LIGNES(V, {{0, -7}, {9, 0}, {0, 7}, {-9, 0}}, 1.8, true) end)
		REPERE(RX - 24, RY, {dy = {"E_GS", 55}}, function() LIGNES(V, {{0, -9}, {6, 0}, {0, 9}, {-6, 0}}, 1.8, true) end)
	end)
	-- demi-rose des caps
	do
		local y, r = BAS + 100, 49
		CADRE(V, -16, y - r - 19, 32, 15, 1.4) VAL(V, 0, y - r - 11.5, 13, "m", "%03.0f", "E_CAP")
		RECT(V, -0.7, y - r - 4, 1.4, 4)
		FENETRE(BORDS(-r - 6, y - r - 2, 2 * r + 12, r + 2), function()
			REPERE(0, y, {rot = {"S_CAP", 1}}, function()
				ARC(V, 0, 0, r, 0, 360, 1.3)
				for a = 0, 350, 10 do local x1, y1 = POL(0, 0, r, a) local x2, y2 = POL(0, 0, r - (a % 30 == 0 and 7 or 4.5), a) TRAIT(V, x1, y1, x2, y2, 1.3) end
				for a = 0, 330, 30 do local x, z = POL(0, 0, r - 14, a) TEXTE(V, x, z, 11, "m", ({[0] = "N", [90] = "E", [180] = "S", [270] = "W"})[a] or tostring(a / 10), {rot = -a}) end
			end)
			SI("E_CDI_VU", 0.5, 1.5, function() REPERE(0, y, {rot = {"E_CDI_ROT", 1}}, function() RECT(V, -0.8, -r + 9, 1.6, 2 * r - 18) LIGNES(V, {{-4, -r + 15}, {0, -r + 8}, {4, -r + 15}}, 1.6) end) end)
		end)
	end
	-- alarmes
	SI("E_DECRO", 0.5, 1.5, function() TEXTE(V, 0, 40, 30, "m", "STALL") end)
	SI("S_AP_ALERTE", 0.5, 1.5, function() CADRE(V, -44, -126, 88, 26, 1.8) TEXTE(V, 0, -113, 18, "m", "AP OFF") end)
	SI("S_PROT", 1.5, 3.5, function() CADRE(V, -140, 88, 280, 24, 1.8) TEXTE(V, 0, 100, 15, "m", "LOW SPEED - ADD THRUST") end) -- le pilote auto baisse le nez : à toi de pousser
	SI("S_ALARME_ROUGE", 0.5, 1.5, function() TEXTE(V, 0, 126, 18, "m", "WARNING") end)
end) end)
