// Le monde de la démo : relief, avion, pistes, émetteurs. Repère de la grille du jeu : x vers le nord, z vers l'est, en mètres.
const NM = 1852, D2R = Math.PI / 180, KT = .514444, FT = .3048;
const borne = (v, a, b) => Math.max(a, Math.min(b, v)), mod = (a, n) => ((a % n) + n) % n, ecartA = (a, b) => mod(a - b + 180, 360) - 180;
const cap3 = v => String(Math.round(mod(v, 360)) % 360).padStart(3, '0');

// ---- relief : 2560 x 2560 points de 240 m
const REL = { n: 2560, pas: 240, x0: 107200, z0: 382800, h: null };
async function chargerRelief(blob) {
  const im = await createImageBitmap(blob, { colorSpaceConversion: 'none' }), n = REL.n, c = document.createElement('canvas'); c.width = n; c.height = 256;
  const g = c.getContext('2d', { willReadFrequently: true }), h = new Float32Array(n * n);
  for (let y = 0; y < n; y += 256) { g.drawImage(im, 0, -y); const d = g.getImageData(0, 0, n, 256).data; for (let k = 0; k < n * 256; k++) h[y * n + k] = d[4 * k + 2] > 128 ? 0 : Math.max(2, (d[4 * k] * 256 + d[4 * k + 1]) * 4) }
  REL.h = h;
}
function H(x, z) { // altitude du sol en mètres, 0 = eau
  const n = REL.n, u = borne((z - REL.z0) / REL.pas, 0, n - 1.01), v = borne((REL.x0 - x) / REL.pas, 0, n - 1.01), i = u | 0, j = v | 0, a = u - i, b = v - j, k = j * n + i, h = REL.h;
  return (h[k] * (1 - a) + h[k + 1] * a) * (1 - b) + (h[k + n] * (1 - a) + h[k + n + 1] * a) * b;
}
function hach(a, b) { let h = Math.imul(a | 0, 374761393) + Math.imul(b | 0, 668265263) | 0; h = Math.imul(h ^ h >>> 13, 1274126177); return ((h ^ h >>> 16) >>> 0) / 4294967296 }
function bruit(x, y) { const i = Math.floor(x), j = Math.floor(y), a = x - i, b = y - j, u = a * a * (3 - 2 * a), v = b * b * (3 - 2 * b); return (hach(i, j) * (1 - u) + hach(i + 1, j) * u) * (1 - v) + (hach(i, j + 1) * (1 - u) + hach(i + 1, j + 1) * u) * v }

// ---- villes [nom, nord km, est km, rang, rayon km] et terrains [nom, nord km, est km, axe de piste]
const VILLES = [['TBILISI', -311, 881.7, 3, 7], ['YEREVAN', -486, 881.6, 3, 7], ['KRASNODAR', 4.6, 373.2, 4, 6], ['STAVROPOL', 29.8, 607.6, 4, 5], ['SOCHI', -149.7, 443.8, 4, 3.5], ['NALCHIK', -126.9, 759.2, 4, 4], ['GROZNYY', -122.9, 930.6, 4, 5], ['ROSTOV', 255.2, 408.3, 4, 6], ['SAMSUN', -422.9, 180.5, 4, 4], ['TRABZON', -439.8, 466, 6, 3], ['BATUMI', -356.6, 620, 6, 2.6], ['SUKHUMI', -203.8, 554.1, 6, 2.6], ['NOVOROSSIYSK', -34.1, 278.2, 6, 3], ['ELISTA', 193.9, 763, 6, 3], ['MAKHACHKALA', -136.3, 1083.5, 6, 4], ['KUTAISI', -266.5, 682.5, 6, 3], ['GORI', -308, 828.5, 6, 2], ['POTI', -302, 616.5, 6, 2], ['VLADIKAVKAZ', -156, 852, 6, 3.2], ['PYATIGORSK', -73, 714, 6, 3]];
const TERRAINS = [['Kutaisi', -284.9, 683.8, 74], ['Batumi', -355.7, 617.3, 126], ['Senaki', -281.7, 647.3, 95], ['Kobuleti', -318, 636, 70], ['Gudauta', -196.4, 516.4, 151], ['Sukhumi', -220.6, 564.4, 116], ['Sochi-Adler', -164.5, 462.2, 62], ['Tbilisi', -315.4, 896.5, 127], ['Mineralnye', -51.6, 706, 115], ['Nalchik', -125, 760, 56], ['Mozdok', -83.5, 835.6, 82], ['Beslan', -148.7, 843.6, 95], ['Maykop', -27.6, 457, 39], ['Krasnodar', 11.7, 367.9, 86]];

