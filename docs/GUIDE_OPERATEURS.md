# Guide des opérateurs du GlobalEye

Le GlobalEye est un avion de guet : son radar voit très loin, et cinq opérateurs assis à l'arrière surveillent le ciel et la mer. Chaque objet détecté s'appelle une **piste** ; elle a un numéro (101, 102…).

**S'asseoir à un poste** : touches 3 à 7 (opérateurs 1 à 5). En multijoueur, la liste des places donne le rôle de chacun : 1 radar air, 2 radar surface, 3 ESM et contre-mesures, 4 caméra, 5 Liaison 16. C'est la page de départ : chaque poste peut ouvrir toutes les autres. Radar, écoute, tourelle et Liaison 16 doivent être en marche au poste de pilotage (le démarrage automatique le fait).

**Les touches changent avec la place** : dès que tu t'assois à l'arrière, le clavier ne pilote plus l'avion, il commande ton poste. Réglages DCS : avion « SAAB GlobalEye : postes arrière ».

## Les cinq pages
Les cinq postes sont identiques : chacun peut ouvrir n'importe quelle page. Au départ, chaque poste montre la sienne.

| Poste | Touche | Page | À quoi elle sert |
|---|---|---|---|
| 1 | SITUATION AÉRIENNE | AIR PICTURE | Les avions autour de nous |
| 2 | SITUATION MARITIME | SURFACE PICTURE | Les navires et les véhicules. Il faut le petit fichier « passerelle » (posé sur ce PC) ; sans lui, on ne situe que ceux qui émettent, après une minute de vol |
| 3 | ÉCOUTE RADAR | ELECTRONIC SUPPORT | Les radars qui nous éclairent : on sait d'où ils viennent, pas à quelle distance. Près du centre = signal fort |
| 4 | OPTRONIQUE | ELECTRO OPTICAL TURRET | La vraie image de la caméra sous l'avion : elle tourne partout, zoome et suit une piste |
| 5 | LIAISONS | LINK 16 | Ce que les avions et navires amis nous envoient par radio |

## Lire la carte
Le nord est en haut, à toutes les pages. Le grand cercle est la portée choisie, le petit la moitié. Le grand radar ne voit rien à 15° devant et derrière.
- **Forme** : triangle = avion, bateau = navire, carré = sol. Le trait montre où l'objet sera dans deux minutes.
- **Couleur** : bleu = ami, rouge = hostile, vert = neutre, jaune = inconnu.
- **Écoute radar** : vert = il cherche, ambre = il nous suit, rouge = il tire.

## Le curseur des cartes (pages SURV, SURFACE et LINK 16)
| Action | Touche |
|---|---|
| Déplacer le curseur | Z / Q / S / D |
| Déplacement lent et précis | Maj gauche + Z / Q / S / D |
| Choisir un contact | poser le curseur dessus, T pour le suivant, Maj gauche + T pour le précédent |
| Envoyer la caméra sur ce contact, ou sur ce point du sol s'il n'y a rien dessous | F |
| Portée plus petite / plus grande | E / A |
| Remettre l'avion au centre | X |
| Centrer sur le curseur, sinon sur la piste choisie | W |
| **Marquer** le point du curseur (sinon le contact choisi) | B |
| Effacer une marque | curseur dessus, puis B |
| Fond de carte : clair, éteint, doux | N |

Le relèvement et la distance du curseur s'affichent en bas à droite de la carte. Il disparaît après 20 secondes. Poussé contre le bord, il fait glisser la carte.

**La carte** (31/12/2026, à vérifier en jeu) : le nord en haut, le GlobalEye en silhouette verte. Les pages SURV et SURFACE se déplacent librement, poste par poste : `N`, `S`, `E`, `W` au bord de la carte, `CTR ON US`, `CTR TRACK`. Trait rouge épais et chiffre : relèvement et distance de l'hostile choisi ; traits fins : les autres hostiles (`LINES` : tous, un seul, aucun). `TAGS`, `TRAIL`, `ROUTE`, `GRID`, `MAP`, `TOWNS` allument ou éteignent chaque couche. En bas à droite, `HOSTILE`, `FRIEND`, `UNK`, `NEUTRAL`, `SEA`, `GND` cachent une sorte de contacts à ce poste seulement ; les contacts cachés sont comptés en ambre. La page SURV montre aussi les navires et les véhicules.

