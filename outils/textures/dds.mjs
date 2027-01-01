// Convertit textures/finales/*.png au format du jeu (DDS) avec toutes les tailles réduites.
//   node outils/textures/dds.mjs [filtre]     -> mod/Textures/gefr_<NOM>.dds
// _col, _emi, _roughmet : BC7 (mode 6). _nrm : BC5, vert inversé (DirectX, comme le jeu).
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { spawnSync } from 'node:child_process';
import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads';
import { fileURLToPath } from 'node:url';

const racine = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const SRC = process.env.TEX_SRC || path.join(racine, 'textures/finales'); // TEX_SRC, TEX_DST, TEX_PREFIXE : pour un autre projet
const DST = process.env.TEX_DST || path.join(racine, 'mod/Textures');
export const PREFIXE = process.env.TEX_PREFIXE || 'gefr_';
const LIN = new Float32Array(256);
for (let i = 0; i < 256; i++) LIN[i] = Math.pow(i / 255, 2.2);

function taillePng(f) {
  const d = Buffer.alloc(24), h = fs.openSync(f, 'r');
  fs.readSync(h, d, 0, 24, 0); fs.closeSync(h);
  return [d.readUInt32BE(16), d.readUInt32BE(20)];
}
function lire(f, w, h) {
  const r = spawnSync('ffmpeg', ['-v', 'error', '-i', f, '-vf', `scale=${w}:${h}:flags=area`, '-f', 'rawvideo', '-pix_fmt', 'rgba', '-'],
    { maxBuffer: w * h * 4 + 1e6, windowsHide: true });
  if (r.status !== 0 || r.stdout.length !== w * h * 4) throw new Error(`${f} : ${r.stderr}`);
  return new Uint8Array(r.stdout.buffer, r.stdout.byteOffset, r.stdout.length);
}
// Moitié de taille : couleur en lumière linéaire, normales renormalisées.
function reduire(s, w, h, genre) {
  const W = Math.max(1, w >> 1), H = Math.max(1, h >> 1), d = new Uint8Array(W * H * 4);
  const dx = w > 1 ? 4 : 0, dy = h > 1 ? w * 4 : 0;
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const a = (y * (h > 1 ? 2 : 1) * w + x * (w > 1 ? 2 : 1)) * 4, b = a + dx, c = a + dy, e = c + dx, o = (y * W + x) * 4;
    if (genre === 'nrm') {
      let nx = s[a] + s[b] + s[c] + s[e] - 510, ny = s[a + 1] + s[b + 1] + s[c + 1] + s[e + 1] - 510, nz = s[a + 2] + s[b + 2] + s[c + 2] + s[e + 2] - 510;
      const l = 127.5 / (Math.hypot(nx, ny, nz) || 1);
      d[o] = nx * l + 128; d[o + 1] = ny * l + 128; d[o + 2] = nz * l + 128; d[o + 3] = 255;
    } else if (genre === 'roughmet' || genre === 'masque') {
      for (let k = 0; k < 4; k++) d[o + k] = (s[a + k] + s[b + k] + s[c + k] + s[e + k] + 2) >> 2;
    } else {
      for (let k = 0; k < 3; k++) d[o + k] = Math.pow((LIN[s[a + k]] + LIN[s[b + k]] + LIN[s[c + k]] + LIN[s[e + k]]) / 4, 1 / 2.2) * 255 + 0.5;
      d[o + 3] = (s[a + 3] + s[b + 3] + s[c + 3] + s[e + 3] + 2) >> 2;
    }
  }
  return [d, W, H];
}
const P = new Float64Array(64);
function bloc(s, w, h, bx, by) {
  for (let y = 0; y < 4; y++) for (let x = 0; x < 4; x++) {
    const i = (Math.min(h - 1, by + y) * w + Math.min(w - 1, bx + x)) * 4, o = (y * 4 + x) * 4;
    P[o] = s[i]; P[o + 1] = s[i + 1]; P[o + 2] = s[i + 2]; P[o + 3] = s[i + 3];
  }
}
const PW = [0, 4, 9, 13, 17, 21, 26, 30, 34, 38, 43, 47, 51, 55, 60, 64];
const idx = new Uint8Array(16), meil = new Uint8Array(16), A = new Float64Array(4), B = new Float64Array(4), qa = new Int32Array(4), qb = new Int32Array(4), ma = new Int32Array(4), mb = new Int32Array(4);
let err, pa, pb;
function quant(v, q) { // 7 bits + 1 bit commun
  let best = 0, be = Infinity;
  for (let p = 0; p < 2; p++) {
    let e = 0;
    for (let k = 0; k < 4; k++) { const c = Math.max(0, Math.min(127, Math.round((v[k] - p) / 2))); e += (c * 2 + p - v[k]) ** 2; }
    if (e < be) { be = e; best = p; }
  }
  if (v[3] >= 254.5) best = 1;
  for (let k = 0; k < 4; k++) q[k] = Math.max(0, Math.min(127, Math.round((v[k] - best) / 2)));
  return best;
}
function essai() {
  const p0 = quant(A, qa), p1 = quant(B, qb); let e = 0;
  const a0 = qa[0] * 2 + p0, a1 = qa[1] * 2 + p0, a2 = qa[2] * 2 + p0, a3 = qa[3] * 2 + p0;
  const d0 = qb[0] * 2 + p1 - a0, d1 = qb[1] * 2 + p1 - a1, d2 = qb[2] * 2 + p1 - a2, d3 = qb[3] * 2 + p1 - a3;
  const dd = d0 * d0 + d1 * d1 + d2 * d2 + d3 * d3;
  for (let i = 0; i < 16; i++) {
    const o = i * 4, x = P[o] - a0, y = P[o + 1] - a1, z = P[o + 2] - a2, t = P[o + 3] - a3;
    let n = dd ? Math.round((x * d0 + y * d1 + z * d2 + t * d3) / dd * 15) : 0;
    n = n < 0 ? 0 : n > 15 ? 15 : n;
    const f = PW[n] / 64;
    e += (x - f * d0) ** 2 + (y - f * d1) ** 2 + (z - f * d2) ** 2 + (t - f * d3) ** 2; idx[i] = n;
  }
  if (e < err) { err = e; meil.set(idx); ma.set(qa); mb.set(qb); pa = p0; pb = p1; }
}
function bc7(out, o) {
  let m0 = 0, m1 = 0, m2 = 0, m3 = 0;
  for (let i = 0; i < 64; i += 4) { m0 += P[i]; m1 += P[i + 1]; m2 += P[i + 2]; m3 += P[i + 3]; }
  m0 /= 16; m1 /= 16; m2 /= 16; m3 /= 16;
  // axe principal
  let c00 = 0, c01 = 0, c02 = 0, c03 = 0, c11 = 0, c12 = 0, c13 = 0, c22 = 0, c23 = 0, c33 = 0;
  for (let i = 0; i < 64; i += 4) {
    const x = P[i] - m0, y = P[i + 1] - m1, z = P[i + 2] - m2, t = P[i + 3] - m3;
    c00 += x * x; c01 += x * y; c02 += x * z; c03 += x * t; c11 += y * y; c12 += y * z; c13 += y * t; c22 += z * z; c23 += z * t; c33 += t * t;
  }
  err = Infinity;
  if (c00 + c11 + c22 + c33 < 0.5) { A[0] = B[0] = m0; A[1] = B[1] = m1; A[2] = B[2] = m2; A[3] = B[3] = m3; essai(); } else {
    let u = c00 + 1e-3, v = c01 + c11 + 2e-3, w = c02 + c22 + 3e-3, t = c03 + c33;
    if (c00 >= c11 && c00 >= c22 && c00 >= c33) { u = c00; v = c01; w = c02; t = c03; } else if (c11 >= c22 && c11 >= c33) { u = c01; v = c11; w = c12; t = c13; } else if (c22 >= c33) { u = c02; v = c12; w = c22; t = c23; } else { u = c03; v = c13; w = c23; t = c33; }
    for (let k = 0; k < 4; k++) {
      const a = c00 * u + c01 * v + c02 * w + c03 * t, b = c01 * u + c11 * v + c12 * w + c13 * t, c = c02 * u + c12 * v + c22 * w + c23 * t, d = c03 * u + c13 * v + c23 * w + c33 * t;
      const l = Math.sqrt(a * a + b * b + c * c + d * d) || 1; u = a / l; v = b / l; w = c / l; t = d / l;
    }
    let lo = Infinity, hi = -Infinity;
    for (let i = 0; i < 64; i += 4) { const q = (P[i] - m0) * u + (P[i + 1] - m1) * v + (P[i + 2] - m2) * w + (P[i + 3] - m3) * t; if (q < lo) lo = q; if (q > hi) hi = q; }
    A[0] = m0 + u * lo; A[1] = m1 + v * lo; A[2] = m2 + w * lo; A[3] = m3 + t * lo;
    B[0] = m0 + u * hi; B[1] = m1 + v * hi; B[2] = m2 + w * hi; B[3] = m3 + t * hi;
    essai();
    // un affinage par moindres carrés
    let aa = 0, ab = 0, bb = 0; const ax = [0, 0, 0, 0], bx = [0, 0, 0, 0];
    for (let i = 0; i < 16; i++) { const f = PW[meil[i]] / 64, g = 1 - f; aa += g * g; ab += f * g; bb += f * f; for (let k = 0; k < 4; k++) { ax[k] += g * P[i * 4 + k]; bx[k] += f * P[i * 4 + k]; } }
    const det = aa * bb - ab * ab;
    if (Math.abs(det) > 1e-6) { for (let k = 0; k < 4; k++) { A[k] = (ax[k] * bb - bx[k] * ab) / det; B[k] = (bx[k] * aa - ax[k] * ab) / det; } essai(); }
  }
  let a = ma, b = mb, p0 = pa, p1 = pb;
  if (meil[0] > 7) { a = mb; b = ma; p0 = pb; p1 = pa; for (let i = 0; i < 16; i++) meil[i] = 15 - meil[i]; }
  // écriture : mode 6 (bit 6), 4 x (7+7), 2 bits communs, indices
  let acc = 64, n = 7, q = o;
  const met = (v, l) => { acc += v * 2 ** n; n += l; while (n >= 8) { out[q++] = acc % 256; acc = Math.floor(acc / 256); n -= 8; } };
  for (let k = 0; k < 4; k++) { met(a[k], 7); met(b[k], 7); }
  met(p0, 1); met(p1, 1); met(meil[0], 3);
  for (let i = 1; i < 16; i++) met(meil[i], 4);
}
function bc4(out, o, k, inv) {
  let hi = 0, lo = 255; const v = idx;
  for (let i = 0; i < 16; i++) { v[i] = inv ? 255 - P[i * 4 + k] : P[i * 4 + k]; if (v[i] > hi) hi = v[i]; if (v[i] < lo) lo = v[i]; }
  out[o] = hi; out[o + 1] = lo;
  let bits = 0, n = 0, q = o + 2; const d = hi - lo;
  for (let i = 0; i < 16; i++) {
    let t = d ? Math.round((hi - v[i]) / d * 7) : 0;
    t = t === 0 ? 0 : t === 7 ? 1 : t + 1;
    bits |= t << n; n += 3; if (n >= 8) { out[q++] = bits & 255; bits >>= 8; n -= 8; }
  }
}
function entete(w, h, mips, bc5) {
  const b = Buffer.alloc(bc5 ? 128 : 148);
  b.write('DDS ', 0, 'latin1'); b.writeUInt32LE(124, 4); b.writeUInt32LE(0xA1007, 8); b.writeUInt32LE(h, 12); b.writeUInt32LE(w, 16);
  b.writeUInt32LE(Math.max(1, (w + 3) >> 2) * Math.max(1, (h + 3) >> 2) * 16, 20); b.writeUInt32LE(mips, 28);
  b.writeUInt32LE(32, 76); b.writeUInt32LE(4, 80); b.write(bc5 ? 'BC5U' : 'DX10', 84, 'latin1'); b.writeUInt32LE(0x401008, 108);
  if (!bc5) { b.writeUInt32LE(98, 128); b.writeUInt32LE(3, 132); b.writeUInt32LE(1, 140); }
  return b;
}
function convertir(nom) {
  const genre = nom.match(/_([a-z]+)$/)[1], f = path.join(SRC, nom + '.png');
  let [w, h] = taillePng(f);
  if (genre === 'roughmet' && w > 4096) { w >>= 1; h >>= 1; }
  let s = lire(f, w, h);
  const mips = Math.floor(Math.log2(Math.max(w, h))) + 1, morceaux = [entete(w, h, mips, genre === 'nrm')];
  for (let m = 0; m < mips; m++) {
    const cw = Math.max(1, (w + 3) >> 2), ch = Math.max(1, (h + 3) >> 2), out = Buffer.alloc(cw * ch * 16);
    for (let y = 0, o = 0; y < ch; y++) for (let x = 0; x < cw; x++, o += 16) {
      bloc(s, w, h, x * 4, y * 4);
      if (genre === 'nrm') { bc4(out, o, 0, false); bc4(out, o + 8, 1, true); } else bc7(out, o);
    }
    morceaux.push(out);
    if (m < mips - 1) [s, w, h] = reduire(s, w, h, genre);
  }
  fs.writeFileSync(path.join(DST, PREFIXE + nom + '.dds'), Buffer.concat(morceaux));
  return morceaux.reduce((a, b) => a + b.length, 0);
}