// ---- notre avion : hippodrome au-dessus de la Géorgie
const NOUS = { x: -318e3, z: 690e3, cap: 82, alt: 30000, vit: 420, pt: 1, dev: null };
const ROUTE = [['WP1', -326e3, 668e3], ['WP2', -300e3, 838e3], ['WP3', -326e3, 848e3], ['WP4', -346e3, 690e3]];

// ---- pistes : id 1 inconnu, 2 ami, 3 hostile, 4 neutre ; cat 1 air, 2 mer, 3 sol
let PISTES = [];
function piste(NUM, nom, id, cat, xk, zk, cap, vit, alt, plus) { const q = Object.assign({ NUM, nom, id, cat, x: xk * 1e3, z: zk * 1e3, cap, vit, alt, m4: 0, hist: [], courbe: [], modele: cat == 2 ? 'cargo' : cat == 3 ? 'camion' : 'chasseur', route: null, pt: 0, vu: 0, pris: 0 }, plus); PISTES.push(q); return q }
function creerPistes() {
  PISTES = [];
  piste(101, 'VIPER 1', 2, 1, -258, 690, 60, 430, 24000, { ami: 1, l16: 1, route: [[-232, 742], [-244, 760], [-268, 700], [-258, 684]], fuel: 78 });
  piste(102, 'VIPER 2', 2, 1, -262, 685, 60, 430, 23000, { ami: 1, l16: 1, route: [[-236, 738], [-248, 756], [-272, 696], [-262, 680]], fuel: 74 });
  piste(103, 'SU-27', 3, 1, -112, 742, 205, 480, 27000, { route: [[-196, 716], [-188, 742], [-108, 768], [-104, 740]], hos: 1 });
  piste(104, 'MIG-29', 3, 1, -76, 800, 215, 450, 22000, { route: [[-150, 772], [-140, 792], [-74, 822], [-66, 800]], hos: 1 });
  piste(105, 'UNK', 1, 1, -120, 648, 172, 500, 25000, { vrai: 'SU-30', route: [[-215, 660], [-210, 684], [-118, 672], [-108, 648]], hos: 1 });
  piste(106, 'UNK', 1, 1, -205, 600, 118, 410, 21000, { vrai: 'VIPER 3', ami: 1, l16v: 1, route: [[-262, 664], [-284, 650], [-222, 582], [-206, 598]] });
  piste(107, 'THY 423', 4, 1, -330, 500, 78, 440, 35000, { modele: 'ligne', route: [[-316, 900], [-338, 905], [-352, 500], [-332, 494]] });
  piste(108, 'TEXACO', 2, 1, -352, 742, 262, 300, 26000, { ami: 1, l16: 1, modele: 'ligne', route: [[-356, 690], [-370, 690], [-364, 768], [-350, 768]], fuel: 91 });
  piste(109, 'TANKER', 4, 2, -322, 578, 40, 14, 0, { route: [[-296, 604], [-292, 596], [-322, 570], [-326, 578]] });
  piste(110, 'UNK', 1, 2, -268, 562, 128, 24, 0, { vrai: 'CORVETTE', modele: 'corvette', route: [[-296, 592], [-300, 584], [-262, 548], [-258, 556]] });
  piste(111, 'UNK', 1, 3, -301, 792, 285, 26, 0, { vrai: 'CONVOY', modele: 'convoi', route: [[-288, 758], [-289, 756], [-303, 800], [-301, 804]] });
  piste(112, 'PATROL', 2, 3, -279, 690, 60, 18, 0, { ami: 1, route: [[-272, 700], [-274, 704], [-284, 690], [-282, 686]] });
  for (const q of PISTES) for (let k = 0; k < 24; k++) { const a = q.cap * D2R, d = q.vit * KT * 12 * k; q.hist.push([q.x - Math.cos(a) * d, q.z - Math.sin(a) * d]); q.courbe.push(q.alt + (q.hos && q.cat == 1 ? k * 90 : 0)) }
}
const EMET = [
  { k: 1, nom: 'SA-10', x: -132e3, z: 742e3, feu: 40, vue: 160, etat: 1, modele: 'site' },
  { k: 2, nom: 'SA-11', x: -186e3, z: 528e3, feu: 19, vue: 90, etat: 1, modele: 'site' },
  { k: 3, nom: 'SA-6', x: -196e3, z: 822e3, feu: 13, vue: 60, etat: 1, modele: 'site' },
  { k: 4, nom: 'EWR 55G6', x: -52e3, z: 640e3, feu: 0, vue: 200, etat: 1, modele: 'site' }];
