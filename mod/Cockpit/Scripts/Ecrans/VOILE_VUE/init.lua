-- Voile devant les yeux du joueur (G, manque d'oxygène) : dessiné sur la vue elle-même, seulement dans le poste. Calcul : Systems/vue.lua ; force : reglages_vue.lua.
dofile(LockOn_Options.common_script_path.."devices_defs.lua")
indicator_type = indicator_types.COMMON
purposes = {render_purpose.SCREENSPACE_INSIDE_COCKPIT}
page_subsets = {[1] = LockOn_Options.script_path.."Ecrans/VOILE_VUE/page.lua"}
pages = {{1}}
init_pageID = 1
