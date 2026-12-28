-- Essai hors jeu du casque reposé quand une place change de main (Systems/cabine.lua) : "/g/DCS World/bin/luae.exe" outils/essai_casque.lua
local fautes, essais, place, P, gestes = 0, 0, 0, {}, {}
local function voir(t, a, b) essais = essais + 1 if a ~= b then fautes = fautes + 1 print("FAUTE "..t.." : "..tostring(a).." au lieu de "..tostring(b)) end end
LockOn_Options = {script_path = "S/"}
function get_param_handle(n) P[n] = P[n] or {v = 0, get = function(s) return s.v end, set = function(s, v) s.v = v end} return P[n] end
function get_player_crew_index() return place end
function lire(n) return get_param_handle("CDE_"..n).v end
function geste(n, v) gestes[#gestes + 1] = n get_param_handle("CDE_"..n).v = v end
local vrai = dofile dofile = function(f) if not f:find("commun.lua") then return vrai(f) end end
vrai("mod/Cockpit/Scripts/Systems/cabine.lua")
local function porter(...) for _, n in ipairs({...}) do P["CDE_CASQUE_"..n].v = 1 end end
local function c(n) return P["CDE_CASQUE_"..n].v end
sur_temps(0.05) for _, n in ipairs({"G", "D", "OP1", "OP2", "OP3", "OP4", "OP5"}) do get_param_handle("CDE_CASQUE_"..n) end
porter("G", "OP3") place = 4 sur_temps(0.05) place = 0 sur_temps(0.05) voir("seul à bord : le pilote garde le sien", c("G"), 1) voir("seul à bord : le poste 3 aussi", c("OP3"), 1)
get_param_handle("MB_EQUIPAGE").v = 1 porter("OP1")
P.MB_PILOTE_A1.v = 1 sur_temps(0.05) voir("un joueur s'assoit au poste 1 : casque au crochet", c("OP1"), 0) voir("le mien ne bouge pas", c("G"), 1)
porter("OP1") sur_temps(0.05) voir("il le met : il le garde", c("OP1"), 1)
P.MB_PILOTE_A1.v = 0 sur_temps(0.05) voir("il part : casque reposé", c("OP1"), 0)
porter("OP4") P.MB_PILOTE_A3.v = 1 sur_temps(0.05) voir("poste 3 pris", c("OP3"), 0) voir("poste 4 intact", c("OP4"), 1)
porter("G") place = 1 sur_temps(0.05) voir("à plusieurs, je change de siège : le mien est reposé", c("G"), 0)
P.MB_PILOTE_D.v = 1 porter("D") sur_temps(0.05) voir("ma propre place : jamais reposé tout seul", c("D"), 1)
print(essais.." essais, "..fautes.." faute(s)") if fautes > 0 then os.exit(1) end
