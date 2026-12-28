-- Fichier généré par outils/generer_cockpit.mjs : ne pas modifier à la main.
COMMANDES = {}
COMMANDES[device_commands["SECOURS_BARO"]] = {nom = "SECOURS_BARO", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SECOURS_CAGE"]] = {nom = "SECOURS_CAGE", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["BRT_PLUS"]] = {nom = "BRT_PLUS", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["BRT_MOINS"]] = {nom = "BRT_MOINS", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SECOURS_REGLAGE"]] = {nom = "SECOURS_REGLAGE", systeme = "NAVIGATION", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["SECOURS_REGLAGE_APPUI"]] = {nom = "SECOURS_REGLAGE_APPUI", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUTOBRAKE"]] = {nom = "AUTOBRAKE", systeme = "TRAIN", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["ALARME_TRAIN_MUTE"]] = {nom = "ALARME_TRAIN_MUTE", systeme = "TRAIN", typ = "BOUTON", defaut = 0, lampe = true, zone = "PLANCHE_D", sombre = true, voy = true}
COMMANDES[device_commands["TRAIN_SECOURS"]] = {nom = "TRAIN_SECOURS", systeme = "TRAIN", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLANCHE_D", sombre = true}
COMMANDES[device_commands["LAT_G_1"]] = {nom = "LAT_G_1", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["LAT_G_2"]] = {nom = "LAT_G_2", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["LAT_G_3"]] = {nom = "LAT_G_3", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["LAT_G_4"]] = {nom = "LAT_G_4", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["LAT_G_ECLAIRAGE_PLANCHE"]] = {nom = "LAT_G_ECLAIRAGE_PLANCHE", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["LAT_G_ECLAIRAGE_ECRANS"]] = {nom = "LAT_G_ECLAIRAGE_ECRANS", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["LAT_G_ECLAIRAGE_SOL"]] = {nom = "LAT_G_ECLAIRAGE_SOL", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["LAT_G_MICRO_MASQUE"]] = {nom = "LAT_G_MICRO_MASQUE", systeme = "RADIO", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["LAT_G_HAUT_PARLEUR"]] = {nom = "LAT_G_HAUT_PARLEUR", systeme = "RADIO", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["LAT_D_1"]] = {nom = "LAT_D_1", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["LAT_D_2"]] = {nom = "LAT_D_2", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["LAT_D_3"]] = {nom = "LAT_D_3", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["LAT_D_4"]] = {nom = "LAT_D_4", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["LAT_D_ECLAIRAGE_PLANCHE"]] = {nom = "LAT_D_ECLAIRAGE_PLANCHE", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["LAT_D_ECLAIRAGE_ECRANS"]] = {nom = "LAT_D_ECLAIRAGE_ECRANS", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["LAT_D_ECLAIRAGE_SOL"]] = {nom = "LAT_D_ECLAIRAGE_SOL", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["LAT_D_MICRO_MASQUE"]] = {nom = "LAT_D_MICRO_MASQUE", systeme = "RADIO", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["LAT_D_HAUT_PARLEUR"]] = {nom = "LAT_D_HAUT_PARLEUR", systeme = "RADIO", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["PA_CRS1"]] = {nom = "PA_CRS1", systeme = "PILOTE_AUTO", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["PA_CRS1_APPUI"]] = {nom = "PA_CRS1_APPUI", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["PA_SPD"]] = {nom = "PA_SPD", systeme = "PILOTE_AUTO", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["PA_SPD_APPUI"]] = {nom = "PA_SPD_APPUI", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["PA_HDG"]] = {nom = "PA_HDG", systeme = "PILOTE_AUTO", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["PA_HDG_APPUI"]] = {nom = "PA_HDG_APPUI", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["PA_CRS2"]] = {nom = "PA_CRS2", systeme = "PILOTE_AUTO", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["PA_CRS2_APPUI"]] = {nom = "PA_CRS2_APPUI", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["PA_ALT"]] = {nom = "PA_ALT", systeme = "PILOTE_AUTO", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["PA_ALT_APPUI"]] = {nom = "PA_ALT_APPUI", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["PA_FLC"]] = {nom = "PA_FLC", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_VNAV"]] = {nom = "PA_VNAV", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_FD1"]] = {nom = "PA_FD1", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_AP"]] = {nom = "PA_AP", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_YD"]] = {nom = "PA_YD", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_HDG_SEL"]] = {nom = "PA_HDG_SEL", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_NAV"]] = {nom = "PA_NAV", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_APPR"]] = {nom = "PA_APPR", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_VS"]] = {nom = "PA_VS", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_ALT_HOLD"]] = {nom = "PA_ALT_HOLD", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_SPD_MAN"]] = {nom = "PA_SPD_MAN", systeme = "PILOTE_AUTO", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["PA_BANK"]] = {nom = "PA_BANK", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["PA_FD2"]] = {nom = "PA_FD2", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["RADIO_G_COM"]] = {nom = "RADIO_G_COM", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_G_COM2"]] = {nom = "RADIO_G_COM2", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_G_NAV"]] = {nom = "RADIO_G_NAV", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_G_NAV2"]] = {nom = "RADIO_G_NAV2", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_G_ATC"]] = {nom = "RADIO_G_ATC", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_G_ATC2"]] = {nom = "RADIO_G_ATC2", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_G_VOL"]] = {nom = "RADIO_G_VOL", systeme = "RADIO", typ = "AXE", defaut = 0}
COMMANDES[device_commands["RADIO_G_FREQ"]] = {nom = "RADIO_G_FREQ", systeme = "RADIO", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["RADIO_G_FREQ_APPUI"]] = {nom = "RADIO_G_FREQ_APPUI", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["ALARME_ROUGE_G"]] = {nom = "ALARME_ROUGE_G", systeme = "ALARMES", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["ALARME_AMBRE_G"]] = {nom = "ALARME_AMBRE_G", systeme = "ALARMES", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["BARO_G"]] = {nom = "BARO_G", systeme = "NAVIGATION", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["BARO_G_APPUI"]] = {nom = "BARO_G_APPUI", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["MINIMA_G"]] = {nom = "MINIMA_G", systeme = "NAVIGATION", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["MINIMA_G_APPUI"]] = {nom = "MINIMA_G_APPUI", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["FD_REVERSION_G"]] = {nom = "FD_REVERSION_G", systeme = "PILOTE_AUTO", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true}
COMMANDES[device_commands["RADIO_D_COM"]] = {nom = "RADIO_D_COM", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_D_COM2"]] = {nom = "RADIO_D_COM2", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_D_NAV"]] = {nom = "RADIO_D_NAV", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_D_NAV2"]] = {nom = "RADIO_D_NAV2", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_D_ATC"]] = {nom = "RADIO_D_ATC", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_D_ATC2"]] = {nom = "RADIO_D_ATC2", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_D_VOL"]] = {nom = "RADIO_D_VOL", systeme = "RADIO", typ = "AXE", defaut = 0}
COMMANDES[device_commands["RADIO_D_FREQ"]] = {nom = "RADIO_D_FREQ", systeme = "RADIO", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["RADIO_D_FREQ_APPUI"]] = {nom = "RADIO_D_FREQ_APPUI", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["ALARME_ROUGE_D"]] = {nom = "ALARME_ROUGE_D", systeme = "ALARMES", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["ALARME_AMBRE_D"]] = {nom = "ALARME_AMBRE_D", systeme = "ALARMES", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true, voy = true}
COMMANDES[device_commands["BARO_D"]] = {nom = "BARO_D", systeme = "NAVIGATION", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["BARO_D_APPUI"]] = {nom = "BARO_D_APPUI", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["MINIMA_D"]] = {nom = "MINIMA_D", systeme = "NAVIGATION", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["MINIMA_D_APPUI"]] = {nom = "MINIMA_D_APPUI", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["FD_REVERSION_D"]] = {nom = "FD_REVERSION_D", systeme = "PILOTE_AUTO", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true}
COMMANDES[device_commands["LEVIER_TRAIN"]] = {nom = "LEVIER_TRAIN", systeme = "TRAIN", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_01"]] = {nom = "CLAVIER_G_01", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_02"]] = {nom = "CLAVIER_G_02", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_03"]] = {nom = "CLAVIER_G_03", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_04"]] = {nom = "CLAVIER_G_04", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_05"]] = {nom = "CLAVIER_G_05", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_06"]] = {nom = "CLAVIER_G_06", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_07"]] = {nom = "CLAVIER_G_07", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_08"]] = {nom = "CLAVIER_G_08", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_09"]] = {nom = "CLAVIER_G_09", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_10"]] = {nom = "CLAVIER_G_10", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_11"]] = {nom = "CLAVIER_G_11", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_12"]] = {nom = "CLAVIER_G_12", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_13"]] = {nom = "CLAVIER_G_13", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_14"]] = {nom = "CLAVIER_G_14", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_15"]] = {nom = "CLAVIER_G_15", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_16"]] = {nom = "CLAVIER_G_16", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_17"]] = {nom = "CLAVIER_G_17", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_18"]] = {nom = "CLAVIER_G_18", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_19"]] = {nom = "CLAVIER_G_19", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_20"]] = {nom = "CLAVIER_G_20", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_21"]] = {nom = "CLAVIER_G_21", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_22"]] = {nom = "CLAVIER_G_22", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_23"]] = {nom = "CLAVIER_G_23", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_24"]] = {nom = "CLAVIER_G_24", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_25"]] = {nom = "CLAVIER_G_25", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_26"]] = {nom = "CLAVIER_G_26", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_27"]] = {nom = "CLAVIER_G_27", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_28"]] = {nom = "CLAVIER_G_28", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_29"]] = {nom = "CLAVIER_G_29", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_30"]] = {nom = "CLAVIER_G_30", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_31"]] = {nom = "CLAVIER_G_31", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_32"]] = {nom = "CLAVIER_G_32", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_33"]] = {nom = "CLAVIER_G_33", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_34"]] = {nom = "CLAVIER_G_34", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_35"]] = {nom = "CLAVIER_G_35", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_36"]] = {nom = "CLAVIER_G_36", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_37"]] = {nom = "CLAVIER_G_37", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_38"]] = {nom = "CLAVIER_G_38", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_39"]] = {nom = "CLAVIER_G_39", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_40"]] = {nom = "CLAVIER_G_40", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_41"]] = {nom = "CLAVIER_G_41", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_42"]] = {nom = "CLAVIER_G_42", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_43"]] = {nom = "CLAVIER_G_43", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_44"]] = {nom = "CLAVIER_G_44", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_45"]] = {nom = "CLAVIER_G_45", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_46"]] = {nom = "CLAVIER_G_46", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_47"]] = {nom = "CLAVIER_G_47", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_48"]] = {nom = "CLAVIER_G_48", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_49"]] = {nom = "CLAVIER_G_49", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_50"]] = {nom = "CLAVIER_G_50", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CURSEUR_G_MENU"]] = {nom = "CURSEUR_G_MENU", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CURSEUR_G_ECRAN"]] = {nom = "CURSEUR_G_ECRAN", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CURSEUR_G_RETOUR"]] = {nom = "CURSEUR_G_RETOUR", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CURSEUR_G_VALIDE"]] = {nom = "CURSEUR_G_VALIDE", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_01"]] = {nom = "AUDIO_G_01", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_02"]] = {nom = "AUDIO_G_02", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_03"]] = {nom = "AUDIO_G_03", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_04"]] = {nom = "AUDIO_G_04", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_05"]] = {nom = "AUDIO_G_05", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_06"]] = {nom = "AUDIO_G_06", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_07"]] = {nom = "AUDIO_G_07", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_08"]] = {nom = "AUDIO_G_08", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_09"]] = {nom = "AUDIO_G_09", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_10"]] = {nom = "AUDIO_G_10", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_11"]] = {nom = "AUDIO_G_11", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_12"]] = {nom = "AUDIO_G_12", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_13"]] = {nom = "AUDIO_G_13", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_14"]] = {nom = "AUDIO_G_14", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_15"]] = {nom = "AUDIO_G_15", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_16"]] = {nom = "AUDIO_G_16", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_17"]] = {nom = "AUDIO_G_17", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_18"]] = {nom = "AUDIO_G_18", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_19"]] = {nom = "AUDIO_G_19", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_20"]] = {nom = "AUDIO_G_20", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["AUDIO_G_21"]] = {nom = "AUDIO_G_21", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_01"]] = {nom = "CLAVIER_D_01", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_02"]] = {nom = "CLAVIER_D_02", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_03"]] = {nom = "CLAVIER_D_03", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_04"]] = {nom = "CLAVIER_D_04", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_05"]] = {nom = "CLAVIER_D_05", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_06"]] = {nom = "CLAVIER_D_06", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_07"]] = {nom = "CLAVIER_D_07", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_08"]] = {nom = "CLAVIER_D_08", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_09"]] = {nom = "CLAVIER_D_09", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_10"]] = {nom = "CLAVIER_D_10", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_11"]] = {nom = "CLAVIER_D_11", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_12"]] = {nom = "CLAVIER_D_12", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_13"]] = {nom = "CLAVIER_D_13", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_14"]] = {nom = "CLAVIER_D_14", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_15"]] = {nom = "CLAVIER_D_15", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_16"]] = {nom = "CLAVIER_D_16", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_17"]] = {nom = "CLAVIER_D_17", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_18"]] = {nom = "CLAVIER_D_18", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_19"]] = {nom = "CLAVIER_D_19", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_20"]] = {nom = "CLAVIER_D_20", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_21"]] = {nom = "CLAVIER_D_21", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_22"]] = {nom = "CLAVIER_D_22", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_23"]] = {nom = "CLAVIER_D_23", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_24"]] = {nom = "CLAVIER_D_24", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_25"]] = {nom = "CLAVIER_D_25", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_26"]] = {nom = "CLAVIER_D_26", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_27"]] = {nom = "CLAVIER_D_27", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_28"]] = {nom = "CLAVIER_D_28", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_29"]] = {nom = "CLAVIER_D_29", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_30"]] = {nom = "CLAVIER_D_30", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_31"]] = {nom = "CLAVIER_D_31", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_32"]] = {nom = "CLAVIER_D_32", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_33"]] = {nom = "CLAVIER_D_33", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_34"]] = {nom = "CLAVIER_D_34", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_35"]] = {nom = "CLAVIER_D_35", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_36"]] = {nom = "CLAVIER_D_36", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_37"]] = {nom = "CLAVIER_D_37", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_38"]] = {nom = "CLAVIER_D_38", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_39"]] = {nom = "CLAVIER_D_39", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_40"]] = {nom = "CLAVIER_D_40", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_41"]] = {nom = "CLAVIER_D_41", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_42"]] = {nom = "CLAVIER_D_42", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_43"]] = {nom = "CLAVIER_D_43", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_44"]] = {nom = "CLAVIER_D_44", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_45"]] = {nom = "CLAVIER_D_45", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_46"]] = {nom = "CLAVIER_D_46", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_47"]] = {nom = "CLAVIER_D_47", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_48"]] = {nom = "CLAVIER_D_48", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_49"]] = {nom = "CLAVIER_D_49", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_50"]] = {nom = "CLAVIER_D_50", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CURSEUR_D_MENU"]] = {nom = "CURSEUR_D_MENU", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CURSEUR_D_ECRAN"]] = {nom = "CURSEUR_D_ECRAN", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CURSEUR_D_RETOUR"]] = {nom = "CURSEUR_D_RETOUR", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CURSEUR_D_VALIDE"]] = {nom = "CURSEUR_D_VALIDE", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CM_SEL_MODE"]] = {nom = "CM_SEL_MODE", systeme = "MISSION", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["CM_SEL_PROG"]] = {nom = "CM_SEL_PROG", systeme = "MISSION", typ = "SELECTEUR", defaut = 0.2}
COMMANDES[device_commands["CM_BROUILLAGE"]] = {nom = "CM_BROUILLAGE", systeme = "MISSION", typ = "BOUTON", defaut = 0, lampe = true, zone = "PYLONE", sombre = true, voy = true}
COMMANDES[device_commands["CM_TIR_PROG"]] = {nom = "CM_TIR_PROG", systeme = "MISSION", typ = "BOUTON", defaut = 0, lampe = true, zone = "PYLONE", sombre = true, voy = true}
COMMANDES[device_commands["CM_TIR_LEURRE"]] = {nom = "CM_TIR_LEURRE", systeme = "MISSION", typ = "BOUTON", defaut = 0, lampe = true, zone = "PYLONE", sombre = true, voy = true}
COMMANDES[device_commands["CM_TIR_PAILLETTE"]] = {nom = "CM_TIR_PAILLETTE", systeme = "MISSION", typ = "BOUTON", defaut = 0, lampe = true, zone = "PYLONE", sombre = true, voy = true}
COMMANDES[device_commands["REV_ECRAN_G"]] = {nom = "REV_ECRAN_G", systeme = "ECRANS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PYLONE", sombre = true}
COMMANDES[device_commands["REV_ECRAN_D"]] = {nom = "REV_ECRAN_D", systeme = "ECRANS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PYLONE", sombre = true}
COMMANDES[device_commands["REV_ADC"]] = {nom = "REV_ADC", systeme = "NAVIGATION", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PYLONE", sombre = true}
COMMANDES[device_commands["REV_IRS"]] = {nom = "REV_IRS", systeme = "NAVIGATION", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PYLONE", sombre = true}
COMMANDES[device_commands["REV_EICAS"]] = {nom = "REV_EICAS", systeme = "ECRANS", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["REV_MFD"]] = {nom = "REV_MFD", systeme = "ECRANS", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["MOTEUR_G_MARCHE"]] = {nom = "MOTEUR_G_MARCHE", systeme = "MOTEURS", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["MOTEUR_D_MARCHE"]] = {nom = "MOTEUR_D_MARCHE", systeme = "MOTEURS", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["TRIM_AILERON"]] = {nom = "TRIM_AILERON", systeme = "COMMANDES_VOL", typ = "BASCULE3R", defaut = 0}
COMMANDES[device_commands["TRIM_STAB"]] = {nom = "TRIM_STAB", systeme = "COMMANDES_VOL", typ = "BASCULE3R", defaut = 0}
COMMANDES[device_commands["TRIM_STAB_SECOURS"]] = {nom = "TRIM_STAB_SECOURS", systeme = "COMMANDES_VOL", typ = "BASCULE3R", defaut = 0}
COMMANDES[device_commands["TRIM_DIRECTION"]] = {nom = "TRIM_DIRECTION", systeme = "COMMANDES_VOL", typ = "ROTATIF_R", defaut = 0}
COMMANDES[device_commands["RADAR_METEO_SITE"]] = {nom = "RADAR_METEO_SITE", systeme = "NAVIGATION", typ = "AXE_C", defaut = 0}
COMMANDES[device_commands["RADAR_METEO_GAIN"]] = {nom = "RADAR_METEO_GAIN", systeme = "NAVIGATION", typ = "AXE", defaut = 0}
COMMANDES[device_commands["RADAR_METEO_MODE"]] = {nom = "RADAR_METEO_MODE", systeme = "NAVIGATION", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["TCAS"]] = {nom = "TCAS", systeme = "RADIO", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["ECLAIRAGE_PYLONE"]] = {nom = "ECLAIRAGE_PYLONE", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["ECLAIRAGE_DOME"]] = {nom = "ECLAIRAGE_DOME", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["CHAUFFAGE_POSTE"]] = {nom = "CHAUFFAGE_POSTE", systeme = "AIR", typ = "AXE", defaut = 0}
COMMANDES[device_commands["SYSTEME_01"]] = {nom = "SYSTEME_01", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_02"]] = {nom = "SYSTEME_02", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_03"]] = {nom = "SYSTEME_03", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_04"]] = {nom = "SYSTEME_04", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_05"]] = {nom = "SYSTEME_05", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_06"]] = {nom = "SYSTEME_06", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_07"]] = {nom = "SYSTEME_07", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_08"]] = {nom = "SYSTEME_08", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_09"]] = {nom = "SYSTEME_09", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_10"]] = {nom = "SYSTEME_10", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_11"]] = {nom = "SYSTEME_11", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_12"]] = {nom = "SYSTEME_12", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_13"]] = {nom = "SYSTEME_13", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_14"]] = {nom = "SYSTEME_14", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_15"]] = {nom = "SYSTEME_15", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_16"]] = {nom = "SYSTEME_16", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_17"]] = {nom = "SYSTEME_17", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_18"]] = {nom = "SYSTEME_18", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_19"]] = {nom = "SYSTEME_19", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_20"]] = {nom = "SYSTEME_20", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_21"]] = {nom = "SYSTEME_21", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_22"]] = {nom = "SYSTEME_22", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_23"]] = {nom = "SYSTEME_23", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_24"]] = {nom = "SYSTEME_24", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_25"]] = {nom = "SYSTEME_25", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_26"]] = {nom = "SYSTEME_26", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_27"]] = {nom = "SYSTEME_27", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_28"]] = {nom = "SYSTEME_28", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_29"]] = {nom = "SYSTEME_29", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_30"]] = {nom = "SYSTEME_30", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_31"]] = {nom = "SYSTEME_31", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SYSTEME_32"]] = {nom = "SYSTEME_32", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CHAUFFAGE_SIEGES"]] = {nom = "CHAUFFAGE_SIEGES", systeme = "AIR", typ = "AXE", defaut = 0}
COMMANDES[device_commands["SATCOM_VOL"]] = {nom = "SATCOM_VOL", systeme = "RADIO", typ = "AXE", defaut = 0}
COMMANDES[device_commands["CABINE_VOL"]] = {nom = "CABINE_VOL", systeme = "RADIO", typ = "AXE", defaut = 0}
COMMANDES[device_commands["APPEL_CABINE"]] = {nom = "APPEL_CABINE", systeme = "RADIO", typ = "BOUTON", defaut = 0, lampe = true, zone = "PYLONE", sombre = true}
COMMANDES[device_commands["APPEL_MISSION"]] = {nom = "APPEL_MISSION", systeme = "RADIO", typ = "BOUTON", defaut = 0, lampe = true, zone = "PYLONE", sombre = true}
COMMANDES[device_commands["ENREGISTREUR"]] = {nom = "ENREGISTREUR", systeme = "CABINE", typ = "BOUTON", defaut = 0, lampe = true, zone = "PYLONE", sombre = true, voy = true}
COMMANDES[device_commands["STAB_CANAL"]] = {nom = "STAB_CANAL", systeme = "COMMANDES_VOL", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["NOSE_STEER"]] = {nom = "NOSE_STEER", systeme = "TRAIN", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["STAB_COUPURE_G"]] = {nom = "STAB_COUPURE_G", systeme = "COMMANDES_VOL", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["STAB_COUPURE_D"]] = {nom = "STAB_COUPURE_D", systeme = "COMMANDES_VOL", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["RAT"]] = {nom = "RAT", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PYLONE", sombre = true}
COMMANDES[device_commands["GENERATEUR_SECOURS"]] = {nom = "GENERATEUR_SECOURS", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PYLONE", sombre = true}
COMMANDES[device_commands["HYDRAULIQUE_SECOURS"]] = {nom = "HYDRAULIQUE_SECOURS", systeme = "HYDRAULIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PYLONE", sombre = true}
COMMANDES[device_commands["ACARS"]] = {nom = "ACARS", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["IMPRIMANTE"]] = {nom = "IMPRIMANTE", systeme = "CABINE", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["LIAISON_DONNEES"]] = {nom = "LIAISON_DONNEES", systeme = "MISSION", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["MANETTE_GAZ_G"]] = {nom = "MANETTE_GAZ_G", systeme = "MOTEURS", typ = "LEVIER_AXE", defaut = 0}
COMMANDES[device_commands["INVERSEUR_G"]] = {nom = "INVERSEUR_G", systeme = "MOTEURS", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["MANETTE_GAZ_D"]] = {nom = "MANETTE_GAZ_D", systeme = "MOTEURS", typ = "LEVIER_AXE", defaut = 0}
COMMANDES[device_commands["INVERSEUR_D"]] = {nom = "INVERSEUR_D", systeme = "MOTEURS", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["LEVIER_SPOILERS"]] = {nom = "LEVIER_SPOILERS", systeme = "COMMANDES_VOL", typ = "LEVIER_AXE", defaut = 0}
COMMANDES[device_commands["LEVIER_VOLETS"]] = {nom = "LEVIER_VOLETS", systeme = "COMMANDES_VOL", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["FREIN_PARC"]] = {nom = "FREIN_PARC", systeme = "TRAIN", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["VOLANT_G_PA_COUPURE"]] = {nom = "VOLANT_G_PA_COUPURE", systeme = "COMMANDES_VOL", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["VOLANT_G_TRIM"]] = {nom = "VOLANT_G_TRIM", systeme = "COMMANDES_VOL", typ = "BASCULE3R", defaut = 0}
COMMANDES[device_commands["VOLANT_G_ALTERNAT"]] = {nom = "VOLANT_G_ALTERNAT", systeme = "COMMANDES_VOL", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["VOLANT_G_SYNC"]] = {nom = "VOLANT_G_SYNC", systeme = "COMMANDES_VOL", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["VOLANT_D_PA_COUPURE"]] = {nom = "VOLANT_D_PA_COUPURE", systeme = "COMMANDES_VOL", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["VOLANT_D_TRIM"]] = {nom = "VOLANT_D_TRIM", systeme = "COMMANDES_VOL", typ = "BASCULE3R", defaut = 0}
COMMANDES[device_commands["VOLANT_D_ALTERNAT"]] = {nom = "VOLANT_D_ALTERNAT", systeme = "COMMANDES_VOL", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["VOLANT_D_SYNC"]] = {nom = "VOLANT_D_SYNC", systeme = "COMMANDES_VOL", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["FEU_NAV"]] = {nom = "FEU_NAV", systeme = "FEUX_EXT", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["FEU_BALISE"]] = {nom = "FEU_BALISE", systeme = "FEUX_EXT", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["FEU_ECLAT"]] = {nom = "FEU_ECLAT", systeme = "FEUX_EXT", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["FEU_AILE"]] = {nom = "FEU_AILE", systeme = "FEUX_EXT", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["DEGIVRAGE_CAPOT_G"]] = {nom = "DEGIVRAGE_CAPOT_G", systeme = "DEGIVRAGE", typ = "POUSSOIR", defaut = 0}
COMMANDES[device_commands["DEGIVRAGE_CAPOT_D"]] = {nom = "DEGIVRAGE_CAPOT_D", systeme = "DEGIVRAGE", typ = "POUSSOIR", defaut = 0}
COMMANDES[device_commands["DEGIVRAGE_PB_G"]] = {nom = "DEGIVRAGE_PB_G", systeme = "DEGIVRAGE", typ = "POUSSOIR", defaut = 0}
COMMANDES[device_commands["DEGIVRAGE_PB_D"]] = {nom = "DEGIVRAGE_PB_D", systeme = "DEGIVRAGE", typ = "POUSSOIR", defaut = 0}
COMMANDES[device_commands["DEGIVRAGE_SOURCE"]] = {nom = "DEGIVRAGE_SOURCE", systeme = "DEGIVRAGE", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["DEGIVRAGE_MODE"]] = {nom = "DEGIVRAGE_MODE", systeme = "DEGIVRAGE", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["ECLAIRAGE_PLAFOND"]] = {nom = "ECLAIRAGE_PLAFOND", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["ECLAIRAGE_LISEUSE_G"]] = {nom = "ECLAIRAGE_LISEUSE_G", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["ECLAIRAGE_LISEUSE_D"]] = {nom = "ECLAIRAGE_LISEUSE_D", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["PHARE_G"]] = {nom = "PHARE_G", systeme = "FEUX_EXT", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["PHARE_NEZ"]] = {nom = "PHARE_NEZ", systeme = "FEUX_EXT", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["PHARE_D"]] = {nom = "PHARE_D", systeme = "FEUX_EXT", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["AIR_MOTEUR_G"]] = {nom = "AIR_MOTEUR_G", systeme = "AIR", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["AIR_APU"]] = {nom = "AIR_APU", systeme = "AIR", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["AIR_MOTEUR_D"]] = {nom = "AIR_MOTEUR_D", systeme = "AIR", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["CONDITIONNEMENT_G"]] = {nom = "CONDITIONNEMENT_G", systeme = "AIR", typ = "SELECTEUR", defaut = 0.1, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["INTERCOMMUNICATION"]] = {nom = "INTERCOMMUNICATION", systeme = "AIR", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["CONDITIONNEMENT_D"]] = {nom = "CONDITIONNEMENT_D", systeme = "AIR", typ = "SELECTEUR", defaut = 0.1, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["ALLUMAGE"]] = {nom = "ALLUMAGE", systeme = "MOTEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["EXTINCTEUR_MOTEUR_G"]] = {nom = "EXTINCTEUR_MOTEUR_G", systeme = "FEU", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["EXTINCTEUR_MOTEUR_D"]] = {nom = "EXTINCTEUR_MOTEUR_D", systeme = "FEU", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["EXTINCTEUR_APU"]] = {nom = "EXTINCTEUR_APU", systeme = "FEU", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["HYD_COUPURE"]] = {nom = "HYD_COUPURE", systeme = "HYDRAULIQUE", typ = "BASCULE2", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["PHARE_ROULAGE"]] = {nom = "PHARE_ROULAGE", systeme = "FEUX_EXT", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["FEU_DERIVE"]] = {nom = "FEU_DERIVE", systeme = "FEUX_EXT", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["GPWS_TERRAIN"]] = {nom = "GPWS_TERRAIN", systeme = "NAVIGATION", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["GPWS_VOLETS"]] = {nom = "GPWS_VOLETS", systeme = "NAVIGATION", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["GPWS_PENTE"]] = {nom = "GPWS_PENTE", systeme = "NAVIGATION", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["ELT"]] = {nom = "ELT", systeme = "CABINE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["POMPE_CARB_G"]] = {nom = "POMPE_CARB_G", systeme = "CARBURANT", typ = "SELECTEUR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["TRANSFERT_CARB"]] = {nom = "TRANSFERT_CARB", systeme = "CARBURANT", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["POMPE_CARB_D"]] = {nom = "POMPE_CARB_D", systeme = "CARBURANT", typ = "SELECTEUR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["POMPE_HYD_1B"]] = {nom = "POMPE_HYD_1B", systeme = "HYDRAULIQUE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["POMPE_HYD_2B"]] = {nom = "POMPE_HYD_2B", systeme = "HYDRAULIQUE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["POMPE_HYD_3A"]] = {nom = "POMPE_HYD_3A", systeme = "HYDRAULIQUE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["POMPE_HYD_3B"]] = {nom = "POMPE_HYD_3B", systeme = "HYDRAULIQUE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["APU_MARCHE"]] = {nom = "APU_MARCHE", systeme = "MOTEURS", typ = "SELECTEUR_R", defaut = -1}
COMMANDES[device_commands["PRESSURISATION_MODE"]] = {nom = "PRESSURISATION_MODE", systeme = "AIR", typ = "SELECTEUR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["RADAR_MISSION"]] = {nom = "RADAR_MISSION", systeme = "MISSION", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["OPTRONIQUE_MISSION"]] = {nom = "OPTRONIQUE_MISSION", systeme = "MISSION", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["LIAISON_16"]] = {nom = "LIAISON_16", systeme = "MISSION", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["AUTOPROTECTION"]] = {nom = "AUTOPROTECTION", systeme = "MISSION", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["SERVITUDE_MISSION"]] = {nom = "SERVITUDE_MISSION", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["REFROIDISSEMENT_MISSION"]] = {nom = "REFROIDISSEMENT_MISSION", systeme = "AIR", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["MASQUES_LARGAGE"]] = {nom = "MASQUES_LARGAGE", systeme = "AIR", typ = "BASCULE2", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["SIGNE_CEINTURE"]] = {nom = "SIGNE_CEINTURE", systeme = "ECLAIRAGE", typ = "BASCULE3", defaut = -1}
COMMANDES[device_commands["SIGNE_FUMEE"]] = {nom = "SIGNE_FUMEE", systeme = "ECLAIRAGE", typ = "BASCULE3", defaut = -1}
COMMANDES[device_commands["ISSUES_SECOURS"]] = {nom = "ISSUES_SECOURS", systeme = "ECLAIRAGE", typ = "BASCULE3", defaut = -1}
COMMANDES[device_commands["SERVITUDE_EXT_AC"]] = {nom = "SERVITUDE_EXT_AC", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["SERVITUDE_EXT_DC"]] = {nom = "SERVITUDE_EXT_DC", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["BUS_SECOURS"]] = {nom = "BUS_SECOURS", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["GENERATEUR_1"]] = {nom = "GENERATEUR_1", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["GENERATEUR_2"]] = {nom = "GENERATEUR_2", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["GENERATEUR_3"]] = {nom = "GENERATEUR_3", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["GENERATEUR_4"]] = {nom = "GENERATEUR_4", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["GENERATEUR_APU"]] = {nom = "GENERATEUR_APU", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["DELESTAGE"]] = {nom = "DELESTAGE", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["TEMP_POSTE"]] = {nom = "TEMP_POSTE", systeme = "AIR", typ = "AXE", defaut = 0}
COMMANDES[device_commands["TEMP_MISSION"]] = {nom = "TEMP_MISSION", systeme = "AIR", typ = "AXE", defaut = 0}
COMMANDES[device_commands["TEMP_ARRIERE"]] = {nom = "TEMP_ARRIERE", systeme = "AIR", typ = "AXE", defaut = 0}
COMMANDES[device_commands["PRESSURISATION_SECOURS"]] = {nom = "PRESSURISATION_SECOURS", systeme = "AIR", typ = "BASCULE2", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["PRESSURISATION_MANUEL"]] = {nom = "PRESSURISATION_MANUEL", systeme = "AIR", typ = "BASCULE3R", defaut = 0}
COMMANDES[device_commands["VANNE_1"]] = {nom = "VANNE_1", systeme = "AIR", typ = "BASCULE2", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["VANNE_2"]] = {nom = "VANNE_2", systeme = "AIR", typ = "BASCULE2", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["PORTE_POSTE_VERROU"]] = {nom = "PORTE_POSTE_VERROU", systeme = "CABINE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["VISEUR_BRAS"]] = {nom = "VISEUR_BRAS", systeme = "ECRANS", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["PARE_SOLEIL_G"]] = {nom = "PARE_SOLEIL_G", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["PARE_SOLEIL_D"]] = {nom = "PARE_SOLEIL_D", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["HYD_COUPURE_CACHE"]] = {nom = "HYD_COUPURE_CACHE", systeme = "HYDRAULIQUE", typ = "CACHE", defaut = 0, ferme = "HYD_COUPURE"}
COMMANDES[device_commands["MASQUES_LARGAGE_CACHE"]] = {nom = "MASQUES_LARGAGE_CACHE", systeme = "AIR", typ = "CACHE", defaut = 0, ferme = "MASQUES_LARGAGE"}
COMMANDES[device_commands["STAB_COUPURE_G_CACHE"]] = {nom = "STAB_COUPURE_G_CACHE", systeme = "COMMANDES_VOL", typ = "CACHE", defaut = 0, ferme = "STAB_COUPURE_G"}
COMMANDES[device_commands["STAB_COUPURE_D_CACHE"]] = {nom = "STAB_COUPURE_D_CACHE", systeme = "COMMANDES_VOL", typ = "CACHE", defaut = 0, ferme = "STAB_COUPURE_D"}
COMMANDES[device_commands["TABLETTE_1"]] = {nom = "TABLETTE_1", systeme = "CABINE", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["TABLETTE_2"]] = {nom = "TABLETTE_2", systeme = "CABINE", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["TABLETTE_3"]] = {nom = "TABLETTE_3", systeme = "CABINE", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["TABLETTE_4"]] = {nom = "TABLETTE_4", systeme = "CABINE", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["TABLETTE_5"]] = {nom = "TABLETTE_5", systeme = "CABINE", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["FAUTEUIL_1"]] = {nom = "FAUTEUIL_1", systeme = "CABINE", typ = "LEVIER_AXE", defaut = 0}
COMMANDES[device_commands["FAUTEUIL_2"]] = {nom = "FAUTEUIL_2", systeme = "CABINE", typ = "LEVIER_AXE", defaut = 0}
COMMANDES[device_commands["FAUTEUIL_3"]] = {nom = "FAUTEUIL_3", systeme = "CABINE", typ = "LEVIER_AXE", defaut = 0}
COMMANDES[device_commands["FAUTEUIL_4"]] = {nom = "FAUTEUIL_4", systeme = "CABINE", typ = "LEVIER_AXE", defaut = 0}
COMMANDES[device_commands["FAUTEUIL_5"]] = {nom = "FAUTEUIL_5", systeme = "CABINE", typ = "LEVIER_AXE", defaut = 0}
COMMANDES[device_commands["OP1_RAD_VOL"]] = {nom = "OP1_RAD_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP1_RAD_SQL"]] = {nom = "OP1_RAD_SQL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.4}
COMMANDES[device_commands["OP1_RAD_CANAL"]] = {nom = "OP1_RAD_CANAL", systeme = "OPERATEURS", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["OP1_RAD_CANAL_APPUI"]] = {nom = "OP1_RAD_CANAL_APPUI", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP1_RAD_LUM"]] = {nom = "OP1_RAD_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.8}
COMMANDES[device_commands["OP1_INT_VOL"]] = {nom = "OP1_INT_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP1_INT_MICRO"]] = {nom = "OP1_INT_MICRO", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP1_INT_SONNERIE"]] = {nom = "OP1_INT_SONNERIE", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP1_INT_LUM"]] = {nom = "OP1_INT_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.8}
COMMANDES[device_commands["OP1_AUD_VOL"]] = {nom = "OP1_AUD_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP1_AUD_SQL"]] = {nom = "OP1_AUD_SQL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.4}
COMMANDES[device_commands["OP1_AUD_ECLAIR"]] = {nom = "OP1_AUD_ECLAIR", systeme = "OPERATEURS", typ = "AXE", defaut = 0.7}
COMMANDES[device_commands["OP1_HAUT_VOL"]] = {nom = "OP1_HAUT_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP1_HAUT_LUM"]] = {nom = "OP1_HAUT_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 1}
COMMANDES[device_commands["OP1_OXYGENE"]] = {nom = "OP1_OXYGENE", systeme = "OPERATEURS", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["OP1_RAD_COM"]] = {nom = "OP1_RAD_COM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP1", groupe = "OP1_RADIO"}
COMMANDES[device_commands["OP1_RAD_NAV"]] = {nom = "OP1_RAD_NAV", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_RADIO"}
COMMANDES[device_commands["OP1_RAD_DATA"]] = {nom = "OP1_RAD_DATA", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_RADIO"}
COMMANDES[device_commands["OP1_RAD_MENU"]] = {nom = "OP1_RAD_MENU", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_RADIO"}
COMMANDES[device_commands["OP1_INT_L1"]] = {nom = "OP1_INT_L1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_LIGNE"}
COMMANDES[device_commands["OP1_INT_L2"]] = {nom = "OP1_INT_L2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_LIGNE"}
COMMANDES[device_commands["OP1_INT_L3"]] = {nom = "OP1_INT_L3", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP1", groupe = "OP1_LIGNE"}
COMMANDES[device_commands["OP1_INT_L4"]] = {nom = "OP1_INT_L4", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_LIGNE"}
COMMANDES[device_commands["OP1_APPEL"]] = {nom = "OP1_APPEL", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_CHRONO"]] = {nom = "OP1_CHRONO", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP1_CHRONO_RAZ"]] = {nom = "OP1_CHRONO_RAZ", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP1_PAGE_AIR"]] = {nom = "OP1_PAGE_AIR", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP1", groupe = "OP1_PAGE", page = 1}
COMMANDES[device_commands["OP1_PAGE_MER"]] = {nom = "OP1_PAGE_MER", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_PAGE", page = 2}
COMMANDES[device_commands["OP1_PAGE_ESM"]] = {nom = "OP1_PAGE_ESM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_PAGE", page = 3}
COMMANDES[device_commands["OP1_PAGE_OPTRO"]] = {nom = "OP1_PAGE_OPTRO", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_PAGE", page = 4}
COMMANDES[device_commands["OP1_PAGE_LIAISON"]] = {nom = "OP1_PAGE_LIAISON", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_PAGE", page = 5}
COMMANDES[device_commands["OP1_AUD_VHF1"]] = {nom = "OP1_AUD_VHF1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_VHF2"]] = {nom = "OP1_AUD_VHF2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_VHF3"]] = {nom = "OP1_AUD_VHF3", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_UHF1"]] = {nom = "OP1_AUD_UHF1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_UHF2"]] = {nom = "OP1_AUD_UHF2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_HF"]] = {nom = "OP1_AUD_HF", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_L16"]] = {nom = "OP1_AUD_L16", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_SATCOM"]] = {nom = "OP1_AUD_SATCOM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_INT1"]] = {nom = "OP1_AUD_INT1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_INT2"]] = {nom = "OP1_AUD_INT2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_CABINE"]] = {nom = "OP1_AUD_CABINE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_PILOTE"]] = {nom = "OP1_AUD_PILOTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_ECOUTE"]] = {nom = "OP1_AUD_ECOUTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_MODE"}
COMMANDES[device_commands["OP1_AUD_EMISSION"]] = {nom = "OP1_AUD_EMISSION", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1", groupe = "OP1_MODE"}
COMMANDES[device_commands["OP1_AUD_VEILLE"]] = {nom = "OP1_AUD_VEILLE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP1", groupe = "OP1_MODE"}
COMMANDES[device_commands["OP1_AUD_ALERTE"]] = {nom = "OP1_AUD_ALERTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_AUD_ESSAI"]] = {nom = "OP1_AUD_ESSAI", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP1_AUD_LAMPE"]] = {nom = "OP1_AUD_LAMPE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_ALIM"]] = {nom = "OP1_ALIM", systeme = "OPERATEURS", typ = "BASCULE2", defaut = 1}
COMMANDES[device_commands["OP1_LUM_ECRAN"]] = {nom = "OP1_LUM_ECRAN", systeme = "OPERATEURS", typ = "AXE", defaut = 0.85}
COMMANDES[device_commands["OP1_CAMERA"]] = {nom = "OP1_CAMERA", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_LASER"]] = {nom = "OP1_LASER", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP1"}
COMMANDES[device_commands["OP1_CAM_LUM"]] = {nom = "OP1_CAM_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.5}
COMMANDES[device_commands["OP1_CAM_CTR"]] = {nom = "OP1_CAM_CTR", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP2_RAD_VOL"]] = {nom = "OP2_RAD_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP2_RAD_SQL"]] = {nom = "OP2_RAD_SQL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.4}
COMMANDES[device_commands["OP2_RAD_CANAL"]] = {nom = "OP2_RAD_CANAL", systeme = "OPERATEURS", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["OP2_RAD_CANAL_APPUI"]] = {nom = "OP2_RAD_CANAL_APPUI", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP2_RAD_LUM"]] = {nom = "OP2_RAD_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.8}
COMMANDES[device_commands["OP2_INT_VOL"]] = {nom = "OP2_INT_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP2_INT_MICRO"]] = {nom = "OP2_INT_MICRO", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP2_INT_SONNERIE"]] = {nom = "OP2_INT_SONNERIE", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP2_INT_LUM"]] = {nom = "OP2_INT_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.8}
COMMANDES[device_commands["OP2_AUD_VOL"]] = {nom = "OP2_AUD_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP2_AUD_SQL"]] = {nom = "OP2_AUD_SQL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.4}
COMMANDES[device_commands["OP2_AUD_ECLAIR"]] = {nom = "OP2_AUD_ECLAIR", systeme = "OPERATEURS", typ = "AXE", defaut = 0.7}
COMMANDES[device_commands["OP2_HAUT_VOL"]] = {nom = "OP2_HAUT_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP2_HAUT_LUM"]] = {nom = "OP2_HAUT_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 1}
COMMANDES[device_commands["OP2_OXYGENE"]] = {nom = "OP2_OXYGENE", systeme = "OPERATEURS", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["OP2_RAD_COM"]] = {nom = "OP2_RAD_COM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP2", groupe = "OP2_RADIO"}
COMMANDES[device_commands["OP2_RAD_NAV"]] = {nom = "OP2_RAD_NAV", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_RADIO"}
COMMANDES[device_commands["OP2_RAD_DATA"]] = {nom = "OP2_RAD_DATA", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_RADIO"}
COMMANDES[device_commands["OP2_RAD_MENU"]] = {nom = "OP2_RAD_MENU", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_RADIO"}
COMMANDES[device_commands["OP2_INT_L1"]] = {nom = "OP2_INT_L1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_LIGNE"}
COMMANDES[device_commands["OP2_INT_L2"]] = {nom = "OP2_INT_L2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_LIGNE"}
COMMANDES[device_commands["OP2_INT_L3"]] = {nom = "OP2_INT_L3", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP2", groupe = "OP2_LIGNE"}
COMMANDES[device_commands["OP2_INT_L4"]] = {nom = "OP2_INT_L4", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_LIGNE"}
COMMANDES[device_commands["OP2_APPEL"]] = {nom = "OP2_APPEL", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_CHRONO"]] = {nom = "OP2_CHRONO", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP2_CHRONO_RAZ"]] = {nom = "OP2_CHRONO_RAZ", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP2_PAGE_AIR"]] = {nom = "OP2_PAGE_AIR", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_PAGE", page = 1}
COMMANDES[device_commands["OP2_PAGE_MER"]] = {nom = "OP2_PAGE_MER", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP2", groupe = "OP2_PAGE", page = 2}
COMMANDES[device_commands["OP2_PAGE_ESM"]] = {nom = "OP2_PAGE_ESM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_PAGE", page = 3}
COMMANDES[device_commands["OP2_PAGE_OPTRO"]] = {nom = "OP2_PAGE_OPTRO", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_PAGE", page = 4}
COMMANDES[device_commands["OP2_PAGE_LIAISON"]] = {nom = "OP2_PAGE_LIAISON", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_PAGE", page = 5}
COMMANDES[device_commands["OP2_AUD_VHF1"]] = {nom = "OP2_AUD_VHF1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_VHF2"]] = {nom = "OP2_AUD_VHF2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_VHF3"]] = {nom = "OP2_AUD_VHF3", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_UHF1"]] = {nom = "OP2_AUD_UHF1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_UHF2"]] = {nom = "OP2_AUD_UHF2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_HF"]] = {nom = "OP2_AUD_HF", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_L16"]] = {nom = "OP2_AUD_L16", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_SATCOM"]] = {nom = "OP2_AUD_SATCOM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_INT1"]] = {nom = "OP2_AUD_INT1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_INT2"]] = {nom = "OP2_AUD_INT2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_CABINE"]] = {nom = "OP2_AUD_CABINE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_PILOTE"]] = {nom = "OP2_AUD_PILOTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_ECOUTE"]] = {nom = "OP2_AUD_ECOUTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_MODE"}
COMMANDES[device_commands["OP2_AUD_EMISSION"]] = {nom = "OP2_AUD_EMISSION", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2", groupe = "OP2_MODE"}
COMMANDES[device_commands["OP2_AUD_VEILLE"]] = {nom = "OP2_AUD_VEILLE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP2", groupe = "OP2_MODE"}
COMMANDES[device_commands["OP2_AUD_ALERTE"]] = {nom = "OP2_AUD_ALERTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_AUD_ESSAI"]] = {nom = "OP2_AUD_ESSAI", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP2_AUD_LAMPE"]] = {nom = "OP2_AUD_LAMPE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_ALIM"]] = {nom = "OP2_ALIM", systeme = "OPERATEURS", typ = "BASCULE2", defaut = 1}
COMMANDES[device_commands["OP2_LUM_ECRAN"]] = {nom = "OP2_LUM_ECRAN", systeme = "OPERATEURS", typ = "AXE", defaut = 0.85}
COMMANDES[device_commands["OP2_CAMERA"]] = {nom = "OP2_CAMERA", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_LASER"]] = {nom = "OP2_LASER", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP2"}
COMMANDES[device_commands["OP2_CAM_LUM"]] = {nom = "OP2_CAM_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.5}
COMMANDES[device_commands["OP2_CAM_CTR"]] = {nom = "OP2_CAM_CTR", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP3_RAD_VOL"]] = {nom = "OP3_RAD_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP3_RAD_SQL"]] = {nom = "OP3_RAD_SQL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.4}
COMMANDES[device_commands["OP3_RAD_CANAL"]] = {nom = "OP3_RAD_CANAL", systeme = "OPERATEURS", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["OP3_RAD_CANAL_APPUI"]] = {nom = "OP3_RAD_CANAL_APPUI", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP3_RAD_LUM"]] = {nom = "OP3_RAD_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.8}
COMMANDES[device_commands["OP3_INT_VOL"]] = {nom = "OP3_INT_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP3_INT_MICRO"]] = {nom = "OP3_INT_MICRO", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP3_INT_SONNERIE"]] = {nom = "OP3_INT_SONNERIE", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP3_INT_LUM"]] = {nom = "OP3_INT_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.8}
COMMANDES[device_commands["OP3_AUD_VOL"]] = {nom = "OP3_AUD_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP3_AUD_SQL"]] = {nom = "OP3_AUD_SQL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.4}
COMMANDES[device_commands["OP3_AUD_ECLAIR"]] = {nom = "OP3_AUD_ECLAIR", systeme = "OPERATEURS", typ = "AXE", defaut = 0.7}
COMMANDES[device_commands["OP3_HAUT_VOL"]] = {nom = "OP3_HAUT_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP3_HAUT_LUM"]] = {nom = "OP3_HAUT_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 1}
COMMANDES[device_commands["OP3_OXYGENE"]] = {nom = "OP3_OXYGENE", systeme = "OPERATEURS", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["OP3_RAD_COM"]] = {nom = "OP3_RAD_COM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP3", groupe = "OP3_RADIO"}
COMMANDES[device_commands["OP3_RAD_NAV"]] = {nom = "OP3_RAD_NAV", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_RADIO"}
COMMANDES[device_commands["OP3_RAD_DATA"]] = {nom = "OP3_RAD_DATA", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_RADIO"}
COMMANDES[device_commands["OP3_RAD_MENU"]] = {nom = "OP3_RAD_MENU", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_RADIO"}
COMMANDES[device_commands["OP3_INT_L1"]] = {nom = "OP3_INT_L1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_LIGNE"}
COMMANDES[device_commands["OP3_INT_L2"]] = {nom = "OP3_INT_L2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_LIGNE"}
COMMANDES[device_commands["OP3_INT_L3"]] = {nom = "OP3_INT_L3", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP3", groupe = "OP3_LIGNE"}
COMMANDES[device_commands["OP3_INT_L4"]] = {nom = "OP3_INT_L4", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_LIGNE"}
COMMANDES[device_commands["OP3_APPEL"]] = {nom = "OP3_APPEL", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_CHRONO"]] = {nom = "OP3_CHRONO", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP3_CHRONO_RAZ"]] = {nom = "OP3_CHRONO_RAZ", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP3_PAGE_AIR"]] = {nom = "OP3_PAGE_AIR", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_PAGE", page = 1}
COMMANDES[device_commands["OP3_PAGE_MER"]] = {nom = "OP3_PAGE_MER", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_PAGE", page = 2}
COMMANDES[device_commands["OP3_PAGE_ESM"]] = {nom = "OP3_PAGE_ESM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP3", groupe = "OP3_PAGE", page = 3}
COMMANDES[device_commands["OP3_PAGE_OPTRO"]] = {nom = "OP3_PAGE_OPTRO", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_PAGE", page = 4}
COMMANDES[device_commands["OP3_PAGE_LIAISON"]] = {nom = "OP3_PAGE_LIAISON", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_PAGE", page = 5}
COMMANDES[device_commands["OP3_AUD_VHF1"]] = {nom = "OP3_AUD_VHF1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_VHF2"]] = {nom = "OP3_AUD_VHF2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_VHF3"]] = {nom = "OP3_AUD_VHF3", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_UHF1"]] = {nom = "OP3_AUD_UHF1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_UHF2"]] = {nom = "OP3_AUD_UHF2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_HF"]] = {nom = "OP3_AUD_HF", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_L16"]] = {nom = "OP3_AUD_L16", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_SATCOM"]] = {nom = "OP3_AUD_SATCOM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_INT1"]] = {nom = "OP3_AUD_INT1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_INT2"]] = {nom = "OP3_AUD_INT2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_CABINE"]] = {nom = "OP3_AUD_CABINE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_PILOTE"]] = {nom = "OP3_AUD_PILOTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_ECOUTE"]] = {nom = "OP3_AUD_ECOUTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_MODE"}
COMMANDES[device_commands["OP3_AUD_EMISSION"]] = {nom = "OP3_AUD_EMISSION", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3", groupe = "OP3_MODE"}
COMMANDES[device_commands["OP3_AUD_VEILLE"]] = {nom = "OP3_AUD_VEILLE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP3", groupe = "OP3_MODE"}
COMMANDES[device_commands["OP3_AUD_ALERTE"]] = {nom = "OP3_AUD_ALERTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_AUD_ESSAI"]] = {nom = "OP3_AUD_ESSAI", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP3_AUD_LAMPE"]] = {nom = "OP3_AUD_LAMPE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_ALIM"]] = {nom = "OP3_ALIM", systeme = "OPERATEURS", typ = "BASCULE2", defaut = 1}
COMMANDES[device_commands["OP3_LUM_ECRAN"]] = {nom = "OP3_LUM_ECRAN", systeme = "OPERATEURS", typ = "AXE", defaut = 0.85}
COMMANDES[device_commands["OP3_CAMERA"]] = {nom = "OP3_CAMERA", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_LASER"]] = {nom = "OP3_LASER", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP3"}
COMMANDES[device_commands["OP3_CAM_LUM"]] = {nom = "OP3_CAM_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.5}
COMMANDES[device_commands["OP3_CAM_CTR"]] = {nom = "OP3_CAM_CTR", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP4_RAD_VOL"]] = {nom = "OP4_RAD_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP4_RAD_SQL"]] = {nom = "OP4_RAD_SQL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.4}
COMMANDES[device_commands["OP4_RAD_CANAL"]] = {nom = "OP4_RAD_CANAL", systeme = "OPERATEURS", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["OP4_RAD_CANAL_APPUI"]] = {nom = "OP4_RAD_CANAL_APPUI", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP4_RAD_LUM"]] = {nom = "OP4_RAD_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.8}
COMMANDES[device_commands["OP4_INT_VOL"]] = {nom = "OP4_INT_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP4_INT_MICRO"]] = {nom = "OP4_INT_MICRO", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP4_INT_SONNERIE"]] = {nom = "OP4_INT_SONNERIE", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP4_INT_LUM"]] = {nom = "OP4_INT_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.8}
COMMANDES[device_commands["OP4_AUD_VOL"]] = {nom = "OP4_AUD_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP4_AUD_SQL"]] = {nom = "OP4_AUD_SQL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.4}
COMMANDES[device_commands["OP4_AUD_ECLAIR"]] = {nom = "OP4_AUD_ECLAIR", systeme = "OPERATEURS", typ = "AXE", defaut = 0.7}
COMMANDES[device_commands["OP4_HAUT_VOL"]] = {nom = "OP4_HAUT_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP4_HAUT_LUM"]] = {nom = "OP4_HAUT_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 1}
COMMANDES[device_commands["OP4_OXYGENE"]] = {nom = "OP4_OXYGENE", systeme = "OPERATEURS", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["OP4_RAD_COM"]] = {nom = "OP4_RAD_COM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP4", groupe = "OP4_RADIO"}
COMMANDES[device_commands["OP4_RAD_NAV"]] = {nom = "OP4_RAD_NAV", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_RADIO"}
COMMANDES[device_commands["OP4_RAD_DATA"]] = {nom = "OP4_RAD_DATA", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_RADIO"}
COMMANDES[device_commands["OP4_RAD_MENU"]] = {nom = "OP4_RAD_MENU", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_RADIO"}
COMMANDES[device_commands["OP4_INT_L1"]] = {nom = "OP4_INT_L1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_LIGNE"}
COMMANDES[device_commands["OP4_INT_L2"]] = {nom = "OP4_INT_L2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_LIGNE"}
COMMANDES[device_commands["OP4_INT_L3"]] = {nom = "OP4_INT_L3", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP4", groupe = "OP4_LIGNE"}
COMMANDES[device_commands["OP4_INT_L4"]] = {nom = "OP4_INT_L4", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_LIGNE"}
COMMANDES[device_commands["OP4_APPEL"]] = {nom = "OP4_APPEL", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_CHRONO"]] = {nom = "OP4_CHRONO", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP4_CHRONO_RAZ"]] = {nom = "OP4_CHRONO_RAZ", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP4_PAGE_AIR"]] = {nom = "OP4_PAGE_AIR", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_PAGE", page = 1}
COMMANDES[device_commands["OP4_PAGE_MER"]] = {nom = "OP4_PAGE_MER", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_PAGE", page = 2}
COMMANDES[device_commands["OP4_PAGE_ESM"]] = {nom = "OP4_PAGE_ESM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_PAGE", page = 3}
COMMANDES[device_commands["OP4_PAGE_OPTRO"]] = {nom = "OP4_PAGE_OPTRO", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP4", groupe = "OP4_PAGE", page = 4}
COMMANDES[device_commands["OP4_PAGE_LIAISON"]] = {nom = "OP4_PAGE_LIAISON", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_PAGE", page = 5}
COMMANDES[device_commands["OP4_AUD_VHF1"]] = {nom = "OP4_AUD_VHF1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_VHF2"]] = {nom = "OP4_AUD_VHF2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_VHF3"]] = {nom = "OP4_AUD_VHF3", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_UHF1"]] = {nom = "OP4_AUD_UHF1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_UHF2"]] = {nom = "OP4_AUD_UHF2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_HF"]] = {nom = "OP4_AUD_HF", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_L16"]] = {nom = "OP4_AUD_L16", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_SATCOM"]] = {nom = "OP4_AUD_SATCOM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_INT1"]] = {nom = "OP4_AUD_INT1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_INT2"]] = {nom = "OP4_AUD_INT2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_CABINE"]] = {nom = "OP4_AUD_CABINE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_PILOTE"]] = {nom = "OP4_AUD_PILOTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_ECOUTE"]] = {nom = "OP4_AUD_ECOUTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_MODE"}
COMMANDES[device_commands["OP4_AUD_EMISSION"]] = {nom = "OP4_AUD_EMISSION", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4", groupe = "OP4_MODE"}
COMMANDES[device_commands["OP4_AUD_VEILLE"]] = {nom = "OP4_AUD_VEILLE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP4", groupe = "OP4_MODE"}
COMMANDES[device_commands["OP4_AUD_ALERTE"]] = {nom = "OP4_AUD_ALERTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_AUD_ESSAI"]] = {nom = "OP4_AUD_ESSAI", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP4_AUD_LAMPE"]] = {nom = "OP4_AUD_LAMPE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_ALIM"]] = {nom = "OP4_ALIM", systeme = "OPERATEURS", typ = "BASCULE2", defaut = 1}
COMMANDES[device_commands["OP4_LUM_ECRAN"]] = {nom = "OP4_LUM_ECRAN", systeme = "OPERATEURS", typ = "AXE", defaut = 0.85}
COMMANDES[device_commands["OP4_CAMERA"]] = {nom = "OP4_CAMERA", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_LASER"]] = {nom = "OP4_LASER", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP4"}
COMMANDES[device_commands["OP4_CAM_LUM"]] = {nom = "OP4_CAM_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.5}
COMMANDES[device_commands["OP4_CAM_CTR"]] = {nom = "OP4_CAM_CTR", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP5_RAD_VOL"]] = {nom = "OP5_RAD_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP5_RAD_SQL"]] = {nom = "OP5_RAD_SQL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.4}
COMMANDES[device_commands["OP5_RAD_CANAL"]] = {nom = "OP5_RAD_CANAL", systeme = "OPERATEURS", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["OP5_RAD_CANAL_APPUI"]] = {nom = "OP5_RAD_CANAL_APPUI", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP5_RAD_LUM"]] = {nom = "OP5_RAD_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.8}
COMMANDES[device_commands["OP5_INT_VOL"]] = {nom = "OP5_INT_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP5_INT_MICRO"]] = {nom = "OP5_INT_MICRO", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP5_INT_SONNERIE"]] = {nom = "OP5_INT_SONNERIE", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP5_INT_LUM"]] = {nom = "OP5_INT_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.8}
COMMANDES[device_commands["OP5_AUD_VOL"]] = {nom = "OP5_AUD_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP5_AUD_SQL"]] = {nom = "OP5_AUD_SQL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.4}
COMMANDES[device_commands["OP5_AUD_ECLAIR"]] = {nom = "OP5_AUD_ECLAIR", systeme = "OPERATEURS", typ = "AXE", defaut = 0.7}
COMMANDES[device_commands["OP5_HAUT_VOL"]] = {nom = "OP5_HAUT_VOL", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["OP5_HAUT_LUM"]] = {nom = "OP5_HAUT_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 1}
COMMANDES[device_commands["OP5_OXYGENE"]] = {nom = "OP5_OXYGENE", systeme = "OPERATEURS", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["OP5_RAD_COM"]] = {nom = "OP5_RAD_COM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP5", groupe = "OP5_RADIO"}
COMMANDES[device_commands["OP5_RAD_NAV"]] = {nom = "OP5_RAD_NAV", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_RADIO"}
COMMANDES[device_commands["OP5_RAD_DATA"]] = {nom = "OP5_RAD_DATA", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_RADIO"}
COMMANDES[device_commands["OP5_RAD_MENU"]] = {nom = "OP5_RAD_MENU", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_RADIO"}
COMMANDES[device_commands["OP5_INT_L1"]] = {nom = "OP5_INT_L1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_LIGNE"}
COMMANDES[device_commands["OP5_INT_L2"]] = {nom = "OP5_INT_L2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_LIGNE"}
COMMANDES[device_commands["OP5_INT_L3"]] = {nom = "OP5_INT_L3", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP5", groupe = "OP5_LIGNE"}
COMMANDES[device_commands["OP5_INT_L4"]] = {nom = "OP5_INT_L4", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_LIGNE"}
COMMANDES[device_commands["OP5_APPEL"]] = {nom = "OP5_APPEL", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_CHRONO"]] = {nom = "OP5_CHRONO", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP5_CHRONO_RAZ"]] = {nom = "OP5_CHRONO_RAZ", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP5_PAGE_AIR"]] = {nom = "OP5_PAGE_AIR", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_PAGE", page = 1}
COMMANDES[device_commands["OP5_PAGE_MER"]] = {nom = "OP5_PAGE_MER", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_PAGE", page = 2}
COMMANDES[device_commands["OP5_PAGE_ESM"]] = {nom = "OP5_PAGE_ESM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_PAGE", page = 3}
COMMANDES[device_commands["OP5_PAGE_OPTRO"]] = {nom = "OP5_PAGE_OPTRO", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_PAGE", page = 4}
COMMANDES[device_commands["OP5_PAGE_LIAISON"]] = {nom = "OP5_PAGE_LIAISON", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP5", groupe = "OP5_PAGE", page = 5}
COMMANDES[device_commands["OP5_AUD_VHF1"]] = {nom = "OP5_AUD_VHF1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_VHF2"]] = {nom = "OP5_AUD_VHF2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_VHF3"]] = {nom = "OP5_AUD_VHF3", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_UHF1"]] = {nom = "OP5_AUD_UHF1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_UHF2"]] = {nom = "OP5_AUD_UHF2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_HF"]] = {nom = "OP5_AUD_HF", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_L16"]] = {nom = "OP5_AUD_L16", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_SATCOM"]] = {nom = "OP5_AUD_SATCOM", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_INT1"]] = {nom = "OP5_AUD_INT1", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_INT2"]] = {nom = "OP5_AUD_INT2", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_CABINE"]] = {nom = "OP5_AUD_CABINE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_PILOTE"]] = {nom = "OP5_AUD_PILOTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_ECOUTE"]] = {nom = "OP5_AUD_ECOUTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_MODE"}
COMMANDES[device_commands["OP5_AUD_EMISSION"]] = {nom = "OP5_AUD_EMISSION", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5", groupe = "OP5_MODE"}
COMMANDES[device_commands["OP5_AUD_VEILLE"]] = {nom = "OP5_AUD_VEILLE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP5", groupe = "OP5_MODE"}
COMMANDES[device_commands["OP5_AUD_ALERTE"]] = {nom = "OP5_AUD_ALERTE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_AUD_ESSAI"]] = {nom = "OP5_AUD_ESSAI", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["OP5_AUD_LAMPE"]] = {nom = "OP5_AUD_LAMPE", systeme = "OPERATEURS", typ = "POUSSOIR", defaut = 1, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_ALIM"]] = {nom = "OP5_ALIM", systeme = "OPERATEURS", typ = "BASCULE2", defaut = 1}
COMMANDES[device_commands["OP5_LUM_ECRAN"]] = {nom = "OP5_LUM_ECRAN", systeme = "OPERATEURS", typ = "AXE", defaut = 0.85}
COMMANDES[device_commands["OP5_CAMERA"]] = {nom = "OP5_CAMERA", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_LASER"]] = {nom = "OP5_LASER", systeme = "OPERATEURS", typ = "BOUTON", defaut = 0, lampe = true, zone = "OP5"}
COMMANDES[device_commands["OP5_CAM_LUM"]] = {nom = "OP5_CAM_LUM", systeme = "OPERATEURS", typ = "AXE", defaut = 0.5}
COMMANDES[device_commands["OP5_CAM_CTR"]] = {nom = "OP5_CAM_CTR", systeme = "OPERATEURS", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["CLAVIER_G_PREV"]] = {nom = "CLAVIER_G_PREV", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_G_NEXT"]] = {nom = "CLAVIER_G_NEXT", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_PREV"]] = {nom = "CLAVIER_D_PREV", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["CLAVIER_D_NEXT"]] = {nom = "CLAVIER_D_NEXT", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["LAT_G_INTERCOM"]] = {nom = "LAT_G_INTERCOM", systeme = "RADIO", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["LAT_D_INTERCOM"]] = {nom = "LAT_D_INTERCOM", systeme = "RADIO", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["VTH_LUM"]] = {nom = "VTH_LUM", systeme = "ECLAIRAGE", typ = "AXE", defaut = 1}
COMMANDES[device_commands["VTH_CTR"]] = {nom = "VTH_CTR", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["VTH_ST_LUM"]] = {nom = "VTH_ST_LUM", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["VTH_ST_CTR"]] = {nom = "VTH_ST_CTR", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0.75}
COMMANDES[device_commands["VTH_ST_ON"]] = {nom = "VTH_ST_ON", systeme = "ECLAIRAGE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["VTH_D_LUM"]] = {nom = "VTH_D_LUM", systeme = "ECLAIRAGE", typ = "AXE", defaut = 1}
COMMANDES[device_commands["VTH_D_CTR"]] = {nom = "VTH_D_CTR", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["VTH_D_ST_LUM"]] = {nom = "VTH_D_ST_LUM", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0.6}
COMMANDES[device_commands["VTH_D_ST_CTR"]] = {nom = "VTH_D_ST_CTR", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0.75}
COMMANDES[device_commands["VTH_D_ST_ON"]] = {nom = "VTH_D_ST_ON", systeme = "ECLAIRAGE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["VISEUR_BRAS_D"]] = {nom = "VISEUR_BRAS_D", systeme = "ECRANS", typ = "LEVIER", defaut = 0}
COMMANDES[device_commands["SANS_EFFET_PILOTE_AUTO"]] = {nom = "SANS_EFFET_PILOTE_AUTO", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0, lampe = true, zone = "BANDEAU", sombre = true}
COMMANDES[device_commands["PA_EDM"]] = {nom = "PA_EDM", systeme = "PILOTE_AUTO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["PA_EDM_CACHE"]] = {nom = "PA_EDM_CACHE", systeme = "PILOTE_AUTO", typ = "CACHE", defaut = 0, ferme = "PA_EDM"}
COMMANDES[device_commands["PA_ALT_UNITE"]] = {nom = "PA_ALT_UNITE", systeme = "PILOTE_AUTO", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["PA_VS_MOLETTE"]] = {nom = "PA_VS_MOLETTE", systeme = "PILOTE_AUTO", typ = "MOLETTE_P", defaut = 0}
COMMANDES[device_commands["PA_LUM"]] = {nom = "PA_LUM", systeme = "ECLAIRAGE", typ = "AXE", defaut = 1}
COMMANDES[device_commands["SANS_EFFET_NAVIGATION"]] = {nom = "SANS_EFFET_NAVIGATION", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SANS_EFFET_ECRANS"]] = {nom = "SANS_EFFET_ECRANS", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["PORTEE_MOINS_G"]] = {nom = "PORTEE_MOINS_G", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["PORTEE_PLUS_G"]] = {nom = "PORTEE_PLUS_G", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_G_PAGE"]] = {nom = "RADIO_G_PAGE", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SANS_EFFET_RADIO"]] = {nom = "SANS_EFFET_RADIO", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_IDENT_G"]] = {nom = "RADIO_IDENT_G", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_CROISE_G"]] = {nom = "RADIO_CROISE_G", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_LUM_G"]] = {nom = "RADIO_LUM_G", systeme = "ECLAIRAGE", typ = "AXE", defaut = 1}
COMMANDES[device_commands["SANS_EFFET_COMMANDES_VOL"]] = {nom = "SANS_EFFET_COMMANDES_VOL", systeme = "COMMANDES_VOL", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["BARO_UNITE_G"]] = {nom = "BARO_UNITE_G", systeme = "NAVIGATION", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["PORTEE_MOINS_D"]] = {nom = "PORTEE_MOINS_D", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["PORTEE_PLUS_D"]] = {nom = "PORTEE_PLUS_D", systeme = "ECRANS", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_D_PAGE"]] = {nom = "RADIO_D_PAGE", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_IDENT_D"]] = {nom = "RADIO_IDENT_D", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_CROISE_D"]] = {nom = "RADIO_CROISE_D", systeme = "RADIO", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["RADIO_LUM_D"]] = {nom = "RADIO_LUM_D", systeme = "ECLAIRAGE", typ = "AXE", defaut = 1}
COMMANDES[device_commands["BARO_UNITE_D"]] = {nom = "BARO_UNITE_D", systeme = "NAVIGATION", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["SANS_EFFET_TRAIN"]] = {nom = "SANS_EFFET_TRAIN", systeme = "TRAIN", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["SANS_EFFET_ELECTRIQUE"]] = {nom = "SANS_EFFET_ELECTRIQUE", systeme = "ELECTRIQUE", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["DISJ_G_CNTL"]] = {nom = "DISJ_G_CNTL", systeme = "ELECTRIQUE", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["DISJ_G_ESSAI"]] = {nom = "DISJ_G_ESSAI", systeme = "ELECTRIQUE", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["POUSSEUR_G"]] = {nom = "POUSSEUR_G", systeme = "COMMANDES_VOL", typ = "BASCULE2", defaut = 1}
COMMANDES[device_commands["DISJ_D_CNTL"]] = {nom = "DISJ_D_CNTL", systeme = "ELECTRIQUE", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["DISJ_D_ESSAI"]] = {nom = "DISJ_D_ESSAI", systeme = "ELECTRIQUE", typ = "BOUTON", defaut = 0}
COMMANDES[device_commands["POUSSEUR_D"]] = {nom = "POUSSEUR_D", systeme = "COMMANDES_VOL", typ = "BASCULE2", defaut = 1}
COMMANDES[device_commands["BATT_MASTER"]] = {nom = "BATT_MASTER", systeme = "ELECTRIQUE", typ = "BASCULE3", defaut = -1}
COMMANDES[device_commands["HYD_COUPURE_D"]] = {nom = "HYD_COUPURE_D", systeme = "HYDRAULIQUE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["HYD_COUPURE_D_CACHE"]] = {nom = "HYD_COUPURE_D_CACHE", systeme = "HYDRAULIQUE", typ = "CACHE", defaut = 0, ferme = "HYD_COUPURE_D"}
COMMANDES[device_commands["ALARME_SONORE_1"]] = {nom = "ALARME_SONORE_1", systeme = "ALARMES", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["ALARME_SONORE_2"]] = {nom = "ALARME_SONORE_2", systeme = "ALARMES", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["ALARME_SONORE_1_CACHE"]] = {nom = "ALARME_SONORE_1_CACHE", systeme = "ALARMES", typ = "CACHE", defaut = 0, ferme = "ALARME_SONORE_1"}
COMMANDES[device_commands["ALARME_SONORE_2_CACHE"]] = {nom = "ALARME_SONORE_2_CACHE", systeme = "ALARMES", typ = "CACHE", defaut = 0, ferme = "ALARME_SONORE_2"}
COMMANDES[device_commands["CABINE_PRISES"]] = {nom = "CABINE_PRISES", systeme = "CABINE", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["POMPE_AUX_G"]] = {nom = "POMPE_AUX_G", systeme = "CARBURANT", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["POMPE_AUX_D"]] = {nom = "POMPE_AUX_D", systeme = "CARBURANT", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["CARB_RECIRC_G"]] = {nom = "CARB_RECIRC_G", systeme = "CARBURANT", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["CARB_RECIRC_D"]] = {nom = "CARB_RECIRC_D", systeme = "CARBURANT", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["CARB_INTERCOM"]] = {nom = "CARB_INTERCOM", systeme = "CARBURANT", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["CARB_TRANSFERT_AR"]] = {nom = "CARB_TRANSFERT_AR", systeme = "CARBURANT", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["DEMARREUR"]] = {nom = "DEMARREUR", systeme = "MOTEURS", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["MOTEUR_MODE_G"]] = {nom = "MOTEUR_MODE_G", systeme = "MOTEURS", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["MOTEUR_MODE_D"]] = {nom = "MOTEUR_MODE_D", systeme = "MOTEURS", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["AIR_RECIRC"]] = {nom = "AIR_RECIRC", systeme = "AIR", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["AIR_MELANGE"]] = {nom = "AIR_MELANGE", systeme = "AIR", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["AIR_DYNAMIQUE"]] = {nom = "AIR_DYNAMIQUE", systeme = "AIR", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["AIR_DYNAMIQUE_CACHE"]] = {nom = "AIR_DYNAMIQUE_CACHE", systeme = "AIR", typ = "CACHE", defaut = 0, ferme = "AIR_DYNAMIQUE"}
COMMANDES[device_commands["AIR_PRESS_AUX"]] = {nom = "AIR_PRESS_AUX", systeme = "AIR", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["AIR_PRESS_AUX_CACHE"]] = {nom = "AIR_PRESS_AUX_CACHE", systeme = "AIR", typ = "CACHE", defaut = 0, ferme = "AIR_PRESS_AUX"}
COMMANDES[device_commands["TEMP_MANUEL_G"]] = {nom = "TEMP_MANUEL_G", systeme = "AIR", typ = "BASCULE3R", defaut = 0}
COMMANDES[device_commands["TEMP_MANUEL_D"]] = {nom = "TEMP_MANUEL_D", systeme = "AIR", typ = "BASCULE3R", defaut = 0}
COMMANDES[device_commands["AIR_GROUPES"]] = {nom = "AIR_GROUPES", systeme = "AIR", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["ALT_TERRAIN_MODE"]] = {nom = "ALT_TERRAIN_MODE", systeme = "AIR", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["ALT_TERRAIN"]] = {nom = "ALT_TERRAIN", systeme = "AIR", typ = "BASCULE3R", defaut = 0}
COMMANDES[device_commands["PRESSURISATION_TAUX"]] = {nom = "PRESSURISATION_TAUX", systeme = "AIR", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["AMERRISSAGE"]] = {nom = "AMERRISSAGE", systeme = "AIR", typ = "POUSSOIR", defaut = 0, lampe = true, zone = "PLAFOND", sombre = true}
COMMANDES[device_commands["AMERRISSAGE_CACHE"]] = {nom = "AMERRISSAGE_CACHE", systeme = "AIR", typ = "CACHE", defaut = 0, ferme = "AMERRISSAGE"}
COMMANDES[device_commands["BUS_SECOURS_CACHE"]] = {nom = "BUS_SECOURS_CACHE", systeme = "ELECTRIQUE", typ = "CACHE", defaut = 0, ferme = "BUS_SECOURS"}
COMMANDES[device_commands["GENERATEUR_SECOURS_CACHE"]] = {nom = "GENERATEUR_SECOURS_CACHE", systeme = "ELECTRIQUE", typ = "CACHE", defaut = 0, ferme = "GENERATEUR_SECOURS"}
COMMANDES[device_commands["PRESSURISATION_SECOURS_CACHE"]] = {nom = "PRESSURISATION_SECOURS_CACHE", systeme = "AIR", typ = "CACHE", defaut = 0, ferme = "PRESSURISATION_SECOURS"}
COMMANDES[device_commands["COMPAS_TRAPPE"]] = {nom = "COMPAS_TRAPPE", systeme = "NAVIGATION", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["GND_LIFT_DUMP"]] = {nom = "GND_LIFT_DUMP", systeme = "COMMANDES_VOL", typ = "BASCULE3", defaut = 0}
COMMANDES[device_commands["TUNE_RADIO"]] = {nom = "TUNE_RADIO", systeme = "RADIO", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["ECLAIRAGE_ECRAN_CTR"]] = {nom = "ECLAIRAGE_ECRAN_CTR", systeme = "ECLAIRAGE", typ = "AXE", defaut = 1}
COMMANDES[device_commands["ECLAIRAGE_ECRAN_BAS"]] = {nom = "ECLAIRAGE_ECRAN_BAS", systeme = "ECLAIRAGE", typ = "AXE", defaut = 1}
COMMANDES[device_commands["ECLAIRAGE_DISJONCTEURS"]] = {nom = "ECLAIRAGE_DISJONCTEURS", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["ECLAIRAGE_FLOOD_CTR"]] = {nom = "ECLAIRAGE_FLOOD_CTR", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0}
COMMANDES[device_commands["FBA"]] = {nom = "FBA", systeme = "ECLAIRAGE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["EYE_REF"]] = {nom = "EYE_REF", systeme = "ECLAIRAGE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["MASTER_INTEG"]] = {nom = "MASTER_INTEG", systeme = "ECLAIRAGE", typ = "BASCULE3", defaut = 0}
COMMANDES[device_commands["FOOT"]] = {nom = "FOOT", systeme = "ECLAIRAGE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["AUDIO_G_ID"]] = {nom = "AUDIO_G_ID", systeme = "RADIO", typ = "SELECTEUR", defaut = 0.1}
COMMANDES[device_commands["AUDIO_G_ST"]] = {nom = "AUDIO_G_ST", systeme = "RADIO", typ = "AXE", defaut = 0}
COMMANDES[device_commands["AUDIO_G_VOX"]] = {nom = "AUDIO_G_VOX", systeme = "RADIO", typ = "AXE", defaut = 0}
COMMANDES[device_commands["STORE_LATERAL_G"]] = {nom = "STORE_LATERAL_G", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["STORE_LATERAL_D"]] = {nom = "STORE_LATERAL_D", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["VITRE_LATERALE_G"]] = {nom = "VITRE_LATERALE_G", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["VITRE_LATERALE_D"]] = {nom = "VITRE_LATERALE_D", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["EXTINCTEUR_BOUTEILLE"]] = {nom = "EXTINCTEUR_BOUTEILLE", systeme = "FEU", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["ESSAI_FEU"]] = {nom = "ESSAI_FEU", systeme = "FEU", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["OXYGENE_EQUIPAGE"]] = {nom = "OXYGENE_EQUIPAGE", systeme = "AIR", typ = "POUSSOIR", defaut = 0, virtuel = true}
COMMANDES[device_commands["OXYGENE_PASSAGERS"]] = {nom = "OXYGENE_PASSAGERS", systeme = "AIR", typ = "POUSSOIR", defaut = 0, virtuel = true}
COMMANDES[device_commands["MASQUES"]] = {nom = "MASQUES", systeme = "AIR", typ = "POUSSOIR", defaut = 0, virtuel = true}
COMMANDES[device_commands["RADIO_SECOURS"]] = {nom = "RADIO_SECOURS", systeme = "RADIO", typ = "POUSSOIR", defaut = 0, virtuel = true}
COMMANDES[device_commands["ESSUIE_GLACE_G"]] = {nom = "ESSUIE_GLACE_G", systeme = "DEGIVRAGE", typ = "BASCULE3", defaut = -1, virtuel = true}
COMMANDES[device_commands["ESSUIE_GLACE_D"]] = {nom = "ESSUIE_GLACE_D", systeme = "DEGIVRAGE", typ = "BASCULE3", defaut = -1, virtuel = true}
COMMANDES[device_commands["DEGIVRAGE_AILES"]] = {nom = "DEGIVRAGE_AILES", systeme = "DEGIVRAGE", typ = "POUSSOIR", defaut = 0, virtuel = true}
COMMANDES[device_commands["DEGIVRAGE_SONDES"]] = {nom = "DEGIVRAGE_SONDES", systeme = "DEGIVRAGE", typ = "POUSSOIR", defaut = 0, virtuel = true}
COMMANDES[device_commands["ESSAI_DECROCHAGE"]] = {nom = "ESSAI_DECROCHAGE", systeme = "COMMANDES_VOL", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["ESSAI_ALARMES"]] = {nom = "ESSAI_ALARMES", systeme = "ALARMES", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["ESSAI_LAMPES"]] = {nom = "ESSAI_LAMPES", systeme = "ECLAIRAGE", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["ESSAI_FUITE"]] = {nom = "ESSAI_FUITE", systeme = "MOTEURS", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["ESSAI_GPWS"]] = {nom = "ESSAI_GPWS", systeme = "ALARMES", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["DEMARRAGE_G"]] = {nom = "DEMARRAGE_G", systeme = "MOTEURS", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["DEMARRAGE_D"]] = {nom = "DEMARRAGE_D", systeme = "MOTEURS", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["VENTILATION_MOTEUR"]] = {nom = "VENTILATION_MOTEUR", systeme = "MOTEURS", typ = "POUSSOIR", defaut = 0, virtuel = true}
COMMANDES[device_commands["CVR_ESSAI"]] = {nom = "CVR_ESSAI", systeme = "CABINE", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["CVR_EFFACER"]] = {nom = "CVR_EFFACER", systeme = "CABINE", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["CALAGE_IRS_1"]] = {nom = "CALAGE_IRS_1", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["CALAGE_IRS_2"]] = {nom = "CALAGE_IRS_2", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["CALAGE_IRS_3"]] = {nom = "CALAGE_IRS_3", systeme = "NAVIGATION", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["BUS_LIAISON"]] = {nom = "BUS_LIAISON", systeme = "ELECTRIQUE", typ = "POUSSOIR", defaut = 0, virtuel = true}
COMMANDES[device_commands["TEMP_REPOS"]] = {nom = "TEMP_REPOS", systeme = "AIR", typ = "AXE", defaut = 0, virtuel = true}
COMMANDES[device_commands["ECLAIRAGE_BANDEAU"]] = {nom = "ECLAIRAGE_BANDEAU", systeme = "ECLAIRAGE", typ = "AXE", defaut = 0, virtuel = true}
COMMANDES[device_commands["FEU_FORMATION"]] = {nom = "FEU_FORMATION", systeme = "FEUX_EXT", typ = "AXE", defaut = 0, virtuel = true}
COMMANDES[device_commands["FEU_NAV_MODE"]] = {nom = "FEU_NAV_MODE", systeme = "FEUX_EXT", typ = "SELECTEUR", defaut = 0, virtuel = true}
COMMANDES[device_commands["FEU_BALISE_MODE"]] = {nom = "FEU_BALISE_MODE", systeme = "FEUX_EXT", typ = "SELECTEUR", defaut = 0, virtuel = true}
COMMANDES[device_commands["FEU_ECLAT_MODE"]] = {nom = "FEU_ECLAT_MODE", systeme = "FEUX_EXT", typ = "SELECTEUR", defaut = 0, virtuel = true}
COMMANDES[device_commands["LARGAGE_CARB"]] = {nom = "LARGAGE_CARB", systeme = "CARBURANT", typ = "BASCULE2", defaut = 0, virtuel = true}
COMMANDES[device_commands["BALISE_SECOURS"]] = {nom = "BALISE_SECOURS", systeme = "CABINE", typ = "BASCULE2", defaut = 0, virtuel = true}
COMMANDES[device_commands["PORTE_POSTE_APPEL"]] = {nom = "PORTE_POSTE_APPEL", systeme = "CABINE", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["DISJONCTEURS"]] = {nom = "DISJONCTEURS", systeme = "ELECTRIQUE", typ = "BOUTON", defaut = 0, virtuel = true}
COMMANDES[device_commands["CASQUE_G"]] = {nom = "CASQUE_G", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["CASQUE_D"]] = {nom = "CASQUE_D", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["CASQUE_OP1"]] = {nom = "CASQUE_OP1", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["CASQUE_OP2"]] = {nom = "CASQUE_OP2", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["CASQUE_OP3"]] = {nom = "CASQUE_OP3", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["CASQUE_OP4"]] = {nom = "CASQUE_OP4", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["CASQUE_OP5"]] = {nom = "CASQUE_OP5", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["PLANCHETTE_G"]] = {nom = "PLANCHETTE_G", systeme = "CABINE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["PLANCHETTE_D"]] = {nom = "PLANCHETTE_D", systeme = "CABINE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["PLANCHETTE_OP1"]] = {nom = "PLANCHETTE_OP1", systeme = "CABINE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["PLANCHETTE_OP2"]] = {nom = "PLANCHETTE_OP2", systeme = "CABINE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["PLANCHETTE_OP3"]] = {nom = "PLANCHETTE_OP3", systeme = "CABINE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["PLANCHETTE_OP4"]] = {nom = "PLANCHETTE_OP4", systeme = "CABINE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["PLANCHETTE_OP5"]] = {nom = "PLANCHETTE_OP5", systeme = "CABINE", typ = "SELECTEUR", defaut = 0}
COMMANDES[device_commands["CAFE_OP3"]] = {nom = "CAFE_OP3", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["CAFE_OP4"]] = {nom = "CAFE_OP4", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["CIGARE_OP5"]] = {nom = "CIGARE_OP5", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
COMMANDES[device_commands["BOITE_CIGARES_OP5"]] = {nom = "BOITE_CIGARES_OP5", systeme = "CABINE", typ = "BASCULE2", defaut = 0}
