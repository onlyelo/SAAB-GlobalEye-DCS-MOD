# Commandes du poste GlobalEye

Fichier généré par `outils/generer_cockpit.mjs`.

884 commandes, 42 écrans, 249 voyants.

## AIR

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1469 | Chauffage poste (`PTR_CHAUFFAGE_POSTE`) | molette à butées | 0 à 1 |  | 0 |
| 1502 | Chauffage sièges (`PTR_CHAUFFAGE_SIEGES`) | molette à butées | 0 à 1 |  | 0 |
| 1733 | Air moteur gauche (`PTR_AIR_MOTEUR_G`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 |  | 0.1 |
| 1734 | Air APU (`PTR_AIR_APU`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 |  | 0.1 |
| 1735 | Air moteur droite (`PTR_AIR_MOTEUR_D`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 |  | 0.1 |
| 1736 | Conditionnement gauche (`PTR_CONDITIONNEMENT_G`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 | 9564 | 0.1 |
| 1737 | Intercommunication (`PTR_INTERCOMMUNICATION`) | sélecteur à crans | FERMEE = 0, AUTO = 0.1, OUVERTE = 0.2 |  | 0.1 |
| 1738 | Conditionnement droite (`PTR_CONDITIONNEMENT_D`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 | 9565 | 0.1 |
| 1766 | Pressurisation mode (`PTR_PRESSURISATION_MODE`) | sélecteur à crans | AUTO 1 = 0, AUTO 2 = 0.1, MANUEL = 0.2 | 9566 | 0 |
| 1772 | Refroidissement mission (`PTR_REFROIDISSEMENT_MISSION`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3772 | 0 |
| 1773 | Masques largage (`PTR_MASQUES_LARGAGE`) | bascule 2 positions | AUTO = 0, LARGAGE = 1 | 9585 | 0 |
| 1791 | Temp poste (`PTR_TEMP_POSTE`) | molette à butées | 0 à 1 |  | 0 |
| 1793 | Temp mission (`PTR_TEMP_MISSION`) | molette à butées | 0 à 1 |  | 0 |
| 1794 | Temp arriere (`PTR_TEMP_ARRIERE`) | molette à butées | 0 à 1 |  | 0 |
| 1795 | Pressurisation secours (`PTR_PRESSURISATION_SECOURS`) | bascule 2 positions | NORMAL = 0, SECOURS = 1 | 9567 | 0 |
| 1796 | Pressurisation manuel (`PTR_PRESSURISATION_MANUEL`) | bascule 3 positions, retour au centre | DESCENTE = -1, NEUTRE = 0, MONTEE = 1 |  | 0 |
| 1797 | Vanne 1 (`PTR_VANNE_1`) | bascule 2 positions | FERMEE = 0, OUVERTE = 1 | 9568 | 0 |
| 1798 | Vanne 2 (`PTR_VANNE_2`) | bascule 2 positions | FERMEE = 0, OUVERTE = 1 | 9569 | 0 |
| 1813 | Cache masques largage (`PTR_MASQUES_LARGAGE_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 9367 | Air : recirculation (sans effet) (`PTR_AIR_RECIRC`) | poussoir maintenu | MARCHE = 0, ARRET = 1 | 9578 | 0 |
| 9368 | Air : melange chaud (sans effet) (`PTR_AIR_MELANGE`) | poussoir maintenu | MARCHE = 0, ARRET = 1 | 9579 | 0 |
| 9369 | Air dynamique de secours (sans effet) (`PTR_AIR_DYNAMIQUE`) | poussoir maintenu | FERME = 0, OUVERT = 1 | 9580 | 0 |
| 9370 | Cache air dynamique (`PTR_AIR_DYNAMIQUE_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 9371 | Pressurisation auxiliaire (sans effet) (`PTR_AIR_PRESS_AUX`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 9581 | 0 |
| 9372 | Cache pressurisation auxiliaire (`PTR_AIR_PRESS_AUX_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 9373 | Temperature manuelle gauche (sans effet) (`PTR_TEMP_MANUEL_G`) | bascule 3 positions, retour au centre | FROID = -1, NEUTRE = 0, CHAUD = 1 |  | 0 |
| 9374 | Temperature manuelle droite (sans effet) (`PTR_TEMP_MANUEL_D`) | bascule 3 positions, retour au centre | FROID = -1, NEUTRE = 0, CHAUD = 1 |  | 0 |
| 9375 | Groupes de conditionnement : debit (sans effet) (`PTR_AIR_GROUPES`) | sélecteur à crans | FAIBLE = 0, NORMAL = 0.1, FORT = 0.2, MANUEL = 0.3 |  | 0.1 |
| 9376 | Altitude du terrain : FMS ou manuelle (sans effet) (`PTR_ALT_TERRAIN_MODE`) | bascule 2 positions | FMS = 0, MANUEL = 1 |  | 0 |
| 9377 | Altitude du terrain : descendre, monter (sans effet) (`PTR_ALT_TERRAIN`) | bascule 3 positions, retour au centre | DESCENTE = -1, NEUTRE = 0, MONTEE = 1 |  | 0 |
| 9378 | Pressurisation : vitesse normale ou rapide (sans effet) (`PTR_PRESSURISATION_TAUX`) | bascule 2 positions | NORMAL = 0, RAPIDE = 1 |  | 0 |
| 9379 | Amerrissage : fermer les vannes (sans effet) (`PTR_AMERRISSAGE`) | poussoir maintenu | NORMAL = 0, FERME = 1 | 9582 | 0 |
| 9380 | Cache amerrissage (`PTR_AMERRISSAGE_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 9383 | Cache depressurisation de secours (`PTR_PRESSURISATION_SECOURS_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 1713 | Oxygène équipage (sans bouton) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |
| 1714 | Oxygène passagers (sans bouton) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |
| 1715 | Masques (sans bouton) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |
| 1792 | Temp repos (sans bouton) | molette à butées | 0 à 1 |  | 0 |

## ALARMES

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1066 | Alarme rouge gauche (`PTR_ALARME_ROUGE_G`) | poussoir à impulsion | 0 à 1 | 3066 | 0 |
| 1067 | Alarme ambre gauche (`PTR_ALARME_AMBRE_G`) | poussoir à impulsion | 0 à 1 | 3067 | 0 |
| 1080 | Alarme rouge droite (`PTR_ALARME_ROUGE_D`) | poussoir à impulsion | 0 à 1 | 3080 | 0 |
| 1081 | Alarme ambre droite (`PTR_ALARME_AMBRE_D`) | poussoir à impulsion | 0 à 1 | 3081 | 0 |
| 9353 | Alarmes sonores : couper la voie 1 (sans effet) (`PTR_ALARME_SONORE_1`) | poussoir maintenu | NORMAL = 0, COUPEE = 1 | 9571 | 0 |
| 9354 | Alarmes sonores : couper la voie 2 (sans effet) (`PTR_ALARME_SONORE_2`) | poussoir maintenu | NORMAL = 0, COUPEE = 1 | 9572 | 0 |
| 9355 | Cache alarme sonore, voie 1 (`PTR_ALARME_SONORE_1_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 9356 | Cache alarme sonore, voie 2 (`PTR_ALARME_SONORE_2_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 1729 | Essai alarmes (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1732 | Essai GPWS (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |

## CABINE

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1507 | Enregistreur (`PTR_ENREGISTREUR`) | poussoir à impulsion | 0 à 1 | 3507 | 0 |
| 1516 | Imprimante (`PTR_IMPRIMANTE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1755 | Balise ELT (`PTR_ELT`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3755 | 0 |
| 1799 | Porte poste verrou (`PTR_PORTE_POSTE_VERROU`) | poussoir maintenu | DEVERROUILLE = 0, VERROUILLE = 1 | 9584 | 0 |
| 1804 | Vitre fumee du pilote (`PTR_PARE_SOLEIL_G`) | bascule 2 positions | RANGE = 0, POSE = 1 |  | 0 |
| 1806 | Vitre fumee du copilote (`PTR_PARE_SOLEIL_D`) | bascule 2 positions | RANGE = 0, POSE = 1 |  | 0 |
| 2011 | Tablette 1 (`PTR_TABLETTE_1`) | levier à crans | DEPLOYEE = 0, REPLIEE = 1 |  | 0 |
| 2012 | Tablette 2 (`PTR_TABLETTE_2`) | levier à crans | DEPLOYEE = 0, REPLIEE = 1 |  | 0 |
| 2013 | Tablette 3 (`PTR_TABLETTE_3`) | levier à crans | DEPLOYEE = 0, REPLIEE = 1 |  | 0 |
| 2014 | Tablette 4 (`PTR_TABLETTE_4`) | levier à crans | DEPLOYEE = 0, REPLIEE = 1 |  | 0 |
| 2015 | Tablette 5 (`PTR_TABLETTE_5`) | levier à crans | DEPLOYEE = 0, REPLIEE = 1 |  | 0 |
| 2021 | Fauteuil 1 (`PTR_FAUTEUIL_1`) | levier continu | 0 à 1 |  | 0 |
| 2022 | Fauteuil 2 (`PTR_FAUTEUIL_2`) | levier continu | 0 à 1 |  | 0 |
| 2023 | Fauteuil 3 (`PTR_FAUTEUIL_3`) | levier continu | 0 à 1 |  | 0 |
| 2024 | Fauteuil 4 (`PTR_FAUTEUIL_4`) | levier continu | 0 à 1 |  | 0 |
| 2025 | Fauteuil 5 (`PTR_FAUTEUIL_5`) | levier continu | 0 à 1 |  | 0 |
| 9357 | Cabine : prises electriques (sans effet) (`PTR_CABINE_PRISES`) | poussoir maintenu | MARCHE = 0, ARRET = 1 | 9570 | 0 |
| 9540 | Store lateral gauche (`PTR_STORE_LATERAL_G`) | bascule 2 positions | REPLIE = 0, DEPLIE = 1 |  | 0 |
| 9541 | Store lateral droit (`PTR_STORE_LATERAL_D`) | bascule 2 positions | REPLIE = 0, DEPLIE = 1 |  | 0 |
| 9660 | Manette de la vitre laterale gauche (sans effet) (`PTR_VITRE_LATERALE_G`) | bascule 2 positions | FERMEE = 0, OUVERTE = 1 |  | 0 |
| 9661 | Manette de la vitre laterale droite (sans effet) (`PTR_VITRE_LATERALE_D`) | bascule 2 positions | FERMEE = 0, OUVERTE = 1 |  | 0 |
| 1756 | Enregistreur CVR essai (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1757 | Enregistreur CVR effacer (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1774 | Balise secours (sans bouton) | bascule 2 positions | AUTO = 0, EMISSION = 1 |  | 0 |
| 1800 | Porte poste appel (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 7941 | Casque du pilote (mettre / reposer) (`PTR_CASQUE_G`) | bascule 2 positions | POSÉ = 0, PORTÉ = 1 |  | 0 |
| 7942 | Casque du copilote (mettre / reposer) (`PTR_CASQUE_D`) | bascule 2 positions | POSÉ = 0, PORTÉ = 1 |  | 0 |
| 7943 | Casque de l'opérateur 1 (mettre / reposer) (`PTR_CASQUE_OP1`) | bascule 2 positions | POSÉ = 0, PORTÉ = 1 |  | 0 |
| 7944 | Casque de l'opérateur 2 (mettre / reposer) (`PTR_CASQUE_OP2`) | bascule 2 positions | POSÉ = 0, PORTÉ = 1 |  | 0 |
| 7945 | Casque de l'opérateur 3 (mettre / reposer) (`PTR_CASQUE_OP3`) | bascule 2 positions | POSÉ = 0, PORTÉ = 1 |  | 0 |
| 7946 | Casque de l'opérateur 4 (mettre / reposer) (`PTR_CASQUE_OP4`) | bascule 2 positions | POSÉ = 0, PORTÉ = 1 |  | 0 |
| 7947 | Casque de l'opérateur 5 (mettre / reposer) (`PTR_CASQUE_OP5`) | bascule 2 positions | POSÉ = 0, PORTÉ = 1 |  | 0 |
| 7984 | Planchette du pilote (`PTR_PLANCHETTE_G`) | sélecteur à crans | TABLEAU DE BORD = 0, VOLANT = 0.5, CÔTÉ = 1 |  | 0 |
| 7985 | Planchette du copilote (`PTR_PLANCHETTE_D`) | sélecteur à crans | TABLEAU DE BORD = 0, VOLANT = 0.5, CÔTÉ = 1 |  | 0 |
| 7986 | Planchette de l'opérateur 1 (`PTR_PLANCHETTE_OP1`) | sélecteur à crans | AU-DESSUS DE L’ÉCRAN = 0, BUREAU = 0.5, CUISSES = 1 |  | 0 |
| 7987 | Planchette de l'opérateur 2 (`PTR_PLANCHETTE_OP2`) | sélecteur à crans | AU-DESSUS DE L’ÉCRAN = 0, BUREAU = 0.5, CUISSES = 1 |  | 0 |
| 7988 | Planchette de l'opérateur 3 (`PTR_PLANCHETTE_OP3`) | sélecteur à crans | AU-DESSUS DE L’ÉCRAN = 0, BUREAU = 0.5, CUISSES = 1 |  | 0 |
| 7989 | Planchette de l'opérateur 4 (`PTR_PLANCHETTE_OP4`) | sélecteur à crans | AU-DESSUS DE L’ÉCRAN = 0, BUREAU = 0.5, CUISSES = 1 |  | 0 |
| 7990 | Planchette de l'opérateur 5 (`PTR_PLANCHETTE_OP5`) | sélecteur à crans | AU-DESSUS DE L’ÉCRAN = 0, BUREAU = 0.5, CUISSES = 1 |  | 0 |
| 7991 | Tasse de l’opérateur 3 : boire une gorgée (`PTR_CAFE_OP3`) | bascule 2 positions | 0 à 1 |  | 0 |
| 7992 | Tasse de l’opérateur 4 : boire une gorgée (`PTR_CAFE_OP4`) | bascule 2 positions | 0 à 1 |  | 0 |
| 7993 | Cigare de l’opérateur 5 : tirer une bouffée (`PTR_CIGARE_OP5`) | bascule 2 positions | 0 à 1 |  | 0 |
| 7994 | Cigares de l’opérateur 5 : tirer une bouffée (`PTR_BOITE_CIGARES_OP5`) | bascule 2 positions | 0 à 1 |  | 0 |

## CARBURANT

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1758 | Pompe carburant gauche (`PTR_POMPE_CARB_G`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 | 9562 | 0 |
| 1759 | Transfert carburant (`PTR_TRANSFERT_CARB`) | sélecteur à crans | VERS GAUCHE = 0, ARRET = 0.1, VERS DROITE = 0.2 |  | 0.1 |
| 1760 | Pompe carburant droite (`PTR_POMPE_CARB_D`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 | 9563 | 0 |
| 9358 | Carburant : pompe auxiliaire gauche (sans effet) (`PTR_POMPE_AUX_G`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 9573 | 0 |
| 9359 | Carburant : pompe auxiliaire droite (sans effet) (`PTR_POMPE_AUX_D`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 9574 | 0 |
| 9360 | Carburant : recirculation gauche (sans effet) (`PTR_CARB_RECIRC_G`) | poussoir maintenu | MARCHE = 0, ARRET = 1 | 9575 | 0 |
| 9361 | Carburant : recirculation droite (sans effet) (`PTR_CARB_RECIRC_D`) | poussoir maintenu | MARCHE = 0, ARRET = 1 | 9576 | 0 |
| 9362 | Carburant : robinet d'intercommunication (sans effet) (`PTR_CARB_INTERCOM`) | poussoir maintenu | FERME = 0, OUVERT = 1 | 9577 | 0 |
| 9363 | Carburant : transfert arriere (sans effet) (`PTR_CARB_TRANSFERT_AR`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 |  | 0.1 |
| 1747 | Largage carburant (sans bouton) | bascule 2 positions | FERME = 0, LARGAGE = 1 |  | 0 |

## COMMANDES_VOL

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1459 | Trim aileron (`PTR_TRIM_AILERON`) | bascule 3 positions, retour au centre | GAUCHE = -1, NEUTRE = 0, DROITE = 1 |  | 0 |
| 1460 | Trim stab (`PTR_TRIM_STAB`) | bascule 3 positions, retour au centre | CABRER = -1, NEUTRE = 0, PIQUER = 1 |  | 0 |
| 1461 | Trim stab secours (`PTR_TRIM_STAB_SECOURS`) | bascule 3 positions, retour au centre | CABRER = -1, NEUTRE = 0, PIQUER = 1 |  | 0 |
| 1462 | Trim direction (`PTR_TRIM_DIRECTION`) | rotatif, retour au centre | GAUCHE = -1, NEUTRE = 0, DROITE = 1 |  | 0 |
| 1508 | Stab canal (`PTR_STAB_CANAL`) | sélecteur à crans | CANAL 1 = 0, AUTO = 0.1, CANAL 2 = 0.2 |  | 0.1 |
| 1510 | Stab coupure gauche (`PTR_STAB_COUPURE_G`) | bascule 2 positions | NORMAL = 0, COUPURE = 1 |  | 0 |
| 1511 | Stab coupure droite (`PTR_STAB_COUPURE_D`) | bascule 2 positions | NORMAL = 0, COUPURE = 1 |  | 0 |
| 1522 | Levier spoilers (`PTR_LEVIER_SPOILERS`) | levier continu | 0 à 1 |  | 0 |
| 1523 | Levier volets (`PTR_LEVIER_VOLETS`) | levier à crans | 0 = 0, 6 = 0.3333, 16 = 0.6667, 30 = 1 |  | 0 |
| 1603 | Volant PA coupure gauche (`PTR_VOLANT_G_PA_COUPURE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1604 | Volant trim gauche (`PTR_VOLANT_G_TRIM`) | bascule 3 positions, retour au centre | PIQUER = -1, NEUTRE = 0, CABRER = 1 |  | 0 |
| 1605 | Volant alternat gauche (`PTR_VOLANT_G_ALTERNAT`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1606 | Volant synchro gauche (`PTR_VOLANT_G_SYNC`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1613 | Volant PA coupure droite (`PTR_VOLANT_D_PA_COUPURE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1614 | Volant trim droite (`PTR_VOLANT_D_TRIM`) | bascule 3 positions, retour au centre | PIQUER = -1, NEUTRE = 0, CABRER = 1 |  | 0 |
| 1615 | Volant alternat droite (`PTR_VOLANT_D_ALTERNAT`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1616 | Volant synchro droite (`PTR_VOLANT_D_SYNC`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1815 | Cache stab coupure gauche (`PTR_STAB_COUPURE_G_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 1816 | Cache stab coupure droite (`PTR_STAB_COUPURE_D_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 9221 | Aerofreins de roulis, commande gauche (sans effet) (`PTR_ROULIS_AEROFREINS_G`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9241 | Aerofreins de roulis, commande droite (sans effet) (`PTR_ROULIS_AEROFREINS_D`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9320 | Pousseur de manche gauche (sans effet) (`PTR_POUSSEUR_G`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 1 |
| 9340 | Pousseur de manche droite (sans effet) (`PTR_POUSSEUR_D`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 1 |
| 9400 | Aerofreins au sol, armement (sans effet) (`PTR_GND_LIFT_DUMP`) | bascule 3 positions | ARRET = -1, AUTO = 0, ARME MANUEL = 1 |  | 0 |
| 9510 | Volant FPV CAGE gauche (sans effet) (`PTR_VOLANT_G_FPV`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9511 | Volant FPV CAGE droite (sans effet) (`PTR_VOLANT_D_FPV`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1728 | Essai decrochage (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |

## DEGIVRAGE

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1706 | Dégivrage capot gauche (`PTR_DEGIVRAGE_CAPOT_G`) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |
| 1707 | Dégivrage capot droite (`PTR_DEGIVRAGE_CAPOT_D`) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |
| 1708 | Dégivrage pare-brise gauche (`PTR_DEGIVRAGE_PB_G`) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |
| 1709 | Dégivrage pare-brise droite (`PTR_DEGIVRAGE_PB_D`) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |
| 1711 | Dégivrage source (`PTR_DEGIVRAGE_SOURCE`) | sélecteur à crans | GAUCHE = 0, NORMAL = 0.1, DROITE = 0.2 |  | 0.1 |
| 1712 | Dégivrage mode (`PTR_DEGIVRAGE_MODE`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 |  | 0.1 |
| 1751 | Essuie glace gauche (sans bouton) | bascule 3 positions | ARRET = -1, LENT = 0, RAPIDE = 1 |  | -1 |
| 1775 | Essuie glace droite (sans bouton) | bascule 3 positions | ARRET = -1, LENT = 0, RAPIDE = 1 |  | -1 |
| 1705 | Dégivrage ailes (sans bouton) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |
| 1710 | Dégivrage sondes (sans bouton) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |

## ECLAIRAGE

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1018 | Éclairage planche gauche (`PTR_LAT_G_ECLAIRAGE_PLANCHE`) | molette à butées | 0 à 1 |  | 0 |
| 1019 | Éclairage ecrans gauche (`PTR_LAT_G_ECLAIRAGE_ECRANS`) | molette à butées | 0 à 1 |  | 0 |
| 1020 | Éclairage sol gauche (`PTR_LAT_G_ECLAIRAGE_SOL`) | molette à butées | 0 à 1 |  | 0 |
| 1028 | Éclairage planche droite (`PTR_LAT_D_ECLAIRAGE_PLANCHE`) | molette à butées | 0 à 1 |  | 0 |
| 1029 | Éclairage ecrans droite (`PTR_LAT_D_ECLAIRAGE_ECRANS`) | molette à butées | 0 à 1 |  | 0 |
| 1030 | Éclairage sol droite (`PTR_LAT_D_ECLAIRAGE_SOL`) | molette à butées | 0 à 1 |  | 0 |
| 1467 | Éclairage pylone (`PTR_ECLAIRAGE_PYLONE`) | molette à butées | 0 à 1 |  | 0 |
| 1468 | Éclairage dome (`PTR_ECLAIRAGE_DOME`) | molette à butées | 0 à 1 |  | 0 |
| 1717 | Éclairage plafond (`PTR_ECLAIRAGE_PLAFOND`) | molette à butées | 0 à 1 |  | 0 |
| 1718 | Éclairage liseuse gauche (`PTR_ECLAIRAGE_LISEUSE_G`) | molette à butées | 0 à 1 |  | 0 |
| 1719 | Éclairage liseuse droite (`PTR_ECLAIRAGE_LISEUSE_D`) | molette à butées | 0 à 1 |  | 0 |
| 1776 | Signe ceinture (`PTR_SIGNE_CEINTURE`) | bascule 3 positions | ARRET = -1, AUTO = 0, MARCHE = 1 |  | -1 |
| 1777 | Signe fumee (`PTR_SIGNE_FUMEE`) | bascule 3 positions | ARRET = -1, AUTO = 0, MARCHE = 1 |  | -1 |
| 1778 | Issues secours (`PTR_ISSUES_SECOURS`) | bascule 3 positions | ARRET = -1, ARME = 0, MARCHE = 1 |  | -1 |
| 9120 | VTH : luminosité des symboles (`PTR_VTH_LUM`) | molette à butées | 0 à 1 |  | 1 |
| 9121 | VTH : contraste des symboles (`PTR_VTH_CTR`) | molette à butées | 0 à 1 |  | 0 |
| 9122 | VTH : luminosité de l'image caméra (`PTR_VTH_ST_LUM`) | molette à butées | 0 à 1 |  | 0.6 |
| 9123 | VTH : contraste de l'image caméra (`PTR_VTH_ST_CTR`) | molette à butées | 0 à 1 |  | 0.75 |
| 9124 | VTH : image caméra (see through) (`PTR_VTH_ST_ON`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 9125 | VTH copilote : luminosité des symboles (`PTR_VTH_D_LUM`) | molette à butées | 0 à 1 |  | 1 |
| 9126 | VTH copilote : contraste des symboles (`PTR_VTH_D_CTR`) | molette à butées | 0 à 1 |  | 0 |
| 9127 | VTH copilote : luminosité de l'image caméra (`PTR_VTH_D_ST_LUM`) | molette à butées | 0 à 1 |  | 0.6 |
| 9128 | VTH copilote : contraste de l'image caméra (`PTR_VTH_D_ST_CTR`) | molette à butées | 0 à 1 |  | 0.75 |
| 9129 | VTH copilote : image caméra (see through) (`PTR_VTH_D_ST_ON`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 9206 | Luminosite des afficheurs du bandeau (`PTR_PA_LUM`) | molette à butées | 0 à 1 |  | 1 |
| 9220 | Luminosite de l'ecran radio gauche (`PTR_RADIO_LUM_G`) | molette à butées | 0 à 1 |  | 1 |
| 9240 | Luminosite de l'ecran radio droite (`PTR_RADIO_LUM_D`) | molette à butées | 0 à 1 |  | 1 |
| 9405 | Luminosite ecran central (sans effet) (`PTR_ECLAIRAGE_ECRAN_CTR`) | molette à butées | 0 à 1 |  | 1 |
| 9406 | Luminosite ecran du bas (sans effet) (`PTR_ECLAIRAGE_ECRAN_BAS`) | molette à butées | 0 à 1 |  | 1 |
| 9407 | Eclairage des disjoncteurs (sans effet) (`PTR_ECLAIRAGE_DISJONCTEURS`) | molette à butées | 0 à 1 |  | 0 |
| 9408 | Eclairage d'ambiance central (sans effet) (`PTR_ECLAIRAGE_FLOOD_CTR`) | molette à butées | 0 à 1 |  | 0 |
| 9409 | Eclairage FBA (sans effet) (`PTR_FBA`) | bascule 2 positions | BRT = 0, DIM = 1 |  | 0 |
| 9410 | Eclairage du repere des yeux (sans effet) (`PTR_EYE_REF`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 9411 | Eclairage integre general (`PTR_MASTER_INTEG`) | bascule 3 positions | ARRET = -1, AUTO = 0, MARCHE = 1 |  | 0 |
| 9412 | Eclairage des pieds (sans effet) (`PTR_FOOT`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1731 | Essai lampes (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1720 | Éclairage bandeau (sans bouton) | molette à butées | 0 à 1 |  | 0 |

## ECRANS

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1008 | Luminosité + (`PTR_BRT_PLUS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1009 | Luminosité - (`PTR_BRT_MOINS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1014 | 1 gauche (`PTR_LAT_G_1`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1015 | 2 gauche (`PTR_LAT_G_2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1016 | 3 gauche (`PTR_LAT_G_3`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1017 | 4 gauche (`PTR_LAT_G_4`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1024 | 1 droite (`PTR_LAT_D_1`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1025 | 2 droite (`PTR_LAT_D_2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1026 | 3 droite (`PTR_LAT_D_3`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1027 | 4 droite (`PTR_LAT_D_4`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1301 | Clavier gauche MENU (`PTR_CLAVIER_G_01`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1302 | Clavier gauche FPL (`PTR_CLAVIER_G_02`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1303 | Clavier gauche LEGS (`PTR_CLAVIER_G_03`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1304 | Clavier gauche DEP/ARR (`PTR_CLAVIER_G_04`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1305 | Clavier gauche PERF (`PTR_CLAVIER_G_05`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1306 | Clavier gauche VNAV (`PTR_CLAVIER_G_06`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1307 | Clavier gauche NAVDATA (`PTR_CLAVIER_G_07`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1308 | Clavier gauche MSG (`PTR_CLAVIER_G_08`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1309 | Clavier gauche CLR (`PTR_CLAVIER_G_09`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1310 | Clavier gauche EXEC (`PTR_CLAVIER_G_10`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1311 | Clavier gauche A (`PTR_CLAVIER_G_11`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1312 | Clavier gauche B (`PTR_CLAVIER_G_12`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1313 | Clavier gauche C (`PTR_CLAVIER_G_13`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1314 | Clavier gauche D (`PTR_CLAVIER_G_14`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1315 | Clavier gauche E (`PTR_CLAVIER_G_15`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1316 | Clavier gauche F (`PTR_CLAVIER_G_16`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1317 | Clavier gauche G (`PTR_CLAVIER_G_17`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1318 | Clavier gauche 1 (`PTR_CLAVIER_G_18`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1319 | Clavier gauche 2 (`PTR_CLAVIER_G_19`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1320 | Clavier gauche 3 (`PTR_CLAVIER_G_20`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1321 | Clavier gauche H (`PTR_CLAVIER_G_21`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1322 | Clavier gauche I (`PTR_CLAVIER_G_22`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1323 | Clavier gauche J (`PTR_CLAVIER_G_23`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1324 | Clavier gauche K (`PTR_CLAVIER_G_24`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1325 | Clavier gauche L (`PTR_CLAVIER_G_25`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1326 | Clavier gauche M (`PTR_CLAVIER_G_26`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1327 | Clavier gauche N (`PTR_CLAVIER_G_27`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1328 | Clavier gauche 4 (`PTR_CLAVIER_G_28`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1329 | Clavier gauche 5 (`PTR_CLAVIER_G_29`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1330 | Clavier gauche 6 (`PTR_CLAVIER_G_30`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1331 | Clavier gauche O (`PTR_CLAVIER_G_31`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1332 | Clavier gauche P (`PTR_CLAVIER_G_32`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1333 | Clavier gauche Q (`PTR_CLAVIER_G_33`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1334 | Clavier gauche R (`PTR_CLAVIER_G_34`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1335 | Clavier gauche S (`PTR_CLAVIER_G_35`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1336 | Clavier gauche T (`PTR_CLAVIER_G_36`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1337 | Clavier gauche U (`PTR_CLAVIER_G_37`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1338 | Clavier gauche 7 (`PTR_CLAVIER_G_38`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1339 | Clavier gauche 8 (`PTR_CLAVIER_G_39`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1340 | Clavier gauche 9 (`PTR_CLAVIER_G_40`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1341 | Clavier gauche V (`PTR_CLAVIER_G_41`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1342 | Clavier gauche W (`PTR_CLAVIER_G_42`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1343 | Clavier gauche X (`PTR_CLAVIER_G_43`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1344 | Clavier gauche Y (`PTR_CLAVIER_G_44`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1345 | Clavier gauche Z (`PTR_CLAVIER_G_45`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1346 | Clavier gauche / (`PTR_CLAVIER_G_46`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1347 | Clavier gauche ESPACE (`PTR_CLAVIER_G_47`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1348 | Clavier gauche +/- (`PTR_CLAVIER_G_48`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1349 | Clavier gauche 0 (`PTR_CLAVIER_G_49`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1350 | Clavier gauche . (`PTR_CLAVIER_G_50`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1351 | Curseur menu gauche (`PTR_CURSEUR_G_MENU`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1352 | Curseur ecran gauche (`PTR_CURSEUR_G_ECRAN`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1353 | Curseur retour gauche (`PTR_CURSEUR_G_RETOUR`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1354 | Curseur valide gauche (`PTR_CURSEUR_G_VALIDE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1376 | Clavier droit MENU (`PTR_CLAVIER_D_01`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1377 | Clavier droit FPL (`PTR_CLAVIER_D_02`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1378 | Clavier droit LEGS (`PTR_CLAVIER_D_03`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1379 | Clavier droit DEP/ARR (`PTR_CLAVIER_D_04`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1380 | Clavier droit PERF (`PTR_CLAVIER_D_05`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1381 | Clavier droit VNAV (`PTR_CLAVIER_D_06`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1382 | Clavier droit NAVDATA (`PTR_CLAVIER_D_07`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1383 | Clavier droit MSG (`PTR_CLAVIER_D_08`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1384 | Clavier droit CLR (`PTR_CLAVIER_D_09`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1385 | Clavier droit EXEC (`PTR_CLAVIER_D_10`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1386 | Clavier droit A (`PTR_CLAVIER_D_11`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1387 | Clavier droit B (`PTR_CLAVIER_D_12`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1388 | Clavier droit C (`PTR_CLAVIER_D_13`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1389 | Clavier droit D (`PTR_CLAVIER_D_14`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1390 | Clavier droit E (`PTR_CLAVIER_D_15`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1391 | Clavier droit F (`PTR_CLAVIER_D_16`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1392 | Clavier droit G (`PTR_CLAVIER_D_17`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1393 | Clavier droit 1 (`PTR_CLAVIER_D_18`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1394 | Clavier droit 2 (`PTR_CLAVIER_D_19`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1395 | Clavier droit 3 (`PTR_CLAVIER_D_20`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1396 | Clavier droit H (`PTR_CLAVIER_D_21`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1397 | Clavier droit I (`PTR_CLAVIER_D_22`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1398 | Clavier droit J (`PTR_CLAVIER_D_23`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1399 | Clavier droit K (`PTR_CLAVIER_D_24`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1400 | Clavier droit L (`PTR_CLAVIER_D_25`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1401 | Clavier droit M (`PTR_CLAVIER_D_26`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1402 | Clavier droit N (`PTR_CLAVIER_D_27`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1403 | Clavier droit 4 (`PTR_CLAVIER_D_28`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1404 | Clavier droit 5 (`PTR_CLAVIER_D_29`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1405 | Clavier droit 6 (`PTR_CLAVIER_D_30`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1406 | Clavier droit O (`PTR_CLAVIER_D_31`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1407 | Clavier droit P (`PTR_CLAVIER_D_32`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1408 | Clavier droit Q (`PTR_CLAVIER_D_33`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1409 | Clavier droit R (`PTR_CLAVIER_D_34`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1410 | Clavier droit S (`PTR_CLAVIER_D_35`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1411 | Clavier droit T (`PTR_CLAVIER_D_36`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1412 | Clavier droit U (`PTR_CLAVIER_D_37`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1413 | Clavier droit 7 (`PTR_CLAVIER_D_38`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1414 | Clavier droit 8 (`PTR_CLAVIER_D_39`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1415 | Clavier droit 9 (`PTR_CLAVIER_D_40`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1416 | Clavier droit V (`PTR_CLAVIER_D_41`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1417 | Clavier droit W (`PTR_CLAVIER_D_42`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1418 | Clavier droit X (`PTR_CLAVIER_D_43`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1419 | Clavier droit Y (`PTR_CLAVIER_D_44`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1420 | Clavier droit Z (`PTR_CLAVIER_D_45`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1421 | Clavier droit / (`PTR_CLAVIER_D_46`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1422 | Clavier droit ESPACE (`PTR_CLAVIER_D_47`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1423 | Clavier droit +/- (`PTR_CLAVIER_D_48`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1424 | Clavier droit 0 (`PTR_CLAVIER_D_49`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1425 | Clavier droit . (`PTR_CLAVIER_D_50`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1426 | Fond de carte : éteint, doux, clair (`PTR_CURSEUR_D_MENU`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1427 | Curseur ecran droite (`PTR_CURSEUR_D_ECRAN`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1428 | Curseur retour droite (`PTR_CURSEUR_D_RETOUR`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1429 | Curseur valide droite (`PTR_CURSEUR_D_VALIDE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1451 | Réversion ecran gauche (`PTR_REV_ECRAN_G`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3451 | 0 |
| 1452 | Réversion ecran droite (`PTR_REV_ECRAN_D`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3452 | 0 |
| 1455 | Réversion EICAS (`PTR_REV_EICAS`) | sélecteur à crans | GAUCHE = 0, AUTO = 0.1, DROITE = 0.2 |  | 0.1 |
| 1456 | Réversion MFD (`PTR_REV_MFD`) | sélecteur à crans | GAUCHE = 0, AUTO = 0.1, DROITE = 0.2 |  | 0.1 |
| 1470 | Page RESUME (`PTR_SYSTEME_01`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1471 | Page MOTEURS (`PTR_SYSTEME_02`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1472 | Page ELEC AC (`PTR_SYSTEME_03`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1473 | Page ELEC DC (`PTR_SYSTEME_04`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1474 | Page HYDRAULIQUE (`PTR_SYSTEME_05`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1475 | Page CARBURANT (`PTR_SYSTEME_06`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1476 | Page AIR (`PTR_SYSTEME_07`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1477 | Page DEGIVRAGE (`PTR_SYSTEME_08`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1478 | Page COMMANDES DE VOL (`PTR_SYSTEME_09`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1479 | Page PORTES (`PTR_SYSTEME_10`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1480 | Page TRAIN (`PTR_SYSTEME_11`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1481 | Page OXYGENE (`PTR_SYSTEME_12`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1482 | Page APU (`PTR_SYSTEME_13`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1483 | Page CNS (`PTR_SYSTEME_14`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1484 | Page CHECKLIST (`PTR_SYSTEME_15`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1485 | Page CARTE (`PTR_SYSTEME_16`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1486 | Page PLAN DE VOL (`PTR_SYSTEME_17`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1487 | Page METEO (`PTR_SYSTEME_18`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1488 | Page TRAFIC (`PTR_SYSTEME_19`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1489 | Page TERRAIN (`PTR_SYSTEME_20`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1490 | Page CAMERA (`PTR_SYSTEME_21`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1491 | Page RADAR MISSION (`PTR_SYSTEME_22`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1492 | Page OPTRONIQUE (`PTR_SYSTEME_23`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1493 | Page ESM (`PTR_SYSTEME_24`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1494 | Page L16 (`PTR_SYSTEME_25`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1495 | Page AUTOPROTECTION (`PTR_SYSTEME_26`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1496 | Page PAGE PRECEDENTE (`PTR_SYSTEME_27`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1497 | Page PAGE SUIVANTE (`PTR_SYSTEME_28`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1498 | Page VALIDER (`PTR_SYSTEME_29`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1499 | Page ANNULER (`PTR_SYSTEME_30`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1500 | Page RAPPEL ALARMES (`PTR_SYSTEME_31`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1501 | Page EFFACER ALARMES (`PTR_SYSTEME_32`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1802 | Viseur bras (`PTR_VISEUR_BRAS`) | levier à crans | DEPLOYE = 0, RELEVE = 1 |  | 0 |
| 5564 | Clavier gauche : point précédent (`PTR_CLAVIER_G_PREV`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5565 | Clavier gauche : point suivant (`PTR_CLAVIER_G_NEXT`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5566 | Clavier droit : point précédent (`PTR_CLAVIER_D_PREV`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5567 | Clavier droit : point suivant (`PTR_CLAVIER_D_NEXT`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9130 | Viseur bras copilote (`PTR_VISEUR_BRAS_D`) | levier à crans | DEPLOYE = 0, RELEVE = 1 |  | 0 |
| 9212 | Rose entiere / demi-rose gauche (sans effet) (`PTR_PFD_DEMI_G`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9213 | Carte sur le PFD gauche (sans effet) (`PTR_PFD_CARTE_G`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9214 | Portee - gauche (`PTR_PORTEE_MOINS_G`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9215 | Portee + gauche (`PTR_PORTEE_PLUS_G`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9232 | Rose entiere / demi-rose droite (sans effet) (`PTR_PFD_DEMI_D`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9233 | Carte sur le PFD droite (sans effet) (`PTR_PFD_CARTE_D`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9234 | Portee - droite (`PTR_PORTEE_MOINS_D`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9235 | Portee + droite (`PTR_PORTEE_PLUS_D`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9414 | Curseur gauche : ecran de gauche (sans effet) (`PTR_CURSEUR_G_GCH`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9415 | Curseur gauche : ecran du bas (sans effet) (`PTR_CURSEUR_G_BAS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9416 | Curseur droit : ecran de gauche (sans effet) (`PTR_CURSEUR_D_GCH`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9417 | Curseur droit : ecran du bas (sans effet) (`PTR_CURSEUR_D_BAS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9418 | Curseur gauche ENT (sans effet) (`PTR_CURSEUR_G_ENT`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9419 | Curseur droit ENT (sans effet) (`PTR_CURSEUR_D_ENT`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9420 | Clavier droit CNCL (sans effet) (`PTR_FMS_D_CNCL`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9421 | Clavier droit ENTER (sans effet) (`PTR_FMS_D_ENTER`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9422 | Clavier droit CAS (sans effet) (`PTR_FMS_D_CAS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9423 | Clavier droit CNS (sans effet) (`PTR_FMS_D_CNS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9424 | Clavier droit CHART (sans effet) (`PTR_FMS_D_CHART`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9425 | Clavier droit ECL/SYS (sans effet) (`PTR_FMS_D_ECL`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9426 | Clavier droit fleche haut (sans effet) (`PTR_FMS_D_HAUT`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9427 | Clavier droit fleche bas (sans effet) (`PTR_FMS_D_BAS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9428 | Clavier gauche MEM (sans effet) (`PTR_FMS_G_MEM`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9429 | Clavier droit MEM (sans effet) (`PTR_FMS_D_MEM`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9430 | Clavier gauche fleche gauche (sans effet) (`PTR_FMS_G_GCH`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9431 | Clavier droit fleche gauche (sans effet) (`PTR_FMS_D_GCH`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9432 | Clavier gauche fleche droite (sans effet) (`PTR_FMS_G_DRT`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9433 | Clavier droit fleche droite (sans effet) (`PTR_FMS_D_DRT`) | poussoir à impulsion | 0 à 1 |  | 0 |

## ELECTRIQUE

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1512 | Éolienne RAT (`PTR_RAT`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3512 | 0 |
| 1513 | Générateur secours (`PTR_GENERATEUR_SECOURS`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3513 | 0 |
| 1771 | Servitude mission (`PTR_SERVITUDE_MISSION`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3771 | 0 |
| 1779 | Servitude extérieure AC (`PTR_SERVITUDE_EXT_AC`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3779 | 0 |
| 1780 | Servitude extérieure DC (`PTR_SERVITUDE_EXT_DC`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3780 | 0 |
| 1784 | Bus secours (`PTR_BUS_SECOURS`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3784 | 0 |
| 1785 | Générateur 1 (`PTR_GENERATEUR_1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3785 | 0 |
| 1786 | Générateur 2 (`PTR_GENERATEUR_2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3786 | 0 |
| 1787 | Générateur 3 (`PTR_GENERATEUR_3`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3787 | 0 |
| 1788 | Générateur 4 (`PTR_GENERATEUR_4`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3788 | 0 |
| 1789 | Générateur APU (`PTR_GENERATEUR_APU`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3789 | 0 |
| 1790 | Délestage (`PTR_DELESTAGE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3790 | 0 |
| 9302 | Disjoncteurs gauche, touche gauche 1 (sans effet) (`PTR_DISJ_G_G1`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9303 | Disjoncteurs gauche, touche gauche 2 (sans effet) (`PTR_DISJ_G_G2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9304 | Disjoncteurs gauche, touche gauche 3 (sans effet) (`PTR_DISJ_G_G3`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9305 | Disjoncteurs gauche, touche gauche 4 (sans effet) (`PTR_DISJ_G_G4`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9306 | Disjoncteurs gauche, touche gauche 5 (sans effet) (`PTR_DISJ_G_G5`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9307 | Disjoncteurs gauche, touche gauche 6 (sans effet) (`PTR_DISJ_G_G6`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9308 | Disjoncteurs gauche, touche droite 1 (sans effet) (`PTR_DISJ_G_D1`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9309 | Disjoncteurs gauche, touche droite 2 (sans effet) (`PTR_DISJ_G_D2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9310 | Disjoncteurs gauche, touche droite 3 (sans effet) (`PTR_DISJ_G_D3`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9311 | Disjoncteurs gauche, touche droite 4 (sans effet) (`PTR_DISJ_G_D4`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9312 | Disjoncteurs gauche, touche droite 5 (sans effet) (`PTR_DISJ_G_D5`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9313 | Disjoncteurs gauche, touche droite 6 (sans effet) (`PTR_DISJ_G_D6`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9314 | Luminosite de l'ecran des disjoncteurs gauche, plus (sans effet) (`PTR_DISJ_G_BRT_PLUS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9315 | Luminosite de l'ecran des disjoncteurs gauche, moins (sans effet) (`PTR_DISJ_G_BRT_MOINS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9316 | Disjoncteurs gauche : next page (sans effet) (`PTR_DISJ_G_SUIVANTE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9317 | Disjoncteurs gauche : rearmer (`PTR_DISJ_G_CNTL`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9318 | Essai des voyants et des alarmes, gauche (`PTR_DISJ_G_ESSAI`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9319 | Commande de secours des barres gauche (sans effet) (`PTR_DISJ_G_SECOURS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9322 | Disjoncteurs droite, touche gauche 1 (sans effet) (`PTR_DISJ_D_G1`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9323 | Disjoncteurs droite, touche gauche 2 (sans effet) (`PTR_DISJ_D_G2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9324 | Disjoncteurs droite, touche gauche 3 (sans effet) (`PTR_DISJ_D_G3`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9325 | Disjoncteurs droite, touche gauche 4 (sans effet) (`PTR_DISJ_D_G4`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9326 | Disjoncteurs droite, touche gauche 5 (sans effet) (`PTR_DISJ_D_G5`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9327 | Disjoncteurs droite, touche gauche 6 (sans effet) (`PTR_DISJ_D_G6`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9328 | Disjoncteurs droite, touche droite 1 (sans effet) (`PTR_DISJ_D_D1`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9329 | Disjoncteurs droite, touche droite 2 (sans effet) (`PTR_DISJ_D_D2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9330 | Disjoncteurs droite, touche droite 3 (sans effet) (`PTR_DISJ_D_D3`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9331 | Disjoncteurs droite, touche droite 4 (sans effet) (`PTR_DISJ_D_D4`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9332 | Disjoncteurs droite, touche droite 5 (sans effet) (`PTR_DISJ_D_D5`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9333 | Disjoncteurs droite, touche droite 6 (sans effet) (`PTR_DISJ_D_D6`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9334 | Luminosite de l'ecran des disjoncteurs droite, plus (sans effet) (`PTR_DISJ_D_BRT_PLUS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9335 | Luminosite de l'ecran des disjoncteurs droite, moins (sans effet) (`PTR_DISJ_D_BRT_MOINS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9336 | Disjoncteurs droite : next page (sans effet) (`PTR_DISJ_D_SUIVANTE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9337 | Disjoncteurs droite : rearmer (`PTR_DISJ_D_CNTL`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9338 | Essai des voyants et des alarmes, droite (`PTR_DISJ_D_ESSAI`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9339 | Commande de secours des barres droite (sans effet) (`PTR_DISJ_D_SECOURS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9350 | Batteries : arret, secours, marche (`PTR_BATT_MASTER`) | bascule 3 positions | ARRET = -1, SECOURS = 0, MARCHE = 1 |  | -1 |
| 9381 | Cache alimentation continue de secours (`PTR_BUS_SECOURS_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 9382 | Cache generateur de la turbine de secours (`PTR_GENERATEUR_SECOURS_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 1783 | Bus liaison (sans bouton) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |
| 1801 | Disjoncteurs (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |

## FEU

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1743 | Extincteur moteur gauche (`PTR_EXTINCTEUR_MOTEUR_G`) | poussoir maintenu | NORMAL = 0, TIRE = 1 | 3743 | 0 |
| 1744 | Extincteur moteur droite (`PTR_EXTINCTEUR_MOTEUR_D`) | poussoir maintenu | NORMAL = 0, TIRE = 1 | 3744 | 0 |
| 1745 | Extincteur APU (`PTR_EXTINCTEUR_APU`) | poussoir maintenu | NORMAL = 0, TIRE = 1 | 3745 | 0 |
| 1746 | Extincteur bouteille (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1727 | Essai feu (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |

## FEUX_EXT

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1701 | Feu NAV (`PTR_FEU_NAV`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1702 | Feu balise (`PTR_FEU_BALISE`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1703 | Feu à éclats (`PTR_FEU_ECLAT`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1704 | Feu aile (`PTR_FEU_AILE`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1724 | Phare gauche (`PTR_PHARE_G`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1725 | Phare nez (`PTR_PHARE_NEZ`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1726 | Phare droite (`PTR_PHARE_D`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1749 | Phare roulage (`PTR_PHARE_ROULAGE`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1750 | Feu dérive (`PTR_FEU_DERIVE`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 7950 | Feux de formation (sans bouton) | molette à butées | 0 à 1 |  | 0 |
| 7971 | Mode des feux de navigation (sans bouton) | sélecteur à crans | A = 0, B = 0.1, C = 0.2, D = 0.3 |  | 0 |
| 7972 | Mode des feux anticollision rouges (sans bouton) | sélecteur à crans | A = 0, B = 0.1, C = 0.2, D = 0.3 |  | 0 |
| 7973 | Mode des feux à éclats blancs (sans bouton) | sélecteur à crans | A = 0, B = 0.1, C = 0.2, D = 0.3 |  | 0 |

## HYDRAULIQUE

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1514 | Hydraulique secours (`PTR_HYDRAULIQUE_SECOURS`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3514 | 0 |
| 1748 | Hydraulique coupure (`PTR_HYD_COUPURE`) | bascule 2 positions | NORMAL = 0, COUPURE = 1 | 9560 | 0 |
| 1761 | Pompe hydraulique 1b (`PTR_POMPE_HYD_1B`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 |  | 0 |
| 1762 | Pompe hydraulique 2b (`PTR_POMPE_HYD_2B`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 |  | 0 |
| 1763 | Pompe hydraulique 3a (`PTR_POMPE_HYD_3A`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 |  | 0 |
| 1764 | Pompe hydraulique 3b (`PTR_POMPE_HYD_3B`) | sélecteur à crans | ARRET = 0, AUTO = 0.1, MARCHE = 0.2 |  | 0 |
| 1812 | Cache hydraulique coupure (`PTR_HYD_COUPURE_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |
| 9351 | Hydraulique : robinet coupe-feu droit (sans effet) (`PTR_HYD_COUPURE_D`) | poussoir maintenu | NORMAL = 0, COUPURE = 1 | 9561 | 0 |
| 9352 | Cache robinet coupe-feu droit (`PTR_HYD_COUPURE_D_CACHE`) | cache de sécurité | FERME = 0, OUVERT = 1 |  | 0 |

## MISSION

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1430 | Contre-mesures, mode (`PTR_CM_SEL_MODE`) | sélecteur à crans | OFF = 0, MAN = 0.1, SEMI = 0.2, AUTO = 0.3 |  | 0.1 |
| 1431 | Contre-mesures, programme (`PTR_CM_SEL_PROG`) | sélecteur à crans | FLARE = 0, CHAFF = 0.1, MIXED = 0.2, HEAVY = 0.3, PREVENT = 0.4, CORRIDOR = 0.5 |  | 0.2 |
| 1432 | Contre-mesures, brouilleur marche / arrêt (`PTR_CM_BROUILLAGE`) | poussoir à impulsion | 0 à 1 | 3432 | 0 |
| 1433 | Contre-mesures, larguer le programme choisi (`PTR_CM_TIR_PROG`) | poussoir à impulsion | 0 à 1 | 3433 | 0 |
| 1434 | Contre-mesures, larguer un leurre (`PTR_CM_TIR_LEURRE`) | poussoir à impulsion | 0 à 1 | 3434 | 0 |
| 1435 | Contre-mesures, larguer une paillette (`PTR_CM_TIR_PAILLETTE`) | poussoir à impulsion | 0 à 1 | 3435 | 0 |
| 1517 | Liaison donnees (`PTR_LIAISON_DONNEES`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1767 | Radar mission (`PTR_RADAR_MISSION`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3767 | 0 |
| 1768 | Optronique mission (`PTR_OPTRONIQUE_MISSION`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3768 | 0 |
| 1769 | Liaison 16 (`PTR_LIAISON_16`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3769 | 0 |
| 1770 | Autoprotection (`PTR_AUTOPROTECTION`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3770 | 0 |

## MOTEURS

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1457 | Moteur marche gauche (`PTR_MOTEUR_G_MARCHE`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1458 | Moteur marche droite (`PTR_MOTEUR_D_MARCHE`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1518 | Manette gaz gauche (`PTR_MANETTE_GAZ_G`) | levier continu | 0 à 1 |  | 0 |
| 1519 | Inverseur gauche (`PTR_INVERSEUR_G`) | levier à crans | REPLIE = 0, INVERSION = 1 |  | 0 |
| 1520 | Manette gaz droite (`PTR_MANETTE_GAZ_D`) | levier continu | 0 à 1 |  | 0 |
| 1521 | Inverseur droite (`PTR_INVERSEUR_D`) | levier à crans | REPLIE = 0, INVERSION = 1 |  | 0 |
| 1741 | Allumage (`PTR_ALLUMAGE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3741 | 0 |
| 1765 | APU marche (`PTR_APU_MARCHE`) | sélecteur, DEMARRAGE à rappel | ARRET = -1, MARCHE = 0, DEMARRAGE = 1 |  | -1 |
| 9364 | Demarrage : brassage gauche, auto, brassage droite (`PTR_DEMARREUR`) | sélecteur à crans | BRASSAGE GAUCHE = 0, AUTO = 0.1, BRASSAGE DROITE = 0.2 |  | 0.1 |
| 9365 | Regulation moteur gauche : EPR ou N1 (sans effet) (`PTR_MOTEUR_MODE_G`) | bascule 2 positions | EPR = 0, N1 = 1 |  | 0 |
| 9366 | Regulation moteur droit : EPR ou N1 (sans effet) (`PTR_MOTEUR_MODE_D`) | bascule 2 positions | EPR = 0, N1 = 1 |  | 0 |
| 1730 | Essai fuite (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1739 | Démarrage gauche (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1740 | Démarrage droite (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1742 | Ventilation moteur (sans bouton) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |

## NAVIGATION

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1006 | Secours baro (`PTR_SECOURS_BARO`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1007 | Secours cage (`PTR_SECOURS_CAGE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1010 | Secours réglage (`PTR_SECOURS_REGLAGE`) | molette sans fin + appui | rotation ; appui (arg 4010) : CALAGE STANDARD |  | 0 |
| 1068 | Baro gauche (`PTR_BARO_G`) | molette sans fin + appui | rotation ; appui (arg 4068) : CALAGE STANDARD |  | 0 |
| 1069 | Minima gauche (`PTR_MINIMA_G`) | molette sans fin + appui | rotation ; appui (arg 4069) : RADIO/BARO |  | 0 |
| 1082 | Baro droite (`PTR_BARO_D`) | molette sans fin + appui | rotation ; appui (arg 4082) : CALAGE STANDARD |  | 0 |
| 1083 | Minima droite (`PTR_MINIMA_D`) | molette sans fin + appui | rotation ; appui (arg 4083) : RADIO/BARO |  | 0 |
| 1453 | Réversion ADC (`PTR_REV_ADC`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3453 | 0 |
| 1454 | Réversion IRS (`PTR_REV_IRS`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3454 | 0 |
| 1463 | Radar météo site antenne (`PTR_RADAR_METEO_SITE`) | molette à butées, zéro au centre | -1 à 1 |  | 0 |
| 1464 | Radar météo gain (`PTR_RADAR_METEO_GAIN`) | molette à butées | 0 à 1 |  | 0 |
| 1465 | Radar météo mode (`PTR_RADAR_METEO_MODE`) | sélecteur à crans | ARRET = 0, VEILLE = 0.1, ESSAI = 0.2, METEO = 0.3, TURBULENCE = 0.4 |  | 0 |
| 1752 | GPWS terrain (`PTR_GPWS_TERRAIN`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3752 | 0 |
| 1753 | GPWS volets (`PTR_GPWS_VOLETS`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3753 | 0 |
| 1754 | GPWS pente (`PTR_GPWS_PENTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3754 | 0 |
| 9210 | Source de navigation NAV gauche (sans effet) (`PTR_NAV_SOURCE_NAV_G`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9211 | Source de navigation FMS gauche (sans effet) (`PTR_NAV_SOURCE_FMS_G`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9222 | Calage en pouces ou hectopascals gauche (sans effet) (`PTR_BARO_UNITE_G`) | sélecteur à crans | IN = 0, HPA = 0.1 |  | 0.1 |
| 9230 | Source de navigation NAV droite (sans effet) (`PTR_NAV_SOURCE_NAV_D`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9231 | Source de navigation FMS droite (sans effet) (`PTR_NAV_SOURCE_FMS_D`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9242 | Calage en pouces ou hectopascals droite (sans effet) (`PTR_BARO_UNITE_D`) | sélecteur à crans | IN = 0, HPA = 0.1 |  | 0.1 |
| 9341 | Montre gauche : selection (sans effet) (`PTR_MONTRE_G_SEL`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9342 | Montre gauche : temps ecoule (sans effet) (`PTR_MONTRE_G_ET`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9343 | Montre gauche : mode (sans effet) (`PTR_MONTRE_G_MODE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9344 | Montre gauche : chronometre (sans effet) (`PTR_MONTRE_G_CHR`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9345 | Montre droite : selection (sans effet) (`PTR_MONTRE_D_SEL`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9346 | Montre droite : temps ecoule (sans effet) (`PTR_MONTRE_D_ET`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9347 | Montre droite : mode (sans effet) (`PTR_MONTRE_D_MODE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9348 | Montre droite : chronometre (sans effet) (`PTR_MONTRE_D_CHR`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9384 | Compas de secours : ouvrir, refermer la trappe (`PTR_COMPAS_TRAPPE`) | bascule 2 positions | FERME = 0, OUVERT = 1 |  | 0 |
| 9403 | Ecran droit, autre source ADC (sans effet) (`PTR_PFD_D_ADC`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9404 | Ecran droit, autre source IRS (sans effet) (`PTR_PFD_D_IRS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1721 | Calage IRS 1 (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1722 | Calage IRS 2 (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1723 | Calage IRS 3 (sans bouton) | poussoir à impulsion | 0 à 1 |  | 0 |

## OPERATEURS

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 5101 | Poste 1 radio volume (`PTR_OP1_RAD_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5102 | Poste 1 radio silencieux (`PTR_OP1_RAD_SQL`) | molette à butées | 0 à 1 |  | 0.4 |
| 5103 | Poste 1 radio canal (`PTR_OP1_RAD_CANAL`) | molette sans fin + appui | rotation ; appui (arg 8103) : VALIDER |  | 0 |
| 5104 | Poste 1 radio luminosité (`PTR_OP1_RAD_LUM`) | molette à butées | 0 à 1 |  | 0.8 |
| 5105 | Poste 1 interphone volume (`PTR_OP1_INT_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5106 | Poste 1 interphone micro (`PTR_OP1_INT_MICRO`) | molette à butées | 0 à 1 |  | 0.6 |
| 5107 | Poste 1 interphone sonnerie (`PTR_OP1_INT_SONNERIE`) | molette à butées | 0 à 1 |  | 0.6 |
| 5108 | Poste 1 interphone luminosité (`PTR_OP1_INT_LUM`) | molette à butées | 0 à 1 |  | 0.8 |
| 5109 | Poste 1 audio volume (`PTR_OP1_AUD_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5110 | Poste 1 audio silencieux (`PTR_OP1_AUD_SQL`) | molette à butées | 0 à 1 |  | 0.4 |
| 5111 | Poste 1 rétroéclairage (`PTR_OP1_AUD_ECLAIR`) | molette à butées | 0 à 1 |  | 0.7 |
| 5112 | Poste 1 prises volume (`PTR_OP1_HAUT_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5113 | Poste 1 lampe intensité (`PTR_OP1_HAUT_LUM`) | molette à butées | 0 à 1 |  | 1 |
| 5114 | Poste 1 oxygène (`PTR_OP1_OXYGENE`) | sélecteur à crans | NORMAL = 0, 100 % = 0.1, SECOURS = 0.2 |  | 0 |
| 5115 | Poste 1 radio page COM (`PTR_OP1_RAD_COM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7115 | 1 |
| 5116 | Poste 1 radio page NAV (`PTR_OP1_RAD_NAV`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7116 | 0 |
| 5117 | Poste 1 radio page DATA (`PTR_OP1_RAD_DATA`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7117 | 0 |
| 5118 | Poste 1 radio page MENU (`PTR_OP1_RAD_MENU`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7118 | 0 |
| 5119 | Interphone opérateur 1 : cabine arrière (`PTR_OP1_INT_L1`) | poussoir maintenu | 0 à 1 | 7119 | 0 |
| 5120 | Interphone opérateur 1 : poste de pilotage (`PTR_OP1_INT_L2`) | poussoir maintenu | 0 à 1 | 7120 | 0 |
| 5121 | Interphone opérateur 1 : tout l’avion (`PTR_OP1_INT_L3`) | poussoir maintenu | 0 à 1 | 7121 | 1 |
| 5122 | Interphone opérateur 1 : coupé (`PTR_OP1_INT_L4`) | poussoir maintenu | 0 à 1 | 7122 | 0 |
| 5123 | Poste 1 appel (`PTR_OP1_APPEL`) | poussoir à impulsion | 0 à 1 | 7123 | 0 |
| 5124 | Poste 1 chrono marche/arrêt (`PTR_OP1_CHRONO`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5125 | Poste 1 chrono remise à zéro (`PTR_OP1_CHRONO_RAZ`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5126 | Poste 1 page situation aérienne (`PTR_OP1_PAGE_AIR`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7126 | 1 |
| 5127 | Poste 1 page SURF, encore un appui : MIX, SEA, GROUND (`PTR_OP1_PAGE_MER`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7127 | 0 |
| 5128 | Poste 1 page écoute radar (`PTR_OP1_PAGE_ESM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7128 | 0 |
| 5129 | Poste 1 page optronique (`PTR_OP1_PAGE_OPTRO`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7129 | 0 |
| 5130 | Poste 1 page liaisons (`PTR_OP1_PAGE_LIAISON`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7130 | 0 |
| 5131 | Poste 1 écoute VHF 1 (`PTR_OP1_AUD_VHF1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7131 | 1 |
| 5132 | Poste 1 écoute VHF 2 (`PTR_OP1_AUD_VHF2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7132 | 0 |
| 5133 | Poste 1 écoute VHF 3 (`PTR_OP1_AUD_VHF3`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7133 | 0 |
| 5134 | Poste 1 écoute UHF 1 (`PTR_OP1_AUD_UHF1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7134 | 1 |
| 5135 | Poste 1 écoute UHF 2 (`PTR_OP1_AUD_UHF2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7135 | 0 |
| 5136 | Poste 1 écoute HF (`PTR_OP1_AUD_HF`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7136 | 0 |
| 5137 | Poste 1 écoute liaison 16 (`PTR_OP1_AUD_L16`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7137 | 0 |
| 5138 | Poste 1 écoute satcom (`PTR_OP1_AUD_SATCOM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7138 | 0 |
| 5139 | Poste 1 écoute interphone 1 (`PTR_OP1_AUD_INT1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7139 | 1 |
| 5140 | Poste 1 écoute interphone 2 (`PTR_OP1_AUD_INT2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7140 | 0 |
| 5141 | Poste 1 écoute cabine (`PTR_OP1_AUD_CABINE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7141 | 0 |
| 5142 | Poste 1 écoute pilotes (`PTR_OP1_AUD_PILOTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7142 | 0 |
| 5143 | Poste 1 mode écoute (`PTR_OP1_AUD_ECOUTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7143 | 0 |
| 5144 | Poste 1 mode émission (`PTR_OP1_AUD_EMISSION`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7144 | 0 |
| 5145 | Poste 1 mode veille (`PTR_OP1_AUD_VEILLE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7145 | 1 |
| 5146 | Poste 1 alerte générale (`PTR_OP1_AUD_ALERTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7146 | 0 |
| 5147 | Poste 1 essai voyants (`PTR_OP1_AUD_ESSAI`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5148 | Poste 1 lampe de table (`PTR_OP1_AUD_LAMPE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7148 | 1 |
| 5149 | Poste 1 alimentation écrans (`PTR_OP1_ALIM`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 1 |
| 5150 | Poste 1 luminosité écrans (`PTR_OP1_LUM_ECRAN`) | molette à butées | 0 à 1 |  | 0.85 |
| 5151 | Poste 1 caméra : la prendre, la demander ou la rendre (`PTR_OP1_CAMERA`) | poussoir à impulsion | 0 à 1 | 7151 | 0 |
| 5152 | Poste 1 laser : armer / sécurité (`PTR_OP1_LASER`) | poussoir à impulsion | 0 à 1 | 7152 | 0 |
| 5153 | Poste 1 luminosité de la caméra (`PTR_OP1_CAM_LUM`) | molette à butées | 0 à 1 |  | 0.5 |
| 5154 | Poste 1 contraste de la caméra (`PTR_OP1_CAM_CTR`) | molette à butées | 0 à 1 |  | 0.6 |
| 5201 | Poste 2 radio volume (`PTR_OP2_RAD_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5202 | Poste 2 radio silencieux (`PTR_OP2_RAD_SQL`) | molette à butées | 0 à 1 |  | 0.4 |
| 5203 | Poste 2 radio canal (`PTR_OP2_RAD_CANAL`) | molette sans fin + appui | rotation ; appui (arg 8203) : VALIDER |  | 0 |
| 5204 | Poste 2 radio luminosité (`PTR_OP2_RAD_LUM`) | molette à butées | 0 à 1 |  | 0.8 |
| 5205 | Poste 2 interphone volume (`PTR_OP2_INT_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5206 | Poste 2 interphone micro (`PTR_OP2_INT_MICRO`) | molette à butées | 0 à 1 |  | 0.6 |
| 5207 | Poste 2 interphone sonnerie (`PTR_OP2_INT_SONNERIE`) | molette à butées | 0 à 1 |  | 0.6 |
| 5208 | Poste 2 interphone luminosité (`PTR_OP2_INT_LUM`) | molette à butées | 0 à 1 |  | 0.8 |
| 5209 | Poste 2 audio volume (`PTR_OP2_AUD_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5210 | Poste 2 audio silencieux (`PTR_OP2_AUD_SQL`) | molette à butées | 0 à 1 |  | 0.4 |
| 5211 | Poste 2 rétroéclairage (`PTR_OP2_AUD_ECLAIR`) | molette à butées | 0 à 1 |  | 0.7 |
| 5212 | Poste 2 prises volume (`PTR_OP2_HAUT_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5213 | Poste 2 lampe intensité (`PTR_OP2_HAUT_LUM`) | molette à butées | 0 à 1 |  | 1 |
| 5214 | Poste 2 oxygène (`PTR_OP2_OXYGENE`) | sélecteur à crans | NORMAL = 0, 100 % = 0.1, SECOURS = 0.2 |  | 0 |
| 5215 | Poste 2 radio page COM (`PTR_OP2_RAD_COM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7215 | 1 |
| 5216 | Poste 2 radio page NAV (`PTR_OP2_RAD_NAV`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7216 | 0 |
| 5217 | Poste 2 radio page DATA (`PTR_OP2_RAD_DATA`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7217 | 0 |
| 5218 | Poste 2 radio page MENU (`PTR_OP2_RAD_MENU`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7218 | 0 |
| 5219 | Interphone opérateur 2 : cabine arrière (`PTR_OP2_INT_L1`) | poussoir maintenu | 0 à 1 | 7219 | 0 |
| 5220 | Interphone opérateur 2 : poste de pilotage (`PTR_OP2_INT_L2`) | poussoir maintenu | 0 à 1 | 7220 | 0 |
| 5221 | Interphone opérateur 2 : tout l’avion (`PTR_OP2_INT_L3`) | poussoir maintenu | 0 à 1 | 7221 | 1 |
| 5222 | Interphone opérateur 2 : coupé (`PTR_OP2_INT_L4`) | poussoir maintenu | 0 à 1 | 7222 | 0 |
| 5223 | Poste 2 appel (`PTR_OP2_APPEL`) | poussoir à impulsion | 0 à 1 | 7223 | 0 |
| 5224 | Poste 2 chrono marche/arrêt (`PTR_OP2_CHRONO`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5225 | Poste 2 chrono remise à zéro (`PTR_OP2_CHRONO_RAZ`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5226 | Poste 2 page situation aérienne (`PTR_OP2_PAGE_AIR`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7226 | 0 |
| 5227 | Poste 2 page SURF, encore un appui : MIX, SEA, GROUND (`PTR_OP2_PAGE_MER`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7227 | 1 |
| 5228 | Poste 2 page écoute radar (`PTR_OP2_PAGE_ESM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7228 | 0 |
| 5229 | Poste 2 page optronique (`PTR_OP2_PAGE_OPTRO`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7229 | 0 |
| 5230 | Poste 2 page liaisons (`PTR_OP2_PAGE_LIAISON`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7230 | 0 |
| 5231 | Poste 2 écoute VHF 1 (`PTR_OP2_AUD_VHF1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7231 | 1 |
| 5232 | Poste 2 écoute VHF 2 (`PTR_OP2_AUD_VHF2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7232 | 0 |
| 5233 | Poste 2 écoute VHF 3 (`PTR_OP2_AUD_VHF3`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7233 | 0 |
| 5234 | Poste 2 écoute UHF 1 (`PTR_OP2_AUD_UHF1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7234 | 1 |
| 5235 | Poste 2 écoute UHF 2 (`PTR_OP2_AUD_UHF2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7235 | 0 |
| 5236 | Poste 2 écoute HF (`PTR_OP2_AUD_HF`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7236 | 0 |
| 5237 | Poste 2 écoute liaison 16 (`PTR_OP2_AUD_L16`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7237 | 0 |
| 5238 | Poste 2 écoute satcom (`PTR_OP2_AUD_SATCOM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7238 | 0 |
| 5239 | Poste 2 écoute interphone 1 (`PTR_OP2_AUD_INT1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7239 | 1 |
| 5240 | Poste 2 écoute interphone 2 (`PTR_OP2_AUD_INT2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7240 | 0 |
| 5241 | Poste 2 écoute cabine (`PTR_OP2_AUD_CABINE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7241 | 0 |
| 5242 | Poste 2 écoute pilotes (`PTR_OP2_AUD_PILOTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7242 | 0 |
| 5243 | Poste 2 mode écoute (`PTR_OP2_AUD_ECOUTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7243 | 0 |
| 5244 | Poste 2 mode émission (`PTR_OP2_AUD_EMISSION`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7244 | 0 |
| 5245 | Poste 2 mode veille (`PTR_OP2_AUD_VEILLE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7245 | 1 |
| 5246 | Poste 2 alerte générale (`PTR_OP2_AUD_ALERTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7246 | 0 |
| 5247 | Poste 2 essai voyants (`PTR_OP2_AUD_ESSAI`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5248 | Poste 2 lampe de table (`PTR_OP2_AUD_LAMPE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7248 | 1 |
| 5249 | Poste 2 alimentation écrans (`PTR_OP2_ALIM`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 1 |
| 5250 | Poste 2 luminosité écrans (`PTR_OP2_LUM_ECRAN`) | molette à butées | 0 à 1 |  | 0.85 |
| 5251 | Poste 2 caméra : la prendre, la demander ou la rendre (`PTR_OP2_CAMERA`) | poussoir à impulsion | 0 à 1 | 7251 | 0 |
| 5252 | Poste 2 laser : armer / sécurité (`PTR_OP2_LASER`) | poussoir à impulsion | 0 à 1 | 7252 | 0 |
| 5253 | Poste 2 luminosité de la caméra (`PTR_OP2_CAM_LUM`) | molette à butées | 0 à 1 |  | 0.5 |
| 5254 | Poste 2 contraste de la caméra (`PTR_OP2_CAM_CTR`) | molette à butées | 0 à 1 |  | 0.6 |
| 5301 | Poste 3 radio volume (`PTR_OP3_RAD_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5302 | Poste 3 radio silencieux (`PTR_OP3_RAD_SQL`) | molette à butées | 0 à 1 |  | 0.4 |
| 5303 | Poste 3 radio canal (`PTR_OP3_RAD_CANAL`) | molette sans fin + appui | rotation ; appui (arg 8303) : VALIDER |  | 0 |
| 5304 | Poste 3 radio luminosité (`PTR_OP3_RAD_LUM`) | molette à butées | 0 à 1 |  | 0.8 |
| 5305 | Poste 3 interphone volume (`PTR_OP3_INT_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5306 | Poste 3 interphone micro (`PTR_OP3_INT_MICRO`) | molette à butées | 0 à 1 |  | 0.6 |
| 5307 | Poste 3 interphone sonnerie (`PTR_OP3_INT_SONNERIE`) | molette à butées | 0 à 1 |  | 0.6 |
| 5308 | Poste 3 interphone luminosité (`PTR_OP3_INT_LUM`) | molette à butées | 0 à 1 |  | 0.8 |
| 5309 | Poste 3 audio volume (`PTR_OP3_AUD_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5310 | Poste 3 audio silencieux (`PTR_OP3_AUD_SQL`) | molette à butées | 0 à 1 |  | 0.4 |
| 5311 | Poste 3 rétroéclairage (`PTR_OP3_AUD_ECLAIR`) | molette à butées | 0 à 1 |  | 0.7 |
| 5312 | Poste 3 prises volume (`PTR_OP3_HAUT_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5313 | Poste 3 lampe intensité (`PTR_OP3_HAUT_LUM`) | molette à butées | 0 à 1 |  | 1 |
| 5314 | Poste 3 oxygène (`PTR_OP3_OXYGENE`) | sélecteur à crans | NORMAL = 0, 100 % = 0.1, SECOURS = 0.2 |  | 0 |
| 5315 | Poste 3 radio page COM (`PTR_OP3_RAD_COM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7315 | 1 |
| 5316 | Poste 3 radio page NAV (`PTR_OP3_RAD_NAV`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7316 | 0 |
| 5317 | Poste 3 radio page DATA (`PTR_OP3_RAD_DATA`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7317 | 0 |
| 5318 | Poste 3 radio page MENU (`PTR_OP3_RAD_MENU`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7318 | 0 |
| 5319 | Interphone opérateur 3 : cabine arrière (`PTR_OP3_INT_L1`) | poussoir maintenu | 0 à 1 | 7319 | 0 |
| 5320 | Interphone opérateur 3 : poste de pilotage (`PTR_OP3_INT_L2`) | poussoir maintenu | 0 à 1 | 7320 | 0 |
| 5321 | Interphone opérateur 3 : tout l’avion (`PTR_OP3_INT_L3`) | poussoir maintenu | 0 à 1 | 7321 | 1 |
| 5322 | Interphone opérateur 3 : coupé (`PTR_OP3_INT_L4`) | poussoir maintenu | 0 à 1 | 7322 | 0 |
| 5323 | Poste 3 appel (`PTR_OP3_APPEL`) | poussoir à impulsion | 0 à 1 | 7323 | 0 |
| 5324 | Poste 3 chrono marche/arrêt (`PTR_OP3_CHRONO`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5325 | Poste 3 chrono remise à zéro (`PTR_OP3_CHRONO_RAZ`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5326 | Poste 3 page situation aérienne (`PTR_OP3_PAGE_AIR`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7326 | 0 |
| 5327 | Poste 3 page SURF, encore un appui : MIX, SEA, GROUND (`PTR_OP3_PAGE_MER`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7327 | 0 |
| 5328 | Poste 3 page écoute radar (`PTR_OP3_PAGE_ESM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7328 | 1 |
| 5329 | Poste 3 page optronique (`PTR_OP3_PAGE_OPTRO`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7329 | 0 |
| 5330 | Poste 3 page liaisons (`PTR_OP3_PAGE_LIAISON`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7330 | 0 |
| 5331 | Poste 3 écoute VHF 1 (`PTR_OP3_AUD_VHF1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7331 | 1 |
| 5332 | Poste 3 écoute VHF 2 (`PTR_OP3_AUD_VHF2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7332 | 0 |
| 5333 | Poste 3 écoute VHF 3 (`PTR_OP3_AUD_VHF3`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7333 | 0 |
| 5334 | Poste 3 écoute UHF 1 (`PTR_OP3_AUD_UHF1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7334 | 1 |
| 5335 | Poste 3 écoute UHF 2 (`PTR_OP3_AUD_UHF2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7335 | 0 |
| 5336 | Poste 3 écoute HF (`PTR_OP3_AUD_HF`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7336 | 0 |
| 5337 | Poste 3 écoute liaison 16 (`PTR_OP3_AUD_L16`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7337 | 0 |
| 5338 | Poste 3 écoute satcom (`PTR_OP3_AUD_SATCOM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7338 | 0 |
| 5339 | Poste 3 écoute interphone 1 (`PTR_OP3_AUD_INT1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7339 | 1 |
| 5340 | Poste 3 écoute interphone 2 (`PTR_OP3_AUD_INT2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7340 | 0 |
| 5341 | Poste 3 écoute cabine (`PTR_OP3_AUD_CABINE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7341 | 0 |
| 5342 | Poste 3 écoute pilotes (`PTR_OP3_AUD_PILOTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7342 | 0 |
| 5343 | Poste 3 mode écoute (`PTR_OP3_AUD_ECOUTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7343 | 0 |
| 5344 | Poste 3 mode émission (`PTR_OP3_AUD_EMISSION`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7344 | 0 |
| 5345 | Poste 3 mode veille (`PTR_OP3_AUD_VEILLE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7345 | 1 |
| 5346 | Poste 3 alerte générale (`PTR_OP3_AUD_ALERTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7346 | 0 |
| 5347 | Poste 3 essai voyants (`PTR_OP3_AUD_ESSAI`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5348 | Poste 3 lampe de table (`PTR_OP3_AUD_LAMPE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7348 | 1 |
| 5349 | Poste 3 alimentation écrans (`PTR_OP3_ALIM`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 1 |
| 5350 | Poste 3 luminosité écrans (`PTR_OP3_LUM_ECRAN`) | molette à butées | 0 à 1 |  | 0.85 |
| 5351 | Poste 3 caméra : la prendre, la demander ou la rendre (`PTR_OP3_CAMERA`) | poussoir à impulsion | 0 à 1 | 7351 | 0 |
| 5352 | Poste 3 laser : armer / sécurité (`PTR_OP3_LASER`) | poussoir à impulsion | 0 à 1 | 7352 | 0 |
| 5353 | Poste 3 luminosité de la caméra (`PTR_OP3_CAM_LUM`) | molette à butées | 0 à 1 |  | 0.5 |
| 5354 | Poste 3 contraste de la caméra (`PTR_OP3_CAM_CTR`) | molette à butées | 0 à 1 |  | 0.6 |
| 5401 | Poste 4 radio volume (`PTR_OP4_RAD_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5402 | Poste 4 radio silencieux (`PTR_OP4_RAD_SQL`) | molette à butées | 0 à 1 |  | 0.4 |
| 5403 | Poste 4 radio canal (`PTR_OP4_RAD_CANAL`) | molette sans fin + appui | rotation ; appui (arg 8403) : VALIDER |  | 0 |
| 5404 | Poste 4 radio luminosité (`PTR_OP4_RAD_LUM`) | molette à butées | 0 à 1 |  | 0.8 |
| 5405 | Poste 4 interphone volume (`PTR_OP4_INT_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5406 | Poste 4 interphone micro (`PTR_OP4_INT_MICRO`) | molette à butées | 0 à 1 |  | 0.6 |
| 5407 | Poste 4 interphone sonnerie (`PTR_OP4_INT_SONNERIE`) | molette à butées | 0 à 1 |  | 0.6 |
| 5408 | Poste 4 interphone luminosité (`PTR_OP4_INT_LUM`) | molette à butées | 0 à 1 |  | 0.8 |
| 5409 | Poste 4 audio volume (`PTR_OP4_AUD_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5410 | Poste 4 audio silencieux (`PTR_OP4_AUD_SQL`) | molette à butées | 0 à 1 |  | 0.4 |
| 5411 | Poste 4 rétroéclairage (`PTR_OP4_AUD_ECLAIR`) | molette à butées | 0 à 1 |  | 0.7 |
| 5412 | Poste 4 prises volume (`PTR_OP4_HAUT_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5413 | Poste 4 lampe intensité (`PTR_OP4_HAUT_LUM`) | molette à butées | 0 à 1 |  | 1 |
| 5414 | Poste 4 oxygène (`PTR_OP4_OXYGENE`) | sélecteur à crans | NORMAL = 0, 100 % = 0.1, SECOURS = 0.2 |  | 0 |
| 5415 | Poste 4 radio page COM (`PTR_OP4_RAD_COM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7415 | 1 |
| 5416 | Poste 4 radio page NAV (`PTR_OP4_RAD_NAV`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7416 | 0 |
| 5417 | Poste 4 radio page DATA (`PTR_OP4_RAD_DATA`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7417 | 0 |
| 5418 | Poste 4 radio page MENU (`PTR_OP4_RAD_MENU`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7418 | 0 |
| 5419 | Interphone opérateur 4 : cabine arrière (`PTR_OP4_INT_L1`) | poussoir maintenu | 0 à 1 | 7419 | 0 |
| 5420 | Interphone opérateur 4 : poste de pilotage (`PTR_OP4_INT_L2`) | poussoir maintenu | 0 à 1 | 7420 | 0 |
| 5421 | Interphone opérateur 4 : tout l’avion (`PTR_OP4_INT_L3`) | poussoir maintenu | 0 à 1 | 7421 | 1 |
| 5422 | Interphone opérateur 4 : coupé (`PTR_OP4_INT_L4`) | poussoir maintenu | 0 à 1 | 7422 | 0 |
| 5423 | Poste 4 appel (`PTR_OP4_APPEL`) | poussoir à impulsion | 0 à 1 | 7423 | 0 |
| 5424 | Poste 4 chrono marche/arrêt (`PTR_OP4_CHRONO`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5425 | Poste 4 chrono remise à zéro (`PTR_OP4_CHRONO_RAZ`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5426 | Poste 4 page situation aérienne (`PTR_OP4_PAGE_AIR`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7426 | 0 |
| 5427 | Poste 4 page SURF, encore un appui : MIX, SEA, GROUND (`PTR_OP4_PAGE_MER`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7427 | 0 |
| 5428 | Poste 4 page écoute radar (`PTR_OP4_PAGE_ESM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7428 | 0 |
| 5429 | Poste 4 page optronique (`PTR_OP4_PAGE_OPTRO`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7429 | 1 |
| 5430 | Poste 4 page liaisons (`PTR_OP4_PAGE_LIAISON`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7430 | 0 |
| 5431 | Poste 4 écoute VHF 1 (`PTR_OP4_AUD_VHF1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7431 | 1 |
| 5432 | Poste 4 écoute VHF 2 (`PTR_OP4_AUD_VHF2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7432 | 0 |
| 5433 | Poste 4 écoute VHF 3 (`PTR_OP4_AUD_VHF3`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7433 | 0 |
| 5434 | Poste 4 écoute UHF 1 (`PTR_OP4_AUD_UHF1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7434 | 1 |
| 5435 | Poste 4 écoute UHF 2 (`PTR_OP4_AUD_UHF2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7435 | 0 |
| 5436 | Poste 4 écoute HF (`PTR_OP4_AUD_HF`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7436 | 0 |
| 5437 | Poste 4 écoute liaison 16 (`PTR_OP4_AUD_L16`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7437 | 0 |
| 5438 | Poste 4 écoute satcom (`PTR_OP4_AUD_SATCOM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7438 | 0 |
| 5439 | Poste 4 écoute interphone 1 (`PTR_OP4_AUD_INT1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7439 | 1 |
| 5440 | Poste 4 écoute interphone 2 (`PTR_OP4_AUD_INT2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7440 | 0 |
| 5441 | Poste 4 écoute cabine (`PTR_OP4_AUD_CABINE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7441 | 0 |
| 5442 | Poste 4 écoute pilotes (`PTR_OP4_AUD_PILOTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7442 | 0 |
| 5443 | Poste 4 mode écoute (`PTR_OP4_AUD_ECOUTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7443 | 0 |
| 5444 | Poste 4 mode émission (`PTR_OP4_AUD_EMISSION`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7444 | 0 |
| 5445 | Poste 4 mode veille (`PTR_OP4_AUD_VEILLE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7445 | 1 |
| 5446 | Poste 4 alerte générale (`PTR_OP4_AUD_ALERTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7446 | 0 |
| 5447 | Poste 4 essai voyants (`PTR_OP4_AUD_ESSAI`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5448 | Poste 4 lampe de table (`PTR_OP4_AUD_LAMPE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7448 | 1 |
| 5449 | Poste 4 alimentation écrans (`PTR_OP4_ALIM`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 1 |
| 5450 | Poste 4 luminosité écrans (`PTR_OP4_LUM_ECRAN`) | molette à butées | 0 à 1 |  | 0.85 |
| 5451 | Poste 4 caméra : la prendre, la demander ou la rendre (`PTR_OP4_CAMERA`) | poussoir à impulsion | 0 à 1 | 7451 | 0 |
| 5452 | Poste 4 laser : armer / sécurité (`PTR_OP4_LASER`) | poussoir à impulsion | 0 à 1 | 7452 | 0 |
| 5453 | Poste 4 luminosité de la caméra (`PTR_OP4_CAM_LUM`) | molette à butées | 0 à 1 |  | 0.5 |
| 5454 | Poste 4 contraste de la caméra (`PTR_OP4_CAM_CTR`) | molette à butées | 0 à 1 |  | 0.6 |
| 5501 | Poste 5 radio volume (`PTR_OP5_RAD_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5502 | Poste 5 radio silencieux (`PTR_OP5_RAD_SQL`) | molette à butées | 0 à 1 |  | 0.4 |
| 5503 | Poste 5 radio canal (`PTR_OP5_RAD_CANAL`) | molette sans fin + appui | rotation ; appui (arg 8503) : VALIDER |  | 0 |
| 5504 | Poste 5 radio luminosité (`PTR_OP5_RAD_LUM`) | molette à butées | 0 à 1 |  | 0.8 |
| 5505 | Poste 5 interphone volume (`PTR_OP5_INT_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5506 | Poste 5 interphone micro (`PTR_OP5_INT_MICRO`) | molette à butées | 0 à 1 |  | 0.6 |
| 5507 | Poste 5 interphone sonnerie (`PTR_OP5_INT_SONNERIE`) | molette à butées | 0 à 1 |  | 0.6 |
| 5508 | Poste 5 interphone luminosité (`PTR_OP5_INT_LUM`) | molette à butées | 0 à 1 |  | 0.8 |
| 5509 | Poste 5 audio volume (`PTR_OP5_AUD_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5510 | Poste 5 audio silencieux (`PTR_OP5_AUD_SQL`) | molette à butées | 0 à 1 |  | 0.4 |
| 5511 | Poste 5 rétroéclairage (`PTR_OP5_AUD_ECLAIR`) | molette à butées | 0 à 1 |  | 0.7 |
| 5512 | Poste 5 prises volume (`PTR_OP5_HAUT_VOL`) | molette à butées | 0 à 1 |  | 0.6 |
| 5513 | Poste 5 lampe intensité (`PTR_OP5_HAUT_LUM`) | molette à butées | 0 à 1 |  | 1 |
| 5514 | Poste 5 oxygène (`PTR_OP5_OXYGENE`) | sélecteur à crans | NORMAL = 0, 100 % = 0.1, SECOURS = 0.2 |  | 0 |
| 5515 | Poste 5 radio page COM (`PTR_OP5_RAD_COM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7515 | 1 |
| 5516 | Poste 5 radio page NAV (`PTR_OP5_RAD_NAV`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7516 | 0 |
| 5517 | Poste 5 radio page DATA (`PTR_OP5_RAD_DATA`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7517 | 0 |
| 5518 | Poste 5 radio page MENU (`PTR_OP5_RAD_MENU`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7518 | 0 |
| 5519 | Interphone opérateur 5 : cabine arrière (`PTR_OP5_INT_L1`) | poussoir maintenu | 0 à 1 | 7519 | 0 |
| 5520 | Interphone opérateur 5 : poste de pilotage (`PTR_OP5_INT_L2`) | poussoir maintenu | 0 à 1 | 7520 | 0 |
| 5521 | Interphone opérateur 5 : tout l’avion (`PTR_OP5_INT_L3`) | poussoir maintenu | 0 à 1 | 7521 | 1 |
| 5522 | Interphone opérateur 5 : coupé (`PTR_OP5_INT_L4`) | poussoir maintenu | 0 à 1 | 7522 | 0 |
| 5523 | Poste 5 appel (`PTR_OP5_APPEL`) | poussoir à impulsion | 0 à 1 | 7523 | 0 |
| 5524 | Poste 5 chrono marche/arrêt (`PTR_OP5_CHRONO`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5525 | Poste 5 chrono remise à zéro (`PTR_OP5_CHRONO_RAZ`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5526 | Poste 5 page situation aérienne (`PTR_OP5_PAGE_AIR`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7526 | 0 |
| 5527 | Poste 5 page SURF, encore un appui : MIX, SEA, GROUND (`PTR_OP5_PAGE_MER`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7527 | 0 |
| 5528 | Poste 5 page écoute radar (`PTR_OP5_PAGE_ESM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7528 | 0 |
| 5529 | Poste 5 page optronique (`PTR_OP5_PAGE_OPTRO`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7529 | 0 |
| 5530 | Poste 5 page liaisons (`PTR_OP5_PAGE_LIAISON`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7530 | 1 |
| 5531 | Poste 5 écoute VHF 1 (`PTR_OP5_AUD_VHF1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7531 | 1 |
| 5532 | Poste 5 écoute VHF 2 (`PTR_OP5_AUD_VHF2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7532 | 0 |
| 5533 | Poste 5 écoute VHF 3 (`PTR_OP5_AUD_VHF3`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7533 | 0 |
| 5534 | Poste 5 écoute UHF 1 (`PTR_OP5_AUD_UHF1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7534 | 1 |
| 5535 | Poste 5 écoute UHF 2 (`PTR_OP5_AUD_UHF2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7535 | 0 |
| 5536 | Poste 5 écoute HF (`PTR_OP5_AUD_HF`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7536 | 0 |
| 5537 | Poste 5 écoute liaison 16 (`PTR_OP5_AUD_L16`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7537 | 0 |
| 5538 | Poste 5 écoute satcom (`PTR_OP5_AUD_SATCOM`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7538 | 0 |
| 5539 | Poste 5 écoute interphone 1 (`PTR_OP5_AUD_INT1`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7539 | 1 |
| 5540 | Poste 5 écoute interphone 2 (`PTR_OP5_AUD_INT2`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7540 | 0 |
| 5541 | Poste 5 écoute cabine (`PTR_OP5_AUD_CABINE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7541 | 0 |
| 5542 | Poste 5 écoute pilotes (`PTR_OP5_AUD_PILOTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7542 | 0 |
| 5543 | Poste 5 mode écoute (`PTR_OP5_AUD_ECOUTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7543 | 0 |
| 5544 | Poste 5 mode émission (`PTR_OP5_AUD_EMISSION`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7544 | 0 |
| 5545 | Poste 5 mode veille (`PTR_OP5_AUD_VEILLE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7545 | 1 |
| 5546 | Poste 5 alerte générale (`PTR_OP5_AUD_ALERTE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7546 | 0 |
| 5547 | Poste 5 essai voyants (`PTR_OP5_AUD_ESSAI`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 5548 | Poste 5 lampe de table (`PTR_OP5_AUD_LAMPE`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 7548 | 1 |
| 5549 | Poste 5 alimentation écrans (`PTR_OP5_ALIM`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 1 |
| 5550 | Poste 5 luminosité écrans (`PTR_OP5_LUM_ECRAN`) | molette à butées | 0 à 1 |  | 0.85 |
| 5551 | Poste 5 caméra : la prendre, la demander ou la rendre (`PTR_OP5_CAMERA`) | poussoir à impulsion | 0 à 1 | 7551 | 0 |
| 5552 | Poste 5 laser : armer / sécurité (`PTR_OP5_LASER`) | poussoir à impulsion | 0 à 1 | 7552 | 0 |
| 5553 | Poste 5 luminosité de la caméra (`PTR_OP5_CAM_LUM`) | molette à butées | 0 à 1 |  | 0.5 |
| 5554 | Poste 5 contraste de la caméra (`PTR_OP5_CAM_CTR`) | molette à butées | 0 à 1 |  | 0.6 |

## PILOTE_AUTO

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1038 | PA route 1 (`PTR_PA_CRS1`) | molette sans fin + appui | rotation ; appui (arg 4038) : DIRECT |  | 0 |
| 1039 | PA vitesse (`PTR_PA_SPD`) | molette sans fin + appui | rotation ; appui (arg 4039) : IAS/MACH |  | 0 |
| 1040 | PA cap (`PTR_PA_HDG`) | molette sans fin + appui | rotation ; appui (arg 4040) : SYNCHRO |  | 0 |
| 1041 | PA route 2 (`PTR_PA_CRS2`) | molette sans fin + appui | rotation ; appui (arg 4041) : DIRECT |  | 0 |
| 1042 | PA altitude (`PTR_PA_ALT`) | molette sans fin + appui | rotation ; appui (arg 4042) : PAS 100/1000 |  | 0 |
| 1043 | PA FLC (`PTR_PA_FLC`) | poussoir à impulsion | 0 à 1 | 3043 | 0 |
| 1044 | PA VNAV (`PTR_PA_VNAV`) | poussoir à impulsion | 0 à 1 | 3044 | 0 |
| 1045 | PA FD 1 (`PTR_PA_FD1`) | poussoir à impulsion | 0 à 1 | 3045 | 0 |
| 1046 | PA AP (`PTR_PA_AP`) | poussoir à impulsion | 0 à 1 | 3046 | 0 |
| 1047 | PA amortisseur de lacet (`PTR_PA_YD`) | poussoir à impulsion | 0 à 1 | 3047 | 0 |
| 1049 | PA cap sélection (`PTR_PA_HDG_SEL`) | poussoir à impulsion | 0 à 1 | 3049 | 0 |
| 1050 | PA NAV (`PTR_PA_NAV`) | poussoir à impulsion | 0 à 1 | 3050 | 0 |
| 1051 | PA approche (`PTR_PA_APPR`) | poussoir à impulsion | 0 à 1 | 3051 | 0 |
| 1052 | PA vitesse verticale (`PTR_PA_VS`) | poussoir à impulsion | 0 à 1 | 3052 | 0 |
| 1053 | PA altitude maintien (`PTR_PA_ALT_HOLD`) | poussoir à impulsion | 0 à 1 | 3053 | 0 |
| 1054 | PA vitesse FMS / manuelle (`PTR_PA_SPD_MAN`) | sélecteur à crans | FMS = 0, MAN = 0.1 |  | 0.1 |
| 1055 | PA demi-inclinaison (`PTR_PA_BANK`) | poussoir à impulsion | 0 à 1 | 3055 | 0 |
| 1056 | PA FD 2 (`PTR_PA_FD2`) | poussoir à impulsion | 0 à 1 | 3056 | 0 |
| 1070 | FD reversion gauche (`PTR_FD_REVERSION_G`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3070 | 0 |
| 1084 | FD reversion droite (`PTR_FD_REVERSION_D`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3084 | 0 |
| 9200 | PA route inverse (sans effet) (`PTR_PA_BC`) | poussoir à impulsion | 0 à 1 | 9250 | 0 |
| 9201 | PA couplage pilote / copilote (sans effet) (`PTR_PA_CPL`) | poussoir à impulsion | 0 à 1 | 9251 | 0 |
| 9202 | PA descente de secours (sans effet) (`PTR_PA_EDM`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9203 | Cache EDM (`PTR_PA_EDM_CACHE`) | cache de sécurité | 0 à 1 |  | 0 |
| 9204 | PA altitude en pieds ou en metres (sans effet) (`PTR_PA_ALT_UNITE`) | sélecteur à crans | FT = 0, M = 0.1 |  | 0 |
| 9205 | PA molette de vitesse verticale (`PTR_PA_VS_MOLETTE`) | molette sans fin + appui | rotation ; appui (arg undefined) :  |  | 0 |
| 9402 | Pilote automatique, calculateur 1 ou 2 (sans effet) (`PTR_AFCS_CANAL`) | poussoir à impulsion | 0 à 1 |  | 0 |

## RADIO

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1021 | Micro masque gauche (`PTR_LAT_G_MICRO_MASQUE`) | bascule 2 positions | CASQUE = 0, MASQUE = 1 |  | 0 |
| 1022 | Haut parleur gauche (`PTR_LAT_G_HAUT_PARLEUR`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1031 | Micro masque droite (`PTR_LAT_D_MICRO_MASQUE`) | bascule 2 positions | CASQUE = 0, MASQUE = 1 |  | 0 |
| 1032 | Haut parleur droite (`PTR_LAT_D_HAUT_PARLEUR`) | bascule 2 positions | ARRET = 0, MARCHE = 1 |  | 0 |
| 1058 | Radio COM 1 gauche (`PTR_RADIO_G_COM`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1059 | Radio COM 2 gauche (`PTR_RADIO_G_COM2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1060 | Radio NAV gauche (`PTR_RADIO_G_NAV`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1061 | Radio NAV 2 gauche (`PTR_RADIO_G_NAV2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1062 | Radio ATC 1 gauche (`PTR_RADIO_G_ATC`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1063 | Radio ATC 2 gauche (`PTR_RADIO_G_ATC2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1064 | Radio volume gauche (`PTR_RADIO_G_VOL`) | molette à butées | 0 à 1 |  | 0 |
| 1065 | Radio fréquence gauche (`PTR_RADIO_G_FREQ`) | molette sans fin + appui | rotation ; appui (arg 4065) : PERMUTER |  | 0 |
| 1072 | Radio COM 1 droite (`PTR_RADIO_D_COM`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1073 | Radio COM 2 droite (`PTR_RADIO_D_COM2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1074 | Radio NAV droite (`PTR_RADIO_D_NAV`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1075 | Radio NAV 2 droite (`PTR_RADIO_D_NAV2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1076 | Radio ATC 1 droite (`PTR_RADIO_D_ATC`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1077 | Radio ATC 2 droite (`PTR_RADIO_D_ATC2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1078 | Radio volume droite (`PTR_RADIO_D_VOL`) | molette à butées | 0 à 1 |  | 0 |
| 1079 | Radio fréquence droite (`PTR_RADIO_D_FREQ`) | molette sans fin + appui | rotation ; appui (arg 4079) : PERMUTER |  | 0 |
| 1355 | Audio gauche VHF1 (`PTR_AUDIO_G_01`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1356 | Audio gauche VHF2 (`PTR_AUDIO_G_02`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1357 | Audio gauche VHF3 (`PTR_AUDIO_G_03`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1358 | Audio gauche UHF (`PTR_AUDIO_G_04`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1359 | Audio gauche HF (`PTR_AUDIO_G_05`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1360 | Audio gauche SATCOM (`PTR_AUDIO_G_06`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1361 | Audio gauche INTERPHONE (`PTR_AUDIO_G_07`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1362 | Audio gauche NAV1 (`PTR_AUDIO_G_08`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1363 | Audio gauche NAV2 (`PTR_AUDIO_G_09`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1364 | Audio gauche DME (`PTR_AUDIO_G_10`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1365 | Audio gauche MKR (`PTR_AUDIO_G_11`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1366 | Audio gauche ADF (`PTR_AUDIO_G_12`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1367 | Audio gauche HAUT-PARLEUR (`PTR_AUDIO_G_13`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1368 | Audio gauche MASQUE (`PTR_AUDIO_G_14`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1369 | Audio gauche EMISSION VHF1 (`PTR_AUDIO_G_15`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1370 | Audio gauche EMISSION VHF2 (`PTR_AUDIO_G_16`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1371 | Audio gauche EMISSION VHF3 (`PTR_AUDIO_G_17`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1372 | Audio gauche EMISSION UHF (`PTR_AUDIO_G_18`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1373 | Audio gauche EMISSION HF (`PTR_AUDIO_G_19`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1374 | Audio gauche EMISSION SATCOM (`PTR_AUDIO_G_20`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1375 | Audio gauche EMISSION CABINE (`PTR_AUDIO_G_21`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1466 | TCAS (`PTR_TCAS`) | sélecteur à crans | VEILLE = 0, XPDR = 0.1, ALT = 0.2, TA = 0.3, TA/RA = 0.4 |  | 0 |
| 1503 | SATCOM volume (`PTR_SATCOM_VOL`) | molette à butées | 0 à 1 |  | 0 |
| 1504 | Cabine volume (`PTR_CABINE_VOL`) | molette à butées | 0 à 1 |  | 0 |
| 1505 | Appel cabine (`PTR_APPEL_CABINE`) | poussoir à impulsion | 0 à 1 | 3505 | 0 |
| 1506 | Appel mission (`PTR_APPEL_MISSION`) | poussoir à impulsion | 0 à 1 | 3506 | 0 |
| 1515 | ACARS (`PTR_ACARS`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 7996 | Interphone gauche, a qui je parle (`PTR_LAT_G_INTERCOM`) | bascule 2 positions | TOUT L'AVION = 0, POSTE SEUL = 1 |  | 0 |
| 7997 | Interphone droite, a qui je parle (`PTR_LAT_D_INTERCOM`) | bascule 2 positions | TOUT L'AVION = 0, POSTE SEUL = 1 |  | 0 |
| 9216 | Radio gauche : page suivante (`PTR_RADIO_G_PAGE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9217 | Radio : menu gauche (sans effet) (`PTR_RADIO_MENU_G`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9218 | Transpondeur : identification gauche (`PTR_RADIO_IDENT_G`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9219 | Radio : poste 1 / 2 gauche (`PTR_RADIO_CROISE_G`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9236 | Radio droite : page suivante (`PTR_RADIO_D_PAGE`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9237 | Radio : menu droite (sans effet) (`PTR_RADIO_MENU_D`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9238 | Transpondeur : identification droite (`PTR_RADIO_IDENT_D`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9239 | Radio : poste 1 / 2 droite (`PTR_RADIO_CROISE_D`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9401 | Reglage radio de secours TUNE (`PTR_TUNE_RADIO`) | sélecteur à crans | VHF2 121.5 = 0, NORMAL = 0.1, ECRAN INHIBE = 0.2 |  | 0.1 |
| 9413 | Emission SATCOM KA au sol (sans effet) (`PTR_KA_SAT`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9434 | Audio gauche ADF2 (sans effet) (`PTR_AUDIO_G_ADF2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9435 | Audio gauche DME2 (sans effet) (`PTR_AUDIO_G_DME2`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9436 | Audio gauche ID / BOTH / V (sans effet) (`PTR_AUDIO_G_ID`) | sélecteur à crans | ID = 0, BOTH = 0.1, VOIX = 0.2 |  | 0.1 |
| 9437 | Audio gauche ST (sans effet) (`PTR_AUDIO_G_ST`) | molette à butées | 0 à 1 |  | 0 |
| 9438 | Audio gauche VOX (sans effet) (`PTR_AUDIO_G_VOX`) | molette à butées | 0 à 1 |  | 0 |
| 9440 | Audio droit EMISSION VHF1 (sans effet) (`PTR_AUDIO_D_15`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9441 | Audio droit EMISSION VHF2 (sans effet) (`PTR_AUDIO_D_16`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9442 | Audio droit EMISSION VHF3 (sans effet) (`PTR_AUDIO_D_17`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9443 | Audio droit EMISSION UHF (sans effet) (`PTR_AUDIO_D_18`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9444 | Audio droit EMISSION HF (sans effet) (`PTR_AUDIO_D_19`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9445 | Audio droit EMISSION SATCOM (sans effet) (`PTR_AUDIO_D_20`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9446 | Audio droit EMISSION CABINE (sans effet) (`PTR_AUDIO_D_21`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9447 | Audio droit INTERPHONE (sans effet) (`PTR_AUDIO_D_07`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9448 | Audio droit HAUT-PARLEUR (sans effet) (`PTR_AUDIO_D_13`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9449 | Audio droit MASQUE (sans effet) (`PTR_AUDIO_D_14`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 1716 | Radio secours (sans bouton) | poussoir maintenu | ARRET = 0, MARCHE = 1 |  | 0 |

## RESEAU

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|


## TOUCHES

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|


## TRAIN

| Arg | Commande | Type | Valeurs | Voyant | Repos |
|---|---|---|---|---|---|
| 1011 | Autobrake (`PTR_AUTOBRAKE`) | sélecteur à crans | ARRET = 0, FAIBLE = 0.1, MOYEN = 0.2, FORT = 0.3 |  | 0 |
| 1012 | Alarme train silence (`PTR_ALARME_TRAIN_MUTE`) | poussoir à impulsion | 0 à 1 | 3012 | 0 |
| 1013 | Train secours (`PTR_TRAIN_SECOURS`) | poussoir maintenu | ARRET = 0, MARCHE = 1 | 3013 | 0 |
| 1200 | Levier train (`PTR_LEVIER_TRAIN`) | levier à crans | SORTI = 0, RENTRE = 1 |  | 0 |
| 1509 | Orientation roue avant (`PTR_NOSE_STEER`) | bascule 2 positions | ARRET = 0, ARME = 0.1 |  | 0 |
| 1524 | Frein parc (`PTR_FREIN_PARC`) | levier à crans | DESSERRE = 0, SERRE = 1 |  | 0 |
| 9300 | Deverrouillage du levier de train (sans effet) (`PTR_TRAIN_VERROU`) | poussoir à impulsion | 0 à 1 |  | 0 |
| 9301 | Annulation alarme freins chauds (sans effet) (`PTR_FREINS_SURCHAUFFE`) | poussoir à impulsion | 0 à 1 |  | 0 |

## Écrans

Chaque écran a trois connecteurs : `_CENTER`, `_DOWN` (milieu du bas), `_RIGHT` (milieu de la droite).

| Écran | Largeur (m) | Hauteur (m) |
|---|---|---|
| ECRAN_1 | 0.307 | 0.23 |
| ECRAN_2 | 0.307 | 0.23 |
| ECRAN_3 | 0.307 | 0.23 |
| ECRAN_4 | 0.307 | 0.23 |
| ECRAN_SECOURS | 0.058 | 0.058 |
| ECRAN_LAT_G | 0.09 | 0.055 |
| ECRAN_LAT_D | 0.09 | 0.055 |
| AFF_PA_1 | 0.046 | 0.013 |
| AFF_PA_2 | 0.046 | 0.013 |
| AFF_PA_3 | 0.046 | 0.013 |
| AFF_PA_4 | 0.046 | 0.013 |
| AFF_RADIO_G | 0.052 | 0.044 |
| AFF_RADIO_D | 0.052 | 0.044 |
| VERRE_VISEUR | 0.2422 | 0.162 |
| ECRAN_TABLETTE_G | 0.236 | 0.174 |
| ECRAN_TABLETTE_D | 0.236 | 0.174 |
| ECRAN_OP_1 | 0.64 | 0.42 |
| ECRAN_OP_2 | 0.64 | 0.42 |
| ECRAN_OP_3 | 0.64 | 0.42 |
| ECRAN_OP_4 | 0.64 | 0.42 |
| ECRAN_OP_5 | 0.64 | 0.42 |
| VERRE_VISEUR_D | 0.2422 | 0.162 |
| AFF_OP_HAUT_1 | 0.098 | 0.043 |
| AFF_OP_HAUT_2 | 0.098 | 0.043 |
| AFF_OP_HAUT_3 | 0.098 | 0.043 |
| AFF_OP_HAUT_4 | 0.098 | 0.043 |
| AFF_OP_HAUT_5 | 0.098 | 0.043 |
| AFF_OP_CHRONO_1 | 0.118 | 0.0329 |
| AFF_OP_CHRONO_2 | 0.118 | 0.0329 |
| AFF_OP_CHRONO_3 | 0.118 | 0.0329 |
| AFF_OP_CHRONO_4 | 0.118 | 0.0329 |
| AFF_OP_CHRONO_5 | 0.118 | 0.0329 |
| AFF_OP_RADIO_1 | 0.091 | 0.068 |
| AFF_OP_RADIO_2 | 0.091 | 0.068 |
| AFF_OP_RADIO_3 | 0.091 | 0.068 |
| AFF_OP_RADIO_4 | 0.091 | 0.068 |
| AFF_OP_RADIO_5 | 0.091 | 0.068 |
| AFF_OP_INTER_1 | 0.0728 | 0.068 |
| AFF_OP_INTER_2 | 0.0728 | 0.068 |
| AFF_OP_INTER_3 | 0.0728 | 0.068 |
| AFF_OP_INTER_4 | 0.0728 | 0.068 |
| AFF_OP_INTER_5 | 0.0728 | 0.068 |

## Arguments extérieurs

| Arg | Rôle | Pièces |
|---|---|---|
| 0 | train | CONTREFICHE_BAS_AV, JAMBE_AV, CONTREFICHE_HAUT_AV, TRAPPE_AV_G, TIGE_VERIN_AV_G, VERIN_AV_G, TRAPPE_AV_D, TIGE_VERIN_AV_D, VERIN_AV_D, BIELLE_TRAPPE_AV, TRAPPE_JAMBE_AV |
| 1 | amortisseurs | COMPAS_HAUT_AV, COMPAS_BAS_AV, TIGE_AV |
| 2 | orientation roue | DIRECTION_AV |
| 3 | train | CONTREFICHE_BAS_D, JAMBE_PRINC_D, CONTREFICHE_HAUT_D, TRAPPE_PRINC_D, TIGE_VERIN_PRINC_D, VERIN_PRINC_D, TRAPPE_JAMBE_D, TIGE_VERIN_JAMBE_D, VERIN_JAMBE_D |
| 4 | amortisseurs | COMPAS_HAUT_D, COMPAS_BAS_D, TIGE_PRINC_D |
| 5 | train | CONTREFICHE_BAS_G, JAMBE_PRINC_G, CONTREFICHE_HAUT_G, TRAPPE_PRINC_G, TIGE_VERIN_PRINC_G, VERIN_PRINC_G, TRAPPE_JAMBE_G, TIGE_VERIN_JAMBE_G, VERIN_JAMBE_G |
| 6 | amortisseurs | COMPAS_HAUT_G, COMPAS_BAS_G, TIGE_PRINC_G |
| 9 | volets | VOLET_D1, VOLET_D2 |
| 10 | volets | VOLET_G1, VOLET_G2 |
| 11 | ailerons | AILERON_D |
| 12 | ailerons | AILERON_G |
| 13 | becs | BEC_D1, BEC_D2, BEC_D3, BEC_D4 |
| 14 | becs | BEC_G1, BEC_G2, BEC_G3, BEC_G4 |
| 15 | profondeur | PROFONDEUR_D |
| 16 | profondeur | PROFONDEUR_G |
| 17 | direction | GOUVERNE_DIRECTION |
| 38 | porte | ESCALIER_BAS, MAIN_COURANTE_AR, POTEAU_RAMPE_AR, MAIN_COURANTE_AV, POTEAU_RAMPE_AV, PORTE_PRINCIPALE |
| 101 | roues | ROUE_AV_D, ROUE_AV_G |
| 102 | roues | ROUE_PRINC_D_EXT, ROUE_PRINC_D_INT |
| 103 | roues | ROUE_PRINC_G_EXT, ROUE_PRINC_G_INT |
| 120 | spoilers | SPOILER_D1, SPOILER_D2, SPOILER_D3, SPOILER_D4, SPOILER_D5, SPOILER_D6 |
| 123 | spoilers | SPOILER_G1, SPOILER_G2, SPOILER_G3, SPOILER_G4, SPOILER_G5, SPOILER_G6 |
| 190 | feu rouge gauche | FEU_NAV_G |
| 191 | feu vert droit | FEU_NAV_D |
| 192 | feux blancs arrière | FEU_NAV_AR_G, FEU_NAV_AR_D, FEU_NAV_QUEUE |
| 193 | anticollision | FEU_ANTICOLLISION_HAUT, FEU_ANTICOLLISION_BAS, FEU_ANTICOLLISION_RADAR |
| 200 | bandes de formation | BANDE_FORM_FUS_G, BANDE_FORM_DERIVE_G, BANDE_FORM_WINGLET_G, BANDE_FORM_QUILLE_G, BANDE_FORM_FUS_D, BANDE_FORM_DERIVE_D, BANDE_FORM_WINGLET_D, BANDE_FORM_QUILLE_D |
| 204 | feux à éclats | FEU_ECLAT_G, FEU_ECLAT_D |
| 208 | phares atterrissage gauches | PHARE_ATT_G1, PHARE_ATT_G2, PHARE_ATT_G3 |
| 209 | phares de roulage | PHARE_ROULAGE_G, PHARE_ROULAGE_D |
| 1700 | soufflantes | SOUFFLANTE_G |
| 1701 | soufflantes | SOUFFLANTE_D |
| 1702 | boule azimut | EO_AZIMUT |
| 1703 | boule site | EO_BOULE |
| 1704 | portes interieures | PORTE_POSTE |
| 1705 | portes interieures | PORTE_ARRIERE |
| 1708 | phares atterrissage droits | PHARE_ATT_D1, PHARE_ATT_D2, PHARE_ATT_D3 |
| 1709 | phares du train avant | PHARE_TRAIN_D, PHARE_TRAIN_G |
| 1710 | éclairage cabine | LUMIERE_REPOS_D, LUMIERE_REPOS_G, LUMIERE_MISSION_D, LUMIERE_MISSION_G |
| 1711 | lampes des consoles | CB_LAMPE_1, CB_LAMPE_2, CB_LAMPE_3, CB_LAMPE_4, CB_LAMPE_5 |
| 1712 | projecteurs d'aile | FEU_AILE_G, FEU_AILE_D |
| 1713 | projecteurs de dérive | FEU_DERIVE_G, FEU_DERIVE_D |

## Lampes

Lumières posées dans Blender. Arguments au-dessus de 3000 : modèle du poste ; les autres : modèle extérieur.

| Arg | Lampe | Feu | Candelas | Angle | Portée (m) | Rythme |
|---|---|---|---|---|---|---|
| 190 | LUM_NAV_G | NAV | 2.2 | tous côtés | 9 | fixe |
| 191 | LUM_NAV_D | NAV | 2.2 | tous côtés | 9 | fixe |
| 192 | LUM_NAV_AR_G | NAV | 0.8 | tous côtés | 6 | fixe |
| 192 | LUM_NAV_AR_D | NAV | 0.8 | tous côtés | 6 | fixe |
| 192 | LUM_NAV_QUEUE | NAV | 1.6 | tous côtés | 8 | fixe |
| 193 | LUM_BALISE_HAUT | BALISE | 26 | tous côtés | 20 | PULSE |
| 193 | LUM_BALISE_BAS | BALISE | 26 | tous côtés | 20 | PULSE |
| 204 | LUM_ECLAT_G | ECLATS | 25 | tous côtés | 22 | DOUBLE |
| 204 | LUM_ECLAT_D | ECLATS | 25 | tous côtés | 22 | DOUBLE |
| 208 | LUM_ATT_G | ATTERRISSAGE | 2600 | 26 | 130 | fixe |
| 209 | LUM_ROULAGE_G | ROULAGE | 300 | 62 | 60 | fixe |
| 209 | LUM_ROULAGE_D | ROULAGE | 300 | 62 | 60 | fixe |
| 1708 | LUM_ATT_D | ATTERRISSAGE | 2600 | 26 | 130 | fixe |
| 1709 | LUM_TRAIN_D | TRAIN | 650 | 38 | 90 | fixe |
| 1709 | LUM_TRAIN_G | TRAIN | 650 | 38 | 90 | fixe |
| 1710 | LUM_ENTREE | CABINE | 1.6 | tous côtés | 3 | fixe |
| 1710 | LUM_REPOS_1 | CABINE | 1.5 | tous côtés | 3 | fixe |
| 1710 | LUM_REPOS_2 | CABINE | 1.5 | tous côtés | 3 | fixe |
| 1710 | LUM_MISSION_1 | CABINE | 1.5 | tous côtés | 3 | fixe |
| 1710 | LUM_MISSION_2 | CABINE | 1.5 | tous côtés | 3 | fixe |
| 1710 | LUM_MISSION_3 | CABINE | 1.5 | tous côtés | 3 | fixe |
| 1710 | LUM_ARRIERE_1 | CABINE | 1.5 | tous côtés | 3 | fixe |
| 1710 | LUM_ARRIERE_2 | CABINE | 1.5 | tous côtés | 3 | fixe |
| 1712 | LUM_AILE_G | AILE | 70 | 50 | 18 | fixe |
| 1712 | LUM_AILE_D | AILE | 70 | 50 | 18 | fixe |
| 1713 | LUM_DERIVE_G | DERIVE | 9 | 95 | 7 | fixe |
| 1713 | LUM_DERIVE_D | DERIVE | 9 | 95 | 7 | fixe |
| 3020 | LUM_SOL_G | SOL_G | 0.3 | tous côtés | 1.3 | fixe |
| 3030 | LUM_SOL_D | SOL_D | 0.3 | tous côtés | 1.3 | fixe |
| 3468 | LUM_DOME | DOME | 1.5 | tous côtés | 3.2 | fixe |
| 3718 | LUM_LISEUSE_G | LISEUSE_G | 1.1 | 70 | 2.4 | fixe |
| 3719 | LUM_LISEUSE_D | LISEUSE_D | 1.1 | 70 | 2.4 | fixe |
| 3720 | LUM_BANDEAU_C | BANDEAU | 0.1 | 140 | 1.3 | fixe |
| 3720 | LUM_BANDEAU_G | BANDEAU | 0.1 | 140 | 1.3 | fixe |
| 3720 | LUM_BANDEAU_D | BANDEAU | 0.1 | 140 | 1.3 | fixe |
| 7113 | LUM_CONSOLE_1 | CONSOLES | 0.55 | 95 | 1.6 | fixe |
| 7213 | LUM_CONSOLE_2 | CONSOLES | 0.55 | 95 | 1.6 | fixe |
| 7313 | LUM_CONSOLE_3 | CONSOLES | 0.55 | 95 | 1.6 | fixe |
| 7413 | LUM_CONSOLE_4 | CONSOLES | 0.55 | 95 | 1.6 | fixe |
| 7513 | LUM_CONSOLE_5 | CONSOLES | 0.55 | 95 | 1.6 | fixe |
