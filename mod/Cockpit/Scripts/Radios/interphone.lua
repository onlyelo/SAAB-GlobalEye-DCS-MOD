-- Interphone du jeu (avIntercom) : relie les deux radios au menu radio de DCS. Le choix du poste d'émission vient de Systems/radio.lua.
dofile(LockOn_Options.script_path.."devices.lua")
GUI = {}
function post_initialize()
	local moi = GetSelf()
	pcall(function() moi:set_communicator(devices["COM1"]) end)
	pcall(function() moi:make_setup_for_communicator() end)
end
function SetCommand() end
function update() end
need_to_be_closed = false
