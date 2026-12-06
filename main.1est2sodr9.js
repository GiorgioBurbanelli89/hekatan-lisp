// Hekatan LISP Web — la ventana del escritorio (MainWindow) en el navegador.
// Motor LISP: hlisp.wasm (ECL, engine.lisp compilado antes).  Render: el MISMO C# del escritorio (.NET WASM).
import { dotnet } from './_framework/dotnet.js';

const $ = id => document.getElementById(id);

// ---------- 1) motor LISP (ECL) + runtime .NET ----------
const hl = await HLisp({ print() {}, printErr() {} });
const lispRun = hl.cwrap('hlisp_run', 'string', ['string']);
const { setModuleImports, getAssemblyExports, getConfig, runMain } = await dotnet.create();
// registro de llamadas al motor (window.hekatanLog = [] lo activa; para depurar)
setModuleImports('hlisp', { run: code => { const out = lispRun(code); if (window.hekatanLog) window.hekatanLog.push({ code, out }); return out; } });
const W = (await getAssemblyExports(getConfig().mainAssemblyName)).HekatanLisp.MainWindow;
runMain();
// para pruebas automáticas (mismo cálculo que la pantalla)
window.hekatan = { compute: (t, o = 'simplify', v = '', vista = 'render', d = false) => W.Compute(t, o, v, vista, d) };

// ---------- 2) estado (mismos nombres que MainWindow.xaml.cs) ----------
const EJ_MATH = 'x^2 + 3*x\nsqrt(x) + sin(x)\n[1 2 3]\n[1 2; 3 4]\n3*x/2';
let view = 'render', op = 'simplify', autoRun = true, dark = false;
let syntaxLisp = false, synFull = false, transliterated = false, lispBackup = null;
let archivo = null;
const ed = $('code');

const guardarLocal = (k, v) => { try { localStorage.setItem(k, v); } catch { } };
const leerLocal = k => { try { return localStorage.getItem(k); } catch { return null; } };

// ---------- 3) resaltado de sintaxis (reglas de Lisp.xshd, en su mismo orden) ----------
const ID = '[A-Za-zξηθρτλμνφψωαβγδε_][A-Za-z0-9ξηθρτλμνφψωαβγδε_]*';
const NUM = '\\b\\d+(?:\\.\\d*)?(?:[eE][+-]?\\d+)?|\\.\\d+(?:[eE][+-]?\\d+)?';
const KW = 'defun defparameter defvar lambda let let\\* setf setq loop for from to by do while across in collect cond if then else elseif when unless progn return dolist dotimes function end'.split(' ');
const BI = 'Simplify Expand Factor Slope Sum Product Root Area Find Partial deriv integ diff despejar format print list vector aref car cdr cons first second third expt sqrt exp log sin cos tan abs mod max min floor ceiling round range dsimp meval mprint'.split(' ');
const BI_DEQ = 'Simplify Expand Factor Slope Sum Product Root Area Find deriv integ diff despejar Partial'.split(' ');
const kw = list => new RegExp('\\b(?:' + list.join('|') + ')\\b', 'y');
const R = (src, c) => ({ re: new RegExp(src, 'y'), c });
const REGLAS = [
  R('"[^"\\n]*"?', 'string'),
  R("'[A-Za-z_][A-Za-z0-9_\\-]*", 'eqtag'),
  { re: kw(KW), c: 'keyword' }, { re: kw(BI), c: 'builtin' },
  R(NUM, 'number'), R(ID + '(?=\\s*\\()', 'function'), R(ID, 'variable'),
];
const REGLAS_DEQ = [{ re: kw(BI_DEQ), c: 'builtin' }, R(NUM, 'number'), R(ID + '(?=\\s*\\()', 'function'), R(ID, 'variable')];
const REGLAS_PLOT = [R('\\b\\d+(?:\\.\\d*)?(?:[eE][+-]?\\d+)?|\\.\\d+', 'number'), R('[A-Za-zξηθρτ_][A-Za-z0-9ξηθρτ_]*', 'variable')];
const RE_PLOT = /#(?:fplot|plot|ezplot|graficas?|grafico|surf|superficie|plot3d|mesh|map|mapa|heatmap|contourf?|beam|viga|esquema|frame|portico|framedef|porticodef)\b/y;
const esc = s => s.replace(/[&<>]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]));
const span = (c, t) => `<span class="c-${c}">${esc(t)}</span>`;

function pintarReglas(s, i, fin, reglas, out) {
  while (i < fin) {
    let hit = false;
    for (const r of reglas) {
      r.re.lastIndex = i;
      const m = r.re.exec(s);
      if (m && m[0].length && m.index === i && i + m[0].length <= fin) { out.push(span(r.c, m[0])); i += m[0].length; hit = true; break; }
    }
    if (!hit) { out.push(esc(s[i])); i++; }
  }
}

