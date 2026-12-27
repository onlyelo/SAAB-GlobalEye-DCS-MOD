// Fabrique la mission d'essai GLOBALEYE_ESSAI.miz : node outils/essai/mission.mjs <dossier d'une mission décompressée du Caucase> [nuit|pilote|froid|piste|ils|capteurs|soleil|pluie] [nuit : même mission à 22 h]
import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os'; import zlib from 'node:zlib'; import { spawnSync } from 'node:child_process'; import { fileURLToPath } from 'node:url';
const ici = path.dirname(fileURLToPath(import.meta.url)), src = process.argv[2], genre = process.argv[3] ?? '', soir = process.argv[4] === 'nuit', tmp = path.join(os.tmpdir(), 'mission_globaleye.lua');
const r = spawnSync('G:/DCS World/bin/luae.exe', [path.join(ici, 'mission.lua'), path.join(src, 'mission'), tmp, genre === 'nuit' || soir ? '79200' : genre === 'soleil' ? '70200' : '36000', genre], { encoding: 'utf8' });
if (r.status !== 0 || r.stderr) throw new Error(r.stdout + r.stderr);
const dest = path.join(os.homedir(), `Saved Games/DCS/Missions/GLOBALEYE_ESSAI${genre && '_' + genre.toUpperCase()}${soir ? '_NUIT' : ''}.miz`);
const F = [['mission', fs.readFileSync(tmp)], ...['options', 'warehouses', 'theatre', 'l10n/DEFAULT/dictionary', 'l10n/DEFAULT/mapResource'].map(n => [n, fs.readFileSync(path.join(src, n))])];
const T = new Uint32Array(256).map((_, n) => { for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1; return n >>> 0; });
const crc = b => { let c = ~0; for (const x of b) c = T[(c ^ x) & 255] ^ (c >>> 8); return ~c >>> 0; };
let o = 0; const L = [], C = [];
for (const [n, d] of F) {
  const z = zlib.deflateRawSync(d), h = Buffer.alloc(30), c = Buffer.alloc(46), N = Buffer.from(n);
  h.writeUInt32LE(0x04034b50, 0); h.writeUInt16LE(20, 4); h.writeUInt16LE(8, 8); h.writeUInt16LE(33, 12); h.writeUInt32LE(crc(d), 14); h.writeUInt32LE(z.length, 18); h.writeUInt32LE(d.length, 22); h.writeUInt16LE(N.length, 26);
  c.writeUInt32LE(0x02014b50, 0); c.writeUInt16LE(20, 4); h.copy(c, 6, 4, 30); c.writeUInt32LE(o, 42);
  L.push(h, N, z); C.push(c, N); o += 30 + N.length + z.length;
}
const cd = Buffer.concat(C), e = Buffer.alloc(22); e.writeUInt32LE(0x06054b50, 0); e.writeUInt16LE(F.length, 8); e.writeUInt16LE(F.length, 10); e.writeUInt32LE(cd.length, 12); e.writeUInt32LE(o, 16);
fs.writeFileSync(dest, Buffer.concat([...L, cd, e])); console.log('mission écrite :', dest);
