"""Affiches du poste (images données par Luke, textures/affiches/) : une seule image 2048, les deux affiches côte à côte et une bande de ruban adhésif en bas.
  py outils/textures/affiches.py ; puis node outils/textures/dds.mjs INT_AFFICHES"""
from PIL import Image, ImageChops
import os
R = os.path.join(os.path.dirname(__file__), '..', '..', 'textures'); F = os.path.join(R, 'finales')
c = Image.new('RGB', (2048, 2048), (214, 200, 160))
for i, n in enumerate(('keep_em_flying', 'sky_sweetheart')): c.paste(Image.open(os.path.join(R, 'affiches', n + '.webp')).convert('RGB').resize((1024, 1536), Image.LANCZOS), (i * 1024, 0))
g = Image.effect_noise((2048, 512), 14); c.paste(Image.merge('RGB', [ImageChops.add(Image.new('L', (2048, 512), v), g, 1, -128) for v in (214, 200, 160)]), (0, 1536))
c.putalpha(255); c.save(os.path.join(F, 'INT_AFFICHES_col.png'))
r = Image.new('RGBA', (512, 512), (255, 135, 0, 255)); r.paste((255, 95, 0, 255), (0, 384, 512, 512)); r.save(os.path.join(F, 'INT_AFFICHES_roughmet.png')); Image.new('RGBA', (512, 512), (128, 128, 255, 255)).save(os.path.join(F, 'INT_AFFICHES_nrm.png'))
