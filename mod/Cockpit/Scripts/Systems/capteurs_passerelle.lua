-- Véhicules et navires de la mission, reçus du fichier outils/passerelle/GlobalEyePasserelle.lua (Saved Games\DCS\Scripts\Hooks), une fois par seconde.
-- Sans ce fichier, ou si le serveur refuse, la liste reste vide et les capteurs marchent comme avant.
-- Rien de reçu n'est exécuté : des nombres vérifiés et un nom nettoyé. Écoute sur ce PC seulement.
-- IFF (outils/passerelle/GlobalEyeIFF.lua) : avions et navires avec ce que leur transpondeur répond. GIF1|envoi|partie|parties|id,x,z,altitude,ami,source,état,m1,m2,m3,m4,mc;...
--   source : 1 le jeu seulement (transpondeur inconnu), 2 SRS, 3 un autre GlobalEye, 4 nom de l'unité dans la mission (@IFF:, comme LotATC). État : 0 éteint ou veille, 1 marche, 2 IDENT.
--   m1 à m3 : code, -1 coupé. m4 : 0 coupé, 1 répond, 2 mauvaise clé. mc : altitude donnée, -1 inconnu.
local S = {recus = 0, unites = {}, reponses = {}, codes = 0}
local unites, prise, raison = S.unites, nil, nil
local lots = {} -- envoi en cours : morceaux déjà reçus

