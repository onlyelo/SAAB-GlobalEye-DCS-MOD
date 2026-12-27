-- Partage du poste du mod GlobalEye (GlobalEye_FR) entre les joueurs d'un même avion : porte les messages de Systems/reseau.lua par DCS.
-- Ajouté à la suite de GlobalEyePasserelle.lua par outils/installer_passerelle.mjs : un seul fichier à poser chez chaque joueur.
-- Voie : les messages internes de DCS (Scripts/RPC.lua), ceux qui servent au jeu à demander une place. Rien dans le tchat, aucune adresse, aucun port.
-- Équipage : même camp et même avion d'après les places du serveur (« avion » pour le pilote, « avion_n » pour les autres).
-- Le jeu ne montre que joueur <-> serveur. Si le serveur a ce fichier (un ami qui héberge), il fait suivre ; sinon on essaie joueur -> joueur.
-- Rien de reçu n'est exécuté : un texte court, remis au poste de ce PC (127.0.0.1), qui le vérifie.
local PORT, AVION, MAX, DEBIT = 10319, "GlobalEye_FR", 1000, 16000
local ok, socket = pcall(require, "socket")
local bon_rpc, RPC = pcall(require, "RPC")
local prise, poste, code, vu, prochain, etat = nil, nil, "", 0, 0, nil
local relais, essais, sonde = false, 0, 0 -- le serveur fait-il suivre ?
local credits = {}
local function dire(t) if etat ~= t then etat = t log.write("GLOBALEYE", log.INFO, "partage, voie du jeu : "..t) end end
local function voie()
	if not DCS.isMultiplayer() then return "solo" end
	return bon_rpc and type(RPC) == "table" and type(RPC.method) == "table" and net.send_rpc_request and "ok" or "absente"
end
local function place(id) -- camp, avion, place (0 : pilote)
	local camp, p = net.get_slot(id)
	p = tostring(p or "")
	if p == "" or not camp or camp == 0 then return end
	local avion, n = p:match("^(.+)_(%d+)$")
	return camp, avion or p, tonumber(n) or 0
end
local function du_mod(avion) return DCS.getUnitType(avion) == AVION end
local function ensemble(a, b, large) -- même avion ; avec un code d'équipage : même camp, chacun dans un GlobalEye
	local c1, a1 = place(a) local c2, a2 = place(b)
	return c1 and c1 == c2 and (a1 == a2 or large and du_mod(a1) and du_mod(a2)) or false
end
local function permis(de, n) -- débit de chacun, quoi que demande le poste
	local t, c = DCS.getRealTime(), credits[de]
	if not c then c = {t = t, v = DEBIT} credits[de] = c end
	c.v, c.t = math.min(DEBIT, c.v + (t - c.t) * DEBIT), t
	if c.v < n then return false end
	c.v = c.v - n - 60
	return true
end
local function envoyer(id, texte)
	local serveur, moi = net.get_server_id(), net.get_my_player_id()
	if #texte > MAX or id == moi or not permis(moi, #texte) or not ensemble(moi, id, code ~= "") then return end
	if relais and id ~= serveur and moi ~= serveur then RPC.sendEvent(serveur, "GlobalEyePartageRelais", id, texte)
	else RPC.sendEvent(id, "GlobalEyePartage", texte) end
end
local function remettre(de, texte)
	if prise and poste and type(texte) == "string" and #texte <= MAX and ensemble(de, net.get_my_player_id(), code ~= "") then prise:sendto("GEL3|M|"..de.."|"..texte, "127.0.0.1", poste) end
end
if bon_rpc and type(RPC) == "table" and type(RPC.method) == "table" then
	function RPC.method.GlobalEyePartage(de, texte, origine)
		if type(origine) == "number" and de == net.get_server_id() then de = origine end
		remettre(de, texte)
	end
	function RPC.method.GlobalEyePartageRelais(de, dest, texte)
		local serveur = net.get_server_id()
		if dest == "!" then if de == serveur then relais = true end return end
		if net.get_my_player_id() ~= serveur then return end
		if dest == "?" then if place(de) then RPC.sendEvent(de, "GlobalEyePartageRelais", "!") end return end
		if type(dest) ~= "number" or type(texte) ~= "string" or #texte > MAX or not ensemble(de, dest, true) or not permis(de, #texte) then return end
		if dest == serveur then remettre(de, texte) else RPC.sendEvent(dest, "GlobalEyePartage", texte, de) end
	end
end
local function equipage()
	local v, moi, l = voie(), net.get_my_player_id(), {}
	local camp, _, n = nil, nil, nil
	if v == "ok" then
		camp, _, n = place(moi)
		for _, id in pairs(net.get_player_list() or {}) do
			if id ~= moi and #l < 12 and ensemble(moi, id, code ~= "") then local _, _, p = place(id) l[#l + 1] = id..":"..p end
		end
	end
	prise:sendto(string.format("GEL3|E|%s|%s|%s|%s", v, tostring(moi or 0), tostring(camp and n or -1), table.concat(l, ",")), "127.0.0.1", poste)
	dire(v == "ok" and string.format("place %s, %d équipier(s) à bord, %s", tostring(n), #l, relais and "le serveur fait suivre" or "sans relais du serveur") or v)
	-- le serveur a-t-il ce fichier ? Cinq demandes, puis deux par minute.
	local t = DCS.getRealTime()
	if v == "ok" and #l > 0 and not relais and moi ~= net.get_server_id() and t > sonde then essais = essais + 1 sonde = t + (essais < 5 and 2 or 30) RPC.sendEvent(net.get_server_id(), "GlobalEyePartageRelais", "?") end
end
local function tour(t)
	for _ = 1, 80 do
		local m, _, port = prise:receivefrom()
		if not m then break end
		local c = m:match("^GEL3|P|([%w_%-]*)$")
		if c then code, poste, vu = c, port, t
		elseif port == poste then
			local id, texte = m:match("^GEL3|M|(%d+)|(.+)$")
			if id and voie() == "ok" then envoyer(tonumber(id), texte) end
		end
	end
	if poste and t - vu > 5 then poste = nil end -- plus dans l'avion
	if poste and t >= prochain then prochain = t + 1 equipage() end
end
local rappels = {}
function rappels.onSimulationFrame()
	if not prise then return end
	local bon, e = pcall(tour, DCS.getRealTime())
	if not bon then dire("erreur, arrêt : "..tostring(e)) prise:close() prise = nil end
end
function rappels.onSimulationStart()
	poste, prochain, etat, relais, essais, sonde, credits = nil, 0, nil, false, 0, 0, {}
	if prise or not ok then return end
	prise = socket.udp()
	prise:settimeout(0)
	if not prise:setsockname("127.0.0.1", PORT) then prise:close() prise = nil dire("port "..PORT.." déjà pris") end
end
function rappels.onSimulationStop() if prise then prise:close() prise = nil end end
DCS.setUserCallbacks(rappels)
