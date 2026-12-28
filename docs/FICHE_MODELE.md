# GlobalEye : fiche du modèle 3D

Base Global 6500, version française. Fichier : `blender/globaleye.blend` (Blender 4.1).

## Étapes
1. Formes et proportions extérieures : validées par Luke
2. Pièces mobiles, train, capteurs, feux : validés par Luke
3. Cockpit cliquable et cabine (5 consoles) : validés par Luke, puis passe de détails le 24/12/2026 (à regarder par Luke)
4. **Textures et matériaux EDM : en cours** (`docs/TEXTURES.md` à venir, fichiers dans `textures/`)

## Cotes contrôlées
| Cote | Modèle | Officiel |
|---|---|---|
| Longueur | 30,30 m | 30,3 m |
| Envergure | 28,74 m | 28,7 m |
| Hauteur (sommet de dérive) | 7,81 m | 7,8 m |
| Radar | ≈ 9,9 m | ≈ 10 m |
| Soufflante | 1,23 m, 24 aubes | 1,23 m, 24 aubes |

Mesurées sur les captures, faute de source officielle (précision ≈ 5 cm) : diamètre du fuselage 2,69 m, empattement 13,2 m, plan horizontal 9,8 m. Les dérives auxiliaires montent à 8,14 m.
Contrôle visuel : `rendus/comparaison_v*.png` (rouge = référence seule, cyan = modèle seul).

## Repère
Nez vers +X, gauche +Y, haut +Z, en mètres. Sol à Z = -2,735. Aucune échelle ni rotation résiduelle.
Passage des mesures au modèle : `X' = 1,0405 X + 14,4 ; Y' = 1,0437 Y ; Z' = Z - 0,665`.

## Scènes et collections
- Scène principale : `Export > LOD_0_300` (345 objets, ≈ 359 000 triangles). Budget extérieur final visé : 400 000 à 600 000.
- `_CONSTRUCTION` : surfaces lisses de référence, à ne pas exporter.
- Scène `RENDU` : studio photo. Scène `COMPARAISON` : superposition aux captures.
- Les pièces mobiles ont leur origine sur l'axe de rotation ; l'axe est dans la propriété `axe`.

## Découpage et arguments prévus
Numéros relevés dans des mods existants, à revérifier avec ModelViewer2 au moment de l'export.

| Zone de dégâts | Pièces | Cellule | Argument |
|---|---|---|---|
| Nez | NEZ_RADOME | 0-2 | |
| Cockpit | CABINE_PILOTAGE | 3 | |
| Cabine | FUSELAGE_AV / CENTRE / AR | 4, 5 | 154, 153 |
| Moteurs | NACELLE_G/D_* | 11, 12 | 167, 161 |
| Ailes | AILE_G/D_INT / MED / EXT | 23, 24, 29, 30, 35, 36 | 225 G, 215 D |
| Ailerons | AILERON_G/D | 25, 26 | |
| Volets | VOLET_G/D 1-2 | 37, 38 | |
| Dérive | DERIVE_BAS / HAUT | 43 | 243 |
| Plan horizontal | STAB_G/D_INT / EXT | 45-48 | 236 G, 234 D |
| Profondeur | PROFONDEUR_G/D | 49, 50 | |
| Direction | GOUVERNE_DIRECTION | 53, 54 | 247 |
| Queue | CONE_QUEUE, APU | 55-57 | 81, 158, 157 |
| Roues | ROUE_AV_*, ROUE_PRINC_* | 83-85 | 134, 136, 135 |

Feux : 190 rouge gauche, 191 vert droite, 192 blanc arrière, 208/209 phares ; liste complète (tableau « Lampes ») dans `docs/COMMANDES_COCKPIT.md`.

## Pièces mobiles
Ailes souples dans le jeu seulement : arguments 1721 (gauche) et 1722 (droite), calculés à l'export par `scripts/edm/aile_souple.py` ; stabilisateur mobile : 1723. Boutons CAM des postes : voyant vert 7x51, orange 8x51.

Réglages portés par chaque pièce : `axe`, `cmd` (commande), `deg` (débattement), `glisse` (déplacement en m), `cles` (séquence temps/valeur qui multiplie les deux).

