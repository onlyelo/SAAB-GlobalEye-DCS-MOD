-- Fichier généré par outils/generer_cockpit.mjs : ne pas modifier à la main.
dofile(LockOn_Options.script_path.."devices.lua")
dofile(LockOn_Options.common_script_path.."tools.lua")
layoutGeometry = {}
MainPanel = {"ccMainPanel", LockOn_Options.script_path.."mainpanel_init.lua", {}}
creators = {}
creators[devices["AIR"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/air.lua"}
creators[devices["ALARMES"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/alarmes.lua"}
creators[devices["CABINE"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/cabine.lua"}
creators[devices["CARBURANT"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/carburant.lua"}
creators[devices["COMMANDES_VOL"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/commandes_vol.lua"}
creators[devices["DEGIVRAGE"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/degivrage.lua"}
creators[devices["ECLAIRAGE"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/eclairage.lua"}
creators[devices["ECRANS"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/ecrans.lua"}
creators[devices["ELECTRIQUE"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/electrique.lua"}
creators[devices["FEU"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/feu.lua"}
creators[devices["FEUX_EXT"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/feux_ext.lua"}
creators[devices["HYDRAULIQUE"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/hydraulique.lua"}
creators[devices["MISSION"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/mission.lua"}
creators[devices["MOTEURS"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/moteurs.lua"}
creators[devices["NAVIGATION"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/navigation.lua"}
creators[devices["OPERATEURS"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/operateurs.lua"}
creators[devices["PILOTE_AUTO"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/pilote_auto.lua"}
creators[devices["RADIO"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/radio.lua"}
creators[devices["RESEAU"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/reseau.lua"}
creators[devices["TOUCHES"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/touches.lua"}
creators[devices["TRAIN"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/train.lua"}
-- Radios du jeu (réglées par Systems/radio.lua), coupées par RADIOS_DU_JEU = false
dofile(LockOn_Options.script_path.."Radios/reglages_radio.lua")
if RADIOS_DU_JEU then
	creators[devices["COM1"]] = {"avDefaultLuaRadio", LockOn_Options.script_path.."Radios/radio_1.lua", {devices["INTERCOM"], devices["ELEC_RADIO"]}}
	creators[devices["COM2"]] = {"avDefaultLuaRadio", LockOn_Options.script_path.."Radios/radio_2.lua", {devices["INTERCOM"], devices["ELEC_RADIO"]}}
	creators[devices["INTERCOM"]] = {"avIntercom", LockOn_Options.script_path.."Radios/interphone.lua", {devices["COM1"], devices["COM2"]}}
	creators[devices["ELEC_RADIO"]] = {"avSimpleElectricSystem", LockOn_Options.script_path.."Radios/courant.lua"}
end
-- Radar et écoute du jeu, coupés par CAPTEURS_DU_JEU = false
dofile(LockOn_Options.script_path.."reglages_capteurs.lua")
if CAPTEURS_DU_JEU and not SOURCE_D_ESSAI then
	creators[devices["RADAR_JEU"]] = {"avSimpleRadar", LockOn_Options.script_path.."Systems/capteurs_radar_jeu.lua"}
	creators[devices["ECOUTE_JEU"]] = {"avSimpleRWR", LockOn_Options.script_path.."Systems/capteurs_ecoute_jeu.lua"}
end
-- Contre-mesures : seule cette classe du jeu sait larguer
creators[devices["CONTRE_MESURES"]] = {"avSimpleWeaponSystem", LockOn_Options.script_path.."Systems/contre_mesures.lua"}
-- Boule optronique : le modèle suit la visée des postes arrière
creators[devices["BOULE"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/boule.lua"}
-- Vraie caméra du jeu, coupée par CAMERA_BOULE.native = false
dofile(LockOn_Options.script_path.."camera_boule.lua")
if CAMERA_BOULE.native then creators[devices["CAMERA_TOILE"]] = {"avLuaDevice", LockOn_Options.script_path.."Systems/camera_toile.lua"} end
indicators = {}
-- Le jeu écrit à l'envers les écrans posés à plus d'un demi-mètre à droite de l'axe : demi-tour (tour = 180) ; la VTH du copilote est posée depuis le repère du pilote, décalée de 1,06 m.
local function ecran(nom, tour, repere, droite)
	repere = repere or nom
	indicators[#indicators + 1] = {"ccIndicator", LockOn_Options.script_path.."Ecrans/"..nom.."/init.lua", nil,
		{{repere.."_CENTER", repere.."_DOWN", repere.."_RIGHT"}, {sx_l = 0, sy_l = 0, sz_l = droite or 0, sh_l = 0, sw_l = 0, rz_l = 0, rx_l = 0, ry_l = tour or 0}}}
end
-- Les écrans en attente de leur page gardent l'image fixe du modèle.
ecran("ECRAN_1") -- 0.307 x 0.23 m
ecran("ECRAN_2") -- 0.307 x 0.23 m
ecran("ECRAN_3") -- 0.307 x 0.23 m
ecran("ECRAN_4") -- 0.307 x 0.23 m
ecran("ECRAN_SECOURS") -- 0.058 x 0.058 m
ecran("ECRAN_LAT_G") -- 0.09 x 0.055 m
ecran("ECRAN_LAT_D", 180) -- 0.09 x 0.055 m
ecran("AFF_PA_1") -- 0.046 x 0.013 m
ecran("AFF_PA_2") -- 0.046 x 0.013 m
ecran("AFF_PA_3") -- 0.046 x 0.013 m
ecran("AFF_PA_4") -- 0.046 x 0.013 m
ecran("AFF_RADIO_G") -- 0.052 x 0.044 m
ecran("AFF_RADIO_D") -- 0.052 x 0.044 m
ecran("VERRE_VISEUR") -- 0.2422 x 0.162 m
ecran("ECRAN_TABLETTE_G") -- 0.236 x 0.174 m
ecran("ECRAN_TABLETTE_D", 180) -- 0.236 x 0.174 m
ecran("ECRAN_OP_1") -- 0.64 x 0.42 m
ecran("ECRAN_OP_2") -- 0.64 x 0.42 m
ecran("ECRAN_OP_3") -- 0.64 x 0.42 m
ecran("ECRAN_OP_4") -- 0.64 x 0.42 m
ecran("ECRAN_OP_5") -- 0.64 x 0.42 m
ecran("VERRE_VISEUR_D", 0, "VERRE_VISEUR", 1.06) -- 0.2422 x 0.162 m
ecran("AFF_OP_HAUT_1") -- 0.098 x 0.043 m
ecran("AFF_OP_HAUT_2") -- 0.098 x 0.043 m
ecran("AFF_OP_HAUT_3") -- 0.098 x 0.043 m
ecran("AFF_OP_HAUT_4") -- 0.098 x 0.043 m
ecran("AFF_OP_HAUT_5") -- 0.098 x 0.043 m
ecran("AFF_OP_CHRONO_1") -- 0.118 x 0.0329 m
ecran("AFF_OP_CHRONO_2") -- 0.118 x 0.0329 m
ecran("AFF_OP_CHRONO_3") -- 0.118 x 0.0329 m
ecran("AFF_OP_CHRONO_4") -- 0.118 x 0.0329 m
ecran("AFF_OP_CHRONO_5") -- 0.118 x 0.0329 m
ecran("AFF_OP_RADIO_1") -- 0.091 x 0.068 m
ecran("AFF_OP_RADIO_2") -- 0.091 x 0.068 m
ecran("AFF_OP_RADIO_3") -- 0.091 x 0.068 m
ecran("AFF_OP_RADIO_4") -- 0.091 x 0.068 m
ecran("AFF_OP_RADIO_5") -- 0.091 x 0.068 m
ecran("AFF_OP_INTER_1") -- 0.0728 x 0.068 m
ecran("AFF_OP_INTER_2") -- 0.0728 x 0.068 m
ecran("AFF_OP_INTER_3") -- 0.0728 x 0.068 m
ecran("AFF_OP_INTER_4") -- 0.0728 x 0.068 m
ecran("AFF_OP_INTER_5") -- 0.0728 x 0.068 m
-- Toile vide de la vraie caméra : aucun connecteur ; format 4:3 (demi-tailles ajoutées à 0,1) ; le jeu compte les images à partir de 1 : le numéro 3 est « mfd2 »
if CAMERA_BOULE.native then
	indicators[#indicators + 1] = {"ccIndicator", LockOn_Options.script_path.."Ecrans/TOILE_CAMERA/init.lua", nil, {{}, {sw = 0, sh = -0.025}, CAMERA_BOULE.toile + 1}}
end
dofile(LockOn_Options.common_script_path.."KNEEBOARD/declare_kneeboard_device.lua")