function resaltar(text) {
  const out = [];
  let enCorchete = false;              // el span [ ... ] puede cruzar líneas
  for (const linea of text.split('\n')) {
    let i = 0; const n = linea.length;
    while (i < n) {
      if (enCorchete) {                // dentro de [ ]: solo números
        const j = linea.indexOf(']', i); const fin = j < 0 ? n : j + 1;
        const buf = []; pintarReglas(linea, i, fin, [R(NUM, 'number')], buf);
        out.push(`<span class="c-bracket">${buf.join('')}</span>`); i = fin; if (j >= 0) enCorchete = false; continue;
      }
      const resto = linea.slice(i);
      let m;
      if ((m = /^#deq\b/.exec(resto))) {
        out.push(span('directive', m[0])); i += m[0].length;
        const k = linea.indexOf('@@', i); const fin = k < 0 ? n : k;
        const buf = []; pintarReglas(linea, i, fin, REGLAS_DEQ, buf); out.push(buf.join(''));
        if (k >= 0) out.push(span('eqtag', linea.slice(k)));
        i = n; continue;
      }
      RE_PLOT.lastIndex = i;
      if ((m = RE_PLOT.exec(linea)) && m.index === i) {
        out.push(span('directive', m[0])); const buf = []; pintarReglas(linea, i + m[0].length, n, REGLAS_PLOT, buf); out.push(buf.join('')); i = n; continue;
      }
      if (resto.startsWith('@@(')) { const j = linea.indexOf(')', i + 3); const fin = j < 0 ? n : j + 1; out.push(span('eqtag', linea.slice(i, fin))); i = fin; continue; }
      const c = linea[i];
      if (c === '#' || c === ';' || c === '%') { out.push(span('comment', resto)); i = n; continue; }
      if (c === '[') { enCorchete = true; continue; }
      let hit = false;
      for (const r of REGLAS) {
        r.re.lastIndex = i; const mm = r.re.exec(linea);
        if (mm && mm[0].length && mm.index === i) { out.push(span(r.c, mm[0])); i += mm[0].length; hit = true; break; }
      }
      if (!hit) { out.push(esc(c)); i++; }
    }
    out.push('\n');
  }
  return out.join('');
}

function pintarEditor() {
  $('hl').innerHTML = resaltar(ed.value) + ' ';
  const n = ed.value.split('\n').length;
  $('gutter').textContent = Array.from({ length: n }, (_, k) => k + 1).join('\n');
  sincronizarScroll();
}
function sincronizarScroll() {
  $('hl').scrollTop = ed.scrollTop; $('hl').scrollLeft = ed.scrollLeft;
  $('gutter').scrollTop = ed.scrollTop;
}
ed.addEventListener('scroll', sincronizarScroll);

// ---------- 4) resultado (RunShowAsync) ----------
let pendiente = 0;
function sourceText() {                 // SourceText(): el ORIGINAL, no el derivado
  const t = ed.value, ts = t.trimStart();
  if (syntaxLisp && !synFull && !transliterated && lispBackup != null) return lispBackup;
  const derivado = ts.startsWith(';;;; Script LISP') || ts.startsWith('% Hekatan Lab') || ts.startsWith('% =====');
  return derivado && lispBackup != null ? lispBackup : t;
}
// El cálculo bloquea el hilo de la página: un contador con JS se congelaría. Los segundos van en un
// «odómetro» de CSS (tiras de dígitos que suben con transform + steps): esas animaciones las pinta el
// compositor del navegador aparte, así que el contador SIGUE CORRIENDO aunque la página esté calculando.
// Al terminar: «listo en N s» unos segundos.
let calcGen = 0, calcUltimo = 0, calcOculta = 0;
function odometro() {
  const tira = (dur) => '<span class="hkc"><span class="hks" style="animation-duration:' + dur + 's">' +
    '0123456789'.split('').map(d => '<i>' + d + '</i>').join('') + '</span></span>';
  return 'calculando… ' + tira(100) + tira(10) + '.' + tira(1) + ' s';
}
function showResult() {
  const g = ++calcGen;
  let b = $('hk-calc');
  if (!b) {
    const st = document.createElement('style');
    st.textContent = '#hk-calc .hkc{display:inline-block;height:1.25em;line-height:1.25em;overflow:hidden;vertical-align:-0.3em}' +
      '#hk-calc .hks{display:block;will-change:transform;animation-name:hkodo;animation-iteration-count:infinite;animation-timing-function:steps(10,end)}' +
      '#hk-calc .hks i{display:block;font-style:normal;height:1.25em}' +
      '@keyframes hkodo{from{transform:translateY(0)}to{transform:translateY(-12.5em)}}';
    document.head.appendChild(st);
    b = document.createElement('div'); b.id = 'hk-calc';
    b.style.cssText = 'position:fixed;top:64px;right:18px;z-index:99;background:#b08a2e;color:#fff;font:600 13px Segoe UI,sans-serif;padding:4px 10px;border-radius:12px;display:none;font-variant-numeric:tabular-nums';
    document.body.appendChild(b);
  }
  clearTimeout(calcOculta);
  b.innerHTML = odometro();          // nuevo cada vez: las tiras vuelven a 00.0
  b.style.display = 'block';
  // dos cuadros antes de calcular: el aviso ya pintado y sus animaciones en el compositor
  requestAnimationFrame(() => requestAnimationFrame(() => setTimeout(() => {
    if (g !== calcGen) return;
    const t0 = performance.now();
    try { calcularYMostrar(); }
    finally {
      if (g === calcGen) {
        calcUltimo = (performance.now() - t0) / 1000;
        b.textContent = 'listo en ' + (calcUltimo < 1 ? Math.round(calcUltimo * 1000) + ' ms' : calcUltimo.toFixed(1) + ' s');
        calcOculta = setTimeout(() => { if (g === calcGen) b.style.display = 'none'; }, calcUltimo > 1 ? 4000 : 1500);
      }
    }
  }, 0)));
}
function calcularYMostrar() {
  const text = sourceText();
  let out;
  try { out = W.Compute(text, op, $('txt-var').value.trim(), view, dark); }
  catch (e) { out = view === 'render' || view === 'learn' ? `<pre style="color:#c0392b">${esc(String(e))}</pre>` : String(e); }
  const render = view === 'render' || view === 'learn';
  $('render').hidden = !render; $('texto').hidden = render;
function rotulosLp(h) {
  let L = 'es'; try { L = (window.HKI18N && HKI18N.idiomaUI) || 'es'; } catch (e) { }
  const T = { en: ['Rendered', 'Plain text'], ru: ['Вывод', 'Простой текст'] }[L]; if (!T) return h;
  return String(h).replace(/(<span class="lp-tag">)Renderizado</g, '$1' + T[0] + '<').replace(/(<span class="lp-tag">)Texto plano</g, '$1' + T[1] + '<');
}
const arreglaPuntos = (h) => String(h).replace(' function val(s,x){var X=s.x,Y=s.y,n=X.length,b=null;', ' function val(s,x,tol){var X=s.x,Y=s.y,n=X.length,b=null;if(n===1){return (X[0]!=null&&Math.abs(X[0]-x)<=tol)?Y[0]:null;}').replace('var v=val(S[k],x);', 'var v=val(S[k],x,(hi-lo)*0.03);');          // #fplot: serie de UN punto solo cerca de él (el motor publicado aún no lo trae)
  if (render) out = rotulosLp(out);          // «Renderizado / Texto plano» de la vista 3 formas en el idioma de la interfaz (el iframe es sandbox: i18n.js no entra)
  if (render) $('render').srcdoc = conPosicion(IDIOMA === 'en' ? arreglaPuntos(out).replace(/<html(?![^>]*lang=)/i, '<html lang="en"') : arreglaPuntos(out)); else $('texto').textContent = out;          // EN: el visor (lienzos 3D) lee lang del documento
}
// Recalcular NO manda arriba: se repone donde estaba el lector; si estaba al final (escribiendo la
// última línea), se queda al final. (Lo mismo que el escritorio en ShowResult.)
// El iframe del resultado va en SANDBOX (sin same-origin): una hoja ajena no puede tocar esta pagina.
// Por eso ya no se lee su documento: el iframe AVISA su posicion (hkScroll) y recibe ordenes (hkCmd).
let ultimoScroll = { y: 0, fin: false };
const PUENTE = '<script>(function(){var P=window.parent;if(!P||P===window)return;' +
  'function pos(){var d=document.documentElement;P.postMessage({hkScroll:{y:window.scrollY||0,fin:window.innerHeight+(window.scrollY||0)>=d.scrollHeight-40&&d.scrollHeight>window.innerHeight+40}},"*")}' +
  'addEventListener("scroll",pos,{passive:true});' +
  'addEventListener("message",function(e){var m=e.data;if(!m||typeof m!=="object"||e.source!==P)return;' +
  'if(m.hkCmd==="print"){window.print();return}' +
  'if(m.hkCmd==="abrirDibujo"){var nom=String(m.nom||""),bs=[].slice.call(document.querySelectorAll(".hk-cad-btn"));' +
  'var b=bs.filter(function(x){return (x.textContent||"").indexOf("«"+nom+"»")>=0})[0]||bs.pop();if(!b)return;' +
  'b.scrollIntoView({block:"center"});b.click();' +
  'if(m.tipo==="3d"){var n=0,t=setInterval(function(){try{if(document.querySelector(".hkcad")){window.hkCad.vista("ISOSO");clearInterval(t)}}catch(x){}if(++n>30)clearInterval(t)},100)}}});' +
  '})()<\/script>';
function conPosicion(html) {
  const y = ultimoScroll.y, alFinal = ultimoScroll.fin;
  let js = PUENTE;
  if (y || alFinal) {
    const ir = alFinal ? 'window.scrollTo(0,document.documentElement.scrollHeight)' : `window.scrollTo(0,${y | 0})`;
    js += `<script>${ir};addEventListener('load',function(){${ir}});<\/script>`;
  }
  const i = html.toLowerCase().lastIndexOf('</body>');
  return i >= 0 ? html.slice(0, i) + js + html.slice(i) : html + js;
}
addEventListener('message', e => {
  const m = e.data;
  if (m && typeof m === 'object' && m.hkScroll && e.source === $('render').contentWindow)
    ultimoScroll = { y: Number(m.hkScroll.y) || 0, fin: !!m.hkScroll.fin };
});
function insertarDibujo(tipo) {
  let k = 1; while (ed.value.includes('#dibujar(dibujo' + k)) k++;
  const nom = 'dibujo' + k;
  let b = { '3d': `#dibujar(${nom}, ud = m, cuadricula = 0.5)\n#fin\n`,
            autolisp: `#autolisp("Dibujo", ancho = 120, alto = 90)\n(linea '(0 0) '(4 3))\n(circulo '(4 3) 1)\n#fin\n`,
            dibujo: `#dibujo("Dibujo", ud = m, ancho = 120, alto = 90)\n#  linea(0, 0, 4, 0, "gruesa")\n#fin\n` }[tipo]
          || `#dibujar(${nom}, ud = m, cuadricula = 0.1)\n#fin\n`;
  let p = ed.selectionStart ?? ed.value.length;
  const ini = ed.value.lastIndexOf('\n', p - 1) + 1;
  if (p !== ini) { const fin = ed.value.indexOf('\n', p); p = fin < 0 ? ed.value.length : fin; b = '\n' + b; }
  ponerEditor(ed.value.slice(0, p) + b + ed.value.slice(p));
  clearTimeout(pendiente);
  calcularYMostrar();                       // ahora, no con el AutoRun (que recalcularía luego y cerraría la ventana)
  if (tipo !== '2d' && tipo !== '3d') return;
  const fr = $('render');
  fr.addEventListener('load', function abrir() {
    fr.removeEventListener('load', abrir);
    fr.contentWindow.postMessage({ hkCmd: 'abrirDibujo', nom, tipo }, '*');
  });
}
function programar() {                  // _debounce de 280 ms, como el escritorio
  clearTimeout(pendiente);
  pendiente = setTimeout(showResult, 280);
}

// ---------- 5) botones (SetView / SetOp / SetSyntax / HighlightSyntax) ----------
function setView(v) {
  view = v;
  document.querySelectorAll('.mode[data-view]').forEach(b => b.classList.toggle('on', b.dataset.view === v));
  $('lbl-out').textContent = { render: 'resultado — render CSS', lisp: 'resultado — forma LISP',
    learn: 'resultado — 3 formas (Renderizado · LISP · Texto plano)' }[v] || 'resultado — texto plano';
  showResult();
}
function setOp(o) {
  op = o;
  document.querySelectorAll('.sym[data-op]').forEach(b => b.classList.toggle('on', b.dataset.op === o));
  showResult();
}
function highlightSyntax() {
  const on = { math: !syntaxLisp && !synFull && !transliterated, lisp: syntaxLisp && !synFull && !transliterated, full: synFull, lab: transliterated };
  document.querySelectorAll('.sym[data-syn]').forEach(b => b.classList.toggle('on', on[b.dataset.syn]));
}
function ponerEditor(t) { ed.value = t; pintarEditor(); }
function setSyntax(toLisp) {
  if ((synFull || transliterated || (syntaxLisp && !toLisp)) && lispBackup != null) ponerEditor(lispBackup);
  synFull = false; transliterated = false;
  if (!toLisp && W.IsProgram(ed.value)) {
    syntaxLisp = true; highlightSyntax();
    $('lbl-in').textContent = 'escribes: LISP (programa — no se convierte a texto plano por línea)'; return;
  }
  if (toLisp && !syntaxLisp) lispBackup = ed.value;
  ponerEditor(toLisp ? W.ToExprLisp(ed.value) : W.ToMath(ed.value));
  syntaxLisp = toLisp; highlightSyntax();
  $('lbl-in').textContent = toLisp ? 'escribes: expresión LISP (símbolo — NO ejecutable; para correr usa «LISP completo»)' : 'escribes: texto plano';
}
function synFullLisp() {
  const text = sourceText(); if (!text.trim()) return;
  const s = W.FullLisp(text, op); if (!s.trim()) return;
  lispBackup = text; ponerEditor(s);
  synFull = true; syntaxLisp = true; transliterated = false; highlightSyntax();
  $('lbl-in').textContent = 'escribes: LISP completo (cópialo entero a un .lisp y córrelo)';
}
function synHekLab() {
  const text = sourceText(); if (!text.trim()) return;
  if (W.IsProgram(text)) { aviso('«Hekatan Lab» convierte EXPRESIONES a MATLAB (syms, diff, int).<br>No aplica a un programa LISP.'); return; }
  const c = W.HekatanLab(text, op); if (!c.trim()) return;
  lispBackup = text; ponerEditor(c);
  transliterated = true; synFull = false; syntaxLisp = false; highlightSyntax();
  $('lbl-in').textContent = 'escribes: Hekatan Lab / MATLAB (cópialo a Hekatan Lab; aquí no corre)';
}
function applyTheme(d) {
  dark = d; document.documentElement.dataset.theme = d ? 'dark' : 'light';
  $('btn-theme').textContent = d ? '☾' : '☀';
  guardarLocal('hlisp-tema', d ? 'dark' : 'light');
  showResult();
}

// OnInsert: "lisp|matemática" según el modo; §§ = dónde queda el cursor
function insertar(tag) {
  if (!tag) return;
  if (tag.includes('|')) { const alt = tag.split('|'); tag = (syntaxLisp || alt.length < 2) ? alt[0] : alt[1]; }
  const a = ed.selectionStart, b = ed.selectionEnd;
  const [p0, p1 = ''] = tag.split('§§');
  ed.setRangeText(p0 + p1, a, b, 'end');
  ed.selectionStart = ed.selectionEnd = a + p0.length;
  ed.focus(); pintarEditor(); if (autoRun) programar();
}

// ---------- 6) archivo / menú ----------
function setArchivo(nombre) { archivo = nombre; $('lbl-archivo').textContent = nombre || '(sin guardar)'; document.title = nombre ? String(nombre).replace(/\.lisp$/i, '') + ' — Hekatan LISP' : 'Hekatan LISP'; }          // la pestaña dice qué hoja está abierta (como Math Studio)
function cargarTexto(t, nombre) {
  syntaxLisp = synFull = transliterated = false; lispBackup = null; highlightSyntax();
  $('lbl-in').textContent = 'escribes: texto plano';
  ponerEditor(t); setArchivo(nombre); showResult();
}
function descargar(nombre, texto) {
  const a = document.createElement('a');
  a.href = URL.createObjectURL(new Blob([texto], { type: 'text/plain;charset=utf-8' }));
  a.download = nombre; a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 1000);
}
function aviso(html) { $('modal-txt').innerHTML = html; $('modal').classList.add('on'); }
$('modal').onclick = e => { if (e.target === $('modal')) $('modal').classList.remove('on'); };   // solo al tocar AFUERA
document.addEventListener('keydown', e => { if (e.key === 'Escape') $('modal').classList.remove('on'); });
// pegar otro enlace compartido en la misma pestaña → carga esa hoja
addEventListener('hashchange', async () => {
  try {
    if (await abrirDesdeEnlace()) {
      document.querySelectorAll('.sym[data-op]').forEach(b => b.classList.toggle('on', b.dataset.op === op));
      setView(view);
    }
  } catch { }
});

