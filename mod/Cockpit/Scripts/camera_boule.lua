-- Image de la boule optronique, dans l'écran des postes arrière seulement (page EO TURRET). La caméra de la VTH est à part (camera_avant.lua).
-- Deux sources : la vraie caméra du jeu, TV et infrarouge (Systems/camera_toile.lua), et le miroir ci-dessous, qui prend le relais quand elle manque.
-- Un miroir par poste, invisible, tenu par un bras du modèle du poste qui part de l'œil de l'opérateur (scripts/edm/exporter.py, connecteurs MIROIR_BOULE_n).
-- Le bras se place à l'opposé de la visée : l'œil y voit donc, en reflet, ce qui est devant la boule. Plus le bras est long, plus le champ est étroit.
CAMERA_BOULE = {
	bras	= 190,	-- mètres pour l'argument 8112 à 1
	largeur	= 2.6,	-- largeur du miroir (m)
	format	= 4 / 3,
	contrastes = {0.6, 1, 1.5, 2, 3, 4.5}, contraste_depart = 4,	-- la brume du jeu pâlit l'image : 1 = image brute
	contraste_nuit = 2,	-- image brute : un fort contraste écrase les tons sombres
	voies	= {"DAY TV", "LOW LIGHT", "IR WHITE HOT", "IR BLACK HOT"},	-- couleurs ; vert monochrome ; infrarouge du jeu, par la vraie caméra seulement (jamais imité, aucune unité dessinée)
	native	= true,	-- vraie caméra du jeu ; false : miroir seul, comme avant
	toile	= 2,	-- elle dessine dans l'image « mfd2 ». Le bloc-notes du jeu prend mfd3 (il compte à partir de 1 : son numéro 4)
	stabilisee = true,	-- horizon droit en virage, avec la vraie caméra
	sens_roulis = 1,	-- -1 si l'horizon penche deux fois plus en virage au lieu de rester droit
	oeil	= {gauche = 0, haut = 0},	-- œil par rapport à la place (EyePoint de mod/Views.lua, siège tourné vers la gauche), corrigé dans Systems/boule.lua
	proche	= 400,	-- distance depuis l'œil reflété : l'avion lui-même reste hors de l'image
}
-- images possibles à l'écran, numérotées comme MB_CAM_IMAGE (Systems/boule.lua) : les deux premières viennent du miroir, qui ne sert plus que si la vraie caméra est en panne. 0 : elle démarre.
-- gains : luminosité +1 à +3, lumière multipliée ; fond : part de rouge et de bleu ; soleil : disque opaque posé dessus (rien sur l'infrarouge)
do
	local toile, blanc, neutres = "mfd"..CAMERA_BOULE.toile, {255, 255, 255, 255}, {0.7, 0.9, 1, 1.1, 1.4, 1.8} -- la vraie caméra n'a pas la brume du miroir : contraste presque brut au départ
	CAMERA_BOULE.images = {
		{voie = 1, texture = "mirrors", teinte = blanc, fond = 1, gains = {1.5, 4, 12}, contrastes = CAMERA_BOULE.contrastes, soleil = ""},
		{voie = 2, texture = "mirrors", teinte = {20, 255, 20, 255}, fond = 0.08, gains = {3, 12, 60}, contrastes = CAMERA_BOULE.contrastes, soleil = "_v"},
		{voie = 1, texture = toile, teinte = blanc, fond = 1, gains = {1.5, 4, 12}, contrastes = neutres, soleil = ""},
		{voie = 3, texture = toile, teinte = blanc, fond = 1, gains = {1.1, 1.2, 1.3}, contrastes = neutres},
		{voie = 4, texture = toile, teinte = blanc, fond = 1, gains = {1.1, 1.2, 1.3}, contrastes = neutres},
		{voie = 2, texture = toile, teinte = {20, 255, 20, 255}, fond = 0.08, gains = {3, 12, 60}, contrastes = neutres, soleil = "_v"},
	}
	CAMERA_BOULE.native_de = {3, 6, 4, 5} -- voie donnée par la vraie caméra -> numéro d'image
end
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
