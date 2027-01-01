# Nouveautés

Les versions suivent la forme `majeure.mineure.correctif`. À plusieurs, tout le monde doit avoir la même.

## À venir

## 0.5.0 (01/01/2027, version d'essai)
- À plusieurs, tout le monde doit avoir cette version : elle ne se relie pas aux précédentes.
- Documentation : notice refaite pour la nouvelle place arrière ; le tuto de la place arrière est installé avec le mod, dans son dossier `Doc`.
- Radios dans SRS 2.5.0.1 : COM 1, COM 2, interphone par cabine et transpondeur sont de nouveau transmis. Depuis cette version de SRS, le mod ne lui donnait plus que l'interphone, pour tout l'avion. *À vérifier en jeu.*
- Postes arrière : plantage du jeu corrigé quand un émetteur était choisi sur la page ESM (relèvement et distance) ; même défaut corrigé sur la vitesse de rapprochement de la fiche de piste. *À vérifier en jeu.*
- Postes arrière : une seule carte de base pour toutes les pages. L'écoute, la caméra en fenêtre et le radar du sol s'allument par-dessus, à n'importe quel poste. Panneaux ESM, caméra et radar du sol refaits ; l'ancienne mise en page est retirée. *À vérifier en jeu.*
- Radar du sol : on vise partout jusqu'à 160 NM, sauf 4° devant et 4° derrière. Dans l'image, A et E zooment tout de suite, U et Y montrent le prochain cadre, V le prend. Plus la zone est loin, plus l'image a de grain et plus elle est longue à prendre. V marche aussi depuis SURV et LINK 16. *À vérifier en jeu.*
- Tuto de la place arrière, en PDF : tous les boutons, contrôle aérien, ELINT, caméra, radar du sol (`docs/notice/GlobalEye_tuto_arriere.pdf`).
- Postes arrière : nouvelle carte tactique sur les pages SURV, SURFACE et LINK 16. Relief, côtes, routes et villes en noir et blanc (Caucase, Syrie, golfe Persique, Afghanistan), déplacement libre à chaque poste, route de l'avion, traînées, lignes rouges vers les hostiles, étiquettes qui s'écartent. *À vérifier en jeu.*
- Postes arrière : réglages de la carte dans une barre à gauche, panneau de droite plus étroit avec la fiche de la piste, sa courbe d'altitude et la liste. Notre avion est la silhouette du GlobalEye. *À vérifier en jeu.*
- Postes arrière : la vue d'un seul côté est retirée des cartes. X remet l'avion au centre, W centre sur le curseur ou la piste. Le radar du sol garde ses côtés. *À vérifier en jeu.*
- Caméra ventrale : elle s'arrête toujours quand on lâche la touche, change de page ou de place. Une manette posée hors du centre ne la fait plus tourner. *À vérifier en jeu.*
- Caméra ventrale : lumière automatique selon la hauteur du soleil, réglage du joueur en plus (0 = AUTO). La TV est sombre la nuit, l'infrarouge reste lisible. *À vérifier en jeu.*
- Caméra ventrale : ZOOM - et ZOOM + de l'écran passent au champ suivant ; les touches gardent le zoom continu. Point visé au sol plus juste en montagne. *À vérifier en jeu.*
- Sans image, l'écran affiche NO VIDEO et la raison. *À vérifier en jeu.*

