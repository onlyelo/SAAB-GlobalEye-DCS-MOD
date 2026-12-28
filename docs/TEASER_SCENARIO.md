# Teaser GlobalEye : scénario

> **Version 6, 1 min 52, 28/12/2026.** Même ordre et mêmes temps que la version 5, avec une couche d'effets au montage. Tous les plans et leurs temps sont ci-dessous. Les repères image par image des agents sont à la fin de `export/teaser/CONSIGNES_AGENTS.md`.

Tout se fait dans Blender, rendu final en 4K, 24 images par seconde. Les plans 2 à 10 sont ceux de Luke, dans son ordre. Deux secondes par plan est un repère, pas une règle : le train et la poursuite à la caméra durent plus longtemps.

**L'idée.** Le titre pose la règle : *voir avant d'être vu*. L'avion s'éveille au crépuscule, décolle, voit tout. Puis quelqu'un le voit, lui. Il s'en sort, et revient avec le jour.

**La lumière raconte l'heure.** Crépuscule au sol, soleil rasant en altitude, nuit bleue pour le combat (les leurres éclairent l'avion), lever de soleil pour le retour.

**Les textes.** `VOIR AVANT D'ÊTRE VU.` · `IL VOIT LOIN.` · `ON L'A VU.` · le titre `GLOBALEYE`.

## La musique commande les coupes

« Faint », de Linkin Park. Le fichier de Luke est branché : `export/teaser/musique/faint.mp3`.

- **Mesuré sur le fichier** : 135,02 battements par minute, kick à 16,425 s, refrain à 51,975 s, soit 80 temps plus tard.
- **Calage** : le fichier démarre à 1,425 s, donc le kick tombe à 15,0 s. Le morceau n'est pas coupé.
- **Les deux refrains** durent 36 temps chacun, presque identiques. Le premier arrive à 50,55 s (le clic sur le point au sol), le second à 89,66 s (les leurres), après un creux de 4 temps.
- **Le titre** tombe à 105,65 s, à la fin du second refrain. Il dure 6,1 s, avec un fondu de la musique sur 4,2 s.
- Un temps = 0,444 s, une mesure = 1,778 s. Il y a **8 mesures** entre 0,78 s et le kick : la montée tombe juste.
- Chaque coupe tombe sur un temps. Deux noirs d'un temps : juste avant le kick et juste avant le second refrain.
- Tout suit les réglages en haut de `export/teaser/montage.py` : `KICK`, `BPM`, `MUSIQUE_DEBUT`, `MUSIQUE_COUPES`, `REFRAIN`, `REFRAIN2`, `TITRE`, `ORDRE`.
- Dès que `export/teaser/plans/planNN.mp4` existe, il remplace l'image provisoire du plan. S'il est trop court, sa fin ralentit et `montage.py controle` le signale.
- Les plans 40 à 59 sont les ajouts : écrans de l'arrière, point au sol verrouillé, Su-35 identifié à la caméra. Les numéros ne suivent donc plus l'ordre du film.

## Acte 1 : la montée, calme et tendu, à partir de 0,0 s

