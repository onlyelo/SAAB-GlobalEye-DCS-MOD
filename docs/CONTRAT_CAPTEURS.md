# Contrat entre capteurs (système MISSION) et consoles (système OPERATEURS)
Valeurs publiées par `Systems/mission.lua` avec `get_param_handle`, 5 fois par seconde au plus. Les consoles les lisent, ne les écrivent jamais.

## Pistes fusionnées, k = 1 à 32
| Nom | Sens |
|---|---|
| `PST_NB` | nombre de pistes vivantes |
| `PST<k>_ID` | 0 vide, 1 inconnu, 2 ami, 3 hostile, 4 neutre |
| `PST<k>_CAT` | 1 aérien, 2 navire, 3 sol |
| `PST<k>_NUM` | numéro de piste, stable tant qu'elle vit (à partir de 101) |
| `PST<k>_X`, `PST<k>_Y` | mètres vers l'est vrai et vers le nord vrai, depuis l'avion |
| `PST<k>_ALT`, `PST<k>_VIT`, `PST<k>_RTE` | pieds, nœuds, route vraie en degrés |
| `PST<k>_AGE` | secondes depuis la dernière détection |
| `PST<k>_SRC` | 1 radar principal, 2 radar ventral, 4 écoute, 8 liaison 16, 16 caméra (somme) |
| `PST<k>_NOM` | texte court : type si identifié, sinon la classe : « UNK » (avion), « SHIP », « VEHICLE », « 6 VEHICLES » (jamais un texte tout en chiffres) |
| `PST<k>_IFF` | réponse IFF : état + 10 x mode C + 100 x mode 4 + 1000 x source. État : 0 pas interrogée, 1 interrogée, 2 trop loin, 3 angle mort du radar, 4 masquée par le relief, 5 IDENT. Mode C : 0 inconnu, 1 pas de réponse, 2 répond. Mode 4 : 0 inconnu, 1 valide, 2 pas de réponse, 3 mauvaise réponse, 4 notre clé manque. Source : 1 jeu (camp seulement), 2 SRS, 3 GlobalEye, 4 nom de mission |
| `PST<k>_M12`, `PST<k>_M3` | mode 1 x 10000 + mode 2, et mode 3 ; pour chaque mode : 0 inconnu, 1 pas de réponse, sinon code + 2 |
| `PST<k>_IDENT` | 0 classe seulement, 1 type supposé d'après son radar (l'écran ajoute « ? »), 2 type certain (caméra ou Liaison 16) |

