-- Commandes propres au GlobalEye, communes au clavier et au manche. Les touches ne servent qu'au clavier.
-- Un fichier appelé par dofile ne voit ni `folder`, ni `_`, ni les commandes du jeu : ils sont passés en arguments.
return function(folder, _, clavier, env)
	local poste = folder.."../../Cockpit/Scripts/"
	dofile(poste.."devices.lua")
	dofile(poste.."command_defs.lua")
	local function bouton(nom, systeme, titre, touche, avec)
		return {combos = clavier and touche and {{key = touche, reformers = avec}} or nil,
			down = device_commands[nom], up = device_commands[nom], cockpit_device_id = devices[systeme], value_down = 1, value_up = 0,
			name = _(titre), category = _('Navigation')}
	end
	local liste = {
		bouton("SYSTEME_28", "ECRANS", "Navigation : point suivant", "N", {"LAlt"}),
		bouton("SYSTEME_27", "ECRANS", "Navigation : point précédent", "B", {"LAlt"}),
		bouton("SYSTEME_16", "ECRANS", "Navigation : changer la portée de la carte", "V", {"LAlt"}),
	}
	-- Vues enregistrées du poste (Views.lua) : Ctrl gauche + chiffre, le temps de l'appui. Le jeu compte à partir de 0 : sa vue 0 est [1] dans Views.lua.
	for i, titre in ipairs({"planche de bord", "écran de navigation", "pylône central", "console gauche", "panneau du plafond", "écran de vol"}) do
		liste[#liste + 1] = {combos = clavier and {{key = tostring(i), reformers = {"LCtrl"}}} or nil, down = env["iCommandViewSnapView"..(i - 1)], up = env.iCommandViewSnapViewStop, name = _("Vue : "..titre), category = _('View Cockpit')}
	end
	-- La plus utile reste affichée sans garder la touche enfoncée.
	liste[#liste + 1] = {combos = clavier and {{key = "J", reformers = {"LAlt"}}} or nil, down = env.iCommandViewSnapView1, name = _("Vue : écran de navigation, à garder"), category = _('View Cockpit')}
	liste[#liste + 1] = {combos = clavier and {{key = "H", reformers = {"LAlt"}}} or nil, down = env.iCommandViewSnapViewStop, name = _("Vue : retour à la vue normale"), category = _('View Cockpit')}
	return liste
end