## 0.4.0 (29/12/2026, version d'essai)
- Licence : tous droits réservés, redistribution interdite. Le mod reste gratuit pour jouer. Texte dans `LICENSE`, et dans `LICENCE.txt` à côté du mod.
- L'avion s'appelle maintenant **SAAB GlobalEye** dans les listes de DCS, l'installeur et les notices. Les réglages de touches sont gardés.
- Nouvelle livrée française à motif pixel, trois gris. Cocardes, drapeau et écritures sont intacts. *À vérifier en jeu.*
- Menu principal de DCS : icône, fond, nom et image de chargement. *À vérifier en jeu.*
- Musique propre au mod dans le menu principal de DCS, quand le GlobalEye y est choisi comme thème : une intro, puis une boucle. *À vérifier en jeu.*
- Postes arrière : tous les menus sont redessinés en boutons cliquables, plus gros et plus contrastés, qui montrent leur état. Casque, interphone, radios, volumes, lumières et oxygène se règlent dans l'écran, plus besoin de trouver son poste sur les panneaux. *À vérifier en jeu.*
- Carnet et stylo pour l'équipage, mains posées à plat. *À vérifier en jeu.*
- Phares d'atterrissage : visés plus bas et plus forts, la piste s'éclaire avant le toucher. Phare de roulage du train avant plus puissant. Feux de navigation visibles de plus loin. *À vérifier en jeu.*
- VTH : la transparence se règle sur toute la course de la molette, plus seulement tout en bas. *À vérifier en jeu.*
- Caméra ventrale : la carcasse de l'avion ne sautille plus dans l'image. *À vérifier en jeu.*
- Essuie-glaces : touche par défaut, Alt gauche + W.

## 0.3.7 (29/12/2026, version d'essai)
- À plusieurs : le jeu du copilote ou d'un opérateur plantait dès qu'il rejoignait un avion en vol. L'échelle de vitesse des écrans de vol lui arrivait dans un format que DCS ne supporte pas. Cause trouvée dans un journal de plantage, reproduite et corrigée hors du jeu. *À vérifier en jeu à deux.*
- Carte du relief : changer de portée ne relit plus tout le sol. Une image rapide s'affiche d'abord, puis elle s'affine ; les portées déjà vues restent en mémoire et la portée au-dessus se prépare d'avance. Fini les longues saccades à 160 et 320 NM. *À vérifier en jeu.*
- Tangage : au départ du sol, le stabilisateur est réglé selon la masse (environ 2 à 3,5° au lieu de 4°). L'avion ne cabre plus fort en accélérant vers 200 kt, et le compensateur agit plus vite entre 200 et 280 kt. *À vérifier en jeu.*
- Message `SPOILERS EXTENDED` aussi en altitude, quand les aérofreins sont sortis avec des gaz : ils ajoutent environ 3° d'incidence. *À vérifier en jeu.*

## 0.3.6 (29/12/2026, version d'essai)
- Postes arrière : le menu ACTIONS se clique ligne par ligne, y compris par-dessus la caméra et l'image du radar, où les clics partaient dans l'image. Boutons `COM` et `ACT` ajoutés sur ces deux pages. *À vérifier en jeu.*
- Postes arrière : les lignes des menus ACTIONS et RADIOS suivent la grille des clics ; on ne déclenche plus la ligne voisine.
- Postes arrière : nommer une piste. Bouton `NAME` à côté de la piste choisie, ou `NAME TRACK` dans le menu ACTIONS : un clavier s'ouvre dans l'écran. Le nom s'affiche dans la liste et sous le symbole, pour tous les postes. *À vérifier en jeu.*
- Page EO : boutons `LASER ARM` et `FIRE` / `STOP` en haut du panneau TURRET. *À vérifier en jeu.*
- Page EO : les points de la route et les points marqués s'affichent dans l'image de la caméra, avec leur nom et leur distance. Bouton `WPT` : la caméra va au point suivant. *À vérifier en jeu.*
- Caméra et image du radar : bouton `LIST` ajouté à côté de `COM` et `ACT`. *À vérifier en jeu.*
- Caméra : boutons `MARK` (marque le point visé) et `TO MK` (la caméra va à la marque suivante). Un point désigné juste après un déplacement à la main n'est plus perdu. *À vérifier en jeu.*
- Caméra : la petite image marche aussi en couleurs. Elle montre le centre de l'image, grossi trois fois. *À vérifier en jeu.*
- Postes arrière : `SET BULLSEYE` dans le menu ACTIONS pose le bullseye pour tout l'équipage ; `MISSION BULLSEYE` remet celui de la mission. *À vérifier en jeu.*
- Contre-mesures : six programmes au lieu de quatre. `PREVENT` : un leurre toutes les deux secondes, dix fois. `CORRIDOR` : deux paillettes par seconde, douze secondes. Le bouton rotatif `PROGRAM` du pylône a maintenant six crans gravés. *À vérifier en jeu.*
- Pilote automatique : recliquer sur `V/S` le coupe, l'avion garde alors son assiette (`PITCH`), comme `FLC` et `VNAV`. *À vérifier en jeu.*
- Pilote automatique, `FLC` et `VNAV` : l'avion monte tout de suite, même s'il est plus lent que la vitesse demandée ; avant, il restait plus d'une minute en palier pour accélérer. Sans automanette et sans gaz, l'écran de vol écrit `ADD THRUST TO CLIMB`. *À vérifier en jeu.*
- Bandeau : la couronne `FT / M` de l'altitude fonctionne. Sur M, la fenêtre et la molette passent en mètres (100 m par cran) et l'écran de vol ajoute les mètres. *À vérifier en jeu.*
- Approche ILS : un deuxième point, `IF`, dans l'axe de la piste avant `FA`. À 25 NM et 6000 pieds au-dessus de la piste si l'on vient de plus loin, sinon à 15 NM et 3500 pieds. *À vérifier en jeu.*
- DEP/ARR : quand le terrain choisi est la destination du plan de vol, l'approche s'ajoute au bout de la route (`AFTER ROUTE`) ; avant, l'avion quittait sa route pour aller droit à l'approche. *À vérifier en jeu.*
- Carte de navigation : boutons `ZOOM -` et `ZOOM +`, sur l'écran du bas et dans les fenêtres MAP en hauteur. *À vérifier en jeu.*

