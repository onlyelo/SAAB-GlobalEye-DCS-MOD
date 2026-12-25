-- Réglages des deux radios, lus par les radios du jeu (Radios/) et par Systems/radio.lua. Fréquences en kHz.
RADIOS_DU_JEU = true -- false : le poste se charge sans les radios du jeu (à essayer si DCS se plante au chargement du poste)
BANDES_COM = {{118000, 136975}, {225000, 399975}} -- VHF puis UHF, toutes deux en AM
PAS_COM = 25
RADIOS = {
	{nom = "COM 1", appareil = "COM1", barre = "ALIM_BARRE_SEC", act = 121725, att = 121500, canaux = {124000, 118100, 119700, 120500, 122100, 125000, 127500, 130000, 133000, 136000}},
	{nom = "COM 2", appareil = "COM2", barre = "ALIM_BARRE_2", act = 251000, att = 243000, canaux = {251000, 225500, 243000, 252000, 254000, 256000, 260000, 270000, 280000, 305000}},
}
