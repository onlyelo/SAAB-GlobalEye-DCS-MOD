-- Commandes du GlobalEye, communes au clavier et au manche. Les touches ne servent qu'au clavier.
-- Un fichier appelé par dofile ne voit ni `folder`, ni `_`, ni les commandes du jeu : ils sont passés en arguments.
-- Les touches habituelles de DCS gardent leur place et leur nom ; elles sont dirigées vers le poste (Systems/touches.lua).
return function(folder, _, clavier, env, res)
	local poste = folder.."../../Cockpit/Scripts/"
	dofile(poste.."devices.lua")
	dofile(poste.."command_defs.lua")
	-- commande du jeu -> {ordre du poste, valeur à l'appui, valeur au relâché}
	local tenu = function(o, v) return {o, v or 1, 0} end
	local R = {
		iCommandPlaneUpStart = tenu("T_TANGAGE", -1), iCommandPlaneDownStart = tenu("T_TANGAGE", 1), iCommandPlaneLeftStart = tenu("T_ROULIS", -1), iCommandPlaneRightStart = tenu("T_ROULIS", 1),
		iCommandPlaneLeftRudderStart = tenu("T_LACET", -1), iCommandPlaneRightRudderStart = tenu("T_LACET", 1),
		iCommandPlaneTrimUp = tenu("T_TRIM_TANGAGE", 1), iCommandPlaneTrimDown = tenu("T_TRIM_TANGAGE", -1), iCommandPlaneTrimLeft = tenu("T_TRIM_ROULIS", -1), iCommandPlaneTrimRight = tenu("T_TRIM_ROULIS", 1),
		iCommandPlaneTrimLeftRudder = tenu("T_TRIM_LACET", -1), iCommandPlaneTrimRightRudder = tenu("T_TRIM_LACET", 1),
		iCommandThrottleIncrease = tenu("T_GAZ", 1), iCommandThrottleDecrease = tenu("T_GAZ", -1), iCommandThrottle1Increase = tenu("T_GAZ_G", 1), iCommandThrottle1Decrease = tenu("T_GAZ_G", -1),
		iCommandThrottle2Increase = tenu("T_GAZ_D", 1), iCommandThrottle2Decrease = tenu("T_GAZ_D", -1),
		iCommandPlaneAUTIncreaseRegime = {"T_GAZ_CRAN", 1}, iCommandPlaneAUTDecreaseRegime = {"T_GAZ_CRAN", -1}, iCommandPlaneAUTIncreaseRegimeLeft = {"T_GAZ_CRAN_G", 1}, iCommandPlaneAUTDecreaseRegimeLeft = {"T_GAZ_CRAN_G", -1},
		iCommandPlaneAUTIncreaseRegimeRight = {"T_GAZ_CRAN_D", 1}, iCommandPlaneAUTDecreaseRegimeRight = {"T_GAZ_CRAN_D", -1},
		iCommandPowerOnOff = {"T_BATTERIES", 1}, iCommandPlaneAirBrake = {"T_AEROFREINS", 1}, iCommandPlaneAirBrakeOn = {"T_AEROFREINS_SORTIR", 1}, iCommandPlaneAirBrakeOff = {"T_AEROFREINS_RENTRER", 1},
		iCommandPlaneCockpitIllumination = {"T_ECLAIRAGE", 1}, iCommandPlaneLightsOnOff = {"T_FEUX_NAV", 1}, iCommandPlaneHeadLightOnOff = {"T_PHARES", 1},
		iCommandPlaneFlaps = {"T_VOLETS_PLUS", 1}, iCommandPlaneFlapsOn = {"T_VOLETS_PLEIN", 1}, iCommandPlaneFlapsOff = {"T_VOLETS_MOINS", 1},
		iCommandPlaneGear = {"T_TRAIN", 1}, iCommandPlaneGearUp = {"T_TRAIN_RENTRER", 1}, iCommandPlaneGearDown = {"T_TRAIN_SORTIR", 1}, iCommandPlaneWheelBrakeOn = tenu("T_FREIN"),
		iCommandPlaneFonar = {"T_PORTE", 1}, iCommandPlaneResetMasterWarning = {"T_ACQUITTER", 1},
		iCommandEnginesStart = {"T_MOTEURS_DEMARRER", 1}, iCommandEnginesStop = {"T_MOTEURS_ARRETER", 1}, iCommandLeftEngineStart = {"T_MOTEUR_G_DEMARRER", 1}, iCommandLeftEngineStop = {"T_MOTEUR_G_ARRETER", 1},
		iCommandRightEngineStart = {"T_MOTEUR_D_DEMARRER", 1}, iCommandRightEngineStop = {"T_MOTEUR_D_ARRETER", 1},
		iCommandAltimeterPressureIncrease = {"T_BARO", 1}, iCommandAltimeterPressureDecrease = {"T_BARO", -1},
	}
	local NOMS = {T_VOLETS_PLUS = "Volets : sortir d'un cran", T_VOLETS_PLEIN = "Volets : tout sortir", T_VOLETS_MOINS = "Volets : rentrer d'un cran", T_PORTE = "Porte : ouvrir / fermer",
		T_AEROFREINS = "Aérofreins : sortir / rentrer", T_AEROFREINS_SORTIR = "Aérofreins : sortir", T_AEROFREINS_RENTRER = "Aérofreins : rentrer", T_MOTEURS_DEMARRER = "Moteurs : démarrage automatique",
		T_BATTERIES = "Batteries : marche / arrêt", T_ECLAIRAGE = "Éclairage du poste (au poste opérateur : laser, tir / arrêt)", T_PHARES = "Phares : éteints / roulage / atterrissage (au poste opérateur : laser, armer / sécurité)", T_ACQUITTER = "Alarmes : acquitter"}
	local par_numero, sans_objet = {}, {}
	for nom, o in pairs(R) do if env[nom] then par_numero[env[nom]] = o end end
	for _, nom in ipairs({"iCommandPlaneShipTakeOff", "iCommandPlaneWingtipSmokeOnOff", "iCommandPlaneParachute", "iCommandPlaneJettisonWeapons", "iCommandPlaneEject", "iCommandPlaneFuelOn", "iCommandPlaneFire", "iCommandPlaneChangeWeapon",
		"iCommandPlaneModeCannon", "iCommandPlaneLaunchPermissionOverride", "iCommandPlaneDropSnar", "iCommandPlaneDropSnarOnce", "iCommandPlaneDropFlareOnce", "iCommandPlaneDropChaffOnce", "iCommandActiveJamming", "iCommandPlaneModeBVR",
		"iCommandPlaneModeGround", "iCommandPlaneModeNAV", "iCommandPlaneChangeTarget", "iCommandPlaneUFC_STEER_DOWN", "iCommandToggleMirrors", "iCommandViewLeftMirrorOn", "iCommandViewRightMirrorOn", "iCommandBrightnessILS",
		"iCommandHUDBrightnessUp", "iCommandHUDBrightnessDown", "iCommandFlightClockReset", "iCommandClockElapsedTimeReset"}) do if env[nom] then sans_objet[env[nom]] = true end end
	local garde = {}
	for i, a in ipairs(res.keyCommands) do
		local c = a.down or a.pressed
		local o = c and par_numero[c]
		if o then
			a.down, a.pressed, a.up = device_commands[o[1]], nil, o[3] and device_commands[o[1]] or nil
			a.value_down, a.value_up, a.cockpit_device_id, a.features = o[2], o[3], devices["TOUCHES"], nil
			if NOMS[o[1]] then a.name = _(NOMS[o[1]]) end
		end
		if not (c and sans_objet[c]) then garde[#garde + 1] = a end
	end
	res.keyCommands = garde
	local function ajouter(t) garde[#garde + 1] = t end
	local function combo(touche, avec) return clavier and touche and {{key = touche, reformers = avec}} or nil end
	local function ordre(nom, titre, categorie, touche, avec, v, relache)
		ajouter({combos = combo(touche, avec), down = device_commands[nom], up = relache and device_commands[nom] or nil, cockpit_device_id = devices["TOUCHES"], value_down = v or 1, value_up = relache, name = _(titre), category = _(categorie)})
	end
	local function bouton(nom, systeme, titre, touche, avec, v, categorie)
		ajouter({combos = combo(touche, avec), down = device_commands[nom], up = device_commands[nom], cockpit_device_id = devices[systeme], value_down = v or 1, value_up = 0, name = _(titre), category = _(categorie or 'Navigation')})
	end
	local function molette(nom, systeme, titre)
		ajouter({combos = nil, pressed = device_commands[nom], cockpit_device_id = devices[systeme], value_pressed = 0.05, name = _(titre.." : augmenter"), category = _('Autopilot')})
		ajouter({combos = nil, pressed = device_commands[nom], cockpit_device_id = devices[systeme], value_pressed = -0.05, name = _(titre.." : diminuer"), category = _('Autopilot')})
	end
	ordre("T_DEMARRAGE_AUTO", "Démarrage automatique complet", 'Systems', "Home", {"LWin"})
	ordre("T_ARRET_AUTO", "Arrêt automatique complet", 'Systems', "End", {"LWin"})
	ordre("T_SIEGE_HAUT", "Siège : monter", 'View Cockpit', "PageUp", {"LAlt"}, 1, 0)
	ordre("T_SIEGE_BAS", "Siège : descendre", 'View Cockpit', "PageDown", {"LAlt"}, 1, 0)
	ordre("T_CAMERA", "VTH : caméra avant, marche / arrêt", 'View Cockpit', "M", {"LAlt"})
	ordre("T_FREIN_PARC", "Frein de parc", 'Systems', "W", {"LShift"})
	ordre("T_INVERSEURS", "Inverseurs de poussée : sortir / rentrer", 'Systems', "R", {"LAlt"})
	ordre("T_PA", "Pilote auto : engager / couper", 'Autopilot', "A", nil, 1, 0)
	ordre("T_PA_COUPURE", "Pilote auto : coupure (bouton du volant)", 'Autopilot', "A", {"LAlt"})
	ordre("T_AUTOMANETTE", "Automanette : engager / couper", 'Autopilot', "A", {"LShift"})
	ordre("T_TOGA", "Décollage / remise des gaz (TOGA)", 'Autopilot', "T", {"LAlt"})
	bouton("PA_HDG_SEL", "PILOTE_AUTO", "Pilote auto : mode cap", "1", {"LAlt"}, 1, 'Autopilot')
	bouton("PA_NAV", "PILOTE_AUTO", "Pilote auto : suivre la route", "2", {"LAlt"}, 1, 'Autopilot')
	bouton("PA_APPR", "PILOTE_AUTO", "Pilote auto : approche", "3", {"LAlt"}, 1, 'Autopilot')
	bouton("PA_ALT_HOLD", "PILOTE_AUTO", "Pilote auto : tenir l'altitude", "4", {"LAlt"}, 1, 'Autopilot')
	bouton("PA_VS", "PILOTE_AUTO", "Pilote auto : vitesse verticale", "5", {"LAlt"}, 1, 'Autopilot')
	bouton("PA_FLC", "PILOTE_AUTO", "Pilote auto : monter ou descendre à vitesse tenue", "6", {"LAlt"}, 1, 'Autopilot')
	bouton("PA_VNAV", "PILOTE_AUTO", "Pilote auto : profil vertical", "7", {"LAlt"}, 1, 'Autopilot')
	bouton("PA_FD1", "PILOTE_AUTO", "Directeur de vol", "8", {"LAlt"}, 1, 'Autopilot')
	bouton("PA_YD", "PILOTE_AUTO", "Amortisseur de lacet", nil, nil, 1, 'Autopilot')
	-- Alternat du volant : tenu, voix entre joueurs ; coup bref, menu radio (Systems/radio.lua)
	bouton("VOLANT_G_ALTERNAT", "COMMANDES_VOL", "Radio : parler (alternat pilote ; coup bref = menu radio)", "\\", {"RCtrl"}, 1, 'Communications')
	bouton("VOLANT_D_ALTERNAT", "COMMANDES_VOL", "Radio : parler (alternat copilote ; coup bref = menu radio)", nil, nil, 1, 'Communications')
	bouton("AUDIO_G_15", "RADIO", "Radio : émettre sur COM 1", nil, nil, 1, 'Communications')
	bouton("AUDIO_G_18", "RADIO", "Radio : émettre sur COM 2", nil, nil, 1, 'Communications')
	molette("PA_HDG", "PILOTE_AUTO", "Cap choisi") molette("PA_SPD", "PILOTE_AUTO", "Vitesse choisie") molette("PA_ALT", "PILOTE_AUTO", "Altitude choisie")
	bouton("SYSTEME_28", "ECRANS", "Navigation : point suivant", "N", {"LAlt"})
	bouton("SYSTEME_27", "ECRANS", "Navigation : point précédent", "N", {"LAlt", "LShift"})
	bouton("SYSTEME_16", "ECRANS", "Navigation : changer la portée de la carte", "V", {"LAlt"})
	ordre("T_PAGE_BAS", "Écran du bas : menu des pages, ligne suivante", 'Systems', "Down", {"LAlt"})
	ordre("T_PAGE_HAUT", "Écran du bas : menu des pages, ligne précédente", 'Systems', "Up", {"LAlt"})
	ordre("T_PAGE_OUVRIR", "Écran du bas : ouvrir la page choisie", 'Systems', "Right", {"LAlt"})
	ordre("T_PAGE_RETOUR", "Écran du bas : fermer le menu, revenir à la carte", 'Systems', "Left", {"LAlt"})
	-- Vues enregistrées du poste (Views.lua) : Ctrl gauche + chiffre, le temps de l'appui. Le jeu compte à partir de 0 : sa vue 0 est [1] dans Views.lua.
	for i, titre in ipairs({"planche de bord", "écran de navigation", "pylône central", "console gauche", "panneau du plafond", "écran de vol"}) do
		ajouter({combos = combo(tostring(i), {"LCtrl"}), down = env["iCommandViewSnapView"..(i - 1)], up = env.iCommandViewSnapViewStop, name = _("Vue : "..titre), category = _('View Cockpit')})
	end
	-- Places de l'équipage : 1 à 7
	for i, titre in ipairs({"pilote", "copilote", "opérateur 1", "opérateur 2", "opérateur 3", "opérateur 4", "opérateur 5"}) do
		ajouter({combos = combo(tostring(i)), down = env.iCommandViewCockpitChangeSeat, value_down = i, name = _("Aller à la place : "..titre), category = _('View Cockpit')})
	end
	ordre("T_PLACE", "Aller à la place suivante", 'View Cockpit', "P", {"LAlt"})
	-- La plus utile reste affichée sans garder la touche enfoncée.
	ajouter({combos = combo("J", {"LAlt"}), down = env.iCommandViewSnapView1, name = _("Vue : écran de navigation, à garder"), category = _('View Cockpit')})
	ajouter({combos = combo("H", {"LAlt"}), down = env.iCommandViewSnapViewStop, name = _("Vue : retour à la vue normale"), category = _('View Cockpit')})
	ordre("T_TABLETTE_SUIV", "Tablette du pilote : page suivante", 'Kneeboard', "]", {"RAlt"})
	ordre("T_TABLETTE_PREC", "Tablette du pilote : page précédente", 'Kneeboard', "[", {"RAlt"})
	-- Postes opérateurs : agissent sur le poste occupé (places 3 à 7)
	for _, t in ipairs({{"PORTEE_PLUS", "agrandir la portée de la carte", "Up", "RAlt"}, {"PORTEE_MOINS", "réduire la portée de la carte", "Down", "RAlt"},
		{"PISTE_SUIVANTE", "piste suivante", "N", "RAlt"}, {"PISTE_PRECEDENTE", "piste précédente", "B", "RAlt"}, {"IFF", "interroger la piste (IFF)", "I", "RAlt"},
		{"AMI", "classer la piste amie", "1", "RAlt"}, {"HOSTILE", "classer la piste hostile", "2", "RAlt"}, {"NEUTRE", "classer la piste neutre", "3", "RAlt"}, {"INCONNU", "classer la piste inconnue", "4", "RAlt"},
		{"TOURELLE_PISTE", "caméra : suivre, verrouiller sous la croix / lâcher", "T", "RAlt"}, {"ZOOM_PLUS", "tourelle : zoom avant", "Right", "RAlt"}, {"ZOOM_MOINS", "tourelle : zoom arrière", "Left", "RAlt"},
		{"TOURELLE_G", "curseur ou caméra : à gauche", "Left", "RShift"}, {"TOURELLE_D", "curseur ou caméra : à droite", "Right", "RShift"}, {"TOURELLE_H", "curseur ou caméra : vers le haut", "Up", "RShift"}, {"TOURELLE_B", "curseur ou caméra : vers le bas", "Down", "RShift"},
		{"RADAR", "mode du radar : air / mer / mixte", "R", "RAlt"},
		{"CONTRASTE_PLUS", "image : plus de contraste", "C", "RAlt"}, {"CONTRASTE_MOINS", "image : moins de contraste", "X", "RAlt"}, {"LUM_PLUS", "image : plus claire", "V", "RAlt"}, {"LUM_MOINS", "image : plus sombre", "K", "RAlt"},
		{"LASER_ARMER", "laser : armer / sécurité"}, {"CAMERA_ROUTE", "caméra : point suivant de la route", "W", "RAlt"}, {"CAMERA_MARQUE", "caméra : marque suivante", "H", "RAlt"},
		{"N0", "saisie (code laser, coordonnées) : 0", "0", "RShift"}, {"N1", "saisie : 1", "1", "RShift"}, {"N2", "saisie : 2", "2", "RShift"}, {"N3", "saisie : 3", "3", "RShift"}, {"N4", "saisie : 4", "4", "RShift"}, {"N5", "saisie : 5", "5", "RShift"}, {"N6", "saisie : 6", "6", "RShift"}, {"N7", "saisie : 7", "7", "RShift"}, {"N8", "saisie : 8", "8", "RShift"}, {"N9", "saisie : 9", "9", "RShift"},
		{"SAISIE_EFFACER", "saisie : effacer le dernier chiffre", "Back", "RShift"}, {"SAISIE_VALIDER", "saisie : valider", "Enter", "RShift"}}) do
		ordre("T_OP_"..t[1], "Opérateur : "..t[2], 'Opérateurs', t[3], {t[4]}, 1, 0)
	end
	ordre("T_EO_FOND", "Fond de carte : éteint, doux, clair (carte des pilotes, ou écran du poste)", 'Navigation', "N", nil, 1, 0)
	-- Au poste : avec W (frein), A (pilote auto), F (volets), X et Z (gouverne : DCLT et sens de l'écran), B (aérofreins : marquer) et G (train : geler le radar), qui changent alors de rôle (Systems/touches.lua)
	for _, t in ipairs({{"BAS", "vers le bas", "S"}, {"DROITE", "à droite", "D"}, {"ZOOM_PLUS", "zoom avant", "E"}, {"ZOOM_MOINS", "zoom arrière", "Q"}, {"VOIE", "changer de voie, ou écran du radar du sol (page SURFACE)", "R"}, {"INCRUSTER", "petite image de l'autre voie, ou mode du radar du sol", "C"}, {"PISTE", "piste suivante (F : la suivre ou la lâcher)", "T"}, {"ECHANGER", "échanger grande et petite image, ou image fine du sol", "V"}, {"CAMERA", "écran du radar du sol : caméra à côté, qui suit ce que l'on désigne", "P"}, {"CHAMP", "écran du radar du sol : largeur de sol montrée par la caméra", "O"}, {"MAIN", "écran du radar du sol : prendre la caméra en main / rendre la main au curseur", "Space"}, {"PRENDRE", "caméra : la prendre, la demander (deux appuis de plus : la forcer) ou la rendre", "H"}}) do
		ordre("T_EO_"..t[1], "Au poste, curseur ou caméra : "..t[2], 'Opérateurs', t[3], nil, 1, 0)
	end
	if not clavier then
		for i, a in ipairs(res.axisCommands) do a.features = nil end
		for nom, titre in pairs({iCommandWheelBrake = "Freins", iCommandLeftWheelBrake = "Frein gauche", iCommandRightWheelBrake = "Frein droit"}) do
			if env[nom] then res.axisCommands[#res.axisCommands + 1] = {action = env[nom], name = _(titre)} end
		end
		res.axisCommands[#res.axisCommands + 1] = {action = device_commands["LEVIER_SPOILERS"], cockpit_device_id = devices["COMMANDES_VOL"], name = _("Aérofreins")}
	end
	if env.log then env.log.write("GLOBALEYE", env.log.INFO, "freins", tostring(env.iCommandWheelBrake), tostring(env.iCommandLeftWheelBrake), tostring(env.iCommandRightWheelBrake), "touches", #garde) end
end
