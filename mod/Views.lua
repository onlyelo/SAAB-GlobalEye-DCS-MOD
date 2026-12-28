-- Vues du poste. CockpitLocalPoint = œil du pilote gauche, origine du modèle du poste :
-- même point que OEIL dans scripts/edm/exporter.py et cockpit_local_point dans mainpanel_init.lua.
-- Repère du jeu : x vers l'avant, y vers le haut, z vers la droite (mètres).
local OEIL = {11.10, 0.61, -0.53}
local function vue(champ, gauche, haut, x, y, z)
	return {viewAngle = champ, hAngle = gauche, vAngle = haut, x_trans = x or 0, y_trans = y or 0, z_trans = z or 0, rollAngle = 0}
end

-- une place : œil, orientation du siège (degrés, positif à gauche), limites de tête {recul, avance, bas, haut, gauche, droite}
local function place(oeil, azimut, t)
	return {
		CockpitLocalPoint			= oeil,
		CockpitLocalPointAzimuth	= azimut,
		CameraViewAngleLimits		= {20, 120},
		CameraAngleRestriction		= {false, 90, 0.5},
		CameraAngleLimits			= {170, -85, 90},
		EyePoint					= {0.05, 0.08, 0},
		ShoulderSize				= 0.2,
		Allow360rotation			= false,
		limits_6DOF					= {x = {t[1], t[2]}, y = {t[3], t[4]}, z = {t[5], t[6]}, roll = 90},
	}
end
local PLACES = {
	-- pilote : assez de place à droite pour passer au siège du copilote ; vers l'avant, jusqu'à 25 cm des écrans, pour les lire sans zoom
	place(OEIL, 0, {-0.45, 0.62, -0.50, 0.20, -0.30, 1.26}),
	place({OEIL[1], OEIL[2], -OEIL[3]}, 0, {-0.45, 0.62, -0.50, 0.20, -1.26, 0.30}),
}
-- postes 1 et 2 : 5 cm plus près de l'écran, devant le col de l'opératrice (Systems/corps.lua, YEUX)
for i = 1, 2 do PLACES[2 + i] = place({4.22 - 1.05 * (i - 1), 0.42, -0.03}, 90, {-0.35, 0.58, -0.45, 0.25, -0.60, 0.60}) end
-- postes 3 et 4 : devant le col des hommes n° 5 et n° 4
PLACES[5] = place({2.12, 0.42, -0.10}, 90, {-0.35, 0.62, -0.45, 0.25, -0.60, 0.60})
PLACES[6] = place({1.07, 0.42, -0.06}, 90, {-0.35, 0.60, -0.45, 0.25, -0.60, 0.60})
-- poste 5 : 10 cm plus près de l'écran, l'homme n° 3 se penche davantage
PLACES[7] = place({0.02, 0.42, -0.08}, 90, {-0.35, 0.62, -0.45, 0.25, -0.60, 0.60})

ViewSettings = {
	Cockpit = PLACES,
	Chase	= {LocalPoint = {-4.0, 3.5, 0.0}, AnglesDefault = {0, 0}},
	Arcade	= {LocalPoint = {-42.0, 9.0, 0.0}, AnglesDefault = {0, -8}},
}

SnapViews = {
	[1] = {
		[1]		= vue(60,   0, -30, 0.10),					-- planche de bord
		[2]		= vue(45, -29, -47, 0.12, 0, 0.20),			-- écran de navigation (centre bas)
		[3]		= vue(70, -48, -58, -0.05, 0, 0.15),		-- pylône central
		[4]		= vue(70,  60, -40),						-- console gauche
		[5]		= vue(75, -20,  50, -0.25, -0.10, 0.20),	-- panneau du plafond
		[6]		= vue(45,  -8, -36, 0.15),					-- écran de vol gauche
		[7]		= vue(80,  90,   0),						-- hublot gauche
		[8]		= vue(80,   0,   0),						-- droit devant
		[9]		= vue(80, -90,   0),						-- côté copilote
		[10]	= vue(75,   0, -12, 0, 0, 1.06),			-- siège du copilote
		[11]	= vue(75,   0, -12),
		[12]	= vue(75,   0, -12),
		[13]	= vue(80,   0, -16),						-- vue par défaut
		[14]	= vue(75,   0,   0),						-- casque de réalité virtuelle
	},
}

-- copilote : mêmes vues, en miroir
local copilote = {}
for i, v in ipairs(SnapViews[1]) do copilote[i] = {viewAngle = v.viewAngle, hAngle = -v.hAngle, vAngle = v.vAngle, x_trans = v.x_trans, y_trans = v.y_trans, z_trans = -v.z_trans, rollAngle = 0} end
copilote[2] = vue(45, 29, -47, 0.12, 0, -0.20)
SnapViews[2] = copilote
-- opérateurs : écran, touches de la console, radios, panneau du haut
for i = 3, 7 do
	SnapViews[i] = {
		vue(45, 0, -10, 0.15), vue(45, 0, -38, 0.10), vue(50, -30, -30, 0.05), vue(50, 30, -30, 0.05), vue(60, 0, 25), vue(35, 0, -10, 0.25), vue(80, 90, -5),
		vue(75, 0, -10), vue(80, -90, -5), vue(75, 0, -16), vue(75, 0, -16), vue(75, 0, -16), vue(75, 0, -16), vue(75, 0, 0),
	}
end