| N° | Temps | Durée | Image | Caméra | Lumière | Ce qui bouge |
|---|---|---|---|---|---|---|
| 1 | 0,0 – 2,6 | 2,6 s | Noir. **VOIR AVANT D'ÊTRE VU.** | Fixe | Un trait de lumière balaie les lettres, comme un radar | Le trait |
| 2 | 2,6 – 4,3 | 1,8 s | Un tracteur et ses chariots passent devant le GlobalEye éteint, équipe autour | 75 mm, travelling latéral lent, à 1,2 m du sol | Crépuscule, soleil juste couché, lampadaires au loin | Chariots flous au premier plan, équipe qui travaille |
| 3 | 4,3 – 6,1 | 1,8 s | Du train avant, la caméra monte et découvre le cockpit, puis l'arrière à travers les vitres | 35 mm, grue en quart de cercle vers le côté droit | Crépuscule, lueur faible dans la cabine | La caméra, un équipier dans l'escalier |
| 4 | 6,1 – 7,9 | 1,8 s | On entre dans le poste. Les deux pilotes tournent la tête, l'un après l'autre | 32 mm, travelling avant entre les sièges | Bleu du dehors, plafonnier faible | Les deux têtes, une main |
| 5 | 7,9 – 9,7 | 1,8 s | Panneau électrique : FWD BATT, puis AFT BATT, sur le même plan | 120 mm, très serré, glissement de 3 cm | Noir. Chaque bouton s'allume en vert et éclaire le panneau | Deux boutons enfoncés, sur les temps 2 et 4 |
| 6 | 9,7 – 11,4 | 1,8 s | Les écrans s'éveillent : mire, puis autotest | 80 mm, travelling latéral, point sur les écrans | Les écrans éclairent seuls le poste | La vraie mise en route du jeu, décalée d'un écran à l'autre |
| 7 | 11,4 – 12,8 | 1,3 s | Écran moteurs : N2 monte, puis N1 | 80 mm, avance lente | Lueur de l'écran | Aiguilles et chiffres |
| 8 | 12,8 – 14,6 | 1,8 s | Le moteur démarre | 100 mm, travelling latéral verrouillé sur la soufflante | Dernière lueur orange dans l'entrée d'air | La soufflante accélère, air chaud derrière |
| - | 14,6 – 15,0 | 0,4 s | Noir, un temps | | | |

## Acte 2 : il décolle et il voit (kick), à partir de 15,0 s

| N° | Temps | Durée | Image | Caméra | Lumière | Ce qui bouge |
|---|---|---|---|---|---|---|
| 9 | 15,0 – 16,8 | 1,8 s | **Le kick.** La main pousse les manettes, seules nettes | 35 mm, très faible profondeur de champ, avance sèche | Poste sombre, taches de lumière des voyants et des écrans | Manettes, main |
| 10 | 16,8 – 19,0 | 2,2 s | Du bout d'aile vers le cockpit, pendant la rotation, à la « Top Gun Maverick » | 18 mm, fixée à l'aile | Soleil rasant, long reflet sur le fuselage | L'aile fléchit, le nez se lève, le sol s'enfuit |
| 11 | 19,0 – 22,6 | 3,6 s | Le train rentre **en entier** : déverrouillage, bascule, trappes qui se ferment | 50 mm, sous l'avion, suivi lent | Contre-jour doré | Jambes, roues qui tournent encore, trappes, verrou |
| 12 | 22,6 – 25,2 | 2,7 s | Il passe au ras des crêtes et avale la caméra | 28 mm, posée sur une crête, panoramique très rapide | Soleil rasant, ombre qui court au sol | Avion, poussière |
| 13 | 25,2 – 26,6 | 1,3 s | Détail : le nez et les sondes | 100 mm, collée à l'avion | Soleil de côté | Filets de brume, léger tremblement |
| 14 | 26,6 – 28,3 | 1,8 s | L'antenne, un reflet la parcourt | 85 mm, zoom lent, cadre stable, sans panoramique | Soleil rasant | Le reflet |
| 15 | 28,3 – 30,6 | 2,2 s | Une onde part de l'antenne et file jusqu'à l'horizon. **IL VOIT LOIN.** | 24 mm, recul rapide en hauteur | Dernier soleil sur la côte syrienne | L'onde, un anneau par temps |
| 49 | 30,6 – 33,2 | 2,7 s | Avancée dans la cabine, de l'arrière vers les cinq postes | Travelling avant, léger flou de bougé | Cabine sombre, écrans allumés | La caméra, les opérateurs |
| 16 | 33,2 – 35,0 | 1,8 s | Les cinq opérateurs, les pistes apparaissent sur les écrans | 24 mm, travelling latéral dans l'allée | Cabine sombre, écrans verts et bleus | Mains, têtes, balayage radar |
| 40 | 35,0 – 37,7 | 2,7 s | Radar air, poste 1 : le balayage passe, les pistes s'allument, une devient hostile | Gros plan de l'écran, avance lente | L'écran seul | Balayage, pistes |
| 45 | 37,7 – 39,9 | 2,2 s | Recherche en mer, poste 2 : les navires apparaissent | Gros plan de l'écran | L'écran seul | Balayage, navires |
| 46 | 39,9 – 42,1 | 2,2 s | Liaison 16, poste 5 : les amis se remplissent sur la carte | Gros plan de l'écran | L'écran seul | Une piste par demi-temps |
| 43 | 42,1 – 43,9 | 1,8 s | Main d'opérateur : appui sur un bouton éclairé, puis molette | 100 mm, très peu de profondeur | Reflets de l'écran | Doigts, bouton, molette |
| 51 | 43,9 – 46,1 | 2,2 s | L'onde du radar balaie le relief syrien, des contacts s'allument au sol | Vue haute, lente | Fin de jour | L'onde, les contacts |
| 41 | 46,1 – 48,8 | 2,7 s | Écoute, poste 3 : les lignes se croisent, l'ellipse se resserre, le site devient `SA-11` | Gros plan de l'écran, avance lente | L'écran seul | Lignes de relèvement, ellipse |
| 19 | 48,8 – 50,6 | 1,8 s | L'opératrice se fige, un point rouge dans les yeux | 85 mm, avance très lente | Écran sur le visage | Les yeux, le reflet |

