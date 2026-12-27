# Images de la notice : découpe de chaque bloc de boutons, recadrages, captures. py outils/notice_images.py <dossier des images annotées> <liste des captures>
import json, os, sys, glob
from PIL import Image
RAC = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); SORT = RAC + '/docs/notice/img/'; ann, liste = sys.argv[1:3]
for d in ('blocs', 'poste', 'jeu', 'vues'): os.makedirs(SORT + d, exist_ok=True)
def ecrire(im, nom, large=1400, q=86):
    im = im.convert('RGB')
    if im.width > large: im = im.resize((large, round(im.height * large / im.width)), Image.LANCZOS)
    im.save(SORT + nom + '.jpg', quality=q)
# origine de chaque planche, dans le repère où les blocs sont décrits (outils/textures/gravures_donnees.mjs)
ORIG = dict(PLAFOND_AVANT=(-.30, -.45), PLAFOND_ARRIERE=(-.30, -.05), PYLONE_AVANT=(-.242, -.040), PYLONE_ARRIERE=(-.242, -.42), CONSOLE_AUDIO=None)
pj = json.load(open(RAC + '/textures/gravures/projection.json', encoding='utf8'))['planches']
for p, o in ORIG.items():
    if not o: continue
    im = Image.open(f'{RAC}/textures/apercu_gravures_{p.lower()}.png'); L, H = pj[p]['taille']; k = im.width / L
    for i, z in enumerate(pj[p]['zone_utile']):
        g = (z['x'] - z['w'] / 2 - o[0]) * k; b = im.height - (z['y'] - z['h'] / 2 - o[1]) * k
        ecrire(im.crop([round(v) for v in (g, b - z['h'] * k, g + z['w'] * k, b)]), f'blocs/{p.lower()}_{i}', 760, 90)
for p in ('bandeau_centre', 'bandeau_gauche', 'bandeau_droite', 'colonne_secours', 'colonne_train', 'lateral_gauche', 'lateral_droit', 'console_radios', 'console_audio', 'console_haut', 'console_laterale_gauche'):
    im = Image.open(f'{RAC}/textures/apercu_gravures_{p}.png').convert('RGB'); ecrire(im, 'blocs/' + p, 1500, 90)
for f in 'p1_courant p2_moteurs p3_fin p4_roulage p5_mission plan_plafond plan_pylone autres_bandeau autres_planche autres_operateur e1_ecrans e2_poste e3_radar'.split(): ecrire(Image.open(f'{ann}/{f}.png'), 'poste/' + f, 1600)
for f in glob.glob(RAC + '/rendus/belles/essais/v*.png'):
    n = os.path.basename(f)[:-4]
    if n[:3] not in ('v06', 'v07'): ecrire(Image.open(f), 'vues/' + n, 1400, 92)
for n in ('croisiere', 'approche'): ecrire(Image.open(f'{SORT}ecrans/vth_{n}.png').crop((490, 90, 1730, 1000)), 'ecrans/vth_' + n, 1240, 92)  # symboles petits au milieu de l'image
if liste != '-':
    L = {l.split(' ', 1)[0]: l.split(' ', 1)[1].strip() for l in open(liste, encoding='utf8') if ' ' in l}
    for a in sys.argv[3:]:  # <numéro ou fichier>=<nom>=<gauche,haut,droite,bas en parts>
        f, nom, c = a.split('=') if a.count('=') == 2 else (*a.split('='), '0,0,1,1'); im = Image.open(L.get(f, f)); c = [float(v) for v in c.split(',')]
        ecrire(im.crop((round(c[0] * im.width), round(c[1] * im.height), round(c[2] * im.width), round(c[3] * im.height))), 'jeu/' + nom, 1600, 90)
# clavier du FMS, coin haut gauche du plan du pylône
Image.open(SORT + 'poste/plan_pylone.jpg').crop((36, 36, 520, 376)).save(SORT + 'poste/clavier_fms.jpg', quality=93)
