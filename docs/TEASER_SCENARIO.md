# Teaser GlobalEye : scénario (1 minute)

Version 3, 28/12/2026. Tout se fait dans Blender, rendu final en 4K, 24 images par seconde. Les plans 2 à 10 sont ceux de Luke, dans son ordre, durées ajustées à la musique.

**L'idée.** Le titre pose la règle : *voir avant d'être vu*. L'avion s'éveille au crépuscule, décolle, voit tout. Puis quelqu'un le voit, lui. Il s'en sort, et revient avec le jour.

**La lumière raconte l'heure.** Crépuscule au sol, soleil rasant en altitude, nuit bleue pour le combat (les leurres éclairent l'avion), lever de soleil pour le retour.

**Les textes.** `VOIR AVANT D'ÊTRE VU.` · `IL VOIT LOIN.` · `ON L'A VU.` · le titre `GLOBALEYE`.

## La musique commande les coupes

« Faint », de Linkin Park. Le fichier de Luke est branché : `export/teaser/musique/faint.mp3`.

- **Mesuré sur le fichier** : 135,02 battements par minute, kick à 16,425 s, refrain à 51,975 s, soit 80 temps plus tard.
- **Calage** : le fichier démarre à 1,425 s, donc le kick tombe à 15,0 s. Quatre mesures de couplet (temps 48 à 64) sont retirées, sur deux respirations de la voix : le refrain et les leurres tombent à 43,4 s.
- Un temps = 0,444 s, une mesure = 1,778 s. Il y a **8 mesures** entre 0,78 s et le kick : la montée tombe juste.
- Chaque coupe tombe sur un temps. Deux noirs d'un temps : juste avant le kick et juste avant le refrain.
- Tout suit les réglages en haut de `export/teaser/montage.py` : `KICK`, `BPM`, `MUSIQUE_DEBUT`, `MUSIQUE_COUPE`, `REFRAIN`.
- Dès que `export/teaser/plans/planNN.mp4` existe, il remplace l'image provisoire du plan.

## Acte 1 : la montée (0 à 15 s), calme et tendu

| N° | Temps | Image | Caméra | Lumière | Ce qui bouge | Objets |
|---|---|---|---|---|---|---|
| 1 | 0,0 – 2,6 | Noir. **VOIR AVANT D'ÊTRE VU.** | Fixe | Un trait de lumière balaie les lettres, comme un radar | Le trait | Prêt |
| 2 | 2,6 – 4,3 | Un tracteur et ses chariots passent devant le GlobalEye éteint, équipe autour | 75 mm, travelling latéral lent, à 1,2 m du sol | Crépuscule, soleil juste couché, lampadaires au loin | Chariots flous au premier plan, équipe qui travaille | Avion et équipe prêts. Tracteur et chariot reçus. **Manque : bâtiments** |
| 3 | 4,3 – 6,1 | Du train avant, la caméra monte et découvre le cockpit, puis l'arrière à travers les vitres | 35 mm, grue en quart de cercle vers le côté droit | Crépuscule, lueur faible dans la cabine | La caméra, un équipier dans l'escalier | Avion prêt. Même décor que le plan 2 |
| 4 | 6,1 – 7,9 | On entre dans le poste. Les deux pilotes tournent la tête, l'un après l'autre | 32 mm, travelling avant entre les sièges | Bleu du dehors, plafonnier faible | Les deux têtes, une main | Prêt |
| 5 | 7,9 – 9,7 | Panneau électrique : FWD BATT, puis AFT BATT, sur le même plan | 120 mm, très serré, glissement de 3 cm | Noir. Chaque bouton s'allume en vert et éclaire le panneau | Deux boutons enfoncés, sur les temps 2 et 4 | Prêt, sans doigt à l'image (voir plus bas) |
| 6 | 9,7 – 11,4 | Les écrans s'éveillent : mire, puis autotest | 80 mm, travelling latéral, point sur les écrans | Les écrans éclairent seuls le poste | La vraie mise en route du jeu, décalée d'un écran à l'autre | Prêt |
| 7 | 11,4 – 12,8 | Écran moteurs : N2 monte, puis N1 | 80 mm, avance lente | Lueur de l'écran | Aiguilles et chiffres | Prêt |
| 8 | 12,8 – 14,6 | Le moteur démarre | 100 mm, travelling latéral verrouillé sur la soufflante | Dernière lueur orange dans l'entrée d'air | La soufflante accélère, air chaud derrière | Prêt |
| - | 14,6 – 15,0 | Noir, un temps | | | | |

## Acte 2 : il voit (15 à 30 s), le kick

