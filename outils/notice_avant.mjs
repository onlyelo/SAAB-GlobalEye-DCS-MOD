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
		i('jeu/bulle_apu.jpg', 'La bulle d’aide, ici sur le bouton de l’APU.')]),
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
	r('jeu/poste_sol.jpg', 84, 'Le poste vu de la place du pilote.'),
	h('Quel écran montre quoi'),
	t(['Écran', 'Contenu', 'Page'], [
		['Devant chaque pilote', 'Le vol : horizon, vitesse, altitude, cap', 'Écran de vol'],
		['Au milieu', 'Moteurs, volets, train, carburant, et la liste des alertes', 'Écran moteurs'],
		['En bas, au milieu', 'Le seul qui a un menu : la carte, le plan de vol, ou une page de l’avion', 'Écran du bas'],
		['La vitre devant les yeux (VTH)', 'Les informations de vol en vert, et la caméra avant', 'VTH'],
		['Sous le pare-brise (bandeau)', 'Vitesse, cap, altitude choisis pour le pilote automatique', 'Pilote automatique'],
		['Petits afficheurs du bandeau', 'Radios, balises, transpondeur', 'Radios'],
		['Petit horizon à côté du train', 'Horizon de secours, s’il ne reste que lui', ''],
		['Tablettes, une par pilote', 'Cinq fiches, une carte, et tes propres images', ''],
	], [30, 50, 20]),
	h('Les tablettes'),
	l(['Clic gauche dessus : page suivante. Clic droit : page précédente. Au clavier, pour celle de gauche : [[Alt droite]] [[$]] et [[Alt droite]] [[^]].', 'Tes images PNG ou JPG se posent dans `Saved Games\\DCS\\KNEEBOARD\\GlobalEye_FR`.', 'Fiche 2 : ne tiens pas compte de la ligne « Spoilers : ARMED », les aérofreins doivent être **rentrés** au décollage.']),
);

page('Le plafond',
	g('112mm 1fr', [i('poste/plan_plafond.jpg'),
		p('Toute la notice donne l’adresse d’un bouton ainsi : **rangée, bloc**. La rangée 1 est contre le pare-brise, la 7 est au-dessus de ta tête.') +
		t(['Où', 'Quoi'], [
			['1, bloc 1', 'Feux de position, avec leur mode. `FORM` : molette des bandes de vol en formation'],
			['1, bloc 2', 'Feux anticollision : `BEACON` rouge, `STROBE` blanc, chacun avec son mode'],
			['1, bloc 3', 'Phares et feu de roulage'],
			['1, bloc 4', 'Éclairage de l’aile, signaux cabine'],
			['2, bloc 1', 'Chauffage des vitres et des sondes, dégivrage'],
			['2, bloc 4', 'Batteries et prise de parc'],
			['3, bloc 1', 'Essuie-glaces, air de dégivrage'],
			['3, bloc 3', 'Pompes à carburant et transfert'],
			['3, bloc 4', 'Générateurs'],
			['4, bloc 1', 'Oxygène'],
			['4, bloc 3', 'Pompes hydrauliques'],
			['5, bloc 2', 'Démarrage des moteurs'],
			['5, bloc 3', 'APU (petit moteur de bord)'],
			['5, bloc 4', 'Pressurisation à la main'],
			['6, bloc 2', 'Extincteurs'],
			['6, bloc 3', 'Radar, caméra, Liaison 16'],
			['7, bloc 1', 'Centrales à inertie'],
		], [30, 70]) +
		n('Les capots rouges se soulèvent d’un premier clic.')], 5),
);

page('Le pylône central',
	g('118mm 1fr', [i('poste/plan_pylone.jpg'),
		t(['Bloc', 'Rôle'], [
			['Claviers', 'Taper dans le calculateur de vol (FMS). Un par pilote, mêmes effets'],
			['CURSOR', 'Menu de l’écran du bas'],
			['SYSTEM PAGES', 'Un bouton par page'],
			['REVERSION', 'Secours si un écran ou une centrale tombe'],
			['THRUST', 'Gaz, aérofreins, L ENG et R ENG'],
			['MONITOR, TRANSMIT', 'Pilote : radios écoutées, radio d’émission'],
			['COUNTER-<br>MEASURES', 'Leurres, paillettes, brouilleur : partie 6'],
			['TRIM', 'Trim (compensateurs)'],
			['RADAR / LIGHTING', 'TCAS et éclairage'],
			['PARK BRAKE, FLAPS', 'Frein de parc, volets 0, 6, 16, 30'],
			['STAB / NOSE WHEEL', 'Direction de la roue avant'],
			['EMERGENCY', 'Éolienne RAT, générateur et hydraulique de secours'],
			['DATALINK', 'Liaison de données'],
		], [38, 62]) +
		n('À gauche du siège et à droite, les consoles portent l’éclairage : planche, écrans, sol.')], 5),
);

// =============================================================== 2
chapitre('Démarrer', 'vues/v08_moteur.jpg', 'Trois minutes en automatique, ou seize étapes à la main avec les planches de bord sous les yeux.');

