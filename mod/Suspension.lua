-- Train d'atterrissage pour le modèle de vol : jambe avant, gauche, droite (même ordre dans efm/src/dcs.cpp).
-- Longueurs en mètres, forces en newtons. Masse de calcul : 36 t, dont 8 % sur la roue avant.
local POIDS = 36000 * 9.81
local function jambe(t)
	return {
		mass = t.masse, damage_element = t.piece, collision_shell_name = t.forme, -- forme de la roue dans GlobalEye_FR_collision.edm (indispensable : c'est elle qui touche le sol)
		wheel_axle_offset = 0, moment_of_inertia = t.jambe,
		self_attitude = false, yaw_limit = t.braquage or 0, damper_coeff = 100, moment_limit = t.braquage and 4000 or nil,
		amortizer_min_length = 0, amortizer_max_length = t.course, amortizer_basic_length = t.course, amortizer_reduce_length = t.course,
		amortizer_spring_force_factor = t.ressort, amortizer_spring_force_factor_rate = 3, amortizer_static_force = t.charge * 1.45,
		amortizer_direct_damper_force_factor = t.frottement, amortizer_back_damper_force_factor = t.frottement * 1.3,
		allowable_hard_contact_length = t.course + 0.05,
		wheel_radius = t.rayon, wheel_moment_of_inertia = t.inertie,
		wheel_static_friction_factor = 0.80, wheel_glide_friction_factor = 0.45, wheel_side_friction_factor = t.lateral, wheel_roll_friction_factor = 0.012,
		wheel_brake_moment_max = t.frein or 0, wheel_kz_factor = 0.3, noise_k = 0.15, wheel_damage_force_factor = 450, wheel_damage_speed = 115,
		anti_skid_installed = t.frein ~= nil, anti_skid_improved = t.frein ~= nil, anti_skid_gain = 200,
		arg_post = t.post, arg_amortizer = t.amortisseur, arg_wheel_rotation = t.rotation, arg_wheel_yaw = t.braquage and 2 or -1, arg_wheel_damage = t.degat,
	}
end
local function principal(forme, piece, post, amortisseur, rotation, degat)
	return jambe({forme = forme, masse = 350, jambe = {120, 15, 120}, piece = piece, course = 0.218, charge = POIDS * 0.46, ressort = 3.0e7, frottement = 2.0e5, rayon = 0.43, inertie = 9, lateral = 0.75, frein = 58000,
		post = post, amortisseur = amortisseur, rotation = rotation, degat = degat})
end
suspension = {
	jambe({forme = "WHEEL_F", masse = 110, jambe = {30, 3, 30}, piece = 83, course = 0.18, charge = POIDS * 0.08, ressort = 7.0e6, frottement = 3.5e4, rayon = 0.27, inertie = 1.2, lateral = 0.85, braquage = math.rad(75),
		post = 0, amortisseur = 1, rotation = 101, degat = 135}),
	principal("WHEEL_L", 84, 5, 6, 103, 136),
	principal("WHEEL_R", 85, 3, 4, 102, 137),
}
