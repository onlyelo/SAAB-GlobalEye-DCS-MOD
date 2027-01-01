// Boule optronique : le vrai relief du Caucase vu de l'avion, calculé par la carte graphique. Villes, champs et cibles sont inventés autour.
const CAM = { mode: 1, az: 20, el: -9, champ: 10, voie: 1, con: 3, lum: 1.5, sol: null, piste: 0, pip: 0, gl: null, toile: null, prete: 0, dist: 0, laser: 0, arme: 0, code: 1688, glisse: 0 };
const CHAMPS = [40, 20, 10, 5, 2.5, 1.2, .6, .3, .15];
const VS = `#version 300 es
in vec2 p;out vec2 v;void main(){v=p;gl_Position=vec4(p,0,1);}`;
const FS = `#version 300 es
precision highp float;precision highp sampler2D;in vec2 v;out vec4 o;
uniform sampler2D uH;uniform vec3 uP,uF,uR,uU;uniform vec2 uT;uniform float uL,uPix,uCon,uLum,uTps;uniform int uV;uniform vec4 uVi[20];uniform vec4 uTe[14];
float ha(vec2 p){p=fract(p*vec2(.1031,.1030));p+=dot(p,p.yx+33.33);return fract((p.x+p.y)*p.x);}
float no(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(ha(i),ha(i+vec2(1,0)),f.x),mix(ha(i+vec2(0,1)),ha(i+1.),f.x),f.y);}
float al(vec2 p){return texture(uH,p/uL).r*1000.;}
float net(float c,float t){return 1.-smoothstep(.25,1.1,t*uPix/c);}
void main(){vec3 d=normalize(uF+v.x*uT.x*uR+v.y*uT.y*uU);float t=0.;bool touche=false;
 if(uP.z>5700.&&d.z<0.)t=(uP.z-5700.)/-d.z;float pt=t;
 if(d.z<.12)for(int i=0;i<200;i++){vec3 q=uP+d*t;if(t>280000.||q.z>5800.&&d.z>=0.)break;float e=q.z-al(q.xy);if(e<0.){touche=true;float a=pt,b=t;for(int k=0;k<9;k++){float m=.5*(a+b);vec3 r=uP+d*m;if(r.z<al(r.xy))b=m;else a=m;}t=b;break;}pt=t;t+=max(e*.42,12.+t*.0011);}
 vec3 c;float ir;float ciel=clamp(d.z*3.+.5,0.,1.);vec3 hz=vec3(.66,.72,.76);
 if(!touche){c=mix(hz,vec3(.30,.44,.60),ciel);ir=.10-.06*ciel;}
 else{vec2 p=(uP+d*t).xy;float z=al(p),eau=smoothstep(.35,.65,texture(uH,p/uL).g);float e=max(130.,t*.0016);
  vec3 n=normalize(vec3(al(p-vec2(e,0))-al(p+vec2(e,0)),al(p-vec2(0,e))-al(p+vec2(0,e)),2.*e));
  float f1=net(60.,t),f2=net(14.,t);n.xy+=(vec2(no(p/70.),no(p/70.+9.))-.5)*.5*f1*smoothstep(150.,900.,z);n=normalize(n);
  float s=max(0.,dot(n,normalize(vec3(.55,.45,.62))));
  vec2 g=p/vec2(420.,260.)+.35*no(p/900.);vec2 ce=floor(g),fr=abs(fract(g)-.5);float champ=ha(ce);float foret=smoothstep(.45,.62,no(p/700.)+.25*no(p/120.)+clamp((z-250.)/1600.,0.,.4));
  vec3 cu=mix(vec3(.36,.38,.20),vec3(.52,.46,.29),champ);cu=mix(cu,vec3(.26,.30,.17),step(.47,max(fr.x,fr.y))*net(30.,t));
  vec3 bo=vec3(.13,.19,.11)*(.8+.5*no(p/9.)*f2);vec3 a=mix(cu,bo,foret);a=mix(a,vec3(.40,.38,.34),smoothstep(2000.,2700.,z));a=mix(a,vec3(.92),smoothstep(2900.,3300.,z+300.*no(p/300.)));
  ir=mix(.42+.16*champ,.36,foret)-.05*smoothstep(1500.,3300.,z);
  for(int k=0;k<20;k++){vec2 q=p-uVi[k].xy;float r=length(q);if(r<uVi[k].z){vec2 b=q/vec2(46.,38.);vec2 i=floor(b),f=fract(b);float h=ha(i+float(k)),pl=1.-smoothstep(.55,1.,r/uVi[k].z+.25*no(q/500.));float bat=step(.16,f.x)*step(f.x,.84)*step(.2,f.y)*step(f.y,.8)*step(.28,h);vec3 u=mix(vec3(.38,.38,.36),mix(vec3(.62,.56,.50),vec3(.60,.34,.25),step(.7,h)),mix(.45,bat,net(46.,t)));a=mix(a,u,pl*(1.-eau));ir=mix(ir,mix(.40,.50+.38*h,mix(.4,bat,net(46.,t))),pl);}}
  for(int k=0;k<14;k++){vec2 q=p-uTe[k].xy;vec2 w=vec2(dot(q,uTe[k].zw),dot(q,vec2(-uTe[k].w,uTe[k].z)));float pi=step(abs(w.x),1250.)*step(abs(w.y),24.),tx=step(abs(w.x),1250.)*step(abs(abs(w.y)-170.),9.);float ax=step(abs(w.y),1.4)*step(.5,fract(w.x/60.))*f2;if(pi+tx>0.){a=mix(vec3(.30,.31,.32),vec3(.9),ax*pi);ir=.62;}else if(abs(w.x)<1500.&&abs(w.y)<420.){a=mix(a,vec3(.40,.44,.25),.8);ir=.40;}}
  vec3 mer=vec3(.07,.15,.20)+.05*no(p/vec2(26.,60.)+uTps*.25)*f2+.10*pow(max(0.,dot(reflect(d,vec3(0,0,1)),normalize(vec3(.55,.45,.62)))),12.);
  c=mix(a*(.32+.95*s),mer,eau);ir=mix(ir*(.72+.42*s),.20+.035*no(p/vec2(30.,70.)+uTps*.2)*f2,eau);
  float b=1.-exp(-t/95000.);c=mix(c,hz,b);ir=mix(ir,.22,1.-exp(-t/210000.));}
 float gr=(ha(gl_FragCoord.xy+fract(uTps)*517.)-.5);
 if(uV==1){c=(c-.42)*(.55+.15*uCon)+.42+(uLum-1.5)*.08+gr*.025;}
 else{float w=(ir-.36)*(.75+.35*uCon)+.36+(uLum-1.5)*.08+gr*.045;w=clamp(w,0.,1.);c=vec3(uV==3?1.-w:w);}
 o=vec4(clamp(c,0.,1.),1);}`;
