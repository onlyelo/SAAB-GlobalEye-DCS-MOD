# GlobalEye France 0.3.6 (version d'essai)

1. Ferme DCS et lance `GlobalEye_Installeur.exe` : il ne télécharge que ce qui change.
2. À plusieurs, **tout le monde doit avoir cette version** : elle ne se relie pas à la 0.3.5. Relancer DCS après l'installation.

## Postes arrière
- Le menu ACTIONS se clique ligne par ligne, y compris par-dessus la caméra et l'image du radar.
- Nommer une piste : bouton `NAME`, un clavier s'ouvre dans l'écran.
- Caméra : boutons `LASER ARM` et `FIRE`, points de la route dans l'image, `MARK` et `TO MK` pour poser une marque et y aller.
- Caméra : la petite image marche aussi en couleurs (centre de l'image, grossi trois fois).
- `SET BULLSEYE` dans le menu ACTIONS, pour tout l'équipage.

## Pilotes
- Approche ILS : un point de plus dans l'axe, `IF`, à 25 ou 15 NM. Si le terrain est la destination du plan de vol, l'approche se met au bout de la route.
- `FLC` et `VNAV` montent tout de suite. Sans gaz, l'écran de vol écrit `ADD THRUST TO CLIMB`.
- Recliquer sur `V/S` le coupe. La couronne `FT / M` de l'altitude fonctionne.
- Contre-mesures : six programmes de largage au bouton `PROGRAM`.
- Carte de navigation : boutons `ZOOM -` et `ZOOM +`.

## Pas encore vérifié
- Tout ceci est contrôlé hors du jeu seulement.
- Les altitudes de l'approche ILS sont comptées depuis la piste : elles ne tiennent pas compte du relief autour.
- La notice PDF ne décrit pas encore ces nouveautés.
- Le relief 3D reste coupé (voir 0.3.4) : la cause des plantages à deux n'est pas confirmée. Si DCS plante, garde `Saved Games\DCS\Logs\dcs.log` avant de relancer le jeu.

Détail complet : `CHANGELOG.md`. Projet de fans, non officiel.
