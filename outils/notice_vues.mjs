// Vues de la notice : nom de l'image, écran du poste, état de l'avion (banc), paramètres forcés.
const bas = (n, nom, etat, plus = {}) => ({ nom, ecran: 'ECRAN_4', etat, plus: { PAGE_BAS: n, ...plus } });
export const VUES = [
	{ nom: 'pfd_croisiere', ecran: 'ECRAN_1' }, { nom: 'pfd_missile', ecran: 'ECRAN_1', plus: { CM_ALERTE: 2, CM_ALERTE_T: 'MISSILE IR  7 H  3.2 NM', CM_CONSEIL: 1, CM_CONSEIL_T: 'FLARES', CM_CONSEIL_OK: 1, CM_CONSEIL_R: 'IR MISSILE' } }, { nom: 'pfd_approche', ecran: 'ECRAN_1', etat: 'approche' }, { nom: 'pfd_sol', ecran: 'ECRAN_1', etat: 'sol' }, { nom: 'pfd_froid', ecran: 'ECRAN_1', etat: 'froid' },
	{ nom: 'eicas_croisiere', ecran: 'ECRAN_2' }, { nom: 'eicas_approche', ecran: 'ECRAN_2', etat: 'approche' }, { nom: 'eicas_sol', ecran: 'ECRAN_2', etat: 'sol' }, { nom: 'eicas_froid', ecran: 'ECRAN_2', etat: 'froid' }, { nom: 'eicas_panne', ecran: 'ECRAN_2', etat: 'panne' }, { nom: 'eicas_demarrage', ecran: 'ECRAN_2', etat: 'demarrage' },
	bas(0, 'bas_carte'), bas(0, 'bas_menu', 'croisiere', { MENU_BAS: 1, MENU_CHOIX: 6 }),
	...[[1, 'status'], [2, 'engines'], [3, 'ac'], [4, 'dc'], [5, 'hyd'], [6, 'fuel'], [7, 'bleed'], [8, 'antiice'], [9, 'flt'], [10, 'doors'], [11, 'gear'], [12, 'oxy'], [13, 'apu'], [14, 'comnav'], [15, 'check'], [17, 'fpl'], [18, 'wxr'], [19, 'traffic'], [20, 'terrain'], [21, 'camera'], [22, 'erieye'], [23, 'eo'], [24, 'esm'], [25, 'l16'], [26, 'autoprot']].map(([n, t]) => bas(n, 'bas_' + String(n).padStart(2, '0') + '_' + t)),
	bas(3, 'panne_ac', 'panne'), bas(5, 'panne_hyd', 'panne'), bas(2, 'panne_eng', 'panne'), bas(15, 'sol_check', 'sol'), bas(11, 'appr_gear', 'approche'), bas(14, 'appr_comnav', 'approche'), bas(13, 'sol_apu', 'demarrage'), bas(13, 'froid_apu', 'froid'), bas(14, 'demarrage_comnav', 'demarrage'),
	{ nom: 'vth_croisiere', ecran: 'VERRE_VISEUR', large: 2200 }, { nom: 'vth_approche', ecran: 'VERRE_VISEUR', etat: 'approche', large: 2200 },
	{ nom: 'secours', ecran: 'ECRAN_SECOURS', large: 512 }, { nom: 'lat_g', ecran: 'ECRAN_LAT_G', large: 900 }, { nom: 'lat_d', ecran: 'ECRAN_LAT_D', large: 900 },
	{ nom: 'radio_com', ecran: 'AFF_RADIO_G', large: 520 }, { nom: 'pa_1', ecran: 'AFF_PA_1', large: 460 }, { nom: 'pa_2', ecran: 'AFF_PA_2', large: 460 }, { nom: 'pa_3', ecran: 'AFF_PA_3', large: 460 }, { nom: 'pa_4', ecran: 'AFF_PA_4', large: 460 },
	{ nom: 'boot', ecran: 'ECRAN_4', etat: 'froid', plus: { BOOT_ECRAN_4: 0.8, ALIM_ECRAN_4: 0 } }, { nom: 'mire', ecran: 'ECRAN_1', etat: 'froid', plus: { BOOT_ECRAN_1: 0.2, ALIM_ECRAN_1: 0 } },
];
// postes arrière : états simulés par « luae outils/essai_operateurs.lua efm/build/etats/op<n>.txt <n> », n = page de l'écran du bas (0, 19, 22 à 26)
const D = ['efm/build/etats/op0.txt'];
[['air', 1], ['surface', 2], ['esm', 3], ['optronique', 4], ['l16', 5]].forEach(([t, i]) => VUES.push({ nom: 'op_' + t, ecran: 'ECRAN_OP_' + i, dump: D, large: 1360 }));
VUES.push({ nom: 'op_boot', ecran: 'ECRAN_OP_1', dump: D, plus: { BOOT_ECRAN_OP_1: 0.85, ALIM_ECRAN_OP_1: 0 } },
	{ nom: 'op_menu', ecran: 'ECRAN_OP_1', dump: D, plus: { OPS1_MENU: 4, OPS1_ACTION: 3 } }, { nom: 'op_menu2', ecran: 'ECRAN_OP_3', dump: D, plus: { OPS3_MENU: 4, OPS3_ACTION: 47 } }, { nom: 'op_radios', ecran: 'ECRAN_OP_1', dump: D, plus: { OPS1_MENU: 1 } },
	{ nom: 'op_radio', ecran: 'AFF_OP_RADIO_1', dump: D, large: 500 }, { nom: 'op_inter', ecran: 'AFF_OP_INTER_1', dump: D, large: 440 }, { nom: 'op_haut', ecran: 'AFF_OP_HAUT_1', dump: D, large: 500 }, { nom: 'op_chrono', ecran: 'AFF_OP_CHRONO_1', dump: D, large: 640 });