| N° | Temps | Image | Caméra | Lumière | Ce qui bouge | Objets |
|---|---|---|---|---|---|---|
| 9 | **15,0** – 16,8 | **Le kick.** Bout de piste dans le pare-brise, la main pousse les manettes | 35 mm au ras du pupitre, avance sèche, tremblement | Feux de piste en ligne, poste sombre | Manettes, main, piste qui défile | Prêt. La main est à animer |
| 10 | 16,8 – 19,0 | Du bout d'aile vers le cockpit, pendant la rotation, à la « Top Gun Maverick » | 18 mm, fixée à l'aile | Soleil rasant, long reflet sur le fuselage | L'aile fléchit, le nez se lève, le sol s'enfuit | Avion prêt. Reçu, à préparer : relief |
| 11 | 19,0 – 20,3 | Détail : le train rentre, les trappes se ferment | 50 mm, sous l'avion | Contre-jour doré | Jambes, roues qui tournent encore, trappes | Prêt |
| 12 | 20,3 – 22,1 | Il passe au ras des crêtes et avale la caméra | 28 mm, posée sur une crête, panoramique très rapide | Soleil rasant, ombre qui court au sol | Avion, poussière | Reçu, à préparer : relief, sol, rochers |
| 13 | 22,1 – 23,0 | Détail : le nez et les sondes | 100 mm, collée à l'avion | Soleil de côté | Filets de brume, léger tremblement | Prêt |
| 14 | 23,0 – 23,9 | Détail : l'antenne, un reflet la parcourt | 85 mm, glisse le long de l'antenne | Soleil rasant | Le reflet | Prêt |
| 15 | 23,9 – 25,7 | Une onde part de l'antenne et file jusqu'à l'horizon. **IL VOIT LOIN.** | 24 mm, recul rapide en hauteur | Dernier soleil sur la côte syrienne | L'onde, un anneau par temps | Avion et onde prêts. Reçu, à préparer : relief de la côte |
| 16 | 25,7 – 27,4 | Les cinq opérateurs, les pistes apparaissent sur les écrans | 24 mm, travelling latéral dans l'allée | Cabine sombre, écrans verts et bleus | Mains, têtes, balayage radar | Prêt |
| 17 | 27,4 – 28,3 | Détail : la boule optronique se tourne vers nous | 85 mm, avance vers l'objectif | Reflet du ciel dans les verres | La boule | Prêt |
| 18 | 28,3 – 30,1 | Ce qu'elle voit : un convoi en infrarouge. `UNK`, `IDENTIFYING`, `SA-11` | Image de la boule, zoom en trois crans | Infrarouge, chaud en blanc | Convoi, poussière, cadre de poursuite | Habillage prêt. Reçu, à préparer : véhicules, relief |

## Acte 3 : on le voit (30 à 43,4 s), la nuit tombe

| N° | Temps | Image | Caméra | Lumière | Ce qui bouge | Objets |
|---|---|---|---|---|---|---|
| 19 | 30,1 – 31,4 | L'opératrice se fige, un point rouge dans les yeux | 85 mm, avance très lente | Écran sur le visage | Les yeux, le reflet | Prêt |
| 20 | 31,4 – 32,8 | Le chasseur bascule vers nous, à contre-jour | 200 mm, à l'épaule | Bande orange à l'horizon, avion en silhouette | Chasseur, traînées de condensation | Reçu, à préparer : chasseur |
| 21 | 32,8 – 34,1 | Flèche ambre, `LOCKED`. **ON L'A VU.** | 80 mm, avance sèche | Écran seul | La flèche clignote | Prêt |
| 22 | 34,1 – 35,0 | Le poste passe au rouge, les deux pilotes tournent la tête ensemble | 50 mm, de face | Rouge pulsé, un éclat par temps | Têtes, lumière | Prêt |
| 23 | 35,0 – 36,3 | Virage serré | 35 mm, caméra d'accompagnement | Nuit bleue, lune, feux de l'avion | Avion, vapeur sur l'aile | Avion prêt. Reçu, à préparer : relief |
| 24 | 36,3 – 37,2 | Détail : le lance-leurres | 100 mm, collée au fuselage | Lune, feu rouge qui tourne | Tremblement, un clapet | Prêt |
| 25 | 37,2 – 39,0 | Le chasseur tire | 24 mm, fixée sous son aile | La flamme éclaire tout | Missile, flamme, fumée | Reçu, à préparer : chasseur, missile |
| 26 | 39,0 – 39,9 | `MISSILE`, `USE FLARES` | 80 mm, tremblement | Écran rouge | L'écran bascule | Prêt |
| 27 | 39,9 – 41,7 | Derrière le missile, le GlobalEye grossit | 35 mm, collée au missile | Flamme blanche, nuit bleue | Missile, traînée, avion | Reçu, à préparer : missile, relief |
| 28 | 41,7 – 43,0 | Le regard du pilote | 100 mm, avance lente | Le rouge s'éteint | Les yeux, le souffle | Prêt |
| - | 43,0 – 43,4 | Noir, un temps | | | | |

## Acte 4 : le refrain et le nom (43,4 à 60 s)

