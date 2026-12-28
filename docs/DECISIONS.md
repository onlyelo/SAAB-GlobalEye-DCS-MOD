# Décisions de Luke

## 25/12/2026 : systèmes de bord
- Systèmes complets : démarrage à froid bouton par bouton, pannes avec conséquences, et une touche de démarrage automatique.
- Pilotage comme le vrai Global 6500 : commandes classiques avec compensateur, le pilote automatique tient l'avion (pas de tenue d'assiette manche lâché).
- Équipage à plusieurs dès le début : 7 places (2 pilotes, 5 opérateurs), partage réseau traité avant la plupart des systèmes.
- Écrans, VTH et étiquettes d'écran : tout en anglais.
- VTH : d’abord une base qui fonctionne (symboles de vol sur verre transparent). Le verre tout vert avec relief en lignes (`docs/references/vth_cible.webp`) est un mode de vol de nuit, à ajouter plus tard. Verre large tenu par le haut et la droite.
- Boutons : au minimum tout ce qui permet de voler (train, volets, freins, moteurs), puis chaque bouton relié à sa fonction.

## Nuit du 24 au 25/12/2026 (accords donnés par Luke avant de dormir)
- DCS peut être lancé et fermé librement (missions GLOBALEYE_ESSAI seulement) ; manettes débranchées.
- Partage réseau entre joueurs : à écrire dans le mod, **coupé par défaut**, essayé seulement à l'intérieur du PC.
- Modèle 3D du poste : ajout des consoles arrière et verre de VTH élargi autorisés, **avec sauvegarde du .blend avant**.
- Priorité si le temps manque : le vol à l'avant, les postes arrière ensuite.
- Unités : pieds, nœuds, kg, hPa.
- Bulles d'aide des boutons et noms de touches : **en français** (seuls écrans et VTH sont en anglais).
- Agents en parallèle : 2 ou 3 maximum, sur des morceaux séparés.
- Dépôt git local créé, jamais envoyé en ligne ; gros fichiers (Blender, textures, EDM) non suivis.

## 25/12/2026, journée : finir le cockpit
- VTH 3D : verre large 34 x 19 cm, coins très arrondis, bas bombé, **sans cadre** ; un bras noir par le haut et la droite, repliable ; côté pilote seulement. Pas de sauvegarde de l'ancienne.
- **Inscriptions en anglais partout** (gravures, touches, tablettes, afficheurs). Bulles d'aide et noms de touches restent en français.
- Rétroéclairage des boutons et inscriptions, réglable par zone avec les molettes du poste, éteint sans courant.
- Piste synthétique dans la VTH, avec les vraies pistes de la carte.
- Hauteur du siège du pilote réglable.
- **Optronique, règle de Luke** : la boule SOUS l'avion sert seulement aux postes arrière et se voit seulement dans leurs écrans ; l'optique du nez sert seulement à la VTH. Pas de miroirs pour la boule. Pas de vue plein écran.
- Caméra infrarouge avant (capteur noir sous le pare-brise) dans la VTH : voulue, à prouver en jeu.

## Équipage : ce qui est établi
- 7 sièges déclarables (le CH-47F en a 6). DCS partage la position et les arguments extérieurs, pas les boutons ni les écrans d'un mod.
- Règle : le siège 1 calcule tout (paramètre `INVITE` = 0, il vaut 1 aux autres places) ; les invités envoient leurs clics et reçoivent l'état.
- Siège : commande 1602 (valeur = numéro du siège) ; demander les commandes : 1672 (jeu). Chez nous un seul pilote à la fois, choisi par `QUI_PILOTE` (Luke, 28/12/2026).
