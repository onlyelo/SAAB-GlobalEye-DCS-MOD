-- Contre-mesures : réglages (Systems/contre_mesures.lua, Systems/mission.lua, écrans).
CONTRE_MESURES = {
	stock = 120,			-- leurres, et paillettes, au départ : comme passivCounterm dans GlobalEye_FR.lua
	bas = 30,				-- stock bas : ambre et voix
	mode_depart = 1,		-- 0 OFF, 1 MAN, 2 SEMI, 3 AUTO
	programme_depart = 3,
	-- à chaque salve : tant de leurres et de paillettes, partagés entre les deux éjecteurs ; pas : secondes d'une salve à la suivante
	programmes = {
		{nom = "FLARES", leurres = 2, paillettes = 0, salves = 4, pas = 0.5},
		{nom = "CHAFF", leurres = 0, paillettes = 2, salves = 4, pas = 0.5},
		{nom = "MIXED", leurres = 2, paillettes = 2, salves = 4, pas = 0.5},
		{nom = "HEAVY", leurres = 4, paillettes = 4, salves = 6, pas = 0.35},
		{nom = "PREVENT", leurres = 1, paillettes = 0, salves = 10, pas = 2},	-- zone à risque : un leurre toutes les deux secondes
		{nom = "CORRIDOR", leurres = 0, paillettes = 2, salves = 12, pas = 1},	-- couloir de paillettes derrière nous
	},
	auto = {repos = 5, repos_radar = 10, series = 5},	-- AUTO : secondes entre deux programmes (missile vu ; tir radar seul, encore loin), programmes au plus pour une même alerte
	proche = 5,				-- milles : menace de nature inconnue, plus près leurres, plus loin paillettes
	verrou = 0.5,			-- secondes : verrouillage plus court ignoré
	voix_verrou = 15,		-- secondes entre deux annonces « Radar lock »
	ecran = {auto = true, reste = 8},	-- page autoprotection montrée d'office (écran du bas, poste 3) ; secondes avant de rendre la page d'avant
	tenue = 2,				-- secondes : une alerte qui clignote reste une seule alerte
}
-- Détecteur de départ missile : missiles qui nous visent, donnés par GlobalEyePasserelle.lua (solo ou hôte seulement). Portée en mètres, comme un vrai détecteur.
DETECTEUR_MISSILE = {portee = 15000}
