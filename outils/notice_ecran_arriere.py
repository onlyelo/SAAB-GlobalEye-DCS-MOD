"""Notice, « Le pupitre et le grand écran » : remplace le bas de e2_poste.jpg par l'écran actuel (op_air.png), avec ses repères A à D."""
import os, sys
from PIL import Image, ImageDraw, ImageFont
I = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'docs', 'notice', 'img'); F = I + '/poste/e2_poste.jpg'
p = Image.open(F).convert('RGB'); W, H = p.size; k = W / 403; bas = int(300 * k); e = Image.open(I + '/ecrans/op_air.png').convert('RGB'); m = int(7 * k); l = W - 2 * m; h = round(l * e.height / e.width); e = e.resize((l, h), Image.Resampling.LANCZOS)
n = Image.new('RGB', (W, bas + h + m), (24, 26, 29)); n.paste(p.crop((0, 0, W, bas)), (0, 0)); n.paste(e, (m, bas)); d = ImageDraw.Draw(n); o = (245, 150, 35); f = ImageFont.truetype('C:/Windows/Fonts/bahnschrift.ttf', int(9 * k)); s = l / 1360
for c, (x0, y0, x1, y1) in dict(A=(4, 58, 812, 767), B=(816, 58, 1352, 316), C=(816, 318, 1352, 767), D=(4, 770, 1352, 890)).items():
    b = [m + x0 * s, bas + y0 * s, m + x1 * s, bas + y1 * s]; d.rounded_rectangle(b, 3 * k, outline=o, width=max(2, int(1.2 * k))); x, y, r = (b[0] + 9 * k if c == 'A' else b[2] - 1 * k), (b[1] + b[3]) / 2, 7 * k; x = min(x, W - r - 1); d.ellipse((x - r, y - r, x + r, y + r), fill=o); d.text((x, y), c, (30, 25, 15), f, anchor='mm')
n.save(sys.argv[1] if len(sys.argv) > 1 else F, quality=93); print(n.size)
