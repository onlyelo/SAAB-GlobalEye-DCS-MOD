-- Essai du partage entre joueurs sans le jeu, à l'intérieur du PC : vrais scripts du poste, vrai fichier Hooks, serveur DCS simulé
-- (retard, pertes, désordre, doublons), puis voie directe en vrai UDP sur 127.0.0.1.     "G:/DCS World/bin/luae.exe" outils/essai_reseau.lua [-v]
local S, BIN = "mod/Cockpit/Scripts/", "G:\\DCS World\\bin\\lua-?.dll"
local SOCKET = package.loadlib("G:\\DCS World\\bin\\lua-socket.dll", "luaopen_socket_core")()
local BAVARD = arg and arg[1] == "-v"
local T, joueurs, regles, courrier = 0, {}, {}, {} -- heure, joueurs, règles du serveur, messages en route
local function hasard(p) return p and math.random() < p end
local function port_de(id) return 21000 + 100 * (tonumber(arg and arg[1] or nil) or 0) + id end -- un port par joueur et par partie : les parties peuvent tourner ensemble
-- prises réseau : le port intérieur est différent pour chaque joueur, et la voie directe peut perdre des messages
local function reseau_de(j)
	return {gettime = SOCKET.gettime, udp = function()
		local u, o = SOCKET.udp(), {}
		function o:setsockname(ip, port) return u:setsockname(ip, port == 10319 and port_de(j.id) or port) end
		function o:setpeername(ip, port) return u:setpeername(ip, port == 10319 and port_de(j.id) or port) end
		function o:settimeout(t) return u:settimeout(t) end
		function o:receive() return u:receive() end
		function o:receivefrom() return u:receivefrom() end
		function o:close() return u:close() end
		local function partir(f, m, ...)
			if j.pertes and hasard(j.pertes) then return 1 end
			if j.pertes and hasard(0.05) then f(u, m, ...) end
			if j.direct then j.octets = (j.octets or 0) + #m end
			return f(u, m, ...)
		end
		function o:send(m) return partir(u.send, m) end
		function o:sendto(m, ip, port) return partir(u.sendto, m, ip, port) end
		return o
	end}
