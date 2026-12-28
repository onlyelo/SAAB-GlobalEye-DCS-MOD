# Teaser GlobalEye : scénario (1 min 30)

Version 1, 28/12/2026, à valider par Luke. Rien n'est encore tourné.

**L'idée.** Un avion s'éveille dans le noir, ouvre les yeux, voit tout. Puis quelqu'un le voit, lui. On passe du calme à la tension, puis au silence.

**Le rythme.** Plans de 4 à 5 secondes au début, 2 à 3 secondes pendant l'attaque, et une dernière image longue.

**Les textes à l'écran.** Quatre phrases seulement : `UN AVION.` · `SEPT À BORD.` · `IL VOIT LOIN.` · `ET ON LE VOIT AUSSI.`

## Acte 1 : l'éveil (0:00 à 0:18)

| N° | Temps | Image | Source | Son |
|---|---|---|---|---|
| 1 | 0:00 – 0:04 | Noir. Un voyant s'allume au plafond, puis dix, en vague. | Blender | Un déclic, la ventilation qui démarre |
| 2 | 0:04 – 0:09 | Les écrans s'allument un par un. Leur lumière monte sur le visage du pilote. | Blender, nos vrais écrans | Une note grave, un bip par écran |
| 3 | 0:09 – 0:13 | Dehors, avant l'aube. La caméra glisse le long de l'antenne dorsale, feux allumés. | Blender | Moteurs au loin |
| 4 | 0:13 – 0:18 | Décollage au soleil levant, l'avion passe au-dessus de nous. **UN AVION.** | DCS | Moteurs plein volume, la musique entre |

## Acte 2 : il ouvre les yeux (0:18 à 0:52)

| N° | Temps | Image | Source | Son |
|---|---|---|---|---|
| 5 | 0:18 – 0:22 | Il sort de la couche de nuages. | DCS | Musique ample |
| 6 | 0:22 – 0:26 | Vue du pilote : la VTH, et le relief en infrarouge à travers. | DCS, de nuit | Souffle de la cabine |
| 7 | 0:26 – 0:30 | Pilote auto : la route magenta tourne sur la carte, l'horizon bascule tout seul. | DCS | Clic du rotatif |
| 8 | 0:30 – 0:35 | La caméra recule du poste avant jusqu'aux cinq opérateurs. **SEPT À BORD.** | Blender | Voix radio mêlées |
| 9 | 0:35 – 0:40 | Une onde part de l'antenne et s'étend. Elle devient le balayage de l'écran radar, les pistes apparaissent. **IL VOIT LOIN.** | Blender, puis nos écrans | Impulsion grave, un bip par piste |
| 10 | 0:40 – 0:44 | Radar du sol : l'image d'une côte se dessine, des véhicules ressortent. | DCS, écran du poste 2 | Balayage électronique |
| 11 | 0:44 – 0:49 | La boule pivote vers nous. On entre dans l'objectif : image TV, chaud en blanc, chaud en noir, un par temps de musique. | Blender 2 s, DCS 3 s | Moteur de la boule, trois coups |
| 12 | 0:49 – 0:52 | Zoom sur un contact : `UNK`, `IDENTIFYING`, puis `T-72B`. | DCS | Bip long, la musique se coupe |

## Acte 3 : on le voit aussi (0:52 à 1:11)

| N° | Temps | Image | Source | Son |
|---|---|---|---|---|
| 13 | 0:52 – 0:54 | Flèche ambre sur l'écran : `LOCKED`. **ET ON LE VOIT AUSSI.** | DCS ou écran seul | Silence, puis « Radar lock. » |
| 14 | 0:54 – 0:57 | Le Su-27 tire. | DCS | Départ du missile |
| 15 | 0:57 – 1:00 | L'écran bascule seul : flèche rouge, `MISSILE`, `USE FLARES`. | DCS ou écran seul | « Missile. Flares! », alarme |
| 16 | 1:00 – 1:05 | Virage serré, les leurres partent en gerbe des deux flancs. | DCS, ralenti | Rafale sourde, la musique explose |
| 17 | 1:05 – 1:08 | Vue du missile : il suit un leurre et passe derrière l'avion. | DCS, plusieurs prises | Sifflement qui s'éloigne |
| 18 | 1:08 – 1:11 | Le visage du pilote : la lumière rouge s'éteint, le vert revient. | Blender | Une respiration |

## Acte 4 : le nom (1:11 à 1:30)

| N° | Temps | Image | Source | Son |
|---|---|---|---|---|
| 19 | 1:11 – 1:17 | Huit images éclair : pluie et essuie-glaces, train qui sort, casque, Liaison 16, manette des gaz, page moteurs, soute, feux de formation. | DCS et Blender | Une percussion par image |
| 20 | 1:17 – 1:23 | Retour au soleil couchant, les roues touchent. | DCS | Pneus, la musique retombe |
| 21 | 1:23 – 1:30 | L'avion de face, dans le noir. Ses phares s'allument et éblouissent. Le titre reste : **GLOBALEYE**, *mod français pour DCS World*, *bientôt*. | Blender | Le déclic du plan 1, puis plus rien |

## Ce que je sais faire, et ce que je ne sais pas

**En jeu**
- Déjà vus à l'écran pendant les essais : les leurres en vue extérieure, l'écran qui bascule sur la menace, les trois images de la caméra, la VTH infrarouge.
- Chaque plan aura sa petite mission préparée : heure, météo, ennemis déjà placés.
- **Pas encore testé** : l'enregistrement vidéo de l'écran pendant que DCS tourne.

**Dans Blender**
- L'avion, la cabine et les sept personnages existent déjà.
- Nos écrans se redessinent hors du jeu avec leur vrai code. On peut donc simuler radar, menaces et pilote auto en image parfaite, et les poser sur les écrans de la cabine.
- Environ 33 secondes à calculer, soit à peu près 800 images à 24 par seconde.

**Ce que je ne sais pas bien faire**
- **Bouger la tête en jeu avec souplesse** : je pilote la souris par à-coups. Je prends des vues fixes ou les caméras du jeu. Pour un regard vivant dans la cabine, il faudrait que tu filmes avec ton TrackIR.
- **Un doigt qui presse un bouton, un équipier qui parle ou qui marche** : les personnages ne sont pas animés pour ça. Le scénario l'évite.
- **Le missile qui frôle l'avion** (plan 17) : le jeu décide. Il faudra plusieurs prises, sans garantie. Secours : couper du plan 16 au plan 18.
- **Des nuages et un paysage réalistes dans Blender** : DCS fait mieux, donc tous les plans de vol sont en jeu.
- **La musique** : je ne la compose pas. Il en faut une libre de droits.

## Avant de le rendre public

- Musique : garder la preuve de la licence.
- Visages de l'équipage : licence MetaHuman à vérifier.
- Voix d'alarme : ce sont des voix Windows, à vérifier ou à remplacer.
- Nom « SAAB » : absent du titre. Ajouter « projet de fans, sans lien avec le constructeur ».
- À ne pas montrer : les affiches derrière les pilotes et l'image de Noël.

## Ordre de travail proposé

1. Une maquette animée : les 21 plans en images fixes, à la bonne durée, avec les textes. Elle sert à juger le rythme avant de calculer quoi que ce soit.
2. Les plans en jeu.
3. Les plans Blender.
4. Montage, son, titre.
