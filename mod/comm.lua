-- Menu radio standard des avions du jeu.
local parameters = {fighter = false, radar = false, ECM = false, refueling = false}
return utils.verifyChunk(utils.loadfileIn('Scripts/UI/RadioCommandDialogPanel/Config/LockOnAirplane.lua', getfenv()))(parameters)
