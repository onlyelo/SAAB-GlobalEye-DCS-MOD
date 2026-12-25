// Réunit les trois guides en une page : node outils/manuel.mjs -> docs/MANUEL.html
import fs from 'node:fs';
const GUIDES = [['touches', 'TOUCHES'], ['pilote', 'GUIDE_PILOTE'], ['operateurs', 'GUIDE_OPERATEURS']];
const ech = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const ligne = s => ech(s).split(/(`[^`]*`)/).map(x => x.startsWith('`') ? `<code>${x.slice(1, -1)}</code>` : x
	.replace(/\*\*(.+?)\*\*/g, '<b>$1</b>').replace(/\[([^\]]+)\]\(([^)]+)\)/g, (_, t, u) => { const g = GUIDES.find(g => u.startsWith(g[1])); return g ? `<a href="#${g[0]}">${g[0] === 'touches' ? 'Touches' : g[0] === 'pilote' ? 'Guide du pilote' : 'Guide des opérateurs'}</a>` : t; })).join('');
// le gras peut entourer un `code` : on le traite avant de découper
const riche = s => ligne(s).replace(/\*\*(.+?)\*\*/g, '<b>$1</b>');
function page(md) {
	let h = '', liste = null, table = 0;
	const fermer = () => { if (liste) h += `</${liste}>`; if (table) h += '</tbody></table></div>'; liste = null; table = 0; };
	for (const l of md.split(/\r?\n/)) {
		let m;
		if (/^\|[\s|:-]+\|$/.test(l)) continue;
		if (l.startsWith('|')) {
			const c = l.slice(1, l.lastIndexOf('|')).split(/(?<!\\)\|/).map(x => riche(x.trim().replace(/\\\|/g, '|')));
			if (!table) { fermer(); table = 1; h += `<div class="t"><table><thead><tr>${c.map(x => `<th>${x}</th>`).join('')}</tr></thead><tbody>`; } else h += `<tr>${c.map(x => `<td>${x}</td>`).join('')}</tr>`;
		} else if ((m = l.match(/^(- |\d+\. )(.*)/))) {
			const t = m[1] === '- ' ? 'ul' : 'ol'; if (liste !== t) { fermer(); liste = t; h += `<${t}>`; } h += `<li>${riche(m[2])}</li>`;
		} else { fermer(); if ((m = l.match(/^(#+) (.*)/))) h += `<h${m[1].length}>${riche(m[2])}</h${m[1].length}>`; else if (l.trim()) h += `<p>${riche(l)}</p>`; }
	}
	fermer(); return h;
}
const corps = GUIDES.map(([id, f]) => `<section id="${id}">${page(fs.readFileSync(new URL(`../docs/${f}.md`, import.meta.url), 'utf8'))}</section>`).join('\n');
fs.writeFileSync(new URL('../docs/MANUEL.html', import.meta.url), `<!DOCTYPE html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Manuel du GlobalEye</title>
<style>:root{color-scheme:light dark;--f:#fff;--e:#1b1f24;--l:#d5dae0;--a:#0b62a8;--c:#eef1f4}@media(prefers-color-scheme:dark){:root{--f:#15181c;--e:#e4e7ea;--l:#343a42;--a:#6cb6ee;--c:#23282e}}
body{margin:0 auto;padding:16px;max-width:820px;background:var(--f);color:var(--e);font:16px/1.5 system-ui,sans-serif}h1{margin:48px 0 8px;font-size:26px}h2{margin:32px 0 8px;font-size:19px}nav{position:sticky;top:0;background:var(--f);padding:10px 0;border-bottom:1px solid var(--l);display:flex;flex-wrap:wrap;gap:6px 18px}a{color:var(--a)}section{scroll-margin-top:50px}
.t{overflow-x:auto}table{border-collapse:collapse;width:100%}th,td{text-align:left;vertical-align:top;padding:7px 10px 7px 0;border-bottom:1px solid var(--l)}code{background:var(--c);padding:1px 5px;border-radius:4px;font-size:.9em;overflow-wrap:anywhere}li{margin:3px 0}</style>
<body><nav><a href="#touches">Touches</a><a href="#pilote">Guide du pilote</a><a href="#operateurs">Guide des opérateurs</a></nav>
${corps}</body></html>`);