if (isMainThread) {
  const t0 = Date.now(), filtre = new RegExp(process.argv[2] || '.');
  fs.mkdirSync(DST, { recursive: true });
  const liste = fs.readdirSync(SRC).filter(f => f.endsWith('.png') && filtre.test(f)).map(f => f.slice(0, -4))
    .map(n => [n, taillePng(path.join(SRC, n + '.png'))]).sort((a, b) => b[1][0] * b[1][1] - a[1][0] * a[1][1]).map(x => x[0]);
  let total = 0, fait = 0, fautes = 0;
  const n = Math.min(8, liste.length, os.cpus().length - 4);
  for (let i = 0; i < n; i++) {
    const w = new Worker(fileURLToPath(import.meta.url), { workerData: 1 });
    const suite = () => liste.length ? w.postMessage(liste.shift()) : w.terminate();
    w.on('message', m => { if (m.faute) { fautes++; console.log('FAUTE', m.faute); } else { total += m.taille; fait++; } suite(); });
    w.on('error', e => { fautes++; console.log('FAUTE', e.message); });
    suite();
  }
  process.on('exit', () => console.log(`${fait} textures, ${(total / 1e6).toFixed(0)} Mo, ${fautes} faute(s), ${((Date.now() - t0) / 1000).toFixed(0)} s`));
} else if (workerData) {
  parentPort.on('message', nom => { try { parentPort.postMessage({ nom, taille: convertir(nom) }); } catch (e) { parentPort.postMessage({ faute: nom + ' ' + e.message }); } });
}
