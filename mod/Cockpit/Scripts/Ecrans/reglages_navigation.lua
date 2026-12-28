-- Mise en page de la page de navigation, partagée par le calcul (Systems/navigation.lua) et le dessin (Ecrans/navigation.lua).
-- Mètres sur la dalle, zéro au centre de l'écran, x vers la droite, y vers le haut. Dalle : 0,307 x 0,230 m.
DALLE = {l = 0.1535, h = 0.115}
CARTE = {
	x1 = -0.1535, x2 = 0.1535, y1 = -0.1150, y2 = 0.0945, -- cadre de la carte : toute la largeur, les panneaux sont posés dessus
	x = -0.0418, y = -0.0620, rayon = 0.1250,             -- avion et cercle de portée
	points = 12,
}
PORTEES = {10, 20, 40, 80, 160, 320}
FONDS_NAV = {[0] = 0, 0.55, 0.85, 0, 0} -- fond de carte : force des cartes aéronautiques (éteint, doux, clair) ; 3 et 4 : relief à la place (Systems/relief_carte.lua)
NOMS_FONDS = {[0] = "NO MAP", "CHART DIM", "CHART", "TERRAIN", "TOPO"} -- bouton du fond
CARTE.marques = 9 -- points marqués par les postes arrière