| N° | Temps | Image | Caméra | Lumière | Ce qui bouge | Objets |
|---|---|---|---|---|---|---|
| 29 | **43,4** – 45,7 | **Le refrain.** Les leurres partent en gerbe des deux flancs, au ralenti | 50 mm, trois quarts arrière | Les leurres éclairent le ventre et la fumée | 40 leurres, fumée | Prêt, fumée à refaire. Relief souhaité |
| 30 | 45,7 – 47,0 | Le missile suit un leurre et explose derrière | 85 mm, panoramique rapide | Éclair orange | Missile, boule de feu | Reçu, à préparer : missile |
| 31 | 47,0 – 48,8 | L'avion sort de la fumée, droit sur nous | 135 mm, de face | Rayons de lumière à travers la fumée | Fumée aspirée par les ailes | Avion prêt, fumée à faire |
| 32 à 35 | 48,8 – 50,6 | Quatre éclairs d'un temps : sonde, soufflante, optronique, casque | 100 mm | Une couleur par image | Un seul geste par image | Prêt |
| 36 | 50,6 – 52,3 | Lever de soleil : l'avion passe devant le disque | 300 mm, fixe | Contre-jour, air chaud | Avion | Prêt |
| 37 | 52,3 – 53,7 | Les roues touchent | 50 mm au ras de la piste | Soleil levant | Roues, fumée des pneus, amortisseurs | Prêt, fumée à faire |
| 38 | 53,7 – 55,4 | Nuit suivante. De face, les phares s'allument et éblouissent | 90 mm, fixe, sol mouillé | Noir, puis blanc | Les phares | Prêt |
| 39 | 55,4 – 60,0 | **GLOBALEYE**, *mod français pour DCS World*, *bientôt* | Fixe | Blanc qui tombe au noir | Rien | Prêt |

En petit sous le titre : *projet de fans, sans lien avec le constructeur*.

## Les effets demandés

| Effet | Comment |
|---|---|
| Occlusion ambiante, ombres douces | Naturelles avec Cycles : la lumière est calculée, rien à truquer |
| Ciel HDRI | Trois ciels HDRI 8K reçus ; ciel physique de Blender pour les autres lumières |
| Reflets au sol | Naturels avec Cycles : sol humide des plans 2 et 38 |
| Peau translucide | Sur les visages en haute définition : plans 4, 19, 22, 28 |
| Particules | Leurres, poussière, fumée des pneus, vapeur d'aile |
| Lumière volumétrique | Brume du plan 2, fumée des plans 29 à 31 |
| Flou de mouvement | Tous les plans, obturateur à 180° |
| Étalonnage | Bleu et orange au crépuscule, bleu et rouge au combat, or au retour |

## Ce qui reste difficile

- **Un doigt qui presse les batteries** (plan 5) : à 120 mm, une main moyenne casse tout. Je propose le bouton seul, qui s'enfonce avec un déclic.
- **La main sur les manettes** (plan 9) : faisable, la main existe avec ses doigts. C'est l'animation la plus délicate du film.
- **L'équipe au sol** : elle marche, parle, désigne, s'agenouille, avec des animations Mixamo déjà sur le disque. En combinaison de vol, tant que Luke n'a pas trouvé de tenue de piste.
- **Le ras du relief** (plan 12) : une image satellite à 10 m par point est floue de près. Les sols et les rochers scannés reçus serviront au premier plan.

## Avant de le rendre public

- **Musique** : « Faint » est protégée. Même sans publicité, YouTube peut bloquer la vidéo, la rendre muette ou verser les revenus à l'éditeur. À tester en vidéo non répertoriée avant la sortie.
- Visages de l'équipage : licence MetaHuman à vérifier.
- Voix d'alarme : ce sont des voix Windows, à vérifier ou à remplacer.
- Nom « SAAB » : absent du titre.
- À ne pas montrer : les affiches derrière les pilotes et l'image de Noël.

## Ordre de travail

1. Objets et musique reçus de Luke : fait. Le reste de la liste est dans `export/teaser/LISTE_OBJETS.md`.
2. Mesure du kick et du tempo : fait.
3. Chaque plan en petit format animé, validé par Luke avant le calcul en 4K.
4. Calcul en 4K, plan par plan, la nuit.

## Temps de calcul mesuré

Plan 2 en 3840 x 2160, avec cinq personnages, sur la RTX 4070 :

| Réglage | Une image | Images suivantes | Mémoire graphique |
|---|---|---|---|
| Cycles, 128 échantillons, débruité, textures 2K | 41 s | **32 s** | 9,4 à 10,9 Go |
| Cycles, 192 échantillons, textures 4K | 68 s | non mesuré | 11,7 Go, carte pleine |
| EEVEE, 64 échantillons | 190 s | non mesuré | 11,5 Go, carte pleine |
| EEVEE, 32 échantillons | 110 s | 98 puis 68 s | 11,5 Go, carte pleine |

Cycles est à la fois plus rapide et plus beau ici : EEVEE déborde de la carte et laisse des points noirs dans le ciel. Il reste environ 1 250 images à calculer, sans les titres ni les noirs : **11 à 14 heures** au rythme du plan 2. Le relief, la fumée et la cabine seront plus lourds ; prévoir **deux à trois nuits**.
5. Montage, bruitages, étalonnage, titre.
