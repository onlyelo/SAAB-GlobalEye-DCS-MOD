// Radar du sol : éventail devant l'avion et image fine d'un carré de terrain. Même relief que la caméra ; éclairé depuis l'avion, avec ombres et grain selon la distance.
const SOLR = { mode: 1, por: 80, axe: 1, large: 1, vue: 1, gel: 0, ev: null, pose: null, ligne: 0, image: null, cadre: 10, prochain: null };
const TAILLES = [2, 5, 10, 20, 40], AVEUGLE = 4, PORTEE_SOL = 160, EL = 496, EH = 390;
function echo(x, z, fin) { // renvoi du sol : 0 eau, 1 très fort
  const h = H(x, z); if (h < 1) return .03;
  for (const t of TERRAINS) { const a = t[3] * D2R, dx = x - t[1] * 1e3, dz = z - t[2] * 1e3; if (Math.abs(dx) < 1800 && Math.abs(dz) < 1800) { const u = dx * Math.cos(a) + dz * Math.sin(a), w = -dx * Math.sin(a) + dz * Math.cos(a); if (Math.abs(u) < 1250 && (Math.abs(w) < 28 || Math.abs(Math.abs(w) - 170) < 12)) return .05; if (Math.abs(u) < 420 && w > 230 && w < 330) return hach(u / 60 | 0, 7) > .4 ? 1.5 : .4; if (Math.abs(u) < 1500 && Math.abs(w) < 420) return .2 } }
  let r = .34 + .16 * bruit(x / 700, z / 700); if (fin) { r += .14 * (hach(Math.floor(x / 260 + .35 * bruit(x / 900, z / 900)), Math.floor(z / 420)) - .5); r += .10 * (bruit(x / 60, z / 60) - .5) }
  for (const v of VILLES) { const dx = x - v[1] * 1e3, dz = z - v[2] * 1e3, d = Math.hypot(dx, dz), R = v[4] * 1e3; if (d < R) { const p = 1 - borne((d / R + .25 * bruit(dx / 500, dz / 500) - .55) / .45, 0, 1); if (fin) { const b = hach(Math.floor(dx / 46), Math.floor(dz / 38)); r += p * (b > .72 ? 1.3 : b > .4 ? .35 : -.12) } else r += .5 * p } } return r
}
function pixelSol(x, z, ux, uz, grain, fin) { // ux, uz : direction du faisceau
  const h = H(x, z); let s = 0; if (h > 1) { const e = 460, p = (H(x + ux * e, z + uz * e) - H(x - ux * e, z - uz * e)) / (2 * e); s = p }
  let i = echo(x, z, fin) * borne(.75 + 2.6 * s, .06, 2.6);
  const d = Math.hypot(x - NOUS.x, z - NOUS.z), pente = (NOUS.alt * FT - h) / Math.max(1, d); if (h > 1) for (let k = 1; k < 9; k++) { const q = k * k * 60; if (H(x - ux * q, z - uz * q) > h + pente * q + 12) { i *= .12; break } }
  return i * (1 - grain + grain * -Math.log(1 - Math.random() * .999)) + grain * .10 * Math.random()
}
const VERT = v => { v = borne(v, 0, 1.25); v = Math.pow(v / 1.25, .75); return [22 * v + 150 * Math.max(0, v - .6), 34 + 205 * v, 22 + 70 * v + 110 * Math.max(0, v - .6)] };
function geoEventail(p) { const ax = SOLR.axe == 1 ? 0 : SOLR.axe == 2 ? -90 : 90, tour = SOLR.vue == 2 ? ax : 0, d = SOLR.vue == 2 || SOLR.axe == 1 ? [496, 776] : SOLR.axe == 2 ? [984, 390] : [8, 390]; return { ax, tour, ox: 93 + d[0], oy: 58 + d[1], k: 750 / ((p || SOLR.por) * NM), demi: [60, 30, 15][SOLR.large - 1] } }
function depuisEventail(px, py) { const g = geoEventail(), q = SOLR.pose || NOUS, dx = px - g.ox, dy = g.oy - py, d = Math.hypot(dx, dy) / g.k, a = (q.cap + g.tour) * D2R + Math.atan2(dx, dy); return { x: q.x + Math.cos(a) * d, z: q.z + Math.sin(a) * d } }
function versEventail(x, z) { const g = geoEventail(), q = SOLR.pose || NOUS, v = versPoint(q, x, z), a = (v.g - q.cap - g.tour) * D2R; return { x: g.ox + Math.sin(a) * v.d * g.k, y: g.oy - Math.cos(a) * v.d * g.k, dedans: Math.abs(ecartA(v.g, q.cap + g.ax)) < g.demi && v.d < SOLR.por * NM } }
function avancerEventail() {
  if (!SOLR.ev) { const c = document.createElement('canvas'); c.width = EL; c.height = EH; SOLR.ev = c; SOLR.ctx = c.getContext('2d') }
  if (SOLR.gel) return; if (SOLR.ligne >= EH) { SOLR.ligne = 0 } if (!SOLR.ligne) SOLR.poseN = { x: NOUS.x, z: NOUS.z, cap: NOUS.cap };
  const g = geoEventail(), n = 12, im = SOLR.ctx.createImageData(EL, n), q = SOLR.poseN; if (!SOLR.tampon) { SOLR.tampon = document.createElement('canvas'); SOLR.tampon.width = EL; SOLR.tampon.height = EH } const t = SOLR.tampon.getContext('2d'); if (!SOLR.ligne) t.clearRect(0, 0, EL, EH);
  const c0 = (q.cap + g.tour) * D2R, axe = (g.ax - g.tour) * D2R, demi = g.demi * D2R, fin = SOLR.mode == 3;
  for (let j = 0; j < n; j++) for (let i = 0; i < EL; i++) { const dx = 93 + i * 2 - g.ox, dy = g.oy - 58 - (SOLR.ligne + j) * 2, r = Math.hypot(dx, dy), k = 4 * (j * EL + i); im.data[k + 3] = 255; const an = Math.atan2(dx, dy); if (r > 750 || Math.abs(an - axe) > demi) { im.data[k] = 5; im.data[k + 1] = 9; im.data[k + 2] = 13; continue } const d = r / g.k, a = c0 + an, ux = Math.cos(a), uz = Math.sin(a), v = SOLR.mode == 2 ? .13 : .9; const e = VERT(pixelSol(q.x + ux * d, q.z + uz * d, ux, uz, (fin ? .08 : .14) + .5 * d / (PORTEE_SOL * NM), fin) * v); im.data[k] = e[0]; im.data[k + 1] = e[1]; im.data[k + 2] = e[2] }
  t.putImageData(im, 0, SOLR.ligne); SOLR.ligne += n; if (SOLR.ligne >= EH) { SOLR.ctx.drawImage(SOLR.tampon, 0, 0); SOLR.pose = q }
}
const dureeImage = (d, t) => Math.max(2, (1.6 + .078 * d) * Math.pow(t / 10, .35));
function refusImage(x, z) { const v = versPoint(NOUS, x, z), a = Math.abs(ecartA(v.g, NOUS.cap)); return v.d > PORTEE_SOL * NM ? 'OUT OF RANGE - 160 NM MAX' : a < AVEUGLE || a > 180 - AVEUGLE ? 'BLIND ZONE - 4 DEG NOSE AND TAIL' : v.d < 6 * NM ? 'TOO CLOSE' : null }
function prendreImage(x, z, t) {
  const v = versPoint(NOUS, x, z), N = 512, c = document.createElement('canvas'); c.width = c.height = N; const g = c.getContext('2d'); g.fillStyle = '#050c0a'; g.fillRect(0, 0, N, N); const d = v.d / NM;
  SOLR.image = { x, z, t, d, g: v.g, N, c, ctx: g, ligne: 0, fait: 0, T: dureeImage(d, t), grain: borne(.08 + .62 * d / PORTEE_SOL, .08, .75), avant: SOLR.image && SOLR.image.ligne > 60 ? SOLR.image : null, ux: Math.cos(v.g * D2R), uz: Math.sin(v.g * D2R) }; SOLR.image.avant && (SOLR.image.avant.avant = null); SOLR.prochain = { x, z, t }; SOLR.mode0 = SOLR.mode; SOLR.actif = 1
}
function avancerImage(dt) {
  const I = SOLR.image; if (!I || I.ligne >= I.N || SOLR.gel) return; I.fait += dt; const fin = Math.min(I.N, Math.min(I.ligne + 40, Math.floor(I.fait / I.T * I.N))), n = fin - I.ligne; if (n < 1) return;
  const L = I.t * NM, p = L / I.N, im = I.ctx.createImageData(I.N, n);
  for (let j = 0; j < n; j++) for (let i = 0; i < I.N; i++) { const x = I.x + L / 2 - (I.ligne + j) * p, z = I.z - L / 2 + i * p, e = VERT(pixelSol(x, z, I.ux, I.uz, I.grain, true)), k = 4 * (j * I.N + i); im.data[k] = e[0]; im.data[k + 1] = e[1]; im.data[k + 2] = e[2]; im.data[k + 3] = 255 }
  I.ctx.putImageData(im, 0, I.ligne);
  for (const q of [...PISTES.filter(q => q.cat > 1), ...EMET.map(e => ({ ...e, cat: 3, cap: 40 }))]) { const y = (I.x + L / 2 - q.x) / p; if (y < I.ligne || y >= fin) continue; const x = (q.z - I.z + L / 2) / p, m = MODELES[q.modele], a = q.cap * D2R; for (const b of m.b) for (let k = 0; k < Math.max(1, b[3] / 14); k++) { const u = b[0] + (k / Math.max(1, b[3] / 14) - .5) * b[3] * .95, w = b[1]; const s = borne(6 / p, 1.6, 5); I.ctx.fillStyle = `rgba(215,255,210,${.55 + .45 * Math.random()})`; I.ctx.fillRect(x + (Math.sin(a) * u + Math.cos(a) * w) / p - s / 2, y - (Math.cos(a) * u - Math.sin(a) * w) / p - s / 2, s, s) } }
  I.ligne = fin;
}
