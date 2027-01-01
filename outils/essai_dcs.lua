-- Charge les fichiers du cockpit comme le ferait DCS (fonctions du jeu simulées) et vérifie leur cohérence.
-- Lancer depuis le dossier du projet : "G:/DCS World/bin/luae.exe" outils/essai_dcs.lua
local COMMUN = "G:/DCS World/Scripts/Aircrafts/_Common/Cockpit/"
local S = "mod/Cockpit/Scripts/"
local fautes, n = {}, {}
local function faute(...) fautes[#fautes + 1] = table.concat({...}, " ") end
local vrai_dofile = dofile
LockOn_Options = {script_path = S, common_script_path = COMMUN}
package.preload["i_18n"] = function() return {translate = function(s) return s end} end
dofile("outils/ecrans/lfs_faux.lua")
_ = function(s) return s end
local P = {}
local CONTROLE = dofile("outils/textes_ecran.lua")
function get_param_handle(nom) P[nom] = P[nom] or {v = 0, set = function(s, v) CONTROLE(nom, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[nom] end
function make_default_activity(d) dt_feux = d end
-- Radios et interphone du jeu, simulés. Le jeu ne documente pas set_on_off : COM1 n'accepte ici que vrai/faux, COM2 que 1/0.
JEU = {ordres = {}}
local function fausse_radio(genre)
	local r = {hz = 0, volume = 0, allumee = false}
	function r:is_on() return r.allumee end
	function r:set_on_off(v) if type(v) ~= genre then error("type refuse") end r.allumee = v == true or v == 1 end
	function r:get_frequency() return r.hz end
	function r:is_frequency_in_range(f) return f >= 118e6 and f <= 136.975e6 or f >= 225e6 and f <= 399.975e6 end
	function r:set_frequency(f) if not r:is_frequency_in_range(f) or f % 25000 ~= 0 then faute("radio : frequence fausse", tostring(f)) end r.hz = f end
	function r:set_volume(v) if v < 0 or v > 1 then faute("radio : volume faux", v) end r.volume = v end
	function r:set_modulation(m) r.modulation = m end
	return r
end
JEU.COM1, JEU.COM2 = fausse_radio("boolean"), fausse_radio("number")
JEU.INTERCOM = {set_communicator = function(s, i) s.choix = i end, make_setup_for_communicator = function() end}
JEU.RADAR_JEU, JEU.ECOUTE_JEU = {set_power = function(s, v) s.marche = v end}, {set_power = function(s, v) s.marche = v end}
JEU.ELEC_RADIO = {DC_Battery_on = function(s, v) s.batterie = v end, AC_Generator_1_on = function() end}
function get_aircraft_mission_data(k) return k == "Radio" and {{channels = {127.5, 119.0, 500.0}}, {channels = {260.0, 243.0}}} or nil end
function GetDevice(id) for k, o in pairs(JEU) do if devices and id == devices[k] then return o end end return {SetCommand = function(_, i, v) if type(i) ~= "number" or type(v) ~= "number" then faute("ordre faux", tostring(i), tostring(v)) end end, performClickableAction = function(_, i, v) n.gestes = (n.gestes or 0) + 1 if type(i) ~= "number" or type(v) ~= "number" then faute("geste faux", tostring(i), tostring(v)) end end} end
function print_message_to_user() end
function get_terrain_related_data(k) return k == "beacons" and "G:/DCS World/Mods/terrains/Caucasus/Beacons.lua" or nil end
function dispatch_action(_, c, v) JEU.ordres[#JEU.ordres + 1] = c.."="..tostring(v) if (c >= 483 and c <= 485 or c == 1625 or c == 1672) then v = v or 0 end if type(v) ~= "number" or v ~= v or math.abs(v) > (c == 1602 and 7 or 1) then faute("ordre de vol hors limites", c, v) end n.ordres_vol = (n.ordres_vol or 0) + 1 end
function get_cockpit_draw_argument_value() return 0 end
function LoRegisterPanelControls() return {} end
local jauges = {}
local dessin = {[0] = 1} -- arguments du modèle extérieur (train sorti)
function set_aircraft_draw_argument_value(a, v) dessin[a] = v end
function get_aircraft_draw_argument_value(a) return dessin[a] or 0 end
-- avion simulé : cap 30° (grille), 5° de déclinaison, 150 m/s, route de quatre points
AVION = {x = -290000, z = 670000, alt = 3000, cap = math.rad(30), v = 150}
ROUTE = {{x = -290000, y = 668000, alt = 3000}, {x = -272000, y = 681000, alt = 3000, name = "Kobuleti"}, {x = -240000, y = 690000, alt = 6000, name = "Zugdidi é"}, {x = -230000, y = 740000, alt = 8000}}
function get_base_data() return {
	getSelfCoordinates = function() return AVION.x, AVION.alt, AVION.z end, getHeading = function() return 2 * math.pi - AVION.cap end,
	getMagneticHeading = function() return AVION.cap + math.rad(5) end, getTrueAirSpeed = function() return AVION.v end, getBarometricAltitude = function() return AVION.alt end,
	getStickPitchPosition = function() return 50 end, getStickRollPosition = function() return -20 end, getRudderPosition = function() return 0 end,
	getVerticalVelocity = function() return 0 end, getRoll = function() return 0 end, getVerticalAcceleration = function() return 1 end, getWOW_LeftMainLandingGear = function() return 0 end, getWOW_RightMainLandingGear = function() return 0 end} end
function get_mission_route() return ROUTE end
function get_player_crew_index() return 0 end
sons_joues = 0
function create_sound_host() return {create_sound = function(_, nom) -- le fichier de description et le son doivent exister
	local f = io.open("mod/Sounds/sdef/"..nom..".sdef") local w = f and io.open("mod/Sounds/Effects/"..nom..".wav", "rb")
	if not w then faute("son absent : "..nom) else f:close() w:close() end
	return {play_once = function() sons_joues = sons_joues + 1 end, stop = function() end} end} end
function get_absolute_model_time() return 36000 end
function lo_to_geo_coords(x, z) return {lat = 42.18, lon = 42.48} end
function CreateGauge() local g = {} jauges[#jauges + 1] = g return g end
dofile = function(f) if f:find("KNEEBOARD") or f:find("tools.lua") then return end return vrai_dofile(f) end

dofile(S.."clickabledata.lua")
local args = {}
for nom, e in pairs(elements) do
	n.elements = (n.elements or 0) + 1
	if type(e.device) ~= "number" then faute(nom, "sans systeme") end
	if #e.class ~= #e.arg or #e.class ~= #e.arg_value or #e.class ~= #e.arg_lim or #e.class ~= #e.action then faute(nom, "tables de tailles differentes") end
	for i, l in ipairs(e.arg_lim) do
		if type(l) ~= "table" or l[1] >= l[2] then faute(nom, "butees fausses") end
		if type(e.action[i]) ~= "number" then faute(nom, "commande absente") end
		if args[e.arg[i]] and args[e.arg[i]] ~= nom and e.arg[i] ~= 8026 then faute(nom, "argument deja pris par", args[e.arg[i]]) end -- zones des écrans et des claviers arrière : un seul argument factice pour toutes, exprès
		args[e.arg[i]] = nom
	end
end
-- Simulation des clics : chaque bascule ou selecteur doit tomber juste sur ses crans et buter.
for nom, e in pairs(elements) do
	if e.class[1] == class_type.TUMB and e.cycle == false then
		local l, v = e.arg_lim[1], e.arg_lim[1][1]
		local pas = math.floor((l[2] - l[1]) / e.arg_value[1] + 0.5)
		for i = 1, pas do v = v + e.arg_value[1] end
		if math.abs(v - l[2]) > 0.001 then faute(nom, "crans non alignes sur la butee", v) end
		n.crans = (n.crans or 0) + 1
	end
end
dofile(S.."commandes.lua")
for id, c in pairs(COMMANDES) do n.commandes = (n.commandes or 0) + 1 if not devices[c.systeme] then faute(c.nom, "systeme inconnu") end end
dofile(S.."mainpanel_init.lua")
local lus = {}
for _, g in ipairs(jauges) do
	n.jauges = (n.jauges or 0) + 1
	if not g.arg_number or not g.parameter_name then faute("jauge incomplete") end
	if lus[g.arg_number] or args[g.arg_number] then faute("jauge sur un argument deja pris", g.arg_number) end
	lus[g.arg_number] = true
end
dofile(S.."device_init.lua")
-- Systemes : on les charge un par un et on envoie toutes leurs commandes.
-- Radios du jeu : leurs fichiers se chargent, le menu radio y trouve ce qu'il lui faut, et leurs liens existent.
for nom, objet in pairs(JEU) do if nom ~= "ordres" and creators[devices[nom]] then
	local c = creators[devices[nom]]
	creators[devices[nom]] = nil -- essayés ici, pas avec nos systèmes
	for _, l in ipairs(c[3] or {}) do if type(l) ~= "number" then faute(nom, "lien vers un appareil inconnu") end end
	local monde = setmetatable({}, {__index = _G})
	monde.GetSelf = function() return objet end
	monde.dofile = function(f) local l = assert(loadfile(f)) setfenv(l, monde) l() end
	local ok, e = pcall(function() monde.dofile(c[2]) monde.post_initialize() monde.update() end)
	if not ok then faute(nom, tostring(e)) end
	if monde.need_to_be_closed ~= false then faute(nom, "script ferme par le jeu") end
	if nom:find("^COM") and ok then
		local g = monde.GUI
		if type(g.displayName) ~= "string" or not g.AM or g.range or #g.ranges ~= 2 or g.ranges[1].min ~= 118e6 or g.ranges[2].max ~= 399.975e6 then faute(nom, "menu radio incomplet") end
		if not (monde.innerNoise > 0 and monde.power > 0 and monde.agr.input_signal_deviation > 0) then faute(nom, "caracteristiques fausses") end
	end
	n.radios_du_jeu = (n.radios_du_jeu or 0) + 1
end end
-- Boule optronique : angles de l'avion et pièces du modèle
do
	local base, donner, r, q = get_base_data(), get_base_data, 0, 0
	base.getRoll, base.getPitch = function() return math.rad(r) end, function() return math.rad(q) end
	get_base_data = function() return base end
	local soi = GetSelf GetSelf = function() return {} end dofile(creators[devices.CONTRE_MESURES][2]) post_initialize() update() creators[devices.CONTRE_MESURES], GetSelf = nil, soi -- essayé par outils/essai_contre_mesures.lua
	dofile(creators[devices.CAMERA_TOILE][2]) post_initialize() update() creators[devices.CAMERA_TOILE] = nil -- essayé par outils/essai_camera.lua
	dofile(creators[devices.BOULE][2]) post_initialize() creators[devices.BOULE] = nil
	local h = get_param_handle
	local function voir(titre, lu, attendu) n.essais_boule = (n.essais_boule or 0) + 1 if math.abs(lu - attendu) > 0.01 then faute("boule :", titre, lu, "au lieu de", attendu) end end
	local function viser(cap, site) h("TUR_MODE"):set(2) h("TUR_CAP"):set(cap) h("TUR_SITE_FIN"):set(site) h("TUR_CHAMP"):set(2) for _ = 1, 400 do update() end end
	viser(30, 0) voir("droit devant", dessin[1702], 0) voir("a l'horizon", dessin[1703], 0)
	viser(120, -45) voir("a droite", dessin[1702], -0.5) voir("vers le bas", dessin[1703], 0.5)
	r = 10 viser(120, 0) voir("incline a droite", dessin[1703], -0.5) r, q = 0, 10 viser(30, 0) voir("cabre", dessin[1703], 10 / 90)
	r, q = 20, 0 viser(30, 0) voir("horizon redresse", h("MB_CAM_ROULIS"):get(), -20) viser(120, 0) voir("incline, de cote", h("MB_CAM_ROULIS"):get(), 0) r = 0
	-- image demandée seulement à la place qui la montre, jamais par la commande 1625 des miroirs
	local siege, place, ordre = 0, get_player_crew_index, dispatch_action
	get_player_crew_index = function() return siege end
	dispatch_action = function(_, c) if c == 1625 then faute("boule : miroirs du jeu touches") end end
	h("MB_AVANT_PRETE"):set(1)
	local function etat(titre, s, attendu)
		siege = s for i = 1, 60 do h("MB_CAM_VIE"):set(i) update() end
		voir(titre..", image", s >= 2 and h("MB_IMAGE"):get() or h("MB_AVANT_IMAGE"):get(), attendu)
	end
	h("S_CAMERA"):set(0) h("PAGE_OP4"):set(4) etat("place du pilote", 0, 0) etat("poste 4", 5, 1) etat("retour devant", 0, 0) etat("deuxieme visite", 5, 1)
	etat("poste 3, autre page", 4, 0) h("TUR_MODE"):set(1) etat("tourelle arretee", 5, 0) h("S_CAMERA"):set(1) etat("camera de la VTH pas au poste", 5, 0)
	etat("VTH", 0, 1) etat("VTH du copilote eteinte", 1, 0) h("S_CAMERA"):set(0) etat("VTH coupee", 0, 0)
	h("S_CAMERA_D"):set(1) etat("VTH du copilote pas a gauche", 0, 0) etat("VTH du copilote", 1, 1) h("S_CAMERA_D"):set(0) etat("VTH du copilote coupee", 1, 0)
	for s, q in pairs({[0] = {0, 1}, [1] = {1, 0}, [4] = {1, 1}}) do siege = s update() voir("viseur gauche dessine", h("MB_VTH_AILLEURS"):get(), q[1]) voir("viseur droit dessine", h("MB_VTH_AILLEURS_D"):get(), q[2]) end
	dispatch_action = ordre
	get_player_crew_index = place h("PAGE_OP4"):set(0)
	get_base_data = donner
end
for id, c in pairs(creators) do
	n.systemes = (n.systemes or 0) + 1
	local ecoute, D = {}, {}
	function D:listen_command(i) if COMMANDES[i] then ecoute[i] = true else D.ordres = (D.ordres or 0) + 1 end end
	function D:performClickableAction(i, v) SetCommand(i, v) end
	GetSelf = function() return D end
	sur_commande, sur_temps = nil, nil
	device_commands, COMMANDES = nil, nil -- chaque système démarre à neuf dans le jeu
	dofile(c[2])
	if c[2]:find("navigation") or c[2]:find("ecrans") or c[2]:find("operateurs") then DEPART = DEPART or {} for k, p in pairs(P) do DEPART[k] = type(p.v) end end
	get_param_handle("ALIM_BARRE_SEC"):set(1)
	if c[2]:find("operateurs") then local pas = update update = function() pas() pas() end end -- 40 pas par seconde
	post_initialize() update()
	local total = 0
	for i in pairs(ecoute) do
		total = total + 1
		if COMMANDES[i].nom:find("_CAM_[LC]") then get_param_handle("ORD_CAM"):set(0) end -- molettes de la caméra : refusées si un autre poste la tient
		SetCommand(i, 1) update()
		local k = COMMANDES[i]
		if P["CDE_"..k.nom].v ~= 1 and k.typ ~= "MOLETTE_P" then faute(k.nom, "valeur non recue") end
		if k.voy then get_param_handle("VOY_"..k.nom):set(1) update() end
		if k.lampe and k.typ == "POUSSOIR" and P["LAMPE_"..k.nom].v ~= 1 then faute(k.nom, "voyant eteint") end
		if k.ferme then get_param_handle("CDE_"..k.ferme):set(1) SetCommand(i, 0) if P["CDE_"..k.ferme].v ~= 0 then faute(k.nom, "ne ramene pas l'interrupteur") end n.caches = (n.caches or 0) + 1 end
		SetCommand(i, 0)
	end
	-- Feux : tout allumer, laisser tourner 3 s, chaque argument doit s'allumer puis s'éteindre.
	if c[2]:find("feux_ext") then
		for i in pairs(ecoute) do SetCommand(i, 1) end
		local vu = {}
		for i = 1, 60 do update() for a, v in pairs(dessin) do if v == 1 then vu[a] = true end end end
		do local b = get_param_handle("ALIM_BARRE_SEC") b:set(0) for i = 1, 60 do update() for a, x in pairs(dessin) do if a >= 190 and vu[a] and x ~= 0 then faute("feu", a, "allume sans courant") vu[a] = nil end end end b:set(1) for i = 1, 60 do update() for a, x in pairs(dessin) do if x == 1 then vu[a] = true end end end end
		for i in pairs(ecoute) do if COMMANDES[i].nom == "FEU_FORMATION" then SetCommand(i, 0.35) end end update() if math.abs((dessin[200] or 0) - 0.35) > 0.01 then faute("feu", 200, "ne suit pas la molette : "..tostring(dessin[200])) end
		-- Rotatifs de mode : nombre d'éclats comptés en 60 s et éclat le plus fort
		for _, q in ipairs({{"FEU_NAV", 190, {{0, 1}, {0, 0.3}, {50, 1}, {50, 0.3}}}, {"FEU_BALISE", 193, {{52, 1}, {86, 1}, {100, 1}, {25, 1}}}, {"FEU_ECLAT", 204, {{92, 1}, {46, 1}, {120, 1}, {141, 1}}}}) do
			for m, attendu in ipairs(q[3]) do
				for i in pairs(ecoute) do local c = COMMANDES[i].nom if c == q[1] then SetCommand(i, 1) elseif c == q[1].."_MODE" then SetCommand(i, (m - 1) / 10) end end update()
				local n_eclats, avant, fort, bas = 0, dessin[q[2]], 0, 1
				for i = 1, 60 / dt_feux do update() local x = dessin[q[2]] if x > 0 and avant == 0 then n_eclats = n_eclats + 1 end avant = x fort = math.max(fort, x) bas = math.min(bas, x) end
				if math.abs(n_eclats - attendu[1]) > 3 or math.abs(fort - attendu[2]) > 0.01 or (attendu[1] == 0) ~= (bas > 0) then faute("mode", q[1], ("ABCD"):sub(m, m), n_eclats.." éclats, niveau "..fort) end
				n.modes_feux = (n.modes_feux or 0) + 1
			end
		end
		-- Surprise du feu TAXI : 20 allumages de suite, 10 s de pause au plus, puis un seul pour revenir
		do
			local taxi for i in pairs(ecoute) do if COMMANDES[i].nom == "PHARE_ROULAGE" then taxi = i end end
			local function attendre(s) for _ = 1, s / dt_feux do update() end end
			local function allumer(k, pause) for _ = 1, k do SetCommand(taxi, 1) SetCommand(taxi, 0) attendre(pause or 0.5) end end
			local function noel(titre, x) n.noel = (n.noel or 0) + 1 if P.NOEL.v ~= x then faute("surprise", titre, P.NOEL.v) end end
			attendre(11) allumer(19) noel("19 fois : rien", 0) attendre(11) allumer(1) noel("pause trop longue : repart de zero", 0) allumer(18) noel("19 : toujours rien", 0) allumer(1) noel("20 fois", 1)
			allumer(5) noel("dans les 10 s : reste", 1) attendre(9) allumer(1) noel("rallume : ecrans normaux", 0) allumer(1) noel("ne revient pas tout seul", 0) attendre(11)
		end
		for i in pairs(ecoute) do SetCommand(i, 0) end update()
		for _, a in ipairs({190, 191, 192, 193, 204, 208, 209, 200, 1708, 1709, 1712, 1713}) do
			if not vu[a] then faute("feu", a, "jamais allume") end
			if dessin[a] ~= 0 then faute("feu", a, "reste allume") end
			n.feux = (n.feux or 0) + 1
		end
	end
	if c[2]:find("eclairage") then
		get_param_handle("ALIM_BARRE_SEC"):set(1)
		for i in pairs(ecoute) do SetCommand(i, 1) end for i = 1, 60 do update() end
		for i in pairs(ecoute) do local k = COMMANDES[i] if k.typ == "AXE" and not k.nom:find("^VTH_") then n.molettes_lumiere = (n.molettes_lumiere or 0) + 1 if P["LUM_"..k.nom].v ~= 1 then faute(k.nom, "lampe non allumee") end end end
		-- VTH : chaque panneau ne règle que la sienne
		local N = {} for i in pairs(ecoute) do N[COMMANDES[i].nom] = i end
		local function voir(titre, lu, attendu) n.essais_vth = (n.essais_vth or 0) + 1 if math.abs(P[lu].v - attendu) > 0.001 then faute("VTH :", titre, lu, tostring(P[lu].v), "au lieu de", attendu) end end
		for _, q in ipairs({{"", "_D"}, {"_D", ""}}) do local moi, autre = q[1], q[2]
			for _, c in ipairs(q) do get_param_handle("ALIM_VERRE_VISEUR"..c):set(1) SetCommand(N["VTH"..c.."_LUM"], 1) SetCommand(N["VTH"..c.."_ST_LUM"], 0.6) SetCommand(N["VTH"..c.."_ST_ON"], 0) end
			SetCommand(N["VTH"..moi.."_LUM"], 0.4) SetCommand(N["VTH"..moi.."_ST_LUM"], 0.3) SetCommand(N["VTH"..moi.."_ST_CTR"], 0.75) SetCommand(N["VTH"..moi.."_ST_ON"], 1) update()
			voir("symboles", "ECLAT_VTH"..moi, 0.4) voir("autre cote", "ECLAT_VTH"..autre, 1) voir("image", "VTH_ST_NIVEAU"..moi, 6) voir("opacite", "VTH_ST_OPAQUE"..moi, 0.75 ^ 2) voir("autre cote", "VTH_ST_NIVEAU"..autre, 12) voir("camera", "S_CAMERA"..moi, 1) voir("autre cote", "S_CAMERA"..autre, 0)
			get_param_handle("ALIM_VERRE_VISEUR"..moi):set(0) update() voir("verre eteint : pas d'image", "S_CAMERA"..moi, 0) SetCommand(N["VTH"..moi.."_ST_ON"], 0) update()
		end
	end
	-- Radios : bandes, échange, canaux, courant, émission unique, écoute, alternat, appels, transpondeur.
	if c[2]:find("radio%.lua") then
		dofile(c[2]) get_param_handle("ALIM_BARRE_SEC"):set(1) get_param_handle("ALIM_BARRE_2"):set(1) get_param_handle("INVITE"):set(0) post_initialize()
		local N = {} for i, k in pairs(COMMANDES) do if k.systeme == "RADIO" then N[k.nom] = i end end
		local function v(k) return P[k] and P[k].v end
		local function passer(s) for i = 1, s * 20 do update() end end
		local function appui(nom, s) SetCommand(N[nom], 1) passer(s or 0.1) SetCommand(N[nom], 0) passer(0.1) end
		local function voir(titre, lu, attendu) n.essais_radio = (n.essais_radio or 0) + 1 if type(lu) == "number" and math.abs(lu - attendu) > 0.0001 or type(lu) ~= "number" and lu ~= attendu then faute("radio :", titre, tostring(lu), "au lieu de", tostring(attendu)) end end
		get_param_handle("CDE_CASQUE_G"):set(0) passer(1) voir("casque pose : COM 1 muette", JEU.COM1.volume, 0) get_param_handle("CDE_CASQUE_G"):set(1)
		passer(1)
		voir("canal 1 de la mission", v("RADIO1_ACTIVE"), 127.5) voir("COM 1 du jeu", JEU.COM1.hz, 127.5e6) voir("COM 2 du jeu", JEU.COM2.hz, 260e6)
		voir("COM 1 allumee", JEU.COM1.allumee, true) voir("COM 2 allumee", JEU.COM2.allumee, true) voir("volume", JEU.COM1.volume, 0.7)
		local att = v("RADIO1_ATTENTE") SetCommand(N.RADIO_G_FREQ, 0.05) voir("un cran", v("RADIO1_ATTENTE"), att + 0.025)
		for i = 1, 700 do passer(0.2) SetCommand(N.RADIO_G_FREQ, 0.05) end voir("la molette passe de VHF en UHF", v("RADIO1_ATTENTE"), 225 + (701 - (136.975 - 121.5) / 0.025 - 1) * 0.025)
		appui("RADIO_G_FREQ_APPUI") voir("echange", v("RADIO1_ATTENTE"), 127.5) voir("frequence envoyee", JEU.COM1.hz, v("RADIO1_ACTIVE") * 1e6)
		appui("RADIO_G_FREQ_APPUI", 0.8) voir("canaux", v("RADIO1_CANAL"), 1) SetCommand(N.RADIO_G_FREQ, 0.05) voir("canal 2", v("RADIO1_ATTENTE"), 119) voir("canal hors bande ignore", v("RADIO1_CANAL"), 2)
		JEU.COM1.hz = 131e6 passer(1) voir("reglee par le menu du jeu", v("RADIO1_ACTIVE"), 131) voir("le menu radio garde la main", JEU.COM1.hz, 131e6)
		appui("RADIO_SECOURS", 0.1) voir("secours relache", v("RADIO1_ACTIVE"), 131) SetCommand(N.RADIO_SECOURS, 1) passer(0.2) voir("secours VHF", JEU.COM1.hz, 121.5e6) voir("secours UHF", JEU.COM2.hz, 243e6) SetCommand(N.RADIO_SECOURS, 0) passer(0.2)
		appui("AUDIO_G_18") voir("emission COM 2", v("EMIS_G_COM"), 2) voir("interphone", JEU.INTERCOM.choix, devices.COM2)
		appui("AUDIO_G_01") voir("ecoute COM 1 coupee", JEU.COM1.volume, 0) appui("AUDIO_G_15") voir("on s'entend emettre", JEU.COM1.volume, 0.7) voir("une seule emission", v("EMIS_G"), 1) appui("AUDIO_G_01")
		local alt = get_param_handle("CDE_VOLANT_G_ALTERNAT") JEU.ordres = {}
		alt:set(1) passer(1) voir("parole", v("RADIO1_PAROLE"), 1) alt:set(0) passer(0.2) voir("alternat tenu", table.concat(JEU.ordres, " "), "1731=1 1731=0") JEU.ordres = {}
		alt:set(1) passer(0.1) alt:set(0) passer(0.2) voir("alternat bref", table.concat(JEU.ordres, " "), "1731=1 1731=0 179=1") JEU.ordres = {}
		appui("AUDIO_G_21") alt:set(1) passer(0.5) alt:set(0) passer(0.2) voir("cabine : rien sur les radios", #JEU.ordres, 0) appui("AUDIO_G_15")
		get_param_handle("ALIM_BARRE_2"):set(0) passer(0.5) voir("COM 2 sans courant", JEU.COM2.allumee, false) voir("COM 1 garde le sien", JEU.COM1.allumee, true)
		get_param_handle("ALIM_BARRE_SEC"):set(0) passer(0.5) voir("COM 1 sans courant", JEU.COM1.allumee, false) JEU.ordres = {} alt:set(1) passer(0.2) alt:set(0) passer(0.2) voir("radio morte : pas d'emission", #JEU.ordres, 0)
		get_param_handle("ALIM_BARRE_SEC"):set(1) get_param_handle("ALIM_BARRE_2"):set(1) passer(0.5) voir("courant revenu", JEU.COM2.allumee, true)
		appui("RADIO_D_NAV") voir("page NAV", v("RADIO_D_PAGE"), 3) appui("RADIO_D_FREQ_APPUI") voir("NAV a la main", v("NAV1_MANUEL"), 1) voir("NAV reglee", v("NAV1_ACTIVE"), 109.3) appui("RADIO_D_FREQ_APPUI", 0.8) voir("NAV automatique", v("NAV1_MANUEL"), 0)
		appui("RADIO_D_ATC") voir("code", v("ATC_CODE"), 2000) appui("RADIO_D_FREQ_APPUI") voir("code echange", v("ATC_CODE"), 7000) passer(0.5) for i = 1, 8 do SetCommand(N.RADIO_D_FREQ, 0.05) passer(0.2) end voir("chiffres de 0 a 7", v("ATC1_ATTENTE"), 2010)
		SetCommand(N.TCAS, 0.4) appui("RADIO_D_FREQ_APPUI", 0.8) voir("ident", v("ATC_IDENT"), 1) voir("mode", v("ATC_MODE"), 4) passer(19) voir("ident fini", v("ATC_IDENT"), 0)
		local s = sons_joues appui("APPEL_CABINE") voir("carillon", sons_joues, s + 1) local vu = 0 for i = 1, 20 do update() vu = vu + v("LAMPE_APPEL_CABINE") end if vu == 0 then faute("radio : voyant d'appel") end
		get_param_handle("APPEL_OP3"):set(0) passer(0.1) get_param_handle("APPEL_OP3"):set(1) passer(0.2) voir("appel d'un operateur", sons_joues, s + 2) voir("pas un appel de l'avant", v("APPEL_POSTE"), 0) get_param_handle("APPEL_OP3"):set(0)
		appui("LAT_G_MICRO_MASQUE") SetCommand(N.LAT_G_MICRO_MASQUE, 1) passer(0.1) voir("masque", v("MASQUE_G"), 1) SetCommand(N.LAT_G_MICRO_MASQUE, 0)
		-- place invitée : la radio du joueur suit les valeurs reçues
		get_param_handle("INVITE"):set(1) get_param_handle("RADIO1_ACTIVE"):set(133.5) passer(0.5) voir("invite", JEU.COM1.hz, 133.5e6) get_param_handle("INVITE"):set(0)
		for i, k in pairs(COMMANDES) do if k.systeme == "RADIO" then get_param_handle("CDE_"..k.nom):set(0) end end
	end
	-- Écrans du poste avant : réversions, menu des pages, pages latérales, viseur ; imprimante.
	if c[2]:find("Systems/ecrans") then
		local N = {} for i in pairs(ecoute) do N[COMMANDES[i].nom] = i end
		local function v(k) return P[k].v end
		local function voir(titre, lu, attendu) n.essais_ecrans = (n.essais_ecrans or 0) + 1 if lu ~= attendu then faute("ecrans :", titre, tostring(lu), "au lieu de", tostring(attendu)) end end
		local function clic(k) SetCommand(N[k], 1) SetCommand(N[k], 0) update() end
		for i = 1, 60 do update() end
		for _, k in ipairs({"ALIM_BARRE_1", "ALIM_BARRE_2", "S_ATT_OK_G", "S_ATT_OK_D"}) do get_param_handle(k):set(1) end
		local function secondes(s) for i = 1, s * 40 do update() end end
		secondes(2) voir("mise en route : ecran pas encore pret", v("ALIM_VERRE_VISEUR"), 0) voir("mise en route : mire", v("BOOT_VERRE_VISEUR") > 0 and v("BOOT_VERRE_VISEUR") < 0.3, true)
		secondes(10) voir("mise en route finie", v("ALIM_VERRE_VISEUR"), 1) voir("mise en route : mire enlevee", v("BOOT_VERRE_VISEUR"), -1)
		get_param_handle("ALIM_BARRE_SEC"):set(0) secondes(0.5) voir("coupure : ecran noir", v("ALIM_ECRAN_4"), 0) get_param_handle("ALIM_BARRE_SEC"):set(1) update() voir("coupure courte : revient aussitot", v("ALIM_ECRAN_4"), 1)
		get_param_handle("ALIM_BARRE_SEC"):set(0) secondes(2) get_param_handle("ALIM_BARRE_SEC"):set(1) secondes(1) voir("coupure longue : autotest", v("BOOT_ECRAN_4") > 0, true) secondes(12)
		get_param_handle("PAGE_BAS"):set(0) get_param_handle("MENU_BAS"):set(0) get_param_handle("PAGE_LAT_G"):set(0)
		SetCommand(N.REV_EICAS, 0.1) SetCommand(N.REV_MFD, 0.1) update() voir("normal", v("VUE_ECRAN_1") + v("VUE_ECRAN_3") + v("VUE_ECRAN_4"), 0) voir("viseur", v("ALIM_VERRE_VISEUR"), 1)
		SetCommand(N.REV_EICAS, 0) SetCommand(N.REV_MFD, 0.2) SetCommand(N.REV_ECRAN_D, 1) update() voir("EICAS a gauche", v("VUE_ECRAN_1"), 1) voir("carte a droite", v("VUE_ECRAN_3"), 2) voir("PFD en bas", v("VUE_ECRAN_4"), 1)
		SetCommand(N.REV_EICAS, 0.1) SetCommand(N.REV_MFD, 0.1) SetCommand(N.REV_ECRAN_D, 0) SetCommand(N.VISEUR_BRAS, 1) update() voir("bras releve", v("ALIM_VERRE_VISEUR"), 0) voir("viseur du copilote toujours la", v("ALIM_VERRE_VISEUR_D"), 1) SetCommand(N.VISEUR_BRAS, 0) SetCommand(N.VISEUR_BRAS_D, 1) update() voir("bras du copilote releve", v("ALIM_VERRE_VISEUR_D"), 0) voir("viseur gauche", v("ALIM_VERRE_VISEUR"), 1) SetCommand(N.VISEUR_BRAS_D, 0)
		clic("CURSEUR_G_MENU") voir("menu", v("MENU_BAS"), 1) voir("sur la carte", v("MENU_CHOIX"), 16) clic("CURSEUR_D_ECRAN") clic("SYSTEME_28") clic("SYSTEME_27") voir("choix", v("MENU_CHOIX"), 17) voir("pas encore change", v("PAGE_BAS"), 0)
		clic("CURSEUR_G_VALIDE") voir("page choisie", v("PAGE_BAS"), 17) voir("menu ferme", v("MENU_BAS"), 0) clic("CURSEUR_G_ECRAN") voir("page suivante", v("PAGE_BAS"), 18) clic("CURSEUR_G_RETOUR") voir("retour carte", v("PAGE_BAS"), 0)
		clic("LAT_G_3") voir("page laterale", v("PAGE_LAT_G"), 3) clic("LAT_G_3") voir("resume", v("PAGE_LAT_G"), 0)
		-- clics dans les ecrans : fenetres, choix, eclat, menu, portee (point en pixels de l'ecran e)
		local function touche(e, x, y) if e < 4 then x, y = (x - 680) * 0.972 + 680, (y - 510) * 0.972 + 510 end get_param_handle("FACE_CLIC"):set((e - 1) * 340 + math.floor(y / 60) * 20 + math.floor(x / 68) + 1) update() end
		do get_param_handle("NAV_PORTEE"):set(40) get_param_handle("FACE_MOLETTE"):set(1) update() voir("molette dans l'ecran du bas", v("NAV_PORTEE") ~= 40, true) voir("molette : lue une fois", v("FACE_MOLETTE"), 0) get_param_handle("NAV_PORTEE"):set(40) end
		touche(1, 700, 300) voir("fenetres : horizon, rien", v("FEN_1"), 0) touche(1, 100, 995) voir("fenetres : vol coupe", v("FEN_1"), 1) voir("fenetres : l'autre pilote garde le sien", v("FEN_3"), 0) voir("fenetres : situation aerienne", v("FEN_1_1"), 9)
		touche(1, 640, 690) voir("fenetres : fleche suivante", v("FEN_1_1"), 10) touche(1, 640, 690) voir("fenetres : en boucle", v("FEN_1_1"), 1) touche(1, 30, 690) voir("fenetres : fleche precedente", v("FEN_1_1"), 10)
		touche(1, 1000, 690) voir("fenetres : liste", v("FEN_1_2"), 0) touche(1, 860, 790) voir("fenetres : choix carburant", v("FEN_1_2"), 2) touche(1, 1000, 690) touche(1, 1200, 1000) voir("fenetres : choix autoprotection", v("FEN_1_2"), 10)
		touche(1, 340, 690) touche(1, 60, 690) voir("eclat : moins", v("ECL_1"), 0.9) voir("eclat : les autres restent", v("ECL_2") + v("ECL_3") + v("ECL_4"), 3) for i = 1, 12 do touche(1, 60, 690) end voir("eclat : jamais noir", v("ECL_1"), 0.2) for i = 1, 12 do touche(1, 200, 690) end voir("eclat : plein", v("ECL_1"), 1)
		touche(1, 600, 690) voir("fenetres : retour", v("FEN_1_1"), 10) touche(1, 340, 690) touche(1, 370, 690) voir("fenetres : ecran entier", v("FEN_1"), 0) voir("fenetres : le choix est garde", v("FEN_1_1"), 10)
		touche(3, 1130, 995) voir("eclat : copilote", v("ECL_3"), 0.9) touche(3, 1290, 995) voir("eclat : copilote remis", v("ECL_3"), 1) touche(2, 235, 810) voir("eclat : moteurs", v("ECL_2"), 0.9) touche(2, 370, 810) voir("eclat : moteurs remis", v("ECL_2"), 1)
		touche(2, 1250, 600) voir("fenetres : moteurs coupes", v("FEN_2"), 1) touche(2, 1330, 630) voir("fenetres : moteurs, suivante", v("FEN_2_1"), 7) touche(2, 1000, 300) voir("fenetres : alertes intactes", v("FEN_2_1"), 7) touche(2, 1000, 630) touche(2, 1100, 630) voir("fenetres : moteurs entiers", v("FEN_2"), 0)
		touche(4, 470, 40) voir("fenetres : carte et deux", v("FEN_4"), 1) touche(4, 1330, 150) voir("fenetres : etroite", v("FEN_4_5"), 10) touche(4, 1170, 570) voir("fenetres : etroite, liste", v("FEN_4_6"), 0) touche(4, 1300, 650) voir("fenetres : etroite, choix", v("FEN_4_6"), 6)
		touche(4, 470, 40) voir("fenetres : quatre", v("FEN_4"), 2) touche(4, 1330, 500) voir("fenetres : la quatrieme", v("FEN_4_4"), 3) touche(4, 300, 990) voir("fenetres : moitie-moitie en bas", v("FEN_4"), 3) voir("fenetres : carte a gauche", v("FEN_4_7"), 11) touche(4, 650, 30) voir("fenetres : retour au debut", v("FEN_4_7"), 1) touche(4, 30, 30) touche(4, 1330, 30) voir("fenetres : l'autre moitie n'a pas la carte", v("FEN_4_8"), 9) touche(4, 1330, 30) touche(4, 1330, 30) voir("fenetres : l'autre moitie, en boucle", v("FEN_4_8"), 1) voir("fenetres : carte revenue", v("FEN_4_7"), 11)
		touche(4, 300, 990) voir("fenetres : carte entiere", v("FEN_4"), 0)
		-- chaque bouton dessine, clique sur toute sa surface (25 points), dans chaque decoupage : il fait bien ce qui est ecrit dessus
		do
			local F = dofile(LockOn_Options.script_path.."Ecrans/reglages_fenetres.lua")
			local function remettre(e, d, vue)
				get_param_handle("MENU_BAS"):set(0) get_param_handle("PAGE_BAS"):set(0) get_param_handle("NAV_FOND"):set(1) get_param_handle("NAV_PORTEE"):set(40) get_param_handle("FEN_"..e):set(d) get_param_handle("ECL_"..e):set(0.5)
				for _, q in ipairs(F.ECRANS[e][d] or {}) do get_param_handle("FEN_"..e.."_"..q[1]):set(vue) end
			end
			local function juste(e, d, g, w, vue)
				local fen = v("FEN_"..e)
				if g == "FULL" then return fen == 0 elseif g == "SPLIT" then return fen == (d + 1) % (#F.ECRANS[e] + 1) elseif g == "1/2" then return fen == 2
				elseif g == "BRT-" then return v("ECL_"..e) == 0.4 elseif g == "BRT+" then return v("ECL_"..e) == 0.6 elseif g == "MENU" then return v("MENU_BAS") == 1 elseif g == "FOND" then return v("NAV_FOND") == 2 elseif g == "ZOOM +" or g == "RANGE" and w == "+" then return v("NAV_PORTEE") == 20 elseif g == "ZOOM -" or g == "RANGE" then return v("NAV_PORTEE") == 80
				elseif g == "BACK" then return fen == d and v("FEN_"..e.."_"..w) > 0 elseif g == "<" then return v("FEN_"..e.."_"..w) == vue - 1 elseif g == ">" then return v("FEN_"..e.."_"..w) == vue + 1 end
			end
			local function essai(e, d, vue, g, x, y, l, h, w)
				local bons = 0
				for i = 1, 5 do for j = 1, 5 do remettre(e, d, vue) touche(e, x + l * (i - 0.5) / 5, y + h * (j - 0.5) / 5) if juste(e, d, g, w, vue) then bons = bons + 1 end end end
				remettre(e, d, vue) touche(e, x + l / 2, y + h / 2)
				local centre = juste(e, d, g, w, vue)
				if arg and arg[1] == "boutons" then print(string.format("ecran %d decoupage %d vue %d %-5s fen %s : centre %s, %d/25", e, d, vue, g, tostring(w or "-"), centre and "ok" or "NON", bons)) end
				voir(string.format("bouton %s, ecran %d, decoupage %d, fenetre %s : centre", g, e, d, tostring(w or "-")), centre, true)
				voir(string.format("bouton %s, ecran %d, decoupage %d, fenetre %s : surface %d/25", g, e, d, tostring(w or "-"), bons), bons >= 20, true)
			end
			for e, ec in ipairs(F.ECRANS) do for d = 0, #ec do
				for _, b in ipairs(F.BOUTONS) do if b.e == e and (b.d == nil or b.d == d) and b.p ~= 1 and b.geste ~= "3D" then essai(e, d, 2, b.geste, b.x, b.y, b.l, b.h) end end
				for _, q in ipairs(ec[d] or {}) do
					local w, x, y, l, h, ht = unpack(q)
					if q.carte then -- boutons posés sur la carte d'une fenêtre haute (Ecrans/navigation.lua) : portée, fond, zoom
						local m = 1360 / 0.307
						for _, b in ipairs({{"RANGE", 0.0420, 0.0020, 0.0400, 0.0230}, {"FOND", 0.0420, 0.0275, 0.0400, 0.0125}, {"ZOOM -", 0.0585, 0.0425, 0.0270, 0.0130}, {"ZOOM +", 0.0290, 0.0425, 0.0270, 0.0130}}) do essai(e, d, F.CARTE, b[1], x + l - b[2] * m, y + ht + b[3] * m, b[4] * m, b[5] * m, w) end
					end
					for i = 1, q.titre or 0 do local b = F.TITRE[i] essai(e, d, 2, b[1], x + b[2], y + 8, b[3] - b[2], ht - 12, w) end
					essai(e, d, 2, "<", x + 20, y + 8, 40, ht - 12, w) essai(e, d, 2, ">", x + l - 60, y + 8, 40, ht - 12, w)
					for _, b in ipairs(F.choix(l)) do essai(e, d, 0, b[1], x + b[2] + 6, y + 8, b[3] - b[2] - 12, ht - 10, w) end
				end
			end
				remettre(e, 0, 1) get_param_handle("ECL_"..e):set(1) for n, x in ipairs(ec.defaut) do get_param_handle("FEN_"..e.."_"..n):set(x) end
			end
			get_param_handle("NAV_FOND"):set(3)
		end
		-- retour a l'ecran entier : un bouton FULL visible dans chaque decoupage de chaque ecran, fenetres ouvertes sur une vue ou sur leur liste
		do
			local F = dofile(LockOn_Options.script_path.."Ecrans/reglages_fenetres.lua")
			for e, w in ipairs(F.ECRANS) do for d = 1, #w do for vue = 0, 2 do -- 0 : listes ouvertes, 1 et 2 : vues
				local function poser() get_param_handle("FEN_"..e):set(d) for _, q in ipairs(w[d]) do get_param_handle("FEN_"..e.."_"..q[1]):set(vue == 2 and q.carte and F.CARTE or vue) end end
				local retours, suivants = 0, 0
				for y = 30, 1000, 60 do for x = 34, 1350, 68 do
					poser() touche(e, x, y) local r = v("FEN_"..e)
					if r == 0 then retours = retours + 1 elseif r ~= d then suivants = suivants + 1 end
				end end
				voir("retour : ecran "..e..", decoupage "..d..", etat "..vue.." ("..retours.." zones)", retours >= 1, true)
				poser()
			end end
				get_param_handle("FEN_"..e):set(0) for n, x in ipairs(w.defaut) do get_param_handle("FEN_"..e.."_"..n):set(x) end get_param_handle("ECL_"..e):set(1)
			end
			get_param_handle("NAV_PORTEE"):set(40) get_param_handle("NAV_FOND"):set(3) get_param_handle("MENU_BAS"):set(0) get_param_handle("PAGE_BAS"):set(0) get_param_handle("PFD_FOND_1"):set(0) get_param_handle("PFD_FOND_3"):set(0)
			touche(1, 100, 995) touche(1, 140, 690) voir("retour : FULL de la fenetre gauche", v("FEN_1"), 0) touche(1, 100, 995) touche(1, 820, 690) voir("retour : FULL de la fenetre droite", v("FEN_1"), 0) touche(1, 100, 995) touche(1, 540, 690) voir("SPLIT du titre : suivant", v("FEN_1"), 2) touche(1, 820, 30) voir("retour : FULL de la moitie", v("FEN_1"), 0)
			touche(2, 1250, 600) touche(2, 820, 610) voir("retour : moteurs", v("FEN_2"), 0) touche(4, 470, 40) touche(4, 510, 40) voir("retour : ecran du bas, deux fenetres", v("FEN_4"), 0) touche(4, 470, 40) touche(4, 440, 40) touche(4, 470, 990) voir("retour : ecran du bas, quatre", v("FEN_4"), 0)
			get_param_handle("FEN_1_3"):set(F.CARTE)
		end
		-- fond de carte et relief
		get_param_handle("NAV_FOND"):set(3) get_param_handle("NAV_PORTEE"):set(40)
		do local f = v("NAV_FOND") touche(4, 100, 920) voir("relief : fond suivant", v("NAV_FOND"), (f + 1) % 5) for _ = 1, 4 do touche(4, 100, 920) end voir("relief : en boucle", v("NAV_FOND"), f) end
		touche(1, 170, 995) touche(1, 1270, 210) voir("relief : bouton de la fenetre haute", v("NAV_FOND"), 4) get_param_handle("NAV_FOND"):set(3) touche(1, 1330, 30) voir("fenetre haute : apres la carte, la boucle repart", v("FEN_1_3"), 1) touche(1, 720, 30) voir("relief : retour a la carte", v("FEN_1_3"), 11)
		if RELIEF_CARTE.vue_3d then
		touche(1, 170, 995) voir("ADI : 3D en moitie d'ecran", v("PFD_FOND_1"), 1) touche(1, 30, 995) voir("ADI : retour en entier", v("FEN_1"), 0) secondes(12) voir("ADI : image du relief", v("RCV_M"), 2) voir("ADI : autre pilote, son choix", v("PFD_FOND_3"), 0) touche(1, 290, 995) voir("ADI : fond uni", v("PFD_FOND_1"), 0) secondes(0.2) voir("ADI : calcul arrete", v("RCV_M"), 0) touche(3, 290, 995) voir("ADI : copilote", v("PFD_FOND_3"), 1) touche(3, 290, 995)
		get_param_handle("PAGE_BAS"):set(20) secondes(12) voir("page TERRAIN : image du relief", v("RCV_M"), 2) get_param_handle("PAGE_BAS"):set(0) secondes(0.2)
		else touche(1, 170, 995) voir("3D coupee : pas de bouton", v("PFD_FOND_1"), 0) touche(1, 30, 995) voir("3D coupee : retour en entier", v("FEN_1"), 0) touche(1, 290, 995) voir("3D coupee : pas de bouton en entier", v("PFD_FOND_1"), 0) get_param_handle("PAGE_BAS"):set(20) secondes(12) voir("3D coupee : aucune image, page TERRAIN", v("RCV_M"), 0) get_param_handle("PAGE_BAS"):set(0) secondes(12) voir("3D coupee : la carte 2D reste", v("RCP_M"), 1) end
		touche(1, 170, 995) voir("fenetres : moitie-moitie", v("FEN_1"), 2) voir("fenetres : la carte d'abord", v("FEN_1_3"), 11) do local n = v("NAV_PORTEE") touche(1, 1270, 90) voir("fenetres : portee de la carte", v("NAV_PORTEE") ~= n, true) end
		touche(1, 1000, 500) voir("fenetres : clic dans la carte, rien", v("FEN_1_3"), 11) touche(1, 1000, 30) voir("fenetres : liste haute", v("FEN_1_3"), 0) touche(1, 1200, 800) voir("fenetres : choix de la carte", v("FEN_1_3"), 11)
		touche(1, 30, 995) voir("fenetres : ecran de vol entier", v("FEN_1"), 0) touche(3, 170, 995) voir("fenetres : moitie-moitie a droite", v("FEN_3"), 2) touche(3, 720, 995) voir("fenetres : a droite, ecran entier", v("FEN_3"), 0)
		touche(4, 340, 40) voir("menu : ouvert d'un clic", v("MENU_BAS"), 1) touche(4, 300, 570) voir("menu : page 6", v("PAGE_BAS"), 6) voir("menu : referme", v("MENU_BAS"), 0) touche(4, 470, 300) voir("page : rien", v("PAGE_BAS"), 6) touche(4, 950, 20) voir("page : retour carte", v("PAGE_BAS"), 0)
		touche(4, 340, 40) touche(4, 1000, 750) voir("menu : page 27", v("PAGE_BAS"), 27) touche(4, 1090, 20) touche(4, 1330, 900) voir("menu : clic a cote", v("MENU_BAS"), 0) voir("menu : page gardee", v("PAGE_BAS"), 27) touche(4, 950, 20)
		local avant = v("NAV_PORTEE") touche(4, 850, 40) voir("portee : clic", v("NAV_PORTEE") ~= avant, true) for i = 1, 9 do get_param_handle("FACE_MOLETTE"):set(1) update() end avant = v("NAV_PORTEE") get_param_handle("FACE_MOLETTE"):set(-1) update() voir("portee : molette", v("NAV_PORTEE") < avant, true)
		for i, q in ipairs({{2, 1, 0, 18520, "F-16C"}, {3, 1, 92600, 0, "MIG-29S"}, {3, 1, 0, -37040, "SU-27"}, {1, 2, 0, 9000, "SHIP"}}) do for k, c in ipairs({"ID", "CAT", "X", "Y", "NOM"}) do get_param_handle("PST"..i.."_"..c):set(q[k]) end get_param_handle("PST"..i.."_ALT"):set(25000) end
		get_param_handle("PST_CAP"):set(0) get_param_handle("NAV_CAP"):set(0) secondes(1.2) voir("pistes : trois en l'air", v("FEN_PN"), 3) voir("pistes : l'ennemie la plus proche d'abord", v("FEN_PT1"), "SU-27") voir("pistes : relevement", v("FEN_PC1"), 180) voir("pistes : distance", math.floor(v("FEN_PD1") + 0.5), 20) voir("pistes : niveau", v("FEN_PA1"), 250)
		voir("pistes : puis la suivante", v("FEN_PT2"), "MIG-29S") voir("pistes : amie en dernier", v("FEN_PT3").." "..v("FEN_PC3"), "F-16C 360") voir("pistes : ligne vide", v("FEN_P4"), 0) for i = 1, 4 do get_param_handle("PST"..i.."_ID"):set(0) end secondes(1.2) voir("pistes : plus rien", v("FEN_PN") + v("FEN_P1"), 0)
		get_param_handle("ALIM_BARRE_SEC"):set(0) secondes(0.3) touche(1, 100, 995) voir("sans courant : pas de clic", v("FEN_1"), 0) get_param_handle("ALIM_BARRE_SEC"):set(1) update()
	end
	if c[2]:find("cabine") then
		local texte get_param_handle("NAV_HEURE"):set("10:00") get_param_handle("CAS_N1"):set(3) get_param_handle("CAS_T1"):set("ESSAI") print_message_to_user = function(t) texte = t end
		for i in pairs(ecoute) do if COMMANDES[i].nom == "IMPRIMANTE" then SetCommand(i, 1) SetCommand(i, 0) end end
		if not texte or not texte:find("CAS  ESSAI") then faute("imprimante : compte rendu", tostring(texte)) end print_message_to_user = function() end
	end
	-- Postes operateur : une seule touche par groupe, pages, chrono, essai des voyants.
	if c[2]:find("operateurs") then
		get_param_handle("ESSAI_LAMPES"):set(0)
		local N = {} for i in pairs(ecoute) do N[COMMANDES[i].nom] = i end
		local function v(k) return P[k] and P[k].v end
		for i = 1, 5 do
			local p = "OP"..i.."_"
			for _, s in ipairs({"ALIM", "AUD_LAMPE"}) do SetCommand(N[p..s], 1) end SetCommand(N[p.."HAUT_LUM"], 0.5)
			for k, t in ipairs({"AIR", "MER", "ESM", "OPTRO", "LIAISON"}) do
				SetCommand(N[p.."PAGE_"..t], 1) update()
				local nb = 0 for id, c in pairs(COMMANDES) do if c.groupe == "OP"..i.."_PAGE" and v("CDE_"..c.nom) == 1 then nb = nb + 1 end end
				if nb ~= 1 then faute(p, "pages enfoncees", nb) end
				if v("PAGE_OP"..i) ~= k then faute(p, "page fausse", t) end
				n.pages = (n.pages or 0) + 1
			end
			SetCommand(N[p.."PAGE_LIAISON"], 0) if v("CDE_"..p.."PAGE_LIAISON") ~= 1 then faute(p, "aucune page enfoncee") end
			SetCommand(N[p.."CHRONO_RAZ"], 1) SetCommand(N[p.."CHRONO"], 1) for q = 1, 41 do update() end local x = v("CHRONO_OP"..i) SetCommand(N[p.."CHRONO"], 1) for q = 1, 41 do update() end
			if (x == 0) == (v("CHRONO_OP"..i) == x) then faute(p, "chrono", x, v("CHRONO_OP"..i)) end
			if v("LUM_"..p.."HAUT_LUM") ~= 0.5 then faute(p, "lampe de table") end
			-- batteries coupées, molettes oubliées : plus une lampe
			do
				local b, garde = {}, {} for q, x in ipairs({"SEC", "1", "2"}) do b[q] = get_param_handle("ALIM_BARRE_"..x) garde[q] = b[q]:get() b[q]:set(0) end for q = 1, 3 do update() end
				for nom, x in pairs(P) do if (nom:find("^LUM_"..p) or nom == "RETRO_OP"..i) and x.v ~= 0 then faute(p, "lampe allumée sans courant", nom, x.v) end end
				for q = 1, 3 do b[q]:set(garde[q]) end for q = 1, 3 do update() end if v("LUM_"..p.."HAUT_LUM") ~= 0.5 then faute(p, "lampe de table : pas rallumée") end
			end
			SetCommand(N[p.."AUD_ESSAI"], 1) update() if v("LAMPE_"..p.."AUD_HF") ~= 1 then faute(p, "essai voyants") end
			SetCommand(N[p.."AUD_ESSAI"], 0) update() if v("LAMPE_"..p.."AUD_HF") ~= 0 then faute(p, "voyant reste allume") end
			SetCommand(N[p.."ALIM"], 0) update() if v("PAGE_OP"..i) ~= 0 then faute(p, "ecran reste allume") end
		end
	end
	-- Clavier et manettes : chaque ordre passe sans erreur ; le démarrage automatique va jusqu'au bout avec un modèle de vol simulé.
	if c[2]:find("touches") then
		for nom, i in pairs(device_commands) do if nom:find("^T_") then SetCommand(i, 1) update() SetCommand(i, 0) update() n.ordres = (n.ordres or 0) + 1 end end
		SetCommand(device_commands.T_ARRET_AUTO, 1)
		for i = 1, 20 * 60 do update() end
		local fini = false
		print_message_to_user = function(t) if t:find("terminé") then fini = true end if t:find("pas abouti") then faute(t) end end
		for _, k in ipairs({"S_N2_G", "S_N2_D"}) do get_param_handle(k):set(0) end get_param_handle("S_APU"):set(0)
		SetCommand(device_commands.T_DEMARRAGE_AUTO, 1)
		for i = 1, 20 * 250 do for _, k in ipairs({"S_N2_G", "S_N2_D"}) do get_param_handle(k):set(math.min(62, get_param_handle(k):get() + 0.1)) end get_param_handle("S_APU"):set(math.min(100, get_param_handle("S_APU"):get() + 0.13)) update() end
		if not fini then faute("demarrage auto : pas fini") end
		print_message_to_user = function() end
	end
	total = c[2]:find("touches") and n.ordres or total
	-- Navigation : distance, relèvement, passage automatique et choix du point.
	if c[2]:find("navigation") then
		local function p(k) return P["NAV_"..k] and P["NAV_"..k].v end
		local function voler(s) for i = 1, s * 20 do AVION.x = AVION.x + math.cos(AVION.cap) * AVION.v * 0.05 AVION.z = AVION.z + math.sin(AVION.cap) * AVION.v * 0.05 update() end end
		voler(2)
		if p("ACTIF") ~= 2 or p("NOM") ~= "KOBULETI" then faute("navigation : point", p("ACTIF"), p("NOM")) end
		if p("CAP_TXT") ~= 35 then faute("navigation : cap", p("CAP_TXT")) end
		local w = ROUTE[2] local dn, de = w.x - AVION.x, w.y - AVION.z
		if math.abs(p("DIST") - math.sqrt(dn ^ 2 + de ^ 2) / 1852) > 0.01 then faute("navigation : distance", p("DIST")) end
		if math.abs(tonumber(p("RELEVEMENT")) - (math.deg(math.atan2(de, dn)) + 5)) > 1 then faute("navigation : relevement", p("RELEVEMENT")) end
		if math.abs(p("SOL") - 292) > 1 then faute("navigation : vitesse sol", p("SOL")) end
		-- le point visé est à gauche ou à droite sur la carte comme dans la réalité, et à la bonne distance
		local ex, ey = p("PT_X2") - CARTE.x, p("PT_Y2") - CARTE.y
		local att = math.atan2(de, dn) - AVION.cap
		if math.abs(math.atan2(ex, ey) - att) > 0.01 then faute("navigation : point mal place", math.deg(math.atan2(ex, ey)), math.deg(att)) end
		if math.abs(math.sqrt(ex ^ 2 + ey ^ 2) / CARTE.rayon * p("PORTEE") - p("DIST")) > 0.02 then faute("navigation : echelle") end
		get_param_handle("NAV_ACTIF_VOULU"):set(1) update() if p("ACTIF") ~= 3 or p("NOM") ~= "ZUGDIDI E" then faute("navigation : point suivant", p("ACTIF"), p("NOM")) end
		get_param_handle("NAV_ACTIF_VOULU"):set(-1) update() if p("ACTIF") ~= 2 then faute("navigation : point precedent") end
		AVION.cap = math.atan2(ROUTE[2].y - AVION.z, ROUTE[2].x - AVION.x) voler(135)
		if p("ACTIF") ~= 3 then faute("navigation : pas de passage automatique", p("ACTIF"), p("DIST")) end
		if p("LAT") ~= "N42 10.80" or p("LON") ~= "E042 28.80" then faute("navigation : position", p("LAT"), p("LON")) end
		for k, x in pairs(P) do if type(x.v) ~= DEPART[k] and DEPART[k] == "string" then faute("navigation : texte devenu nombre", k, x.v) end end
		n.navigation = 12
	end
	if total == 0 and not c[2]:find("reseau") and not c[2]:find("bruits") then faute(c[2], "aucune commande") end
	n.recues = (n.recues or 0) + total
end
-- Ecrans : chaque page doit se construire.
for _, ind in ipairs(indicators) do n.ecrans_actifs = (n.ecrans_actifs or 0) + 1 if ind[2]:find("VOILE_VUE") then if ind[4] then faute(ind[2], "aucun connecteur attendu") end elseif #ind[4][1] ~= 3 and not (#ind[4][1] == 0 and (ind[2]:find("TOILE_CAMERA") and ind[4][3] == CAMERA_BOULE.toile + 1 or ind[2]:find("TOILE_AVANT") and ind[4][3] == CAMERA_AVANT.toile + 1)) then faute(ind[2], "il faut 3 connecteurs") end end
for ligne in io.lines(S.."device_init.lua") do local nom = ligne:match('^[%- ]*ecran%("([%w_]+)"%)') or ligne:match('Ecrans/(VOILE_VUE)/init') if nom then
	n.ecrans = (n.ecrans or 0) + 1
	dofile(S.."Ecrans/"..nom.."/init.lua")
	local objets = 0
	ScreenType = {SCREENSPACE_TRUE = 1} FOV = 1 MILLYRADIANS = 2 h_clip_relations = {REWRITE_LEVEL = 1, COMPARE = 2, NULL = 0, INCREASE_IF_LEVEL = 3, DECREASE_IF_LEVEL = 5}
	for _, page in ipairs(page_subsets) do
		local ecran_lu = ECRAN ECRAN, HUD = nil, nil -- comme dans le jeu : rien ne passe d'un fichier à l'autre
		local ok, err = pcall(function()
			local d = dofile
			dofile = function(f) if f:find("elements_defs") then return end return d(f) end
			SetScale = function() end SetCustomScale = function() end
			set_circle = function(e) e.vertices = {} e.cercle = true end GetAspect = function() return 0.75 end
			MakeMaterial = function() return "m" end MakeFont = function() return "f" end
			-- comme dans le jeu : une valeur est copiée quand on la donne ; la compléter ensuite ne change rien
			CreateElement = function(t)
				local donnees = {type = t}
				local function copie(v) if type(v) ~= "table" then return v end local c = {} for k, x in pairs(v) do c[k] = copie(x) end return c end
				return setmetatable({}, {__index = function(_, k) return copie(donnees[k]) end, __newindex = function(_, k, v) donnees[k] = copie(v) end})
			end
			Add = function(e) if not e.name or not (e.material or e.type == "ceSimple") then error("element incomplet") end if e.screenspace then if e.h_clip_relation ~= h_clip_relations.NULL then error("voile découpé") end objets = objets + 1 elseif e.h_clip_relation == 1 then FOND = e.level elseif e.h_clip_relation == 3 then if e.level ~= FOND then error("decoupe : niveau") end FOND = FOND + 1 return elseif e.h_clip_relation == 5 then if e.level ~= FOND then error("decoupe : niveau") end FOND = FOND - 1 return elseif e.level ~= FOND then error("élément masqué : niveau "..tostring(e.level).." au lieu de "..FOND) end objets = objets + 1
				if e.type == "ceMeshPoly" and not e.cercle and #(e.indices or {}) < 3 then error("forme sans triangles : "..e.name) end
				-- un écran de vol noir (28/12/2026) : un fond qui couvre presque toute la dalle doit avoir une condition, sauf le tout premier
				if e.type == "ceMeshPoly" and not e.cercle and not e.parent_element and ECRAN:find("^ECRAN_[1-4]$") and e.isvisible ~= false then
					local v, x1, x2, y1, y2 = e.vertices, 9, -9, 9, -9
					for _, p in ipairs(v) do x1, x2, y1, y2 = math.min(x1, p[1]), math.max(x2, p[1]), math.min(y1, p[2]), math.max(y2, p[2]) end
					if x2 - x1 > 0.2 and y2 - y1 > 0.15 then
						local seul = true
						for _, p in ipairs(e.element_params or {}) do if not p:find("^ALIM_") and not p:find("^VUE_") then seul = false end end
						if seul then FONDS = FONDS or {} FONDS[ECRAN] = (FONDS[ECRAN] or 0) + 1 if os.getenv("FONDS") then print("FOND", ECRAN, e.name) elseif FONDS[ECRAN] > (({ECRAN_1 = 3, ECRAN_2 = 2, ECRAN_3 = 3, ECRAN_4 = 2})[ECRAN]) then error("fond opaque sans condition : "..e.name) end end
					end
				end
				-- un format %s sur un paramètre encore à zéro fait planter DCS dès la première image
				if e.formats and e.formats[1]:find("%%s") and DEPART[e.element_params[1]] ~= "string" then error("texte vide au depart : "..e.element_params[1]) end
				if e.formats and e.formats[1]:find("%%s") then TEXTES = TEXTES or {} TEXTES[e.element_params[1]] = true end
				if e.formats then n.textes = (n.textes or 0) + 1 end end
			d(page) dofile = d
		end)
		ECRAN = ecran_lu if not ok then faute(ECRAN, err) end
	end
	if objets < 3 then faute(ECRAN, "page vide", objets) end
end end
-- Touches : les fichiers Input se chargent avec les vraies listes du jeu.
do
	local icmd, k = {}, 0
	local monde = setmetatable({}, {__index = function(t, c) if type(c) == "string" and c:find("^iCommand") then k = k + 1 icmd[c] = 5000 + k rawset(t, c, icmd[c]) return icmd[c] end return _G[c] end})
	monde._ = function(s) if type(s) ~= "string" then error("texte attendu") end return s end
	monde.defaultDeviceAssignmentFor = function(n) return {{key = n}} end
	monde.join = function(a, b) for _, v in ipairs(b) do a[#a + 1] = v end return a end
	monde.MultiEngineDefaultDeviceAssignmentForThrust = function() return {} end
	monde.defaultFFB = function() return {} end
	monde.dofile = function(f) return dofile(f) end
	monde.external_profile = function(f) local l = assert(loadfile("G:/DCS World/"..f)) setfenv(l, monde) return l() end
	for q = 1, 4 do
		local profil, g = q > 2 and "InputArriere" or "Input", q % 2 == 1 and "keyboard" or "joystick"
		monde.folder = "mod/"..profil.."/"..g.."/"
		local l = assert(loadfile(monde.folder.."default.lua")) setfenv(l, monde)
		local ok, r = pcall(l)
		if not ok then faute("touches", g, r) else
			local pris, torche = {}, 0
			for _, a in ipairs(r.keyCommands) do
				if a.down == 3256 and a.cockpit_device_id == 0 and a.name:find("Lampe torche") and (g ~= "keyboard" or a.combos and a.combos[1].key == "L" and a.combos[1].reformers[1] == "LAlt") then torche = torche + 1 end
				n.touches = (n.touches or 0) + 1
				if type(a.name) ~= "string" then faute("touche sans nom") end
				for _, c in ipairs(a.combos or {}) do
					local avec = {} for _, q in ipairs(c.reformers or {}) do avec[#avec + 1] = q end table.sort(avec)
					local cle = table.concat(avec, "+").."+"..tostring(c.key)
					if g == "keyboard" and pris[cle] and not cle:find("Mouse") then faute("touche en double", cle, a.name, "/", pris[cle]) end pris[cle] = a.name
				end
			end
			if torche ~= 1 then faute("lampe torche", profil, g, torche) end
		end
	end
end
local wol = {} setmetatable(_G, {__index = function(_, k) if type(k) == "string" and k:find("^WOLALIGHT_") then wol[k] = wol[k] or #k * 100 + k:byte(-8) return wol[k] end end})
dofile("mod/lumieres.lua")
for _, g in pairs(GLOBALEYE_LUMIERES.lights) do for _, l in ipairs(g.lights) do n.feux_declares = (n.feux_declares or 0) + 1 if type(l.argument) ~= "number" then faute("feu declare sans argument") end end end
-- Noms des valeurs partagées entre joueurs (Systems/reseau.lua) : celles des scripts et celles du modèle de vol (états écrits par le banc d'essai).
do
	local tous = {}
	for nom in pairs(P) do tous[nom] = true end
	for k = 1, 32 do for _, c in ipairs({"ID", "NOM", "CAT", "NUM", "X", "Y", "ALT", "VIT", "RTE", "AGE", "SRC"}) do tous["PST"..k.."_"..c] = true end end -- pistes : écrites seulement quand il y en a
	for _, c in ipairs({"X", "Y", "Z", "VX", "VZ"}) do tous["TUR_B"..c] = true end -- point visé par la caméra : écrit seulement quand elle en tient un
	for _, p in ipairs({"G", "D", "A1", "A2", "A3", "A4", "A5"}) do for _, m in ipairs({"LACET", "TANGAGE", "COTE", "AVANT", "PARLE"}) do tous["TETE_"..p.."_"..m] = true end end -- tête de chacun (Systems/corps.lua)
	-- calculés sur chaque PC à partir de valeurs partagées : reçus par le réseau, ils avanceraient par à-coups
	for _, nom in ipairs({"S_ESSUIE_G", "S_ESSUIE_D", "VOLANT_ROULIS", "VOLANT_TANGAGE", "PALONNIER"}) do tous[nom] = nil end
	tous.S_ESSUIE_M_G, tous.S_ESSUIE_M_D = true, true
	for _, e in ipairs({"croisiere", "froid", "demarrage", "sol", "approche", "panne"}) do local f = io.open("efm/build/etats/"..e..".txt") if f then for l in f:lines() do local nom = l:match("^([%w_]+)") if nom then tous[nom] = true end end f:close() end end
	local l = {}
	for nom in pairs(tous) do if not nom:find("^NB_") and not nom:find("^RL%d_") and not nom:find("^RC[PRV]_") and not nom:find("^[EH]_R[LSB]%d") and nom ~= "H_RELIEF" and not nom:find("^S_ESSUIE_[GD]$") and not nom:find("^S_ESSUYE_") and not nom:find("^MB_") and nom ~= "S_CAMERA" and not nom:find("^EOP") and not nom:find("^ENT_") and not nom:find("^ESSAI") and not nom:find("^R%u+_CONTACT_%d") and not nom:find("^SCAN_ZONE") and not nom:find("^RADAR_%u+_?%u*_STABILIZATION") and nom ~= "RADAR_MODE" and nom ~= "IFF_INTERROGATOR_STATUS" and nom ~= "INVITE" and nom ~= "DEPART" and nom ~= "POSTE_PRET" and nom ~= "SON_ROUGE_ACQUITTE" then l[#l + 1] = nom end end
	table.sort(l)
	local t = "-- Fichier généré par outils/essai_dcs.lua liste : ne pas modifier à la main.\nLISTE_RESEAU = {\n\t\""..table.concat(l, "\", \"").."\"}\n"
	n.partagees = #l
	if arg and arg[1] == "liste" then local f = io.open(S.."reseau_liste.lua", "wb") f:write(t) f:close()
	else local f = io.open(S.."reseau_liste.lua", "rb") if not f or f:read("*a") ~= t then faute("liste du partage à refaire : outils/essai_dcs.lua liste") end if f then f:close() end end
end
do -- valeurs écrites avec %s, pour outils/textes_ecran.lua
	local l = {} for nom in pairs(TEXTES or {}) do l[#l + 1] = nom end table.sort(l) n.textes_lus = #l
	local t, f = table.concat(l, "\n").."\n", io.open("outils/textes_ecran.txt", "rb")
	local avant = f and f:read("*a") if f then f:close() end
	if avant ~= t then f = io.open("outils/textes_ecran.txt", "wb") f:write(t) f:close() faute("liste des textes refaite : relancer les essais") end
end
for k, v in pairs(n) do print(k, v) end
print(#fautes.." faute(s)")
for i = 1, math.min(#fautes, 25) do print(" - "..fautes[i]) end
