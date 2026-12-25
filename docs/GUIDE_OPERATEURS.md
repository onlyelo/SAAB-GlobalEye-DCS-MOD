# Guide des opérateurs du GlobalEye

Le GlobalEye est un avion de guet : son radar voit très loin, et cinq opérateurs assis à l'arrière surveillent le ciel et la mer. Chaque objet détecté s'appelle une **piste** ; elle a un numéro (101, 102…).

**S'asseoir à un poste** : touches 3 à 7 (opérateurs 1 à 5). Radar, écoute, tourelle et Liaison 16 doivent être en marche au poste de pilotage (le démarrage automatique le fait).

## Les cinq pages
Les cinq postes sont identiques : chacun peut ouvrir n'importe quelle page. Au départ, chaque poste montre la sienne.

| Poste | Touche | Page | À quoi elle sert |
|---|---|---|---|
| 1 | SITUATION AÉRIENNE | AIR PICTURE | Les avions autour de nous |
| 2 | SITUATION MARITIME | SURFACE PICTURE | Les navires et les radars au sol. Ils sont situés à l'écoute : il faut qu'ils émettent, et environ une minute de vol |
| 3 | ÉCOUTE RADAR | ELECTRONIC SUPPORT | Les radars qui nous éclairent : on sait d'où ils viennent, pas à quelle distance. Près du centre = signal fort |
| 4 | OPTRONIQUE | ELECTRO OPTICAL TURRET | La vraie image de la caméra sous l'avion : elle tourne partout, zoome et suit une piste |
| 5 | LIAISONS | LINK 16 | Ce que les avions et navires amis nous envoient par radio |

## Lire la carte
L'avion est au centre, l'avant est en haut. Le grand cercle est la portée choisie, le petit la moitié. Le radar ne voit rien juste devant ni juste derrière (traits sombres).
- **Forme** : triangle = avion, bateau = navire, carré = sol. Le trait montre où l'objet sera dans deux minutes.
- **Couleur** : bleu = ami, rouge = hostile, vert = neutre, jaune = inconnu.
- **Écoute radar** : vert = il cherche, ambre = il nous suit, rouge = il tire.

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
| Suivre la piste / lâcher | F |
| Contraste + / − | Alt droite + C / X |
| Luminosité + / − | Alt droite + V / K |

- **Suivre** : F suit la piste choisie, ou la plus proche de la croix si aucune n'est choisie. Peu importe qui l'a trouvée : radar, écoute ou Liaison 16. Q, S, D ou Z reprend la main.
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
| Tourelle : bouger (garder appuyé) | Maj droite + flèches |
| Radar : air / mer / mixte | Alt droite + R |

Toutes s'assignent aussi à une manette (réglages DCS, catégorie « Opérateurs »).

## Parler et écouter
Le bas de l'écran montre les radios écoutées (en vert), le mode (STANDBY, LISTEN, TRANSMIT), la ligne d'interphone et l'oxygène. Deux postes sur la même ligne (L1 à L4) sont ensemble. Ces réglages sont affichés, ils ne changent pas le son de DCS.

**ALERTE GÉNÉRALE** : bandeau rouge sur les cinq postes, message, carillon, et voyant d'appel chez les pilotes. Rappuyer pour l'arrêter.
