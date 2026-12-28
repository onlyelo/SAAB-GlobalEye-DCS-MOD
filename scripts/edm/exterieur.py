"""Détails extérieurs ajoutés à l'export, sans toucher au .blend : trains, volets sur rails fixes, saumons d'aile."""
import importlib
def construire(niveau=''):
    """à appeler après sol.construire et avant lod.alleger ; niveau : '' = près, '_lod1'... = loin (rails fixes seulement)"""
    L = []
    for nom in ('exterieur_train', 'exterieur_volets', 'exterieur_saumon'):
        try: m = importlib.import_module(nom)
        except ModuleNotFoundError as e:
            if e.name != nom: raise
            continue
        if nom == 'exterieur_volets': L += m.construire(niveau)
        elif not niveau: L += m.construire()
    for n, t in L: print('EXT', n, t)
    print('EXTERIEUR triangles ajoutés', sum(t for _, t in L)); return L
