-- Mise en page de la page de navigation, partagée par le calcul (Systems/navigation.lua) et le dessin (Ecrans/navigation.lua).
-- Mètres sur la dalle, zéro au centre de l'écran, x vers la droite, y vers le haut. Dalle : 0,307 x 0,230 m.
DALLE = {l = 0.1535, h = 0.115}
CARTE = {
	x1 = -0.1515, x2 = 0.0680, y1 = -0.1130, y2 = 0.0930, -- cadre de la carte
	x = -0.0418, y = -0.0620, rayon = 0.1250,             -- avion et cercle de portée
	points = 12,
}
PORTEES = {10, 20, 40, 80, 160, 320}
FONDS_NAV = {[0] = 0, 0.30, 0.45} -- fond de carte : force de l'image (éteint, doux, clair)
CARTE.marques = 9 -- points marqués par les postes arrière