function creerEmetteurs() { for (const e of EMET) { e.b = []; e.err = 1e9; e.muet = 0; e.etat = 1; e.x0 = e.x } }

const versPoint = (o, x, z) => { const dx = x - o.x, dz = z - o.z; return { g: mod(Math.atan2(dz, dx) / D2R, 360), d: Math.hypot(dx, dz) } };
function virer(o, but, dt, taux) { o.cap = mod(o.cap + borne(ecartA(but, o.cap), -taux * dt, taux * dt), 360) }
function visible(x1, z1, h1, x2, z2, h2) { const n = 70; for (let k = 2; k < n - 1; k++) { const t = k / n; if (H(x1 + (x2 - x1) * t, z1 + (z2 - z1) * t) > h1 + (h2 - h1) * t) return false } return true }
const hauteur = q => q.cat == 1 ? q.alt * FT : H(q.x, q.z) + 2;

const SIM = { t: 0, vite: 1, missile: null, tir: null, histo: 0, msg: () => { } };
function avancer(dt) {
  SIM.t += dt; const A = NOUS;
  let but = A.dev; if (but == null) { const w = ROUTE[A.pt], v = versPoint(A, w[1], w[2]); if (v.d < 5000) A.pt = (A.pt + 1) % ROUTE.length; but = v.g }
  virer(A, but, dt, 1.6); A.x += Math.cos(A.cap * D2R) * A.vit * KT * dt; A.z += Math.sin(A.cap * D2R) * A.vit * KT * dt;
  for (const q of PISTES) {
    let v; if (q.cible) { const c = PISTES.find(p => p.NUM == q.cible); if (!c) { q.cible = 0; SIM.msg(q.nom + ' SPLASH ONE') } else { v = versPoint(q, c.x, c.z); q.vit = 560; if (v.d < 14 * NM && !SIM.tir) { SIM.tir = { de: q.NUM, sur: c.NUM, t: 9, x: q.x, z: q.z }; SIM.msg(q.nom + ' FOX THREE') } } }
    if (!v && q.route) { const w = q.route[q.pt]; v = versPoint(q, w[0] * 1e3, w[1] * 1e3); if (v.d < (q.cat == 1 ? 4500 : 700)) q.pt = (q.pt + 1) % q.route.length }
    if (v) virer(q, v.g, dt, q.cat == 1 ? 3 : 2);
    q.x += Math.cos(q.cap * D2R) * q.vit * KT * dt; q.z += Math.sin(q.cap * D2R) * q.vit * KT * dt;
  }
  if (SIM.tir) { const c = PISTES.find(p => p.NUM == SIM.tir.sur); SIM.tir.t -= dt; if (c && SIM.tir.t > 0) { const f = dt / (SIM.tir.t + dt); SIM.tir.x += (c.x - SIM.tir.x) * f; SIM.tir.z += (c.z - SIM.tir.z) * f } else { PISTES = PISTES.filter(p => p != c); SIM.tir = null } }
  if (SIM.t > SIM.histo) { SIM.histo = SIM.t + 12; for (const q of PISTES) { q.hist.unshift([q.x, q.z]); q.courbe.unshift(q.alt); q.hist.length = Math.min(24, q.hist.length); q.courbe.length = Math.min(24, q.courbe.length) } }
  for (const e of EMET) { // position par croisement : plus la direction a tourné depuis notre avion, plus l'ellipse est courte
    const v = versPoint(e, A.x, A.z); e.g = mod(v.g + 180, 360); e.d = v.d; e.recu = !e.muet && v.d < e.vue * NM; if (!e.recu) continue;
    if (!e.b.length || Math.abs(ecartA(e.g, e.b[e.b.length - 1])) > .4) e.b.push(e.g);
    const r0 = e.b[0]; let m = 0; for (const b of e.b) m = Math.max(m, Math.abs(ecartA(b, r0))); e.angle = m; e.err = Math.min(e.err, m < 2.5 ? 1e9 : v.d * .6 * D2R / Math.sin(borne(m, 0, 90) * D2R));
  }
}
const situe = e => e.err < 1e8;

