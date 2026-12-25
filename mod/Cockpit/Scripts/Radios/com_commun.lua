-- Vraie radio du jeu (classe avDefaultLuaRadio) : caractéristiques de réception et bandes. NUMERO est donné par radio_1.lua ou radio_2.lua (com1 et com2 sont des noms interdits par Windows).
-- Fréquence, marche et volume sont donnés par Systems/radio.lua : ici, seulement ce que le jeu lit au chargement.
dofile(LockOn_Options.common_script_path.."Radio.lua")
dofile(LockOn_Options.script_path.."Radios/reglages_radio.lua")
local R = RADIOS[NUMERO]
local AM = MODULATION_AM or 0

innerNoise = getInnerNoise(2.5E-6, 10.0)	-- V : signal faible encore compris
frequency_accuracy = 500.0					-- Hz
band_width = 12E3							-- Hz
power = 10.0								-- W
agr = {input_signal_deviation = rangeUtoDb(4E-6, 0.5), output_signal_deviation = rangeUtoDb(5E-3, 1.0), input_signal_linear_zone = 10.0, regulation_time = 0.25}
guard_receiver = {default_frequency = (NUMERO == 1 and 121.5 or 243.0) * 1E6, modulation = AM}

-- ce que montre le menu radio du jeu (ne pas ajouter `range` : il passerait avant `ranges` et cacherait une bande)
GUI = {displayName = _ and _(R.nom.." V/UHF") or R.nom.." V/UHF", AM = true, FM = false, ranges = {}}
for i, b in ipairs(BANDES_COM) do GUI.ranges[i] = {min = b[1] * 1E3, max = b[2] * 1E3, step = PAS_COM * 1E3} end

function post_initialize()
	local moi = GetSelf()
	-- les bandes ne sont ajoutées que si le jeu ne les a pas déjà prises dans GUI
	for _, b in ipairs(BANDES_COM) do
		local lu, dedans = pcall(function() return moi:is_frequency_in_range((b[1] + 1000) * 1E3) end)
		if not (lu and dedans) then pcall(function() moi:push_frequency_range(b[1] * 1E3, b[2] * 1E3, PAS_COM * 1E3) end) end
	end
	pcall(function() moi:set_modulation(AM) end)
	pcall(function() moi:set_frequency(R.act * 1E3) end)
end
function SetCommand() end
function update() end

need_to_be_closed = false
