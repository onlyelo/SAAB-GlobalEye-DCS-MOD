// L'écran d'un poste arrière, 1360 x 892 points. Boutons : la vraie table du mod (boutons.json). Dessin et gestes refaits ici.
const COL = { fond: '#05090d', pan: '#0c151c', pan2: '#172733', trait: '#3a505f', inactif: '#708492', gris: '#9aa9b4', blanc: '#f0f4f6', vert: '#41e374', cyan: '#41cdf5', mag: '#f270e8', ambre: '#ffb22e', rouge: '#ff4a3d', noir: '#000', choix: '#1f5673', jaune: '#ffe15a', bleu: '#5cc8ff' };
const IDC = [0, 'jaune', 'bleu', 'rouge', 'vert'], IDN = ['', 'UNKNOWN', 'FRIEND', 'HOSTILE', 'NEUTRAL'], CASE = 1360 / 30, RANG = 26.25, CX = 589, CY = 447, PORTEES = [10, 20, 40, 80, 160, 240, 320];
let BT, cv, c, poste = 1, page = 1, FONDS = [];
const O = {}, C = {}, V = {};
function reglagesDepart() {
  Object.assign(O, { PORTEE: 160, LIB: 0, GX: 0, GZ: 0, MASQ: 0, ETIQ: 2, TRAI: 1, LIGN: 2, RTEV: 1, GRIL: 1, DETA: 1, PANN: 0, BAND: 0, FOND: 2, SURF: 1, ECOU: 0, CAM: 0, SOL: 0, MENU: 3, ACTION: 1, RADIO: 1, EMIS: 1, SEL: 0, REF: 0, EMET: 0, CUR: null, DZ: 0, OXY: 0, MODE: 2, LIGNE: 2 });
  Object.assign(C, { AUD_VHF1: 1, AUD_UHF1: 1, AUD_INT1: 1, AUD_L16: 1, AUD_LAMPE: 0, AUD_ESSAI: 0, AUD_ALERTE: 0 });
  Object.assign(V, { LUM_ECRAN: .8, RADAR: 3, IFFC: 0, CMM: 1, PROG: 0, JAM: 0, FLR: 120, CHF: 120, CAMP: 4, VOL: [0, .6, .3, .7, .3, .6, .5, .5, .4], LUM: [0, .5, .4, .5, .4], CHRONO: 0, CHR: 0, msg: '', msgT: 0, saisie: '', marques: [], bull: { x: -284.9e3, z: 683.8e3 }, appel: 0, largeur: 0, iffT: [] });
  Object.assign(CAM, { mode: 1, az: 25, el: -10, champ: 10, voie: 1, con: 3, lum: 1.5, sol: null, piste: 0, pip: 0, laser: 0, arme: 0, code: 1688 }); Object.assign(SOLR, { mode: 1, por: 80, axe: 1, large: 1, vue: 1, gel: 0, ligne: 0, image: null, cadre: 10, prochain: null, actif: 0, pose: null });
}
const dire = (t, s = 5) => { V.msg = t; V.msgT = s };
SIM.msg = t => dire(t, 8);
const trouver = n => PISTES.find(q => q.NUM == n), sel = () => trouver(O.SEL), emet = () => EMET.find(e => e.k == O.EMET && e.recu);
const imageSol = () => page == 2 && O.SOL, surCarte = () => page != 4 && !imageSol(), pan = () => imageSol() ? 4 : page == 4 ? 3 : page == 3 ? 2 : 1;
const nomDe = q => q.nom == 'UNK' ? 'TRK ' + q.NUM : q.nom, ALT = q => q.cat == 2 ? 'SEA' : q.cat == 3 ? 'GND' : 'FL' + String(Math.round(q.alt / 100)).padStart(3, '0');
function depuisNous(o) { const v = versPoint(NOUS, o.x, o.z); return { g: v.g, d: v.d / NM } }
function cachee(q) { if (page != 1) return false; const m = O.MASQ; return !!(m & [0, 1, 2, 4, 8][q.id] || q.cat == 2 && m & 16 || q.cat == 3 && m & 32) }
function radarVoit(q) { return q.cat == 1 ? V.RADAR != 2 : V.RADAR != 1 }
function montrees(pg = page) { return PISTES.filter(q => (radarVoit(q) || q.l16 || SIM.t - q.pris < 30) && (pg == 2 ? q.cat > 1 && (O.SURF == 1 || O.SURF == 2 && q.cat == 2 || O.SURF == 3 && q.cat == 3) : pg == 5 ? q.l16 : !cachee(q))).map(q => (q.dn = depuisNous(q), q)).sort((a, b) => a.dn.d - b.dn.d) }

// ---- valeurs lues par les boutons
const LU = {
  P: () => page, N: () => poste, 'E:CARTE': () => +surCarte(), 'E:BANDE': () => O.BAND, 'E:PAN': pan, 'E:IMAGE': () => +!!imageSol(), 'E:CAM': () => O.CAM, 'E:CAMS': () => V.CAMP == poste ? 2 : 1, 'E:D': () => +!!sel(), 'E:QE': () => +!!emet(), 'E:BR': () => +!!(trouver(O.REF) && sel()), 'E:RAD': () => V.RADAR, 'E:MODE': () => O.MODE, 'E:LIGNE': () => O.LIGNE, 'E:OXY': () => O.OXY, 'E:MASQUE': () => 0, 'O:CUR': () => +!!O.CUR,
  'E:F1': () => +!(O.MASQ & 1), 'E:F2': () => +!(O.MASQ & 2), 'E:F3': () => +!(O.MASQ & 4), 'E:F4': () => +!(O.MASQ & 8), 'E:F5': () => +!(O.MASQ & 16), 'E:F6': () => +!(O.MASQ & 32),
  EOP_DZ_N: () => 2, EOP_SOLVUE: () => SOLR.image && SOLR.actif ? 4 : SOLR.mode, EOP_SOLPNM: () => SOLR.por, ORD_SOL_FRZ: () => SOLR.gel, ORD_SOL_AXE: () => SOLR.axe, ORD_SOL_W: () => SOLR.large, ORD_SOL_ORI: () => SOLR.vue, ORD_RADAR_MODE: () => V.RADAR,
  MB_CAM_IMAGE: () => CAM.voie, TUR_MODE: () => CAM.piste ? 3 : 1, TUR_PIP: () => CAM.pip, TUR_CONTRASTE: () => CAM.con, TUR_LUM: () => CAM.lum, LAS_ETAT: () => CAM.laser ? 2 : CAM.arme, ORD_LAS_ARME: () => CAM.arme, ORD_LAS_CODE: () => CAM.code, ORD_IFF_COUPE: () => V.IFFC,
  CM_MODE: () => V.CMM, CM_BROUILLEUR: () => V.JAM, CM_PROG_NOM: () => ['MIXED', 'FLARES', 'CHAFF'][V.PROG], APPEL_POSTE: () => 0, RADIO1_ACTIVE: () => 124, RADIO2_ACTIVE: () => 251
};
function lire(n) {
  if (n in LU) return LU[n](); if (n.startsWith('O:')) return O[n.slice(2)] || 0; if (n.startsWith('C:')) return C[n.slice(2)] || 0;
  let m; if (m = /^E:L(\d+)$/.exec(n)) return LISTE[m[1] - 1] ? 1 : 0; if (m = /^E:VOL(\d)/.exec(n)) return Math.round(V.VOL[m[1]] * 100); if (m = /^E:LUM(\d)/.exec(n)) return Math.round(V.LUM[m[1]] * 100);
  if (n.startsWith('CHRONO_OP')) return V.CHRONO; if (n.startsWith('APPEL_OP')) return +(V.appel > 0); return 0
}
const vrai = s => { const v = lire(s[0]); return v >= s[1] && v <= s[2] };

