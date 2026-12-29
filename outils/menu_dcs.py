"""Images du menu principal de DCS : mod/Skins/1. py outils/menu_dcs.py [icones|fonds]
Sources : export/menu/logo1.png (icône), logo3.png (nom), export/teaser/travail/menu/m31_8K.png (fond), lagune_8K.png (chargement et plan de vol)."""
import os, sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops, ImageEnhance
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S = os.path.join(R, 'export', 'menu'); V = os.path.join(R, 'export', 'teaser', 'travail', 'menu'); D = os.path.join(R, 'mod', 'Skins', '1'); os.makedirs(D + '/ME', exist_ok=True)
quoi = sys.argv[1:] or ['icones', 'fonds']; HD = Image.Resampling.LANCZOS; TAILLE = (2560, 2048)
def net(i):
    """Rogne au bord visible ; la transparence du générateur s'arrête à 254."""
    a = i.getchannel('A').point(lambda v: 255 if v > 250 else v); i.putalpha(a); return i.crop(a.point(lambda v: 255 if v > 24 else 0).getbbox())
if 'icones' in quoi:
    b = net(Image.open(S + '/logo1.png').convert('RGBA')); n = 86 * 8
    def icone(t, marge, cadre=None, gris=False):
        g = t * 8; c = Image.new('RGBA', (g, g)); m = marge * 8; j = b.copy(); j.thumbnail((g - 2 * m, g - 2 * m), HD); x, y = (g - j.width) // 2, (g - j.height) // 2; f = Image.new('L', (g, g)); f.paste(j.getchannel('A'), (x, y))
        if cadre:   # liseré lumineux qui suit le contour
            coul, fort = cadre; e = f.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.MaxFilter(9)); h = f.filter(ImageFilter.GaussianBlur(14)).point(lambda v: min(255, int(v * fort))); c.paste(Image.new('RGBA', (g, g), coul + (255,)), (0, 0), h); c = Image.alpha_composite(c, Image.composite(Image.new('RGBA', (g, g), coul + (255,)), Image.new('RGBA', (g, g)), e))
        if gris: k = j.getchannel('A'); j = ImageEnhance.Color(j).enhance(.1); j = ImageEnhance.Brightness(j).enhance(.7); j.putalpha(k)
        l = Image.new('RGBA', (g, g)); l.paste(j, (x, y)); return Image.alpha_composite(c, l).resize((t, t), HD).filter(ImageFilter.UnsharpMask(.6, 60, 0))
    for f, i in (('icon', icone(86, 4)), ('icon_select', icone(86, 4, ((90, 175, 255), 1.0))), ('icon_active', icone(86, 4, ((255, 255, 255), 1.4))), ('icon_buy', icone(86, 4, gris=True)), ('icon 76x76', icone(76, 2)), ('icon-38x38', icone(38, 0))): i.save(f'{D}/{f}.png')
    m = net(Image.open(S + '/logo3.png').convert('RGBA')); m.thumbnail((248, 120), HD); c = Image.new('RGBA', (256, 128)); c.paste(m, ((256 - m.width) // 2, (128 - m.height) // 2)); c.save(D + '/ME/MainMenulogo.png')
    p = Image.new('RGB', (1000, 260), (45, 52, 60)); x = 10
    for f in ('icon', 'icon_select', 'icon_active', 'icon_buy', 'icon 76x76', 'icon-38x38', 'ME/MainMenulogo'): i = Image.open(f'{D}/{f}.png'); p.paste(i, (x, 10), i); x += i.width + 12
    i = Image.open(D + '/icon.png'); p.paste(i.resize((140, 140)), (10, 110), i.resize((140, 140))); p.save(S + '/vu_icones.png')
if 'fonds' in quoi:
    Image.MAX_IMAGE_PIXELS = None; f = Image.open(V + '/m31_8K.png').convert('RGB').resize(TAILLE, HD); f.save(D + '/ME/base-menu-window.png', optimize=True); f.save(D + '/ME/BackGround-GlobalEye_FR.png', optimize=True)
    if not os.path.exists(V + '/lagune_8K.png'): sys.exit('lagune absente')
    l = Image.open(V + '/lagune_8K.png').convert('RGB'); L, H = TAILLE; k = l.resize((L, L * 9 // 16), HD); n = Image.new('RGB', TAILLE); b = int(H * .30); y = int(k.height * .597 - b / 2); n.paste(k.crop((0, y, L, y + b)), (0, (H - b) // 2)); n.save(D + '/ME/loading-window.png', optimize=True)
    c = l.crop((1200, 0, 1200 + l.height, l.height)).resize((1024, 1024), HD); c.save(D + '/ME/briefing-map-default.png', optimize=True)
for r, _, F in os.walk(D):
    for f in F: q = os.path.join(r, f); print(os.path.relpath(q, D), Image.open(q).size, Image.open(q).mode, os.path.getsize(q) // 1024, 'Ko')
