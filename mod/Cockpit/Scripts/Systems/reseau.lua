-- Système RESEAU : partage du poste entre les joueurs d'un même avion. Coupé par défaut (reglages_reseau.lua).
-- La place 1 calcule tout et envoie l'état du poste ; les autres places l'affichent et envoient leurs gestes.
-- Messages UDP en texte : GE1|code|genre|contenu. E = état (numéro=valeur), G = geste (numéro=valeur), B = bonjour.
-- Rien de reçu n'est exécuté : seulement des numéros connus et des valeurs vérifiées.
dofile(LockOn_Options.script_path.."devices.lua")
dofile(LockOn_Options.script_path.."command_defs.lua")
dofile(LockOn_Options.script_path.."commandes.lua")
dofile(LockOn_Options.script_path.."reglages_reseau.lua")
dofile(LockOn_Options.script_path.."reseau_liste.lua") -- LISTE_RESEAU : noms des valeurs partagées, même ordre partout
local dt = 0.05
make_default_activity(dt)
local TETE = "GE1|"..RESEAU.code.."|"..#LISTE_RESEAU.."|"
local invite = get_param_handle("INVITE")
local prise, role, temps = nil, nil, 0
local poignee, dernier, est_commande, attendu = {}, {}, {}, {}
local gestes, numero_t = {}, {}
for id, c in pairs(COMMANDES) do gestes[id] = c end
for nom, id in pairs(device_commands) do if nom:find("^T_") and nom ~= "T_PLACE" then numero_t[id] = nom end end
local par_nom = {} for id, c in pairs(COMMANDES) do if not par_nom[c.nom] then par_nom[c.nom] = id end end
for i, nom in ipairs(LISTE_RESEAU) do poignee[i] = get_param_handle(nom) local c = nom:match("^CDE_(.+)") est_commande[i] = c and par_nom[c] or nil end

local function dire(t) if log and log.write then log.write("GLOBALEYE", log.INFO, "partage : "..t) end end
local function ouvrir()
	local dossier = package.cpath:match("([^;]*bin%-mt)\\lua%-%?%.dll") or package.cpath:match("([^;]*bin)\\lua%-%?%.dll")
	local ok, f = pcall(package.loadlib, tostring(dossier).."\\lua-socket.dll", "luaopen_socket_core")
	if not ok or type(f) ~= "function" then return nil, "brique réseau introuvable" end
	local bon, s = pcall(f)
	if not bon or type(s) ~= "table" then return nil, "brique réseau refusée" end
	local u = s.udp()
	u:settimeout(0)
	if role == "pilote" then
		local r, e = u:setsockname(RESEAU.ecoute, RESEAU.port)
		if not r then u:close() return nil, "port "..RESEAU.port.." : "..tostring(e) end
	else
		local r, e = u:setpeername(RESEAU.adresse_pilote, RESEAU.port)
		if not r then u:close() return nil, "adresse : "..tostring(e) end
	end
	return u
end
local function ecrire(v)
	if type(v) == "string" then return "~"..v:gsub("[;|\r\n]", " "):sub(1, 40) end
	return string.format("%.6g", v)
end
local function lire_valeur(t)
	if t:sub(1, 1) == "~" then return t:sub(2, 41) end
	local n = tonumber(t)
	if n and n == n and math.abs(n) < 1e9 then return n end
end
local function lire_tete(m) if #m < 4000 and m:sub(1, #TETE) == TETE then return m:sub(#TETE + 1, #TETE + 1), m:sub(#TETE + 3) end end

