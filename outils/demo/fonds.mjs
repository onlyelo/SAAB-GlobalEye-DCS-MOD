// Démo web du poste arrière : fonds de carte du Caucase en WebP et altitudes en PNG (rouge = partie haute, vert = partie basse, par pas de 4 m ; bleu = eau).
// node outils/demo/fonds.mjs
import fs from 'fs'; import { ouvrir } from '../textures/chrome.mjs'; import { altitudes, REGIONS } from '../../export/arriere/fond.mjs';
const S = 'demo_arriere/fond/', nav = await ouvrir(); await nav.page('<body></body>', 100, 100);
const conv = async (b64, t, type, q) => Buffer.from((await nav.js(`(async()=>{const i=new Image();i.src='data:image/png;base64,${b64}';await i.decode();const c=new OffscreenCanvas(${t},${t}),x=c.getContext('2d');x.imageSmoothingQuality='high';x.drawImage(i,0,0,${t},${t});const b=await c.convertToBlob({type:'${type}',quality:${q}});return await new Promise(r=>{const f=new FileReader();f.onload=()=>r(f.result.split(',')[1]);f.readAsDataURL(b)})})()`)), 'base64');
for (const n of process.argv[2] == 'alt' ? [] : ['a1', 'b1', 'b2', 'c2', 'c3', 'c5', 'c6', 'd10', 'd11', 'd12', 'd16', 'd17', 'd18', 'd22', 'd23', 'd24']) {
	const f = `export/arriere/tuiles/Caucasus_${n}.png`; if (!fs.existsSync(f)) { console.log('absent', n); continue }
	const b = await conv(fs.readFileSync(f).toString('base64'), 2048, 'image/webp', .72); fs.writeFileSync(S + n + '.webp', b); console.log(n, (b.length / 1024 | 0) + ' ko') }
const N = 2560, pas = 240, X0 = -200000 + N * pas / 2, Z0 = 690000 - N * pas / 2, h = await altitudes(REGIONS.Caucasus, X0, Z0, N, N, pas);
const d = Buffer.alloc(N * N * 3); for (let k = 0; k < N * N; k++) { const eau = h[k] <= .5, v = Math.max(0, Math.min(65535, Math.round(h[k] / 4))); d[3 * k] = v >> 8; d[3 * k + 1] = v & 255; d[3 * k + 2] = eau ? 255 : 0 }
import zlib from 'zlib'; const l = Buffer.alloc(N * (N * 3 + 1)); for (let y = 0; y < N; y++) { const o = y * (N * 3 + 1); l[o] = y ? 2 : 0; for (let x = 0; x < N * 3; x++) l[o + 1 + x] = d[y * N * 3 + x] - (y ? d[(y - 1) * N * 3 + x] : 0) & 255 }
const m = (t, b) => { const o = Buffer.alloc(b.length + 12); o.writeUInt32BE(b.length); o.write(t, 4, 'latin1'); b.copy(o, 8); o.writeUInt32BE(zlib.crc32(o.subarray(4, 8 + b.length)), 8 + b.length); return o }, e = Buffer.alloc(13); e.writeUInt32BE(N); e.writeUInt32BE(N, 4); e[8] = 8; e[9] = 2;
const p = Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), m('IHDR', e), m('IDAT', zlib.deflateSync(l, { level: 9 })), m('IEND', Buffer.alloc(0))]); fs.writeFileSync(S + 'altitudes.png', p); console.log('altitudes', (p.length / 1024 | 0) + ' ko', 'nord', X0, 'est', Z0);
await nav.fermer(); process.exit(0);
