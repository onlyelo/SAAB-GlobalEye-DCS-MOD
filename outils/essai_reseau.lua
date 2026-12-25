-- Essai du partage entre joueurs sans le jeu, à l'intérieur du PC : une place 1 et un équipier se parlent vraiment en UDP (127.0.0.1).
-- "G:/DCS World/bin/luae.exe" outils/essai_reseau.lua
local S, BIN = "mod/Cockpit/Scripts/", "G:\\DCS World\\bin\\lua-?.dll"
local function monde(siege, reglages)
	local E, P = {}, {}
	setmetatable(E, {__index = _G})
	E.P, E.gestes = P, {}
	E.LockOn_Options = {script_path = S, common_script_path = "G:/DCS World/Scripts/Aircrafts/_Common/Cockpit/"}
	E.dofile = function(f)
		if f:find("KNEEBOARD") or f:find("_Common") then return end
		local c = assert(loadfile(f)) setfenv(c, E) local a, b = c()
		if f:find("reglages_reseau") then for k, v in pairs(reglages) do E.RESEAU[k] = v end end
		return a, b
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
local faute = 0
local function verifier(t, ok) print((ok and "ok    " or "FAUTE ")..t) if not ok then faute = faute + 1 end end
local PORT = 48621
local A = monde(0, {actif = true, port = PORT})
local B = monde(1, {actif = true, port = PORT})
local C = monde(3, {actif = true, port = PORT})
local X = monde(2, {actif = true, port = PORT, code = "FAUX"})
local D = monde(0, {}) -- réglage d'origine
local function tourner(n) for _ = 1, n do A.update() B.update() C.update() X.update() D.update() end end
for _, n in ipairs(A.LISTE_RESEAU) do A.get_param_handle(n):set(0) end
A.P.S_ALT:set(12345.5) A.P.CAS_T1:set("L ENGINE; FIRE|X") A.P.NAV_LAT:set("N42 10.80")
local t0 = os.clock() tourner(100) local cout = (os.clock() - t0) / 100
verifier("coupé par défaut", D.P.INVITE.v == 0)
verifier("la place 1 commande, les autres recopient", A.P.INVITE.v == 0 and B.P.INVITE.v == 1 and C.P.INVITE.v == 1)
verifier("nombre reçu", B.P.S_ALT.v == 12345.5 and C.P.S_ALT.v == 12345.5)
verifier("textes reçus", B.P.CAS_T1.v == "L ENGINE  FIRE X" and B.P.NAV_LAT.v == "N42 10.80")
verifier("mauvais mot d'équipage : rien ne passe", X.P.S_ALT.v == 0)
local id = A.device_commands.LEVIER_TRAIN
B.gestes = {} B.SetCommand(id, 1) tourner(5)
verifier("geste du copilote exécuté à la place 1", A.P.CDE_LEVIER_TRAIN.v == 1 and C.P.CDE_LEVIER_TRAIN.v == 1)
local nb = #A.gestes tourner(100)
verifier("pas d'écho sans fin", #A.gestes == nb)
C.gestes = {} A.P.CDE_LEVIER_TRAIN:set(0) tourner(4) A.P.CDE_LEVIER_TRAIN:set(1) tourner(4)
verifier("le bouton bouge chez l'équipier", #C.gestes == 2 and A.P.CDE_LEVIER_TRAIN.v == 1)
nb = #A.gestes B.SetCommand(A.device_commands.T_ROULIS, 0.5) C.SetCommand(A.device_commands.T_ROULIS, 0.7) tourner(5)
nb = nb + 1 B.SetCommand(A.device_commands.T_PLACE, 1) tourner(5)
verifier("un équipier ne déplace pas le pilote", #A.gestes == nb) nb = nb - 1
verifier("manche : copilote oui, opérateur non", #A.gestes == nb + 1 and A.gestes[nb + 1][2] == 0.5)
-- messages abîmés
local s = package.loadlib("G:\\DCS World\\bin\\lua-socket.dll", "luaopen_socket_core")() local u = s.udp() u:setpeername("127.0.0.1", PORT)
nb = #A.gestes
for _, m in ipairs({"", "GE1|", "GE1|GLOBALEYE|"..#A.LISTE_RESEAU.."|G|999999=1;x=2;"..id.."=1e99;"..id.."=nan", ("GE1|GLOBALEYE|"..#A.LISTE_RESEAU.."|Z|"):rep(200), string.rep("\0", 900)}) do u:send(m) end
tourner(5)
verifier("messages abîmés sans effet", #A.gestes == nb and A.P.INVITE.v == 0 and B.P.S_ALT.v == 12345.5)
print(string.format("coût d'un tour pour cinq postes : %.2f ms, valeurs partagées : %d", cout * 1000, #A.LISTE_RESEAU))
print(faute.." faute(s)") os.exit(faute)
