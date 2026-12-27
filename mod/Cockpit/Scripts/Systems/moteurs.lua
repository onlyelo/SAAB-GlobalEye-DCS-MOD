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

-- Bruit de l'APU dans la cabine (outils/sons/apu.mjs), à toutes les places : le ton et la force montent avec le régime (S_APU, 0 à 100 %).
-- Plus fort à l'arrière, l'APU est dans la queue ; en partie couvert quand les réacteurs tournent.
local depart_moteurs, maj_moteurs = post_initialize, update
local regime, n2g, n2d = get_param_handle("S_APU"), get_param_handle("S_N2_G"), get_param_handle("S_N2_D")
local turbine, joue = nil, false
function post_initialize()
	depart_moteurs()
	pcall(function() turbine = create_sound_host("COCKPIT", "2D", 0, 0, 0):create_sound("GlobalEye_FR/apu") end)
end
function update()
	maj_moteurs()
	if not turbine then return end
	local n = math.max(0, math.min(1, regime:get() / 100))
	if n < 0.02 then if joue then turbine:stop() joue = false end return end
	local place, couvert = get_player_crew_index() >= 2 and 1 or 0.8, math.max(0, math.min(1, (math.max(n2g:get(), n2d:get()) - 20) / 35))
	turbine:update(0.35 + 0.65 * n, place * math.sqrt(n) * (1 - 0.5 * couvert), nil) -- hauteur, volume, filtre
	if not joue then turbine:play_continue() joue = true end
end
