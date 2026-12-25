-- Courant vu par les radios du jeu. L'électricité de l'avion reste calculée par le modèle de vol : on recopie seulement ses barres.
local dt = 0.2
make_default_activity(dt)
local moi, barres, avant = GetSelf(), {get_param_handle("ALIM_BARRE_SEC"), get_param_handle("ALIM_BARRE_2")}, nil
function post_initialize() end
function SetCommand() end
function update()
	local oui = barres[1]:get() > 0.5 or barres[2]:get() > 0.5
	if oui == avant then return end
	avant = oui
	pcall(function() moi:DC_Battery_on(oui) end)
	pcall(function() moi:AC_Generator_1_on(oui) end)
end
need_to_be_closed = false
