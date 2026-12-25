-- Caméra avant (capteur noir sous le pare-brise), essayée avec l'image d'un rétroviseur du jeu, tourné vers l'avant.
-- CAMERA : 0 coupée, 1 mire de réglage (une vignette par nom d'image possible). Dépend de l'option « miroirs » de DCS.
CAMERA = 0
CAMERA_IMAGES = {"mirrors", "mirrors0", "mirrors1", "mirrors2", "render_target_0", "render_target_1", "render_target_2", "mfd0"}
CAMERA_MIROIR = {
	center_point	= {1.9, -0.45, 0.53}, -- devant le pare-brise, depuis l'œil du pilote
	width			= 1.0,
	aspect			= 1.75,
	rotation_z		= 0,
	rotation_y		= math.pi,
	use_z_correction = false,
	animation_speed	= 2.0,
	near_clip		= 0.5,
	middle_clip		= 10,
	far_clip		= 60000,
}
