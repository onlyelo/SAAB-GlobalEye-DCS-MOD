# GlobalEye France 0.3.7 (version d'essai)

1. Ferme DCS et lance `GlobalEye_Installeur.exe` : il ne télécharge que ce qui change.
2. À plusieurs, **tout le monde doit avoir cette version** : elle ne se relie pas à la 0.3.6. Relancer DCS après l'installation.

## Corrigé
- À plusieurs : DCS plantait chez le copilote ou l'opérateur dès qu'il rejoignait un avion en vol.
- Carte du relief : changer de portée ne fait plus saccader le jeu pendant de longues secondes. L'image rapide arrive d'abord, puis elle s'affine.
- Après le décollage, l'avion ne cabre plus fort en accélérant ; le compensateur agit plus vite entre 200 et 280 kt.
- Aérofreins oubliés : message `SPOILERS EXTENDED` aussi en altitude.

## Pas encore vérifié
- Tout ceci est contrôlé hors du jeu seulement, pas encore à deux dans DCS.
- Le relief 3D reste coupé (voir 0.3.4).
- Si DCS plante encore, garde `Saved Games\DCS\Logs\dcs.log` avant de relancer le jeu.

Détail complet : `CHANGELOG.md`. Projet de fans, non officiel.