-- ---------------------------------------------------------------- place 1
local clients, nb_clients, tour = {}, 0, 0
local function diffuser(genre, morceaux)
	local lot, n = {}, 0
	local function partir()
		if n == 0 then return end
		local m = TETE..genre.."|"..table.concat(lot, ";")
		for _, c in pairs(clients) do prise:sendto(m, c.ip, c.port) end
		lot, n = {}, 0
	end
	for _, x in ipairs(morceaux) do
		if n + #x + 1 > 1150 then partir() end
		lot[#lot + 1] = x n = n + #x + 1
	end
	partir()
end
local function appliquer(id, v)
	if gestes[id] then GetDevice(devices[gestes[id].systeme]):performClickableAction(id, v, true)
	elseif numero_t[id] then GetDevice(devices["TOUCHES"]):SetCommand(id, v) end
end
local function pilote()
	for _ = 1, 40 do
		local m, ip, port = prise:receivefrom()
		if not m then break end
		local genre, reste = lire_tete(m)
		if genre then
			local cle = ip..":"..port
			if not clients[cle] and nb_clients < 6 then clients[cle] = {ip = ip, port = port} nb_clients = nb_clients + 1 dernier = {} dire("un équipier se joint") end
			if clients[cle] then
				clients[cle].vu = temps
				if genre == "G" then
					for id, v in reste:gmatch("(%d+)=([^;]+)") do
						id, v = tonumber(id), lire_valeur(v)
						if type(v) == "number" and (gestes[id] or numero_t[id]) then appliquer(id, math.max(-1, math.min(1, v))) end
					end
				end
			end
		end
	end
	for cle, c in pairs(clients) do if temps - c.vu > 5 then clients[cle] = nil nb_clients = nb_clients - 1 dire("un équipier est parti") end end
	if nb_clients == 0 then return end
	-- ce qui a changé, plus une petite part du reste à chaque fois : un message perdu se répare tout seul en deux secondes
	local envoi, n = {}, #LISTE_RESEAU
	for i = 1, n do
		local v = poignee[i]:get()
		if v ~= dernier[i] or i % 40 == tour then dernier[i] = v envoi[#envoi + 1] = i.."="..ecrire(v) end
	end
	tour = (tour + 1) % 40
	diffuser("E", envoi)
end

-- ---------------------------------------------------------------- autres places
local file, bonjour, recus, entier, vu, rappel = {}, 0, {}, false, 0, 0
local function equipier()
	bonjour = bonjour - dt
	if #file > 0 then prise:send(TETE.."G|"..table.concat(file, ";")) file = {} elseif bonjour <= 0 then prise:send(TETE.."B|") bonjour = 1 end
	for _ = 1, 40 do
		local m = prise:receive()
		if not m then break end
		local genre, reste = lire_tete(m)
		if genre == "E" then
			vu = temps
			for i, t in reste:gmatch("(%d+)=([^;]*)") do
				i = tonumber(i)
				local v = lire_valeur(t)
				if poignee[i] and v ~= nil then
					local id = est_commande[i]
					if id and recus[i] ~= v and type(v) == "number" and gestes[id].typ ~= "MOLETTE_P" and math.abs(poignee[i]:get() - v) > 0.001 then
						attendu[id] = {v, temps} -- le bouton bouge ici aussi, sans repartir vers la place 1
						GetDevice(devices[gestes[id].systeme]):performClickableAction(id, v, true)
					end
					poignee[i]:set(v)
					if not entier and recus[i] == nil then recus.n = (recus.n or 0) + 1 if recus.n == #LISTE_RESEAU then entier = true dire("poste reçu en entier") end end
					recus[i] = v
				end
			end
		end
	end
end
-- sans nouvelles de la place 1, les écrans restent figés ou noirs : on le dit au joueur
local function prevenir()
	if temps - vu > 6 and temps > rappel then rappel = temps + 15 print_message_to_user("Partage du poste : en attente du pilote ("..RESEAU.adresse_pilote..")", 8) end
end
-- gestes faits à cette place (Systems/commun.lua les envoie ici)
function SetCommand(id, v)
	if role ~= "invite" or not entier then return end
	local a = attendu[id]
	attendu[id] = nil
	if a and temps - a[2] < 1 and math.abs(a[1] - v) < 0.001 then return end
	-- les commandes de vol ne partent que de la place du copilote
	if numero_t[id] and RESEAU.role == "auto" and get_player_crew_index() ~= 1 then return end
	if #file < 60 then file[#file + 1] = id.."="..string.format("%.4f", v) end
end

function post_initialize()
	invite:set(0)
	if not RESEAU.actif then return end
	role = RESEAU.role ~= "auto" and RESEAU.role or get_player_crew_index() == 0 and "pilote" or "invite"
	local e
	prise, e = ouvrir()
	if not prise then dire("coupé, "..e) return end
	if role == "invite" then invite:set(1) end
	dire("actif, rôle "..role)
end
function update()
	if not prise then return end
	temps = temps + dt
	local ok, e = pcall(role == "pilote" and pilote or equipier)
	if role == "invite" then prevenir() end
	if not ok then dire("arrêté, "..tostring(e)) pcall(function() prise:close() end) prise = nil invite:set(0) end
end
need_to_be_closed = false
