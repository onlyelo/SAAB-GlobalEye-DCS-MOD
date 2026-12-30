# Se repérer devant : écrans et menus du pilote

Pour quelqu'un qui n'a jamais ouvert cet avion. Les touches du clavier sont dans [TOUCHES.md](TOUCHES.md), les postes arrière dans [GUIDE_OPERATEURS.md](GUIDE_OPERATEURS.md).

**Avant tout :** Alt gauche + C fait passer la souris du regard au clic. Reste une seconde sur un bouton : une bulle en français dit ce qu'il fait.

## Qui affiche quoi
| Écran | Contenu |
|---|---|
| Devant chaque pilote | Vol : horizon, vitesse, altitude, cap |
| Au milieu | Moteurs, volets, train, carburant, et la liste des alertes |
| En bas, au milieu | **Le seul qui a un menu** : la carte, ou une page de l'avion |
| Petits écrans de côté | Heure et résumé ; 4 boutons à côté pour 4 pages |
| Afficheurs du bandeau, sous le pare-brise | Vitesse, cap, vitesse verticale, altitude choisis pour le pilote auto |
| Petits afficheurs radio | COM (radios), NAV (balises), ATC (transpondeur) |

## L'écran du bas
Pour bien voir l'écran : Alt gauche + J (garder), Alt gauche + H pour revenir.

**Au clavier :** Alt gauche + flèche bas ouvre la liste, bas et haut choisissent, flèche droite ouvre la page, flèche gauche revient à la carte.

**À la souris, avec les curseurs du pylône :**
1. **MENU** ouvre la liste des pages (`PAGE SELECT`).
2. La **flèche droite** (DSPL SEL) descend d'une ligne.
3. Appuyer sur la molette **DATA** ouvre la page.
4. **ESC** ferme la liste, ou revient à la carte.

**Le plus rapide, avec les boutons de page :** un appui ouvre la page, un deuxième appui sur le même bouton revient à la carte. La touche `CHART` du clavier, quand la carte est déjà là, change la portée.

| Je veux… | Page |
|---|---|
| Savoir si l'avion est prêt | `STATUS`, puis `CHECKLIST` : les lignes faites passent en vert toutes seules |
| Comprendre une panne de courant | `ELECTRICAL AC`, `ELECTRICAL DC` |
| Voir le carburant par réservoir | `FUEL` |
| Surveiller les moteurs | `ENGINES` |
| Savoir pourquoi le train ou les freins ne répondent pas | `HYDRAULICS`, `LANDING GEAR / BRAKES` |
| Vérifier portes, cabine, oxygène | `DOORS`, `OXYGEN / CABIN` |
| Voir la route point par point | `FLIGHT PLAN` |
| Voir ce que voient les opérateurs | `TRAFFIC` (avions), `ERIEYE RADAR` (tout), `ESM` (radars ennemis), `ELECTRO-OPTICAL` (caméra), `LINK 16` |
| Voir les radios, l'ILS reçu, ma position | `COM / NAV` |

La portée des pages des opérateurs est celle de la carte : la régler avant de les ouvrir (Alt gauche + V).

## Le relief en 3D derrière l'horizon
Sur l'écran de vol, cliquez **3D** : le terrain devant l'avion apparaît derrière l'horizon artificiel, jusqu'à 75 km. Un deuxième clic revient au fond bleu et vert. **1/2** coupe l'écran en deux moitiés. La page `TERRAIN` montre le même horizon en grand.

C'est une aide pour se situer, pas pour éviter le relief à vue : au-delà de 75 km, le bas de l'image est une brume unie.

## La carte aéronautique
Derrière la route, la carte de navigation montre les vraies cartes aéronautiques de la région. **N** (ou un clic sur le curseur droit, côté MENU) change la force : doux, clair, éteint. L'échelle suit la portée.

Les épingles ambre sont les points marqués par les postes arrière. Pour y aller, taper `MARK1` au FMS, puis **EXEC**.

## Ajouter un point de route (clavier FMS)
1. Taper le nom sur l'un des deux claviers du pylône, par exemple `KUTAISI`. Le texte apparaît en bas de l'écran.
2. **EXEC** : l'avion va droit dessus. La touche **D barré d'une flèche** : le point s'ajoute au bout de la route.
3. Alt gauche + 2 : le pilote auto suit la route.