// ---- vue de la carte
const VUE = { x: 0, z: 0, por: 160, ok: 0 };
const centre = () => O.LIB ? { x: O.GX, z: O.GZ } : NOUS, droite = () => O.PANN ? 1336 : 1086;
function suivreVue(dt) { const q = centre(), f = VUE.ok ? 1 - Math.exp(-dt * 11) : 1; VUE.x += (q.x - VUE.x) * f; VUE.z += (q.z - VUE.z) * f; VUE.por *= Math.pow(O.PORTEE / VUE.por, f); VUE.ok = 1 }
const ech = () => 390 / (VUE.por * NM), px = o => { const k = ech(); return [CX + (o.z - VUE.z) * k, CY - (o.x - VUE.x) * k] }, monde = (x, y) => { const k = ech(); return { x: VUE.x - (y - CY) / k, z: VUE.z + (x - CX) / k } };
function centrer(x, z) { O.LIB = 1; O.GX = x; O.GZ = z }
function glisserCarte(dx, dy) { const q = centre(), k = 390 / (O.PORTEE * NM); centrer(q.x + dy / k, q.z - dx / k); VUE.x = O.GX; VUE.z = O.GZ }

// ---- briques de dessin
const POL = '"Barlow Semi Condensed","Bahnschrift SemiCondensed","Arial Narrow",sans-serif';
function R(x, y, l, h, k) { c.fillStyle = COL[k] || k; c.fillRect(x, y, l, h) }
function B(x, y, l, h, f, t, e = 2) { R(x, y, l, h, t); R(x + e, y + e, l - 2 * e, h - 2 * e, f) }
function T(k, x, y, h, a, t, maxi) { t = String(t); c.font = `600 ${h}px ${POL}`; if (maxi) { const w = c.measureText(t).width; if (w > maxi) c.font = `600 ${h * maxi / w}px ${POL}` } c.fillStyle = COL[k] || k; c.textAlign = a == 'g' ? 'left' : a == 'd' ? 'right' : 'center'; c.textBaseline = 'middle'; c.fillText(t, x, y + h * .04) }
function L(k, pts, e = 2, tir) { c.strokeStyle = COL[k] || k; c.lineWidth = e; c.setLineDash(tir || []); c.beginPath(); pts.forEach((p, i) => i ? c.lineTo(p[0], p[1]) : c.moveTo(p[0], p[1])); c.stroke(); c.setLineDash([]) }
function CE(k, x, y, r, e = 2, tir) { c.strokeStyle = COL[k] || k; c.lineWidth = e; c.setLineDash(tir || []); c.beginPath(); c.arc(x, y, r, 0, 7); c.stroke(); c.setLineDash([]) }
function PO(k, pts) { c.fillStyle = COL[k] || k; c.beginPath(); pts.forEach((p, i) => i ? c.lineTo(p[0], p[1]) : c.moveTo(p[0], p[1])); c.closePath(); c.fill() }
const format = (f, v) => { if (f == '%s') return v; let m = /%(\+?)\.?(\d)?f/.exec(f); const n = (+v).toFixed(m[2] || 0); return f.replace(m[0], (m[1] && v >= 0 ? '+' : '') + n) };
// le GlobalEye détouré (points du modèle 3D du mod)
const FUS = [[945, 0], [931, 11], [900, 23], [860, 33], [820, 38], [410, 38], [245, 14]], COTE = [[[690, 34], [660, 48], [554, 181], [455, 181], [470, 34]], [[554, 181], [388, 388], [352, 395], [455, 181]], [[388, 388], [372, 398], [340, 408], [326, 408], [352, 392]], [[248, 4], [248, 12], [137, 133], [122, 138], [84, 139], [157, 4]], [[426, 46], [426, 86], [412, 92], [370, 93], [279, 79], [279, 54], [300, 44]], [[410, 30], [410, 50], [290, 50], [265, 38], [265, 14]]];
function avion(x, y, taille, cap, k = 'vert') {
  c.save(); c.translate(x, y); c.rotate(cap * D2R); const e = taille / 863, p = (a, b) => [b * e, -(a - 535) * e];
  PO(k, [...FUS.map(q => p(q[0], q[1])), ...FUS.slice(1).reverse().map(q => p(q[0], -q[1]))]); for (const m of COTE) for (const s of [-1, 1]) PO(k, m.map(q => p(q[0], s * q[1]))); PO(k, [p(250, 7), p(130, 5), p(130, -5), p(250, -7)]);
  const l = Math.max(9, 1.1 / e); PO('noir', [p(732, l), p(458, l), p(458, -l), p(732, -l)]); c.restore()
}
function symbole(q, x, y) {
  const k = COL[IDC[q.id]]; c.lineWidth = 2.4; c.strokeStyle = k; c.fillStyle = '#05090d'; c.beginPath();
  if (q.cat == 2) { c.moveTo(x - 13, y - 5); c.lineTo(x + 13, y - 5); c.lineTo(x + 7, y + 7); c.lineTo(x - 7, y + 7); c.closePath() }
  else if (q.cat == 3) { c.rect(x - 9, y - 6, 18, 13); c.moveTo(x - 4, y - 6); c.lineTo(x - 4, y - 10); c.lineTo(x + 4, y - 10); c.lineTo(x + 4, y - 6) }
  else if (q.id == 2) { c.moveTo(x - 9, y + 8); c.lineTo(x - 9, y); c.arc(x, y, 9, Math.PI, 0); c.lineTo(x + 9, y + 8); c.closePath() }
  else if (q.id == 3) { c.moveTo(x - 9, y + 8); c.lineTo(x - 9, y - 2); c.lineTo(x, y - 11); c.lineTo(x + 9, y - 2); c.lineTo(x + 9, y + 8); c.closePath() }
  else if (q.id == 4) { c.moveTo(x, y - 11); c.lineTo(x + 11, y); c.lineTo(x, y + 11); c.lineTo(x - 11, y); c.closePath() }
  else c.rect(x - 9, y - 9, 18, 18);
  c.fill(); c.stroke(); c.fillStyle = k; c.fillRect(x - 1.5, y - 1.5, 3, 3)
}
function coins(x, y, r, k = 'blanc', e = 3) { for (const a of [-1, 1]) for (const b of [-1, 1]) L(k, [[x + a * r, y + b * (r - 8)], [x + a * r, y + b * r], [x + a * (r - 8), y + b * r]], e) }

