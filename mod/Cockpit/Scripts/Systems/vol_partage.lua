-- Valeurs de vol chez le copilote : horizon, vitesse, altitude, cap, VTH, aiguilles des moteurs. Chargé par Systems/reseau.lua.
-- La place 1 les envoie à part (message W), dix fois par seconde et avant tout le reste ; ici elles glissent d'une valeur à la suivante, à chaque passage.
-- Les bandes et les rouleaux de chiffres sont recalculés sur place depuis la valeur lissée, avec les formules de efm/src/affichage.h : ils ne sautent pas.
-- Assiette, inclinaison et cap : le jeu les donne aussi à cette place, sans retard. Ils sont pris là tant qu'ils disent la même chose que la place 1.
local GLISSE = {"E_TANG", "S_ALT", "E_CAS", "S_CAS", "S_MACH", "S_TAS", "S_SOL", "S_RA", "S_TEND", "S_BILLE", "S_ISIS_TANG",
	"E_SEL_VIT_Y", "E_SEL_ALT_Y", "E_VLS_Y", "E_VMO_Y", "E_VSW_Y", "E_V1_Y", "E_VR_Y", "E_V2_Y", "E_VREF_Y", "E_VS_Y", "E_FD_X", "E_FD_Y", "E_FPV_X", "E_FPV_Y", "E_LOC", "E_GS", "E_CDI",
	"H_FPV_X", "H_FPV_Y", "H_FD_X", "H_FD_Y", "H_ACC", "H_VIT_ERR", "H_INC_ROT", "E_N1_G", "E_N1_D", "E_ITT_G", "E_ITT_D", "E_N1C_G", "E_N1C_D"}
