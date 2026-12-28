-- Types de commandes du poste GlobalEye. Clic gauche = position suivante, clic droit = précédente, molette = réglage.
dofile(LockOn_Options.common_script_path.."clickable_common.lua")
cursor_mode = { CUMODE_CLICKABLE = 0, CUMODE_CLICKABLE_AND_CAMERA = 1, CUMODE_CAMERA = 2 }
clickable_mode_initial_status = cursor_mode.CUMODE_CLICKABLE
arm_length = 5 -- portée des clics, en mètres : à la valeur du jeu, les bords des consoles des opérateurs (1,02 m de l'œil) ne répondaient pas
use_pointer_name = true
local VITESSE = 16

-- Poussoir à impulsion : 1 tant qu'il est tenu, puis 0.
function bouton(bulle, dev, cmd, arg)
	return { class = {class_type.BTN}, hint = bulle, device = dev, action = {cmd}, stop_action = {cmd},
		arg = {arg}, arg_value = {1}, arg_lim = {{0, 1}}, use_release_message = {true}, use_OBB = true }
end
-- Poussoir maintenu, bascule à 2 positions, cache de sécurité : un clic sur deux.
function deux_positions(bulle, dev, cmd, arg, vitesse)
	local v = vitesse or VITESSE
	return { class = {class_type.TUMB, class_type.TUMB}, hint = bulle, device = dev, action = {cmd, cmd},
		arg = {arg, arg}, arg_value = {1, -1}, arg_lim = {{0, 1}, {0, 1}}, updatable = true, use_OBB = true,
		animated = {true, true}, animation_speed = {v, v} }
end
-- Crans : s'arrête sur chaque position et bute aux deux bouts (cycle = false).
function crans(bulle, dev, cmd, arg, mini, maxi, pas, vitesse)
	local v = vitesse or VITESSE
	return { class = {class_type.TUMB, class_type.TUMB}, hint = bulle, device = dev, action = {cmd, cmd},
		arg = {arg, arg}, arg_value = {pas, -pas}, arg_lim = {{mini, maxi}, {mini, maxi}}, updatable = true, use_OBB = true,
		cycle = false, animated = {true, true}, animation_speed = {v, v} }
end
-- 3 positions à rappel : revient seul au centre dès qu'on lâche.
function rappel_centre(bulle, dev, cmd, arg)
	return { class = {class_type.BTN, class_type.BTN}, hint = bulle, device = dev, action = {cmd, cmd}, stop_action = {cmd, cmd},
		arg = {arg, arg}, arg_value = {1, -1}, arg_lim = {{0, 1}, {-1, 0}}, updatable = true, use_OBB = true,
		use_release_message = {true, true}, animated = {true, true}, animation_speed = {VITESSE, VITESSE} }
end
-- ARRET / MARCHE / DEMARRAGE : clic gauche = démarrage, puis retour sur MARCHE ; clic droit = ARRET, et y reste (deux poussoirs : rien n'alterne).
function rappel_haut(bulle, dev, cmd, arg)
	return { class = {class_type.BTN, class_type.BTN}, hint = bulle, device = dev, action = {cmd, cmd}, stop_action = {cmd, nil},
		arg = {arg, arg}, arg_value = {1, -1}, stop_value = {0, -1}, arg_lim = {{-1, 1}, {-1, 1}}, updatable = true, use_OBB = true,
		use_release_message = {true, false}, animated = {true, true}, animation_speed = {VITESSE, VITESSE} }
end
-- Molette ou levier continu, avec butées.
function axe(bulle, dev, cmd, arg, mini, maxi)
	return { class = {class_type.LEV}, hint = bulle, device = dev, action = {cmd}, arg = {arg}, arg_value = {1},
		arg_lim = {{mini, maxi}}, updatable = true, use_OBB = true, gain = {0.1}, relative = {false} }
end
-- Molette sans fin (envoie des écarts) avec poussoir au centre sur un second argument.
function molette(bulle, dev, cmd, cmd_appui, arg, arg_appui)
	return { class = {class_type.BTN, class_type.LEV}, hint = bulle, device = dev, action = {cmd_appui, cmd}, stop_action = {cmd_appui, nil},
		arg = {arg_appui, arg}, arg_value = {1, 0.05}, arg_lim = {{0, 1}, {0, 1}}, updatable = true, use_OBB = true,
		use_release_message = {true, false}, gain = {1.0, 0.1}, relative = {false, true}, cycle = true }
end
-- Molette sans fin qui ne s'enfonce pas (vitesse verticale du pilote automatique).
function molette_seule(bulle, dev, cmd, arg)
	return { class = {class_type.LEV}, hint = bulle, device = dev, action = {cmd}, arg = {arg}, arg_value = {0.05}, arg_lim = {{0, 1}},
		updatable = true, use_OBB = true, gain = {0.1}, relative = {true}, cycle = true }
end
