-- Caméra avant des deux VTH (capteur noir sous le pare-brise) : vraie caméra du jeu, infrarouge et fixe dans l'axe de l'avion (Systems/camera_toile.lua), teintée en vert.
-- L'image est dessinée à l'infini, comme les symboles : elle reste posée sur le paysage. Allumée par SEE THRU, S_CAMERA et S_CAMERA_D (Systems/eclairage.lua).
CAMERA_AVANT = {
	native	= true, -- false : caméra coupée, pas d'image
	toile	= 1, -- elle dessine dans l'image « mfd1 » ; la boule a « mfd2 »
	voie	= "IR_CHAUD_BLANC", -- ou "TV"
	calage	= {x = 0, y = 0}, -- retouche en jeu, en milliradians : image vers la droite, vers le haut
	seuil	= 0.45, seuil_nuit = 0.86, -- lumière de l'image rendue noire, le jour et la nuit : plus haut, plus de contraste
	eclat	= 0.4, eclat_nuit = 0.13, -- lumière du verre, molette SEE THRU BRT à fond, le jour et la nuit : le jeu ouvre son iris dans le noir, un verre réglé pour le jour y aveugle
}
CAMERA_BORDS = {g = -0.205, d = 0.205, b = -0.215, h = 0.125} -- partie montrée : tangentes des angles, depuis l'axe de l'avion ; entre les deux rubans de la VTH
local DEMI = 0.29 -- demi-largeur filmée (tangente) : image 4:3, sa hauteur (0,2175) doit couvrir la partie montrée
CAMERA_AVANT.champ = 2 * math.deg(math.atan(DEMI)) -- degrés, en largeur
-- où lire l'image (0 à 1) pour une direction : x vers la droite, y vers le haut (tangentes)
function camera_uv(x, y)
	return 0.5 + (x - CAMERA_AVANT.calage.x / 1000) / (2 * DEMI), 0.5 - (y - CAMERA_AVANT.calage.y / 1000) * 4 / 3 / (2 * DEMI)
end
