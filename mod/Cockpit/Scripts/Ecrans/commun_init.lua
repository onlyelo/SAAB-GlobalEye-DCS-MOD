-- Réglage commun d'un écran. ECRAN (nom) et HUD (vrai pour le viseur) sont posés par le fichier init.lua de l'écran.
dofile(LockOn_Options.common_script_path.."devices_defs.lua")
indicator_type = HUD and indicator_types.COLLIMATOR or indicator_types.COMMON
purposes = {render_purpose.GENERAL}
if HUD then purposes = {render_purpose.HUD_ONLY_VIEW, render_purpose.GENERAL} end
local ici = LockOn_Options.script_path.."Ecrans/"..ECRAN.."/"
BASE = 1; ESSAI = 2
-- pages définitives ; les autres écrans montrent la page d'essai
local PAGES = {ECRAN_1 = "Ecrans/pfd.lua", ECRAN_2 = "Ecrans/eicas.lua", ECRAN_3 = "Ecrans/pfd.lua", ECRAN_4 = "Ecrans/navigation.lua", ECRAN_SECOURS = "Ecrans/secours.lua", VERRE_VISEUR = "Ecrans/vth.lua",
	AFF_PA_1 = "Ecrans/petits.lua", AFF_PA_2 = "Ecrans/petits.lua", AFF_PA_3 = "Ecrans/petits.lua", AFF_PA_4 = "Ecrans/petits.lua", AFF_RADIO_G = "Ecrans/petits.lua", AFF_RADIO_D = "Ecrans/petits.lua", ECRAN_LAT_G = "Ecrans/petits.lua", ECRAN_LAT_D = "Ecrans/petits.lua"}
page_subsets = {[BASE] = ici.."base.lua", [ESSAI] = PAGES[ECRAN] and LockOn_Options.script_path..PAGES[ECRAN] or ici.."essai.lua"}
pages = {{BASE, ESSAI}}
if ECRAN == "ECRAN_4" then page_subsets[3] = LockOn_Options.script_path.."Ecrans/systemes.lua" pages = {{BASE, ESSAI, 3}} end -- pages systèmes par-dessus la carte
init_pageID = 1