**Les marques** (9 au plus) : une épingle ambre numérotée, avec ses coordonnées dans la ligne de message. Elle paraît sur les cartes de tous les postes, sur le radar du sol et sur la carte des pilotes. F envoie la caméra dessus, V fait l'image radar autour. Page OPTRONIQUE, B marque le point du sol sous la croix. Elles ne paraissent ni sur la carte F10 du jeu, ni dans l'image de la caméra.

**Le fond de carte** : relief ombré, côtes, lacs, fleuves, routes, frontières et villes en noir et blanc, plus précis quand on se rapproche. Fait pour le Caucase, la Syrie, le golfe Persique et l'Afghanistan ; ailleurs, le fond reste noir.

## Ce que voit le radar
- **Plus la cible est grosse, plus on la voit loin** : très gros avion jusqu'à 550 km, chasseur vers 200 à 370, avion furtif vers 75. Navire jusqu'à l'horizon. Véhicule en mouvement à 200 km, un peu plus en groupe.
- **On peut perdre une piste** : relief, horizon, zones aveugles devant et derrière, cible trop loin, ou avion bas qui vole de flanc (son écho se noie dans celui du sol). Elle continue alors sur sa lancée, son âge (AGE) monte, puis elle s'efface après 40 secondes, 2 minutes pour un navire ou un véhicule.

## Page SURF : navires, véhicules ou les deux
Touche **SURF** de la console pour ouvrir la page. Un nouvel appui sur SURF, ou **J**, passe de MIX (tout) à SEA (navires) puis GROUND (véhicules). Le choix s'écrit en haut de l'écran, en ambre s'il cache quelque chose. Chaque poste a le sien. Il trie les pistes ; l'image du radar du sol, elle, montre toujours tout.

## Le radar du sol (page SURFACE)
Il voit le terrain de jour, de nuit et à travers les nuages. Ses modes sont ceux du F-15E. Refait le 31/12/2026, *à vérifier en jeu*.

| Action | Touche |
|---|---|
| Passer de la carte des pistes à l'écran du radar, et revenir | R |
| Changer de mode : RBM, GMT, HRM | C |
| Regarder devant, à gauche, à droite (DCLT) | X |
| Nez de l'avion en haut, ou côté regardé en haut | W |
| **FRZ** : geler l'écran, puis repartir | G |
| Marquer le point du curseur | B |
| Portée plus petite / plus grande (4,7 à 160 NM) | E / A |
| Faire une image fine autour du curseur, ou de la piste choisie (aussi depuis SURV et LINK 16) | V |
| **Dans l'image : zoom direct**, plus serré / plus large | E / A |
| **Aperçu du prochain cadre** (rose) : plus petit / plus grand | U / Y |
| **Prendre ce cadre** | V |
| Quitter l'image : éventail / carte | C / R |
| Envoyer la caméra sur le curseur | Z / Q / S / D puis F |
| Caméra à côté du radar : montrer / cacher | P |
| Largeur de sol montrée par la caméra (120, 300, 800, 2000 m) | O |
| **Prendre la caméra en main**, puis rendre la main au curseur | Espace |

**Désigner au radar et vérifier à la caméra**
1. P, ou `CAMERA` en bas : l'image de la caméra s'affiche en haut à droite (en fenêtre à gauche sur les autres cartes). Elle va toute seule où tu mets le curseur, et suit la piste choisie avec T.
2. Espace : l'image s'agrandit, cadre ambre (CAMERA BY HAND). Z, Q, S, D bougent la caméra, A et E la zooment, F verrouille ce qui est sous la croix. Le curseur du radar suit le point regardé.
3. Espace encore : le curseur reste sur le point trouvé et reprend la main. V fait alors l'image fine de cet endroit.

Sous des arbres, la caméra ne voit que la forêt : le radar du jeu détecte quand même les véhicules.

