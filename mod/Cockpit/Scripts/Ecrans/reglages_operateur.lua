-- Mise en page des consoles opérateur, partagée par le calcul (Systems/operateurs.lua) et le dessin (Ecrans/operateur.lua). Pixels.
OP = {
	cx = 410, cy = 432, r = 330,       -- carte : centre et rayon de la portée
	secteur_iff = 30,                  -- interrogation d'un secteur : demi-largeur en degrés
	touche = 26,                       -- curseur : une piste à moins de tant de pixels est choisie
	vue = 280,                         -- page tourelle des pilotes (dessin) : demi-côté du champ
	petite = {x = 880, y = 632, l = 160, zoom = 3}, -- petite image ; zoom : grossissement en couleurs
	soleil = {60, 100, 170, 300, 700}, -- rayons possibles du disque posé sur le soleil dans l'image (pixels)
	image = {x = 589, y = 447, l = 497, h = 372.75}, -- page tourelle des postes : centre, demi-largeur et demi-hauteur de l'image 4:3
	places = {12, 12, 14, 6},             -- symboles par couleur : inconnu, ami, hostile, neutre
	poste_cm = 3,                      -- poste qui commande les contre-mesures
	avant = {[19] = 1, [22] = 6, [23] = 4, [24] = 3, [25] = 5, [26] = 3}, -- écran du bas des pilotes : page du poste montrée par chaque bouton
	titres = {[19] = "TRAFFIC", [22] = "ERIEYE RADAR", [23] = "ELECTRO-OPTICAL", [24] = "ESM", [25] = "LINK 16", [26] = "SELF PROTECTION"},
	-- écran du radar du sol : demi-hauteur, demi-largeur de l'éventail, milieu en hauteur, milieu de l'éventail et de l'image carrée, glissement de l'éventail couché
	sol = 388, sol_l = 481.75, sol_y = 447, eventail_x = 589, carre_x = 482, glisse = 94,
	fenetre = {x = 138, bas = 709, l = 360}, -- caméra en fenêtre sur la carte : gauche, bas de l'image (ses boutons dessous), largeur
	en_main = 496,                     -- caméra prise en main : largeur de son cadre
	camera_douce = 0.08, -- vitesse au début d'un appui, ou touche lente : part de la vitesse entière
	champs_camera = {120, 300, 800, 2000}, -- caméra à côté du radar : largeurs de sol, en mètres (touche O)
	plan = 66,                         -- petit plan sur cette image : rayon
	zone = 26.25, CASE = 1360 / 30,    -- hauteur et largeur d'une zone de clic (scripts/edm/ecran_clic.py) ; les boutons : Ecrans/boutons_operateur.lua
	lettres = {"ABCDEF", "GHIJKL", "MNOPQR", "STUVWX", "YZ0123", "456789"}, touches_nom = {"SPACE", "BACK", "NO NAME", "SAVE"}, noms = 8, -- clavier NAME
	lignes_etroites = 9, lignes_avant = 10, points = 8, -- lignes de la liste : pages ESM, CAMERA et radar du sol, écran des pilotes ; points de la route
	portees = {10, 20, 40, 80, 160, 240, 320}, portee_depart = 160,
	-- carte et panneau de droite des postes arrière (Systems et Ecrans/carte_surv.lua) : centre, demi-largeur, demi-hauteur (= la portée), bord droit quand le panneau est caché ; force du fond ; panneau de droite
	surv = {x = 589, y = 447, l = 497, h = 390, large = 747, fonds = {[0] = 0, 0.5, 1}, px = 1090, pl = 246},
	lignes_surv = 9, lignes_surv_braa = 4, -- lignes de la liste de ce panneau, et avec un BRAA
	fonds = {[0] = 0, 0.30, 0.45}, noms_fonds = {[0] = "OFF", "DIM", "BRIGHT"}, -- fond de carte : force de l'image
	saisie_max = 400,                  -- coordonnées tapées : distance maximale à l'avion (milles)
	marques = 9,                       -- points marqués, communs à tous les postes et aux pilotes
	radios = {{"AUD_VHF1", "VHF 1", "RADIO1_ACTIVE"}, {"AUD_VHF2", "VHF 2"}, {"AUD_VHF3", "VHF 3"}, {"AUD_UHF1", "UHF 1", "RADIO2_ACTIVE"}, {"AUD_UHF2", "UHF 2"}, {"AUD_HF", "HF"}, {"AUD_L16", "LINK 16"}, {"AUD_SATCOM", "SATCOM"}},
	lumieres = {{"AUD_ECLAIR", "PANEL"}, {"HAUT_LUM", "TABLE"}, {"RAD_LUM", "RADIO"}, {"INT_LUM", "ICOM"}},
	ecoutes = {{"AUD_VHF1", "VHF1"}, {"AUD_VHF2", "VHF2"}, {"AUD_VHF3", "VHF3"}, {"AUD_UHF1", "UHF1"}, {"AUD_UHF2", "UHF2"}, {"AUD_HF", "HF"}, {"AUD_L16", "L16"}, {"AUD_SATCOM", "SAT"}, {"AUD_INT1", "INT1"}, {"AUD_INT2", "INT2"}, {"AUD_CABINE", "CABIN"}, {"AUD_PILOTE", "PILOT"}},
	volumes = {{"RAD_VOL", "RADIO"}, {"RAD_SQL", "RADIO SQL"}, {"AUD_VOL", "HEADSET"}, {"AUD_SQL", "HEADSET SQL"}, {"INT_VOL", "INTERCOM"}, {"INT_MICRO", "MIC"}, {"INT_SONNERIE", "RINGER"}, {"HAUT_VOL", "JACKS"}},
}
dofile(LockOn_Options.script_path.."Ecrans/boutons_operateur.lua")
