-- Charge les fichiers du cockpit comme le ferait DCS (fonctions du jeu simulées) et vérifie leur cohérence.
-- Lancer depuis le dossier du projet : "G:/DCS World/bin/luae.exe" outils/essai_dcs.lua
local COMMUN = "G:/DCS World/Scripts/Aircrafts/_Common/Cockpit/"
local S = "mod/Cockpit/Scripts/"
local fautes, n = {}, {}
local function faute(...) fautes[#fautes + 1] = table.concat({...}, " ") end
local vrai_dofile = dofile
LockOn_Options = {script_path = S, common_script_path = COMMUN}
package.preload["i_18n"] = function() return {translate = function(s) return s end} end
_ = function(s) return s end
local P = {}
function get_param_handle(nom) P[nom] = P[nom] or {v = 0, set = function(s, v) s.v = type(v) == "string" and tonumber(v) or v end, get = function(s) return s.v end} return P[nom] end
function make_default_activity() end
function GetDevice() return {performClickableAction = function(_, i, v) n.gestes = (n.gestes or 0) + 1 if type(i) ~= "number" or type(v) ~= "number" then faute("geste faux", tostring(i), tostring(v)) end end} end
function print_message_to_user() end
function get_terrain_related_data(k) return k == "beacons" and "G:/DCS World/Mods/terrains/Caucasus/Beacons.lua" or nil end
function dispatch_action(_, c, v) if type(v) ~= "number" or v ~= v or math.abs(v) > (c == 1602 and 7 or 1) then faute("ordre de vol hors limites", c, v) end n.ordres_vol = (n.ordres_vol or 0) + 1 end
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
		if args[e.arg[i]] and args[e.arg[i]] ~= nom then faute(nom, "argument deja pris par", args[e.arg[i]]) end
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
for id, c in pairs(creators) do
	n.systemes = (n.systemes or 0) + 1
	local ecoute, D = {}, {}
	function D:listen_command(i) if COMMANDES[i] then ecoute[i] = true else D.ordres = (D.ordres or 0) + 1 end end
	function D:performClickableAction(i, v) SetCommand(i, v) end
	GetSelf = function() return D end
	sur_commande, sur_temps = nil, nil
	device_commands, COMMANDES = nil, nil -- chaque système démarre à neuf dans le jeu
	dofile(c[2])
	if c[2]:find("navigation") or c[2]:find("ecrans") then DEPART = DEPART or {} for k, p in pairs(P) do DEPART[k] = type(p.v) end end
	get_param_handle("ALIM_BARRE_SEC"):set(1)
	post_initialize() update()
	local total = 0
	for i in pairs(ecoute) do
		total = total + 1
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
		for i in pairs(ecoute) do SetCommand(i, 0) end update()
		for _, a in ipairs({190, 191, 192, 193, 204, 208, 209, 1708, 1709, 1712, 1713}) do
			if not vu[a] then faute("feu", a, "jamais allume") end
			if dessin[a] ~= 0 then faute("feu", a, "reste allume") end
			n.feux = (n.feux or 0) + 1
		end
	end
	if c[2]:find("eclairage") then
		for i in pairs(ecoute) do SetCommand(i, 1) end for i = 1, 60 do update() end
		for i in pairs(ecoute) do local k = COMMANDES[i] if k.typ == "AXE" then n.molettes_lumiere = (n.molettes_lumiere or 0) + 1 if P["LUM_"..k.nom].v ~= 1 then faute(k.nom, "lampe non allumee") end end end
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
	if total == 0 and not c[2]:find("reseau") then faute(c[2], "aucune commande") end
	n.recues = (n.recues or 0) + total
end
-- Ecrans : chaque page doit se construire.
for _, ind in ipairs(indicators) do n.ecrans_actifs = (n.ecrans_actifs or 0) + 1 if #ind[4][1] ~= 3 then faute(ind[2], "il faut 3 connecteurs") end end
for ligne in io.lines(S.."device_init.lua") do local nom = ligne:match('^[%- ]*ecran%("([%w_]+)"%)') if nom then
	n.ecrans = (n.ecrans or 0) + 1
	dofile(S.."Ecrans/"..nom.."/init.lua")
	local objets = 0
	FOV = 1 MILLYRADIANS = 2 h_clip_relations = {REWRITE_LEVEL = 1, COMPARE = 2, NULL = 0, INCREASE_IF_LEVEL = 3, DECREASE_IF_LEVEL = 5}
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
			Add = function(e) if not e.name or not (e.material or e.type == "ceSimple") then error("element incomplet") end if e.h_clip_relation == 1 then FOND = e.level elseif e.h_clip_relation == 3 then if e.level ~= FOND then error("decoupe : niveau") end FOND = FOND + 1 return elseif e.h_clip_relation == 5 then if e.level ~= FOND then error("decoupe : niveau") end FOND = FOND - 1 return elseif e.level ~= FOND then error("élément masqué : niveau "..tostring(e.level).." au lieu de "..FOND) end objets = objets + 1
				if e.type == "ceMeshPoly" and not e.cercle and #(e.indices or {}) < 3 then error("forme sans triangles : "..e.name) end
				-- un format %s sur un paramètre encore à zéro fait planter DCS dès la première image
				if e.formats and e.formats[1]:find("%%s") and DEPART[e.element_params[1]] ~= "string" then error("texte vide au depart : "..e.element_params[1]) end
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
	for _, g in ipairs({"keyboard", "joystick"}) do
		monde.folder = "mod/Input/"..g.."/"
		local l = assert(loadfile("mod/Input/"..g.."/default.lua")) setfenv(l, monde)
		local ok, r = pcall(l)
		if not ok then faute("touches", g, r) else
			local pris = {}
			for _, a in ipairs(r.keyCommands) do
				n.touches = (n.touches or 0) + 1
				if type(a.name) ~= "string" then faute("touche sans nom") end
				for _, c in ipairs(a.combos or {}) do
					local avec = {} for _, q in ipairs(c.reformers or {}) do avec[#avec + 1] = q end table.sort(avec)
					local cle = table.concat(avec, "+").."+"..tostring(c.key)
					if g == "keyboard" and pris[cle] and not cle:find("Mouse") then faute("touche en double", cle, a.name, "/", pris[cle]) end pris[cle] = a.name
				end
			end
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
	for _, e in ipairs({"croisiere", "froid", "sol", "approche", "panne"}) do local f = io.open("efm/build/etats/"..e..".txt") if f then for l in f:lines() do local nom = l:match("^([%w_]+)") if nom then tous[nom] = true end end f:close() end end
	local l = {}
	for nom in pairs(tous) do if not nom:find("^NB_") and not nom:find("^ENT_") and not nom:find("^ESSAI") and nom ~= "INVITE" and nom ~= "DEPART" and nom ~= "POSTE_PRET" and nom ~= "SON_ROUGE_ACQUITTE" then l[#l + 1] = nom end end
	table.sort(l)
	local t = "-- Fichier généré par outils/essai_dcs.lua liste : ne pas modifier à la main.\nLISTE_RESEAU = {\n\t\""..table.concat(l, "\", \"").."\"}\n"
	n.partagees = #l
	if arg and arg[1] == "liste" then local f = io.open(S.."reseau_liste.lua", "wb") f:write(t) f:close()
	else local f = io.open(S.."reseau_liste.lua", "rb") if not f or f:read("*a") ~= t then faute("liste du partage à refaire : outils/essai_dcs.lua liste") end if f then f:close() end end
end
for k, v in pairs(n) do print(k, v) end
print(#fautes.." faute(s)")
for i = 1, math.min(#fautes, 25) do print(" - "..fautes[i]) end
