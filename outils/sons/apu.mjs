// Fabrique le bruit de l'APU (boucle de 4 s, sans raccord audible) : node outils/sons/apu.mjs. Tout est calculé ici, aucun enregistrement.
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const M = path.join(path.dirname(fileURLToPath(import.meta.url)), '../../mod/Sounds'), HZ = 44100, D = 4, N = HZ * D, x = new Float64Array(N);
let g = 6500; const alea = () => (g = (g * 16807) % 2147483647) / 2147483647;
const son = (f, a) => { f = Math.round(f * D) / D; const w = 2 * Math.PI * f / HZ, p = alea() * 6.283; for (let i = 0; i < N; i++) x[i] += a * Math.sin(w * i + p); }; // fréquences entières sur 4 s : la boucle se referme
for (const [f, a] of [[1180, 0.55], [1183, 0.2], [2360, 0.2], [3540, 0.07], [590, 0.35], [295, 0.3], [118, 0.45], [177, 0.25]]) son(f, a); // turbine, engrenages, ronflement de la structure
for (let k = 0; k < 420; k++) { const f = 90 * Math.pow(45, alea()); son(f, 0.075 * Math.pow(300 / Math.max(f, 300), 0.45)); } // souffle
let r = 0; for (let i = 0; i < N; i++) { x[i] = Math.tanh(x[i] * (1 + 0.06 * Math.sin(2 * Math.PI * i / N * 3)) * 0.55); r += x[i] * x[i]; }
r = Math.sqrt(r / N); let p = 0; for (let i = 0; i < N; i++) { x[i] = Math.tanh(x[i] * 0.3 / r); p = Math.max(p, Math.abs(x[i])); }
const b = Buffer.alloc(44 + N * 2); b.write('RIFF', 0); b.writeUInt32LE(36 + N * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(HZ, 24); b.writeUInt32LE(HZ * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(N * 2, 40);
let e = 0; for (let i = 0; i < N; i++) { b.writeInt16LE(Math.round(x[i] * 32000), 44 + i * 2); e += x[i] * x[i]; }
fs.writeFileSync(path.join(M, 'Effects/GlobalEye_FR/apu.wav'), b); fs.writeFileSync(path.join(M, 'sdef/GlobalEye_FR/apu.sdef'), 'wave = "Effects/GlobalEye_FR/apu"\ninner_radius = 10\nouter_radius = 100\ngain = 1\n');
console.log('apu.wav', D + ' s', 'niveau moyen', (20 * Math.log10(Math.sqrt(e / N))).toFixed(1), 'dB, crête', p.toFixed(2));
