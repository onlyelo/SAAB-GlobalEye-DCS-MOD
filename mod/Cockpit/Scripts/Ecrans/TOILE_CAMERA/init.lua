-- Toile vide où la vraie caméra du jeu dessine son image (Systems/camera_toile.lua). Jamais montrée telle quelle : la page EO TURRET la lit sous le nom « mfd » suivi de CAMERA_BOULE.toile.
-- Son numéro et son format 4:3 sont donnés dans device_init.lua.
dofile(LockOn_Options.common_script_path.."devices_defs.lua")
indicator_type = indicator_types.COMMON
purposes = {render_purpose.BAKE}
render_target_always = true
page_subsets = {[1] = LockOn_Options.script_path.."Ecrans/TOILE_CAMERA/base.lua"}
pages = {{1}}
init_pageID = 1
