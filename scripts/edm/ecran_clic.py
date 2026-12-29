"""Zones de clic des écrans et des claviers des opérateurs : appelé par exporter.py.
Une grille fixe par poste, tous les 1,05 m. Pas de grille mobile : DCS garde les zones à leur place du chargement, même déclarées « updatable » (essai du 28/12/2026).
PTR_EC_p_0001 à 1020 : écran du poste p, rangée par rangée depuis le haut à gauche. PTR_KB_p_01 à 80 : touches, de même ; 81 : barre d'espace.
PTR_EA_e_001 à 340 : écran avant e (1 à 4), 20 colonnes et 17 rangées (Ecrans/reglages_fenetres.lua).
Mêmes nombres dans outils/generer_cockpit.mjs et Systems/ecran_clic.lua."""
import bpy
from mathutils import Matrix, Vector
COLONNES, RANGEES, PAS_POSTE = 30, 34, 1.05
LARGEUR, HAUTEUR = .64, .42
CENTRE, BAS = Vector((4.175, .8717, .2583)), Vector((4.175, .842, .0504))   # connecteurs de ECRAN_OP_1
EPAIS = .003
AVANT_COL, AVANT_RANG, AVANT_L, AVANT_H = 20, 17, .307, .23
AVANT = (((11.9332, .438, .1111), (.1737, .9848)), ((11.9332, 0, .1111), (.1737, .9848)), ((11.9332, -.438, .1111), (.1737, .9848)), ((11.8105, 0, -.131), (.6692, .7431)))   # centre de ECRAN_1 à 4 ; vers le haut : x, z. Sert si la dalle n'est pas dans le fichier
def dalle(e, oeil):
    """Centre et sens « vers le haut » lus sur la dalle ECRAN_e du modèle : la grille suit si l'écran est déplacé ou incliné.
    exporter.py a déjà ramené la dalle à l'œil du pilote : on lui rend sa place dans l'avion (oublié dans la 0.3.2 : zones 11 m trop loin, écrans avant sourds)."""
    o = bpy.data.objects.get(f'ECRAN_{e}')
    if not o or o.type != 'MESH' or not o.data.vertices: return AVANT[e - 1]
    v = [o.matrix_world @ s.co for s in o.data.vertices]
    zs = [p.z for p in v]; haut = [p for p in v if p.z > max(zs) - .002]; bas = [p for p in v if p.z < min(zs) + .002]
    a, b = sum(haut, Vector()) / len(haut), sum(bas, Vector()) / len(bas); s = (a - b).normalized()
    ecart = abs((a - b).length - AVANT_H), abs(max(p.y for p in v) - min(p.y for p in v) - AVANT_L)
    if max(ecart) > .004: raise ValueError(f'ECRAN_{e} : dalle de taille inattendue {ecart}')
    c = (a + b) / 2 + Vector(oeil)
    if (c - Vector(AVANT[e - 1][0])).length > .15: raise ValueError(f'ECRAN_{e} : dalle loin de sa place {tuple(c)}')
    return tuple(c), (s.x, s.z)
RANGS_CLAVIER = (.668, .6455, .623, .6005, .578)   # milieu de chaque rangée de touches, du fond vers l'opérateur
def zones(col, oeil):
    recul = Matrix.Translation(-Vector(oeil)); sortie = []
    def zone(nom, m, l, h):
        e = bpy.data.objects.new(nom, None); col.objects.link(e)
        e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'
        e.matrix_basis = recul @ Matrix.Translation((-PAS_POSTE * (poste - 1), 0, 0)) @ m @ Matrix.Diagonal((l / 2, h / 2, EPAIS, 1))   # échelle = demi-taille
        sortie.append(e)
    droite, haut = Vector((1, 0, 0)), (CENTRE - BAS).normalized()
    face = droite.cross(haut)   # vers l'opérateur
    tourne = Matrix((droite, haut, face)).transposed().to_4x4()
    l, h = LARGEUR / COLONNES, HAUTEUR / RANGEES
    for poste in range(1, 6):
        for r in range(RANGEES):
            for c in range(COLONNES):
                p = CENTRE + droite * ((c + .5) * l - LARGEUR / 2) + haut * (HAUTEUR / 2 - (r + .5) * h) + face * EPAIS
                zone(f'PTR_EC_{poste}_{r * COLONNES + c + 1:04d}', Matrix.Translation(p) @ tourne, l, h)
        for r, y in enumerate(RANGS_CLAVIER):
            for c in range(16): zone(f'PTR_KB_{poste}_{r * 16 + c + 1:02d}', Matrix.Translation((4.025 + .022 * c, y, -.1055)), .021, .0215)
        zone(f'PTR_KB_{poste}_81', Matrix.Translation((4.18, .56, -.106)), .14, .013)
    poste = 1   # écrans avant : pas de décalage
    for e in range(1, 5):
        centre, (hx, hz) = dalle(e, oeil)
        droite, haut = Vector((0, -1, 0)), Vector((hx, 0, hz)); face = droite.cross(haut)   # vers les pilotes
        tourne = Matrix((droite, haut, face)).transposed().to_4x4(); l, h = AVANT_L / AVANT_COL, AVANT_H / AVANT_RANG
        for r in range(AVANT_RANG):
            for c in range(AVANT_COL):
                p = Vector(centre) + droite * ((c + .5) * l - AVANT_L / 2) + haut * (AVANT_H / 2 - (r + .5) * h) + face * EPAIS
                zone(f'PTR_EA_{e}_{r * AVANT_COL + c + 1:03d}', Matrix.Translation(p) @ tourne, l, h)
    print('ECRAN CLIC', len(sortie), 'zones')
    return sortie