## 0.3.5 (29/12/2026, version d'essai)
- Écrans avant : bouton `FULL` toujours visible dès qu'un écran est découpé, pour revenir à l'écran entier. Il manquait sur les deux écrans de vol, l'écran moteurs et l'écran du bas. *À vérifier en jeu.*
- Écrans avant : le cadre ne mange plus les boutons du bas ni les bords de l'image. *À vérifier en jeu.*

## 0.3.4 (29/12/2026, version d'essai)
- Relief 3D coupé pour le moment (fond de l'horizon artificiel et page TERRAIN) : des plantages sont signalés à deux depuis son arrivée, cause à confirmer. Le bouton `3D` disparaît ; la carte du relief vue de dessus reste. *À vérifier en jeu.*

## 0.3.3 (29/12/2026, version d'essai)
- Écrans avant : ils répondent enfin aux clics. Les zones étaient posées hors de portée. *À vérifier en jeu.*
- Centrales à inertie (IRS 1, 2, 3) : elles s'alignent seules dès que la batterie est sur ON. Compter deux minutes.

## 0.3.2 (29/12/2026, version d'essai)
- Nouveau poste de pilotage, refait en entier d'après l'avion réel : bandeau du pilote automatique, planche, consoles, pylône, plafond, volants, palonniers, sièges, viseurs. *À vérifier en jeu.*
- Batterie : un seul interrupteur `BATT MASTER` à trois positions (OFF, EMS, ON). Sur ON, les centrales à inertie s'alignent et l'oxygène s'ouvre.
- Démarrage : lever `ENGINE RUN` suffit, le démarreur part tout seul. *À vérifier en jeu.*
- Tirer une poignée coupe-feu vide aussi une bouteille d'extincteur.
- Plafond : les douze panneaux du fond n'existent pas sur le vrai avion, ils sont partis. Leurs fonctions sont sur les vrais boutons ; `COCKPIT DOOR` et `PAX OXYGEN` sont dans `CABIN SYSTEMS`.
- Essuie-glaces, largage carburant, feux de formation et modes des feux : au clavier, touches à assigner (catégorie Systems).
- Pilote automatique : `SPD`, `HDG`, `ALT` et `V/S` écrits devant les chiffres ; vitesse verticale à la molette.
- Viseurs à relever contre le plafond ; pare-soleil en verre fumé.
- Compas de secours qui marche sans courant, derrière sa trappe au plafond : un clic pour l'ouvrir. *À vérifier en jeu.*
- Témoin bleu `AVAIL` quand un groupe de parc est disponible.
- Poignées des fenêtres latérales : elles tournent, sans effet pour l'instant.
- Un seul pilote à la fois : l'autre demande au centre du volant, celui qui pilote accepte du même clic. *À vérifier à deux.*
- Volant : il tourne du bon côté.
- Casques à deux : le geste part à chaque clic et se voit sur les deux PC. *À vérifier à deux.*
- Croix rose d'approche stable, cachée quand aucun mode n'est choisi ; losanges de l'ILS plus grands.
- Clavier du poste 5 : lettres revenues, comme aux postes 2 à 4.
- Écrans : plus de grillage selon l'angle de vue. *À vérifier en jeu.*
- Feux extérieurs : ils n'éclairent plus l'aile, la cabine ni le poste à travers la coque.
- APU beaucoup moins forte.
- Tête plus libre vers l'avant et vers le centre.
- Charge (G) : la vue se trouble dès 2 G environ, les bords s'assombrissent, puis le noir ; au-delà de 2,3 G les écrans sautent. *À vérifier en jeu.*
- Manque d'oxygène : cabine dépressurisée sans masque, la vue baisse peu à peu. L'oxygène remet tout en ordre. *À vérifier en jeu.*
- Effets réglables ou coupables : `Cockpit/Scripts/reglages_vue.lua`.
- Empennage et gouvernes de profondeur souples, comme les ailes. *À vérifier en jeu.*
- Spoilers : message `HI SPD USE SPOILERS` quand l'automanette a déjà tout réduit et que l'avion va encore trop vite.
- Touches : cherchez « trim » ou « spoilers », les deux noms sont dans la liste.
- Écrans des opérateurs cliquables : pages, pistes, luminosité, radios.
- Écrans avant découpables d'un clic (SPLIT) : dix vues au choix, dont moteurs, carburant, électricité, plan de vol, situation aérienne et autoprotection. Luminosité (BRT), menu des pages et portée de la carte directement dans l'écran. *À vérifier en jeu.*
- Relief en 3D derrière l'horizon artificiel, au choix (bouton `3D` de l'écran de vol) ; relief vu de dessus sur la carte de navigation.
- VTH refaite, et son mode de nuit : symboles sur l'image infrarouge.
- Bruit des moteurs refait : plus de boucle audible, un son par moteur. *À écouter en jeu.*
- Trains avant et principaux détaillés, volets sur leurs rails, feux de bout d'aile refaits.
- Cartes des opérateurs assombries la nuit.
- Clavier des opérateurs cliquable, lettre par lettre. *À vérifier en jeu.*
- Cliquez une piste puis une autre (clic droit : garder la première comme référence) : distance et relèvement de l'une à l'autre, position par rapport au bullseye, cap et temps d'interception.
- Bullseye de la mission et zones dessinées dans l'éditeur, sur les cartes des opérateurs et sur la carte de navigation. Seulement les calques de votre camp et le calque commun. Touche « ` » ou clic sur ZONES pour les cacher.
- Radar des opérateurs : le curseur se conduit aussi avec les axes de la caméra.
- Copilote : horizon, VTH et bandes de vitesse et d'altitude fluides, même quand l'autre pilote héberge l'avion. *À vérifier à deux ; tout l'équipage doit réinstaller la même version.*
- Départ à froid : caches sur les sondes et les moteurs, broches de train à flamme rouge, cales aux roues. L'équipe au sol les enlève ou les remet : menu radio F8 ou F10 « Caches et cales », ou Win+Suppr et Win+Inser. Oubliés, ils se paient : vitesse à zéro, démarrage refusé, avion bloqué. Le démarrage automatique les fait enlever. *À vérifier en jeu.*
- Pieds des pilotes : sur les pédales quand les deux mains tiennent le volant, au plancher sinon. Ils suivent le palonnier et les freins. *À vérifier en jeu.*
- Hublots des opérateurs : fin grillage métallique, façon cage de Faraday. *À vérifier en jeu.*
- Installeur 1.1 : missions d'essai au choix (case décochée), et mise à jour de l'installeur lui-même.