const ACCIONES = {
  nuevo: () => { cargarTexto('', null); $('sel-ejemplos').value = ''; ed.focus(); },
  abrir: () => $('file').click(),
  guardar: () => descargar(archivo || 'hoja.lisp', sourceText()),
  guardarLisp: () => descargar((archivo || 'hoja').replace(/\.lisp$/, '') + '_ejecutable.lisp', W.FullLisp(sourceText(), op)),
  copiarLisp: () => navigator.clipboard?.writeText(W.FullLisp(sourceText(), op)),
  pdf: () => { if (view !== 'render') setView('render'); $('render').contentWindow?.postMessage({ hkCmd: 'print' }, '*'); },
  verMotor: async () => cargarTexto(await (await fetch('engine.lisp')).text(), 'engine.lisp'),
  compartir: () => compartir(),
  enLinea: () => compartir(true),
  abrirMS: () => abrirEnMathStudio(),
  // Dibujo: el bloque entra en el cursor (en una línea propia) y, si es una ventana, se ABRE
  // (el botón «✏ Dibujar / Editar» que la hoja pone en el resultado). 3D: arranca en Iso SO.
  dibujo2d: () => insertarDibujo('2d'),
  dibujo3d: () => insertarDibujo('3d'),
  bloqueAutolisp: () => insertarDibujo('autolisp'),
  bloqueDibujo: () => insertarDibujo('dibujo'),
  // Ayuda → manual (docs/manual del repo, copiado a wwwroot/manual): se abre y se puede descargar
  manual: () => window.open('manual/Manual_Hekatan_LISP.pdf', '_blank'),
  manualDibujo: () => window.open('manual/Hekatan_LISP_Dibujo_estilo_AutoCAD.pdf', '_blank'),
  manualWeb: () => window.open('manual/Manual_Hekatan_LISP.html', '_blank'),
  acerca: () => aviso('<b style="color:var(--gold)">Hekatan LISP</b> — una forma de mostrar operaciones <b>simbólicas y numéricas</b>, paso a paso.<br><br>' +
    'Sirve para compartir ejemplos: el <b>Jacobiano</b>, las <b>funciones de forma</b>, y las formulaciones que usan ' +
    '<b>ETABS, SAP2000, SAFE, Hekatan Struct</b> o cualquier programa de cálculo. Escribe la hoja y pulsa <b>🔗 Compartir</b>: ' +
    'quien abra el enlace la ve igual, ya calculada.<br><br>' +
    '<span style="font-size:12px;color:var(--muted)">Motor: ECL (Common Lisp) compilado a WebAssembly · Render: el mismo código de la app de escritorio.</span>'),
};
// ---------- enlace para compartir ----------
//   #ej=99                   ejemplo publicado sin cambios, por su número (o su nombre de archivo)
//   #s=<clave>               hoja propia guardada en hekatan-compartir (Cloudflare): ~60 caracteres
//   #h=<texto comprimido>    hoja propia DENTRO del enlace (deflate-raw + base64url): si no hay red
//   &op=deriv&v=lisp         operación y vista, si no son las de siempre
const COMPARTIR = 'https://hekatan-compartir.j-b-jazz.workers.dev';
async function guardarEnNube(t) {
  const r = await fetch(COMPARTIR + '/h', { method: 'POST', headers: { 'Content-Type': 'text/plain; charset=utf-8' }, body: t });
  if (!r.ok) throw new Error((await r.json().catch(() => ({}))).error || r.status);
  return (await r.json()).k;
}
// «99 Muro de Manabi….lisp» → «99» si ningún otro ejemplo empieza por ese número
function numeroDeEjemplo(f) {
  const n = (f.match(/^(\d+)\s/) || [])[1];
  if (!n || !window.hkEjemplos) return f;
  return window.hkEjemplos.filter(x => x.startsWith(n + ' ')).length === 1 ? n : f;
}
async function comprimir(t) {
  const s = new Blob([t]).stream().pipeThrough(new CompressionStream('deflate-raw'));
  const b = new Uint8Array(await new Response(s).arrayBuffer());
  let bin = ''; for (const x of b) bin += String.fromCharCode(x);
  return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}
