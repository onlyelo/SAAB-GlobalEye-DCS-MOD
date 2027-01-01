# Vraies caméras du jeu : la boule et la VTH
**Deux caméras séparées**, une seule calculée à la fois sur chaque PC, selon la place occupée :
| Caméra | Où | Visée | Image | Toile |
|---|---|---|---|---|
| Boule ventrale | page EO TURRET des postes arrière | mobile, avec zoom | TV, infrarouge | `TOILE_CAMERA`, `mfd2` |
| Avant | VTH du pilote ou du copilote | fixe, dans l'axe du nez | infrarouge | `TOILE_AVANT`, `mfd1` |

Chacune a ses réglages et ses pannes. En couper une : `native = false` dans `camera_boule.lua` (boule) ou `camera_avant.lua` (VTH). L'ancienne image des miroirs du jeu a été retirée le 28/12/2026 : sans caméra, pas d'image.

Le jeu dessine lui-même le monde vu par la boule dans une toile du poste (`Ecrans/TOILE_CAMERA`, image `mfd2`). Vue en jeu le 28/12/2026, au sol et à 220 m/s, comme celle de la VTH.

## Comment ça marche
1. `bin/GlobalEyeCamera.dll` (sources : `camera/src/`) retrouve dans le jeu déjà chargé 19 fonctions que ses DLL publient, et vérifie la version, chaque adresse et la table des affichages.
2. Elle crée trois caméras du jeu (`smCamera_Implement`, publiée par `Visualizer.dll`) et relit position et champ pour s'assurer qu'elles obéissent.
3. Elle donne à la toile une copie de sa table de fonctions, avec trois réponses à nous : la caméra (direction et champ), le point du monde d'où elle filme (`get_camera_point`), et le genre d'écran. À l'arrêt, la table d'origine est remise. Aucun fichier ni code du jeu n'est modifié.
4. `Systems/camera_native.lua` passe la visée dans les axes du monde ; la DLL la lisse à chaque image et part de la place du poste donnée par le jeu.

La nacelle Litening n'est pas créée. Essayée au banc, elle ne fait que remplir la même caméra, avec des champs fixes ; la caméra seule donne le zoom continu (0,2 à 60 degrés) et le roulis.

## Paliers (`Cockpit/Scripts/reglages_camera_native.lua`, `palier`)
| Palier | Effet | Bon signe dans le journal |
|---|---|---|
| 0 | rien | |
| 1 | vérifications seules | `palier 1 : vérifications bonnes, toile mfd2 trouvée` |
| 2 | caméra créée, rien de branché | `caméra du jeu créée`, puis `place du poste : part de…` |
| 3 | image TV | `active : image demandée par le jeu` |
| **4 (départ)** | infrarouge « chaud en blanc » en plus | `genre d'écran 7` |

L'infrarouge ne demande pas de connaître la valeur « TV » : la VTH démarre directement dessus.

**Genre « TV »** : 1, trouvé en jeu le 28/12/2026 (image normale en couleurs ; 3 est noir, 4 montre un quadrillage de carte). Avec `ecran_tv = 0`, la page EO TURRET en DAY TV montre les genres 1 à 6, 8 secondes chacun : utile seulement si une mise à jour du jeu change ce numéro. « Chaud en noir » n'a pas de genre à lui : la page inverse l'image « chaud en blanc » (`Ecrans/operateur.lua`, `vue`).

## Où sont les caméras
Places dans `mod/Cockpit/Scripts/reglages_camera_native.lua`, égales à celles du modèle :
- Boule : 10,12 m en avant, 1,644 m plus bas, au centre (`EO_AZIMUT`, `scripts/blender/245_boule_optronique.py`). Reculée de 38 cm d'après les photos.
- VTH : 13,43 m en avant, 0,09 m plus haut, au centre, dans l'optique noire du nez (`EVS_VITRE`, `scripts/blender/244_camera_du_nez.py`). Elle était à l'œil du pilote : près du sol, l'image paraît maintenant un peu plus basse que le paysage. Les anciennes valeurs sont en commentaire dans le fichier.

- Sans la réponse `get_camera_point`, le jeu prend direction et champ mais filme depuis l'œil du pilote : c'est ce qui montrait l'intérieur de la cabine dans la VTH jusqu'au 28/12/2026. Preuve : place mise 50 m plus haut, l'image n'a bougé qu'avec cette réponse.
- La place donnée par le jeu a tantôt une image de retard (1,3 m à 220 m/s), tantôt aucune, car le jeu demande la caméra plusieurs fois par image et avance le poste entre deux demandes. `camera/src/retard.h` reconnaît les deux cas. Jusqu'à la 0.3.7, le pas était ajouté à chaque fois : l'avion sautillait dans l'image de la boule. Essai hors jeu : `camera/banc/retard.cpp` (écart moyen 0,03 m au lieu de 0,7 m à 150 images par seconde). `avance = 0` coupe la correction : le nez de l'avion revient alors en bas de la VTH.
- Devant la boule, l'avion lui-même va jusqu'à 4,3 m (antenne, dessous du nez) : en vol, rien n'est dessiné avant 4,5 m (`proche`). Roues au sol, 0,7 m (`proche_sol`) : la piste est juste sous la boule, on voit donc aussi l'antenne et la jambe avant.

