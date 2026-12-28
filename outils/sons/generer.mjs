// Fabrique les sons d'alarme du poste : node outils/sons/generer.mjs. Voix de Windows + carillons calculés ici, aucun téléchargement.
// Numéros = VOIX_NUMERO de efm/src/alertes.h.
import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os'; import { spawnSync } from 'node:child_process'; import { fileURLToPath } from 'node:url';
const ici = path.dirname(fileURLToPath(import.meta.url)), M = path.join(ici, '../../mod/Sounds'), E = path.join(M, 'Effects/GlobalEye_FR'), S = path.join(M, 'sdef/GlobalEye_FR');
for (const d of [E, S]) fs.mkdirSync(d, { recursive: true });
const VOIX = { 1: [2, 'Stall. Stall.'], 2: [2, 'Overspeed.'], 3: [2, 'Terrain. Pull up!'], 4: [1, 'Sink rate.'], 5: [1, 'Too low. Gear.'], 6: [1, 'Too low. Flaps.'], 7: [1, 'Glide slope.'], 8: [1, 'Bank angle.'], 11: [1, 'Minimums.'], 12: [1, "Don't sink."],
	13: [2, 'Missile. Missile.'], 14: [2, 'Missile. Confirm release.'], 15: [1, 'Countermeasures low.'], 16: [1, 'Countermeasures empty.'], 17: [2, 'Missile. Flares!'], 18: [2, 'Missile. Chaff!'], 19: [1, 'Radar lock.'], // Systems/contre_mesures.lua
	20: [1, 'One thousand.'], 21: [1, 'Five hundred.'], 22: [2, 'Four hundred.'], 23: [2, 'Three hundred.'], 24: [2, 'Two hundred.'], 25: [2, 'One hundred.'], 26: [3, 'Fifty.'], 27: [3, 'Forty.'], 28: [3, 'Thirty.'], 29: [3, 'Twenty.'], 30: [3, 'Ten.'], 31: [2, 'Retard.'] };
const HZ = 44100, tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'sons_'));
const ecrire = (nom, x, gain) => { // x : échantillons -1..1
	const b = Buffer.alloc(44 + x.length * 2); b.write('RIFF', 0); b.writeUInt32LE(36 + x.length * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(HZ, 24); b.writeUInt32LE(HZ * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(x.length * 2, 40);
	const p = x.reduce((m, v) => Math.max(m, Math.abs(v)), 1e-6); x.forEach((v, i) => b.writeInt16LE(Math.round(v / p * 0.85 * 32767), 44 + i * 2));
	fs.writeFileSync(path.join(E, nom + '.wav'), b);
	fs.writeFileSync(path.join(S, nom + '.sdef'), `wave = "Effects/GlobalEye_FR/${nom}"\ninner_radius = 10\nouter_radius = 100\ngain = ${gain}\n`);
};
fs.writeFileSync(path.join(tmp, 'liste.txt'), Object.entries(VOIX).map(([n, [v, t]]) => `voix_${n}|${v}|${t}`).join('\r\n'));
const r = spawnSync('powershell', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', path.join(ici, 'voix.ps1'), '-Liste', path.join(tmp, 'liste.txt'), '-Dossier', tmp], { encoding: 'utf8' });
if (r.status !== 0 || r.stderr) throw new Error(r.stdout + r.stderr);
for (const n of Object.keys(VOIX)) {
	const b = fs.readFileSync(path.join(tmp, `voix_${n}.wav`)), d = b.indexOf('data') + 8; let x = [];
	for (let i = d; i + 1 < b.length; i += 2) x.push(b.readInt16LE(i) / 32768);
	const a = x.findIndex(v => Math.abs(v) > 0.01); let z = x.length - 1; while (z > a && Math.abs(x[z]) < 0.01) z--;
	x = x.slice(Math.max(0, a - 400), z + 2000);
	if (x.length < HZ * 0.15) throw new Error('voix vide : ' + n);
	ecrire('voix_' + n, x, 0.9); console.log('voix_' + n, (x.length / HZ).toFixed(2) + ' s', VOIX[n][1]);
}
// carillons : [début s, durée s, Hz]
const cloche = (notes, duree) => { const x = new Array(Math.round(duree * HZ)).fill(0); for (const [t0, d, f] of notes) for (let i = 0; i < d * HZ; i++) { const k = Math.round(t0 * HZ) + i, t = i / HZ; if (k < x.length) x[k] += Math.min(1, t / 0.004) * Math.min(1, (d - t) / 0.02) * Math.exp(-t * 4) * (Math.sin(6.28319 * f * t) + 0.35 * Math.sin(12.5664 * f * t) + 0.12 * Math.sin(18.8496 * f * t)); } return x; };
ecrire('carillon_rouge', cloche([0, 0.28, 0.56].map(t => [t, 0.26, 880]), 0.9), 0.8);
ecrire('carillon_ambre', cloche([[0, 0.7, 660]], 0.75), 0.6);
ecrire('voix_9', cloche([0, 0.12, 0.24, 0.42, 0.54, 0.66].map((t, i) => [t, 0.11, i % 3 === 2 ? 1040 : 780]), 0.85), 0.8);
ecrire('voix_10', cloche([[0, 0.9, 1318], [0, 0.9, 1047], [0, 0.9, 784]], 0.95), 0.5);
fs.rmSync(tmp, { recursive: true });
console.log(fs.readdirSync(E).length, 'sons');
