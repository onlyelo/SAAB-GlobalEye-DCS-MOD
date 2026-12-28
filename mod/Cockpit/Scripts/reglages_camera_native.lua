-- Réglages de la vraie caméra (Systems/camera_native.lua, bin/GlobalEyeCamera.dll). Mode d'emploi : docs/CAMERA_NATIVE.md.
-- Pour tout couper sans rien modifier : créer un fichier vide « camera_native.off » dans le dossier du mod installé.
CAMERA_NATIVE = {
	palier	= 4,	-- 0 rien ; 1 vérifications seules ; 2 création de la caméra ; 3 image TV ; 4 infrarouge en plus
	version	= "2.9.34.31370",	-- version du jeu contrôlée ; une autre version : la caméra reste coupée et le miroir reprend
	-- Genre d'écran donné au jeu. Le jeu n'en publie pas la liste : 0 = pas encore connu, le palier 3 montre alors chaque genre possible l'un après l'autre, numéro affiché.
	ecran_tv	= 1,	-- vu en jeu le 28/12/2026 : 1 image normale en couleurs ; 3 noire ; 4 quadrillage de carte
	ecran_ir_noir	= 0,	-- infrarouge « chaud en noir » : 0 = pas connu, voie refusée. Le « chaud en blanc » est demandé au jeu.
	essai_s	= 8,	-- secondes par genre essayé
	boule	= {10.12, -1.644, 0},	-- la boule sous l'avion (x avant, y haut, z droite, mètres) : pièce EO_AZIMUT du modèle
	oeil	= {11.10, 0.61, -0.53},	-- œil du pilote, origine du modèle du poste
	vth	= {[0] = {13.43, 0.09, 0}, {13.43, 0.09, 0}},	-- caméra avant de la VTH : dans l'optique noire du nez (pièce EVS_VITRE). Près du sol, l'image paraît un peu plus basse que le paysage ; à l'œil du pilote : {11.10, 0.61, -0.53} et {11.10, 0.61, 0.53}
	vth_proche = 1,	-- mètres ; à l'œil du pilote : 4.5, pour laisser la cabine et le nez hors de son image
	avance	= 1,	-- images du jeu : la place donnée par le jeu a une image de retard (1,3 m à 220 m/s) ; sans cela, le nez revient dans la VTH. Relu à chaque allumage de la caméra
	format	= 4 / 3,	-- largeur / hauteur de la toile (device_init.lua)
	proche	= 4.5,	-- mètres, en vol : rien n'est dessiné plus près. L'antenne et le dessous du nez vont jusqu'à 4,3 m devant la boule
	proche_sol = 0.7,	-- roues au sol : la piste est à moins de 2 m sous la boule, on garde donc aussi l'antenne et la jambe avant
	loin	= 150000,	-- ni plus loin
}