// ---- petits modèles pour la caméra : boîtes [avant, côté, haut, long, large, épais, teinte, chaleur] et facettes, en mètres
const F = (t, c, ...p) => ({ t, c, p });
const MODELES = {
  chasseur: { b: [[0, 0, 0, 14, 1.8, 1.6, .5, .55], [-7.4, .9, 0, 1.6, 1, 1, .2, 1], [-7.4, -.9, 0, 1.6, 1, 1, .2, 1], [3.5, 0, 1, 3, 1, .9, .25, .4]], f: [F(.55, .45, [2, .8, 0], [-3.5, 7, 0], [-6, 7, 0], [-5.5, .8, 0]), F(.55, .45, [2, -.8, 0], [-5.5, -.8, 0], [-6, -7, 0], [-3.5, -7, 0]), F(.5, .5, [-5, .9, 0], [-8.5, 3.6, 0], [-9.6, 3.6, 0], [-8, .9, 0]), F(.5, .5, [-5, -.9, 0], [-8, -.9, 0], [-9.6, -3.6, 0], [-8.5, -3.6, 0]), F(.45, .5, [-4, 1.2, .8], [-7, 1.6, 4], [-8.6, 1.6, 4], [-7.6, 1.2, .8]), F(.45, .5, [-4, -1.2, .8], [-7, -1.6, 4], [-8.6, -1.6, 4], [-7.6, -1.2, .8]), F(.5, .5, [7, .8, .6], [11, 0, 0], [7, -.8, .6]), F(.4, .5, [7, .8, -.6], [11, 0, 0], [7, .8, .6]), F(.4, .5, [7, -.8, -.6], [11, 0, 0], [7, -.8, .6])] },
  ligne: { b: [[0, 0, 0, 36, 3.8, 3.8, .85, .45], [2, 6, -2, 4.5, 2.2, 2.2, .5, .95], [2, -6, -2, 4.5, 2.2, 2.2, .5, .95]], f: [F(.75, .4, [5, 1.8, -.8], [-5, 17, .6], [-8, 17, .6], [-4, 1.8, -.8]), F(.75, .4, [5, -1.8, -.8], [-4, -1.8, -.8], [-8, -17, .6], [-5, -17, .6]), F(.75, .4, [-14, 1, .6], [-18, 6.5, .8], [-20, 6.5, .8], [-18, 1, .6]), F(.75, .4, [-14, -1, .6], [-18, -1, .6], [-20, -6.5, .8], [-18, -6.5, .8]), F(.6, .45, [-12, 0, 1.6], [-18, 0, 8.5], [-21, 0, 8.5], [-18, 0, 1.6])] },
  cargo: { b: [[0, 0, 4, 170, 27, 9, .32, .38], [-66, 0, 16, 18, 24, 17, .85, .55], [-76, 0, 25, 6, 5, 10, .3, 1], [10, 0, 9, 110, 20, 1.4, .5, .42], [-30, 0, 11, 3, 3, 9, .7, .5], [20, 0, 11, 3, 3, 9, .7, .5], [60, 0, 11, 3, 3, 9, .7, .5]], f: [F(.35, .38, [85, 13, 8], [97, 0, 9], [85, -13, 8])] },
  corvette: { b: [[0, 0, 2.5, 95, 12, 5, .5, .42], [4, 0, 8, 30, 10, 7, .62, .6], [-14, 0, 11, 9, 6, 8, .4, 1], [8, 0, 16, 3, 3, 12, .6, .6], [32, 0, 6, 6, 4, 3, .45, .5], [-34, 0, 5.5, 18, 9, 2, .5, .5]], f: [F(.5, .42, [47, 6, 5], [58, 0, 6], [47, -6, 5])] },
  camion: { b: [[0, 0, 1.9, 5.5, 2.5, 2.4, .42, .5], [4, 0, 1.6, 2, 2.4, 2, .5, 1]] },
  convoi: { b: [0, 1, 2, 3].flatMap(k => [[-k * 45, 0, 1.9, 5.5, 2.5, 2.4, .42, .5], [4 - k * 45, 0, 1.6, 2, 2.4, 2, .5, 1]]) },
  site: { b: [[0, 0, 2.2, 11, 3, 3, .4, .55], [3, 0, 7, 2, 5, 7, .55, .9], [-70, 50, 2.2, 11, 3, 3, .4, .6], [-70, 50, 5.5, 8, 2.6, 2.4, .5, .5], [60, 70, 2.2, 11, 3, 3, .4, .6], [60, 70, 5.5, 8, 2.6, 2.4, .5, .5], [-30, -80, 2.2, 11, 3, 3, .4, .6], [-30, -80, 5.5, 8, 2.6, 2.4, .5, .5], [45, -40, 1.8, 7, 2.5, 2.4, .5, .95]] }
};
