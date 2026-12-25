-- Position de l'axe de l'avion dans le verre du viseur (milliradians, y vers le bas) : réglée en jeu sur le vrai horizon.
CALAGE_X, CALAGE_Y = 0, 0
-- Piste synthétique : gain des bouts de trait (unités du jeu par milliradian), réglé en jeu.
GAIN_TRAIT = 1 / 3000
-- Contour du verre (scripts/blender/221_vth_large.py), de -1 à 1, y vers le haut : rien n'est dessiné hors du verre arrondi.
CONTOUR_VTH = {{0.000, 1.000}, {-0.323, 0.998}, {-0.617, 0.979}, {-0.779, 0.887}, {-0.894, 0.680}, {-0.967, 0.365}, {-0.999, 0.000}, {-0.982, -0.299}, {-0.929, -0.557}, {-0.829, -0.747}, {-0.664, -0.866}, {-0.335, -0.974}, {0.000, -1.000}, {0.335, -0.974}, {0.664, -0.866}, {0.829, -0.747}, {0.929, -0.557}, {0.982, -0.299}, {0.999, 0.000}, {0.967, 0.365}, {0.894, 0.680}, {0.779, 0.887}, {0.617, 0.979}, {0.323, 0.998}}
