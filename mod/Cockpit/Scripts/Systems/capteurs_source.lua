-- Source des contacts : d'où viennent les avions et navires du monde. Remplaçable : il suffit de rendre une table avec les mêmes trois fonctions.
--   maj(t, moi)     appelée 5 fois par seconde ; moi = {x, z, alt, cap, tangage, roulis} (mètres et degrés, x vers le nord de la grille, z vers l'est)
--   contacts(t)     liste de {cle, x, z, alt, t (instant de la mesure), ami (true, false ou nil), cat (1 air, 2 navire, 3 sol ou nil), nom ou nil}
--   emetteurs(t)    radars entendus : liste de {cle, rel (degrés, + à droite), etat (1 recherche, 2 poursuite, 3 tir), nom, force}
local rad, sin, cos = math.rad, math.sin, math.cos
local function h(nom) return get_param_handle(nom) end
local function nombre(p) return tonumber(p:get()) or 0 end
local function texte(p) local v = p:get() if type(v) == "string" and v ~= "" and not tonumber(v) then return v end end

-- ---------------------------------------------------------------- le jeu : avSimpleRadar et avSimpleRWR
local function source_du_jeu()
	local S, cases, menaces = {}, {}, {}
	for i = 1, RADAR_JEU.contacts do
		local p = string.format("RADAR_CONTACT_%02d_", i)
		cases[i] = {r = h(p.."RANGE"), a = h(p.."AZIMUTH"), e = h(p.."ELEVATION"), t = h(p.."TIME"), ami = h(p.."FRIENDLY"), nom = h(p.."NCTR")}
	end
	for i = 1, ECOUTE_JEU.contacts do
		local p = string.format("RWR_CONTACT_%02d_", i)
		menaces[i] = {a = h(p.."AZIMUTH"), s = h(p.."SIGNAL"), f = h(p.."POWER"), nom = h(p.."UNIT_TYPE"), source = h(p.."SOURCE")}
	end
	-- angles et distance vers la position, dans la grille du jeu
	function S.placer(a, e, r, moi)
		a = a * RADAR_JEU.sens
		local devant, droite, haut = cos(e) * cos(a), cos(e) * sin(a), sin(e)
		if not RADAR_JEU.stabilise then -- angles pris dans les axes de l'avion : roulis (+ à droite) puis tangage (+ à cabrer)
			local g, q = rad(moi.roulis), rad(moi.tangage)
			droite, haut = droite * cos(g) + haut * sin(g), haut * cos(g) - droite * sin(g)
			devant, haut = devant * cos(q) - haut * sin(q), devant * sin(q) + haut * cos(q)
		end
		local c = rad(moi.cap)
		return moi.x + r * (devant * cos(c) - droite * sin(c)), moi.z + r * (devant * sin(c) + droite * cos(c)), moi.alt + r * haut
	end
	-- Le jeu ajoute une case à chaque fois que le faisceau touche un avion, la garde 10 s, puis tasse les cases : le même avion en occupe donc plusieurs.
	-- TIME est l'âge de l'écho (-1 : case périmée). Un écho se reconnaît à sa distance et son angle exacts ; sa position est calculée une seule fois, à son arrivée.
	local echos, passe = {}, {}
	-- où nous étions quand le faisceau a touché l'avion : l'écho est lu jusqu'à 0,2 s après, soit 40 m de vol
	local function autrefois(quand, moi)
		for i = #passe, 1, -1 do
			local a, b = passe[i], passe[i + 1]
			if a.t <= quand then
				if not b then return a end
				local k = (quand - a.t) / (b.t - a.t)
				local tourne = (b.cap - a.cap + 180) % 360 - 180
				return {x = a.x + (b.x - a.x) * k, z = a.z + (b.z - a.z) * k, alt = a.alt + (b.alt - a.alt) * k, cap = a.cap + tourne * k, tangage = a.tangage + (b.tangage - a.tangage) * k, roulis = a.roulis + (b.roulis - a.roulis) * k}
			end
		end
		return passe[1] or moi
	end
	function S.maj(t, moi)
		if not passe[1] or t > passe[#passe].t then passe[#passe + 1] = {t = t, x = moi.x, z = moi.z, alt = moi.alt, cap = moi.cap, tangage = moi.tangage, roulis = moi.roulis} end
		if #passe > 60 then table.remove(passe, 1) end
		for _, c in ipairs(cases) do
			local r, a, age = nombre(c.r), nombre(c.a), nombre(c.t)
			if r > 1000 and age >= 0 and age < 9 then
				local cle, f = r.."/"..a, nombre(c.ami) -- 1 ami, 0 pas de réponse, -1 pas interrogé
				local e = echos[cle]
				if not e then
					local x, z, alt = S.placer(a, nombre(c.e), r, autrefois(t - age, moi))
					e = {cle = cle, x = x, z = z, alt = alt, t = t - age, libre = true}
					for _, o in pairs(echos) do if math.abs(o.t - e.t) < 0.3 and math.abs(o.x - x) + math.abs(o.z - z) < 400 + 0.015 * r then e.double = true end end -- touché deux fois au même passage
					echos[cle] = e
				end
				e.nom = texte(c.nom)
				if f > 0.5 then e.ami = true elseif f > -0.5 then e.ami = false end
			end
		end
		for k, e in pairs(echos) do if t - e.t > 12 then echos[k] = nil end end
	end
	function S.contacts()
		local l = {}
		for _, e in pairs(echos) do if not e.double then l[#l + 1] = e end end
		table.sort(l, function(a, b) return a.t < b.t end)
		return l
	end
	function S.emetteurs()
		local l = {}
		for i, c in ipairs(menaces) do
			local s = math.floor(nombre(c.s) + 0.5)
			if s >= 1 then
				local source = nombre(c.source)
				l[#l + 1] = {cle = source ~= 0 and source or "E"..i, rel = math.deg(nombre(c.a)) * ECOUTE_JEU.sens, etat = math.min(3, s), nom = texte(c.nom), force = nombre(c.f)}
			end
		end
		return l
	end
	function S.resume()
		local l = {"RADAR_MODE="..tostring(h("RADAR_MODE"):get())}
		for i, c in ipairs(cases) do if nombre(c.r) > 0 and #l < 4 then
			l[#l + 1] = string.format("case %d : dist %.0f m, az %.1f, site %.2f, temps %.1f, ami %s, nctr %s, altitude calculée %.0f m", i, nombre(c.r), math.deg(nombre(c.a)), math.deg(nombre(c.e)), nombre(c.t), tostring(c.ami:get()), tostring(c.nom:get()), c.alt or -1)
		end end
		for i, c in ipairs(menaces) do if nombre(c.s) > 0 and #l < 6 then
			l[#l + 1] = string.format("écoute %d : az %.1f, signal %s, force %s, type %s", i, math.deg(nombre(c.a)), tostring(c.s:get()), tostring(c.f:get()), tostring(c.nom:get()))
		end end
		return table.concat(l, " | ")
	end
	return S
end

-- ---------------------------------------------------------------- essai : quelques objets fictifs qui tournent autour d'un point
-- {nom, catégorie, ami, gisement et distance du centre au départ (degrés, km), altitude (m), vitesse (m/s), rayon du virage (km), état de son radar}
local FICTIFS = {
	{"F-16C_50", 1, true, 60, 90, 8000, 230, 15}, {"F-16C_50", 1, true, 63, 94, 8300, 230, 15}, {"Rafale C", 1, true, -80, 140, 9500, 240, 20, 1},
	{"Su-30", 1, false, -60, 220, 9000, 250, 25, 1}, {"Su-27", 1, false, -100, 180, 7000, 240, 20, 2}, {"MiG-29S", 1, false, 110, 260, 60, 230, 10},
	{"A-50", 1, false, 40, 330, 10000, 200, 25, 1}, {"Yak-40", 1, false, 130, 120, 6000, 150, 30}, {"KC-135", 1, true, 5, 70, 7500, 200, 5},
	{"PERRY", 2, true, 80, 60, 20, 10, 5, 1}, {"MOSCOW", 2, false, -70, 150, 25, 9, 8, 3}, {"Dry-cargo ship-1", 2, false, 0, 45, 15, 6, 4},
}
local function source_d_essai()
	local S, objets, ici = {}, nil, nil
	function S.maj(t, moi)
		ici = moi
		if not objets then
			objets = {}
			for i, f in ipairs(FICTIFS) do local a = rad(moi.cap + f[4]) objets[i] = {f = f, cx = moi.x + f[5] * 1000 * cos(a), cz = moi.z + f[5] * 1000 * sin(a)} end
		end
		for i, o in ipairs(objets) do
			local r, w = o.f[8] * 1000, o.f[7] / (o.f[8] * 1000) * t + i
			o.x, o.z = o.cx + r * cos(w), o.cz + r * sin(w)
		end
	end
	function S.contacts(t)
		local l = {}
		for i, o in ipairs(objets or {}) do l[i] = {cle = "F"..i, x = o.x, z = o.z, alt = o.f[6], t = t, ami = o.f[3], cat = o.f[2], vrai_nom = o.f[1]} end
		return l
	end
	function S.emetteurs()
		local l = {}
		for i, o in ipairs(objets or {}) do if o.f[9] and not o.f[3] then
			local dx, dz = o.x - ici.x, o.z - ici.z
			local d = math.sqrt(dx * dx + dz * dz)
			if d < 4120 * (math.sqrt(math.max(0, ici.alt)) + math.sqrt(o.f[6])) then
				l[#l + 1] = {cle = i, rel = (math.deg(math.atan2(dz, dx)) - ici.cap + 180) % 360 - 180, etat = o.f[9], nom = o.f[1], force = math.max(0.1, 1 - d / 400000)}
			end
		end end
		return l
	end
	function S.resume() return #(objets or {}).." objets fictifs" end
	return S
end
local function source_vide() return {maj = function() end, contacts = function() return {} end, emetteurs = function() return {} end, resume = function() return "aucune source" end} end

if SOURCE_D_ESSAI then return source_d_essai(), "essai" elseif CAPTEURS_DU_JEU then return source_du_jeu(), "jeu" end
return source_vide(), "aucune"
