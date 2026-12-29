"""Musique du menu de DCS quand le GlobalEye est choisi comme thème : une intro jouée une fois, puis la boucle.
  py -3.11 -X utf8 outils/sons/theme_menu.py <morceau>   -> mod/Skins/1/EditorMusic/MainMenuIn.ogg et MainMenuLoop.ogg
La coupe tombe juste avant le premier temps fort ; la fin est complétée jusqu'à la mesure suivante, la reprise garde donc le rythme."""
import os, subprocess, sys
import numpy as np
SR, DEBUT, FIN = 44100, 11.738, 213.51      # secondes : coupe entre intro et boucle ; fin de la boucle (348 temps plus loin)
SORTIE = os.path.join(os.path.dirname(__file__), '..', '..', 'mod', 'Skins', '1', 'EditorMusic')
def lire(f, filtre='anull'): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-af', filtre, '-ac', '2', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout, np.float32).reshape(-1, 2)
def ecrire(nom, x):
    os.makedirs(SORTIE, exist_ok=True); f = os.path.join(SORTIE, nom)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', '-map_metadata', '-1', '-c:a', 'libvorbis', '-b:a', '192k', f], input=x.astype(np.float32).tobytes(), check=True)
    y = lire(f); print(nom, f'{len(x) / SR:.3f} s, relu {len(y) / SR:.3f} s, crête {np.abs(y).max():.2f}, {os.path.getsize(f) / 1e6:.1f} Mo'); return y
if __name__ == '__main__':
    x = lire(sys.argv[1], 'volume=2dB,alimiter=limit=.85:attack=4:release=60:level=false').copy(); a, b = round(DEBUT * SR), round(FIN * SR); k = round(.012 * SR); a += int(np.argmin(np.abs(x[a - k:a + k // 2]).max(1))) - k   # coupe là où le son passe par zéro : pas de clic à la reprise
    x = np.pad(x, ((0, max(0, b - len(x))), (0, 0))); q = round(.02 * SR); fin = round(213.1 * SR); x[fin - q:fin] *= np.linspace(1, 0, q)[:, None]; x[fin:] = 0
    i, l = ecrire('MainMenuIn.ogg', x[:a]), ecrire('MainMenuLoop.ogg', x[a:b])
    for nom, u, v in (('intro -> boucle', i, l), ('boucle -> boucle', l, l)): print(nom, 'saut', np.round(np.abs(v[0] - u[-1]).max(), 3), '; écart habituel entre deux points :', np.round(np.percentile(np.abs(np.diff(l[:SR], axis=0)), 99), 3))
