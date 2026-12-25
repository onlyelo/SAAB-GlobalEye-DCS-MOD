-- Système RADIO : deux postes, une fréquence active et une en attente. Molette = attente (vite : par MHz), appui = échange.
SYSTEME = "RADIO"
local BANDES = {{118.0, 136.975}, {225.0, 399.975}}
local f = {{act = 121.725, att = 121.5}, {act = 251.0, att = 243.0}}
local h = {}
for i = 1, 2 do h[i] = {act = get_param_handle("RADIO"..i.."_ACTIVE"), att = get_param_handle("RADIO"..i.."_ATTENTE"), tx = get_param_handle("RADIO"..i.."_EMISSION")} end
local function montrer(i) h[i].act:set(f[i].act) h[i].att:set(f[i].att) end
montrer(1) montrer(2) h[1].tx:set(1) h[2].tx:set(0)
function sur_commande(nom, v)
	local cote = nom:match("^RADIO_([GD])_FREQ")
	if cote then
		local i = cote == "G" and 1 or 2
		if nom:find("APPUI") then if v > 0.5 then f[i].act, f[i].att = f[i].att, f[i].act end
		else
			local a, b = BANDES[i][1], BANDES[i][2]
			local n = math.floor((f[i].att - a) / 0.025 + 0.5) + v
			local m = math.floor((b - a) / 0.025 + 0.5) + 1
			f[i].att = a + (n % m) * 0.025
		end
		montrer(i)
	elseif v > 0.5 and (nom:match("^RADIO_[GD]_COM2?$")) then -- choix du poste d'émission
		local un = not nom:find("COM2")
		h[1].tx:set(un and 1 or 0) h[2].tx:set(un and 0 or 1)
	elseif v > 0.5 and nom == "RADIO_SECOURS" then f[1].att, f[1].act = f[1].act, 121.5 f[2].att, f[2].act = f[2].act, 243.0 montrer(1) montrer(2)
	end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
