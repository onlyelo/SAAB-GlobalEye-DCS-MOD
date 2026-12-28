"""Nouveau poste de pilotage d'apres les images du 28/12 (pieces faites par nous). blender.exe -b <globaleye.blend | globaleye_edm.blend> --python scripts/blender/247_poste.py -- zone.fonction [...]
Relancable. VUE=chemin.blend : enregistre a cet endroit seulement (essai) ; sans VUE : enregistre le fichier ouvert. Ensuite : node outils/textures/poste.mjs"""
import bpy, sys, os, importlib
ICI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, ICI); SRC = bpy.data.filepath; S = bpy.data.scenes['Scene']; bpy.context.window.scene = S; S.frame_set(100); bpy.context.view_layer.update()
for a in sys.argv[sys.argv.index('--') + 1:]:
    z, f = a.split('.'); getattr(importlib.import_module('poste.' + z), f)(); S.frame_set(100); bpy.context.view_layer.update(); print('FAIT', a)
for m in [m for m in bpy.data.meshes if not m.users]: bpy.data.meshes.remove(m)
V = os.environ.get('VUE'); bpy.context.preferences.filepaths.save_version = 0; bpy.ops.wm.save_as_mainfile(filepath=V or SRC, copy=True, compress=False); print('ECRIT', V or SRC)