async function descomprimir(c) {
  const bin = atob(c.replace(/-/g, '+').replace(/_/g, '/'));
  const b = Uint8Array.from(bin, ch => ch.charCodeAt(0));
  const s = new Blob([b]).stream().pipeThrough(new DecompressionStream('deflate-raw'));
  return await new Response(s).text();
}
async function compartir(enLinea) {
  const t = sourceText();
  const p = new URLSearchParams();
  if (archivo && ejemploTexto !== null && t === ejemploTexto) p.set('ej', numeroDeEjemplo(archivo));
  else {
    try { p.set('s', await guardarEnNube(t)); }
    catch {      // sin red: NO se arma un enlace largo (Jorge: ningún enlace con muchos caracteres); se descarga la hoja para compartirla como archivo
      const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([t], { type: 'text/plain;charset=utf-8' }));
      a.download = (archivo || 'hoja.lisp').replace(/\.(lisp|hlisp)$/i, '') + '.lisp'; a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 4000);
      aviso('<b style="color:var(--gold)">Sin internet</b><br>El enlace corto necesita red. Se descargó <b>' + esc(a.download) + '</b>: compártelo como archivo.'); return;
    }
  }
  if (op !== 'simplify') p.set('op', op);
  if (view !== 'render') p.set('v', view);
  if (document.body.classList.contains('solo')) p.set('solo', '1');   // quien lo abra ve solo el resultado
  // dentro del APK (appassets.androidplatform.net / file:) esa dirección solo existe en ese celular: el enlace va a la web PÚBLICA
  const local = !/^https?:$/.test(location.protocol) || /androidplatform\.net$|^localhost$|^127\./.test(location.hostname);
  const url = (local ? 'https://giorgioburbanelli89.github.io/hekatan-lisp/' : location.origin + location.pathname) + '?lang=' + ((window.HKI18N && HKI18N.idioma) || 'es') + '#' + p.toString();   // el enlace abre en el MISMO idioma (ruso, inglés o español)
  // «Ver en línea»: la misma hoja en la web PÚBLICA (navegador), en el mismo idioma; en el APK «web=1» hace que Android la mande al navegador
  if (enLinea) { if (local) location.href = url.replace('?lang=', '?web=1&lang='); else window.open(url, '_blank', 'noopener'); return; }
  // se copia DIRECTO y basta un aviso corto; la ventana solo si el navegador no deja copiar
  try { await navigator.clipboard.writeText(url); tostada('✓ Enlace copiado — pégalo en WhatsApp, Telegram…'); return; } catch { }
  aviso(`<b style="color:var(--gold)">🔗 Enlace para compartir</b><br>
    Tu navegador no dejó copiarlo solo: cópialo de aquí (ya está seleccionado):<br>
    <input id="url-compartir" readonly value="${url.replace(/"/g, '&quot;')}"
      style="width:100%;margin-top:8px;padding:6px;font:12px Consolas,monospace;background:var(--editor);color:var(--text);border:1px solid var(--btn-border)">
    <div style="margin-top:6px;font-size:11px;color:var(--muted)">${url.length.toLocaleString()} caracteres${p.get('h') ? ' · la hoja va dentro del enlace' : ''}</div>`);
  const i = $('url-compartir'); i.focus(); i.select();
}
// «Abrir en Math Studio»: la MISMA hoja en Hekatan Math Studio web (nodos editables), en una pestaña nueva. Va dentro del
// enlace (#lz= = deflate-raw + base64url, el formato del «Compartir» de Math Studio). Si el enlace sale muy largo, la hoja
// se descarga como .lisp y Math Studio se abre para cargarla con Archivo > Abrir.
const MATH_STUDIO = 'https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/';
async function abrirEnMathStudio() {
  const t = sourceText();
  let k = null; try { k = await guardarEnNube(t); } catch { }          // siempre enlace CORTO (#s=); sin red: se descarga el .lisp
  if (k) { window.open(MATH_STUDIO + '#s=' + encodeURIComponent(k), '_blank', 'noopener'); tostada('Abriendo la hoja en Hekatan Math Studio…'); return; }
  const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([t], { type: 'text/plain;charset=utf-8' }));
  a.download = (archivo || 'hoja.lisp').replace(/\.(lisp|hlisp)$/i, '') + '.lisp'; a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 4000);
  window.open(MATH_STUDIO, '_blank', 'noopener');
  aviso('<b style="color:var(--gold)">Hoja grande</b><br>Se descargó como <b>' + esc(a.download) + '</b>: en Math Studio usa <b>Archivo › Abrir</b> y elígela.');
}
// aviso corto abajo al centro, se va solo
function tostada(texto) {
  let t = $('tostada');
  if (!t) { t = document.createElement('div'); t.id = 'tostada'; document.body.appendChild(t); }
  t.textContent = texto; t.classList.add('on');
  clearTimeout(t._fin); t._fin = setTimeout(() => t.classList.remove('on'), 2200);
}
async function abrirDesdeEnlace() {
  const p = new URLSearchParams(location.hash.slice(1));
  if (p.get('op')) op = p.get('op');
  if (p.get('v')) view = p.get('v');
  if (p.get('solo') === '1') setSolo(true);
  // embebido en otra pagina: se esconde toda la aplicacion y queda el papel
  if (p.get('embed') === '1') { setSolo(true); document.body.classList.add('embebido'); }
  if (p.get('ej')) {
    let f = p.get('ej');
    if (/^\d+$/.test(f)) {                // #ej=99 → el archivo que empieza por «99 »
      const l = window.hkEjemplos || await (await fetch(EJ + 'lista.json', { cache: 'no-cache' }).then(r => r.ok ? r : fetch('ejemplos.json', { cache: 'no-cache' }))).json();
      f = l.find(x => x.startsWith(f + ' ')) || f;
    }
    const t = await (await fetch(EJ + encodeURIComponent(f))).text();
    ejemploTexto = t; ponerEditor(t); setArchivo(f); $('sel-ejemplos').value = f;
    setSolo(true);                       // abierto por enlace: se ve el resultado, no el código
    return true;
  }
  if (p.get('s')) {
    const r = await fetch(COMPARTIR + '/h/' + encodeURIComponent(p.get('s')));
    if (!r.ok) { aviso('No se encontró la hoja de este enlace (' + esc(p.get('s')) + ').'); return false; }
    ponerEditor(await r.text()); setSolo(true); return true;
  }
  if (p.get('h')) { ponerEditor(await descomprimir(p.get('h'))); return true; }
  return false;
}

