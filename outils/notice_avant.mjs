// Notice du GlobalEye, parties des pilotes. Appelé par notice_pdf.mjs. [[touche]] `texte d'écran` **gras**
export function avant({ p, h, i, r, g, t, s, l, n, w, page, chapitre }) {
const E = (x, leg, larg) => i(`ecrans/${x}.png`, leg, larg);

// =============================================================== 1
chapitre('Prendre en main', 'vues/v01_parking_aube.jpg', 'Installer le mod, choisir une mission, trouver les commandes. À lire avant le premier vol.');

page('Installer le mod',
	p('Le GlobalEye est un avion de guet : un gros radar sur le dos, deux pilotes devant, cinq opérateurs derrière. Il ne tire pas. Il voit loin, identifie et prévient les autres.'),
	h('Lancer l’installeur'),
	s(['Fermer DCS. Prévoir 4 Go de libre et 1,7 Go à télécharger la première fois.', 'Ouvrir `GlobalEye_Installeur.exe`, cliquer sur `Installer`. Rien de ton DCS n’est remplacé.', 'Pour une mise à jour, rouvrir l’installeur : il ne prend que ce qui a changé.', 'Relancer DCS. L’avion s’appelle **GlobalEye France**.']),
	t(['Ce qu’il faut trouver après', 'À quoi ça sert'], [
		['Mods\\aircraft\\GlobalEye_FR\\entry.lua', 'L’avion'],
		['Scripts\\Hooks\\GlobalEyePasserelle.lua', 'La « passerelle » : véhicules et navires sur le radar, laser, touches selon la place, partage entre joueurs'],
		['Missions\\GLOBALEYE_ESSAI_….miz', 'Les missions d’essai, carte Caucase'],
	], [45, 55]),
	w('Windows peut prévenir que l’installeur n’est pas signé : `Informations complémentaires`, puis `Exécuter quand même`. À plusieurs, tout le monde doit avoir la même version.'),
	h('Choisir une mission d’essai'),
	t(['Mission', 'Pour quoi faire'], [
		['GLOBALEYE_ESSAI_FROID', 'Au parking, tout éteint : apprendre le démarrage'],
		['GLOBALEYE_ESSAI_PISTE', 'Sur la piste, moteurs en marche : décoller tout de suite'],
		['GLOBALEYE_ESSAI_ILS', 'En vol, prêt pour une approche automatique'],
		['GLOBALEYE_ESSAI_CAPTEURS', 'En vol, avec des avions, navires et véhicules à trouver : postes arrière'],
		['GLOBALEYE_ESSAI_PANNES', 'En vol, avec des pannes à traiter'],
	], [38, 62]),
	h('Les sept places'),
	g(2, [t(['Touche', 'Place'], [['[[1]]', 'Pilote, à gauche'], ['[[2]]', 'Copilote, à droite'], ['[[3]] à [[7]]', 'Opérateurs 1 à 5, à l’arrière'], ['[[Alt gauche]] [[P]]', 'Place suivante']], [42, 58]),
		n('**Les touches changent avec la place.** Devant, elles pilotent. Derrière, elles commandent la caméra et la carte. Le changement prend une demi-seconde.')]),
);

page('Souris, vues et clavier',
	g('1fr 1fr', [
		h('Cliquer dans le poste') + l(['[[Alt gauche]] [[C]] : la souris passe du regard au clic, et retour.', 'Reste une seconde sur un bouton : une bulle en français dit ce qu’il fait.', 'Clic gauche : appuyer ou cran suivant. Clic droit : cran précédent.', 'Molette de la souris : tourner un bouton rotatif.']),
		i('blocs/sel_apu.jpg', 'Le sélecteur de l’APU, au plafond : clic gauche vers START, clic droit vers OFF.')]),
	h('Regarder au bon endroit'),
	t(['Vue', 'Touche'], [
		['Planche, navigation, pylône, console gauche, plafond, écran de vol', '[[Ctrl gauche]] [[1]] à [[6]], garder appuyé'],
		['Écran de navigation, sans garder la touche', '[[Alt gauche]] [[J]], retour [[Alt gauche]] [[H]]'],
		['Monter ou descendre le siège', '[[Alt gauche]] [[Page haut]] ou [[Page bas]]'],
	], [58, 42]),
	h('Piloter'),
	g(2, [t(['Action', 'Touche'], [['Tangage, roulis', 'flèches'], ['Palonnier', '[[W]] / [[X]]'], ['Gaz, continu', '[[+]] / [[−]] du pavé'], ['Gaz, crans de 5 %', '[[Page haut]] / [[Page bas]]'], ['Train', '[[G]]'], ['Volets : sortir d’un cran', '[[F]]'], ['Volets : rentrer d’un cran', '[[Ctrl gauche]] [[F]]'], ['Volets : tout sortir', '[[Maj gauche]] [[F]]']], [50, 50]),
		t(['Action', 'Touche'], [['Freins, garder appuyé', '[[Z]]'], ['Frein de parc', '[[Maj gauche]] [[Z]]'], ['Aérofreins (spoilers)', '[[B]]'], ['Inverseurs de poussée', '[[Alt gauche]] [[R]]'], ['Démarrage automatique', '[[Windows gauche]] [[Début]]'], ['Arrêt automatique, au sol', '[[Windows gauche]] [[Fin]]'], ['Pilote auto', '[[Q]]'], ['Automanette', '[[Maj gauche]] [[Q]]']], [50, 50])]),
	n('Les touches de cette notice sont celles d’un **clavier français AZERTY**. Dans les réglages, DCS les nomme comme sur un clavier américain : le [[Q]] français y est écrit A, le [[Z]] est écrit W, le [[W]] est écrit Z.'),
	h('Manette, manche et réglages DCS'),
	l(['Il y a deux avions dans les réglages : **GlobalEye France** (devant) et **GlobalEye France : postes arrière**. Les réglages de l’un ne changent pas l’autre.', 'Manche, palonnier et deux manettes de gaz séparées s’assignent dans le premier.', 'Les trois axes de la caméra (gauche-droite, haut-bas, zoom) s’assignent dans le second. Aucun n’est réglé d’avance.']),
);

page('Le poste de pilotage',
	r('jeu/poste_planche.jpg', 84, 'Le poste vu de la place du pilote, en jeu, sur la piste.'),
	h('Quel écran montre quoi'),
	t(['Écran', 'Contenu', 'Page'], [
		['Devant chaque pilote', 'Le vol : horizon, vitesse, altitude, cap', 'Écran de vol'],
		['Au milieu', 'Moteurs, volets, train, carburant, et la liste des alertes', 'Écran moteurs'],
		['En bas, au milieu', 'Le seul qui a un menu : la carte, le plan de vol, ou une page de l’avion', 'Écran du bas'],
		['La vitre devant les yeux (VTH)', 'Les informations de vol en vert, et la caméra avant', 'VTH'],
		['Quatre afficheurs du bandeau', 'Vitesse, cap, altitude et vario choisis pour le pilote automatique', 'Pilote automatique'],
		['Deux écrans du bandeau', 'Radios, balises, transpondeur', 'Radios'],
		['Petit horizon à côté du train', 'Horizon de secours, s’il ne reste que lui', ''],
		['Tablettes, une par pilote', 'Cinq fiches, une carte, et tes propres images', ''],
	], [30, 50, 20]),
	h('Les tablettes'),
	l(['Clic gauche dessus : page suivante. Clic droit : page précédente. Au clavier, pour celle de gauche : [[Alt droite]] [[$]] et [[Alt droite]] [[^]].', 'Tes images PNG ou JPG se posent dans `Saved Games\\DCS\\KNEEBOARD\\GlobalEye_FR`.', 'Fiche 2 : ne tiens pas compte de la ligne « Spoilers : ARMED », les aérofreins doivent être **rentrés** au décollage.']),
);

page('Le plafond',
	g('108mm 1fr', [i('poste/plan_plafond.jpg', 'Le pare-brise est en bas de l’image, l’arrière en haut.'),
		p('Toute la notice donne l’adresse d’un bouton avec le **numéro** de son panneau sur ce plan. Les panneaux sont ceux du vrai avion ; seuls `COCKPIT DOOR` et `PAX OXYGEN` (n° 8) sont ajoutés.') +
		t(['N°', 'Quoi'], [
			['1', 'Batteries, générateurs, prise de parc'],
			['2', 'Robinets et pompes hydrauliques'],
			['3', 'Balise de détresse `ELT`'],
			['4, 5', 'APU (petit moteur de bord), allumage, brassage `START`'],
			['6', 'Pompes à carburant et transfert'],
			['7', 'Alarmes sonores'],
			['8', 'Cabine : courant, porte du poste, masques des passagers'],
			['9', 'Dégivrage des ailes et des moteurs'],
			['10, 11', 'Air des moteurs, climatisation, température'],
			['12', 'Signaux cabine, éclairage de secours'],
			['13', 'Tous les feux et phares'],
			['14', 'Pare-brise chauffant'],
			['15', 'Pressurisation'],
			['16', 'Tirettes coupe-feu et extincteurs'],
		], [26, 74])], 5),
	n('Les capots se soulèvent d’un premier clic. **Compas de secours** : clique sur la trappe `STANDBY COMPASS`, tout devant ; il se déplie et marche sans courant.'),
);

page('Le pylône central',
	g('112mm 1fr', [i('poste/plan_pylone.jpg', 'L’avant de l’avion est en haut de l’image.'),
		t(['Bloc', 'Rôle'], [
			['A', 'Claviers du calculateur de vol (FMS). Un par pilote ; `CAS`, `CNS`, `CHART`, `ECL/SYS` et les flèches ne marchent que sur celui de gauche'],
			['B', 'Curseur : menu de l’écran du bas'],
			['C, E', 'Radios écoutées, radio d’émission, volume'],
			['D', 'Éclat des écrans ; `ADC` et `IRS` de secours'],
			['F', 'Gaz, aérofreins, inverseurs'],
			['G', 'ENGINE RUN : carburant des moteurs, L et R'],
			['H, I', 'Frein de parc, volets 0, 6, 16, 30'],
			['J', 'Trims (compensateurs), coupure du stabilisateur'],
			['K', 'Éclairage du poste, appel cabine'],
			['L', 'Trappe `OPEN` : éolienne `RAT` et train de secours `LG MAN REL`'],
			['M', 'SYSTEM PAGES : un bouton par page'],
			['N', 'Systèmes de mission, contre-mesures, messages'],
			['O', 'Radar météo, TCAS, écrans de secours, trim de secours, chauffage'],
		], [18, 82]) +
		n('Les blocs M, N et O, derrière les accoudoirs, n’existent pas sur le vrai avion : ils portent nos commandes de mission.')], 5),
);

// =============================================================== 2
chapitre('Démarrer', 'vues/v08_moteur.jpg', 'Trois minutes en automatique, ou seize étapes à la main avec les planches de bord sous les yeux.');

page('Démarrage automatique',
	s(['Assis à la place 1, au sol, presser [[Windows gauche]] [[Début]].', 'Ne plus toucher à rien pendant environ 3 minutes. Un message dit où il en est.', 'Attendre « Démarrage auto terminé. Volets 16, frein de parc serré. »', 'Régler l’altitude, desserrer le frein de parc avec [[Maj gauche]] [[Z]], rouler.']),
	p('Le même raccourci pendant la séquence l’interrompt. Pour tout éteindre au parking : [[Windows gauche]] [[Fin]].'),
	p('**De nuit, avion éteint :** Alt gauche + L allume la lampe torche. Elle suit ton regard et marche sans batterie. Même touche pour l’éteindre.'),
	h('Vérifier que tout est prêt'),
	p('Écran du bas : bouton `SUMMARY` pour le résumé, puis la touche `ECL/SYS` du clavier pour la check-list. Chaque ligne faite passe en vert toute seule. Une ligne blanche avec un mot bleu reste à faire.'),
	g(2, [E('bas_01_status', 'STATUS : l’avion en un coup d’œil.'), E('sol_check', 'CHECKLIST : avant démarrage, après démarrage, décollage, atterrissage.')]),
	h('Ce que fait la séquence'),
	t(['Ordre', 'Étape', 'Résultat à l’écran'], [
		['1', 'Batteries (les centrales à inertie s’alignent seules), feux', 'Les écrans s’allument et font leur autotest, une dizaine de secondes'],
		['2', 'APU, son générateur, les pompes', '`APU ON` dans la liste de l’écran moteurs'],
		['3', 'Moteur droit, puis moteur gauche', '`R ENG START`, puis N2 qui monte vers 62 %'],
		['4', 'Quatre générateurs, APU coupé', 'GEN 1 à 4 en vert'],
		['5', 'Dégivrage, roue avant, lacet, volets, systèmes de mission', 'CHECKLIST presque toute verte'],
	], [10, 45, 45]),
	n('Au départ, `ATT` et `HDG` sont en rouge : c’est normal. L’horizon revient après 20 secondes, le cap après 2 minutes, avion immobile.'),
);

page('Avant de démarrer : caches et cales',
	p('Au **départ à froid**, l’avion est protégé comme sur un vrai parking. Il faut tout retirer avant de partir.'),
	t(['Protection', 'Si tu l’oublies'], [
		['Caches des sondes, à flamme rouge', 'La vitesse reste à zéro'],
		['Caches des moteurs', 'Le démarrage est refusé'],
		['Cales aux roues et broches de train', 'L’avion ne bouge pas, même gaz à fond'],
	], [48, 52]),
	h('Les faire enlever'),
	s(['Ouvrir le menu radio de l’équipe au sol, puis **F8** ou **F10**, « Caches et cales ».', 'Choisir tout enlever, ou une protection à la fois. L’équipe met quelques secondes.', 'Au clavier : [[Windows gauche]] [[Suppr]] enlève tout, [[Windows gauche]] [[Inser]] remet tout.']),
	n('Le démarrage automatique les fait enlever tout seul. Avion qui roule ou moteur qui tourne : l’équipe refuse de les remettre.'),
	h('Le train, vu de près'),
	g(2, [i('vues/v11_train_avant.jpg', 'Train avant (image du modèle 3D).'), i('vues/v12_train_principal.jpg', 'Train principal (image du modèle 3D).')]),
	w('Page encore à vérifier en jeu : protections, menu radio et touches n’ont été contrôlés que hors du jeu.'),
);

page('À la main, 1 : le courant et l’APU',
	g('88mm 1fr', [i('poste/p1_courant.jpg'),
		s(['**BATT MASTER** sur ON : deux clics gauches (OFF, EMS, ON). Les écrans s’allument, l’oxygène s’ouvre et les trois **centrales à inertie** s’alignent toutes seules : horizon après 20 s, cap après 2 min. Ne pas rouler avant.',
			'Feux **NAV** et **BEACON** : on prévient que l’avion vit.',
			'**APU** : un clic gauche. Le sélecteur passe par START puis revient seul sur RUN. Attendre `APU ON`, environ 25 s.',
			'**APU GEN** sur ON : l’avion a son propre courant.',
			'Pompes sur **AUTO** : les deux `PRI PUMPS` (carburant, un seul clic : à moitié enfoncées), puis 1B, 3A, 3B, 2B (hydraulique).']) +
		h('Aussi, si ce n’est pas déjà fait') +
		l(['**XBLEED** sur AUTO (n° 10) : il amène l’air de l’APU aux moteurs.', 'Frein de parc : déjà serré au départ.']) +
		h('L’APU, c’est quoi ?') + p('Un petit moteur dans la queue. Il donne le courant et l’air comprimé qui lancent les deux grands moteurs. On le coupe ensuite.') +
		p('**Batterie recoupée plus de dix secondes ?** L’alignement recommence à zéro.')], 5),
	g(2, [E('eicas_demarrage', 'Écran central : l’APU qui monte et le décompte de chaque centrale. `READY` : prête.'), E('sol_apu', 'Page APU, bouton `APU` de SYSTEM PAGES : elle marche dès les batteries. Prêt après le trait, à 95 %.')]),
);

page('À la main, 2 : les moteurs',
	i('poste/p2_moteurs.jpg', '', 100),
	s(['Lever **R** du bloc ENGINE RUN sur ON (pylône G, sous les manettes). Le démarreur part tout seul, comme sur le vrai avion.',
		'Regarder **N2** sur l’écran moteurs : le carburant et l’allumage arrivent sans rien toucher.',
		'Attendre que N2 se stabilise vers **62 %**. Le chauffage des sondes s’est mis en route.',
		'Même chose à gauche : **L** sur ON.'], 6),
	g('1fr 62mm', [E('eicas_sol', 'Les deux moteurs au ralenti : N2 vers 62 %, huile en pression, aucune alerte orange.'),
		n('**Changer d’avis** : remettre R ou L sur OFF arrête le démarreur. Le sélecteur **START** (n° 5) sur `L CRANK` ou `R CRANK` fait tourner le moteur sans l’allumer ; le laisser sur `AUTO`.') +
		w('**Rien ne bouge ?** Il manque de l’air ou du courant : `APU ON` est-il affiché, et XBLEED sur AUTO ?') +
		w('Le démarreur s’arrête au bout de 60 secondes. Remettre sur OFF, attendre un peu, puis ON.')], 5),
);

page('À la main, 3 : avant de rouler',
	g('88mm 1fr', [i('poste/p3_fin.jpg'),
		s(['**GEN 1, 2, 3, 4** sur ON.', '**APU GEN** sur OFF, puis **APU** : un clic droit pour l’arrêter.', 'Les deux **WINDSHIELD HEAT** sur ON : vitres chauffées.', '**NOSE STEER** sur ARM : le palonnier braque la roue avant.', '**YD** : amortisseur de lacet, sur le bandeau.', '**Volets 16** : [[F]] deux fois, ou le levier.'], 10) +
		h('Givre') + p('Dans un nuage entre 5 et −25 °C, la glace se forme sur les moteurs et les ailes. Le sélecteur **WING** du bloc ANTI-ICE (n° 9) sur AUTO s’en occupe tout seul en vol. À la main : `WING`, `L COWL` et `R COWL` sur ON, au même endroit.') +
		h('Les systèmes de mission') + i('poste/p5_mission.jpg') +
		s(['**MSN PWR** et **COOLING** sur ON.', '**RADAR**, **EO/IR** (caméra), **LINK 16** et **SELF PROT** sur ON.'], 16) +
		w('Il faut au moins deux générateurs moteur. Sans COOLING, les postes arrière se coupent après environ 6 minutes.')], 5),
);

// =============================================================== 3
chapitre('Voler', 'vues/v02_mer_de_nuages.jpg', 'Rouler, décoller, laisser faire le pilote automatique, et savoir lire les deux écrans qui comptent.');

page('Rouler et décoller',
	i('poste/p4_roulage.jpg', '', 68),
	s(['Feux **TAXI** et **STROBE** sur ON.',
		'Frein de parc desserré : [[Maj gauche]] [[Z]]. Un peu de gaz, puis revenir au ralenti dès que l’avion roule.',
		'Virages : ralentir sous **10 nœuds**. La roue avant braque de moins en moins avec la vitesse.',
		'Molette **ALT** : choisir l’altitude à atteindre. Elle s’affiche juste au-dessus.',
		'Aligné sur la piste : bouton **TO/GA** des manettes ou [[Alt gauche]] [[T]] (mode décollage), **puis** bouton d’automanette des manettes ou [[Maj gauche]] [[Q]] (automanette). Les gaz avancent tout seuls. À la main : gaz à fond.',
		'Vers **115 nœuds** à 34 tonnes, tirer doucement jusqu’à 12° de cabré.',
		'Le vario est positif : train rentré, [[G]].',
		'20 nœuds de plus : volets rentrés, [[Ctrl gauche]] [[F]] deux fois.',
		'Pilote automatique : [[Q]]. Suivre la route : [[Alt gauche]] [[2]].']),
	h('Les vitesses à ne pas dépasser'),
	g(2, [t(['Configuration', 'Maximum'], [['Volets 6', '225 kt'], ['Volets 16', '210 kt'], ['Volets 30', '185 kt'], ['Train sorti', '250 kt'], ['Tout rentré', '340 kt indiqués, soit environ 890 km/h réels à 25 000 ft']], [50, 50]),
		n('Valeurs estimées : le radar sur le dos freine l’avion par rapport au jet d’affaires d’origine.') + w('`CONFIG FLAPS`, `CONFIG SPOILERS` ou `PARKING BRAKE ON` en rouge quand tu mets les gaz : réduis, corrige, recommence.')]),
);

page('Le pilote automatique',
	i('blocs/bandeau_centre.jpg', 'Le milieu du bandeau. Un point vert s’allume à côté de chaque mode en marche.'),
	t(['Je veux…', 'Touche', 'Bouton'], [
		['Engager ou couper le pilote auto', '[[Q]]', 'AP'],
		['Le couper d’un coup, comme sur le volant', '[[Alt gauche]] [[Q]]', 'bouton du volant'],
		['Laisser l’avion gérer les gaz', '[[Maj gauche]] [[Q]]', 'manettes'],
		['Tenir le cap de la molette HDG', '[[Alt gauche]] [[1]]', 'HDG'],
		['Suivre la route du plan de vol', '[[Alt gauche]] [[2]]', 'NAV'],
		['Faire l’approche ILS', '[[Alt gauche]] [[3]]', 'APPR'],
		['Rester à cette altitude', '[[Alt gauche]] [[4]]', 'ALT'],
		['Monter ou descendre à un vario choisi (roulette) ; recliquer pour couper', '[[Alt gauche]] [[5]]', 'VS'],
		['Monter ou descendre en gardant la vitesse. Sans automanette, ajouter les gaz soi-même', '[[Alt gauche]] [[6]]', 'FLC'],
		['Suivre les altitudes du plan de vol', '[[Alt gauche]] [[7]]', 'VNAV'],
		['Voir les barres roses à suivre à la main', '[[Alt gauche]] [[8]]', 'FD'],
		['Décollage ou remise des gaz', '[[Alt gauche]] [[T]]', 'manettes'],
	], [48, 28, 24]),
	h('Changer d’altitude en deux gestes'),
	s(['Tourner la molette **ALT** (le chiffre est sur le bandeau, et en rose en haut de l’écran de vol).', 'Presser [[Alt gauche]] [[6]]. L’avion y va, puis s’y arrête tout seul.']),
	h('Qui choisit la vitesse ?'),
	p('La bague **FMS / MAN**, autour de la molette SPD, change de main. Sous le chiffre en haut à gauche de l’écran de vol : `MAN`, c’est toi avec la molette SPD ; `FMS`, c’est l’avion : 250 nœuds sous 10 000 pieds, puis 300 nœuds et Mach 0,76, puis la vitesse d’approche quand les volets sortent. Tourner la molette te rend la main.'),
	w('**Trop lent pour monter ?** Le pilote auto baisse le nez pour garder la vitesse, mais il ne touche pas aux gaz. `LOW SPEED - ADD THRUST` s’affiche dans l’écran de vol et dans la VTH : pousse les gaz, ou mets l’automanette avec [[Maj gauche]] [[Q]].'),
	n('VNAV ne dépasse jamais l’altitude choisie à la molette. Pour descendre avec lui, baisse d’abord cette altitude.'),
);

page('Lire l’écran de vol',
	E('pfd_croisiere', '', 69),
	t(['Où', 'Ce qu’on lit'], [
		['En haut', 'Ce que fait le pilote auto : vitesse, direction, `AP` en marche (avec `YD` et `AT`), vertical'],
		['Ruban de gauche', 'Vitesse. En haut, la vitesse choisie. En bas, le Mach, la vitesse vraie `TAS` et la vitesse sol `GS`'],
		['Ruban de droite', 'Altitude. En haut, l’altitude choisie (rose). En bas, le calage : `STD` ou la pression'],
		['Tout à droite', 'Vario : montée ou descente'],
		['Au centre', 'Horizon. Barres roses : la consigne du directeur de vol. Cercle vert : là où va vraiment l’avion'],
		['En bas à gauche', 'Le prochain point : cap à suivre, distance, temps. En approche : l’ILS'],
		['En bas au centre', 'Cap, avec le repère bleu du cap choisi'],
		['En bas à droite', 'Vitesse vraie et vitesse sol en km/h, températures, hauteur de décision `DH`'],
	], [22, 78]),
	h('En approche'),
	g('88mm 1fr', [E('pfd_approche'), l(['`LOC` et `GS` en haut : l’avion suit l’axe et la pente.', 'Losange rose en bas : la piste est du côté du losange.', 'Losange rose à droite : la pente. S’il est au-dessus, tu es trop bas.', '`REF` sur le ruban : la vitesse d’approche.', 'Bande orange puis rouge : trop lent, danger de décrochage.', 'Le chiffre sous l’horizon : la hauteur au-dessus du sol, en pieds.'])], 5),
);

page('Lire l’écran moteurs',
	E('eicas_croisiere', '', 70),
	t(['Zone', 'Ce qu’on lit'], [
		['N1 %', 'La poussée. Chiffre bleu : la limite du moment'],
		['ITT C', 'Température dans le moteur. Orange puis rouge : trop chaud'],
		['N2 %, FF, OIL, VIB', 'Régime du corps central, consommation par heure, huile, vibrations'],
		['FUEL KG', 'Carburant par réservoir, masse de l’avion `GW`, autonomie `ENDUR` en heures'],
		['En haut à droite', 'La liste des alertes (partie 6)'],
		['CONFIGURATION', 'Volets, stabilisateur, aérofreins, train : `UP` rentré, vert sorti'],
		['ELECTRICAL', 'Charge des quatre générateurs, batterie'],
		['HYD / CABIN', 'Trois circuits à 3000 PSI, altitude de la cabine'],
	], [26, 74]),
	h('Avec un moteur en panne'),
	g('88mm 1fr', [E('eicas_panne'), p('Moteur droit arrêté : N1 tombe, `OFF` en orange, vibrations en rouge. La liste dit quoi : `R ENG FAIL`, et ce qui part avec lui, ici les générateurs. L’avion vole très bien sur un seul moteur : palonnier du côté du bon moteur, garder de la vitesse, atterrir sur le terrain le plus proche.')], 5),
);

// =============================================================== 4
chapitre('Écrans et pages', 'vues/v09_nez.jpg', 'L’écran du bas a 27 pages. Trois façons de les ouvrir, et à quoi sert chacune.');

page('Se déplacer dans l’écran du bas',
	i('poste/e1_ecrans.jpg', '', 88),
	t(['Méthode', 'Comment'], [
		['**La plus rapide : un bouton par page**', 'Bloc `SYSTEM PAGES`. Un appui ouvre la page. Un deuxième appui sur le même bouton revient à la carte'],
		['**Au clavier**', '[[Alt gauche]] [[↓]] ouvre la liste, puis [[↓]] et [[↑]] choisissent, [[→]] ouvre, [[←]] revient à la carte'],
		['**Avec le curseur du pylône**', '**1** MENU ouvre la liste. **2** La flèche droite descend d’une ligne. **3** Appuyer sur DATA ouvre. **4** ESC referme'],
	], [34, 66]),
	g('104mm 1fr', [E('bas_menu', 'La liste des 27 pages.'), n('Ta saisie au clavier du FMS s’écrit toujours en bas de cet écran, quelle que soit la page.') + p('**Exemple.** Pour voir le carburant : bouton `FUEL` du bloc SYSTEM PAGES. Pour revenir à la carte : `FUEL` encore.')], 5),
);

page('Couper un écran en deux, voir le relief',
	p('Les quatre grands écrans avant se commandent aussi **en cliquant dedans**. Les boutons sont dessinés dans l’image.'),
	t(['Bouton', 'Effet'], [
		['`SPLIT`', 'Change le découpage. Encore un appui : le suivant, puis retour à l’écran entier'],
		['`1/2`', 'Écran de vol : moitié vol, moitié autre vue, par exemple la carte'],
		['`FULL`', 'Revient à l’écran entier. Visible dès que l’écran est découpé'],
		['`3D`', 'Écran de vol : relief derrière l’horizon, ou fond bleu et vert'],
		['`BRT-` `BRT+`', 'Luminosité de cet écran'],
		['`MENU`', 'Écran du bas : la liste des pages'],
	], [26, 74]),
	g(2, [E('fen_moitie', 'Écran de vol en `1/2` : le vol à gauche, la carte à droite.'), E('fen_bas_quatre', 'Écran du bas en quatre fenêtres.')]),
	p('**Changer le contenu d’une fenêtre** : les flèches de son titre passent à la vue suivante. Un clic sur le titre ouvre la liste : moteurs, carburant, électricité, hydraulique, cabine, commandes, air, plan de vol, avions autour, autoprotection.'),
	h('Le relief'),
	g('88mm 1fr', [E('relief_pfd'), l(['Bouton `3D` : le terrain devant l’avion, jusqu’à 75 km. Plus loin, une brume unie.', 'Chaque pilote choisit pour son écran.', 'Page `TERRAIN` : le même horizon, en grand.', 'Écran du bas : le relief vu de dessus, sous la route.']) + n('C’est une aide pour se situer, pas pour éviter le relief à vue.')], 5),
);

page('La carte, et quelle page ouvrir',
	E('bas_carte', 'La carte : l’avion au centre, la route en blanc, le prochain point en rose. Les points marqués par les opérateurs sont en orange.', 66),
	h('Sur la carte'),
	t(['Action', 'Commande'], [
		['Changer la portée', 'Boutons `ZOOM -` et `ZOOM +` sur la carte, [[Alt gauche]] [[V]], ou touche `CHART` du clavier quand la carte est affichée'],
		['Vraie carte aéronautique derrière la route : douce, claire, éteinte', '[[N]], ou MENU du curseur droit'],
		['Point suivant, point précédent', '[[Alt gauche]] [[N]], [[Alt gauche]] [[Maj gauche]] [[N]]'],
		['Mieux voir l’écran', '[[Alt gauche]] [[J]], retour [[Alt gauche]] [[H]]'],
	], [50, 50]),
	h('Quelle page ouvrir ?'),
	t(['Question', 'Page'], [['L’avion est-il prêt ?', 'SUMMARY, puis ECL/SYS'], ['Pourquoi n’ai-je plus de courant ?', 'AC ELEC et DC ELEC : suivre la ligne éteinte'], ['Pourquoi le train ou les freins ne répondent pas ?', 'HYD, puis GEAR'], ['Pourquoi les postes arrière s’éteignent ?', 'AIR, ligne MISSION RACKS : température des baies'], ['Suis-je sur la bonne fréquence, l’ILS est-il reçu ?', 'CNS']], [52, 48]),
);

const V = (l3) => g(3, l3.map(([x, a]) => E(x, a)), 4);
page('Les pages de l’avion',
	V([['bas_02_engines', '**ENGINE.** Moteurs en détail, air, démarreur.'], ['bas_03_ac', '**AC ELEC.** Qui produit le courant alternatif, qui le reçoit.'], ['bas_04_dc', '**DC ELEC.** Batteries et courant continu.'],
		['bas_05_hyd', '**HYD.** Les trois circuits et ce qu’ils font bouger.'], ['bas_06_fuel', '**FUEL.** Réservoirs, pompes, transfert.'], ['bas_07_bleed', '**AIR.** Air chaud, pressurisation, baies de mission.'],
		['bas_08_antiice', '**ANTI-ICE.** Ce qui est chauffé.'], ['bas_09_flt', '**FLT CTRL.** Position des gouvernes.'], ['bas_10_doors', '**DOORS.** Portes.'],
		['bas_11_gear', '**GEAR.** Train, freins et leur température.'], ['bas_12_oxy', '**OXYGEN.** Oxygène et cabine.'], ['bas_13_apu', '**APU.** Régime, température.']]),
);

page('Les pages de navigation et de mission',
	'<div style="width:91%;margin:0 auto">' + V([['bas_14_comnav', '**CNS.** Radios, balises, ILS, position.'], ['fms_plan', '**FPLN.** La route, partie 5.'], ['bas_18_wxr', '**WEATHER.** Radar météo : la page s’affiche, sans image de pluie.'],
		['bas_19_traffic', '**TRAFFIC.** Les avions autour.'], ['bas_20_terrain', '**TERRAIN.** Hauteur et alarme de sol, sans carte du relief.'], ['bas_21_camera', '**CAMERA.** État de la caméra avant.'],
		['bas_22_erieye', '**RADAR.** Toutes les pistes du radar.'], ['bas_23_eo', '**EO/IR.** Où regarde la caméra des opérateurs.'], ['bas_24_esm', '**ESM.** Les radars qui nous éclairent.'],
		['bas_25_l16', '**LINK 16.** Les amis sur la Liaison 16.'], ['bas_26_autoprot', '**SELF PROT.** Leurres, paillettes, brouilleur : partie 6.'], ['bas_27_iff', '**XPDR / IFF.** Transpondeur, partie 5.']]) + '</div>',
	p('Les pages TRAFFIC, RADAR et ESM montrent aux pilotes ce que voient les opérateurs. Leur portée est celle de la carte : la régler avant de les ouvrir, avec [[Alt gauche]] [[V]].'),
	n('Les pilotes regardent, les opérateurs commandent : pour choisir ou classer une piste, il faut être assis à l’arrière.'),
);

// =============================================================== 5
chapitre('Naviguer et communiquer', 'vues/v03_mer.jpg', 'Le FMS, c’est le calculateur de vol : on lui donne une route, il la suit et prépare l’atterrissage.');

page('Le FMS en cinq minutes',
	g('96mm 1fr', [i('blocs/clavier_fms.jpg', 'Le clavier du pilote, à l’avant gauche du pylône. En bas, PREV et NEXT choisissent une ligne.'),
		p('On clique les touches à la souris. Ce que tu tapes s’affiche en bas de l’écran. Les deux claviers écrivent au même endroit.') +
		h('Aller quelque part, tout de suite') +
		s(['Taper `KUTAISI` (le début du nom suffit).', '**EXEC** : l’avion a sa destination.', '[[Alt gauche]] [[2]] : le pilote auto y va.']) +
		n('Faute de frappe : **CLR/DEL**. Tout l’écran du bas donne les touches utiles, en bleu.')], 5),
	h('Les touches de fonction'),
	t(['Touche', 'Effet'], [
		['ROUTE', 'Ouvre la page FLIGHT PLAN. Dans un formulaire : annuler'],
		['EXEC', 'Valider. Après un nom tapé : aller droit dessus. Sans rien de tapé : actions sur la ligne choisie'],
		['D barré d’une flèche', 'Après un nom : l’ajouter en fin de route. Sans rien de tapé : formulaire d’un nouveau point'],
		['DEP / ARR', 'Se poser : liste des terrains, pistes, ILS et TACAN'],
		['VNAV (bloc M)', 'Altitude du point actif : taper `8000` avant, ou `0` pour l’enlever'],
		['NAV DATA (bloc M)', 'Terrain le plus proche, puis le suivant. Dans un formulaire : passer de LAT/LON à MGRS'],
		['CLR/DEL', 'Effacer un caractère, puis revenir en arrière'],
		['MSG', 'Relire le dernier message, puis l’effacer'],
		['PERF (bloc M), FMS', 'Page STATUS, retour à la carte'],
		['CAS, CNS, CHART, ECL/SYS', 'Suite des alertes, page CNS, carte, check-list'],
		['PREV, NEXT', 'Choisir une ligne : point d’avant, point d’après'],
	], [25, 75]),
	h('Lire la page FLIGHT PLAN'),
	p('Bouton `FPLN` ou touche ROUTE. En rose, le point vers lequel vole l’avion. Colonnes : `COURSE` cap de la branche, `LEG NM` sa longueur, `TOTAL NM` la distance depuis l’avion, `ALT FT` l’altitude demandée. Sous la liste, la position du point choisi.'),
);

page('Créer un point avec le formulaire',
	g(2, [E('fms_vide', 'Aucune route : EXEC ouvre le formulaire.'), E('fms_formulaire', 'Une case à la fois. L’exemple est écrit sous chaque case.')]),
	s(['Ouvrir la page : **ROUTE**, puis la touche **D fléché** (ou EXEC si la route est vide).', '**NAME** : une lettre d’abord, 10 caractères au plus, puis **EXEC**.', '**LAT** : `N 42 10.50` ou `N4210.50`, puis **EXEC**.', '**LON** : `E 042 24.30` ou `E 42 24.30`, puis **EXEC**.', '**ALT** : facultative, `8000` ou `FL180`. **EXEC** enregistre le point.']),
	n('Le nom d’un terrain ou d’une balise connue remplit la position tout seul : tape `KUTAISI` dans NAME, EXEC, et vérifie.'),
	h('Coordonnées militaires (MGRS)'),
	p('Dans le formulaire, **NAV DATA** remplace les deux cases LAT et LON par une seule case MGRS. Ce que tu avais déjà tapé est converti. Accepté : 2 à 10 chiffres, espaces ou non.'),
	g(2, [E('fms_mgrs', 'Un point en MGRS.'), E('fms_erreur', 'Une erreur : la case passe en rouge et la phrase dit quoi corriger. Rien n’est perdu.')]),
	p('**CLR/DEL** efface, puis revient à la case d’avant. **SP** fait une espace. **ROUTE** abandonne sans rien changer.'),
);

page('Modifier la route',
	g('1fr 78mm', [s(['**ROUTE** pour ouvrir la page.', '**PREV** ou **NEXT** pour choisir une ligne (rien ne doit être tapé en bas).', '**EXEC** ouvre les actions sur cette ligne.', 'Presser le **chiffre** de l’action, ou la choisir puis EXEC.', '**CLR** referme sans rien faire.']) +
		w('**DELETE** demande confirmation : EXEC supprime, CLR annule.'), E('fms_actions', 'Les neuf actions.')], 5),
	t(['N°', 'Action', 'Effet'], [
		['1', 'NEW POINT AFTER', 'Insère un point juste après la ligne'],
		['2', 'NEW POINT BEFORE', 'Insère un point juste avant'],
		['3', 'EDIT: NAME, POSITION, ALT', 'Rouvre le formulaire, déjà rempli'],
		['4', 'DELETE', 'Supprime le point'],
		['5', 'DIRECT TO', 'L’avion va droit dessus, le reste de la route suit'],
		['6', 'FOLLOW ROUTE FROM HERE', 'Prépare la route à partir d’ici ; **NAV** pour la suivre'],
		['7 / 8', 'MOVE UP / MOVE DOWN', 'Monte ou descend le point d’un rang (EXEC encore : un de plus)'],
		['9', 'POSITIONS IN MGRS ou LAT / LON', 'Change l’écriture des positions de la page'],
	], [8, 40, 52]),
	h('Les saisies rapides, pour ceux qui connaissent'),
	t(['Ce qu’on tape', 'Ce que ça veut dire'], [
		['`KUTAISI` ou `KTS`', 'Un terrain, une balise, un point de la route'],
		['`N4210.50E04224.30`', 'Une position en degrés et minutes'],
		['`38TKM6234567890`', 'Une position MGRS'],
		['`KTS/090/25`', 'À 25 NM au cap 090 de KTS'],
		['`/090/25`', 'À 25 NM au cap 090 de l’avion'],
		['`MARK1` à `MARK9`', 'Un point marqué par les opérateurs'],
		['`DEL` puis EXEC', 'Supprimer le point actif'],
		['Puis **EXEC** ou **D fléché**', 'Y aller droit, ou l’ajouter en fin de route'],
	], [36, 64]),
	g('38mm 1fr', [E('fms_inconnu'), n('**Nom inconnu.** L’écran demande un second appui (`EXEC AGAIN TO CREATE`), puis ouvre le formulaire avec ce nom.') + p('Le pilote auto en mode NAV suit aussitôt la nouvelle route. Avec VNAV, il respecte aussi la colonne `ALT FT`.')], 5),
);

page('Se poser à l’ILS : préparer',
	p('L’ILS guide l’avion dans l’axe de la piste et sur la bonne pente. Le FMS règle tout : fréquence, axe, points de la route. Il reste deux boutons à presser.'),
	s(['**DEP / ARR** : la liste des terrains, du plus proche au plus loin. Choisir avec PREV et NEXT, puis **EXEC**.', 'La liste des pistes. `SUGGESTED` est la meilleure selon le vent. **EXEC** : tout est réglé.', 'Suivre la ligne **WHAT TO DO NOW** : elle change toute seule au fil du vol.']),
	g(2, [E('fms_terrains', '1. Terrains, avec leur nombre d’ILS.'), E('fms_pistes', '2. Pistes. HEADWIND : vent de face. CROSSWIND : vent de travers.'),
		E('fms_ils_loin', '3. Encore trop loin : presser NAV, [[Alt gauche]] [[2]].'), E('fms_ils_recu', '4. Signal reçu : presser APPR, [[Alt gauche]] [[3]].')]),
	t(['Ce que le FMS a réglé', 'Détail'], [['NAV 1 et la course', 'Fréquence et axe de l’ILS'], ['Point `IF`', 'Dans l’axe, à 25 NM et 6000 pieds au-dessus de la piste si tu viens de plus loin ; sinon à 15 NM et 3500 pieds'], ['Point `FA`', 'À 9 NM de la piste, 2500 pieds au-dessus d’elle. Absent si tu es déjà en finale'], ['Point `RW`', 'Le seuil de piste']], [32, 68]),
	n('**Raccourci** : taper `KUTAISI` puis DEP / ARR. Le FMS prend la meilleure piste avec ILS.'),
	n('**Destination du plan de vol** : l’approche se place au bout de la route, et l’avion continue sa route (`AFTER ROUTE`). Pour couper court : page FPL, choisir `IF`, EXEC, puis `5 DIRECT TO`.'),
);

page('Se poser à l’ILS : voler',
	p('Pour s’entraîner : mission `GLOBALEYE_ESSAI_ILS`. L’avion est déjà en l’air devant la piste.'),
	s(['Pilote auto [[Q]], automanette [[Maj gauche]] [[Q]], altitude tenue [[Alt gauche]] [[4]].',
		'**NAV** : [[Alt gauche]] [[2]]. L’avion suit la route, puis `IF` et `FA`. Pour les altitudes : baisser la molette ALT à celle de `FA`, puis **VNAV**, [[Alt gauche]] [[7]].',
		'Ralentir : vitesse vers 200 nœuds, volets 6 puis 16 ([[F]]).',
		'`SIGNAL RECEIVED` : **APPR**, [[Alt gauche]] [[3]]. `LOC` puis `GS` passent en vert en haut de l’écran de vol.',
		'Train sorti, [[G]]. Volets 30, [[F]]. Vitesse : le repère `REF` du ruban, plus 5 nœuds.',
		'CHECKLIST : la colonne LANDING doit être verte.',
		'À 200 pieds, la voix annonce « MINIMUMS ». Piste en vue : couper le pilote auto, [[Q]]. Pas en vue : [[Alt gauche]] [[T]], remise des gaz ; le pilote auto se coupe, suivre les barres roses.',
		'Vers 30 pieds, réduire et lever doucement le nez.',
		'Au sol : inverseurs [[Alt gauche]] [[R]], freins [[Z]] (ou bouton AUTOBRAKE réglé avant). Rentrer les inverseurs vers 60 nœuds.']),
	g(2, [E('pfd_approche', 'Sur l’axe et la pente : les losanges roses sont au centre.'), i('ecrans/vth_approche.jpg', 'Le même moment dans la VTH, avec la piste dessinée.')]),
	h('Si ça ne marche pas'),
	t(['Écran', 'Cause et remède'], [
		['`NO SIGNAL YET`', 'Il faut être à moins de 25 NM **et** du bon côté, devant la piste'],
		['`VISUAL APPROACH ONLY`', 'Cette piste n’a pas d’ILS : le FMS amène dans l’axe, tu finis à vue'],
		['`NAV 1 WAS CHANGED BY HAND`', 'Quelqu’un a touché la fréquence : DEP / ARR et choisir de nouveau'],
		['APPR ne capture pas', 'Il faut croiser l’axe, de préférence avec 30° d’écart et par-dessous la pente, à 10 NM ou plus'],
	], [36, 64]),
);

page('Le TACAN',
	p('Une balise militaire : elle donne une direction et une distance. Utile pour rejoindre une base ou attendre à un endroit précis.'),
	s(['**DEP / ARR**, puis **NAV DATA** : la liste des stations.', 'Choisir avec PREV et NEXT. **EXEC** règle la station.', '**EXEC** encore : l’avion va droit dessus. Puis NAV, [[Alt gauche]] [[2]].']),
	g(2, [E('fms_stations', 'Les stations, de la plus proche à la plus loin.'), E('fms_tacan', 'Station reçue. FLY RIGHT 10 DEG : tourner de 10° à droite pour rejoindre l’axe choisi.')]),
	t(['Ligne', 'Sens'], [['BEARING', 'Direction de la station'], ['DISTANCE', 'En milles nautiques'], ['COURSE TO / FROM', 'L’axe choisi, vers la station ou en s’en éloignant'], ['FLY LEFT / RIGHT', 'De quel côté tourner, et de combien']], [28, 72]),
	l(['**Raccourci** : taper le canal, `53X`, puis EXEC.', 'La portée dépend de l’altitude : très loin en croisière, 200 NM au plus, presque rien au ras du sol.', 'Les TACAN des navires et des ravitailleurs ne sont pas disponibles.']),
	h('Les autres balises'),
	p('Fréquences NAV 1 et NAV 2 à la main sur l’afficheur radio (page suivante). `AUTO` en bleu : c’est le FMS qui règle.'),
	n('Les images de ces pages viennent d’un banc d’essai qui dessine les vrais écrans du mod : les noms de terrains peuvent mélanger deux cartes.'),
);

page('Les modes des feux',
	p('Chaque feu garde son interrupteur ON / OFF. Quatre façons d’éclairer se choisissent au clavier : le vrai avion n’a pas de bouton pour ça. **A** est le réglage normal. Les touches s’assignent dans les réglages de DCS, catégorie `Systems` : « Feux de navigation : mode A B C D », et les deux autres.') +
	t(['Feu', 'A', 'B', 'C', 'D'], [
		['`NAV`', 'Fixe', 'Fixe, en veilleuse', 'Clignotant', 'Clignotant, en veilleuse'],
		['`BEACON`', 'Un éclat', 'Deux éclats', 'Rapide', 'Lent'],
		['`STROBE`', 'Deux éclats', 'Un éclat', 'Trois éclats', 'Quatre éclats'],
	], [24, 16, 20, 18, 22]) +
	i('blocs/feux_ext.jpg', 'Les interrupteurs, n° 13.', 90),
	n('Même catégorie, même façon de faire : « Feux de formation » (un cran de plus à chaque appui, puis éteints), « Essuie-glaces » (arrêt, lents, rapides) et « Largage carburant ».'),
);

page('La VTH et la caméra avant',
	g('1fr 84mm', [p('La VTH est la vitre devant tes yeux. Elle s’allume une vingtaine de secondes après les centrales à inertie. Il y en a **une pour chaque pilote**, avec ses propres boutons.') +
		t(['Commande', 'Effet'], [['`HUD`, `CONTRAST` : au bout du bandeau et au panneau latéral', 'Les chiffres et les traits verts'], ['`EVS`, `EVS CTRST`, à côté', 'La caméra seulement']], [52, 48]) +
		p('Au clavier : [[Alt gauche]] [[,]] allume ou coupe la caméra **de ta place**.'), i('ecrans/vth_croisiere.jpg', 'En croisière : vitesse à gauche, altitude à droite, cap et modes en haut. Les petits repères posés sur les échelles sont la vitesse et l’altitude choisies.')], 5),
	h('Ce que montre la caméra'),
	l(['Le devant de l’avion, en vert, posé sur le paysage. Elle est fixe, dans l’axe du nez ; près du sol, l’image paraît un peu trop basse.', 'La piste dessinée apparaît toute seule près d’un terrain, même sans caméra.', '**Caméra infrarouge**, pour naviguer de nuit. Le chaud est clair.', 'La page `CAMERA` du bloc M dit si elle est prête (`INFRARED CAMERA`).', 'Elle coûte des images par seconde : l’éteindre quand elle ne sert pas.']),
	r('jeu/poste_plafond.jpg', 88, 'En jeu : à gauche la VTH du pilote, à droite celle du copilote, et le plafond. Un clic sur le bras la replie.', '50% 50%'),
	n('Rien dans la VTH ? Vérifier les centrales à inertie, puis la molette de luminosité des symboles.'),
);

page('Les radios',
	g('46mm 46mm 1fr', [E('radio_com', 'Page COM'), E('radio_nav', 'Page NAV'), p('Deux afficheurs, un par pilote, sur le bandeau. En vert la fréquence **active**, en bleu celle **en attente**.') + p('Touches sans nom, de haut en bas. À gauche : **COM 1, NAV 1, ATC 1**, page suivante. À droite : **COM 2, NAV 2, ATC 2**. Volume : `HDPH`, au pylône (bloc C).')], 5),
	h('Changer de fréquence'),
	s(['Presser la touche COM 1 (ou COM 2).', 'Tourner `TUNE/DATA` jusqu’à la bonne valeur en bleu. Tourner vite avance par mégahertz.', 'Appui court sur `TUNE/DATA` : la bleue devient active.', 'Presser COM 1 encore : on émet sur cette radio, `TX` s’affiche.']),
	t(['Appui long sur TUNE/DATA', 'Effet'], [['Page COM', 'Passe d’un canal de la mission au suivant (`CH 3`)'], ['Page NAV', 'Rend la main au FMS : `AUTO`'], ['Page ATC', 'Envoie IDENT au contrôle ; la touche `IDENT` aussi']], [35, 65]),
	h('Parler'),
	t(['Action', 'Commande'], [['Menu radio de DCS (tour, ravitailleur…)', '[[*]]'], ['Alternat : tenu, on parle ; coup bref, menu radio', '[[Ctrl droite]] [[*]], ou bouton du volant']], [55, 45]),
	h('Le casque'),
	p('**Clique sur ton casque**, posé à côté du siège, pour le mettre. Pour le reposer, clique sur son crochet. Sans casque : ni radio, ni parole. Avec : les bruits de l’avion baissent. Moteurs déjà en marche, le pilote l’a sur la tête.'),
	p('**La planchette** : un clic la fait passer du tableau de bord au volant, puis sur le côté ; clic droit pour revenir. Elle montre le bloc-notes de DCS, avec ses touches habituelles pour tourner les pages.'),
	p('**Passer les commandes** : un seul pilote tient l’avion à la fois. Celui qui veut piloter clique au centre du volant ; l’autre accepte en cliquant au centre du sien. Sans réponse du copilote, le commandant reprend au bout de 12 secondes. Touche à choisir : « Demander ou donner les commandes ».'),
	h('SRS, la radio entre joueurs'),
	p('Le mod donne à SRS ses radios COM 1 et COM 2, l’interphone et son transpondeur, si SRS 2.5 (ou plus récent) est installé chez toi.')+p('**Interphone** : interrupteur `INTERCOM` du panneau latéral. `ALL` : tout l’avion. `COCKPIT` : les deux pilotes seulement. Parler : [[Ctrl droite]] [[Maj droite]] [[*]]. Casque posé, rien ne passe.'),
	w('VHF 3, HF et SATCOM sont des indicateurs : les boutons s’allument, mais aucune de ces radios n’existe dans DCS.'),
);

page('Transpondeur et IFF',
	p('Le transpondeur répond aux radars qui nous interrogent : « qui es-tu, à quelle altitude ? » Le **mode 4** est la réponse secrète entre amis. L’IFF des opérateurs pose la même question aux autres.'),
	g('98mm 1fr', [E('bas_27_iff', 'Page XPDR / IFF : à gauche ce que nous répondons, à droite notre interrogateur.'), E('radio_atc2', 'L’afficheur radio, touche ATC 2.')], 5),
	h('Régler un code'),
	s(['La touche ATC 2 ouvre la page, puis passe à la ligne suivante.', 'La molette `TUNE/DATA` prépare la valeur en bleu.', 'Appui court : la valeur est envoyée. Même code une deuxième fois : le mode s’allume ou s’éteint.', 'Appui long : IDENT.']),
	t(['Ligne', 'Sens'], [
		['MODE 1, 2', 'Codes militaires de mission'], ['MODE 3/A', 'Code du contrôle aérien, 4 chiffres'], ['MODE C', 'Notre altitude. Il faut le bouton TCAS sur ALT, TA ou TA/RA'], ['EMERGENCY', 'Détresse, code 7700'],
	], [24, 76]),
	h('Le mode 4 et sa clé'),
	l(['La clé se charge **au sol** : laisser le mode 4 sur ON environ 5 secondes. `READY` s’affiche.', '**HOLD** la garde si le courant se coupe. Sans HOLD, une coupure de plus de 3 secondes l’efface.', '**ZERO** l’efface volontairement. Elle ne se recharge pas en vol.', '`NOT READY` : la clé manque. `NOT ANSWERING` : on nous interroge et nous ne répondons pas.']),
	w('`NO REPLY DOES NOT MEAN HOSTILE` : un avion qui ne répond pas n’est pas forcément un ennemi. Les avions de l’ordinateur n’ont pas de codes : le jeu ne donne que leur camp.'),
	n('IDENT, mode 4 ON/HOLD, 7700 et ouverture de la page peuvent être mis sur des touches de ton choix : aucune n’est réglée d’avance.'),
);

// =============================================================== 6
chapitre('Alertes et pannes', 'vues/v04_nuit_pluie.jpg', 'Une alarme sonne : quoi lire, quoi faire d’abord, et comment s’entraîner.');

page('Une alarme sonne',
	g('1fr 84mm', [s(['**Garder l’avion en vol** : ailes à plat, vitesse, altitude.', 'Lire la liste en haut à droite de l’écran moteurs.', 'Presser `WARNING` ou `CAUTION` devant toi pour faire taire le carillon.', 'Traiter d’abord le **rouge**, puis l’orange.', 'Ouvrir la page du système touché.']) +
		t(['Couleur', 'Sens'], [['Rouge', 'Agir maintenant'], ['Orange', 'Agir bientôt'], ['Bleu ou blanc', 'Information']], [35, 65]), E('eicas_panne', 'Quatre lignes : trois à traiter, une information.')], 5),
	p('Plus de 14 lignes : la touche `CAS` du clavier montre la suite. `CLR CAS` (bloc M) acquitte tout. Une ligne disparaît quand la cause a disparu.'),
	h('Les alertes rouges'),
	t(['Alerte', 'Que faire'], [
		['L ENGINE FIRE, R ENGINE FIRE', 'Voir la page suivante : gaz réduits, tirette'],
		['APU FIRE', 'Tirette `PULL` du milieu (n° 16) : elle vide aussi une bouteille'],
		['DUAL ENGINE FAIL', 'Garder plus de 200 nœuds, `IGNITION` (n° 5) sur ON, L et R d’ENGINE RUN sur OFF puis ON. Sinon l’APU, puis encore OFF et ON. L’éolienne RAT sort seule'],
		['CABIN ALTITUDE, DON OXY MASKS', '`MIC` sur `MASK` à côté de toi (masque sur le visage), `PAX OXYGEN` (n° 8, sous capot) pour la cabine, descendre sous 10 000 pieds'],
		['HYD 1-2-3 LO PRESS', 'Plus de pression : `RAT` (trappe L) puis `EMER HYD` (bloc O), plus de 125 nœuds'],
		['L ENG OIL PRESS, R ENG OIL PRESS', 'Réduire ce moteur, le couper si la pression ne revient pas'],
		['BATTERY ONLY', 'Remettre un générateur ou l’APU, vite. Sinon `RAT GEN` (n° 1) ou `RAT`'],
		['GEAR DISAGREE', 'Le train n’est pas où il devrait. Rentrer et ressortir, sinon sortie de secours (page suivante)'],
		['CONFIG FLAPS', 'Au décollage : volets 6 ou 16'],
		['CONFIG STAB TRIM', 'Au décollage : stabilisateur dans la zone verte'],
		['CONFIG SPOILERS', 'Au décollage : aérofreins rentrés, [[B]]'],
		['PARKING BRAKE ON', 'Au décollage : [[Maj gauche]] [[Z]]'],
	], [40, 60]),
);

page('Un missile arrive : les contre-mesures',
	g('1fr 84mm', [p('Sous chaque flanc, derrière les ailes : quatre blocs de 30 cases. En tout 120 leurres (rouges, contre les missiles infrarouges) et 120 paillettes (contre les missiles radar).') +
		h('Avant la zone dangereuse') +
		s(['`SELF PROT` sur ON, au pylône (bloc N). Sans lui, rien ne part.', '`MODE` au pylône, ou [[Alt gauche]] [[A]].', '`PROGRAM`, ou [[Ctrl gauche]] [[A]].', '`JAMMER`, ou [[E]] : brouilleur.']) +
		h('Quand la voix dit « MISSILE »') +
		s(['Presser `PGM`, ou [[A]] : le programme choisi part.', 'Virer pour mettre le missile sur le côté, descendre.']),
		i('blocs/contre_mesures.jpg', 'Le panneau, à l’arrière du pylône (bloc N).', 84) + E('pfd_missile', 'Le bandeau rouge : sorte, direction en heures, distance.')], 5),
	t(['Mode', 'Ce qu’il fait'], [['**OFF**', 'Rien ne part'], ['**MAN** (au départ)', 'Alerte seulement. C’est toi qui largues'], ['**SEMI**', '`CONFIRM ?` s’affiche à l’alerte : [[A]] pour accepter'], ['**AUTO**', 'Largue seul tant que la menace dure : toutes les 5 secondes, cinq programmes au plus. Un nouveau missile relance le compte']], [26, 74]),
	t(['Programme', 'Contenu'], [['FLARES', '8 leurres en 2 secondes'], ['CHAFF', '8 paillettes en 2 secondes'], ['**MIXED** (au départ)', '8 de chaque'], ['HEAVY', '24 de chaque en 2 secondes : cinq fois, et c’est vide'], ['PREVENT', '1 leurre toutes les 2 secondes, 10 fois : zone à risque'], ['CORRIDOR', '2 paillettes par seconde pendant 12 secondes']], [26, 74]),
	p('Une seule cartouche : `FLARE` ou [[Suppr]], un leurre ; `CHAFF` ou [[Inser]], une paillette. `PGM` clignote quand le mode SEMI attend ta réponse.'),
	n('Rien ne part au sol. L’opérateur 3 a les mêmes commandes sur sa page ESM. Les missiles infrarouges ne sont signalés qu’en solo ou chez l’hôte ; sinon `MSL WARNER N/A`, et seuls les tirs guidés au radar sont annoncés.'),
);

page('Qui me vise, et que lancer ?',
	p('Dès qu’un radar te verrouille ou qu’on te tire dessus, la page SELF PROT s’affiche seule sur l’écran du bas, et la page ESM sur l’écran de l’opérateur 3. La page d’avant revient 8 secondes après la fin de la menace. Si tu changes de page, l’avion n’insiste pas jusqu’à la menace suivante.'),
	E('bas_26_autoprot', 'Flèche rouge : un missile infrarouge arrive de derrière, à 3,2 milles. Flèche ambre : un Su-27 te verrouille, devant à droite.', 77),
	t(['Sur l’écran', 'Ce que cela veut dire'], [['**Flèche ambre**, `LOCKED`', 'Un radar te suit, personne n’a encore tiré'], ['**Flèche rouge**, `LAUNCH` ou `MISSILE`', 'On te tire dessus. Le losange blanc est le missile : il avance vers le centre'], ['**Cercle rouge**', 'Jusqu’où tire un site sol-air. En tirets : sa place n’est pas sûre. `INSIDE … ZONE` : tu es dedans'], ['**Ellipse orange**', 'Où se trouve le site. Elle rétrécit en volant droit, le site sur le côté'], ['`USE …` en vert', 'Ce qu’il faut lancer, et ton programme en contient'], ['`SET …` en ambre', 'Ce qu’il faut lancer, mais ton programme n’en contient pas : change-le'], ['`NO … LEFT` en rouge', 'Il n’en reste plus']], [36, 64]),
	t(['La menace', 'Le conseil'], [['Missile infrarouge', 'FLARES'], ['Missile radar, ou tir d’un radar', 'CHAFF'], ['Les deux à la fois', 'FLARES + CHAFF'], ['Nature inconnue', 'Moins de 5 milles : FLARES. Plus loin : CHAFF']], [50, 50]),
	p('C’est un conseil : AUTO lance toujours le programme choisi. Un avion ami n’affiche rien.'),
);

page('Les urgences, geste par geste',
	g(2, [h('Feu moteur') + s(['Manette de ce moteur au ralenti.', 'Tirer sa poignée rayée jaune et noir (n° 16) : coupe son carburant et, une seconde après, vide une bouteille d’extincteur. À gauche le moteur gauche, à droite le droit.', 'Encore du feu : repousser la poignée, puis la tirer à nouveau. Il y a deux bouteilles.', 'Se poser au plus près.']) + i('blocs/tirettes_feu.jpg', '', 74),
		h('Le train ne sort pas') + s(['Vérifier la vitesse (moins de 250 nœuds) et la page HYD.', 'Tirer `LG MAN REL`, poignée rouge de la trappe du pylône (bloc L).', 'Attendre une quinzaine de secondes : les roues tombent par leur poids.', 'Trois indications vertes, sinon atterrissage très doux.']) + i('blocs/trappe_secours.jpg', '', 74)], 6),
	g(2, [h('Plus de courant') + s(['Page ELEC AC : quels générateurs manquent ?', 'Remettre `GEN 1` à `GEN 4` sur ON.', 'Lancer l’APU, puis `APU GEN`.', 'Rien ne revient : `RAT GEN` (n° 1) si un moteur tourne encore, ou `RAT` en gardant plus de 125 nœuds.']),
		h('Fuite de carburant') + s(['Page FUEL : quel réservoir se vide ?', '`WING XFER` (n° 6) vers le côté qui manque, seulement si la fuite est petite.', '`WING XFER` sur OFF une fois l’équilibre revenu.', '`FUEL LO QTY` : moins de 1500 kg, se poser.'])], 6),
	h('Avion trop lourd pour se poser'),
	p('Touche « Largage carburant : ouvrir / fermer », à assigner dans les réglages de DCS (`Systems`). Le carburant part en vol seulement, et le largage s’arrête à 1500 kg par aile. `FUEL JETTISON ON` reste affiché : ne pas l’oublier.'),
	h('Stabilisateur qui s’emballe'),
	p('Couper `STAB CH1` et `CH2` au pylône (bloc J, sous leurs capots transparents), puis piloter avec les gaz et la profondeur. En remettre un à la fois.'),
);

page('Les alertes orange et les avis',
	t(['Alerte orange', 'Que faire'], [
		['L ENG FAIL, R ENG FAIL', 'Vol sur un moteur. Relancer si rien n’a brûlé : plus de 200 nœuds, `IGNITION` sur ON, son interrupteur ENGINE RUN sur OFF puis ON'],
		['ENG VIB, COWL ICE', 'Réduire ce moteur ; givre : `L COWL`, `R COWL` sur ON'],
		['HYD 1, 2, 3 LO PRESS, HYD LO QTY', 'Pompe du circuit sur ON ; prévoir train de secours si c’est le circuit 3'],
		['GEN 1 à 4 OFF, GEN OVERLOAD', 'Remettre le bouton ; sinon APU et `APU GEN`'],
		['BATT LO CHARGE, BATT MASTER OFF', '`BATT MASTER` sur ON, un générateur en marche'],
		['FUEL LO PRESS, FUEL PUMP OFF', 'Les deux `PRI PUMPS` (n° 6) sur ON'],
		['FUEL IMBALANCE', 'Plus de 450 kg d’écart : `WING XFER`'],
		['PACK OFF, CABIN DIFF PRESS', 'L PACK, R PACK sur AUTO ; `AUTO/MAN` (n° 15) éteint'],
		['FLAP OVERSPEED, GEAR OVERSPEED', 'Ralentir ou rentrer'],
		['HI SPD USE SPOILERS', 'Trop vite, gaz déjà réduits par l’automanette : sortir les spoilers, [[B]]'],
		['FLAPS FAIL', 'Volets bloqués : approche plus rapide, piste longue'],
		['BRAKES OVHT', 'Freins au-dessus de 420 °C : laisser refroidir avant de repartir'],
		['WING ICE, WSHLD ICE, PITOT HEAT OFF', '`WING` (n° 9) et `WINDSHIELD HEAT` (n° 14) sur ON ; sondes : `ENGINE RUN` sur ON'],
		['IRS 1 à 3 FAIL, ADC 1 à 3 FAIL', '`IRS` ou `ADC` au pylône (bloc D) : les écrans prennent une autre source'],
		['YAW DAMPER OFF, AP DISCONNECT', 'Remettre `YD` ; reprendre l’avion en main'],
		['MISSION OVHT', '`COOLING` sur ON, attendre que les baies refroidissent'],
		['CREW OXY LO PRESS, PAX MASKS DOWN', 'Descendre sous 10 000 pieds'],
		['BLEED LEAK', 'Air chaud qui fuit : `L ENG BLEED` ou `R ENG BLEED` (n° 10) sur OFF'],
		['DOOR OPEN, SPOILERS EXTENDED, RAT DEPLOYED', 'Porte ouverte, aérofreins sortis près du sol, éolienne sortie'],
	], [42, 58]),
	h('Avis bleus courants'),
	t(null, [['MISSION PWR SHED', 'Pas assez de courant : il faut deux générateurs moteur, et `CABIN POWER` (n° 8) sans `OFF` allumé'], ['MISSION COOL OFF', '`COOLING` est coupé'], ['NOSE STEER OFF', '`NOSE STEER` sur ARM pour tourner au sol'], ['HYD PUMPS NOT AUTO', 'Une pompe est restée sur OFF'], ['EMER BUS ON BATT', 'Le secours vit sur les batteries : le temps est compté']], [42, 58]),
);

page('S’entraîner aux pannes, dégâts',
	h('Choisir une panne dans l’éditeur de mission'),
	p('Cliquer sur l’avion, onglet des pannes : 20 au choix, avec leur heure et leur probabilité. Ou voler la mission `GLOBALEYE_ESSAI_PANNES`.'),
	t(['Famille', 'Pannes'], [
		['Moteurs', 'Moteur gauche, moteur droit, feu gauche, feu droit, APU'], ['Courant', 'Générateurs 1, 2, 3, 4'], ['Hydraulique', 'Fuites 1, 2, 3'], ['Carburant', 'Fuite'], ['Commandes', 'Volets bloqués, train principal gauche bloqué'], ['Instruments', 'Centrales à inertie 1, 2, 3 ; données air 1, 2'],
	], [24, 76]),
	g(3, [E('panne_ac', 'AC ELEC avec des générateurs perdus.'), E('panne_hyd', 'HYD avec un circuit en fuite.'), E('panne_eng', 'ENGINE avec un moteur arrêté.')]),
	h('Si l’avion est touché'),
	t(['Pièce perdue', 'Ce qui se passe'], [
		['Bout d’aile', 'Il bascule de ce côté : manche à l’opposé, garder de la vitesse. On peut rentrer'],
		['Milieu ou racine de l’aile', 'Il se retourne en quelques secondes : évacuer'],
		['Profondeur', 'Piloter avec le compensateur de stabilisateur et les gaz'],
		['Un aileron, ou la direction', 'Il reste pilotable, moins vif'],
		['Haut de la dérive', 'Le stabilisateur part avec : perdu'],
	], [30, 70]),
	h('Oxygène : combien de temps ?'),
	p('Sans masque, l’équipage perd ses moyens. Vers 25 000 pieds, quelques minutes. À 35 000 pieds, moins d’une minute. Avec le masque : deux heures de réserve.'),
);

page('Si quelque chose ne marche pas',
	t(['Ce que je vois', 'Ce qu’il faut faire'], [
		['Un clic fait tourner la vue', '[[Alt gauche]] [[C]]'],
		['Rien ne s’allume', '`BATT MASTER` sur ON (n° 1), ou le démarrage automatique'],
		['Les touches du clavier ne pilotent pas', 'Tu es assis à l’arrière : [[1]]'],
		['L’APU ne démarre pas', '`BATT MASTER` sur ON ; tirette coupe-feu du milieu rentrée ; attendre 30 s après le clic'],
		['Le démarrage automatique s’arrête', 'Le relancer : [[Windows gauche]] [[Début]]. Il reprend ce qui manque'],
		['START n’a aucun effet', '`APU ON` affiché ? XBLEED sur AUTO ? Tirette coupe-feu rentrée ?'],
		['Le moteur tourne sans s’allumer', 'L ou R d’ENGINE RUN sur ON à 20 % de N2 ; pompes carburant sur AUTO ; `CRANK` éteint'],
		['HDG ou ATT en rouge', 'Centrales en cours d’alignement : 2 minutes, avion immobile'],
		['L’avion ne tourne pas au sol', 'NOSE STEER sur ARM, vitesse sous 10 nœuds'],
		['L’avion n’avance pas', 'Frein de parc : [[Maj gauche]] [[Z]]'],
		['Le pilote auto ne suit pas la route', 'Il faut AP **et** NAV : [[Q]], puis [[Alt gauche]] [[2]]'],
		['L’avion ne monte pas', 'Régler ALT, puis [[Alt gauche]] [[6]]'],
		['La VTH est vide', 'Luminosité des symboles, centrales à inertie'],
		['Les postes arrière sont noirs', 'MSN PWR et COOLING sur ON, deux générateurs moteur, `CABIN POWER` sans `OFF`, interrupteur du poste'],
		['Pas de véhicules ni de navires sur le radar', 'Le fichier GlobalEyePasserelle.lua manque, ou le serveur interdit d’exporter les objets'],
		['L’avion n’est pas dans la liste de DCS', 'Rouvrir l’installeur : il répare les fichiers manquants'],
	], [42, 58]),
	n('Besoin d’aide ? Le journal de DCS est `Saved Games\\DCS\\Logs\\dcs.log`. Les lignes du mod commencent par GLOBALEYE.'),
);
}
