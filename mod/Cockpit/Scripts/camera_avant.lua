-- Caméra avant de la VTH (capteur noir sous le pare-brise) : image des rétroviseurs du jeu, teintée en vert.
-- Le jeu calcule un vrai reflet, vu de l'œil du pilote. Un miroir incliné à 45 degrés, HAUT mètres au-dessus de l'œil, renvoie la vue vers l'avant,
-- comme un périscope. Allumée ou éteinte par la commande du jeu 1625 (T_CAMERA) ; S_CAMERA (Systems/touches.lua) suit son état.
CAMERA = true
CAMERA_OPAQUE = 130 -- 0 à 255 : le paysage reste visible derrière
local HAUT = 3
CAMERA_BORDS = {g = -0.48, d = 0.48, b = -0.32, h = 0.28} -- partie montrée : tangentes des angles, depuis l'axe de l'avion
local C = CAMERA_BORDS
local demi_l = C.d * HAUT / (1 - C.h)
local bas, haut = C.b * HAUT / (1 - C.b), C.h * HAUT / (1 - C.h) -- miroir recentré sur ce qu'on montre : image plus fine
local centre, demi_h = (bas + haut) / 2, math.sqrt(2) * (haut - bas) / 2
-- où lire l'image (0 à 1) pour une direction : x vers la droite, y vers le haut (tangentes)
function camera_uv(x, y)
	local t = HAUT / (1 - y)
	return 0.5 - t * x / (2 * demi_l), 0.5 - math.sqrt(2) * (t * y - centre) / (2 * demi_h)
end
CAMERA_MIROIR = {
	center_point	= {centre, HAUT + centre, 0},
	width			= 2 * demi_l,
	aspect			= demi_l / demi_h,
	rotation_z		= math.rad(-135),
	rotation_y		= 0,
	use_z_correction = false,
	animation_speed	= 2.0,
	near_clip		= 0.5,
	middle_clip		= 10,
	far_clip		= 60000,
}
