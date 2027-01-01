// Tuto de la place arrière : node outils/notice_pdf.mjs tuto [vues]. Même écriture que notice_arriere.mjs : [[touche]] `texte d'écran` **gras**
export function tuto({ p, h, i, r, g, t, s, l, n, w, page, chapitre }) {
const E = (x, leg, larg) => i(`ecrans/${x}.png`, leg, larg);

// =============================================================== 1
chapitre('Prendre le poste en main', 'jeu/poste_4.jpg', 'S’asseoir, allumer, savoir à quoi sert chaque bouton et ce qu’il fait vraiment.');

page('Cinq minutes pour démarrer',
	s(['Assieds-toi : touches [[3]] à [[7]], postes 1 à 5. Clavier et souris commandent alors ton poste, plus l’avion.', 'À l’avant, il faut `MSN PWR`, `COOLING`, `RADAR`, `EO/IR` et `LINK 16` en marche. Le démarrage automatique, [[Windows gauche]] [[Début]], le fait.', 'Interrupteur du pupitre sur `ON` : mire, autotest, puis ta page, en une dizaine de secondes.', 'Clique sur ton casque pour le mettre. Sans lui, tu n’entends pas la radio et tu ne peux pas parler.', '[[Alt droite]] [[R]] jusqu’à `MIXED` : le radar surveille le ciel et le sol.', '[[A]] pour voir plus loin, [[E]] pour voir plus près. [[T]] pour passer d’une piste à l’autre.']),
	h('Les cinq postes'),
	t(['Poste', 'Page de départ', 'Son travail'], [
		['**1**', '`SURV`', 'Le contrôleur : il trie les avions et parle aux chasseurs'],
		['**2**', '`SURFACE`', 'Navires, véhicules et radar du sol'],
		['**3**', '`ESM`', 'L’ELINT : il écoute les radars, situe les sites sol-air, tient les contre-mesures'],
		['**4**', '`CAMERA`', 'Il voit, identifie, éclaire au laser'],
		['**5**', '`LINK 16`', 'Il suit les amis'],
	], [12, 24, 64]),
	p('**Une seule carte pour tout.** Les boutons du haut ne changent plus d’écran : ils changent ce que la carte montre et ce que dit le panneau de droite. En bas, `ESM`, `CAMERA` et `GND RDR` ajoutent l’écoute, la caméra ou le radar du sol par-dessus, à n’importe quel poste.'),
	n('Les postes sont identiques : chacun ouvre toutes les pages. Une seule exception : **les contre-mesures ne se commandent qu’au poste 3**. Seul à bord, prends le poste 3 pour l’ELINT, le poste 2 pour le reste.'),
	h('Quatre mots à connaître'),
	t(['Mot', 'Sens'], [['**Piste**', 'Un objet détecté. Il a un numéro, à partir de 101'], ['**Relèvement**', 'La direction, en degrés, comme un cap : 090 est à l’est'], ['**NM**', 'Mille marin : 1,85 km'], ['**FL250**', 'Altitude : 25 000 pieds, environ 7 600 mètres']], [22, 78]),
	h('Réel, ou seulement affiché ?'),
	p('Ce tuto le dit à chaque fois. **Réel** : agit sur un capteur, une piste, une radio ou l’avion. **Affiché** : change un voyant ou un texte, rien derrière.'),
	w('La nouvelle carte, les boutons cliquables et le nouveau radar du sol ont été contrôlés hors du jeu. Ils restent **à vérifier en jeu**.'),
);

page('Les boîtiers autour de toi',
	r('jeu/poste_4.jpg', 62, 'De gauche à droite, sous l’écran : COM, INTERCOM, pupitre, panneau audio.'),
	t(['Commande', 'Ce qu’elle fait', ''], [
		['**Pupitre** : ON / OFF', 'Allume ou éteint le poste', 'Réel'],
		['AIR, SURF, ESM, EO/IR, LINK', 'Changent de page. AIR ouvre `SURV`. SURF encore : tout, navires, véhicules', 'Réel'],
		['CAM', 'Prend, demande ou rend la caméra', 'Réel'],
		['LASER', 'Arme le laser ou le met en sécurité', 'Réel'],
		['CAM BRT, CAM CONT', 'Lumière et contraste de la caméra', 'Réel'],
		['BRT', 'Éclat du grand écran', 'Réel'],
		['CALL', 'Voyant d’appel chez les pilotes', 'Réel'],
		['START STOP, RESET', 'Chronomètre', 'Réel'],
		['**COM** : molette CHAN et DATA, NAV, MENU, COM', 'Choisir et interroger une piste, régler la portée, lancer une action, choisir une radio', 'Réel'],
		['VOL, SQL', 'Volume et silencieux', 'Affiché'],
		['**INTERCOM** : AFT, CKPT, ALL, OFF', 'À qui tu parles : arrière, pilotes, tous, personne. Voix par SRS', 'Réel avec SRS'],
		['Volumes de l’INTERCOM', 'Barres à l’écran', 'Affiché'],
		['**Audio** : VHF 1, UHF 1', 'Radios des pilotes, COM 1 et COM 2. Voix par SRS', 'Réel avec SRS'],
		['VHF 2, VHF 3, UHF 2, HF, L16, SATCOM, CABIN…', 'Le voyant change', 'Affiché'],
		['ALERTE', 'Bandeau rouge aux cinq postes, carillon, voyant chez les pilotes', 'Réel'],
		['ÉCLAIR, lampe de table', 'Lumières du poste', 'Réel'],
		['**OXYGEN** : NORMAL, 100 %, EMER', 'Mode écrit en bas de l’écran', 'Affiché'],
	], [35, 49, 16]),
	n('Tout cela se commande aussi **dans l’écran** : onglets `ACTIONS`, `RADIO`, `STATION`, et bouton `AUDIO` en bas à gauche.'),
);

page('Lire la carte',
	E('clic_air', 'Page `SURV`. Nord en haut, notre avion en vert. Situation d’exemple.', 88),
	g(2, [
		t(['Dessin', 'Sens'], [['Bleu', 'Ami'], ['Rouge', 'Hostile'], ['Vert', 'Neutre'], ['**Jaune**', 'Inconnu : à trier'], ['Trait devant une piste', 'Où elle sera dans deux minutes'], ['Points gris derrière', 'Le chemin déjà suivi']], [48, 52]),
		t(['Dessin', 'Sens'], [['Trait rouge épais, `074/85`', 'L’hostile choisi : au 074, à 85 NM'], ['Traits rouges fins', 'Les autres hostiles'], ['Losanges reliés', 'La route de l’avion ; en magenta, le tronçon en cours'], ['Cercles gris', 'Distance ; le chiffre est en NM'], ['Épingle orange', 'Une marque posée par l’équipage']], [44, 56]),
	]),
	h('La fiche, en haut à droite'),
	t(['Ligne', 'Sens'], [
		['`BEARING` `RANGE NM`', 'Direction et distance depuis nous'],
		['`COURSE` `SPEED KT` `ALTITUDE`', 'Sa route, sa vitesse, son altitude'],
		['`CLOSING`', 'Vitesse de rapprochement en nœuds. Négative : elle s’éloigne'],
		['`ASPECT`', '`HOT` : elle vient vers nous. `FLANK` : en biais. `BEAM` : elle passe de travers. `DRAG` : elle s’en va'],
		['`SEEN`', 'Secondes depuis la dernière détection. Si le chiffre monte, la piste se perd'],
		['`ALTITUDE 5 MIN`', 'Courbe : elle monte, elle descend, ou elle plonge vers nous'],
		['`MAIN+ESM`', 'Qui la voit : radar principal, écoute, Liaison 16'],
	], [36, 64]),
);

page('Tous les boutons de la carte',
	g('1fr 1fr', [t(['Bouton', 'Effet'], [
		['`RNG +` `RNG -`', 'Portée plus grande, plus petite. [[A]] / [[E]]'],
		['`CTR ON US`', 'Recentre sur nous. [[X]]'],
		['`CTR TRACK`', 'Centre sur le curseur, sinon sur la piste. [[W]]'],
		['`MEAS BRAA`', 'Mesure entre deux pistes'],
		['`ZONES`', 'Bullseye et zones de la mission'],
		['`TAGS`', 'Étiquettes : rien, noms, noms et altitudes'],
		['`TRAIL`', 'Chemin suivi'],
	], [38, 62]), t(['Bouton', 'Effet'], [
		['`LINES`', 'Traits rouges : aucun, la piste choisie, tous'],
		['`ROUTE`', 'Route de l’avion'],
		['`GRID`', 'Quadrillage'],
		['`MAP`', 'Relief : éteint, doux, clair. [[N]]'],
		['`TOWNS`', 'Villes et terrains'],
		['`RADAR`', 'Air, surface, les deux. [[Alt droite]] [[R]]'],
		['`PANEL`', 'Cache le panneau de droite'],
	], [32, 68])]),
	p('`N` `S` `E` `W`, au bord de la carte, la font glisser. Pousser le curseur contre le bord fait pareil. Chaque poste a sa propre vue.'),
	h('À droite et en bas'),
	g('1fr 1fr', [t(['Bouton', 'Effet'], [
		['`FRIEND` `HOSTILE` `NEUT` `UNK`', 'Classe la piste, pour tout l’équipage'],
		['`IFF`', 'L’interroge. [[I]]'],
		['`NAME`', 'La nomme, au clavier'],
		['`CAMERA FOLLOW`', 'Y envoie la caméra. [[F]]'],
		['`PREV` `NEXT`', 'Piste précédente, suivante. [[Maj gauche]] [[T]] / [[T]]'],
		['`HOSTILE ON` à `GND ON`', 'Cache une sorte de contacts à **ton** poste seulement'],
	], [44, 56]), t(['Bouton', 'Effet'], [
		['`AUDIO`', 'Ouvre casque et interphone'],
		['`NEXT HOSTILE`', 'Passe à l’hostile suivant'],
		['`IFF ALL`', 'Interroge tout autour'],
		['`MARK`', 'Pose une marque. [[B]]'],
		['`DESEL`', 'Ne choisit plus rien'],
		['`ESM`', 'Pose l’écoute sur la carte : sites, directions, cercles de tir'],
		['`CAMERA`', 'Ouvre la caméra en fenêtre sur la carte'],
		['`GND RDR`', 'Radar du sol, à la place du fond. [[R]] en page SURFACE'],
		['`CALL`', 'Appelle les pilotes'],
		['`OXYGEN`', 'Affiché seulement'],
	], [38, 62])]),
	h('Le curseur'),
	p('[[Z]] [[Q]] [[S]] [[D]] le bougent, [[Maj gauche]] en plus pour aller doucement. Il s’efface après 20 secondes. Un clic sur une piste suffit aussi à la choisir ; un second clic au même endroit passe à la suivante du paquet.'),
	w('Un filtre laissé sur `OFF` cache de vrais avions. S’il manque quelque chose, regarde d’abord les six boutons du bas à droite : ils passent en orange.'),
);

page('L’onglet ACTIONS, famille par famille',
	p('`ACTIONS`, en bas de l’écran, contient tout ce que le poste sait faire. Un bouton gris est sans effet pour l’instant, souvent faute de piste choisie.'),
	t(['Famille', 'Bouton', 'Effet'], [
		['**TRACK**', '`IFF SECTOR`', 'Interroge 30° de chaque côté du curseur ou de la piste ; sinon tout autour'],
		['', '`IFF AUTO`', 'Interroge sans arrêt. L’éteindre : plus discret'],
		['', '`MARK POINT` `CLEAR MARKS`', 'Pose une marque, les efface toutes'],
		['', '`SET BULLSEYE` `MISSION BULL`', 'Pose un bullseye au curseur, ou remet celui de la mission'],
		['**RADAR**', '`GROUND RADAR` `MAP MODE`', 'Ouvre le radar du sol, change son mode'],
		['', '`FINE IMAGE` `IMAGE SIZE -` `+`', 'Prend une image, choisit la taille de la prochaine'],
		['', '`SCAN WIDTH` `FREEZE`', 'Resserre le balayage, gèle l’écran'],
		['', '`SURFACE`', 'Tout, navires ou véhicules. [[J]]'],
		['**CAMERA**', '`FOLLOW TRACK` `RELEASE`', 'Suit la piste, la lâche'],
		['', '`TO WAYPOINT` `TO MARK`', 'Regarde un point de route, une marque'],
		['', '`SENSOR` `CAMERA`', 'Change de voie, prend ou rend la caméra'],
		['**IMAGE**', '`CONTRAST` `BRIGHT`', 'Réglages de l’image'],
		['', '`SECOND PICTURE` `SWAP`', 'Petite image, chaud blanc ou chaud noir'],
		['', '`CAMERA ON RADAR` `BY HAND`', 'Caméra à côté du radar, puis en main'],
		['**LASER**', '`LASER ARM` `LASER FIRE` `CODE`', 'Armer, tirer, changer le code'],
		['**CM**', '`RELEASE` `MODE` `PROGRAM` `JAMMER`', 'Contre-mesures, poste 3 seulement'],
	], [14, 40, 46]),
	g(2, [E('clic_act', 'Famille `TRACK`.'), E('clic_station', '`STATION` : ton casque, tes lumières, ton chrono.')]),
);

// =============================================================== 2
chapitre('Faire du contrôle aérien', 'vues/v10_face.jpg', 'Trier le ciel, le décrire à la radio, amener un chasseur sur sa cible.');

page('Le principe, et ta méthode',
	p('Un contrôleur répond à trois questions : **qui est là, est-ce un ennemi, qui s’en occupe ?** Les chasseurs voient à travers une paille ; toi, tu vois tout autour.'),
	n('Le mod ne donne **aucun ordre aux avions de l’ordinateur**. Tu contrôles des joueurs, à la voix, par SRS ou Discord.'),
	h('Placer l’avion'),
	l(['Haut, 30 000 pieds ou plus : le relief et l’horizon cachent moins.', 'À une bonne distance de la menace : 100 à 150 NM est un bon départ.', 'Demande un aller-retour **de travers** par rapport à la zone. Le grand radar est aveugle à 15° devant et derrière.', 'Virages doux, et dis aux chasseurs quand tu vas perdre l’image.']),
	h('Trier : la boucle à refaire sans arrêt'),
	s(['Page `SURV`, portée 160. `IFF ALL` : les amis deviennent bleus.', 'Prends une piste jaune : clic, ou [[T]].', 'Lis la fiche : `ASPECT`, `SPEED`, `ALTITUDE`, `CLOSING`.', '[[I]] pour l’interroger encore une fois.', 'Classe : [[Alt droite]] [[1]] ami, [[2]] hostile, [[3]] neutre, [[4]] inconnu.', 'Un nom avec `NAME`, comme « GROUPE NORD » : tout l’équipage le verra.', 'Piste suivante. Reviens à la première après le tour complet.']),
	h('Décider du camp'),
	t(['Indice', 'Ce qu’il vaut'], [
		['`VALID` à l’IFF, ou Liaison 16', 'Sûr : ami'],
		['`NO REPLY`', 'Un doute, **pas une preuve** : panne, mauvais code, civil'],
		['Type suivi d’un `?`', 'Probable : deviné d’après son radar'],
		['Type vu à la caméra', 'Sûr pour le type, pas pour le camp'],
		['FL300 à FL390, 400 à 480 nœuds, tout droit', 'Ressemble à un avion de ligne'],
		['Bas et rapide, ou `HOT` avec des virages', 'Suspect'],
	], [48, 52]),
	w('Une piste classée hostile par erreur peut faire abattre un ami. Dans le doute, laisse-la jaune et dis « unknown ».'),
);

page('Donner une position : BRAA et bullseye',
	g('1fr 1fr', [h('BRAA : pour un seul avion') + p('Direction, distance, altitude, aspect, **comptés depuis le chasseur**.') + s(['Clique sur le chasseur ami.', 'Clique sur la cible.', 'Lis le cadre `BRAA`.', '`MEAS BRAA` pour effacer.']),
		h('Bullseye : pour tout le monde') + p('Un point fixe connu de tous. La position est comptée **depuis ce point**.') + s(['Choisis la cible : sa ligne `BULL 251/60` est écrite.', 'Pas de bullseye ? Curseur sur un endroit connu, puis `SET BULLSEYE`, et annonce-le.'])], 6),
	n('**Clic droit** sur un chasseur : il reste la référence. Tu cliques ensuite les cibles l’une après l’autre.'),
	h('INTERCEPT : le cap à donner'),
	p('Sous le BRAA, `INTERCEPT 041` est le cap que le chasseur doit prendre pour rejoindre la cible, avec le temps et la distance qui restent. Le calcul prend sa vitesse actuelle, ou 450 nœuds s’il vole à moins de 200. `NO INTERCEPT` : il est trop lent, il doit accélérer ou attendre qu’elle revienne.'),
	h('Les phrases'),
	t(['Tu veux', 'Tu dis'], [
		['Te présenter', '« Viper 1, Magic, radar contact. »'],
		['Donner une cible', '« Viper 1, BRAA zero-seven-four, eighty-five, twenty-five thousand, hot, hostile. »'],
		['Donner un cap', '« Viper 1, fly heading zero-four-one, target forty miles. »'],
		['Décrire le ciel', '« Magic, two groups. North group bullseye two-five-one, sixty, twenty-four thousand, hostile. »'],
		['Rien à signaler', '« Magic, picture clean. »'],
		['Alerter', '« Viper 1, **threat**, BRAA one-eight-zero, fifteen, ten thousand, hot. »'],
	], [24, 76]),
	h('Ce que les pilotes te demandent'),
	t(['Ils disent', 'Tu réponds'], [
		['« Bogey dope »', 'BRAA de l’ennemi le plus proche d’eux'], ['« Picture »', 'Les groupes, au bullseye'], ['« Declare »', 'Ami, hostile ou inconnu, à l’endroit demandé'], ['« Vector to tanker »', 'Cap et distance du ravitailleur'],
	], [32, 68]),
);

page('Une interception, du début à la fin',
	p('Situation : deux F-16 amis, « Viper », volent près de la côte. Trois pistes jaunes arrivent du nord-est.'),
	t(['Temps', 'Ce que tu fais', 'Ce que tu dis'], [
		['0:00', '`IFF ALL`. Viper passe en bleu, les trois autres restent jaunes', '« Viper 1, Magic, radar contact. »'],
		['0:20', 'Première jaune : 420 nœuds, FL350, `DRAG`. Tout droit : un avion de ligne. [[Alt droite]] [[3]]', 'Rien'],
		['0:40', 'Les deux autres : 480 nœuds, côte à côte, `HOT`. IFF : `NO REPLY`', '« Magic, one group, bullseye two-five-one, sixty, twenty-four thousand, unknown. »'],
		['1:10', 'L’écoute leur donne un type : `MIG-29?`. Les règles de la mission le permettent : [[Alt droite]] [[2]]', '« Magic, that group is hostile. »'],
		['1:20', 'Clic droit sur Viper, clic sur le MiG de tête. Lire `INTERCEPT`', '« Viper 1, fly heading zero-four-one, target forty miles. »'],
		['2:30', 'Portée 80, centrée sur eux avec [[W]]', '« Viper 1, BRAA zero-four-five, thirty, twenty-four thousand, hot. »'],
		['3:30', 'Le chasseur voit la cible : tu te tais, tu surveilles autour', '« Viper 1, Magic, copy. »'],
		['5:00', 'Portée 160. Nouvelles pistes ?', '« Magic, picture clean. »'],
	], [9, 50, 41]),
	h('Annoncer au bon rythme'),
	l(['Au-delà de 40 NM : une annonce par minute environ.', 'Entre 40 et 15 NM : toutes les 15 à 20 secondes, ou dès qu’elle vire.', 'Le pilote dit qu’il voit la cible : silence, sauf danger.']),
	h('Les pièges'),
	t(['Tu vois', 'Pourquoi', 'Que faire'], [
		['Une piste disparaît', 'Relief, zone aveugle, ou avion bas qui passe de travers', 'Annoncer sa dernière position, demander aux pilotes de tourner'],
		['`SEEN` monte', 'Le radar ne la voit plus ; elle continue sur sa lancée, 40 secondes au plus', 'Ne plus donner sa position comme sûre'],
		['Rien du tout', 'Radar en mode `SURF`, ou filtre éteint', '[[Alt droite]] [[R]], puis les six filtres'],
		['Un avion apparaît tout près', 'Avion furtif : visible vers 75 km seulement', '« Threat », tout de suite'],
	], [23, 41, 36]),
	n('Une piste s’affiche après trois passages du radar, soit 12 à 18 secondes. Ce retard est normal.'),
);

// =============================================================== 3
chapitre('Faire de l’ELINT', 'poste/autres_operateur.jpg', 'Écouter les radars ennemis, dire où ils sont et jusqu’où ils tirent. Poste 3, page ESM.');

page('Lire la page ESM',
	g('104mm 1fr', [E('clic_esm', 'Exemple chargé : quatre sites, un chasseur qui verrouille, un missile.'), p('L’écoute ne fait qu’entendre. Elle est **silencieuse** : l’ennemi ne sait pas qu’on l’écoute. Elle donne la **direction** de l’émetteur, jamais sa distance.') + p('C’est la même carte que `SURV`, **nord en haut**, pistes comprises. Le bouton `ESM` du bas pose la même écoute sur les autres pages. Touche un émetteur : son panneau s’ouvre à droite.')], 5),
	t(['Couleur', 'Ce que fait le radar', 'Toi'], [
		['**Vert**, `SEARCH`', 'Il cherche', 'Noter, situer'],
		['**Orange**', 'Il nous suit', 'Prévenir les pilotes, se préparer à virer'],
		['**Rouge**, `LAUNCH`', 'Il tire', 'Contre-mesures, et « break ! » aux pilotes'],
	], [24, 36, 40]),
	h('Le panneau de droite et les étiquettes'),
	t(['Ligne', 'Sens'], [
		['`SA-10`', 'Le type, reconnu à son radar'],
		['`BEARING ONLY`', 'Seulement une direction'],
		['`ERROR 5 NM`, `ERR 5 NM`', 'Situé : il est à moins de 5 NM du centre de l’ellipse'],
		['`ENGAGES 65 NM`', 'Portée de son missile, un ordre de grandeur'],
		['`FLY STRAIGHT`', 'Continue tout droit, la mesure n’est pas finie'],
		['`TRY CAMERA`', 'Moins de 5 NM d’erreur : une piste est créée, tous les postes la voient'],
		['`GET CLOSER`', 'Moins de 2 NM d’erreur, mais trop loin pour la caméra'],
		['`CAMERA READY`', 'Moins de 2 NM d’erreur, et à 18 NM ou moins'],
		['`IDENTIFIED`', 'Vu et reconnu à la caméra'],
		['`AIRBORNE`', 'C’est un avion : pas de triangulation'],
	], [30, 70]),
	h('Les boutons'),
	t(['Bouton', 'Effet'], [['`PREV` `NEXT`', 'Choisir un émetteur ; un clic sur la carte ou la liste aussi'], ['`ITS TRACK`', 'Choisir la piste de cet émetteur. `NO FIX YET` : pas encore situé'], ['`SRCH` `TRK` `FIRE`', 'Dans la liste : il cherche, il nous suit, il tire']], [30, 70]),
);

page('Situer un site sol-air, pas à pas',
	p('Une seule écoute donne une ligne. Deux écoutes, prises de deux endroits, donnent un croisement. **C’est l’avion qui avance qui fait la mesure.**'),
	s(['Choisis l’émetteur dans la liste : `NEXT`.', 'Regarde sa direction. Demande un cap qui le met **sur le côté** : son relèvement plus 90, ou moins 90. Exemple : site au 130, cap 040 ou 220.', 'Demande de voler **droit et à plat**. Au-delà de 5° d’inclinaison, rien n’est mesuré.', 'Une mesure se prend toutes les 5 secondes. L’ellipse paraît sous 20 NM d’erreur, puis rétrécit.', 'À la fin de la ligne droite, demi-tour, puis même chose dans l’autre sens.', 'À `TRY CAMERA`, la piste existe : `ITS TRACK`, puis classe-la hostile, [[Alt droite]] [[2]].', 'Donne sa position : [[B]] sur la carte pour une marque et ses coordonnées.']),
	t(['Distance du site', 'Temps de travers pour 5 NM d’erreur (calcul hors du jeu)'], [['40 NM', 'Environ 2 minutes'], ['120 NM', 'Environ 10 minutes']], [30, 70]),
	w('Voler **vers** le site n’apprend rien : la direction ne change pas. En plus, on entre dans sa zone de tir.'),
	h('Les cercles'),
	t(['Dessin', 'Sens'], [
		['Ellipse orange', 'Il est quelque part là-dedans'],
		['Cercle rouge en tirets', 'Portée du missile, place encore douteuse : prends de la marge'],
		['Cercle rouge plein', 'Portée du missile, place sûre'],
		['`INSIDE SA-6 ZONE`', 'Nous sommes à portée. Sortir **maintenant**'],
		['`SILENT 4 MIN`', 'Radar éteint. L’ellipse grandit avec le temps, car il a pu bouger'],
	], [32, 68]),
	h('Le confirmer sans se faire tirer dessus'),
	l(['Site à longue portée : la caméra demande 18 NM, c’est trop près. Reste dehors et fais une **image radar** avec [[V]], page `SURFACE`.', 'Site à courte portée ou éteint : la caméra, avec [[F]].', 'Une fois reconnu, il reste sur la carte même s’il se tait.']),
	n('Un radar qui n’émet pas ne s’entend pas, et un missile d’épaule n’a pas de radar. **Une page ESM vide ne veut pas dire qu’il n’y a rien.**'),
);

page('Construire la carte des menaces',
	p('Le vrai produit de l’ELINT, c’est une carte que les autres peuvent suivre.'),
	s(['Pendant le trajet, laisse tourner l’écoute : note les types et leurs directions.', 'Traite d’abord le site **dont le cercle touche la route des amis**.', 'Un site à la fois. Les autres se précisent aussi pendant la ligne droite.', 'Classe et nomme chaque site.', 'Pose une marque au bord du couloir sûr : elle paraît aussi chez les pilotes.', 'Annonce : « Magic, SA-11, bullseye one-two-zero, forty, active. »']),
	h('Quand la menace est pour nous'),
	p('La page ESM s’ouvre toute seule au poste 3 dès qu’un radar nous verrouille ou qu’un missile part.'),
	t(['Bouton', 'Touche', 'Effet'], [
		['`RELEASE`', '[[Maj droite]] [[Espace]]', 'Largue le programme. Sert aussi à répondre à `CONFIRM ?`'],
		['`FLARE`', '[[Suppr]]', 'Un leurre, contre un missile infrarouge'],
		['`CHAFF`', '[[Inser]]', 'Une paillette, contre un missile radar'],
		['`MODE`', '[[Alt droite]] [[,]]', '`OFF`, `MAN` à la main, `SEMI` il demande, `AUTO` il largue seul'],
		['`PROG`', '[[Alt droite]] [[P]]', '`FLARES`, `CHAFF`, `MIXED`, `HEAVY`, `PREVENT`, `CORRIDOR`'],
		['`JAM`', '[[Alt droite]] [[J]]', 'Brouilleur de l’avion. Son effet en jeu reste à vérifier'],
	], [18, 28, 54]),
	s(['Lis le conseil : `USE FLARES` ou `USE CHAFF`. En orange, change de programme ; en rouge, il n’en reste plus.', 'Dis aux pilotes d’où ça vient : « Missile, sept heures. »', '`RELEASE`. Les pilotes virent et descendent.', 'Attends que la flèche rouge s’efface avant de revenir sur le site.']),
	n('Il faut `SELF PROT` allumé à l’avant, et être en vol. Conseil : `SEMI` en zone calme, `AUTO` si le poste 3 est vide.'),
	h('Pas encore possible'),
	l(['Brouiller un radar précis choisi sur la carte.']),
);

// =============================================================== 4
chapitre('Bien se servir de la caméra', 'jeu/camera_1.jpg', 'La trouver, la tenir, zoomer, verrouiller, identifier, éclairer au laser.');

page('Les commandes de la caméra',
	g('112mm 1fr', [E('clic_optro', 'Page `CAMERA`, en grand. L’image du jeu remplit le cadre noir.'), p('**D’abord, la prendre : [[H]].** Il n’y en a qu’une pour tout l’avion. Le bouton `CAM`, en haut à gauche, dit `YOURS` quand elle est à toi.') + p('Un autre l’a ? [[H]] la demande. C’est urgent : deux appuis de plus en moins de 3 secondes.') + p('Changer de place la rend.')], 5),
	t(['Geste', 'Touche', 'Bouton'], [
		['Tourner ; lentement', '[[Z]] [[Q]] [[S]] [[D]] ; avec [[Maj gauche]]', ''],
		['Zoom continu, tant que tu tiens', '[[E]] avant, [[A]] arrière', ''],
		['Zoom par paliers : 60, 20, 6, 1,8 et 0,8 degré', '', '`ZOOM +` `ZOOM -`'],
		['Choisir une piste, puis la suivre', '[[T]], puis [[F]]', '`LOCK TRACK`'],
		['Verrouiller ce qui est sous la croix', '[[F]]', ''],
		['Lâcher', '[[F]]', '`DROP`'],
		['Couleurs, chaud en blanc, chaud en noir', '[[R]]', '`LENS`'],
		['Petite image en plus', '[[C]]', '`PIP`'],
		['Chaud blanc contre chaud noir', '[[V]]', '`SWAP`'],
		['Contraste', '[[Alt droite]] [[C]] / [[X]]', '`CON`'],
		['Lumière ; 0 = automatique', '[[Alt droite]] [[V]] / [[K]]', '`BRT`'],
		['Point de route suivant, marque suivante', '[[Alt droite]] [[W]], [[Alt droite]] [[H]]', '`GO TO`'],
	], [44, 34, 22]),
	h('Ce que dit l’écran'),
	t(['Écran', 'Sens'], [
		['`MANUAL`', 'Tu la bouges à la main'], ['`TRACKING`, quatre coins verts', 'Elle suit la cible toute seule'], ['`GROUND POINT`, losange vert', 'Elle garde ce point du sol, même quand l’avion tourne'],
		['`FOV`', 'Champ en degrés. Petit chiffre : gros zoom'], ['`NM`', 'Distance du point regardé'], ['`AZ` `EL`', 'Direction : gauche ou droite, haut ou bas'], ['`NO VIDEO`', 'Pas d’image ; la raison est écrite dessous'],
	], [36, 64]),
);

page('La caméra en fenêtre sur la carte',
	E('clic_fenetre', 'Bouton `CAMERA` du bas, page `SURV`. Aperçu hors du jeu : l’image de la caméra n’y est pas, le cadre est blanc.', 88),
	p('Tu gardes la carte et tu vois l’image. Prends d’abord la caméra avec [[H]], ou laisse un autre poste la tenir : tu regardes son image.'),
	t(['Bouton', 'Touche', 'Effet'], [
		['`CAMERA`, en bas', '[[P]] en radar du sol', 'Ouvre ou ferme la fenêtre, sur toutes les cartes'],
		['`BY HAND`', '[[Espace]]', 'La fenêtre s’agrandit, cadre orange : [[Z]] [[Q]] [[S]] [[D]] bougent la caméra, [[E]] et [[A]] zooment'],
		['`BACK TO CURSOR`', '[[Espace]]', 'Tes touches reprennent le curseur ; il reste sur le point trouvé'],
		['`WIDTH`', '[[O]]', 'Largeur de sol montrée : 120, 300, 800, 2000 mètres'],
		['`FULL SIZE`', '', 'Image en grand, page `CAMERA`. `BACK TO MAP` revient à la carte'],
		['`CLOSE`', '', 'Ferme la fenêtre'],
	], [26, 24, 50]),
	n('Si la caméra est à toi et que tu ne la tiens pas en main, elle va **toute seule** là où tu mets le curseur, ou suit la piste choisie.'),
	w('Fenêtre et couches contrôlées hors du jeu : **à vérifier en jeu**.'),
);

page('La bonne méthode',
	h('Trouver quelque chose : du large au serré'),
	s(['Ne cherche jamais au zoom maximum. **Fais-toi amener** : piste, marque, point de route, ou curseur de la carte et [[F]].', 'Commence à 20 degrés. Repère une route, une rivière, un village.', 'Passe à 6 degrés, recentre, puis à 1,8.', 'Lâche les touches : elle garde le point toute seule.', '[[Maj gauche]] pour les derniers réglages.', '[[F]] : elle verrouille la cible la plus proche de la croix.']),
	g(3, [i('jeu/camera_1.jpg'), i('jeu/camera_2.jpg'), i('jeu/camera_3.jpg')]),
	h('Quelle voie choisir ?'),
	t(['Voie', 'Quand'], [
		['`DAY TV`', 'De jour : lire le terrain, reconnaître une couleur, une forme'],
		['`IR WHITE HOT`', 'De nuit, et pour **chercher** : un moteur chaud est un point blanc'],
		['`IR BLACK HOT`', 'La même image inversée : souvent plus lisible pour les détails d’un véhicule'],
	], [28, 72]),
	p('Cherche avec du contraste, identifie avec moins. La nuit, l’image s’ouvre en infrarouge. En forêt, on ne voit pas les véhicules.'),
	h('Identifier'),
	s(['[[T]], [[F]] : la piste est suivie.', '`ZOOM IN TO IDENTIFY` : zoome. `TOO FAR TO IDENTIFY` : il faut se rapprocher.', '`IDENTIFYING` : ne touche à rien pendant 3 secondes.', 'Le type s’affiche. **À toi de dire le camp** : [[Alt droite]] [[1]] à [[4]].']),
	h('Quand ça bloque'),
	t(['Problème', 'Remède'], [
		['Elle ne bouge pas', 'Tu ne l’as pas : [[H]]'], ['Elle repart sur la cible', 'Elle la suit : [[F]] pour lâcher'], ['[[F]] ne prend que le sol', 'Zoome davantage, à moins de 18 NM pour un véhicule'], ['Image presque noire', 'De nuit en `DAY TV` : [[R]]'], ['`TURRET OFF`', 'Allumer `EO/IR` à l’avant'],
	], [38, 62]),
);

page('Le laser et les coordonnées',
	h('Éclairer une cible pour un ami'),
	s(['Tiens la caméra, croix sur la cible, [[F]] pour verrouiller.', 'Demande le code de sa bombe : « Viper 1, say laser code. »', 'Tape-le : [[Maj droite]] et 4 chiffres, puis [[Maj droite]] [[Entrée]]. De 1111 à 1788, sans 0 ni 9.', 'Arme : [[Alt droite]] [[L]]. `LASER ARMED`.', 'Quand il annonce le largage, tire : [[L]]. `LASER` et le code passent en rouge.', 'Garde la croix dessus jusqu’à l’impact. [[L]] pour arrêter, [[Alt droite]] [[L]] pour la sécurité.']),
	t(['Message', 'Sens'], [['`LASER: NO TARGET`', 'Elle ne voit pas de point au sol, ou trop loin. Portée : 20 NM, valeur estimée'], ['`LASER: NO SPOT`', 'Le jeu n’a pas créé la tache : vois l’encadré']], [34, 66]),
	w('C’est la vraie tache laser de DCS, mais elle ne marche qu’**en solo, ou si le GlobalEye est chez l’hôte** de la partie, avec la passerelle installée.'),
	h('Regarder des coordonnées'),
	p('[[Maj droite]] et 13 chiffres sans espace, puis [[Maj droite]] [[Entrée]]. Six pour la latitude, sept pour la longitude, en degrés, minutes et centièmes.'),
	t(['Coordonnées', 'À taper'], [['N 42°10.50  E 042°28.90', '`4210500422890`'], ['N 35°04.25  E 036°41.00', '`3504250364100`']], [50, 50]),
	p('Une marque est posée, et la caméra y va si elle est à toi. Une faute : [[Maj droite]] [[Retour arrière]].'),
	h('Travailler avec les marques'),
	l(['[[B]] pose une marque au curseur ; page `CAMERA`, au point sous la croix.', 'Neuf au plus, visibles par tous les postes, le radar du sol et les pilotes.', 'Curseur dessus, puis [[B]] : elle s’efface.', '[[Alt droite]] [[H]] : la caméra passe de l’une à l’autre.', 'Le pilote tape `MARK1` au FMS puis `EXEC` : l’avion y va.', 'Elles n’apparaissent pas sur la carte F10 du jeu.']),
	h('Bon partage entre les postes 2 et 4'),
	p('Le poste 2 trouve au radar et pose une marque. Le poste 4 y saute avec [[Alt droite]] [[H]], identifie et éclaire. Personne ne cherche deux fois.'),
);

// =============================================================== 5
chapitre('Le nouveau radar du sol', 'vues/v05_decollage.jpg', 'Viser presque partout, prendre une image, zoomer dedans, choisir le cadre suivant.');

page('Prendre une image et zoomer dedans',
	p('Le radar « photographie » un carré de terrain, de jour, de nuit et à travers les nuages. Tu peux viser **partout jusqu’à 160 NM**, sauf dans deux bandes de 4 degrés : droit devant et droit derrière.'),
	h('Première image'),
	s(['Radar en `SURF` ou `MIXED` : [[Alt droite]] [[R]].', 'Page `SURV` ou `SURFACE`, curseur sur l’endroit, ou une piste choisie.', '[[V]]. L’écran du radar s’ouvre, `RADAR MAPPING` compte les secondes.', 'Une image grossière paraît d’abord, la fine la recouvre.']),
	h('Ensuite, dans l’image'),
	t(['Touche', 'Bouton', 'Effet'], [
		['[[E]]', '`ZOOM +`', '**Zoom direct** : reprend tout de suite, un cran plus serré, autour du curseur'],
		['[[A]]', '`ZOOM -`', 'Dézoom direct, un cran plus large'],
		['[[U]]', '`FRAME -`', '**Aperçu** : le cadre rose de la prochaine image rétrécit. Rien n’est pris'],
		['[[Y]]', '`FRAME +`', 'Aperçu : le cadre s’élargit'],
		['[[Z]] [[Q]] [[S]] [[D]]', '', 'Déplace ce cadre'],
		['[[V]]', '`TAKE FRAME`', '**Valide** : prend l’image du cadre rose'],
		['[[G]]', '`HOLD`', 'Gèle l’image ; sinon elle se refait seule'],
		['[[C]]', '`MODE`', 'Revient au balayage en éventail'],
		['[[R]]', '`EXIT`', 'Revient à la carte'],
	], [22, 22, 56]),
	n('**[[A]] et [[E]] quand tu es pressé. [[U]], [[Y]] puis [[V]] quand tu veux choisir** : tu places le cadre au bon endroit, et tu ne paies le temps de prise qu’une fois.'),
	h('Huit tailles'),
	t(['Côté, en NM', '80', '40', '20', '10', '4,7', '3,3', '1,3', '0,67'], [['Un point vaut', '309 m', '154 m', '77 m', '39 m', '18 m', '13 m', '5 m', '2,6 m']], [20, 10, 10, 10, 10, 10, 10, 10, 10]),
	p('Au plus serré, chaque maison se distingue et un camion fait un point brillant. L’avion doit rester hors du cadre : de très près, les grandes tailles sont refusées.'),
);

page('La distance se paie',
	E('radar_grain', 'Le même terrain d’essai, carré de 10 NM, vu de 17, 71 et 141 NM. Calcul hors du jeu.'),
	p('Plus la zone est loin, plus l’image a de **grain** et plus elle est **longue** à prendre. Plus le cadre est petit, plus c’est long aussi.'),
	t(['Distance', '30 NM', '80 NM', '160 NM'], [['Carré de 10 NM', '4 s', '8 s', '14 s'], ['Carré de 0,67 NM', '5 s', '10 s', '18 s'], ['Grain', 'Faible', 'Moyen', 'Fort']], [34, 22, 22, 22]),
	p('Ces durées sont des réglages du mod, pas des chiffres du vrai avion.'),
	h('Lire l’image'),
	g(2, [l(['**Clair** : pentes tournées vers nous, bâtiments.', '**Points brillants** : véhicules arrêtés, navires.', '**Noir** : eau, pistes d’aéroport, ombre derrière le relief.']), l(['La flèche N montre le nord.', 'Le petit avion vert dit de quel côté nous sommes.', 'Ni routes ni forêts. Ce qui roule est flou et disparaît.'])]),
	h('Quand il refuse : cadre orange'),
	t(['Message', 'Remède'], [
		['`TOO CLOSE TO TRACK LINE`', 'Zone droit devant ou derrière : quelques degrés de virage suffisent'],
		['`AREA TOO FAR`', 'Plus de 160 NM : se rapprocher'],
		['`AREA TOO CLOSE`', 'Cadre trop grand pour cette distance : [[U]]'],
		['`SURF RADAR OFF`', '[[Alt droite]] [[R]] jusqu’à `SURF` ou `MIXED`'],
	], [38, 62]),
	h('Trois conseils'),
	l(['Prends la même zone **de deux côtés** : ce qui était dans l’ombre du relief apparaît.', 'Une bande noire en travers de l’image ? C’est la zone aveugle. Attends que l’avion ait tourné.', 'De loin, commence à 10 NM, repère, puis serre. Un petit carré lointain mal placé coûte 18 secondes.']),
);

page('L’éventail, et la caméra à côté',
	p('[[R]] en page `SURFACE`, ou `GND RDR` en bas de n’importe quelle page, ouvre l’éventail : une vue large, refaite sans arrêt. [[C]] change de mode.'),
	i('poste/e3_radar.jpg', 'Photos en jeu d’une version plus ancienne : les images radar sont les mêmes, les boutons ont changé.', 58),
	t(['Mode', 'Pour'], [['`RBM`', 'Voir large : relief et côtes. Rapide et grossier'], ['`GMT`', '**Ce qui roule** : croix jaunes, jusqu’à 32 NM. Un véhicule qui passe de travers reste invisible'], ['`HRM`', 'Comme RBM, avec les petits détails']], [16, 84]),
	t(['Touche', 'Dans l’éventail'], [['[[E]] / [[A]]', 'Portée, de 4,7 à 160 NM'], ['[[X]]', 'Regarder devant, à gauche, à droite'], ['[[W]]', 'Nez de l’avion en haut, ou côté regardé en haut'], ['[[U]] / [[Y]], puis [[V]]', 'Taille du cadre rose, puis image de ce cadre'], ['[[B]]', 'Marquer le curseur']], [30, 70]),
	h('Radar et caméra ensemble'),
	s(['[[P]] : la caméra s’affiche à droite. Elle va toute seule où tu mets le curseur.', '[[O]] : largeur de sol montrée, 120, 300, 800 ou 2000 mètres.', '[[Espace]] : `CAMERA BY HAND`. [[Z]] [[Q]] [[S]] [[D]] la bougent, [[A]] et [[E]] la zooment, [[F]] verrouille.', '[[Espace]] encore : le curseur du radar reste sur ce que tu as trouvé. [[V]] en fait l’image.']),
	h('Trouver des véhicules arrêtés'),
	p('Le radar ne donne qu’un carré jaune : `AREA 10 NM` après 45 secondes, `5 NM` après 2 minutes, `2 NM` après 5 minutes. Curseur dedans, [[V]], cherche les points brillants, curseur dessus, [[F]], zoome, [[F]] : la piste est posée.'),
);

// =============================================================== 6
chapitre('S’entraîner et dépanner', 'jeu/camera_2.jpg', 'Six exercices dans l’ordre, les pannes fréquentes, et l’aide-mémoire à garder sous les yeux.');

page('Six exercices',
	t(['Exercice', 'Quoi faire', 'Réussi quand'], [
		['**1. La carte** (5 min)', 'Poste 1. Portée, déplacement, `TAGS`, `LINES`, filtres', 'Tu reviens sur nous en une touche'],
		['**2. Le tri** (10 min)', 'Mission avec amis, civils et ennemis. `IFF ALL`, puis chaque piste jaune', 'Plus une piste jaune non regardée'],
		['**3. Le BRAA** (10 min)', 'Clic droit sur un ami, puis trois cibles. Dis les phrases à voix haute', 'Moins de 10 secondes par annonce'],
		['**4. L’ELINT** (15 min)', 'Un site sol-air allumé, à 60 NM. Voler de travers', '`ERROR` sous 5 NM sans entrer dans le cercle rouge'],
		['**5. Le radar du sol** (10 min)', 'Une ville à 50 NM. Carré de 10, puis 4,7, puis 1,3 avec [[U]] et [[V]]', 'Tu distingues les maisons'],
		['**6. La chaîne complète** (20 min)', 'Carré jaune, image radar, caméra, type, marque, laser', 'Une cible éclairée sans chercher à la caméra'],
	], [26, 44, 30]),
	h('Ça ne marche pas'),
	t(['Tu vois', 'Regarde'], [
		['Écran noir', 'Interrupteur du poste, puis `MSN PWR` et les générateurs à l’avant'],
		['Le poste s’est éteint en vol', '`COOLING` coupé plus de 6 minutes, ou un seul générateur'],
		['`NOTHING RECEIVED`', 'Mode du radar, portée trop courte'],
		['Aucun véhicule ni navire', 'Passerelle absente, ou serveur qui interdit l’export des objets'],
		['Fond de carte noir', 'Relief fait pour Caucase, Syrie, golfe Persique et Afghanistan seulement'],
		['Les touches pilotent l’avion', 'Tu es à l’avant : [[3]] à [[7]]'],
		['Une touche fait autre chose', '[[R]] [[C]] [[V]] [[A]] [[E]] changent de sens entre radar du sol et caméra'],
		['On ne t’entend pas', 'Casque posé, interphone sur `OFF`, ou SRS fermé'],
		['Écran figé sur le radar', '`HELD` : [[G]]'],
	], [34, 66]),
	h('Me signaler un problème'),
	p('Note le poste, la page et l’heure, prends une capture, et garde `Saved Games\\DCS\\Logs\\dcs.log` avant de relancer DCS : il est effacé à chaque lancement.'),
);

page('Aide-mémoire',
	g(2, [
		t(['Partout', ''], [['Places', '[[3]] à [[7]]'], ['Curseur, caméra', '[[Z]] [[Q]] [[S]] [[D]]'], ['Près, loin, ou zoom', '[[E]] / [[A]]'], ['Piste suivante', '[[T]]'], ['Suivre, lâcher', '[[F]]'], ['IFF', '[[I]]'], ['Ami, hostile, neutre, inconnu', '[[Alt droite]] [[1]] [[2]] [[3]] [[4]]'], ['Mode du radar', '[[Alt droite]] [[R]]'], ['Marque', '[[B]]'], ['Centrer sur nous, sur la piste', '[[X]] , [[W]]'], ['Relief', '[[N]]']], [54, 46]) +
		t(['ELINT, poste 3', ''], [['Larguer, confirmer', '[[Maj droite]] [[Espace]]'], ['Leurre, paillette', '[[Suppr]] / [[Inser]]'], ['Mode, programme', '[[Alt droite]] [[,]] / [[P]]'], ['Brouilleur', '[[Alt droite]] [[J]]']], [46, 54]),
		t(['Radar du sol', ''], [['Ouvrir, quitter', '[[R]]'], ['Prendre l’image, valider le cadre', '[[V]]'], ['Zoom direct', '[[E]] / [[A]]'], ['Aperçu du prochain cadre', '[[U]] / [[Y]]'], ['Mode, retour à l’éventail', '[[C]]'], ['Côté regardé, sens', '[[X]] , [[W]]'], ['Geler', '[[G]]'], ['Tout, navires, véhicules', '[[J]]'], ['Caméra à côté, sa largeur', '[[P]] , [[O]]'], ['Caméra en main', '[[Espace]]']], [58, 42]) +
		t(['Caméra', ''], [['Prendre, rendre', '[[H]]'], ['Voie', '[[R]]'], ['Petite image, échanger', '[[C]] , [[V]]'], ['Vers point de route, marque', '[[Alt droite]] [[W]] , [[H]]'], ['Laser : armer, tirer', '[[Alt droite]] [[L]] , [[L]]']], [54, 46]),
	], 5),
	h('Trois phrases à retenir'),
	l(['**Contrôle** : IFF, fiche, classement, puis BRAA depuis le chasseur.', '**ELINT** : le site sur le côté, tout droit, jusqu’à ce que l’ellipse rétrécisse.', '**Radar et caméra** : le radar trouve, la caméra confirme, toi tu décides.']),
	n('Les touches sont celles d’un clavier français. Elles se changent dans DCS, avion « SAAB GlobalEye : postes arrière ».'),
);
}
