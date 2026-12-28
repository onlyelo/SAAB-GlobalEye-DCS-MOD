-- Horizon artificiel (ADI) : fond, échelle de tangage, arc de gîte, directeur de vol, maquette et vecteur vitesse. Écrans de vol (pfd.lua) et page TERRAIN (systemes.lua).
-- Après Ecrans/briques.lua, dans une fenêtre. o : x, y (centre, pixels), rayon de l'arc de gîte, px (pixels par degré), bas (hauteur de l'échelle), cote ("_G", "_D"), fond (paramètre : 1, relief ; nil : toujours)
dofile(LockOn_Options.script_path.."Ecrans/relief_dessin.lua")
function ADI(o)
	local CX, CY, RG, PX, COTE = o.x, o.y, o.rayon, o.px, o.cote
	local PXR = math.deg(PX) -- pixels par radian
	REPERE(CX, CY, {rot = {"S_ROULIS", 1}}, function()
		REPERE(0, 0, {dy = {"E_TANG", PXR}}, function()
			RECT("svs_ciel", -1400, -1900, 2800, 1900)
		end)
	end)
	-- vision synthétique : montagnes (Systems/relief.lua, efm/src/relief.h), une barre et un trait de crête par secteur de 2 degrés
	REPERE(CX, CY, {}, function() for j = 0, 45 do TRAIT_MOBILE("svs_mont", "E_RB"..j, 2.1 * PX, K) SEGMENT("svs_mont", "E_RS"..j, "E_RL"..j, "E_RL"..(j + 1), 1.2 * PX, K) end end)
	REPERE(CX, CY, {rot = {"S_ROULIS", 1}}, function()
		REPERE(0, 0, {dy = {"E_TANG", PXR}}, function()
			RECT("svs_1", -1400, 0, 2800, 32) RECT("svs_2", -1400, 32, 2800, 64) RECT("svs_3", -1400, 96, 2800, 130) RECT("svs_4", -1400, 226, 2800, 1700)
			if o.fond then SI(o.fond, 0.5, 1.5, function() RELIEF_HORIZON(PXR) end) else RELIEF_HORIZON(PXR) end -- vrai relief du jeu, au choix du pilote
			RECT("blanc", -1400, -2, 2800, 4)
			REPERE(0, 0, {dx = {"H_CAP_RESTE10", PXR / 1000}}, function() for i = -4, 5 do -- cap gradué sur l'horizon
				local x = i * 10 * PX
				RECT("blanc", x - 1.5, -12, 3, 12) RECT("blanc", x + 5 * PX - 1.5, -8, 3, 8)
				VAL("blanc", x, -26, 24, "m", "%02.0f", "H_CAP_"..(i + 6))
			end end)
		end)
	end)
	-- échelle de tangage, coupée autour du centre
	FENETRE(BORDS(CX - 200, CY - RG + 44, 400, o.bas), function()
		REPERE(CX, CY, {rot = {"S_ROULIS", 1}}, function()
			REPERE(0, 0, {dy = {"E_TANG", PXR}}, function()
				for a = -90, 90, 2.5 do if a ~= 0 and (math.abs(a) <= 30 or a % 5 == 0) then -- deux branches ; en pointillé sous l'horizon
					local y, l = -a * PX, a % 5 == 0 and 60 or 38
					for _, k in ipairs({-1, 1}) do
						if a > 0 then RECT("blanc", k < 0 and -56 - l or 56, y - 1.5, l, 3)
						else for i = 0, 2 do RECT("blanc", (k < 0 and -56 - l or 56) + i * l * 0.38, y - 1.5, l * 0.24, 3) end end
						if a % 5 == 0 then RECT("blanc", k * (56 + l) - 1.5, a > 0 and y or y - 11, 3, 11) end
					end
				end end
				for a = 40, 80, 20 do -- chevrons : retour vers l'horizon
					for _, s in ipairs({-1, 1}) do
						local y = -s * a * PX
						LIGNES("rouge", {{-60, y - s * 60}, {0, y}, {60, y - s * 60}}, 8)
					end
				end
				for a = -90, 90, 5 do if a ~= 0 then
					for _, k in ipairs({-1, 1}) do TEXTE("blanc", k * 126, -a * PX, 27, k < 0 and "d" or "g", tostring(math.abs(a))) end
				end end
			end)
		end)
	end)
	-- arc de gîte fixe, index mobile et bille
	for _, a in ipairs({-60, -45, -30, -20, -10, 10, 20, 30, 45, 60}) do
		local x1, y1 = POL(CX, CY, RG, a) local x2, y2 = POL(CX, CY, RG + (a % 30 == 0 and 24 or 12), a)
		TRAIT("blanc", x1, y1, x2, y2, 6)
	end
	LIGNES("blanc", {{CX, CY - RG - 1}, {CX - 14, CY - RG - 24}, {CX + 14, CY - RG - 24}}, 4, true)
	REPERE(CX, CY, {rot = {"S_ROULIS", 1}}, function()
		SI("E_GITE_FORTE", -0.5, 0.5, function() POLY("blanc", {{0, 3 - RG}, {-15, 28 - RG}, {15, 28 - RG}}) end)
		SI("E_GITE_FORTE", 0.5, 1.5, function() POLY("ambre", {{0, 3 - RG}, {-15, 28 - RG}, {15, 28 - RG}}) end)
		REPERE(0, 0, {dx = {"S_BILLE", 34}}, function() RECT("blanc", -16, 33 - RG, 32, 8) end)
	end)
	-- directeur de vol
	SI("S_FD"..COTE, 0.5, 1.5, function() SI("E_VECTEUR", -0.5, 0.5, function() -- à l'arrêt : croix ; en vol : anneau à rejoindre avec le vecteur vitesse
		REPERE(CX, CY, {dy = {"E_FD_Y", 1}}, function() RECT("mag", -130, -3, 260, 6) end)
		REPERE(CX, CY, {dx = {"E_FD_X", 1}}, function() RECT("mag", -3, -120, 6, 240) end)
	end) end)
	-- maquette
	for _, k in ipairs({-1, 1}) do
		POLY("blanc", {{CX + k * 130, CY - 7}, {CX + k * 58, CY - 7}, {CX + k * 58, CY + 7}, {CX + k * 130, CY + 7}}) POLY("blanc", {{CX + k * 72, CY - 7}, {CX + k * 58, CY - 7}, {CX + k * 58, CY + 20}, {CX + k * 72, CY + 20}})
		POLY("noir", {{CX + k * 126, CY - 3}, {CX + k * 62, CY - 3}, {CX + k * 62, CY + 3}, {CX + k * 126, CY + 3}}) POLY("noir", {{CX + k * 68, CY - 3}, {CX + k * 62, CY - 3}, {CX + k * 62, CY + 16}, {CX + k * 68, CY + 16}})
	end
	RECT("blanc", CX - 7, CY - 7, 14, 14) RECT("noir", CX - 3, CY - 3, 6, 6)
	-- vecteur vitesse, son chevron d'accélération et l'anneau du directeur de vol
	SI("E_VECTEUR", 0.5, 1.5, function()
		REPERE(CX, CY, {dx = {"E_FPV_X", 1}, dy = {"E_FPV_Y", 1}}, function()
			CERCLE("noir", 0, 0, 18, 9)
			CERCLE("vert", 0, 0, 18, 5)
			RECT("vert", -52, -2.5, 34, 5) RECT("vert", 18, -2.5, 34, 5) RECT("vert", -2.5, -38, 5, 20)
			REPERE(-66, 0, {dy = {"H_ACC", -PXR / 1000}}, function() LIGNES("vert", {{-14, -14}, {0, 0}, {-14, 14}}, 5) end)
		end)
		SI("S_FD"..COTE, 0.5, 1.5, function() REPERE(CX, CY, {dx = {"H_FD_X", PXR / 1000}, dy = {"H_FD_Y", -PXR / 1000}}, function() CERCLE("mag", 0, 0, 10, 6) end) end)
	end)
end