local TOURNE = {"S_ROULIS", "S_CAP", "NAV_CAP", "S_ISIS_ROULIS", "E_BUG_CAP", "E_CDI_ROT", "E_ROUTE_SOL"} -- radians : par le plus court chemin
local SAUTE = {"E_RA", "E_VS_TXT", "E_VS_SIGNE", "E_VS_SENS", "E_VS_GRAND", "E_SEL_MACH100", "E_TEND_HAUT", "E_TEND_BAS", "E_CAS_ETAT", "H_VIT_HAUT", "H_VIT_BAS", "H_FPV_LIM", "H_BUG_CAP", "S_ISIS_ALT", "S_TAS_KMH", "S_SOL_KMH", "E_ILS_NM", "H_PISTE", "H_INC", "H_VFE", "H_VFE_VU"}
for k = 1, 5 do SAUTE[#SAUTE + 1] = "H_PI"..k for _, c in ipairs({"X1", "Y1", "X2", "Y2"}) do GLISSE[#GLISSE + 1] = "H_PI"..k..c end end
local CALCULE = {"H_TANG", "S_TANG", "S_CAP_DEG", "E_CAP", "E_CAS_DIZ", "E_CAS_UNI", "E_ALT_RESTE", "E_ALT_CENT", "E_ALT_DIZ", "E_ALT_10", "H_CAP_RESTE", "H_CAP_RESTE10", "H_VIT_RESTE", "H_ALT_RESTE", "H_INC_T"}
for i = 1, 8 do CALCULE[#CALCULE + 1] = "E_ALT_"..i end
for i = 1, 11 do CALCULE[#CALCULE + 1] = "H_CAP_"..i CALCULE[#CALCULE + 1] = "H_VIT_"..i end
for i = 1, 4 do CALCULE[#CALCULE + 1] = "H_ALT_"..i end

local PERIODE, TOUR = 0.1, 2 * math.pi
local floor, abs, deg, rad = math.floor, math.abs, math.deg, math.rad
local function ecart(a) return (a + math.pi) % TOUR - math.pi end

return function(LISTE, taille)
	local M, rang, L = {rang = {}, ecran = {}}, {}, {} -- M.rang : valeurs tenues ici ; M.ecran : celles que seuls les écrans des pilotes montrent
	for i, n in ipairs(LISTE) do rang[n] = i end
	for genre, noms in ipairs({GLISSE, TOURNE, SAUTE}) do
		for _, n in ipairs(noms) do if rang[n] then L[#L + 1] = {nom = n, genre = genre, p = get_param_handle(n), format = genre == 2 and "%.5f" or "%.6g"} end end
	end
	for _, noms in ipairs({GLISSE, TOURNE, SAUTE, CALCULE}) do
		for _, n in ipairs(noms) do if rang[n] then M.rang[rang[n]] = true if n:find("^[EH]_") then M.ecran[rang[n]] = true end end end
	end
	local C = {} for _, n in ipairs(CALCULE) do C[n] = get_param_handle(n) end
	local X = {} for _, e in ipairs(L) do X[e.nom] = e end

	-- ---- place 1 : le texte du prochain message, ou nil. Une valeur changée part deux fois de suite, et tout repart en deux secondes : un message perdu ne se voit pas.
	local t_envoi, n, debut = 0, 0, 0
	function M.composer(dt)
		t_envoi = t_envoi + dt
		if t_envoi < PERIODE - 0.001 then return end
		t_envoi, n = 0, n + 1
		local lot, long, avant, k = {}, 0, -1, debut
		for _ = 1, #L do
			k = k % #L + 1
			local e = L[k]
			local v = tonumber(e.p:get()) or 0
			local t = v == 0 and "0" or string.format(e.format, v)
			if t ~= e.dit then e.reste = 2 end
			if (e.reste or 0) > 0 or (n + k) % 20 == 0 then
				local x = k == avant + 1 and t or k.."="..t
				if long + #x + 1 > taille then break end
				lot[#lot + 1], long, avant, e.dit, e.reste, debut = x, long + #x + 1, k, t, (e.reste or 1) - 1, k
			end
		end
		return #lot > 0 and n.."|"..table.concat(lot, ";") or nil
	end

	-- ---- copilote
	local base = get_base_data and get_base_data()
	local temps, dernier, recu_t, pas = 0, 0, -99, PERIODE
	local LOCAL = { -- ce que le jeu donne ici ; bon : accords de suite avec la place 1
		{nom = "E_TANG", lire = "getPitch", sens = 1}, {nom = "S_ROULIS", lire = "getRoll", sens = 1},
		{nom = "S_CAP", lire = "getHeading", sens = -1, cale = true}, {nom = "NAV_CAP", lire = "getHeading", sens = -1, cale = true}}
	for _, l in ipairs(LOCAL) do l.passe, l.bon, l.biais = {}, 0, nil if X[l.nom] then X[l.nom].ici = l end end
	local function lire_ici(l) local ok, v = pcall(base[l.lire]) return ok and tonumber(v) and l.sens * v or nil end
	-- la valeur reçue a un peu de retard : on la cherche dans ce que le jeu disait ici depuis 0,7 s
	local retard = 6 -- en passages : trouvé sur l'assiette et l'inclinaison quand elles bougent, il sert à caler les caps (nord magnétique, nord de la grille)
	local function comparer(l, v)
		local mieux, rg, bas, haut
		if l.cale then
			local h = l.passe[math.floor(retard + 0.5)]
			mieux = h and ecart(v - h - (l.biais or 0))
			if h and not l.biais then l.biais = mieux return end
		else
			for k, h in ipairs(l.passe) do
				local d = ecart(v - h) if not mieux or abs(d) < abs(mieux) then mieux, rg = d, k end
				bas, haut = math.min(bas or h, h), math.max(haut or h, h)
			end
			if rg and haut - bas > 0.03 and abs(mieux) < 0.01 then retard = retard + (rg - retard) * 0.05 end
		end
		if not mieux then l.bon = 0 return end
		if abs(mieux) < (l.cale and 0.03 or 0.012) then l.bon = math.min(20, l.bon + 1) if l.cale then l.biais = l.biais + mieux * 0.05 end
		else l.bon = math.max(0, math.min(l.bon, 14) - 3) if l.bon == 0 then l.biais = nil end end
	end
	function M.recevoir(num, reste, valeur) -- valeur : lecture vérifiée d'un nombre (Systems/reseau.lua)
		if num <= dernier and temps - recu_t < 3 then return end
		if temps - recu_t < 1 then pas = pas + (math.max(0.05, math.min(0.4, temps - recu_t)) - pas) * 0.15 end
		dernier, recu_t = num, temps
		local k = 0
		for t in reste:gmatch("[^;]+") do
			local r, x = t:match("^(%d+)=(.*)$")
			k = r and tonumber(r) or k + 1
			local e, v = L[k], valeur(x or t)
			if e and type(v) == "number" then
				e.cible = v
				if e.genre == 3 or not e.vu then e.vu = v e.p:set(v) end
			end
		end
		for _, e in ipairs(L) do if e.vu and e.genre < 3 then
			e.vitesse = (e.genre == 2 and ecart(e.cible - e.vu) or e.cible - e.vu) / (pas * 1.15) -- un rien plus lent que le rythme des messages : pas d'arrêt entre deux
			if e.ici and base then comparer(e.ici, e.cible) end
		end end
	end
	function M.tient(i) return M.rang[i] and temps - recu_t < 1.5 or false end
	function M.oublier() dernier, recu_t = 0, -99 for _, e in ipairs(L) do e.vu, e.cible, e.vitesse = nil, nil, nil end end
	local function valeur_de(nom) return X[nom] and X[nom].vu end
	local function bandes()
		local alt, cas, cap, tang = valeur_de("S_ALT"), valeur_de("E_CAS"), valeur_de("S_CAP"), valeur_de("E_TANG")
		if tang then C.H_TANG:set(tang * 1000) C.S_TANG:set(tang) end
		if alt then
			local b, c = floor(alt / 200) * 200, floor(alt / 100)
			C.E_ALT_RESTE:set(alt - b) C.E_ALT_CENT:set(c) C.E_ALT_DIZ:set((alt - c * 100) / 20) C.E_ALT_10:set(floor(alt / 10 + 0.5) * 10)
			for i = 1, 8 do C["E_ALT_"..i]:set(b + (i - 4) * 200) end
			local a = floor(alt / 500) * 500
			C.H_ALT_RESTE:set(alt - a) for i = 1, 4 do C["H_ALT_"..i]:set(a + (i - 2) * 500) end
		end
		if cas then
			local b = floor(cas / 10) * 10
			C.H_VIT_RESTE:set(cas - b) for i = 1, 11 do local v = b + (i - 6) * 10 C["H_VIT_"..i]:set(v < 30 and " " or string.format("%.0f", v)) end
		end
		local inc = valeur_de("H_INC_ROT")
		if inc then inc = -deg(inc) / 90 C.H_INC_T:set(inc >= 1 and "1.00" or string.format(".%02d", floor(math.max(0, inc) * 100 + 0.001))) end
		if cas and cas > 40 then C.E_CAS_DIZ:set(floor(cas / 10)) C.E_CAS_UNI:set(cas % 10) end
		if cap then
			local d = deg(cap) % 360
			local b, r = floor(d / 10) * 10, floor(d + 0.5) % 360
			C.S_CAP_DEG:set(d) C.E_CAP:set(r < 1 and 360 or r) C.H_CAP_RESTE:set(-rad(d % 5) * 1000) C.H_CAP_RESTE10:set(-rad(d - b) * 1000)
			for i = 1, 11 do local v = (b + (i - 6) * 10) % 360 C["H_CAP_"..i]:set(v < 1 and 36 or v / 10) end
		end
	end
	-- montagnes de la vision synthétique : cherchées et dessinées sur place, rien ne passe par le réseau
	local cretes, vue = dofile(LockOn_Options.script_path.."Systems/relief.lua"), dofile(LockOn_Options.script_path.."Systems/relief_vue.lua")
	local function relief()
		local ok, x, alt, z = pcall(base.getSelfCoordinates)
		local ok2, h = pcall(base.getHeading)
		if not ok or not ok2 or not tonumber(x) or not tonumber(z) or not tonumber(h) then return end
		local c = (360 - deg(h)) % 360
		cretes(x, alt, z, c) vue(x, alt, z, c)
	end
	function M.avancer(dt)
		temps = temps + dt
		if base then for _, l in ipairs(LOCAL) do
			l.ici = lire_ici(l)
			if l.ici then table.insert(l.passe, 1, l.ici) l.passe[29] = nil end
		end end
		if temps - recu_t > 1.5 then return end
		for _, e in ipairs(L) do if e.vu and e.genre < 3 then
			local l, reste = e.ici, e.genre == 2 and ecart(e.cible - e.vu) or e.cible - e.vu
			if l and l.ici and l.bon >= 10 then
				local v = l.ici + (l.biais or 0)
				if l.cale then v = v % TOUR end
				l.fondu = math.min(1, (l.fondu or 0) + dt * 2) -- d'une source à l'autre en une demi-seconde
				local d = ecart(v - e.vu) e.vu = l.fondu < 1 and e.vu + d * l.fondu or v e.p:set(e.vu)
			elseif reste ~= 0 then
				if l then l.fondu = 0 end
				local p = (e.vitesse or 0) * dt
				if abs(p) >= abs(reste) or abs(reste) < 1e-7 then e.vu = e.cible else e.vu = e.vu + p end
				if e.nom:find("CAP$") and e.genre == 2 and not e.nom:find("BUG") then e.vu = e.vu % TOUR end
				e.p:set(e.vu)
			end
		end end
		bandes()
		if base then relief() end
	end
	function M.bilan() local t = {} for _, l in ipairs(LOCAL) do t[#t + 1] = l.nom.."="..(l.bon >= 10 and "jeu" or "place 1") end return string.format("messages toutes les %.2f s ; ", pas)..table.concat(t, ", ") end
	return M
end
