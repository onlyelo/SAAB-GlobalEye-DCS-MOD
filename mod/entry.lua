-- GlobalEye français (base Global 6500) : déclaration du mod dans DCS.
local self_ID = "GlobalEye_FR"

declare_plugin(self_ID, {
	installed		= true,
	dirName			= current_mod_path,
	displayName		= _("GlobalEye France"),
	shortName		= "GlobalEye FR",
	fileMenuName	= _("GlobalEye France"),
	developerName	= "Lucty",
	version			= "0.1",
	state			= "installed",
	info			= _("Avion de guet aérien GlobalEye, version française. Essai : modèle de vol provisoire, un écran de navigation."),
	load_immediately = true,
	binaries		= {},
	InputProfiles	= {["GlobalEye_FR"] = current_mod_path .. "/Input"},
})

mount_vfs_model_path	(current_mod_path .. "/Shapes")
mount_vfs_model_path	(current_mod_path .. "/Cockpit/Shapes")
mount_vfs_texture_path	(current_mod_path .. "/Textures")
mount_vfs_liveries_path	(current_mod_path .. "/Liveries")

dofile(current_mod_path .. "/lumieres.lua")
dofile(current_mod_path .. "/GlobalEye_FR.lua")

dofile(current_mod_path .. "/Views.lua")
make_view_settings("GlobalEye_FR", ViewSettings, SnapViews)
make_flyable("GlobalEye_FR", current_mod_path .. "/Cockpit/Scripts/", nil, current_mod_path .. "/comm.lua") -- nil : modèle de vol simple du jeu

plugin_done()
