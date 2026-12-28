# Boutons du poste : ce qu'ils font vraiment

Écrit par `node outils/essai/audit_boutons.mjs` le 26/12/2026. Ne pas modifier à la main. 705 commandes essayées une par une, hors du jeu, dans toutes leurs positions.

- **A. Réel** : change le vol, l'énergie, un capteur, une radio ou un ordre de DCS, l'éclairage, une page ou une information utile.
- **B. Indicateur** : ne change qu'un texte, un voyant ou une alerte ; rien derrière.
- **C. Mobilier** : bouge, et c'est tout.
- **D. Sans effet** : à réparer.

## Totaux

| Système | A | B | C | D | Total |
|---|---:|---:|---:|---:|---:|
| NAVIGATION | 19 | 3 |  | 1 | 23 |
| ECRANS | 155 |  |  |  | 155 |
| TRAIN | 6 |  |  |  | 6 |
| ECLAIRAGE | 12 | 4 |  |  | 16 |
| RADIO | 30 | 41 |  |  | 71 |
| PILOTE_AUTO | 26 |  |  |  | 26 |
| ALARMES | 4 | 2 |  |  | 6 |
| MOTEURS | 11 | 1 |  |  | 12 |
| COMMANDES_VOL | 17 | 1 | 2 |  | 20 |
| AIR | 20 | 2 | 1 |  | 23 |
| CABINE | 1 | 7 | 17 |  | 25 |
| ELECTRIQUE | 16 |  |  |  | 16 |
| HYDRAULIQUE | 6 |  | 1 |  | 7 |
| MISSION | 5 |  |  |  | 5 |
| FEUX_EXT | 9 |  |  |  | 9 |
| DEGIVRAGE | 8 | 2 |  |  | 10 |
| FEU | 4 | 1 |  |  | 5 |
| CARBURANT | 4 |  | 1 |  | 5 |
| OPERATEURS | 120 | 145 |  |  | 265 |
| **Total** | **473** | **209** | **22** | **1** | **705** |

## D. Sans effet

| Système | Commandes | Cause | Correction conseillée |
|---|---|---|---|
| NAVIGATION | `GPWS_VOLETS` | Aucun effet mesuré. | À étudier. |

## B. Indicateurs

