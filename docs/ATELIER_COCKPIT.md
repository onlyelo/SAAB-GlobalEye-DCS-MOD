# Atelier du nouveau poste de pilotage

But : poste identique au vrai Global 6000 d'après les images du 28/12 (menus des écrans exceptés). Réalisme maximum : vraies pièces, vraie profondeur. Images : aspect seulement, tout est modelé par nous.

## Organisation
- `scripts/blender/poste/pieces.py` : boîte à pièces commune (à lire en entier avant de commencer). Un seul responsable la modifie ; une zone qui a besoin d'une pièce nouvelle l'écrit dans son propre module.
- `scripts/blender/poste/<zone>.py` : une zone, un module, des fonctions sans argument relançables (elles remplacent ce qu'elles ont posé). `bandeau.py` sert d'exemple.
- `scripts/blender/247_poste.py -- zone.fonction ...` : applique au .blend ouvert ; avec `VUE=copie.blend`, n'écrit que la copie.
- `cockpit/poste/PL_*.json` : écrits par les modules, peints par `node outils/textures/poste.mjs <filtre>`.
- `outils/textures/poste_matieres/<zone>.json` : matières unies propres à une zone, nom -> [motif, couleur sRGB, contraste du grain, rugosité, taille du motif en mm].
- `scripts/blender/apercu_poste.py` : rendus de contrôle (jour, `NUIT=1` pour le rétroéclairage).

## Repères
Avion : nez +X, gauche +Y, haut +Z, mètres. Œil du pilote (11.10, 0.53, 0.61). Panneau (`Cadre`) : millimètres, x à droite, y en haut, z vers le pilote.
Plafond : `Cadre((11.515,0,.9375), axes=((0,-1,0),(-.942057,0,.335452),(-.335452,0,-.942057)))`. Pylône : `Cadre((11.29,0,-.285), axes=((0,-1,0),(.993373,0,.114937),(-.114937,0,.993373)))`.

## Aspect
- Panneaux avant : gris chaud `GRIS`. Plafond : `FONCE` sur carbone. Touches et boutons noirs, lettres `BLANC` environ 15 % plus hautes que sur les images (capitales de 4,1 à 4,3 mm sur une touche de 13 mm).
- Lettres, traits et légendes : dans les feuilles (`Rect.texte`, `trait`, `arc`, `arrondi`, `titre`), jamais en relief ; ils s'éclairent la nuit tout seuls. Aucune lettre sous un bouton vue du siège.
- Profondeur : plaques séparées avec jeu et tranche visible, trous autour des touches, afficheurs en retrait, vis quart de tour, canons de basculeur, fonds noirs derrière les ouvertures (jamais de vide visible).

## Commandes
- Une commande est un objet `CK_<NOM>` et son point de clic `PTR_<NOM>` : passer par `commande(...)`. Garder nom, argument et réglages des commandes existantes ; on ne supprime une commande qu'après l'avoir signalé.
- Commande nouvelle : `arg` pris dans la tranche de la zone, `typ`, `titre` en français, `systeme` ; écrire « (sans effet) » dans le titre si rien n'est branché.
- Voyant porté par une pièce à part : `voyant=1` sur la touche et `led(nom, lampe, ...)`. Légende qui s'allume : pièce `LED_...` à matière `PL_...`, dessin sombre en `col` et vif en `emi`, propriété `lampe`.
- Arguments libres : bandeau 9200–9299, planche 9300–9349, plafond 9350–9399 et voyants 9560–9659, pylône 9400–9449 et voyants 9660–9699, volant et sièges 9510–9539, viseur et vitres 9540–9559. Pris : 9500, 9898, 9996, 9999.

## Palonnier (scripts/blender/poste/palonnier.py)
Formes et positions fixées le 28/12/2026. Repère du .blend, en mètres ; gauche = +Y, avant = +X.

| Pédale | Chariot (avance, recule) | Plaque (bascule au frein) | y du centre | Argument chariot | Argument frein |
|---|---|---|---|---|---|
| Pilote, pied gauche | `CK_PALONNIER_G_G` | `CK_PEDALE_G_G` | 0,664 | 1607 | 9526 |
| Pilote, pied droit | `CK_PALONNIER_G_D` | `CK_PEDALE_G_D` | 0,396 | 1608 | 9527 |
| Copilote, pied gauche | `CK_PALONNIER_D_G` | `CK_PEDALE_D_G` | -0,396 | 1617 | 9528 |
| Copilote, pied droit | `CK_PALONNIER_D_D` | `CK_PEDALE_D_D` | -0,664 | 1618 | 9529 |

**Au neutre** (x, z identiques pour les quatre) : charnière (11,879 ; -0,559), origine des deux objets. Point d'appui de l'avant du pied (11,917 ; -0,498), à 72 mm au-dessus de la charnière le long de la plaque. Bord bas (11,872 ; -0,561), bord haut (11,941 ; -0,463). Normale de la surface, vers le pilote : (-0,819 ; 0 ; 0,574), plaque inclinée de 35° vers l'avant.

**Talon** : plancher à z = -0,700. Repose-talon `REPOSE_PIEDS_<G|D>`, une rampe par pied, large de 118 mm, de x = 11,638 (z = -0,697) à 11,858 (z = -0,631) : z = -0,697 + 0,30 × (x - 11,638). Talon proposé : x = 11,82, z = -0,642, à 17 cm sous le point d'appui le long de la semelle. Les rampes sont fixes, elles ne suivent pas les pédales.

**Direction** : paramètre `PALONNIER` (-1 à 1, lissé dans `commandes_vol.lua`, vient de `MANCHE_L`), translation pure en x de 55 mm. +1 = palonnier à droite : pédale droite +55 mm, pédale gauche -55 mm. Images 0, 100, 200 = -1, 0, +1. L'ancienne animation allait à l'envers, elle est corrigée dans les actions ; `commandes_vol.lua` ne change pas.

**Frein** : la plaque tourne autour de l'axe +Y à la charnière, de 0 à 12° (images 100 à 200), la pointe part vers l'avant. À fond, l'appui passe à (11,929 ; -0,507), normale (-0,682 ; 0 ; 0,731). Paramètres `S_PEDALE_FREIN_G` et `S_PEDALE_FREIN_D` (0 à 1), les deux places bougent ensemble.

**Place pour la chaussure** : plaque 128 x 120 mm, joues comprises 139 mm ; 268 mm entre les centres des deux pédales, 129 mm libres entre les joues. Pour un pied de 110 mm centré : 21 mm jusqu'à la colonne (|y - 0,53| < 0,058), 55 mm jusqu'à la console de côté, environ 85 mm jusqu'au pylône. Rien au-dessus avant z = -0,06.

**Barre repose-pieds** : `BARRE_PIEDS_<G|D>`, fixe, sous le bord de la planche. Axe à x = 11,911, z = -0,066, rayon 8,5 mm, de |y| = 0,262 à 0,592.

Vu sur les images : barre ronde sous la planche, haut de pédale roulé, plaque quadrillée à trois fenêtres, joues minces, plaques lisses sous les talons, écart entre pédales (2,1 fois leur largeur). Supposé : bras, fente du plancher, charnière du frein, courses, pédales des deux places liées. Distance au siège choisie pour les jambes : hanche des personnages à (11,105 ; -0,106), les anciennes pédales étaient 40 cm plus loin, hors d'atteinte. Sur les images elles paraissent un peu plus loin et plus haut.