page('Démarrage automatique',
	s(['Assis à la place 1, au sol, presser [[Windows gauche]] [[Début]].', 'Ne plus toucher à rien pendant environ 3 minutes. Un message dit où il en est.', 'Attendre « Démarrage auto terminé. Volets 16, frein de parc serré. »', 'Régler l’altitude, desserrer le frein de parc avec [[Maj gauche]] [[Z]], rouler.']),
	p('Le même raccourci pendant la séquence l’interrompt. Pour tout éteindre au parking : [[Windows gauche]] [[Fin]].'),
	p('**De nuit, avion éteint :** Alt gauche + L allume la lampe torche. Elle suit ton regard et marche sans batterie. Même touche pour l’éteindre.'),
	h('Vérifier que tout est prêt'),
	p('Écran du bas : bouton `SUMRY` pour le résumé, puis `CHECK LIST`. Chaque ligne faite passe en vert toute seule. Une ligne blanche avec un mot bleu reste à faire.'),
	g(2, [E('bas_01_status', 'STATUS : l’avion en un coup d’œil.'), E('sol_check', 'CHECKLIST : avant démarrage, après démarrage, décollage, atterrissage.')]),
	h('Ce que fait la séquence'),
	t(['Ordre', 'Étape', 'Résultat à l’écran'], [
		['1', 'Batteries, centrales à inertie, feux', 'Les écrans s’allument et font leur autotest, une dizaine de secondes'],
		['2', 'APU, son générateur, les pompes', '`APU ON` dans la liste de l’écran moteurs'],
		['3', 'Moteur droit, puis moteur gauche', '`R ENG START`, puis N2 qui monte vers 62 %'],
		['4', 'Quatre générateurs, APU coupé', 'GEN 1 à 4 en vert'],
		['5', 'Dégivrage, roue avant, lacet, volets, systèmes de mission', 'CHECKLIST presque toute verte'],
	], [10, 45, 45]),
	n('Au départ, `ATT` et `HDG` sont en rouge : c’est normal. L’horizon revient après 20 secondes, le cap après 2 minutes, avion immobile.'),
);

page('À la main, 1 : le courant et l’APU',
	g('88mm 1fr', [i('poste/p1_courant.jpg'),
		s(['**FWD BATT** et **AFT BATT** sur ON. Les écrans s’allument.',
			'**IRS 1, 2, 3** : un seul clic sur chacune, à la suite. Le bouton s’allume en **bleu, NAV**. Horizon après 20 s, cap après 2 min : ne pas rouler avant.',
			'Feux **NAV** et **BEACON** : on prévient que l’avion vit.',
			'**APU** : un clic gauche. Le bouton passe par START puis revient seul sur ON. Attendre `APU ON`, environ 25 s.',
			'**APU GEN** sur ON : l’avion a son propre courant.',
			'Pompes sur **AUTO** : L PUMP et R PUMP (carburant), PUMP 1B, 2B, 3A, 3B (hydraulique).']) +
		h('Aussi, si ce n’est pas déjà fait') +
		l(['Oxygène **CREW** et **PAX** sur ON (rangée 4, bloc 1).', '**X-BLEED** sur AUTO (rangée 4, bloc 2) : il amène l’air de l’APU aux moteurs.', 'Frein de parc : déjà serré au départ.']) +
		h('L’APU, c’est quoi ?') + p('Un petit moteur dans la queue. Il donne le courant et l’air comprimé qui lancent les deux grands moteurs. On le coupe ensuite.') +
		p('**IRS, trois états** : bleu = NAV, vert = ATT (horizon seul, sans cap), éteint = OFF. Chaque clic passe au suivant. En vert par erreur ? Deux clics ramènent en bleu, l’attente recommence.')], 5),
	g(2, [E('eicas_demarrage', 'Écran central : l’APU qui monte et le décompte de chaque centrale. `READY` : prête. Ici, IRS 3 est en ATT.'), E('sol_apu', 'Page APU, bouton `APU` de SYSTEM PAGES : elle marche dès les batteries. Prêt après le trait, à 95 %.')]),
);

page('À la main, 2 : les moteurs',
	i('poste/p2_moteurs.jpg', '', 92),
	s(['**R START** : un appui. `IN PROG` s’allume, le démarreur tourne.',
		'Regarder **N2** sur l’écran moteurs. À **20 %**, lever **R ENG** sur ON (pylône, sous les manettes). Le carburant arrive, le moteur s’allume.',
		'Attendre que N2 se stabilise vers **62 %**.',
		'Même chose à gauche : **L START**, puis **L ENG** à 20 % de N2.'], 7),
	g('1fr 62mm', [E('eicas_sol', 'Les deux moteurs au ralenti : N2 vers 62 %, huile en pression, aucune alerte orange.'),
		n('**IN PROG** veut dire « démarrage en cours ». Il s’éteint tout seul quand le moteur tourne. S’il s’éteint sans que le moteur tourne, il manquait R ENG ou L ENG.') +
		w('**Rien ne bouge après START ?** Il manque de l’air ou du courant : `APU ON` est-il affiché, et X-BLEED sur AUTO ?') +
		w('Le démarreur s’arrête au bout de 60 secondes. Attendre un peu, puis recommencer.')], 5),
);

page('À la main, 3 : avant de rouler',
	g('88mm 1fr', [i('poste/p3_fin.jpg'),
		s(['**GEN 1, 2, 3, 4** sur ON.', '**APU GEN** sur OFF, puis **APU** : un clic droit pour l’arrêter.', '**PROBES**, **L WSHLD** et **R WSHLD** sur ON : sondes et vitres chauffées.', '**NOSE STEER** sur ARM : le palonnier braque la roue avant.', '**YD** : amortisseur de lacet, sur le bandeau.', '**Volets 16** : [[F]] deux fois, ou le levier.'], 11) +
		h('Givre') + p('Dans un nuage entre 5 et −25 °C, la glace se forme sur les moteurs et les ailes. **MODE** du bloc WIPERS / ANTI-ICE AIR (rangée 3, bloc 1) sur AUTO s’en occupe tout seul en vol.') +
		h('Les systèmes de mission') + i('poste/p5_mission.jpg') +
		s(['**MSN PWR** et **COOLING** sur ON.', '**RADAR**, **EO/IR** (caméra), **LINK 16** et **SELF PROT** sur ON.']) +
		w('Il faut au moins deux générateurs moteur. Sans COOLING, les postes arrière se coupent après environ 6 minutes.')], 5),
);

// =============================================================== 3
chapitre('Voler', 'vues/v02_mer_de_nuages.jpg', 'Rouler, décoller, laisser faire le pilote automatique, et savoir lire les deux écrans qui comptent.');

