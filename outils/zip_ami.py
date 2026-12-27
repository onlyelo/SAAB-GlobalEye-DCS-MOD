"""Zip a donner a un ami : py outils/zip_ami.py <zip de reference (missions, lisez-moi)> <notice.pdf> <sortie.zip>. Prend le mod installe dans Saved Games."""
import sys, zipfile, pathlib
ref, pdf, sortie = sys.argv[1:4]; D = pathlib.Path.home() / 'Saved Games/DCS/Mods/aircraft/GlobalEye_FR'; B = 'Mods/aircraft/GlobalEye_FR/'
r = zipfile.ZipFile(ref); avant = {n for n in r.namelist() if n.startswith(B) and not n.endswith('/')}; mod = {}
for f in D.rglob('*'):
    if f.is_file() and f.name != 'installe_par_le_projet.txt': mod[B + f.relative_to(D).as_posix()] = f
print('nouveaux :', sorted(set(mod) - avant)[:20]); print('disparus :', sorted(avant - set(mod))[:20])
with zipfile.ZipFile(sortie, 'w', zipfile.ZIP_DEFLATED, compresslevel=4) as z:
    z.write(pdf, 'GlobalEye_notice.pdf')
    for n in r.namelist():
        if not n.startswith('Mods/') and not n.endswith('/') and n != 'GlobalEye_notice.pdf': z.writestr(n, r.read(n))
    for n, f in sorted(mod.items()): z.write(f, n)
print(len(zipfile.ZipFile(sortie).namelist()), 'fichiers', round(pathlib.Path(sortie).stat().st_size / 1e6), 'Mo')