// ---- carte
const D_TIR = [9, 9];
function dessinerFond() {
  R(93, 57, 1250, 782, '#0d0d0d'); if (O.FOND) {
    const p = O.PORTEE, niv = p > 160 ? 0 : p > 80 ? 1 : p > 40 ? 2 : 3, k = ech(); c.save(); c.globalAlpha = O.FOND == 1 ? .5 : 1; c.imageSmoothingQuality = 'high';
    for (let n = 0; n <= niv; n++) for (const f of FONDS) { if (f.n != n) continue; const [x, y] = px({ x: f.x + f.c / 2, z: f.z - f.c / 2 }), l = f.c * k; if (x > 1340 || y > 840 || x + l < 90 || y + l < 55) continue; if (!f.im) { if (!f.va && (n >= niv - 1)) { f.va = 1; chargerImage(f) } continue } c.drawImage(f.im, x, y, l + .6, l + .6) } c.restore()
  }
}
const ZONES = [{ nom: 'CAP NORTH', k: 'bleu', x: -262e3, z: 724e3, a: 46e3, b: 15e3, r: 62 }, { nom: 'NO FLY', k: 'rouge', x: -176e3, z: 770e3, a: 62e3, b: 30e3, r: 100 }];
let PLACES = [];
function dessinerCarte() {
  const Xd = droite(), k = ech(); c.save(); c.beginPath(); c.rect(93, 57, Xd - 93, 781); c.clip(); dessinerFond(); const A = px(NOUS), por = O.PORTEE, noms = [];
  if (O.GRIL) { const pas = por * NM / 2, kk = k; c.globalAlpha = .55; for (let z = Math.floor((VUE.z - 700 / kk) / pas) * pas; z < VUE.z + 900 / kk; z += pas) { const x = CX + (z - VUE.z) * kk; L('trait', [[x, 57], [x, 838]], 1.3) } for (let x = Math.floor((VUE.x - 420 / kk) / pas) * pas; x < VUE.x + 420 / kk; x += pas) { const y = CY - (x - VUE.x) * kk; L('trait', [[93, y], [Xd, y]], 1.3) } c.globalAlpha = 1 }
  for (const f of [.5, 1]) { const r = por * f * NM * k; CE('#7e909c', A[0], A[1], r, 1.6, D_TIR); T('cyan', A[0], A[1] - r + 12, 17, 'm', por * f); T('cyan', A[0], A[1] + r - 12, 17, 'm', por * f) }
  if (O.DETA) { for (const t of TERRAINS) { const p = px({ x: t[1] * 1e3, z: t[2] * 1e3 }); CE('cyan', p[0], p[1], 6, 1.8); L('cyan', [[p[0] - 9, p[1]], [p[0] + 9, p[1]]], 1.8); if (por <= 160) noms.push([p, t[0], 'cyan']) } for (const v of VILLES) { if (por > 160 && v[3] > 4) continue; const p = px({ x: v[1] * 1e3, z: v[2] * 1e3 }); R(p[0] - 2, p[1] - 2, 5, 5, 'gris'); if (!noms.some(n => Math.hypot(n[0][0] - p[0], n[0][1] - p[1]) < 34)) noms.push([p, v[0], 'gris']) } }
  if (!O.DZ) for (const q of ZONES) { const p = px(q); c.save(); c.translate(p[0], p[1]); c.rotate((q.r - 90) * D2R); c.strokeStyle = COL[q.k]; c.globalAlpha = .75; c.lineWidth = 1.8; c.beginPath(); c.ellipse(0, 0, q.a * k, q.b * k, 0, 0, 7); c.stroke(); c.restore(); T(q.k, p[0], p[1] + (q.k == 'rouge' ? -1 : 1) * 4, 15, 'm', q.nom) }
  if (O.RTEV) { const w = ROUTE.map(q => px({ x: q[1], z: q[2] })); L('blanc', [...w, w[0]], 1.4); w.forEach((p, i) => { PO(i == NOUS.pt ? 'mag' : 'blanc', [[p[0], p[1] - 8], [p[0] + 8, p[1]], [p[0], p[1] + 8], [p[0] - 8, p[1]]]); PO('noir', [[p[0], p[1] - 4], [p[0] + 4, p[1]], [p[0], p[1] + 4], [p[0] - 4, p[1]]]); T('blanc', p[0] + 12, p[1] + 14, 15, 'g', ROUTE[i][0]) }) }
  for (const s of [-1, 1]) for (const b of [0, 180]) { const a = (NOUS.cap + b + s * 15) * D2R; L('rgba(65,170,90,.34)', [A, [A[0] + Math.sin(a) * 1500, A[1] - Math.cos(a) * 1500]], 1.4) }
  if (O.ECOU || page == 3) dessinerEcoute(A, k);
  const l = montrees(), S = sel();
  if (O.TRAI) for (const q of l) q.hist.forEach((h, i) => { if (i) { const p = px({ x: h[0], z: h[1] }); c.globalAlpha = .75 * (1 - i / 25); R(p[0] - 1.5, p[1] - 1.5, 3, 3, IDC[q.id]) } }); c.globalAlpha = 1;
  if (O.LIGN) for (const q of l) if (q.id == 3 && q.cat == 1 && (O.LIGN == 2 || q == S)) L('rouge', [A, px(q)], q == S ? 4 : 1.6);
  if (V.trans) { const a = trouver(V.trans[0]), b = trouver(V.trans[1]); if (a && b) L('vert', [px(a), px(b)], 2, [4, 5]) }
  if (O.CAM && CAM.voie) { const a = (NOUS.cap + CAM.az) * D2R; if (CAM.sol || CAM.piste) { const p = px(CAM.piste ? trouver(CAM.piste) || NOUS : CAM.sol); L('mag', [A, p], 1.6); PO('mag', [[p[0], p[1] - 9], [p[0] + 9, p[1]], [p[0], p[1] + 9], [p[0] - 9, p[1]]]); PO('noir', [[p[0], p[1] - 5], [p[0] + 5, p[1]], [p[0], p[1] + 5], [p[0] - 5, p[1]]]) } else L('mag', [A, [A[0] + Math.sin(a) * 200, A[1] - Math.cos(a) * 200]], 1.6, D_TIR) }
  const a = NOUS.cap * D2R; L('cyan', [[A[0] + Math.sin(a) * 34, A[1] - Math.cos(a) * 34], [A[0] + Math.sin(a) * 230, A[1] - Math.cos(a) * 230]], 2, D_TIR); avion(A[0], A[1], 62, NOUS.cap);
  V.marques.forEach((m, i) => { const p = px(m); PO('noir', [p, [p[0] - 14, p[1] - 38], [p[0] + 14, p[1] - 38]]); PO('ambre', [[p[0], p[1] - 3], [p[0] - 11, p[1] - 36], [p[0] + 11, p[1] - 36]]); T('noir', p[0], p[1] - 28, 16, 'm', i + 1) });
  PLACES = [[A[0] - 24, A[1] - 24, A[0] + 24, A[1] + 24]]; const vus = []; for (const q of l) { const p = px(q); if (p[0] > 80 && p[0] < Xd + 10 && p[1] > 45 && p[1] < 850) { vus.push([q, p]); PLACES.push([p[0] - 11, p[1] - 11, p[0] + 11, p[1] + 11]) } }
  vus.sort((a, b) => (b[0] == S) - (a[0] == S) || (b[0].id == 3) - (a[0].id == 3));
  for (const [q, p] of vus.slice().reverse()) { const a = q.cap * D2R, v = q.cat == 1 ? 14 + q.vit / 18 : 18; L(IDC[q.id], [p, [p[0] + Math.sin(a) * v, p[1] - Math.cos(a) * v]], 2); symbole(q, p[0], p[1]); if (q == S) coins(p[0], p[1], 19); if (q.NUM == O.REF) CE('cyan', p[0], p[1], 20, 3) }
  for (const [q, p] of vus) if (O.ETIQ || q == S) etiquette(p, nomDe(q), O.ETIQ == 1 ? '' : ALT(q) + ' ' + Math.round(q.vit) + (q.cat == 1 ? 'K' : ' KT'), IDC[q.id], Xd, q);
  for (const [p, t, k] of noms) { c.font = `600 16px ${POL}`; const l = c.measureText(t).width; for (const [x, y] of [[p[0] + 11, p[1] - 9], [p[0] - 11 - l, p[1] - 9], [p[0] - l / 2, p[1] + 9], [p[0] - l / 2, p[1] - 27]]) if (x > 96 && x + l < Xd && y > 60 && !(x < 160 && y < 105) && !PLACES.some(r => x < r[2] && x + l > r[0] && y < r[3] && y + 18 > r[1])) { PLACES.push([x, y, x + l, y + 18]); T(k, x, y + 9, 16, 'g', t); break } }
  if (SIM.tir) { const p = px(SIM.tir); PO('blanc', [[p[0], p[1] - 5], [p[0] + 5, p[1]], [p[0], p[1] + 5], [p[0] - 5, p[1]]]) }
  const M = SIM.missile; if (M) { const p = px(M); L('rouge', [px({ x: M.x0, z: M.z0 }), p], 4); CE('rouge', p[0], p[1], 15, 3); PO('blanc', [[p[0], p[1] - 7], [p[0] + 7, p[1]], [p[0], p[1] + 7], [p[0] - 7, p[1]]]); T('rouge', p[0] + 22, p[1], 18, 'g', 'RADAR ' + (versPoint(NOUS, M.x, M.z).d / NM).toFixed(1) + ' NM') }
  const f = trouver(O.REF); if (f && S && f != S) { const a = px(f), b = px(S), v = versPoint(f, S.x, S.z); L('noir', [a, b], 6); L('cyan', [a, b], 3); bulle((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, cap3(v.g) + '/' + Math.round(v.d / NM), 'cyan') }
  else if (S && S.id == 3 && O.LIGN && l.includes(S)) { const p = px(S), d = depuisNous(S); bulle((A[0] + p[0]) / 2, (A[1] + p[1]) / 2, cap3(d.g) + '/' + Math.round(d.d), 'rouge') }
  if (O.CUR) { const p = px(O.CUR), d = depuisNous(O.CUR); for (const s of [[1, 0], [-1, 0], [0, 1], [0, -1]]) L('blanc', [[p[0] + s[0] * 5, p[1] + s[1] * 5], [p[0] + s[0] * 17, p[1] + s[1] * 17]], 2.5); T('blanc', p[0], p[1] + 28, 16, 'm', cap3(d.g) + '/' + Math.round(d.d)) }
  PO('blanc', [[114, 71], [122, 95], [114, 89], [106, 95]]); T('blanc', 139, 86, 18, 'm', 'N'); L('blanc', [[106, 818], [106, 825], [106 + por / 4 * NM * k, 825], [106 + por / 4 * NM * k, 818]], 2); T('blanc', 106 + por / 8 * NM * k, 813, 16, 'm', por / 4 + ' NM'); T('gris', 222, 823, 16, 'g', vus.length + ' TRACKS');
  c.restore(); R(91, 57, 2, 782, 'trait'); R(91, 837, Xd - 91, 2, 'trait'); if (page == 2 && V.RADAR == 1) bulle(CX, 130, 'SURF RADAR OFF', 'ambre', 26); if (V.RADAR == 2 && page == 1) bulle(CX, 130, 'AIR RADAR OFF', 'ambre', 22)
}
function bulle(x, y, t, k, h = 19) { c.font = `600 ${h}px ${POL}`; const l = c.measureText(t).width + 22; B(x - l / 2, y - h * .7, l, h * 1.4, 'fond', k); T('blanc', x, y, h, 'm', t) }
function etiquette(p, a, b, k, Xd, q) {
  c.font = `600 17px ${POL}`; const l = Math.max(c.measureText(a).width, b ? c.measureText(b).width * .93 : 0), h = b ? 34 : 18, P = [[17, -18], [-17 - l, -18], [-l / 2, 15], [-l / 2, -50], [15, 8], [-15 - l, 8], [15, -44], [-15 - l, -44], [34, 24], [-34 - l, 24]]; if (q && q.cote != null) P.unshift(P[q.cote]);
  let f = null, i = 0; for (; i < P.length; i++) { const x = p[0] + P[i][0], y = p[1] + P[i][1]; if (x > 96 && x + l < Xd - 4 && y > 62 && y + h < 834 && !PLACES.some(r => x < r[2] && x + l > r[0] && y < r[3] && y + h > r[1])) { f = [x, y]; break } } if (!f) return;
  if (q) q.cote = q.cote != null ? (i ? i - 1 : q.cote) : i; PLACES.push([f[0], f[1], f[0] + l, f[1] + h]); c.shadowColor = '#000'; c.shadowBlur = 4; T('blanc', f[0], f[1] + 9, 17, 'g', a); if (b) T(k, f[0], f[1] + 26, 15.5, 'g', b); c.shadowBlur = 0
}
const ETATS = ['', 'SEARCH', 'TRACK', 'LAUNCH'], ECOUL = ['', 'vert', 'ambre', 'rouge'];
function dessinerEcoute(A, k) {
  for (const e of EMET) {
    if (!e.recu) continue; const co = ECOUL[e.etat], choisi = e.k == O.EMET, a = e.g * D2R;
    if (!situe(e)) { const bord = [A[0] + Math.sin(a) * 1600, A[1] - Math.cos(a) * 1600]; L(co, [A, bord], choisi ? 2.6 : 1.5); let t = 1600; const Xd = droite() - 40; const s = Math.sin(a), q = -Math.cos(a); if (s > 0) t = Math.min(t, (Xd - A[0]) / s); if (s < 0) t = Math.min(t, (135 - A[0]) / s); if (q > 0) t = Math.min(t, (790 - A[1]) / q); if (q < 0) t = Math.min(t, (100 - A[1]) / q); e.px = [A[0] + s * t, A[1] + q * t]; c.lineWidth = 2.4; c.strokeStyle = COL[co]; c.fillStyle = '#05090d'; c.beginPath(); c.rect(e.px[0] - 8, e.px[1] - 8, 16, 16); c.fill(); c.stroke(); if (choisi) coins(e.px[0], e.px[1], 19); T('blanc', e.px[0] - 14, e.px[1] + 20, 16, 'd', e.nom); T('ambre', e.px[0] - 14, e.px[1] + 36, 15, 'd', 'BEARING ONLY'); continue }
    const err = Math.max(400, e.err), p = px(e); e.px = p; if (e.feu) { c.globalAlpha = .1; c.fillStyle = COL.rouge; c.beginPath(); c.arc(p[0], p[1], e.feu * NM * k, 0, 7); c.fill(); c.globalAlpha = 1; CE('rouge', p[0], p[1], e.feu * NM * k, 2, [14, 8]) }
    c.save(); c.translate(p[0], p[1]); c.rotate(a - Math.PI / 2); c.strokeStyle = COL[co]; c.lineWidth = 2; c.beginPath(); c.ellipse(0, 0, Math.max(13, err * k), Math.max(10, err * .22 * k), 0, 0, 7); c.stroke(); c.restore();
    PO(co, [[p[0], p[1] - 8], [p[0] + 8, p[1]], [p[0], p[1] + 8], [p[0] - 8, p[1]]]); PO('noir', [[p[0], p[1] - 4], [p[0] + 4, p[1]], [p[0], p[1] + 4], [p[0] - 4, p[1]]]); if (choisi) { coins(p[0], p[1], 21); L(co, [A, p], 1.6) } T('blanc', p[0] + 24, p[1] - 8, 17, 'g', e.nom); T(err < 2 * NM ? 'vert' : 'ambre', p[0] + 24, p[1] + 9, 15, 'g', err < 2 * NM ? 'IDENTIFIED' : 'ERR ' + (err / NM).toFixed(1) + ' NM')
  }
}

// ---- caméra
function cadreCam(x, y, l, h, grand) {
  R(x, y, l, h, '#000'); if (!CAM.voie) { T('gris', x + l / 2, y + h / 2, grand ? 34 : 20, 'm', 'CAMERA OFF - LENS'); return }
  const e = Math.min(1.25, cv.width / 1360), t = rendreCamera(l * e, h * e, CAM.voie); if (!t) { T('ambre', x + l / 2, y + h / 2, 18, 'm', 'NO 3D ON THIS DEVICE', l - 20); return }
  c.save(); c.beginPath(); c.rect(x, y, l, h); c.clip(); c.drawImage(t, x, y, l, h); dessinerCibles(c, x, y, l, h, CAM.voie);
  const mx = x + l / 2, my = y + h / 2, g = grand ? 1 : .5, z = 60 * g + 6; for (const s of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const p = [[mx + s[0] * 26 * g, my + s[1] * 26 * g], [mx + s[0] * 90 * g, my + s[1] * 90 * g]]; L('noir', p, 5); L('blanc', p, 2) }
  for (const a of [-1, 1]) for (const b of [-1, 1]) L('vert', [[mx + a * z, my + b * (z - 14)], [mx + a * z, my + b * z], [mx + a * (z - 14), my + b * z]], 2.6);
  if (CAM.laser) { T('rouge', mx, my + z + 20, 20, 'm', 'LASER ' + CAM.code) } c.restore()
}
function piedCam(x, y, l) { R(x, y, l, 28, 'noir'); T('vert', x + 10, y + 14, 17, 'g', CAM.dist ? (CAM.dist / NM).toFixed(1) + ' NM' : '-- NM'); T('vert', x + l - 10, y + 14, 17, 'd', 'FOV ' + CAM.champ) }
function dessinerFenetre() {
  const g = O.CAM == 2, l = g ? 496 : 360, h = l * .75 * (V.largeur ? .8 : 1), x = 138, y = 709 - h - 28; B(x - 3, y - 39, l + 6, h + 122, 'pan', g ? 'ambre' : 'trait', 3); R(x, y - 36, l, 36, 'pan2'); T('gris', x + 10, y - 18, 21, 'g', g ? 'BY HAND: DRAG OR ZQSD' : 'CAM: ' + (V.CAMP == poste ? 'YOU' : 'STN ' + V.CAMP)); T('vert', x + l - 10, y - 18, 20, 'd', CAM.piste ? 'TRK ' + CAM.piste : ['', 'TV', 'IR WHITE', 'IR BLACK'][CAM.voie]); cadreCam(x, y, l, h); piedCam(x, y + h, l); V.zcam = [x, y, l, h]
}
function dessinerCamera() {
  R(0, 57, 1360, 835, 'fond'); B(92, 74, 994, 746, 'noir', 'trait', 3); cadreCam(95, 77, 988, 741, 1); V.zcam = [95, 77, 988, 741];
  if (CAM.pip && CAM.voie > 1) { const t = CAM.toile, e = 988 / 6; const v = rendreCamera(300, 225, 1); if (v) { B(820, 580, 246, 186, 'noir', 'trait'); c.drawImage(v, 822, 582, 242, 182); T('blanc', 832, 596, 15, 'g', 'TV') } }
  c.save(); CE('cyan', 146, 770, 36, 2.4); const a = CAM.az * D2R; L('cyan', [[146, 770], [146 + Math.sin(a) * 35, 770 - Math.cos(a) * 35]], 3); R(143, 764, 6, 12, 'vert'); L('cyan', [[1066, 200], [1066, 640]], 3); for (const v of [10, -20, -50, -80]) L('cyan', [[1054, 200 + (10 - v) / 90 * 440], [1066, 200 + (10 - v) / 90 * 440]], 2); const y = 200 + (10 - CAM.el) / 90 * 440; PO('cyan', [[1062, y], [1046, y - 9], [1046, y + 9]]); c.restore();
  T('blanc', 112, 96, 20, 'g', ['OFF', 'DAY TV', 'IR WHITE HOT', 'IR BLACK HOT'][CAM.voie]); T('blanc', 1050, 96, 20, 'd', CAM.piste ? 'TRACKING TRK ' + CAM.piste : CAM.sol ? 'GROUND HOLD' : 'FREE')
}

// ---- radar du sol
function dessinerSol() {
  R(0, 57, 1360, 835, 'fond'); const J = SOLR.image && SOLR.actif;
  if (!J) {
    if (SOLR.pose) c.drawImage(SOLR.ev, 93, 58, 992, 780); else T('ambre', CX, 447, 26, 'm', 'RADAR MAPPING'); c.save(); c.beginPath(); c.rect(93, 57, 993, 781); c.clip(); const g = geoEventail(), ax = (g.ax - g.tour) * D2R, d = g.demi * D2R;
    for (const f of [.25, .5, .75, 1]) { c.strokeStyle = 'rgba(160,190,200,.55)'; c.lineWidth = f % .5 ? 1.2 : 2; c.beginPath(); c.arc(g.ox, g.oy, 750 * f, ax - d - Math.PI / 2, ax + d - Math.PI / 2); c.stroke(); if (!(f % .5)) T('cyan', g.ox + Math.sin(ax) * 750 * f + 14, g.oy - Math.cos(ax) * 750 * f + 14, 18, 'g', SOLR.por * f) } for (const s of [-1, 0, 1]) { const a = ax + s * d; L('rgba(160,190,200,.6)', [[g.ox, g.oy], [g.ox + Math.sin(a) * 750, g.oy - Math.cos(a) * 750]], 1.6) }
    if (!g.ax) { const w = [[g.ox, g.oy]]; for (let a = -AVEUGLE; a <= AVEUGLE; a++) w.push([g.ox + Math.sin(a * D2R) * 750, g.oy - Math.cos(a * D2R) * 750]); c.globalAlpha = .28; PO('ambre', w); c.globalAlpha = 1; T('ambre', g.ox, g.oy - 330, 14, 'm', 'BLIND') }
    for (const q of montrees(2)) { const p = versEventail(q.x, q.z); q.ps = p.dedans ? p : null; if (!p.dedans) continue; symbole(q, p.x, p.y); if (q.NUM == O.SEL) coins(p.x, p.y, 19); T(IDC[q.id], p.x + 16, p.y - 12, 17, 'g', nomDe(q)) }
    if (SOLR.vis) { const p = versEventail(SOLR.vis.x, SOLR.vis.z), t = Math.max(9, SOLR.cadre * NM * g.k / 2); c.save(); c.translate(p.x, p.y); c.rotate(-((SOLR.pose || NOUS).cap + g.tour) * D2R); c.strokeStyle = COL.mag; c.lineWidth = 2.6; c.strokeRect(-t, -t, 2 * t, 2 * t); c.restore(); T('mag', p.x, p.y + t * 1.3 + 16, 18, 'm', SOLR.cadre + ' NM - V: TAKE') }
    avion(g.ox, Math.min(g.oy, 806), 56, -g.tour); c.restore(); bulle(CX, 86, ['', 'RBM', 'GMT  MOVING TARGETS', 'HRM'][SOLR.mode] + '  ' + SOLR.por + ' NM' + (SOLR.gel ? '  HELD' : ''), SOLR.gel ? 'ambre' : 'cyan'); if (!SOLR.vis) bulle(CX, 122, 'TOUCH A POINT, THEN IMAGE OF AREA', 'mag', 17); return
  }
  const I = SOLR.image, x0 = 94, y0 = 59, S = 776; c.save(); c.beginPath(); c.rect(x0, y0, S, S); c.clip(); R(x0, y0, S, S, '#050c0a'); if (I.avant && I.ligne < I.N) { const a = I.avant, k = S / (I.t * NM), l = a.t * NM * k; c.globalAlpha = .28; c.drawImage(a.c, x0 + S / 2 + (a.z - I.z) * k - l / 2, y0 + S / 2 - (a.x - I.x) * k - l / 2, l, l); c.globalAlpha = 1 }
  if (I.ligne) c.drawImage(I.c, 0, 0, I.N, I.ligne, x0, y0, S, S * I.ligne / I.N); const y = y0 + S * I.ligne / I.N; if (I.ligne < I.N) { L('vert', [[x0, y], [x0 + S, y]], 3); bulle(x0 + S / 2, borne(y + 34, 90, 800), 'RADAR MAPPING ' + Math.round(100 * I.ligne / I.N) + ' %', 'ambre', 22) }
  const k = S / (I.t * NM); for (const q of montrees(2)) { const X = x0 + S / 2 + (q.z - I.z) * k, Y = y0 + S / 2 - (q.x - I.x) * k; q.ps = { x: X, y: Y }; if (X < x0 || X > x0 + S || Y < y0 || Y > y0 + S || Y > y) continue; coins(X, Y, 24, IDC[q.id], 2.5); T(IDC[q.id], X + 30, Y - 14, 18, 'g', nomDe(q)) }
  V.marques.forEach((m, i) => { const X = x0 + S / 2 + (m.z - I.z) * k, Y = y0 + S / 2 - (m.x - I.x) * k; PO('ambre', [[X, Y], [X - 11, Y - 33], [X + 11, Y - 33]]); T('noir', X, Y - 25, 16, 'm', i + 1) });
  const F = SOLR.prochain; if (F && (F.t != I.t || F.x != I.x || F.z != I.z)) { const X = x0 + S / 2 + (F.z - I.z) * k, Y = y0 + S / 2 - (F.x - I.x) * k, t = F.t * NM * k / 2; if (t < S / 2) { c.strokeStyle = COL.mag; c.lineWidth = 3; c.strokeRect(X - t, Y - t, 2 * t, 2 * t); bulle(X, borne(Y + t + 20, 90, 810), F.t + ' NM - V: TAKE', 'mag', 17) } else { const e = I.t / F.t * S / 2, m = [x0 + S / 2, y0 + S / 2]; R(m[0] - 190, m[1] - 190, 380, 380, 'rgba(5,9,13,.72)'); const u = 170 * I.t / F.t; c.strokeStyle = COL.mag; c.lineWidth = 3; c.strokeRect(m[0] - 170, m[1] - 170, 340, 340); c.strokeStyle = COL.vert; c.strokeRect(m[0] - u, m[1] - u, 2 * u, 2 * u); T('vert', m[0], m[1], 17, 'm', 'NOW ' + I.t + ' NM', 2 * u - 6); T('mag', m[0], m[1] + 148, 18, 'm', 'NEXT ' + F.t + ' NM - V: TAKE') } } c.restore();
  R(872, 58, 214, 780, 'pan'); const li = (n, a, b, co = 'blanc') => { T('gris', 886, 96 + n * 58, 17, 'g', a); T(co, 886, 120 + n * 58, 24, 'g', b, 190) }; const v = versPoint(NOUS, I.x, I.z);
  li(0, 'IMAGE', I.t + ' NM', 'cyan'); li(1, 'CENTER', cap3(v.g) + '/' + Math.round(v.d / NM)); li(2, 'MAPPING TIME', I.T.toFixed(0) + ' S'); li(3, 'RESOLUTION', Math.round(Math.max(3, I.t * NM / 512)) + ' M'); li(4, 'GRAIN', I.grain < .25 ? 'LOW' : I.grain < .45 ? 'MEDIUM' : 'HIGH', I.grain < .25 ? 'vert' : I.grain < .45 ? 'ambre' : 'rouge'); const a = [979, 480], g = v.g * D2R; CE('trait', a[0], a[1], 56, 2); L('vert', [[a[0] - Math.sin(g) * 54, a[1] + Math.cos(g) * 54], a], 3); T('gris', a[0], a[1] + 78, 16, 'm', 'RADAR BEAM'); T('blanc', a[0], a[1] - 70, 17, 'm', 'N'); ['E / A  ZOOM', 'U / Y  NEXT FRAME', 'V  TAKE IT', 'C  FAN    R  MAP'].forEach((t, i) => T('gris', 886, 640 + i * 28, 18, 'g', t))
}

// ---- panneau de droite
let LISTE = [], TOTAL = 0, PREMIER = 0;
function preparerListe() { const p = pan(), n = O.BAND ? (p == 1 ? 6 : 5) : 9, l = p == 2 ? EMET.filter(e => e.recu) : montrees(p == 4 ? 2 : p == 3 ? 1 : page), i = l.findIndex(q => p == 2 ? q.k == O.EMET : q.NUM == O.SEL); TOTAL = l.length; PREMIER = borne(i < PREMIER ? Math.max(0, i) : i >= PREMIER + n ? i - n + 1 : PREMIER, 0, Math.max(0, l.length - n)); LISTE = l.slice(PREMIER, PREMIER + n) }
function valeurs(y, t) { t.forEach((q, i) => { const x = 1131 + i * 82; T('gris', x, y, 16, 'm', q[0]); T(q[2] || 'blanc', x, y + 20, 22, 'm', q[1], 78) }) }
function entete(y, k, a, b, d, e) { R(1092, y, 242, 43, k); T('noir', 1102, y + 14, 23, 'g', a, 150); T('noir', 1102, y + 33, 15.5, 'g', b); T('noir', 1324, y + 14, 18, 'd', d); T('noir', 1324, y + 33, 15.5, 'd', e) }
function lignes(r0) {
  LISTE.forEach((q, i) => { const y = (r0 + i) * RANG, m = y + RANG / 2, ch = q.k ? q.k == O.EMET : q.NUM == O.SEL; if (ch) B(1094, y + 1, 238, RANG - 2, 'choix', 'cyan'); R(1099, y + 5, 7, 16, q.k ? ECOUL[q.etat] : IDC[q.id]); T('blanc', 1112, m, 18, 'g', q.k ? q.nom : nomDe(q), 88); const d = depuisNous(q); T('blanc', 1267, m, 17, 'd', cap3(q.k ? q.g : d.g) + '/' + (q.k && !situe(q) ? ' --' : String(Math.round(d.d)).padStart(3, ' '))); T('gris', 1328, m, 16, 'd', q.k ? ETATS[q.etat] : q.cat == 1 ? ALT(q) : Math.round(q.vit) + ' KT', 58) });
  T('gris', 1102, r0 * RANG - 12, 16, 'g', (pan() == 2 ? 'EMITTERS' : 'CONTACTS') + '  ' + (TOTAL ? PREMIER + 1 : 0) + ' TO ' + (PREMIER + LISTE.length) + ' OF ' + TOTAL)
}
function dessinerPanneau() {
  const p = pan(), S = sel(); B(1090, 57, 246, 781, 'fond', 'trait'); const d = S && depuisNous(S), ferme = q => { const v = versPoint(NOUS, q.x, q.z), a = v.g * D2R, r = o => (Math.cos(o.cap * D2R) * Math.cos(a) + Math.sin(o.cap * D2R) * Math.sin(a)) * o.vit; return Math.round(r(NOUS) - r(q)) };
  if (p == 1) {
    if (!S) { T('gris', 1213, 120, 21, 'm', 'NO TRACK SELECTED'); T('gris', 1213, 150, 17, 'm', 'TOUCH A TRACK ON THE MAP') } else {
      entete(59, IDC[S.id], nomDe(S), IDN[S.id], 'TRK ' + S.NUM, S.l16 ? 'LINK 16' : S.cat > 1 ? 'BELLY' : S.hos ? 'MAIN+ESM' : 'MAIN'); valeurs(115, [['BEARING', cap3(d.g)], ['RANGE NM', Math.round(d.d)], ['COURSE', cap3(S.cap)]]); L('trait', [[1098, 149], [1328, 149]], 1); valeurs(161, [['ALTITUDE', ALT(S)], ['SPEED KT', Math.round(S.vit)], ['CLOSING', ferme(S)]]); L('trait', [[1098, 195], [1328, 195]], 1);
      const f = trouver(O.REF); if (f && f != S) { const v = versPoint(f, S.x, S.z), as = Math.abs(ecartA(S.cap, v.g + 180)); T('cyan', 1102, 212, 18, 'g', 'BRAA FROM ' + nomDe(f)); T('blanc', 1213, 244, 30, 'm', cap3(v.g) + ' / ' + Math.round(v.d / NM) + ' / ' + ALT(S)); T(as < 45 ? 'rouge' : 'vert', 1213, 278, 22, 'm', as < 45 ? 'HOT' : as < 110 ? 'FLANK' : as < 150 ? 'BEAM' : 'COLD') }
      else { const as = Math.abs(ecartA(S.cap, d.g + 180)); T('gris', 1102, 208, 16, 'g', 'ASPECT'); T('blanc', 1164, 208, 18, 'g', as < 45 ? 'HOT' : as < 135 ? 'FLANK' : 'COLD'); T('gris', 1226, 208, 16, 'g', 'MODE 4'); T(S.m4 == 1 ? 'vert' : 'gris', 1326, 208, 17, 'd', ['--', 'VALID', 'NO RPLY'][S.m4]); T('gris', 1102, 236, 15, 'g', S.cat == 1 ? 'ALTITUDE 5 MIN' : S.vrai && S.vu_cam ? 'SEEN BY CAMERA' : 'SURFACE TRACK'); R(1102, 248, 222, 56, 'noir'); if (S.cat == 1) { const m = Math.max(...S.courbe) + 900, n = Math.min(...S.courbe) - 900; L('cyan', S.courbe.map((h, i) => [1322 - i * 9.5, 302 - (h - n) / (m - n) * 52]), 2) } }
    } lignes(19)
  } else if (p == 2) {
    const e = emet(); if (!e) { T('gris', 1213, 100, 21, 'm', 'NO EMITTER SELECTED'); T('gris', 1213, 128, 17, 'm', 'TOUCH ONE ON THE MAP') } else { const v = depuisNous(e), s = situe(e); entete(59, ECOUL[e.etat], e.nom, ['', 'SEARCHING', 'TRACKING US', 'MISSILE LAUNCH'][e.etat], s ? 'ERR ' + Math.max(.2, e.err / NM).toFixed(1) : '', s ? 'NM' : ''); T('gris', 1150, 114, 16, 'm', 'BEARING'); T('blanc', 1150, 134, 23, 'm', cap3(v.g)); T('gris', 1274, 114, 16, 'm', 'RANGE NM'); T('blanc', 1274, 134, 23, 'm', s ? Math.round(v.d) : '--'); L('trait', [[1098, 151], [1328, 151]], 1); T(s ? 'vert' : 'cyan', 1102, 168, 17, 'g', s ? 'CROSS FIX ' + e.b.length + ' BEARINGS' : 'BEARING ONLY  ' + (e.angle || 0).toFixed(1) + ' / 2.5 DEG'); T('rouge', 1102, 191, 17, 'g', e.feu ? 'ENGAGES ' + e.feu + ' NM' : 'NO MISSILE'); T('vert', 1102, 214, 17, 'g', s && e.err < 2 * NM ? 'POSITION GOOD' : Math.abs(Math.sin((e.g - NOUS.cap) * D2R)) > .5 ? 'FLY STRAIGHT' : 'KEEP IT ON OUR SIDE') }
    R(1092, 292, 242, 26, 'pan2'); T('blanc', 1102, 305, 17, 'g', 'DEFENCE'); T(poste == 3 ? 'vert' : 'gris', 1324, 305, 16, 'd', poste == 3 ? 'YOU' : 'STN 3 ONLY'); T('gris', 1102, 331, 16, 'g', 'FLR'); T('vert', 1140, 331, 18, 'g', V.FLR); T('gris', 1182, 331, 16, 'g', 'CHF'); T(V.CHF < 40 ? 'ambre' : 'vert', 1222, 331, 18, 'g', V.CHF); const M = SIM.missile; if (M) { B(1096, 344, 234, 26, '#4a1410', 'rouge'); T('blanc', 1213, 357, 17, 'm', 'MISSILE RADAR  ' + (versPoint(NOUS, M.x, M.z).d / NM).toFixed(1) + ' NM'); T('vert', 1102, 382, 17, 'g', 'USE CHAFF + JAMMER') } else T('gris', 1102, 358, 17, 'g', 'NO THREAT'); lignes(20)
  } else {
    if (p == 3) { R(1092, 59, 242, 34, 'pan2'); T('blanc', 1102, 76, 20, 'g', 'EO CAMERA'); T(V.CAMP == poste ? 'vert' : 'ambre', 1324, 76, 17, 'd', V.CAMP == poste ? 'CAM: YOU' : 'CAM: STN ' + V.CAMP); T(CAM.piste ? 'vert' : 'gris', 1102, 110, 18, 'g', CAM.piste ? 'TRACKING' : CAM.sol ? 'GROUND HOLD' : 'FREE'); if (CAM.piste) T('vert', 1324, 110, 18, 'd', 'TRK ' + CAM.piste); const li = (y, a, b, e, f) => { T('gris', 1102, y, 16, 'g', a); T('blanc', 1202, y, 18, 'd', b); T('gris', 1219, y, 16, 'g', e); T('blanc', 1324, y, 18, 'd', f) }; li(135, 'FIELD', CAM.champ, 'NM', CAM.dist ? (CAM.dist / NM).toFixed(1) : '--'); li(158, 'AZ', CAM.az.toFixed(1), 'EL', CAM.el.toFixed(1)); L('trait', [[1098, 194], [1328, 194]], 1); T('gris', 1102, 216, 16, 'g', 'LASER'); T(CAM.laser ? 'rouge' : CAM.arme ? 'ambre' : 'gris', 1158, 216, 18, 'g', CAM.laser ? 'FIRING' : CAM.arme ? 'ARMED' : 'SAFE'); T('blanc', 1324, 216, 18, 'd', 'CODE ' + CAM.code) }
    else { const g = O.CAM == 2; if (!g) { R(1092, 59, 242, 36, 'pan2'); T('gris', 1100, 78, 18, 'g', 'CAM: ' + (V.CAMP == poste ? 'YOU' : 'STN ' + V.CAMP)); if (O.CAM) { cadreCam(1092, 96, 242, 166); V.zcam = [1092, 96, 242, 166]; piedCam(1092, 258, 242) } else { R(1092, 96, 242, 184, 'noir'); T('gris', 1213, 188, 19, 'm', 'TOUCH: SHOW CAMERA') } } }
    if (!(p == 4 && O.CAM == 2)) { if (S) { entete(291, IDC[S.id], nomDe(S), IDN[S.id], 'TRK ' + S.NUM, S.cat > 1 ? 'BELLY' : 'MAIN'); valeurs(347, [['BEARING', cap3(d.g)], ['RANGE NM', Math.round(d.d)], ['ALTITUDE', ALT(S)]]) } else T('gris', 1213, 340, 20, 'm', 'NO TRACK SELECTED') } lignes(20)
  }
}
function fenetreMain() { B(816, 52, 520, 470, 'pan', 'ambre', 3); T('ambre', 828, 72, 19, 'g', 'BY HAND: DRAG OR ZQSD'); cadreCam(820, 90, 512, 354); V.zcam = [820, 90, 512, 354]; piedCam(820, 442, 512) }

// ---- boutons du mod
const placeB = b => [Math.max(b.c * CASE + 2, 24), Math.max(b.r * RANG + 2, 6), Math.min((b.c + b.l) * CASE - 2, 1338), Math.min((b.r + b.h) * RANG - 2, 887)];
function bouton(b) {
  if (b.muet) return; const [x, y, x2, y2] = placeB(b), l = x2 - x, h = y2 - y, m = x + l / 2, deux = b.e || b.v || b.s, choisi = b.on && vrai(b.on), gris = b.gris_sauf && poste != b.gris_sauf || b.gris && vrai(b.gris);
  if (!b.plat) { B(x, y, l, h, gris ? 'pan' : choisi ? 'choix' : 'pan2', choisi && !gris ? 'cyan' : 'trait', choisi && !gris ? 3 : 2); if (V.touche == b && SIM.reel - V.toucheT < .16) { c.globalAlpha = .4; R(x, y, l, h, 'cyan'); c.globalAlpha = 1 } }
  const k = gris ? 'inactif' : deux && !b.plat || b.plat ? 'gris' : b.coul || 'blanc'; if (b.cote) T(k, x + 12, y + h / 2, 20, 'g', b.t); else if (deux) T(k, m, y + h * .28, 17, 'm', b.t, l - 8); else T(k, m, y + h / 2 + 1, b.grand || (h < 30 ? 20 : 26), 'm', b.t, l - 10);
  if (b.e) { const v = lire(b.e[0]); for (const q of b.e[1]) if (v >= q[2] && v <= q[3]) T(gris ? 'inactif' : q[1], m, y + h * .7, 23, 'm', q[0], l - 8) } else if (b.v) T(b.v[2], m, y + h * .7, 23, 'm', format(b.v[0], lire(b.v[1])), l - 8); else if (b.s) T(gris ? 'inactif' : b.coul || 'blanc', m, y + h * .7, b.grand || 21, 'm', b.s, l - 8);
  if (b.cote) T(b.cote[2], x2 - 12, y + h / 2, 20, 'd', format(b.cote[0], lire(b.cote[1]))); for (const q of b.feu || []) { const v = lire(q[0]); if (v >= q[1] && v <= q[2]) { R(x, y, l, h, q[3]); T(q[3] == 'rouge' ? 'blanc' : 'noir', m, y + h / 2 + 1, 24, 'm', q[4], l - 8) } }
}
const estMenu = g => g.zone && g.zone[0] == 18 && g.zone[1] == 12;
function dessinerBoutons() {
  const G = BT.groupes.filter(g => g.si.every(vrai)); if (O.BAND) R(0, 760, 1360, 132, 'fond'); for (const g of G) if (!O.menuLa || !g.menu) for (const b of g.boutons || []) if (!g.menu) bouton(b);
  if (G.some(g => g.menu)) { B(816, 313, 520, 450, 'pan', 'cyan', 2); for (const g of G) if (g.menu) for (const b of g.boutons || []) bouton(b); if (O.MENU == 5) { T('blanc', 828, 0, 1, 'g', ''); bulle(1076, 300, 'NAME: ' + V.saisie + '_', 'cyan', 22) } }
}
function dessinerHaut() {
  R(0, 0, 1360, 55, 'pan2'); R(0, 55, 1360, 2, 'trait'); T('cyan', 8, 30, 30, 'g', 'STN ' + poste); T('gris', 159, 30, 22, 'm', 'BRT'); for (const [x, a, b] of [[826, 'HDG', cap3(NOUS.cap)], [890, 'ALT FT', NOUS.alt], [978, 'GS KT', NOUS.vit]]) { T('gris', x, 18, 16, 'g', a); T('vert', x, 39, 22, 'g', b) } const v = versPoint(V.bull, NOUS.x, NOUS.z); T('cyan', 1046, 39, 18, 'g', 'BULL ' + cap3(v.g) + '/' + Math.round(v.d / NM)); const s = 43200 + Math.floor(SIM.t); T('blanc', 1336, 30, 32, 'd', [s / 3600, s / 60 % 60, s % 60].map(q => String(Math.floor(q)).padStart(2, '0')).join(':'))
}
function dessiner() {
  c.setTransform(cv.width / 1360, 0, 0, cv.width / 1360, 0, 0); R(0, 0, 1360, 892, 'fond'); V.zcam = null; preparerListe(); if (page == 4) dessinerCamera(); else if (imageSol()) dessinerSol(); else dessinerCarte(); R(0, 57, 91, 835, 'fond'); R(0, 839, 1360, 53, 'fond');
  if (surCarte() ? !O.PANN : true) dessinerPanneau(); else R(1336, 57, 24, 835, 'fond'); if (surCarte() && O.CAM) dessinerFenetre(); if (imageSol() && O.CAM == 2) fenetreMain(); dessinerHaut(); dessinerBoutons(); if (V.msgT > 0) bulle(CX, 785, V.msg, 'ambre', 22);
  if (C.AUD_ALERTE && SIM.reel % 1 < .6) bulle(CX, 170, 'GENERAL ALERT', 'rouge', 34); if (SIM.missile && SIM.reel % .6 < .4) bulle(CX, 90, 'MISSILE LAUNCH', 'rouge', 30); const s = V.LUM_ECRAN; if (s < .8) { c.globalAlpha = (.8 - s) * .95; R(0, 0, 1360, 892, 'noir'); c.globalAlpha = 1 } else if (s > .8) { c.globalAlpha = (s - .8) * .35; R(0, 0, 1360, 892, 'blanc'); c.globalAlpha = 1 }
}
