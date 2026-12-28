"""Bandeau sous la casquette (panneau du pilote automatique). Places relevees sur les images B09 et C02 redressees ; hauteur ramenee de 100 a 94 mm pour ne pas masquer le haut des ecrans."""
from .pieces import *
CB = Cadre((11.862, 0, .328), 12); KY = .94
L, H = 345., 94.
def X(x): return x - L / 2                       # mesures prises depuis le bord gauche du panneau
def Y(y): return H / 2 - y * KY                  # et depuis le haut, sur 100
def centre():
    f = Feuille('PL_BANDEAU_C', 4096, 2048, 11); r = f.place(L, H); T = []; TW, TH = 13.4, 11
    fixe = Maille(); face = lambda t, w=TW, h=TH, **k: face_touche(f, w - 2.4, h - 2.4, t, **k)
    def cle(nom, x, y, t, w=TW, h=TH, **P):
        T.append(trou_touche(X(x), Y(y), w, h)); return commande(nom, touche(w, h, face(t, w, h), f.nom), CB, X(x), Y(y), saillie=3, **P)
    def pastille(nom, lampe, x, y):
        T.append(cercle(1.5, 14, X(x), Y(y))); led(nom, lampe, CB, X(x), Y(y), z=-.5)
    # afficheurs
    for n, x, t in ((1, 43, 'IAS'), (2, 113.5, 'HDG'), (4, 224, 'ALT'), (3, 297.5, 'V/S')):
        x = X(x); y = Y(19.5); T.append(rr(53, 15, .8, 3, x, y)); cadre_afficheur(fixe, x, y); ecran(f'AFF_PA_{n}', CB, x, y, 52, 14.2, -1.2)
    for x in (78.5, 148.5, 189, 260.5): r.trait([(X(x), Y(29)), (X(x), Y(89.5))], .5)
    # vitesse
    x, y = X(46.5), Y(53); r.texte(x, Y(32.8), 'SPD', 4.1); r.texte(x - 11.5, Y(37.3), 'FMS', 4.1, 'd'); r.texte(x + 11.5, Y(37.3), 'MAN', 4.1, 'g')
    r.trait([(x - 10.6, Y(37.3)), (x - 4.6, Y(37.3)), (x - 3.2, Y(39.5))]).trait([(x + 10.6, Y(37.3)), (x + 4.6, Y(37.3)), (x + 3.2, Y(39.5))]).arc(x, y, 18.6, -35, 35)
    commande('PA_SPD_MAN', embase_ronde(16.6, 13), CB, x, y, saillie=7, taille=15, typ='SELECTEUR', genre='SEL', deg=-34., cles=[0., -.5, .1, .5], vmin=0., vmax=.1, pas=.1, noms='FMS|MAN', defaut=.1, titre='PA vitesse FMS / manuelle', lampe=None)
    c = f.place(18, 18, genre='rond').arrondi(0, 0, 5.6, 90, 'PUSH', 2.5).arrondi(0, 0, 5.6, -90, 'IAS/MACH', 2.5, dedans=True)
    commande('PA_SPD', bouton_rond(11.2, 27, c, f.nom, z0=12.6), CB, x, y, saillie=24, taille=11)
    cle('PA_FD1', 18.5, 85.6, "FD", voyant=1)
    # cap et navigation
    for nom, t, yy, dy in (('PA_HDG_SEL', 'HDG', 46.8, 36), ('PA_NAV', 'NAV', 67.2, 57), ('PA_APPR', 'APPR', 88, 77.6)): cle(nom, 92, yy, t, voyant=1); pastille(nom, f_lampe(nom), 92, dy)
    cle('PA_BC', 115.5, 88, 'B/C', arg=9200, titre='PA route inverse (sans effet)', systeme='PILOTE_AUTO', lampe=9250, voyant=1); pastille('PA_BC', 9250, 115.5, 77.6)
    cle('PA_BANK', 137.5, 88, '1/2\nBANK', w=14.4, h=11.4, voyant=1); pastille('PA_BANK', f_lampe('PA_BANK'), 137.5, 77.6)
    x, y = X(127), Y(53); r.texte(x, Y(32.6), 'HDG', 4.1).arc(x, y, 17.2, 138, 222).arc(x, y, 17.2, -30, 30)
    c = f.place(20, 20, genre='rond').arrondi(0, 0, 6.6, 90, 'PUSH', 2.6).arrondi(0, 0, 6.6, -90, 'SYNC', 2.6, dedans=True)
    commande('PA_HDG', bouton_rond(11.8, 20, c, f.nom, dents=12, creux=1.0, jupe=13.4), CB, x, y, saillie=17, taille=13)
    # engagement
    for nom, t, yy in (('PA_AP', 'AP', 19), ('PA_YD', 'YD', 41)):
        cle(nom, 168.5, yy, t, voyant=1)
        for s, d in (('G', -14.2), ('D', 14.2)): pastille(f'{nom}_{s}', f_lampe(nom), 168.5 + d, yy)
    cle('PA_CPL', 168.5, 62.6, 'CPL', arg=9201, titre='PA couplage pilote / copilote (sans effet)', systeme='PILOTE_AUTO', lampe=9251, voyant=1)
    for s, d, a in (('G', -14.6, 9251), ('D', 14.6, 9252)):
        m = Maille(); k = -1 if s == 'G' else 1; P = [(k * 2.4, 0), (-k * 1.7, 2.5), (-k * 1.7, -2.5)]; P = P if aire(P) > 0 else P[::-1]; I = m.anneaux([(P, -.8), (P, .15), (rentre(P, .3), .35)], 'INT_VERT'); m.bouche(I[-1], 'INT_VERT'); led('PA_CPL_' + s, a, CB, X(168.5 + d), Y(62.6), m=m); T.append(rentre([(X(168.5 + d) + p[0], Y(62.6) + p[1]) for p in P], -.35))
    cle('PA_EDM', 168.5, 88.4, 'EDM', w=12.6, h=10.6, arg=9202, titre='PA descente de secours (sans effet)', systeme='PILOTE_AUTO', cache='CK_PA_EDM_CACHE')
    g = cache_rouge(20.5, 23.5); yc = Y(88.4) + 14.3
    commande('PA_EDM_CACHE', g, CB, X(168.5), yc, saillie=4, taille=7, axe=(1, 0, 0), arg=9203, titre='Cache EDM', typ='CACHE', genre='CACHE', systeme='PILOTE_AUTO', deg=-125., vmin=0., vmax=1., pas=1.); D.objects['PTR_PA_EDM_CACHE'].location = CB.v(0, -21.5, 4)
    fixe.boite(25, 3.4, 0, 2.2, 'INT_NOIR', X(168.5), yc, .6)
    # altitude
    for nom, t, yy, dy in (('PA_FLC', 'FLC', 46.8, 36), ('PA_ALT_HOLD', 'ALT', 67.2, 57), ('PA_VNAV', 'VNAV', 88, 77.6)): cle(nom, 202.5, yy, t, voyant=1); pastille(nom, f_lampe(nom), 202.5, dy)
    x, y = X(236), Y(53); r.texte(x, Y(31.6), 'ALT', 4.1); r.texte(x - 11.5, Y(36.8), 'FT', 4.1, 'd'); r.texte(x + 11.5, Y(36.8), 'M', 4.1, 'g')
    r.trait([(x - 10.6, Y(36.8)), (x - 4.6, Y(36.8)), (x - 3.2, Y(39.3))]).trait([(x + 10.6, Y(36.8)), (x + 4.6, Y(36.8)), (x + 3.2, Y(39.3))])
    commande('PA_ALT_UNITE', embase_ronde(16.8, 15), CB, x, y, saillie=7, taille=15, arg=9204, titre='PA altitude en pieds ou en metres (sans effet)', systeme='PILOTE_AUTO', typ='SELECTEUR', genre='SEL', deg=-34., cles=[0., -.5, .1, .5], vmin=0., vmax=.1, pas=.1, noms='FT|M')
    c = f.place(18, 18, genre='rond').arrondi(0, 0, 5.8, 90, 'PUSH', 2.6).arrondi(0, 0, 5.8, -90, 'FINE', 2.6, dedans=True)
    commande('PA_ALT', bouton_rond(11.6, 32, c, f.nom, z0=14.6), CB, x, y, saillie=28, taille=11)
    # vitesse verticale
    cle('PA_VS', 273, 45.8, 'VS', voyant=1); pastille('PA_VS', f_lampe('PA_VS'), 273, 34.5)
    x, y = X(296.5), Y(71); T.append(rr(10, 43, .8, 3, x, y)); r.texte(x, Y(44), 'DN', 4.1).texte(x, Y(97.2), 'UP', 4.1); r.trait([(x - 5, Y(46.7)), (x + 5, Y(46.7))], .4)
    r.arc(x + 14, y, 25.5, 146, 214, .5).arc(x - 14, y, 25.5, -34, 34, .5)
    commande('PA_VS_MOLETTE', molette_pouce(26, 8.4), CB, x, y, z=-15, saillie=22, taille=9, axe=(1, 0, 0), arg=9205, titre='PA molette de vitesse verticale', systeme='PILOTE_AUTO', typ='MOLETTE_P', genre='ROT', deg=360., vmin=0., vmax=1., pas=.05)
    for s in (-1, 1): fixe.anneaux([(rr(10, 43, .8, 3, x, y), -.3), (rr(10, 43, .8, 3, x, y), -22)], 'INT_NOIR') if s > 0 else None
    # luminosite et directeur droit
    x, y = X(322), Y(45); r.arc(x, y, 6.9, 20, 230, .5).texte(x + 5.2, Y(36), 'BRT', 3.7, 'g')
    commande('PA_LUM', bouton_fin(4.6, 12), CB, x, y, saillie=9, taille=6, arg=9206, titre='Luminosite des afficheurs du bandeau', systeme='ECLAIRAGE', typ='AXE', genre='ROT', deg=-270., cles=[0., -.5, 1., .5], defaut=1., pas=.05)
    cle('PA_FD2', 326, 85.8, "FD", voyant=1)
    r.trous += [[min(p[0] for p in t), min(p[1] for p in t), max(p[0] for p in t), max(p[1] for p in t)] for t in T] + [[X(q) - 16, Y(53) - 16, X(q) + 16, Y(53) + 16] for q in (46.5, 127, 236)]
    fixe.plaque(rr(L - .5, H, 1.2, 4), T, -4.5, 0, f.nom, r); fixe.boite(L - 4, H - 4, -30, -26, 'INT_NOIR'); f.ecrit(); poser('BANDEAU_CENTRE', fixe, CB)
