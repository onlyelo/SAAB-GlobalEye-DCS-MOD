-- Points de la route et points marqués montrés dans l'image de la caméra (page EO). Chargé par Systems/operateurs.lua, qui lui prête ses fonctions (table O).
-- Partagés, écrits par Systems/navigation.lua à la place 1 : RTC1 à 8 (0 rien, 1 point, 2 point visé par l'avion), RTCk_X, RTCk_Z (grille du jeu), RTCk_NOM.
-- Dessinés par Ecrans/operateur.lua : EOPi_Rk, EOPi_RkX, EOPi_RkY (comme sur la carte) et EOPi_RTk (texte) ; EOPi_Mk pour les marques.
return function(O)
	local M = {PRES = 60000, BORD = 45} -- au-delà de PRES mètres, le relief n'est pas lu : trop lent ; BORD : pixels gardés libres pour le nom
	local ok, Terrain = pcall(require, "terrain")
	local GetHeight = ok and type(Terrain) == "table" and Terrain.GetHeight
	local sols = {} -- hauteur du sol sous chaque point, lue une seule fois
	local function sol(cle, x, z, loin)
		local s = sols[cle]
		if s and s.x == x and s.z == z then return s.y end
		if not GetHeight or loin > M.PRES then return 0 end
		local bon, y = pcall(GetHeight, x, z)
		sols[cle] = {x = x, z = z, y = bon and tonumber(y) or 0}
		return sols[cle].y
	end
	local function place(cle, gx, gz, i, avion_x, avion_z)
		local e, n = O.vers_vrai(gx - avion_x, gz - avion_z)
		local p = O.en_piste(e, n)
		p.ALT = sol(cle, gx, gz, p.dist * 1852) * 3.28084
		local x, y = O.placer(p, 4, 1, nil, i)
		if x and math.abs(x + O.OP.cx - O.OP.image.x) < O.OP.image.l - M.BORD then return x, y, p.dist end
	end
	function M.montrer(i)
		local E, x0, z0 = "EOP"..i.."_", O.ici()
		local lire, mettre = O.lire_param, O.mettre
		for k = 1, O.OP.points do
			local etat, x, y, d = lire("RTC"..k), nil, nil, nil
			if etat > 0 then x, y, d = place("R"..k, lire("RTC"..k.."_X"), lire("RTC"..k.."_Z"), i, x0, z0) end
			mettre(E.."R"..k, x and etat or 0)
			if x then mettre(E.."R"..k.."X", x) mettre(E.."R"..k.."Y", y) mettre(E.."RT"..k, string.format("%s  %.0f NM", O.texte(O.h("RTC"..k.."_NOM"):get(), 11), d)) end
		end
		for k = 1, O.OP.marques do
			local x, y
			if lire("MRQ"..k) > 0.5 then x, y = place("M"..k, lire("MRQ"..k.."_X"), lire("MRQ"..k.."_Z"), i, x0, z0) end
			mettre(E.."M"..k, x and 1 or 0)
			if x then mettre(E.."M"..k.."X", x) mettre(E.."M"..k.."Y", y) end
		end
	end
	return M
end
