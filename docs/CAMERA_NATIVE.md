# Vraies caméras du jeu : la boule et la VTH
**Deux caméras séparées**, une seule calculée à la fois sur chaque PC, selon la place occupée :
| Caméra | Où | Visée | Image | Toile |
|---|---|---|---|---|
| Boule ventrale | page EO TURRET des postes arrière | mobile, avec zoom | TV, infrarouge | `TOILE_CAMERA`, `mfd2` |
| Avant | VTH du pilote ou du copilote | fixe, dans l'axe du nez | infrarouge | `TOILE_AVANT`, `mfd1` |

Chacune a ses réglages, ses pannes et son miroir de secours. Revenir à l'ancienne image : `native = false` dans `camera_boule.lua` (boule) ou `camera_avant.lua` (VTH). Rien de l'ancienne méthode n'a été retiré.

Le jeu dessine lui-même le monde vu par la boule dans une toile du poste (`Ecrans/TOILE_CAMERA`, image `mfd2`). Vue en jeu le 28/12/2026, au sol et à 220 m/s, comme celle de la VTH. Quand elle manque, l'image vient du miroir, comme avant.

**Crédit** : méthode de l'auteur du SYNTAX Typhoon, reprise avec son accord. Le code est écrit pour ce mod : aucun fichier, aucune ligne et aucun binaire du SYNTAX.

## Comment ça marche
1. `bin/GlobalEyeCamera.dll` (sources : `camera/src/`) retrouve dans le jeu déjà chargé 19 fonctions que ses DLL publient, et vérifie la version, chaque adresse et la table des affichages.
2. Elle crée trois caméras du jeu (`smCamera_Implement`, publiée par `Visualizer.dll`) et relit position et champ pour s'assurer qu'elles obéissent.
3. Elle donne à la toile une copie de sa table de fonctions, avec trois réponses à nous : la caméra (direction et champ), le point du monde d'où elle filme (`get_camera_point`), et le genre d'écran. À l'arrêt, la table d'origine est remise. Aucun fichier ni code du jeu n'est modifié.
4. `Systems/camera_native.lua` passe la visée dans les axes du monde ; la DLL la lisse à chaque image et part de la place du poste donnée par le jeu.

Différence avec la méthode d'origine : la nacelle Litening n'est pas créée. Essayée au banc, elle ne fait que remplir la même caméra, avec des champs fixes ; la caméra seule donne le zoom continu (0,2 à 60 degrés) et le roulis.

## Paliers (`Cockpit/Scripts/reglages_camera_native.lua`, `palier`)
| Palier | Effet | Bon signe dans le journal |
|---|---|---|
| 0 | rien | |
| 1 | vérifications seules | `palier 1 : vérifications bonnes, toile mfd2 trouvée` |
| 2 | caméra créée, rien de branché | `caméra du jeu créée`, puis `place du poste : part de…` |
| 3 | image TV | `active : image demandée par le jeu` |
| **4 (départ)** | infrarouge « chaud en blanc » en plus | `genre d'écran 7` |

L'infrarouge ne demande pas de connaître la valeur « TV » : la VTH démarre directement dessus.

**Genre « TV »** : 1, trouvé en jeu le 28/12/2026 (image normale en couleurs ; 3 est noir, 4 montre un quadrillage de carte). Avec `ecran_tv = 0`, la page EO TURRET en DAY TV montre les genres 1 à 6, 8 secondes chacun : utile seulement si une mise à jour du jeu change ce numéro. « Chaud en noir » reste refusé tant que `ecran_ir_noir` vaut 0.

Seulement avec `ecran_tv = 0` : touche Alt droite + N ou action `TV PICTURE TYPE` du menu ACTIONS. Le premier appui garde le genre affiché, les suivants passent au numéro d'après (`TUR_GENRE`, partagé ; 0 = chacun son tour).

## Où sont les caméras
Places dans `mod/Cockpit/Scripts/reglages_camera_native.lua`, égales à celles du modèle :
- Boule : 10,12 m en avant, 1,644 m plus bas, au centre (`EO_AZIMUT`, `scripts/blender/245_boule_optronique.py`). Reculée de 38 cm d'après les photos.
- VTH : 13,43 m en avant, 0,09 m plus haut, au centre, dans l'optique noire du nez (`EVS_VITRE`, `scripts/blender/244_camera_du_nez.py`). Elle était à l'œil du pilote : près du sol, l'image paraît maintenant un peu plus basse que le paysage. Les anciennes valeurs sont en commentaire dans le fichier.

- Sans la réponse `get_camera_point`, le jeu prend direction et champ mais filme depuis l'œil du pilote : c'est ce qui montrait l'intérieur de la cabine dans la VTH jusqu'au 28/12/2026. Preuve : place mise 50 m plus haut, l'image n'a bougé qu'avec cette réponse.
- La place donnée par le jeu a une image de retard (1,3 m à 220 m/s). `avance = 1` la rattrape ; à 0, le nez de l'avion revient en bas de la VTH.
- Devant la boule, l'avion lui-même va jusqu'à 4,3 m (antenne, dessous du nez) : en vol, rien n'est dessiné avant 4,5 m (`proche`). Roues au sol, 0,7 m (`proche_sol`) : la piste est juste sous la boule, on voit donc aussi l'antenne et la jambe avant.

## Le miroir ne sert plus qu'en panne
Le miroir filme depuis un point fictif, jusqu'à 380 m derrière l'avion : son image ne se superpose pas à celle de la vraie caméra. Depuis le 28/12/2026 il ne s'allume que si la vraie caméra est absente, coupée, refusée, ou muette plus de 4 secondes (`Systems/boule.lua`).
- LOW LIGHT : même image TV, amplifiée en vert par la page (image 6 de `camera_boule.lua`).
- Petite image : l'autre teinte de la même caméra (`MB_PETIT`). Une seule caméra par poste, donc rien à côté de l'infrarouge.
- Pendant le démarrage : `CAMERA STARTING`, sans miroir. Pareil dans la VTH (`MB_AVANT_IMAGE` = 2).

## Lumière et contraste
- Molettes CAM BRT et CAM CONT de chaque pupitre, touches et menu règlent les mêmes valeurs partagées (`TUR_LUM` -3 à 3, `TUR_CONTRASTE` 1 à 6), par demi-crans pour les molettes. Les dix molettes suivent le réglage en cours ; elles n'agissent que si la caméra est libre ou au poste.
- Chaque voie garde son propre réglage.

## Couper, lire
- Tout couper : fichier vide `camera_native.off` dans le dossier du mod installé (pris en compte en une seconde, même en vol).
- Après un arrêt net du jeu : un fichier témoin reste (`Saved Games/DCS/Logs/GlobalEyeCamera_boule.en_cours` ou `_avant.en_cours`) et cette caméra reste coupée, miroir à la place. L'effacer pour réessayer. Il n'est posé que pendant les cinq premières secondes de chaque branchement ou nouveau genre d'écran.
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
