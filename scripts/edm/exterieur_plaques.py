"""Étiquettes et plaques des trains, des vérins de volets et des feux : planche GE_PLAQUES, dessinée ici.
  py -3.11 scripts/edm/exterieur_plaques.py ; puis node outils/textures/dds.mjs "GE_PLAQUES"
Mêmes zones que ZONES de exterieur_outils.py."""
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont
import os, re, random
ICI = os.path.dirname(os.path.abspath(__file__)); F = os.path.join(ICI, '..', '..', 'textures', 'finales')
ZONES = eval(re.search(r'^ZONES = (\{.*\})$', open(os.path.join(ICI, 'exterieur_outils.py'), encoding='utf8').read(), re.M).group(1))
W, H = 2048, 1024; col = Image.new('RGB', (W, H), (200, 200, 198)); rug = Image.new('L', (W, H), 110); met = Image.new('L', (W, H), 0); rel = Image.new('L', (W, H), 128)
c, r, m, h = (ImageDraw.Draw(x) for x in (col, rug, met, rel)); hasard = random.Random(4)
def police(t, gras=True): return ImageFont.truetype(r'C:\Windows\Fonts\%s.ttf' % ('arialbd' if gras else 'arial'), t)
def fond(z, couleur, bord=None, rugo=110, metal=0, marge=8, ep=6):
    x0, y0, x1, y1 = ZONES[z]; c.rectangle((x0, y0, x1, y1), couleur); r.rectangle((x0, y0, x1, y1), rugo); m.rectangle((x0, y0, x1, y1), metal)
    if bord: c.rectangle((x0 + marge, y0 + marge, x1 - marge, y1 - marge), outline=bord, width=ep)
    return x0, y0, x1, y1
def texte(xy, t, taille, coul, gras=True, relief=0, ancre='mm'):
    c.text(xy, t, coul, police(taille, gras), anchor=ancre)
    if relief: h.text(xy, t, 128 + relief, police(taille, gras), anchor=ancre)
def lignes(x, y, l, taille, coul, pas, gras=False):
    for i, t in enumerate(l): texte((x, y + i * pas), t, taille, coul, gras, ancre='lm')
BLANC, NOIR, ROUGE, JAUNE = (232, 232, 228), (22, 23, 25), (176, 22, 24), (226, 178, 26)
x, y, X, Y = fond('NO_STEP', ROUGE, BLANC); texte(((x + X) / 2, (y + Y) / 2), 'NO STEP', 104, BLANC)
x, y, X, Y = fond('ATTENTION', ROUGE, BLANC); texte(((x + X) / 2, y + 62), 'CAUTION', 70, BLANC); texte(((x + X) / 2, y + 134), 'DEPRESSURIZE BEFORE SERVICING', 25, BLANC)
x, y, X, Y = fond('JAUNE', JAUNE, NOIR); texte(((x + X) / 2, y + 50), 'TOWING LIMIT', 48, NOIR); texte(((x + X) / 2, y + 102), 'DISCONNECT TORQUE LINK', 30, NOIR); texte(((x + X) / 2, y + 144), 'WHEN TURNING OVER 65°', 30, NOIR)
x, y, X, Y = fond('PETITE', (226, 226, 222), (60, 60, 62), ep=3); lignes(x + 30, y + 40, ['P/N  GT401-7215-9', 'S/N  0318      MOD  A B C', 'HYD FLUID  TYPE IV ONLY', 'INSP  11/26'], 29, NOIR, 36, True)
# grande fiche noire : mode d'emploi de l'amortisseur
x, y, X, Y = fond('FICHE', (26, 27, 30), (150, 152, 152), 90, ep=4); texte(((x + X) / 2, y + 48), 'SHOCK STRUT SERVICING', 34, BLANC); c.line((x + 24, y + 76, X - 24, y + 76), BLANC, 3)
lignes(x + 30, y + 104, ['1. JACK AIRCRAFT CLEAR OF GROUND', '2. RELEASE NITROGEN SLOWLY', '3. REMOVE FILLER VALVE, TOP UP FLUID', '4. CYCLE STRUT THREE TIMES', '5. INFLATE TO CHART VALUE', '6. CHECK EXTENSION "X", FIT CAP'], 21, (206, 206, 202), 30)
gx, gy = x + 74, Y - 60; c.rectangle((gx, gy - 260, X - 40, gy), outline=(170, 170, 168), width=3)
for i in range(1, 8): c.line((gx + i * 49, gy - 260, gx + i * 49, gy), (74, 76, 78), 1)
for i in range(1, 6): c.line((gx, gy - i * 43, X - 40, gy - i * 43), (74, 76, 78), 1); texte((gx - 26, gy - i * 43), str(i * 5), 18, (190, 190, 188))
for k, t in ((1.0, '-20'), (1.25, '+15'), (1.5, '+40')): c.line([(gx + i * 4, gy - 26 * k - 150 * k / (1 + (i / 26) ** 1.4)) for i in range(98)], BLANC, 3)
texte(((gx + X) / 2, Y - 34), 'EXTENSION X  (MM)', 20, BLANC)
# plaque noire à schéma
x, y, X, Y = fond('SCHEMA', (24, 25, 28), (150, 152, 152), 90, ep=4); texte(((x + X) / 2, y + 46), 'TIRE AND STRUT DATA', 34, BLANC); c.line((x + 24, y + 74, X - 24, y + 74), BLANC, 3)
mx = (x + X) // 2; c.ellipse((mx - 118, y + 190, mx - 38, y + 330), outline=BLANC, width=5); c.ellipse((mx + 38, y + 190, mx + 118, y + 330), outline=BLANC, width=5); c.rectangle((mx - 16, y + 96, mx + 16, y + 250), outline=BLANC, width=4); c.line((mx - 60, y + 260, mx + 60, y + 260), BLANC, 6)
c.line((mx + 26, y + 150, mx + 150, y + 150), (200, 200, 196), 2); texte((mx + 182, y + 150), 'X', 30, BLANC); c.line((mx - 26, y + 230, mx - 150, y + 150), (200, 200, 196), 2); texte((mx - 176, y + 142), 'N2', 28, BLANC)
for i, l in enumerate((('GROSS KG', 'PSI', 'X MM'), ('28 000', '148', '62'), ('34 000', '163', '54'), ('40 000', '176', '47'), ('45 000', '189', '41'))):
    for j, t in enumerate(l): texte((x + 100 + j * 156, y + 380 + i * 42), t, 24, BLANC if i else JAUNE, not i)
    c.line((x + 26, y + 401 + i * 42, X - 26, y + 401 + i * 42), (92, 94, 96), 2)
