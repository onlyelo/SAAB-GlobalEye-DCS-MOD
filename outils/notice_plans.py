"""Planches annotees de la notice, a partir des vraies vues du poste. py outils/notice_plans.py <dossier des plans>
Les plans viennent de scripts/blender/apercu_poste.py (vues plan_*) : <prefixe>_plan_<nom>.jpg et .json (place de chaque commande). Sortie : docs/notice/img/poste et blocs."""
import glob, json, os, sys
from PIL import Image, ImageDraw, ImageEnhance, ImageFont
RAC = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); SORT = RAC + '/docs/notice/img/'; D = sys.argv[1]; FOND, OR, BLEU, BLANC = '#191a1d', '#ff981f', '#8fd0ff', '#f4f3ee'
P = {}
for f in glob.glob(D + '/*_plan_*.json'):
    n = os.path.basename(f)[:-5].split('_plan_')[1]; im = ImageEnhance.Contrast(ImageEnhance.Brightness(Image.open(f[:-4] + 'jpg').convert('RGB')).enhance(1.32 if n == 'plafond' else 1.08)).enhance(1.08); P[n] = (im, {k: [v[0] * im.width, v[1] * im.height, v[2] * im.width, v[3] * im.height] for k, v in json.load(open(f)).items()})
def police(h, gras=False): return ImageFont.truetype('C:/Windows/Fonts/' + ('bahnschrift.ttf'), h)
def boite(plan, noms, m=0):
    R = [P[plan][1][n] for n in noms]; return [min(r[0] for r in R) - m, min(r[1] for r in R) - m, max(r[2] for r in R) + m, max(r[3] for r in R) + m]
def vignette(plan, zone, larg, etapes, titre, ou, m=(16, 34, 16, 14)):
    """zone : [x0, y0, x1, y1] en parts du plan ; etapes : [(numero, commande ou groupe de commandes, (marges en px du plan : gauche, haut, droite, bas))]"""
    im, J = P[plan]; z = [zone[0] * im.width, zone[1] * im.height, zone[2] * im.width, zone[3] * im.height]; k = larg / (z[2] - z[0]); v = im.crop([round(c) for c in z]).resize((larg, round((z[3] - z[1]) * k)), Image.LANCZOS); d = ImageDraw.Draw(v); r = 25
    for e in etapes:
        n, c, g = (*e, m)[:3]; b = boite(plan, (c,) if isinstance(c, str) else c); q = [(b[0] - g[0] - z[0]) * k, (b[1] - g[1] - z[1]) * k, (b[2] + g[2] - z[0]) * k, (b[3] + g[3] - z[1]) * k]; q = [max(3, q[0]), max(3, q[1]), min(v.width - 4, q[2]), min(v.height - 4, q[3])]
        d.rounded_rectangle(q, 10, outline=OR, width=5); x, y = min(q[2], v.width - r - 2), min(q[3] - 8, v.height - r - 2)
        d.ellipse((x - r, y - r, x + r, y + r), fill=OR, outline='black', width=2); d.text((x, y + 1), str(n), font=police(32), fill='black', anchor='mm')
    s = Image.new('RGB', (larg, v.height + 84), FOND); d = ImageDraw.Draw(s); d.text((2, 0), titre, font=police(38), fill=BLANC); d.text((2, 46), ou, font=police(26), fill=OR); s.paste(v, (0, 84)); return s
def planche(nom, colonnes, larg=780, q=88):
    """colonnes : liste de listes de vignettes, posees de haut en bas"""
    H = max(sum(v.height + 34 for v in c) for c in colonnes); s = Image.new('RGB', (len(colonnes) * (larg + 28) + 28, H + 24), FOND)
    for i, c in enumerate(colonnes):
        y = 26
        for v in c: s.paste(v, (28 + i * (larg + 28), y)); y += v.height + 34
    s.save(SORT + 'poste/' + nom + '.jpg', quality=q); print(nom, s.size)
def plan(nom, source, zone, L, large=1600, r=21):
    """plan general avec une pastille numerotee par panneau : L = [(numero, x, y)] en parts du plan"""
    im = P[source][0]; z = [zone[0] * im.width, zone[1] * im.height, zone[2] * im.width, zone[3] * im.height]; k = large / (z[2] - z[0]); v = im.crop([round(c) for c in z]).resize((large, round((z[3] - z[1]) * k)), Image.LANCZOS); d = ImageDraw.Draw(v)
    for n, x, y in L:
        x, y = (x * im.width - z[0]) * k, (y * im.height - z[1]) * k; w = r + 4; d.rounded_rectangle((x - w, y - r, x + w, y + r), 7, fill=OR, outline='black', width=2); d.text((x, y + 1), str(n), font=police(32), fill='black', anchor='mm')
    v.save(SORT + 'poste/' + nom + '.jpg', quality=88); print(nom, v.size)
exec(open(os.path.join(RAC, 'outils', 'notice_plans_liste.py'), encoding='utf8').read())
