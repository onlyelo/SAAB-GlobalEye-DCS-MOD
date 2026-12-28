-- Position des commandes au début de la mission. depart : 0 à froid, 1 au sol moteurs en marche, 2 en vol.
dofile(LockOn_Options.script_path.."devices.lua")
local UN = {"BATTERIE_AV", "BATTERIE_AR", "GENERATEUR_1", "GENERATEUR_2", "GENERATEUR_3", "GENERATEUR_4", "MOTEUR_G_MARCHE", "MOTEUR_D_MARCHE",
	"SERVITUDE_MISSION", "DEGIVRAGE_SONDES", "FEU_NAV", "FEU_BALISE", "RADAR_MISSION", "OPTRONIQUE_MISSION", "LIAISON_16", "AUTOPROTECTION", "REFROIDISSEMENT_MISSION",
	"OXYGENE_EQUIPAGE", "OXYGENE_PASSAGERS", "DEGIVRAGE_PB_G", "DEGIVRAGE_PB_D", "PORTE_POSTE_VERROU"}
local AUTO = {"POMPE_CARB_G", "POMPE_CARB_D", "POMPE_HYD_1B", "POMPE_HYD_2B", "POMPE_HYD_3A", "POMPE_HYD_3B", "NOSE_STEER"}
local CHAUD = {FEU_ECLAT = 1, SIGNE_CEINTURE = 0, SIGNE_FUMEE = 0, ISSUES_SECOURS = 0, TCAS = 0.4, RADAR_METEO_MODE = 0.1, RADAR_METEO_GAIN = 0.5}
for _, n in ipairs({"ECLAIRAGE_PYLONE", "ECLAIRAGE_PLAFOND", "ECLAIRAGE_BANDEAU", "LAT_G_ECLAIRAGE_PLANCHE", "LAT_D_ECLAIRAGE_PLANCHE", "OP1_AUD_ECLAIR", "OP2_AUD_ECLAIR", "OP3_AUD_ECLAIR", "OP4_AUD_ECLAIR", "OP5_AUD_ECLAIR"}) do CHAUD[n] = 0.6 end -- rétroéclairage
for _, n in ipairs(UN) do CHAUD[n] = 1 end
for _, n in ipairs(AUTO) do CHAUD[n] = 0.1 end
CHAUD.CASQUE_G = 1 -- moteurs en marche ou en vol : le pilote a déjà son casque ; tous les autres cliquent sur le leur
local TOUJOURS = {LAT_G_ECLAIRAGE_ECRANS = 1, LAT_D_ECLAIRAGE_ECRANS = 1, TEMP_POSTE = 0.4, TEMP_REPOS = 0.4, TEMP_MISSION = 0.4, TEMP_ARRIERE = 0.4, RADIO_G_VOL = 0.7, RADIO_D_VOL = 0.7, SATCOM_VOL = 0.6, CABINE_VOL = 0.6}
local FROID = {FREIN_PARC = 1}
local SOL = {FREIN_PARC = 1, PHARE_ROULAGE = 1, NOSE_STEER = 0.1}
local VOL = {LEVIER_TRAIN = 1, NOSE_STEER = 0.1}
function positions_depart(nom, depart)
	local c = COMMANDES[device_commands[nom]]
	if TOUJOURS[nom] then return TOUJOURS[nom] end
	if depart == 0 then return FROID[nom] or c.defaut end
	return (depart == 1 and SOL or VOL)[nom] or CHAUD[nom] or c.defaut
end
