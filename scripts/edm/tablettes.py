"""Tablettes des pilotes en portrait (elles affichent le bloc-notes du jeu, en hauteur) : le boitier et l'ecran tournent d'un quart de tour, le bras reste. Rien n'est enregistre dans le .blend."""
import bpy, math
from mathutils import Matrix, Vector

ZONES = []
TOUT = False
def en_portrait():
    for c in 'GD':
        ecran = bpy.data.objects['ECRAN_TABLETTE_' + c]
        o, bas, droite = (bpy.data.objects[f'ECRAN_TABLETTE_{c}_{n}'].matrix_world.translation.copy() for n in ('CENTER', 'DOWN', 'RIGHT'))
        # le plan exact vient des quatre coins de la dalle (les reperes du modele sont tournes de 13 degres)
        q = [ecran.matrix_world @ ecran.data.vertices[k].co for k in (0, 8, 9, 17)]; o = sum(q, Vector()) / 4
        a, b = (q[1] - q[0]) / 2, (q[2] - q[0]) / 2; l, h = a.length, b.length; u, v = a.normalized(), b.normalized()
        if u.dot(droite - o) < 0: u.negate()
        if v.dot(bas - o) > 0: v.negate()
        n = u.cross(v).normalized()
        R = Matrix.Translation(o) @ Matrix.Rotation(math.pi / 2, 4, n) @ Matrix.Translation(-o)
        boite = bpy.data.objects['TABLETTE_' + c]; me = boite.data = boite.data.copy(); mw = boite.matrix_world; inv = mw.inverted()
        voisins = [[] for _ in me.vertices]
        for e in me.edges: a, b = e.vertices; voisins[a].append(b); voisins[b].append(a)
        vu, tournes, morceaux = set(), 0, [0, 0]
        for s in range(len(me.vertices)):
            if s in vu: continue
            pile, ilot = [s], []; vu.add(s)
            while pile:
                k = pile.pop(); ilot.append(k)
                for q in voisins[k]:
                    if q not in vu: vu.add(q); pile.append(q)
            P = [mw @ me.vertices[k].co - o for k in ilot]
            dedans = len(ilot) != 225 and all(abs(p.dot(u)) < l * 1.2 and abs(p.dot(v)) < h * 1.25 and -0.025 < p.dot(n) < 0.02 for p in P)   # 225 : la rotule du bras
            if TOUT: print('  ilot', len(ilot), [(round(min(p.dot(a) for p in P), 3), round(max(p.dot(a) for p in P), 3)) for a in (u, v, n)])
            morceaux[dedans] += 1
            if dedans:
                for k in ilot: me.vertices[k].co = inv @ (R @ (mw @ me.vertices[k].co))
                tournes += len(ilot)
        ecran.data = ecran.data.copy()
        me = ecran.data; mw = ecran.matrix_world; inv = mw.inverted()
        for k in me.vertices: k.co = inv @ (R @ (mw @ k.co))
        for nom, p in (('CENTER', o), ('DOWN', o - v * l), ('RIGHT', o + u * h)):
            e = bpy.data.objects[f'ECRAN_TABLETTE_{c}_{nom}']; m = e.matrix_world.copy(); m.translation = p; e.matrix_world = m; bpy.context.view_layer.update()
        bpy.context.view_layer.update()
        ZONES.append((c, Matrix.Translation(o) @ Matrix((u, v, n)).transposed().to_4x4(), h, l))
        print('TABLETTE', c, 'demi-largeur', round(h, 3), 'demi-hauteur', round(l, 3), 'points tournes', tournes, 'sur', len(boite.data.vertices), 'ilots fixes/tournes', morceaux)

def zones(col, oeil):
    """Une zone de clic par tablette (connecteurs PTR_TAB_G et PTR_TAB_D), un peu plus petite que la dalle."""
    faits = []
    for c, m, h, l in ZONES:
        e = bpy.data.objects.new('PTR_TAB_' + c, None); col.objects.link(e); e['edm_type'] = 'Connector'; e.EDMProps.SPECIAL_TYPE = 'CONNECTOR'
        e.matrix_world = Matrix.Translation(-Vector(oeil)) @ m @ Matrix.Diagonal((h * 0.9, l * 0.9, 0.01, 1)); faits.append(e)
    return faits
