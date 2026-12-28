# Planches de la notice (lu par notice_plans.py). Zones du plafond en pixels d'un plan de 1100 x 1524, du pylone en pixels d'un plan de 1300 x 1887 decale de 73.
pf = lambda *z: [z[0] / 1100, z[1] / 1524, z[2] / 1100, z[3] / 1524]
py = lambda *z: [z[0] / 1300, (z[1] + 73) / 1887, z[2] / 1300, (z[3] + 73) / 1887]
def pb(*N, plan='bandeau', m=(40, 90, 40, 40)): im = P[plan][0]; b = boite(plan, N); return [(b[0] - m[0]) / im.width, (b[1] - m[1]) / im.height, (b[2] + m[2]) / im.width, (b[3] + m[3]) / im.height]
L = 780
ELEC, HYD, APU, FUEL, FEUX, GIVRE, PB = pf(90, 1163, 323, 1346), pf(90, 1100, 323, 1165), pf(321, 1267, 552, 1346), pf(321, 981, 552, 1183), pf(779, 1171, 1010, 1288), pf(550, 1200, 780, 1346), pf(779, 1094, 1010, 1172)
K = (10, 40, 10, 12); T = (12, 44, 40, 14); R = (55, 70, 55, 8)
planche('p1_courant', [[
    vignette('plafond', ELEC, L, [(1, 'BATT_MASTER', (30, 44, 44, 14)), (4, 'GENERATEUR_APU', K)], 'ELECTRICAL', 'Plafond, n° 1'),
    vignette('plafond', FEUX, L, [(2, ('FEU_NAV', 'FEU_BALISE'), T)], 'EXTERNAL LIGHTS', 'Plafond, n° 13'),
    vignette('plafond', HYD, L, [(5, tuple('POMPE_HYD_' + n for n in ('1B', '3A', '3B', '2B')), (14, 34, 40, 12))], 'HYDRAULIC', 'Plafond, n° 2')], [
    vignette('plafond', APU, L, [(3, 'APU_MARCHE', (70, 60, 90, 8))], 'APU', 'Plafond, n° 4'),
    vignette('plafond', FUEL, L, [(5, 'POMPE_CARB_G', K), (5, 'POMPE_CARB_D', K)], 'FUEL', 'Plafond, n° 6')]])
planche('p2_moteurs', [[vignette('pylone', py(596, 424, 810, 530), 1100, [(6, 'MOTEUR_D_MARCHE', (8, 30, 40, 14)), (9, 'MOTEUR_G_MARCHE', (8, 30, 40, 14))], 'ENGINE RUN', 'Pylône G, sous les manettes de gaz')]], 1100)
planche('p3_fin', [[
    vignette('plafond', ELEC, L, [(10, tuple(f'GENERATEUR_{i}' for i in (1, 2, 3, 4)), K)] + [(11, 'GENERATEUR_APU', K)], 'ELECTRICAL', 'Plafond, n° 1'),
    vignette('train', pb('NOSE_STEER', 'ALARME_TRAIN_MUTE', 'FREINS_SURCHAUFFE', plan='train', m=(110, 130, 60, 110)), L, [(13, 'NOSE_STEER', (60, 90, 80, 60))], 'GEAR AND BRAKES', 'Planche, à droite de l’écran moteurs')], [
    vignette('plafond', APU, L, [(11, 'APU_MARCHE', (70, 60, 90, 8))], 'APU', 'Plafond, n° 4'),
    vignette('plafond', PB, L, [(12, ('DEGIVRAGE_PB_G', 'DEGIVRAGE_PB_D'), (60, 44, 20, 8))], 'WINDSHIELD HEAT', 'Plafond, n° 14'),
    vignette('bandeau', pb('PA_AP', 'PA_YD', 'PA_NAV', 'PA_ALT_HOLD', 'PA_EDM_CACHE'), L, [(14, 'PA_YD', (10, 10, 10, 10))], 'BANDEAU', 'Sous le pare-brise, au centre'),
    vignette('pylone', py(495, 560, 810, 868), L, [(15, 'LEVIER_VOLETS', (10, 10, 10, 290))], 'FLAPS', 'Pylône I, à droite du frein de parc')]])
