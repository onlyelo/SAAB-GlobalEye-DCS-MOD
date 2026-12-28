# Retours du gros essai à deux (28/12/2026)

Liste de travail, dans l'ordre proposé. « Vu » : ce que dit le code avant toute correction.

## Lot 1 : ce qui ne marche pas (corrigé le 28/12, à vérifier en jeu)
- [x] **Commandes** : les deux pilotes agissent en même temps, même après une demande. Vu : `efm/src/dcs_entrees.h` prend la dernière valeur reçue, sans regarder de qui elle vient.
- [x] **Volant** : roulis inversé.
- [x] **Casques à deux** : le geste ne se déclenche qu'une fois sur deux, dans les deux sens, y compris chez l'hôte. Voir `Systems/corps.lua` et `Systems/reseau.lua`.
- [x] **Barres roses à l'approche** : comportement anormal. Vu : la croix magenta est le directeur de vol (`E_FD_X`, `E_FD_Y`), les losanges sont l'écart ILS (`E_LOC`, `E_GS`).
- [x] **Clavier du poste 5** : textures absentes, pas de lettres.
- [x] **Écran opérateur** : clignote ou montre un grillage selon la position de la tête.
- [x] **Lumières** : elles traversent la coque (feu ventral sur le dessus des ailes, dérive, poste de pilotage). Contrôle complet.
- [x] **APU** : trop forte, plus que les moteurs, trop présente dans le poste.
- [x] **Tête (TrackIR)** : autoriser plus de déport vers le centre et vers l'avant, pour ceux qui n'utilisent pas le zoom.

## Lot 2 : pilotage et installeur (fait le 28/12, à vérifier en jeu ; le vario part avec le nouveau poste)
- [x] **Touches** : « Compensateur (trim) » et « Aérofreins (spoilers) » partout.
- [ ] **Vario du pilote automatique** : réglable en montée et en descente. Vu : le mode VS existe, réglé par la touche de compensateur ; aucune molette ne le montre.
- [x] **Automanette et spoilers** : sortie automatique au toucher. Vu : déjà faite, manettes réduites ; à contrôler en jeu.
- [x] **Souplesse de l'empennage** et des gouvernes de profondeur, comme les ailes (`efm/src/souplesse.h`).
- [x] **Installeur** : case « missions d'essai », décochée au départ. Se mettre à jour lui-même. Vu : il propose déjà la mise à jour du mod, pas la sienne.
- [x] **Hypoxie** en altitude si la pressurisation et l'oxygène sont oubliés.
- [x] **G** : brouillage de la vue et des écrans.

## Lot 3 : postes opérateurs
- [ ] **Écrans cliquables** : essai technique d'abord. Si oui : distance et relèvement entre deux avions cliqués, par rapport au bullseye, etc. ; puis les écrans avant, écrans scindés, luminosité dans l'écran.
- [x] **Clavier arrière cliquable** : noms, touches, fréquences radio.
- [x] **Bullseye**.
- [x] **Trajectoire d'interception** la meilleure entre deux avions (poste aérien).
- [x] **Axes** pour le radar, comme pour la caméra.
- [x] **Zones dessinées dans l'éditeur de mission** : les lire et les montrer sur les cartes.

## Lot 4 : aspect
- [ ] **Pare-soleil** : enlever l'actuel, le remplacer par une vitre fumée posée à la main devant la VTH (images reçues le 28/12).
- [ ] **Tableau de bord** : trop gris, trop uniforme.
- [ ] **Lettrages et boutons** : plus grands, plus visibles, sans exagérer ; couleur qui ressort plus.
- [ ] **Usure et grain** des textures : assise des sièges, volant là où sont les mains, etc.
- [ ] **Verre** sur les écrans.
- [x] **Cage de Faraday** aux places opérateurs.
- [x] **Au sol, moteurs froids** : flammes rouges, caches des sondes, des pitots et des moteurs, cales de roues, enlevés par le menu F10 de l'équipe au sol.

## Plus tard
- [x] Animation des pieds des pilotes sur le palonnier (à voir en jeu après le nouveau poste).

## Ajouté le soir du 28/12
- [x] **Copilote (pas hôte de l'avion)** : écrans et VTH qui ralentissent. Vu : c'était notre partage, chaque aiguille n'arrivait que 1,7 fois par seconde. Les valeurs de vol passent maintenant à part, 10 fois par seconde, et sont lissées à 40 images par seconde. À vérifier à deux.
