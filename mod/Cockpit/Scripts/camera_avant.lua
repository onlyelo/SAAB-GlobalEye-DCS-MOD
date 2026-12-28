-- Caméra avant des deux VTH (capteur noir sous le pare-brise) : image des rétroviseurs du jeu, teintée en vert.
-- Le jeu calcule un vrai reflet. Un miroir droit, face à l'avant, RECUL mètres derrière l'œil, montre donc ce qui est devant :
-- même axe et même hauteur que l'œil, comme si on regardait depuis 2 x RECUL mètres plus en arrière.
-- Il est tenu par un repère du modèle du poste (MIROIR_VTH_G et _D, scripts/edm/exporter.py), comme les miroirs des postes arrière, déjà réglés en jeu.
-- Le cadre du jeu est toujours centré sur la ligne œil -> centre du miroir (mesuré sur captures) : on garde ce centre sur l'axe de l'avion, sans recadrage.
-- L'œil du reflet est CockpitLocalPoint (mod/Views.lua), il ne suit pas la tête. L'image est dessinée à l'infini, comme les symboles : elle reste posée sur le paysage.
-- Allumée ou éteinte par la commande du jeu 1625 (Systems/boule.lua), selon S_CAMERA et S_CAMERA_D (Systems/eclairage.lua).
-- Deux sources : la vraie caméra du jeu, infrarouge et fixe dans l'axe de l'avion (Systems/camera_toile.lua), et le miroir décrit ci-dessus, qui prend le relais quand elle manque.
CAMERA = true
CAMERA_AVANT = {
	native	= true, -- vraie caméra du jeu ; false : miroir seul, comme avant
	toile	= 1, -- elle dessine dans l'image « mfd1 » ; la boule a « mfd2 »
	voie	= "IR_CHAUD_BLANC", -- ou "TV", une fois ecran_tv connu (reglages_camera_native.lua)
	calage	= {x = 0, y = 0}, -- retouche en jeu, en milliradians : image vers la droite, vers le haut
}
CAMERA_BORDS = {g = -0.48, d = 0.48, b = -0.32, h = 0.32} -- partie montrée : tangentes des angles, depuis l'axe de l'avion ; symétrique
local RECUL = 3 -- plus grand : moins sensible à la place de l'œil, mais le sol tout proche se décale. Refaire l'export du poste s'il change.
local NEZ = 4.5 -- mètres de l'œil au bout du nez, avec une marge : l'avion lui-même reste hors de l'image
local CALAGE = {x = 0, y = 0} -- retouche en jeu, en milliradians : image vers la droite, vers le haut
local C = CAMERA_BORDS
-- où lire l'image (0 à 1) pour une direction : x vers la droite, y vers le haut (tangentes)
function camera_uv(x, y)
	return 0.5 + (x - CALAGE.x / 1000) / (2 * C.d), 0.5 - (y - CALAGE.y / 1000) / (2 * C.h)
end
-- la même chose pour la vraie caméra : image 4:3, aussi large que la partie montrée
CAMERA_AVANT.champ = 2 * math.deg(math.atan(C.d)) -- degrés, en largeur
function camera_uv_native(x, y)
	return 0.5 + (x - CAMERA_AVANT.calage.x / 1000) / (2 * C.d), 0.5 - (y - CAMERA_AVANT.calage.y / 1000) * 4 / 3 / (2 * C.d)
end
function CAMERA_MIROIR(cote)
	return {
		connector		= "MIROIR_VTH_"..cote,
		connector_flip	= true,
		center_point	= {0, 0, 0},
		width			= 2 * C.d * RECUL,
		aspect			= C.d / C.h,
		rotation		= 0,
		use_z_correction = false,
		animation_speed	= 0,
		near_clip		= 2 * RECUL + NEZ,
		middle_clip		= 100,
		far_clip		= 60000,
	}
end
