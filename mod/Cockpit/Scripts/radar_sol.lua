-- Radar du sol : réglages communs à l'ordre (Systems/mission.lua), au calcul (Systems/radar_sol.lua), aux postes (Systems/operateurs.lua) et au dessin (Ecrans/operateur.lua).
-- Modes, tailles, distances et angles morts : ceux du radar du F-15E. RBM = carte large, balayée sans arrêt ; GMT = ce qui roule ; HRM = haute résolution, en éventail puis en image carrée d'une zone.
-- L'image est écrite comme un texte : chaque lettre = deux points de 8 nuances (outils/radar_sol/police.mjs fabrique la police).
RADAR_IMAGE = {
	points = 480, grille = 240, niveaux = 8, -- image carrée : points par côté, comme le F-15E ; éventail : cases par côté (nombres pairs) ; nuances
	repos = 10,                            -- secondes entre deux images de la même zone, tant que rien n'est gelé
	budget = 0.003,                        -- secondes de calcul au plus à chaque pas de 50 ms
	modes = {"RBM", "GMT", "HRM"},
	portees = {4.7, 10, 20, 40, 80, 160}, portee_depart = 4, -- éventail, en milles marins
	largeurs = {80, 40, 20, 10, 4.7, 3.3, 1.3, 0.67}, -- côté de l'image carrée, en milles marins
	bornes = {{88, 120}, {44, 140}, {22, 150}, {11, 155}, {5.2, 77.65}, {4.4, 48.65}, {3.4, 39.33}, {3, 39.33}}, -- distance du centre, au moins et au plus (NM)
	durees = {2.5, 2.5, 3, 3, 3.5, 4, 5, 6}, -- secondes, zone plein travers ; plus elle est près de la route, plus c'est long
	largeur_depart = 4,
	aveugle = 8,                           -- degrés de part et d'autre de la route : l'avion n'y défile pas assez pour former l'image
	axes = {0, -90, 90}, noms_axes = {"NOSE", "LEFT", "RIGHT"}, -- côté où regarde l'éventail
	demi = {50, 25, 12.5}, noms_demi = {"FULL", "HALF", "QTR"}, -- demi-angle balayé
	eventail_large = {n = 75, b = 120, dup = 2}, eventail_fin = {n = 240, b = 240, dup = 1}, -- RBM et HRM : rayons sur 100 degrés, points par rayon, cases d'écran par point
	pied = 262, rayon = 580,               -- éventail à l'écran : pointe sous le centre, longueur de la portée (pixels)
	balayage = 2, balayage_hrm = 8,        -- secondes pour 100 degrés
	echos = 40,                            -- véhicules et navires arrêtés au plus, sur une image carrée
	immobile = 1.5,                        -- m/s : un véhicule qui roule est flou, il disparaît de l'image (GMT le montre)
	mobiles = 30, portee_mobile = 32, vitesse_mobile = 1.4, tour_mobile = 3, grain_mobile = 120, -- GMT : échos au plus, portée (NM), vitesse mini vers nous ou à l'opposé (m/s), secondes par passage, précision (m)
}
-- image carrée possible ? marche du radar, rang de la taille, distance du centre (mètres), gisement (degrés). Même règle pour l'ordre et pour le cadre dessiné d'avance.
function RADAR_IMAGE.etat(marche, rang, d, g)
	g = math.abs((g + 180) % 360 - 180)
	local b = RADAR_IMAGE.bornes[rang]
	if not marche then return -1 elseif d > b[2] * 1852 then return -3 elseif d < b[1] * 1852 then return -4
	elseif g < RADAR_IMAGE.aveugle or g > 180 - RADAR_IMAGE.aveugle then return -2 end
	return 1
end
-- Sens de l'écran (ORD_SOL_ORI) : 1, nez de l'avion en haut, donc avion au bord gauche quand on regarde à droite ; 2, côté regardé en haut, avion en bas.
-- Rendu : de combien tourne le dessin fait « avion en bas », en degrés vers la droite.
function RADAR_IMAGE.tour_eventail(axe, ori) return ori == 2 and 0 or RADAR_IMAGE.axes[axe] or 0 end
function RADAR_IMAGE.tour_image(cote, ori) return ori == 2 and 0 or cote < 0 and -90 or 90 end
function RADAR_IMAGE.tourner(x, y, a) if a == 90 then return -y, x elseif a == -90 then return y, -x end return x, y end -- pixels, y vers le bas
function RADAR_IMAGE.duree(rang, g) return math.min(12, math.ceil(RADAR_IMAGE.durees[rang] / math.max(0.2, math.abs(math.sin(math.rad(g)))))) end
RADAR_IMAGE.lettres = {42, 43} -- lettres permises : ni chiffre ni signe spécial (un texte tout en chiffres deviendrait un nombre ; l'accolade ne s'affiche pas)
for c = 58, 122 do if c ~= 59 and c ~= 92 and c ~= 96 then table.insert(RADAR_IMAGE.lettres, c) end end
function RADAR_IMAGE.police()
	local chars = {}
	for k, c in ipairs(RADAR_IMAGE.lettres) do chars[k] = {c, 32, 16} end
	return {texture = LockOn_Options.script_path.."../Textures/radar_sol.tga", size = {8, 8}, resolution = {512, 512}, default = {32, 16}, chars = chars}
end
