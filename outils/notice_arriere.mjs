// Notice du GlobalEye, postes arrière, jeu à plusieurs et tableaux de touches. Appelé par notice_pdf.mjs. [[touche]] `texte d'écran` **gras**
export function arriere({ p, h, i, r, g, t, s, l, n, w, page, chapitre }) {
const E = (x, leg, larg) => i(`ecrans/${x}.png`, leg, larg);

// =============================================================== 7
chapitre('Les postes arrière', 'jeu/poste_4.jpg', 'Cinq places identiques, cinq pages, et une molette qui a quatre rôles. Tout ce que voit l’avion passe ici.');

page('S’asseoir et allumer le poste',
	g('1fr 1fr', [s(['Places [[3]] à [[7]] : 1 radar air, 2 radar surface, 3 ESM et contre-mesures, 4 caméra, 5 Liaison 16. Ce rôle est la page de départ : chaque poste ouvre aussi les autres.', 'À l’avant, les systèmes de mission doivent être en marche : MSN PWR, COOLING, RADAR, EO/IR, LINK 16. Le démarrage automatique le fait.', 'Interrupteur du pupitre vers le haut : mire de couleurs, puis autotest, une dizaine de secondes.', 'La page du poste s’ouvre toute seule.']) +
		n('**À cette place, le clavier ne pilote plus l’avion.** [[Z]] [[Q]] [[S]] [[D]] bougent le curseur ou la caméra. Pour piloter, revenir en place [[1]].'), E('op_boot', 'L’autotest. Une ligne `ON` ou `OFF` suit un vrai système de l’avion.')], 5),
	r('jeu/poste_4.jpg', 78, 'Le poste 4 en vol : grand écran, puis de gauche à droite le boîtier COM, le boîtier INTERCOM, le pupitre et le panneau audio.'),
	h('Ce que l’on touche'),
	t(['Boîtier', 'Commandes'], [
		['**Pupitre** (beige)', 'Interrupteur, cinq pages, CAM, LASER, chrono, CALL, éclat du grand écran. **CAM BRT** et **CAM CONT** : lumière et contraste de la caméra'],
		['**COM**', 'La molette `CHAN`, la plus utile du poste, et quatre touches qui changent son rôle : COM, NAV, DATA, MENU'],
		['**INTERCOM**', 'À qui tu parles : AFT, CKPT, ALL, OFF ; volumes'],
		['**Panneau audio**', 'Radios écoutées, appel des pilotes, ALERTE'],
		['**OXYGEN**', 'NORMAL, 100 %, EMER'],
	], [24, 76]),
	n('Tout le vocabulaire tient en un mot : une **piste** est un objet détecté. Elle a un numéro, à partir de 101.'),
);

page('Le pupitre et le grand écran',
	g('106mm 1fr', [i('poste/e2_poste.jpg'),
		h('Le pupitre') + t(['N°', 'Rôle'], [['1', 'Allumer ou éteindre le poste'], ['2', 'Choisir la page'], ['3', 'Prendre, demander ou rendre la caméra'], ['4', 'Armer le laser'], ['5', 'Éclat du grand écran'], ['6', 'Lumière et contraste de la caméra']], [16, 84]) +
		h('L’écran') + t(['', 'Zone'], [['A', 'La carte, nord en haut'], ['B', 'La fiche de la piste choisie'], ['C', 'Quatre onglets : pistes, actions, radios, ton poste'], ['D', 'Le rôle de la molette (en bleu), le dernier message, les radios, l’oxygène, qui tient la caméra']], [16, 84]) +
		h('Lire une piste') + l(['Triangle : avion. Bateau : navire. Carré : véhicule.', 'Bleu : ami. Rouge : hostile. Vert : neutre. **Jaune : inconnu.**', 'Le trait : où elle sera dans deux minutes.', '`AGE` : secondes depuis la dernière détection. Elle monte, la piste se perd.'])], 5),
	n('Le grand radar ne voit rien à 15° devant et derrière l’avion. Pour surveiller un endroit, l’avion doit passer **à côté**, pas foncer dessus.'),
);

page('Cliquer dans l’écran et sur le clavier',
	g('100mm 1fr', [E('clic_air', 'Page SURV, un hostile choisi.'), t(['Clic sur', 'Effet'], [
		['`SURV` à `LINK 16`, en haut', 'Change de page'],
		['`-` `+` autour de `BRT`', 'Luminosité'],
		['Une piste, carte ou liste', 'La choisit'],
		['`RNG` `CTR` `N` `S` `E` `W`', 'Portée, centre, déplacement'], ['`TAGS` à `TOWNS`', 'Ce que la carte montre'], ['`HOSTILE` à `GND`', 'Contacts montrés'],
		['`IFF` à `CAM`', 'Interroge, classe, y envoie la caméra'],
		['`ACTIONS` `RADIO` `STATION`', 'Actions, radios, ton poste'],
		['`AUDIO`', 'Casque et interphone'],
	], [48, 52])], 5),
	p('**Tout cadre se clique, et il n’y a qu’une carte.** En haut, on choisit ce qu’elle montre ; en bas, `ESM`, `CAMERA` et `GND RDR` ajoutent l’écoute, la caméra en fenêtre ou le radar du sol. Toucher un émetteur ouvre son panneau à droite.'),
	h('D’un avion à l’autre'),
	s(['Cliquer un premier avion, puis un second. Le cadre `BRAA` donne la direction et la distance du premier au second.', 'En dessous : leur place par rapport au **bullseye**, puis `INTERCEPT`, le cap et le temps pour rejoindre.', 'Clic **droit** sur une piste : elle reste la référence pour les suivantes. Un clic sur le cadre `BRAA` efface.']),
	h('Bullseye et zones de la mission'),
	p('Le bullseye et les zones dessinées dans l’éditeur de mission apparaissent sur les cartes. Seulement celles de ton camp et celles du calque commun. `SET BULLSEYE` (menu ACTIONS) en pose un autre, pour tout l’équipage : au curseur, sur la piste choisie, ou au point visé par la caméra. `MISSION BULLSEYE` remet celui de la mission.'),
	h('Le clavier'),
	g('1fr 72mm', [p('Chaque touche se clique, lettre par lettre. On tape un nom pour la piste choisie, un code, ou une fréquence comme 251.000, puis ENTER.') + w('Écran et clavier cliquables : contrôlés hors du jeu, pas encore dans une vraie partie.'), E('clic_station', 'Onglet `STATION` : ton poste.')], 5),
);

page('Les cinq pages',
	g(2, [E('op_air', '**SURV.** La carte tactique : tous les contacts, la route, le relief.'), E('op_surface', '**SURF.** Navires et véhicules, et le radar du sol. Encore un appui : SEA, GROUND ou MIX.'), E('op_esm', '**ESM.** Les radars qui nous éclairent : une direction d’abord, une zone ensuite.'), i('jeu/camera_1.jpg', '**EO/IR.** La vraie image de la caméra sous l’avion.')]),
	g('86mm 1fr', [E('op_l16', '**LINK.** Ce que les amis nous envoient.'),
		t(['Page', 'À ouvrir quand…'], [['SURV', 'On veut tout voir, trier et suivre'], ['SURF', 'On cherche au sol ou en mer, on veut une image radar'], ['ESM', 'Un radar ennemi s’allume : vert il cherche, orange il nous suit, **rouge il tire**'], ['EO/IR', 'On veut voir, identifier, viser au laser'], ['LINK', 'On veut savoir où sont les amis']], [18, 82]) +
		p('Chaque poste peut ouvrir n’importe quelle page. Au départ, le poste 1 montre SURV, le 2 SURF, le 3 ESM, le 4 EO/IR, le 5 LINK.')], 5),
	h('Une équipe de cinq'),
	p('Un bon partage : le poste 1 trie les avions, le 2 fouille le sol, le 3 surveille les menaces et tient les contre-mesures, le 4 tient la caméra et le laser, le 5 parle avec les amis. Seul à bord ? Reste au poste 2 : la carte, le radar du sol et la caméra à côté tiennent sur un écran.'),
);

page('La molette et ses quatre sous-modes',
	g('1fr 60mm', [p('La molette `CHAN` est en bas à gauche du boîtier COM. Les quatre touches à côté changent ce qu’elle fait. La ligne bleue en bas du grand écran le rappelle toujours : `CHANNEL KNOB: …  PUSH: …`') +
		t(['Sous-mode', 'Tourner', 'Appuyer', 'Volet de droite'], [
			['**DATA** (au départ)', 'Piste suivante, précédente', 'Interroger : ami ou pas ?', 'Liste des pistes'],
			['**NAV**', 'Portée, de 10 à 320 NM', 'Revenir à 160 NM', 'Liste des pistes'],
			['**MENU**', 'Choisir une action', 'La faire', 'Les 53 actions'],
			['**COM**', 'Choisir une radio', 'Émettre dessus', 'Radios et volumes'],
		], [22, 27, 27, 24]), E('op_radio', 'Le boîtier COM.')], 5),
	h('Ce qui change selon la page'),
	t(['Page', 'DATA', 'NAV'], [
		['ESM', 'Tourner choisit un émetteur. Appuyer choisit sa piste, une fois le site situé', 'Échelle de la page'],
		['EO/IR', 'Comme les autres pages', 'Tourner zoome. Appuyer suit la piste, ou la lâche'],
	], [14, 50, 36]),
	g(2, [E('clic_act', '**ACTIONS** : toutes les actions, rangées par famille.'), E('clic_com', '**RADIO** : VHF 1 et UHF 1 écoutées, UHF 1 choisie pour émettre.')]),
	h('Exemple complet : trier un avion inconnu'),
	s(['Touche **DATA**. Tourner jusqu’à la piste jaune : un cadre blanc l’entoure.', '**Appuyer** : l’IFF part. Elle devient bleue, c’est un ami. Elle reste jaune, elle n’a pas répondu.', 'Regarder son type, sa vitesse, sa route. Un doute : lui envoyer la caméra avec [[F]].', 'Touche **MENU**, tourner jusqu’à `SET HOSTILE` ou `SET NEUTRAL`, appuyer.', 'Revenir sur **DATA**.']),
);

page('Les 53 actions du sous-mode MENU',
	p('Chaque action a presque toujours une touche du clavier, plus rapide. Le menu sert à la souris, ou quand on a oublié la touche.'),
	g(2, [
		t(['Pistes', 'Touche'], [['INTERROGATE IFF', '[[I]]'], ['SET FRIEND', '[[Alt droite]] [[1]]'], ['SET HOSTILE', '[[Alt droite]] [[2]]'], ['SET NEUTRAL', '[[Alt droite]] [[3]]'], ['SET UNKNOWN', '[[Alt droite]] [[4]]'], ['IFF SECTOR : tout un côté', ''], ['IFF AUTO ON / OFF', ''], ['NAME TRACK : nommer la piste', ''], ['SET BULLSEYE : poser le bullseye', ''], ['MISSION BULLSEYE : remettre celui de la mission', '']], [62, 38]) +
		t(['Radar et cartes', 'Touche'], [['RADAR MODE : air, mer, les deux', '[[Alt droite]] [[R]]'], ['CENTER ON US : l’avion au centre', '[[X]]'], ['CENTER ON TRACK : la piste', '[[W]]'], ['MARK / UNMARK', '[[B]]'], ['CLEAR ALL MARKS', ''], ['MAP BACKGROUND', '[[N]]'], ['RADAR SCREEN : radar du sol', '[[R]]'], ['RADAR MAP MODE : RBM, GMT, HRM', '[[C]]'], ['RADAR IMAGE : prendre l’image', '[[V]]'], ['RADAR SCAN WIDTH : balayage', ''], ['RADAR FREEZE', '[[G]]'], ['CAMERA ON RADAR : caméra à côté', '[[P]]'], ['CAMERA WIDTH : largeur de sol', '[[O]]'], ['CAMERA BY HAND', '[[Espace]]'], ['IMAGE SIZE SMALLER, LARGER', '[[U]] / [[Y]]'], ['SURF MIX / SEA / GND', '[[J]]']], [62, 38]),
		t(['Caméra', 'Touche'], [['TAKE / GIVE CAMERA', '[[H]]'], ['SLAVE TURRET : aller sur la piste', '[[F]]'], ['RELEASE TURRET : lâcher', '[[F]]'], ['TURRET LEFT, RIGHT, UP, DOWN', '[[Q]] [[D]] [[Z]] [[S]]'], ['ZOOM IN, ZOOM OUT', '[[E]] / [[A]]'], ['NEXT SENSOR : jour, chaud blanc, chaud noir', '[[R]]'], ['PICTURE IN PICTURE', '[[C]]'], ['SWAP PICTURES', '[[V]]'], ['CONTRAST UP, DOWN', '[[Alt droite]] [[C]] / [[X]]'], ['BRIGHTNESS UP, DOWN', '[[Alt droite]] [[V]] / [[K]]'], ['CAMERA TO WAYPOINT', '[[Alt droite]] [[W]]'], ['CAMERA TO MARK', '[[Alt droite]] [[H]]']], [60, 40]) +
		t(['Laser', 'Touche'], [['LASER ARM / SAFE', '[[Alt droite]] [[L]]'], ['LASER FIRE / STOP', '[[L]]'], ['LASER CODE UP, DOWN', 'ou saisie directe']], [60, 40]) +
		t(['Contre-mesures, poste 3', 'Touche'], [['CM: RELEASE / CONF : larguer', '[[Maj droite]] [[Espace]]'], ['CM: NEXT MODE', '[[Alt droite]] [[,]]'], ['CM: NEXT PROGRAM', '[[Alt droite]] [[P]]'], ['CM: JAMMER ON / OFF', '[[Alt droite]] [[J]]']], [54, 46]),
	], 5),
	n('**Une même touche a deux sens selon la page.** [[R]], [[C]] et [[V]] commandent le radar du sol sur la page SURF, et la caméra sur la page EO/IR.'),

);

page('Le curseur des cartes',
	p('Il marche sur la carte, à toutes les pages. Il s’efface après 20 secondes sans bouger. Son relèvement et sa distance sont en bas à droite de la carte. Poussé contre le bord, il fait glisser la carte.'),
	t(['Action', 'Touche'], [
		['Déplacer le curseur', '[[Z]] [[Q]] [[S]] [[D]] ou flèches'],
		['Le déplacer lentement', '[[Maj gauche]] avec [[Z]] [[Q]] [[S]] [[D]]'],
		['Choisir un contact', 'Curseur dessus ; ou [[T]] suivant, [[Maj gauche]] [[T]] précédent'],
		['Envoyer la caméra sur ce contact ou ce point du sol', '[[F]]'],
		['Portée plus petite, plus grande', '[[E]] / [[A]]'],
		['Remettre l’avion au centre', '[[X]]'],
		['Centrer sur le curseur, sinon sur la piste choisie', '[[W]]'],
		['Marquer le point ; dessus, l’effacer', '[[B]]'],
		['Fond de carte : clair, éteint, doux', '[[N]]'],
	], [54, 46]),
	h('Lire la carte'),
	p('Le nord est en haut, l’avion est la silhouette verte. Trait rouge épais : l’hostile choisi, avec son relèvement et sa distance. Traits rouges fins : les autres hostiles. Magenta : la route en cours. Points gris : le chemin suivi par une piste. Relief, côtes et villes : Caucase, Syrie, golfe Persique et Afghanistan ; ailleurs, fond noir.'),
	h('Les marques, pour travailler ensemble'),
	l(['Neuf épingles orange au plus, numérotées, avec leurs coordonnées dans la ligne de message.', 'Elles paraissent sur les cartes des cinq postes, sur le radar du sol **et sur la carte des pilotes**.', 'Le pilote tape `MARK1` au FMS puis EXEC : l’avion y va.', '[[Alt droite]] [[H]] envoie la caméra dessus, l’une après l’autre.', 'Elles ne paraissent pas sur la carte F10 du jeu.']),
	h('Ce que voit le radar'),
	t(['Cible', 'Distance'], [['Très gros avion', 'Jusqu’à 550 km'], ['Chasseur', '200 à 370 km'], ['Avion furtif', 'Vers 75 km'], ['Navire', 'Jusqu’à l’horizon'], ['Véhicule qui roule', '200 km'], ['Véhicule à l’arrêt', '120 km, une zone à fouiller seulement']], [44, 56]),
	p('On perd une piste à cause du relief, de l’horizon, des zones aveugles, ou d’un avion bas qui vole de flanc. Elle continue alors sur sa lancée, puis s’efface après 40 secondes, 2 minutes pour un navire ou un véhicule.'),
	n('Véhicules et navires viennent de la passerelle. Sans elle, le poste ne situe que ceux qui émettent.'),
);

page('Chercher au sol, situer un site sol-air',
	p('L’avion ne sait pas tout, tout de suite. Il dit où chercher ; c’est l’équipage qui trouve.'),
	h('Véhicules à l’arrêt : poste 2, page SURF'),
	t(['Carré jaune', 'Après'], [['`AREA 10 NM`', '45 secondes de radar'], ['`AREA 5 NM`', '2 minutes'], ['`AREA 2 NM`', '5 minutes : il ne fera pas mieux']], [40, 60]),
	s(['Curseur dans le carré, puis une image fine du radar ([[R]], [[V]]) : les véhicules y sont des points brillants.', 'Curseur sur un point, [[F]] : la caméra y va.', 'Zoomer avec [[E]] jusqu’à voir les véhicules, puis [[F]] : la piste est posée à leur vraie place, le carré disparaît.', 'Garder la caméra dessus 3 secondes : le type s’affiche.']),
	n('Quatre carrés au plus à la fois. Un véhicule qui roule donne une piste tout de suite, sans son type. Sans zoom, ou au-delà de 18 NM, [[F]] ne prend que le sol. En infrarouge, un véhicule est un petit point blanc ; en forêt, on ne le voit pas.'),
	h('Site sol-air : poste 3, page ESM'),
	g('1fr 1fr', [s(['En DATA, choisir l’émetteur. `BEARING ONLY` : une direction, rien de plus.', 'Demander aux pilotes de voler droit, le site **sur le côté**.', 'L’ellipse orange paraît, puis rétrécit : `ERROR` dit de combien on peut se tromper.', '`CAMERA READY` : appuyer, puis [[F]], et zoomer pour confirmer.']),
		E('op_esm', 'Orange : où il se trouve. Rouge : jusqu’où il tire.')], 5),
	t(['Écran', 'Sens'], [['Cercle rouge en tirets', 'Portée du missile, place encore douteuse'], ['Cercle rouge plein', 'Portée du missile, place sûre'], ['`INSIDE SA-6 ZONE`', 'Nous sommes à portée : en sortir'], ['`SILENT`', 'Radar éteint : l’ellipse reste, grandit, puis s’efface']], [36, 64]),
);

page('Identifier et classer',
	p('Le radar dit « il y a quelque chose », pas quoi. Au départ, tout s’appelle `UNK`, `SHIP`, `VEHICLE` ou `6 VEHICLES`.'),
	t(['Moyen', 'Comment', 'Résultat'], [
		['**Caméra**', '[[F]] sur la piste, puis zoomer avec [[E]]. `ZOOM IN TO IDENTIFY`, puis `IDENTIFYING`, 3 secondes', 'Type certain : `6x T-72B`, ou `T-72B +5` si le groupe est mélangé'],
		['**Écoute** (ESM)', 'Automatique si la cible allume son radar', 'Type probable, avec un point d’interrogation : `MOSCOW?`'],
		['**Liaison 16**', 'Automatique avec les amis équipés', 'Type certain, ami'],
		['**IFF**', '[[I]], ou appui sur la molette en DATA', 'Ami, ou pas de réponse'],
	], [18, 44, 38]),
	w('Le type ne dit pas le camp. C’est à **toi** de classer ami, hostile ou neutre : [[Alt droite]] [[1]] à [[4]]. Tous les postes et les pilotes voient ta décision.'),
	h('Lire la ligne IFF de la fiche'),
	t(['Écran', 'Sens'], [
		['`NOT ASKED YET`', 'Personne ne l’a interrogée'],
		['`VALID`', 'Mode 4 correct : ami'],
		['`NO REPLY`', 'Pas de réponse. Ce n’est **pas** une preuve d’ennemi'],
		['`BAD REPLY`', 'Mauvaise clé'],
		['`NO KEY`', 'C’est notre clé qui manque (partie 5, transpondeur)'],
		['1, 2, 3, C', 'Les autres codes reçus'],
		['`BY GAME: SIDE ONLY`', 'Avion de l’ordinateur : le jeu ne connaît que son camp'],
	], [32, 68]),
	h('Interroger beaucoup d’un coup'),
	l(['**IFF AUTO** : l’interrogateur fait le tour tout seul. L’éteindre rend l’avion plus discret.', '**IFF SECTOR** : 30° de chaque côté du curseur ou de la piste. Sans curseur ni piste, tout autour.']),
	h('D’où viennent les codes des autres'),
	p('Dans l’ordre : un autre GlobalEye, puis SRS (seulement sur le PC qui héberge le serveur SRS), puis le nom de l’unité dans la mission, écrit comme pour LotATC : `Viper @IFF:(12)[7384]7512FR`.'),
);

page('Le radar du sol : trois modes',
	p('Page SURF, touche [[R]]. Il dessine le terrain de jour, de nuit et à travers les nuages. [[C]] passe d’un mode au suivant.'),
	i('poste/e3_radar.jpg', '', 79),
	t(['Mode', 'Pour quoi faire', 'À savoir'], [
		['**RBM**', 'Voir large : relief, côtes, villes', 'Refait en 1 seconde, voit aussi droit devant, reste grossier'],
		['**GMT**', 'Trouver ce qui roule : croix jaunes', 'Jusqu’à 32 NM. Un véhicule qui passe de travers reste invisible'],
		['**HRM**', 'Comme RBM, avec les petits détails', 'Bande noire de 2° de chaque côté de la route'],
	], [12, 38, 50]),
	t(['Action', 'Touche'], [
		['Regarder devant, à gauche, à droite', '[[X]]'], ['Portée, de 4,7 à 160 NM', '[[E]] / [[A]]'], ['Geler l’écran, repartir', '[[G]]'], ['Marquer le curseur', '[[B]]'], ['Envoyer la caméra sur le curseur', '[[F]]'], ['Faire une image fine du cadre rose', '[[V]]'], ['Taille du cadre rose : moins, plus', '[[U]] / [[Y]]'], ['Revenir à la carte des pistes', '[[R]]'],
	], [58, 42]),
	n('`RES 617 M` en bas à droite : un point de l’écran couvre 617 mètres. Plus la portée est courte, plus c’est fin. `RADAR SCAN WIDTH` (MENU) resserre le balayage autour du curseur : il repasse plus souvent.'),
);

page('Le radar du sol : l’image fine',
	p('Une zone carrée, prise comme une photo. La plus petite montre chaque maison, et un camion seul fait un point brillant.'),
	s(['Poser le curseur sur la zone. Le cadre **rose** montre ce qui sera pris. **Orange** : impossible, la raison est écrite.', '[[V]] : l’image se prend en 3 à 18 secondes. Plus c’est loin, plus c’est long et plus il y a de grain.', 'Zoom direct autour du curseur : [[E]] plus serré, [[A]] plus large.', 'Ou choisir d’abord : [[U]] et [[Y]] changent le cadre rose, [[V]] le prend.', 'L’image se refait toute seule. [[G]] la gèle.', '[[C]] ramène l’éventail, [[R]] la carte.']),
	t(['Côté de la zone', '80', '40', '20', '10', '4,7', '3,3', '1,3', '0,67 NM'], [['Un point vaut', '309 m', '154 m', '77 m', '39 m', '18 m', '13 m', '5 m', '2,6 m']], [20, 10, 10, 10, 10, 10, 10, 10, 10]),
	h('Lire l’image'),
	g(2, [l(['**Clair** : pentes tournées vers nous, bâtiments, véhicules, navires.', '**Noir** : eau, pistes d’aéroport, et ombre derrière le relief.', 'Les routes et les forêts n’apparaissent pas.']), l(['Le petit avion vert au bord dit de quel côté nous sommes.', 'La flèche N montre le nord.', 'Le petit plan en bas à droite : zone, relèvement, distance, côté.'])]),
	h('Quand il refuse'),
	t(['Message', 'Remède'], [['`TOO CLOSE TO TRACK LINE`', 'Zone à moins de 2° de l’axe de l’avion : tourner un peu'], ['`AREA TOO FAR`', 'Plus de 160 NM : se rapprocher'], ['`AREA TOO CLOSE`', 'Cadre trop grand pour cette distance : [[U]]'], ['`SURF RADAR OFF`', 'RADAR MODE sur SEA ou MIX : [[Alt droite]] [[R]]']], [38, 62]),
	h('Désigner au radar, vérifier à la caméra'),
	s(['[[P]] : la caméra s’affiche à droite du radar. Elle va où tu mets le curseur.', '[[O]] : largeur de sol montrée, 120, 300, 800 ou 2000 mètres.', '[[Espace]] : tu prends la caméra en main, `CAMERA BY HAND`. [[Z]] [[Q]] [[S]] [[D]] la bougent, [[F]] verrouille.', '[[Espace]] encore : le curseur du radar reste sur le point trouvé. [[V]] en fait l’image fine.']),
);

page('La caméra (page EO/IR)',
	g(3, [i('jeu/camera_1.jpg'), i('jeu/camera_2.jpg'), i('jeu/camera_3.jpg')]),
	t(['Action', 'Touche'], [
		['Tourner la caméra, garder appuyé', '[[Z]] [[Q]] [[S]] [[D]] ou flèches ; lentement avec [[Maj gauche]]'],
		['Zoom avant, arrière', '[[E]] / [[A]], garder appuyé'],
		['Piste suivante, puis y aller et la suivre', '[[T]], puis [[F]]'],
		['Verrouiller ce qui est sous la croix, ou lâcher', '[[F]]'],
		['Couleurs (`DAY TV`), chaud en blanc (`IR WHITE HOT`), chaud en noir (`IR BLACK HOT`)', '[[R]]'],
		['Petite image de l’autre infrarouge ; échanger blanc et noir', '[[C]] ; [[V]]'],
		['Contraste, luminosité', '[[Alt droite]] [[C]] / [[X]], [[Alt droite]] [[V]] / [[K]]'],
	], [48, 52]),
	t(['Écran', 'Sens'], [['`TRACKING`, quatre coins verts', 'Elle suit la cible toute seule'], ['`GROUND POINT`, losange vert', 'Elle garde ce point du sol, même quand l’avion tourne'], ['`FOV`, `AZ`, `EL`', 'Champ de 60 à 0,8 degré ; direction de la caméra']], [40, 60]),
	n('**La nuit** : infrarouge chaud en blanc, choisi d’office entre 21 h et 5 h. **Lumière et contraste** : molettes `CAM BRT` et `CAM CONT` ; chaque voie garde son réglage. Lumière à 0 = `AUTO`, selon le soleil. De nuit, `DAY TV` est presque noire. En couleurs, la petite image montre le centre de la grande, grossi trois fois.'),
	h('Qui tient la caméra ? Bouton CAM, ou [[H]]'),
	t(['Situation', 'Geste', 'Voyant'], [['Personne ne l’utilise', 'Un appui : elle est à toi', 'Vert'], ['Un autre poste la tient', 'Un appui : tu la demandes, il est prévenu', 'Orange'], ['Tu as fini', 'Un appui : le poste en attente la reçoit', 'Éteint'], ['Tu attends et c’est urgent', 'Deux appuis de plus en moins de 3 secondes : tu la prends', 'Vert']], [32, 52, 16]),
	p('Il n’y a qu’une caméra pour tout l’avion. Les autres voient l’image sans pouvoir la bouger. Le bas de chaque écran dit qui la tient : `CAM: STN 4`. Changer de place la rend.'),
);

page('Coordonnées et laser',
	h('Pointer sans tourner à la main'),
	t(['Vers', 'Geste'], [['Les points de la route, l’un après l’autre', '[[Alt droite]] [[W]]'], ['Les marques, l’une après l’autre', '[[Alt droite]] [[H]]'], ['Des coordonnées', '[[Maj droite]] et 13 chiffres, puis [[Maj droite]] [[Entrée]]']], [50, 50]),
	p('Les 13 chiffres : 6 pour la latitude, 7 pour la longitude, en degrés, minutes et centièmes, sans espace. `N 42 10.50  E 042 28.90` se tape `4210500422890`. Une faute : [[Maj droite]] [[Retour arrière]].'),
	h('Éclairer une cible'),
	s(['Tenir la caméra, [[H]]. Mettre la croix sur la cible, [[F]] pour verrouiller.', 'Armer : bouton LASER ou [[Alt droite]] [[L]]. Voyant orange, `LASER ARMED - CODE 1688`.', 'Tirer : [[L]]. Voyant vert, `LASER ON`. [[L]] encore pour arrêter.', 'Remettre en sécurité : bouton LASER.']),
	t(['Réglage', 'Comment'], [['Changer le code', '[[Maj droite]] et 4 chiffres, puis [[Maj droite]] [[Entrée]]'], ['Codes permis', 'De 1111 à 1788, sans 0 ni 9, le même que celui de la bombe']], [30, 70]),
	l(['C’est la vraie tache laser de DCS : une bombe ou un missile ami réglé sur ce code la suit.', 'Portée : 20 NM, valeur estimée.', 'Rendre la caméra, éteindre le poste ou se poser coupe le laser.']),
	w('Le laser marche en solo, ou si le GlobalEye est piloté par **l’hôte de la partie**, avec la passerelle installée.'),
	h('Exemple : guider un ami sur un char'),
	s(['Page SURF, [[Alt droite]] [[R]] jusqu’à SURF ou MIXED. Une piste `VEHICLE` apparaît.', '[[T]] pour la choisir, [[F]] pour y envoyer la caméra. Page EO/IR.', '[[E]] pour zoomer jusqu’au type. Classer hostile, [[Alt droite]] [[2]].', '[[B]] pour poser une marque, lire ses coordonnées à la radio.', 'Verrouiller, armer, demander à l’ami son code, tirer quand il annonce le largage.']),
	r('jeu/camera_2.jpg', 38, '', '50% 50%'),
);

page('Parler, alerter, chronométrer',
	g('1fr 58mm', [t(['Commande', 'Effet'], [
		['AFT, CKPT, ALL, OFF (INTERCOM)', 'À qui tu parles : cabine arrière, pilotes, tout l’avion, coupé'],
		['CALL (pupitre)', 'Appelle les pilotes : voyant devant eux'],
		['ALERTE (panneau audio)', 'Bandeau rouge sur les cinq postes, carillon, voyant chez les pilotes. Rappuyer pour l’arrêter'],
		['START STOP, RESET', 'Chrono du pupitre'],
		['Boutons radio du panneau audio', 'Radio écoutée, en vert en bas de l’écran'],
		['OXYGEN', 'NORMAL, 100 %, EMER : affiché en bas de l’écran'],
		['ÉCLAIR et les trois BRT', 'Inscriptions des boutons, et éclat de chaque écran'],
	], [38, 62]), E('op_inter', 'Le boîtier INTERCOM.')], 5),
	p('**Le casque** : clique dessus pour le mettre, sur son crochet pour le reposer. Sans lui, tu n’entends pas les radios et tu ne peux pas parler ; avec lui, les bruits de l’avion baissent.'),
	p('**La planchette** : au-dessus de ton écran. Un clic la pose sur le bureau, un autre sur les cuisses ; clic droit pour revenir. Elle montre le bloc-notes de DCS.'),
	n('La voix passe par **SRS** (2.5 au moins) : interphone avec [[Ctrl droite]] [[Maj droite]] [[*]], radio VHF 1 ou UHF 1 avec [[Ctrl droite]] [[*]]. Casque posé, rien ne passe.'),
	h('Ce qui fait couper un poste'),
	t(['Cause', 'Remède, à l’avant'], [
		['Un seul générateur moteur, ou aucun', 'En remettre un deuxième (`GEN 1` à `GEN 4`)'],
		['`CABIN POWER` sur `OFF`', 'Le relâcher (plafond, n° 8)'],
		['`COOLING` coupé plus de 6 minutes', 'Le remettre, attendre que les baies refroidissent'],
		['`MSN PWR` coupé', 'Le remettre (pylône, bloc N)'],
	], [44, 56]),
	h('Messages fréquents'),
	t(['Message', 'Sens'], [
		['`NOTHING RECEIVED`', 'Aucune piste sur cette page : mauvais mode radar, ou portée trop courte'],
		['`NOT DRAWN`', 'Trop de pistes, ou pistes de l’autre côté. La liste les garde toutes'],
		['`SURF RADAR OFF`', 'Radar en mode AIR : [[Alt droite]] [[R]]'],
		['`IN NET`', 'Liaison 16 en marche'],
		['`EXPORT` refusé', 'Le serveur interdit d’exporter les objets : pas de véhicules ni de laser'],
	], [32, 68]),
);

// =============================================================== 8
chapitre('À plusieurs, touches et limites', 'vues/v10_face.jpg', 'Partager l’avion avec des amis, tous les raccourcis sur trois pages, et ce que le mod ne fait pas.');

page('Voler à plusieurs dans le même avion',
	p('DCS partage la position de l’avion, pas les écrans ni les boutons d’un mod. C’est le GlobalEye qui s’en charge, par les messages de DCS. **Aucune adresse à donner, aucun port à ouvrir, aucun serveur à payer.**'),
	h('Ce qu’il faut chez chaque joueur'),
	s(['Exactement la même version du mod.', 'Le fichier `GlobalEyePasserelle.lua` dans `Saved Games\\DCS\\Scripts\\Hooks`.', 'Relancer DCS après l’avoir posé.']),
	h('Se connecter'),
	s(['Le joueur qui héberge lance la mission. Le mieux : qu’il ait lui aussi le mod et la passerelle.', 'Le pilote prend la place du GlobalEye.', 'Les autres choisissent une place du **même** avion dans la liste.', 'Quelques secondes après, un message « relié au pilote » ou « équipier relié » s’affiche.']),
	t(['Partagé', 'Pas partagé'], [
		['Boutons, pages, pistes, classement, marques, caméra, laser, alertes, route du FMS', 'La vue de chacun, ses touches, l’image fine : chaque PC la calcule'],
	], [55, 45]),
	p('Les boutons et les pages suivent en moins d’une seconde. Les aiguilles sont un peu moins fluides que chez le pilote.'),
	w('**Pas encore essayé entre deux vrais joueurs.** Tout marche sur le banc d’essai. Si ton ami ne voit pas les mêmes écrans, notez l’heure et gardez les deux fichiers dcs.log.'),
	h('Si la liaison ne se fait pas'),
	t(['Vérifier', 'Où'], [
		['Même version', 'Numéro affiché par l’installeur, chez chacun. Le journal de DCS dit « version du mod différente » sinon'],
		['Passerelle présente', '`Scripts\\Hooks`, chez les deux'],
		['Même avion', 'Deux GlobalEye dans la mission ? Prendre une place du bon'],
		['Dernier recours', 'Réseau local ou VPN de jeu : `voie = "direct"` dans `Cockpit\\Scripts\\reglages_reseau.lua`'],
	], [30, 70]),
	h('Un équipage visible'),
	p('Un personnage est assis à chaque place occupée par un autre joueur. Une place vide reste vide.'),
);

page('Toutes les touches : devant',
	g(2, [
		t(['Moteurs et sol', 'Touche'], [['Démarrage auto complet', '[[Windows gauche]] [[Début]]'], ['Arrêt auto complet', '[[Windows gauche]] [[Fin]]'], ['Démarrer les deux moteurs', '[[Maj droite]] [[Début]]'], ['Moteur gauche : marche, arrêt', '[[AltGr]] [[Début]] / [[Fin]]'], ['Moteur droit : marche, arrêt', '[[Ctrl droite]] [[Début]] / [[Fin]]'], ['Freins', '[[Z]]'], ['Frein de parc', '[[Maj gauche]] [[Z]]'], ['Inverseurs', '[[Alt gauche]] [[R]]']], [50, 50]) +
		t(['Vol', 'Touche'], [['Tangage, roulis', 'flèches'], ['Palonnier', '[[W]] / [[X]]'], ['Gaz, continu', '[[+]] / [[−]] du pavé'], ['Gaz, crans de 5 %', '[[Page haut]] / [[Page bas]]'], ['Train', '[[G]]'], ['Volets : un cran de plus', '[[F]]'], ['Volets : un cran de moins', '[[Ctrl gauche]] [[F]]'], ['Volets : tout sortir', '[[Maj gauche]] [[F]]'], ['Aérofreins', '[[B]]']], [50, 50]) +
		t(['Radio', 'Touche'], [['Menu radio de DCS', '[[*]]'], ['Alternat', '[[Ctrl droite]] [[*]]']], [50, 50]) +
		t(['Contre-mesures', 'Touche'], [['Larguer, confirmer', '[[A]]'], ['Un leurre, une paillette', '[[Suppr]] / [[Inser]]'], ['Brouilleur', '[[E]]'], ['Mode', '[[Alt gauche]] [[A]]'], ['Programme', '[[Ctrl gauche]] [[A]]']], [50, 50]),
		t(['Pilote automatique', 'Touche'], [['Engager, couper', '[[Q]]'], ['Coupure du volant', '[[Alt gauche]] [[Q]]'], ['Automanette', '[[Maj gauche]] [[Q]]'], ['TOGA', '[[Alt gauche]] [[T]]'], ['Cap HDG', '[[Alt gauche]] [[1]]'], ['Route NAV', '[[Alt gauche]] [[2]]'], ['Approche APPR', '[[Alt gauche]] [[3]]'], ['Altitude ALT', '[[Alt gauche]] [[4]]'], ['Vario V/S', '[[Alt gauche]] [[5]]'], ['Vitesse tenue FLC', '[[Alt gauche]] [[6]]'], ['Profil VNAV', '[[Alt gauche]] [[7]]'], ['Directeur de vol FD', '[[Alt gauche]] [[8]]']], [50, 50]) +
		t(['Écrans et vues', 'Touche'], [['Menu de l’écran du bas', '[[Alt gauche]] flèches'], ['Portée de la carte', '[[Alt gauche]] [[V]]'], ['Fond de carte', '[[N]]'], ['Point suivant', '[[Alt gauche]] [[N]]'], ['Point précédent', '[[Alt gauche]] [[Maj gauche]] [[N]]'], ['Caméra de la VTH', '[[Alt gauche]] [[,]]'], ['Écran de navigation, retour', '[[Alt gauche]] [[J]] / [[H]]'], ['Vues rapides', '[[Ctrl gauche]] [[1]] à [[6]]'], ['Souris : clic ou regard', '[[Alt gauche]] [[C]]'], ['Tablette gauche', '[[Alt droite]] [[$]] / [[^]]'], ['Siège', '[[Alt gauche]] [[Page haut]] / [[Page bas]]']], [47, 53]),
	], 5),
	n('**À assigner soi-même** : phares et feux, porte, IDENT, mode 4, 7700, page XPDR / IFF, amortisseur de lacet, émission sur COM 1 ou COM 2, molettes de cap, de vitesse et d’altitude.'),
);

page('Toutes les touches : derrière',
	g(2, [
		t(['Partout', 'Touche'], [['Curseur ou caméra', '[[Z]] [[Q]] [[S]] [[D]] ou flèches'], ['Plus lentement', '[[Maj gauche]] en plus'], ['Portée ou zoom', '[[E]] / [[A]]'], ['Piste suivante', '[[T]]'], ['Piste précédente', '[[Maj gauche]] [[T]]'], ['Suivre, verrouiller, lâcher', '[[F]]'], ['Interroger (IFF)', '[[I]]'], ['Classer amie', '[[Alt droite]] [[1]]'], ['Classer hostile', '[[Alt droite]] [[2]]'], ['Classer neutre', '[[Alt droite]] [[3]]'], ['Classer inconnue', '[[Alt droite]] [[4]]'], ['Radar : air, surface, les deux', '[[Alt droite]] [[R]]'], ['Marquer', '[[B]]'], ['Fond de carte', '[[N]]'], ['Prendre, rendre la caméra', '[[H]]']], [48, 52]) +
		t(['Page SURF, radar du sol', 'Touche'], [['Tout, navires, véhicules', '[[J]]'], ['Radar du sol, retour', '[[R]]'], ['Mode RBM, GMT, HRM', '[[C]]'], ['Image du cadre, sa taille', '[[V]], [[U]] / [[Y]]'], ['Zoom direct dans l’image', '[[E]] / [[A]]'], ['Devant, gauche, droite', '[[X]]'], ['Nez ou côté en haut', '[[W]]'], ['Geler', '[[G]]'], ['Caméra à côté', '[[P]]'], ['Largeur de sol', '[[O]]'], ['Caméra en main', '[[Espace]]']], [54, 46]),
		t(['Page EO/IR', 'Touche'], [['Voie suivante', '[[R]]'], ['Petite image', '[[C]]'], ['Échanger les images', '[[V]]'], ['Contraste', '[[Alt droite]] [[C]] / [[X]]'], ['Luminosité', '[[Alt droite]] [[V]] / [[K]]'], ['Vers un point de route', '[[Alt droite]] [[W]]'], ['Vers une marque', '[[Alt droite]] [[H]]']], [48, 52]) +
		t(['Laser et saisie', 'Touche'], [['Armer, sécurité', '[[Alt droite]] [[L]]'], ['Tir, arrêt', '[[L]]'], ['Chiffres', '[[Maj droite]] [[0]] à [[9]]'], ['Effacer un chiffre', '[[Maj droite]] [[Retour arrière]]'], ['Valider', '[[Maj droite]] [[Entrée]]']], [42, 58]) +
		t(['Contre-mesures, poste 3', 'Touche'], [['Larguer, confirmer', '[[Maj droite]] [[Espace]]'], ['Un leurre, une paillette', '[[Suppr]] / [[Inser]]'], ['Mode, programme', '[[Alt droite]] [[,]] / [[P]]'], ['Brouilleur', '[[Alt droite]] [[J]]']], [44, 56]) +
		t(['Places', 'Touche'], [['Pilote, copilote', '[[1]] [[2]]'], ['Opérateurs 1 à 5', '[[3]] à [[7]]'], ['Place suivante', '[[Alt gauche]] [[P]]']], [48, 52]) +
		n('**Sans la passerelle**, ces touches marchent quand même. Elles se règlent alors dans la catégorie « Postes arrière » de l’avion **SAAB GlobalEye**.') +
		n('Manette : tout s’assigne, avec trois axes pour la caméra, dans **SAAB GlobalEye : postes arrière**.'),
	], 5),
);

page('Ce que le mod ne fait pas',
	h('Affiché, sans effet dans le jeu'),
	l(['VHF 3, HF, SATCOM, l’appel de la cabine, l’imprimante, ACARS.', 'Le radar météo : la page et ses boutons marchent, sans image de pluie. DCS ne donne pas la pluie aux mods.', 'Certaines lignes de l’autotest des écrans sont décoratives.']),
	h('Limites venues de DCS'),
	l(['Pas de caméra thermique.', 'Le laser et la tache au sol demandent d’être l’hôte, ou en solo.', 'Un serveur peut interdire l’export des objets : le radar perd alors véhicules et navires.', 'Les avions de l’ordinateur n’ont pas de codes de transpondeur.', 'Les TACAN mobiles, navires et ravitailleurs, ne sont pas disponibles.']),
	h('Valeurs estimées'),
	p('Les vitesses maximales, les performances, la portée du laser et les distances du radar sont des estimations raisonnables, pas des chiffres officiels de l’avion réel.'),
	h('Pas encore vérifié en jeu'),
	t(['Sujet', 'État'], [
		['Nouveau poste de pilotage', 'Vu en jeu de jour, au sol. Restent la nuit, le vol et le démarrage par `ENGINE RUN`'],
		['Écrans cliquables et découpables, caches et cales', 'Marchent sur le banc d’essai, à confirmer en jeu'],
		['Partage des écrans entre deux vrais joueurs', 'Marche sur le banc d’essai, jamais essayé à deux PC'],
		['Transpondeur et IFF', 'Marche sur le banc d’essai, à confirmer en jeu'],
		['Nouveau FMS, ILS et TACAN guidés', 'Marche sur le banc d’essai, à confirmer en jeu'],
		['Taille des chiffres de la VTH', 'À confirmer en jeu'],
		['Contre-mesures', 'Vérifiées en jeu en solo : alerte, affichage d’office, largage AUTO, choix du programme devant et derrière. L’effet du brouilleur et le jeu à plusieurs restent à confirmer'],
	], [46, 54]),
	h('Signaler un problème'),
	s(['Noter ce que tu faisais, la place et la page ouverte.', 'Prendre une capture d’écran.', 'Garder `Saved Games\\DCS\\Logs\\dcs.log` **avant** de relancer DCS : il est effacé à chaque lancement.']),
	n('Mod d’amateur, sans lien avec Saab, Bombardier ni Eagle Dynamics. Fait pour le jeu : rien ici ne vaut pour un vrai avion.'),
);
}
