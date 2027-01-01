# Systèmes embarqués : ce que font les autres avions DCS, et notre plan

Lecture seule de `G:\DCS World` faite le 24/12/2026 (FA-18C, F-16C, AH-64D, A-10C II, JF-17, M-2000C, OH-58D, AJS37). On s'inspire de l'organisation, on ne recopie pas le code.

## Ce que tous ont en commun
- `device_init.lua` déclare deux listes : `creators` (les systèmes) et `indicators` (les écrans).
- Un écran = un type d'afficheur, un fichier `init.lua` (ses pages), le système qui le nourrit, et trois repères du modèle 3D (centre, bas, droite) qui donnent sa place et sa taille.
- Une page = des traits, textes et symboles posés en Lua, bougés par des « contrôleurs » qui lisent des valeurs.

| Avion | Systèmes | Écrans |
|---|---|---|
| FA-18C | 69 | 16 |
| F-16C | 65 | 26 |
| AH-64D | 87 | 28 |
| A-10C II | 75 | 20 |
| JF-17 | 46 | 16 |
| M-2000C | 46 | 20 |

(Nombre de lignes de déclaration, ordre de grandeur.)

## Ce qu'on ne peut pas lire
Le calcul (radar, navigation, calculateurs) est dans la DLL de chaque avion, compilée : seules la déclaration et une partie des pages sont lisibles. Presque aucun n'utilise de système en Lua (AJS37 : 9 lignes ; JF-17 et OH-58D : 1).

## Notre architecture
1. **Écrans** : `ccIndicator`, l'afficheur générique, avec nos pages Lua. 21 sont déclarés, avec leurs repères, tous reliés à de vraies valeurs.
2. **Systèmes** : `avLuaDevice`, 19 déclarés. Ils reçoivent les 678 commandes et rangent leurs valeurs dans des paramètres (`CDE_*`, `LAMPE_*`, `PAGE_OP*`…).
3. **EFM (C++)** : lit et écrit les mêmes paramètres par `ed_cockpit_get_parameter_handle` et `ed_cockpit_update_parameter_with_number` (`G:\DCS World\API\include\Cockpit\ccParametersAPI.h`). Le modèle de vol et le calcul lourd s'y branchent sans refaire les écrans.

## Les 30 systèmes
« Relié » : déjà déclaré dans `devices.lua`, il reçoit ses boutons ; son calcul reste à écrire. Source : `outils/ecrans/systemes.mjs`.

### Vol et navigation
| Système | Déclaré | Rôle | Dans DCS | Chantier |
|---|---|---|---|---|
| Centrales air et inertie | à ajouter | Vitesses, altitude, cap, position, vent | get_base_data() en Lua | 1. Navigation |
| Gestion de vol (FMS) | `NAVIGATION` | Route, points ajoutés en vol, circuit de patrouille, heures et carburant | Route lue dans la mission, puis table Lua modifiable | 1. Navigation |
| Radionavigation | à ajouter | VOR, ILS, TACAN | Balises de la carte DCS, écarts calculés en Lua | 1. Navigation |
| Pilote automatique et automanette | `PILOTE_AUTO` | Cap, route, altitude, vitesse, approche | Modes et directeur de vol en Lua, gouvernes par l’EFM | 2. Vol |
| Anticollision et alarme sol | à ajouter | Trafic proche, relief devant l’avion | Relief lu en Lua ; trafic : même source que le radar | 2. Vol |
| Radar météo | à ajouter | Pluie et turbulence devant l’avion | Échos simulés d’après la météo de la mission | 4. Capteurs |
| Transpondeur | à ajouter | Code, altitude, réponse amie | Lua ; lien possible avec SRS | 5. Liaisons |

### Énergie et cellule
| Système | Déclaré | Rôle | Dans DCS | Chantier |
|---|---|---|---|---|
| Moteurs et APU | `MOTEURS` | Régimes, températures, démarrage, inverseurs | Lua d’abord, vraie poussée par l’EFM | 2. Vol |
| Électricité | `ELECTRIQUE` | 4 générateurs, APU, éolienne, batteries, délestage | Lua (le type tout fait ne gère que 2 générateurs) | 3. Énergie et cellule |
| Hydraulique | `HYDRAULIQUE` | 3 circuits et leurs pompes | Lua | 3. Énergie et cellule |
| Carburant et masse | `CARBURANT` | Réservoirs, transferts, centrage | Lua, puis EFM | 3. Énergie et cellule |
| Commandes de vol | `COMMANDES_VOL` | Volets, becs, spoilers, compensateurs | EFM | 2. Vol |
| Train et freins | `TRAIN` | Train, trappes, freins, direction | Lua, puis EFM | 2. Vol |
| Air, pressurisation, oxygène | `AIR` | Altitude cabine, température, masques | Lua | 3. Énergie et cellule |
| Antigivrage | `DEGIVRAGE` | Ailes, capots, sondes, vitres | Lua | 3. Énergie et cellule |
| Incendie | `FEU` | Détection et extincteurs | Lua ; dégâts réels par l’EFM | 3. Énergie et cellule |
| Alarmes | `ALARMES` | Messages, voyants, sons | Lua | 2. Vol |
| Portes et cabine | `CABINE` | Portes, trappes, passagers | Lua et pièces mobiles du modèle | 3. Énergie et cellule |
| Éclairage du poste | `ECLAIRAGE` | Panneaux, écrans, plafond | Lua, script déjà écrit | 3. Énergie et cellule |
| Feux extérieurs | `FEUX_EXT` | Navigation, atterrissage, formation | Lua, script déjà écrit | 3. Énergie et cellule |

### Affichage
| Système | Déclaré | Rôle | Dans DCS | Chantier |
|---|---|---|---|---|
| Écrans, viseur et tablettes | `ECRANS` | Page choisie sur chaque écran, curseur, heure | ccIndicator et pages Lua | 1. Navigation |

### Mission
| Système | Déclaré | Rôle | Dans DCS | Chantier |
|---|---|---|---|---|
| Radar principal | `MISSION` | Avions et navires, 150° de chaque côté | Contacts du jeu, puis filtre latéral dans nos calculs | 4. Capteurs |
| Radar ventral | à ajouter | Navires tout autour, image du sol | Même source, fond tiré du relief | 4. Capteurs |
| Interrogateur IFF | à ajouter | Ami ou inconnu | Lua, sur les pistes du radar | 4. Capteurs |
| Écoute radar | en jeu | Radars qui nous éclairent | avSimpleRWR | 4. Capteurs |
| Contre-mesures | `CONTRE_MESURES` | Leurres, paillettes, brouilleur, alerte missile | avSimpleWeaponSystem ; alerte par la passerelle | 4. Capteurs |
| Optronique | en jeu | Vraie image aux postes arrière, zoom, suivi, TV et infrarouge chaud blanc ou chaud noir | Vraie caméra du jeu, par une DLL | 4. Capteurs |
| Fusion des pistes | à ajouter | Une seule piste par avion ou navire, toutes sources réunies | Lua, plus une petite DLL si besoin | 4. Capteurs |
| Radios et interphone | `RADIO` | VHF, UHF, HF, satellite, équipage | avDefaultLuaRadio et avIntercom | 5. Liaisons |
| Liaisons 16 et 22, messages | à ajouter | Partage des pistes avec la chasse et les navires | Simulées en Lua, vraie Liaison 16 en C++ plus tard | 5. Liaisons |
| Consoles des opérateurs | `OPERATEURS` | 250 boutons des 5 postes, page de chaque poste | Lua, script déjà écrit | 4. Capteurs |

## Les 96 pages d'écran
Dessinées par `outils/ecrans/` avec un seul état de vol et un seul style. Contenu imaginé d'après des photos publiques et l'usage courant : aucune documentation officielle des pages n'a été trouvée.
Commandes : `node outils/ecrans/rendre.mjs [filtre]` (images et contrôle des textes), `node outils/ecrans/publier.mjs` (page à consulter), `node outils/textures/ecrans.mjs` (images fixes du modèle 3D).

Répartition au poste : `ECRAN_1` et `ECRAN_3` = vol ; `ECRAN_2` (centre haut) = moteurs et alertes ; `ECRAN_4` (centre bas) = multifonction. Les écrans 2 et 4 sont inversés par rapport aux premières textures.
Couleurs : blanc échelles, vert normal, cyan réglable ou choisi, magenta cible du FMS, ambre attention, rouge alarme. Pistes : bleu ami, vert neutre, jaune inconnu, rouge hostile. Texte en majuscules sans accent dans l'avion.