page('Rouler et décoller',
	i('poste/p4_roulage.jpg', '', 68),
	s(['Feux **TAXI** et **STROBE** sur ON.',
		'Frein de parc desserré : [[Maj gauche]] [[Z]]. Un peu de gaz, puis revenir au ralenti dès que l’avion roule.',
		'Virages : ralentir sous **10 nœuds**. La roue avant braque de moins en moins avec la vitesse.',
		'Molette **ALTITUDE** : choisir l’altitude à atteindre.',
		'Aligné sur la piste : bouton **TO/GA** des manettes ou [[Alt gauche]] [[T]] (mode décollage), **puis** bouton rouge des manettes, bouton **AT** du bandeau ou [[Maj gauche]] [[Q]] (automanette). Les gaz avancent tout seuls. À la main : gaz à fond.',
		'Vers **115 nœuds** à 34 tonnes, tirer doucement jusqu’à 12° de cabré.',
		'Le vario est positif : train rentré, [[G]].',
		'20 nœuds de plus : volets rentrés, [[Ctrl gauche]] [[F]] deux fois.',
		'Pilote automatique : [[Q]]. Suivre la route : [[Alt gauche]] [[2]].']),
	h('Les vitesses à ne pas dépasser'),
	g(2, [t(['Configuration', 'Maximum'], [['Volets 6', '225 kt'], ['Volets 16', '210 kt'], ['Volets 30', '185 kt'], ['Train sorti', '250 kt'], ['Tout rentré', '340 kt indiqués, soit environ 890 km/h réels à 25 000 ft']], [50, 50]),
		n('Valeurs estimées : le radar sur le dos freine l’avion par rapport au jet d’affaires d’origine.') + w('`CONFIG FLAPS`, `CONFIG SPOILERS` ou `PARKING BRAKE ON` en rouge quand tu mets les gaz : réduis, corrige, recommence.')]),
);

page('Le pilote automatique',
	i('blocs/bandeau_centre.jpg', 'Le milieu du bandeau, sous le pare-brise. Une petite barre s’allume sur chaque mode en marche.'),
	t(['Je veux…', 'Touche', 'Bouton'], [
		['Engager ou couper le pilote auto', '[[Q]]', 'AP'],
		['Le couper d’un coup, comme sur le volant', '[[Alt gauche]] [[Q]]', 'bouton du volant'],
		['Laisser l’avion gérer les gaz', '[[Maj gauche]] [[Q]]', 'AT'],
		['Tenir le cap de la molette HEADING', '[[Alt gauche]] [[1]]', 'HDG'],
		['Suivre la route du plan de vol', '[[Alt gauche]] [[2]]', 'NAV'],
		['Faire l’approche ILS', '[[Alt gauche]] [[3]]', 'APPR'],
		['Rester à cette altitude', '[[Alt gauche]] [[4]]', 'ALT'],
		['Monter ou descendre à un vario choisi', '[[Alt gauche]] [[5]]', 'V/S'],
		['Monter ou descendre en gardant la vitesse', '[[Alt gauche]] [[6]]', 'FLC'],
		['Suivre les altitudes du plan de vol', '[[Alt gauche]] [[7]]', 'VNAV'],
		['Voir les barres roses à suivre à la main', '[[Alt gauche]] [[8]]', 'FD 1, FD 2'],
		['Décollage ou remise des gaz', '[[Alt gauche]] [[T]]', 'manettes'],
	], [48, 28, 24]),
	h('Changer d’altitude en deux gestes'),
	s(['Tourner la molette **ALTITUDE** (elle s’affiche en rose en haut de l’écran de vol).', 'Presser [[Alt gauche]] [[6]]. L’avion y va, puis s’y arrête tout seul.']),
	h('Qui choisit la vitesse ?'),
	p('Le bouton **SPD** change de main. Sous le chiffre en haut à gauche de l’écran de vol : `MAN`, c’est toi avec la molette SPEED ; `FMS`, c’est l’avion : 250 nœuds sous 10 000 pieds, puis 300 nœuds et Mach 0,76, puis la vitesse d’approche quand les volets sortent. Tourner la molette te rend la main.'),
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
		['**Avec le curseur du pylône**', '**1** MENU ouvre la liste. **2** DISPLAY descend d’une ligne. **3** ENTER ouvre. **4** BACK referme'],
	], [34, 66]),
	g('104mm 1fr', [E('bas_menu', 'La liste des 27 pages.'), n('Ta saisie au clavier du FMS s’écrit toujours en bas de cet écran, quelle que soit la page.') + p('**Exemple.** Pour voir le carburant : bouton `FUEL` du bloc SYSTEM PAGES. Pour revenir à la carte : `FUEL` encore.')], 5),
);

page('La carte, et quelle page ouvrir',
	E('bas_carte', 'La carte : l’avion au centre, la route en blanc, le prochain point en rose. Les points marqués par les opérateurs sont en orange.', 66),
	h('Sur la carte'),
	t(['Action', 'Commande'], [
		['Changer la portée', '[[Alt gauche]] [[V]], ou bouton `MAP` quand la carte est affichée'],
		['Vraie carte aéronautique derrière la route : douce, claire, éteinte', '[[N]], ou MENU du curseur droit'],
		['Point suivant, point précédent', '[[Alt gauche]] [[N]], [[Alt gauche]] [[Maj gauche]] [[N]]'],
		['Mieux voir l’écran', '[[Alt gauche]] [[J]], retour [[Alt gauche]] [[H]]'],
	], [50, 50]),
	h('Quelle page ouvrir ?'),
	t(['Question', 'Page'], [['L’avion est-il prêt ?', 'SUMRY, puis CHECK LIST'], ['Pourquoi n’ai-je plus de courant ?', 'ELEC AC et ELEC DC : suivre la ligne éteinte'], ['Pourquoi le train ou les freins ne répondent pas ?', 'HYD, puis GEAR'], ['Pourquoi les postes arrière s’éteignent ?', 'AIR, ligne MISSION RACKS : température des baies'], ['Suis-je sur la bonne fréquence, l’ILS est-il reçu ?', 'CNS']], [52, 48]),
);

