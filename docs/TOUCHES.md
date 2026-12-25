# GlobalEye : touches et prise en main

**Clavier français :** DCS nomme les touches comme sur un clavier américain. Ce tableau donne la touche **à presser sur ton clavier AZERTY** ; le nom vu dans les réglages DCS est entre parenthèses quand il diffère.

## L'essentiel
| Action | Touche |
|---|---|
| **Démarrage automatique complet** (rappuyer = interrompre) | Windows gauche + Début (`LWin + Home`) |
| Arrêt automatique complet (au sol) | Windows gauche + Fin (`LWin + End`) |
| Tangage, roulis | flèches |
| Palonnier | W / X (`Z / X`) |
| Gaz, continu | + / − du pavé numérique |
| Gaz, par crans de 5 % | Page haut / Page bas |
| Train | G |
| Volets : sortir d'un cran / rentrer d'un cran / tout sortir | F / Ctrl gauche + F / Maj gauche + F |
| Aérofreins | B |
| Freins (garder appuyé) | Z (`W`) |
| Frein de parc | Maj gauche + Z (`LShift + W`) |
| Inverseurs de poussée | Alt gauche + R |
| Démarrer les deux moteurs | Maj droite + Début |
| Moteur gauche : démarrer / arrêter | AltGr + Début / Fin |
| Moteur droit : démarrer / arrêter | Ctrl droite + Début / Fin |

## Pilote automatique
| Action | Touche |
|---|---|
| Pilote auto : engager / couper | Q (`A`) |
| Coupure (bouton du volant) | Alt gauche + Q (`LAlt + A`) |
| Automanette | Maj gauche + Q (`LShift + A`) |
| Décollage / remise des gaz (TOGA) | Alt gauche + T |
| Cap / Route / Approche | Alt gauche + 1 / 2 / 3 |
| Tenir l'altitude / Vitesse verticale | Alt gauche + 4 / 5 |
| Monter ou descendre à vitesse tenue / Profil vertical | Alt gauche + 6 / 7 |
| Directeur de vol | Alt gauche + 8 |

Cap, vitesse et altitude choisis : molettes du bandeau, à la souris (assignables aussi aux manettes).

## Navigation, vues, places
| Action | Touche |
|---|---|
| Point suivant / précédent | Alt gauche + N / Alt gauche + Maj gauche + N |
| Portée de la carte | Alt gauche + V |
| Vues rapides : planche, navigation, pylône, console gauche, plafond, écran de vol | Ctrl gauche + 1 à 6 (garder appuyé) |
| Écran de navigation, à garder / retour | Alt gauche + J / H |
| **Place suivante** | Alt gauche + P |
| Pilote, copilote, opérateurs 1 à 5 | 1 à 7 |

## Un premier vol en cinq minutes
1. Mission `GLOBALEYE_ESSAI_FROID` : Windows gauche + Début, puis attendre « Démarrage auto terminé ».
2. Ou `GLOBALEYE_ESSAI_PISTE` : moteurs déjà en marche. Gaz à fond, tirer doucement vers 130 nœuds, train rentré (G), volets rentrés (Ctrl gauche + F).
3. Q pour le pilote auto, Maj gauche + Q pour l'automanette, Alt gauche + 2 pour suivre la route.
4. Approche : `GLOBALEYE_ESSAI_ILS`. Q, Maj gauche + Q, Alt gauche + 4 (rester en palier), puis Alt gauche + 3 : l'avion capture l'axe et le plan de descente tout seul. Sortir les volets et le train, puis descendre la vitesse choisie vers VREF + 5 (VREF est affichée sur l'écran de vol). À 200 pieds (« MINIMUMS »), couper le pilote auto, arrondir doucement, puis freiner.

## Manettes
Les axes du manche, du palonnier et des **deux manettes de gaz séparées** s'assignent dans les réglages DCS, avion « GlobalEye ». Rien n'a été changé dans les réglages des autres avions.

## Voler à plusieurs
DCS partage la position de l'avion, pas les boutons ni les écrans d'un mod : c'est le mod qui s'en charge. Ce partage est **coupé par défaut**. Pour l'activer, chaque joueur modifie `Cockpit/Scripts/reglages_reseau.lua` dans le dossier du mod :
- `actif = true` ;
- chez les équipiers, `adresse_pilote` = l'adresse du PC du pilote ; chez le pilote, `ecoute = "*"` ;
- le même `code` pour tout le monde, à changer avant de jouer.

Les messages ne sont pas chiffrés : à n'utiliser qu'en réseau local ou par un réseau privé (VPN) entre amis, sans ouvrir de port sur la box. Essayé seulement à l'intérieur d'un PC, avec un équipier simulé ; jamais entre deux vrais joueurs.
