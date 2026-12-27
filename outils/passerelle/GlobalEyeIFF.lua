-- IFF du mod GlobalEye (GlobalEye_FR) : dit à notre interrogateur ce que répond vraiment le transpondeur des autres avions et navires.
-- Ajouté à la suite de GlobalEyePasserelle.lua par outils/installer_passerelle.mjs. DCS n'a pas de transpondeur : on prend, dans l'ordre,
--   3 l'annonce d'un autre GlobalEye, 2 SRS (fichier clients-list.json écrit par le serveur SRS, donc lisible seulement sur le PC qui l'héberge),
--   4 le nom de l'unité dans la mission, écrit comme pour LotATC : « Viper @IFF:(12)[7384]7512FR », 1 rien de connu : le jeu ne donne que le camp.
-- En partie à plusieurs, si le serveur a ce fichier, il réunit ces états et les envoie aux GlobalEye (messages internes de DCS, comme GlobalEyePartage.lua).
-- Vers le poste (127.0.0.1:10318) : GIF1|envoi|partie|parties|id,x,z,altitude,ami,source,état,m1,m2,m3,m4,mc;...  Du poste (port 10320) : GIX1|état|m1|m2|m3|m4|mc.
-- N'agit que si le poste le demande et si le serveur permet d'exporter les objets. Rien de reçu n'est exécuté : des nombres vérifiés.
-- Fichier du serveur SRS : réglage « Client export » à mettre en marche dans SRS. Autre dossier que celui d'origine : l'ajouter ici.
local FICHIERS_SRS = {(os.getenv("ProgramFiles") or "C:\\Program Files").."\\DCS-SimpleRadio-Standalone\\Server\\clients-list.json", (os.getenv("ProgramFiles") or "C:\\Program Files").."\\DCS-SimpleRadio-Standalone\\clients-list.json"}
local AVION, ADRESSE, PORT, PORT_POSTE, PORTEE, MAX = "GlobalEye_FR", "127.0.0.1", 10320, 10318, 480000, 200
local ok, socket = pcall(require, "socket")
local bon_rpc, RPC = pcall(require, "RPC")
local bon_lfs, lfs = pcall(require, "lfs")
local prise, etat_dit, envoi = nil, nil, 0
local moi, moi_t = nil, -99 -- notre transpondeur, reçu du poste
local connus, abonnes = {}, {} -- numéro d'objet -> {src, etat, m1, m2, m3, m4, mc, t} ; joueurs à servir (chez le serveur)
local prochain, relu, partage, essais, serveur_vu = 0, 0, 0, 0, -99
local function dire(t) if etat_dit ~= t then etat_dit = t log.write("GLOBALEYE", log.INFO, "iff : "..t) end end
local function code(v, maxi) v = tonumber(v) if not v or v < 0 or v > maxi or v ~= math.floor(v) then return -1 end return v end
local function noter(id, src, q, t)
	local a = connus[id]
	if a and a.src == 3 and src ~= 3 and t - a.t < 12 then return end -- l'annonce directe d'un GlobalEye passe devant SRS
	q.src, q.t = src, t
	connus[id] = q
end
local function en_texte(q) return string.format("%d,%d,%d,%d,%d,%d", q.etat, q.m1, q.m2, q.m3, q.m4, q.mc) end
local function depuis_texte(s)
	local e, m1, m2, m3, m4, mc = tostring(s):match("^([0-2]),(%-?%d+),(%-?%d+),(%-?%d+),([0-2]),(%-?[01])$")
	if e then return {etat = tonumber(e), m1 = code(m1, 77), m2 = code(m2, 7777), m3 = code(m3, 7777), m4 = tonumber(m4), mc = tonumber(mc)} end
end

-- ---------------------------------------------------------------- d'où viennent les codes
local function du_nom(nom) -- @IFF:(mode 1)[mode 2]mode 3 puis deux lettres pour le mode 4 : FR ami, autre chose non
	local s = tostring(nom or ""):match("[@#]IFF:(.*)$")
	if not s then return end
	local m1 = s:match("^%((%d%d)%)") s = m1 and s:sub(5) or s
	local m2 = s:match("^%[(%d%d%d%d)%]") s = m2 and s:sub(7) or s
	local m3 = s:match("^(%d%d%d%d)") s = m3 and s:sub(5) or s
	local m4 = s:match("^(%a%a)")
	return {src = 4, etat = 1, m1 = code(m1, 77), m2 = code(m2, 7777), m3 = code(m3, 7777), m4 = m4 and (m4:upper() == "FR" and 1 or 2) or 0, mc = m3 and 1 or 0}
end
local srs_date
local function lire_srs(t)
	if not bon_lfs then return end
	for _, f in ipairs(FICHIERS_SRS) do
		local date = lfs.attributes(f, "modification")
		if date and os.time() - date < 20 then -- un vieux fichier ne dit plus rien
			if date == srs_date then return end
			local h = io.open(f, "r")
			local texte = h and h:read("*a")
			if h then h:close() end
			local bon, r = pcall(net.json2lua, texte or "")
			if not bon or type(r) ~= "table" or type(r.Clients) ~= "table" then return end -- lu pendant l'écriture : au prochain tour
			srs_date = date
			local places = {}
			for _, c in pairs(r.Clients) do
				local i = type(c) == "table" and type(c.RadioInfo) == "table" and c.RadioInfo
				local q, id = i and i.iff, i and tonumber(i.unitId)
				if type(q) == "table" and id and id > 0 and (not places[id] or c.Seat == 0) then -- plusieurs à bord : la place du pilote
					places[id] = true
					noter(id, 2, {etat = tonumber(q.control) == 2 and 0 or math.max(0, math.min(2, tonumber(q.status) or 0)), m1 = code(q.mode1, 77), m2 = code(q.mode2, 7777), m3 = code(q.mode3, 7777),
						m4 = (q.mode4 == true or tonumber(q.mode4) == 1) and 1 or 0, mc = -1}, t)
				end
			end
			dire("codes lus chez le serveur SRS")
			return
		end
	end
end

-- ---------------------------------------------------------------- entre joueurs, par le serveur
local function en_reseau() return DCS.isMultiplayer() and bon_rpc and type(RPC) == "table" and type(RPC.method) == "table" and net.send_rpc_request and true or false end
local function du_mod(joueur) -- ce joueur est-il dans un GlobalEye ?
	local camp, p = net.get_slot(joueur)
	p = tostring(p or "")
	return camp and camp ~= 0 and p ~= "" and DCS.getUnitType(p:match("^(.+)_%d+$") or p) == AVION
end
if bon_rpc and type(RPC) == "table" and type(RPC.method) == "table" then
	function RPC.method.GlobalEyeIFFAnnonce(de, id, texte) -- reçu par le serveur
		if net.get_my_player_id() ~= net.get_server_id() or type(de) ~= "number" or type(id) ~= "number" or type(texte) ~= "string" or #texte > 40 or not du_mod(de) then return end
		local q, t = depuis_texte(texte), DCS.getRealTime()
		if not q or abonnes[de] and t - abonnes[de].t < 0.5 then return end
		for autre, a in pairs(abonnes) do if autre ~= de and a.id == id and t - a.t < 12 then return end end -- numéro déjà annoncé par un autre
		abonnes[de] = {t = t, id = id}
		noter(id, 3, q, t)
	end
	function RPC.method.GlobalEyeIFFListe(de, texte) -- reçu par un joueur, du serveur seulement
		if de ~= net.get_server_id() or type(texte) ~= "string" or #texte > 1000 then return end
		local t = DCS.getRealTime()
		serveur_vu = t
		for id, src, q in texte:gmatch("(%d+),([23]),([%d,%-]+);") do q = depuis_texte(q) if q then noter(tonumber(id), tonumber(src), q, t) end end
	end
end
local function echanger(t)
	if t < partage then return end
	partage = t + 2
	for id, q in pairs(connus) do if t - q.t > 12 then connus[id] = nil end end
	if t >= relu then relu = t + 5 lire_srs(t) end
	if not en_reseau() then return end
	local serveur, je = net.get_server_id(), net.get_my_player_id()
	if je == serveur then
		for a, v in pairs(abonnes) do if t - v.t > 40 then abonnes[a] = nil end end
		if not next(abonnes) then return end
		local lots, l = {}, ""
		for id, q in pairs(connus) do
			l = l..id..","..q.src..","..en_texte(q)..";"
			if #l > 900 then lots[#lots + 1] = l l = "" end
		end
		lots[#lots + 1] = l
		for a in pairs(abonnes) do if a ~= je then for i = 1, math.min(#lots, 6) do RPC.sendEvent(a, "GlobalEyeIFFListe", lots[i]) end end end
	elseif moi and t - moi_t < 5 then
		if t - serveur_vu > 15 and essais >= 5 then partage = t + 30 end -- le serveur n'a pas ce fichier : on insiste peu
		essais = t - serveur_vu > 15 and essais + 1 or 0
		local id = Export.LoGetPlayerPlaneId()
		if id then RPC.sendEvent(serveur, "GlobalEyeIFFAnnonce", tonumber(id), en_texte(moi)) end
	end
end

-- ---------------------------------------------------------------- vers le poste
local function envoyer(t)
	local d = Export.LoGetSelfData()
	if not d or d.Name ~= AVION then return end
	if not Export.LoIsObjectExportAllowed() then return dire("refusé par le serveur : réponses du jeu seulement") end
	local x, z, je, l = d.Position.x, d.Position.z, Export.LoGetPlayerPlaneId(), {}
	if DCS.isMultiplayer() and je and moi and net.get_my_player_id() == net.get_server_id() then noter(tonumber(je), 3, moi, t) end -- l'hôte s'annonce lui-même
	for id, o in pairs(Export.LoGetWorldObjects() or {}) do
		local n = o.Type and o.Type.level1 -- 1 avion ou hélicoptère, 3 navire
		if (n == 1 or n == 3) and o.Position and id ~= je then
			local e = (o.Position.x - x) ^ 2 + (o.Position.z - z) ^ 2
			if e < PORTEE ^ 2 then
				local q = connus[tonumber(id)] or du_nom(o.UnitName) or {src = 1, etat = 0, m1 = -1, m2 = -1, m3 = -1, m4 = 0, mc = -1}
				l[#l + 1] = {e = e, t = string.format("%d,%.1f,%.1f,%.0f,%d,%d,%s", id, o.Position.x, o.Position.z, o.Position.y, o.CoalitionID == d.CoalitionID and 1 or 0, q.src, en_texte(q))}
			end
		end
	end
	table.sort(l, function(a, b) return a.e < b.e end)
	local nb = math.min(#l, MAX)
	local parties = math.max(1, math.ceil(nb / 40))
	envoi = envoi + 1
	for p = 1, parties do
		local lot = {}
		for i = (p - 1) * 40 + 1, math.min(nb, p * 40) do lot[#lot + 1] = l[i].t end
		prise:sendto(string.format("GIF1|%d|%d|%d|", envoi, p, parties)..table.concat(lot, ";"), ADRESSE, PORT_POSTE)
	end
	if not etat_dit then dire("en marche") end
end
local function tour(t)
	if prise then for _ = 1, 10 do
		local m = prise:receive()
		if not m then break end
		local q = m:match("^GIX1|(.+)$")
		q = q and depuis_texte((q:gsub("|", ",")))
		if q then moi, moi_t = q, t end
	end end
	echanger(t)
	if prise and t >= prochain and t - moi_t < 5 then prochain = t + 1 envoyer(t) end
end
local arret = false
local rappels = {}
function rappels.onSimulationFrame()
	if arret then return end
	local bon, e = pcall(tour, DCS.getRealTime())
	if not bon then arret = true dire("erreur, arrêt : "..tostring(e)) if prise then prise:close() prise = nil end end
end
function rappels.onSimulationStart()
	prochain, relu, partage, essais, serveur_vu, moi, moi_t, etat_dit, srs_date, arret = 0, 0, 0, 0, -99, nil, -99, nil, nil, false
	connus, abonnes = {}, {}
	if prise or not ok then return end
	prise = socket.udp()
	prise:settimeout(0)
	if not prise:setsockname(ADRESSE, PORT) then prise:close() prise = nil dire("port "..PORT.." déjà pris") end
end
function rappels.onSimulationStop() if prise then prise:close() prise = nil end end
DCS.setUserCallbacks(rappels)
