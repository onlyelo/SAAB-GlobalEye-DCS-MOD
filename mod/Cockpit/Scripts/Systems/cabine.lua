-- Système CABINE
SYSTEME = "CABINE"
-- Imprimante : le compte rendu de vol s'affiche en haut de l'écran du joueur (le papier n'est pas modélisé).
local function p(nom) return get_param_handle(nom):get() end
local function rapport()
	local l = {"FLIGHT REPORT   "..tostring(p("NAV_HEURE")),
		string.format("ALT %.0f FT   MACH %.2f   GS %.0f KT", p("S_ALT"), p("S_MACH"), p("S_SOL")),
		string.format("FUEL %.0f KG   FLOW %.0f KG/H   GROSS WEIGHT %.0f KG", p("S_CARB"), p("S_CONSO"), p("S_MASSE")),
		string.format("OAT %.0f C   WIND %03.0f/%.0f   CABIN %.0f FT", p("S_SAT"), p("S_VENT_DE"), p("S_VENT"), p("S_CAB_ALT")),
		string.format("N1 %.1f / %.1f   ITT %.0f / %.0f", p("S_N1_G"), p("S_N1_D"), p("S_ITT_G"), p("S_ITT_D"))}
	for i = 1, 8 do if p("CAS_N"..i) > 2.5 then l[#l + 1] = "CAS  "..tostring(p("CAS_T"..i)) end end
	return table.concat(l, "\n")
end
function sur_commande(nom, v) if nom == "IMPRIMANTE" and v > 0.5 and p("ALIM_BARRE_SEC") > 0.5 then print_message_to_user(rapport(), 15) end end
-- Casques : celui qui s'assoit clique sur le sien. Quand un joueur arrive à une place ou la quitte, le casque revient à son crochet. Seul à bord, chaque place garde le sien.
local PLACES = {[0] = "G", "D", "OP1", "OP2", "OP3", "OP4", "OP5"}
local autre, ici = {}, nil
for p, n in pairs(PLACES) do autre[p] = {h = get_param_handle("MB_PILOTE_"..n:gsub("^OP", "A")), v = 0} end
local function reposer(p) if PLACES[p] and lire("CASQUE_"..PLACES[p]) > 0.5 then geste("CASQUE_"..PLACES[p], 0) end end
function sur_temps(dt)
	local moi = get_player_crew_index()
	for p, a in pairs(autre) do
		local v = a.h:get() > 0.5 and 1 or 0
		if v ~= a.v then a.v = v if p ~= moi then reposer(p) end end
	end
	if moi ~= ici then if ici and get_param_handle("MB_EQUIPAGE"):get() > 0.5 then reposer(ici) end ici = moi end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
