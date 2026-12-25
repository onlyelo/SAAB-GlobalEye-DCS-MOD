-- Réglage commun d'un écran. ECRAN (nom) et HUD (vrai pour le viseur) sont posés par le fichier init.lua de l'écran.
dofile(LockOn_Options.common_script_path.."devices_defs.lua")
indicator_type = HUD and indicator_types.COLLIMATOR or indicator_types.COMMON
purposes = {render_purpose.GENERAL}
if HUD then purposes = {render_purpose.HUD_ONLY_VIEW, render_purpose.GENERAL} end
local ici = LockOn_Options.script_path.."Ecrans/"..ECRAN.."/"
BASE = 1; ESSAI = 2
-- pages définitives ; les autres écrans montrent la page d'essai
local PAGES = {ECRAN_4 = "Ecrans/navigation.lua"}
page_subsets = {[BASE] = ici.."base.lua", [ESSAI] = PAGES[ECRAN] and LockOn_Options.script_path..PAGES[ECRAN] or ici.."essai.lua"}
pages = {{BASE, ESSAI}}
init_pageID = 1
