-- Partage du poste entre les joueurs du même avion. Mêmes réglages chez tout le monde, sauf « ecoute » (utile au pilote seulement).
RESEAU = {
	actif = false,				-- true pour partager boutons et écrans
	adresse_pilote = "127.0.0.1",	-- adresse du PC du pilote (place 1)
	ecoute = "127.0.0.1",		-- chez le pilote : "127.0.0.1" = ce PC seulement, "*" = accepter les autres PC
	port = 48620,				-- port UDP
	code = "GLOBALEYE",			-- mot commun à l'équipage : à changer avant de jouer à plusieurs
	role = "auto",				-- "auto" : la place 1 commande l'avion, les autres reçoivent ("pilote" ou "invite" pour un essai)
}
