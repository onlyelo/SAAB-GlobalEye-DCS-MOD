-- Pages définitives ; les autres écrans montrent la page d'essai.
local PAGES = {ECRAN_1 = "Ecrans/pfd.lua", ECRAN_2 = "Ecrans/eicas.lua", ECRAN_3 = "Ecrans/pfd.lua", ECRAN_4 = "Ecrans/navigation.lua", ECRAN_SECOURS = "Ecrans/secours.lua", VERRE_VISEUR = "Ecrans/vth.lua",
	AFF_PA_1 = "Ecrans/petits.lua", AFF_PA_2 = "Ecrans/petits.lua", AFF_PA_3 = "Ecrans/petits.lua", AFF_PA_4 = "Ecrans/petits.lua", AFF_RADIO_G = "Ecrans/petits.lua", AFF_RADIO_D = "Ecrans/petits.lua", ECRAN_LAT_G = "Ecrans/petits.lua", ECRAN_LAT_D = "Ecrans/petits.lua"}
if ECRAN:find("^ECRAN_OP_") then PAGES[ECRAN] = "Ecrans/operateur.lua" elseif ECRAN:find("^AFF_OP_") then PAGES[ECRAN] = "Ecrans/operateur_petits.lua" end
-- une vue : un fichier dessiné seulement quand VUE_<écran> vaut k (réversions, Systems/ecrans.lua) ; n distingue les noms des pièces
local function vue(k, fichier, n) VUE = {"VUE_"..ECRAN, k - 0.5, k + 0.5, n = n} dofile(LockOn_Options.script_path..fichier) VUE = nil end
if ECRAN == "ECRAN_1" or ECRAN == "ECRAN_3" then
	vue(0, "Ecrans/pfd.lua", 0) vue(1, "Ecrans/eicas.lua", 1) vue(2, "Ecrans/navigation.lua", 2)
elseif ECRAN == "ECRAN_4" then
	vue(0, "Ecrans/navigation.lua", 0) vue(0, "Ecrans/operateur.lua", 3) vue(0, "Ecrans/systemes.lua", 1) -- pages systèmes par-dessus la carte
	vue(1, "Ecrans/pfd.lua", 2)
else dofile(LockOn_Options.script_path..(PAGES[ECRAN] or "Ecrans/commun_essai.lua")) end