def bouton_fin(r=4.6, h=12, corps='INT_BOUTON'):
    """petit bouton a barrette : disque et ailette, trait blanc au bout"""
    m = Maille(); m.tour([(r + 1.2, .3), (r + 1.2, 1.2), (r + .4, 1.9), (r * .8, 2.2), (0, 2.2)], corps, 32); c = rr(3.4, 2 * r + 2.4, 1.2, 4); I = m.anneaux([(c, 2), (c, h - .8), (rentre(c, .25), h - .25), (rentre(c, .8), h)], corps); m.bouche(I[-1], corps)
    m.face(m.pts([(-.45, 0, h + .05), (.45, 0, h + .05), (.45, r + .3, h + .05), (-.45, r + .3, h + .05)]), 'INT_GRAVURE'); return m
def f_lampe(nom): return int(D.objects['CK_' + nom]['lampe'])
def nettoie():
    """retire l'ancien bandeau : ses toles dans PLANCHE_BORD, et ce qui n'existe pas sur le vrai"""
    retire_ilots('PLANCHE_BORD', lambda a, b: a.z > .262 and b.x < 11.90)
    oter('CK_PA_AT')      # la commande reste (poussoir de la manette), sans touche au bandeau

# ------------------------------------------------------------------ panneaux radio (200 mm de chaque cote du centre) et ailes en feuille
LR, LA, LACET_AILE = 200., 200., 10
def basculeur(nom, fixe, c, x, y, bout='INT_METAL', r=4.6, l=14, **P):
    """petit basculeur a deux positions : bas = 0, haut = 1"""
    canon(fixe, x, y, r, 3.6, 0); return commande(nom, levier(l, 1.35, 2.3, bout), c, x, y, z=1.2, saillie=l * .7, taille=6, axe=(-1, 0, 0), **{**dict(deg=36., cles=[0., -.5, 1., .5]), **P})