if (matchMedia('(pointer: coarse)').matches) $('file').removeAttribute('accept');  // celular: Android deja en gris las extensiones sin MIME (.lisp/.hmath) y «Abrir» no hacía nada
$('file').onchange = async e => { const f = e.target.files[0]; if (f) cargarTexto(await f.text(), f.name); e.target.value = ''; };

const menu = $('menu');
menu.querySelectorAll('.mi > span').forEach(s => s.addEventListener('click', e => {
  const mi = s.parentElement, abierto = mi.classList.contains('open');
  menu.querySelectorAll('.mi').forEach(m => m.classList.remove('open'));
  if (!abierto) mi.classList.add('open'); e.stopPropagation();
}));
menu.querySelectorAll('.mi > span').forEach(s => s.addEventListener('mouseenter', () => {
  if (menu.querySelector('.mi.open')) { menu.querySelectorAll('.mi').forEach(m => m.classList.remove('open')); s.parentElement.classList.add('open'); }
}));
document.addEventListener('click', () => menu.querySelectorAll('.mi').forEach(m => m.classList.remove('open')));

document.addEventListener('click', e => {
  const b = e.target.closest('button'); if (!b) return;
  if (b.dataset.view) setView(b.dataset.view);
  else if (b.dataset.op) setOp(b.dataset.op);
  else if (b.dataset.ins !== undefined) insertar(b.dataset.ins);
  else if (b.dataset.syn) ({ math: () => setSyntax(false), lisp: () => setSyntax(true), full: synFullLisp, lab: synHekLab })[b.dataset.syn]();
  else if (b.dataset.a) ACCIONES[b.dataset.a]?.();
  else if (b.dataset.ej) { cargarEjemplo(b.dataset.ej); $('sel-ejemplos').value = b.dataset.ej; }
});
$('btn-run').onclick = showResult;
// «Solo resultado»: pantalla completa para la hoja renderizada (Esc o el mismo botón para volver)
function setSolo(on) {
  document.body.classList.toggle('solo', on);
  $('btn-solo').innerHTML = on ? '✎<span class="txt"> Volver al editor</span>' : '⛶<span class="txt"> Solo resultado</span>';
  $('btn-solo').title = on ? 'Volver al editor (Esc)' : 'Ver solo el resultado, a pantalla completa (Esc para volver)';
}
$('btn-solo').onclick = () => setSolo(!document.body.classList.contains('solo'));