## Acte 3 : il vise (premier refrain), à partir de 50,6 s

| N° | Temps | Durée | Image | Caméra | Lumière | Ce qui bouge |
|---|---|---|---|---|---|---|
| 54 | 50,6 – 52,3 | 1,8 s | **Premier refrain.** Le curseur se pose sur un point au sol, clic, le repère se ferme | Gros plan de l'écran | L'écran seul | Curseur, repère |
| 17 | 52,3 – 54,5 | 2,2 s | La boule répond au clic : elle pivote vite vers le bas, s'arrête net, puis suit doucement | 85 mm, léger travelling | Reflet du ciel dans les verres | La boule |
| 42 | 54,5 – 58,1 | 3,6 s | Caméra, poste 4 : balayage rapide, verrouillage, zoom, puis suivi du convoi | Par-dessus l'épaule, léger travelling | Lueur de l'écran | L'image infrarouge, la main sur la souris |
| 18 | 58,1 – 60,8 | 2,7 s | Le convoi en infrarouge. `UNK`, `IDENTIFYING`, `SA-11`. Le suivi continue | Image de la boule, petites corrections | Infrarouge, chaud en blanc | Convoi, poussière, cadre de poursuite, décor qui défile |
| 50 | 60,8 – 62,5 | 1,8 s | Quatre éclairs d'écrans, un temps chacun : radar, écoute, caméra, liaison | Très serré, coupes franches | Une couleur par écran | Un geste par image |
| 52 | 62,5 – 64,8 | 2,2 s | Plan large : l'avion au-dessus de la côte syrienne | Large, lente | Fin de jour | Avion, ombres du relief |
| 47 | 64,8 – 66,5 | 1,8 s | Vision tête haute du pilote, caméra avant en marche | À hauteur des yeux du pilote | Nuit, symboles verts | Symboles, piste ou relief derrière |
| 48 | 66,5 – 67,9 | 1,3 s | FMS et navigation : la route se dessine | 80 mm, avance lente | Lueur des écrans | La route, les touches |
| 57 | 67,9 – 69,7 | 1,8 s | La piste inconnue est choisie et verrouillée | Gros plan de l'écran radar | L'écran seul | Curseur, repère |
| 58 | 69,7 – 71,4 | 1,8 s | La boule remonte vers le ciel, s'arrête, puis suit | 85 mm, léger travelling | Reflet du soleil dans l'optique | La boule |
| 59 | 71,4 – 75,0 | 3,6 s | Recherche rapide, le Su-35 est accroché, suivi, `HOSTILE` | Écran de l'opérateur, léger travelling | Infrarouge, tuyères chaudes | Chasseur, repères, décor qui défile |