## 0.3.1 (28/12/2026, essai privé)
- Équipage complet : un personnage à chacun des cinq postes arrière, mains à plat sur la souris.
- Planchette de vol à chaque place : un clic la pose sur le volant, sur le côté ou sur le tableau de bord ; à l'arrière, au-dessus de l'écran, sur le bureau ou sur les cuisses. *À l'essai.*
- Clic au centre du volant : demander les commandes à l'autre pilote (demande de DCS). *À l'essai, à deux joueurs.*
- Mains des pilotes : les quatre doigts tiennent la corne du volant.
- Prénoms de l'équipage : post-it aux postes arrière, plaques gravées devant.
- Boule optronique refaite, et reculée à sa vraie place ; caméra du nez replacée elle aussi. Les images partent vraiment de ces deux endroits : le jeu filmait depuis l'œil du pilote, d'où la cabine dans la VTH.
- Une seule caméra par endroit, la vraie, façon nacelle Litening : TV, infrarouge chaud en blanc, infrarouge chaud en noir. L'ancienne image miroir et la voie verte LOW LIGHT sont retirées.
- Contrastes de l'infrarouge et de la VTH refaits, de jour et de nuit.
- Molettes CAM BRT et CAM CONT à chaque pupitre arrière : lumière et contraste de la caméra. Chaque voie garde son réglage.
- Caméra de jour : toujours l'image normale en couleurs. Elle ne change plus toute seule de type toutes les 8 secondes.
- Menaces : la page autoprotection s'affiche seule quand on est verrouillé ou visé (écran du bas et poste 3), avec une flèche vers chaque menace et le conseil leurres ou paillettes.
- Contre-mesures AUTO : un nouveau missile relance le compte ; avant, plus rien ne partait après cinq programmes.
- Missions d'essai : 120 leurres et 120 paillettes à bord.
- Sites sol-air : l'écoute ne donne plus leur place d'un coup. Direction seule d'abord, puis une ellipse qui rétrécit en volant de travers ; la caméra confirme.
- Zones d'engagement des missiles sol-air en rouge, sur la page des menaces des pilotes et la page ESM du poste 3. Noms courts : SA-6, SA-10…
- Page ESM : la molette NAV règle l'échelle.
- Radar moins omniscient : trois échos avant d'afficher une piste ; 550 km au plus, pour les très gros avions ; chasseurs vers 200 à 370 km.
- Véhicules arrêtés : une zone à fouiller qui rétrécit (10, 5 puis 2 NM) au lieu d'une position exacte. La caméra (F, en zoomant) les fixe.
- Interphone par SRS : interrupteur INTERCOM des pilotes (tout l'avion ou poste de pilotage), touches AFT, CKPT, ALL et OFF aux postes arrière. SRS 2.5 au moins. *À l'essai, pas encore entendu à plusieurs.*
- Casque posé : ni écoute ni parole.
- Équipage vivant : visages, mains, café, cigare. Un clic sur la tasse (postes 3 et 4) ou le cigare (poste 5) lance le geste. *À l'essai.*

## 0.3.0 (28/12/2026, essai privé)

### Nouveau
- Installeur : installe, met à jour, répare, désinstalle, et ne télécharge que ce qui a changé.
- Contre-mesures : leurres, paillettes, brouilleur, alerte missile. *À l'essai.*
- Équipage visible aux postes arrière, corps du joueur au poste. *À l'essai à l'arrière.*
- Casque à mettre soi-même, avec son fil. *À l'essai.*
- Bruits de cabine à toutes les places. *À l'essai.*
- Page SURFACE : choix MIX, SEA ou GROUND ; image radar refaite toutes les 10 secondes.
- Panneau des feux : quatre boutons rotatifs ; feux de formation.
- Nouvelle peau de l'avion, textures du train, des moteurs et des verres.

### Limites connues
- Jeu à plusieurs dans le même avion jamais essayé entre deux PC.
- Pas d'image infrarouge, pas d'échos sur le radar météo.

## Avant
Versions d'essai privées, du 25 au 27 décembre 2026.