end
-- poste de pilotage d'un joueur
local function poste(j, siege, reglages)
	local E, P = setmetatable({}, {__index = _G}), {}
	E.P, E.gestes, E.messages, E.journal = P, {}, {}, {}
	E.LockOn_Options = {script_path = S}
	E.dofile = function(f)
		if f:find("brique_reseau") then return reseau_de(j) end
		local c = assert(loadfile(f)) setfenv(c, E) local r = c()
		if f:find("reglages_reseau") then for k, v in pairs(reglages or {}) do E.RESEAU[k] = v end end
		if f:find("reseau_liste") and j.vieux then E.LISTE_RESEAU[#E.LISTE_RESEAU] = nil end
		return r
	end
	E.get_param_handle = function(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[n] end
	E.make_default_activity = function() end
	if ATTITUDE then local a = ATTITUDE E.get_base_data = function() return {getPitch = function() return a.q end, getRoll = function() return a.r end, getHeading = function() return -a.c end} end end
	E.get_player_crew_index = function() return siege end
	E.print_message_to_user = function(t) E.messages[#E.messages + 1] = t if BAVARD then print(string.format("  %6.1f joueur %d : %s", T, j.id, t)) end end
	E.log = {INFO = 1, write = function(_, _, t) E.journal[#E.journal + 1] = t if BAVARD then print(string.format("  %6.1f joueur %d (journal) %s", T, j.id, t)) end end}
	-- un système du poste : le geste change la commande ; chez l'équipier relié il repart vers RESEAU, comme dans Systems/commun.lua
	E.GetDevice = function() return {
		performClickableAction = function(_, id, v)
			E.gestes[#E.gestes + 1] = {id, v}
			if P.INVITE.v > 0.5 then E.SetCommand(id, v) else E.get_param_handle("CDE_"..E.COMMANDES[id].nom):set(v) end
		end,
		SetCommand = function(_, id, v) E.gestes[#E.gestes + 1] = {id, v} end} end
	E.dofile(S.."Systems/reseau.lua")
	E.post_initialize()
	return E
end
-- le jeu vu par un fichier Hooks : places, et messages internes portés par le serveur
local function hooks(j)
	local W, R = setmetatable({}, {__index = _G}), {method = {}}
	j.rpc = R
	function R.sendEvent(a, methode, ...)
		local d, n = {...}, 40
		for _, x in ipairs(d) do n = n + #tostring(x) end
		j.octets, j.nb = (j.octets or 0) + n, (j.nb or 0) + 1
		if regles.coupure or a ~= 1 and j.id ~= 1 and not regles.entre_joueurs or hasard(regles.pertes) then return end
		for _ = 1, hasard(regles.doublons) and 2 or 1 do courrier[#courrier + 1] = {t = T + (regles.retard or 0.08) + (regles.gigue or 0) * math.random(), de = j.id, a = a, m = methode, d = d} end
	end
	W.require = function(n) if n == "socket" then return reseau_de(j) elseif n == "RPC" then return R end return require(n) end
	W.log = {INFO = 1, write = function(_, _, t) if BAVARD then print(string.format("  %6.1f joueur %d (hooks) %s", T, j.id, t)) end end}
	W.DCS = {isMultiplayer = function() return not regles.solo end, getRealTime = function() return T end, getUnitType = function(a) return regles.types and regles.types[a] or "GlobalEye_FR" end, setUserCallbacks = function(c) j.rappels = c end}
	W.net = {send_rpc_request = function() end, get_server_id = function() return 1 end, get_my_player_id = function() return j.id end,
		get_slot = function(id) local x = joueurs[id] if x then return x.place ~= "" and 2 or 0, x.place end end,
		get_player_list = function() local l = {} for id in pairs(joueurs) do l[#l + 1] = id end return l end}
	local c = assert(loadfile("outils/passerelle/GlobalEyePartage.lua")) setfenv(c, W) c()
	j.rappels.onSimulationStart()
end
local function joueur(id, place, o) -- o : hooks = false, siege, reglages, vieux
	o = o or {}
	local j = {id = id, place = place, vieux = o.vieux}
	joueurs[id] = j
	if o.hooks ~= false then hooks(j) end
	if place ~= "" then
		local r = {port_jeu = port_de(id)} for k, v in pairs(o.reglages or {}) do r[k] = v end
		j.E = poste(j, o.siege or tonumber(place:match("_(%d+)$") or 1) - 1, r)
		for i, n in ipairs(j.E.LISTE_RESEAU) do j.E.get_param_handle(n):set(0) end
	end
	return j
end
local function partir(id) local j = joueurs[id] if j.rappels then j.rappels.onSimulationStop() end joueurs[id] = nil end
local function vider() for id in pairs(joueurs) do partir(id) end courrier, regles = {}, {} end
local anime = nil -- fait bouger les valeurs du pilote
local function passer(s)
	for _ = 1, math.floor(s * 20 + 0.5) do
		T = T + 0.05
		if anime then anime() end
		for _, j in pairs(joueurs) do if j.E then j.E.update() j.E.update() end if j.rappels then j.rappels.onSimulationFrame() end end
		local reste = {}
		for _, c in ipairs(courrier) do
			if c.t > T then reste[#reste + 1] = c
			elseif joueurs[c.a] and joueurs[c.a].rpc and joueurs[c.a].rpc.method[c.m] then joueurs[c.a].rpc.method[c.m](c.de, unpack(c.d)) end
		end
		courrier = reste
	end
end
local fautes, essais = 0, 0
local function verifier(t, ok) essais = essais + 1 print((ok and "ok    " or "FAUTE ")..t) if not ok then fautes = fautes + 1 end end
local function relie(j) return j.E.P.INVITE.v == 1 end
local function recu(j, texte) local n = 0 for _, m in ipairs(j.E.messages) do if m:find(texte, 1, true) then n = n + 1 end end return n end
local function bandes(P) -- rouleaux et bandes du pilote : mêmes formules que efm/src/affichage.h
	local alt, cas, cap = P.S_ALT.v, P.E_CAS.v, math.deg(P.S_CAP.v)
	local b, d = math.floor(alt / 200) * 200, math.floor(cap / 10) * 10
	P.H_TANG:set(P.E_TANG.v * 1000) P.S_TANG:set(P.E_TANG.v) P.S_CAP_DEG:set(cap) P.E_CAP:set(math.floor(cap + 0.5)) P.E_CAS_DIZ:set(math.floor(cas / 10)) P.E_CAS_UNI:set(cas % 10)
	P.E_ALT_RESTE:set(alt - b) P.E_ALT_CENT:set(math.floor(alt / 100)) P.E_ALT_DIZ:set((alt % 100) / 20) P.E_ALT_10:set(math.floor(alt / 10 + 0.5) * 10)
	for i = 1, 8 do P["E_ALT_"..i]:set(b + (i - 4) * 200) end
	P.H_CAP_RESTE:set(-math.rad(cap % 5) * 1000) P.H_CAP_RESTE10:set(-math.rad(cap - d) * 1000)
	for i = 1, 11 do local v = (d + (i - 6) * 10) % 360 P["H_CAP_"..i]:set(v < 1 and 36 or v / 10) end
	local bv, ba, inc = math.floor(cas / 10) * 10, math.floor(alt / 500) * 500, -math.deg(P.H_INC_ROT.v) / 90
	P.H_VIT_RESTE:set(cas - bv) P.H_ALT_RESTE:set(alt - ba) P.H_INC_T:set(math.floor(math.max(0, math.min(1, inc)) * 100 + 0.001))
	for i = 1, 11 do local v = bv + (i - 6) * 10 P["H_VIT_"..i]:set(v < 30 and 0 or v) end
	for i = 1, 4 do P["H_ALT_"..i]:set(ba + (i - 2) * 500) end
end
local function remplir(p) -- un poste de pilote vraisemblable
	for i, n in ipairs(p.E.LISTE_RESEAU) do if i % 2 == 0 and not n:find("^TETE_") then p.E.P[n]:set(i % 4 == 0 and 1 or i * 1.37) end end
	p.E.P.S_ALT:set(12345.5) p.E.P.CAS_T1:set("L ENGINE; FIRE|X=1") p.E.P.NAV_LAT:set("N42 10.80") p.E.P.CDE_LEVIER_TRAIN:set(0)
	p.E.P.E_CAS:set(251.5) p.E.P.S_CAP:set(1.2345) p.E.P.E_TANG:set(0.0312) p.E.P.NAV_CAP:set(1.1) bandes(p.E.P)
end
local function egaux(a, b)
	local n = 0
	for _, nom in ipairs(a.E.LISTE_RESEAU) do
		local x, y = a.E.P[nom].v, b.E.P[nom].v
		if type(x) == "string" then x = x:gsub("[;|\r\n]", " "):sub(1, 40) end
		if type(x) ~= type(y) or type(x) == "number" and math.abs(x - y) > math.max(2e-5, math.abs(x) * 1e-4) or type(x) == "string" and x ~= y then n = n + 1 end
	end
	return n == 0, n
end

-- Trois parties sans lien, à lancer en même temps pour aller plus vite : luae.exe outils/essai_reseau.lua 1 (ou 2, 3). Sans numéro : tout.
local PARTIE = tonumber(arg and arg[1] or nil)
local A, B, C, X, train
if not PARTIE or PARTIE == 1 then
print("-- seul à bord")
regles = {solo = true}
A = joueur(1, "4") remplir(A) passer(60)
verifier("vol normal : rien d'envoyé, aucun message, aucune place invitée", not A.nb and #A.E.messages == 0 and A.E.P.INVITE.v == 0)
vider() A = joueur(1, "4", {hooks = false}) passer(60)
verifier("sans le fichier Hooks non plus", #A.E.messages == 0 and A.E.P.INVITE.v == 0)
vider() A = joueur(1, "4") passer(60)
verifier("seul sur un serveur : rien d'envoyé, aucun message", not A.nb and #A.E.messages == 0)

print("-- le pilote héberge la partie")
vider() A = joueur(1, "4") remplir(A) local B, C = joueur(2, "4_2"), joueur(3, "4_4")
passer(8)
verifier("l'équipage se reconnaît seul, le poste complet arrive", relie(B) and relie(C) and not relie(A) and egaux(A, B) and egaux(A, C))
verifier("textes reçus", B.E.P.CAS_T1.v == "L ENGINE  FIRE X=1" and B.E.P.NAV_LAT.v == "N42 10.80")
-- textes tout en chiffres ou vides écrits par le modèle de vol (.v : sans la conversion des scripts) : chez l'équipier ils doivent rester des textes, sinon l'écran plante (29/12/2026)
A.E.P.CAS_T2.v, A.E.P.CAS_T3.v, A.E.P.CAS_T4.v, A.E.P.CAS_T5.v = "160", ".45", "", "1E3" passer(3)
do local mal = {} for _, j in ipairs({B, C}) do for k = 1, 5 do local v = j.E.P["CAS_T"..k].v if type(v) ~= "string" or v == "" then mal[#mal + 1] = "CAS_T"..k.."="..tostring(v) end end end verifier("texte en chiffres ou vide : reste un texte chez l'équipier "..table.concat(mal, " "), #mal == 0) end
do local mal = 0 for _, j in ipairs({A, B, C}) do for i = 1, 11 do if type(j.E.P["H_VIT_"..i].v) ~= "number" then mal = mal + 1 end end if type(j.E.P.H_INC_T.v) ~= "number" then mal = mal + 1 end end verifier("échelle de vitesse et incidence : des nombres partout", mal == 0) end
for k = 2, 5 do A.E.P["CAS_T"..k]:set("-") end passer(2)
verifier("un message bref de chaque côté", recu(B, "relié au pilote") == 1 and recu(A, "équipier relié") == 2)
train = A.E.device_commands.LEVIER_TRAIN
B.E.SetCommand(train, 1) passer(1)
verifier("geste du copilote fait chez le pilote, vu par tous", A.E.P.CDE_LEVIER_TRAIN.v == 1 and B.E.P.CDE_LEVIER_TRAIN.v == 1 and C.E.P.CDE_LEVIER_TRAIN.v == 1)
local nb = #A.E.gestes passer(20)
verifier("pas d'écho sans fin", #A.E.gestes == nb)
C.E.gestes = {} A.E.P.CDE_LEVIER_TRAIN:set(0) passer(1) A.E.P.CDE_LEVIER_TRAIN:set(1) passer(1)
verifier("le bouton bouge chez l'équipier", #C.E.gestes == 2 and A.E.P.CDE_LEVIER_TRAIN.v == 1)
nb = #A.E.gestes B.E.SetCommand(A.E.device_commands.T_ROULIS, 0.5) C.E.SetCommand(A.E.device_commands.T_ROULIS, 0.7) passer(1)
verifier("touches de manche : le commandant pilote, ni le copilote ni l'opérateur n'agissent", #A.E.gestes == nb and (A.E.P.ENT_ROULIS or {v = 0}).v == 0)
B.E.SetCommand(A.E.device_commands.T_PLACE, 1) passer(1)
verifier("un équipier ne déplace pas le pilote", #A.E.gestes == nb)
do
	local dem, rou, natif = A.E.device_commands.T_DEMANDE_COMMANDES, A.E.device_commands.T_ROULIS, {A = 0, B = 0}
	A.E.dispatch_action = function(_, c) if c == 1672 then natif.A = natif.A + 1 end end
	B.E.dispatch_action = function(_, c) if c == 1672 then natif.B = natif.B + 1 end end
	local function qui(v) return A.E.P.QUI_PILOTE.v == v and B.E.P.QUI_PILOTE.v == v and C.E.P.QUI_PILOTE.v == v end
	B.E.SetCommand(2002, 0.4) passer(1)
	verifier("manche du copilote : rien n'est envoyé tant qu'il n'a pas la main", A.E.P.MB_COPI_R.v == 0 and A.E.P.MB_COPI_OK.v == 0)
	C.E.SetCommand(dem, 1) passer(1) verifier("un opérateur ne peut pas demander", A.E.P.QUI_DEMANDE.v == 0)
	B.E.SetCommand(dem, 1) A.E.SetCommand(dem, 1) passer(0.3) A.E.SetCommand(dem, 1) passer(1)
	verifier("le copilote demande : le commandant est prévenu, rien ne change encore, l'écho du clic n'accepte pas", qui(0) and A.E.P.QUI_DEMANDE.v == 1 and recu(A, "Le copilote demande") == 1 and recu(B, "Demande envoyée") == 1)
	A.E.SetCommand(dem, 1) passer(1.5)
	verifier("le commandant accepte : le copilote pilote, chacun le lit", qui(1) and A.E.P.QUI_DEMANDE.v == 0 and recu(B, "À TOI LES COMMANDES") == 1 and recu(A, "À LUI LES COMMANDES") == 1)
	verifier("son manche arrive chez le commandant, sans la demande du jeu", A.E.P.MB_COPI_OK.v == 1 and math.abs(A.E.P.MB_COPI_R.v - 0.4) < 1e-3 and A.E.P.MB_COPI_G.v == -1 and natif.B == 0)
	B.E.SetCommand(2004, 0.02) B.E.SetCommand(2001, -0.25) B.E.SetCommand(rou, 0.5) passer(1)
	verifier("tangage, gaz et touches du copilote agissent", math.abs(A.E.P.MB_COPI_T.v + 0.25) < 1e-3 and math.abs(A.E.P.MB_COPI_G.v - 0.5) < 1e-3 and A.E.P.ENT_ROULIS.v == 0.5)
	B.E.SetCommand(rou, 0) passer(0.6) verifier("touche relâchée", A.E.P.ENT_ROULIS.v == 0)
	do local vus, avant = 0, nil for k = 1, 100 do B.E.SetCommand(2002, k / 200) passer(0.05) local x = A.E.P.MB_COPI_R.v if x ~= avant then vus, avant = vus + 1, x end end
		verifier("manche qui bouge : "..vus / 5 .." positions par seconde", vus >= 50) end
	regles.coupure = true passer(1.6) verifier("liaison coupée : le manche revient au commandant en moins de deux secondes", A.E.P.MB_COPI_OK.v == 0) regles.coupure = nil passer(1)
	verifier("liaison revenue : le copilote reprend", A.E.P.MB_COPI_OK.v == 1 and qui(1))
	A.E.SetCommand(dem, 1) passer(1.5) B.E.SetCommand(dem, 1) passer(1.5)
	verifier("le commandant redemande, le copilote rend", qui(0) and A.E.P.MB_COPI_OK.v == 0)
	B.E.SetCommand(dem, 1) passer(14) verifier("demande sans réponse : elle tombe", qui(0) and A.E.P.QUI_DEMANDE.v == 0 and recu(B, "sans réponse") == 1)
	B.E.SetCommand(dem, 1) passer(1.2) A.E.SetCommand(dem, 1) passer(1) A.E.SetCommand(dem, 1) passer(14)
	verifier("copilote qui ne répond pas : le commandant reprend au bout de 12 s", qui(0))
	-- casque : bascule vue par les deux, avec le jeu qui renvoie lui-même les clics d'un PC à l'autre
	for _, n in ipairs({"CASQUE_G", "CASQUE_D"}) do
		local id for i, c in pairs(A.E.COMMANDES) do if c.nom == n then id = i end end
		if not id then verifier("commande "..n.." trouvée", false) else
			local bon, clics = true, 0
			A.E.P["CDE_"..n]:set(0) passer(1.2) -- remplir() y a mis un nombre quelconque : partir d'un casque posé
			for k = 1, 12 do
				local v = 1 - A.E.P["CDE_"..n].v
				local de, vers = k % 2 == 0 and A or B, k % 2 == 0 and B or A
				if de == A then A.E.P["CDE_"..n]:set(v) else B.E.P["CDE_"..n]:set(v) end
				if de == B then B.E.P["CDE_"..n]:set(1 - v) B.E.SetCommand(id, v) end
				passer(0.1) if vers == B then B.E.SetCommand(id, v) else A.E.P["CDE_"..n]:set(v) end
				passer(1.2) bon = bon and A.E.P["CDE_"..n].v == v and B.E.P["CDE_"..n].v == v and C.E.P["CDE_"..n].v == v
			end
			verifier(n.." : 12 clics, les trois postes d'accord à chaque fois", bon)
		end
	end
end

verifier("pilotes voisins : chacun voit les autres, jamais soi", A.E.P.MB_PILOTE_G.v == 0 and A.E.P.MB_PILOTE_D.v == 1 and B.E.P.MB_PILOTE_G.v == 1 and B.E.P.MB_PILOTE_D.v == 0 and C.E.P.MB_PILOTE_G.v == 1 and C.E.P.MB_PILOTE_D.v == 1)
A.E.P.QUI_PILOTE:set(1) passer(1) B.E.SetCommand(A.E.device_commands.T_ROULIS, 0.5) passer(1) local tenait = A.E.P.ENT_ROULIS.v == 0.5
partir(2) passer(10)
verifier("copilote parti : son personnage disparaît", A.E.P.MB_PILOTE_G.v == 0 and A.E.P.MB_PILOTE_D.v == 0)
verifier("copilote parti : le manche qu'il tenait est relâché, le pilote est prévenu", tenait and A.E.P.ENT_ROULIS.v == 0 and A.E.P.QUI_PILOTE.v == 0 and recu(A, "n'est plus relié") == 1)

print("-- interrupteurs allumés par un équipier")
vider() A = joueur(1, "4") remplir(A) B = joueur(2, "4_2") passer(8)
local restent = {} for _, nom in ipairs({"GENERATEUR_1", "BATT_MASTER", "BUS_LIAISON", "RADAR_MISSION", "LIAISON_16", "SERVITUDE_MISSION", "REFROIDISSEMENT_MISSION"}) do
	local id = A.E.device_commands[nom] A.E.P["CDE_"..nom]:set(0) passer(0.5) B.E.SetCommand(id, 1) restent[nom] = id passer(0.5)
end
local tenu = A.E.device_commands.PA_AP B.E.SetCommand(tenu, 1) passer(1)
local function allumes(j) for nom in pairs(restent) do if j.E.P["CDE_"..nom].v ~= 1 then return false end end return true end
verifier("allumés chez les deux", allumes(A) and allumes(B) and A.E.P.CDE_PA_AP.v == 1)
partir(2) passer(12)
verifier("équipier parti : tout reste allumé, seul le bouton tenu au doigt est relâché", allumes(A) and A.E.P.CDE_PA_AP.v == 0)
B = joueur(2, "4_4") for nom in pairs(restent) do B.E.P["CDE_"..nom]:set(0) end passer(10)
verifier("revenu à une place arrière : il voit tout allumé, rien ne s'éteint", relie(B) and allumes(A) and allumes(B))
B.E.SetCommand(restent.RADAR_MISSION, 0) passer(1)
verifier("il éteint le radar", A.E.P.CDE_RADAR_MISSION.v == 0)
B.E.SetCommand(restent.RADAR_MISSION, 1) passer(1) verifier("et le rallume", allumes(A) and allumes(B))
partir(2) passer(3) B = joueur(2, "4_3") passer(20)
verifier("changement de place rapide : rien ne s'éteint", relie(B) and allumes(A) and allumes(B))
A.E.P.CDE_LIAISON_16:set(0) passer(1) A.E.P.CDE_LIAISON_16:set(1) passer(1)
verifier("le pilote éteint et rallume : suivi", allumes(A) and allumes(B))

print("-- arrivée en vol, pilote qui revient")
vider() A = joueur(1, "4") remplir(A) C = joueur(3, "4_4") passer(8)
local D = joueur(5, "4_7") passer(8)
verifier("équipier arrivé en cours de vol : poste complet", relie(D) and egaux(A, D))
local O = joueur(6, "4_3") passer(8)
verifier("opératrice du poste 1 : vue par les autres, pas par elle-même", A.E.P.MB_PILOTE_A1.v == 1 and C.E.P.MB_PILOTE_A1.v == 1 and D.E.P.MB_PILOTE_A1.v == 1 and O.E.P.MB_PILOTE_A1.v == 0 and O.E.P.MB_PILOTE_G.v == 1)
-- caméra : l'image d'un équipier vise le point calculé chez le pilote
A.E.P.TUR_TENU:set(1) A.E.P.TUR_BX:set(-123456) A.E.P.TUR_BZ:set(654321) A.E.P.TUR_BY:set(312.5) passer(1.5)
verifier("point visé par la caméra reçu par les équipiers", O.E.P.TUR_BX.v == -123456 and O.E.P.TUR_BZ.v == 654321 and math.abs(O.E.P.TUR_BY.v - 312.5) < 0.1 and O.E.P.TUR_TENU.v == 1)
do
	local vus, avant = 0, nil
	for k = 1, 100 do A.E.P.TUR_BX:set(-123456 + k * 7) passer(0.05) local x = O.E.P.TUR_BX.v if x ~= avant then vus, avant = vus + 1, x end end
	verifier("caméra qui bouge : au moins 3 positions par seconde ("..vus / 5 ..")", vus >= 15)
end
-- manette de la caméra : deux axes secoués 60 fois par seconde, puis lâchés ; rien ne se perd, la fin arrive
do
	local id = A.E.device_commands.OP1_RAD_CANAL_APPUI
	A.E.gestes = {}
	local function axe(k, v) O.E.SetCommand(id, -(k * 0.1 + (v + 1) * 0.045)) end
	for q = 1, 120 do for _ = 1, 3 do axe(1, math.sin(q)) axe(2, math.cos(q)) end passer(0.05) end
	axe(1, 0) axe(2, 0) passer(2)
	local fin = {}
	for _, g in ipairs(A.E.gestes) do if g[1] == id then fin[math.floor(-g[2] / 0.1 + 1e-6)] = g[2] end end
	verifier("manette : les deux axes arrivent, et leur retour au centre aussi ("..#A.E.gestes.." gestes)", fin[1] and math.abs(fin[1] + 0.145) < 1e-3 and fin[2] and math.abs(fin[2] + 0.245) < 1e-3 and #A.E.gestes < 90)
end
-- têtes : chacun voit celle des autres
O.E.P.MB_REGARD_LACET:set(0.5) O.E.P.MB_REGARD_AVANT:set(-0.24) A.E.P.MB_REGARD_LACET:set(-0.3) O.E.P.MB_REGARD_PARLE:set(1) passer(1.5)
verifier("tête de l'opératrice vue par le pilote et les autres", A.E.P.TETE_A1_LACET.v == 0.5 and A.E.P.TETE_A1_AVANT.v == -0.24 and C.E.P.TETE_A1_LACET.v == 0.5)
verifier("tête du pilote vue par les équipiers", O.E.P.TETE_G_LACET.v == -0.3 and C.E.P.TETE_G_LACET.v == -0.3)
verifier("bouche : l'opératrice parle chez les autres, le pilote se tait", A.E.P.TETE_A1_PARLE.v == 1 and C.E.P.TETE_A1_PARLE.v == 1 and C.E.P.TETE_G_PARLE.v == 0)
O.E.P.MB_REGARD_PARLE:set(0) A.E.P.MB_REGARD_PARLE:set(1) passer(1.5)
verifier("bouche : le pilote parle à son tour", A.E.P.TETE_A1_PARLE.v == 0 and C.E.P.TETE_G_PARLE.v == 1)
partir(6) passer(10)
verifier("opératrice partie : son siège est vide", A.E.P.MB_PILOTE_A1.v == 0 and C.E.P.MB_PILOTE_A1.v == 0)
verifier("sa tête revient droite", A.E.P.TETE_A1_LACET.v == 0 and A.E.P.TETE_A1_PARLE.v == 0)
verifier("poste 2 : le joueur s'y voit occupé par les autres", A.E.P.MB_PILOTE_A2.v == 1 and D.E.P.MB_PILOTE_A2.v == 1 and C.E.P.MB_PILOTE_A2.v == 0)
partir(1) passer(12)
verifier("pilote parti : les équipiers sont prévenus une seule fois", recu(C, "liaison perdue") == 1)
A = joueur(1, "4") remplir(A) A.E.P.S_ALT:set(777) bandes(A.E.P) passer(12)
verifier("pilote revenu : tout repart", relie(C) and C.E.P.S_ALT.v == 777 and egaux(A, C) and egaux(A, D))

print("-- serveur dédié qui a le fichier, réseau mauvais (15 % de pertes, 5 % de doublons, désordre), deux avions")
vider() regles = {pertes = 0.15, doublons = 0.05, gigue = 0.4, types = {["9"] = "F-16C_50"}}
joueur(1, "")
A = joueur(2, "4") remplir(A) B = joueur(3, "4_2")
local A2, B2 = joueur(4, "7"), joueur(5, "7_3") A2.E.P.S_ALT:set(999) bandes(A2.E.P) joueur(6, "9")
passer(30)
verifier("chaque équipage reçoit son avion", relie(B) and relie(B2) and egaux(A, B) and B2.E.P.S_ALT.v == 999 and egaux(A2, B2))
verifier("le serveur fait suivre, rien n'est montré à l'autre avion", B.E.P.S_ALT.v == 12345.5 and not joueurs[6].nb)
local ordres, attendu, v = {}, {}, 0
A.E.gestes = {}
for k = 1, 60 do v = k % 2 B.E.SetCommand(train, v) attendu[k] = v passer(0.3) end
passer(5)
local bons = #A.E.gestes == 60 for k = 1, 60 do bons = bons and A.E.gestes[k] and A.E.gestes[k][2] == attendu[k] end
verifier("60 gestes : tous faits, une fois chacun, dans l'ordre ("..#A.E.gestes..")", bons)
for k = 1, 200 do A.E.P.S_ALT:set(k) A.E.P.S_CAS:set(k * 2) passer(0.05) end A.E.P.S_ALT:set(4242) bandes(A.E.P) passer(30) -- dernière valeur perdue en route : elle repasse avec le renvoi régulier, une vingtaine de secondes
verifier("après la tempête, tout est à jour", B.E.P.S_ALT.v == 4242 and egaux(A, B))
A.E.gestes = {} regles.coupure = true passer(1) B.E.SetCommand(train, 1) passer(20)
verifier("coupure : l'équipier est prévenu une fois, écrans figés", recu(B, "liaison perdue") == 1 and relie(B))
regles.coupure = nil passer(15)
verifier("liaison revenue : à jour, et le geste fait pendant la coupure n'est pas parti", recu(B, "relié au pilote") == 2 and egaux(A, B) and #A.E.gestes == 0)

print("-- serveur dédié sans le fichier")
vider() regles = {entre_joueurs = true} local X = {id = 1, place = ""} joueurs[1] = X
A = joueur(2, "4") remplir(A) B = joueur(3, "4_2") passer(10)
verifier("si DCS porte les messages de joueur à joueur : relié", relie(B) and egaux(A, B))
vider() joueurs[1] = {id = 1, place = ""} A = joueur(2, "4") remplir(A) B = joueur(3, "4_2") passer(120)
verifier("sinon : l'équipier calcule seul et le sait, le pilote n'est pas dérangé", not relie(B) and recu(B, "pilote sans réponse") == 1 and #B.E.messages == 1 and #A.E.messages == 0)
verifier("et on n'insiste pas ("..B.nb.." messages en 2 minutes)", B.nb < 60)

print("-- erreurs de réglage")
vider() A = joueur(1, "4") remplir(A) B = joueur(2, "4_2", {vieux = true}) passer(30)
verifier("versions différentes : refusé, dit des deux côtés, une fois", not relie(B) and recu(B, "version du mod différente") == 1 and recu(A, "version du mod différente") == 1)
vider() A = joueur(1, "4") B = joueur(2, "4_2", {hooks = false}) passer(30)
verifier("fichier Hooks absent chez l'équipier : il le sait", not relie(B) and recu(B, "GlobalEyePasserelle.lua absent") == 1)
vider() A = joueur(1, "4", {reglages = {code = "ALPHA"}}) remplir(A) B = joueur(2, "88", {siege = 1, reglages = {code = "ALPHA", role = "invite"}}) C = joueur(3, "89", {siege = 1, reglages = {code = "BRAVO", role = "invite"}}) passer(30)
verifier("code d'équipage manuel : relie si les places ne sont pas reconnues, pas avec un autre code", relie(B) and egaux(A, B) and not relie(C) and recu(C, "code d'équipage différent") == 1)

print("-- messages abîmés")
vider() A = joueur(1, "4") remplir(A) B = joueur(2, "4_2") passer(8)
nb = #A.E.gestes
local tete = "GE3|"..A.E.journal[1]:rep(0).."0000"
for _, m in ipairs({"", "GE3|", tete, "GE3|xx|yy|G|1|1|1=1", string.rep("\0", 900), string.rep("9", 5000)}) do B.rpc.sendEvent(1, "GlobalEyePartage", m) end
B.rpc.sendEvent(1, "GlobalEyePartage", 12) B.rpc.sendEvent(1, "GlobalEyePartage", {}) B.rpc.sendEvent(1, "GlobalEyePartageRelais", "x", {}) B.rpc.sendEvent(1, "GlobalEyePartageRelais")
passer(2)
verifier("sans effet", #A.E.gestes == nb and egaux(A, B) and A.E.P.INVITE.v == 0 and #A.E.journal < 6)

end
if not PARTIE or PARTIE == 2 then
print("-- écrans de vol du copilote")
-- un vrai virage en montée chez le pilote ; le jeu du copilote montre le même avion (j.attitude), ou non
local function vol(sans_jeu, pertes, avec)
	vider() A = joueur(1, "4") remplir(A)
	local P, etat = A.E.P, {q = 0, r = 0, c = 0}
	local function poser_vol(t)
		etat.q, etat.r, etat.c = 0.1 * math.sin(t * 0.7), 0.8 * math.sin(t * 0.5), (t * 0.09) % (2 * math.pi)
		local alt, cas = 12000 + 40 * t, 250 + 20 * math.sin(t * 0.2)
		P.E_TANG:set(etat.q) P.S_ROULIS:set(etat.r) P.S_CAP:set((etat.c + 0.07) % (2 * math.pi)) P.NAV_CAP:set(etat.c)
		P.S_ALT:set(alt) P.E_CAS:set(cas) bandes(P) P.E_N1_G:set(-2 - 0.5 * math.sin(t))
	end
	poser_vol(0)
	ATTITUDE = not sans_jeu and etat or nil
	B = joueur(2, "4_2") ATTITUDE = nil
	for i = 3, 2 + (avec or 0) do joueur(i, "4_"..i) end
	local n0 = T
	anime = function() poser_vol(T - n0) end
	passer(avec and 16 or 12) B.pertes = pertes
	local r = {vus = 0, saut = 0, retard = 0, bande = 0, alt = 0, cap = 0}
	local p, avant, a0 = B.E.P, B.E.P.S_ROULIS.v, B.E.P.S_ALT.v
	for _ = 1, 400 do
		passer(0.05)
		if p.S_ROULIS.v ~= avant then r.vus = r.vus + 1 / 20 end
		r.saut = math.max(r.saut, math.abs(p.S_ROULIS.v - avant)) avant = p.S_ROULIS.v
		r.retard = math.max(r.retard, math.deg(math.abs(p.S_ROULIS.v - P.S_ROULIS.v)))
		r.cap = math.max(r.cap, math.deg(math.abs((p.S_CAP.v - P.S_CAP.v + math.pi) % (2 * math.pi) - math.pi)))
		r.alt = math.max(r.alt, math.abs(p.S_ALT.v - a0)) a0 = p.S_ALT.v
		r.bande = math.max(r.bande, math.abs(p.E_ALT_1.v + 600 + p.E_ALT_RESTE.v - p.S_ALT.v), math.abs(p.E_CAS_DIZ.v * 10 + p.E_CAS_UNI.v - p.E_CAS.v), math.abs(p.H_TANG.v - p.E_TANG.v * 1000))
	end
	anime = nil B.pertes = nil
	print(string.format("   horizon %.0f positions par seconde, plus grand saut %.2f°, écart au pilote %.2f° ; cap %.2f° ; altitude, plus grand saut %.1f ft", r.vus, math.deg(r.saut), r.retard, r.cap, r.alt))
	return r
end
do
	local r = vol()
	verifier("le jeu donne l'assiette : horizon sans retard, vingt positions par seconde au moins", r.vus > 19.5 and r.retard < 0.3 and r.cap < 0.3 and r.bande < 0.01)
	verifier("altitude qui défile sans saut", r.alt < 5)
	r = vol(true)
	verifier("le jeu ne la donne pas : horizon lissé", r.vus > 19 and math.deg(r.saut) < 2.5 and r.retard < 9 and r.bande < 0.01)
	r = vol(false, 0.1)
	verifier("un message sur dix perdu : pareil", r.vus > 19 and r.retard < 0.5 and r.alt < 9 and r.bande < 0.01)
	r = vol(false, nil, 5)
	verifier("équipage complet : pareil", r.vus > 19 and r.retard < 0.3 and r.alt < 5)
	passer(8) verifier("avion stable : mêmes valeurs partout", egaux(A, B))
	local N1 = B.E.P.E_N1_G.v partir(1) passer(12) verifier("pilote parti : les valeurs s'arrêtent", B.E.P.E_N1_G.v == N1)
end

end
if not PARTIE or PARTIE == 3 then
print("-- débit, avec le nombre de valeurs mobiles mesuré en vol (153 rapides, 41 moyennes)")
for _, equipiers in ipairs({1, 6}) do
	vider() A = joueur(1, "4") remplir(A)
	local mobiles, k = {}, 0
	for i, n in ipairs(A.E.LISTE_RESEAU) do if n:find("^S_") or n:find("^PST%d_") or n:find("^E_") then mobiles[#mobiles + 1] = n end end
	anime = function() k = k + 1 for i = 1, 194 do if i <= 153 or k % 10 == 0 then A.E.P[mobiles[i]]:set(1000 * math.sin(k / 50 + i)) end end end
	for i = 1, equipiers do joueur(1 + i, "4_"..(1 + i)) end
	B = joueurs[2]
	local t0 = T while not relie(B) and T - t0 < 60 do passer(0.05) end
	local arrivee = T - t0
	passer(5) A.octets, A.nb, B.octets, B.nb = 0, 0, 0, 0
	LockOn_Options = {script_path = S} local apart = dofile("mod/Cockpit/Scripts/Systems/vol_partage.lua")
	get_param_handle = function() return {} end apart = apart(A.E.LISTE_RESEAU, 850).rang
	local suivis, avant, vus, c0 = {}, {}, 0, os.clock() -- une aiguille ordinaire, hors écrans de vol
	for i, n in ipairs(A.E.LISTE_RESEAU) do if not apart[i] then for q = 1, 153 do if mobiles[q] == n then suivis[#suivis + 1] = n end end end end
	for _ = 1, 600 do passer(0.05) for q, n in ipairs(suivis) do local x = B.E.P[n].v if x ~= avant[q] then vus, avant[q] = vus + 1 / #suivis, x end end end
	local cout = (os.clock() - c0) / 600 / (equipiers + 1)
	local att = 0 for q = 1, 10 do A.E.P.CDE_LEVIER_TRAIN:set(q % 2) local a = T while B.E.P.CDE_LEVIER_TRAIN.v ~= q % 2 and T - a < 9 do passer(0.05) end att = att + (T - a) / 10 end
	print(string.format("%d équipier(s) : poste complet en %.1f s ; pilote envoie %.1f ko/s (%.0f messages/s), un équipier %.2f ko/s ; aiguilles %.1f fois/s ; bouton vu en %.2f s (dont 0,08 de réseau) ; calcul %.2f ms par poste et par pas",
		equipiers, arrivee, A.octets / 30000, A.nb / 30, B.octets / 30000, vus / 30, att, cout * 1000))
	verifier("débit tenu", A.octets / 30 < 25000 and arrivee < 12 and att < 0.8)
	anime = nil
end

print("-- voie directe (UDP, 127.0.0.1), 10 % de pertes")
vider()
local PORT = 48621
local function direct(id, siege, r, pertes)
	r.voie, r.port = "direct", PORT
	local j = {id = id, direct = true, pertes = pertes} joueurs[id] = j j.E = poste(j, siege, r)
	for _, n in ipairs(j.E.LISTE_RESEAU) do j.E.get_param_handle(n):set(0) end
	return j
end
A = direct(1, 0, {code = "ALPHA"}, 0.1) remplir(A) train = A.E.device_commands.LEVIER_TRAIN B = direct(2, 1, {code = "ALPHA"}, 0.1) C = direct(3, 3, {code = "ALPHA"}, 0.1) X = direct(4, 2, {code = "FAUX"})
passer(25)
verifier("reliés, poste complet", relie(B) and relie(C) and egaux(A, B) and egaux(A, C))
verifier("mauvais code : rien ne passe", not relie(X) and X.E.P.S_ALT.v == 0)
A.E.gestes = {} for k = 1, 20 do B.E.SetCommand(train, k % 2) passer(0.2) end passer(3)
verifier("20 gestes, une fois chacun", #A.E.gestes == 20)
A.E.gestes = {} local u = SOCKET.udp() u:setpeername("127.0.0.1", PORT) for _, m in ipairs({"", "GE3|", string.rep("\0", 900)}) do u:send(m) end passer(1)
verifier("messages abîmés sans effet", #A.E.gestes == 0 and egaux(A, B))
local Y = direct(5, 1, {adresse_pilote = "pilote.exemple.invalid"}) passer(1)
verifier("nom d'adresse refusé sans chercher sur Internet, code obligatoire entre deux PC", Y.E.journal[1]:find("en chiffres") and direct(6, 0, {ecoute = "*"}).E.journal[1]:find("code d'équipage"))
end
print(#A.E.LISTE_RESEAU.." valeurs partagées, "..essais.." essais, "..fautes.." faute(s)") os.exit(fautes)
