-- Partage du poste entre les joueurs du même avion. Rien à régler : DCS transporte les messages et dit qui est à bord.
-- Il faut le fichier GlobalEyePasserelle.lua dans « Saved Games\DCS\Scripts\Hooks » chez chaque joueur (sources : outils/passerelle).
RESEAU = {
	actif = true,				-- false : chaque place calcule tout de son côté
	voie = "jeu",				-- "jeu" : par DCS, sans adresse ni port ; "direct" : adresse du PC du pilote, en réseau local ou VPN de jeu
	code = "",					-- secours : même mot chez tout l'équipage si les places ne sont pas reconnues ; obligatoire en direct entre deux PC
	renvoi = 10,				-- l'état complet repart toutes les 10 secondes, en plus des changements
	debit = 4000,				-- voie "jeu" : octets par seconde envoyés au plus à chaque équipier (16 000 au total), en plus des valeurs de vol du copilote
	role = "auto",				-- "auto" : la place 1 commande l'avion, les autres reçoivent ("pilote" ou "invite" pour un essai)
	port_jeu = 10319,			-- port intérieur à ce PC, vers GlobalEyePasserelle.lua (le même dans ce fichier)
	-- voie "direct" seulement
	adresse_pilote = "127.0.0.1",	-- adresse du PC du pilote, en chiffres
	ecoute = "127.0.0.1",		-- chez le pilote : "127.0.0.1" = ce PC seulement, "*" = accepter les autres PC
	port = 48620,				-- port UDP
}
