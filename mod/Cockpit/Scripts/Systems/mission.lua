-- Système MISSION : radars, IFF, fusion des pistes, écoute radar, tourelle optronique et Liaison 16.
-- Valeurs publiées et ordres reçus : docs/CONTRAT_CAPTEURS.md. Réglages et interrupteurs : reglages_capteurs.lua.
-- Le monde vient de capteurs_source.lua (radar 360° du jeu, ou objets d'essai) ; ici on n'en garde que ce que nos vrais capteurs verraient.
-- En plus du contrat : PST_CAP (cap vrai de l'avion, pour tourner une carte), CAPTEURS_MARCHE (lu par le radar du jeu).
SYSTEME = "MISSION"
dofile(LockOn_Options.script_path.."reglages_capteurs.lua")
dofile(LockOn_Options.script_path.."reglages_contre_mesures.lua")
dofile(LockOn_Options.script_path.."radar_sol.lua")
local dossier = LockOn_Options.script_path.."Systems/"
local source, nom_source
if SOURCE_CAPTEURS then source, nom_source = SOURCE_CAPTEURS, "essai hors jeu" else source, nom_source = dofile(dossier.."capteurs_source.lua") end
local pistes = dofile(dossier.."capteurs_pistes.lua")
local fouille = dofile(dossier.."capteurs_sol.lua")
local passerelle = dofile(dossier.."capteurs_passerelle.lua")
passerelle.ouvrir()
local contacts_source = source.contacts
local function contacts(t) -- les avions du radar du jeu, plus les véhicules et navires de la passerelle
	local l = {}
	for _, c in ipairs(contacts_source(t)) do l[#l + 1] = c end
	for _, c in ipairs(passerelle.contacts()) do l[#l + 1] = c end
	return l
end
local tourelle = dofile(dossier.."capteurs_tourelle.lua")
local FT, KT, NM, PAS = 3.28084, 1.94384, 1852, 0.2 -- PAS : cinq fois par seconde
local rad, deg, sqrt = math.rad, math.deg, math.sqrt
local P = setmetatable({}, {__index = function(t, k) local h = get_param_handle(k) rawset(t, k, h) return h end})
local function publier(nom, v) if P[nom]:get() ~= v then P[nom]:set(v) end end
local function valeur(nom) return tonumber(P[nom]:get()) or 0 end
local function dire(t) if log and log.write then log.write("GLOBALEYE", log.INFO, "capteurs : "..t) end end
local function ecart(a) return (a + 180) % 360 - 180 end
-- un nom tout en chiffres deviendrait un nombre, un texte vide ferait planter l'écran
local function propre(s) s = tostring(s or ""):gsub("[;|%c%%]", " "):sub(1, 16) if s:match("^%s*$") then return "UNK" end return tonumber(s) and "T "..s or s end
local function arrondi(v) return math.floor(v + 0.5) end

local capteurs = get_base_data()
local ok_relief, Terrain = pcall(require, "terrain")
if not ok_relief then Terrain = nil end
local moi, t = {x = 0, z = 0, alt = 0, cap = 0, tangage = 0, roulis = 0, convergence = 0}, 0

-- ---------------------------------------------------------------- ce qu'un capteur peut voir
local function sol(x, z) local ok, y = pcall(function() return Terrain.GetHeight(x, z) end) return ok and tonumber(y) or 0 end
local function sur_mer(x, z) local ok, s = pcall(function() return Terrain.GetSurfaceType(x, z) end) return ok and (s == "sea" or s == "lake") end
local function distance(a, b) return sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) end
local function horizon(h1, h2) return 4120 * (sqrt(math.max(0, h1)) + sqrt(math.max(0, h2))) end -- mètres, atmosphère normale
local function degage(a, b) -- relief entre les deux
	if not Terrain or distance(a, b) > RELIEF_MAX then return true end
	local ok, vu = pcall(function() return Terrain.isVisible(a.x, a.alt, a.z, b.x, math.max(b.alt, sol(b.x, b.z) + 10), b.z) end)
	return not ok or vu == true or vu == nil or vu == 1
end
local function gisement(d) return ecart(deg(math.atan2(d.z - moi.z, d.x - moi.x)) - moi.cap) end
-- complète un contact brut : nature devinée quand le jeu ne la donne pas (bas sur l'eau = navire, sinon avion ; la vitesse corrigera)
local function detection(c)
	local d = {cle = c.cle, x = c.x, z = c.z, alt = c.alt, t = c.t, ami = c.ami, nom = NOM_AU_RADAR and (c.vrai_nom or c.nom) and propre(c.vrai_nom or c.nom) or nil, vrai_nom = c.vrai_nom or c.nom, cat = c.cat, cat_sure = c.cat ~= nil, libre = c.libre, unite = c.unite, noms = c.noms, nombre = c.nombre, v = c.v, vx = c.vx, vz = c.vz}
	if not d.cat then d.cat = c.alt - math.max(0, sol(c.x, c.z)) < 60 and sur_mer(c.x, c.z) and 2 or 1 end
	return d
end

-- ---------------------------------------------------------------- balayages : chaque capteur parcourt les contacts petit à petit, sur la durée d'un tour
local function balayage(bit, duree, voir)
	local B = {tour = 0, reste = 0, liste = {}, i = 0, lot = 1, vus = {}}
	function B.maj(marche)
		if not marche then B.liste, B.i, B.reste = {}, 0, 0 return end
		B.reste = B.reste - PAS
		if B.i >= #B.liste and B.reste <= 0.001 then
			B.reste, B.tour, B.i = duree(), B.tour + 1, 0
			B.liste = contacts(t)
			local vus = {} for _, c in ipairs(B.liste) do vus[c.cle] = B.vus[c.cle] end B.vus = vus -- oublie les anciens
			B.lot = math.ceil(#B.liste / math.max(1, B.reste / PAS - 1))
		end
		for _ = 1, B.lot do
			if B.i >= #B.liste then break end
			B.i = B.i + 1
			local c = B.liste[B.i]
			if B.vus[c.cle] ~= c.t and distance(c, moi) > 200 then -- déjà traité, ou nous-même
				B.vus[c.cle] = c.t
				local d = detection(c)
				if voir(d) then pistes.detecter(d, bit, B.tour) end
			end
		end
	end
	return B
end
local function mode_radar() local m = valeur("ORD_RADAR_MODE") return (m == 1 or m == 2) and m or 3 end
-- chance d'être vu à ce passage : le hasard décide, une piste au loin clignote donc avant de se perdre
local function chance(l, portee) return 1 / (1 + (l / portee) ^ 12) end
local function surface(nom)
	if nom then nom = tostring(nom):lower() for _, g in ipairs(SURFACES) do for k = 2, #g do if nom:sub(1, #g[k]) == g[k]:lower() then return g[1] end end end end
	return SURFACES.reference
end
local function dans_le_sol(d, l) -- sous nous, et ni approche ni éloignement : le radar ne le sépare plus du sol
	if d.alt - math.max(0, sol(d.x, d.z)) > DOPPLER.hauteur then return false end
	local p = pistes.voisine(d, 3000)
	if not p or not p.vitesse_connue then return false end
	return math.abs((p.vx * (d.x - moi.x) + p.vz * (d.z - moi.z)) / math.max(l, 1)) < DOPPLER.vitesse
end
local function radar_voit(d, portee)
	local l = distance(d, moi)
	if l > portee or l > horizon(moi.alt, d.alt) then return false end
	local c = 1
	if d.cat == 1 then
		c = chance(l, SURFACES.portee * (surface(d.vrai_nom) / SURFACES.reference) ^ 0.25)
		if dans_le_sol(d, l) then c = c * DOPPLER.reste end
	end
	return math.random() < c and degage(moi, d)
end
local principal = balayage(1, function() return RADAR_PRINCIPAL.tour[mode_radar()] end, function(d)
	local g, m = math.abs(gisement(d)), mode_radar()
	if g < RADAR_PRINCIPAL.mort or g > 180 - RADAR_PRINCIPAL.mort then return false end -- devant et derrière : rien
	if d.cat == 3 or (m == 1 and d.cat ~= 1) or (m == 2 and d.cat ~= 2) then return false end
	return radar_voit(d, RADAR_PRINCIPAL.portee)
end)
local l16 = {voulue = true, duree = 0, etat = 0, membres = {}}
local ventral = balayage(2, function() return RADAR_VENTRAL.tour end, function(d)
	if d.cat == 3 then -- plus un groupe est nombreux, mieux il se voit
		local roule, l = (d.v or 0) > RADAR_SOL.vitesse, distance(d, moi)
		local p = (roule and RADAR_SOL.mobile or RADAR_SOL.arret) * (d.nombre or 1) ^ 0.25
		if math.random() >= chance(l, p) or not radar_voit(d, RADAR_VENTRAL.portee) then return false end
		-- à l'arrêt : une piste seulement s'il a été vu à la caméra, ou si la Liaison 16 donne nos véhicules ; sinon une zone à fouiller
		local connue for k = 1, pistes.MAX do local q = pistes.cases[k] if q and q.unite == d.unite and d.unite then connue = q end end
		if roule or connue and connue.src[16] or d.ami and l16.etat == 2 then fouille.oublier(d.cle) return true end
		fouille.entendre(d, l, RADAR_VENTRAL.tour, t, connue ~= nil)
		return false
	end
	return d.cat == 2 and radar_voit(d, RADAR_VENTRAL.portee)
end)

-- ---------------------------------------------------------------- Liaison 16 : les amis équipés à portée donnent leur position et ce qu'ils voient autour d'eux
local function equipe(c)
	if c.ami ~= true or c.cat == 3 then return false end
	local n = c.vrai_nom or c.nom
	if not n then return true end
	n = n:lower()
	for _, k in ipairs(LIAISON.types) do if n:sub(1, #k) == k:lower() then return true end end
	return false
end
local reseau = balayage(8, function() return LIAISON.cycle end, function(d)
	if equipe(d) and distance(d, moi) < math.min(LIAISON.portee, horizon(moi.alt, d.alt)) then
		l16.membres[d.cle] = {x = d.x, z = d.z, alt = d.alt, t = d.t, cat = d.cat}
		d.nom, d.membre = d.vrai_nom and propre(d.vrai_nom), true
		return true
	end
	for cle, m in pairs(l16.membres) do
		if cle ~= d.cle and d.cat ~= 3 and distance(m, d) < math.min(LIAISON.portee_capteur, horizon(m.alt, d.alt)) and degage(m, d) then return true end
	end
	return false
end)
local function liaison(alim)
	local oui = alim and lire("LIAISON_16") > 0.5 and l16.voulue
	l16.duree = oui and l16.duree + PAS or 0
	local etat = not oui and 0 or l16.duree < LIAISON.entree and 1 or 2
	if etat ~= l16.etat then l16.etat = etat dire("Liaison 16 "..({[0] = "arrêtée", "entre dans le réseau", "en réseau"})[etat]) end
	reseau.maj(etat == 2)
	local nb = 0
	for cle, m in pairs(l16.membres) do if etat < 2 or t - m.t > 3 * LIAISON.cycle then l16.membres[cle] = nil else nb = nb + 1 end end
	publier("L16_ETAT", etat) publier("L16_NB", etat == 2 and nb + 1 or 0)
end

-- ---------------------------------------------------------------- IFF : tout seul à chaque cycle, ou sur ordre d'un opérateur (une piste, ou un secteur)
-- La réponse vient du vrai transpondeur de l'autre quand on le connaît (SRS, autre GlobalEye, nom dans la mission) ; sinon du jeu, qui ne sait dire que « même camp ».
-- p.iff : etat (1 interrogée, 2 trop loin, 3 angle mort, 4 masquée, 5 IDENT), via (1 jeu, 2 SRS, 3 GlobalEye, 4 mission), m1 à m3 (0 inconnu, 1 pas de réponse, 2 + code),
--   mc (0 inconnu, 1 non, 2 oui), m4 (0 inconnu, 1 valide, 2 pas de réponse, 3 mauvaise réponse, 4 notre clé manque).
-- Seul un mode 4 valide fait un ami. Pas de réponse ne fait jamais un hostile (sauf HOSTILE_SANS_REPONSE).
local function interroger(p)
	p.iff_t = t
	local x, z, alt = pistes.prevoir(p, t)
	local d, l = {x = x, z = z, alt = alt}, distance({x = x, z = z}, moi)
	local g = math.abs(gisement(d))
	local empeche = l > math.min(IFF.portee, horizon(moi.alt, alt)) and 2 or (g < RADAR_PRINCIPAL.mort or g > 180 - RADAR_PRINCIPAL.mort) and 3 or not degage(moi, d) and 4
	if empeche then p.iff = p.iff or {via = 0, m = {0, 0, 0}, mc = 0, m4 = 0} p.iff.etat = empeche return end
	local r = passerelle.repond(t, p.unite, x, z, p.cat == 1 and alt or nil, IFF.ecart + 0.004 * l)
	local q = {etat = 1, via = 1, m = {0, 0, 0}, mc = 0, m4 = 0}
	local cle = valeur("XPDR_CLE") > 0.5 -- la même clé sert à interroger
	if p.cat == 3 then q.m, q.mc, q.m4 = {1, 1, 1}, 1, 2 -- un véhicule n'a pas de transpondeur
	elseif r and r.via > 1 then
		q.via, q.etat = r.via, r.etat == 2 and 5 or 1
		local marche = r.etat > 0
		for k = 1, 3 do q.m[k] = marche and r.m[k] >= 0 and r.m[k] + 2 or 1 end
		q.mc = not marche and 1 or r.mc < 0 and 0 or r.mc + 1
		q.m4 = not marche and 2 or r.m4 == 2 and 3 or r.m4 == 1 and r.ami and 1 or 2 -- l'autre camp n'a pas notre clé : il ne répond pas
	else
		local ami = p.reponse
		if ami == nil and r then ami = r.ami end
		if ami == nil then q.via = 0 else q.m4 = ami and 1 or 2 end
	end
	if not cle then q.m4 = 4 end
	p.iff = q
	if p.manuel or p.cat == 3 then return end
	if q.m4 == 1 then p.id, p.par_iff, p.silences = 2, true, 0
	elseif q.m4 == 2 or q.m4 == 3 then
		p.silences = (p.silences or 0) + 1
		if p.par_iff and p.id == 2 and p.silences >= IFF.silences then p.id, p.par_iff = 1, nil end
		if q.m4 == 2 and p.id == 1 and HOSTILE_SANS_REPONSE then p.id = 3 end
	end
end
local compteurs = {}
local function ordre(nom) -- vrai quand un compteur a changé, avec le sens
	local v, avant = valeur(nom), compteurs[nom]
	compteurs[nom] = v
	return avant and v ~= avant and (v > avant and 1 or -1) or nil, avant and math.abs(v - avant) -- sens, nombre d'appuis
end
local function identifier(radar)
	local n = ordre("ORD_IFF") and valeur("ORD_IFF_PISTE")
	local secteur = ordre("ORD_IFF_SECT") and {az = valeur("ORD_IFF_AZ"), demi = valeur("ORD_IFF_DEMI"), n = 0, amis = 0}
	local auto = valeur("ORD_IFF_COUPE") < 0.5
	local amis, muets = 0, 0
	for k = 1, pistes.MAX do
		local p = pistes.cases[k]
		if p then
			if p.src[8] and p.reponse and not p.manuel then p.id = 2 end -- la liaison donne l'identité
			if p.cat == 3 and p.reponse and l16.etat == 2 and not p.manuel then p.id = 2 end -- véhicules amis : connus par la liaison, ils ne répondent pas à l'IFF
			if radar and (p.src[1] or p.src[2]) and (p.num == n or auto and t - (p.iff_t or -99) >= IFF.cycle) then interroger(p) end
			if secteur and radar and (p.src[1] or p.src[2]) and math.abs(ecart(gisement(p) + moi.cap + moi.convergence - secteur.az)) <= secteur.demi then
				interroger(p)
				if p.iff.etat == 1 or p.iff.etat == 5 then secteur.n, secteur.amis = secteur.n + 1, secteur.amis + (p.iff.m4 == 1 and 1 or 0) end
			end
			if p.iff then amis, muets = amis + (p.iff.m4 == 1 and 1 or 0), muets + ((p.iff.m4 == 2 or p.iff.m4 == 3) and 1 or 0) end
		end
	end
	if secteur then publier("IFF_S_N", radar and secteur.n or -1) publier("IFF_S_AMIS", secteur.amis) publier("IFF_S_REP", valeur("IFF_S_REP") + 1) end
	publier("IFF_MARCHE", not radar and 0 or auto and 1 or 2) publier("IFF_AMIS", amis) publier("IFF_MUETS", muets) publier("IFF_SOURCE", passerelle.codes)
	if ordre("ORD_ID_N") then
		local p, v = pistes.par_numero(valeur("ORD_ID_PISTE")), valeur("ORD_ID")
		if p and v >= 1 and v <= 4 then p.id, p.manuel = v, true elseif p then p.id, p.manuel, p.iff_t = 1, nil, nil end -- 0 : rendre la piste au calcul
	end
end

-- ---------------------------------------------------------------- écoute radar : chaque émetteur garde sa ligne ; il donne son nom à la piste dans la même direction
local MAX_ESM, lignes = 12, {}
-- Un radar au sol ou un navire ne donne qu'une direction : Systems/capteurs_sites.lua le situe en croisant ses directions pendant qu'on avance.
dofile(LockOn_Options.script_path.."zones_sam.lua")
local sites = dofile(dossier.."capteurs_sites.lua")
local function volant(nom) for k = 1, pistes.MAX do local p = pistes.cases[k] if p and p.cat == 1 and (p.nom_esm == nom or p.nom == nom) then return true end end end
local function avion_connu(nom) nom = tostring(nom):lower() for _, g in ipairs(SURFACES) do for k = 2, #g do if nom:sub(1, #g[k]) == g[k]:lower() then return true end end end end
local function estimee(p) return p.estime end -- position calculée à l'écoute, vue par aucun capteur
local function famille(p, f) -- f vu à la caméra sur cette piste ? sans f : le premier site reconnu
	if not p.nom then return end
	for n in pairs(p.noms or {[p.vrai_nom or p.nom] = true}) do local z = ZONE_SAM(n) if z and (not f and z.portee > 0 or z.famille == f) or n == f then return z or {portee = 0, famille = f} end end
end
-- sites et pistes : à partir de 5 milles d'erreur un site devient une piste, à l'endroit estimé ; vu seul par un capteur dans l'ellipse, c'est lui, supposé ; reconnu à la caméra, c'est sûr
local function pister()
	for k = 1, sites.MAX do
		local s = sites.cases[k]
		if s then
			local p, seul, nb, sur = s.num and pistes.par_numero(s.num), nil, 0, nil
			if not p then s.num = nil end
			if s.etat >= 2 then
				local cat = s.nature == "mer" and 2 or s.nature and 3 or sur_mer(s.x, s.z) and 2 or 3
				for i = 1, pistes.MAX do
					local q = pistes.cases[i]
					if q and q.cat == cat and not estimee(q) and sites.dedans(s, q, t) then
						nb, seul = nb + 1, q
						if famille(q, s.famille) then sur = q end
					end
				end
				local vu = sur or s.etat == 3 and nb == 1 and seul or nil
				if vu then
					if p and p ~= vu and estimee(p) then if p.ne < vu.ne then vu.num = p.num end pistes.oublier(p) end -- la piste garde le numéro que l'équipage connaît
					p, s.num = vu, vu.num
					p.nom_esm = p.nom_esm or s.nom
					if sur then sites.confirmer(s, p) end
				elseif s.etat == 3 and s.emis and (not p or estimee(p)) then
					if not p then
						p = pistes.detecter({cle = "G"..s.cle, seule = true, x = s.x, z = s.z, alt = 0, t = t, cat = cat, cat_sure = true, nom_esm = s.nom}, 4, 0)
						if p then p.estime, s.num = true, p.num dire(string.format("%s situé à l'écoute, erreur %.1f NM, %.0f NM au %.0f", s.nom, sites.erreur(s, t) / NM, distance(s, moi) / NM, (moi.cap + gisement(s)) % 360)) end
					end
					if p then p.x, p.z, p.alt, p.t, p.cat = s.x, s.z, math.max(0, sol(s.x, s.z)), t, cat end
				end
				if p and s.emis then p.src[4] = t if s.signal >= 2 and p.id == 1 and not p.manuel then p.id = 3 end end
				s.ami = p and p.id == 2 or false
			end
		end
	end
	for i = 1, pistes.MAX do -- trouvé à la caméra sans l'avoir entendu
		local p = pistes.cases[i]
		local z = p and p.id ~= 2 and famille(p)
		if p and estimee(p) then local lie for k = 1, sites.MAX do lie = lie or sites.cases[k] and sites.cases[k].num == p.num end if not lie then pistes.oublier(p) end end -- son site n'existe plus
		if z then
			local deja for k = 1, sites.MAX do local s = sites.cases[k] if s and s.etat == 4 and (s.num == p.num or distance(s, p) < NM and s.famille == z.famille) then deja = true end end
			if not deja then sites.vu_camera(p, z, t) end
		end
	end
end
-- SITk : etat + 10 x émet + 100 x ligne d'écoute ; ellipse en un seul nombre : grand axe et petit axe (dixièmes de mille), direction du grand axe / 2
local function montrer_sites()
	for k = 1, sites.MAX do
		local s, q = sites.cases[k], "SIT"..k
		if s and s.ami then s = nil end
		local etat = s and (s.double and 1 or s.etat) or 0
		publier(q.."_ETAT", s and etat + (s.emis and 10 or 0) + 100 * s.ligne or 0) publier(q.."_NOM", s and s.nom or "UNK") publier(q.."_ZONE", s and arrondi(s.portee * 10) or 0)
		local place = s and etat >= 2
		local a, b = 0, 0 if place then a, b = sites.erreur(s, t) end
		publier(q.."_X", place and arrondi(s.x / 100) * 100 or 0) publier(q.."_Z", place and arrondi(s.z / 100) * 100 or 0)
		publier(q.."_ELL", place and etat < 4 and math.min(999, arrondi(a / NM * 10)) * 10000 + math.min(99, arrondi(b / NM * 10)) * 100 + math.floor(s.axe % 180 / 2) or 0)
		publier(q.."_AGE", s and math.floor((t - s.vu) / 10) or 0) publier(q.."_PISTE", place and s.num or 0)
	end
end
local function ecouter(marche)
	local entendus, nb = {}, 0
	if marche then for _, e in ipairs(source.emetteurs(t)) do entendus[e.cle] = e end end
	for i = 1, MAX_ESM do local l = lignes[i] if l and not entendus[l.cle] then lignes[i] = nil end end
	for i = 1, MAX_ESM do local l = lignes[i] if l then lignes[i] = entendus[l.cle] entendus[l.cle] = nil end end
	for _, e in pairs(entendus) do
		local libre
		for i = 1, MAX_ESM do if not lignes[i] then libre = i break end end
		if not libre then for i = 1, MAX_ESM do if lignes[i].etat < e.etat then libre = i break end end end -- plein : le plus dangereux passe
		if libre then lignes[libre] = e end
	end
	for i = 1, MAX_ESM do
		local e, q = lignes[i], "ESM"..i
		local zone = e and ZONE_SAM(e.nom)
		local nom = e and propre(zone and zone.nom or e.nom) or "UNK" -- « SA-6 » plutôt que le nom du jeu
		publier(q.."_ETAT", e and e.etat or 0) publier(q.."_NOM", nom)
		publier(q.."_REL", e and arrondi(ecart(e.rel) * 10) / 10 or 0) publier(q.."_FORCE", e and math.max(0, math.min(1, arrondi(e.force * 100) / 100)) or 0)
		local loin, ami = 0, 0 -- distance de la piste entendue ; un ami, et lui seul, dans cette direction
		if e then
			nb = nb + 1
			local choix, mieux = nil, 3 -- degrés
			if not zone then for k = 1, pistes.MAX do -- un avion : son écho radar dans la même direction prend son nom
				local p = pistes.cases[k]
				if p and p.cat == 1 and p.id ~= 2 then
					local a = math.abs(ecart(gisement(p) - e.rel)) + ((p.nom_esm or p.nom) and (p.nom_esm or p.nom) ~= nom and 3 or 0)
					if a < mieux then choix, mieux = p, a end
				end
			end end
			local site = not choix and (zone or not avion_connu(e.nom) and not volant(nom)) and sites.entendre(e, zone, nom, i, t, moi)
			if site then
				site.signal = e.etat
				if site.etat >= 2 then loin = math.max(0.1, arrondi(distance(site, moi) / NM * 10) / 10) end -- distance estimée, jamais la vraie
				if site.ami then ami = 1 end
			end
			if choix then
				choix.src[4] = t
				if not choix.nom_esm and e.nom then choix.nom_esm = nom end
				if e.etat >= 2 and choix.id == 1 and not choix.manuel then choix.id = 3 end -- il nous vise
				loin = math.max(0.1, arrondi(distance(choix, moi) / NM * 10) / 10)
			elseif e.etat >= 2 then for k = 1, pistes.MAX do
				local p = pistes.cases[k]
				if p and p.id == 2 and math.abs(ecart(gisement(p) - e.rel)) < 3 and (not (p.nom_esm or p.nom) or (p.nom_esm or p.nom) == nom) then ami = 1 end
			end end
		end
		publier(q.."_DIST", loin) publier(q.."_AMI", ami)
	end
	publier("ESM_NB", nb)
	if marche then sites.vieillir(t, moi) pister() else sites.vider() end
	montrer_sites()
end

-- ---------------------------------------------------------------- détecteur de départ missile : MAW_ETAT 0 arrêt, 1 veille, 2 missile, -1 pas donné par ce jeu ; les trois plus proches (MAW_, MAW2_, MAW3_). TYPE : 1 infrarouge, 2 radar, 0 inconnu
local function guetter(marche)
	local l = marche and passerelle.guetter(t)
	local vus = {}
	for _, q in ipairs(l or {}) do if q.dist < DETECTEUR_MISSILE.portee then vus[#vus + 1] = q end end
	table.sort(vus, function(a, b) return a.dist < b.dist end)
	publier("MAW_ETAT", not marche and 0 or not l and -1 or vus[1] and 2 or 1) publier("MAW_NB", math.min(3, #vus))
	for k = 1, 3 do local m, q = vus[k], "MAW"..(k > 1 and k or "").."_"
		publier(q.."REL", m and arrondi(gisement(m)) or 0) publier(q.."DIST", m and arrondi(m.dist / NM * 10) / 10 or 0) publier(q.."TYPE", m and m.type or 0)
	end
end

-- ---------------------------------------------------------------- tourelle
local function position(v, plus, moins, n) -- N42 10.80, comme les pages de navigation
	local s = v < 0 and moins or plus
	local m = math.floor(math.abs(v) * 6000 + 0.5)
	return string.format("%s%0"..n.."d %05.2f", s, math.floor(m / 6000), (m % 6000) / 100)
end
-- F sans piste choisie : la cible la plus proche de la croix, connue ou non du radar ; rien dessous : le point du sol
local function verrouiller()
	local choix, unite, mieux = nil, nil, tourelle.champ * TOURELLE.verrou
	local function essayer(c, x, z, alt, est_unite)
		local a, s, d = tourelle.viser(moi, x, z, alt)
		if est_unite and deg(math.atan(TOURELLE.tailles[c.cat] / math.max(1, d))) * 936 / tourelle.champ < TOURELLE.pixels_voir then return end -- trop petite à l'image : il faut zoomer
		local e = sqrt((ecart(a - tourelle.az) * math.cos(rad(s))) ^ 2 + (s - tourelle.site) ^ 2)
		if e < mieux and d < TOURELLE.portee_identification and (c.src and t - (c.src[16] or -99) < 5 or degage(moi, {x = x, z = z, alt = alt})) then choix, unite, mieux = c, est_unite, e end
	end
	local connues = {}
	for k = 1, pistes.MAX do local p = pistes.cases[k] if p and not estimee(p) then if p.unite then connues[p.unite] = true end essayer(p, pistes.prevoir(p, t)) end end
	for id, u in pairs(passerelle.unites) do if not connues[id] then essayer(u, u.x, u.z, u.alt, true) end end
	if unite then -- un véhicule d'un groupe : la piste est celle du groupe
		local g for _, c in ipairs(passerelle.contacts()) do if c.unite == choix.id or not g and c.cat == 3 and choix.cat == 3 and c.ami == choix.ami and math.abs(c.x - choix.x) < PASSERELLE.groupe and math.abs(c.z - choix.z) < PASSERELLE.groupe then g = c end end
		if g then g.cat_sure = true choix = pistes.detecter(g, 16, 0) else choix = nil end
	end
	if choix then P.ORD_TUR_PISTE:set(choix.num) end
end
-- la vraie identification : il faut la voir assez grande, assez longtemps. Rend 0 rien, 1 à 99 en cours, 100 fait, -1 zoomer, -2 trop loin
local function reconnaitre(p)
	if not p or not tourelle.cale or not p.vrai_nom then return 0 end
	p.src[16] = t
	if p.nom then return 100 end
	local d = math.max(1, tourelle.dist)
	local taille = deg(math.atan(TOURELLE.tailles[p.cat] / d)) * 936 -- 936 : largeur de l'image en pixels
	if d > TOURELLE.portee_identification or taille / TOURELLE.champ_min < TOURELLE.pixels then return -2 end
	if taille / tourelle.champ < TOURELLE.pixels then return -1 end
	if not degage(moi, p) then return 0 end
	p.vue = (p.vue or 0) + PAS
	if p.vue >= TOURELLE.duree then p.nom = propre(p.vrai_nom) return 100 end
	return math.max(1, arrondi(p.vue / TOURELLE.duree * 99))
end
-- Laser de désignation : la tache suit la visée de la caméra. LAS_ETAT : 0 sécurité, 1 armé, 2 rien à éclairer (ni sol ni piste sous la croix, trop loin, ou avion au sol),
-- 3 éclaire (vraie tache dans le jeu), 4 émet sans tache : ce jeu ne le permet pas (invité d'un serveur, ou passerelle absente).
local function laser(marche)
	local arme, tir = valeur("ORD_LAS_ARME") > 0.5, valeur("ORD_LAS_TIR") > 0.5
	if not marche then if arme or tir then publier("ORD_LAS_ARME", 0) publier("ORD_LAS_TIR", 0) end arme, tir = false, false end
	local etat, vu = arme and 1 or 0, nil
	if arme and tir then
		local p = tourelle.mode == 3 and tourelle.piste > 0 and pistes.par_numero(tourelle.piste)
		if p then local x, z, alt = pistes.prevoir(p, t) if p.cat ~= 1 then vu = {x = x, y = alt + 1, z = z} end
		elseif tourelle.point then vu = {x = tourelle.point.x, y = sol(tourelle.point.x, tourelle.point.z) + 0.5, z = tourelle.point.z} end
		if vu and (math.sqrt((vu.x - moi.x) ^ 2 + (vu.z - moi.z) ^ 2 + (vu.y - moi.alt) ^ 2) > LASER.portee or valeur("S_SOL_VOL") > 0.5) then vu = nil end
		etat = vu and (passerelle.tache(t) and 3 or 4) or 2
	end
	passerelle.eclairer(vu, valeur("ORD_LAS_CODE"))
	publier("LAS_ETAT", etat)
end
-- vingt fois par seconde : visée et zoom, pour une caméra sans à-coups
local function mener(marche, dt, t)
	if marche then
		tourelle.maj(dt, t, moi, {az = valeur("ORD_TUR_AZ"), site = valeur("ORD_TUR_SITE"), zoom = valeur("ORD_TUR_ZOOMER"), piste = valeur("ORD_TUR_PISTE")}, pistes, sol)
	else tourelle.arreter() end
	publier("TUR_CAP", (moi.cap + tourelle.az) % 360) publier("TUR_SITE_FIN", tourelle.site) publier("TUR_AZ_FIN", tourelle.az) -- sans arrondi, pour Systems/boule.lua et les repères sur l'image
	publier("TUR_CHAMP", tourelle.champ) publier("TUR_MODE", tourelle.mode) publier("TUR_PISTE", tourelle.piste)
	-- point du monde regardé et sa vitesse : la boule le vise elle-même, à chaque image
	local v = tourelle.vise
	if v then publier("TUR_BX", v.x) publier("TUR_BZ", v.z) publier("TUR_BY", v.alt) publier("TUR_BVX", v.vx) publier("TUR_BVZ", v.vz) end
	publier("TUR_TENU", v and 1 or 0)
end
local function pointer(marche)
	local vers, verrou = ordre("ORD_TUR_POINT"), ordre("ORD_TUR_VERROU")
	local zoom, appuis = ordre("ORD_TUR_ZOOM")
	if marche then
		local p = tourelle.piste > 0 and pistes.par_numero(tourelle.piste)
		local u = p and p.unite and passerelle.unite(p.unite)
		if u and distance(u, moi) < TOURELLE.portee_identification and degage(moi, u) then p.x, p.z, p.alt, p.vx, p.vz, p.va, p.t = u.x, u.z, u.alt, u.vx, u.vz, 0, u.t p.vue_exacte = u elseif p then p.vue_exacte = nil end -- l'image la montre : suivi sans attendre le radar
		if vers then -- point désigné sur une carte : est et nord vrais depuis l'avion, ramenés dans la grille du jeu
			local est, nord, c, s = valeur("ORD_TUR_PX"), valeur("ORD_TUR_PY"), math.cos(rad(moi.convergence)), math.sin(rad(moi.convergence))
			local x, z = moi.x + est * s + nord * c, moi.z + est * c - nord * s
			tourelle.fixer(x, z, math.max(0, sol(x, z)))
		elseif verrou then verrouiller() end
		-- caméra menée par l'écran du radar : le champ se règle tout seul sur la largeur de sol voulue
		local poste, large = valeur("ORD_TUR_SUIVI"), valeur("ORD_TUR_LARGE")
		if poste > 0 and large > 0 and valeur("EOP"..poste.."_CAM") > 0.5 and tourelle.dist > 1 then
			tourelle.regler(deg(2 * math.atan(large / 2 / tourelle.dist)))
		end
		if zoom then tourelle.zoom((zoom > 0 and 1 or -1) * math.min(20, appuis)) end
	end
	laser(marche)
	for k = 1, pistes.MAX do local p = pistes.cases[k] if p then p.suivie = p.num == tourelle.piste end end
	local vue = tourelle.piste > 0 and pistes.par_numero(tourelle.piste)
	publier("TUR_IDENT", marche and tourelle.mode == 3 and reconnaitre(vue) or 0)
	publier("TUR_AZ", arrondi(tourelle.az * 10) / 10) publier("TUR_SITE", arrondi(tourelle.site * 10) / 10)
	publier("TUR_DIST", arrondi(tourelle.dist / NM * 10) / 10)
	publier("TUR_VU", tourelle.point and 1 or 0) if tourelle.point then publier("TUR_GX", arrondi(tourelle.point.x)) publier("TUR_GZ", arrondi(tourelle.point.z)) end -- point du sol sous la croix, grille du jeu
	local g = tourelle.point and lo_to_geo_coords(tourelle.point.x, tourelle.point.z)
	publier("TUR_LAT", g and position(g.lat, "N", "S", 2) or "---") publier("TUR_LON", g and position(g.lon, "E", "W", 3) or "---")
end

-- ---------------------------------------------------------------- image radar du sol, demandée par un poste. Dessin : Systems/radar_sol.lua, à chaque place.
-- SOL_ETAT : 1 acceptée, -1 radar ventral coupé, -2 trop près de la route de l'avion, -3 trop loin, -4 trop près. SOL_DE, SOL_DN : centre de l'image vu de l'avion (mètres, est et nord vrais). SOL_AXE : direction du haut de l'image.
-- Tant qu'un poste regarde l'image, la même zone est reprise toutes les RADAR_IMAGE.repos secondes ; ORD_SOL_FRZ = 1 arrête tout. SOL_COTE : -1 zone à gauche de l'avion, 1 à droite.
local image, prochaine, attente_image, age_image = nil, nil, 0, 0 -- age_image : secondes depuis le départ de la dernière image
local function former_image(x, z, rang, d, g)
	local l, q = RADAR_IMAGE.largeurs[rang] * NM, {x = x, z = z, rang = rang, cote = g < 0 and -1 or 1}
	local ux, uz, pas, N, nb = (x - moi.x) / d, (z - moi.z) / d, l / RADAR_IMAGE.points, RADAR_IMAGE.points, 0
	q.axe = deg(math.atan2(uz, ux))
	local function echo(ex, ez, signe)
		local i, j = arrondi(((ez - z) * ux - (ex - x) * uz) / pas + N / 2 + 0.5), arrondi(((ex - x) * ux + (ez - z) * uz) / pas + N / 2 + 0.5)
		if i >= 1 and i <= N and j >= 1 and j <= N and nb < RADAR_IMAGE.echos then nb = nb + 1 publier("SOL_E"..nb, signe * (i * 1000 + j)) end
	end
	for _, u in pairs(passerelle.unites) do
		if u.cat == 2 then local v = math.max(u.v, 0.1) for k = -70, 70, math.max(pas, 14) do echo(u.x + u.vx / v * k, u.z + u.vz / v * k, -1) end -- un navire : une barre dans le sens de sa route
		elseif u.v < RADAR_IMAGE.immobile then echo(u.x, u.z, 1) end
	end
	for k = nb + 1, RADAR_IMAGE.echos do publier("SOL_E"..k, 0) end
	publier("SOL_X", arrondi(x)) publier("SOL_Z", arrondi(z)) publier("SOL_L", l) publier("SOL_AX", moi.x) publier("SOL_AZ", moi.z) publier("SOL_ALT", moi.alt) publier("SOL_CAP", arrondi((q.axe - g) * 10) / 10)
	publier("SOL_N", valeur("SOL_N") + 1)
	q.n = valeur("SOL_N")
	return q
end
local function photographier(marche)
	if ordre("ORD_SOL") then
		local e, n, c, s = valeur("ORD_SOL_PX"), valeur("ORD_SOL_PY"), math.cos(rad(moi.convergence)), math.sin(rad(moi.convergence))
		local x, z = moi.x + e * s + n * c, moi.z + e * c - n * s
		local rang = math.max(1, math.min(#RADAR_IMAGE.largeurs, valeur("ORD_SOL_L")))
		local d, g = distance({x = x, z = z}, moi), gisement({x = x, z = z})
		local etat = RADAR_IMAGE.etat(marche, rang, d, g)
		if etat == 1 then
			publier("SOL_ZONE", valeur("SOL_ZONE") + 1) publier("ORD_SOL_FRZ", 0)
			image, prochaine, attente_image = former_image(x, z, rang, d, g), nil, 0 age_image = 0
		end
		publier("SOL_ETAT", etat) publier("SOL_REP", valeur("SOL_REP") + 1)
	end
	if image then
		-- nouvelle prise de la même zone : ses repères ne changent que quand elle s'affiche
		age_image, attente_image = age_image + PAS, attente_image - PAS
		local fini, regarde = valeur("EOP_SOLFAIT"), false
		for i = 1, 5 do regarde = regarde or valeur("OPS"..i.."_SOL") > 0.5 end
		if prochaine and fini >= prochaine.n then image, prochaine = prochaine, nil end
		if not prochaine and fini >= image.n and marche and regarde and valeur("SOL_PATCH") > 0.5 and valeur("ORD_SOL_FRZ") < 0.5 then
			if age_image >= math.max(RADAR_IMAGE.repos, RADAR_IMAGE.duree(image.rang, distance(image, moi)) + 3) and attente_image <= 0 then
				attente_image = 2 -- refusée (trop loin, angle mort) : on garde l'image, on réessaie bientôt
				local d, g = distance(image, moi), gisement(image)
				if RADAR_IMAGE.etat(true, image.rang, d, g) == 1 then prochaine, age_image = former_image(image.x, image.z, image.rang, d, g), 0 end
			end
		end
		publier("SOL_COTE", image.cote)
		local dn, de, c, s = image.x - moi.x, image.z - moi.z, math.cos(rad(moi.convergence)), math.sin(rad(moi.convergence))
		publier("SOL_DE", arrondi(de * c + dn * s)) publier("SOL_DN", arrondi(dn * c - de * s)) publier("SOL_AXE", arrondi((image.axe + moi.convergence) * 100) / 100)
	end
end

-- éventail (RBM, GMT, HRM) : ce qui roule. SOL_GX, SOL_GZ : place de l'avion à ce moment (grille). Le terrain est calculé à chaque place, d'où elle voit l'avion.
local reste_mobile = 0
local function eventail(marche)
	publier("SOL_MARCHE", marche and 1 or 0)
	if valeur("ORD_SOL_FRZ") > 0.5 then return end
	local vu = false for i = 1, 5 do vu = vu or valeur("OPS"..i.."_SOL") > 0.5 end
	if not vu or not marche then reste_mobile = 0 return end
	reste_mobile = reste_mobile - PAS
	local mode = valeur("ORD_SOL_MODE")
	if not (mode == 2 or mode == 1 and valeur("ORD_SOL_P") <= 4) or reste_mobile > 0 then return end -- aussi par-dessus la carte RBM jusqu'à 40 NM
	reste_mobile = RADAR_IMAGE.tour_mobile
	local nb, c, s, g = 0, math.cos(rad(moi.convergence)), math.sin(rad(moi.convergence)), RADAR_IMAGE.grain_mobile
	for _, u in pairs(passerelle.unites) do
		local d = math.max(1, distance(u, moi))
		-- vu seulement s'il s'approche ou s'éloigne assez vite, comme un vrai radar Doppler
		if nb < RADAR_IMAGE.mobiles and d < RADAR_IMAGE.portee_mobile * NM and math.abs(u.vx * (u.x - moi.x) + u.vz * (u.z - moi.z)) / d > RADAR_IMAGE.vitesse_mobile and math.random() < 0.9 and degage(moi, u) then
			local dn, de = u.x - moi.x, u.z - moi.z
			nb = nb + 1 publier("SOL_G"..nb, (arrondi((de * c + dn * s) / g) + 500) * 1000 + arrondi((dn * c - de * s) / g) + 500)
		end
	end
	for k = nb + 1, RADAR_IMAGE.mobiles do publier("SOL_G"..k, 0) end
	publier("SOL_GX", moi.x) publier("SOL_GZ", moi.z)
end

-- ---------------------------------------------------------------- publication
local CLASSES = {"UNK", "SHIP", "VEHICLE"}
local function nommer(p) -- texte et certitude : 0 classe seulement, 1 supposé d'après son radar, 2 certain
	local n = p.groupe or 1
	if p.nom then
		if n < 2 then return p.nom, 2 end
		local types = 0 for _ in pairs(p.noms) do types = types + 1 end
		return types == 1 and n.."x "..p.nom or p.nom.." +"..(n - 1), 2
	end
	if p.nom_esm then return p.nom_esm, 1 end
	return n > 1 and n.." VEH" or CLASSES[p.cat] or "UNK", 0
end
local function montrer()
	local nb, c, s = 0, math.cos(rad(moi.convergence)), math.sin(rad(moi.convergence))
	for k = 1, pistes.MAX do
		local p, q = pistes.cases[k], "PST"..k
		if p and not p.sure then p = nil end
		publier(q.."_ID", p and p.id or 0)
		local nom, sur = "UNK", 0
		if p then nom, sur = nommer(p) end
		publier(q.."_NOM", nom) publier(q.."_IDENT", sur)
		-- IFF en trois nombres de sept chiffres au plus : état + 10 mc + 100 m4 + 1000 source ; m1 x 10000 + m2 ; m3
		local f = p and p.iff
		publier(q.."_IFF", f and f.etat + 10 * f.mc + 100 * f.m4 + 1000 * f.via or 0) publier(q.."_M12", f and f.m[1] * 10000 + f.m[2] or 0) publier(q.."_M3", f and f.m[3] or 0)
		if p then
			nb = nb + 1
			local x, z, alt = pistes.prevoir(p, t)
			local dn, de = x - moi.x, z - moi.z
			publier(q.."_CAT", p.cat) publier(q.."_NUM", p.num)
			publier(q.."_X", arrondi(de * c + dn * s)) publier(q.."_Y", arrondi(dn * c - de * s)) -- de la grille du jeu au nord vrai
			publier(q.."_ALT", p.cat == 1 and math.max(0, arrondi(alt * FT / 100) * 100) or p.cat == 3 and math.max(0, arrondi(alt * FT)) or 0)
			publier(q.."_VIT", arrondi(sqrt(p.vx ^ 2 + p.vz ^ 2) * KT))
			publier(q.."_RTE", arrondi(deg(math.atan2(p.vz, p.vx)) + moi.convergence) % 360)
			publier(q.."_AGE", math.max(0, math.floor(t - p.t))) publier(q.."_SRC", pistes.sources(p, t))
		end
	end
	for k = 1, ZONES_SOL.max do local z, q = fouille.cases[k], "ZSOL"..k publier(q.."_T", z and z.taille / NM or 0) publier(q.."_X", z and arrondi(z.x / 100) * 100 or 0) publier(q.."_Z", z and arrondi(z.z / 100) * 100 or 0) end
	publier("PST_MX", moi.x) publier("PST_MZ", moi.z) -- place de l'avion à cet instant : les écrans des postes en déduisent ce qu'il a parcouru depuis
	publier("PST_NB", nb) publier("PST_CAP", arrondi((moi.cap + moi.convergence) * 100) / 100 % 360) publier("PST_CONV", arrondi(moi.convergence * 100) / 100)
end

-- ---------------------------------------------------------------- boucle
local attente, journal, premier = 0, 0, true
local function placer()
	moi.x, moi.alt, moi.z = capteurs.getSelfCoordinates()
	moi.cap = (360 - deg(capteurs.getHeading())) % 360
end
local function situer()
	placer()
	moi.tangage, moi.roulis = capteurs.getPitch and deg(capteurs.getPitch()) or 0, capteurs.getRoll and deg(capteurs.getRoll()) or 0
	-- angle entre le nord de la grille et le nord vrai, ici
	local a, b = lo_to_geo_coords(moi.x, moi.z), lo_to_geo_coords(moi.x + 2000, moi.z)
	moi.convergence = deg(math.atan2((b.lon - a.lon) * math.cos(rad(a.lat)), b.lat - a.lat))
end
function sur_commande(nom, v)
	if nom == "LIAISON_DONNEES" and v > 0.5 then l16.voulue = not l16.voulue end -- même bascule que dans le modèle de vol (poste.h)
end
function sur_temps(dt)
	attente = attente + dt
	local alim = valeur("MISSION_ALIM") > 0.5
	if alim then
		passerelle.maj(t + attente)
		passerelle.annoncer(t + attente, valeur("XPDR_ETAT"), valeur("XPDR_M1"), valeur("XPDR_M2"), valeur("XPDR_M3"), valeur("XPDR_M4") == 1 and 1 or 0, valeur("XPDR_MC"))
	end
	if attente < PAS - 0.001 then placer() mener(alim and lire("OPTRONIQUE_MISSION") > 0.5, dt, t + attente) return end
	attente = 0
	t = t + PAS
	situer()
	local radar = alim and lire("RADAR_MISSION") > 0.5
	publier("CAPTEURS_MARCHE", alim and (radar or l16.etat == 2) and 1 or 0)
	if alim then
		source.maj(t, moi)
		pistes.regard = tourelle.point
		pistes.vieillir(t, moi)
	else pistes.vider() end
	principal.maj(radar) ventral.maj(radar and mode_radar() ~= 1)
	if radar and mode_radar() ~= 1 then
		for k = 1, pistes.MAX do local p = pistes.cases[k] if p and p.cat == 3 and p.unite and p.src[16] then fouille.oublier("U"..p.unite) end end
		fouille.maj(t, moi)
	else fouille.vider() end
	liaison(alim)
	identifier(radar)
	ecouter(alim and lire("AUTOPROTECTION") > 0.5) guetter(alim and lire("AUTOPROTECTION") > 0.5)
	local boule = alim and lire("OPTRONIQUE_MISSION") > 0.5
	pointer(boule) mener(boule, dt, t)
	photographier(radar and mode_radar() ~= 1)
	eventail(radar and mode_radar() ~= 1)
	montrer()
	journal = journal - PAS
	if JOURNAL_CAPTEURS and alim and (journal <= 0 or premier and valeur("PST_NB") > 0) then
		if valeur("PST_NB") > 0 then premier = false end
		journal = 30
		dire(string.format("%d contacts, %d pistes, %d émetteurs, cap %.0f, tangage %.1f, roulis %.1f | %s", #contacts(t), valeur("PST_NB"), valeur("ESM_NB"), moi.cap, moi.tangage, moi.roulis, (source.resume and source.resume() or "").." | "..passerelle.resume()))
		for k = 1, 3 do local p = pistes.cases[k] if p then dire(string.format("piste %d : id %d, cat %d, %.0f NM au %.0f, %d ft, %d kt, sources %d, %s", p.num, p.id, p.cat, distance(p, moi) / NM, (gisement(p) + moi.cap) % 360, valeur("PST"..k.."_ALT"), valeur("PST"..k.."_VIT"), valeur("PST"..k.."_SRC"), p.nom or "UNK")) end end
	end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
montrer() guetter(false)
for _, k in ipairs({"TUR_LAT", "TUR_LON"}) do P[k]:set("---") end
ecouter(false)
for _, k in ipairs({"SOL_N", "SOL_X", "SOL_Z", "SOL_L", "SOL_AX", "SOL_AZ", "SOL_ALT", "SOL_CAP", "SOL_DE", "SOL_DN", "SOL_AXE", "SOL_ETAT", "SOL_REP", "SOL_MARCHE", "SOL_ZONE", "SOL_COTE", "SOL_GX", "SOL_GZ", "PST_MX", "PST_MZ", "PST_CONV", "TUR_VU", "TUR_GX", "TUR_GZ", "ORD_SOL_FRZ"}) do P[k]:set(0) end
for k = 1, RADAR_IMAGE.mobiles do P["SOL_G"..k]:set(0) end
for k = 1, RADAR_IMAGE.echos do P["SOL_E"..k]:set(0) end
dire("source : "..nom_source..(Terrain and ", relief lu" or ", relief absent"))
