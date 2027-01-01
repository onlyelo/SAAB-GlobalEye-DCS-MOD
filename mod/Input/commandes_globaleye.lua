-- Commandes du GlobalEye, communes au clavier et au manche. Les touches ne servent qu'au clavier.
-- Un fichier appelé par dofile ne voit ni `folder`, ni `_`, ni les commandes du jeu : ils sont passés en arguments.
-- Deux profils : l'avant (mod/Input, « GlobalEye_FR ») et les postes arrière (mod/InputArriere, « GlobalEye_FR_ARRIERE »). outils/passerelle change de profil avec la place.
-- À l'avant, les touches habituelles de DCS gardent leur place et leur nom ; elles sont dirigées vers le poste (Systems/touches.lua).
return function(folder, _, clavier, env, res, arriere)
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
		iCommandPlaneDropSnarOnce = tenu("T_CM_LARGUER"), iCommandPlaneDropFlareOnce = {"T_CM_LEURRE", 1}, iCommandPlaneDropChaffOnce = {"T_CM_PAILLETTE", 1}, iCommandActiveJamming = tenu("T_CM_BROUILLEUR"),
		iCommandAltimeterPressureIncrease = {"T_BARO", 1}, iCommandAltimeterPressureDecrease = {"T_BARO", -1},
	}
	local NOMS = {T_VOLETS_PLUS = "Volets : sortir d'un cran", T_VOLETS_PLEIN = "Volets : tout sortir", T_VOLETS_MOINS = "Volets : rentrer d'un cran", T_PORTE = "Porte : ouvrir / fermer",
		T_AEROFREINS = "Aérofreins (spoilers) : sortir / rentrer", T_AEROFREINS_SORTIR = "Aérofreins (spoilers) : sortir", T_AEROFREINS_RENTRER = "Aérofreins (spoilers) : rentrer", T_MOTEURS_DEMARRER = "Moteurs : démarrage automatique",
		T_BATTERIES = "Batteries : marche / arrêt", T_ECLAIRAGE = "Éclairage du poste", T_PHARES = "Phares : éteints / roulage / atterrissage", T_ACQUITTER = "Alarmes : acquitter",
		T_CM_LARGUER = "Contre-mesures : larguer le programme (en SEMI : confirmer)", T_CM_LEURRE = "Contre-mesures : un leurre", T_CM_PAILLETTE = "Contre-mesures : une paillette", T_CM_BROUILLEUR = "Contre-mesures : brouilleur, marche / arrêt"}
	-- « trim » et « spoilers » dans le nom : ce sont les mots que l'on tape dans la recherche
	local TRIM = {iCommandPlaneTrimUp = "tangage, nez vers le haut", iCommandPlaneTrimDown = "tangage, nez vers le bas", iCommandPlaneTrimLeft = "roulis, aile gauche vers le bas", iCommandPlaneTrimRight = "roulis, aile droite vers le bas",
		iCommandPlaneTrimLeftRudder = "direction, à gauche", iCommandPlaneTrimRightRudder = "direction, à droite"}
	local par_numero, sans_objet, noms_trim = {}, {}, {}
	for nom, t in pairs(TRIM) do if env[nom] then noms_trim[env[nom]] = "Trim (compensateur) : "..t end end
	for nom, o in pairs(R) do if env[nom] then par_numero[env[nom]] = o end end
	for _, nom in ipairs({"iCommandPlaneShipTakeOff", "iCommandPlaneWingtipSmokeOnOff", "iCommandPlaneParachute", "iCommandPlaneJettisonWeapons", "iCommandPlaneEject", "iCommandPlaneFuelOn", "iCommandPlaneFire", "iCommandPlaneChangeWeapon",
		"iCommandPlaneModeCannon", "iCommandPlaneLaunchPermissionOverride", "iCommandPlaneDropSnar", "iCommandPlaneModeBVR",
		"iCommandPlaneModeGround", "iCommandPlaneModeNAV", "iCommandPlaneChangeTarget", "iCommandPlaneUFC_STEER_DOWN", "iCommandToggleMirrors", "iCommandViewLeftMirrorOn", "iCommandViewRightMirrorOn", "iCommandBrightnessILS",
		"iCommandHUDBrightnessUp", "iCommandHUDBrightnessDown", "iCommandFlightClockReset", "iCommandClockElapsedTimeReset"}) do if env[nom] then sans_objet[env[nom]] = true end end
	local garde = {}
	for i, a in ipairs(res.keyCommands) do
		local c = a.down or a.pressed
		local o = c and par_numero[c]
		if c == 3256 then a.name = _("Lampe torche : allumer / éteindre (marche sans batterie)") end -- celle du jeu, Alt gauche + L, suit le regard
		if o and not arriere then
			a.down, a.pressed, a.up = device_commands[o[1]], nil, o[3] and device_commands[o[1]] or nil
			a.value_down, a.value_up, a.cockpit_device_id, a.features = o[2], o[3], devices["TOUCHES"], nil
			if NOMS[o[1]] or noms_trim[c] then a.name = _(NOMS[o[1]] or noms_trim[c]) end
		end
		if not (c and (sans_objet[c] or arriere and o)) then garde[#garde + 1] = a end
	end
	res.keyCommands = garde
	local prises = {} -- combinaisons des commandes du mod
	local function cle(c) local l = {} for _, m in ipairs(c.reformers or {}) do l[#l + 1] = m end table.sort(l) return table.concat(l, "+").."+"..tostring(c.key) end
	local base = #garde
	local function ajouter(t) garde[#garde + 1] = t for _, c in ipairs(t.combos or {}) do prises[cle(c)] = true end end
	-- une touche du mod n'a qu'un effet : la commande générale de DCS qui l'utilisait reste dans la liste, sans touche
	local function sans_doublon()
		for i = 1, base do
			local a, l = garde[i], {}
			if a.combos and a.cockpit_device_id ~= devices["TOUCHES"] then
				for _, c in ipairs(a.combos) do if not prises[cle(c)] then l[#l + 1] = c end end
				a.combos = #l > 0 and l or nil
			end
		end
	end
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
	ordre("T_SIEGE_HAUT", "Siège : monter", 'View Cockpit', "PageUp", {"LAlt"}, 1, 0)
	ordre("T_SIEGE_BAS", "Siège : descendre", 'View Cockpit', "PageDown", {"LAlt"}, 1, 0)
	ordre("T_CASQUE", "Casque : mettre / reposer (ou cliquer dessus)", 'Communications')
	ordre("T_PARLER_INTER", "Interphone : parler (garder appuyé)", 'Communications', "\\", {"RCtrl", "RShift"}, 1, 0)
	ordre("T_INTER_CHOIX", "Interphone : changer à qui je parle", 'Communications')
	ordre("T_PARLER_RADIO", arriere and "Radio : parler sur la radio choisie (garder appuyé)" or "Poste arrière : parler sur la radio choisie (garder appuyé)", arriere and 'Communications' or 'Postes arrière', arriere and "\\" or nil, {"RCtrl"}, 1, 0)
	if not arriere then
	ordre("T_DEMANDE_COMMANDES", "Demander ou donner les commandes (ou cliquer au centre du volant)", 'Multicrew')
	ordre("T_DEMARRAGE_AUTO", "Démarrage automatique complet", 'Systems', "Home", {"LWin"})
	ordre("T_ARRET_AUTO", "Arrêt automatique complet", 'Systems', "End", {"LWin"})
	-- équipe au sol : flammes et caches rouges, cales (aussi dans le menu radio, F8 et F10)
	if device_commands["T_SOL_ENLEVER"] then
	ordre("T_SOL_ENLEVER", "Équipe au sol : enlever les caches et les cales", 'Systems', "Delete", {"LWin"})
	ordre("T_SOL_METTRE", "Équipe au sol : mettre les caches et les cales", 'Systems', "Insert", {"LWin"})
	ordre("T_SOL_SONDES", "Équipe au sol : caches des sondes, mettre / enlever", 'Systems')
	ordre("T_SOL_MOTEURS", "Équipe au sol : caches moteur, mettre / enlever", 'Systems')
	ordre("T_SOL_CALES", "Équipe au sol : cales, mettre / enlever", 'Systems')
	end
	if device_commands["T_ESSUIE_GLACE"] then -- fonctions sans bouton dans le poste
	ordre("T_ESSUIE_GLACE", "Essuie-glaces : arrêt / lents / rapides", 'Systems', "W", {"LAlt"})
	ordre("T_LARGAGE_CARB", "Largage carburant : ouvrir / fermer", 'Systems')
	ordre("T_FEU_FORMATION", "Feux de formation : un cran de plus, puis éteints", 'Systems')
	ordre("T_FEU_NAV_MODE", "Feux de navigation : mode A B C D", 'Systems')
	ordre("T_FEU_BALISE_MODE", "Feux anticollision : mode A B C D", 'Systems')
	ordre("T_FEU_ECLAT_MODE", "Feux à éclats : mode A B C D", 'Systems')
	end
	ordre("T_CAMERA", "VTH : caméra avant, marche / arrêt", 'View Cockpit', "M", {"LAlt"})
	ordre("T_XPDR_IDENT", "Transpondeur : IDENT", 'Systems')
	ordre("T_XPDR_M4", "Transpondeur : mode 4 ON / HOLD", 'Systems')
	ordre("T_XPDR_URGENCE", "Transpondeur : détresse 7700", 'Systems')
	ordre("T_XPDR_PAGE", "Page XPDR / IFF", 'Systems')
	ordre("T_CM_MODE", "Contre-mesures : mode OFF / MAN / SEMI / AUTO", 'Countermeasures', "Q", {"LAlt"})
	ordre("T_CM_PROG", "Contre-mesures : programme suivant", 'Countermeasures', "Q", {"LCtrl"})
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
	-- La plus utile reste affichée sans garder la touche enfoncée.
	ajouter({combos = combo("J", {"LAlt"}), down = env.iCommandViewSnapView1, name = _("Vue : écran de navigation, à garder"), category = _('View Cockpit')})
	ajouter({combos = combo("H", {"LAlt"}), down = env.iCommandViewSnapViewStop, name = _("Vue : retour à la vue normale"), category = _('View Cockpit')})
	ordre("T_TABLETTE_SUIV", "Tablette du pilote : page suivante", 'Kneeboard', "]", {"RAlt"})
	ordre("T_TABLETTE_PREC", "Tablette du pilote : page précédente", 'Kneeboard', "[", {"RAlt"})
	ordre("T_EO_FOND", "Fond de carte : éteint, doux, clair", 'Navigation', "N", nil, 1, 0)
	end
	-- Places de l'équipage : 1 à 7
	for i, titre in ipairs({"pilote", "copilote", "opérateur 1", "opérateur 2", "opérateur 3", "opérateur 4", "opérateur 5"}) do
		ajouter({combos = combo(tostring(i)), down = env.iCommandViewCockpitChangeSeat, value_down = i, name = _("Aller à la place : "..titre), category = _('View Cockpit')})
	end
	ordre("T_PLACE", "Aller à la place suivante", 'View Cockpit', "P", {"LAlt"})
	-- Le profil de l'avant porte aussi ces ordres : sans GlobalEyePasserelle.lua, DCS garde le profil de l'avant à toutes les places. Une touche déjà prise par le pilote
	-- n'y est pas remise : Systems/touches.lua la dirige vers le poste arrière quand on y est assis.
	local occupees = {}
	if not arriere then for k in pairs(prises) do occupees[k] = true end for i = 1, base do for _, c in ipairs(garde[i].combos or {}) do if c.key then occupees[cle(c)] = true end end end end
	-- directions et zoom de la caméra : « pressed », répété par le jeu tant que la touche est tenue ; Systems/touches.lua s'arrête quand les répétitions cessent, même si le relâché se perd (méthode du Tigre)
	local REPETEES = {} for _, n in ipairs({"HAUT", "BAS", "GAUCHE", "DROITE", "LENT_H", "LENT_B", "LENT_G", "LENT_D", "ZOOM_PLUS", "ZOOM_MOINS"}) do REPETEES["T_EO_"..n] = true end
	local function poser(nom, titre, categorie, touche, avec)
		if occupees[cle({key = touche, reformers = avec})] then touche = nil end
		ordre(nom, arriere and titre or "Poste arrière : "..titre, arriere and categorie or 'Postes arrière', touche, avec, 1, 0)
		if REPETEES[nom] then local g = garde[#garde] g.pressed, g.value_pressed, g.down, g.value_down = g.down, g.value_down, nil, nil end
	end
	-- Postes arrière : touches seules, sans rien de l'avion. Noms du clavier américain (W A S D = Z Q S D en français).
	local function op(categorie, l) for _, t in ipairs(l) do
		poser(t[1], t[2], categorie, t[3], t[4])
		if arriere and clavier and t[5] then local c = garde[#garde].combos c[#c + 1] = {key = t[5]} prises[cle(c[#c])] = true end
	end end
	op('Caméra et curseur', {{"T_EO_HAUT", "Curseur ou caméra : vers le haut", "W", nil, "Up"}, {"T_EO_BAS", "Curseur ou caméra : vers le bas", "S", nil, "Down"}, {"T_EO_GAUCHE", "Curseur ou caméra : à gauche", "A", nil, "Left"}, {"T_EO_DROITE", "Curseur ou caméra : à droite", "D", nil, "Right"},
		{"T_EO_LENT_H", "Curseur ou caméra, lentement : vers le haut", "W", {"LShift"}}, {"T_EO_LENT_B", "Curseur ou caméra, lentement : vers le bas", "S", {"LShift"}}, {"T_EO_LENT_G", "Curseur ou caméra, lentement : à gauche", "A", {"LShift"}}, {"T_EO_LENT_D", "Curseur ou caméra, lentement : à droite", "D", {"LShift"}},
		{"T_EO_ZOOM_PLUS", "Zoom avant (garder appuyé), ou portée plus courte", "E"}, {"T_EO_ZOOM_MOINS", "Zoom arrière (garder appuyé), ou portée plus longue", "Q"},
		{"T_EO_SUIVRE", "Suivre la piste, verrouiller sous la croix / lâcher", "F"}, {"T_EO_PRENDRE", "Caméra : la prendre, la demander (deux appuis de plus : la forcer) ou la rendre", "H"},
		{"T_EO_VOIE", "Caméra : changer de voie ; page SURFACE : écran du radar du sol", "R"}, {"T_EO_INCRUSTER", "Petite image de l'autre voie ; radar du sol : mode", "C"}, {"T_EO_ECHANGER", "Échanger grande et petite image ; radar du sol : image fine", "V"},
		{"T_OP_CONTRASTE_PLUS", "Image : plus de contraste", "C", {"RAlt"}}, {"T_OP_CONTRASTE_MOINS", "Image : moins de contraste", "X", {"RAlt"}}, {"T_OP_LUM_PLUS", "Image : plus claire", "V", {"RAlt"}}, {"T_OP_LUM_MOINS", "Image : plus sombre", "K", {"RAlt"}},
		{"T_OP_CAMERA_ROUTE", "Caméra : point suivant de la route", "W", {"RAlt"}}, {"T_OP_CAMERA_MARQUE", "Caméra : marque suivante", "H", {"RAlt"}}})
	op('Pistes', {{"T_EO_PISTE", "Piste suivante", "T"}, {"T_OP_PISTE_PRECEDENTE", "Piste précédente", "T", {"LShift"}}, {"T_OP_IFF", "Interroger la piste (IFF)", "I"},
		{"T_OP_AMI", "Classer la piste : amie", "1", {"RAlt"}}, {"T_OP_HOSTILE", "Classer la piste : hostile", "2", {"RAlt"}}, {"T_OP_NEUTRE", "Classer la piste : neutre", "3", {"RAlt"}}, {"T_OP_INCONNU", "Classer la piste : inconnue", "4", {"RAlt"}}, {"T_OP_RADAR", "Mode du radar : air / surface / mixte", "R", {"RAlt"}}})
	op('Cartes et radar du sol', {{"T_EO_DCLT", "Centrer la carte sur l'avion, ou côté du radar du sol", "X"}, {"T_EO_SENS", "Centrer la carte sur le curseur ou la piste, ou sens du radar du sol", "Z"}, {"T_EO_MARQUER", "Marquer le point", "B"}, {"T_EO_GELER", "Radar du sol : geler l'image", "G"}, {"T_EO_FOND", "Fond de carte : éteint, doux, clair", "N"},
		{"T_EO_TAILLE_MOINS", "Radar du sol : zone de l'image fine plus petite", "U"}, {"T_EO_TAILLE_PLUS", "Radar du sol : zone de l'image fine plus grande", "Y"}, {"T_EO_SURF", "Page SURF : tout, navires, véhicules", "J"},
		{"T_EO_CAMERA", "Radar du sol : caméra à côté, qui suit ce que l'on désigne", "P"}, {"T_EO_CHAMP", "Radar du sol : largeur de sol montrée par la caméra", "O"}, {"T_EO_MAIN", "Radar du sol : prendre la caméra en main / rendre la main au curseur", "Space"}})
	op('Contre-mesures (opérateur 3)', {{"T_OP_CM_LARGUER", "Contre-mesures : larguer le programme (en SEMI : confirmer)", "Space", {"RShift"}}, {"T_OP_CM_LEURRE", "Contre-mesures : un leurre", "Delete"}, {"T_OP_CM_PAILLETTE", "Contre-mesures : une paillette", "Insert"},
		{"T_OP_CM_MODE", "Contre-mesures : mode OFF / MAN / SEMI / AUTO", "M", {"RAlt"}}, {"T_OP_CM_PROG", "Contre-mesures : programme suivant", "P", {"RAlt"}}, {"T_OP_CM_BROUILLEUR", "Contre-mesures : brouilleur, marche / arrêt", "J", {"RAlt"}}})
	op('Laser et saisie', {{"T_OP_LASER_ARMER", "Laser : armer / sécurité", "L", {"RAlt"}}, {"T_EO_LASER", "Laser : tir / arrêt", "L"}, {"T_OP_SAISIE_EFFACER", "Saisie : effacer le dernier chiffre", "Back", {"RShift"}}, {"T_OP_SAISIE_VALIDER", "Saisie : valider", "Enter", {"RShift"}}})
	for n = 0, 9 do poser("T_OP_N"..n, "Saisie (code laser, coordonnées) : "..n, 'Laser et saisie', tostring(n), {"RShift"}) end
	sans_doublon()
	if not clavier and arriere then
		-- la caméra au manche : à assigner soi-même, aucun axe par défaut (une manette des gaz la ferait dériver)
		local vol = {}
		for _, n in ipairs({"iCommandPlaneRoll", "iCommandPlanePitch", "iCommandPlaneRudder", "iCommandPlaneThrustCommon", "iCommandPlaneThrustLeft", "iCommandPlaneThrustRight", "iCommandWheelBrake", "iCommandLeftWheelBrake", "iCommandRightWheelBrake"}) do if env[n] then vol[env[n]] = true end end
		local axes = {}
		for _, a in ipairs(res.axisCommands) do if not vol[a.action] then a.features = nil axes[#axes + 1] = a end end
		for i, t in ipairs({{"AZ", "Caméra, ou curseur du radar : gauche / droite"}, {"SITE", "Caméra, ou curseur du radar : haut / bas"}, {"ZOOM", "Caméra : zoom ; cartes : portée"}}) do axes[#axes + 1] = {action = device_commands["T_EO_AXE_"..t[1]], cockpit_device_id = devices["TOUCHES"], name = _(t[2])} end
		res.axisCommands = axes
	elseif not clavier then
		for i, a in ipairs(res.axisCommands) do a.features = nil end
		for nom, titre in pairs({iCommandWheelBrake = "Freins", iCommandLeftWheelBrake = "Frein gauche", iCommandRightWheelBrake = "Frein droit"}) do
			if env[nom] then res.axisCommands[#res.axisCommands + 1] = {action = env[nom], name = _(titre)} end
		end
		res.axisCommands[#res.axisCommands + 1] = {action = device_commands["LEVIER_SPOILERS"], cockpit_device_id = devices["COMMANDES_VOL"], name = _("Aérofreins (spoilers)")}
	end
	if env.log then env.log.write("GLOBALEYE", env.log.INFO, "freins", tostring(env.iCommandWheelBrake), tostring(env.iCommandLeftWheelBrake), tostring(env.iCommandRightWheelBrake), "touches", #garde) end
end
