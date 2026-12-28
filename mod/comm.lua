-- Menu radio standard des avions du jeu, avec les protections au sol (caches de sondes, caches moteur, cales) ajoutées au menu de l'équipe au sol (F8) et au menu F10.
local parameters = {fighter = false, radar = false, ECM = false, refueling = false}
local resultat = utils.verifyChunk(utils.loadfileIn('Scripts/UI/RadioCommandDialogPanel/Config/LockOnAirplane.lua', getfenv()))(parameters)

-- L'ordre part au système TOUCHES du poste, comme une touche du clavier : le partage entre joueurs et les refus sont les mêmes.
-- Numéros de devices.lua et command_defs.lua, que ce menu ne peut pas lire ; outils/essai_sol.lua vérifie qu'ils concordent.
local TOUCHES, ORDRES = 20, {ENLEVER = 3849, METTRE = 3850, SONDES = 3851, MOTEURS = 3852, CALES = 3853}
local function demande(nom)
	return {perform = function()
		local poste = data.base.GetDevice(TOUCHES)
		if poste and poste.performClickableAction then poste:performClickableAction(ORDRES[nom], 1, true) end
	end}
end
-- Une erreur ici ne doit jamais priver le joueur du menu radio normal. Le jeu ne donne ici ni pcall ni ipairs (liste : RadioCommandDialogsPanel.lua, initialize) : on passe par data.base.
local pcall = data.base.pcall
pcall(function()
	local titre = _('Caches et cales')
	local protections = {name = titre, items = {
		{name = _('Tout enlever'), command = demande('ENLEVER')},
		{name = _('Tout mettre'), command = demande('METTRE')},
		{name = _('Caches des sondes : mettre / enlever'), command = demande('SONDES')},
		{name = _('Caches moteur : mettre / enlever'), command = demande('MOTEURS')},
		{name = _('Cales : mettre / enlever'), command = demande('CALES')},
	}}
	local equipe = data.menus['Ground Crew'].items
	equipe[#equipe + 1] = {name = titre, submenu = protections}
	local racine = data.rootItem.getSubmenu
	data.rootItem.getSubmenu = function(self)
		local menu = racine(self)
		pcall(function()
			if data.pUnit == nil or not data.pUnit:isExist() or data.pUnit:inAir() then return end
			local autre = menu.items[10] -- entrées F10 de la mission : gardées telles quelles, la nôtre vient après
			if not autre then menu.items[10] = {name = titre, submenu = protections} return end
			local items, libre = {}, nil
			for k, v in pairs(autre.submenu.items) do items[k] = v end
			for k = 1, 10 do if items[k] == nil then libre = k break end end
			if not libre then return end
			items[libre] = {name = titre, submenu = protections}
			menu.items[10] = {name = autre.name, submenu = {name = autre.submenu.name, items = items}}
		end)
		return menu
	end
end)
return resultat
