-- Actionne une commande du poste et relève tout ce qui change par rapport à un avion témoin où l'on n'a rien touché.
-- Lancé par audit_boutons.mjs : luae.exe outils/essai/audit_boutons.lua <dossier des ponts> <situation> <commande ou -> [préparation]
-- Situations : froid, sol, vol, bas (450 m, vitesse d'approche), roule (à 65 m/s sur la piste). Les deux avions tournent ensemble : vrais scripts du poste + vrai modèle de vol (audit_boutons.cpp), fonctions du jeu simulées.
dofile("outils/ecrans/lfs_faux.lua")
local dossier, situation, commande, preparation = arg[1], arg[2] or "vol", arg[3] or "-", arg[4] or ""
local S, COMMUN = "mod/Cockpit/Scripts/", "G:/DCS World/Scripts/Aircrafts/_Common/Cockpit/"
local DEPART = ({froid = 0, sol = 1, vol = 2, bas = 2, roule = 1})[situation]
local pack = function(...) return {n = select("#", ...), ...} end
package.preload["i_18n"] = function() return {translate = function(s) return s end} end
local morceaux = {} -- fichiers déjà lus
local function fichier(f) if not morceaux[f] then morceaux[f] = string.dump(assert(loadfile(f))) end return loadstring(morceaux[f], "@"..f) end
local X0, Z0 = -290000, 670000 -- mer Noire, à l'ouest de Kobouleti
local ROUTE = {{x = X0, y = Z0 - 2000, alt = 3000}, {x = X0 + 18000, y = Z0 + 11000, alt = 3000, name = "Kobuleti"}, {x = X0 + 50000, y = Z0 + 20000, alt = 6000, name = "Zugdidi"}, {x = X0 + 60000, y = Z0 + 70000, alt = 8000}}
-- préparation, la même pour les deux avions : NOM (appui) ou NOM=valeur, séparés par des virgules. @panne=, @attendre=secondes, @ordre2001=manche, @poser_X=valeur (tenue ensuite) ;
-- @apres=NOM : appui fait sur les deux avions après chaque position essayée.
local place = tonumber(commande:match("^OP(%d)_")) -- le joueur s'assoit au poste de la commande
place = place and place + 1 or (commande:find("^AUDIO_D_") or commande:find("^RADIO_D_") or commande:find("^VOLANT_D_") or commande:find("^LAT_D_")) and 1 or 0

-- Mode « lecteurs » : ce que lisent les écrans et le modèle du poste, et ce que donne chaque élément cliquable.
if situation == "lecteurs" then
	LockOn_Options = {script_path = S, common_script_path = COMMUN, init_conditions = {}} _ = function(s) return s end
	local vrai, jauges, lus = dofile, {}, {}
	dofile = function(f) if f:find("KNEEBOARD") or f:find("tools.lua") or f:find("elements_defs") then return end return vrai(f) end
	get_param_handle = function() return {set = function() end, get = function() return 0 end} end
	CreateGauge = function() local g = {} jauges[#jauges + 1] = g return g end LoRegisterPanelControls = function() return {} end make_default_activity = function() end
	dofile(S.."mainpanel_init.lua") for _, g in ipairs(jauges) do if g.parameter_name then print("JAUGE", g.parameter_name, g.arg_number) end end
	dofile(S.."clickabledata.lua") dofile(S.."commandes.lua")
	for nom, e in pairs(elements) do for i, a in ipairs(e.action) do print("CLIC", nom, COMMANDES[a] and COMMANDES[a].nom or "?", e.arg[i], e.arg_lim[i][1], e.arg_lim[i][2], e.device == devices[COMMANDES[a] and COMMANDES[a].systeme] and 1 or 0) end end
	FOV, MILLYRADIANS, h_clip_relations = 1, 2, {REWRITE_LEVEL = 1, COMPARE = 2, NULL = 0, INCREASE_IF_LEVEL = 3, DECREASE_IF_LEVEL = 5}
	get_terrain_related_data = function(k) return k == "name" and "Caucasus" or nil end
	SetScale = function() end SetCustomScale = function() end set_circle = function() end GetAspect = function() return 0.75 end MakeMaterial = function() return "m" end MakeFont = function() return "f" end
	CreateElement = function() return {} end Add = function(e) for _, p in ipairs(e.element_params or {}) do lus[p] = lus[p] or {} lus[p][ECRAN] = true end end
	for l in io.lines(S.."device_init.lua") do local nom = l:match('^ecran%("([%w_]+)"%)') if nom then
		ECRAN, HUD = nil, nil dofile(S.."Ecrans/"..nom.."/init.lua") local pages = page_subsets
		for _, p in ipairs(pages) do ECRAN, HUD = nil, nil dofile(p) end
	end end
	for p, l in pairs(lus) do local e = {} for k in pairs(l) do e[#e + 1] = k end table.sort(e) print("ECRAN", p, table.concat(e, " ")) end
	os.exit(0)
end

local function avion(numero)
	local pont = assert(package.loadlib(dossier.."/pont_"..numero..".dll", "ouvrir"))()
	local W = setmetatable({}, {__index = _G}) -- le jeu, vu par cet avion
	local M = {pont = pont, monde = W, systemes = {}, journal = {}, temps = 0, poses = {}}
	local function noter(genre, t) M.journal[#M.journal + 1] = genre.." "..t end
	local poignees = {}
	function W.get_param_handle(nom)
		local p = poignees[nom]
		if not p then local h = pont.prendre(nom) p = {set = function(_, v) if v == true then v = 1 elseif not v then v = 0 end pont.ecrire(h, v) end, get = function() return pont.lire(h) end} poignees[nom] = p end
		return p
	end
	local lire, poser = function(n) return W.get_param_handle(n):get() end, function(n, v) W.get_param_handle(n):set(v) end
	M.lire, M.poser = lire, poser
	-- hasard : la même suite pour les deux avions
	local graine = 12345
	W.math = setmetatable({random = function(a, b) graine = (graine * 16807) % 2147483647 local r = graine / 2147483647 if not a then return r end if not b then a, b = 1, a end return a + math.floor(r * (b - a + 1)) end, randomseed = function() end}, {__index = math})
	W.os = setmetatable({clock = function() return M.temps end, time = function() return 1000000 + math.floor(M.temps) end}, {__index = os})
	W.LockOn_Options = {script_path = S, common_script_path = COMMUN, init_conditions = {birth_place = ({[0] = "GROUND_COLD", "GROUND_HOT", "AIR_HOT"})[DEPART]}, cockpit = {}}
	W._ = function(s) return s end
	W.log = {INFO = 1, WARNING = 2, ERROR = 3, write = function() end}
	W.make_default_activity = function(d) M.cadence = d end
	W.get_absolute_model_time = function() return 36000 + M.temps end
	W.get_player_crew_index = function() return place end
	W.get_mission_route = function() return ROUTE end
	W.get_aircraft_mission_data = function(k) return k == "Radio" and {{channels = {127.5, 119.0, 500.0}}, {channels = {260.0, 243.0}}} or nil end
	W.get_terrain_related_data = function(k) return k == "beacons" and "G:/DCS World/Mods/terrains/Caucasus/Beacons.lua" or k == "name" and "Caucasus" or nil end
	W.lo_to_geo_coords = function(x, z) return {lat = 42.18 + (x - X0) / 111120, lon = 42.48 + (z - Z0) / 82000} end
	W.geo_to_lo_coords = function(a, o) return {x = X0 + (a - 42.18) * 111120, z = Z0 + (o - 42.48) * 82000} end
	W.print_message_to_user = function(t) noter("MESSAGE", tostring(t):gsub("%s+", " "):sub(1, 90)) end
	W.dispatch_action = function(_, c, v) noter("ORDRE", tostring(c)) end
	W.set_aircraft_draw_argument_value = function(a, v) poser("DES_"..a, v) end
	W.get_aircraft_draw_argument_value = function(a) return a < 30 and lire("EXT_"..a) or lire("DES_"..a) end
	W.get_cockpit_draw_argument_value = function() return 0 end
	W.create_sound_host = function() return {create_sound = function(_, nom) return {play_once = function() noter("SON", nom) end, play_continue = function() noter("SON", nom) end, stop = function() noter("SON", nom.." arrêté") end, update = function() end, is_playing = function() return false end} end} end
	local rad = math.rad
	W.get_base_data = function() return setmetatable({
		getSelfCoordinates = function() return X0 + lire("PHY_x"), lire("PHY_y"), Z0 + lire("PHY_z") end, getHeading = function() return 2 * math.pi - rad(lire("PHY_cap")) end, getMagneticHeading = function() return rad(lire("PHY_cap") - 5) end,
		getTrueAirSpeed = function() return lire("PHY_tas") end, getBarometricAltitude = function() return lire("PHY_y") end, getPitch = function() return rad(lire("PHY_assiette")) end, getRoll = function() return rad(lire("PHY_gite")) end, getVerticalVelocity = function() return lire("PHY_vz") end,
		getStickPitchPosition = function() return 0 end, getStickRollPosition = function() return 0 end, getRudderPosition = function() return 0 end, getVerticalAcceleration = function() return lire("PHY_nz") end,
		getWOW_LeftMainLandingGear = function() return lire("PHY_au_sol") end, getWOW_RightMainLandingGear = function() return lire("PHY_au_sol") end}, {__index = function(_, k) error("donnée du jeu non simulée : "..k) end}) end
	-- radios du jeu : l'état entendu par DCS est relevé comme une valeur (DCS_...)
	local function radio(nom)
		local r = {} poser("DCS_"..nom.."_HZ", 0)
		function r:is_on() return lire("DCS_"..nom.."_MARCHE") == 1 end
		function r:set_on_off(v) poser("DCS_"..nom.."_MARCHE", (v == true or v == 1) and 1 or 0) end
		function r:get_frequency() return lire("DCS_"..nom.."_HZ") end
		function r:is_frequency_in_range(f) return f >= 118e6 and f <= 136.975e6 or f >= 225e6 and f <= 399.975e6 end
		function r:set_frequency(f) poser("DCS_"..nom.."_HZ", f) end
		function r:set_volume(v) poser("DCS_"..nom.."_VOLUME", v) end
		function r:set_modulation(m) poser("DCS_"..nom.."_MODULATION", m) end
		return r
	end
	local jeu = {COM1 = radio("COM1"), COM2 = radio("COM2"),
		INTERCOM = {set_communicator = function(_, i) poser("DCS_EMETTEUR", i) end, make_setup_for_communicator = function() end},
		RADAR_JEU = {set_power = function(_, v) poser("DCS_RADAR", v) end}, ECOUTE_JEU = {set_power = function(_, v) poser("DCS_ECOUTE", v) end},
		ELEC_RADIO = {DC_Battery_on = function(_, v) poser("DCS_COURANT_RADIO", v) end, AC_Generator_1_on = function() end}}
	W.dofile = function(f) return fichier(f)() end
	-- les systèmes, chacun dans son propre monde
	local function charger(id, chemin)
		local E, objet = setmetatable({}, {__index = W}), {}
		E._G = E
		function objet:listen_command() end
		function objet:performClickableAction(i, v) E.SetCommand(i, v) end
		function objet:SetCommand(i, v) E.SetCommand(i, v) end
		E.GetSelf = function() return objet end
		E.GetDevice = function(i)
			if M.systemes[i] then return M.systemes[i].objet end
			for k, o in pairs(jeu) do if W.devices[k] == i then return o end end
		end
		E.dofile = function(f)
			local l = fichier(f) setfenv(l, E) local r = pack(l())
			if f:find("reglages_capteurs") then E.SOURCE_D_ESSAI = true E.JOURNAL_CAPTEURS = false end
			return unpack(r, 1, r.n)
		end
		E.loadfile = function(f) local l = fichier(f) return setfenv(l, E) end
		E.need_to_be_closed = nil
		M.cadence = 0.05
		M.systemes[id] = {monde = E, objet = objet, nom = chemin:match("([%w_]+)%.lua")}
		E.dofile(chemin)
		M.systemes[id].cadence, M.systemes[id].reste = M.cadence, 0
	end
	setfenv(fichier(S.."devices.lua"), W)() setfenv(fichier(S.."command_defs.lua"), W)() setfenv(fichier(S.."commandes.lua"), W)()
	local liste = {}
	for l in io.lines(S.."device_init.lua") do local n, f = l:match('creators%[devices%["([%w_]+)"%]%] = {"avLuaDevice", LockOn_Options%.script_path%.%."([^"]+)"}') if n then liste[#liste + 1] = {W.devices[n], S..f} end end
	pont.debut(DEPART, situation == "bas" and 390 or 3000, ({vol = 160, bas = 88, roule = 65})[situation] or 0, 30, 9000)
	for _, x in ipairs(liste) do charger(x[1], x[2]) end
	for _, x in ipairs(liste) do local E = M.systemes[x[1]].monde if E.post_initialize then E.post_initialize() end end
	if situation == "roule" then M.systemes[W.devices.TRAIN].monde.SetCommand(W.device_commands.FREIN_PARC, 0) end
	function M.avancer() -- 0,05 s
		for _, x in ipairs(liste) do local s = M.systemes[x[1]] if s.monde.update then s.reste = s.reste + 0.05 while s.reste > 1e-6 do s.reste = s.reste - s.cadence s.monde.update() end end end
		for n, v in pairs(M.poses) do poser(n, v) end
		pont.pas(8) M.temps = M.temps + 0.05
	end
	function M.actionner(nom, v)
		local id = W.device_commands[nom] local c = W.COMMANDES[id]
		if c then M.systemes[W.devices[c.systeme]].monde.SetCommand(id, v) else M.systemes[W.devices.TOUCHES].monde.SetCommand(id, v) end
	end
	M.commandes, M.device_commands = W.COMMANDES, W.device_commands
	return M
end

local temoin, essai = avion(1), avion(2)
local cases, t = temoin.pont.cases(), 0
local releve = false
local function passer(s)
	for _ = 1, math.floor(s * 20 + 0.5) do
		temoin.avancer() essai.avancer() t = t + 0.05
		if releve then essai.pont.comparer(cases, t) end
	end
end
passer(({vol = 12, bas = 3, roule = 1})[situation] or 8)
local apres = nil
-- préparation, la même sur les deux avions
for x in preparation:gmatch("[^,]+") do
	local nom, v = x:match("^([^=]+)=?(.*)$") v = tonumber(v)
	for _, a in ipairs({temoin, essai}) do
		if nom == "@panne" then a.pont.panne(x:match("=(.*)"))
		elseif nom == "@attendre" then
		elseif nom == "@apres" then apres = x:match("=(.*)")
		elseif nom:find("^@ordre") then a.pont.ordre(tonumber(nom:match("%d+")), v)
		elseif nom:find("^@monde_") then a.pont.monde(nom:sub(8), v)
		elseif nom:find("^@poser_") then a.poses[nom:sub(8)] = v
		elseif v then a.actionner(nom, v)
		else a.actionner(nom, 1) end
	end
	if nom == "@attendre" then passer(v) elseif not v and nom:sub(1, 1) ~= "@" then passer(0.2) temoin.actionner(nom, 0) essai.actionner(nom, 0) passer(0.2) else passer(0.1) end
end
passer(1)
releve = true
local avant_t, avant_e = #temoin.journal, #essai.journal

-- toutes les positions que la souris peut donner
if commande ~= "-" then
	local E = setmetatable({}, {__index = temoin.monde}) E.dofile = function(f) if f:find("command_defs") or f:find("devices%.lua") then return end return setfenv(fichier(f), E)() end E.require = require
	setfenv(fichier(S.."clickabledata.lua"), E)()
	local id, el, k = temoin.device_commands[commande]
	for _, e in pairs(E.elements) do for i, a in ipairs(e.action) do if a == id then el, k = e, i break end end if el then break end end
	if not el then print("ERREUR\tpas d'élément cliquable") os.exit(1) end
	local c, repos = temoin.commandes[id], essai.lire("CDE_"..commande)
	local tenue = situation == "vol" and 5 or 4
	local function aller(v, s)
		essai.actionner(commande, v)
		if apres then passer(0.5) temoin.actionner(apres, 1) essai.actionner(apres, 1) passer(0.2) temoin.actionner(apres, 0) essai.actionner(apres, 0) end
		passer(s)
	end
	if c.typ == "MOLETTE_P" then for _, n in ipairs({3, -6, 3}) do for _ = 1, math.abs(n) do aller(n > 0 and 0.05 or -0.05, 0.2) end passer(tenue) end
	elseif el.stop_action and el.stop_action[k] then -- à rappel : appui bref, second appui, appui long
		local v = {} for i, a in ipairs(el.action) do if a == id then v[#v + 1] = el.arg_value[i] end end
		for _, x in ipairs(v) do aller(x, 0.2) aller(0, tenue) aller(x, 0.2) aller(0, tenue) aller(x, 3) aller(0, tenue) end
		if #v > 1 and repos ~= 0 then aller(repos, tenue) end
	else
		local a, b, pas, l = el.arg_lim[k][1], el.arg_lim[k][2], math.abs(el.arg_value[k]), {}
		if el.class[k] == E.class_type.LEV then l = {a, (a + b) / 2, b} else for i = 0, math.floor((b - a) / pas + 0.5) do l[#l + 1] = a + i * pas end end
		for _, v in ipairs(l) do if math.abs(v - essai.lire("CDE_"..commande)) > 1e-6 then aller(v, tenue) end end
		if math.abs(repos - essai.lire("CDE_"..commande)) > 1e-6 then aller(repos, tenue) end
	end
else passer(20) end

local function sortir(x) if type(x) == "number" then return string.format("%.6g", x) end return "\""..tostring(x).."\"" end
for _, x in ipairs(essai.pont.bilan()) do print(string.format("%s\t%.6g\t%.2f\t%s\t%s", x[1], x[2], x[3], sortir(x[4]), sortir(x[5]))) end
local solde = {}
for i = avant_e + 1, #essai.journal do solde[essai.journal[i]] = (solde[essai.journal[i]] or 0) + 1 end
for i = avant_t + 1, #temoin.journal do solde[temoin.journal[i]] = (solde[temoin.journal[i]] or 0) - 1 end
for k, v in pairs(solde) do if v ~= 0 then print("EVT\t"..v.."\t"..k) end end
print("FIN\t"..string.format("%.1f", t).."\t"..string.format("%.2f", os.clock()))
if arg[5] then for n in arg[5]:gmatch("[^,]+") do print("VAL", n, temoin.lire(n), essai.lire(n)) end end
os.exit(0)
