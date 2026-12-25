-- Système MOTEURS : les manettes de gaz suivent la position tenue par le modèle de vol (axe de la manette, touches, automanette).
-- Tirées à la souris, elles commandent : NB_MANETTE_GAZ_x prévient le modèle de vol.
SYSTEME = "MOTEURS"
local M = {}
for _, c in ipairs({"G", "D"}) do M["MANETTE_GAZ_"..c] = {vu = get_param_handle("GAZ_"..c.."_VU"), nb = get_param_handle("NB_MANETTE_GAZ_"..c), pose = 0} end
function sur_commande(nom, v)
	local m = M[nom]
	if m and math.abs(v - m.pose) > 0.004 then m.nb:set(m.nb:get() + 1) m.pose = v m.repos = 0.3 end
end
function sur_temps(dt)
	for nom, m in pairs(M) do
		if m.repos then m.repos = m.repos - dt if m.repos <= 0 then m.repos = nil end
		else
			local v = m.vu:get()
			if math.abs(v - m.pose) > 0.004 then m.pose = v geste(nom, v) end
		end
	end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
