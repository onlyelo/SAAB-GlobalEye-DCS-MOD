// Tuto arrière en un seul fichier, à ouvrir sans connexion : node outils/demo/assembler.mjs
import fs from 'fs'; const D = 'demo_arriere/', S = 'docs/notice/GlobalEye_tuto_interactif.html';
let h = fs.readFileSync(D + 'index.html', 'utf8'); const f = ['boutons.json', ...fs.readdirSync(D + 'fond').map(n => 'fond/' + n)];
const donnees = f.map(n => `<script type="text/plain" id="f:${n}">${fs.readFileSync(D + n, 'base64')}</script>`).join('\n');
h = h.replace(/<script src="(\w+\.js)"><\/script>/g, (m, n) => (n == 'monde.js' ? donnees : '') + '<script>\n' + fs.readFileSync(D + n, 'utf8') + '</script>');
fs.writeFileSync(S, h); console.log(S, (h.length / 1e6).toFixed(1) + ' Mo');
