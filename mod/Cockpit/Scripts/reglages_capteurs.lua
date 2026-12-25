-- Réglages des capteurs de mission, lus par device_init.lua, Systems/mission.lua et les appareils du jeu (Systems/capteurs_*_jeu.lua).
CAPTEURS_DU_JEU = true	-- false : ni radar ni écoute du jeu (à essayer si DCS se plante au chargement du poste)
SOURCE_D_ESSAI = false	-- true : avions et navires fictifs autour de l'avion, pour voir les écrans sans mission dédiée (remplace la source du jeu)
JOURNAL_CAPTEURS = true	-- écrit l'état des capteurs dans dcs.log toutes les 30 s (lignes « capteurs : »)
HOSTILE_SANS_REPONSE = false	-- true : une piste qui ne répond pas à l'IFF passe hostile toute seule

-- Radar du jeu (avSimpleRadar). Si aucun contact ne sort, essayer AZIMUT 60, puis PORTEE 150000.
RADAR_JEU = {
	azimut = 180,		-- demi-balayage, degrés
	site = 60,			-- demi-hauteur balayée, degrés
	portee = 550000,	-- mètres
	tour = 3,			-- secondes par balayage
	contacts = 60,		-- cases RADAR_CONTACT_xx lues
	stabilise = true,	-- true : angles donnés par rapport à l'horizon ; false : par rapport à l'avion (corrigés ici)
	sens = 1,			-- -1 si la droite et la gauche sont inversées
}
ECOUTE_JEU = {contacts = 20, sens = -1}	-- écoute du jeu (avSimpleRWR) : ses angles vont à l'envers de ceux du radar (vu en jeu)

-- Nos capteurs, appliqués à toutes les sources
RADAR_PRINCIPAL = {portee = 550000, mort = 15, tour = {4, 6, 5}}	-- mort : demi-angle mort devant et derrière ; tour : secondes en mode air, mer, mixte
RADAR_VENTRAL = {portee = 370000, tour = 3}
TRIANGULATION = {pas = 3, ouverture = 2, erreur = 0.35, portee = 450000}	-- navires et radars au sol situés à l'écoute : secondes entre deux relevés, degrés à parcourir, erreur admise (degrés), mètres
RELIEF_MAX = 250000		-- au-delà (mètres), seul l'horizon radar compte : le calcul du relief coûte cher
IFF = {portee = 460000, cycle = 8}
OUBLI = {40, 120, 120}	-- secondes sans détection avant d'effacer une piste : avion, navire, sol
TOURELLE = {haut = 20, bas = -90, champs = {60, 40, 20, 10, 5, 2, 0.8}, rang_depart = 2, vitesse = 60, portee_sol = 120000, portee_identification = 40000}
LIAISON = {entree = 15, cycle = 8, portee = 555000, portee_capteur = 120000,
	-- types équipés, par début de nom ; un ami dont le type est inconnu est supposé équipé
	types = {"F-16", "F-15", "FA-18", "F/A-18", "F-14", "F-22", "F-35", "Rafale", "Mirage 2000-5", "M-2000", "Typhoon", "JAS39", "E-3", "E-2", "E-7", "GlobalEye", "A-10C", "Tornado", "PERRY", "USS_", "CVN", "Stennis", "TICONDEROG", "LHA", "La_Combattante"}}
