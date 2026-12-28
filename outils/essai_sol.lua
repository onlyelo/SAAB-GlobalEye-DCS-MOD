-- Essai hors jeu des protections au sol : menu radio (mod/comm.lua) et touches (Systems/touches.lua). "/g/DCS World/bin/luae.exe" outils/essai_sol.lua
local n, fautes = 0, 0
local function voir(titre, bon, ...) n = n + 1 if not bon then fautes = fautes + 1 print("FAUTE "..titre, ...) end end
local S = "mod/Cockpit/Scripts/"
dofile(S.."devices.lua") dofile(S.."command_defs.lua")

-- ---- numéros écrits en dur dans comm.lua
local NOMS, prochain, manque = {"ENLEVER", "METTRE", "SONDES", "MOTEURS", "CALES"}, 0, false
for _, v in pairs(device_commands) do if v < 3900 then prochain = math.max(prochain, v) end end
for _, k in ipairs(NOMS) do if not device_commands["T_SOL_"..k] then manque = true prochain = prochain + 1 device_commands["T_SOL_"..k] = prochain end end
if manque then print("A BRANCHER : T_SOL_ENLEVER, T_SOL_METTRE, T_SOL_SONDES, T_SOL_MOTEURS, T_SOL_CALES manquent dans command_defs.lua (à la fin de ORDRES, outils/generer_cockpit.mjs) ; essai fait comme s'ils y étaient") end

