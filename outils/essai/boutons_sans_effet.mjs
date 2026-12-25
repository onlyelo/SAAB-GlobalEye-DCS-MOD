// Liste les commandes du poste que ni les scripts ni le modèle de vol ne citent : node outils/essai/boutons_sans_effet.mjs
// Tient compte des noms construits par morceaux ("OP"..n.."_PAGE_AIR", "GENERATEUR_"..i). Indice, pas preuve : une commande citée peut rester sans grand effet.
import fs from 'node:fs'; import p from 'node:path';
const s = fs.readFileSync('mod/Cockpit/Scripts/commandes.lua', 'utf8');
const c = [...s.matchAll(/nom = "([A-Z0-9_]+)", systeme = "(\w+)"/g)].map(m => [m[1], m[2]]);
const L = [], w = d => { for (const e of fs.readdirSync(d, { withFileTypes: true })) { const q = p.join(d, e.name); if (e.isDirectory()) w(q); else if (/\.(lua|h|cpp)$/.test(e.name) && !/command_defs|commandes\.lua|clickable|reseau_liste|positions_depart|devices/.test(e.name)) L.push(q); } };
w('mod/Cockpit/Scripts'); w('efm/src');
const t = L.map(f => fs.readFileSync(f, 'utf8').replace(/--[^\n"]*$/gm, '')).join('\n'), M = new Set([...t.matchAll(/["'\[.\s{(,]([A-Z0-9_]{2,})\b/g)].map(m => m[1]));
const objets = /_CACHE$|^(ACCOUDOIR|PARE_SOLEIL|TABLETTE|FAUTEUIL)_/; // caches et mobilier : bouger est leur seule fonction (argument animé du modèle)
const parlot = /^(CURSEUR_[GD]_|LAT_[GD]_\d|CLAVIER_[GD]_\d|SYSTEME_\d|OP\d_PAGE_|RADIO_[GD]_COM2?$|AUDIO_[GD]_\d|VOLANT_[GD]_ALTERNAT$)/; // traités en bloc par les scripts
const vu = (n, y) => { if (M.has(n) || parlot.test(n)) return true; if (y === 'ECLAIRAGE' && new RegExp(`nom = "${n}"[^\\n]*"AXE"`).test(s)) return true; const x = n.replace(/^OP\d_/, ''); if (x !== n) return M.has('_' + x) || M.has(x) || M.has('_' + x.replace(/_?\d+$/, '_')) || M.has(x.replace(/\d+$/, '')) && /\d$/.test(x) || M.has('_' + x.replace(/\d+$/, '')) && /\d$/.test(x); for (const r of [/_[GD]$/, /_?\d+$/]) if (r.test(n)) { const y = n.replace(r, ''); if (M.has(y + '_') || M.has(y)) return true; } const g = n.match(/^(.*_)[GD]_(.*)$/); return !!g && M.has(g[1]) ; };
const g = {}; let k = 0; for (const [n, y] of c) if (!objets.test(n) && !vu(n, y)) { (g[y] ??= []).push(n); k++; }
console.log(`${c.length} commandes, ${k} sans effet trouvé`); for (const y in g) console.log(`${y} (${g[y].length}) : ${g[y].join(' ')}`);
