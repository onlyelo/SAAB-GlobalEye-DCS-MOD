-- Carte du relief en couleurs, à plat et en perspective : réglages communs au calcul (Systems/relief_carte.lua) et au dessin (Ecrans/relief_dessin.lua).
-- Une image est écrite comme un texte : chaque lettre est un point de couleur (outils/relief/police.mjs fabrique les deux polices : hauteur par rapport à l'avion, et altitude).
RELIEF_CARTE = {
	actif = true,                                    -- carte vue de dessus ; false : ni calcul ni dessin du relief
	vue_3d = false,                                  -- fond 3D de l'horizon et page TERRAIN. Coupé le 29/12/2026 (plantages à deux, cause cherchée) ; true pour le remettre
	pas = 0.307 / 1360 * 5,                          -- côté d'un point sur la dalle (mètres) : 5 pixels
	colonnes = 282, rangees = 204,                   -- carte à plat, cap en haut
	gauche = -0.0418 + 0.1592, haut = 0.1079 + 0.0620, -- de l'avion au bord gauche et au bord haut de l'image (mètres sur la dalle) ; l'avion est à CARTE.x, CARTE.y
	loin = 160, portees_gardees = 6, portee_max = 320, -- à partir de cette portée (milles), une case de sol par point ; portées gardées en mémoire (toutes) ; la plus grande
	rose = 84,                                       -- rangées de l'image réduite de moitié, pour la rose de l'écran de vol
	-- fond de l'horizon artificiel (Ecrans/pfd.lua) : vu de l'avion, à l'échelle de tangage, 15 pixels par degré dans les deux sens
	vue_pas = 8, vue_c = 248, vue_r = 104, horizon = 24, focale = math.deg(15) / 8, vue_loin = 75000, -- (plus loin, le jeu doit charger le sol : 3 s de saccades, mesuré) côté d'un point (pixels), points, rangées au-dessus de l'horizon, points par radian, distance (mètres)
	budget = 0.0025, budget_vif = 0.006, repos_vue = 0.05, -- secondes de calcul au plus à chaque pas ; première image puis image fine ; attente entre deux vues en perspective
	-- rang des couleurs : 0 vide, 1 à 3 eau, puis familles de nuances
	nuances = {12, 5},                               -- nuances par famille : hauteur par rapport à l'avion, altitude
	seuils = {610, 0, -305, -610},                   -- mètres au-dessus de l'avion : rouge, orange, jaune, vert ; plus bas, sombre
	paliers = {0, 100, 250, 500, 800, 1200, 1600, 2000, 2500, 3000, 3800, 4800}, -- altitudes de la carte topographique (mètres)
}
RELIEF_CARTE.lettres = {42, 43} -- mêmes lettres permises que l'image radar (radar_sol.lua)
for c = 58, 122 do if c ~= 59 and c ~= 92 and c ~= 96 then table.insert(RELIEF_CARTE.lettres, c) end end
function RELIEF_CARTE.police(m)
	local chars = {}
	for k, c in ipairs(RELIEF_CARTE.lettres) do chars[k] = {c, 16, 16} end
	return {texture = LockOn_Options.script_path.."../Textures/relief_"..m..".tga", size = {8, 8}, resolution = {512, 512}, default = {16, 16}, chars = chars}
end
