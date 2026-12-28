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
RADAR_PRINCIPAL = {portee = 550000, passages = 3, mort = 15, tour = {4, 6, 5}}	-- mort : demi-angle mort devant et derrière ; tour : secondes en mode air, mer, mixte ; passages : échos nécessaires avant d'afficher une piste ; portee : maximum, atteint par les très gros avions seulement (choix de Luke)
RADAR_VENTRAL = {portee = 370000, tour = 3}
-- Navires et radars au sol situés à l'écoute (Systems/capteurs_sites.lua). bruit : erreur d'une direction, en degrés ; c'est le réglage de difficulté (0,5 deux fois plus vite, 2 deux fois plus long).
TRIANGULATION = {bruit = 1, pas = 5, releves = 60, roulis = 5, portee = 450000,	-- secondes entre deux relevés, relevés gardés, inclinaison (degrés) au-delà de laquelle on n'en prend pas, mètres
	grossier = 20, precis = 5, camera = 2,	-- erreur en milles : zone dessinée, position utilisable (piste créée), assez fin pour la caméra
	silence = 6, reste = 180, derive = 0.25, oubli = 1200, navire = 300}	-- secondes : radar dit éteint, temps qu'un site mobile reste sur place, oubli, relevés gardés pour un navire ; derive : milles d'erreur en plus par minute ensuite
RELIEF_MAX = 250000		-- au-delà (mètres), seul l'horizon radar compte : le calcul du relief coûte cher
IFF = {portee = 460000, cycle = 8, ecart = 3000,	-- cycle : secondes entre deux interrogations automatiques d'une piste ; ecart : mètres admis entre la piste et l'avion qui répond
	silences = 3, secteur = 30}	-- un ami qui se tait autant de fois de suite redevient inconnu ; demi-largeur (degrés) d'une interrogation de secteur
-- Ce que renvoie une cible (surface équivalente radar, m²) : la portée varie comme sa racine quatrième. Ordres de grandeur, par début de nom.
SURFACES = {reference = 5, portee = 300000,	-- une cible de 5 m² est vue une fois sur deux à cette distance, presque toujours aux trois quarts
	{0.02, "F-22", "F-35", "F-117", "B-2", "Su-57", "J-20"}, {0.3, "MQ-", "RQ-", "WingLoong", "Shahed", "Orlan"}, {1, "Rafale", "Typhoon", "JAS39", "JF-17", "F-16", "F/A-18E", "FA-18E", "B-1", "L-39", "C-101", "MB-339", "Hawk", "F-5"},
	{12, "F-15", "F-14", "Su-27", "Su-30", "Su-33", "Su-24", "Su-34", "J-11", "MiG-25", "MiG-31", "Tornado", "F-4", "F-111", "A-10", "UH-", "AH-", "CH-", "Mi-", "Ka-", "OH-", "SA342", "NH90"},
	{60, "KC", "C-", "An-", "IL-", "Tu-", "B-52", "E-3", "E-2", "A-50", "S-3", "P-3", "Yak-40", "Boeing", "Airbus", "A330", "A320", "A380", "B7"}}
DOPPLER = {hauteur = 2000, vitesse = 28, reste = 0.05}	-- avion bas sur le relief ou l'eau qui nous présente le flanc : son écho se confond avec le sol. Vitesse d'approche (m/s) sous laquelle ça arrive, chance qui lui reste
LASER = {portee = 20 * 1852}	-- désignateur de la boule : portée en mètres (estimation)
PASSERELLE = {marche = true, port_laser = 10317, port = 10318, port_iff = 10320, groupe = 400}	-- véhicules, navires et réponses IFF de la mission (outils/passerelle) ; groupe : véhicules à moins de tant de mètres = une seule piste
RADAR_SOL = {arret = 120000, mobile = 200000, vitesse = 1.5, pistes = 14}	-- radar ventral sur le sol : portée (m) d'un véhicule arrêté, en mouvement, vitesse (m/s) qui les sépare, pistes au plus
-- Véhicules à l'arrêt : une zone à fouiller au lieu d'une piste (Systems/capteurs_sol.lua)
ZONES_SOL = {max = 4, tailles = {10, 5, 2}, temps = {45, 120, 300},	-- zones à la fois ; côté du cadre (milles) après tant de secondes de radar
	proche = 80000, decalage = 0.35, oubli = 120, tenue = 300, repos = 600}	-- mètres : plus près, la recherche va plus vite ; place du groupe dans le cadre ; secondes : sans écho, avant de laisser la place à un autre groupe, avant de revenir
OUBLI = {40, 120, 120}	-- secondes sans détection avant d'effacer une piste : avion, navire, sol
TOURELLE = {haut = 20, bas = -90, champ_max = 60, champ_min = 0.8, champ_depart = 40, cran = 1.25, zoom = 1.2, allure = 0.9, vitesse = 60, portee_sol = 120000, portee_identification = 60000,
	-- champ en degrés ; cran : zoom d'un cran de molette ; zoom et allure : vitesse, touche tenue à fond (part du champ par seconde)
	verrou = 0.15,	-- F prend la cible la plus proche de la croix, jusqu'à cette part du champ
	pixels_voir = 3,	-- une cible inconnue du radar doit couvrir tant de pixels pour être prise par F
	tailles = {25, 110, 7}, pixels = 14, duree = 3}	-- identification à l'image : taille (m) d'un avion, d'un navire, d'un véhicule ; elle doit couvrir tant de pixels pendant tant de secondes
NOM_AU_RADAR = false	-- vrai : le type s'affiche dès la détection, comme le donne le radar du jeu
LIAISON = {entree = 15, cycle = 8, portee = 555000, portee_capteur = 120000,
	-- types équipés, par début de nom ; un ami dont le type est inconnu est supposé équipé
	types = {"F-16", "F-15", "FA-18", "F/A-18", "F-14", "F-22", "F-35", "Rafale", "Mirage 2000-5", "M-2000", "Typhoon", "JAS39", "E-3", "E-2", "E-7", "GlobalEye", "A-10C", "Tornado", "PERRY", "USS_", "CVN", "Stennis", "TICONDEROG", "LHA", "La_Combattante"}}