const V = (l3) => g(3, l3.map(([x, a]) => E(x, a)), 4);
page('Les pages de l’avion',
	V([['bas_02_engines', '**ENG.** Moteurs en détail, air, démarreur.'], ['bas_03_ac', '**ELEC AC.** Qui produit le courant alternatif, qui le reçoit.'], ['bas_04_dc', '**ELEC DC.** Batteries et courant continu.'],
		['bas_05_hyd', '**HYD.** Les trois circuits et ce qu’ils font bouger.'], ['bas_06_fuel', '**FUEL.** Réservoirs, pompes, transfert.'], ['bas_07_bleed', '**AIR.** Air chaud, pressurisation, baies de mission.'],
		['bas_08_antiice', '**ANTI ICE.** Ce qui est chauffé.'], ['bas_09_flt', '**FLT CTRL.** Position des gouvernes.'], ['bas_10_doors', '**DOORS.** Portes.'],
		['bas_11_gear', '**GEAR.** Train, freins et leur température.'], ['bas_12_oxy', '**OXY.** Oxygène et cabine.'], ['bas_13_apu', '**APU.** Régime, température.']]),
);

page('Les pages de navigation et de mission',
	'<div style="width:91%;margin:0 auto">' + V([['bas_14_comnav', '**CNS.** Radios, balises, ILS, position.'], ['fms_plan', '**FLT PLAN.** La route, partie 5.'], ['bas_18_wxr', '**WX.** Radar météo : la page s’affiche, sans image de pluie.'],
		['bas_19_traffic', '**TFC.** Les avions autour.'], ['bas_20_terrain', '**TERR.** Hauteur et alarme de sol, sans carte du relief.'], ['bas_21_camera', '**CAM.** État de la caméra avant.'],
		['bas_22_erieye', '**MSN RADAR.** Toutes les pistes du radar.'], ['bas_23_eo', '**EO/IR.** Où regarde la caméra des opérateurs.'], ['bas_24_esm', '**ESM.** Les radars qui nous éclairent.'],
		['bas_25_l16', '**L16.** Les amis sur la Liaison 16.'], ['bas_26_autoprot', '**SELF PROT.** Leurres, paillettes, brouilleur : partie 6.'], ['bas_27_iff', '**XPDR / IFF.** Transpondeur, partie 5.']]) + '</div>',
	p('Les pages TFC, MSN RADAR et ESM montrent aux pilotes ce que voient les opérateurs. Leur portée est celle de la carte : la régler avant de les ouvrir, avec [[Alt gauche]] [[V]].'),
	n('Les pilotes regardent, les opérateurs commandent : pour choisir ou classer une piste, il faut être assis à l’arrière.'),
);

// =============================================================== 5
chapitre('Naviguer et communiquer', 'vues/v03_mer.jpg', 'Le FMS, c’est le calculateur de vol : on lui donne une route, il la suit et prépare l’atterrissage.');

page('Le FMS en cinq minutes',
	g('96mm 1fr', [i('poste/clavier_fms.jpg', 'Le clavier du pilote, en haut à gauche du pylône. En bas, les deux touches pour choisir une ligne.'),
		p('On clique les touches à la souris. Ce que tu tapes s’affiche en bas de l’écran. Les deux claviers font la même chose.') +
		h('Aller quelque part, tout de suite') +
		s(['Taper `KUTAISI` (le début du nom suffit).', '**EXEC** : l’avion a sa destination.', '[[Alt gauche]] [[2]] : le pilote auto y va.']) +
		n('Faute de frappe : **CLR**. Tout l’écran du bas donne les touches utiles, en bleu.')], 5),
	h('Les touches de fonction'),
	t(['Touche', 'Effet'], [
		['FPL', 'Ouvre la page FLIGHT PLAN. Dans un formulaire : annuler'],
		['EXEC', 'Valider. Après un nom tapé : aller droit dessus. Sans rien de tapé : actions sur la ligne choisie'],
		['LEGS', 'Après un nom : l’ajouter en fin de route. Sans rien de tapé : formulaire d’un nouveau point'],
		['DEP / ARR', 'Se poser : liste des terrains, pistes, ILS et TACAN'],
		['VNAV', 'Altitude du point actif : taper `8000` avant, ou `0` pour l’enlever'],
		['NAV DATA', 'Terrain le plus proche, puis le suivant. Dans un formulaire : passer de LAT/LON à MGRS'],
		['CLR', 'Effacer un caractère, puis revenir en arrière'],
		['MSG', 'Relire le dernier message, puis l’effacer'],
		['PERF, MENU', 'Page STATUS, retour à la carte'],
		['PREV WPT, NEXT WPT', 'Choisir une ligne : point d’avant, point d’après'],
	], [25, 75]),
	h('Lire la page FLIGHT PLAN'),
	p('Bouton `FLT PLAN` ou touche FPL. En rose, le point vers lequel vole l’avion. Colonnes : `COURSE` cap de la branche, `LEG NM` sa longueur, `TOTAL NM` la distance depuis l’avion, `ALT FT` l’altitude demandée. Sous la liste, la position du point choisi.'),
);