**Les trois modes**, en éventail. La finesse est écrite en bas à droite (RES 617 M : un point de l'écran couvre 617 m) ; elle s'améliore quand la portée diminue :
- **RBM** : la carte large. Elle se redessine en 1 seconde environ, voit aussi droit devant, mais reste grossière.
- **GMT** : les croix jaunes sont les véhicules qui roulent, jusqu'à 32 NM. Un véhicule qui passe de travers, sans s'approcher ni s'éloigner, reste invisible. Jusqu'à 40 NM de portée, ces croix paraissent aussi sur la carte RBM.
- **HRM** : la même vue, qui montre en plus les petits détails (maisons isolées, véhicules). Une bande noire de 2° de chaque côté de la route, devant et derrière : le radar n'y voit rien.

**Le balayage** : l'antenne est électronique, toutes les directions partent ensemble. Un arc vert s'éloigne de l'avion et refait l'image derrière lui.

**Le sens de l'avion** : la grande flèche verte part de l'avion et montre où il va, sur la carte, l'éventail et l'image fine. HDG donne son cap.

En haut à gauche, la direction du curseur depuis le nez et sa distance : AZ 026R  R 34.0 = 26° à droite, 34 NM. Dans la molette ACTION, RADAR SCAN WIDTH resserre le balayage autour du curseur (FULL, HALF, QTR) : il repasse plus souvent.

**L'image fine (V)** : une zone carrée, prise comme une photo.
1. Pose le curseur. Le cadre rose montre ce qui sera pris ; ambre, c'est impossible, avec la raison.
2. Appuie sur V. Une première image grossière paraît, puis la fine la remplace. RADAR MAPPING compte les secondes : 4 s à 30 NM, 8 s à 80 NM, 14 s à 160 NM pour un carré de 10 NM, un peu plus pour un petit carré. Le grain augmente aussi avec la distance.
3. Pour zoomer : E prend tout de suite un carré plus serré autour du curseur, A un plus large. Ou bien U et Y changent le cadre rose sans rien prendre, et V le valide.
4. Tant que l'écran reste ouvert, l'image est refaite toute seule, toutes les 10 secondes au moins. AGE dit son âge. **G** la gèle (FRZ).

Finesse : 480 points de côté, comme le F-15E. La plus petite zone (0,67 NM) donne 2,6 m par point : on distingue chaque maison, et un camion seul fait un point brillant, vu en jeu à 20 km. Zone de 4,7 NM : 18 m ; de 10 NM : 39 m ; de 80 NM : 309 m.

Tailles : 80, 40, 20, 10, 4,7, 3,3, 1,3 et 0,67 NM de côté. Toutes vont jusqu'à 160 NM ; de près, l'avion doit rester hors du cadre (celle de 10 NM : 6,5 NM au moins). U et Y changent la taille sur l'éventail, sur la carte ou sur l'image : le cadre rose suit, la portée ne bouge pas. V choisit tout seul la taille permise la plus proche.

**Lire l'image**
- **Clair** : pentes tournées vers nous, bâtiments, véhicules et navires (points brillants).
- **Noir** : eau, rivières, pistes d'aéroport, et ombre derrière le relief : là, le radar ne voit rien.
- Côté en haut : le bas est le plus proche de nous. Nez en haut : c'est le bord où se trouve l'avion. La flèche N montre le nord. Le petit avion vert au bord dit de quel côté nous sommes et où nous volons.
- En bas à droite, un petit plan : l'avion au centre (son avant en haut), la zone et les angles morts, puis le relèvement (BRG), la distance (NM) et le côté.
- Sur la carte des pistes, le cadre bleu montre la dernière image prise.
- Les routes et les forêts n'apparaissent pas.
- Refus possibles : **TOO CLOSE TO TRACK LINE** (droit devant ou derrière), **AREA TOO FAR**, **AREA TOO CLOSE**, **SURF RADAR OFF** (radar coupé ou en mode air).

## Les contre-mesures (poste 3, page ESM)
Le bloc COUNTERMEASURES en haut à droite montre le mode, le programme, le stock, le brouilleur et le détecteur de missiles.
- **Modes** : OFF (rien ne part), MAN (on largue à la main, au départ), SEMI (le poste demande **CONFIRM ?**), AUTO (largue seul).
- **Programmes** : FLARES (leurres, missiles infrarouges), CHAFF (paillettes, missiles radar), MIXED (les deux, au départ), HEAVY (beaucoup des deux), PREVENT (un leurre toutes les deux secondes pendant 20 secondes, en zone à risque), CORRIDOR (deux paillettes par seconde pendant 12 secondes).
- Il faut l'interrupteur SELF PROT, à l'arrière du pylône, et être en vol. Les pilotes ont les mêmes commandes.
- **Menace** : la page ESM s'affiche seule au poste 3 dès qu'un radar nous verrouille (flèche ambre, LOCKED) ou qu'on nous tire dessus (flèche rouge, LAUNCH ou MISSILE). La page d'avant revient ensuite. Si l'opérateur change de page, elle ne s'impose plus jusqu'à la menace suivante.
- **Conseil** : USE FLARES ou USE CHAFF en vert ; en ambre (SET), le programme choisi n'en contient pas ; en rouge, il n'en reste plus.
- Radar ennemi éteint, ou missile d'épaule sans radar : rien avant le départ du missile.
- **MSL WARNER N/A** : ce serveur ne donne pas les missiles ; seuls les tirs guidés au radar sont annoncés.

## Trouver des véhicules arrêtés (poste 2, page SURF)
Le radar ne donne pas leur place, seulement un carré jaune à fouiller : **AREA 10 NM** après 45 secondes, **5 NM** après 2 minutes, **2 NM** après 5 minutes. Il ne fera pas mieux. Quatre zones au plus à la fois.
1. Poser le curseur dans le carré et prendre une image fine du radar (R, puis V) : les véhicules y font des points brillants.
2. Curseur sur un point, F : la caméra y va.
3. Zoomer jusqu'à voir les véhicules, puis F : la piste est posée à leur vraie place, et le carré disparaît. Au-delà de 18 NM ou sans zoom, F ne prend que le sol (**GROUND POINT HELD**).
   En infrarouge chaud en blanc, les véhicules sont de petits points blancs. En forêt, on ne les voit pas.
4. Garder la caméra dessus 3 secondes : le type s'affiche.
- Un véhicule qui **roule** donne une piste tout de suite, sans type.
- Une zone de 2 NM que personne ne fouille laisse sa place au bout de 5 minutes si un autre groupe attend.

## Situer un site sol-air (poste 3, page ESM)
L'écoute donne une direction, pas une distance. Il faut entendre le radar depuis plusieurs endroits.
1. DATA : choisir l'émetteur. **BEARING ONLY** : direction seule.
2. Demander aux pilotes de voler droit, avec le site **sur le côté** (**FLY STRAIGHT**). Vers le site, rien ne se précise ; en virage, rien n'est compté.
3. Une ellipse ambre paraît, puis rétrécit. **ERROR 5 NM** : le site est à moins de 5 NM du centre.
4. **CAMERA READY** : appuyer sur DATA, puis F, et zoomer. Un site reconnu à la caméra devient **IDENTIFIED**.
- **Zone rouge** : portée du missile. En tirets, la place du site n'est pas sûre ; en trait plein, elle l'est. **INSIDE SA-6 ZONE** : nous sommes dedans.
- Radar éteint : l'ellipse reste et grandit, puis s'efface.
- La molette NAV règle l'échelle de la page.

## Identifier
Le radar ne donne pas le type. Un contact s'affiche **UNK**, **SHIP**, **VEHICLE** ou **6 VEHICLES** tant que personne ne l'a identifié.
- **Caméra** : la suivre et zoomer. « ZOOM IN TO IDENTIFY » puis « IDENTIFYING » s'affichent en haut de l'image ; après 3 secondes, le type apparaît : **6x T-72B**, ou **T-72B +5** si le groupe est mélangé.
- **Écoute** : son radar trahit un type probable, suivi d'un point d'interrogation : **MOSCOW?**
- **Liaison 16** : les amis équipés donnent leur type.

Le type ne dit pas le camp : c'est à l'opérateur de classer ami, hostile ou neutre.

## Choisir et classer une piste
Tout passe par la **molette CANAL** du petit panneau radio. Les quatre touches à côté changent son rôle ; la ligne bleue en bas de l'écran le rappelle.

| Touche | Tourner la molette | Appuyer sur la molette | Volet de droite |
|---|---|---|---|
| **DATA** (au départ) | Piste suivante ou précédente | Demander « ami ou pas ? » (IFF) | Liste des pistes |
| **NAV** | Portée, 10 à 320 NM. Page tourelle : zoom | Revenir à 160 NM. Page tourelle : suivre la piste ou lâcher | Liste des pistes |
| **MENU** | Choisir une action | Faire l'action | Actions |
| **COM** | Choisir une radio | Émettre sur cette radio | Radios et volumes |

## La caméra (page OPTRONIQUE)
Ces touches marchent assis à un poste, page OPTRONIQUE ouverte. Sur les autres pages, elles reprennent leur rôle habituel.

| Action | Touche |
|---|---|
| Tourner la caméra (garder appuyé : elle accélère en douceur) | Z / Q / S / D ou flèches |
| Réglage fin | Maj gauche + Z / Q / S / D |
| Zoom continu avant / arrière (garder appuyé ; il s'arrête où tu lâches) | E / A |
| Changer de voie : couleurs (DAY TV), infrarouge chaud en blanc (IR WHITE HOT), chaud en noir (IR BLACK HOT) | R |
| Petite image de l'autre infrarouge : montrer / cacher | C |
| Passer de chaud en blanc à chaud en noir, et retour | V |
| Piste suivante | T |
| Suivre la piste choisie avec T, verrouiller ce qui est sous la croix, ou lâcher | F |
| Contraste + / − | Alt droite + C / X |
| Luminosité + / − | Alt droite + V / K |

- **Suivre une piste** : T pour la choisir, F pour y aller. Quatre coins verts entourent la croix pendant le suivi (TRACKING).
- **Verrouiller à la volée** : amener la croix sur la cible, F. La plus proche de la croix est prise, même si le radar ne l'avait pas trouvée.
- **Fixer le sol** : lâcher les touches suffit, la caméra garde le point visé (GROUND POINT, losange vert). F avec rien sous la croix le confirme. Z, Q, S ou D reprend la main.
- **Zoom** : de 60 à 0,8 degré. Au plus fort, un gros avion remplit la moitié de l'image à 4 NM. Les boutons ZOOM - et ZOOM + de l'écran sautent d'un champ à l'autre : 60, 20, 6, 1,8 et 0,8 degrés. *À vérifier en jeu.*
- **La nuit** : infrarouge. Si la mission commence entre 21 h et 5 h, l'image s'ouvre d'office en IR WHITE HOT. En DAY TV, l'image est presque noire ; la luminosité à +3 l'éclaircit. *À vérifier en jeu.*
- **À droite de l'image** : champ (FOV), distance (NM) et position du point visé, direction (AZ, EL).
- La caméra est commune aux cinq postes, réglages compris : un seul poste la commande à la fois (voir juste dessous).
- En virage, l'horizon reste droit.

### Les voies de l'image
Une seule caméra : celle du jeu, comme une nacelle Litening. La touche R fait défiler ses voies ; il faut tenir la caméra (H).

| Voie | Ce qu'on voit |
|---|---|
| DAY TV | Couleurs |
| IR WHITE HOT | Infrarouge du jeu : le chaud est blanc |
| IR BLACK HOT | La même image infrarouge, inversée : le chaud est noir |

- **Lumière et contraste** : molettes CAM BRT et CAM CONT du pupitre. Chaque voie garde son réglage. Luminosité à 0 = AUTO : elle s'adapte seule au jour et à la nuit, la molette s'ajoute. Monter le contraste pour chercher un véhicule, le baisser pour lire le terrain.
- **Pas d'image** : `NO VIDEO` et la raison sont écrits au milieu. `CAMERA STARTING` (elle démarre, une seconde), `CAMERA NOT INSTALLED` (fichier absent), `CAMERA OFF` ou `CAMERA UNAVAILABLE` (elle ne marche pas ici). Pour la réessayer : éteindre puis rallumer la tourelle (EO TURRET) au poste de pilotage.
- **Petite image** (C) : l'autre infrarouge. Rien à côté des couleurs : il n'y a qu'une caméra par poste.
- **À plusieurs** : chaque PC dessine sa propre image à partir de la même visée.
- Le menu MENU (NEXT SENSOR) ne propose l'infrarouge qu'au joueur qui héberge l'avion ; au clavier, R marche pour tous.

**Qui tient la caméra ? Bouton CAM du pupitre, ou touche H**

| Situation | Geste | Voyant du bouton |
|---|---|---|
| Personne ne l'utilise | Un appui : elle est à toi | Vert |
| Un autre poste la tient | Un appui : tu la demandes, il est prévenu sur son écran | Orange chez toi |
| Tu la tiens et tu as fini | Un appui : tu la rends, le poste en attente la reçoit | Éteint |
| Tu attends et c'est urgent | Deux appuis de plus, à moins de 3 secondes : tu la prends de force | Vert |

Changer de place rend la caméra. Les autres postes continuent de voir l'image, sans pouvoir la bouger.

**Pointer la caméra sans la tourner à la main**

| Où | Geste |
|---|---|
| Points de la route de l'avion, l'un après l'autre | Alt droite + W |
| Marques posées sur le radar (touche B), l'une après l'autre | Alt droite + H |
| Des coordonnées | Maj droite + 13 chiffres, puis Maj droite + Entrée |

Les coordonnées se tapent sans espace, en degrés, minutes et centièmes de minute : latitude (6 chiffres) puis longitude (7 chiffres). N 42°10.50 E 042°28.90 se tape `4210500422890`. La faute de frappe s'efface avec Maj droite + Retour arrière. Nord ou sud, est ou ouest : l'avion prend le plus proche de lui.

**Éclairer une cible au laser**

1. Tenir la caméra (H) et mettre la croix sur la cible ; F pour verrouiller.
2. Armer : bouton LASER du pupitre, ou Alt droite + L. Voyant orange, `LASER ARMED - CODE 1688`.
3. Tirer : L. Voyant vert, `LASER ON`. L encore pour arrêter.
4. Remettre en sécurité : bouton LASER.

- **Changer le code** : Maj droite + 4 chiffres, puis Maj droite + Entrée. De 1111 à 1788, sans 0 ni 9, le même que celui de la bombe ou du chasseur ami.
- C'est la vraie tache laser de DCS : une bombe ou un missile ami réglé sur ce code la suit.
- Elle ne marche que si le GlobalEye est en solo ou chez l'hôte de la partie, avec la passerelle installée. Portée : 20 NM (estimation).
- Rendre la caméra, éteindre le poste ou se poser coupe le laser.

**Allumer un poste** : son interrupteur ALIM lance une mire de couleurs puis un autotest ligne par ligne, une dizaine de secondes. Les lignes reliées à un vrai état (courant, refroidissement…) le suivent ; les autres sont décoratives.

Page écoute radar : la molette choisit un émetteur, l'appui choisit la piste placée dans sa direction.

**Exemple** : touche DATA, tourner jusqu'à la piste jaune voulue (cadre blanc), appuyer pour l'IFF. Elle devient bleue ? C'est un ami. Elle reste jaune ? Elle n'a pas répondu, ce n'est pas forcément un ennemi : regarde son type, sa vitesse et sa route, puis touche MENU, SET HOSTILE ou SET NEUTRAL, appuyer.

Dans la fiche de la piste, la ligne IFF donne les codes répondus (1, 2, 3, C) puis le mode 4 : VALID (ami), NO REPLY (pas de réponse), BAD REPLY (mauvaise clé), NO KEY (c'est notre clé qui manque). À droite, d'où vient la réponse ; « BY GAME: SIDE ONLY » : le jeu ne connaît que le camp, pas les codes. MENU, IFF SECTOR : interroger tout un côté. MENU, IFF AUTO ON / OFF : garder ou couper l'interrogation automatique.

« NOTHING RECEIVED » : aucune piste sur cette page. « NOT DRAWN » : trop de pistes d'une même couleur, seules les plus proches sont dessinées ; la liste les garde toutes.

## À la souris, dans l'écran et sur le clavier
*Contrôlé hors du jeu, à confirmer en jeu.*

Tout ce qui est dans un cadre se clique ; un bouton allumé montre l'état du moment. Plus besoin de chercher ton poste sur les panneaux.

- **En haut** : `SURV`, `SURFACE`, `ESM`, `CAMERA`, `LINK 16` changent de page ; `-` et `+` autour de `BRT` règlent la luminosité.
- **Une seule carte de base** : les pages changent ce qu'elle montre. En bas, `ESM` y pose l'écoute (directions, ellipses, cercles de tir), `CAMERA` ouvre la caméra en fenêtre (`BY HAND`, `WIDTH`, `FULL SIZE`, `CLOSE`), `GND RDR` met le radar du sol à la place du fond. Toucher un émetteur ouvre son panneau à droite.
- **Autour de la carte** : à gauche, portée (`RNG`), centrage (`CTR`), mesure entre deux pistes (`MEAS BRAA`), couches de la carte, mode du radar (`RADAR`), panneau de droite (`PANEL`). En bas, `AUDIO` ouvre le casque et l'interphone, `NEXT HOSTILE` passe à l'hostile suivant, `IFF ALL` interroge tout autour.
- **Une piste**, sur la carte ou dans la liste : un clic la choisit. Dessous : `IFF`, `FRIEND`, `HOSTILE`, `NEUT`, `UNK` la classent, `CAM` y envoie la caméra, `NAME` la nomme.
- **Page ESM** : `RELEASE`, `FLARE`, `CHAFF`, `MODE`, `PROG`, `JAM` ; `PREV`, `NEXT` et `ITS TRACK` pour l'émetteur choisi.
- **`ACTIONS`, `RADIO`, `STATION`**, en bas : un menu s'ouvre sur la carte, avec quatre onglets. `LIST` : pistes. `ACTIONS` : toutes les actions, rangées par famille. `RADIO` : écouter (`LISTEN`) et parler (`TALK`) sur chaque poste, volume, squelch. `STATION` : tout ton poste, casque, lumières et sons compris.
- **`AUDIO`, en bas à gauche** : ouvre ton casque. Première ligne : ce que tu écoutes. Deuxième ligne : veille, écoute ou émission, interphone (arrière, poste de pilotage, tous, coupé), appel, prise de la caméra, oxygène.
- **D'un avion à l'autre** : cliquer le premier, puis le second. Le cadre `BRAA` donne direction et distance, la place par rapport au bullseye, et `INTERCEPT` le cap et le temps pour rejoindre. Clic droit : la piste reste la référence. Un clic sur le cadre efface.
- **`ZONES`** : cache ou montre le bullseye et les zones dessinées dans l'éditeur de mission.
- **Clavier** : taper un nom pour la piste choisie, un code, ou une fréquence comme `251.000`, puis ENTER.

## Au clavier (agit sur le poste où tu es assis)
| Action | Touche |
|---|---|
| Piste suivante / précédente | T / Maj gauche + T |
| IFF | I |
| Classer amie / hostile / neutre / inconnue | Alt droite + 1 / 2 / 3 / 4 |
| Portée plus petite / plus grande, ou zoom de la caméra | E / A |
| Suivre la piste / lâcher | F |
| Curseur de la carte, ou caméra sur sa page (garder appuyé) | Z / Q / S / D ou flèches |
| Radar : air / surface / mixte | Alt droite + R |
| Page SURF : tout (MIX), navires (SEA), véhicules (GROUND) | J |
| Poste 3 : larguer le programme / confirmer | Maj droite + Espace |
| Poste 3 : un leurre / une paillette | Suppr / Inser |
| Poste 3 : mode / programme / brouilleur | Alt droite + , / P / J |

Toutes s'assignent aussi à une manette (réglages DCS, avion « SAAB GlobalEye : postes arrière »). La caméra a en plus trois axes : azimut, site et zoom.

## Parler et écouter
Le bas de l'écran montre les radios écoutées (en vert), le mode (STANDBY, LISTEN, TRANSMIT), l'interphone et l'oxygène.

**Interphone** : quatre touches sous le petit écran INTERCOM. **AFT** : la cabine arrière seule. **CKPT** : les pilotes ; tu leur parles et tu les entends. **ALL** : tout l'avion (au départ). **OFF** : coupé. Tu entends toujours ce qui est dit à ta cabine ou à tout l'avion. « HEARD BY P 2 4 » : le pilote et les postes 2 et 4 t'entendent, casque sur la tête. Parler : Ctrl droite + Maj droite + * , ou la touche Intercom de SRS. La voix passe par SRS (2.5 au moins). Casque posé : tu n'entends rien et tu ne peux pas parler.

**Radio** : MONITOR pour entendre, XMIT pour émettre, sur VHF 1 (COM 1 des pilotes) ou UHF 1 (COM 2). Parler : Ctrl droite + * . Les autres radios sont affichées seulement.

**Éclat des écrans** : chaque poste a trois molettes, une pour le grand écran, une pour le boîtier radio, une pour le boîtier interphone.

**ALERTE GÉNÉRALE** : bandeau rouge sur les cinq postes, message, carillon, et voyant d'appel chez les pilotes. Rappuyer pour l'arrêter.
