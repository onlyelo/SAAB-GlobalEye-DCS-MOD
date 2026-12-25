-- Image de la boule optronique, dans l'écran des postes arrière seulement (page EO TURRET). La caméra de la VTH est à part (camera_avant.lua).
-- Un miroir par poste, invisible, tenu par un bras du modèle du poste qui part de l'œil de l'opérateur (scripts/edm/exporter.py, connecteurs MIROIR_BOULE_n).
-- Le bras se place à l'opposé de la visée : l'œil y voit donc, en reflet, ce qui est devant la boule. Plus le bras est long, plus le champ est étroit.
CAMERA_BOULE = {
	bras	= 190,	-- mètres pour l'argument 8112 à 1
	largeur	= 2.6,	-- largeur du miroir (m)
	format	= 4 / 3,
	contrastes = {0.6, 1, 1.5, 2, 3, 4.5}, contraste_depart = 4,	-- la brume du jeu pâlit l'image : 1 = image brute
	gains	= {{1.5, 4, 12}, {3, 12, 60}},	-- luminosité +1 à +3, par voie : lumière multipliée
	contraste_nuit = 2,	-- image brute : un fort contraste écrase les tons sombres
	voies	= {"DAY TV", "LOW LIGHT"},	-- couleurs ; vert monochrome (pas d'infrarouge : le jeu n'ouvre pas sa chaleur aux mods, et Luke ne veut pas d'unités dessinées)
	oeil	= {gauche = 0.05, haut = 0.08},	-- œil par rapport à la place (EyePoint de mod/Views.lua, siège tourné vers la gauche), corrigé dans Systems/boule.lua
	proche	= 400,	-- distance depuis l'œil reflété : l'avion lui-même reste hors de l'image
}
function CAMERA_BOULE.longueur(champ) return math.min(1, CAMERA_BOULE.largeur / (2 * math.tan(math.rad(champ) / 2)) / CAMERA_BOULE.bras) end
function CAMERA_BOULE.miroir(poste)
	return {
		connector		= "MIROIR_BOULE_"..poste,
		connector_flip	= true,
		center_point	= {0, 0, 0},
		width			= CAMERA_BOULE.largeur,
		aspect			= CAMERA_BOULE.format,
		rotation		= 0,
		use_z_correction = false,
		animation_speed	= 0,
		near_clip		= CAMERA_BOULE.proche,
		middle_clip		= 1000,
		far_clip		= 60000,
	}
end
