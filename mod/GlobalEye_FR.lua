-- Fiche de l'avion. Repère du jeu : x vers l'avant, y vers le haut, z vers la droite (mètres).
-- Positions mesurées sur le modèle 3D ; modèle de vol simple, provisoire (l'EFM le remplacera).
local BANDES_RADIO = {{min = 118.0, max = 136.975, modulation = MODULATION_AM}, {min = 225.0, max = 399.975, modulation = MODULATION_AM}}
local function canaux(l, relie) -- canaux proposés par l'éditeur de mission (MHz) ; relie : le premier suit la fréquence du groupe
	local c = {}
	for i, f in ipairs(l) do c[i] = {name = _("Channel "..i), default = f, modulation = _("AM"), connect = relie and i == 1 or nil} end
	return c
end
local function pannes(l) -- liste choisie par le créateur de mission (heure, durée, probabilité)
	local r = {}
	for i, p in ipairs(l) do r[i] = {id = p[1], label = _(p[2]), enable = false, hh = 0, mm = 0, mmint = 1, prob = 100} end
	return r
end
local avion = {
	Name			= "GlobalEye_FR",
	DisplayName		= _("GlobalEye France"),
	Rate			= 100,
	HumanCockpit	= true,

	Shape			= "GlobalEye_FR",
	shape_table_data = {
		{
			file = "GlobalEye_FR", username = "GlobalEye_FR", desrt = "GlobalEye_FR_epave",
			life = 20, vis = 3, fire = {300, 3},
			index = WSTYPE_PLACEHOLDER, classname = "lLandPlane", positioning = "BYNORMAL",
		},
		{name = "GlobalEye_FR_epave", file = "GlobalEye_FR_epave", fire = {240, 2}}, -- épave brûlée au sol
	},
	mapclasskey		= "P0091000056",
	attribute		= {wsType_Air, wsType_Airplane, wsType_Cruiser, WSTYPE_PLACEHOLDER, "AWACS", "Datalink", "Link16"},
	Categories		= {"{D2BC159C-5B7D-40cf-92CD-44DF3E99FAA9}", "AWACS"},
	country_of_origin = "FRA",

	length = 30.5, height = 8.3, wing_span = 28.7, wing_area = 95.0,
	wing_tip_pos	= {-6.3, -0.5, 14.3},

	-- train : contact au sol, amortisseur détendu
	nose_gear_pos	= {12.02, -2.88, 0.0},
	main_gear_pos	= {-1.223, -2.891, 1.846},
	nose_gear_wheel_diameter = 0.54,
	main_gear_wheel_diameter = 0.86,
	nose_gear_amortizer_direct_stroke			= 0.0,
	nose_gear_amortizer_reversal_stroke			= -0.18,
	nose_gear_amortizer_normal_weight_stroke	= -0.13,
	main_gear_amortizer_direct_stroke			= 0.0,
	main_gear_amortizer_reversal_stroke			= -0.218,
	main_gear_amortizer_normal_weight_stroke	= -0.156,
	tand_gear_max	= 0.577,

	M_empty = 26000, M_nominal = 36000, M_max = 45132, M_fuel_max = 19000,
	H_max = 15545, range = 12000, average_fuel_consumption = 0.45,
	V_opt = 230, V_take_off = 70, V_land = 64, CAS_min = 58,
	V_max_sea_level = 170, V_max_h = 236, Mach_max = 0.80, Vy_max = 18,
	Ny_min = 0.0, Ny_max = 2.5, Ny_max_e = 2.0, bank_angle_max = 35, AOA_take_off = 0.14,
	flaps_maneuver = 0.5,
	thrust_sum_max = 13700, thrust_sum_ab = 13700, engines_count = 2,
	has_afteburner = false, has_speedbrake = true, has_differential_stabilizer = false,
	tanker_type = 0, is_tanker = false, brakeshute_name = 0, stores_number = 0, singleInFlight = true,
	detection_range_max = 0, radar_can_see_ground = false,
	RCS = 40, IR_emission_coeff = 0.8, IR_emission_coeff_ab = 0,

	engines_nozzles = {
		{pos = {-8.3, 0.40, -2.35}, elevation = 0, diameter = 0.9, exhaust_length_ab = 0, exhaust_length_ab_K = 0, smokiness_level = 0.02},
		{pos = {-8.3, 0.40,  2.35}, elevation = 0, diameter = 0.9, exhaust_length_ab = 0, exhaust_length_ab_K = 0, smokiness_level = 0.02},
	},
	-- 7 places jouables : pilote, copilote, 5 opérateurs dos à la porte droite, de l'avant vers l'arrière
	crew_members = {
		{role = "pilot", role_display_name = _("Pilote"), can_be_playable = true, pilot_name = 0, ejection_seat_name = 0, drop_canopy_name = 0, canopy_arg = 38, pos = {11.4, 0.2, -0.55}},
		{role = "copilot", role_display_name = _("Copilote"), can_be_playable = true, pilot_name = 0, ejection_seat_name = 0, drop_canopy_name = 0, canopy_arg = 38, pos = {11.4, 0.2, 0.55}},
		{role = "gunner", role_display_name = _("Opérateur 1 : radar air"), can_be_playable = true, pilot_name = 0, ejection_seat_name = 0, drop_canopy_name = 0, canopy_arg = 38, pos = {4.20, 0.0, 0.0}},
		{role = "gunner", role_display_name = _("Opérateur 2 : radar surface"), can_be_playable = true, pilot_name = 0, ejection_seat_name = 0, drop_canopy_name = 0, canopy_arg = 38, pos = {3.15, 0.0, 0.0}},
		{role = "gunner", role_display_name = _("Opérateur 3 : ESM, contre-mesures"), can_be_playable = true, pilot_name = 0, ejection_seat_name = 0, drop_canopy_name = 0, canopy_arg = 38, pos = {2.10, 0.0, 0.0}},
		{role = "gunner", role_display_name = _("Opérateur 4 : caméra"), can_be_playable = true, pilot_name = 0, ejection_seat_name = 0, drop_canopy_name = 0, canopy_arg = 38, pos = {1.05, 0.0, 0.0}},
		{role = "gunner", role_display_name = _("Opérateur 5 : Liaison 16"), can_be_playable = true, pilot_name = 0, ejection_seat_name = 0, drop_canopy_name = 0, canopy_arg = 38, pos = {0.00, 0.0, 0.0}},
	},
	fires_pos = {
		{0.0, 0.6, 0.0}, {1.0, -0.9, 3.0}, {1.0, -0.9, -3.0}, {-1.5, -0.9, 6.0}, {-1.5, -0.9, -6.0},
		{-3.0, -0.8, 9.0}, {-3.0, -0.8, -9.0}, {-8.2, 0.4, 2.35}, {-8.2, 0.4, -2.35}, {-6.0, 1.0, 2.35}, {-6.0, 1.0, -2.35},
	},

	CanopyGeometry	= makeAirplaneCanopyGeometry(LOOK_AVERAGE, LOOK_BAD, LOOK_BAD),
	Sensors			= {RWR = "Abstract RWR"}, -- radar : voir docs/SYSTEMES.md
	-- leurres et paillettes : mêmes nombres que reglages_contre_mesures.lua ; éjecteurs mesurés sur LANCE_LEURRES_D et _G du modèle (axe avant, haut, droite)
	passivCounterm	= {CMDS_Edit = true, SingleChargeTotal = 240, chaff = {default = 120, increment = 30, chargeSz = 1}, flare = {default = 120, increment = 30, chargeSz = 1}},
	chaff_flare_dispenser = {{dir = {-0.23, -0.78, 0.58}, pos = {-4.04, -1.49, 1.36}}, {dir = {-0.23, -0.78, -0.58}, pos = {-4.04, -1.49, -1.36}}},
	Countermeasures	= {ECM = "AN/ALQ-165", DISPENSER = "AN/ALE-47"},
	HumanRadio		= {frequency = 251.0, editable = true, minFrequency = 118.0, maxFrequency = 399.975, rangeFrequency = BANDES_RADIO, modulation = MODULATION_AM},
	panelRadio		= { -- mêmes canaux que Cockpit/Scripts/Radios/reglages_radio.lua
		{name = _("COM 1"), range = BANDES_RADIO, channels = canaux({124.0, 118.1, 119.7, 120.5, 122.1, 125.0, 127.5, 130.0, 133.0, 136.0})},
		{name = _("COM 2"), range = BANDES_RADIO, channels = canaux({251.0, 225.5, 243.0, 252.0, 254.0, 256.0, 260.0, 270.0, 280.0, 305.0}, true)},
	},
	Pylons			= {},
	Tasks			= {aircraft_task(AWACS), aircraft_task(Reconnaissance)},
	DefaultTask		= aircraft_task(AWACS),
	-- pannes choisies dans l'éditeur de mission : mêmes noms que panne() dans efm/src/systeme.h
	Failures		= pannes({
		{"moteur_g", "Moteur gauche"}, {"moteur_d", "Moteur droit"}, {"feu_g", "Feu moteur gauche"}, {"feu_d", "Feu moteur droit"},
		{"gen_1", "Générateur 1"}, {"gen_2", "Générateur 2"}, {"gen_3", "Générateur 3"}, {"gen_4", "Générateur 4"}, {"apu", "Groupe auxiliaire"},
		{"hyd_1", "Fuite hydraulique 1"}, {"hyd_2", "Fuite hydraulique 2"}, {"hyd_3", "Fuite hydraulique 3"}, {"carburant", "Fuite de carburant"},
		{"volets", "Volets bloqués"}, {"train", "Train principal gauche bloqué"},
		{"irs_1", "Centrale à inertie 1"}, {"irs_2", "Centrale à inertie 2"}, {"irs_3", "Centrale à inertie 3"}, {"adc_1", "Données air 1"}, {"adc_2", "Données air 2"},
	}),
	lights_data		= GLOBALEYE_LUMIERES,

	-- dégâts : mêmes noms que les pièces de GlobalEye_FR_collision.edm ; args : numéros posés sur le modèle par scripts/edm/degats.py
	-- droppable : la pièce disparaît du modèle à 1 ; deps_cells : tout ce qui part avec elle
	Damage = verbose_to_dmg_properties({
		["NOSE_CENTER"]			= {critical_damage = 5, args = {146}, droppable = false},
		["COCKPIT"]				= {critical_damage = 10, args = {65}, droppable = false},
		["FUSELAGE_CENTER_F"]	= {critical_damage = 20, args = {154}, droppable = false},
		["FUSELAGE_CENTER_T"]	= {critical_damage = 25, args = {153}, droppable = false},
		["FUSELAGE_BOTTOM"]		= {critical_damage = 10, args = {152}, droppable = false},
		["TAIL_F"]				= {critical_damage = 15, args = {158}, droppable = false},
		["TAIL_T"]				= {critical_damage = 10, args = {81}, droppable = false},
		["RADAR"]				= {critical_damage = 5, args = {151}, droppable = false},
		["FIN_L_CENTER"]		= {critical_damage = 10, args = {243}, droppable = false, deps_cells = {"FIN_L_TOP", "RUDDER", "STABILIZER_L_IN", "STABILIZER_L_OUT", "ELEVATOR_L", "STABILIZER_R_IN", "STABILIZER_R_OUT", "ELEVATOR_R"}},
		["FIN_L_TOP"]			= {critical_damage = 8, args = {242}, droppable = true, deps_cells = {"RUDDER", "STABILIZER_L_IN", "STABILIZER_L_OUT", "ELEVATOR_L", "STABILIZER_R_IN", "STABILIZER_R_OUT", "ELEVATOR_R"}},
		["RUDDER"]				= {critical_damage = 3, args = {247}, droppable = true},
		["WING_L_IN"]			= {critical_damage = 20, args = {225}, droppable = false, deps_cells = {"WING_L_CENTER", "WING_L_OUT", "FLAP_L_IN", "FLAP_L_OUT", "AILERON_L"}},
		["WING_R_IN"]			= {critical_damage = 20, args = {215}, droppable = false, deps_cells = {"WING_R_CENTER", "WING_R_OUT", "FLAP_R_IN", "FLAP_R_OUT", "AILERON_R"}},
		["WING_L_CENTER"]		= {critical_damage = 12, args = {224}, droppable = false, deps_cells = {"WING_L_OUT", "FLAP_L_OUT", "AILERON_L"}},
		["WING_R_CENTER"]		= {critical_damage = 12, args = {214}, droppable = false, deps_cells = {"WING_R_OUT", "FLAP_R_OUT", "AILERON_R"}},
		["WING_L_OUT"]			= {critical_damage = 7, args = {223}, droppable = true, droppable_shape = "GlobalEye_FR_bout_aile_G", deps_cells = {"AILERON_L"}},
		["WING_R_OUT"]			= {critical_damage = 7, args = {213}, droppable = true, droppable_shape = "GlobalEye_FR_bout_aile_D", deps_cells = {"AILERON_R"}},
		["FLAP_L_IN"]			= {critical_damage = 3, args = {227}, droppable = true},
		["FLAP_R_IN"]			= {critical_damage = 3, args = {217}, droppable = true},
		["FLAP_L_OUT"]			= {critical_damage = 3, args = {229}, droppable = true},
		["FLAP_R_OUT"]			= {critical_damage = 3, args = {219}, droppable = true},
		["AILERON_L"]			= {critical_damage = 3, args = {226}, droppable = true},
		["AILERON_R"]			= {critical_damage = 3, args = {216}, droppable = true},
		["STABILIZER_L_IN"]		= {critical_damage = 6, args = {236}, droppable = true, deps_cells = {"STABILIZER_L_OUT", "ELEVATOR_L"}},
		["STABILIZER_R_IN"]		= {critical_damage = 6, args = {234}, droppable = true, deps_cells = {"STABILIZER_R_OUT", "ELEVATOR_R"}},
		["STABILIZER_L_OUT"]	= {critical_damage = 4, args = {235}, droppable = true, deps_cells = {"ELEVATOR_L"}},
		["STABILIZER_R_OUT"]	= {critical_damage = 4, args = {233}, droppable = true, deps_cells = {"ELEVATOR_R"}},
		["ELEVATOR_L"]			= {critical_damage = 3, args = {240}, droppable = true},
		["ELEVATOR_R"]			= {critical_damage = 3, args = {238}, droppable = true},
		["WHEEL_F"]				= {critical_damage = 4, args = {134}, droppable = false},
		["WHEEL_L"]				= {critical_damage = 6, args = {136}, droppable = false},
		["WHEEL_R"]				= {critical_damage = 6, args = {135}, droppable = false},
		["ENGINE_L"]			= {critical_damage = 5, args = {167}, droppable = false},
		["ENGINE_R"]			= {critical_damage = 5, args = {161}, droppable = false},
	}, {["Line_MAIN"] = 82, ["Line_WING_L"] = 35, ["Line_WING_R"] = 36, ["Line_STABIL_L"] = 47, ["Line_STABIL_R"] = 48, ["Line_ENGINE_L"] = 11, ["Line_ENGINE_R"] = 12}), -- lignes de contact : cellule touchée

	SFM_Data = {
		aerodynamics = {
			Cy0 = 0.1, Mzalfa = 5.0, Mzalfadt = 1.0, kjx = 2.6, kjz = 0.00125, Czbe = -0.013,
			cx_gear = 0.020, cx_flap = 0.05, cy_flap = 0.9, cx_brk = 0.04,
			table_data = { -- Mach, Cx0, Cya, B, B4, Omxmax, Aldop, Cymax
				{0.0,  0.022, 0.100, 0.044, 0.00, 0.5, 15, 1.4},
				{0.2,  0.022, 0.100, 0.044, 0.00, 1.0, 15, 1.4},
				{0.4,  0.022, 0.102, 0.044, 0.00, 1.2, 14, 1.4},
				{0.6,  0.022, 0.106, 0.045, 0.01, 1.2, 12, 1.3},
				{0.7,  0.023, 0.110, 0.047, 0.02, 1.0, 10, 1.1},
				{0.8,  0.025, 0.112, 0.052, 0.04, 0.8,  8, 0.9},
				{0.85, 0.028, 0.112, 0.060, 0.08, 0.7,  7, 0.8},
				{0.9,  0.045, 0.108, 0.090, 0.20, 0.5,  5, 0.6},
				{1.0,  0.080, 0.090, 0.200, 0.50, 0.3,  4, 0.4},
			},
		},
		engine = {
			Nmg = 60, MinRUD = 0, MaxRUD = 1, MaksRUD = 1, ForsRUD = 1, typeng = 4,
			hMaxEng = 16, dcx_eng = 0.008, cemax = 0.6, cefor = 0.6, dpdh_m = 3000, dpdh_f = 3000,
			table_data = { -- Mach, poussée totale (N)
				{0.0, 134500, 134500}, {0.2, 121000, 121000}, {0.4, 108000, 108000}, {0.6, 98000, 98000},
				{0.7,  94000,  94000}, {0.8,  90000,  90000}, {0.9,  86000,  86000}, {1.0, 80000, 80000},
			},
		},
	},
}
add_aircraft(avion)
