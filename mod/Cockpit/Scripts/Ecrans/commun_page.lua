-- Pages définitives ; les autres écrans montrent la page d'essai.
local PAGES = {ECRAN_1 = "Ecrans/pfd.lua", ECRAN_2 = "Ecrans/eicas.lua", ECRAN_3 = "Ecrans/pfd.lua", ECRAN_4 = "Ecrans/navigation.lua", ECRAN_SECOURS = "Ecrans/secours.lua", VERRE_VISEUR = "Ecrans/vth.lua",
	AFF_PA_1 = "Ecrans/petits.lua", AFF_PA_2 = "Ecrans/petits.lua", AFF_PA_3 = "Ecrans/petits.lua", AFF_PA_4 = "Ecrans/petits.lua", AFF_RADIO_G = "Ecrans/petits.lua", AFF_RADIO_D = "Ecrans/petits.lua", ECRAN_LAT_G = "Ecrans/petits.lua", ECRAN_LAT_D = "Ecrans/petits.lua"}
if ECRAN:find("^ECRAN_OP_") then PAGES[ECRAN] = "Ecrans/operateur.lua" end
dofile(LockOn_Options.script_path..(PAGES[ECRAN] or "Ecrans/commun_essai.lua"))
if ECRAN == "ECRAN_4" then dofile(LockOn_Options.script_path.."Ecrans/systemes.lua") end -- pages systèmes par-dessus la carte
