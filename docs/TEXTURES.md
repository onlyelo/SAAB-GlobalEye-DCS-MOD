# GlobalEye : textures

Pour texturer un autre appareil en réutilisant ces images : `textures/bibliotheque/METHODE.md` et `CATALOGUE.md` (hors dépôt ; catalogue refait par `node outils/textures/catalogue.mjs`, pioche par `outils/textures/piocher.mjs`).

Tout est calculé par des scripts : aucune photo, aucun téléchargement. Appliqué dans `blender/globaleye.blend` et dans la visionneuse le 24/12/2026 ; affiché dans DCS le 25/12/2026.

## Contenu de `textures/`
| Dossier | Contenu |
|---|---|
| `motifs/` | 62 motifs avec leur taille réelle (`motifs.json`), dont 2 masques de salissure |
| `gravures/` | 15 planches d'inscriptions du poste et des consoles, atlas des touches (4096 x 4096, lettres du clavier opérateur en bas) et des poussoirs |
| `exterieur/` | joints et rivets, trappes, salissures, et leur position (`structure.json`) |
| `marquages/` | cocardes, drapeaux, inscriptions, position (`placement.json`), livrées (`livrees.json`) |
| `materiaux.json` | la recette de chacun des 37 matériaux du modèle |
| `finales/` | images posées sur le modèle : peau 8192 px (`PEAU_<zone>_*`), autres matières, `matieres.json` (matière → images). `web/` : versions légères webp, `_4k` pour ordinateur |
| `apercu_*.png` | planches de contrôle |

Fichiers : `_col` couleur sRGB, `_nrm` normale OpenGL, `_roughmet` (rouge occlusion, vert rugosité, bleu métal), `_emi` éclairage.

## Comment c'est posé
- **Peau** : 6 zones (FUS_AV, FUS_AR, AILE_G, AILE_D, EMPENNAGE, MOTEURS), un dépliage unique chacune, tout est cuit dedans : peinture, patine, ombres douces, joints, rivets, trappes, salissures, marquages. `_RADOME` et `_POLI` utilisent les mêmes images.
- **Autres matières** : motif répété à l'échelle réelle, ou planche gravée (`PL_*`).
- **Écrans** : 24 pages dans une seule image, matière `INT_ECRANS`, emplacements dans `gravures/ecrans.json`. Les 5 écrans opérateur ont chacun leur maillage : ne pas les relier.
- Couche UV unique nommée `Float2`. Le GLB est exporté sans images ; la visionneuse les ajoute par nom de matière.

## Patine de l'extérieur (27/12/2026)
Avion en service et entretenu : propre à 10 m, de la matière à 1 m. Teinte moyenne inchangée (écart sous 3 %).
- `cuire_peau.mjs` calcule la patine à partir de la position sur l'avion, donc sans répétition : teinte propre à chaque tôle, crasse et filets derrière les joints (dans le vent ou vers le bas), rivets qui coulent, retouches de peinture, ventre gras, suie de l'APU (à droite), titane bleui au bout des nacelles, insectes et ternissure sur les bords d'attaque, tôles légèrement ondulées, brillance irrégulière.
- `structure.mjs` pose 219 salissures (coulures sous trappes, hublots et charnières, huile des nacelles, rails de volets, antidérapant et pas à l'emplanture). Atlas `exterieur/salissures` : 16 bandes, 2048 x 4096.
- Trop ou pas assez sale : dans `cuire_peau.mjs`, `fil` (filets), `liser` (joints), `vs` et `hu` (gras et huile du ventre), `pa` (suie de l'APU).
- Train, pneus, puits, tuyères : motifs répétés (`motifs.mjs`), donc pas de saleté placée à un endroit précis (poussière de frein sur une jante, par exemple).
- `apercu_avion.mjs [vues] [dossier images] [dossier sortie]` rend maintenant les images finales, avec des vues de près (`pres_*`) et en lumière rasante.

## Poste de pilotage (27/12/2026)
- `scripts/blender/235_finitions_poste.py` : volants gainés de cuir cousu, sièges, platines, collimateur. Aperçus : `scripts/blender/apercu_interieur.py`.
- Ombres douces cuites : `OMBRES=1 ... exporter.py -- cockpit`, puis `dds.mjs OMBRES`. Force dans `scripts/edm/ombres.py`.
- Trop sombre ou trop clair : teintes de base dans `motifs.mjs`, facteurs par matière dans `finaliser.mjs`.

## Langue des inscriptions
- **Poste et consoles : en anglais** (25/12/2026), abréviations d'avion d'affaires (FLC, YD, AT, ANTI-ICE, RAT, WARNING / CAUTION...). Clavier des opérateurs en QWERTY.
- Restent en français : bulles d'aide (`titre`), noms de touches du jeu, identifiants des scripts, marquages extérieurs.
- Tablettes et petits afficheurs des consoles (atlas `INT_ECRANS`) : en anglais. Les grandes pages de cet atlas restent en français mais ne sont plus visibles (écrans dessinés par le jeu).
- Textes à modifier dans `gravures_donnees.mjs` (NOMS, POS, PLANCHES, CLAV, AUD, PAGES), `gravures_consoles.mjs` et `touches.mjs` (OP, VO, BAS, HAUT, CL).
- `touches.mjs` : les clés de case restent en français, elles fixent la place dans l'atlas, donc les UV du modèle. Ne pas les traduire.

## Refaire
`node outils/textures/<script>.mjs`, dans cet ordre : `gravures`, `touches`, `motifs`, `exterieur`, `marquages`, `structure`, `materiaux`, `cuire_peau` (tout 8192, 25 s), `ecrans`, `finaliser`, puis `apercu_gravures`, `apercu_motifs`, `apercu_exterieur`, `apercu_marquages`, `apercu_avion`.
**Si la géométrie change**, réexporter le GLB puis relancer `gravures`, `touches`, `structure`, `cuire_peau` et `finaliser` : les positions en dépendent.

Inscriptions seules : `gravures`, `touches`, puis `finaliser.mjs "^PL_|^INT_TOUCHES|^INT_POUSSOIRS"`, `apercu_gravures` et `dds.mjs` avec le même filtre.

Format du jeu : `node outils/textures/dds.mjs [filtre]` écrit `mod/Textures/gefr_*.dds` (BC7 pour couleur, émission et rugosité ; BC5 pour les normales, vert inversé ; rugosité ramenée à 4096).

## Reste à faire
- Conversion au format du jeu faite (`outils/textures/dds.mjs`). À juger de près en jeu : les verres.
- Pages d'écrans : images fixes et fictives, à animer avec les scripts `mod/Cockpit/Scripts/Ecrans`.
- Livrée à motif pixel : posée le 29/12/2026 (`GRAINE=41 node outils/textures/cuire_peau.mjs tout 8192 pix`, puis `dds.mjs "^PEAU"`). Trois gris, carrés de 15 cm, jamais de ton sombre sous « ARMÉE DE L'AIR ET DE L'ESPACE ». Ancienne livrée unie : `textures/peau_unie/` (hors dépôt).
- Panneau supérieur : les boutons sont tournés de 180° (repère vers le bas, OFF à droite). Les gravures suivent ; relancer `gravures` et `touches` si on les retourne.
- Commande de roue avant : seuls L et R sont gravés, la place manque pour son nom.
- Découpe en vague des capots de nacelle : non faite, joints droits.
- Marquages, codes et insigne sont fictifs ; pressions et valeurs indicatives.
