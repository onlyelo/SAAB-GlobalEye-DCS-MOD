-- Image de la boule optronique, dans l'écran des postes arrière seulement (page EO TURRET). La caméra de la VTH est à part (camera_avant.lua).
-- Une seule source : la vraie caméra du jeu, TV et infrarouge (Systems/camera_toile.lua). Sans elle, pas d'image : l'écran dit pourquoi.
CAMERA_BOULE = {
	format	= 4 / 3,
	voies	= {"DAY TV", "IR WHITE HOT", "IR BLACK HOT"},	-- couleurs ; infrarouge du jeu, jamais imité, aucune unité dessinée. Le noir chaud est la même image infrarouge, inversée
	native	= true,	-- false : caméra coupée, pas d'image
	toile	= 2,	-- elle dessine dans l'image « mfd2 ». Le bloc-notes du jeu prend mfd3 (il compte à partir de 1 : son numéro 4)
	stabilisee = true,	-- horizon droit en virage
	sens_roulis = 1,	-- -1 si l'horizon penche deux fois plus en virage au lieu de rester droit
	-- Écran = gris + pente x (image x lumière - niveau), pente négative pour le noir chaud (Ecrans/operateur.lua, vue). Réglé en jeu le 28/12/2026, de jour et de nuit.
	champs	= {60, 20, 6, 1.8, 0.8},	-- champs en degrés des boutons ZOOM - et ZOOM + de l'écran et du menu (paliers du Tigre, plus nos deux bouts) ; touches, molette et axe gardent le zoom continu
	pentes	= {0.3, 0.5, 0.8, 1.2, 2, 3.5}, contraste_depart = 4,	-- contraste 1 à 6
}
-- gris : gris moyen de l'écran, plus sombre en blanc chaud pour que les véhicules ressortent ; niveau : lumière de l'image qui tombe sur le gris moyen ; lumieres : ce que multiplient les réglages -3 à 3 ; nuit : crans de lumière ajoutés tout seuls en pleine nuit, en plus du réglage du joueur (0 = AUTO) ; voile : part de lumière retirée à l'écran en pleine nuit, quand le jeu ouvre son iris et que tout ce qui est clair sature ; rappel : part de ce voile que le joueur retire avec la lumière à +3 ; soleil : disque opaque posé dessus
do
	local tv, ir = {0.4, 0.6, 0.8, 1, 1.5, 4, 12}, {0.51, 0.64, 0.8, 1, 1.25, 1.56, 1.95}
	CAMERA_BOULE.images = { -- numérotées comme les voies (TUR_VOIE) et l'image montrée (MB_CAM_IMAGE)
		{sens = 1, gris = 0.2, niveau = 0.62, lumieres = tv, nuit = 0, voile = 0.97, rappel = 0.8, soleil = ""}, -- la nuit, une caméra de jour ne voit presque rien : il reste 3 % (méthode du Tigre, à régler en jeu). À +3, on retrouve le réglage du 28/12/2026 (lumière 3, voile 0.5)
		{sens = 1, gris = 0.12, niveau = 0.68, lumieres = ir, nuit = -0.5, voile = 0.88}, -- la nuit, le jeu donne une image infrarouge plus claire
		{sens = -1, gris = 0.25, niveau = 0.68, lumieres = ir, nuit = -1.5, voile = 0.95},
	}
end
