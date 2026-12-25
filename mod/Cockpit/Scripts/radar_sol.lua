-- Image radar du sol : réglages communs à l'ordre (Systems/mission.lua), au calcul (Systems/radar_sol.lua) et au dessin (Ecrans/operateur.lua).
-- L'image est écrite comme un texte : chaque lettre = deux points de 8 nuances (outils/radar_sol/police.mjs fabrique la police).
RADAR_IMAGE = {
	points = 160, niveaux = 8,             -- points par côté (pair), nuances
	largeurs = {40, 20, 10, 5, 2.5, 1.25}, -- côté de la zone, en milles marins
	durees = {5, 5, 6, 8, 10, 12},         -- secondes : plus c'est fin, plus c'est long
	largeur_depart = 3,
	portee = 150000,                       -- mètres, jusqu'au centre de la zone
	aveugle = 8,                           -- degrés de part et d'autre de la route : l'avion n'y défile pas assez pour former l'image
	rasant = 60,                           -- degrés : plus à la verticale que ça, pas d'image
	echos = 40,                            -- véhicules et navires au plus
	immobile = 1.5,                        -- m/s : un véhicule qui roule est flou, il disparaît de l'image (la carte le montre)
}
RADAR_IMAGE.lettres = {42, 43} -- lettres permises : ni chiffre ni signe spécial (un texte tout en chiffres deviendrait un nombre ; l'accolade ne s'affiche pas)
for c = 58, 122 do if c ~= 59 and c ~= 92 and c ~= 96 then table.insert(RADAR_IMAGE.lettres, c) end end
function RADAR_IMAGE.police()
	local chars = {}
	for k, c in ipairs(RADAR_IMAGE.lettres) do chars[k] = {c, 32, 16} end
	return {texture = LockOn_Options.script_path.."../Textures/radar_sol.tga", size = {8, 8}, resolution = {512, 512}, default = {32, 16}, chars = chars}
end
