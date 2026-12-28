-- Système FEUX_EXT : chaque interrupteur allume ses feux sur le modèle extérieur.
SYSTEME = "FEUX_EXT"
local FEUX = {
	FEU_NAV = {190, 191, 192},
	FEU_BALISE = {193, periode = 1.15, eclats = {{0, 0.17}}},
	FEU_ECLAT = {204, periode = 1.3, eclats = {{0, 0.06}, {0.17, 0.23}}},
	FEU_AILE = {1712},
	FEU_DERIVE = {1713},
	FEU_FORMATION = {200}, -- bouton rotatif : de éteint à plein éclat
	PHARE_G = {208},
	PHARE_D = {1708},
	PHARE_NEZ = {1709},
	PHARE_ROULAGE = {209},
}
local TRAIN = {PHARE_NEZ = true} -- phare porté par la jambe avant : éteint train rentré
local t, barre = 0, get_param_handle("ALIM_BARRE_SEC")
function sur_temps(dt)
	t = t + dt
	local courant = barre:get() > 0.5 -- batteries coupées : tout s'éteint dehors aussi
	for nom, f in pairs(FEUX) do
		local v = courant and lire(nom) or 0
		if v > 0 and TRAIN[nom] and get_aircraft_draw_argument_value(0) < 0.9 then v = 0 end
		if v > 0 and f.periode then
			local u, vu = t % f.periode, 0
			for _, e in ipairs(f.eclats) do if u < e[2] and u + dt > e[1] then vu = 1 end end
			v = vu
		end
		for _, arg in ipairs(f) do set_aircraft_draw_argument_value(arg, v) end
	end
end
dofile(LockOn_Options.script_path.."Systems/commun.lua")
