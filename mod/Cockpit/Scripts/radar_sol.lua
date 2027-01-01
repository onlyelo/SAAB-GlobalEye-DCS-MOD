-- Radar du sol : réglages communs à l'ordre (Systems/mission.lua), au calcul (Systems/radar_sol.lua), aux postes (Systems/operateurs.lua) et au dessin (Ecrans/operateur.lua).
-- Modes, tailles, distances et angles morts : ceux du radar du F-15E. RBM = carte large, balayée sans arrêt ; GMT = ce qui roule ; HRM = haute résolution, en éventail puis en image carrée d'une zone.
-- L'image est écrite comme un texte : chaque lettre = deux points de 8 nuances (outils/radar_sol/police.mjs fabrique la police).
RADAR_IMAGE = {
	points = 480, apercu = 120, lignes = 240, colonnes = 298, niveaux = 8, -- image carrée : points par côté, comme le F-15E, et premier jet grossier ; éventail : cases en hauteur et en largeur (nombre pair) ; nuances
	repos = 10,                            -- secondes d'une image à la suivante de la même zone (prise comprise), au moins, tant que rien n'est gelé
	pas = 0.025,                           -- secondes entre deux calculs
	budget = 0.004, budget_vif = 0.008, budget_loin = 0.001, -- secondes de calcul au plus à chaque pas : entretien ; première image ; personne au poste sur ce PC
	modes = {"RBM", "GMT", "HRM"},
	portees = {4.7, 10, 20, 40, 80, 160}, portee_depart = 4, -- éventail, en milles marins
	largeurs = {80, 40, 20, 10, 4.7, 3.3, 1.3, 0.67}, -- côté de l'image carrée, en milles marins
	bornes = {{41.5, 160}, {21.5, 160}, {11.5, 160}, {6.5, 160}, {3.9, 160}, {3.2, 160}, {2.2, 160}, {1.8, 160}}, -- distance du centre, au moins (l'avion reste hors du cadre) et au plus (NM) ; choix de Luke du 31/12/2026 : on vise partout, la distance se paie en grain et en temps
	largeur_depart = 4,
	aveugle = 2,                           -- degrés de part et d'autre de la route : 4 degrés aveugles devant, 4 derrière, 176 vus de chaque côté (choix de Luke)
	axes = {0, -90, 90}, noms_axes = {"NOSE", "LEFT", "RIGHT"}, -- côté où regarde l'éventail
	demi = {50, 25, 12.5}, noms_demi = {"FULL", "HALF", "QTR"}, -- demi-angle balayé
	rayons = 240, distances = 240, faisceau = {2, 0, 1}, -- éventail : directions sur 100 degrés, points par direction ; directions prises d'un coup, par mode (RBM : faisceau large)
	pied = 363, rayon = 740,               -- éventail à l'écran : pointe sous le centre, longueur de la portée (pixels)
	-- antenne électronique : toutes les directions à la fois, l'écho revient du plus près au plus loin. Secondes par passage, puis d'attente, par mode.
	passage = {0.6, 0.6, 1.2}, attente = {0.4, 0.4, 0.8}, arcs = 36,
	echos = 40,                            -- véhicules et navires arrêtés au plus, sur une image carrée
	immobile = 1.5,                        -- m/s : un véhicule qui roule est flou, il disparaît de l'image (GMT le montre)
	mobiles = 30, portee_mobile = 32, vitesse_mobile = 1.4, tour_mobile = 1, grain_mobile = 120, -- GMT : échos au plus, portée (NM), vitesse mini vers nous ou à l'opposé (m/s), secondes par passage, précision (m)
}
-- image carrée possible ? marche du radar, rang de la taille, distance du centre (mètres), gisement (degrés). Même règle pour l'ordre et pour le cadre dessiné d'avance.
function RADAR_IMAGE.etat(marche, rang, d, g)
	g = math.abs((g + 180) % 360 - 180)
	local b = RADAR_IMAGE.bornes[rang]
	if not marche then return -1 elseif d > b[2] * 1852 then return -3 elseif d < b[1] * 1852 then return -4
	elseif g < RADAR_IMAGE.aveugle or g > 180 - RADAR_IMAGE.aveugle then return -2 end
	return 1
end
-- rang de la taille la plus proche de l (mètres)
function RADAR_IMAGE.rang(l) local k = 1 for q, v in ipairs(RADAR_IMAGE.largeurs) do if math.abs(v * 1852 - l) < math.abs(RADAR_IMAGE.largeurs[k] * 1852 - l) then k = q end end return k end
-- secondes pour prendre une image : plus c'est loin et plus c'est fin, plus l'antenne doit écouter. d en mètres.
function RADAR_IMAGE.duree(rang, d) return 2 + 0.06 * d / 1852 * (1 + 0.1 * (rang - 1)) end
-- grain : l'écho faiblit avec la distance (1 vers 27 NM, 2,5 à 160)
function RADAR_IMAGE.grain(d) return 0.7 + d / 1852 / 90 end
-- Sens de l'écran (ORD_SOL_ORI) : 1, nez de l'avion en haut, donc avion au bord gauche quand on regarde à droite ; 2, côté regardé en haut, avion en bas.
-- Rendu : de combien tourne le dessin fait « avion en bas », en degrés vers la droite.
function RADAR_IMAGE.tour_eventail(axe, ori) return ori == 2 and 0 or RADAR_IMAGE.axes[axe] or 0 end
function RADAR_IMAGE.tour_image(cote, ori) return ori == 2 and 0 or cote < 0 and -90 or 90 end
-- Éventail, pixels depuis le milieu de l'écran, y vers le bas : du dessin « avion en bas » à l'écran, et l'inverse. Couché, il glisse pour que l'avion soit au bord.
function RADAR_IMAGE.sur_ecran(x, y, a) if a == 90 then return -y - OP.glisse, x elseif a == -90 then return y + OP.glisse, -x end return x, y end
function RADAR_IMAGE.depuis_ecran(x, y, a) if a == 90 then return y, -x - OP.glisse elseif a == -90 then return -y, x - OP.glisse end return x, y end
RADAR_IMAGE.lettres = {42, 43} -- lettres permises : ni chiffre ni signe spécial (un texte tout en chiffres deviendrait un nombre ; l'accolade ne s'affiche pas)
for c = 58, 122 do if c ~= 59 and c ~= 92 and c ~= 96 then table.insert(RADAR_IMAGE.lettres, c) end end
function RADAR_IMAGE.police()
	local chars = {}
	for k, c in ipairs(RADAR_IMAGE.lettres) do chars[k] = {c, 32, 16} end
	return {texture = LockOn_Options.script_path.."../Textures/radar_sol.tga", size = {8, 8}, resolution = {512, 512}, default = {32, 16}, chars = chars}
end