## Acte 4 : on le voit, la nuit tombe, à partir de 75,0 s

| N° | Temps | Durée | Image | Caméra | Lumière | Ce qui bouge |
|---|---|---|---|---|---|---|
| 20 | 75,0 – 76,8 | 1,8 s | Le chasseur bascule vers nous, à contre-jour | 200 mm, à l'épaule | Bande orange à l'horizon, avion en silhouette | Chasseur, traînées de condensation |
| 21 | 76,8 – 78,5 | 1,8 s | Flèche ambre, `LOCKED SU-35`. **ON L'A VU.** | 80 mm, avance sèche | Écran seul | La flèche clignote |
| 22 | 78,5 – 79,9 | 1,3 s | Le poste passe au rouge, les deux pilotes tournent la tête ensemble | 50 mm, de face | Rouge pulsé, un éclat par temps | Têtes, lumière |
| 23 | 79,9 – 82,1 | 2,2 s | Virage serré | 35 mm, caméra d'accompagnement | Nuit bleue, lune, feux de l'avion | Avion, vapeur sur l'aile |
| 25 | 82,1 – 84,3 | 2,2 s | Le chasseur tire | 24 mm, fixée sous son aile | La flamme éclaire tout | Missile, flamme, fumée |
| 26 | 84,3 – 85,7 | 1,3 s | `MISSILE`, `USE FLARES` | 80 mm, tremblement | Écran rouge | L'écran bascule |
| 27 | 85,7 – 87,9 | 2,2 s | Derrière le missile, le GlobalEye grossit | 35 mm, collée au missile | Flamme blanche, nuit bleue | Missile, traînée, avion |
| 28 | 87,9 – 89,2 | 1,3 s | Le regard du pilote | 100 mm, avance lente | Le rouge s'éteint | Les yeux, le souffle |
| - | 89,2 – 89,7 | 0,4 s | Noir, un temps | | | |

## Acte 5 : les leurres et le retour (second refrain), à partir de 89,7 s

| N° | Temps | Durée | Image | Caméra | Lumière | Ce qui bouge |
|---|---|---|---|---|---|---|
| 24 | 89,7 – 91,9 | 2,2 s | **Second refrain.** Le lance-leurres tire une salve vers l'arrière et le bas | Trois quarts arrière, plus loin que la première version | Les leurres éclairent la tôle, nuit bleue | Leurres, traînées, lueur |
| 29 | 91,9 – 94,5 | 2,7 s | Les leurres en gerbe des deux flancs, vus de loin | 50 mm, trois quarts arrière | Les leurres éclairent le ventre et la fumée | 40 leurres, fumée |
| 30 | 94,5 – 96,3 | 1,8 s | Le missile suit un leurre et explose derrière | 85 mm, panoramique rapide | Éclair orange | Missile, boule de feu |
| 31 | 96,3 – 98,1 | 1,8 s | L'avion sort de la fumée, droit sur nous | 135 mm, de face | Rayons de lumière à travers la fumée | Fumée aspirée par les ailes |
| 32 | 98,1 – 98,5 | 0,4 s | Éclair : la sonde | 100 mm | Une couleur par image | Un seul geste |
| 33 | 98,5 – 99,0 | 0,4 s | Éclair : la soufflante | 100 mm | Une couleur par image | Un seul geste |
| 34 | 99,0 – 99,4 | 0,4 s | Éclair : l'optronique | 100 mm | Une couleur par image | Un seul geste |
| 35 | 99,4 – 99,9 | 0,4 s | Éclair : le casque | 100 mm | Une couleur par image | Un seul geste |
| 36 | 99,9 – 101,7 | 1,8 s | Lever de soleil : l'avion passe devant le disque | 300 mm, fixe | Contre-jour, air chaud | Avion |
| 37 | 101,7 – 103,9 | 2,2 s | Les roues touchent, puis l'avion roule | 50 mm au ras de la piste, suivi | Soleil levant | Roues, fumée des pneus, amortisseurs |
| 38 | 103,9 – 105,7 | 1,8 s | Nuit suivante. De face, les phares s'allument et éblouissent | 90 mm, fixe, sol mouillé | Noir, puis blanc | Les phares |

