-- Système ECLAIRAGE : chaque molette règle ses lampes (argument de la molette + 2000), sans à-coup.
SYSTEME = "ECLAIRAGE"
local niveau, sortie = {}, {}
function sur_temps(dt)
	for id, c in pairs(COMMANDES) do
		if c.systeme == SYSTEME and c.typ == "AXE" then
			sortie[c.nom] = sortie[c.nom] or get_param_handle("LUM_"..c.nom)
			local n, but = niveau[c.nom] or 0, lire(c.nom)
			n = n + (but - n) * math.min(1, dt * 8)
			if math.abs(but - n) < 0.005 then n = but end
			niveau[c.nom] = n
			sortie[c.nom]:set(n)
		end
	end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
