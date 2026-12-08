# Hekatan LISP

[![Demo en vivo](https://img.shields.io/badge/%E2%96%B6%20demo-en%20vivo-2ea44f)](https://giorgioburbanelli89.github.io/hekatan-lisp/)
[![Descargar](https://img.shields.io/github/v/release/GiorgioBurbanelli89/hekatan-lisp?label=Windows)](https://github.com/GiorgioBurbanelli89/hekatan-lisp/releases/latest)
[![Licencia MIT](https://img.shields.io/badge/licencia-MIT-green)](LICENSE)

**Hojas de cálculo simbólicas: escribes matemática y texto, el motor LISP deriva, integra y opera matrices, y sale un documento listo para leer.**

### ▶ Pruébalo ya · Try it now
**https://giorgioburbanelli89.github.io/hekatan-lisp/** — en el navegador, sin instalar. También para Windows: [Releases](https://github.com/GiorgioBurbanelli89/hekatan-lisp/releases/latest).

![Ejemplo 104: zapata aislada contra GEO5 Spread Footing](docs/img/ej104_zapata_geo5.png)

---

## Español

### Qué hace
- **Simbólico**: derivadas, integrales, límites, series, simplificar, despejar; matrices con sintaxis MATLAB.
- **Hoja numérica** (como Calcpad): definición, fórmula y resultado en la misma línea.
- **Gráficas** de funciones, **dibujo AutoLISP 2D/3D** y animación (`#anim`).
- **Tres vistas del mismo cálculo**: render CSS, LISP y matemática.
- **Compartir** una hoja con un enlace; abrirla en Hekatan Math Studio.
- **Idiomas**: interfaz en **español, inglés y ruso** (menú *Idioma*); hojas de ejemplo: 227 en español, 185 en inglés y 6 en ruso.
- **227 hojas de ejemplo** (FEM, dinámica, cimentaciones, taludes, muros).

![Ejemplo 05: funciones de forma cuadráticas y su gráfica](docs/img/ej05_funciones_forma.png)

### Ejemplos (enlace directo `#ej=número`)
| Hoja | Enlace |
|---|---|
| 01 · Derivadas | [#ej=01](https://giorgioburbanelli89.github.io/hekatan-lisp/#ej=01) |
| 05 · Gráficas de funciones de forma | [#ej=05](https://giorgioburbanelli89.github.io/hekatan-lisp/#ej=05) |
| 97 · Columna de suelo con sismo, Newmark paso a paso contra Abaqus | [#ej=97](https://giorgioburbanelli89.github.io/hekatan-lisp/#ej=97) |
| 100 · Tiempo-historia lineal (Portoviejo, El Centro) contra SAP2000 | [#ej=100](https://giorgioburbanelli89.github.io/hekatan-lisp/#ej=100) |
| 104 · Zapata aislada céntrica contra GEO5 Spread Footing | [#ej=104](https://giorgioburbanelli89.github.io/hekatan-lisp/#ej=104) |
| 112 · Talud con anclajes, Fellenius y Bishop contra GEO5 | [#ej=112](https://giorgioburbanelli89.github.io/hekatan-lisp/#ej=112) |

En inglés o ruso: añade `?lang=en` o `?lang=ru` antes del `#` (p. ej. `…/hekatan-lisp/?lang=en#ej=05`).

### Cómo se verifica
Las hojas de ingeniería terminan con una tabla **Hekatan contra el programa de referencia** (GEO5, SAP2000, ETABS, Abaqus, OpenSees, wxMaxima), con la diferencia en %. El título de cada hoja dice contra qué se comparó (p. ej. la 104 usa el informe de GEO5 2024 del ejemplo oficial *Demo01.gpa*).

---

## English

**Symbolic worksheets: you write math and text, the LISP engine differentiates, integrates and handles matrices, and you get a readable document.**

**▶ Try it now:** https://giorgioburbanelli89.github.io/hekatan-lisp/?lang=en — or download for Windows from [Releases](https://github.com/GiorgioBurbanelli89/hekatan-lisp/releases/latest).

- Symbolic calculus (diff, integrate, limits, series, solve) and MATLAB-style matrices.
- Numeric sheet like Calcpad; plots; AutoLISP 2D/3D drawing; animation.
- Three views of the same sheet: CSS render, LISP, math.
- Interface in **Spanish, English and Russian**; example sheets: 227 ES, 185 EN, 6 RU.
- Example sheets open by deep link `#ej=<number>` (table above).
- **Verification:** engineering sheets end with a *Hekatan vs reference program* table (GEO5, SAP2000, ETABS, Abaqus, OpenSees, wxMaxima).

---

## Familia Hekatan · Hekatan family
| Programa | Para qué · What for | Abrir |
|---|---|---|
| **Hekatan Struct** | Estructuras FEM · structural FEM | [web](https://giorgioburbanelli89.github.io/hekatan-struct-lineal/workspace/) |
| **Hekatan Geotechnic** | Taludes y muros (GeoFEM) · slopes & walls | [web](https://giorgioburbanelli89.github.io/hekatan-geotechnic/) |
| **Hekatan CAE (demos)** | Conexiones y piezas, resultados ya calculados · connections, precomputed results | [web](https://giorgioburbanelli89.github.io/hekatan-cae-demos/) |
| **Hekatan LISP** | Hojas de cálculo simbólicas · symbolic worksheets | [web](https://giorgioburbanelli89.github.io/hekatan-lisp/) |
| **Hekatan Math Studio** | Ecuaciones por nodos, simbólico, CAD · node-based equations | [web](https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/) |
| **Hekatan Lab** | MATLAB `.m` → reporte · MATLAB `.m` → report | [web](https://giorgioburbanelli89.github.io/hekatan-lab/) · [Windows](https://github.com/GiorgioBurbanelli89/hekatan-lab/releases/latest) |
| **Hekatan Code** | Una hoja en 20+ lenguajes · one sheet, 20+ languages | [web](https://giorgioburbanelli89.github.io/hekatan-code/) |
| **Hekatan Modelos** | Formatos de archivo para escribir modelos (también con IA) · file formats | [repo](https://github.com/GiorgioBurbanelli89/hekatan-modelos) |

## Canales · Channels
[YouTube @hekatanengineers](https://www.youtube.com/@hekatanengineers) ·
[Telegram Hekatan Struct](https://t.me/+O8LNWA-kfuszZmI5) ·
[Telegram Hekatan Engineers](https://t.me/+q4ncaHE85t43Yjgx) ·
[LinkedIn — Jorge Burbano](https://www.linkedin.com/in/jorge-burbano-037444113/) ·
[TikTok @hekatan.engineers](https://www.tiktok.com/@hekatan.engineers)

## OpenSees

**ES.** Algunos archivos son traducciones/portes de OpenSees u otros programas con fines académicos y de verificación; conservan el aviso de copyright original © The Regents of the University of California y se rigen por la licencia de OpenSees (uso no comercial), no por la licencia de este repositorio (los de FEAPpv: © The Regents of the University of California, licencia de FEAPpv). El resto es código propio. OpenSees no está incluido (sin binarios); para correr los scripts, consigue OpenSees de la fuente oficial: [github.com/OpenSees/OpenSees](https://github.com/OpenSees/OpenSees) o [opensees.berkeley.edu](https://opensees.berkeley.edu), o `pip install openseespy`.

**EN.** Some files are translations/ports of OpenSees or other programs for academic and verification purposes; they keep the original copyright notice © The Regents of the University of California and are governed by the OpenSees license (non-commercial use), not by this repository's license (FEAPpv ones: © The Regents of the University of California, FEAPpv license). The rest is original code. OpenSees is not included (no binaries); to run the scripts, get OpenSees from the official source: [github.com/OpenSees/OpenSees](https://github.com/OpenSees/OpenSees) or [opensees.berkeley.edu](https://opensees.berkeley.edu), or `pip install openseespy`.

- `ejemplos/72 Elemento ShellMITC4 de OpenSees (cascara de 4 nudos).lisp`, `ejemplos/en/72 …` y sus copias en `web/HekatanLispWeb/wwwroot/ejemplos/` — es una traducción línea a línea de ShellMITC4.cpp, R3vectors.cpp y ElasticMembranePlateSection.cpp (ya lleva el aviso) · line-by-line translation (notice already in the sheet).
- Las demás hojas que nombran OpenSees solo comparan resultados o explican el método · other sheets only compare results or explain the method.

Abaqus®, SAP2000®, ETABS®, GEO5® son marcas de sus dueños; se nombran solo para comparar resultados, sin afiliación. · Abaqus®, SAP2000®, ETABS®, GEO5® are trademarks of their owners; named only to compare results, no affiliation.

## Licencia · License
MIT — ver [LICENSE](LICENSE). Hereda el espíritu de Calcpad (Nedelcho Ganchovski) sobre un motor simbólico LISP propio.

La guía del lenguaje (regla madre, `#numerico`, `#anim`, `#autolisp`, vistas, render) está en [docs/LENGUAJE.md](docs/LENGUAJE.md).