page('Créer un point avec le formulaire',
	g(2, [E('fms_vide', 'Aucune route : EXEC ouvre le formulaire.'), E('fms_formulaire', 'Une case à la fois. L’exemple est écrit sous chaque case.')]),
	s(['Ouvrir la page : **FPL**, puis **LEGS** (ou EXEC si la route est vide).', '**NAME** : une lettre d’abord, 10 caractères au plus, puis **EXEC**.', '**LAT** : `N 42 10.50` ou `N4210.50`, puis **EXEC**.', '**LON** : `E 042 24.30` ou `E 42 24.30`, puis **EXEC**.', '**ALT** : facultative, `8000` ou `FL180`. **EXEC** enregistre le point.']),
	n('Le nom d’un terrain ou d’une balise connue remplit la position tout seul : tape `KUTAISI` dans NAME, EXEC, et vérifie.'),
	h('Coordonnées militaires (MGRS)'),
	p('Dans le formulaire, **NAV DATA** remplace les deux cases LAT et LON par une seule case MGRS. Ce que tu avais déjà tapé est converti. Accepté : 2 à 10 chiffres, espaces ou non.'),
	g(2, [E('fms_mgrs', 'Un point en MGRS.'), E('fms_erreur', 'Une erreur : la case passe en rouge et la phrase dit quoi corriger. Rien n’est perdu.')]),
	p('**CLR** efface, puis revient à la case d’avant. **SP** fait une espace. **FPL** abandonne sans rien changer.'),
);

page('Modifier la route',
	g('1fr 78mm', [s(['**FPL** pour ouvrir la page.', '**PREV WPT** ou **NEXT WPT** pour choisir une ligne (rien ne doit être tapé en bas).', '**EXEC** ouvre les actions sur cette ligne.', 'Presser le **chiffre** de l’action, ou la choisir puis EXEC.', '**CLR** referme sans rien faire.']) +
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
		['Puis **EXEC** ou **LEGS**', 'Y aller droit, ou l’ajouter en fin de route'],
	], [36, 64]),
	g('38mm 1fr', [E('fms_inconnu'), n('**Nom inconnu.** L’écran demande un second appui (`EXEC AGAIN TO CREATE`), puis ouvre le formulaire avec ce nom.') + p('Le pilote auto en mode NAV suit aussitôt la nouvelle route. Avec VNAV, il respecte aussi la colonne `ALT FT`.')], 5),
);

page('Se poser à l’ILS : préparer',
	p('L’ILS guide l’avion dans l’axe de la piste et sur la bonne pente. Le FMS règle tout : fréquence, axe, points de la route. Il reste deux boutons à presser.'),
	s(['**DEP / ARR** : la liste des terrains, du plus proche au plus loin. Choisir avec PREV WPT et NEXT WPT, puis **EXEC**.', 'La liste des pistes. `SUGGESTED` est la meilleure selon le vent. **EXEC** : tout est réglé.', 'Suivre la ligne **WHAT TO DO NOW** : elle change toute seule au fil du vol.']),
	g(2, [E('fms_terrains', '1. Terrains, avec leur nombre d’ILS.'), E('fms_pistes', '2. Pistes. HEADWIND : vent de face. CROSSWIND : vent de travers.'),
		E('fms_ils_loin', '3. Encore trop loin : presser NAV, [[Alt gauche]] [[2]].'), E('fms_ils_recu', '4. Signal reçu : presser APPR, [[Alt gauche]] [[3]].')]),
	t(['Ce que le FMS a réglé', 'Détail'], [['NAV 1 et la course', 'Fréquence et axe de l’ILS'], ['Point `FA`', 'À 9 NM de la piste, 2500 pieds au-dessus d’elle. Absent si tu es déjà en finale'], ['Point `RW`', 'Le seuil de piste']], [32, 68]),
	n('**Raccourci** : taper `KUTAISI` puis DEP / ARR. Le FMS prend la meilleure piste avec ILS.'),
);