function creerCamera() {
  const t = document.createElement('canvas'), g = t.getContext('webgl2', { antialias: false, preserveDrawingBuffer: true }); CAM.toile = t; if (!g) return;
  const sh = (k, s) => { const q = g.createShader(k); g.shaderSource(q, s); g.compileShader(q); if (!g.getShaderParameter(q, g.COMPILE_STATUS)) console.error(g.getShaderInfoLog(q)); return q };
  const p = g.createProgram(); g.attachShader(p, sh(g.VERTEX_SHADER, VS)); g.attachShader(p, sh(g.FRAGMENT_SHADER, FS)); g.linkProgram(p); if (!g.getProgramParameter(p, g.LINK_STATUS)) return; g.useProgram(p);
  g.bindBuffer(g.ARRAY_BUFFER, g.createBuffer()); g.bufferData(g.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), g.STATIC_DRAW); g.enableVertexAttribArray(0); g.vertexAttribPointer(g.getAttribLocation(p, 'p'), 2, g.FLOAT, false, 0, 0);
  const n = REL.n; g.bindTexture(g.TEXTURE_2D, g.createTexture()); g.texStorage2D(g.TEXTURE_2D, 1, g.RG16F, n, n);
  const lot = new Float32Array(n * 256 * 2); for (let y = 0; y < n; y += 256) { for (let k = 0; k < n * 256; k++) { const h = REL.h[y * n + k]; lot[2 * k] = h / 1000; lot[2 * k + 1] = h ? 0 : 1 } g.texSubImage2D(g.TEXTURE_2D, 0, 0, y, n, 256, g.RG, g.FLOAT, lot) }
  for (const [a, b] of [[g.TEXTURE_MIN_FILTER, g.LINEAR], [g.TEXTURE_MAG_FILTER, g.LINEAR], [g.TEXTURE_WRAP_S, g.CLAMP_TO_EDGE], [g.TEXTURE_WRAP_T, g.CLAMP_TO_EDGE]]) g.texParameteri(g.TEXTURE_2D, a, b);
  const u = {}; for (const k of ['uP', 'uF', 'uR', 'uU', 'uT', 'uL', 'uPix', 'uCon', 'uLum', 'uTps', 'uV', 'uVi', 'uTe']) u[k] = g.getUniformLocation(p, k);
  g.uniform1f(u.uL, n * REL.pas); const loc = (x, z) => [z * 1e3 - REL.z0, REL.x0 - x * 1e3];
  g.uniform4fv(u.uVi, VILLES.flatMap(q => [...loc(q[1], q[2]), q[4] * 1e3, 0])); g.uniform4fv(u.uTe, TERRAINS.flatMap(q => [...loc(q[1], q[2]), Math.sin(q[3] * D2R), -Math.cos(q[3] * D2R)]));
  CAM.gl = g; CAM.u = u; CAM.prete = 1;
}
// repère de la caméra : [est, sud, haut]
function axesCam() { const a = (NOUS.cap + CAM.az) * D2R, e = CAM.el * D2R, ce = Math.cos(e), se = Math.sin(e), f = [Math.sin(a) * ce, -Math.cos(a) * ce, se], r = [Math.cos(a), Math.sin(a), 0], u = [-Math.sin(a) * se, Math.cos(a) * se, ce]; return { f, r, u } }
function viserPoint(x, z, h) { const v = versPoint(NOUS, x, z); CAM.az = ecartA(v.g, NOUS.cap); CAM.el = borne(Math.atan2(h - NOUS.alt * FT, v.d) / D2R, -88, 12) }
function toucherSol() { // point du sol dans l'axe
  const { f } = axesCam(), y0 = NOUS.alt * FT; if (f[2] > -.004) return null; let t = Math.max(0, (y0 - 5700) / -f[2]), p = t;
  for (let k = 0; k < 400 && t < 3e5; k++) { const x = NOUS.x - f[1] * t, z = NOUS.z + f[0] * t, e = y0 + f[2] * t - H(x, z); if (e < 0) { let a = p, b = t; for (let j = 0; j < 12; j++) { const m = (a + b) / 2; y0 + f[2] * m < H(NOUS.x - f[1] * m, NOUS.z + f[0] * m) ? b = m : a = m } return { x: NOUS.x - f[1] * b, z: NOUS.z + f[0] * b, d: b } } p = t; t += Math.max(e * .5, 20 + t * .001) } return null
}
function avancerCamera(dt) {
  if (CAM.piste) { const q = PISTES.find(p => p.NUM == CAM.piste); if (q) { viserPoint(q.x, q.z, hauteur(q)); CAM.dist = Math.hypot(versPoint(NOUS, q.x, q.z).d, NOUS.alt * FT - hauteur(q)); CAM.sol = q.cat > 1 ? { x: q.x, z: q.z, d: CAM.dist } : null; return } CAM.piste = 0 }
  if (CAM.sol) { viserPoint(CAM.sol.x, CAM.sol.z, H(CAM.sol.x, CAM.sol.z)); CAM.dist = Math.hypot(versPoint(NOUS, CAM.sol.x, CAM.sol.z).d, NOUS.alt * FT) } else CAM.dist = 0;
}
function tournerCam(da, de) { CAM.piste = 0; CAM.az = mod(CAM.az + da / Math.max(.2, Math.cos(CAM.el * D2R)) + 180, 360) - 180; CAM.el = borne(CAM.el + de, -88, 12); CAM.sol = toucherSol() }
function rendreCamera(l, h, voie) { // dessine l'image, rend la toile
  if (!CAM.prete) return null; const g = CAM.gl, t = CAM.toile, u = CAM.u; l = Math.round(l); h = Math.round(h); if (t.width != l || t.height != h) { t.width = l; t.height = h } g.viewport(0, 0, l, h);
  const { f, r, u: up } = axesCam(), ta = Math.tan(CAM.champ * D2R / 2);
  g.uniform3f(u.uP, NOUS.z - REL.z0, REL.x0 - NOUS.x, NOUS.alt * FT); g.uniform3fv(u.uF, f); g.uniform3fv(u.uR, r); g.uniform3fv(u.uU, up); g.uniform2f(u.uT, ta, ta * h / l); g.uniform1f(u.uPix, 2 * ta / l); g.uniform1f(u.uCon, CAM.con); g.uniform1f(u.uLum, CAM.lum); g.uniform1f(u.uTps, SIM.t % 1000); g.uniform1i(u.uV, voie); g.drawArrays(g.TRIANGLES, 0, 3); return t
}
const FACES = [[[0, 1, 3, 2], .55], [[4, 6, 7, 5], .8], [[0, 4, 5, 1], .6], [[2, 3, 7, 6], .75], [[0, 2, 6, 4], .3], [[1, 5, 7, 3], 1]];
function dessinerCibles(c, X, Y, l, h, voie) { // cibles en volume, posées sur l'image
  const { f, r, u } = axesCam(), fo = l / 2 / Math.tan(CAM.champ * D2R / 2), y0 = NOUS.alt * FT, dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  const proj = p => { const d = dot(p, f); return d < 5 ? null : [X + l / 2 + dot(p, r) / d * fo, Y + h / 2 - dot(p, u) / d * fo, d] };
  const objets = [...PISTES, ...EMET.map(e => ({ ...e, cap: 40, cat: 3, site: 1 }))];
  for (const q of objets) {
    const hh = hauteur(q), o = [q.z - NOUS.z, NOUS.x - q.x, hh - y0], pc = proj(o); if (!pc || pc[0] < X - 300 || pc[0] > X + l + 300 || pc[1] < Y - 300 || pc[1] > Y + h + 300) continue;
    if (pc[2] > 200e3 || !visible(NOUS.x, NOUS.z, y0, q.x, q.z, hh + 25)) continue; const m = MODELES[q.modele] || MODELES.camion, a = q.cap * D2R, av = [Math.sin(a), -Math.cos(a)], co = [Math.cos(a), Math.sin(a)], pl = [];
    const pt = (x, y, z) => proj([o[0] + av[0] * x + co[0] * y, o[1] + av[1] * x + co[1] * y, o[2] + z]);
    for (const b of m.b || []) { const s = []; for (let k = 0; k < 8; k++) s.push(pt(b[0] + (k & 4 ? .5 : -.5) * b[3], b[1] + (k & 2 ? .5 : -.5) * b[4], b[2] + (k & 1 ? .5 : -.5) * b[5])); if (s.some(v => !v)) continue; for (const [i, e] of FACES) pl.push([i.map(k => s[k]), b[6] * e, b[7] * (.85 + .15 * e)]) }
    for (const w of m.f || []) { const s = w.p.map(p => pt(...p)); if (!s.some(v => !v)) pl.push([s, w.t * .85, w.c]) }
    pl.sort((a, b) => b[0].reduce((s, p) => s + p[2], 0) / b[0].length - a[0].reduce((s, p) => s + p[2], 0) / a[0].length);
    const taille = (q.modele == 'cargo' ? 170 : q.modele == 'corvette' ? 95 : 15) / pc[2] * fo, br = Math.exp(-pc[2] / 95e3);
    const teinte = (al, ch) => { let v; if (voie == 1) { v = al * br + .7 * (1 - br); return `rgb(${v * 235 | 0},${v * 240 | 0},${v * 245 | 0})` } v = borne((ch - .36) * (.75 + .35 * CAM.con) + .36, 0, 1); if (voie == 3) v = 1 - v; v = v * 255 | 0; return `rgb(${v},${v},${v})` };
    if (taille < 3) { c.fillStyle = teinte(.4, .9); c.fillRect(pc[0] - 1.2, pc[1] - 1.2, 2.4, 2.4); continue }
    if (q.cat == 2) { c.fillStyle = voie == 1 ? 'rgba(200,215,220,.35)' : `rgba(${voie == 3 ? '150,150,150' : '110,110,110'},.5)`; const L = q.modele == 'cargo' ? 85 : 47, s = [pt(-L, 6, .3), pt(-L * 5, 30, .3), pt(-L * 5, -30, .3), pt(-L, -6, .3)]; if (!s.some(v => !v)) { c.beginPath(); s.forEach((p, k) => k ? c.lineTo(p[0], p[1]) : c.moveTo(p[0], p[1])); c.fill() } }
    for (const [s, al, ch] of pl) { c.fillStyle = c.strokeStyle = teinte(al, ch); c.lineWidth = .6; c.beginPath(); s.forEach((p, k) => k ? c.lineTo(p[0], p[1]) : c.moveTo(p[0], p[1])); c.closePath(); c.fill(); c.stroke() }
  }
}
