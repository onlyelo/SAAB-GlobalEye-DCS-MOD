-- Réglage commun d'un écran. ECRAN (nom) et HUD (vrai pour le viseur) sont posés par le fichier init.lua de l'écran.
dofile(LockOn_Options.common_script_path.."devices_defs.lua")
indicator_type = HUD and indicator_types.COLLIMATOR or indicator_types.COMMON
purposes = {render_purpose.GENERAL}
if HUD then purposes = {render_purpose.HUD_ONLY_VIEW, render_purpose.GENERAL} end
local ici = LockOn_Options.script_path.."Ecrans/"..ECRAN.."/"
BASE = 1; ESSAI = 2
-- Le jeu lit les pages d'un écran EN MÊME TEMPS : une seule page de dessin par écran, sinon elles se marchent dessus et DCS se fige.
-- Le jeu lit chaque fichier de page à part, sans rien garder des autres : chacun repose ECRAN et HUD lui-même.
page_subsets = {[BASE] = ici.."base.lua", [ESSAI] = ici.."page.lua"}
pages = {{BASE, ESSAI}}
init_pageID = 1