page('Se poser à l’ILS : voler',
	p('Pour s’entraîner : mission `GLOBALEYE_ESSAI_ILS`. L’avion est déjà en l’air devant la piste.'),
	s(['Pilote auto [[Q]], automanette [[Maj gauche]] [[Q]], altitude tenue [[Alt gauche]] [[4]].',
		'**NAV** : [[Alt gauche]] [[2]]. L’avion va vers le point FA.',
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
	s(['**DEP / ARR**, puis **NAV DATA** : la liste des stations.', 'Choisir avec PREV WPT et NEXT WPT. **EXEC** règle la station.', '**EXEC** encore : l’avion va droit dessus. Puis NAV, [[Alt gauche]] [[2]].']),
	g(2, [E('fms_stations', 'Les stations, de la plus proche à la plus loin.'), E('fms_tacan', 'Station reçue. FLY RIGHT 10 DEG : tourner de 10° à droite pour rejoindre l’axe choisi.')]),
	t(['Ligne', 'Sens'], [['BEARING', 'Direction de la station'], ['DISTANCE', 'En milles nautiques'], ['COURSE TO / FROM', 'L’axe choisi, vers la station ou en s’en éloignant'], ['FLY LEFT / RIGHT', 'De quel côté tourner, et de combien']], [28, 72]),
	l(['**Raccourci** : taper le canal, `53X`, puis EXEC.', 'La portée dépend de l’altitude : très loin en croisière, 200 NM au plus, presque rien au ras du sol.', 'Les TACAN des navires et des ravitailleurs ne sont pas disponibles.']),
	h('Les autres balises'),
	p('Fréquences NAV 1 et NAV 2 à la main sur l’afficheur radio (page suivante). `AUTO` en bleu : c’est le FMS qui règle.'),
	n('Les images de ces pages viennent d’un banc d’essai qui dessine les vrais écrans du mod : les noms de terrains peuvent mélanger deux cartes.'),
);

page('Les modes des feux',
	p('Chaque feu garde son interrupteur ON / OFF. Le petit rotatif à côté choisit sa façon d’éclairer. **A** est le réglage normal.') +
	t(['Rotatif', 'A', 'B', 'C', 'D'], [
		['`NAV MODE` (bloc 1)', 'Fixe', 'Fixe, en veilleuse', 'Clignotant', 'Clignotant, en veilleuse'],
		['`BCN MODE` (bloc 2)', 'Un éclat', 'Deux éclats', 'Rapide', 'Lent'],
		['`STB MODE` (bloc 2)', 'Deux éclats', 'Un éclat', 'Trois éclats', 'Quatre éclats'],
	], [24, 16, 20, 18, 22]) +
	g('1fr 1fr', [i('blocs/plafond_avant_0.jpg', 'Rangée 1, bloc 1.'), i('blocs/plafond_avant_1.jpg', 'Rangée 1, bloc 2.')], 5),
	n('`FORM` règle à part les bandes lumineuses de vol en formation, de éteint à plein éclat.'),
);

page('La VTH et la caméra avant',
	g('1fr 84mm', [p('La VTH est la vitre devant tes yeux. Elle s’allume une vingtaine de secondes après les centrales à inertie. Il y en a **une pour chaque pilote**, avec ses propres boutons.') +
		t(['Commande, sur le côté de la VTH', 'Effet'], [['Luminosité, contraste des symboles', 'Les chiffres et les traits verts'], ['Luminosité, contraste de l’image', 'La caméra seulement'], ['Bouton image caméra', 'Allume ou coupe la caméra']], [52, 48]) +
		p('Au clavier : [[Alt gauche]] [[,]] allume ou coupe la caméra **de ta place**.'), i('ecrans/vth_croisiere.jpg', 'En croisière : vitesse à gauche, altitude à droite, cap et modes en haut. Les petits repères posés sur les échelles sont la vitesse et l’altitude choisies.')], 5),
	h('Ce que montre la caméra'),
	l(['Le devant de l’avion, en vert, posé sur le paysage. Elle est fixe, dans l’axe du nez ; près du sol, l’image paraît un peu trop basse.', 'La piste dessinée apparaît toute seule près d’un terrain, même sans caméra.', '**Caméra infrarouge**, pour naviguer de nuit. Le chaud est clair.', 'La page `CAM` du pylône dit si elle est prête (`INFRARED CAMERA`).', 'Elle coûte des images par seconde : l’éteindre quand elle ne sert pas.']),
	r('jeu/poste_vol.jpg', 88, 'La VTH en vol, au-dessus de la planche de bord.', '50% 20%'),
	n('Rien dans la VTH ? Vérifier les centrales à inertie, puis la molette de luminosité des symboles.'),
);

page('Les radios',
	g('46mm 46mm 1fr', [E('radio_com', 'Page COM'), E('radio_nav', 'Page NAV'), p('Deux afficheurs, un par pilote, sur le bandeau. En vert la fréquence **active**, en bleu celle **en attente**.') + p('Autour : les touches `COM1`, `COM2`, `NAV1`, `NAV2`, `ATC1`, `ATC2`, la molette `VOL` et la molette `FREQ`.')], 5),
	h('Changer de fréquence'),
	s(['Presser `COM1` (ou COM2).', 'Tourner `FREQ` jusqu’à la bonne valeur en bleu. Tourner vite avance par mégahertz.', 'Appui court sur `FREQ` : la bleue devient active.', 'Presser `COM1` encore : on émet sur cette radio, `TX` s’affiche.']),
	t(['Appui long sur FREQ', 'Effet'], [['Page COM', 'Passe d’un canal de la mission au suivant (`CH 3`)'], ['Page NAV', 'Rend la main au FMS : `AUTO`'], ['Page ATC', 'Envoie IDENT au contrôle']], [35, 65]),
	h('Parler'),
	t(['Action', 'Commande'], [['Menu radio de DCS (tour, ravitailleur…)', '[[*]]'], ['Alternat : tenu, on parle ; coup bref, menu radio', '[[Ctrl droite]] [[*]], ou bouton du volant'], ['Volume', 'Molette VOL : COM 1 à gauche, COM 2 à droite']], [55, 45]),
	h('Le casque'),
	p('**Clique sur ton casque**, posé à côté du siège, pour le mettre. Pour le reposer, clique sur son crochet. Sans casque : ni radio, ni parole. Avec : les bruits de l’avion baissent. Moteurs déjà en marche, le pilote l’a sur la tête.'),
	p('**La planchette** : un clic la fait passer du tableau de bord au volant, puis sur le côté ; clic droit pour revenir. Elle montre le bloc-notes de DCS, avec ses touches habituelles pour tourner les pages.'),
	p('**Passer les commandes** : un seul pilote tient l’avion à la fois. Celui qui veut piloter clique au centre du volant ; l’autre accepte en cliquant au centre du sien. Sans réponse du copilote, le commandant reprend au bout de 12 secondes. Une touche peut aussi être choisie dans les réglages (« Demander ou donner les commandes »).'),
	h('SRS, la radio entre joueurs'),
	p('Le mod donne à SRS ses radios COM 1 et COM 2, l’interphone et son transpondeur, si SRS 2.5 (ou plus récent) est installé chez toi.')+p('**Interphone** : interrupteur `INTERCOM` du panneau latéral, à côté de `SPKR`. `ALL` : tout l’avion. `COCKPIT` : les deux pilotes seulement. Parler : [[Ctrl droite]] [[Maj droite]] [[*]]. Casque posé, rien ne passe.'),
	w('VHF 3, HF et SATCOM sont des indicateurs : les boutons s’allument, mais aucune de ces radios n’existe dans DCS.'),
);

page('Transpondeur et IFF',
	p('Le transpondeur répond aux radars qui nous interrogent : « qui es-tu, à quelle altitude ? » Le **mode 4** est la réponse secrète entre amis. L’IFF des opérateurs pose la même question aux autres.'),
	g('98mm 1fr', [E('bas_27_iff', 'Page XPDR / IFF : à gauche ce que nous répondons, à droite notre interrogateur.'), E('radio_atc2', 'L’afficheur radio, touche ATC2.')], 5),
	h('Régler un code'),
	s(['`ATC2` ouvre la page, puis passe à la ligne suivante.', 'La molette `FREQ` prépare la valeur en bleu.', 'Appui court : la valeur est envoyée. Même code une deuxième fois : le mode s’allume ou s’éteint.', 'Appui long : IDENT.']),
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
	p('Plus de 14 lignes : `CAS RECALL` montre la suite. `CAS CLEAR` acquitte tout. Une ligne disparaît quand la cause a disparu.'),
	h('Les alertes rouges'),
	t(['Alerte', 'Que faire'], [
		['L ENGINE FIRE, R ENGINE FIRE', 'Voir la page suivante : gaz réduits, FIRE, DISCH'],
		['APU FIRE', '`FIRE APU`, puis `DISCH` (rangée 6, bloc 2)'],
		['DUAL ENGINE FAIL', 'Garder plus de 200 nœuds, `IGNITION` sur ON, L ENG et R ENG sur OFF puis ON. Sinon l’APU, puis START. L’éolienne RAT sort seule'],
		['CABIN ALTITUDE, DON OXY MASKS', '`MASKS` et `CREW` sur ON (rangée 4, bloc 1), descendre sous 10 000 pieds'],
		['HYD 1-2-3 LO PRESS', 'Plus de pression : `RAT` puis `EMER HYD` au bas du pylône, plus de 125 nœuds'],
		['L ENG OIL PRESS, R ENG OIL PRESS', 'Réduire ce moteur, le couper si la pression ne revient pas'],
		['BATTERY ONLY', 'Remettre un générateur ou l’APU, vite. Sinon `EMER GEN` ou `RAT`'],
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
		s(['`SELF PROT` sur ON, au plafond. Sans lui, rien ne part.', '`MODE` au pylône, ou [[Alt gauche]] [[A]].', '`PROGRAM`, ou [[Ctrl gauche]] [[A]].', '`JAMMER`, ou [[E]] : brouilleur.']) +
		h('Quand la voix dit « MISSILE »') +
		s(['Presser `PGM`, ou [[A]] : le programme choisi part.', 'Virer pour mettre le missile sur le côté, descendre.']),
		i('blocs/contre_mesures.jpg', 'Le panneau, au pylône côté copilote.', 84) + E('pfd_missile', 'Le bandeau rouge : sorte, direction en heures, distance.')], 5),
	t(['Mode', 'Ce qu’il fait'], [['**OFF**', 'Rien ne part'], ['**MAN** (au départ)', 'Alerte seulement. C’est toi qui largues'], ['**SEMI**', '`CONFIRM ?` s’affiche à l’alerte : [[A]] pour accepter'], ['**AUTO**', 'Largue seul tant que la menace dure : toutes les 5 secondes, cinq programmes au plus. Un nouveau missile relance le compte']], [26, 74]),
	t(['Programme', 'Contenu'], [['FLARES', '8 leurres en 2 secondes'], ['CHAFF', '8 paillettes en 2 secondes'], ['**MIXED** (au départ)', '8 de chaque'], ['HEAVY', '24 de chaque en 2 secondes : cinq fois, et c’est vide']], [26, 74]),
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
	g(2, [h('Feu moteur') + s(['Manette de ce moteur au ralenti.', '`FIRE L ENG` ou `FIRE R ENG` : coupe son carburant.', '`DISCH` : vide une bouteille. Il y en a deux.', 'Encore du feu : `DISCH` une deuxième fois.', 'Se poser au plus près.']) + i('blocs/plafond_arriere_6.jpg', '', 74),
		h('Le train ne sort pas') + s(['Vérifier la vitesse (moins de 250 nœuds) et la page HYD.', 'Presser `EMER`, au-dessus du levier de train.', 'Attendre une quinzaine de secondes : les roues tombent par leur poids.', 'Trois indications vertes, sinon atterrissage très doux.']) + i('blocs/colonne_train.jpg', '', 41)], 6),
	g(2, [h('Plus de courant') + s(['Page ELEC AC : quels générateurs manquent ?', 'Remettre `GEN 1` à `GEN 4` sur ON.', 'Lancer l’APU, puis `APU GEN`.', 'Rien ne revient : `EMER GEN` si un moteur tourne encore, ou `RAT` en gardant plus de 125 nœuds.']),
		h('Fuite de carburant') + s(['Page FUEL : quel réservoir se vide ?', '`XFER` (rangée 3, bloc 3) vers le côté qui manque, seulement si la fuite est petite.', '`XFER` sur OFF une fois l’équilibre revenu.', '`FUEL LO QTY` : moins de 1500 kg, se poser.'])], 6),
	h('Avion trop lourd pour se poser'),
	p('Capot `FUEL JETTISON` (rangée 7, bloc 2), puis le bouton. Le carburant part en vol seulement, et le largage s’arrête à 1500 kg par aile. `FUEL JETTISON ON` reste affiché : ne pas l’oublier.'),
	h('Stabilisateur qui s’emballe'),
	p('Couper `L STAB CUTOUT` et `R STAB CUTOUT` au bas du pylône (deux capots rouges), puis piloter avec les gaz et la profondeur. En remettre un à la fois.'),
);

page('Les alertes orange et les avis',
	t(['Alerte orange', 'Que faire'], [
		['L ENG FAIL, R ENG FAIL', 'Vol sur un moteur. Relancer si rien n’a brûlé : plus de 200 nœuds, `IGNITION` sur ON, L ENG ou R ENG sur OFF puis ON'],
		['ENG VIB, COWL ICE', 'Réduire ce moteur ; givre : `L COWL`, `R COWL` sur ON'],
		['HYD 1, 2, 3 LO PRESS, HYD LO QTY', 'Pompe du circuit sur ON ; prévoir train de secours si c’est le circuit 3'],
		['GEN 1 à 4 OFF, GEN OVERLOAD', 'Remettre le bouton ; sinon APU et `APU GEN`'],
		['BATT LO CHARGE, BATT MASTER OFF', 'Batteries sur ON, un générateur en marche'],
		['FUEL LO PRESS, FUEL PUMP OFF', 'L PUMP, R PUMP sur ON'],
		['FUEL IMBALANCE', 'Plus de 450 kg d’écart : `XFER`'],
		['PACK OFF, CABIN DIFF PRESS', 'L PACK, R PACK sur AUTO ; `PRESS` sur AUTO 1 ou 2'],
		['FLAP OVERSPEED, GEAR OVERSPEED', 'Ralentir ou rentrer'],
		['HI SPD USE SPOILERS', 'Trop vite, gaz déjà réduits par l’automanette : sortir les spoilers, [[B]]'],
		['FLAPS FAIL', 'Volets bloqués : approche plus rapide, piste longue'],
		['BRAKES OVHT', 'Freins au-dessus de 420 °C : laisser refroidir avant de repartir'],
		['WING ICE, WSHLD ICE, PITOT HEAT OFF', '`WING`, `WSHLD`, `PROBES` sur ON (rangée 2, bloc 1)'],
		['IRS 1 à 3 FAIL, ADC 1 à 3 FAIL', '`IRS` ou `ADC` du bloc REVERSION : les écrans prennent une autre source'],
		['YAW DAMPER OFF, AP DISCONNECT', 'Remettre `YD` ; reprendre l’avion en main'],
		['MISSION OVHT', '`COOLING` sur ON, attendre que les baies refroidissent'],
		['CREW OXY LO PRESS, PAX MASKS DOWN', 'Descendre sous 10 000 pieds'],
		['BLEED LEAK', 'Air chaud qui fuit : L ENG ou R ENG du bloc BLEED AIR sur OFF'],
		['DOOR OPEN, SPOILERS EXTENDED, RAT DEPLOYED', 'Porte ouverte, aérofreins sortis près du sol, éolienne sortie'],
	], [42, 58]),
	h('Avis bleus courants'),
	t(null, [['MISSION PWR SHED', 'Pas assez de courant : il faut deux générateurs moteur, et `LOAD SHED` relâché'], ['MISSION COOL OFF', '`COOLING` est coupé'], ['NOSE STEER OFF', '`NOSE STEER` sur ARM pour tourner au sol'], ['HYD PUMPS NOT AUTO', 'Une pompe est restée sur OFF'], ['EMER BUS ON BATT', 'Le secours vit sur les batteries : le temps est compté']], [42, 58]),
);

page('S’entraîner aux pannes, dégâts',
	h('Choisir une panne dans l’éditeur de mission'),
	p('Cliquer sur l’avion, onglet des pannes : 20 au choix, avec leur heure et leur probabilité. Ou voler la mission `GLOBALEYE_ESSAI_PANNES`.'),
	t(['Famille', 'Pannes'], [
		['Moteurs', 'Moteur gauche, moteur droit, feu gauche, feu droit, APU'], ['Courant', 'Générateurs 1, 2, 3, 4'], ['Hydraulique', 'Fuites 1, 2, 3'], ['Carburant', 'Fuite'], ['Commandes', 'Volets bloqués, train principal gauche bloqué'], ['Instruments', 'Centrales à inertie 1, 2, 3 ; données air 1, 2'],
	], [24, 76]),
	g(3, [E('panne_ac', 'ELEC AC avec des générateurs perdus.'), E('panne_hyd', 'HYD avec un circuit en fuite.'), E('panne_eng', 'ENG avec un moteur arrêté.')]),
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
		['Rien ne s’allume', 'FWD BATT et AFT BATT, ou le démarrage automatique'],
		['Les touches du clavier ne pilotent pas', 'Tu es assis à l’arrière : [[1]]'],
		['L’APU ne démarre pas', 'Batteries sur ON ; bouton `FIRE APU` relâché ; attendre 30 s après le clic'],
		['Le démarrage automatique s’arrête', 'Le relancer : [[Windows gauche]] [[Début]]. Il reprend ce qui manque'],
		['START n’a aucun effet', '`APU ON` affiché ? X-BLEED sur AUTO ? Bouton FIRE relâché ?'],
		['Le moteur tourne sans s’allumer', 'L ENG ou R ENG sur ON à 20 % de N2 ; pompes carburant sur AUTO ; `CRANK` éteint'],
		['HDG ou ATT en rouge', 'Centrales en cours d’alignement : 2 minutes, avion immobile'],
		['L’avion ne tourne pas au sol', 'NOSE STEER sur ARM, vitesse sous 10 nœuds'],
		['L’avion n’avance pas', 'Frein de parc : [[Maj gauche]] [[Z]]'],
		['Le pilote auto ne suit pas la route', 'Il faut AP **et** NAV : [[Q]], puis [[Alt gauche]] [[2]]'],
		['L’avion ne monte pas', 'Régler ALTITUDE, puis [[Alt gauche]] [[6]]'],
		['La VTH est vide', 'Luminosité des symboles, centrales à inertie'],
		['Les postes arrière sont noirs', 'MSN PWR et COOLING sur ON, deux générateurs moteur, LOAD SHED relâché, interrupteur du poste'],
		['Pas de véhicules ni de navires sur le radar', 'Le fichier GlobalEyePasserelle.lua manque, ou le serveur interdit d’exporter les objets'],
		['L’avion n’est pas dans la liste de DCS', 'Rouvrir l’installeur : il répare les fichiers manquants'],
	], [42, 58]),
	n('Besoin d’aide ? Le journal de DCS est `Saved Games\\DCS\\Logs\\dcs.log`. Les lignes du mod commencent par GLOBALEYE.'),
);
}
