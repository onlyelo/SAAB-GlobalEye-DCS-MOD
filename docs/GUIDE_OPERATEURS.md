# Guide des opérateurs du GlobalEye

Le GlobalEye est un avion de guet : son radar voit très loin, et cinq opérateurs assis à l'arrière surveillent le ciel et la mer. Chaque objet détecté s'appelle une **piste** ; elle a un numéro (101, 102…).

**S'asseoir à un poste** : touches 3 à 7 (opérateurs 1 à 5). Radar, écoute, tourelle et Liaison 16 doivent être en marche au poste de pilotage (le démarrage automatique le fait).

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
L'avion est au centre, l'avant est en haut. Le grand cercle est la portée choisie, le petit la moitié. Le radar ne voit rien juste devant ni juste derrière (traits sombres).
- **Forme** : triangle = avion, bateau = navire, carré = sol. Le trait montre où l'objet sera dans deux minutes.
- **Couleur** : bleu = ami, rouge = hostile, vert = neutre, jaune = inconnu.
- **Écoute radar** : vert = il cherche, ambre = il nous suit, rouge = il tire.

## Le curseur des cartes (pages AIR, SURFACE et LINK 16)
| Action | Touche |
|---|---|
| Déplacer le curseur | Z / Q / S / D |
| Choisir un contact | poser le curseur dessus, ou T pour le suivant |
| Envoyer la caméra sur ce contact, ou sur ce point du sol s'il n'y a rien dessous | F |
| Portée plus petite / plus grande | E / A |

Le relèvement et la distance du curseur s'affichent en haut à droite (CUR). Il disparaît après 20 secondes.

## Ce que voit le radar
- **Plus la cible est grosse, plus on la voit loin** : gros porteur au-delà de 480 km, chasseur vers 300 à 400, avion furtif à moins de 100. Navire jusqu'à l'horizon. Véhicule arrêté à 120 km, en mouvement à 300, un peu plus en groupe.
- **On peut perdre une piste** : relief, horizon, zones aveugles devant et derrière, cible trop loin, ou avion bas qui vole de flanc (son écho se noie dans celui du sol). Elle continue alors sur sa lancée, son âge (AGE) monte, puis elle s'efface après 40 secondes, 2 minutes pour un navire ou un véhicule.

## L'image radar du sol (page SURFACE)
Une photo du terrain prise au radar, de jour comme de nuit. Elle se dessine ligne par ligne, du bas vers le haut, en 5 à 12 secondes.

| Action | Touche |
|---|---|
| Prendre l'image autour du curseur, ou de la piste choisie | R |
| Revenir à la carte | R |
| Zone plus petite / plus grande (de 1,25 à 40 NM de côté) | E / A |
| Envoyer la caméra sur le curseur | Z / Q / S / D puis F |

**Où regarde le radar ?**
- **Sur la carte, avant l'image** : un cadre rose montre la zone que R va prendre, reliée à l'avion par un trait. En haut à droite : sa taille (MAP 10.0 NM) et le côté regardé depuis le nez (LEFT 071 = 71° à gauche). Cadre **ambre** = image impossible, avec la raison : BLIND ZONE (droit devant ou derrière), TOO FAR, TOO CLOSE, SEA RADAR OFF.
- **Cadre bleu** : la zone de la dernière image prise.
- **Sur l'image** : en bas à droite, un petit plan avec l'avion au centre (son avant en haut), la zone et les angles morts, puis le relèvement (BRG), la distance (NM) et le côté. Il suit l'avion en direct.
- **Petit avion vert au bord de l'image** : de quel côté nous sommes, et dans quel sens nous volons.

