-- Fichier fabriqué par outils/vth/police.mjs : ne pas modifier à la main.
-- resolution et size sont l'échelle des lettres (64 unités par case), pas la taille de l'image (1024 points) : plus de finesse sans changer la taille à l'écran.
local chars = {}
for k, c in ipairs({48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 32, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 46, 44, 58, 45, 43, 47, 37, 40, 41, 60, 62, 61, 42, 39, 95, 97, 104}) do chars[k] = {c, 31, 64} end
return {texture = LockOn_Options.script_path.."../Textures/police_vth2.dds", size = {8, 8}, resolution = {512, 512}, default = {31, 64}, chars = chars}