# plaque d'aluminium gravée
x, y, X, Y = fond('ALU', (168, 170, 172), (70, 72, 74), 96, 215, ep=4)
for i, t in enumerate(('LANDING GEAR ASSY', 'PART NO    22410-1003', 'SERIAL     MLG 0127', 'MFR DATE   03 2026', 'CURE DATE  1Q26', 'MAX PRESS  3000 PSI')): texte((x + 34, y + 46 + i * 46), t, 34 if not i else 29, (34, 36, 38), not i, -40, 'lm')
x, y, X, Y = fond('BLANCHE', (228, 228, 224), None); lignes(x + 26, y + 44, ['LAMP ASSY  28 V DC  450 W', 'CAUTION: HOT SURFACE', 'DO NOT OPERATE MORE THAN', '5 MIN WITHOUT AIRFLOW', 'P/N 4581-LT   ALIGN 2.5° DN'], 29, NOIR, 52, True); c.rectangle((x + 14, y + 14, X - 14, Y - 14), outline=(120, 120, 118), width=3)
x, y, X, Y = fond('GONFLAGE', (228, 228, 224), ROUGE); texte(((x + X) / 2, y + 66), 'TIRE PRESSURE', 46, NOIR); texte(((x + X) / 2, y + 158), '176 PSI', 96, ROUGE); texte(((x + X) / 2, y + 256), 'NITROGEN ONLY', 42, NOIR)
x, y, X, Y = fond('DANGER', JAUNE, NOIR); texte(((x + X) / 2, y + 60), 'WARNING', 62, NOIR); lignes(x + 40, y + 130, ['KEEP CLEAR OF DOOR AND', 'LINKAGE. INSTALL GROUND', 'LOCK PIN BEFORE WORK', 'IN WHEEL WELL.'], 30, NOIR, 42, True)
x, y, X, Y = fond('BAGUE', JAUNE)
for i in range(0, 1024, 256): texte((x + i + 128, (y + Y) / 2), 'HYD 1', 50, NOIR)
x, y, X, Y = fond('NOIRE', (20, 21, 23), (140, 142, 142), ep=3); texte(((x + X) / 2, (y + Y) / 2), 'STEERING MANIFOLD   3000 PSI   RETURN   PRESS', 32, BLANC)
x, y, X, Y = fond('FLECHES', (196, 198, 198), None)
for i in range(16): q = x + i * 128 + 20; c.polygon([(q, y + 60), (q + 50, y + 60), (q + 50, y + 76), (q + 88, y + 48), (q + 50, y + 20), (q + 50, y + 36), (q, y + 36)], ROUGE)
# usure : voile de poussière, coins ternis, petites rayures
g = Image.effect_noise((W // 8, H // 8), 46).resize((W, H), Image.BICUBIC).filter(ImageFilter.GaussianBlur(5)); f = Image.effect_noise((W, H), 26); col = Image.blend(col, Image.merge('RGB', [ImageChops.multiply(b, g.point(lambda v: min(255, 150 + v // 2))) for b in col.split()]), .55); col = Image.blend(col, Image.new('RGB', (W, H), (150, 146, 138)), .10)
d = ImageDraw.Draw(col, 'RGBA'); e = ImageDraw.Draw(rug)
for _ in range(420): a, b = hasard.randrange(W), hasard.randrange(H); l, t = hasard.randint(8, 60), hasard.uniform(-1, 1); d.line((a, b, a + l, b + l * t), (190, 188, 182, hasard.randint(20, 70)), 1); e.line((a, b, a + l, b + l * t), 170, 1)
rug = ImageChops.add(rug, g.point(lambda v: abs(v - 128) // 2)); rel = ImageChops.add(rel, f.point(lambda v: 128 + (v - 128) // 14), 1, -128)
n = Image.new('L', (W, H), 255); s = 255 * 8 / 5; K = lambda k: rel.filter(ImageFilter.Kernel((3, 3), k, scale=s / 128, offset=128)); col.save(os.path.join(F, 'GE_PLAQUES_col.png')); Image.merge('RGBA', (n, rug, met, n)).save(os.path.join(F, 'GE_PLAQUES_roughmet.png'))
Image.merge('RGBA', (K((1, 0, -1, 2, 0, -2, 1, 0, -1)), K((1, 2, 1, 0, 0, 0, -1, -2, -1)), n, n)).save(os.path.join(F, 'GE_PLAQUES_nrm.png')); print('GE_PLAQUES', W, H)