| Écran | Famille | Page | Accès |
|---|---|---|---|
| Écrans pilote et copilote | Vol | Croisière et patrouille | Toujours affiché |
| Écrans pilote et copilote | Vol | Approche | Mode APPROCHE du pilote auto |
| Écrans pilote et copilote | Vol | Ordre anticollision | Automatique |
| Écran central haut | Moteurs | Moteurs et alertes | Toujours affiché |
| Écran central haut | Moteurs | Avec panne | Automatique |
| Écran central bas | Navigation | Route | Curseur, onglet NAVIGATION |
| Écran central bas | Navigation | Plan | Curseur, onglet NAVIGATION |
| Écran central bas | Navigation | Météo | Curseur, onglet NAVIGATION |
| Écran central bas | Navigation | Terrain | Curseur, onglet NAVIGATION |
| Écran central bas | Navigation | Trafic | Curseur, onglet NAVIGATION |
| Écran central bas | FMS | Menu | Touche MENU |
| Écran central bas | FMS | Plan de vol | Touche FPL |
| Écran central bas | FMS | Étapes | Touche LEGS |
| Écran central bas | FMS | Départ et arrivée | Touche DEP/ARR |
| Écran central bas | FMS | Performances | Touche PERF |
| Écran central bas | FMS | Profil vertical | Touche VNAV |
| Écran central bas | FMS | Base de points | Touche NAVDATA |
| Écran central bas | FMS | Messages | Touche MSG |
| Écran central bas | FMS | Circuit de patrouille | Depuis MENU |
| Écran central bas | Systèmes | État | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Moteurs et APU | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Électricité 115 V | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Électricité 28 V | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Hydraulique | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Carburant | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Air et pressurisation | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Antigivrage | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Commandes de vol | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Portes et train | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Alimentation de la mission | Curseur, onglet SYSTEMES |
| Écran central bas | Systèmes | Disjoncteurs | Curseur, onglet SYSTEMES |
| Écran central bas | Radios | Réglage | Curseur, onglet RADIOS |
| Écran central bas | Radios | Transpondeur | Curseur, onglet RADIOS |
| Écran central bas | Listes | Normales | Curseur, onglet LISTES |
| Écran central bas | Listes | Secours | Clic sur une alerte |
| Écran central bas | Mission | Tactique | Curseur, onglet MISSION |
| Écran central bas | Mission | Vidéo | Curseur, onglet MISSION |
| Viseur | Vol | Croisière | Bras abaissé |
| Viseur | Vol | Approche | Mode APPROCHE |
| Viseur | Vol | Décollage | Au sol |
| Instrument de secours | Vol | Normal | Toujours affiché |
| Instrument de secours | Vol | Alignement | Touche CAGE |
| Écrans latéraux | Pages | Éclairage | Touche 1 |
| Écrans latéraux | Pages | Oxygène | Touche 2 |
| Écrans latéraux | Pages | Audio | Touche 3 |
| Écrans latéraux | Pages | Horloge | Touche 4 |
| Afficheurs du pilote auto | Réglages | Vitesse | Molette VITESSE |
| Afficheurs du pilote auto | Réglages | Cap | Molette CAP |
| Afficheurs du pilote auto | Réglages | Vitesse verticale | Molette VS |
| Afficheurs du pilote auto | Réglages | Altitude | Molette ALTITUDE |
| Afficheurs radio | Pages | COM 1 | Touche COM 1 |
| Afficheurs radio | Pages | COM 2 | Touche COM 2 |
| Afficheurs radio | Pages | NAV 1 | Touche NAV 1 |
| Afficheurs radio | Pages | NAV 2 | Touche NAV 2 |
| Afficheurs radio | Pages | ATC 1 | Touche ATC 1 |
| Afficheurs radio | Pages | ATC 2 | Touche ATC 2 |
| Tablettes | Pages | Accueil | Barre du bas |
| Tablettes | Pages | Carte d'approche | Barre du bas |
| Tablettes | Pages | Listes | Barre du bas |
| Tablettes | Pages | Masses et centrage | Barre du bas |
| Tablettes | Pages | Performances | Barre du bas |
| Tablettes | Pages | Météo des terrains | Barre du bas |
| Tablettes | Pages | Notices | Barre du bas |
| Tablettes | Pages | Ordre de mission | Barre du bas |
| Consoles | Situation aérienne | Situation | Touche SITUATION AÉRIENNE du poste |
| Consoles | Situation aérienne | Pistes | Touche SITUATION AÉRIENNE du poste |
| Consoles | Situation aérienne | IFF | Touche SITUATION AÉRIENNE du poste |
| Consoles | Situation aérienne | Pilotage du radar | Touche SITUATION AÉRIENNE du poste |
| Consoles | Situation aérienne | Guidage chasse | Touche SITUATION AÉRIENNE du poste |
| Consoles | Situation maritime | Situation | Touche SITUATION MARITIME du poste |
| Consoles | Situation maritime | Navires | Touche SITUATION MARITIME du poste |
| Consoles | Situation maritime | Image radar de navire | Touche SITUATION MARITIME du poste |
| Consoles | Situation maritime | Image radar du sol | Touche SITUATION MARITIME du poste |
| Consoles | Situation maritime | Recherche et secours | Touche SITUATION MARITIME du poste |
| Consoles | Écoute radar | Spectre | Touche ÉCOUTE RADAR du poste |
| Consoles | Écoute radar | Relèvements | Touche ÉCOUTE RADAR du poste |
| Consoles | Écoute radar | Bibliothèque | Touche ÉCOUTE RADAR du poste |
| Consoles | Écoute radar | Autoprotection | Touche ÉCOUTE RADAR du poste |
| Consoles | Optronique | Infrarouge | Touche OPTRONIQUE du poste |
| Consoles | Optronique | Voie jour | Touche OPTRONIQUE du poste |
| Consoles | Optronique | Pointage | Touche OPTRONIQUE du poste |
| Consoles | Optronique | Prises de vue | Touche OPTRONIQUE du poste |
| Consoles | Liaisons | Radios | Touche LIAISONS du poste |
| Consoles | Liaisons | Liaison 16 | Touche LIAISONS du poste |
| Consoles | Liaisons | Liaison 22 | Touche LIAISONS du poste |
| Consoles | Liaisons | Messages | Touche LIAISONS du poste |
| Consoles | Liaisons | Journal | Touche LIAISONS du poste |
| Consoles | Liaisons | Ordres | Touche LIAISONS du poste |
| Consoles | Liaisons | État des capteurs | Touche LIAISONS du poste |
| Petits écrans des consoles | Radio | COM | Touche COM |
| Petits écrans des consoles | Radio | NAV | Touche NAV |
| Petits écrans des consoles | Radio | DATA | Touche DATA |
| Petits écrans des consoles | Radio | MENU | Touche MENU |
| Petits écrans des consoles | Interphone | Interphone | Toujours affiché |
| Petits écrans des consoles | Chrono | Chrono | Toujours affiché |
| Petits écrans des consoles | Alimentation | Alimentation | Toujours affiché |

### Valeurs à fournir par système
- **Centrales air et inertie** : `air.alt`, `air.baro`, `air.cas`, `air.mach`, `air.sat`, `air.tas`, `air.tat`, `air.vmin`, `air.vmo`, `air.vs`, `centrale.assiette`, `centrale.cap`, `centrale.gps1`, `centrale.gps2`, `centrale.irs`, `centrale.lat`, `centrale.lon`, `centrale.pente`, `centrale.roulis`, `centrale.route`, `centrale.sol`, `centrale.vent`, `centrale.vent_dir`, `radiosonde.haut`
- **Gestion de vol (FMS)** : `fms.altitude`, `fms.arrivee`, `fms.carb_arrivee`, `fms.depart`, `fms.dist`, `fms.ecart`, `fms.heure`, `fms.route`, `fms.source`, `fms.suivant`, `fms.vol`
- **Radionavigation** : `nav.glide`, `nav.ils`, `nav.ils_id`, `nav.ils_route`, `nav.loc`, `nav.mini`, `nav.vor1`, `nav.vor1_dist`, `nav.vor1_id`, `nav.vor2`, `nav.vor2_dist`, `nav.vor2_id`
- **Pilote automatique et automanette** : `pa.alt`, `pa.arme`, `pa.cap`, `pa.cas`, `pa.etat`, `pa.fd_a`, `pa.fd_r`, `pa.mode_gaz`, `pa.mode_lat`, `pa.mode_vert`
- **Anticollision et alarme sol** : `tcas.mode`
- **Radar météo** : `meteo.gain`, `meteo.mode`, `meteo.site`
- **Transpondeur** : `transpondeur.adsb`, `transpondeur.code`, `transpondeur.ident`, `transpondeur.mode4`, `transpondeur.mode5`
- **Moteurs et APU** : `apu.egt`, `apu.huile`, `apu.porte`, `apu.regime`, `mot.debit_d`, `mot.debit_g`, `mot.huile_p_d`, `mot.huile_p_g`, `mot.huile_q_d`, `mot.huile_q_g`, `mot.huile_t_d`, `mot.huile_t_g`, `mot.inv_d`, `mot.inv_g`, `mot.itt_d`, `mot.itt_g`, `mot.mode`, `mot.n1_cible`, `mot.n1_d`, `mot.n1_g`, `mot.n2_d`, `mot.n2_g`, `mot.vib_d`, `mot.vib_g`
- **Électricité** : `elec.apu`, `elec.bat_ar`, `elec.bat_ar_t`, `elec.bat_av`, `elec.bat_av_t`, `elec.dc_v`, `elec.delestage`, `elec.gen1`, `elec.gen2`, `elec.gen3`, `elec.gen4`, `elec.gen_hz`, `elec.gen_v`, `elec.liaison`, `elec.rat`, `elec.tr1`, `elec.tr2`, `elec.tre1`, `elec.tre2`
- **Hydraulique** : `hyd.p1`, `hyd.p2`, `hyd.p3`, `hyd.pompes`, `hyd.q1`, `hyd.q2`, `hyd.q3`, `hyd.t1`, `hyd.t2`, `hyd.t3`
- **Carburant et masse** : `carb.ar`, `carb.brule`, `carb.c`, `carb.cg`, `carb.d`, `carb.g`, `carb.largage`, `carb.t`, `masse.equipage`, `masse.max`, `masse.max_att`, `masse.vide`
- **Commandes de vol** : `cdv.ail_d`, `cdv.ail_g`, `cdv.becs`, `cdv.dir`, `cdv.lacet`, `cdv.prof`, `cdv.spoilers`, `cdv.stab`, `cdv.trim_ail`, `cdv.trim_dir`, `cdv.volets`
- **Train et freins** : `train.autobrake`, `train.freins`, `train.parc`, `train.pneus`, `train.pos`
- **Air, pressurisation, oxygène** : `cond.cabine_alt`, `cond.cabine_vs`, `cond.dp`, `cond.p_d`, `cond.p_g`, `cond.pack_d`, `cond.pack_g`, `cond.t_arriere`, `cond.t_mission`, `cond.t_poste`, `cond.t_repos`, `cond.terrain`, `oxy.equipage`, `oxy.passagers`, `oxy.pression`, `oxy.reserve`
- **Antigivrage** : `degi.ailes`, `degi.capot_d`, `degi.capot_g`, `degi.givre`, `degi.parebrise`, `degi.t_aile_d`, `degi.t_aile_g`
- **Incendie** : `feu.apu`, `feu.bouteilles`, `feu.mot_d`, `feu.mot_g`
- **Alarmes** : `alerte.liste`
- **Portes et cabine** : `portes.etat`
- **Éclairage du poste** : `eclairage.ecrans`, `eclairage.plafond`, `eclairage.planche`, `eclairage.pylone`
- **Écrans, viseur et tablettes** : `heure.date`, `heure.mission`, `heure.utc`
- **Radar principal** : `radarp.canal`, `radarp.etat`, `radarp.modules`, `radarp.portee`, `radarp.puissance`, `radarp.secteur`, `radarp.t`
- **Radar ventral** : `radarm.etat`, `radarm.houle`, `radarm.mode`, `radarm.portee`, `radarm.site`, `radarm.t`
- **Interrogateur IFF** : `iff.etat`, `iff.modes`, `iff.portee`
- **Écoute radar et autoprotection** : `esm.bande`, `esm.etat`, `esm.leurres_em`, `esm.leurres_ir`, `esm.programme`
- **Optronique** : `opt.champ`, `opt.enregistre`, `opt.etat`, `opt.laser`, `opt.t`, `opt.voie`
- **Fusion des pistes** : `calcul.charge`, `calcul.conso`, `calcul.refroid_debit`, `calcul.refroid_t`, `calcul.serveurs`, `calcul.stockage`
- **Radios et interphone** : `radio.chiffre`, `radio.emission`, `radio.hf1`, `radio.hf2`, `radio.satcom`, `radio.uhf1`, `radio.uhf2`, `radio.vhf1`, `radio.vhf1_a`, `radio.vhf2`, `radio.vhf2_a`, `radio.vhf3`
- **Liaisons 16 et 22, messages** : `l16.charge`, `l16.etat`, `l16.membres`, `l16.numero`, `l16.reseau`, `l22.etat`, `l22.unites`

