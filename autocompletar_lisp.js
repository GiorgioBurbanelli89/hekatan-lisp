// Hekatan LISP web — AUTOCOMPLETAR en el editor de texto (como Math Studio y Hekatan Lab), 6-dic-2026.
// Al escribir 2 letras sale una lista: estructuras simbólicas (Integral{…}, Diff{…}, Simplify{…}…), bucles (for/while/if),
// funciones (sqrt, abs, inv…), directivas de la hoja (#fplot, #numerico…) y las variables que ya tiene la hoja.
// ↑ ↓ eligen · Tab inserta · Esc cierra · clic inserta. Enter sigue siendo «línea nueva». «|» en la plantilla = dónde queda el cursor.
(function () {
  const L = () => { try { return (window.HKI18N && HKI18N.idiomaUI) || 'es'; } catch (e) { return 'es'; } };
  const T = (es, en, ru) => (L() === 'ru' ? ru || en : L() === 'en' ? en : es);
  const E = (p, ins, es, en, ru, ic) => ({ p, ins, d: [es, en, ru], ic: ic || 'ƒ' });
  const LISTA = [
    E('Integral', 'Integral{| @ x = -1 : 1}', 'integral definida: función @ variable = a : b', 'definite integral: function @ variable = a : b', 'определённый интеграл: функция @ переменная = a : b', '∫'),
    E('Integral', 'Integral{| @ x}', 'integral indefinida', 'indefinite integral', 'неопределённый интеграл', '∫'),
    E('Diff', 'Diff{| @ x}', 'derivada: función @ variable', 'derivative: function @ variable', 'производная: функция @ переменная', 'd/dx'),
    E('Simplify', 'Simplify{|}', 'simplifica (factoriza)', 'simplify (factor)', 'упростить (разложить)', '≡'),
    E('Expand', 'Expand{|}', 'desarrolla (quita paréntesis)', 'expand', 'раскрыть скобки', '≡'),
    E('Despejar', 'Despejar{| = 0 @ x}', 'resuelve una ecuación para x', 'solve an equation for x', 'решить уравнение относительно x', 'x='),
    E('Slope', 'Slope{| @ x}', 'pendiente (derivada) en símbolos', 'slope (derivative) in symbols', 'наклон (производная) в символах', 'd/dx'),
    E('for', 'for i = 1:|\n  \nend', 'bucle for i = 1..n … end', 'for loop i = 1..n … end', 'цикл for i = 1..n … end', '↻'),
    E('while', 'while |\n  \nend', 'bucle while … end', 'while loop … end', 'цикл while … end', '↻'),
    E('if', 'if |\n  \nend', 'condición if … end', 'if condition … end', 'условие if … end', '?'),
    E('end', 'end', 'cierra el bloque', 'closes the block', 'закрывает блок', '⌐'),
    E('sqrt', 'sqrt(|)', 'raíz cuadrada', 'square root', 'квадратный корень'), E('abs', 'abs(|)', 'valor absoluto', 'absolute value', 'модуль'),
    E('sin', 'sin(|)', 'seno', 'sine', 'синус'), E('cos', 'cos(|)', 'coseno', 'cosine', 'косинус'), E('tan', 'tan(|)', 'tangente', 'tangent', 'тангенс'),
    E('exp', 'exp(|)', 'exponencial', 'exponential', 'экспонента'), E('ln', 'ln(|)', 'logaritmo natural', 'natural log', 'натуральный логарифм'),
    E('inv', 'inv(|)', 'matriz inversa', 'inverse matrix', 'обратная матрица'), E('transpose', 'transpose(|)', 'transpuesta', 'transpose', 'транспонирование'),
    E('det', 'det(|)', 'determinante', 'determinant', 'определитель'), E('zeros', 'zeros(|, 1)', 'matriz de ceros', 'zero matrix', 'нулевая матрица'),
    E('ones', 'ones(|, 1)', 'matriz de unos', 'matrix of ones', 'матрица из единиц'), E('sum', 'sum(|)', 'suma de los elementos', 'sum of the elements', 'сумма элементов'),
    E('max', 'max(|)', 'máximo', 'maximum', 'максимум'), E('min', 'min(|)', 'mínimo', 'minimum', 'минимум'), E('round', 'round(|)', 'redondear', 'round', 'округлить'),
    E('fplot', '#fplot(f = |, [-1 1])', 'gráfica 2D con hover: curvas y puntos [x y]', '2D chart with hover: curves and [x y] points', '2D-график с наведением: кривые и точки [x y]', '📈'),
    E('surf', '#surf(|, [-1 1], [-1 1])', 'superficie 3D', '3D surface', '3D-поверхность', '⛰'),
    E('numerico', '#numerico', 'hoja numérica: bucles y matrices de números', 'numeric sheet: loops and number matrices', 'числовой лист: циклы и матрицы чисел', '#'),
    E('dibujo', '#dibujo("|", ud = m, escala = auto, cotas = m)\n#fin', 'dibujo con medidas de la hoja', 'drawing with the sheet values', 'чертёж со значениями листа', '✏'),
    E('hide', '#hide', 'oculta las líneas siguientes', 'hides the next lines', 'скрыть следующие строки', '#'), E('show', '#show', 'vuelve a mostrar', 'shows again', 'показать снова', '#'),
  ];
  let ed, el = null, lista = [], sel = 0;
  const css = document.createElement('style');
  css.textContent = '.hk-sug{position:fixed;z-index:10050;display:flex;background:#fff;border:1px solid #b9c2cc;border-radius:6px;box-shadow:0 6px 18px #0003;font:13px Segoe UI,sans-serif;color:#222;max-height:260px}'
    + '.hk-sug ul{list-style:none;margin:0;padding:4px 0;overflow:auto;min-width:190px;max-height:250px}.hk-sug li{padding:3px 10px;cursor:pointer;white-space:nowrap;font-family:Consolas,monospace}'
    + '.hk-sug li.sel{background:#1e56a0;color:#fff}.hk-sug li i{display:inline-block;width:30px;font-style:normal;opacity:.75}.hk-sug .d{padding:8px 12px;max-width:300px;border-left:1px solid #e3e7ec;background:#f6f8fa;font-size:12.5px}'
    + '.hk-sug .d b{display:block;margin-bottom:3px}.hk-sug .d small{display:block;margin-top:6px;color:#777}';
  document.head.appendChild(css);
  function palabra() { const t = ed.value.slice(0, ed.selectionStart); const m = /(#?[A-Za-z_][A-Za-z0-9_]*)$/.exec(t); return m ? m[1] : ''; }
  function variables() { const s = new Set(); for (const m of ed.value.matchAll(/^\s*([A-Za-z][A-Za-z0-9_]*)\s*(\([^)]*\))?\s*=/gm)) s.add(m[1]); return [...s]; }
  function sugerencias(w) {
    const q = w.replace(/^#/, '').toLowerCase(); if (q.length < 2) return [];
    const a = LISTA.filter((x) => x.p.toLowerCase().startsWith(q));
    const v = variables().filter((x) => x.toLowerCase().startsWith(q) && x !== w && !a.some((y) => y.p === x)).map((x) => ({ p: x, ins: x, d: ['variable de la hoja', 'sheet variable', 'переменная листа'], ic: 'x' }));
    return a.concat(v).slice(0, 12);
  }
  function caret() {          // posición en pantalla del cursor del textarea (espejo con el mismo estilo)
    const cs = getComputedStyle(ed), m = document.createElement('div');
    for (const p of ['fontFamily', 'fontSize', 'fontWeight', 'lineHeight', 'letterSpacing', 'paddingTop', 'paddingLeft', 'paddingRight', 'borderTopWidth', 'borderLeftWidth', 'tabSize', 'boxSizing']) m.style[p] = cs[p];
    m.style.cssText += ';position:absolute;visibility:hidden;white-space:pre;left:-9999px;top:0;width:' + ed.clientWidth + 'px';
    m.textContent = ed.value.slice(0, ed.selectionStart); const s = document.createElement('span'); s.textContent = '|'; m.appendChild(s); document.body.appendChild(m);
    const r = ed.getBoundingClientRect(), x = r.left + s.offsetLeft - ed.scrollLeft, y = r.top + s.offsetTop - ed.scrollTop + s.offsetHeight; m.remove(); return { x, y };
  }
  function oculta() { if (el) { el.remove(); el = null; } lista = []; }
  function pinta() {
    if (!el) { el = document.createElement('div'); el.className = 'hk-sug'; document.body.appendChild(el); }
    const it = lista[sel];
    el.innerHTML = '<ul>' + lista.map((x, i) => '<li data-i="' + i + '" class="' + (i === sel ? 'sel' : '') + '"><i>' + x.ic + '</i>' + x.p + '</li>').join('') + '</ul>'
      + '<div class="d"><b>' + it.p + '</b>' + T(...it.d) + '<small>' + T('Tab inserta · Esc cierra', 'Tab inserts · Esc closes', 'Tab вставляет · Esc закрывает') + '</small></div>';
    const c = caret(); el.style.left = Math.min(c.x, innerWidth - el.offsetWidth - 8) + 'px'; el.style.top = Math.min(c.y + 4, innerHeight - el.offsetHeight - 8) + 'px';
    el.onmousedown = (e) => { e.preventDefault(); const li = e.target.closest('li'); if (li) { sel = +li.dataset.i; aplica(); } };
  }
  function aplica() {
    const it = lista[sel], w = palabra(); if (!it) return oculta();
    let ins = it.ins, k = ins.indexOf('|'); if (k < 0) k = ins.length; ins = ins.replace('|', '');
    const a = ed.selectionStart - w.length; ed.setRangeText(ins, a, ed.selectionStart, 'end'); ed.selectionStart = ed.selectionEnd = a + k;
    oculta(); ed.dispatchEvent(new Event('input', { bubbles: true })); ed.focus();
  }
  function revisa() { lista = sugerencias(palabra()); sel = 0; if (lista.length) pinta(); else oculta(); }
  function arranca() {
    ed = document.getElementById('code'); if (!ed) return setTimeout(arranca, 300);
    ed.addEventListener('input', (e) => { if (e.isTrusted || e.inputType) revisa(); });
    ed.addEventListener('keydown', (e) => {
      if (!el) return;
      if (e.key === 'ArrowDown' || e.key === 'ArrowUp') { e.preventDefault(); e.stopImmediatePropagation(); sel = (sel + (e.key === 'ArrowDown' ? 1 : lista.length - 1)) % lista.length; pinta(); }
      else if (e.key === 'Tab') { e.preventDefault(); e.stopImmediatePropagation(); aplica(); }
      else if (e.key === 'Escape') { e.preventDefault(); e.stopImmediatePropagation(); oculta(); }
      else if (e.key === 'Enter' || e.key === ' ' || e.key === 'ArrowLeft' || e.key === 'ArrowRight') oculta();
    }, true);
    ed.addEventListener('blur', () => setTimeout(oculta, 150)); ed.addEventListener('scroll', oculta);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', arranca); else arranca();
})();
