"""Matière unique des détecteurs de départ missile : 8 carreaux de 256 (couleur, rugosité, métal). Écrit textures/finales/GE_DETECTEURS_{col,roughmet,nrm}.png
  py outils/textures/detecteurs.py ; puis node outils/textures/dds.mjs GE_DETECTEURS"""
from PIL import Image, ImageChops
import os
D = os.path.join(os.path.dirname(__file__), '..', '..', 'textures', 'finales')
#      couleur            rugosité métal grain
C = [((140, 147, 152),   8, 255, 1),    # 0 dôme miroir
     (( 50,  52,  55), 105,  90, 10),   # 1 bague sombre
     ((226, 226, 222), 150,   0, 6),    # 2 joint blanc
     ((168, 168, 166),  80, 255, 14),   # 3 vis
     (( 66,  70,  80), 105,   0, 5),    # 4 face du capteur radar
     ((190, 174, 152),  95, 130, 9),    # 5 bandes claires
     (( 17,  17,  18), 200,   0, 4),    # 6 joint noir
     ((196, 199, 200), 115,  20, 7)]    # 7 collerette claire
col, rm = Image.new('RGBA', (1024, 512)), Image.new('RGBA', (1024, 512))
for i, (c, r, m, g) in enumerate(C):
    b = Image.effect_noise((256, 256), g * .8); f = Image.effect_noise((16, 16), max(.1, g * .35)).resize((256, 256), Image.BICUBIC)
    k = [ImageChops.add(ImageChops.add(Image.new('L', (256, 256), v), b, 1, -128), f, 1, -128) for v in c]; q = ImageChops.add(Image.new('L', (256, 256), r), f, 1, -128)
    p = (i % 4 * 256, i // 4 * 256); plein = Image.new('L', (256, 256), 255); col.paste(Image.merge('RGBA', k + [plein]), p); rm.paste(Image.merge('RGBA', [plein, q, Image.new('L', (256, 256), m), plein]), p)
col.save(os.path.join(D, 'GE_DETECTEURS_col.png')); rm.save(os.path.join(D, 'GE_DETECTEURS_roughmet.png')); Image.new('RGBA', (1024, 512), (128, 128, 255, 255)).save(os.path.join(D, 'GE_DETECTEURS_nrm.png'))
