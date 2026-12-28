-- VTH de base : tout est posé sur le monde réel (horizon, vecteur vitesse, pente). Milliradians, x à droite, y vers le bas.
DALLE_L, DALLE_H, LARGEUR = 1180, 600, 1180
dofile(LockOn_Options.script_path.."Ecrans/briques.lua")
dofile(LockOn_Options.script_path.."Ecrans/reglages_vth.lua") -- CALAGE_X, CALAGE_Y : axe de l'avion vu dans le verre
dofile(LockOn_Options.script_path.."camera_avant.lua")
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
	-- image de la caméra : luminosité en onze teintes de vert, contraste = part de l'image devant le vrai paysage
	if CAMERA then SI("S_CAMERA"..COTE_VTH, 0.5, 1.5, function()
		local teintes = {}
		for i = 0, 10 do teintes[i + 1] = {0.0067 * i, 0.098 * i, 0.023 * i} end
		-- MB_AVANT_IMAGE (Systems/boule.lua) : 0 miroir (caméra en panne), 1 vraie caméra, 2 elle démarre : rien
		SI("MB_AVANT_IMAGE", -0.5, 0.5, function() IMAGE_GRILLE("mirrors", CAMERA_BORDS, camera_uv, 12, 8, CDE.."ST_CTR", "VTH_ST_NIVEAU"..COTE_VTH, teintes) end)
		if CAMERA_AVANT.native then SI("MB_AVANT_IMAGE", 0.5, 1.5, function() IMAGE_GRILLE("mfd"..CAMERA_AVANT.toile, CAMERA_BORDS, camera_uv_native, 12, 8, CDE.."ST_CTR", "VTH_ST_NIVEAU"..COTE_VTH, teintes) end) end
	end) end
	-- horizon et échelle de tangage
	FENETRE(BORDS(-215, -250, 430, 480), function()
		REPERE(0, 0, {rot = {"S_ROULIS", 1}}, function() REPERE(0, 0, {dy = {"H_TANG", 1}}, function()
			for _, k in ipairs({-1, 1}) do RECT(V, k < 0 and -700 or 32, -0.8, 668, 1.6) end
		end) end)
	end)
	FENETRE(BORDS(-215, -150, 430, 295), function() -- entre l'arc de gîte et la radiosonde
		REPERE(0, 0, {rot = {"S_ROULIS", 1}}, function() REPERE(0, 0, {dy = {"H_TANG", 1}}, function()
			for _, k in ipairs({-1, 1}) do
				for a = -90, 90, 5 do if a ~= 0 then
					local y = -a * DEG
					if a > 0 then RECT(V, k < 0 and -72 or 30, y - 0.6, 42, 1.2)
					else for i = 0, 2 do RECT(V, (k < 0 and -72 or 30) + i * 15.5, y - 0.6, 11, 1.2) end end
					RECT(V, k * 72 - 0.6, a > 0 and y or y - 6, 1.2, 6)
					TEXTE(V, k * 76, y, 11, k < 0 and "d" or "g", tostring(math.abs(a)))
				end end
			end
			-- pente de 3 degrés pour l'approche
			SI("H_PENTE3", 0.5, 1.5, function() for i = 0, 5 do for _, k in ipairs({-1, 1}) do RECT(V, k * (26 + i * 9) - 2.5, 3 * DEG - 0.6, 5, 1.2) end end TEXTE(V, 84, 3 * DEG, 9, "g", "-3.0") end)
		end) end)
	end)
	-- piste synthétique : contour et axe de la vraie piste, posés sur le monde (calcul : efm/src/piste.h)
	SI("H_PISTE", 0.5, 1.5, function() for k = 1, 5 do TRAIT_MOBILE(V, "H_PI"..k, k == 5 and 0.9 or 1.6, GAIN_TRAIT) end end)
	-- axe de l'avion
	RECT(V, -14, -0.7, 9, 1.4) RECT(V, 5, -0.7, 9, 1.4) RECT(V, -0.7, -9, 1.4, 5)
	-- vecteur vitesse, accélération, écart de vitesse, directeur
	SI("E_VECTEUR", 0.5, 1.5, function() REPERE(0, 0, {dx = {"H_FPV_X", 1}, dy = {"H_FPV_Y", -1}}, function()
		CERCLE(V, 0, 0, 6, 1.4)
		RECT(V, -19, -0.7, 13, 1.4) RECT(V, 6, -0.7, 13, 1.4) RECT(V, -0.7, -14, 1.4, 8)
		REPERE(-22, 0, {dy = {"H_ACC", -1}}, function() LIGNES(V, {{-6, -4}, {0, 0}, {-6, 4}}, 1.4) end)
		SI("H_VIT_HAUT", 0.5, 1.5, function() FENETRE(BORDS(-18, -34, 3, 34), function() REPERE(-16.5, 0, {dy = {"H_VIT_ERR", -1}}, function() RECT(V, -1, 0, 2, 40) end) end) end)
		SI("H_VIT_BAS", 0.5, 1.5, function() FENETRE(BORDS(-18, 0, 3, 34), function() REPERE(-16.5, 0, {dy = {"H_VIT_ERR", -1}}, function() RECT(V, -1, -40, 2, 40) end) end) end)
	end) end)
	SI("S_FD", 0.5, 1.5, function() SI("E_VECTEUR", 0.5, 1.5, function() REPERE(0, 0, {dx = {"H_FD_X", 1}, dy = {"H_FD_Y", -1}}, function() CERCLE(V, 0, 0, 3, 1.4) end) end) end)
	-- le reste n'est pas posé sur le monde : centré sur l'axe de l'avion
	REPERE(0, 0, {}, function() K = 1.5
	-- gîte
	ARC(V, 0, 0, 104, -30, 30, 1.6)
	for _, a in ipairs({-30, -20, -10, 0, 10, 20, 30}) do local x1, y1 = POL(0, 0, 104, a) local x2, y2 = POL(0, 0, a % 30 == 0 and 111 or 108, a) TRAIT(V, x1, y1, x2, y2, 1.6) end
	FENETRE(BORDS(-80, -112, 160, 60), function() REPERE(0, 0, {rot = {"S_ROULIS", 1}}, function() LIGNES(V, {{0, -103}, {-5, -95}, {5, -95}}, 1.6, true) end) end)
	-- ruban de cap
	FENETRE(BORDS(-113, -146, 226, 26), function() REPERE(0, 0, {dx = {"H_CAP_RESTE10", 0.32}}, function()
		for i = -5, 5 do
			local x = i * 10 * DEG * 0.32
			RECT(V, x - 0.6, -128, 1.2, 7) RECT(V, x + 5 * DEG * 0.32 - 0.6, -125, 1.2, 4)
			VAL(V, x, -136, 12, "m", "%02.0f", "H_CAP_"..(i + 6))
		end
	end) end)
	LIGNES(V, {{0, -120}, {-4, -114}, {4, -114}}, 1.6, true)
	-- vitesse
	for _, z in ipairs({{-74, 61}, {13, 61}}) do FENETRE(BORDS(-206, z[1], 62, z[2]), function() REPERE(-150, 0, {dy = {"E_CAS", 1.6}}, function()
		for v = 40, 420, 10 do RECT(V, v % 20 == 0 and -8 or -5, -v * 1.6 - 0.6, v % 20 == 0 and 8 or 5, 1.2) end
		for v = 40, 420, 20 do TEXTE(V, -12, -v * 1.6, 12, "d", tostring(v)) end
	end) end) end
	RECT(V, -150.6, -74, 1.2, 148)
	CADRE(V, -204, -11, 48, 22, 1.4) LIGNES(V, {{-156, -5}, {-151, 0}, {-156, 5}}, 1.4) VAL(V, -159, 0, 16, "d", "%.0f", "S_CAS")
	-- mêmes repères que le PFD : vitesse choisie, vitesse mini (bande pleine), décrochage (pointillé), tendance à dix secondes
	FENETRE(BORDS(-151, -74, 16, 148), function()
		REPERE(-149, 0, {dy = {"E_SEL_VIT_Y", 0.32}}, function() LIGNES(V, {{0, 0}, {6, -5}, {11, -5}, {11, 5}, {6, 5}}, 1.4, true) end)
		SI("S_SOL_VOL", -0.5, 0.5, function()
			REPERE(-149, 0, {dy = {"E_VLS_Y", 0.32}}, function() RECT(V, 0, 0, 1.4, 200) RECT(V, 3.6, 0, 1.4, 200) RECT(V, 0, 0, 5, 1.4) end)
			REPERE(-149, 0, {dy = {"E_VSW_Y", 0.32}}, function() for i = 0, 24 do RECT(V, 0, 8 * i, 5, 4) end end)
		end)
	end)
	SI("E_TEND_HAUT", 0.5, 1.5, function() FENETRE(BORDS(-156, -74, 6, 62), function() REPERE(-153.5, 0, {dy = {"S_TEND", -1.6}}, function() RECT(V, -1, 0, 2, 200) end) end) end)
	SI("E_TEND_BAS", 0.5, 1.5, function() FENETRE(BORDS(-156, 12, 6, 62), function() REPERE(-153.5, 0, {dy = {"S_TEND", -1.6}}, function() RECT(V, -1, -200, 2, 200) end) end) end)
	SI("S_EN_MACH", -0.5, 0.5, function() VAL(V, -172, -89, 12, "m", "%.0f", "S_SEL_IAS") end) SI("S_EN_MACH", 0.5, 1.5, function() VAL(V, -172, -89, 12, "m", "M%.2f", "S_SEL_MACH") end)
	SI("S_MACH", 0.4, 2, function() VAL(V, -172, 84, 12, "m", "M %.2f", "S_MACH") end)
	VAL(V, -146, 99, 12, "g", "GS %.0f", "S_SOL") VAL(V, -146, 114, 12, "g", "TAS %.0f", "S_TAS") -- rentrés vers l'axe : le bas du verre est arrondi
	-- altitude
	for _, z in ipairs({{-74, 61}, {13, 61}}) do FENETRE(BORDS(144, z[1], 72, z[2]), function() REPERE(150, 0, {dy = {"E_ALT_RESTE", 0.16}}, function()
		for i = -8, 9 do RECT(V, 0, -i * 16 - 0.6, i % 2 == 0 and 8 or 5, 1.2) end
		for i = -3, 4 do VAL(V, 12, -i * 32, 12, "g", "%.0f", "E_ALT_"..(i + 4)) end
	end) end) end
	RECT(V, 149.4, -74, 1.2, 148)
	CADRE(V, 156, -11, 64, 22, 1.4) LIGNES(V, {{156, -5}, {151, 0}, {156, 5}}, 1.4) VAL(V, 217, 0, 16, "d", "%.0f", "E_ALT_10")
	FENETRE(BORDS(135, -74, 16, 148), function() REPERE(149, 0, {dy = {"E_SEL_ALT_Y", 0.381}}, function() LIGNES(V, {{0, 0}, {-6, -5}, {-11, -5}, {-11, 5}, {-6, 5}}, 1.4, true) end) end)
	VAL(V, 178, -89, 12, "m", "%.0f", "S_SEL_ALT")
	VAL(V, 131, 84, 12, "m", "VS %.0f", "E_VS_SIGNE")
	SI("S_STD", 0.5, 1.5, function() TEXTE(V, 131, 99, 12, "m", "STD") end) SI("S_STD", -0.5, 0.5, function() VAL(V, 131, 99, 12, "m", "%.0f hPa", "S_QNH") end)
	SI("S_RA_VU", 0.5, 1.5, function() VAL(V, 0, 143, 15, "m", "%.0f", "E_RA") end)
	SI("S_MINIMA_VU", 0.5, 1.5, function() TEXTE(V, 0, 109, 12, "m", "MINIMUMS") end)
	-- modes : même ordre que le PFD (gaz, latéral, pilote auto, vertical), centrés ; dessous, plus petits, les modes armés
	for i, p in ipairs({"S_FMA_AT", "S_FMA_LAT", false, "S_FMA_VER"}) do if p then VAL(V, i * 56 - 140, -158, 11, "m", "%s", p) end end
	SI("S_AP", 0.5, 1.5, function() TEXTE(V, 28, -158, 11, "m", "AP") end)
	VAL(V, -28, -147.5, 8, "m", "%s", "S_FMA_LAT_ARME") VAL(V, 84, -147.5, 8, "m", "%s", "S_FMA_VER_ARME")
	-- ILS
	SI("E_ILS", 0.5, 1.5, function()
		for _, d in ipairs({-46, -23, 23, 46}) do CERCLE(V, d, 126, 2.4, 1.3) CERCLE(V, 126, d, 2.4, 1.3) end
		RECT(V, -0.6, 121, 1.2, 10) RECT(V, 121, -0.6, 10, 1.2)
		REPERE(0, 126, {dx = {"E_LOC", 46}}, function() LIGNES(V, {{0, -5}, {5, 0}, {0, 5}, {-5, 0}}, 1.6, true) end)
		REPERE(126, 0, {dy = {"E_GS", 46}}, function() LIGNES(V, {{0, -5}, {5, 0}, {0, 5}, {-5, 0}}, 1.6, true) end)
	end)
	-- point suivant hors approche
	SI("E_ILS", -0.5, 0.5, function() SI("NAV_POINT", 0.5, 999, function() VAL(V, -100, 130, 12, "g", "%s", "NAV_NOM") VAL(V, 100, 130, 12, "d", "%.1f NM", "NAV_DIST") end) end)
	-- décollage
	SI("S_VVUES", 0.5, 1.5, function() VAL(V, -84, 84, 11, "g", "V1 %.0f", "S_V1") VAL(V, -84, 99, 11, "g", "VR %.0f", "S_VR") VAL(V, -84, 114, 11, "g", "V2 %.0f", "S_V2") end)
	-- alarmes
	SI("E_DECRO", 0.5, 1.5, function() TEXTE(V, 0, 40, 24, "m", "STALL") end)
	SI("S_AP_ALERTE", 0.5, 1.5, function() CADRE(V, -36, -91, 72, 22, 1.4) TEXTE(V, 0, -80, 15, "m", "AP OFF") end)
	SI("S_PROT", 1.5, 3.5, function() CADRE(V, -103, 57, 206, 20, 1.4) TEXTE(V, 0, 67, 12, "m", "LOW SPEED - ADD THRUST") end) -- le pilote auto baisse le nez : à toi de pousser
	SI("S_ALARME_ROUGE", 0.5, 1.5, function() TEXTE(V, 0, 84, 16, "m", "WARNING") end)
	vider() K = 1 end)
end) end)
