# Les cadrages. x vers l'avant de l'avion, y vers la gauche, z vers le haut.
SORTI = {0: 1, 3: 1, 5: 1, 1: .72, 4: .72, 6: .72}
JOUR = dict(halo=0.12, seuil_halo=6.0)
def eteindre_feux():
    for n in ('GE_FEU_ROUGE', 'GE_FEU_VERT', 'GE_FEU_BLANC', 'GE_ANTICOLLISION', 'GE_ECLAT', 'GE_FORMATION', 'GE_PHARE'): emission(n, 0)

def v01_parking_aube():
    """Parking, soleil bas, trois quarts avant au ras du sol."""
    pose(SORTI); textures('tout'); antennes(); lampes(); eteindre_feux(); z = sol_avion()
    b = ((0.62, 0.46, 0.36), 5200)
    ciel(5.5, 62, force=0.10, poussiere=2.2, nuages=0.9, graine=3)
    beton(z, brum=b); campagne(z, b); collines(z, b)
    camera((29.5, 13.5, z + 1.15), (3.4, 0.9, 0.75), 43, 5.6, (11, 1.4, 0))
    rendre(expo=0.15, blanc=5300, **JOUR)

def v02_mer_de_nuages():
    pose({}); textures('tout'); antennes(); lampes(); emission('GE_PHARE', 0); emission('GE_FORMATION', 0)
    incliner(roulis=-9, tangage=2.5)
    ciel(6.5, 128, force=0.10, poussiere=1.2, alt=3000, nuages=0.7, graine=1)
    mer_de_nuages(-1500, -330, couvre=0.55, dens=0.022, graine=2, bord=0.5)
    camera((38, 27, 7.5), (-0.6, 2.6, 1.6), 52)
    rendre(expo=0.05, vol=4, ech=160, blanc=5400, **JOUR)

def v03_mer():
    pose({11: .25, 12: -.25}); textures('tout'); antennes(); lampes(); emission('GE_PHARE', 0); emission('GE_FORMATION', 0)
    incliner(roulis=-24, tangage=2, cap=0)
    b = ((0.40, 0.55, 0.70), 16000)
    ciel(35, -112, force=0.10, nuages=0.8, graine=7)
    mer(-750, b, 1.7)
    camera((17, 28, 27), (-1.0, 0.8, 0.2), 34)
    rendre(expo=-0.6, **JOUR)

def v04_nuit_pluie():
    pose(SORTI | {38: 0}); textures('tout'); antennes(); z = sol_avion()
    lampes(NAV=6, BALISE=1.1, ROULAGE=.35, TRAIN=.18, CABINE=7, DOME=5, BANDEAU=5, CONSOLES=5, DERIVE=5, AILE=.5, ECLATS=0)
    b = ((0.010, 0.013, 0.022), 900)
    ciel(-7, 170, force=0.55, nuages=0.0)
    beton(z, mouille=1.0, brum=b); campagne(z, b); collines(z, b); aeroport(z, b, nuit=True, y=72)
    surface('CONTRE', (-30, 30, 16), (0, 0, 0), 8, 3, 12000, (1, .80, .56)); surface('FROID', (40, -34, 18), (4, 0, 0), 9, 4, 11000, (.62, .78, 1))
    camera((26, -17.5, z + 1.05), (3.2, 0.2, 0.75), 42, 4.0, (11, -1.4, 0))
    rendre(expo=0.7, halo=0.4, seuil_halo=1.6)

def v05_decollage():
    pose({0: .55, 3: .7, 5: .7, 9: .45, 10: .45, 13: 1, 14: 1, 15: -.35, 16: -.35}); textures('tout'); antennes(); lampes(NAV=3, DERIVE=0); emission('GE_FORMATION', 0)
    incliner(roulis=0, tangage=11)
    z = -9.0; b = ((0.60, 0.44, 0.36), 6000)
    ciel(4.0, 28, force=0.11, poussiere=2.0, nuages=0.9, graine=5)
    beton(z, brum=b, lignes=False); campagne(z, b, 3); collines(z, b, graine=2)
    camera((-36, 21, -6.6), (-1.2, 0.4, 0.2), 45)
    rendre(expo=0.25, blanc=5300, halo=0.2, seuil_halo=5)

def v06_poste():
    pose({}); lampes(DOME=.6, LISEUSE_G=.5, LISEUSE_D=.5, BANDEAU=4, SOL_G=3, SOL_D=3)
    emission('INT_GRAVURE', .7)
    ciel(3.0, 12, force=0.05, poussiere=1.6, alt=3000, nuages=0.8, graine=2)
    mer_de_nuages(-1500, -300, couvre=0.6, dens=0.02, graine=4)
    camera((10.40, 0.0, 0.66), (12.2, 0.0, 0.27), 19)
    rendre(expo=0.7, vol=2, ech=256, blanc=5600, halo=0.15, seuil_halo=3)

def v07_consoles():
    pose({}); lampes(CONSOLES=2.2, CABINE=.22, LISEUSE_G=0)
    ciel(-8, 0, force=0.3)
    camera((5.22, -0.36, 0.52), (1.7, 0.52, 0.02), 21)
    rendre(expo=0.8, ech=1024, halo=0.2, seuil_halo=2)

def v08_moteur():
    pose(SORTI | {1700: .1, 1701: .1}); textures('tout'); antennes(); lampes(); eteindre_feux(); z = sol_avion()
    b = ((0.62, 0.46, 0.36), 5200)
    ciel(7, 75, force=0.10, poussiere=2.0, nuages=0.9, graine=3)
    beton(z, brum=b); campagne(z, b); collines(z, b)
    camera((4.6, 9.6, 1.7), (-6.4, 1.5, 1.45), 62, 3.2, (-3.6, 3.0, 0.6))
    rendre(expo=0.1, blanc=5300, **JOUR)

def v09_nez():
    pose(SORTI | {1702: .25, 1703: .3}); textures('tout'); antennes(); lampes(); eteindre_feux(); z = sol_avion()
    b = ((0.50, 0.58, 0.68), 6000)
    ciel(24, 48, force=0.10, nuages=1.0, graine=9)
    beton(z, brum=b); campagne(z, b); collines(z, b)
    camera((18.6, 4.6, z + 0.75), (10.9, 0.15, -0.78), 36, 2.8, (12.3, 0.5, -1.3))
    rendre(expo=-0.5, **JOUR)

def v10_face():
    """Face a l'avion au teleobjectif, crepuscule, phares allumes."""
    pose(SORTI | {9: .3, 10: .3}); textures('tout'); antennes(); z = sol_avion()
    lampes(NAV=8, BALISE=1.2, ROULAGE=.04, TRAIN=.02, ATTERRISSAGE=.008, DERIVE=4, CABINE=2, DOME=.5)
    emission('GE_PHARE', 60); b = ((0.095, 0.050, 0.045), 4500)
    ciel(-1.2, 176, force=0.30, poussiere=1.6, nuages=1.0, graine=6)
    beton(z, mouille=.55, brum=b); campagne(z, b, 6); collines(z, b, graine=6)
    camera((105, 2.2, z + 1.5), (0, 0, 1.15), 125, 5.6, (12, 0, 0))
    rendre(expo=0.9, halo=0.6, seuil_halo=2.5)

VUES = {n: f for n, f in globals().items() if n[:1] == 'v' and n[1:3].isdigit()}
