-- Télécommande d'essai : pilote le vrai jeu par le partage (réglage voie = "direct"), à l'intérieur du PC.
local S, BIN = "mod/Cockpit/Scripts/", "G:\\DCS World\\bin\\lua-?.dll"
local function monde(siege, reglages)
	local E, P = {}, {}
	setmetatable(E, {__index = _G})
	E.P, E.gestes = P, {}
	E.LockOn_Options = {script_path = S, common_script_path = "G:/DCS World/Scripts/Aircrafts/_Common/Cockpit/"}
	E.dofile = function(f)
		if f:find("KNEEBOARD") or f:find("_Common") then return end
		local c = assert(loadfile(f)) setfenv(c, E) local r = {c()}
		if f:find("reglages_reseau") then for k, v in pairs(reglages) do E.RESEAU[k] = v end end
		return unpack(r)
	end
	E.get_param_handle = function(n) P[n] = P[n] or {v = 0, set = function(s, v) s.v = v end, get = function(s) return s.v end} return P[n] end
	E.make_default_activity = function() end
	E.get_player_crew_index = function() return siege end
	E.package = {cpath = BIN:gsub("%%", ""), loadlib = package.loadlib}
	E.package.cpath = "G:\\DCS World\\bin\\lua-?.dll"
	E.print_message_to_user = function() end
	E.log = {INFO = 1, write = function(_, _, t) print("  siege "..(siege + 1).." : "..t) end}
	-- un système du poste : le geste change la commande ; chez l'équipier il repart vers RESEAU, comme dans Systems/commun.lua
	E.GetDevice = function() return {
		performClickableAction = function(_, id, v)
			E.gestes[#E.gestes + 1] = {id, v}
			if P.INVITE and P.INVITE.v > 0.5 then E.SetCommand(id, v) else E.get_param_handle("CDE_"..E.COMMANDES[id].nom):set(v) end
		end,
		SetCommand = function(_, id, v) E.gestes[#E.gestes + 1] = {id, v} end} end
	E.dofile(S.."Systems/reseau.lua")
	E.post_initialize()
	return E
end
-- luae.exe outils/essai/telecommande.lua [-v S_ALT,S_CAS] NOM=valeur ... 2 (attendre 2 s) ? (écrire les valeurs) 60*5 (60 s, une ligne toutes les 5 s)
local B = monde(1, {actif = true, voie = "direct"})
local function attendre(s) local t = os.clock() while os.clock() - t < s do local q = os.clock() B.update() while os.clock() - q < 0.045 do end end end
local vues, i, t0 = {"S_ALT", "S_CAS", "S_VS", "S_CAP_DEG", "S_FMA_AT", "S_FMA_LAT", "S_FMA_VER"}, 1, os.clock()
if arg[1] == "-v" then vues = {} for n in arg[2]:gmatch("[^,]+") do vues[#vues + 1] = n end i = 3 end
local function voir() local l = {string.format("%5.1f", os.clock() - t0)} for _, n in ipairs(vues) do local v = B.P[n] and B.P[n].v l[#l + 1] = n:gsub("^S_", "").."="..(type(v) == "number" and string.format("%.4g", v) or tostring(v)) end print(table.concat(l, " ")) end
io.stdout:setvbuf("no")
attendre(6) -- le poste doit être reçu avant le premier appui
for k = i, #arg do
	local a = arg[k]
	local nom, v = a:match("^([%w_]+)=(.+)$")
	if nom then
		local id = assert(B.device_commands[nom], nom) local c = B.COMMANDES[id]
		B.SetCommand(id, tonumber(v)) attendre(c and c.typ == "MOLETTE_P" and 0.3 or 0.15)
		if c and c.typ == "BOUTON" and tonumber(v) > 0 then B.SetCommand(id, 0) attendre(0.1) end
	elseif a == "?" then voir()
	elseif a:find("%*") then local d, p = a:match("(.+)%*(.+)") for _ = 1, tonumber(d) / tonumber(p) do attendre(tonumber(p)) voir() end
	else attendre(tonumber(a)) end
end