| Système | Commandes | Ce qui se passe |
|---|---|---|
| NAVIGATION | `RADAR_METEO_SITE`, `RADAR_METEO_GAIN`, `RADAR_METEO_MODE` | Radar météo : réglages affichés, aucune image de pluie. |
| ECLAIRAGE | `SIGNE_CEINTURE`, `SIGNE_FUMEE`, `ISSUES_SECOURS` | Signaux passagers et issues de secours : ligne sur la liste d'alertes. |
| ECLAIRAGE | `ESSAI_LAMPES` | Boutons d'essai : ils allument les voyants ou font parler la voix, c'est leur rôle. |
| RADIO | `AUDIO_G/D_03`, `AUDIO_G/D_05`, `AUDIO_G/D_06`, `AUDIO_G/D_07`, `AUDIO_G/D_08`, `AUDIO_G/D_09`, `AUDIO_G/D_10`, `AUDIO_G/D_11`, `AUDIO_G/D_12` | Écoute de VHF 3, HF, SATCOM, interphone, NAV, DME, MKR, ADF : le voyant du bouton change, aucun son derrière. |
| RADIO | `AUDIO_G/D_17`, `AUDIO_G/D_19`, `AUDIO_G/D_20`, `AUDIO_G/D_21` | Émission sur VHF 3, HF, SATCOM, cabine : la sélection s'affiche et coupe l'émission sur COM 1 et COM 2, mais rien ne part. |
| RADIO | `LAT_G/D_MICRO_MASQUE`, `LAT_G/D_HAUT_PARLEUR`, `AUDIO_G/D_13`, `AUDIO_G/D_14` | Haut-parleur et micro du masque : mots SPKR et MASK à l'écran. |
| RADIO | `RADIO_G/D_ATC`, `RADIO_G/D_ATC2`, `TCAS` | Transpondeur et TCAS : page, code et mode ; transmis aux autres joueurs par SRS (mod/SRS/autoload.lua), ATC2 : modes militaires. |
| RADIO | `APPEL_CABINE` | Appel de la cabine : carillon et voyant ; personne ne répond. |
| RADIO | `SATCOM_VOL` | Volume SATCOM : barre à l'écran RADIOS ; DCS n'a pas de SATCOM. |
| ALARMES | `ESSAI_ALARMES`, `ESSAI_GPWS` | Boutons d'essai : ils allument les voyants ou font parler la voix, c'est leur rôle. |
| MOTEURS | `ESSAI_FUITE` | Boutons d'essai : ils allument les voyants ou font parler la voix, c'est leur rôle. |
| COMMANDES_VOL | `ESSAI_DECROCHAGE` | Boutons d'essai : ils allument les voyants ou font parler la voix, c'est leur rôle. |
| AIR | `OXYGENE_PASSAGERS`, `MASQUES_LARGAGE` | Masques et oxygène des passagers : alerte et réserve affichées. |
| CABINE | `ELT`, `BALISE_SECOURS` | Balises de détresse : alerte à l'écran, aucun signal dans DCS. |
| CABINE | `ENREGISTREUR`, `CVR_ESSAI`, `CVR_EFFACER` | Enregistreurs : voyants, minutes et repères comptés ; rien n'est enregistré. |
| CABINE | `PORTE_POSTE_VERROU`, `PORTE_POSTE_APPEL` | Porte du poste : état affiché, la porte ne bouge pas. |
| DEGIVRAGE | `ESSUIE_GLACE_G`, `ESSUIE_GLACE_D` | Essuie-glaces : les balais battent (lent, rapide) et dégagent les gouttes du pare-brise. |
| FEU | `ESSAI_FEU` | Boutons d'essai : ils allument les voyants ou font parler la voix, c'est leur rôle. |
| OPERATEURS | `OP1 à 5_AUD_ESSAI` | Essai des voyants du poste de mission. |
| OPERATEURS | `OP1 à 5_AUD_VHF1`, `OP1 à 5_AUD_VHF2`, `OP1 à 5_AUD_VHF3`, `OP1 à 5_AUD_UHF1`, `OP1 à 5_AUD_UHF2`, `OP1 à 5_AUD_HF`, `OP1 à 5_AUD_L16`, `OP1 à 5_AUD_SATCOM`, `OP1 à 5_AUD_INT1`, `OP1 à 5_AUD_INT2`, `OP1 à 5_AUD_CABINE`, `OP1 à 5_AUD_PILOTE` | Choix des écoutes du poste de mission : seul le voyant du bouton change. |
| OPERATEURS | `OP1 à 5_AUD_ECOUTE`, `OP1 à 5_AUD_EMISSION`, `OP1 à 5_AUD_VEILLE` | Mode audio du poste : texte et barre de niveau, pas de voix transmise. |
| OPERATEURS | `OP1 à 5_INT_L1`, `OP1 à 5_INT_L2`, `OP1 à 5_INT_L3`, `OP1 à 5_INT_L4` | Interphone, gravées AFT, CKPT, ALL, OFF : à qui le poste parle. Voix transmise par SRS. |
| RADIO | `LAT_G_INTERCOM`, `LAT_D_INTERCOM` | Interphone des pilotes : ALL (tout l'avion) ou COCKPIT (pilotes seulement). Voix transmise par SRS. |
| OPERATEURS | `OP1 à 5_RAD_VOL`, `OP1 à 5_RAD_SQL`, `OP1 à 5_INT_VOL`, `OP1 à 5_INT_MICRO`, `OP1 à 5_INT_SONNERIE`, `OP1 à 5_AUD_VOL`, `OP1 à 5_AUD_SQL`, `OP1 à 5_HAUT_VOL` | Volumes et silencieux du poste : barres à l'écran, aucun son réglé. |
| OPERATEURS | `OP1 à 5_OXYGENE` | Oxygène du poste de mission : texte à l'écran. |

## C. Mobilier

| Système | Commandes | |
|---|---|---|
| COMMANDES_VOL | `STAB_COUPURE_G_CACHE`, `STAB_COUPURE_D_CACHE` | Caches de sécurité : ils se soulèvent. |
| AIR | `MASQUES_LARGAGE_CACHE` | Caches de sécurité : ils se soulèvent. |
| CABINE | `BALISE_SECOURS_CACHE` | Caches de sécurité : ils se soulèvent. |
| CABINE | `ACCOUDOIR_G_G`, `ACCOUDOIR_G_D`, `ACCOUDOIR_D_G`, `ACCOUDOIR_D_D` | Accoudoirs. |
| CABINE | `PARE_SOLEIL_G`, `PARE_SOLEIL_D` | Pare-soleil. |
| CABINE | `TABLETTE_1`, `TABLETTE_2`, `TABLETTE_3`, `TABLETTE_4`, `TABLETTE_5` | Tablettes des postes de mission. |
| CABINE | `FAUTEUIL_1`, `FAUTEUIL_2`, `FAUTEUIL_3`, `FAUTEUIL_4`, `FAUTEUIL_5` | Fauteuils des postes de mission. |
| HYDRAULIQUE | `HYD_COUPURE_CACHE` | Caches de sécurité : ils se soulèvent. |
| CARBURANT | `LARGAGE_CARB_CACHE` | Caches de sécurité : ils se soulèvent. |

## A. Réels, par système

| Système | Nombre | Quoi | Vol ou énergie | Radio ou ordre DCS | Son ou message | Écran | Lampes |
|---|---:|---|---:|---:|---:|---:|---:|
| NAVIGATION | 19 | calage altimétrique, minima, instrument de secours, centrales, voix GPWS |  |  | 5 | 18 | 3 |
| ECRANS | 155 | pages, menus, curseurs, clavier FMS, écrans de secours |  |  |  | 154 | 1 |
| TRAIN | 6 | train, freins, freinage automatique, roulette de nez | 5 |  | 3 | 5 | 5 |
| ECLAIRAGE | 12 | lampes et rétroéclairage du poste |  |  |  | 7 | 8 |
| RADIO | 30 | COM 1 et COM 2 du jeu, NAV, appel de la mission |  | 19 | 2 | 21 |  |
| PILOTE_AUTO | 26 | pilote auto, automanette, directeurs de vol, consignes | 14 |  | 2 | 26 | 14 |
| ALARMES | 4 | acquittement des alarmes |  |  |  | 2 | 4 |
| MOTEURS | 11 | manettes, inverseurs, démarrage, APU | 11 |  | 4 | 11 | 10 |
| COMMANDES_VOL | 17 | volets, aérofreins, compensateurs, coupures, alternat | 11 | 2 | 10 | 17 | 13 |
| AIR | 20 | prélèvements d'air, pressurisation, températures, masques | 19 |  |  | 20 |  |
| CABINE | 1 | compte rendu de vol imprimé |  |  | 1 |  |  |
| ELECTRIQUE | 16 | générateurs, batteries, barres, éolienne | 16 | 5 | 2 | 16 | 7 |
| HYDRAULIQUE | 6 | pompes et coupure | 6 |  |  | 6 |  |
| MISSION | 5 | radar, optronique, liaison 16, autoprotection |  |  |  | 5 |  |
| FEUX_EXT | 9 | feux et phares extérieurs | 9 |  |  |  |  |
| DEGIVRAGE | 8 | ailes, pare-brise, sondes | 5 |  |  | 7 |  |
| FEU | 4 | extincteurs | 4 |  | 2 | 4 | 3 |
| CARBURANT | 4 | pompes, transfert, vidange en vol | 4 |  | 2 | 4 | 3 |
| OPERATEURS | 120 | pages, pistes, choix radio, caméra, alerte, appel, lampes, alimentation |  | 10 | 10 | 105 | 75 |

Les colonnes de droite comptent les commandes où cet effet a été mesuré ; une commande peut en avoir plusieurs.

## Souris et modèle 3D

- Commandes sans élément cliquable : aucune.
- Éléments sans point cliquable dans le modèle : aucun. Élément envoyé au mauvais système : `?`.
- Commandes qui marchent mais dont le bouton ne bouge pas (argument absent du modèle) : `OP1 à 5_RAD_CANAL_APPUI`, `?`, `PA_CRS1_APPUI`, `PA_ALT_APPUI`, `BARO_D_APPUI`, `PA_SPD_APPUI`, `PA_CRS2_APPUI`, `RADIO_G/D_FREQ_APPUI`, `SECOURS_REGLAGE_APPUI`, `MINIMA_D_APPUI`, `MINIMA_G_APPUI`, `PA_HDG_APPUI`, `BARO_G_APPUI`.
- Voyants et lampes déclarés mais absents du modèle, donc jamais allumés : `LUM_LAT_G_ECLAIRAGE_PLANCHE`, `LUM_LAT_G_ECLAIRAGE_ECRANS`, `LUM_LAT_D_ECLAIRAGE_PLANCHE`, `LUM_LAT_D_ECLAIRAGE_ECRANS`, `LUM_ECLAIRAGE_PYLONE`, `LUM_ECLAIRAGE_PLAFOND`, `LUM_OP1_RAD_LUM`, `LUM_OP1_INT_LUM`, `LUM_OP1_AUD_ECLAIR`, `LUM_OP1_LUM_ECRAN`, `LUM_OP2_RAD_LUM`, `LUM_OP2_INT_LUM`, `LUM_OP2_AUD_ECLAIR`, `LUM_OP2_LUM_ECRAN`, `LUM_OP3_RAD_LUM`, `LUM_OP3_INT_LUM`, `LUM_OP3_AUD_ECLAIR`, `LUM_OP3_LUM_ECRAN`, `LUM_OP4_RAD_LUM`, `LUM_OP4_INT_LUM`, `LUM_OP4_AUD_ECLAIR`, `LUM_OP4_LUM_ECRAN`, `LUM_OP5_RAD_LUM`, `LUM_OP5_INT_LUM`, `LUM_OP5_AUD_ECLAIR`, `LUM_OP5_LUM_ECRAN`, `ALIM_OP1`, `ALIM_OP2`, `ALIM_OP3`, `ALIM_OP4`, `ALIM_OP5`, `LAMPE_PA_FLC`, `LAMPE_PA_VNAV`, `LAMPE_PA_FD1`, `LAMPE_PA_AP`, `LAMPE_PA_YD`, `LAMPE_PA_AT`, `LAMPE_PA_HDG_SEL`, `LAMPE_PA_NAV`, `LAMPE_PA_APPR`, `LAMPE_PA_VS`, `LAMPE_PA_ALT_HOLD`, `LAMPE_PA_SPD_MAN`, `LAMPE_PA_BANK`, `LAMPE_PA_FD2`.

## Ce que cet essai ne prouve pas

- Il tourne hors de DCS : les fonctions du jeu (radios, sons, ordres) sont imitées. On sait que l'ordre part, pas que DCS y répond.
- Le rendu n'est pas vu : une valeur lue par une page compte comme affichée ; un argument trouvé dans le modèle compte comme animé.
- Les commandes conditionnelles sont essayées dans une situation préparée (tableau CONTEXTES de l'outil), un seul joueur à bord. Le multijoueur n'est pas couvert. Très rarement un essai isolé donne un faux écart sur les pistes radar : l'outil le signale, relancer la commande suffit.
- Le classement en B, C et les causes de D sont un jugement écrit dans l'outil ; l'outil signale les contradictions avec les mesures.