## Recherches du 24/12/2026 (lecture seule, rien essayé en jeu)
Racine A-4E-C : `D:\DCS BAZAR\DCS MODS\Community_A-4E-C_v2.3\Mods\aircraft\A-4E-C`. On s'inspire, on ne recopie pas.

### Radar de l'A-4E-C
- Radar = un système Lua (`avLuaDevice`, `Cockpit/Scripts/device_init.lua:72`) et un écran (`ccIndicator`, ligne 119). Le relief est lu en Lua : `require('terrain')`, `isVisible`, `GetSurfaceType` (`RADAR/apg53a.lua:331`, `356`).
- L'écran est fait de points déplacés par des paramètres. Il ne montre pas les avions, et la partie qui trouve les navires n'est pas publiée.

### Radar latéral Erieye
- DCS décrit un radar par `declare_sensor` avec un seul secteur en azimut. Aucun exemple à deux secteurs. Meilleur modèle : KJ-2000, 360° et 420 km (`CoreMods/aircraft/ChinaAssetPack/Entries/Loadouts/sensors.lua:305`).
- Choix : déclarer 360° pour l'IA, puis ne garder dans notre calcul que 150° de chaque côté. L'avant et l'arrière sont couverts par le radar ventral et la Liaison 16.
- Contacts du cockpit, trois voies : `avSimpleRadar` (existe pour les mods, exemple public limité à 120°), `LoGetWorldObjects` relayé par une petite DLL, ou la mission elle-même. En multijoueur, l'export des objets dépend du serveur (`allow_object_export`).

### Radar météo
Simulé : DCS ne fournit pas de carte des pluies. Échos placés d'après la météo de la mission, corrigés par la densité mesurée autour de l'avion (`ed_fm_set_clouds_density`, `API/include/FM/wHumanCustomPhysicsAPI.h`).

### Optronique
- **Vraie image** (`camera_boule.lua`, `Systems/boule.lua`, `Ecrans/operateur.lua`) : la vraie caméra du jeu, seule source depuis le 28/12/2026. L'ancienne image des miroirs et la voie LOW LIGHT sont retirées (elles filmaient d'un point fictif derrière l'avion).
  - Contraste, lumière et **noir chaud** : l'image est mélangée à moitié avec un fond uni dont la couleur peut être négative, ce qui décale le niveau ; une couleur négative sur l'image l'inverse. Écran = `gris + pente x (image x lumière - niveau)`. Le contrôleur `set_contrast_raw` négatif, lui, donne du noir.
  - **Voile de nuit** (`voile` par voie, `MB_CAM_VOILE`) : dans le noir, le jeu ouvre son iris et l'image claire sature ; un voile noir la ramène à sa place. Depuis le 31/12/2026, dosé par le vrai soleil (`MB_CAM_NUIT`) et accompagné d'une lumière automatique (`MB_CAM_LUM`, `MB_PETIT_LUM`) ; la TV est assombrie la nuit. Voir `CAMERA_NATIVE.md`. À vérifier en jeu.
  - Dans la VTH, `set_contrast_raw` agit après la teinte : il hache l'image. Même méthode que la boule, sur une couche noire (`IMAGE_GRILLE`).
  - Fond uni : `ceMeshPoly` avec `arcade.tga`. Un `ceTexPoly` avec `MakeMaterial(nil, …)` fait planter le jeu.
  - Suivi : les échos du radar sont placés depuis notre position au moment de la mesure (`autrefois` dans `capteurs_source.lua`), sinon 40 m d'erreur.
- **Vraie caméra du jeu** (vue en jeu le 28/12/2026). Module `Systems/camera_native.lua` (voir `CAMERA_NATIVE.md`), conduit par `Systems/camera_toile.lua`.
  - Toile : `Ecrans/TOILE_CAMERA`, un `ccIndicator` vide sans connecteur. Le jeu compte ces images à partir de 1 : le numéro 3 donne la matière `mfd2` ; le 4 (`mfd3`) est au bloc-notes du jeu.
  - `boule.lua` choisit l'image montrée, `MB_CAM_IMAGE` (liste `CAMERA_BOULE.images`), ou 0 (l'écran dit pourquoi, `MB_CAM_ETAT`). Réglages dans `camera_boule.lua` : `native = false` coupe la caméra, `sens_roulis = -1` si l'horizon penche double.
  - Allumée seulement si une page la montre à la place du joueur, éteinte 3 s après. Tout est local (noms en `MB_`) : rien de plus sur le réseau. Le PC de l'opérateur sait s'il a l'infrarouge : R envoie l'ordre 72 (trois voies) au lieu de 22 (TV seule).
  - Contrôle : `luae outils/essai_camera.lua`. Pose et retrait : `node outils/installer_camera.mjs`, puis `retirer`.