for (const v of VUES) { const m = v.nom.match(/^bas_(19|22|23|24|25|26)_/); if (m) v.dump = ['efm/build/etats/op' + m[1] + '.txt']; }
for (const v of VUES) if (/^AFF_OP/.test(v.ecran)) v.plus = { ['ALIM_' + v.ecran]: 1, EOP1_CHRONO: '02:35', CDE_CASQUE_OP1: 1, EOP1_LIGNE: 3, EOP1_AVEC: 'HEARD BY P C 2 4' };
VUES.push({ nom: 'radio_com2', ecran: 'AFF_RADIO_D', large: 520 }, { nom: 'radio_nav', ecran: 'AFF_RADIO_G', etat: 'approche', large: 520, plus: { RADIO_G_PAGE: 3, NAV1_MANUEL: 0 } }, { nom: 'radio_atc', ecran: 'AFF_RADIO_G', large: 520, plus: { RADIO_G_PAGE: 5 } },
	...[1, 2, 3, 4].map(k => ({ nom: 'lat_' + k, ecran: 'ECRAN_LAT_G', large: 900, plus: { PAGE_LAT_G: k, LUM_LAT_G_ECLAIRAGE_PLANCHE: 0.7, LUM_LAT_G_ECLAIRAGE_ECRANS: 1, LUM_LAT_G_ECLAIRAGE_SOL: 0.4, LUM_ECLAIRAGE_PYLONE: 0.7, VOLUME_SATCOM: 0.6, ATC_CODE: 1000, S_VOL_MIN: 47 } })));
VUES.push({ nom: 'bas_saisie', ecran: 'ECRAN_4', plus: { PAGE_BAS: 0, FMS_VU: 1, FMS_SAISIE: 'KUTAISI', FMS_MSG: ' ' } });
// FMS, ILS, TACAN : états gardés par « luae outils/essai_fms.lua images »
for (const n of ['vide', 'formulaire', 'erreur', 'mgrs', 'actions', 'effacer', 'inconnu', 'plan', 'terrains', 'pistes', 'ils_loin', 'ils_recu', 'sans_ils', 'stations', 'tacan', 'tacan_loin']) VUES.push({ nom: 'fms_' + n, ecran: 'ECRAN_4', plus: { PAGE_BAS: 17 }, dump: ['efm/build/etats/fms_' + n + '.txt'] });
// transpondeur et IFF ; affichage du panneau radio, touche ATC2
const X = { XPDR_ETAT: 1, XPDR_M1: -1, XPDR_M2: 1234, XPDR_M3: 1000, XPDR_MC: 1, XPDR_M4: 1, XPDR_CLE: 1, XPDR_URG: 0, XPDR_ALERTE: 0, XPDR_LIGNE: 3, XPDR_ON1: 0, XPDR_ON2: 1, XPDR_ON3: 1, XPDR_ONC: 1, XPDR_ACT1: 0, XPDR_ACT2: 1234, XPDR_ATT1: 0, XPDR_ATT2: 1235, XPDR_SEL4: 2, XPDR_ATT4: 3, IFF_MARCHE: 1, IFF_AMIS: 3, IFF_MUETS: 2, IFF_SOURCE: 2 };
VUES.push({ nom: 'bas_27_iff', ecran: 'ECRAN_4', plus: { PAGE_BAS: 27, ...X } }, { nom: 'radio_atc2', ecran: 'AFF_RADIO_G', large: 520, plus: { RADIO_G_PAGE: 6, ...X } });
for (const v of VUES) if (v.nom === 'op_menu') v.plus.EOP1_AIDE = 'CHANNEL KNOB: ACTION    PUSH: EXECUTE'; else if (v.nom === 'op_radios') v.plus.EOP1_AIDE = 'CHANNEL KNOB: RADIO    PUSH: TRANSMIT ON IT';