## Le nom, à partir de 105,7 s

| N° | Temps | Durée | Image | Caméra | Lumière | Ce qui bouge |
|---|---|---|---|---|---|---|
| 39 | 105,7 – 111,8 | 6,1 s | **GLOBALEYE**, *mod français pour DCS World*, *bientôt* | Fixe | Blanc qui tombe au noir | Le titre s'éteint avec la musique |

En petit sous le titre : *projet de fans, sans lien avec le constructeur*.

## Les effets demandés

| Effet | Comment |
|---|---|
| Occlusion ambiante, ombres douces | Naturelles avec Cycles : la lumière est calculée, rien à truquer |
| Ciel HDRI | Trois ciels HDRI 8K reçus ; ciel physique de Blender pour les autres lumières |
| Reflets au sol | Naturels avec Cycles : sol humide des plans 2 et 38 |
| Peau translucide | Sur les visages en haute définition : plans 4, 19, 22, 28 |
| Particules | Leurres, poussière, fumée des pneus, vapeur d'aile |
| Lumière volumétrique | Brume du plan 2, fumée des plans 24 et 29 à 31 |
| Flou de mouvement | Tous les plans, obturateur à 180° |
| Étalonnage | Bleu et orange au crépuscule, bleu et rouge au combat, or au retour |

## Les effets du montage

Consigne de Luke : du dynamique partout. Tout se règle en haut de `export/teaser/montage.py`, et `EFFETS = False` coupe tout.

| Effet | Où |
|---|---|
| Coup de zoom bref, 3 à 6 %, amorti en 7 images | Kick, deux refrains, clics (54, 57), arrêts de la boule (17, 58), accrochages (42, 59), départ du missile, explosion, toucher des roues |
| Secousse d'une demi-seconde | Kick, départ du missile, explosion, toucher des roues |
| Éclat blanc de 3 images | Kick, second refrain, explosion |
| Raccord filé, 2 images de chaque côté | 12 vers 13, 54 vers 17, 57 vers 58, 23 vers 25 |
| Vitesse variable : départ vif, vitesse normale sur l'instant fort, reprise | 10, 12, 17, 23, 25, 27, 37, 52, si l'aperçu a toutes ses images |
| Montée de son, puis coup grave | Montée avant le kick et les deux refrains ; coup aussi sur le missile, l'explosion, les roues et le titre |

Aucun effet sur le plan 14, qui a déjà son zoom.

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
5. Montage, bruitages, étalonnage, titre.

## Temps de calcul mesuré

Plan 2 en 3840 x 2160, avec cinq personnages, sur la RTX 4070 :

| Réglage | Une image | Images suivantes | Mémoire graphique |
|---|---|---|---|
| Cycles, 128 échantillons, débruité, textures 2K | 41 s | **32 s** | 9,4 à 10,9 Go |
| Cycles, 192 échantillons, textures 4K | 68 s | non mesuré | 11,7 Go, carte pleine |
| EEVEE, 64 échantillons | 190 s | non mesuré | 11,5 Go, carte pleine |
| EEVEE, 32 échantillons | 110 s | 98 puis 68 s | 11,5 Go, carte pleine |

Cycles est à la fois plus rapide et plus beau ici : EEVEE déborde de la carte et laisse des points noirs dans le ciel. Il reste environ 2 450 images à calculer, sans les titres ni les noirs : **22 à 28 heures** au rythme du plan 2. Le relief, la fumée et la cabine seront plus lourds : prévoir **trois à cinq nuits**, estimation à confirmer plan par plan.
