"""Coupe le zip de l'ami en deux zips normaux, a extraire au meme endroit : py outils/couper_zip.py <zip> (sorties a cote : _PARTIE_1_sur_2.zip et _PARTIE_2_sur_2.zip)."""
import sys, zipfile, pathlib
from concurrent.futures import ProcessPoolExecutor
LM = 'LISEZ_MOI_GlobalEye.txt'
A, B = "3. Y extraire tout le zip. ", "3. Y extraire les DEUX zips (PARTIE 1 et PARTIE 2), l'un après l'autre, au même endroit. Avec un seul, l'avion ne marche pas. "
E1, E2 = "effacer d'abord le dossier Mods\\aircraft\\GlobalEye_FR, puis extraire.", "effacer d'abord le dossier Mods\\aircraft\\GlobalEye_FR, puis extraire les deux zips."
C1, C2 = "installer CE zip :", "installer CES DEUX zips :"
def ecrire(source, sortie, noms):
    with zipfile.ZipFile(source) as r, zipfile.ZipFile(sortie, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        t = r.read(LM).decode('utf-8')
        for a, b in ((A, B), (E1, E2), (C1, C2)): assert t.count(a) == 1, a; t = t.replace(a, b)
        z.writestr(LM, t.encode('utf-8'))
        for n in noms: z.writestr(r.getinfo(n), r.read(n), zipfile.ZIP_DEFLATED, 6)
def contenu(p): return {i.filename: (i.CRC, i.file_size) for i in zipfile.ZipFile(p).infolist() if i.filename != LM}
if __name__ == '__main__':
    src = pathlib.Path(sys.argv[1]); L = [i for i in zipfile.ZipFile(src).infolist() if i.filename != LM]
    parts = [[], []]; poids = [0, 0]
    for i in sorted(L, key=lambda i: (i.filename.startswith('Mods/'), -i.compress_size)):   # hors mod : partie 1
        k = 0 if not i.filename.startswith('Mods/') else poids.index(min(poids)); parts[k].append(i.filename); poids[k] += i.compress_size
    S = [src.with_name(f'{src.stem}_PARTIE_{k}_sur_2.zip') for k in (1, 2)]
    with ProcessPoolExecutor(2) as x: list(x.map(ecrire, [src] * 2, S, map(sorted, parts)))
    a, b = map(contenu, S); assert not set(a) & set(b); assert {**a, **b} == contenu(src), 'il manque quelque chose'
    for s in S: print(s.name, len(zipfile.ZipFile(s).namelist()), 'fichiers', round(s.stat().st_size / 1e6), 'Mo')
    print('partie 1 + partie 2 = zip complet')