## Lumière et contraste
- Écran = `gris + pente x (image x lumière - niveau)`, réglé dans `camera_boule.lua` : `pentes` par cran de contraste, `lumieres` par cran de luminosité, `niveau` de chaque voie.
- **Lumière automatique** (31/12/2026, méthode du Tigre, à vérifier en jeu) : `Systems/boule.lua` calcule la nuit d'après le vrai soleil de la mission, `MB_CAM_NUIT` : 0 à 5 degrés de hauteur et plus, 1 à 12 degrés sous l'horizon. Sans date, l'heure de `MB_NUIT`. La lumière appliquée, `MB_CAM_LUM`, est le réglage du joueur (`TUR_LUM`, 0 = AUTO) plus `nuit` crans la nuit. `MB_PETIT_LUM` : même chose pour la petite image. Le mod ne peut pas mesurer l'image : c'est le soleil qui commande, pas la scène.
- **TV la nuit** : assombrie, il reste 3 % (`voile = 0.97`). Lumière à +3 : le réglage du 28/12/2026 revient (`rappel`). Avant, la TV était éclaircie la nuit.
- Petite image : l'autre infrarouge (`MB_PETIT`), même toile. Une seule caméra par poste, donc rien à côté des couleurs.
- Pendant le démarrage ou en panne : `NO VIDEO` et la raison sont écrits au milieu de l'écran, `NO VIDEO` seul dans la petite caméra à côté du radar ; rien dans la VTH.
- La nuit : un voile noir par voie (`voile`), car le jeu ouvre son iris et sature tout ce qui est clair.
- VTH : `seuil` et `eclat`, de jour et de nuit, dans `camera_avant.lua`.
- Molettes CAM BRT et CAM CONT de chaque pupitre, touches et menu règlent les mêmes valeurs partagées (`TUR_LUM` -3 à 3, `TUR_CONTRASTE` 1 à 6), par demi-crans pour les molettes. Les dix molettes suivent le réglage en cours ; elles n'agissent que si la caméra est libre ou au poste.
- Chaque voie garde son propre réglage.

## Commandes : arrêt sûr (31/12/2026, méthode du Tigre, à vérifier en jeu)
- Les dix touches de direction et de zoom sont « pressed » (`Input/commandes_globaleye.lua`) : le jeu les répète tant qu'elles sont tenues. `Systems/touches.lua` arrête la caméra au relâchement, 0,3 s après la dernière répétition si le relâché s'est perdu, 3 s au plus sans aucune répétition. Avant, un relâché perdu laissait tourner la caméra jusqu'à 30 s, et le zoom sans fin.
- Page changée ou place quittée : arrêt, il faut rappuyer.
- Axes de manette : pris en compte seulement après être passés près du centre.
- Zoom : continu aux touches, à la molette et à l'axe. Boutons ZOOM - et ZOOM + de l'écran et du menu : champ suivant de `champs` (60, 20, 6, 1,8 et 0,8 degrés) dans `camera_boule.lua`.
- Les touches d'avion qui servent aussi à la caméra depuis le profil avant (Z, S, flèches…) restent « appuyé, relâché ».
- Mesure du point au sol : le pas suit la hauteur au-dessus du relief au lieu de 500 m fixes, qui sautaient les crêtes étroites.
- Fermeture du poste : seul le dernier système Lua ouvert rend les toiles. Avant, l'ancien poste détruit en retard pouvait couper la caméra du nouveau.

Non repris du Tigre : réticule, canon, laser, casque, et la caméra unique. Le GlobalEye garde ses deux caméras, le suivi des pistes et le partage entre postes.

## Couper, lire
- Tout couper : fichier vide `camera_native.off` dans le dossier du mod installé (pris en compte en une seconde, même en vol).
- Après un arrêt net du jeu : un fichier témoin reste (`Saved Games/DCS/Logs/GlobalEyeCamera_boule.en_cours` ou `_avant.en_cours`) et cette caméra reste coupée, sans image. L'effacer pour réessayer. Il n'est posé que pendant les cinq premières secondes de chaque branchement ou nouveau genre d'écran.
- Journal : `Saved Games/DCS/Logs/GlobalEyeCamera.log`. Chaque étape risquée est écrite avant d'être faite : après un plantage, la dernière ligne dit où.
- Mise à jour de DCS : `version` ne correspond plus, la caméra se coupe, il n'y a plus d'image. Relancer le banc ; s'il passe, écrire la nouvelle version dans les réglages.

## Fabriquer et contrôler
```
outils\compiler_camera.cmd
"G:/DCS World/bin/luae.exe" camera/banc/essai.lua
camera\build\banc.exe "G:\DCS World\bin-mt" camera/banc/essai.lua
```
Le banc charge les DLL du jeu sans lancer DCS et fabrique une vraie toile : il contrôle la géométrie, les refus, les coupures et 1000 cycles, pas l'image.

## Risques
Plantage possible aux paliers 2 et plus ; un serveur multijoueur strict peut refuser une DLL ; coût en images par seconde inconnu (le monde est dessiné une fois de plus). L'usage de fonctions non documentées d'Eagle Dynamics est à vérifier au regard de la licence de DCS avant toute diffusion.
