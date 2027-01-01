-- GlobalEye français (base Global 6500) : déclaration du mod dans DCS.
local self_ID = "GlobalEye_FR"

declare_plugin(self_ID, {
	installed		= true,
	dirName			= current_mod_path,
	displayName		= _("SAAB GlobalEye"),
	shortName		= "SAAB GlobalEye",
	fileMenuName	= _("SAAB GlobalEye"),
	developerName	= "Lucty",
	version			= "0.5",
	state			= "installed",
	info			= _("Avion de guet aérien GlobalEye, version française. Modèle de vol et systèmes de bord, version d'essai."),
	load_immediately = true,
	Skins			= {{name = _("SAAB GlobalEye"), dir = "Skins/1"}}, -- icône et fond du menu principal
	binaries		= {"GlobalEyeFM"},
	InputProfiles	= {["GlobalEye_FR"] = current_mod_path .. "/Input", ["GlobalEye_FR_ARRIERE"] = current_mod_path .. "/InputArriere"}, -- avant ; postes arrière
})

mount_vfs_model_path	(current_mod_path .. "/Shapes")
mount_vfs_model_path	(current_mod_path .. "/Cockpit/Shapes")
mount_vfs_texture_path	(current_mod_path .. "/Textures")
mount_vfs_liveries_path	(current_mod_path .. "/Liveries")
mount_vfs_texture_path	(current_mod_path .. "/Skins/1/ME") -- image de chargement
if mount_vfs_sounds_path then mount_vfs_sounds_path(current_mod_path .. "/Sounds") else mount_vfs_sound_path(current_mod_path .. "/Sounds") end

dofile(current_mod_path .. "/lumieres.lua")
dofile(current_mod_path .. "/GlobalEye_FR.lua")

dofile(current_mod_path .. "/Views.lua")
make_view_settings("GlobalEye_FR", ViewSettings, SnapViews)
-- Modèle de vol : bin/GlobalEyeFM.dll (sources dans efm/). Centre de gravité et inerties à 26 t, sans carburant.
dofile(current_mod_path .. "/Suspension.lua")
local vol = {
	[1] = self_ID,
	[2] = "GlobalEyeFM",
	center_of_mass		= {-0.18, -0.15, 0.0},
	moment_of_inertia	= {5.5e5, 1.6e6, 1.15e6, 0},
	suspension			= suspension,
}
make_flyable("GlobalEye_FR", current_mod_path .. "/Cockpit/Scripts/", vol, current_mod_path .. "/comm.lua")

plugin_done()
