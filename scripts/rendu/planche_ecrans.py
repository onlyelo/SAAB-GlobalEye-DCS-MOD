"""Planche des ecrans du modele 3D avec les vraies pages du jeu (docs/notice/img/ecrans). py scripts/rendu/planche_ecrans.py <sortie.png>"""
import json, os, sys
from PIL import Image
R = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')); E = R + '/docs/notice/img/ecrans/'
A = Image.open(R + '/textures/finales/INT_ECRANS_emi.png').convert('RGB'); J = json.load(open(R + '/textures/gravures/ecrans.json'))['ecrans']; W = A.width
P = dict(ECRAN_1='rendu_pfd', ECRAN_2='eicas_croisiere', ECRAN_3='rendu_pfd', ECRAN_4='rendu_nav', ECRAN_OP_1='clic_air', ECRAN_OP_2='clic_surface', ECRAN_OP_3='op_esm', ECRAN_OP_4='op_optronique', ECRAN_OP_5='clic_l16',
         ECRAN_SECOURS='secours', ECRAN_LAT_G='lat_g', ECRAN_LAT_D='lat_d', AFF_RADIO_G='radio_com', AFF_RADIO_D='radio_com2', CONS_RADIO='op_radio', CONS_INTERPHONE='op_inter', CONS_CHRONO='op_chrono', CONS_HAUT='op_haut')
for n, f in P.items():
    if not os.path.exists(E + f + '.png'): print('MANQUE', f); continue
    u0, v0, u1, v1 = J[n]; x0, y0, x1, y1 = (round(q * W) for q in (u0, 1 - v1, u1, 1 - v0)); i = Image.open(E + f + '.png').convert('RGB'); print(n, i.size, (x1 - x0, y1 - y0))
    A.paste(i.resize((x1 - x0 + 2, y1 - y0 + 2), Image.LANCZOS), (x0 - 1, y0 - 1))
A.save(sys.argv[1])
