-- Volume des bruits de la cabine (Systems/bruits.lua). 1 = réglage d'origine, 0 = muet, 1.5 = plus fort. Les voix et carillons n'en dépendent pas.
BRUITS = {
	general	= 1,
	casque	= 0.4,	-- ce qui passe encore quand on porte le casque : 0 rien, 1 aucun effet
	apu	= 1,	-- turbine de l'APU, dans la queue
	reacteurs	= 1,	-- s'ajoute, chez celui qui pilote, au bruit que DCS fait lui-même
	air	= 1,	-- vent sur la cellule, train, volets et aérofreins sortis
	cellule	= 1,	-- roulage, toucher des roues, craquements, vibrations, vérins
	ventilation	= 1,
}