| Commande | Pièces | Débattement |
|---|---|---|
| volets | VOLET_*1, VOLET_*2 + RAIL_VOLET_* | 32° et 35°, avec recul |
| becs | BEC_* 1-4 | 20° |
| spoilers | SPOILER_* 1-6 | 45° |
| ailerons, profondeur, direction | une pièce par gouverne | 22°, 22°, 28° |
| train | jambes, contrefiches, trappes et leurs vérins ; à l'avant, `TRAPPE_JAMBE_AV` (charnière arrière) tirée par `BIELLE_TRAPPE_AV`, sans vérin | 79° principal, 105° avant |
| amortisseurs | tiges, compas (principaux et avant) | de -0,4 (enfoncés de 6 cm) à 1 (détendus de 16 cm), 0 = au sol |
| orientation_roue, roues | DIRECTION_AV, roues | 65° pour la roue avant |
| porte | porte, escalier en deux volées, rampes | 143° |
| soufflantes | SOUFFLANTE_G/D | rotation continue |
| boule_azimut, boule_site | EO_AZIMUT, EO_BOULE | tour complet, 90° |

## Intérieur
| Collection | Contenu | Triangles |
|---|---|---|
| `COCKPIT_0` | planche, 4 grands écrans, pylône, panneau supérieur, viseur tête haute, volants, palonniers, sièges, casques, masques, extincteur, disjoncteurs | 179 000 |
| `CABINE_0` | entrée et office, repos (6 fauteuils), 5 consoles opérateur, baies électroniques arrière | 321 000 |

