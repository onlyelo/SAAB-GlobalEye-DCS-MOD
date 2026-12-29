-- Clics dans les écrans avant : fenêtres, choix de ce qu'elles montrent, éclat, menu des pages, portée de la carte. Chargé par Systems/ecrans.lua, qui lui prête ses fonctions (table O).
-- Zones : scripts/edm/ecran_clic.py, PTR_EA_<écran>_<zone>, envoyées par T_FACE_CLIC (rang / 2000, rang = (écran - 1) x 340 + zone). Partagés : FEN_*, ECL_* (éclat de 0,2 à 1).
return function(O)
	local F = dofile(LockOn_Options.script_path.."Ecrans/reglages_fenetres.lua")
	local h, M, NM = get_param_handle, {}, 1852
	local ZONES = F.COLONNES * F.RANGEES
	for e, w in ipairs(F.ECRANS) do h("FEN_"..e):set(0) h("ECL_"..e):set(1) for n, v in ipairs(w.defaut) do h("FEN_"..e.."_"..n):set(v) end end
	h("PFD_FOND_1"):set(0) h("PFD_FOND_3"):set(0) -- fond de l'horizon artificiel, un choix par pilote : 0 couleurs unies, 1 relief
	h("FEN_PN"):set(0)
	for i = 1, F.PISTES do h("FEN_P"..i):set(0) h("FEN_PT"..i):set("-") end
	local function eclat(e, s) local p = h("ECL_"..e) p:set(math.max(0.2, math.min(1, math.floor((p:get() + s * 0.1) * 10 + 0.5) / 10))) end
	local function geste(e, g)
		local d = h("FEN_"..e)
		if g == "BRT-" then eclat(e, -1) elseif g == "BRT+" then eclat(e, 1)
		elseif g == "SPLIT" then d:set((d:get() + 1) % (#F.ECRANS[e] + 1))
		elseif g == "1/2" then d:set(2)
		elseif g == "FULL" then d:set(0)
		elseif g == "FOND" then O.fond()
		elseif g == "ZOOM +" then O.portee(-1) elseif g == "ZOOM -" then O.portee(1)
		elseif g == "3D" then local p = h("PFD_FOND_"..e) p:set(1 - p:get())
		elseif g == "MENU" then O.menu() elseif g == "MAP" then O.aller(16) end
	end
	local function dans(b, x, y) return x >= b.x and x < b.x + b.l and y >= b.y and y < b.y + b.h end
	-- une zone touche un bouton si elle en couvre une bonne part : les boutons ne tombent pas tous juste sur la grille
	local function touche(b, x, y)
		local a = math.min(b.x + b.l, x + F.PAS_X / 2) - math.max(b.x, x - F.PAS_X / 2)
		local c = math.min(b.y + b.h, y + F.PAS_Y / 2) - math.max(b.y, y - F.PAS_Y / 2)
		return a > 0 and c > 8 and a * c or 0
	end
	-- bouton d'un titre {nom, début, fin} que la zone couvre le plus
	local function du_titre(liste, x)
		local mieux, choix = 0, nil
		for _, b in ipairs(liste) do
			local a = math.min(b[3], x + F.PAS_X / 2) - math.max(b[2], x - F.PAS_X / 2)
			if a > mieux then mieux, choix = a, b[1] end
		end
		return choix
	end
	local avant = {} -- ce que la fenêtre montrait avant d'ouvrir la liste
	local function fenetre(e, q, x, y)
		local n, fx, fy, l, haut, ht = unpack(q)
		local p, v = h("FEN_"..e.."_"..n), nil
		v = p:get()
		x, y = x - fx, y - fy
		if v > 0.5 then
			local carte = v >= F.CARTE
			local portee, zoom = carte and x > l - 200, carte and x > l - 2 * F.FOND.milieu and y >= ht + F.FOND.y2 and y < ht + F.FOND.y3
			if zoom then return O.portee(x > l - F.FOND.milieu and -1 or 1) end
			if y >= ht and (portee or y - F.PAS_Y / 2 > ht - 8) then -- en haut à droite de la carte RANGE, et le fond dessous
				if portee then if y < ht + F.FOND.y1 then O.portee(0) elseif y < ht + F.FOND.y2 then O.fond() end end
				return
			end
			local t = q.titre or 0
			local liste = {{"<", 0, F.FLECHE}, {">", l - F.FLECHE, l}, {"LISTE", t > 0 and F.TITRE[1][3] or F.FLECHE, t > 1 and F.TITRE[2][2] or l - F.FLECHE}}
			for i = 1, t do liste[#liste + 1] = F.TITRE[i] end
			local g = du_titre(liste, x)
			if g == "FULL" or g == "SPLIT" then return geste(e, g) end
			if g == "<" then p:set((v - 2) % F.nombre(q) + 1) elseif g == ">" then p:set(v % F.nombre(q) + 1)
			else avant[e * 10 + n] = v p:set(0) end
			return
		end
		if y < ht then
			local g = du_titre(F.choix(l), x)
			if g == "BACK" or g == "FULL" then p:set(avant[e * 10 + n] or F.ECRANS[e].defaut[n]) end
			if g and g ~= "BACK" then geste(e, g) end
			return
		end
		local nr = F.rangees(q)
		local k = math.min(nr - 1, math.floor((y - ht) / ((haut - ht - 8) / nr))) + (x > l / 2 and nr + 1 or 1)
		if k <= F.nombre(q) then p:set(k) end
	end
	function M.clic(rang)
		if rang < 1 or rang > 4 * ZONES then return end
		local e, z = math.floor((rang - 1) / ZONES) + 1, (rang - 1) % ZONES
		local x, y = (z % F.COLONNES + 0.5) * F.PAS_X, (math.floor(z / F.COLONNES) + 0.5) * F.PAS_Y
		x, y = F.vers_image(e, x, y)
		if h("ALIM_ECRAN_"..e):get() < 0.5 or e ~= 2 and h("VUE_ECRAN_"..e):get() > 0.5 then return end -- éteint, ou en secours d'un autre
		local d, page = h("FEN_"..e):get(), e == 4 and (O.page() == 0 and 0 or 1) or nil
		if e == 4 and O.menu_ouvert() then
			local m = F.MENU
			local c, r = math.floor((x - m.x) / m.l), math.floor((y - m.y) / m.h)
			if c >= 0 and c < 3 and r >= 0 and r < m.rangees then O.aller(c * m.rangees + r + 1) else O.menu() end
			return
		end
		local mieux, choix = 0, nil
		for _, b in ipairs(F.BOUTONS) do if b.e == e and (b.d == nil or b.d == d) and b.p == page then
			local a = touche(b, x, y)
			if a > mieux then mieux, choix = a, b end
		end end
		if choix then geste(e, choix.geste) return end
		if page == 1 then return end
		if e == 4 and d < 2 and dans({x = F.PORTEE.x, y = 0, l = F.PORTEE.l, h = F.PORTEE.h}, x, y) then O.portee(0) return end
		local f
		mieux = 0
		for _, q in ipairs(F.ECRANS[e][d] or {}) do
			local a = touche({x = q[2], y = q[3], l = q[4], h = q[5]}, x, y)
			if a > mieux then mieux, f = a, q end
		end
		if f then fenetre(e, f, x, y) end
	end
	function M.molette(s) if O.page() == 0 and (h("FEN_4"):get() < 1.5 or h("FEN_4"):get() > 2.5 and h("FEN_4_7"):get() >= F.CARTE) and h("ALIM_ECRAN_4"):get() > 0.5 then O.portee(s) end end
	-- AIR PICTURE : les pistes les plus proches, ennemies et inconnues d'abord
	local RANG = {[3] = 0, [1] = 1, [2] = 2, [4] = 2}
	local reste = 0
	function M.temps(dt)
		reste = reste - dt
		if reste > 0 then return end
		reste = 1
		local l = {}
		for k = 1, 32 do
			local id = h("PST"..k.."_ID"):get()
			if id >= 1 and h("PST"..k.."_CAT"):get() == 1 then
				local x, y = h("PST"..k.."_X"):get(), h("PST"..k.."_Y"):get()
				id = math.min(4, math.floor(id))
				l[#l + 1] = {k = k, id = id, d = math.sqrt(x * x + y * y), c = math.deg(math.atan2(x, y)), r = RANG[id]}
			end
		end
		table.sort(l, function(a, b) if a.r ~= b.r then return a.r < b.r end if a.d ~= b.d then return a.d < b.d end return a.k < b.k end)
		h("FEN_PN"):set(#l)
		local ecart = math.deg(h("NAV_CAP"):get()) - h("PST_CAP"):get() -- cap lu moins cap vrai : le relèvement se lit comme sur la rose
		for i = 1, F.PISTES do
			local p = l[i]
			h("FEN_P"..i):set(p and p.id or 0)
			if p then
				local nom = tostring(h("PST"..p.k.."_NOM"):get()):upper():gsub("FA%-18C?_HORNET", "F/A-18"):gsub("[_ ]+", "-"):sub(1, 8):gsub("%-$", "") -- court : la fenêtre étroite n'a que 8 lettres de place
				h("FEN_PT"..i):set(nom:find("%S") and nom or "UNK")
				local c = math.floor(p.c + ecart + 0.5) % 360
				h("FEN_PC"..i):set(c == 0 and 360 or c) h("FEN_PD"..i):set(p.d / NM) h("FEN_PA"..i):set(h("PST"..p.k.."_ALT"):get() / 100)
			end
		end
	end
	return M
end