Erreur de frappe : **CLR/DEL**. Relire le dernier message : **MSG** (un second appui l'efface). Approche automatique : **DEP/ARR**, puis Alt gauche + 3.

## La vitre devant le pilote (VTH) et la caméra
Alt gauche + , (virgule) allume ou coupe l'image de la caméra avant dans la vitre : infrarouge, avec la vraie caméra du jeu. La page `CAMERA` du pylône dit si elle est prête (INFRARED CAMERA). La piste dessinée en trait apparaît toute seule quand on approche d'un terrain.

Le chaud est clair, de jour comme de nuit. Lumière et contraste : molettes `EVS` et `EVS CTRST`. Éteinte, elle ne coûte rien.

## La vitesse du pilote auto
La bague **FMS / MAN**, autour de la molette SPD du bandeau, dit qui choisit la vitesse. Sous le chiffre du haut de l'écran de vol :
- **MAN** (bleu clair) : c'est toi, avec la molette de vitesse.
- **FMS** (violet) : l'avion choisit. 250 kt sous 10 000 ft, 300 kt puis Mach 0,76 au-dessus, et la vitesse d'approche quand les volets sortent. Tourner la molette te rend la main.

## Les baies de la mission
**COOLING** (à l'arrière du pylône, MISSION SYSTEMS) doit rester allumé. Éteint, l'alerte MISSION COOL OFF paraît ; après 6 minutes environ les baies sont trop chaudes et les postes arrière se coupent, jusqu'à ce qu'elles refroidissent. Température : page AIR, ligne MISSION RACKS.

## La nuit
**Démarrage de nuit, avion éteint :** Alt gauche + L allume la lampe torche, qui suit ton regard, le temps de trouver les batteries. Même touche pour l'éteindre.

Écrans, tablettes et VTH baissent tout seuls entre 19 h et 20 h 30, et remontent entre 5 h et 6 h 30. Les deux molettes ÉCRANS (consoles gauche et droite) baissent encore plus si besoin.

Les inscriptions des boutons s'allument avec les molettes d'éclairage : planche gauche, planche droite, bandeau, plafond, pylône. Chaque poste arrière a la sienne (ÉCLAIR). Sans courant, tout reste noir : c'est normal.

## Les tablettes
Une à gauche, une à droite. Clic gauche dessus : page suivante. Clic droit : page précédente. Au clavier : Alt droite + $ et Alt droite + ^ pour celle de gauche.

- Cinq fiches de l'avion : démarrage, décollage, approche, postes arrière, laser.
- Tes propres images (PNG ou JPG) : les poser dans `Saved Games\DCS\KNEEBOARD\GlobalEye_FR`. Elles s'ajoutent à la suite.
- La carte générale de la région, quand DCS en fournit une.

C'est à nous, pas le bloc-notes de DCS : les pages qu'une mission ajoute au bloc-notes n'y sont pas.

## Mise en route des écrans
Au démarrage à froid, chaque écran s'allume avec un autotest d'une dizaine de secondes, puis montre sa page. Les drapeaux rouges ATT et HDG restent tant que les centrales à inertie s'alignent : 20 secondes pour l'horizon, 2 minutes pour le cap.

## Les modes des feux
Plafond, panneau EXTERNAL LIGHTS. Chaque feu a son interrupteur ; quatre modes A B C D se choisissent au clavier (touches à assigner, catégorie Systems). A est le réglage normal.

| Feu | A | B | C | D |
|---|---|---|---|---|
| NAV | fixe | veilleuse | clignotant | clignotant en veilleuse |
| BEACON | un éclat | deux éclats | rapide | lent |
| STROBE | deux éclats | un éclat | trois éclats | quatre éclats |

## Les essuie-glaces
**Alt gauche + Z** (DCS l'écrit « W ») : arrêt, lents, rapides. Le vrai poste n'a pas de bouton visible pour eux, d'où la touche (réglages DCS, Systems, « Essuie-glaces »). Le balai dégage les gouttes sur son passage. Pas au-dessus de 250 kt.

## Ton corps dans le cockpit
Tu vois ton propre corps : les mains suivent le volant, le buste suit ta tête (souris, TrackIR). **Maj droite + P** le cache ou le remontre, par exemple pour atteindre un bouton derrière le volant. Le siège d'à côté montre un pilote quand un autre joueur l'occupe ; sa tête et son buste suivent les siens. Aux postes arrière 1 et 2, c'est une opératrice.

## Préparer une panne
Dans l'éditeur de mission, onglet des pannes de l'avion, 20 au choix : moteurs, feux, générateurs, groupe auxiliaire, fuites hydrauliques, fuite de carburant, volets, train, centrales à inertie, données air.

## Si l'avion est touché
| Perdu | Ce qui se passe |
|---|---|
| Bout d'aile | Il bascule de ce côté : manche à l'opposé, garder de la vitesse. On peut rentrer |
| Milieu ou emplanture d'aile | Il se retourne en quelques secondes : évacuer |
| Profondeur | Piloter avec le compensateur de stabilisateur et les gaz |
| Un aileron, ou la direction | Il reste pilotable, moins vif |
| Haut de la dérive | Le stabilisateur part avec : perdu |

## Tourner au sol
Le palonnier braque la roue avant à fond à l'arrêt, puis de moins en moins avec la vitesse. Pour un virage serré : ralentir sous 10 nœuds.

## Je suis perdu
- **Rien ne s'allume** : `BATT MASTER` sur ON et groupe auxiliaire, ou démarrage automatique (Windows gauche + Début).
- **Je veux revenir à la carte** : curseur RETOUR.
- **Un clic fait tourner la vue** : Alt gauche + C.
- **Une alerte sonne** : lire la liste de l'écran du milieu. Rouge = agir maintenant, orange = agir bientôt, bleu = information.