// ---------- ventana de dibujo de #dibujar (LispCad.js, dentro del iframe del resultado) ----------
//   abrir → el resultado a pantalla completa · guardar → el bloque #dibujar(nombre) … #fin del editor
//   recibe las listas DXF (entmake) y la hoja se recalcula · cerrar → vuelve como estaba
let soloAntesDeDibujar = null;
addEventListener('message', e => {
  const m = e.data;
  if (!m || typeof m !== 'object' || !m.hkCad || e.source !== $('render').contentWindow) return;
  if (m.hkCad === 'abrir') { if (soloAntesDeDibujar === null) soloAntesDeDibujar = document.body.classList.contains('solo'); setSolo(true); return; }
  if (soloAntesDeDibujar !== null) { setSolo(soloAntesDeDibujar); soloAntesDeDibujar = null; }
  if (m.hkCad !== 'guardar') return;
  if (sourceText() !== ed.value) {       // el editor mostraba una forma derivada: se vuelve al original
    const t = sourceText(); syntaxLisp = synFull = transliterated = false; lispBackup = null; highlightSyntax();
    $('lbl-in').textContent = 'escribes: texto plano'; ed.value = t;
  }
  const viejo = ed.value, nuevo = W.EscribirDibujo(viejo, m.nombre, m.cuerpo);
  let a = 0, z = 0;                      // solo el tramo que cambia (el deshacer del navegador lo recupera)
  while (a < viejo.length && a < nuevo.length && viejo[a] === nuevo[a]) a++;
  while (z < viejo.length - a && z < nuevo.length - a && viejo[viejo.length - 1 - z] === nuevo[nuevo.length - 1 - z]) z++;
  ed.focus(); ed.setSelectionRange(a, viejo.length - z);
  if (!document.execCommand || !document.execCommand('insertText', false, nuevo.slice(a, nuevo.length - z))) ed.setRangeText(nuevo.slice(a, nuevo.length - z), a, viejo.length - z, 'end');
  if (ed.value !== nuevo) ed.value = nuevo;
  pintarEditor(); guardarLocal('hlisp-autosave', ed.value);
  clearTimeout(pendiente); showResult();
});
document.addEventListener('keydown', e => {
  if (e.key === 'Escape' && document.body.classList.contains('solo') && !$('modal').classList.contains('on')) setSolo(false);
});
if (leerLocal('hlisp-intro-cerrada') === '1') $('intro').classList.add('oculto');
$('intro-cerrar').onclick = () => { $('intro').classList.add('oculto'); guardarLocal('hlisp-intro-cerrada', '1'); };
$('chk-auto').onchange = e => { autoRun = e.target.checked; if (autoRun) showResult(); };
$('btn-theme').onclick = () => applyTheme(!dark);
$('btn-keypad').onclick = $('kp-min').onclick = () => $('keypad').classList.toggle('oculto');
$('btn-full').onclick = () => { const s = W.FullLisp(sourceText(), op); navigator.clipboard?.writeText(s); synFullLisp(); };
$('txt-var').oninput = () => { if (autoRun) programar(); };