planche('p4_roulage', [[
    vignette('plafond', FEUX, L, [(1, 'PHARE_ROULAGE', (45, 42, 60, 14)), (1, 'FEU_ECLAT', (12, 34, 36, 4))], 'EXTERNAL LIGHTS', 'Plafond, n° 13'),
    vignette('bandeau', pb('PA_ALT', 'PA_ALT_HOLD', 'PA_VS_MOLETTE'), L, [(4, 'PA_ALT', (10, 40, 10, 10))], 'BANDEAU', 'Sous le pare-brise, à droite')], [
    vignette('pylone', py(495, 560, 810, 912), L, [(2, 'FREIN_PARC', (10, 10, 10, 10))], 'PARK / EMER BRAKE', 'Pylône H, au milieu')]])
MISSION = ('SERVITUDE_MISSION', 'REFROIDISSEMENT_MISSION', 'RADAR_MISSION', 'OPTRONIQUE_MISSION', 'LIAISON_16', 'AUTOPROTECTION')
planche('p5_mission', [[vignette('pylone', py(493, 1316, 808, 1436), 1100, [(16, MISSION[:2], (6, 6, 6, 6)), (17, MISSION[2:], (6, 6, 6, 6))], 'MISSION SYSTEMS', 'Pylône N, tout à l’arrière')]], 1100)
planche('e1_ecrans', [[vignette('pylone', py(175, 1316, 490, 1684), L, [], 'SYSTEM PAGES', 'Pylône M : à l’arrière à gauche, un bouton par page')], [vignette('pylone', py(175, 168, 490, 498), L, [(1, 'CURSEUR_G_MENU', (8, 8, 8, 8)), (2, 'CURSEUR_G_ECRAN', (8, 8, 8, 8)), (3, 'CURSEUR_G_VALIDE', (14, 24, 14, 10)), (4, 'CURSEUR_G_RETOUR', (8, 8, 8, 8))], 'CURSEUR (gauche)', 'Pylône B')]])
plan('plan_plafond', 'plafond', pf(55, 510, 1045, 1524), [(n, x / 1100, y / 1524) for n, x, y in ((2, 112, 1136), (1, 183, 1205), (2, 200, 1066), (3, 112, 966), (4, 344, 1290), (5, 338, 1255), (6, 338, 990), (7, 344, 930), (8, 344, 818), (9, 581, 1307), (10, 573, 905), (11, 569, 802), (12, 984, 1312), (13, 796, 1179), (14, 984, 1116), (15, 795, 1020), (16, 550, 740))])
plan('plan_pylone', 'pylone', py(100, -73, 1200, 1700), [(n, x / 1300, (y + 73) / 1887) for n, x, y in (('A', 200, -45), ('B', 200, 300), ('C', 148, 570), ('D', 148, 760), ('E', 148, 950), ('F', 700, 70), ('G', 770, 515), ('H', 512, 590), ('I', 769, 592), ('J', 640, 1052), ('K', 1152, 860), ('L', 470, 1285), ('M', 148, 1450), ('N', 650, 1668), ('O', 1152, 1450), ('A', 1100, -45), ('B', 1100, 300), ('C', 1152, 570))])
def bloc(nom, plan, z, large=1200): im = P[plan][0]; v = im.crop((round(z[0] * im.width), round(z[1] * im.height), round(z[2] * im.width), round(z[3] * im.height))); v.resize((large, round(v.height * large / v.width)), Image.LANCZOS).save(SORT + 'blocs/' + nom + '.jpg', quality=90)
bloc('bandeau_centre', 'bandeau', pb('PA_FD1', 'PA_FD2', 'PA_SPD', 'PA_VS_MOLETTE', m=(20, 118, 20, 8)), 1500)
bloc('feux_ext', 'plafond', FEUX); bloc('tirettes_feu', 'plafond', pf(337, 594, 764, 766)); bloc('contre_mesures', 'pylone', py(493, 1434, 808, 1580)); bloc('trappe_secours', 'pylone', py(438, 1080, 864, 1312))
bloc('sel_apu', 'plafond', APU); bloc('clavier_fms', 'pylone', py(175, -73, 490, 166), 1300)