- **Clair** : pentes tournées vers nous, bâtiments, véhicules et navires (points brillants).
- **Noir** : eau, rivières, pistes d'aéroport, et ombre derrière le relief : là, le radar ne voit rien.
- Le bas de l'image est le côté le plus proche de nous. La flèche N montre le nord.
- Les routes et les forêts n'apparaissent pas.
- Refus possibles : **TOO CLOSE TO TRACK LINE** (zone droit devant ou derrière), **AREA TOO FAR** (plus de 80 NM), **AREA TOO CLOSE** (trop près sous l'avion), **SEA RADAR OFF** (radar coupé ou en mode air).
- L'image est une photo : elle ne bouge plus une fois prise. Change de taille (E ou A) pour la refaire au même endroit.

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
| Tourner la caméra (garder appuyé) | Z / Q / S / D |
| Zoom avant / arrière | E / A |
| Changer de voie : couleurs (DAY TV) ou vert (LOW LIGHT) | R |
| Petite image de l'autre voie : montrer / cacher | C |
| Échanger la grande et la petite image | V |
| Piste suivante | T |
| Suivre la piste choisie avec T, verrouiller ce qui est sous la croix, ou lâcher | F |
| Contraste + / − | Alt droite + C / X |
| Luminosité + / − | Alt droite + V / K |

- **Suivre une piste** : T pour la choisir, F pour y aller. Quatre coins verts entourent la croix pendant le suivi (TRACKING).
- **Verrouiller à la volée** : amener la croix sur la cible, F. La plus proche de la croix est prise, même si le radar ne l'avait pas trouvée.
- **Fixer le sol** : lâcher les touches suffit, la caméra garde le point visé (GROUND POINT, losange vert). F avec rien sous la croix le confirme. Z, Q, S ou D reprend la main.
- **Zoom** : de 60 à 0,8 degré. Au plus fort, un gros avion remplit la moitié de l'image à 4 NM.
- **La nuit** : voie LOW LIGHT avec luminosité +3, la lumière est amplifiée 60 fois. C'est réglé d'office si la mission commence entre 21 h et 5 h. De jour, garder la luminosité à 0, sinon l'image devient blanche.
- **À droite de l'image** : champ (FOV), distance (NM) et position du point visé, direction (AZ, EL).
- La caméra est commune aux cinq postes, réglages compris : si deux opérateurs la bougent, le dernier l'emporte.
- En virage, l'horizon penche quand on regarde vers l'avant ou l'arrière, comme l'avion. De côté, il reste droit.
- Pas d'infrarouge : DCS ne donne pas la chaleur des objets aux mods.

Page écoute radar : la molette choisit un émetteur, l'appui choisit la piste placée dans sa direction.

**Exemple** : touche DATA, tourner jusqu'à la piste jaune voulue (cadre blanc), appuyer pour l'IFF. Elle devient bleue ? C'est un ami. Elle reste jaune ? Elle n'a pas répondu : regarde son type, sa vitesse et sa route, puis touche MENU, SET HOSTILE ou SET NEUTRAL, appuyer.

« NOTHING RECEIVED » : aucune piste sur cette page. « NOT DRAWN » : trop de pistes d'une même couleur, seules les plus proches sont dessinées ; la liste les garde toutes.

## Au clavier (agit sur le poste où tu es assis)
| Action | Touche |
|---|---|
| Piste suivante / précédente | Alt droite + N / B |
| IFF | Alt droite + I |
| Classer amie / hostile / neutre / inconnue | Alt droite + 1 / 2 / 3 / 4 |
| Portée + / − | Alt droite + flèche haut / bas |
| Tourelle : suivre la piste / lâcher | Alt droite + T |
| Tourelle : zoom avant / arrière | Alt droite + flèche droite / gauche |
| Curseur de la carte, ou caméra sur sa page (garder appuyé) | Maj droite + flèches |
| Radar : air / mer / mixte | Alt droite + R |

Toutes s'assignent aussi à une manette (réglages DCS, catégorie « Opérateurs »).

## Parler et écouter
Le bas de l'écran montre les radios écoutées (en vert), le mode (STANDBY, LISTEN, TRANSMIT), la ligne d'interphone et l'oxygène. Deux postes sur la même ligne (L1 à L4) sont ensemble. Ces réglages sont affichés, ils ne changent pas le son de DCS.

**ALERTE GÉNÉRALE** : bandeau rouge sur les cinq postes, message, carillon, et voyant d'appel chez les pilotes. Rappuyer pour l'arrêter.