ed.addEventListener('input', () => {
  pintarEditor(); guardarLocal('hlisp-autosave', ed.value);
  if (autoRun) programar();
});
ed.addEventListener('keydown', e => {
  if (e.key === 'Tab') { e.preventDefault(); ed.setRangeText('    ', ed.selectionStart, ed.selectionEnd, 'end'); pintarEditor(); }
});
document.addEventListener('keydown', e => {
  if (e.key === 'F5') { e.preventDefault(); showResult(); }
  if (e.key === 's' && (e.ctrlKey || e.metaKey)) { e.preventDefault(); ACCIONES.guardar(); }
});

// divisor arrastrable (GridSplitter)
$('split').addEventListener('pointerdown', e => {
  const main = $('main'); const x0 = main.getBoundingClientRect().left;
  $('split').setPointerCapture(e.pointerId);
  const mover = ev => { const w = Math.max(220, Math.min(ev.clientX - x0, main.clientWidth - 226)); main.style.setProperty('--izq', w + 'px'); };
  const soltar = () => { $('split').removeEventListener('pointermove', mover); $('split').removeEventListener('pointerup', soltar); };
  $('split').addEventListener('pointermove', mover); $('split').addEventListener('pointerup', soltar);
});

// letras griegas de la calculadora
const GR = [['α', 'alpha'], ['β', 'beta'], ['γ', 'gamma'], ['δ', 'delta'], ['ε', 'epsilon'], ['ζ', 'zeta'], ['η', 'eta'], ['θ', 'theta'], ['κ', 'kappa'], ['λ', 'lambda'],
  ['μ', 'mu'], ['ν', 'nu'], ['ξ', 'xi'], ['ρ', 'rho'], ['σ', 'sigma'], ['τ', 'tau'], ['φ', 'phi'], ['χ', 'chi'], ['ψ', 'psi'], ['ω', 'omega']];
