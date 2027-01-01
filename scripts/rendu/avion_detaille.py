"""Avion complet pour les images : modele de travail + details exterieurs ajoutes d'habitude a l'export (trains, volets, saumons).
  blender.exe -b blender/globaleye_edm.blend --python scripts/rendu/avion_detaille.py -- <sortie.blend>"""
import bpy, sys, os
R = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')); S = bpy.data.scenes['Scene']; bpy.context.window.scene = S; S.frame_set(100)
sys.path.insert(0, os.path.join(R, 'scripts', 'edm')); import exterieur; exterieur.construire('')
F = os.path.join(R, 'textures', 'finales'); ECRANS = os.path.join(R, 'export', 'notice_rendus', 'INT_ECRANS_emi.png')   # planche_ecrans.py
for i in bpy.data.images:
    if not i.filepath or i.packed_file: continue
    f = i.filepath.replace('\\', '/'); n = os.path.basename(f); suite = f.split('../')[-1].lstrip('/')   # chemins ecrits depuis un autre dossier
    essais = [ECRANS if n == 'INT_ECRANS_emi.png' else '', os.path.join(R, suite), os.path.join(F, n), bpy.path.abspath(i.filepath)]
    q = next((q for q in essais if q and os.path.exists(q)), None)
    if q: i.filepath = os.path.abspath(q)
    else: print('IMAGE ABSENTE', i.name, suite)
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(sys.argv[sys.argv.index('--') + 1]), copy=True, compress=False); print('PRET')