- 678 commandes (428 au poste, 250 aux consoles), 21 écrans, 19 systèmes : tableau dans `docs/COMMANDES_COCKPIT.md`. Contrôle du 24/12/2026 dans la visionneuse : toutes atteignables au clic, crans et butées respectés, aucun numéro en double dans le poste.
- Réglages en plus de ceux des pièces mobiles : `clic` (zone cliquable), `arg`, `typ`, `noms` (positions), `defaut`, `vmin`, `vmax`, `pas`, `titre`, `systeme`, `lampe` (= arg + 2000), `arg2` (= arg + 3000), `cache`, `groupe` (une seule touche enfoncée à la fois), `page` (page affichée sur l'écran du poste).
- Types : BOUTON et POUSSOIR (reviennent), BASCULE2 et BASCULE3 (restent), BASCULE3R (revient au centre), SELECTEUR (crans), AXE et LEVIER (continus), MOLETTE_P (rotation + appui), CACHE (protège un interrupteur).
- Consoles opérateur : 50 commandes par poste, objets `CB_OP<poste>_*`, maillages `OP_*` partagés par les 5 postes, arguments 5101 à 5550, système `OPERATEURS` (`Systems/operateurs.lua`, écrit à la main). `CONSOLE_AVANT` et `CB_CASQUE_AVANT` : anciens maillages gardés dans le fichier Blender. Clavier, souris et boutons du casque ne sont pas cliquables.
- Dans la visionneuse, les touches des consoles ne se dessinent que de près, l'heure et les radios sont fixes.
- Équipage : `blender/equipage/PILOTES_DCS.blend`, copie du projet PILOTE-3D (base MetaHuman). Au poste, collection `PILOTES`, animée ; dehors, `PILOTES_LOD1`, figée. Homme n° 1 à gauche, homme n° 2 (barbu, textures `EQUIPAGE_P2_*`) à droite : même corps, seuls la tête et la forme du casque changent. Femme n° 1 au poste arrière 1 (`blender/equipage/FEMME1_ARRIERE.blend`, textures `EQUIPAGE_P3_*`) et femme n° 2 au poste arrière 2 (`FEMME2_ARRIERE.blend`, textures `EQUIPAGE_P5_*`) ; homme n° 3 au poste arrière 5 (`HOMME3_ARRIERE.blend`, textures `EQUIPAGE_P4_*`), avec cendrier et cigares toujours visibles, cigare allumé et fumée (argument 7940, en boucle dans `Systems/corps.lua`) quand il est là ; œil du joueur avancé de 10 cm à ce poste (`mod/Views.lua`). Homme n° 5 au poste arrière 3 (`HOMME5_ARRIERE.blend`, textures `EQUIPAGE_P7_*`), homme n° 4 au poste arrière 4 (`HOMME4_ARRIERE.blend`, textures `EQUIPAGE_P6_*`), yeux du joueur alignés sur les leurs. Prénoms (validés par Luke) : Antoine et Stéphane devant (plaques `ETIQUETTES_PILOTES.blend`), Élodie, Inès, Yannick, Hugo et Bernard aux postes 1 à 5 (post-it `POSTITS_ARRIERE.blend`), posés par `prenoms` de `cabine.py`. Places et arguments dans `ARRIERE` de `scripts/edm/cabine.py`. Corps complet, tête et casque légers, dans le poste seulement (pas vue de dehors) ; Le casque posé se cache quand il est porté. Contact connu : le chignon de la femme n° 2 entre de 2 cm dans l'appuie-tête, tête levée à plus de 75 %.
- Portes intérieures : butées en caoutchouc côté avant (`joints` dans `scripts/edm/cabine.py`), le jour ne passe plus autour.
- Trappe, porte principale et escalier existent aussi dans le modèle extérieur, dessiné en même temps : ceux du poste sont avancés de 8 mm (`vers_l_interieur`), sinon ils clignotent.
- Volants, colonnes, palonniers, manettes, leviers de train, volets et aérofreins suivent les mêmes commandes que l'extérieur.
- `REPERE_OEIL` : point de l'œil du pilote. Dans DCS, le cockpit sera un fichier EDM séparé.

Essai dans la visionneuse : `visionneuse/`, configuration `globaleye`, http://localhost:3040. Sur tablette et téléphone : page publique (lien rendu public par Luke), https://claude.ai/artifact/T2pEjgBYo1RqTxaAJP2VKg, à mettre à jour après un export (`node outils/partager.mjs`, puis republier `index.html`, `modele.json`, `textures.json` et `textures_4k.json` ; pas de `.glb`, claude.ai ne le livre pas aux visiteurs) (appui court = clic gauche, appui long = clic droit, pincement = zoom).

## Hypothèses et limites connues
- Sens de rentrée du train et cinématique des trappes : déduits de la place disponible, aucune source publique trouvée.
- Débattements des gouvernes : valeurs usuelles, pas des chiffres constructeur.
- Contacts restants : charnières des trappes et de la porte ; la tige principale effleure le bord du puits d'environ 1 cm et les pneus avant le fond du puits d'environ 3 mm pendant la rentrée.
- Escalier : marches de 20,8 cm, la dernière à environ 20 cm du sol.
- Intérieur : dispositions approchées d'après photos publiques (planche Bombardier Vision, cabine de mission), sans plan coté. Les pages d'écrans sont fictives et fixes.
- Contacts restants à l'intérieur : charnières des deux portes intérieures.
- La cabine pèse 321 000 triangles pour 150 000 visés : armoires et consoles à alléger avant l'export.
- Essayé dans DCS le 25/12/2026 : extérieur de jour et de nuit, poste de pilotage, position de l'œil, écran de navigation. Trois commandes cliquées avec succès (levier de train, interrupteur de phare, viseur). Volants animés, antenne et images par seconde : pas encore contrôlés en jeu.

## Préparation DCS
- `outils/generer_cockpit.mjs` lit `export/globaleye.glb` et écrit `cockpit/commandes.json`, `mod/Cockpit/Scripts/*.lua` et le tableau des commandes. À relancer après chaque export. Ne pas modifier à la main les fichiers qu'il écrit.
- Écrits à la main : `clickable_defs.lua`, `Systems/commun.lua`, `Ecrans/commun_*.lua`.
- Écrits à la main aussi : `Systems/feux_ext.lua` (interrupteurs → feux du modèle extérieur, clignotement) et `Systems/eclairage.lua` (molettes → lampes du poste).
- `outils/essai_dcs.lua` : essai des scripts avec le Lua de DCS, 0 faute. C'est une simulation, pas un essai dans le jeu.
- `blender/globaleye_edm.blend` : copie de travail où chaque pièce mobile porte son animation `<argument>_<PIECE>` (773 pièces, 710 arguments, 40 lampes dont l'énergie suit l'argument ; image 100 = 0, image 200 = 1, image 0 = -1). Elle se régénère depuis `globaleye.blend` (dernier script de `scripts/blender/`), ne pas la modifier.
- Écrans : une pièce par écran, nom `ECRAN_*`, `AFF_*` ou `VERRE_VISEUR`, avec un dossier du même nom dans `Ecrans/`.

Systèmes embarqués (30 systèmes, 96 pages d'écran, recherches radar, optronique et navigation, ordre) : voir `docs/SYSTEMES.md`. Les pages se dessinent dans `outils/ecrans/` ; celles du poste avant et des 5 consoles sont maintenant de vraies pages Lua.

## Export vers DCS
Blender 4.5.18 LTS portable (`logiciels/`, réglages à part, Blender 4.1 intact) avec l'exportateur EDM officiel (usage personnel non commercial).
Refaire l'essai en jeu, dans l'ordre :
1. `logiciels/blender-4.5.18-windows-x64/blender.exe -b blender/globaleye_edm.blend --python scripts/edm/exporter.py -- exterieur` (30 s), `-- collision` (2 s) et `-- cockpit` (10 s) : écrit `mod/Shapes/` et `mod/Cockpit/Shapes/`. Le .blend n'est pas modifié. Après toute reprise de l'extérieur, refaire aussi les modèles allégés : `-- lod1`, `lod2`, `lod3`, `epave`, `bout_g`, `bout_d` (10 à 35 s chacun, `scripts/edm/lod.py`). Dégâts visibles et cassures : `scripts/edm/degats.py`, mêmes arguments que `Damage` dans `mod/GlobalEye_FR.lua` ; textures `outils/textures/degats.mjs`.
2. `node outils/textures/dds.mjs [filtre]` (25 s) : `textures/finales/*.png` vers `mod/Textures/gefr_*.dds`.
3. `node outils/installer_mod.mjs` : copie dans `Saved Games/DCS/Mods/aircraft/GlobalEye_FR`, seulement ce qui a changé.
4. `node outils/essai/mission.mjs <dossier>` : écrit les missions `GLOBALEYE_ESSAI`, `_NUIT`, `_PILOTE` (en vol, route), `_FROID` (parking), `_PISTE` (décollage), `_PLUIE` (piste sous la pluie) et `_ILS` (approche) à partir d'une mission du Caucase décompressée.
- Fiche de l'avion : `mod/GlobalEye_FR.lua` (7 places, modèle de vol dans `efm/`). Déclaration : `mod/entry.lua`.
- Œil du pilote : (11.10, 0.61, −0.53) dans le repère du jeu. Le même point est dans `mod/Views.lua`, dans `OEIL` de l'exporteur et dans `outils/generer_cockpit.mjs`. Pour changer seulement l'angle ou le recul, toucher la ligne `[13]` de `mod/Views.lua`.
- Luminosité des écrans et inscriptions du poste : `CLARTE_POSTE` dans l'exporteur.
- Relire après une modification : Maj+R en vol pour les scripts du poste ; redémarrer DCS pour les touches, les vues, la fiche de l'avion et le modèle 3D.
- Matières converties à l'export : tout ce qui s'éclaire suit son argument de feu ; pièces vues des deux faces ; intérieur fixe affiché à moins de 60 m, caché au poste (argument 114).

## Lumières
- 40 lampes dans Blender : collections `LUMIERES_EXT` (19) et `LUMIERES_INT` (21). Propriétés : `feu`, `cd` (candelas), `ang`, `portee`, `arg_lum`, `rythme`, `groupe`, `coul`. Énergie Blender = `cd` × 4π.
- Exporter le GLB avec `export_lights=True`, collections de lampes comprises.
- Arguments : poste = numéro de la molette + 2000 ; extérieur 1709 phares du train avant (`LUM_TRAIN_G/D`, une lampe par phare), 1710 cabine, 1711 abat-jour des consoles vus du dehors, 1712 projecteurs d'aile, 1713 projecteurs de dérive.
- `mod/lumieres.lua` (généré) déclare les feux au jeu : `lights_data = GLOBALEYE_LUMIERES` dans la fiche de l'avion.
- Dans le poste du jeu (EDM du cockpit), la salle arrière s'éclaire avec l'argument 7900 (1710 y est déjà pris) : `LUM_CABINE` dans `Systems/operateurs.lua`.
- Ligne des feux (`241_ligne_des_feux.py`, après 236, 238, 239, 240) : rotatifs `FEU_NAV_MODE`, `FEU_BALISE_MODE`, `FEU_ECLAT_MODE` (arguments 7971 à 7973), rythmes dans `Systems/feux_ext.lua`.
- Après tout bouton ajouté ou déplacé : `outils/zones_mesurer.py` (Blender, sur `globaleye_edm.blend`), `node outils/zones_clic.mjs`, puis export du poste.
- Bandes de formation (200) : bouton rotatif `CK_FEU_FORMATION` au plafond (argument 7950, `scripts/blender/239_feu_formation.py`). Pas de commande au poste pour la cabine (1710) : visionneuse seulement. Chaque console a sa touche LAMPE et sa molette (arguments 7113 à 7513).
- Visionneuse : `visionneuse/lib/lumieres.js` (ambiances, réglages, tri des lampes intérieures et extérieures).

## Textures
Voir `docs/TEXTURES.md`.

## Scripts
`scripts/blender/` : scripts exécutés aux étapes 1 à 3 et de la passe de détails, dans l'ordre. `scripts/*.mjs` : mesures sur captures.
Les captures de référence servent de guide de proportions et de qualité ; elles ne se publient pas.