$('griegas').innerHTML = GR.map(([g, t]) => `<button class="sym gr" data-ins="${t}">${g}</button>`).join('');

// lista de ejemplos: en Archivo → Ejemplos y en la lista de la barra de arriba
// idioma (Jorge, 22-nov-2026: «en inglés cambia toda la GUI y los ejemplos»): lo elige i18n.js; en inglés los ejemplos salen de ejemplos/en/
const IDIOMA = (window.HKI18N && window.HKI18N.idioma) || 'es', EJ = IDIOMA === 'en' ? 'ejemplos/en/' : 'ejemplos/';
let ejemploTexto = null;   // texto del ejemplo cargado: si no se tocó, el enlace lo nombra (corto)
// un ejemplo se abre SIEMPRE con el resultado solo y a pantalla completa (Esc o ✎ para ver el código)
const cargarEjemplo = f => fetch(EJ + encodeURIComponent(f)).then(r => r.text()).then(t => { ejemploTexto = t; cargarTexto(t, f); setSolo(true); });
fetch(IDIOMA === 'en' ? 'ejemplos/en/lista.json' : 'ejemplos.json', { cache: 'no-cache' }).then(r => r.json()).then(l => {
  window.hkEjemplos = l;                 // para los enlaces #ej=99 (por número)
  $('lista-ejemplos').innerHTML = l.map(f => `<button data-ej="${f.replace(/"/g, '&quot;')}">${esc(f.replace(/\.lisp$/, ''))}</button>`).join('');
  for (const f of l) $('sel-ejemplos').add(new Option(f.replace(/\.lisp$/, ''), f));
  if (archivo && l.includes(archivo)) $('sel-ejemplos').value = archivo;   // abierto por enlace antes de que llegara la lista
});
$('sel-ejemplos').onchange = e => { if (e.target.value) cargarEjemplo(e.target.value); };

// ---------- 7) arranque (como OnLoaded: autosave o EJ_MATH; ApplyTheme → SetView/SetOp) ----------
const temaGuardado = leerLocal('hlisp-tema');
dark = temaGuardado === 'dark';
document.documentElement.dataset.theme = dark ? 'dark' : 'light';
$('btn-theme').textContent = dark ? '☾' : '☀';
// si se abrió con un enlace compartido, esa hoja manda; si no, lo último que escribiste (o el ejemplo)
// Celular: al cambiar de app o de pestaña Android puede DESCARTAR la página y recargarla al volver → salía la hoja del enlace/por defecto.
// La hoja abierta (texto, nombre, vista) se guarda en sessionStorage (vive con la pestaña) y se restaura al recargar la MISMA dirección.
const SES = 'hlisp-sesion';
const guardaSesion = () => { try { sessionStorage.setItem(SES, JSON.stringify({ h: location.hash, t: ed.value, a: archivo, v: view, o: op, solo: document.body.classList.contains('solo'), y: ed.scrollTop })); } catch { } };
document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'hidden') guardaSesion(); });
addEventListener('pagehide', guardaSesion);
let ses = null; try { ses = JSON.parse(sessionStorage.getItem(SES) || 'null'); } catch { ses = null; }
let desdeEnlace = false;
if (ses && ses.h === location.hash && typeof ses.t === 'string') {
  ponerEditor(ses.t); setArchivo(ses.a || null); if (ses.v) view = ses.v; if (ses.o) op = ses.o; desdeEnlace = true;
  setTimeout(() => { ed.scrollTop = ses.y || 0; if (ses.solo) setSolo(true); }, 300);
} else {
  try { desdeEnlace = location.hash.length > 1 && await abrirDesdeEnlace(); } catch { desdeEnlace = false; }
  if (!desdeEnlace) ponerEditor(leerLocal('hlisp-autosave') || EJ_MATH);
}
if (matchMedia('(max-width: 760px)').matches) $('keypad').classList.add('oculto');   // celular: calculadora a un toque (🖩)
highlightSyntax();
document.querySelectorAll('.sym[data-op]').forEach(b => b.classList.toggle('on', b.dataset.op === op));
setView(view);
$('carga').remove();