function S.lire(m, t)
	if m == "GEL1|1" then S.tache_t = t return end -- la passerelle confirme : la tache laser existe dans le jeu
	local nb, tirs = m:match("^GEM1|(%d)|([%d,;%-]*)$") -- missiles qui nous visent : type (1 infrarouge, 2 radar, 0 autre), distance, x, z
	if nb then
		S.missiles, S.missiles_t = {}, t
		for g, d, x, z in tirs:gmatch("([0-2]),(%d+),(%-?%d+),(%-?%d+)") do S.missiles[#S.missiles + 1] = {type = tonumber(g), dist = tonumber(d), x = tonumber(x), z = tonumber(z)} end
		return
	end
	if m:find("^GIF1|") then
		for id, x, z, alt, ami, src, etat, m1, m2, m3, m4, mc in m:gmatch("(%d+),(%-?[%d%.]+),(%-?[%d%.]+),(%-?%d+),([01]),([1-4]),([0-2]),(%-?%d+),(%-?%d+),(%-?%d+),([0-2]),(%-?[01])") do
			x, z = tonumber(x), tonumber(z)
			m1, m2, m3 = tonumber(m1), tonumber(m2), tonumber(m3)
			if x and z and m1 <= 77 and m2 <= 7777 and m3 <= 7777 then
				local a = S.reponses[id]
				local r = {id = id, x = x, z = z, alt = tonumber(alt), ami = ami == "1", via = tonumber(src), etat = tonumber(etat), m = {math.max(-1, m1), math.max(-1, m2), math.max(-1, m3)}, m4 = tonumber(m4), mc = tonumber(mc), t = t, vx = 0, vz = 0}
				if a and t - a.t > 0.5 then r.vx, r.vz = (x - a.x) / (t - a.t), (z - a.z) / (t - a.t) elseif a then r.vx, r.vz = a.vx, a.vz end
				S.reponses[id] = r
			end
		end
		return
	end
	local envoi, partie, parties, corps = m:match("^GEP1|(%d+)|(%d+)|(%d+)|(.*)$")
	if not envoi then return end
	envoi, parties = tonumber(envoi), tonumber(parties)
	if parties < 1 or parties > 10 then return end
	if lots.envoi ~= envoi then lots = {envoi = envoi, n = 0, vus = {}} end
	for id, cat, x, z, alt, ami, nom in corps:gmatch("(%d+),([23]),(%-?[%d%.]+),(%-?[%d%.]+),(%-?%d+),([01]),([^,;|]*)") do
		id, x, z = tonumber(id), tonumber(x), tonumber(z)
		local u = unites[id]
		if not x or not z then return end
		if not u then u = {id = id, v = 0, vx = 0, vz = 0, x0 = x, z0 = z, t0 = t, n = 0} unites[id] = u end
		if t - u.t0 >= 0.9 then -- vitesse adoucie, d'un envoi au suivant ; un véhicule arrêté l'est vraiment
			local a, vx, vz = u.n < 1 and 1 or 0.5, (x - u.x0) / (t - u.t0), (z - u.z0) / (t - u.t0)
			if vx * vx + vz * vz < 0.1 then u.vx, u.vz = 0, 0 else u.vx, u.vz = u.vx + a * (vx - u.vx), u.vz + a * (vz - u.vz) end
			u.v = math.sqrt(u.vx ^ 2 + u.vz ^ 2)
			u.x0, u.z0, u.t0, u.n = x, z, t, u.n + 1
		end
		u.cat, u.x, u.z, u.alt, u.ami, u.nom, u.t = tonumber(cat), x, z, tonumber(alt), ami == "1", nom, t
	end
	if not lots.vus[partie] then lots.vus[partie], lots.n = true, lots.n + 1 end
	if lots.n == parties then S.recus = S.recus + 1 end
end
function S.ouvrir()
	if not PASSERELLE.marche then raison = "coupée" return end
	local s, e = dofile(LockOn_Options.script_path.."Systems/brique_reseau.lua")
	if not s then raison = e return end
	local u = s.udp()
	u:settimeout(0)
	local bon, e2 = u:setsockname("127.0.0.1", PASSERELLE.port)
	if not bon then u:close() raison = "port "..PASSERELLE.port.." : "..tostring(e2) return end
	prise = u
end
function S.maj(t)
	if prise then for _ = 1, 20 do local m = prise:receive() if not m then break end S.lire(m, t) end end
	for id, u in pairs(unites) do if t - u.t > 4 then unites[id] = nil end end -- détruit, ou plus rien reçu
	S.codes = 0
	for id, r in pairs(S.reponses) do if t - r.t > 4 then S.reponses[id] = nil else S.codes = math.max(S.codes, r.via == 4 and 1 or r.via > 1 and 2 or 0) end end
end
-- Notre transpondeur, donné une fois par seconde à GlobalEyeIFF.lua, qui répond avec celui des autres.
local dit_t = -9
function S.annoncer(t, etat, m1, m2, m3, m4, mc)
	if not prise or t - dit_t < 0.99 then return end
	dit_t = t
	prise:sendto(string.format("GIX1|%d|%d|%d|%d|%d|%d", etat, m1, m2, m3, m4, mc), "127.0.0.1", PASSERELLE.port_iff)
end
-- Qui répond à cet endroit ? unite : numéro déjà connu (navires) ; sinon l'objet le plus proche.
function S.repond(t, unite, x, z, alt, ecart)
	if unite and S.reponses[tostring(unite)] then return S.reponses[tostring(unite)] end
	local choix
	for _, r in pairs(S.reponses) do
		local e = math.sqrt((r.x + r.vx * (t - r.t) - x) ^ 2 + (r.z + r.vz * (t - r.t) - z) ^ 2 + (alt and r.alt - alt or 0) ^ 2)
		if e < ecart then choix, ecart = r, e end
	end
	return choix
end
-- Détecteur de départ missile : demandé une fois par seconde ; nil : ce jeu ne répond pas (serveur d'un autre), sinon les missiles en route.
local veille_t = -9
function S.guetter(t)
	if not prise then return end
	if t - veille_t > 0.99 then veille_t = t prise:sendto("GEM1|1", "127.0.0.1", PASSERELLE.port_laser) end
	return S.missiles_t and t - S.missiles_t < 1.5 and S.missiles or nil
end
local eclaire = false
function S.eclairer(p, code) -- point du monde à éclairer, ou nil pour couper
	if not prise or not p and not eclaire then return end
	eclaire = p ~= nil
	prise:sendto(p and string.format("GEL1|%d|%.1f|%.1f|%.1f", code, p.x, p.y, p.z) or "GEL1|0", "127.0.0.1", PASSERELLE.port_laser)
	if not p then S.tache_t = nil end
end
function S.tache(t) return S.tache_t and t - S.tache_t < 1.5 end
-- Contacts pour les capteurs : chaque navire, et un contact par groupe de véhicules proches, placé sur l'un d'eux (toujours le même).
function S.contacts()
	local l, tous = {}, {}
	for _, u in pairs(unites) do tous[#tous + 1] = u end
	table.sort(tous, function(a, b) return a.id < b.id end)
	for _, u in ipairs(tous) do
		local g
		if u.cat == 3 then
			for _, c in ipairs(l) do
				if c.cat == 3 and c.ami == u.ami and math.abs(c.x - u.x) < PASSERELLE.groupe and math.abs(c.z - u.z) < PASSERELLE.groupe then g = c break end
			end
		end
		if g then
			g.nombre, g.noms[u.nom], g.v = g.nombre + 1, true, math.max(g.v, u.v)
		else
			l[#l + 1] = {cle = "U"..u.id, unite = u.id, x = u.x, z = u.z, alt = u.cat == 2 and 20 or u.alt, t = u.t, cat = u.cat, ami = u.ami, vrai_nom = u.nom, noms = {[u.nom] = true}, nombre = 1, v = u.v, vx = u.vx, vz = u.vz}
		end
	end
	return l
end
function S.unite(id) return unites[id] end
function S.resume() local n = 0 for _ in pairs(unites) do n = n + 1 end return string.format("passerelle : %d unités, %d envois%s", n, S.recus, raison and ", "..raison or "") end
return S
