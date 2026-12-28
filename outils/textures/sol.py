"""Grillage des hublots (cage de Faraday) et protections au sol (toile et rubans rouges, cales jaunes, corde). Tout est dessiné ici.
  py outils/textures/sol.py ; puis node outils/textures/dds.mjs "GE_GRILLAGE|GE_SOL"
Pièces posées par scripts/edm/sol.py, qui reprend les mêmes zones (ZONES)."""
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont
import os
F = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'textures', 'finales')
BRUIT = lambda w, h, s, k=1: Image.effect_noise((max(2, w // k), max(2, h // k)), s).resize((w, h), Image.BICUBIC)
def plus(a, b, k=1.0): return ImageChops.add(a, b.point(lambda v: max(0, min(255, round(128 + (v - 128) * k)))), 1, -128)
def normale(h, force):
    """relief (clair = haut) vers image de normales, vert vers le haut"""
    s = 255 * 8 / force; K = lambda k: h.filter(ImageFilter.Kernel((3, 3), k, scale=s / 128, offset=128))
    return Image.merge('RGBA', (K((1, 0, -1, 2, 0, -2, 1, 0, -1)), K((1, 2, 1, 0, 0, 0, -1, -2, -1)), Image.new('L', h.size, 255), Image.new('L', h.size, 255)))
def ecrire(nom, col, rough, metal, relief, force):
    col.save(os.path.join(F, nom + '_col.png')); n = Image.new('L', col.size, 255)
    Image.merge('RGBA', (n, rough, metal, n)).save(os.path.join(F, nom + '_roughmet.png')); normale(relief, force).save(os.path.join(F, nom + '_nrm.png'))

# ---- grillage : 8 x 8 mailles de 5 mm, fil de 0,45 mm. Loin, les tailles réduites donnent un voile uniforme : pas de moiré.
N, M = 512, 64; f = 6
haut = Image.new('L', (N, N), 0); alpha = Image.new('L', (N, N), 0); d, a = ImageDraw.Draw(haut), ImageDraw.Draw(alpha)
for sens in (0, 1):
    for i in range(8):
        c = i * M + M // 2
        for k in range(-f // 2 - 1, f // 2 + 1):
            v = 1 - abs(k + .5) / (f / 2 + .5)
            for q in range(0, N, 4):       # le fil passe dessus puis dessous
                dessus = ((q // M) + i + sens) % 2 == 0; z = round(255 * v ** .5 * (1 if dessus else .72)); r = (c + k, q, c + k, q + 3) if sens == 0 else (q, c + k, q + 3, c + k)
                x = haut.getpixel((r[0], r[1])); 
                if z > x: d.rectangle(r, fill=z)
                a.rectangle(r, fill=max(alpha.getpixel((r[0], r[1])), 255 if abs(k + .5) < f / 2 else 90))
g = plus(haut.point(lambda v: 96 + v // 3), BRUIT(N, N, 14), .6)
ecrire('GE_GRILLAGE', Image.merge('RGBA', (g, g.point(lambda v: round(v * .97)), g.point(lambda v: round(v * .91)), alpha)), Image.new('L', (N, N), 105), Image.new('L', (N, N), 235), haut, 3)

# ---- protections : une seule planche de 2048
T = 2048
ZONES = {'RUBAN': (0, 0, 2048, 288), 'TOILE': (0, 304, 1024, 1328), 'DISQUE': (1024, 304, 2048, 1328), 'JAUNE': (0, 1344, 1024, 2048), 'CORDE': (1024, 1344, 2048, 1664), 'NOIR': (1024, 1680, 2048, 2048)}
col, rou, met, rel = Image.new('RGB', (T, T), (150, 12, 14)), Image.new('L', (T, T), 205), Image.new('L', (T, T), 0), Image.new('L', (T, T), 128)
police = lambda t: ImageFont.truetype(os.path.join(os.environ['WINDIR'], 'Fonts', 'arialbd.ttf'), t)
def centre(d, xy, t, p, c): d.text(xy, t, font=p, fill=c, anchor='mm')
def tissu(w, h, pas):
    """armure toile : un damier de fils"""
    t = Image.new('L', (pas * 2, pas * 2), 104); q = ImageDraw.Draw(t); q.rectangle((0, 0, pas - 1, pas - 1), fill=150); q.rectangle((pas, pas, 2 * pas - 1, 2 * pas - 1), fill=150)
    r = Image.new('L', (w, h)); [r.paste(t, (x, y)) for x in range(0, w, 2 * pas) for y in range(0, h, 2 * pas)]; return r
def poser(zone, rgb, trame, k, sale=.5, rugueux=205, metal=0):
    x0, y0, x1, y1 = ZONES[zone]; w, h = x1 - x0, y1 - y0; s = BRUIT(w, h, 40, 128); s = plus(s, BRUIT(w, h, 26, 24), .7)
    c = [plus(plus(Image.new('L', (w, h), v), trame, k * v / 160), s, sale * (.35 + v / 255) * .6) for v in rgb]
    col.paste(Image.merge('RGB', c), (x0, y0)); rou.paste(plus(Image.new('L', (w, h), rugueux), s, .5), (x0, y0)); met.paste(metal, (x0, y0, x1, y1)); rel.paste(trame, (x0, y0))
ROUGE = (158, 16, 18); BLANC = (226, 222, 212)
poser('RUBAN', ROUGE, tissu(2048, 288, 3), .5, .28); poser('TOILE', ROUGE, tissu(1024, 1024, 4), .5, .3); poser('DISQUE', ROUGE, tissu(1024, 1024, 3), .45, .3)
d, r = ImageDraw.Draw(col), ImageDraw.Draw(rel)
for y in (14, 273): # coutures du ruban
    d.line((0, y, T, y), fill=(120, 10, 12), width=3); r.line((0, y, T, y), fill=70, width=4)
    for x in range(0, T, 26): d.line((x, y, x + 15, y), fill=(205, 150, 145), width=3)
d.ellipse((34, 104, 114, 184), fill=(120, 118, 112)); d.ellipse((52, 122, 96, 166), fill=(16, 14, 14)); r.ellipse((34, 104, 114, 184), fill=210); met.paste(200, (40, 110, 108, 178))   # oeillet
centre(d, (1085, 144), 'REMOVE BEFORE FLIGHT', police(140), BLANC)
x0, y0, x1, y1 = ZONES['TOILE']                                                                    # piqûres tous les 256 px
for q in range(0, 1024, 256): d.line((x0, y0 + q + 6, x1, y0 + q + 6), fill=(112, 9, 11), width=3); r.line((x0, y0 + q + 6, x1, y0 + q + 6), fill=60, width=5)
cx, cy = 1536, 816                                                                                  # fond rond des caches moteur
for R in (470, 452): d.ellipse((cx - R, cy - R, cx + R, cy + R), outline=(112, 9, 11), width=4); r.ellipse((cx - R, cy - R, cx + R, cy + R), outline=50, width=6)
for k, t in enumerate(('REMOVE', 'BEFORE', 'FLIGHT')): centre(d, (cx, cy + (k - 1) * 178), t, police(172), BLANC)
for s in (-1, 1): d.rectangle((cx - 210, cy + s * 330 - 20, cx + 210, cy + s * 330 + 20), fill=(110, 10, 12)); r.rectangle((cx - 210, cy + s * 330 - 20, cx + 210, cy + s * 330 + 20), fill=215)   # poignées
uni = Image.new('L', (1024, 704), 128); poser('JAUNE', (206, 150, 14), plus(uni, BRUIT(1024, 704, 26, 3), .5), .35, 1.0, 150)
usure = plus(BRUIT(1024, 704, 60, 40), BRUIT(1024, 704, 60, 8), .8).point(lambda v: 255 if v > 212 else 0).filter(ImageFilter.GaussianBlur(1)); col.paste((58, 54, 48), (0, 1344), usure); rel.paste(96, (0, 1344), usure)
for x in range(-704, 1024, 256): d.polygon([(x, 2047), (x + 100, 2047), (x + 200, 1948), (x + 100, 1948)], fill=(24, 23, 22)) if 0 <= x < 824 else None    # bande de chantier au bas de la zone
corde = Image.new('L', (1024, 320), 90); q = ImageDraw.Draw(corde)
for x in range(-320, 1024, 40): q.line((x, 320, x + 320, 0), fill=190, width=22)
corde = corde.filter(ImageFilter.GaussianBlur(3)); poser('CORDE', (176, 160, 128), corde, 1.0, .6, 225)
poser('NOIR', (26, 25, 24), plus(Image.new('L', (1024, 368), 128), BRUIT(1024, 368, 22, 2), .5), .3, .4, 215)
col.putalpha(255); ecrire('GE_SOL', col, rou, met, rel, 5)
print('grillage et protections ecrits')
