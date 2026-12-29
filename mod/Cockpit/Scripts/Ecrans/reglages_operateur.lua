-- Mise en page des consoles opérateur, partagée par le calcul (Systems/operateurs.lua) et le dessin (Ecrans/operateur.lua). Pixels.
OP = {
	cx = 410, cy = 432, r = 330,       -- carte : centre et rayon de la portée
	secteur_iff = 30,                  -- interrogation d'un secteur : demi-largeur en degrés
	touche = 26,                       -- curseur : une piste à moins de tant de pixels est choisie
	vue = 280,                         -- page tourelle des pilotes (dessin) : demi-côté du champ
	petite = {x = 776, y = 628, l = 160, zoom = 3}, -- petite image ; zoom : grossissement en couleurs
	soleil = {60, 100, 170, 300, 700}, -- rayons possibles du disque posé sur le soleil dans l'image (pixels)
	image = {x = 492, y = 413, l = 468, h = 351}, -- page tourelle des postes : centre, demi-largeur et demi-hauteur de l'image 4:3
	places = {8, 8, 8, 4},             -- symboles par couleur : inconnu, ami, hostile, neutre
	poste_cm = 3,                      -- poste qui commande les contre-mesures
	avant = {[19] = 1, [22] = 6, [23] = 4, [24] = 3, [25] = 5, [26] = 3}, -- écran du bas des pilotes : page du poste montrée par chaque bouton
	titres = {[19] = "TRAFFIC", [22] = "ERIEYE RADAR", [23] = "ELECTRO-OPTICAL", [24] = "ESM", [25] = "LINK 16", [26] = "SELF PROTECTION"},
	-- écran du radar du sol : demi-hauteur, demi-largeur de l'éventail, milieu en hauteur, milieu de l'éventail et de l'image carrée, glissement de l'éventail couché
	sol = 388, sol_l = 481.75, sol_y = 450, eventail_x = 506, carre_x = 412, glisse = 94,
	colonne = {x = 998, l = 340},      -- caméra, piste et liste à côté du radar
	en_main = 496,                     -- caméra prise en main : largeur de son cadre
	camera_douce = 0.08, -- vitesse au début d'un appui, ou touche lente : part de la vitesse entière
	champs_camera = {120, 300, 800, 2000}, -- caméra à côté du radar : largeurs de sol, en mètres (touche O)
	plan = 66,                         -- petit plan sur cette image : rayon
	zone = 26.25, CASE = 1360 / 30,    -- hauteur et largeur d'une zone de clic (scripts/edm/ecran_clic.py) ; les boutons : Ecrans/boutons_operateur.lua
	lettres = {"ABCDEF", "GHIJKL", "MNOPQR", "STUVWX", "YZ0123", "456789"}, touches_nom = {"SPACE", "BACK", "NO NAME", "SAVE"}, noms = 8, -- clavier NAME
	lignes = 6, lignes_braa = 4, lignes_etroites = 8, lignes_avant = 10, points = 8, -- lignes de la liste : poste, au-dessus du BRAA, à côté de la caméra ou du radar, écran des pilotes ; points de la route
	portees = {10, 20, 40, 80, 160, 240, 320}, portee_depart = 160,
	demi = 338,                        -- carte réduite à un côté (DCLT) : demi-côté du carré ; la portée y fait 2 r
	fonds = {[0] = 0, 0.30, 0.45}, noms_fonds = {[0] = "OFF", "DIM", "BRIGHT"}, -- fond de carte : force de l'image
	saisie_max = 400,                  -- coordonnées tapées : distance maximale à l'avion (milles)
	marques = 9,                       -- points marqués, communs à tous les postes et aux pilotes
	radios = {{"AUD_VHF1", "VHF 1", "RADIO1_ACTIVE"}, {"AUD_VHF2", "VHF 2"}, {"AUD_VHF3", "VHF 3"}, {"AUD_UHF1", "UHF 1", "RADIO2_ACTIVE"}, {"AUD_UHF2", "UHF 2"}, {"AUD_HF", "HF"}, {"AUD_L16", "LINK 16"}, {"AUD_SATCOM", "SATCOM"}},
	lumieres = {{"AUD_ECLAIR", "PANEL"}, {"HAUT_LUM", "TABLE"}, {"RAD_LUM", "RADIO"}, {"INT_LUM", "ICOM"}},
	ecoutes = {{"AUD_VHF1", "VHF1"}, {"AUD_VHF2", "VHF2"}, {"AUD_VHF3", "VHF3"}, {"AUD_UHF1", "UHF1"}, {"AUD_UHF2", "UHF2"}, {"AUD_HF", "HF"}, {"AUD_L16", "L16"}, {"AUD_SATCOM", "SAT"}, {"AUD_INT1", "INT1"}, {"AUD_INT2", "INT2"}, {"AUD_CABINE", "CABIN"}, {"AUD_PILOTE", "PILOT"}},
	volumes = {{"RAD_VOL", "RADIO"}, {"RAD_SQL", "RADIO SQL"}, {"AUD_VOL", "HEADSET"}, {"AUD_SQL", "HEADSET SQL"}, {"INT_VOL", "INTERCOM"}, {"INT_MICRO", "MIC"}, {"INT_SONNERIE", "RINGER"}, {"HAUT_VOL", "JACKS"}},
}
dofile(LockOn_Options.script_path.."Ecrans/boutons_operateur.lua")