-- ---- menu radio, avec un faux menu du jeu
local recu, en_vol, avion = {}, false, true
local function menu(autres)
	local e = {_ = function(t) return t end} for _, k in ipairs({"table", "math", "pairs", "getfenv", "require", "assert", "print", "tostring", "string"}) do e[k] = _G[k] end -- tout ce que le jeu donne à ce fichier, rien de plus
	e.data = {base = _G}
	e.utils = {verifyChunk = function(f) return f end, loadfileIn = function(chemin, env)
		voir("menu standard du jeu", chemin:find("LockOnAirplane.lua", 1, true))
		return function(p) voir("mêmes réglages qu'avant", p.fighter == false and p.radar == false and p.ECM == false and p.refueling == false)
			env.data = {menus = {["Ground Crew"] = {items = {{name = "Rearm"}, {name = "Power"}, {name = "Repair"}}}}, pUnit = {isExist = function() return avion end, inAir = function() return en_vol end},
				base = {pcall = pcall, GetDevice = function(d) return {performClickableAction = function(_, c, v) recu[#recu + 1] = {d, c, v} end} end}}
			env.data.rootItem = {getSubmenu = function() return {items = {[8] = {submenu = env.data.menus["Ground Crew"]}, [10] = autres and {name = "Other", submenu = {name = "Other", items = autres}} or nil}} end}
			return "ok"
		end end}
	local f = assert(loadfile("mod/comm.lua")) setfenv(f, e) voir("résultat du jeu rendu tel quel", f() == "ok") return e.data
end
local d = menu() local eq = d.menus["Ground Crew"].items
voir("équipe au sol : entrées du jeu gardées, la nôtre ajoutée", #eq == 4 and eq[1].name == "Rearm" and #eq[4].submenu.items == 5)
for i, k in ipairs(NOMS) do recu = {} eq[4].submenu.items[i].command:perform() voir("menu "..k, #recu == 1 and recu[1][1] == devices.TOUCHES and recu[1][2] == device_commands["T_SOL_"..k] and recu[1][3] == 1, recu[1] and recu[1][1], recu[1] and recu[1][2], device_commands["T_SOL_"..k]) end
voir("F10 au sol", d.rootItem:getSubmenu().items[10].submenu == eq[4].submenu)
en_vol = true voir("F10 en vol : rien", d.rootItem:getSubmenu().items[10] == nil) en_vol = false avion = false voir("sans avion : rien", d.rootItem:getSubmenu().items[10] == nil) avion = true
local mission = {{name = "A"}, {name = "B"}} d = menu(mission) local m = d.rootItem:getSubmenu().items[10].submenu.items
voir("F10 de la mission gardé", m[1].name == "A" and m[2].name == "B" and #m[3].submenu.items == 5 and #mission == 2)
local plein = {} for i = 1, 10 do plein[i] = {name = tostring(i)} end d = menu(plein) voir("F10 plein : rien d'écrasé", d.rootItem:getSubmenu().items[10].submenu.items == plein)

-- ---- touches
local P, dits, place = {}, {}, 0
function get_param_handle(k) P[k] = P[k] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return P[k] end
local function met(k, v) get_param_handle(k):set(v) end
local function val(k) return get_param_handle(k):get() end
function print_message_to_user(t) dits[#dits + 1] = t end
function get_player_crew_index() return place end
local ecoutes, muet = {}, {__index = function() return function() end end}
function GetSelf() return setmetatable({listen_command = function(_, id) ecoutes[id] = true end}, muet) end
function GetDevice() return setmetatable({performClickableAction = function(_, id, v) if COMMANDES[id] then met("CDE_"..COMMANDES[id].nom, v) end end}, muet) end
function make_default_activity() end function need_to_be_closed() end function dispatch_action() end function set_aircraft_draw_argument_value() end function get_absolute_model_time() return 0 end
package.preload.lfs = function() return {writedir = function() return "" end, dir = function() return function() end end, attributes = function() end, mkdir = function() end} end
LockOn_Options = {script_path = S, init_conditions = {birth_place = "GROUND_COLD"}} package.loaded.i_18n = {translate = function(t) return t end} sensor_data = setmetatable({}, muet)
get_base_data = function() return sensor_data end
do -- touches.lua recharge command_defs.lua : les numéros provisoires sont remis après
	local r, mes = dofile, {} for _, k in ipairs(NOMS) do mes[k] = device_commands["T_SOL_"..k] end
	r(S.."reglages_capteurs.lua") if PASSERELLE then PASSERELLE.marche = false end
	dofile = function(f) if f:find("reglages_capteurs") then return end local x = r(f) if f:find("command_defs") then for k, v in pairs(mes) do device_commands["T_SOL_"..k] = v end end return x end
end
local bon, faute = pcall(dofile, S.."Systems/touches.lua") voir("touches.lua se charge", bon, faute)
if bon then
	if post_initialize then pcall(post_initialize) end
	local vrai, dit_deja = geste, {} -- un bouton du poste absent de command_defs.lua ne regarde pas cet essai : signalé, pas compté
	function geste(nom, v) if COMMANDES[device_commands[nom] or 0] then return vrai(nom, v) end if not dit_deja[nom] then dit_deja[nom] = true print("HORS SUJET : touches.lua utilise "..nom..", absent de command_defs.lua") end end
	local lu = lire function lire(nom) return lu(nom) or 0 end
	local function passe(s) for _ = 1, s / 0.05 do update() end end
	local function dit(t) for _, x in ipairs(dits) do if x:find(t, 1, true) then return true end end return false end
	for _, k in ipairs({"SONDES", "MOTEURS", "CALES"}) do met("S_SOL_"..k, 1) end met("S_SOL_VOL", 1) passe(4) voir("pas de message à l'arrivée", not dit("Équipe au sol"))
	for _, k in ipairs(NOMS) do local a = val("NB_SOL_"..k) voir("écoute T_SOL_"..k, ecoutes[device_commands["T_SOL_"..k]]) SetCommand(device_commands["T_SOL_"..k], 1) voir("ordre "..k, val("NB_SOL_"..k) == a + 1) SetCommand(device_commands["T_SOL_"..k], 0) voir("relâché "..k, val("NB_SOL_"..k) == a + 1) end
	met("S_SOL_SONDES", 0) passe(.2) voir("message : enlevé", dit("enlevé : caches des sondes")) met("S_SOL_SONDES", 1) passe(.2) voir("message : en place", dit("en place : caches des sondes"))
	met("S_SOL_REFUS", 3) met("S_SOL_REFUS_N", 1) passe(.2) voir("message : démarrage refusé", dit("démarrage refusé"))
	dits = {} place = 3 met("S_SOL_CALES", 0) passe(.2) voir("opérateur : pas de message", #dits == 0) met("S_SOL_CALES", 1) passe(.2) place = 0
	-- démarrage automatique : les protections partent d'abord
	local a = val("NB_SOL_ENLEVER") SetCommand(device_commands.T_DEMARRAGE_AUTO, 1) passe(5) voir("démarrage auto : fait enlever", val("NB_SOL_ENLEVER") == a + 1 and val("CDE_APU_MARCHE") < 0.5)
	for _, k in ipairs({"SONDES", "MOTEURS", "CALES"}) do met("S_SOL_"..k, 0) end dits = {} passe(2) voir("démarrage auto : continue ensuite", dit("groupe auxiliaire")) SetCommand(device_commands.T_DEMARRAGE_AUTO, 1)
	met("S_SOL_MOTEURS", 1) a = val("NB_SOL_MOTEURS") dits = {} SetCommand(device_commands.T_MOTEUR_G_DEMARRER, 1) passe(1) voir("un seul moteur : cache enlevé d'abord", val("NB_SOL_MOTEURS") == a + 1 and not dit("moteur gauche")) met("S_SOL_MOTEURS", 0) passe(.5) voir("puis démarrage", dit("moteur gauche"))
end
print(n.." essais, "..fautes.." faute(s)")