def radio(c):
    k, d = (-1, 0) if c == 'G' else (1, 20); f = Feuille('PL_BANDEAU_' + ('G' if c == 'G' else 'D'), 4096, 2048, 9.5); x0 = k * (L / 2 + LR / 2) - LR / 2
    r = f.place(LR, H, x0, -H / 2, bas=True); T = []; fixe = Maille(); A = lambda n: 9210 + n + d; X = lambda x: x0 + x * .8     # x mesure sur 250
    cote = 'gauche' if c == 'G' else 'droite'
    def cle(nom, x, y, t, w=13.6, h=11, dessin=None, **P):
        T.append(trou_touche(X(x), Y(y), w, h)); g = dessin or face_touche(f, w - 2.4, h - 2.4, t); return commande(nom, touche(w, h, g, f.nom), CB, X(x), Y(y), saillie=3, **P)
    def neuve(nom, n, titre, *a, sy='DIVERS', **P): return cle(f'{nom}_{c}', *a, arg=A(n), titre=f'{titre} {cote}' + ('' if nom.startswith(('PORTEE_', 'RADIO_IDENT', 'RADIO_CROISE')) else ' (sans effet)'), systeme=sy, **P)
    for a, b, y, t in ((7.4, 43.4, 3.6, 'NAV SRC'), (8.8, 45, 22.6, 'PFD'), (10.6, 46.6, 41.8, 'RANGE')): r.titre(X(a), X(b), Y(y), t, 3.9, 1.9)
    neuve('NAV_SOURCE_NAV', 0, 'Source de navigation NAV', 12.8, 13, 'NAV', sy='NAVIGATION'); neuve('NAV_SOURCE_FMS', 1, 'Source de navigation FMS', 38, 13, 'FMS', sy='NAVIGATION')
    neuve('PFD_DEMI', 2, 'Rose entiere / demi-rose', 13.6, 32.4, 'FULL/\nHALF', sy='ECRANS'); neuve('PFD_CARTE', 3, 'Carte sur le PFD', 38.8, 32.4, 'MAP', sy='ECRANS')
    for n, s, x, t in ((4, 'MOINS', 14.6, '-'), (5, 'PLUS', 39.8, '+')):
        g = f.place(11.2, 8.6, genre='touche', fond=NOIR).trait([(-2, 0), (2, 0)], .8)
        if t == '+': g.trait([(0, -2), (0, 2)], .8)
        neuve('PORTEE_' + s, n, 'Portee ' + t, x, 51.5, t, dessin=g, sy='ECRANS')
    r.trait([(X(6), Y(60)), (X(52.5), Y(60))], .5).trait([(X(56.5), Y(3.5)), (X(56.5), Y(96))], .5)
    # calage altimetrique
    x, y = X(30.5), Y(81.8); r.texte(x, Y(63.4), 'BARO', 3.9).texte(x - 11, Y(67), 'IN', 3.9, 'd').texte(x + 11, Y(67), 'HPA', 3.9, 'g').arc(x, y, 16.9, -35, 35).arc(x, y, 16.9, 145, 215)
    r.trait([(x - 10.2, Y(67)), (x - 4.4, Y(67)), (x - 3.4, Y(68.6))]).trait([(x + 10.2, Y(67)), (x + 4.4, Y(67)), (x + 3.4, Y(68.6))])
    commande('BARO_UNITE_' + c, embase_ronde(14.6, 13), CB, x, y, saillie=7, taille=13, arg=A(12), titre=f'Calage en pouces ou hectopascals {cote} (sans effet)', systeme='NAVIGATION', typ='SELECTEUR', genre='SEL', deg=-34., cles=[0., -.5, .1, .5], vmin=0., vmax=.1, pas=.1, noms='IN|HPA', defaut=.1)
    g = f.place(17, 17, genre='rond').arrondi(0, 0, 5.4, 90, 'PUSH', 2.5).arrondi(0, 0, 5.4, -90, 'STD', 2.6, dedans=True); commande('BARO_' + c, bouton_rond(10.6, 26, g, f.nom, z0=12.6), CB, x, y, saillie=23, taille=10)
    # ecran et ses touches a point blanc
    ex, ey, ew, eh = X(132), Y(49.6), 76., 80.; T.append(rr(ew - 1, eh - 1, 3, 4, ex, ey)); fixe.plaque(rr(ew, eh, 3.4, 5, ex, ey), [rr(71, 71, 1.2, 3, ex, ey)], -3, .7, 'INT_NOIR', tranche='INT_NOIR', biseau=.5, bt=.3); ecran('AFF_RADIO_' + c, CB, ex, ey, 70, 70, -.9)
    def point(nom, x, y, **P):
        w, h = 10, 7.2; g = f.place(w - 2.2, h - 2.2, genre='touche', fond=NOIR).aplat(cercle(1.75, 20)); s = 1 if x < 132 else -1; r.trait([(X(x) + s * 6.4, Y(y)), (ex - s * (ew / 2 + .9), Y(y))], .45)
        return cle(nom, x, y, '', w, h, dessin=g, **P)
    for n, y in (('COM', 23.6), ('NAV', 41.6), ('ATC', 59.2)): point(f'RADIO_{c}_{n}', 67.3, y); point(f'RADIO_{c}_{n}2', 197.4, y)
    point('RADIO_%s_PAGE' % c, 67.3, 76.6, arg=A(6), titre=f'Radio {cote} : page suivante', systeme='RADIO')
    for n, y, t, nom, ti in ((7, 23.6, 'TUNE\nMENU', 'RADIO_MENU', 'Radio : menu'), (8, 41.6, 'IDENT', 'RADIO_IDENT', 'Transpondeur : identification'), (9, 59.2, '1/2', 'RADIO_CROISE', 'Radio : poste 1 / 2')): neuve(nom, n, ti, 222.5, y, t, sy='RADIO')
    x, y = X(204), Y(8.4); r.arc(x, y, 6.9, 60, 235, .5).texte(X(214.5), Y(5), 'BRT', 3.6, 'g').texte(X(193.5), Y(13.4), 'OFF', 3.6, 'd')
    commande('RADIO_LUM_' + c, bouton_fin(4.2, 11), CB, x, y, saillie=8, taille=6, arg=A(10), titre=f"Luminosite de l'ecran radio {cote}", systeme='ECLAIRAGE', typ='AXE', genre='ROT', deg=-270., cles=[0., -.5, 1., .5], defaut=1., pas=.05)
    x, y = X(207), Y(85); r.texte(x, Y(70.6), 'TUNE/DATA', 3.9).arc(x, y, 14.6, -38, 38).arc(x, y, 14.6, 142, 218)
    commande('PA_CRS' + ('1' if c == 'G' else '2'), bouton_rond(12.4, 12, dents=30, creux=.6), CB, x, y, saillie=6, taille=12); commande(f'RADIO_{c}_FREQ', bouton_rond(9, 24, z0=11.6, dents=24, creux=.5), CB, x, y, saillie=21, taille=9)
    finir(f, r, fixe, T, rr(LR - .7, H, 1.2, 4, x0 + LR / 2, 0), 'BANDEAU_RADIO_' + c, CB); aile(c, f, k, d); f.ecrit()
