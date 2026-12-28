"""Remet la photo du pupitre (rendu de scripts/blender/vue_pupitre_notice.py) et ses repères dans docs/notice/img/poste/e2_poste.jpg."""
import os
from PIL import Image, ImageDraw, ImageFont
F = os.path.join(os.path.dirname(__file__), '../docs/notice/img/poste/e2_poste.jpg'); X, Y = 28, 110; O = (255, 150, 30)
im = Image.open(F).convert('RGB'); im.paste(Image.open(os.environ['TEMP'] + '/pup3.png').convert('RGB').resize((1544, 967)), (X, Y))
d = ImageDraw.Draw(im); p = ImageFont.truetype('C:/Windows/Fonts/bahnschrift.ttf', 38)
for n, (a, b, c, e), (x, y) in (('1', (160, 722, 276, 880), (322, 800)), ('2', (380, 736, 1162, 863), (771, 910)), ('3', (138, 560, 298, 672), (100, 616)), ('4', (1270, 560, 1430, 672), (1225, 616)), ('5', (1280, 726, 1425, 892), (1235, 800)), ('6', (360, 345, 470, 632), (506, 595))):
    d.rounded_rectangle((X + a, Y + b, X + c, Y + e), 12, outline=O, width=6); d.ellipse((X + x - 30, Y + y - 30, X + x + 30, Y + y + 30), fill=O, outline=(20, 20, 20), width=2); d.text((X + x, Y + y), n, font=p, fill=(10, 10, 10), anchor='mm')
im.save(F, quality=90)
