# textures/noel/noel.png -> mod/Cockpit/Textures/globaleye_noel.dds (assombrie : le jeu éclaircit les écrans, voir Ecrans/briques.lua)
import os
from PIL import Image
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
im = Image.open(R + '/textures/noel/noel.png').convert('RGB').point(lambda v: round(255 * (v / 255) ** 1.35)); f = R + '/mod/Cockpit/Textures/globaleye_noel.dds'
im.convert('RGBA').save(f, pixel_format='DXT1'); print(im.size, os.path.getsize(f))