def finir(f, r, fixe, T, contour, nom, c, fond=True):
    r.trous += [[min(p[0] for p in t), min(p[1] for p in t), max(p[0] for p in t), max(p[1] for p in t)] for t in T]
    fixe.plaque(contour, T, -4.5, 0, f.nom, r)
    if fond: I = fixe.anneaux([(rentre(contour, 2), -30), (rentre(contour, 2), -26)], 'INT_NOIR'); fixe.bouche(I[-1], 'INT_NOIR')
    return poser(nom, fixe, c)
def lisse(P, n=5):
    """courbe douce passant par les points"""
    R = []
    for i in range(len(P) - 1):
        a, b, c, d = (Vector(P[max(0, min(len(P) - 1, j))]) for j in (i - 1, i, i + 1, i + 2))
        for q in range(n): t = q / n; R.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return R + [tuple(P[-1])]
AILE = [(0, 47), (-40, 42), (-79, 32.5), (-110, 23.5), (-139, 14), (-172, 5), (-194, 0), (-198, -2.4), (-194, -6.5), (-185, -14), (-170, -24.5), (-148, -35), (-127, -41.5), (-109, -45), (-80, -46.8), (0, -47)]      # releve sur l'image de Luke : la pointe finit sous le bourrelet
def cadre_aile(c): s = 1 if c == 'G' else -1; return Cadre((11.862, s * (L / 2 + LR + .2) / 1000, .328), 12, s * LACET_AILE)
def aile(c, f, k, d):
    C = cadre_aile(c); s = -k; P = lisse(AILE); P = P if s > 0 else [(-x, y) for x, y in P][::-1]; r = f.place(LA + 2, H, -LA - 1 if s > 0 else -1, -H / 2, bas=True); T = []; fixe = Maille(); cote = 'gauche' if c == 'G' else 'droite'
    # alarme generale : verre rouge en haut, ambre en bas
    x, y = -s * 24, -13; T.append(rr(25, 27.5, 1.6, 4, x, y)); fixe.plaque(rr(28.6, 31, 2, 4, x, y), [rr(24.4, 26.9, 1.2, 4, x, y)], -.5, 1.8, 'INT_BOUTON', tranche='INT_BOUTON', biseau=.7, bt=.6, paroi='INT_NOIR'); r.texte(x, 13.6, 'MASTER', 3.5).texte(x, 8.8, 'WARNING/CAUTION', 3.5, larg=37)
    for n, dy, fond, t, col in (('ROUGE', 6.7, '#5e1712', 'WARNING', '#d8968a'), ('AMBRE', -6.7, '#5a3c10', 'CAUTION', '#dcb377')):
        g = f.place(21.6, 10.6, genre='touche', fond=fond).texte(0, 0, t, 3.6, col=col, emi=0); commande(f'ALARME_{n}_{c}', touche(24, 13, g, f.nom, haut=2.6, r=.9), C, x, y + dy, saillie=3, taille=8, veilleuse='ROUGE' if n == 'ROUGE' else 'AMBRE')
    # aerofreins de roulis
    x = -s * 58.5; T.append(rr(20.6, 22, 1.4, 4, x, y)); r.trait([(x - 12.4, y - 13.2), (x + 12.4, y - 13.2), (x + 12.4, y + 13.2), (x - 12.4, y + 13.2)], .45, ferme=True).texte(x, 7, 'ROLL SPLRS', 3.4, larg=25).texte(x, -32.6, 'PLT CONT' if c == 'G' else 'CPLT CONT', 3.5)
    g = f.place(17.2, 18.6, genre='touche', fond=NOIR).trait([(-8, 0), (8, 0)], .3, col='#4a4a48', emi=0)
    commande('ROULIS_AEROFREINS_' + c, touche(19.8, 21.2, g, f.nom), C, x, y, saillie=3, taille=9, arg=9221 + d, titre=f'Aerofreins de roulis, commande {cote} (sans effet)', systeme='COMMANDES_VOL')
    # collimateur (pilote seulement sur le vrai)
    if c == 'G':
        for nom, x, t, a, b, e in (('VTH_LUM', -91, 'HUD', 'DIM', 'BRT', 'PUSH/MODE'), ('VTH_ST_LUM', -129, 'EVS', 'MIN', 'MAX', 'PUSH/EVS CAL')):
            y1 = -12.5 if x == -129 else -12; r.texte(x, y1 + 17, t, 3.4).texte(x - 11.4, y1 - 11.6, a, 2.8).texte(x + 11.4, y1 - 11.6, b, 2.8).texte(x, y1 - 16, e, 2.8).arc(x, y1, 13.4, -48, 228, .45); commande(nom, bouton_rond(9.8, 13, dents=22, creux=.6, jupe=11.4), C, x, y1, saillie=10, taille=10)
            D.objects['CK_' + nom].data = trait_bouton(9.8, 13, C, nom)
    # plaque au nom de l'avion
    x = -s * 24; fixe.boite(36, 9, 0, .7, 'INT_GRIS_POSTE', x, -36.4, 1, .25); q = f.place(34.4, 7.4).texte(0, 0, 'GlobalEye', 4.8, graisse=500).trait([(-16.6, -3.2), (16.6, -3.2), (16.6, 3.2), (-16.6, 3.2)], .25, ferme=True); fixe.face(fixe.pts([(x - 17.2, -40.1, .74), (x + 17.2, -40.1, .74), (x + 17.2, -32.7, .74), (x - 17.2, -32.7, .74)]), f.nom, [q.uv(a, b) for a, b in ((-17.2, -3.7), (17.2, -3.7), (17.2, 3.7), (-17.2, 3.7))])
    finir(f, r, fixe, T, P, 'BANDEAU_AILE_' + c, C, False)
def trait_bouton(r, h, C, nom, jupe=None):
    """bouton cannele avec un trait blanc du centre au bord"""
    m = bouton_rond(r, h, dents=22, creux=.6, jupe=jupe or r + 1.6); m.face(m.pts([(-.4, r * .15, h - .3), (.4, r * .15, h - .3), (.4, r * .74, h - .3), (-.4, r * .74, h - .3)]), 'INT_GRAVURE'); m.face(m.pts([(-.4, r * .78, h + .04), (.4, r * .78, h + .04), (.4, r * .84, h + .04), (-.4, r * .84, h + .04)]), 'INT_GRAVURE'); return m.maillage('CK_' + nom, C)
def cotes(): radio('G'); radio('D')
def tout(): nettoie(); centre(); cotes()