- **Infrarouge : fermé aux mods par le Lua seul.** Le rendu thermique de DCS n'est appelé que par les DLL des modules payants. Luke ne veut pas d'unités dessinées par-dessus l'image : ne rien appeler « IR ».
- **Boule 3D** : `Systems/boule.lua` écrit les arguments 1702 (azimut, -1 à 1 = 180 degrés, positif à gauche) et 1703 (0 à 1 = jusqu'à 90 degrés vers le bas, 0 à -1 = 20 degrés vers le haut). Sens vérifiés dans le modèle.
- **Essais du 25/12/2026** :
  - `ccGunCamera` (ciné-mitrailleuse standard) : chargée sans erreur avec l'option `gunCamera` à 2 et l'ordre de tir 84, mais les textures `render_target_1`, `render_target_2`, `mfd0` et `mfd1` restent vides. De toute façon fixe : position et champ lus au chargement.
  - Vue plein écran depuis une 8e place : marche, mais refusée par Luke. À savoir : le jeu n'accepte la 8e place que depuis la 7e ; axes absolus 2010 (360 degrés par unité, positif à gauche), 2011 (225 degrés par unité, positif vers le bas), 2012 (40 + 20 x valeur) ; le champ ne descend jamais sous 20 degrés.

### Navigation et pilote automatique
- Tout le calcul de navigation peut se faire en Lua, sans EFM : route de la mission (`get_mission_route()`), position (`get_base_data()`), conversion en latitude/longitude, pistes et balises de la carte.
- Points ajoutés ou déplacés en vol : oui. La route devient une table Lua, modifiée au FMS puis validée par EXEC. Partage avec un équipier : C++ nécessaire.
- Piège : `getHeading` tourne à l'envers, `getMagneticHeading` est normal.
- Pilote automatique : Lua gère les modes et calcule roulis, vitesse verticale et vitesse voulus. L'EFM bouge les gouvernes. Avant l'EFM : directeur de vol, puis essai des ordres DCS 386, 389 et 408.
- Modes : HDG, NAV, ALT, VS, FLC, VNAV, APPR, automanette. Boutons TO/GA et bouton rouge (automanette) sur les manettes : pièces et zones de clic posées à l'export par `scripts/edm/boutons.py`.
- TOGA engage l'automanette. NAV prend le virage avant le point (`anticipe`, `Systems/navigation.lua`) et va droit au point s'il est engagé à plus de 1 NM de la ligne. VNAV retenu par la molette ALT : `S_PROT` = 4, message « VNAV HELD - RESET ALT KNOB » au PFD. Contrôles : banc `toga`, `route`, `vnav` ; `outils/essai_route.lua`.
- Fond de carte : fait, avec les cartes aéronautiques du jeu (voir plus bas).

### Autres systèmes prévus par DCS
Radio `avDefaultLuaRadio`, interphone `avIntercom`, écoute radar `avSimpleRWR`, alerte missile `avMLWS`, sons `create_sound_host`.

## Ce qui marche en jeu (25/12/2026)
Vérifié dans DCS, sauf mention contraire. Touches et premier vol : `docs/TOUCHES.md`.
- **Vol** : modèle de vol complet dans `efm/src/` (DLL `GlobalEyeFM.dll`). Démarrage auto à froid, roulage, freinage, décollage, montée, approche ILS, toucher et arrêt sur la piste, arrêt auto.
- **Pilote automatique** (`pilote.h`) : ROLL, PITCH, HDG, FMS (route, avec passage au point suivant), LOC, GS, ALT, ALTS, VS, FLC, VNAV, automanette. TOGA avec pilote auto : au banc seulement. Pas d'arrondi automatique : le pilote reprend la main vers 200 ft.
- **Clavier du FMS** (`Systems/fms.lua`) : points par nom, coordonnées ou relèvement/distance, ajout, suppression, altitude, approche ILS. Contrôle : `luae outils/essai_fms.lua`.
- **Énergie** (`energie.h`, `moteurs.h`) : moteurs, APU, 4 générateurs, batteries, 3 circuits hydrauliques, carburant, air et pressurisation, antigivrage, incendie. Pannes de l'éditeur de mission : essayées au banc, pas dans DCS.
- **Écrans** : vol (×2), moteurs et alertes, navigation, 14 pages systèmes sur l'écran du bas (10 vues en jeu), secours, bandeau, VTH, 5 consoles opérateurs.
- **Petits systèmes du poste** (`poste.h`, au banc : `banc.exe boutons` ; pas encore essayés en jeu) : trois centrales à inertie (OFF, NAV, ATT, OFF à chaque appui ; assiette après 20 s, cap après 2 min à l'arrêt), trois sources de données air dont les sondes givrent, réversions, instrument de secours autonome, oxygène et hypoxie, vitres et essuie-glaces, générateur et barre de secours, disjoncteurs, allumage continu, ventilation moteur, signaux cabine, enregistreurs, balises, porte du poste, réglages du radar météo, état de la liaison de données. Noms de panne ajoutés pour l'éditeur : `irs_1` à `irs_3`, `adc_1`, `adc_2`.
- **IRS** : pas de bouton (choix de Luke, 29/12/2026). Dès que la batterie donne, `poste.h` passe en NAV les centrales coupées. L'ordre `CALAGE_IRS_i` reste, sans pièce : un appui = état suivant (OFF, NAV, ATT). Voyants bleu NAV (3721 à 3723) et vert ATT (8721 à 8723), écrits par `Systems/navigation.lua` d'après `S_IRS_MODEi`. `S_IRS_RESTEi` = secondes restantes.
- **Fonctions sans bouton** (`Systems/renvois.lua`, liste `cockpit/virtuelles.json`) : le vrai avion n'a pas ces boutons. Un vrai bouton s'en charge (démarreurs et sondes par ENGINE RUN, oxygène par BATT MASTER, bouteille par les poignées FIRE, essais par TEST des écrans latéraux…), ou une touche du clavier (essuie-glaces, largage, formation, modes des feux). Les commandes gardent nom, numéro et effet. Essai : `luae outils/essai_renvois.lua`.
- **Suivi du démarrage** : bandeau APU et IRS de l'écran moteurs (`S_SUIVI`), à la place des lignes 11 à 14 des alertes, qui passent alors en page 2.
- **APU** : `S_APU` va de 0 à 100 (jamais 0 à 1) ; `S_APU_PHASE` 0 arrêt, 1 démarrage, 2 prêt, 3 s'arrête, 4 panne. L'écran du bas est sur la barre de secours, pour montrer la page APU avant l'APU. Bruit en cabine : voir Bruits.
- **Vitesses** : VMO 340 kt indiqués ; en palier à fond, 842 à 874 km/h vrais du FL300 au FL410 (banc `vmax`).
- **Réversions d'écrans** : `Systems/ecrans.lua` choisit la vue (`VUE_ECRAN_1`, `3`, `4`), `Ecrans/commun_page.lua` charge toutes les vues de l'écran. Menu des pages de l'écran du bas : touches MENU, DISPLAY, BACK, ENTER du pylône.
- **Bruits de cabine** (`Systems/bruits.lua`, volumes dans `reglages_bruits.lua`, sons calculés par `outils/sons/cabine.mjs`) : réacteurs, APU, air, remous (train, volets, aérofreins), ventilation, roulage, vérins, verrou de train, toucher des roues, craquements et vibrations. Joués sur chaque PC d'après les valeurs partagées : chez un équipier, DCS ne fait aucun bruit de réacteur. Contrôle et extrait à écouter : `outils/essai_bruits.lua`, `outils/sons/ecouter.mjs`. Pas encore écoutés en jeu.
- **Sons** : 22 annonces en anglais (sol, décrochage, pente, hauteurs de 1000 à 10 ft…), carillons rouge et ambre, coupure du pilote auto, altitude choisie. Fabriqués par `node outils/sons/generer.mjs` (voix de Windows), joués par `Systems/alarmes.lua`. Le jeu confirme leur lecture ; volume et rendu jamais écoutés.
- **Casque** (28/12/2026, hors jeu seulement) : `CDE_CASQUE_G/D/OP1..OP5`, clic sur le casque posé (arguments 7941 à 7947) ou ordre `T_CASQUE`, sans touche par défaut. Posé : volumes radio à 0, pas d'alternat, SRS muet (`radio.lua`). Porté : bruits de cabine x `BRUITS.casque` (-8 dB). Reposé quand un joueur arrive à une place ou la quitte (`cabine.lua`). Moteurs tournants : pilote déjà casqué. Alarmes et haut-parleur restent entendus ; les réacteurs de DCS chez le pilote et Discord ne sont pas atténués.
- **SRS 2.5.0.1** (01/01/2027) : SRS ne passe plus par `Export.lua` et lance `mod/SRS/autoload.lua` hors du poste, où `get_param_handle` n'existe pas : lire par `SR.getParam` (reçu dans `register(SR)`). Sans cela, tout retombe aux valeurs de secours sans erreur au journal : radios éteintes. `outils/essai_iff.lua` essaie les deux façons. À vérifier en jeu.
- **Interphone** (28/12/2026, hors jeu seulement) : pilotes, interrupteur INTERCOM du panneau latéral (`LAT_G/D_INTERCOM`, 7996 et 7997, posé à l'export par `scripts/edm/boutons.py`) : ALL ou COCKPIT. Postes arrière, touches `INT_L1` à `L4` : AFT, CKPT, ALL (au départ), OFF. Règle : chacun entend ce qui est dit à tout l'avion et à sa cabine ; un opérateur sur CKPT rejoint les pilotes, il leur parle et les entend. `radio.lua` publie `MB_SRS_RESEAU` (0 tous, 1 poste, 2 arrière, -1 coupé), `MB_SRS_CABINE`, `MB_SRS_CASQUE` ; `mod/SRS/autoload.lua` en fait un numéro d'interphone par cabine (`IntercomUnitId`, SRS 2.5 au moins) et une quatrième radio en écoute seule. Casque posé : toutes les radios de SRS sont retirées, sa propre touche ne parle plus. Ordres : `T_PARLER_INTER` (Ctrl droite + Maj droite + *), `T_PARLER_RADIO` (arrière, Ctrl droite + *), `T_INTER_CHOIX`. Écrans : « HEARD BY » donne ceux qui m'entendent (P pilote, C copilote, 1 à 5).
  - **Fil** : les sept places. Forme calculée par `scripts/edm/fils_calcul.py` (`cockpit/fils/*.json`), squelette posé par `scripts/edm/fils.py` : il suit la tête et le buste par leurs arguments, plus un ballant de ressort amorti (`balancer`, `corps.lua`, arguments 7956 à 7965). Si une console ou un corps change : relancer le calcul.
  - Essais : `essai_casque.lua`, et `essai_corps`, `essai_bruits`, `essai_iff`.
- **Menu des pages au clavier** : Alt gauche + flèches (`T_PAGE_*` dans `Systems/touches.lua`). VTH : largeur de piste fixe à 45 m, le jeu ne la donne pas.
- **Équipage** : 7 places (Alt gauche + P). Partage du poste : `Systems/reseau.lua`, actif, par les messages de DCS. Une valeur écrite seulement dans certains cas (point visé `TUR_B*`, pistes `PST*`) doit être ajoutée à la main dans `outils/essai_dcs.lua`, sinon elle manque à la liste partagée.

- **Éclairage du poste** : `Systems/eclairage.lua` donne `RETRO_<zone>` (arguments 8001 à 8005 devant, 8011 à 8015 pour les consoles, 8021 à 8025 pour leurs petits afficheurs). L'exporteur sépare les gravures en une pièce par zone (`zone()` dans `scripts/edm/exporter.py`, même règle dans `generer_cockpit.mjs`). Un bouton à voyant reçoit le plus fort des deux : allumé 1, rétroéclairé 0,3 x zone (`commun.lua`).
- **Piste synthétique** : `Systems/pistes.lua` lit les pistes de la carte (`Terrain.getRunwayList`) et choisit celle où l'avion se présente (celle de l'ILS réglé d'abord) ; `efm/src/piste.h` la projette vue de l'œil du pilote, `vth.lua` la trace. Effacée sous 20 m au-dessus du seuil.
- **Siège** : impulsions des commandes de vue 484 / 485 / 483 (`touches.lua`), avec courant.
- **Caméra avant** (`camera_avant.lua`, touche Alt gauche + M américain) : la vraie caméra du jeu, infrarouge, fixe, dans l'optique du nez (`CAMERA_AVANT`, toile `TOILE_AVANT`, image `mfd1`), teintée en vert et posée dans le verre de la VTH. `MB_AVANT_IMAGE` à 1 quand elle est prête, sinon rien. Coupée au départ ; éteinte, elle ne coûte rien. Réglages `seuil` et `eclat`, un pour le jour et un pour la nuit (`MB_NUIT_CRAN`, neuf paliers au crépuscule) : le jeu ouvre son iris dans le noir.
- **Fond de carte** : `Ecrans/carte_fond.lua` affiche par leur nom les feuilles aéronautiques du jeu (`Mods/terrains/<région>/RasterCharts`), sans les copier. Liste des feuilles, places et échelles : `cartes/<région>.lua`, à refaire par `node outils/cartes/lister.mjs` après une mise à jour ou l'achat d'une région. Dans `rasterCharts.sup5`, la place d'une feuille est écrite juste avant son nom. Vu en jeu dans le Caucase ; Syrie, Golfe et Afghanistan préparés, pas essayés.
- **Marques** : `MRQ1` à `MRQ9` (posées par OPERATEURS, dans la grille du jeu), lues par la carte des pilotes et par le FMS (`MARK1` à `MARK9`).
- **Panneau COUNTERMEASURES** (28/12/2026) : pylône, côté copilote, à la place de son panneau audio (`scripts/blender/242_contre_mesures.py`, arguments 1430 à 1435). Rotatifs MODE et PROGRAM, poussoir JAMMER, touches PGM, FLARE, CHAFF. Le dernier geste gagne : touches et poste 3 font tourner les rotatifs. Le copilote choisit sa radio d'émission en pressant deux fois COM1 ou COM2 sur son boîtier radio ; il entend COM 1, COM 2 et l'interphone.
- **Surprise du feu TAXI** : 20 allumages de suite (10 s de pause au plus entre deux) affichent trois vignettes de Noël sur les écrans 1 à 4 et ceux des cinq postes (`NOEL`, `Systems/feux_ext.lua`, `Ecrans/noel.lua`, image `outils/noel.mjs`). Bloqué 10 s, puis un seul rallumage rend les écrans normaux.
- **Contre-mesures** (28/12/2026, essai `luae outils/essai_contre_mesures.lua` ; vérifié en jeu, en solo : alertes, page d'office, largage AUTO, programme aux touches, au rotatif et au poste 3) : `Systems/contre_mesures.lua`, réglages dans `reglages_contre_mesures.lua` (stock, programmes, AUTO). Déclaré en fin de `devices.lua` par `ARMES` de `outils/generer_cockpit.mjs`. Un ordre = `NB_CM_DEMANDE` (1 larguer/confirmer, 2 leurre, 3 paillette, 4 mode, 5 programme, 6 brouilleur). Pilotes : `T_CM_*` ; poste 3 seulement (`poste_cm`) : `T_OP_CM_*`, ordres directs 66 à 71 (prochain libre : 72).
  - **Alerte** : missile vu par la passerelle (`MAW_*`, solo ou hôte, 15 km) ou émetteur qui tire (`ESMk_ETAT` = 3). Bandeau rouge sur les écrans de vol, voix 13 à 19.
  - **Verrouillage, conseil, page d'office** : `relever()` classe les menaces (missiles, tirs, verrouillages) et publie `CM_M1` à `CM_M6` (flèches de la page) ; `conseiller()` publie `CM_CONSEIL*` (type du missile, sinon distance : `proche`, 5 milles) ; `CM_ECRAN` et `CM_ECRAN_N` font montrer la page 26 en bas et la page ESM au poste 3 (`Systems/ecran_force.lua`, réglage `ecran`). Un ami qui nous éclaire (`ESMk_AMI`) ne compte pas, sauf s'il tire. AUTO : compte remis à zéro à chaque nouvelle menace ; 10 s entre deux programmes tant que seul le tir radar est connu.
  - **Mission d'essai** : `GLOBALEYE_ESSAI_MENACES.miz` (Igla, Tor et Su-27 armé devant l'avion). L'avion finit abattu s'il continue vers le Tor : normal.
  - **Modèle** : `scripts/blender/236_lance_leurres.py`, la peau du carénage est aplatie sur place (`RADOME_LATERAL_D/G`, sans excroissance, demande de Luke) et reçoit `LANCE_LEURRES_D/G` : 4 modules de 30 cases par côté, 2 de leurres (rouge) devant et 2 de paillettes derrière. Détecteurs de départ missile, un de chaque type et de chaque côté, derrière les lanceurs (`_AR_`) et à l'avant (`_AV_` : IR sur le carénage d'aile, radar sur le radôme ventral) : `DETECTEUR_IR_*` (dôme miroir) et `DETECTEUR_EM_*` (bloc radar à bandes claires), matière `GE_DETECTEURS` (`outils/textures/detecteurs.py`), points marqués par Luke. L'IR avant est sur le bord d'attaque, à côté des phares d'atterrissage ; phares et bout du bec sont décalés de 15 cm vers le bout d'aile pour lui faire de la place. Ils remplacent les anciens `DETECTEUR_AR/BAS/AILE/VENTRE/RADAR_*`. `237_ombres_autoprotection.py` efface les ombres peintes des anciennes pièces. Position reprise dans `chaff_flare_dispenser` de `GlobalEye_FR.lua`.
  - **Ordre des scripts du modèle** : 236, 238, 239 (feux de formation), 240 (matières du train et du cône de soufflante), puis `222_glb.py`.
  - **Affiches du poste** : `238_affiches_poste.py`, `AFFICHE_G/D` sur la cloison derrière les pilotes, matière `INT_AFFICHES` (`outils/textures/affiches.py`, images de Luke dans `textures/affiches/`).
  - **Menu ACTIONS des postes** : 26 actions par page, la page suit l'action choisie.
- **Carte des postes arrière** (31/12/2026, à vérifier en jeu) : `vue_poste` donne la place de l'avion, l'échelle et le sens ; tout ce qui se place sur la carte passe par là. Calculs dans `Systems/carte_surv.lua`, dessin dans `Ecrans/carte_surv.lua`, ordres 73 à 95 de `DIRECTS`. Vue libre par poste : `OPSi_LIB`, centre `OPSi_GX/GZ` sur la grille du jeu.
- **Une seule carte, des couches** (31/12/2026, à vérifier en jeu) : tous les postes dessinent la même carte, sauf la page CAMERA. Couches : écoute (`EOPi_EC` = page ESM ou `OPSi_ECOU`), caméra en fenêtre (`EOPi_CAM`, 2 = en main), radar du sol. Le panneau de droite suit `EOPi_PAN` : 1 piste, 2 émetteur, 3 caméra, 4 radar du sol. L'ancienne mise en page ne sert plus qu'au répétiteur des pilotes (`AVANT`).
- **Fond noir et blanc** : images DXT de 2048 pixels dans `Cockpit/Textures/fond` (337 Mo, hors du dépôt), liste dans `cartes/fond_<région>.lua`, faites par `outils/cartes/tuiles.mjs`. Le jeu n'a pas de contrôleur d'échelle : chaque portée a son tapis d'images, seules celles qui se voient sont dessinées. `outils/essai_carte_surv.lua` contrôle la carte, `outils/ecrans/apercu_carte.mjs` la montre hors jeu.
- Une seule découpe par fenêtre : deux formes au choix dans `FENETRE` sont refusées par `outils/essai_dcs.lua`.
- **Capteurs** : le radar du jeu (`avSimpleRadar`) donne les avions, son écoute (`avSimpleRWR`) donne les émetteurs. `Systems/mission.lua` en fait des pistes. Navires et véhicules : par la passerelle (ci-dessous) ; sans elle, seuls ceux qui émettent sont situés, par triangulation.
  - **Sites sol-air** : `Systems/capteurs_sites.lua` croise les directions entendues (bruit de 1°, une toutes les 5 s, rien au-delà de 5° d'inclinaison) et donne une ellipse d'erreur ; `Systems/carte_sites.lua` la dessine (page ESM du poste 3, page SELF PROTECTION des pilotes) avec la portée du missile, lue dans `zones_sam.lua`. Réglages : `TRIANGULATION` dans `reglages_capteurs.lua` ; `bruit` règle la difficulté. Il faut voler de travers : vers 40 NM, 5 NM d'erreur en 2 minutes ; vers 120 NM, 10 minutes (calcul hors jeu). Radar inconnu : pas de zone. Les portées sont des ordres de grandeur écrits à la main, pas lus dans le jeu.
  - **Véhicules arrêtés** : plus de piste, une zone à fouiller (`Systems/capteurs_sol.lua`, réglages `ZONES_SOL`) : 10 NM après 45 s, 5 NM après 2 min, 2 NM après 5 min, quatre zones au plus. Piste exacte seulement après la caméra (`F`, cible d'au moins 3 pixels à l'image). Un véhicule qui roule reste une piste. Les véhicules amis passent par la Liaison 16.
  - **Confirmation** : trois échos avant d'afficher une piste radar (`RADAR_PRINCIPAL.passages`), soit 12 à 18 s.
  - **Portée** : 550 km au plus, pour les très gros avions (choix de Luke) ; dépend de la taille de la cible (`SURFACES`, racine quatrième), de l'horizon et du relief ; tirage au hasard à chaque passage, donc une piste au loin clignote puis se perd. Avion bas vu de flanc : confondu avec le sol (`DOPPLER`).
  - **Type** : caché tant que la caméra, l'écoute ou la Liaison 16 ne l'a pas donné (`nommer` dans `mission.lua`).
- **Radar du sol** (page SURFACE, touches R C V X W G B) : modes repris du manuel DCS du F-15E (RBM, GMT, HRM en éventail, HRM en image carrée), avec ses portées, tailles, distances permises et angles morts, dans `radar_sol.lua`. `Systems/radar_sol.lua` calcule le terrain à chaque place, un peu à chaque pas : hauteur, eau, bâtiments, pistes d'aéroport. L'éventail se refait anneau par anneau, en s'éloignant de l'avion ; l'image carrée (480 points de côté) montre un jet grossier (120 points) en 0,4 s, puis le fin le recouvre en 3 à 6 s ; elle est refaite `RADAR_IMAGE.repos` secondes plus tard si quelqu'un la regarde.
  - **Refait le 31/12/2026** (choix de Luke, à vérifier en jeu) : 2° aveugles de chaque côté de l'axe, toutes les tailles jusqu'à 160 NM, durée et grain selon la distance (`RADAR_IMAGE.duree`, `grain`, `bornes`). Sur l'image : A et E prennent aussitôt, U et Y changent le prochain cadre (`ORD_SOL_L`), V le prend, C ou R quittent. `SOL_CAP` : cap de l'avion à la prise, pour noircir la bande aveugle.
  - **Différences avec le F-15E** : l'éventail peut regarder à gauche et à droite (radar ventral). Repris aussi : finesse (480 cases), gel (FRZ). Pas repris : rappel de plusieurs images (seule la dernière est gardée), réglage de gain, points de route superposés.
  - **Affichage** : 240 lignes de texte pour l'éventail, 480 pour l'image, dans une police dont chaque lettre est deux points sur 8 nuances. Fabriquer la police (hors git) : `node outils/radar_sol/police.mjs`. Voir une image hors du jeu : `luae outils/radar_sol/apercu.lua 10 > image.pgm` (ou `RBM 3`, `HRM 3`).
  - **Vérifié en jeu** : relief et ombres, rivière, bâtiments, véhicules arrêtés, navire, curseur puis caméra. Modes RBM, GMT, HRM, image carrée, côtés, portées, refus TOO FAR et BLIND ZONE : vus aussi. Pas vus : piste d'aéroport, AREA TOO CLOSE, RADAR SCAN WIDTH, entre deux PC.
  - **Coût mesuré en jeu** (mission CAPTEURS) : éventail RBM 0,6 à 1,1 s par passage (326 ms de calcul au premier, 110 à 190 ms ensuite) ; image de 10 NM : jet grossier 0,4 s, fine 6,0 s la première fois (2,1 s de calcul), 3,8 s ensuite (0,7 s). Les bâtiments déjà demandés au jeu sont gardés. Temps permis par pas : `budget`, `budget_vif`, `budget_loin`. Noté dans le journal, lignes « radar du sol ». Effet sur les images par seconde du jeu : pas mesuré.
  - **Cadence** : le poste occupé est rafraîchi 40 fois par seconde (`RADAR_IMAGE.pas`), les autres 4 fois.
  - **Caméra à côté du radar** (touches P, O, Espace) : `camera_radar`, `champ_camera`, `prendre_camera`, `mener_camera` et `curseur_camera` dans `Systems/operateurs.lua`, `cadre_camera` dans `Ecrans/operateur.lua`. Curseur vers caméra, ou l'inverse quand `ORD_TUR_MAIN` = 1. Vu en jeu.
  - **Direction regardée** : cadre de la prochaine zone et de la dernière sur la carte, petit plan sur l'image (`carre`, `zones`, `situer` dans `Systems/operateurs.lua`). Même règle de refus pour le cadre et pour l'ordre : `RADAR_IMAGE.etat`.
  - **Sens de l'écran** : `RADAR_IMAGE.tour_eventail` et `tour_image` disent de combien tourner ; le calcul se fait toujours « avion en bas ».
  - Pas de routes (0,4 ms par question, trop lent) ni de forêts (le jeu ne les donne pas).
- **Passerelle** : fichier `GlobalEyePasserelle.lua` dans `Saved Games\DCS\Scripts\Hooks` (accord de Luke du 25/12/2026). Donne la position des véhicules et navires. Demande un redémarrage de DCS après la pose ; en multijoueur, il faut que le serveur permette l'export des objets (jamais essayé). Détail : `CONTRAT_CAPTEURS.md`.
- **Postes arrière** : 5 pages par poste, petits afficheurs vivants (`Ecrans/operateur_petits.lua` : tension, chrono, radios, interphone). L'écran du bas des pilotes montre les mêmes images (pages 19 et 22 à 26, « poste 6 » dans `operateurs.lua`).
- **Caméra partagée** : `ORD_CAM` (poste qui la tient, 0 = libre), `OPSi_ATT` (poste en attente), voyants `LAMPE_OPi_CAMERA` et `LAMPE_OPi_CAMERA_ATT` (arguments 7x51 et 8x51), dans `Systems/operateurs.lua`. Vu en jeu, sur un seul PC.
- **Ailes souples** : `efm/src/souplesse.h` calcule la flèche de chaque aile (portance, carburant dans l'aile, turbulence), arguments 1721 et 1722 ; `scripts/edm/aile_souple.py` plie le modèle et tout ce qui y tient. 0,6 m au bout en croisière, 1,1 à 1,4 m entre 2 et 2,5 g : estimation. Banc : `ailes`, `gouvernes`, `decrochage`.
- **Empennage souple** : `queue` dans `efm/src/souplesse.h`, arguments 1726 (gauche) et 1727 (droite), 0,35 m au bout à fond ; 7 cm en tirant 2 g : estimation un peu forcée. Un os `PIVOT` porte les deux moitiés (argument 1723). Pièces arrachées : mêmes os que les ailes (`STABS` dans `degats.py`). Banc : `ailes`.
- **Vue sous la charge et sans oxygène** : `Systems/vue.lua` calcule (`S_NZ`, `S_HYPOXIE`), `Ecrans/VOILE_VUE` dessine trois voiles sur toute la vue (images : `outils/voile_vue.mjs`), `Ecrans/commun_page.lua` coupe les écrans (`MB_SAUT*`). Force : `reglages_vue.lua`. Le jeu ne permet pas de vrai flou à un mod. Essai : `outils/essai_vue.lua`. Pas encore vu en jeu, ni au casque VR.
- **Éclat des écrans** : voile noir `VOILE_<ÉCRAN>` posé par `Ecrans/commun_page.lua`, dessiné en mètres. Ne jamais rappeler `SetScale` en fin de page : il vaut pour toute la page.
- **Baisse de nuit** : `Systems/eclairage.lua`, table `NUIT` (part d'éclat retirée), selon l'heure de la mission. VTH : `ECLAT_VTH`, opacité posée par `Ecrans/briques.lua`.
- **Tablettes** : `Ecrans/tablette.lua` et `tablette_liste.lua`, pages dessinées par nous. `ccKneeboard` ne dessine rien sur nos écrans ; une matière `render_target_N` dans une page fait planter DCS.
- **Mise en route des écrans** : `Ecrans/demarrage.lua`, vue en jeu devant et aux postes.
- **Planchettes de vol** (28/12/2026) : une par place, `CDE_PLANCHETTE_G/D/OP1..OP5`, arguments 7984 à 7990. 0 / 0,5 / 1 : pilotes = tableau de bord / volant / côté ; arrière = au-dessus de l'écran / bureau / cuisses. Clic gauche : place suivante ; clic droit : précédente. La zone de clic `PTR_PLANCHETTE_*` est attachée à la planchette et la suit. Pose : `scripts/edm/planchettes.py`, modèle `blender/equipage/PLANCHETTES.blend` (projet PILOTE-3D). La feuille porte l'image `mfd3`, celle du bloc-notes du jeu : vu en jeu le 28/12/2026 aux postes pilote, copilote et opérateur 1, pages tournées avec les touches habituelles. Pas vu : la planchette pendant un mouvement du volant, le multijoueur.
- **Un seul pilote à la fois** (28/12/2026, essayé hors du jeu, pas encore à deux) : `QUI_PILOTE` (0 place gauche, 1 place droite) et `QUI_DEMANDE`, décidés par la place 1 dans `Systems/reseau.lua`. Clic au centre du volant (`PTR_VOLANT_G/D_CENTRE`) ou ordre `T_DEMANDE_COMMANDES` : celui qui n'a pas la main demande, celui qui l'a accepte par le même clic. Sans réponse en 12 s, la demande de la droite tombe, celle de la gauche (qui fait voler l'avion) aboutit. Équipier parti : la main revient à gauche.
  - Le manche de la droite voyage par nos messages (`M`, 20 fois par seconde au plus) et le modèle de vol (`suivre_mains`, `efm/src/dcs_entrees.h`) n'écoute que celui qui a la main ; passage adouci sur 0,6 s, gaz sans saut. La demande du jeu (1672) ne part plus que si rien n'entend le manche sur le PC de la droite. Le journal DCS le dit toutes les 20 s (« manche du copilote : … »). Essais : `essai_reseau.lua`, `banc.exe mains`.
- **Pieds des pilotes** (28/12/2026) : `scripts/edm/jambes.py` ajoute hanches, genoux et chevilles au squelette de PILOTE-3D au moment de l'export du poste, et calcule les mouvements d'après la place des pédales (chiffres en haut du fichier : à reprendre si le palonnier bouge). Arguments 4218 à 4222 (gauche) et 4318 à 4322 (droite), dans `cockpit/equipage_actions.json`. Règle dans `volant_pilotes.lua` (notre copie est en avance sur celle de PILOTE-3D) : deux mains sur le volant = pieds sur les pédales. Freins des pédales : `S_PEDALE_FREIN_G` et `_D`. Vu du dehors, les pieds restent au plancher.
- **Vie à bord** (28/12/2026) : visages, mains, casque, frappe, pause, café, cigare. `Systems/equipage_vivant.lua` (avec `vie_equipage.lua` et `volant_pilotes.lua`, fournis par PILOTE-3D, ne pas modifier ici) rend toutes les valeurs ; `corps.lua` l'appelle et écrit `MB_VIE_<place>_<ACTION>`.
  - Liste et numéros (4200 à 4899) : `cockpit/equipage_actions.json`, lue par `outils/generer_cockpit.mjs`. En plus : 4890 cigare au cendrier, 4891 en main, 4892 bouffée.
  - Rien de nouveau sur le réseau, sauf « je parle » (`MB_REGARD_PARLE` -> `TETE_<place>_PARLE`) : tout dépend de l'heure de la mission. Un personnage caché ne fait rien.
  - Export : `scripts/edm/cabine.py` lit `blender/equipage/COMPLET_*.blend` ; la souris suit la main (`cabine.souris`) ; insignes `EQUIPAGE_PATCH_*`, `_NOM_*`, `_GRADE_*` découpés par leur transparence, remplaçables par une livrée.
  - Pilotes (lot 2) : geste du casque d'Antoine actif ; celui de Stéphane coupé par `vivant.CASQUE[1] = nil` dans `corps.lua` jusqu'à l'accord de Luke ; petits gestes toutes les 75 s environ, jamais pour le joueur de ce PC.
  - Fil des pilotes : raideur `RAIDE` dans `fils_calcul.py` (sans elle il se replie). Bernard : tête complète (`TETES` dans `cabine.py`).
  - **Clic sur les tasses et les cigares** (28/12/2026, pas encore vu en jeu) : `PTR_CAFE_OP3/OP4`, `PTR_CIGARE_OP5` (cendrier), `PTR_BOITE_CIGARES_OP5`, posés par `cabine.zones` ; arguments 7991 à 7994. Chaque changement de `CDE_<nom>`, partagé entre joueurs, lance le geste (`demandes()` dans `corps.lua`, `h.demande` dans `equipage_vivant.lua` : ajout fait ici, à reprendre dans toute nouvelle livraison de PILOTE-3D). Le joueur assis là peut lancer le sien ; casque porté, pas de café et un message ; pendant la radio, il attend 12 s au plus.
  - `essai_capteurs.lua` se lance DCS fermé : jeu ouvert, 3 fautes sans rapport avec le code.
  - Vu en jeu, seul à bord : mains au volant et sur les cuisses, frappe, café, cigare, casque d'une opératrice, insignes. Pas vu : la bouche à la radio (il faut deux joueurs), le volant braqué.
- **Équipage** : `Systems/corps.lua` (appelé par `commandes_vol.lua`) montre le corps du joueur, sans tête ni casque, et le personnage entier à une place avant occupée par un autre joueur. Arguments 7905, 7906 (têtes), 7911 et 7912 (corps), 7913 et 7914 (casques), 1641 à 1644 et 1651 à 1654 (mouvements). Mains et bras suivent les arguments du volant.
  - **Tête du joueur** : `outils/passerelle/GlobalEyeTete.lua`, posé avec la passerelle, envoie la vue 40 fois par seconde (`GET1`, UDP 127.0.0.1:10321). Sans lui, le corps ne tourne pas. En vol, le jeu donne la caméra et l'avion à une image près, soit jusqu'à 2 m d'écart (mesuré) : cet écart est retiré, donc se pencher vers l'avant n'est suivi qu'au sol.
  - Le buste du joueur se tient 10 cm derrière ses yeux (`RECUL`) : plus près, on voit l'intérieur du col.
  - Maj droite + P (commande du jeu « Show Pilot Body », argument 7915) cache ou montre le corps.
  - Postes arrière 1 et 2 : opératrice (même modèle, le 2 décalé de 1,05 m), `MB_CORPS_A1`/`A2` (7916, 7918), `MB_PILOTE_A1`/`A2` (7917, 7919 : tête et casque), tête 1661 à 1664 et 1665 à 1668. Œil du joueur avancé de 5 cm (`mod/Views.lua`). `GLOBALEYE_PLACE`, donnée par la passerelle, dit à `GlobalEyeTete.lua` quelle place suivre. Postes 3 à 5 : personne. Pas encore vu en jeu.
  - Entre joueurs : chaque PC donne la tête de son joueur (`MB_REGARD_*`), message `T` vers la place 1, qui partage `TETE_<G|D|A1|A2>_*` ; environ 5 fois par seconde, lissé dans `corps.lua`. Volant et palonnier : calculés sur chaque PC d'après `MANCHE_*`.
  - Limites : la tête du voisin ne bouge pas en réseau ; l'équipage vu de dehors est figé. Essai hors jeu : `outils/essai_corps.lua`.
- **Page SURF** : `OPSi_SURF` (1 MIX, 2 SEA, 3 GROUND) trie les pistes d'un poste (`choisir_surface`, `Systems/operateurs.lua`). Touche console réappuyée, J (`T_EO_SURF`) ou menu ACTIONS. À ne pas confondre avec le mode du radar, commun à tous (`ORD_RADAR_MODE` : AIR, SURF, MIXED). Image fine reprise toutes les 10 s (`RADAR_IMAGE.repos`), calcul compris.
- **Taille de l'image fine (HRM)** : `T_EO_TAILLE_MOINS` et `T_EO_TAILLE_PLUS` (3825, 3826), fonction `taille_directe` dans `Systems/operateurs.lua`. Vu en jeu.
- **Essuie-glaces** : `scripts/edm/essuie.py`, arguments 1724 et 1725 (dehors), 7902 et 7903 (poste). Axe sur la tôle, sous le bord bas de la vitre et devant le pilote, balai déporté, comme sur un 747 ; 78° de balayage, 0,27 m² dégagés par vitre. Entre joueurs, seule la marche est partagée (`S_ESSUIE_M_G`/`_D` : 0, 1 lent, 2 rapide) ; chaque PC calcule le mouvement.
- **Gouttes** : le jeu en met sur toute matière « verre » du poste. `scripts/edm/pare_brise.py` découpe la zone balayée en 8 tranches par vitre ; `poste.h` (`S_ESSUYE_*`, partagés entre joueurs) cache une tranche au passage du balai, elle se remouille en une seconde environ (durée estimée). Vitre sans gouttes (collimateur) : matière ordinaire transparente. Essai : mission `GLOBALEYE_ESSAI_PLUIE`.
- **Volant** : seule l'animation est adoucie (`Systems/commandes_vol.lua` : zone morte, courbe, inertie) ; le pilotage ne change pas.
- **Laser** : tache créée par la passerelle ; vue en jeu (journal « laser : tache posée »).
- **Modèles allégés** : `scripts/edm/lod.py`, 150 809, 35 131 et 5 624 triangles, à partir de 150 m, 500 m et 2 km. Vus en jeu ; gain d'images par seconde non mesuré.
- **Dégâts** : table `Damage` de `mod/GlobalEye_FR.lua`, pièces par `scripts/edm/degats.py`, images par `outils/textures/degats.mjs`. Mission `GLOBALEYE_ESSAI_DEGATS`, vus en jeu.
- **Dégâts et vol** : 34 pièces, état dans `A.intact` (numéro de cellule du jeu), effet calculé par `bilan_degats` (`efm/src/systeme.h`) : portance, bascule, ailerons, stabilisateur, profondeur, dérive, direction, chacun à part. Banc `banc.exe degats` : bout d'aile, un aileron, toute la profondeur (reste le compensateur), direction, un demi-stabilisateur : rattrapables ; milieu ou emplanture d'aile, tout le stabilisateur, haut de dérive : perdu en 1 à 7 s. Vu en jeu, mission `GLOBALEYE_ESSAI_MISSILE` (9 kg près de l'aile droite) : bout arraché, sur le dos en moins de 10 s. Parts et bras estimés. Pas de rupture par survitesse ou facteur de charge ; un coup au but n'éteint pas encore radar ni postes.
- **Braquage au sol** : palonnier 65° à l'arrêt, puis limité à environ 0,2 g de côté (4° à 45 kt, 1° à 80 kt). Banc `banc.exe palonnier` ; vu en jeu à 13 kt et de 53 à 109 kt, sans toupie.
- **Pannes de l'éditeur** : table `Failures` du même fichier, reçues par `ed_fm_on_planned_failure`. Mission `GLOBALEYE_ESSAI_PANNES` : feu gauche, hydraulique 2 et générateur 3 vus en jeu.
- **Nuit** (mission `GLOBALEYE_ESSAI_PISTE_NUIT`) : gravures, écrans, VTH, phares et salle arrière vérifiés.

### Relief sur les écrans avant (28/12/2026)
- **Vue 3D coupée le 29/12/2026** (`vue_3d = false` dans `Cockpit/Scripts/relief_carte.lua`) : plantages signalés à deux. La cause trouvée depuis est ailleurs (échelle de vitesse envoyée en texte, corrigée en 0.3.7) ; la remettre demande l'accord de Luke et un essai à deux. `actif = false` coupe aussi la carte vue de dessus.
- **Vue de dessus** : fond de la carte de navigation, couleurs selon l'altitude, ombres. `Ecrans/relief_dessin.lua`, calcul dans `Systems/relief_carte.lua`.
- **Vue 3D** : fond de l'horizon artificiel (`Ecrans/adi.lua`), au choix, bouton `3D` de l'écran de vol. Page TERRAIN : le même horizon, en grand. Calculée depuis l'avion, seulement si un écran la montre.
- **Portée 75 km au plus** : lire le sol plus loin force DCS à charger le terrain (3 s d'arrêt). Au-delà, une bande de brume unie rejoint l'horizon.
- Zoom (0.3.7) : une image rapide (cases quatre fois plus larges, ou sol déjà lu à la portée au-dessus), puis l'image fine. Le sol de chaque portée reste en mémoire, la portée suivante se prépare au calme, et la lecture s'arrête même au milieu d'une rangée quand le temps du pas est écoulé (avant : 30 s à 7 images par seconde en passant à 320 NM). Essai : `outils/essai_relief.lua`.
- Réglages : `Cockpit/Scripts/relief_carte.lua`. Vu en jeu en montagne : 67 à 72 images par seconde.

### Limites connues
- Boutons : liste complète et classement dans `docs/BOUTONS.md` (`node outils/essai/audit_boutons.mjs`, 2 à 6 min). Sur 705 commandes : 474 agissent, 209 ne font qu'afficher ou allumer un voyant, 22 sont du mobilier. L'ancien contrôle `boutons_sans_effet.mjs` regarde seulement si le nom est cité : ne pas s'y fier seul.
- Modèle de vol : coefficients estimés à partir des chiffres publiés du Global 6500, sans données de soufflerie. Vitesses de décrochage calculées, sans source officielle. Vrille et décrochage profond simplifiés.
- Porte du poste : reliée (`S_PORTE_POSTE`, argument 7901), pas encore vue bouger en jeu. Bouts d'aile qui tombent et épave au sol : pas vus de près.
- Radar météo : mode, site et gain affichés, aucun écho dessiné.
- Tourelle : horizon penché en virage vers l'avant, pas d'infrarouge. Audio des opérateurs : affiché, sans son. 28 symboles au plus par écran.
- Radios : COM 1 et COM 2 reliées à DCS (`Radios/`, classe `avDefaultLuaRadio`, réglées par `Systems/radio.lua`). Le menu de la tour s'ouvre en jeu ; voix entre joueurs jamais essayée. En cas de plantage au chargement : `RADIOS_DU_JEU = false` dans `Radios/reglages_radio.lua`.
- VHF 3, HF, SATCOM, DME, MKR, ADF, haut-parleur, masque : choix publiés et affichés, sans effet dans DCS.
- Transpondeur et IFF : pas encore essayés en jeu. DCS n'a pas de transpondeur : les autres voient le nôtre par SRS (et LotATC) ; nous voyons le leur si le serveur du jeu a notre fichier et le fichier de clients de SRS (`docs/CONTRAT_CAPTEURS.md`).
- Laser et passerelle : essayés en solo seulement.
- Boutons « ALARME / ATTENTION » du bandeau : écrits en français dans la texture 3D.

### Contrat entre la DLL et les scripts
Lua vers DLL : `CDE_<bouton>` (position), `NB_<bouton>` (nombre d'appuis), `ENT_*` (manche, gaz, touches), `NAV_*`, `ILS_*`, `INVITE`. DLL vers Lua : `S_*` (valeurs affichées), `E_*` et `H_*` (positions des dessins), `VOY_*` (voyants), `CAS_*` (alertes), `ALIM_*` (courant).

### Partage entre joueurs
- La place 1 calcule tout et envoie l'état ; les autres affichent et renvoient leurs gestes, numérotés et confirmés. Une place invitée n'écrit rien (`muet` dans la DLL). Équipier non relié : son poste calcule seul.
- Voie « jeu » (défaut) : messages internes de DCS (`Scripts/RPC.lua`), portés par `outils/passerelle/GlobalEyePartage.lua`, posé avec la passerelle. Équipage reconnu par les places du serveur. L'hôte fait suivre s'il a le fichier, sinon essai de joueur à joueur (**non prouvé**). 4 ko/s par équipier, 12 au total. Cette voie n'est pas dans l'API publique : une mise à jour de DCS peut la casser.
- Voie « direct » : UDP vers l'adresse du pilote, réseau local ou VPN de jeu, avec un code d'équipage.
- Décision de Luke (27/12/2026) : pas de serveur à nous.
- Écrans de vol du copilote : message `W` à part (`Systems/vol_partage.lua`), une centaine de valeurs 10 fois par seconde, lissées à 40 Hz chez lui. Débit mesuré hors jeu : 9 ko/s pour un équipier, 22 pour six. Le journal du jeu dit toutes les minutes d'où vient l'assiette (« vol chez le copilote »).
- Bullseye et zones de l'éditeur : `outils/passerelle/GlobalEyeZones.lua` lit la mission chez chaque joueur (port 10322) et l'envoie au poste (`Systems/dessins.lua`, port 10323). Rien ne passe entre joueurs. Essai : `luae outils/essai_zones.lua [mission extraite d'un .miz]`.
- Protections au sol : état dans `efm/src/sol.h` (`S_SOL_*`), modèle `scripts/edm/sol.py` (arguments extérieurs 1728 à 1730), menu dans `mod/comm.lua`, où les numéros d'ordres 3849 à 3853 sont écrits en dur. Essai : `luae outils/essai_sol.lua`.
- `reseau_liste.lua` est généré : `luae outils/essai_dcs.lua liste` après tout ajout de valeur.
- Essayé dans DCS des deux côtés avec un joueur simulé sur le même PC. Vol à deux PC le 28/12/2026 (1 h 30, chacun son tour en place 1) : le partage marche ; commandes et casques à revoir, corrigés depuis, à revérifier à deux.

### Essais
- Hors jeu : `luae outils/essai_dcs.lua`, `essai_avion.lua`, `essai_reseau.lua` ; `efm/build/banc.exe <palier|pa|pique|decollage|ils|froid|pannes|croisiere>`.
- Dans le jeu : `outils/essai/telecommande.lua` appuie sur les boutons et relève les valeurs du vrai jeu, par le partage (mettre `voie = "direct"` dans la copie installée, puis réinstaller).

### Pièges de DCS
- Un essai hors jeu qui ouvre une vraie prise réseau parle au DCS ouvert sur le même PC (vu : touches qui basculent avant/arrière chaque seconde). `outils/ecrans/lfs_faux.lua` rend ces prises muettes.
- Un nouveau son (`sdef`) n'est lu qu'au lancement de DCS, pas au rechargement de la mission.
- Fiche de l'avion : une erreur Lua fait disparaître l'avion, remplacé par un A-10C. Lancer `essai_avion.lua`. Les cellules de dégâts des lignes de contact `Line_…` se donnent en **numéros**.
- Le modèle de collision doit porter les palpeurs `FRONT_WHEEL`, `LEFT_WHEEL`, `RIGHT_WHEEL`, sinon l'avion traverse le sol.
- Une seule page de dessin par écran ; chaque page est lue à part et repose ses propres réglages.
- VTH en milliradians : gains des mouvements = unités / 3000.
- **Écran écrit à l'envers** : constaté en jeu sur les trois écrans posés à plus d'un demi-mètre à droite de l'axe (cause interne au jeu inconnue, les repères du modèle sont bons). Panneau latéral et tablette du copilote : `ecran(nom, 180)` dans `device_init.lua` (demi-tour, `ry_l`). VTH : le demi-tour l'efface, celle du copilote est donc posée depuis le repère du pilote, décalée de 1,06 m (`sz_l`) ; ces repères sont fixes au poste (`exporter.py`), pas au bras.
- **Lettres coupées dans la VTH** : le jeu pose la boîte d'une lettre en bas de sa case. Boîte de toute la hauteur de la case, dessin au milieu (`outils/vth/police.mjs`).
- **Protections du pilote auto** (`efm/src/pilote.h`) : nez seulement, jamais les gaz. `S_PROT` : 1 = montée limitée, 2 = nez baissé, 3 = nez baissé gaz à fond ; bandeau du PFD et de la VTH à partir de 2.
- **FMS, actions EXEC** : neuf, dont suivre la route depuis un point (prépare seulement, NAV reste à presser) et monter ou descendre un point. Touches PREV WPT et NEXT WPT au bas des deux claviers (`scripts/edm/boutons.py`).
- Éclairage de la salle arrière : argument 7900 (1710 était déjà pris).
- Équipage : une entrée par siège dans `Views.lua` ; le jeu compte les sièges à partir de 0, la commande 1602 à partir de 1.
- `require("socket")` échoue dans le poste ; charger `bin-mt/lua-socket.dll` par `package.loadlib`.
- Tous les éléments d'une page ont le même `level` que le fond qui découpe (8 ici), sinon ils sont masqués.
- Un élément lit une valeur au moment où on la lui donne : remplir une liste à part, puis l'affecter. Ne jamais affecter `nil` à un élément (plantage).
- `ceSimpleLineObject` : `tex_params` obligatoire et matière sans image, sinon ligne invisible.
- Le jeu éclaircit les couleurs : les donner à la puissance 2,2.
- `%s` sur un paramètre numérique ou vide fait planter le jeu ; un texte tout en chiffres devient un nombre dès qu'un script Lua le pose (`h:set("160")`), même si le modèle de vol l'avait bien écrit en texte. Le jeu du copilote plantait ainsi à la première liaison en vol (0.3.6, échelle de vitesse). Donner un nombre et un format `%.0f` ; `lire_valeur` (`reseau.lua`) protège le reste. Revenu le 01/01/2027 sur la page ESM (relèvement `"305"`) : `mettre` (`operateurs.lua`) ajoute maintenant un tiret à un tel texte, et les essais s'arrêtent dessus (`outils/textes_ecran.lua`, liste `outils/textes_ecran.txt` refaite par `essai_dcs.lua`).
- `device_commands` n'existe qu'après le chargement de `Systems/commun.lua`. Un fichier de touches appelé par `dofile` ne voit ni `folder`, ni `_`, ni les `iCommand…`.
- Les vues enregistrées comptent à partir de 0 : `iCommandViewSnapView0` montre `SnapViews[1][1]`.
- Zone de clic d'un bouton = échelle de son connecteur `PTR_` dans l'EDM (sans échelle : cube d'un mètre, tous les boutons se recouvrent). `outils/zones_clic.mjs` calcule les tailles, `exporter.py` les pose. Une boîte par pièce (3 dimensions, marge 3 mm, 1 cm au moins), réduite si elle mord sur la voisine : clics sur la voisine 7,6 % → 0,1 % (calcul).
- Bouton ARRET / MARCHE / DEMARRAGE : deux `class_type.BTN` (un par clic), pas `BTN` + `TUMB` : le clic droit en `TUMB` ne coupait rien en jeu. L'APU part dès que le bouton quitte ARRET.
- Profil de touches selon la place : le jeu n'en prévoit qu'un par avion. Le mod envoie `GEI1|place` à la passerelle, qui remplace le calque `Input` de l'avion (`GlobalEye_FR` ou `GlobalEye_FR_ARRIERE`). Contrôle hors jeu : `outils/essai/profils.lua` ; en jeu : ligne « touches : » du journal.
- Numéros de commande (`command_defs.lua`) : jamais au-delà de 3999. Au-dessus, DCS transmet une valeur fausse (20,375 à l'appui, 20,25 au relâchement) : le relâchement passe pour un deuxième appui.
- Créer un calque de touches depuis le Hook : appeler d'abord `Input.Data.initialize`, sinon le calque existe mais reste vide.
- Portée du bras : variable `arm_length` (mètres) dans `clickable_defs.lua`. Sans elle, environ 1 m : les bords des consoles ne répondent pas. Ici 5.
- **Zone de clic sur une pièce mobile** (mesuré en jeu le 28/12/2026) : DCS la garde à sa place du chargement, même avec `updatable = true` ou `arg` = l'argument de la pièce. Il faut des zones fixes. Manettes de gaz : `PTR_TOGA_x_kk` et `PTR_AT_x_k` le long de la course, `Systems/touches.lua` (`clic_manette`) ne garde que celle où se trouve la manette.
- **Boutons des écrans arrière** (0.4.0) : une seule table, `Ecrans/boutons_operateur.lua`, dessinée par `Ecrans/operateur.lua` et lue par `Systems/ecran_clic.lua`. Ajouter un bouton = une ligne de cette table, sans nouvel export. Contrôle : `outils/essai_operateurs.lua` (chaque bouton, en plusieurs points, sur les cinq postes ; textes trop longs signalés).
- **Menu principal de DCS** : `mod/Skins/1`, images faites par `outils/menu_dcs.py`, déclarées dans `entry.lua` (`Skins`, puis `mount_vfs_texture_path` pour l'image de chargement).
- **Clavier NAME** : `OPSi_MENU` = 5, `Systems/ecran_clic.lua` (`ouvrir_nom`, `clavier_nom`), dessin `nommer_piste` dans `Ecrans/operateur.lua`. Noms partagés `OPNk_NUM` / `OPNk_T`, huit au plus.
- **Bullseye posé par un poste** : `BULL_ON`, `BULL_X`, `BULL_Z` (partagés), écrits par `BULLSEYE` dans `Systems/operateurs.lua` ; ils passent avant `EOP_BULL_*` (mission) dans `bullseye()` de `Systems/ecran_clic.lua`. Le point vient de `point_voulu`, comme pour une marque : curseur, piste choisie, ou sol sous la croix de la caméra.
- **Petite image de jour** : `MB_PETIT` = 1, même texture que la grande, recadrée au centre (`OP.petite.zoom`). Une seule caméra est calculée par le jeu : l'infrarouge en même temps que les couleurs en demanderait une seconde.
- **Route dans la caméra** : `RTC1` à `8` (partagés, posés par `Systems/navigation.lua` à la place 1), projetés par `Systems/points_camera.lua` avec la hauteur du sol, lue une seule fois par point et jamais au-delà de 60 km.
- **Écrans cliquables** : `scripts/edm/ecran_clic.py` pose une grille par écran. Arrière : `PTR_EC_<poste>_NNNN` (30 x 34) et `PTR_KB_<poste>_NN`, vers `Systems/ecran_clic.lua`. Avant : `PTR_EA_<écran>_NNN` (20 x 17, ECRAN_1 à 4), ordre `T_FACE_CLIC` (rang / 2000), `Systems/touches.lua` le dépose dans `FACE_CLIC` (molette : `FACE_MOLETTE`), lu par `Systems/ecrans.lua` puis `Systems/fenetres.lua`. À l'export, les dalles sont déjà ramenées à l'œil du pilote : `ecran_clic.py` leur rend leur place (0.3.2 : zones 11 m trop loin). Les 5 premiers clics sont notés dans `dcs.log` ; molette sur l'écran du bas : `T_FACE_MOLETTE`, portée.
- **Écrans avant découpables** : `FULL` visible dans tout découpage (titre des fenêtres sur les écrans 1 à 3, `titre` dans les réglages ; barre des boutons sur l'écran du bas), contrôlé zone par zone dans `outils/essai_dcs.lua`. Le cadre cache 16 à 19 pixels sur chaque bord des écrans 1 à 3 : `REDUIT` (0,972) serre l'image et les clics autour du centre. Places, boutons et vues dans `Ecrans/reglages_fenetres.lua` ; dessin `Ecrans/fenetres.lua`. Partagés : `FEN_<écran>` (disposition), `FEN_<écran>_<fenêtre>` (vue, 0 = liste), `ECL_<écran>` (éclat 0,2 à 1, multiplie la molette de l'écran dans `eclairage.lua`), `FEN_P*` (pistes les plus proches : ennemies, inconnues, puis les autres). Un écran en secours d'un autre (`VUE_ECRAN_n` non nul) ne répond pas aux clics.
- Images par seconde : `GlobalEyePasserelle.lua` les écrit dans `dcs.log` toutes les 30 s (`fluidité :`).
- `avSimpleRadar` ajoute une case `RADAR_CONTACT_xx` à chaque passage du faisceau, sans dire quel avion c'est ; `TIME` est l'âge de l'écho. Les gisements de `avSimpleRWR` sont inversés (`ECOUTE_JEU.sens = -1`).
- `Terrain` n'est pas une variable du jeu : `require("terrain")` dans chaque fichier.
- Police maison (`fonts`, image TGA) : la hauteur dessinée vaut 0,25 x le premier nombre de `stringdefs`. Prévoir dans l'image une marge qui prolonge chaque dessin, sinon les lettres voisines bavent. L'accolade `{` ne s'affiche pas.
- Police de la VTH : `node outils/vth/police.mjs` (lettres tracées au trait, image DDS de 1024 points, tailles réduites redessinées). `resolution` donne l'échelle, pas la taille de l'image. Viseur : 1 case = 3000 x `stringdefs` (déduit du gain mesuré, à confirmer en jeu).
- Captures d'écran de l'outil : JPEG, avec des carrés de 8 ou 16 points autour des couleurs vives. Ne pas les prendre pour un défaut du jeu.
- Matière de l'EDM sans image de couleur : elle sort beige en jeu. Toujours donner une image (`INT_NOIR_col` pour du noir).
- Maj+R ne recharge pas l'EDM : redémarrer le jeu.
- Image d'un écran : l'export l'avance de 1 mm devant sa dalle noire (`IMAGES AVANCEES`). Au même endroit, les deux se battaient selon l'angle de vue (grillage, clignotement).
- Maillage commun à plusieurs pièces (les cinq claviers) : `eclater` en fait une copie avant d'enlever les gravures, sinon les pièces suivantes les perdent. Contrôle : `RETRO` donne 11 pour chacun des arguments 8011 à 8015.
- Le jeu n'arrête pas les lumières aux parois : aucun feu extérieur en lampe ronde. `VERS_DEHORS` (exporter.py) en fait des projecteurs tournés vers le vide ; lampes de cabine à 1,7 m au plus sur le modèle extérieur. Refaire aussi `lod1` à `lod3` après un changement de feu.
- `outils/essai_dcs.lua` contrôle ces points, sauf la ligne et les couleurs : le lancer avant chaque essai.

## Suite conseillée
1. Avis de Luke sur le vol, les écrans et la VTH.
2. À deux PC : passation des commandes et geste du casque.
3. Tablettes des pilotes, balais d'essuie-glaces.

## À vérifier dans le jeu
- Le nombre d'écrans actifs en même temps et leur coût en images par seconde (page la plus lourde : 226 formes).
- `avSimpleRadar` voit-il les contacts en multijoueur ?
- L'effet des ordres 386, 389 et 408 sur un avion sans EFM.
- `get_mission_route()` en multijoueur, et le coût de `GetHeight` pour la page Terrain.
- Mod GlobalEye déjà installé : son capteur ne semble pas porter le même nom des deux côtés (`Erieye ER` et `Erieye_ER`). Non modifié.
