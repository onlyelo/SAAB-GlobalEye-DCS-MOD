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
| `PST<k>_SRC` | 1 radar principal, 2 radar ventral, 4 écoute, 8 liaison 16 (somme) |
| `PST<k>_NOM` | texte court : type si identifié, sinon « UNK » (jamais un texte tout en chiffres) |

## Écoute radar, k = 1 à 12
`ESM_NB`, `ESM<k>_ETAT` (0 vide, 1 recherche, 2 poursuite, 3 tir), `ESM<k>_REL` (gisement, degrés, + à droite), `ESM<k>_NOM` (texte), `ESM<k>_FORCE` (0 à 1).

## Tourelle optronique
Publié : `TUR_AZ`, `TUR_SITE` (degrés, + à droite et vers le haut), `TUR_CHAMP` (degrés), `TUR_MODE` (1 repos, 2 manuel, 3 suivi), `TUR_PISTE` (n° de piste ou 0), `TUR_DIST` (NM, 0 si inconnue), `TUR_LAT`, `TUR_LON` (textes).

## Liaison 16
`L16_NB` (participants, soi compris), `L16_ETAT` (0 arrêt, 1 entrée dans le réseau, 2 en réseau).

## Ordres des consoles vers les capteurs (écrits par OPERATEURS, lus par MISSION)
`ORD_TUR_AZ`, `ORD_TUR_SITE` (−1 à 1, vitesse de déplacement), `ORD_TUR_ZOOM` (compteur, + ou −), `ORD_TUR_PISTE` (n° de piste à suivre, 0 = lâcher),
`ORD_IFF` (compteur : interroger la piste `ORD_IFF_PISTE`), `ORD_ID_PISTE` + `ORD_ID` (compteur `ORD_ID_N` : classer une piste à la main),
`ORD_RADAR_MODE` (1 air, 2 mer, 3 mixte).