## Écoute radar, k = 1 à 12
`ESM_NB`, `ESM<k>_ETAT` (0 vide, 1 recherche, 2 poursuite, 3 tir), `ESM<k>_REL` (gisement, degrés, + à droite), `ESM<k>_NOM` (nom court : « SA-6 »), `ESM<k>_FORCE` (0 à 1), `ESM<k>_DIST` (NM estimées, 0 tant que le site n'est pas situé).

## Sites sol-air situés à l'écoute, k = 1 à 8
`SIT<k>_ETAT` (0 vide, 1 direction seule, 2 zone large, 3 position utilisable, 4 reconnu à la caméra), `SIT<k>_NOM`, `SIT<k>_ZONE` (portée du missile en NM, 0 si inconnue), `SIT<k>_X`, `SIT<k>_Z` (position estimée, m), `SIT<k>_ELL` (ellipse d'erreur à 95 %), `SIT<k>_AGE` (secondes depuis la dernière écoute), `SIT<k>_PISTE` (n° de piste ou 0).

## Zones à fouiller, k = 1 à 4
`ZSOL<k>_T` (côté du cadre en NM : 10, 5 ou 2 ; 0 rien), `ZSOL<k>_X`, `ZSOL<k>_Z` (centre du cadre, grille du jeu, m). Des véhicules arrêtés sont quelque part dedans ; le centre est décalé au hasard.

## Départ missile (contre-mesures)
`MAW_ETAT` (-1 pas donné par ce jeu, 0 arrêt, 1 veille, 2 missile), `MAW_REL` (gisement, degrés, + à droite), `MAW_DIST` (NM), `MAW_TYPE` (1 infrarouge, 2 radar). Source : message `GEM1|n|type,dist,x,z;…` de la passerelle, seulement en solo ou chez l'hôte.

## Tourelle optronique
Publié : `TUR_AZ`, `TUR_SITE` (degrés, + à droite et vers le haut), `TUR_CHAMP` (degrés), `TUR_MODE` (1 repos, 2 manuel, 3 suivi, 4 point du sol tenu), `TUR_IDENT` (0 rien, 1 à 99 identification en cours, 100 faite, -1 zoomer, -2 trop loin), `TUR_PISTE` (n° de piste ou 0), `TUR_DIST` (NM, 0 si inconnue), `TUR_LAT`, `TUR_LON` (textes).

## Liaison 16
`L16_NB` (participants, soi compris), `L16_ETAT` (0 arrêt, 1 entrée dans le réseau, 2 en réseau).

## Ordres des consoles vers les capteurs (écrits par OPERATEURS, lus par MISSION)
`ORD_TUR_AZ`, `ORD_TUR_SITE` (−1 à 1, vitesse de déplacement), `ORD_TUR_ZOOM` (compteur, + ou −), `ORD_TUR_PISTE` (n° de piste à suivre, 0 = lâcher ; écrit aussi par MISSION après un verrouillage),
`ORD_TUR_VERROU` (compteur : prendre la cible la plus proche de la croix, sinon garder le point du sol), `ORD_TUR_POINT` (compteur : viser le point `ORD_TUR_PX`, `ORD_TUR_PY`, mètres vers l'est et le nord vrais depuis l'avion),
`ORD_TUR_SUIVI` (poste dont la caméra suit la désignation radar, 0 = aucun), `ORD_TUR_LARGE` (largeur de sol voulue en mètres, 0 = champ réglé à la main), `ORD_TUR_MAIN` (1 = caméra en main : le curseur du radar suit la caméra ; propre à OPERATEURS),
`ORD_CAM` (poste qui tient la caméra, 0 = libre), `OPSi_ATT` (rang du poste i dans l'attente, 0 = ne la demande pas) : propres à OPERATEURS, seul le poste qui la tient écrit les ordres `ORD_TUR_*`,
`ORD_LAS_ARME` (0 sécurité, 1 armé), `ORD_LAS_TIR` (tir demandé), `ORD_LAS_CODE` (1111 à 1788) ; réponse de MISSION : `LAS_ETAT` (sens des valeurs : commentaire au-dessus de `laser` dans `Systems/mission.lua`). La tache est posée par la passerelle (`passerelle.eclairer`, UDP 127.0.0.1:10317),
`ORD_IFF` (compteur : interroger la piste `ORD_IFF_PISTE`), `ORD_IFF_SECT` (compteur : interroger tout ce qui est à `ORD_IFF_DEMI` degrés du relèvement vrai `ORD_IFF_AZ` ; réponse `IFF_S_REP` compteur, `IFF_S_N` pistes ou -1 radar coupé, `IFF_S_AMIS`), `ORD_IFF_COUPE` (1 : plus de cycle automatique), `ORD_ID_PISTE` + `ORD_ID` (compteur `ORD_ID_N` : classer une piste à la main),
`ORD_RADAR_MODE` (1 air, 2 mer, 3 mixte),
`ORD_SOL` (compteur : prendre une image radar du sol centrée sur `ORD_SOL_PX`, `ORD_SOL_PY`, mètres vers l'est et le nord vrais depuis l'avion, de largeur n° `ORD_SOL_L` dans `RADAR_IMAGE.largeurs`).
`ORD_SOL_MODE` (1 RBM, 2 GMT, 3 HRM), `ORD_SOL_P` (n° de portée), `ORD_SOL_AXE` (1 devant, 2 gauche, 3 droite), `ORD_SOL_W` (1 à 3, largeur du balayage), `ORD_SOL_AZ` (son milieu, degrés depuis l'axe), `SOL_PATCH` (0 éventail, 1 image carrée), `ORD_SOL_ORI` (1 nez en haut, 2 côté en haut), `ORD_SOL_FRZ` (1 = gelé) : écrits par OPERATEURS.

## Image radar du sol
Une seule image pour tout l'avion. Publié par MISSION à la prise de vue : `SOL_N` (compteur), `SOL_X`, `SOL_Z` (centre, grille du jeu), `SOL_L` (côté en mètres), `SOL_AX`, `SOL_AZ`, `SOL_ALT` (avion), `SOL_AXE` (relèvement vrai du haut de l'image), `SOL_E1` à `SOL_E40` (échos : ligne x 1000 + colonne, sur 480 ; négatif : navire), `SOL_ZONE` (compteur, change avec la zone), `SOL_COTE` (-1 à gauche, 1 à droite), `SOL_DE`, `SOL_DN` (centre depuis l'avion, mis à jour),
`SOL_ETAT` (1 prise, -1 radar coupé, -2 trop près de la route, -3 trop loin, -4 trop près). `SOL_DUREE` : secondes de calcul.
Éventail, publié seulement si un poste le regarde : `SOL_MARCHE` (1 = radar du sol en marche), `SOL_GX`, `SOL_GZ` (place de l'avion quand les véhicules ont été relevés, grille du jeu), `SOL_G1` à `SOL_G30` (véhicules qui roulent : (est + 500) x 1000 + nord + 500, en pas de 120 m depuis l'avion ; 0 = vide).
`PST_MX`, `PST_MZ` : place de l'avion quand les pistes ont été écrites ; chaque écran recalcule entre deux relevés.
Par place, jamais partagés : `EOP_SOLPX`, `EOP_SOLPZ`, `EOP_SOLPCAP` (avion au départ du passage), `EOP_SOLPOSE` (1 quand ils valent), `EOP_SOLK` (rang de l'arc de balayage).
Chaque place calcule ensuite le terrain chez elle (`EOP_SOL<ligne>` éventail, `EOP_SOI<ligne>` image, jamais partagés).

## Transpondeur et IFF
- Notre transpondeur : `Systems/transpondeur.lua` (paramètres `XPDR_*`, liste en tête du fichier). `mod/SRS/autoload.lua` le donne à SRS avec COM 1, COM 2 et l'interphone.
- Réponse des autres : `outils/passerelle/GlobalEyeIFF.lua` (posé avec la passerelle) envoie au poste `GIF1|envoi|partie|parties|id,x,z,altitude,ami,source,état,m1,m2,m3,m4,mc;...` ; le poste envoie `GIX1|état|m1|m2|m3|m4|mc` (port 10320).
- Ami = mode 4 valide (ou Liaison 16). Pas de réponse = inconnu, jamais hostile. Trois silences de suite : un ami redevient inconnu.
- Sans code connu (avions de l'ordinateur, joueurs sans SRS), le jeu ne donne que le camp : la fiche écrit « BY GAME: SIDE ONLY ». Codes d'un avion de mission : les mettre dans le nom de l'unité, écriture de LotATC, `Viper @IFF:(12)[7384]7512FR`.
- Essai : `luae outils/essai_iff.lua`.

## Passerelle : véhicules et navires de la mission
Le poste n'a pas accès aux objets du jeu. `outils/passerelle/GlobalEyePasserelle.lua`, posé dans `Saved Games\DCS\Scripts\Hooks` par `node outils/installer_passerelle.mjs` (l'enlever : `... retirer`), les envoie une fois par seconde à ce PC seulement (UDP 127.0.0.1:10318).
- Elle n'agit que dans un GlobalEye_FR, et seulement si le serveur permet d'exporter les objets. Sans elle, tout marche comme avant.
- `Systems/capteurs_passerelle.lua` reçoit, vérifie et regroupe : véhicules à moins de 400 m = une piste. Rien n'est exécuté, rien n'est dessiné dans l'image de la caméra.
- Le radar ne montre que ce qu'il pourrait voir : portée, horizon, relief, hasard (`radar_voit` dans `Systems/mission.lua`).
