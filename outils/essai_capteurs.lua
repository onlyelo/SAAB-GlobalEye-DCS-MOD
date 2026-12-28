-- Essai des capteurs sans le jeu : monde simulé autour du GlobalEye. "G:/DCS World/bin/luae.exe" outils/essai_capteurs.lua
-- Trois montages : objets donnés directement, faux radar du jeu (paramètres RADAR_CONTACT_xx, RWR_CONTACT_xx), objets d'essai de reglages_capteurs.lua.
local S = "mod/Cockpit/Scripts/"
local NM, essais, fautes = 1852, 0, 0
local function voir(titre, oui, lu) essais = essais + 1 if not oui then fautes = fautes + 1 end print((oui and "ok    " or "FAUTE ")..titre..(oui and "" or " : "..tostring(lu))) end
local function proche(titre, lu, attendu, marge) voir(titre, type(lu) == "number" and math.abs(lu - attendu) <= marge, tostring(lu).." au lieu de "..attendu) end

local function monde(o) -- o : objets, montage ("direct", "jeu", "essai"), montagne (x de sa crête), convergence
	local E, P, D = setmetatable({}, {__index = _G}), {}, {}
	E.moi = {x = 0, z = 0, alt = 9000, cap = 0, v = 0, tangage = 0, roulis = 0}
	E.P, E.objets, E.temps, E.journal = P, o.objets or {}, 0, {}
	E.LockOn_Options = {script_path = S, common_script_path = ""}
	E.get_param_handle = function(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[n] end
	E.dofile = function(f) local c = assert(loadfile(f)) setfenv(c, E) local a, b = c() if f:find("reglages_capteurs") then E.PASSERELLE.port_laser = 10316 E.PASSERELLE.port, E.PASSERELLE.marche = 10319, o.passerelle or false for k, v in pairs(o.reglages or {}) do E[k] = v end end return a, b end
	E.make_default_activity = function() end
	E.GetSelf = function() return D end
	E.log = {INFO = 1, write = function(_, _, l) E.journal[#E.journal + 1] = l end}
	function D:listen_command() end
	function D:performClickableAction(i, v) E.SetCommand(i, v) end
	E.get_base_data = function() return {
		getSelfCoordinates = function() return E.moi.x, E.moi.alt, E.moi.z end, getHeading = function() return 2 * math.pi - math.rad(E.moi.cap) end,
		getPitch = function() return math.rad(E.moi.tangage) end, getRoll = function() return math.rad(E.moi.roulis) end} end
	local conv = math.rad(o.convergence or 0)
	E.lo_to_geo_coords = function(x, z) return {lat = 42 + (x * math.cos(conv) - z * math.sin(conv)) / 111120, lon = 42 + (z * math.cos(conv) + x * math.sin(conv)) / 111120 / math.cos(math.rad(42))} end
	local relief = {GetHeight = function(x) return o.montagne and math.abs(x - o.montagne) < 3000 and 4000 or 0 end, GetSurfaceType = function() return o.terre and "land" or "sea" end}
	function relief.isVisible(x1, y1, z1, x2, y2, z2)
		if not o.montagne or (x1 - o.montagne) * (x2 - o.montagne) > 0 then return true end
		return y1 + (y2 - y1) * (o.montagne - x1) / (x2 - x1) > 4000
	end
	E.require = function(n) return n == "terrain" and relief or require(n) end
	E.package = {cpath = "G:\\DCS World\\bin\\lua-?.dll", loadlib = package.loadlib}
	if o.montage == "direct" then
		E.SOURCE_CAPTEURS = {maj = function() end, emetteurs = function()
			local l = {}
			for i, b in ipairs(E.objets) do if b.radar then l[#l + 1] = {cle = i, rel = math.deg(math.atan2(b.z - E.moi.z, b.x - E.moi.x)) - E.moi.cap, etat = b.radar, nom = b.nom, force = 0.5} end end
			return l
		end, contacts = function(t)
			local l = {}
			for i, b in ipairs(E.objets) do if not b.mort then l[#l + 1] = {cle = i, x = b.x, z = b.z, alt = b.alt, t = t, ami = b.ami, cat = b.cat, vrai_nom = b.nom} end end
			return l
		end}
	end
	E.dofile(S.."Systems/mission.lua")
	E.get_param_handle("MISSION_ALIM"):set(1) E.get_param_handle("ALIM_BARRE_SEC"):set(1) E.get_param_handle("XPDR_CLE"):set(1) -- clé du mode 4, tenue par Systems/transpondeur.lua
	E.post_initialize()
	local N = {} for i, c in pairs(E.COMMANDES) do N[c.nom] = i end
	function E.bouton(n, v) E.SetCommand(N[n], v) end
	for _, n in ipairs({"RADAR_MISSION", "AUTOPROTECTION", "OPTRONIQUE_MISSION", "LIAISON_16"}) do if n ~= "LIAISON_16" or o.liaison then E.bouton(n, 1) end end
	function E.val(n) return P[n] and P[n].v end
	function E.ordre(n, v) E.get_param_handle(n):set(v) end
	function E.voler(s, chaque)
		for i = 1, s * 20 do
			E.temps = E.temps + 0.05
			E.moi.x, E.moi.z = E.moi.x + math.cos(math.rad(E.moi.cap)) * E.moi.v * 0.05, E.moi.z + math.sin(math.rad(E.moi.cap)) * E.moi.v * 0.05
			for _, b in ipairs(E.objets) do
				if b.vire then b.route = b.route + b.vire * 0.05 end
				b.x, b.z = b.x + math.cos(math.rad(b.route or 0)) * (b.v or 0) * 0.05, b.z + math.sin(math.rad(b.route or 0)) * (b.v or 0) * 0.05
			end
			if o.montage == "jeu" then if i % 32 == 1 then E.balayer() end E.publier() end -- le faisceau du jeu passe toutes les 1,6 s
			E.update()
			if chaque then chaque() end
		end
	end
	-- faux avSimpleRadar, comme vu en jeu : une case de plus par passage, gardée 10 s, cases tassées ensuite, anciennes valeurs laissées avec TIME = -1
	E.echos = {}
	function E.balayer()
		for i, b in ipairs(E.objets) do
			local dx, dz, dy = b.x - E.moi.x, b.z - E.moi.z, b.alt - E.moi.alt
			local plat = math.sqrt(dx * dx + dz * dz)
			local a = math.rad((math.deg(math.atan2(dz, dx)) - E.moi.cap + 180) % 360 - 180)
			if not b.mort and not b.muet then
				local e = {r = math.sqrt(plat * plat + dy * dy), a = a, e = math.atan2(dy, plat), t = E.temps, ami = b.ami and 1 or 0}
				table.insert(E.echos, e)
				if i % 2 == 0 then table.insert(E.echos, {r = e.r + 4, a = a, e = e.e, t = E.temps, ami = e.ami}) end -- parfois touché deux fois
			end
			local q = string.format("RWR_CONTACT_%02d_", i)
			E.ordre(q.."SIGNAL", b.radar or 0) E.ordre(q.."AZIMUTH", -a) E.ordre(q.."POWER", 0.4) E.ordre(q.."UNIT_TYPE", b.nom or 0)
		end
	end
	function E.publier()
		while E.echos[1] and E.temps - E.echos[1].t > 10 do table.remove(E.echos, 1) end
		for i = 1, 60 do
			local e, q = E.echos[i], string.format("RADAR_CONTACT_%02d_", i)
			if e then E.ordre(q.."RANGE", e.r) E.ordre(q.."AZIMUTH", e.a) E.ordre(q.."ELEVATION", e.e) E.ordre(q.."TIME", E.temps - e.t) E.ordre(q.."FRIENDLY", e.ami)
			else E.ordre(q.."TIME", -1) end
		end
	end
	-- piste la plus proche d'un objet : son rang, sinon nil
	function E.piste(b)
		for k = 1, 32 do if E.val("PST"..k.."_ID") > 0 and math.abs(E.val("PST"..k.."_X") - (b.z - E.moi.z)) < 1500 and math.abs(E.val("PST"..k.."_Y") - (b.x - E.moi.x)) < 1500 then return k end end
	end
	return E
end
local function objet(gis, km, alt, reste) local b = {x = km * 1000 * math.cos(math.rad(gis)), z = km * 1000 * math.sin(math.rad(gis)), alt = alt, cat = 1} for k, v in pairs(reste or {}) do b[k] = v end return b end

print("--- radars : angles morts, horizon, relief")
do
	local devant, arriere, droite, gauche = objet(5, 100, 9000), objet(178, 100, 9000), objet(20, 100, 9000), objet(-160, 100, 9000)
	local bas, haut, tres_loin = objet(90, 500, 100), objet(80, 500, 9000, {nom = "KC-135"}), objet(100, 600, 12000, {nom = "KC-135"})
	local navire_devant, navire_loin = objet(0, 80, 20, {cat = 2}), objet(90, 420, 20, {cat = 2})
	local E = monde({montage = "direct", objets = {devant, arriere, droite, gauche, bas, haut, tres_loin, navire_devant, navire_loin}})
	E.voler(12)
	voir("avion à 5° du nez : non vu", not E.piste(devant)) voir("avion dans la queue : non vu", not E.piste(arriere))
	voir("avion à 20° à droite : vu", E.piste(droite)) voir("avion à 160° à gauche : vu", E.piste(gauche))
	voir("avion à 100 m, 500 km : sous l'horizon", not E.piste(bas)) voir("avion à 9000 m, 500 km : vu", E.piste(haut)) voir("avion à 600 km : trop loin", not E.piste(tres_loin))
	local n = E.piste(navire_devant) voir("navire droit devant : vu par le radar ventral", n and E.val("PST"..n.."_SRC") == 2 and E.val("PST"..n.."_CAT") == 2)
	voir("navire à 420 km : sous l'horizon", not E.piste(navire_loin)) proche("nombre de pistes", E.val("PST_NB"), 4, 0)
	E.moi.cap = 60 E.voler(12) voir("l'avion a tourné : la zone aveugle suit", E.piste(devant))
	E.ordre("ORD_RADAR_MODE", 1) E.voler(130) voir("mode air : le navire s'efface", not E.piste(navire_devant)) E.ordre("ORD_RADAR_MODE", 2) E.voler(60) voir("mode mer : les avions s'effacent", not E.piste(droite) and E.piste(navire_devant))
	local cache, visible = objet(30, 80, 500), objet(35, 120, 9000)
	E = monde({montage = "direct", montagne = 60000, objets = {cache, visible}}) E.voler(12)
	voir("derrière la montagne : caché", not E.piste(cache)) voir("au-dessus de la montagne : vu", E.piste(visible))
end

print("--- radar : taille des cibles, pertes")
do
	local function vus(nom, km, reste) -- part des passages où la piste existe, sur dix minutes
		local o = objet(90, km, 9500, {nom = nom, v = 0}) for k, v in pairs(reste or {}) do o[k] = v end
		local E, n, tout = monde({montage = "direct", objets = {o}}), 0, 0
		E.voler(300, function() tout = tout + 1 if E.piste(o) then n = n + 1 end end)
		return n / tout
	end
	local a, b, c = vus("Su-27", 300), vus("F-22A", 300), vus("KC-135", 480) voir("chasseur à 300 km : suivi", a > 0.95, a) voir("furtif à 300 km : invisible", b < 0.02, b) voir("ravitailleur à 480 km : suivi", c > 0.95, c)
	local d = vus("F-22A", 70) voir("furtif à 70 km : vu", d > 0.95, d) local e = vus("F-16C_50", 400) voir("petit chasseur à 400 km : par moments", e > 0.02 and e < 0.98, e)
	local face = vus("MiG-29S", 200, {alt = 500, route = 270, v = 150}) local flanc = vus("MiG-29S", 150, {alt = 500, route = 0, v = 200, vire = -math.deg(200 / 150000)})
	voir("bas et de face : suivi", face > 0.95, face) voir("bas et de flanc : perdu souvent", flanc < 0.97, flanc)
end

print("--- pistes : numéros, vitesse, oubli")
do
	local a, b = objet(50, 100, 8000, {v = 250, route = 120}), objet(50, 101.5, 8000, {v = 250, route = 120})
	local c, d = objet(90, 60, 6000, {v = 240, route = 0, vire = 3}), objet(120, 90, 7000, {v = 220, route = 270})
	local E = monde({montage = "direct", objets = {a, b, c, d}}) E.moi.v = 200
	E.voler(20)
	local avant = {} for i, o in ipairs(E.objets) do local k = E.piste(o) avant[i] = k and E.val("PST"..k.."_NUM") end
	proche("quatre pistes", E.val("PST_NB"), 4, 0) voir("premier numéro", math.min(avant[1] or 0, avant[2] or 0, avant[3] or 0, avant[4] or 0) == 101)
	local maxi = 0 E.voler(120, function() maxi = math.max(maxi, E.val("PST_NB")) end)
	local stable = true for i, o in ipairs(E.objets) do local k = nil for q = 1, 32 do if E.val("PST"..q.."_ID") > 0 and E.val("PST"..q.."_NUM") == avant[i] then k = q end end
		if not k or math.abs(E.val("PST"..k.."_X") - (o.z - E.moi.z)) > 1600 or math.abs(E.val("PST"..k.."_Y") - (o.x - E.moi.x)) > 1600 then stable = false end end
	voir("deux minutes : mêmes numéros, même en virage et en patrouille serrée", stable) proche("aucune piste en double", maxi, 4, 0)
	local k = E.piste(d) proche("vitesse", E.val("PST"..k.."_VIT"), 220 * 1.94384, 4) proche("route", E.val("PST"..k.."_RTE"), 270, 1) proche("altitude", E.val("PST"..k.."_ALT"), 22966, 100)
	d.mort = true E.voler(20) k = E.piste(d) voir("disparu : la piste continue sur sa lancée et vieillit", k and E.val("PST"..k.."_AGE") >= 14, k and E.val("PST"..k.."_AGE")) E.voler(30) proche("puis s'efface", E.val("PST_NB"), 3, 0)
	local beaucoup = {} for i = 1, 50 do beaucoup[i] = objet(20 + i * 2.8, 60 + i * 6, 9000, {v = 200, route = i * 40}) end
	E = monde({montage = "direct", objets = beaucoup}) E.voler(30) proche("plus de contacts que de places", E.val("PST_NB"), 32, 0)
	E = monde({montage = "direct", convergence = 5, objets = {objet(90, 100, 9000, {v = 200, route = 90})}}) E.voler(20)
	proche("nord vrai : écart de la grille corrigé", math.deg(math.atan2(E.val("PST1_X"), E.val("PST1_Y"))), 95, 0.2) proche("nord vrai : route", E.val("PST1_RTE"), 95, 1) proche("nord vrai : cap de l'avion", E.val("PST_CAP"), 5, 0.2)
end

print("--- IFF, classement à la main, écoute")
do
	local ami, autre, tireur = objet(60, 80, 8000, {ami = true, nom = "F-16C_50"}), objet(90, 80, 8000, {ami = false, nom = "Yak-40"}), objet(-60, 120, 8000, {ami = false, nom = "Su-27", radar = 2})
	local E = monde({montage = "direct", objets = {ami, autre, tireur}}) E.voler(15)
	local function id(b) local k = E.piste(b) return k and E.val("PST"..k.."_ID") end
	local function num(b) return E.val("PST"..E.piste(b).."_NUM") end
	voir("ami reconnu", id(ami) == 2, id(ami)) voir("sans réponse : inconnu", id(autre) == 1, id(autre)) voir("celui qui nous poursuit : hostile", id(tireur) == 3, id(tireur))
	local k = E.piste(tireur) voir("nom donné par l'écoute", E.val("PST"..k.."_NOM") == "Su-27", E.val("PST"..k.."_NOM")) voir("sources radar + écoute", E.val("PST"..k.."_SRC") == 5, E.val("PST"..k.."_SRC")) voir("type inconnu sinon", E.val("PST"..E.piste(autre).."_NOM") == "UNK")
	proche("une ligne d'écoute", E.val("ESM_NB"), 1, 0) voir("état poursuite", E.val("ESM1_ETAT") == 2) proche("gisement", E.val("ESM1_REL"), -60, 0.2)
	E.ordre("ORD_ID_PISTE", num(autre)) E.ordre("ORD_ID", 4) E.ordre("ORD_ID_N", 1) E.voler(20) voir("classé neutre à la main, et le reste", id(autre) == 4, id(autre))
	E.ordre("ORD_ID", 0) E.ordre("ORD_ID_N", 2) E.voler(1) voir("rendu au calcul", id(autre) == 1, id(autre))
	E.ordre("ORD_ID_PISTE", num(ami)) E.ordre("ORD_ID_N", 3) E.ordre("ORD_IFF_PISTE", num(ami)) E.voler(0.4) E.ordre("ORD_IFF", 1) E.voler(0.4) voir("interrogation sur ordre", id(ami) == 2, id(ami))
	E.bouton("AUTOPROTECTION", 0) E.voler(1) proche("écoute coupée", E.val("ESM_NB"), 0, 0)
end

print("--- tourelle")
do
	local cible, dessus, bateau = objet(30, 20, 3000, {v = 150, route = 120, nom = "An-26B"}), objet(60, 5, 14000), objet(0, 30, 10, {cat = 2})
	local E = monde({montage = "direct", objets = {cible, dessus, bateau}}) E.moi.v = 180 E.voler(8)
	voir("prête, à la main", E.val("TUR_MODE") == 2)
	E.ordre("ORD_TUR_PISTE", E.val("PST"..E.piste(cible).."_NUM")) E.voler(6)
	local dx, dz = cible.x - E.moi.x, cible.z - E.moi.z local plat = math.sqrt(dx * dx + dz * dz)
	voir("suivi", E.val("TUR_MODE") == 3) proche("azimut", E.val("TUR_AZ"), math.deg(math.atan2(dz, dx)), 0.6) proche("site", E.val("TUR_SITE"), math.deg(math.atan2(-6000, plat)), 0.6) proche("distance", E.val("TUR_DIST"), math.sqrt(plat ^ 2 + 6000 ^ 2) / NM, 0.2)
	voir("pas assez de zoom : type inconnu", E.val("PST"..E.piste(cible).."_NOM") == "UNK" and E.val("TUR_IDENT") == -1, E.val("TUR_IDENT"))
	E.ordre("ORD_TUR_ZOOM", 14) E.voler(1.2) voir("identification en cours", E.val("TUR_IDENT") > 1 and E.val("TUR_IDENT") < 99, E.val("TUR_IDENT")) E.voler(3)
	voir("reconnu à l'image", E.val("PST"..E.piste(cible).."_NOM") == "An-26B" and E.val("PST"..E.piste(cible).."_IDENT") == 2 and E.val("TUR_IDENT") == 100)
	E.ordre("ORD_TUR_ZOOM", 0) E.voler(0.4)
	-- verrouillage à la volée : lâcher, puis reprendre ce qui est sous la croix
	local num = E.val("TUR_PISTE") E.ordre("ORD_TUR_PISTE", 0) E.voler(0.4) E.ordre("ORD_TUR_VERROU", 1) E.voler(1) voir("verrouillée sous la croix", E.val("TUR_MODE") == 3 and E.val("TUR_PISTE") == num, E.val("TUR_PISTE"))
	E.ordre("ORD_TUR_PX", 12000) E.ordre("ORD_TUR_PY", 30000) E.ordre("ORD_TUR_PISTE", 0) E.ordre("ORD_TUR_POINT", 1) E.voler(4)
	voir("point désigné sur la carte : tenu", E.val("TUR_MODE") == 4, E.val("TUR_MODE")) proche("point désigné : azimut", E.val("TUR_AZ"), math.deg(math.atan2(12000, 30000 - 180 * 4)), 1.5)
	E.ordre("ORD_TUR_VERROU", 2) E.voler(1) voir("rien sous la croix : le point reste", E.val("TUR_MODE") == 4 and E.val("TUR_PISTE") == 0)
	E.ordre("ORD_TUR_PISTE", E.val("PST"..E.piste(dessus).."_NUM")) E.voler(4) proche("butée haute", E.val("TUR_SITE"), 20, 0) voir("hors butée : pas de distance", E.val("TUR_DIST") == 0)
	E.ordre("ORD_TUR_PISTE", 0) E.voler(0.4) voir("lâché", E.val("TUR_MODE") == 2 and E.val("TUR_PISTE") == 0)
	E.ordre("ORD_TUR_SITE", -1) E.voler(1.5) E.ordre("ORD_TUR_SITE", 0) E.voler(1) local site = E.val("TUR_SITE") voir("descend à la main", site < -5, site)
	local r = E.moi.alt / math.sin(math.rad(-site)) / NM proche("distance du sol", E.val("TUR_DIST"), r, r * 0.03) voir("point visé", E.val("TUR_LAT"):match("^N%d%d %d%d%.%d%d$") and E.val("TUR_LON"):match("^E%d%d%d %d%d%.%d%d$"), tostring(E.val("TUR_LAT")))
	local lat, az = E.val("TUR_LAT"), E.val("TUR_AZ") E.moi.cap = 25 E.voler(8) voir("garde le même point du sol en virage", math.abs(E.val("TUR_AZ") - az) > 10 and math.abs(tonumber(E.val("TUR_LAT"):sub(5)) - tonumber(lat:sub(5))) < 0.1, lat.." puis "..E.val("TUR_LAT"))
	E.ordre("ORD_TUR_SITE", -1) E.voler(60) proche("butée basse", E.val("TUR_SITE"), -90, 0) E.ordre("ORD_TUR_SITE", 0)
	E.ordre("ORD_TUR_ZOOM", 1) E.voler(0.4) proche("zoom avant, un cran", E.val("TUR_CHAMP"), 32, 0.001) E.ordre("ORD_TUR_ZOOM", 0) E.voler(0.4) proche("zoom arrière", E.val("TUR_CHAMP"), 40, 0.001)
	do local avant, pas = 40, 0 E.ordre("ORD_TUR_ZOOMER", 1) for _ = 1, 40 do E.voler(0.05) pas, avant = math.max(pas, avant / E.val("TUR_CHAMP")), E.val("TUR_CHAMP") end E.ordre("ORD_TUR_ZOOMER", 0) proche("zoom tenu deux secondes : continu", E.val("TUR_CHAMP"), 40 * math.exp(-2.4), 0.2) voir("sans marche", pas < 1.07, pas) end
	E.bouton("OPTRONIQUE_MISSION", 0) E.voler(0.4) voir("coupée : repos", E.val("TUR_MODE") == 1 and E.val("TUR_DIST") == 0 and E.val("TUR_LAT") == "---")
end

print("--- Liaison 16 et courant")
do
	local ami, sans, devant, seul = objet(60, 150, 8000, {ami = true, nom = "Rafale C"}), objet(100, 150, 8000, {ami = true, nom = "C-130"}), objet(2, 180, 8000, {ami = false}), objet(178, 300, 8000, {ami = false})
	local E = monde({montage = "direct", liaison = true, objets = {ami, sans, devant, seul}}) E.voler(5)
	voir("entrée dans le réseau", E.val("L16_ETAT") == 1) proche("pas encore de participants", E.val("L16_NB"), 0, 0) voir("devant nous : rien avant la liaison", not E.piste(devant))
	E.voler(25) voir("en réseau", E.val("L16_ETAT") == 2) proche("participants : nous et le Rafale", E.val("L16_NB"), 2, 0)
	devant.x, devant.z = ami.x + 20000, 15000 E.voler(20)
	local k = E.piste(devant) voir("l'ami montre l'avion de notre zone aveugle", k and E.val("PST"..k.."_SRC") == 8, k and E.val("PST"..k.."_SRC")) voir("loin de tout ami : rien", not E.piste(seul))
	k = E.piste(ami) voir("nom de l'ami connu", E.val("PST"..k.."_NOM") == "Rafale C", E.val("PST"..k.."_NOM"))
	E.bouton("LIAISON_DONNEES", 1) E.bouton("LIAISON_DONNEES", 0) E.voler(1) voir("bouton liaison : arrêt", E.val("L16_ETAT") == 0 and E.val("L16_NB") == 0) E.bouton("LIAISON_DONNEES", 1) E.bouton("LIAISON_DONNEES", 0) E.voler(20) voir("puis retour", E.val("L16_ETAT") == 2)
	E.bouton("LIAISON_16", 0) E.bouton("RADAR_MISSION", 0) E.voler(60) proche("radar coupé : les pistes s'effacent", E.val("PST_NB"), 0, 0) voir("radar du jeu coupé aussi", E.val("CAPTEURS_MARCHE") == 0)
	E.bouton("RADAR_MISSION", 1) E.voler(12) voir("radar rallumé", E.val("PST_NB") >= 2)
	E.ordre("MISSION_ALIM", 0) E.voler(0.4) voir("coupure de courant : tout est vide", E.val("PST_NB") == 0 and E.val("ESM_NB") == 0 and E.val("TUR_MODE") == 1 and E.val("CAPTEURS_MARCHE") == 0) local reste = 0 for i = 1, 32 do reste = reste + E.val("PST"..i.."_ID") end proche("aucune case oubliée", reste, 0, 0)
	E.ordre("MISSION_ALIM", 1) E.voler(12) voir("courant revenu", E.val("PST_NB") >= 2)
end

print("--- lecture du radar et de l'écoute du jeu (paramètres simulés)")
do
	local a, b, n = objet(60, 150, 8000, {ami = true, v = 230, route = 200}), objet(-90, 200, 5000, {ami = false, v = 200, route = 45, radar = 3, nom = "MiG-29S"}), objet(5, 60, 15, {ami = false, v = 8, route = 90})
	local E = monde({montage = "jeu", objets = {a, b, n}}) E.moi.v, E.moi.cap = 190, 0 E.voler(30)
	local ka, kb, kn = E.piste(a), E.piste(b), E.piste(n)
	voir("trois pistes bien placées", ka and kb and kn and E.val("PST_NB") == 3, E.val("PST_NB"))
	if ka and kb and kn then
		voir("ami", E.val("PST"..ka.."_ID") == 2) proche("vitesse", E.val("PST"..ka.."_VIT"), 230 * 1.94384, 5) proche("altitude", E.val("PST"..ka.."_ALT"), 26247, 150)
		voir("tir sur nous : hostile et nommé", E.val("PST"..kb.."_ID") == 3 and E.val("PST"..kb.."_NOM") == "MiG-29S") voir("bas et lent sur l'eau : navire", E.val("PST"..kn.."_CAT") == 2)
	end
	do -- navire entendu seulement : le radar du jeu ne le montre pas
		local bateau, chasseur = objet(40, 90, 0, {muet = true, radar = 1, nom = "MOSCOW", v = 8, route = 90}), objet(-60, 120, 7000, {ami = false, v = 230, route = 100, radar = 1, nom = "Su-27"})
		local E = monde({montage = "jeu", objets = {bateau, chasseur}}) E.moi.v, E.moi.cap = 200, 0
		E.voler(6) voir("pas encore situé", not E.piste(bateau)) E.voler(60)
		local k for i = 1, 32 do if E.val("PST"..i.."_ID") > 0 and math.abs(E.val("PST"..i.."_X") - (bateau.z - E.moi.z)) + math.abs(E.val("PST"..i.."_Y") - (bateau.x - E.moi.x)) < 5000 then k = i end end voir("navire situé par triangulation", k and E.val("PST"..k.."_NOM") == "MOSCOW" and E.val("PST"..k.."_SRC") == 4, k) voir("deux pistes, pas plus", E.val("PST_NB") == 2, E.val("PST_NB"))
	end
	voir("radar du jeu allumé", E.val("CAPTEURS_MARCHE") == 1) a.mort = true E.voler(60) voir("case vidée : la piste s'efface", not E.piste(a))
	local ligne = table.concat(E.journal, "\n") voir("journal lisible", ligne:find("source : jeu") and ligne:find("case 1 : dist"), ligne:sub(1, 200))
	-- angles donnés dans les axes de l'avion (stabilise = false) : la correction retrouve la position
	local m = {x = 0, z = 0, alt = 9000, cap = 40, tangage = 6, roulis = 25}
	E.RADAR_JEU.stabilise = false
	local src = E.dofile(S.."Systems/capteurs_source.lua") E.RADAR_JEU.stabilise = false
	local av, dr, ha = 80000, 60000, -4000 -- vecteur dans l'horizontale de l'avion ; puis tangage, puis roulis
	local q, g = math.rad(6), math.rad(25)
	local av2, ha2 = av * math.cos(q) + ha * math.sin(q), ha * math.cos(q) - av * math.sin(q)
	local dr3, ha3 = dr * math.cos(g) - ha2 * math.sin(g), ha2 * math.cos(g) + dr * math.sin(g)
	local r = math.sqrt(av2 ^ 2 + dr3 ^ 2 + ha3 ^ 2)
	local x, z, alt = src.placer(math.atan2(dr3, av2), math.asin(ha3 / r), r, m)
	proche("axes de l'avion : altitude", alt, 5000, 1) proche("axes de l'avion : distance", math.sqrt(x * x + z * z), 100000, 1)
end

print("--- passerelle : véhicules et navires de la mission, envoyés par le vrai fichier du dossier Hooks")
do
	local E = monde({montage = "direct", terre = true, liaison = true, passerelle = true, objets = {}})
	-- faux DCS autour du fichier : mêmes noms de fonctions que le jeu
	local G = setmetatable({}, {__index = _G})
	local socket = package.loadlib("G:\\DCS World\\bin\\lua-socket.dll", "luaopen_socket_core")()
	local moi, permis, temps, unites, rappels, dits = "GlobalEye_FR", true, 0, {}, nil, {}
	G.require = function(n) return n == "socket" and socket or require(n) end
	G.log = {INFO = 1, write = function(_, _, l) dits[#dits + 1] = l end}
	local appels, permis_mission = {}, true
	-- la mission simulée : un tir est annoncé par l'événement SHOT, le vrai texte envoyé par la passerelle est exécuté
	local M = setmetatable({}, {__index = _G}) M._G = M
	M.world = {event = {S_EVENT_SHOT = 1}, addEventHandler = function(h) M.suite = h M.poses = (M.poses or 0) + 1 end}
	local nous = {getName = function() return "GLOBALEYE \"1\"" end, getPoint = function() return {x = E.moi.x, y = E.moi.alt, z = E.moi.z} end}
	M.Unit = {getByName = function(n) return n == nous:getName() and nous or nil end}
	local function tirer(cible, g, dx, dz) local w = {la = true, isExist = function(s) return s.la end, getTarget = function() return cible end, getPoint = function() return {x = E.moi.x + dx, y = E.moi.alt, z = E.moi.z + dz} end, getDesc = function() return {guidance = g} end} M.suite.onEvent(M.suite, {id = 1, weapon = w}) return w end
	G.net = {dostring_in = function(_, code) if code:find("GLOBALEYE_TIRS") then if not permis_mission then return nil, false end local l = assert(loadstring(code)) setfenv(l, M) return l() end appels[#appels + 1] = code if not permis_mission then return nil, false end return "1" end}
	G.DCS = {UNIT_NAME = 3, getPlayerUnit = function() return "12_4" end, getUnitProperty = function(id) return id == "12" and "GLOBALEYE \"1\"" end, getRealTime = function() return temps end, setUserCallbacks = function(r) rappels = r end}
	G.Export = {LoIsObjectExportAllowed = function() return permis end,
		LoGetSelfData = function() return {Name = moi, CoalitionID = 2, Position = {x = E.moi.x, y = E.moi.alt, z = E.moi.z}} end,
		LoGetWorldObjects = function() return unites end}
	local f = io.open("outils/passerelle/GlobalEyePasserelle.lua") local texte, n = f:read("*a"):gsub("10318", "10319") f:close() assert(n == 1) texte = texte:gsub("10317", "10316") -- autre port : l'essai marche aussi pendant que DCS tourne
	local c = assert(loadstring(texte)) setfenv(c, G) c()
	rappels.onSimulationStart()
	local function unite(id, nom, gis, km, reste) local b = objet(gis, km, 20) local u = {Name = nom, Type = {level1 = 2}, CoalitionID = 1, Position = {x = b.x, y = 20, z = b.z}} for k, v in pairs(reste or {}) do u[k] = v end unites[id] = u return u end
	local function voler(s) for _ = 1, s do temps = temps + 1 for _, u in pairs(unites) do if u.v then u.Position.x = u.Position.x + u.v end end rappels.onSimulationFrame() E.voler(1) end end
	local function piste(u) return E.piste({x = u.Position.x, z = u.Position.z}) end
	local colonne = {} for i = 1, 6 do colonne[i] = unite(100 + i, "Ural-375", 60, 20 + i * 0.05) end
	local amie, navire = unite(200, "M1A2 Abrams", -60, 60, {CoalitionID = 2}), unite(300, "Dry-cargo ship-1", 90, 100, {Type = {level1 = 3}})
	local loin_arret, loin_roule = unite(400, "T-72B", 100, 200), unite(401, "T-72B", 110, 200, {v = 12})
	local devant = unite(402, "BMP-2", 2, 40)
	unite(500, "Su-27", 80, 100, {Type = {level1 = 1}}) unite(501, "Ural, |;x", 120, 70)
	voler(40)
	local k = piste(colonne[1])
	voir("colonne de six camions : une seule piste au sol", k and E.val("PST"..k.."_CAT") == 3 and E.val("PST"..k.."_SRC") % 4 >= 2) voir("colonne : nombre de véhicules", k and E.val("PST"..k.."_NOM") == "6 VEHICLES", k and E.val("PST"..k.."_NOM"))
	voir("colonne : inconnue", k and E.val("PST"..k.."_ID") == 1) local n = k and E.val("PST"..k.."_NUM")
	k = piste(amie) voir("char ami : reconnu par la liaison", k and E.val("PST"..k.."_ID") == 2, k and E.val("PST"..k.."_ID"))
	k = piste(navire) voir("navire muet : vu par le radar", k and E.val("PST"..k.."_CAT") == 2)
	voir("char arrêté à 200 km : non vu", not piste(loin_arret)) k = piste(loin_roule) voir("char qui roule à 200 km : vu", k) proche("sa vitesse", k and E.val("PST"..k.."_VIT"), 23, 4)
	voir("véhicule droit devant : vu par le radar ventral", piste(devant)) voir("avion ignoré par la passerelle", not E.piste(objet(80, 100, 20)))
	voir("nom piégé nettoyé", E.piste(objet(120, 70, 20)))
	voir("char ami : véhicule, type inconnu", E.val("PST"..piste(amie).."_NOM") == "VEHICLE") voir("navire : type inconnu", E.val("PST"..piste(navire).."_NOM") == "SHIP")
	E.ordre("ORD_TUR_PISTE", n) voler(8) voir("colonne au large champ : zoomer", E.val("TUR_IDENT") == -1) E.ordre("ORD_TUR_ZOOM", 18) voler(5) k = piste(colonne[1]) voir("caméra sur la colonne : type reconnu", k and E.val("PST"..k.."_NOM") == "6x Ural-375", k and E.val("PST"..k.."_NOM")) voir("même piste", k and E.val("PST"..k.."_NUM") == n)
	proche("distance visée (NM)", E.val("TUR_DIST"), 11.8, 0.5)
	E.ordre("ORD_TUR_PISTE", E.val("PST"..piste(loin_roule).."_NUM")) voler(4) voir("trop loin pour reconnaître", E.val("TUR_IDENT") == -2, E.val("TUR_IDENT")) E.ordre("ORD_TUR_PISTE", n) voler(2)
	-- un véhicule que le radar n'a pas encore montré, pris sous la croix
	E.ordre("ORD_TUR_PISTE", 0) unite(600, "ZU-23 Emplacement", 60, 20.6, {Position = {x = 20600 * 0.5, y = 20, z = 20600 * 0.8660254}}) temps = temps + 1 rappels.onSimulationFrame()
	E.ordre("ORD_TUR_PX", 20600 * 0.8660254) E.ordre("ORD_TUR_PY", 20600 * 0.5) E.ordre("ORD_TUR_POINT", 1) voler(1) E.ordre("ORD_TUR_VERROU", 1) voler(5) k = nil for q = 1, 32 do if E.val("PST"..q.."_ID") > 0 and E.val("PST"..q.."_NUM") == E.val("TUR_PISTE") then k = q end end
	voir("verrouillé à la volée, puis reconnu", k and tostring(E.val("PST"..k.."_NOM")):find("ZU%-23"), k and E.val("PST"..k.."_NOM")) unites[600] = nil E.ordre("ORD_TUR_PISTE", n) voler(2)
	for i = 1, 60 do unite(1000 + i, "BTR-80", i * 6 % 340 + 10, 30 + i) end voler(20)
	local sols, k2 = 0, nil for i = 1, 32 do if E.val("PST"..i.."_ID") > 0 and E.val("PST"..i.."_CAT") == 3 then sols = sols + 1 end end
	-- image radar du sol : centrée sur la colonne
	do
		local q = piste(colonne[1]) local x, y = E.val("PST"..q.."_X"), E.val("PST"..q.."_Y")
		E.ordre("ORD_SOL_PX", x) E.ordre("ORD_SOL_PY", y) E.ordre("ORD_SOL_L", 5) E.ordre("ORD_SOL", 1) voler(1)
		voir("image du sol acceptée", E.val("SOL_ETAT") == 1 and E.val("SOL_N") == 1, E.val("SOL_ETAT")) proche("image : côté", E.val("SOL_L"), 4.7 * 1852, 1)
		proche("image : axe", E.val("SOL_AXE"), math.deg(math.atan2(x, y)), 1.5) proche("image : distance du centre", math.sqrt(E.val("SOL_DE") ^ 2 + E.val("SOL_DN") ^ 2), math.sqrt(x * x + y * y), 250)
		local nb, milieu = 0, false for e = 1, 40 do local v = E.val("SOL_E"..e) if v > 0 then nb = nb + 1 if math.abs(math.floor(v / 1000) - 240) < 45 and math.abs(v % 1000 - 240) < 45 then milieu = true end end end
		voir("image : véhicules en échos, près du centre", nb >= 5 and milieu, nb)
		E.ordre("ORD_SOL_PX", 0) E.ordre("ORD_SOL_PY", 30000) E.ordre("ORD_SOL", 2) voler(1) voir("image refusée droit devant", E.val("SOL_ETAT") == -2 and E.val("SOL_N") == 1, E.val("SOL_ETAT"))
		E.ordre("ORD_SOL_PX", 200000) E.ordre("ORD_SOL", 3) voler(1) voir("image refusée : trop loin", E.val("SOL_ETAT") == -3, E.val("SOL_ETAT"))
		E.ordre("ORD_SOL_PX", 3000) E.ordre("ORD_SOL_PY", 0) E.ordre("ORD_SOL", 4) voler(1) voir("image refusée : trop près", E.val("SOL_ETAT") == -4, E.val("SOL_ETAT"))
		-- même zone reprise toutes les 10 secondes, calcul compris, tant qu'un poste la regarde
		E.ordre("OPS2_SOL", 1) E.ordre("SOL_PATCH", 1) E.ordre("EOP_SOLFAIT", 1) local n0 = E.val("SOL_N") for _ = 1, 15 do if E.val("SOL_N") == n0 then voler(1) end end n0 = E.val("SOL_N") E.ordre("EOP_SOLFAIT", n0)
		voler(8) voir("image : pas de nouvelle avant 10 s", E.val("SOL_N") == n0, E.val("SOL_N")) voler(3) voir("image : nouvelle après 10 s", E.val("SOL_N") == n0 + 1, E.val("SOL_N"))
		voler(12) voir("image : pas de nouvelle tant que la dernière se calcule", E.val("SOL_N") == n0 + 1, E.val("SOL_N"))
		E.ordre("OPS2_SOL", 0) E.ordre("SOL_PATCH", 0)
		-- éventail : rien tant qu'aucun poste ne le regarde, puis position de l'avion et véhicules qui roulent
		local function mobiles() local nb = 0 for k = 1, 30 do if E.val("SOL_G"..k) > 0 then nb = nb + 1 end end return nb end
		voir("éventail au repos", mobiles() == 0) voir("radar du sol en marche", E.val("SOL_MARCHE") == 1)
		E.ordre("OPS2_SOL", 1) E.ordre("ORD_SOL_MODE", 2) voler(4) voir("GMT : rien ne roule", mobiles() == 0, mobiles()) proche("éventail : place de l'avion", E.val("SOL_GX"), E.moi.x, 300)
		local roule = unites[1020] local rx, rz = roule.Position.x - E.moi.x, roule.Position.z - E.moi.z local rd = math.sqrt(rx * rx + rz * rz)
		for _ = 1, 12 do roule.Position.x, roule.Position.z = roule.Position.x + rx / rd * 12, roule.Position.z + rz / rd * 12 voler(1) end
		voir("GMT : le véhicule qui s'éloigne, seul", mobiles() == 1, mobiles())
		local g = E.val("SOL_G1") proche("GMT : sa distance", math.sqrt(((math.floor(g / 1000) - 500) * 120) ^ 2 + ((g % 1000 - 500) * 120) ^ 2), rd, 1500)
		for _ = 1, 12 do roule.Position.x, roule.Position.z = roule.Position.x - rz / rd * 12, roule.Position.z + rx / rd * 12 voler(1) end
		voir("GMT : il passe de travers, invisible", mobiles() == 0, mobiles())
		E.ordre("OPS2_SOL", 0) E.ordre("ORD_SOL_MODE", 1)
	end
	proche("soixante groupes de plus : quatorze pistes au sol", sols, 14, 0) k = piste(colonne[1]) voir("la piste suivie reste", k and E.val("PST"..k.."_NUM") == n) voir("le navire reste", piste(navire))
	E.ordre("ORD_TUR_PISTE", 0) E.ordre("ORD_RADAR_MODE", 1) voler(130) voir("mode air : plus de véhicules", not piste(colonne[1])) E.ordre("ORD_RADAR_MODE", 3) voler(10) voir("mode mixte : ils reviennent", piste(colonne[1]))
	-- laser : la caméra tient un point du sol, on arme, on tire ; la passerelle pose la tache là et nulle part ailleurs
	do
		local function mettre(c, x) if c:find("^CDE_") then E.bouton(c:sub(5), x) else E.ordre(c, x) end end
		mettre("CDE_OPTRONIQUE_MISSION", 1) mettre("ORD_LAS_CODE", 1688) mettre("ORD_TUR_PISTE", 0) mettre("ORD_TUR_PX", 3000) mettre("ORD_TUR_PY", 12000) mettre("ORD_TUR_POINT", (E.val("ORD_TUR_POINT") or 0) + 1) voler(3)
		voir("laser : en sécurité", E.val("LAS_ETAT") == 0 and #appels == 0, E.val("LAS_ETAT")) mettre("ORD_LAS_TIR", 1) voler(2) voir("laser : tir refusé sans armer", E.val("LAS_ETAT") == 0 and #appels == 0)
		mettre("ORD_LAS_ARME", 1) mettre("ORD_LAS_TIR", 0) voler(1) voir("laser : armé, n'émet pas", E.val("LAS_ETAT") == 1 and #appels == 0) mettre("ORD_LAS_TIR", 1) voler(4) voir("laser : il éclaire", E.val("LAS_ETAT") == 3, E.val("LAS_ETAT"))
		local c = appels[#appels] or "" voir("laser : texte valable", loadstring(c) ~= nil, c) voir("laser : bon code et bon avion", c:find("1688", 1, true) and c:find('GLOBALEYE \\"1\\"', 1, true))
		local x, z = c:match("x = ([%-%d%.]+), y = [%-%d%.]+, z = ([%-%d%.]+)") voir("laser : sur le point de la caméra", x and math.abs(x - E.val("TUR_GX")) < 2 and math.abs(z - E.val("TUR_GZ")) < 2, x and x.." "..z)
		permis_mission = false voler(4) voir("laser : jeu qui refuse, on le dit", E.val("LAS_ETAT") == 4, E.val("LAS_ETAT")) permis_mission = true voler(4) voir("laser : revenu", E.val("LAS_ETAT") == 3)
		mettre("ORD_LAS_TIR", 0) voler(2) voir("laser : coupé, tache enlevée", appels[#appels]:find("destroy", 1, true) and not appels[#appels]:find("createLaser", 1, true)) local n = #appels voler(3) voir("laser : plus aucun appel", #appels == n)
		mettre("ORD_LAS_TIR", 1) mettre("CDE_OPTRONIQUE_MISSION", 0) voler(1) voir("laser : boule éteinte, sécurité remise", E.val("ORD_LAS_ARME") == 0 and E.val("LAS_ETAT") == 0) mettre("CDE_OPTRONIQUE_MISSION", 1)
	end
	do -- détecteur de départ missile ; avion au cap de la grille E.moi.cap
		voler(3) voir("missile : en veille", E.val("MAW_ETAT") == 1, E.val("MAW_ETAT")) voir("missile : un seul guetteur posé", M.poses == 1, M.poses)
		local c = math.rad(E.moi.cap) local autre = tirer({getName = function() return "F-16" end}, 2, 3000, 0) voler(2) voir("missile : pas pour nous, rien", E.val("MAW_ETAT") == 1, E.val("MAW_ETAT"))
		local loin = tirer(nous, 4, 40000, 0) voler(2) voir("missile : trop loin, rien", E.val("MAW_ETAT") == 1, E.val("MAW_ETAT"))
		local w = tirer(nous, 2, -5556 * math.sin(c), 5556 * math.cos(c)) voler(2) voir("missile : vu", E.val("MAW_ETAT") == 2, E.val("MAW_ETAT")) proche("missile : à droite", E.val("MAW_REL"), 90, 1) proche("missile : distance", E.val("MAW_DIST"), 3, 0.1) voir("missile : infrarouge", E.val("MAW_TYPE") == 1, E.val("MAW_TYPE"))
		local w2 = tirer(nous, 8, 0, 9000) voler(2) voir("deux missiles : comptés, le plus proche d'abord", E.val("MAW_NB") == 2 and E.val("MAW_DIST") < E.val("MAW2_DIST"), E.val("MAW_NB")) voir("missile guidé du sol : radar", E.val("MAW2_TYPE") == 2, E.val("MAW2_TYPE")) w2.la = false
		w.la = false voler(2) voir("missile : disparu", E.val("MAW_ETAT") == 1, E.val("MAW_ETAT"))
		permis_mission = false voler(6) voir("missile : jeu qui refuse, on le dit", E.val("MAW_ETAT") == -1, E.val("MAW_ETAT")) permis_mission = true voler(6) voir("missile : revenu", E.val("MAW_ETAT") == 1, E.val("MAW_ETAT"))
		E.get_param_handle("CDE_AUTOPROTECTION"):set(0) voler(1) voir("missile : interrupteur coupé", E.val("MAW_ETAT") == 0, E.val("MAW_ETAT")) E.get_param_handle("CDE_AUTOPROTECTION"):set(1) voler(3)
	end
	permis = false voler(130) proche("serveur qui refuse : plus rien, sans erreur", E.val("PST_NB"), 0, 0) voir("refus noté", table.concat(dits):find("refusée"))
	permis = true moi = "F-16C_50" voler(10) proche("autre avion : rien n'est envoyé", E.val("PST_NB"), 0, 0)
	rappels.onSimulationStop()
end

print("--- objets d'essai (SOURCE_D_ESSAI) et coût")
do
	local E = monde({montage = "essai", liaison = true, reglages = {SOURCE_D_ESSAI = true}}) E.moi.v = 200 local t = os.clock() E.voler(120) t = os.clock() - t
	voir("pistes visibles", E.val("PST_NB") >= 9, E.val("PST_NB")) voir("émetteurs", E.val("ESM_NB") >= 3, E.val("ESM_NB")) voir("participants", E.val("L16_NB") >= 3, E.val("L16_NB"))
	local ids, bon = {}, true for i = 1, 32 do ids[E.val("PST"..i.."_ID")] = true if type(E.val("PST"..i.."_NOM")) ~= "string" then bon = false end end voir("amis, inconnus et hostiles", ids[1] and ids[2] and ids[3]) voir("les noms restent des textes", bon)
	for i = 1, 32 do if E.val("PST"..i.."_ID") > 0 then print(string.format("      %d id %d cat %d  %4.0f NM  %5d ft %4d kt  route %3d  sources %2d  %s", E.val("PST"..i.."_NUM"), E.val("PST"..i.."_ID"), E.val("PST"..i.."_CAT"), math.sqrt(E.val("PST"..i.."_X") ^ 2 + E.val("PST"..i.."_Y") ^ 2) / NM, E.val("PST"..i.."_ALT"), E.val("PST"..i.."_VIT"), E.val("PST"..i.."_RTE"), E.val("PST"..i.."_SRC"), E.val("PST"..i.."_NOM"))) end end
	print(string.format("      coût moyen d'un pas (20 par seconde) : %.3f ms", t / 2400 * 1000))
	E = monde({montage = "aucun", reglages = {CAPTEURS_DU_JEU = false}}) E.voler(10) proche("capteurs du jeu coupés : aucune piste, aucune erreur", E.val("PST_NB"), 0, 0)
end
print(essais.." essais, "..fautes.." faute(s)")
os.exit(fautes == 0 and 0 or 1)
