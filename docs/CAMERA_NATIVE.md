# Vraie caméra de la boule (TV, puis infrarouge)
Le jeu dessine lui-même le monde vu par la boule dans une toile du poste (`Ecrans/TOILE_CAMERA`, image `mfd2`). **Jamais vue en jeu à ce jour.** Quand elle manque, l'image vient du miroir, comme avant.

**Crédit** : méthode de l'auteur du SYNTAX Typhoon, reprise avec son accord. Le code est écrit pour ce mod : aucun fichier, aucune ligne et aucun binaire du SYNTAX.

## Comment ça marche
1. `bin/GlobalEyeCamera.dll` (sources : `camera/src/`) retrouve dans le jeu déjà chargé 17 fonctions que ses DLL publient, et vérifie la version, chaque adresse et la table des affichages.
2. Elle crée trois caméras du jeu (`smCamera_Implement`, publiée par `Visualizer.dll`) et relit position et champ pour s'assurer qu'elles obéissent.
3. Elle donne à la toile une copie de sa table de fonctions, avec deux réponses à nous : où est la caméra, et quel genre d'écran c'est. À l'arrêt, la table d'origine est remise. Aucun fichier ni code du jeu n'est modifié.
4. `Systems/camera_native.lua` passe la visée dans les axes du monde ; la DLL la lisse à chaque image et part de la place du poste donnée par le jeu.

Différence avec la méthode d'origine : la nacelle Litening n'est pas créée. Essayée au banc, elle ne fait que remplir la même caméra, avec des champs fixes ; la caméra seule donne le zoom continu (0,2 à 60 degrés) et le roulis.

## Paliers (`Cockpit/Scripts/reglages_camera_native.lua`, `palier`)
| Palier | Effet | Bon signe dans le journal |
|---|---|---|
| 0 | rien | |
| **1 (départ)** | vérifications seules | `palier 1 : vérifications bonnes, toile mfd2 trouvée` |
| 2 | caméra créée, rien de branché | `caméra du jeu créée`, puis `place du poste : part de…` |
| 3 | image TV | `active : image demandée par le jeu` |
| 4 | infrarouge « chaud en blanc » en plus | `genre d'écran 7` |

**Ce qui manque** : la valeur « TV » du genre d'écran n'est publiée nulle part. Avec `ecran_tv = 0`, le palier 3 montre les genres 1 à 6, 8 secondes chacun, avec leur numéro en haut à droite. Noter celui qui donne une image normale, l'écrire dans `ecran_tv`, puis passer au palier 4. « Chaud en noir » reste refusé tant que `ecran_ir_noir` vaut 0.

## Couper, lire
- Tout couper : fichier vide `camera_native.off` dans le dossier du mod installé (pris en compte en une seconde, même en vol).
- Journal : `Saved Games/DCS/Logs/GlobalEyeCamera.log`. Chaque étape risquée est écrite avant d'être faite : après un plantage, la dernière ligne dit où.
- Mise à jour de DCS : `version` ne correspond plus, la caméra se coupe et le miroir reprend. Relancer le banc ; s'il passe, écrire la nouvelle version dans les réglages.

## Fabriquer et contrôler
```
outils\compiler_camera.cmd
"G:/DCS World/bin/luae.exe" camera/banc/essai.lua
camera\build\banc.exe "G:\DCS World\bin-mt" camera/banc/essai.lua
```
Le banc charge les DLL du jeu sans lancer DCS et fabrique une vraie toile : il contrôle la géométrie, les refus, les coupures et 1000 cycles, pas l'image.

## Risques
Plantage possible aux paliers 2 et plus ; un serveur multijoueur strict peut refuser une DLL ; coût en images par seconde inconnu (le monde est dessiné une fois de plus). L'usage de fonctions non documentées d'Eagle Dynamics est à vérifier au regard de la licence de DCS avant toute diffusion.
