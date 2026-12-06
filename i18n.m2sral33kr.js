// Hekatan LISP web — idioma español / inglés / ruso (Jorge, 22-nov-2026; ruso 6-dic-2026, igual que Math Studio web): UN botón «🌐 Idioma» con opciones:
//   · Todo en English / Todo en español (interfaz + hoja)   · Solo la barra de menús   · Solo la hoja (el ejemplo en el otro idioma)
//   · Traducir la selección con clic derecho: diccionario de la interfaz → la línea gemela de la hoja en el otro idioma
//     (las hojas ES/EN están alineadas línea a línea) → si no, el traductor (Google) con ese texto en una pestaña nueva.
//   Se guarda por separado (hk-idioma-ui, hk-idioma-hoja); ?lang=en|es|ru en el enlace fija los dos.
//   Ruso (ru): diccionario i18n_ru.json (clave = texto en español) + PAT_RU/RES_RU; las hojas rusas van en ejemplos/ru/ con el MISMO nombre que la española (lista en ejemplos/ru/lista.json).
(function (G) {
  const CFG = { global: 'HKI18N', hoja: '#render, #texto, #code, #hl, #gutter', editor: '#code, #hl, #gutter', menu: '#menu', dirEs: 'ejemplos/', dirEn: 'ejemplos/en/', listaEs: 'ejemplos.json', dic: 'i18n_en.json',
    actual: () => { const s = document.getElementById('sel-ejemplos'); const m = /^(\d+) /.exec(String(s && s.value || '')); return m ? m[1] : null; }, enlace: (n) => '#ej=' + n + '&solo=1' };
  const HK = G[CFG.global] = G[CFG.global] || {};
  const lee = (k, d) => { try { return localStorage.getItem(k) || d; } catch (e) { return d; } };
  const pon = (k, v) => { try { localStorage.setItem(k, v); } catch (e) { /* nada */ } };
  const nl = (navigator.language || 'es').toLowerCase(), nav = nl.startsWith('es') ? 'es' : nl.startsWith('ru') ? 'ru' : 'en';
  const viejo = lee('hk-idioma', null);          // versión anterior: un solo idioma para todo
  let UI = lee('hk-idioma-ui', viejo || nav), HO = lee('hk-idioma-hoja', viejo || nav), CLIC = lee('hk-traducir-clic', '1') === '1';
  { const q = /[?&#]lang=(es|en|ru)(?![a-z])/.exec(location.search + location.hash); if (q) { UI = HO = q[1]; pon('hk-idioma-ui', UI); pon('hk-idioma-hoja', HO); } }
  HK.idioma = HO; HK.idiomaUI = UI;
  // la DIRECCIÓN dice el idioma: …/?lang=ru#ej=177 (Jorge, 6-dic-2026) — así se ve y al copiarla se comparte en ese idioma
  function conLang(lang, hash) { const q = location.search.replace(/([?&])lang=[a-z]+&?/g, '$1').replace(/[?&]$/, ''); return location.pathname + (lang ? (q ? q + '&' : '?') + 'lang=' + lang : q) + hash; }
  try { if (UI === HO && !/[?&]lang=/.test(location.search)) history.replaceState(null, '', conLang(UI, location.hash)); } catch (e) { }
  HK.dirHlisp = () => (HO === 'en' ? CFG.dirEn : CFG.dirEs);
  HK.dirEj = HK.dirHlisp;
  // Ruso: la lista y las hojas son las de ejemplos/hlisp; las que tienen traducción (ejemplos/hlisp/ru/lista.json) se leen de ru/ en vez de la española
  if (HO === 'ru' && window.fetch) {
    const f0 = window.fetch.bind(window), base = CFG.dirEs; let ru = null;
    const lista = f0(base + 'ru/lista.json').then((r) => (r.ok ? r.json() : [])).then((l) => { ru = new Set(l); }).catch(() => { ru = new Set(); });
    window.fetch = function (u, ...r) {
      try { if (typeof u === 'string' && u.startsWith(base) && !u.startsWith(base + 'ru/') && !u.startsWith(base + 'en/')) { let n = u.slice(base.length); try { n = decodeURIComponent(n); } catch (e) { /* tal cual */ } if (n !== 'lista.json' && n.indexOf('/') < 0) return lista.then(() => (ru.has(n) ? f0(base + 'ru/' + encodeURIComponent(n), ...r) : f0(u, ...r))); } } catch (e) { /* nada */ }
      return f0(u, ...r); };
  }
    const PAT = [
    [/^Página (\d+) de (\d+)$/, 'Page $1 of $2'], [/^Abierto: /, 'Opened: '], [/^Abriendo /, 'Opening '], [/^listo en /, 'done in '], [/^calculando… ?/, 'computing… '],
    [/^motor simbólico: listo/, 'symbolic engine: ready'], [/^motor simbólico: cargando…/, 'symbolic engine: loading…'], [/^motor simbólico: /, 'symbolic engine: '],
    [/^No existe el ejemplo /, 'There is no example '], [/^No hay ejemplo /, 'There is no example '], [/^No se pudo abrir /, 'Could not open '],
    [/^Guardado: /, 'Saved: '], [/^Región: /, 'Region: '], [/^Zoom /, 'Zoom '], [/ \(la página debe servirse por http\)$/, ' (the page must be served over http)'],
    [/^⚠ cálculo pesado: pasa de /, '⚠ heavy computation: more than '], [/ millón\(es\) de pasos/, ' million steps'], [/Puede tardar y congelar la pestaña unos segundos\./, 'It may take a while and freeze the tab for a few seconds.'],
    [/^\(ninguno todavía\)$/, '(none yet)'], [/^Hekatan LISP \(\.lisp\) · no se pudo leer la lista$/, 'Hekatan LISP (.lisp) · could not read the list'], [/^Hekatan LISP \(\.lisp\) · cargando…$/, 'Hekatan LISP (.lisp) · loading…'],
    [/^Código de Hekatan LISP$/, 'Hekatan LISP code'], [/^Math Studio todavía no dibuja esta parte; se guarda tal cual\. Para verla: «λ Abrir en Hekatan LISP» \(arriba\)$/, 'Math Studio does not draw this part yet; it is saved as is. To see it: “λ Open in Hekatan LISP” (top)'],
    [/^Bloque Hekatan LISP$/, 'Hekatan LISP block'], [/se dibuja con el motor de Hekatan LISP \(WPF o Hekatan LISP web\); aquí se conserva y se guarda igual/, 'drawn with the Hekatan LISP engine (desktop or Hekatan LISP web); here it is kept and saved as is'],
  ];
  // frases que pone el MOTOR en los resultados: siguen el idioma de la HOJA
  const RES = [
    [/^Esc\. 1:/, 'Scale 1:'], [/ · geometría en m/, ' · geometry in m'], [/ · cotas en m/, ' · dimensions in m'], [/ · cotas en cm/, ' · dimensions in cm'], [/ · cotas en mm/, ' · dimensions in mm'],
    [/ \(sobre la malla: (\d+) elementos, (\d+) nudos\)/, ' (on the mesh: $1 elements, $2 nodes)'],
    [/^mapa de\s+/, 'map of  '], [/\s+\(planta\)\s*$/, '  (plan)'],
    [/arrastra para girar, rueda para acercar, cursor para leer/, 'drag to rotate, wheel to zoom, hover to read'], [/arrastra para girar/, 'drag to rotate'],
    [/^losa: /, 'slab: '], [/ · barras: /, ' · bars: '], [/^malla del modelo: nudos, elementos y apoyos$/, 'model mesh: nodes, elements and supports'],
    [/^sólido de hexaedros \(se gira con el ratón\)$/, 'hexahedral solid (rotate with the mouse)'],
    [/^Gráfica$/, 'Chart'], [/^de Hekatan LISP · con los valores de la hoja$/, 'from Hekatan LISP · with the values of the sheet'], [/^‹› código$/, '‹› code'],
    [/^Dibujo$/, 'Drawing'], [/^Renderizado$/, 'Rendered'], [/^Texto plano$/, 'Plain text'], [/^#dibujo de Hekatan LISP · con los valores de la hoja$/, 'Hekatan LISP #drawing · with the values of the sheet'],
  ];
  const PAT_RU = [
    [/^Abierto: /, 'Открыто: '], [/^Abriendo /, 'Открываю '], [/^listo en /, 'готово за '], [/^calculando… ?/, 'вычисление… '],
    [/^motor simbólico: listo/, 'символьный движок: готов'], [/^motor simbólico: cargando…/, 'символьный движок: загрузка…'], [/^motor simbólico: /, 'символьный движок: '],
    [/^No existe el ejemplo /, 'Нет примера '], [/^No hay ejemplo /, 'Нет примера '], [/^No se pudo abrir /, 'Не удалось открыть '],
    [/^Guardado: /, 'Сохранено: '], [/^Región: /, 'Область: '], [/^Zoom /, 'Масштаб '], [/ \(la página debe servirse por http\)$/, ' (страница должна открываться по http)'],
    [/^⚠ cálculo pesado: pasa de /, '⚠ тяжёлый расчёт: более '], [/ millón\(es\) de pasos/, ' млн шагов'], [/Puede tardar y congelar la pestaña unos segundos\./, 'Может занять время и на несколько секунд заморозить вкладку.'],
    [/^Hekatan LISP \(\.lisp\) · no se pudo leer la lista$/, 'Hekatan LISP (.lisp) · не удалось прочитать список'], [/^Hekatan LISP \(\.lisp\) · cargando…$/, 'Hekatan LISP (.lisp) · загрузка…'],
    [/^(Hekatan LISP \(\.lisp\)) · (\d+) ejemplos$/, '$1 · примеров: $2'],
    [/^Código de Hekatan LISP$/, 'Код Hekatan LISP'], [/^Math Studio todavía no dibuja esta parte; se guarda tal cual\. Para verla: «λ Abrir en Hekatan LISP» \(arriba\)$/, 'Math Studio пока не рисует эту часть; она сохраняется как есть. Чтобы увидеть её: «λ Открыть в Hekatan LISP» (вверху)'],
    [/^Página (\d+) de (\d+)$/, 'Страница $1 из $2'], [/^Comentario (\d+) de (\d+): /, 'Комментарий $1 из $2: '], [/^Márgenes de ([\d,.]+) cm$/, 'Поля $1 см'],
    [/^Tamaño (\d+) px$/, 'Размер $1 пикс.'], [/^Resultados con (\d+) cifras$/, 'Результаты с $1 знаками'], [/^PNG guardado: /, 'PNG сохранён: '], [/^Grabación guardada: /, 'Запись сохранена: '],
    [/^Enlace copiado \((\d+) caracteres\): al abrirlo se carga esta hoja$/, 'Ссылка скопирована ($1 символов): по ней загружается этот лист'],
    [/^Nota al pie (\d+) agregada \(al final de la hoja\)$/, 'Сноска $1 добавлена (в конце листа)'], [/^Estilo «(.*)» aplicado al bloque$/, 'Стиль «$1» применён к блоку'], [/^Leyendo (.*)…$/, 'Чтение $1…'],
    [/^Hoja copiada al portapapeles como imagen \((.*)\): pega con Ctrl\+V$/, 'Лист скопирован в буфер обмена как изображение ($1): вставьте через Ctrl+V'],
    [/^No se pudo grabar \(/, 'Не удалось записать ('], [/^No se pudo usar el micrófono \(/, 'Не удалось использовать микрофон ('], [/^No se pudo copiar al portapapeles \((.*)\): se guarda como PNG$/, 'Не удалось скопировать в буфер обмена ($1): сохраняется как PNG'],
    [/^No se pudo abrir en Hekatan LISP: /, 'Не удалось открыть в Hekatan LISP: '], [/^No se pudo abrir la hoja del enlace: /, 'Не удалось открыть лист по ссылке: '], [/^No se pudo armar el enlace: /, 'Не удалось собрать ссылку: '],
    [/^Letra de las variables: /, 'Шрифт переменных: '], [/^Letra de las cifras: /, 'Шрифт чисел: '], [/^Grabando la pantalla… vuelve a pulsar el botón para parar y guardar$/, 'Запись экрана… нажмите кнопку ещё раз, чтобы остановить и сохранить'],
    [/^Grabando el micrófono… vuelve a pulsar el botón para parar y guardar$/, 'Запись микрофона… нажмите кнопку ещё раз, чтобы остановить и сохранить'], [/^Bloque oculto \(Ctrl\+Mayús\+H para verlos\)$/, 'Блок скрыт (Ctrl+Shift+H — показать)'],
    [/^Abierto (.*): (\d+) textos, (\d+) ecuaciones, (\d+) imágenes/, 'Открыто $1: текстов $2, уравнений $3, изображений $4'], [/, (\d+) cosas sin traducir/, ', не переведено: $1'], [/ El \.mcdx no se modifica\.$/, ' Файл .mcdx не изменяется.'],
    [/^Bloque Hekatan LISP$/, 'Блок Hekatan LISP'], [/se dibuja con el motor de Hekatan LISP \(WPF o Hekatan LISP web\); aquí se conserva y se guarda igual/, 'рисуется движком Hekatan LISP (настольная версия или Hekatan LISP web); здесь сохраняется как есть'],
  ];
  const RES_RU = [
    [/^Esc\. 1:/, 'Масштаб 1:'], [/ · geometría en m/, ' · геометрия в м'], [/ · cotas en m/, ' · размеры в м'], [/ · cotas en cm/, ' · размеры в см'], [/ · cotas en mm/, ' · размеры в мм'],
    [/ \(sobre la malla: (\d+) elementos, (\d+) nudos\)/, ' (на сетке: элементов $1, узлов $2)'],
    [/^mapa de\s+/, 'карта  '], [/\s+\(planta\)\s*$/, '  (план)'],
    [/arrastra para girar, rueda para acercar, cursor para leer/, 'тяните для поворота, колесо — масштаб, курсор — значение'], [/arrastra para girar/, 'тяните для поворота'],
    [/^losa: /, 'плита: '], [/ · barras: /, ' · стержни: '], [/^malla del modelo: nudos, elementos y apoyos$/, 'сетка модели: узлы, элементы и опоры'],
    [/^sólido de hexaedros \(se gira con el ratón\)$/, 'тело из гексаэдров (вращается мышью)'],
    [/^Gráfica$/, 'График'], [/^de Hekatan LISP · con los valores de la hoja$/, 'из Hekatan LISP · со значениями листа'], [/^‹› código$/, '‹› код'],
    [/^Dibujo$/, 'Чертёж'], [/^Renderizado$/, 'Вывод'], [/^Texto plano$/, 'Простой текст'], [/^#dibujo de Hekatan LISP · con los valores de la hoja$/, 'Hekatan LISP #dibujo · со значениями листа'],
  ];
  const PATS = { en: PAT, ru: PAT_RU }, RESS = { en: RES, ru: RES_RU };
  let D = null;
  const fuera = (el) => !!el && el.ownerDocument === document && !(el.closest && el.closest(CFG.hoja));          // lo de un iframe (el resultado de Hekatan LISP) es HOJA
  const editor = (el) => !!(el && el.closest && el.closest(CFG.editor));
  function traduce(t) {
    if (!D || !t) return null; const k = t.trim(); if (!k) return null;
    if (Object.prototype.hasOwnProperty.call(D, k)) return t.replace(k, D[k]);
    let r = k, c = false; for (const [re, en] of (PATS[UI] || PAT)) if (re.test(r)) { r = r.replace(re, en); c = true; }
    return c ? t.replace(k, r) : null;
  }
  function traduceRes(t) { if (!t) return null; let r = t, c = false; for (const [re, en] of (RESS[HO] || RES)) if (re.test(r)) { r = r.replace(re, en); c = true; } return c ? r : null; }
  function texto(n) {
    const p = n.parentElement; if (!p || editor(p) || p.closest('#hk-idioma-menu, #hk-trad')) return;
    const r = (fuera(p) || p.classList.contains('pg') || p.classList.contains('lp-tag')) ? (UI !== 'es' ? traduce(n.nodeValue) : null) : (HO !== 'es' ? traduceRes(n.nodeValue) : null);
    if (r !== null && r !== n.nodeValue) n.nodeValue = r;
  }
  function atributos(x) { if (UI === 'es' || !fuera(x) || x.closest('#hk-idioma-menu, #hk-trad')) return; for (const a of ['title', 'placeholder', 'aria-label']) { const v = x.getAttribute(a); if (v) { const r = traduce(v); if (r !== null && r !== v) x.setAttribute(a, r); } } }
  function nodo(n) {
    if (n.nodeType === 3) { texto(n); return; }
    if (n.nodeType !== 1 || n.tagName === 'SCRIPT' || n.tagName === 'STYLE') return;
    if (n.tagName === 'IFRAME') { engancha(n); return; }
    if (n.querySelectorAll) n.querySelectorAll('iframe').forEach(engancha);
    atributos(n); const w = document.createTreeWalker(n, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT); let x;
    while ((x = w.nextNode())) { if (x.nodeType === 3) texto(x); else atributos(x); }
  }
  // ---------------------------------------------------------------- botón «🌐 Idioma» con sus opciones
  const T = (es, en, ru) => (UI === 'es' ? es : UI === 'ru' && ru ? ru : en);
  function recarga() {          // recarga con ?lang= del idioma elegido (si menús y hoja van en el mismo idioma); con #ej=N replace() no recargaba: replaceState + reload
    const n = CFG.actual(), ui = lee('hk-idioma-ui', UI), ho = lee('hk-idioma-hoja', HO);
    history.replaceState(null, '', conLang(ui === ho ? ui : null, n ? CFG.enlace(n) : location.hash)); location.reload(); }
  function boton() {
    const m = document.querySelector(CFG.menu); if (!m || document.getElementById('hk-idioma')) return;
    const b = document.createElement('button'); b.id = 'hk-idioma'; b.type = 'button';
    b.textContent = '🌐 ' + T('Idioma', 'Language', 'Язык') + ' (' + UI.toUpperCase() + (HO !== UI ? '/' + HO.toUpperCase() : '') + ') ▾';
    b.title = T('Idioma de la interfaz y de la hoja, y traductor con clic derecho', 'Language of the interface and of the sheet, and right-click translator', 'Язык интерфейса и листа и переводчик по правому щелчку');
    b.style.cssText = 'margin:0 0 0 14px;padding:2px 10px;font-weight:700;border:1px solid #b08a2e;border-radius:12px;background:#fff6dc;color:#5a4410;cursor:pointer;flex:none;display:inline-block;vertical-align:middle;position:relative';
    const mn = document.createElement('div'); mn.id = 'hk-idioma-menu';
    mn.style.cssText = 'position:fixed;z-index:10000;display:none;background:#fffdf6;border:1px solid #b08a2e;border-radius:8px;box-shadow:0 4px 14px #0003;padding:6px 0;font:13px Segoe UI,sans-serif;color:#222;min-width:290px';
    const op = (txt, fn, marca) => { const d = document.createElement('div'); d.textContent = (marca === undefined ? '   ' : marca ? '✓ ' : '   ') + txt; d.style.cssText = 'padding:5px 14px;cursor:pointer;white-space:pre'; d.onmouseenter = () => { d.style.background = '#f3e5b8'; }; d.onmouseleave = () => { d.style.background = ''; }; d.onclick = (e) => { e.stopPropagation(); mn.style.display = 'none'; fn(); }; mn.appendChild(d); };
    const sep = () => { const h = document.createElement('div'); h.style.cssText = 'border-top:1px solid #e6d7a8;margin:4px 0'; mn.appendChild(h); };
    op('🇪🇸 Español', () => { pon('hk-idioma-ui', 'es'); pon('hk-idioma-hoja', 'es'); recarga(); }, UI === 'es' && HO === 'es');
    op('🇬🇧 English', () => { pon('hk-idioma-ui', 'en'); pon('hk-idioma-hoja', 'en'); recarga(); }, UI === 'en' && HO === 'en');
    op('🇷🇺 Русский', () => { pon('hk-idioma-ui', 'ru'); pon('hk-idioma-hoja', 'ru'); recarga(); }, UI === 'ru' && HO === 'ru');
    sep();
    op(T('Solo la barra de menús: ', 'Menus only: ', 'Только меню: ') + (UI !== 'es' ? T('pasar a español', 'switch to Spanish', 'перейти на испанский') : T('pasar a English', 'switch to English', 'перейти на английский')), () => { pon('hk-idioma-ui', UI !== 'es' ? 'es' : 'en'); recarga(); });
    op(T('Solo la hoja: ', 'Sheet only: ', 'Только лист: ') + (HO !== 'es' ? T('pasar a español', 'switch to Spanish', 'перейти на испанский') : T('pasar a English', 'switch to English', 'перейти на английский')), () => { pon('hk-idioma-hoja', HO !== 'es' ? 'es' : 'en'); recarga(); });
    sep();
    op(T('Traducir la selección con clic derecho', 'Translate the selection with right click', 'Переводить выделенное по правому щелчку'), () => { CLIC = !CLIC; pon('hk-traducir-clic', CLIC ? '1' : '0'); }, CLIC);
    document.body.appendChild(mn);
    b.addEventListener('click', (e) => { e.stopPropagation(); const r = b.getBoundingClientRect(); mn.style.left = Math.min(r.left, innerWidth - 310) + 'px'; mn.style.top = (r.bottom + 4) + 'px'; mn.style.display = mn.style.display === 'none' ? 'block' : 'none'; });
    document.addEventListener('click', () => { mn.style.display = 'none'; });
    m.appendChild(b);
    { const bs = document.getElementById('btn-solo'); if (bs) { bs.after(b); b.style.margin = '0 0 0 8px'; } }          // Hekatan LISP: junto a «Solo resultado / Volver al editor», visible también con la hoja sola
  }
  // ---------------------------------------------------------------- traducir la selección con clic derecho
  const lineas = {};
  async function hojaTexto(lang) {
    const n = CFG.actual(); if (!n) return null; const k = lang + ':' + n; if (lineas[k] !== undefined) return lineas[k];
    try {
      const dir = lang === 'en' ? CFG.dirEn : CFG.dirEs; const l = await (await fetch(dir + 'lista.json', { cache: 'no-cache' }).then((r) => (r.ok ? r : fetch(CFG.listaEs, { cache: 'no-cache' })))).json();
      const f = l.find((x) => x.startsWith(n + ' ')); if (!f) return (lineas[k] = null);
      return (lineas[k] = (await (await fetch(dir + encodeURIComponent(f))).text()).replace(/\r/g, '').split('\n'));
    } catch (e) { return (lineas[k] = null); }
  }
  const limpia = (s) => String(s).replace(/^\s*(#:|##+|#)\s*/, '').replace(/\*\*/g, '').replace(/\s+/g, ' ').trim();
  async function busca(sel) {
    const s = sel.replace(/\s+/g, ' ').trim(); if (!s) return null;
    if (D) { if (D[s]) return D[s]; for (const k in D) if (D[k] === s) return k; }          // interfaz: es→en o en→es
    if (UI === 'ru') return null;
    const a = await hojaTexto(HO), b = await hojaTexto(HO === 'en' ? 'es' : 'en');          // la hoja y su gemela (alineadas línea a línea)
    if (a && b && a.length === b.length) {
      const cab = s.slice(0, 60).toLowerCase();
      for (let i = 0; i < a.length; i++) { const la = limpia(a[i]).toLowerCase(); if (la && (la.includes(cab) || (cab.length > 12 && cab.includes(la.slice(0, 40))))) return limpia(b[i]); }
    }
    return null;
  }
  function ventana(orig, trad) {
    let v = document.getElementById('hk-trad'); if (!v) { v = document.createElement('div'); v.id = 'hk-trad'; document.body.appendChild(v); }
    v.style.cssText = 'position:fixed;z-index:10001;right:18px;bottom:40px;max-width:560px;background:#fffdf6;border:1px solid #b08a2e;border-radius:10px;box-shadow:0 6px 20px #0004;padding:10px 14px;font:14px Segoe UI,sans-serif;color:#222';
    const esc = (t) => String(t).replace(/&/g, '&amp;').replace(/</g, '&lt;');
    v.innerHTML = '<div style="font-size:12px;color:#8a6d1f;font-weight:700;margin-bottom:4px">🌐 ' + T('Traducción', 'Translation', 'Перевод') + '</div><div style="white-space:pre-wrap">' + esc(trad) + '</div><div style="margin-top:8px;text-align:right"><button type="button" data-a="c">' + T('Copiar', 'Copy', 'Копировать') + '</button> <button type="button" data-a="x">' + T('Cerrar', 'Close', 'Закрыть') + '</button></div>';
    v.querySelector('[data-a=c]').onclick = () => { try { navigator.clipboard.writeText(trad); } catch (e) { /* nada */ } };
    v.querySelector('[data-a=x]').onclick = () => { v.remove(); };
  }
  function menuClic(e) {
    if (!CLIC) return; const sel = String(getSelection ? getSelection() : '').trim(); if (!sel) return;
    if (e.target && e.target.closest && e.target.closest('textarea, input')) return;
    e.preventDefault(); let m = document.getElementById('hk-trad-menu');
    if (!m) { m = document.createElement('div'); m.id = 'hk-trad-menu'; document.body.appendChild(m); }
    m.style.cssText = 'position:fixed;z-index:10002;left:' + e.clientX + 'px;top:' + e.clientY + 'px;background:#fffdf6;border:1px solid #b08a2e;border-radius:8px;box-shadow:0 4px 14px #0003;padding:6px 0;font:13px Segoe UI,sans-serif';
    const dest = UI === 'ru' ? 'ru' : HO === 'en' ? 'es' : 'en';
    m.innerHTML = '<div data-a="t" style="padding:5px 14px;cursor:pointer">🌐 ' + T('Traducir', 'Translate', 'Перевести') + ' → ' + (dest === 'en' ? 'English' : dest === 'ru' ? 'русский' : 'español') + '</div><div data-a="g" style="padding:5px 14px;cursor:pointer">🔎 ' + T('Traducir con Google', 'Translate with Google', 'Перевести через Google') + '</div>';
    m.querySelectorAll('div').forEach((d) => { d.onmouseenter = () => { d.style.background = '#f3e5b8'; }; d.onmouseleave = () => { d.style.background = ''; }; });
    const google = () => open('https://translate.google.com/?sl=auto&tl=' + dest + '&text=' + encodeURIComponent(sel) + '&op=translate', '_blank', 'noopener');
    m.querySelector('[data-a=t]').onclick = async () => { m.remove(); const r = await busca(sel); if (r) ventana(sel, r); else google(); };
    m.querySelector('[data-a=g]').onclick = () => { m.remove(); google(); };
    setTimeout(() => document.addEventListener('click', function f() { if (m.isConnected) m.remove(); document.removeEventListener('click', f); }), 0);
  }
  // el resultado de Hekatan LISP va en un iframe (srcdoc): sus frases del motor también siguen el idioma de la HOJA
  function engancha(f) {
    if (f._hkI18n) return; f._hkI18n = 1;
    const hook = () => { try { const d = f.contentDocument; if (!d || !d.body) return; d.documentElement.lang = HO; if (HO === 'es' && UI === 'es') return;          // con la interfaz en otro idioma también entra: rótulos .lp-tag nodo(d.body);
      new MutationObserver((ms) => { for (const m of ms) { if (m.type === 'childList') m.addedNodes.forEach(nodo); else if (m.type === 'characterData') texto(m.target); } }).observe(d.body, { childList: true, subtree: true, characterData: true }); } catch (e) { /* otro origen */ } };
    f.addEventListener('load', hook); hook();
  }
  // diálogos nativos (confirm / prompt): se traducen con el mismo diccionario
  function dialogos() {
    if (UI === 'es') return;
    for (const f of ['confirm', 'prompt', 'alert']) { const o = window[f]; if (typeof o !== 'function') continue; window[f] = function (m, ...r) { let t = m; try { const x = traduce(String(m)); if (x) t = x; } catch (e) { /* nada */ } return o.call(window, t, ...r); }; }
  }
  function arranca() {
    dialogos();
    document.documentElement.lang = HO; boton(); document.addEventListener('contextmenu', menuClic, true);
    const obs = () => new MutationObserver((ms) => { for (const m of ms) { if (m.type === 'childList') m.addedNodes.forEach(nodo); else if (m.type === 'characterData') texto(m.target); else if (m.type === 'attributes') atributos(m.target); } })
      .observe(document.body, { childList: true, subtree: true, characterData: true, attributes: true, attributeFilter: ['title', 'placeholder', 'aria-label'] });
    const hay = UI !== 'es' || HO !== 'es';
    fetch(CFG.dic.replace('_en', '_' + (UI !== 'es' ? UI : HO !== 'es' ? HO : 'en'))).then((r) => r.json()).then((d) => { D = d; if (hay) { nodo(document.body); obs(); } }).catch(() => { if (hay) { nodo(document.body); obs(); } });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', arranca); else arranca();
})(window);
