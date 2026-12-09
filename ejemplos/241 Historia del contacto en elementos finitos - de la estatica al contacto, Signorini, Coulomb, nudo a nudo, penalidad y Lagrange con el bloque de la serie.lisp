# Historia del contacto en elementos finitos - de la estática al contacto con el bloque de la serie: ΣF = 0, trabajos virtuales, Signorini, Hertz, Coulomb, K·u = F, nudo a nudo, penalidad, Lagrange y mortar
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** La estática de la escuela: ΣF = 0 y ΣM = 0. Y que en elementos finitos K·u = F es el equilibrio de cada nudo.
#: **¿Qué quiero?** Ver cómo se pasó de esa estática al **contacto** de los programas (Abaqus, Hekatan CAE) y resolver **el mismo bloque** con cada etapa: a mano, nudo a nudo (conjunto activo), penalidad y multiplicadores de Lagrange.
#: **¿Qué exijo?** Equilibrio; el piso **solo empuja** (g ≥ 0, p ≥ 0, p·g = 0, Signorini) y el rozamiento no pasa de μ·N (Coulomb).
#: **¿Qué sale?** Los cuatro métodos dan lo mismo: **desliza a μW = 98.1 N** (μ = 0.5) y **vuelca a W·b/h = 784.8 N** (μ = 5). Lo que cambia es **cómo** se cumple «el piso no se atraviesa»: la penalidad deja penetrar W/(2k); Lagrange, cero.

## 1 · El objeto: el bloque sobre el piso
#: Bloque de la serie (videos 2f-b, 2f-c y la caja): ancho b = 0.4 m, alto h = 0.1 m, fondo t = 0.1 m, acero ρ = 5000 kg/m³ → m = 20 kg, **W = 196.2 N** en el centro de masa G. F horizontal en G. Contacto en las **dos esquinas** de abajo (nudos 1 y 2). Pasa el cursor por los nudos:
#dibujo("Bloque b × h sobre el piso rígido: W y F en G; el piso devuelve N₁, N₂ (solo empuja) y el rozamiento f (como mucho μ·N)", ud = mm, escala = auto, cotas = mm, alto = 140)
#  achurado(-100, -30, 600, 30, "concreto")
#  rect(0, 0, 400, 100, "gruesa")
#  achurado(0, 0, 400, 100, "acero")
#  circulo(200, 50, 6, "rojo")
#  texto(220, 62, "G", 2.4, "c")
#  flecha(200, 50, 200, -10, "rojo")
#  texto(235, 15, "W", 2.4, "c")
#  flecha(60, 50, 196, 50, "azul")
#  texto(40, 62, "F", 2.4, "c")
#  flecha(0, -60, 0, -2, "verde")
#  texto(-25, -45, "N₁", 2.4, "c")
#  flecha(400, -60, 400, -2, "verde")
#  texto(425, -45, "N₂", 2.4, "c")
#  flecha(300, -8, 120, -8, "naranja")
#  texto(210, -22, "f", 2.4, "c")
#  circulo(0, 0, 7)
#  circulo(400, 0, 7)
#  cota(0, 140, 400, 140, 0, "b = 400")
#  cota(450, 0, 450, 100, 0, "h = 100")
#  hover([0, 400, 200], [0, 0, 50], "{#1:0} (x = {#2:0} mm)", [1, 2, 3], [0, 400, 200])
#fin
#: Nudo 1 = esquina de atrás, nudo 2 = esquina de adelante, 3 = G.

## 2 · La línea de tiempo (cada etapa con su ecuación)
#tabla("año","quién","idea","ecuación")({"siglo XVIII", "1788", "1785", "1882", "1959 · 1964", "1954-55 · 1956 · 1960", "1970 · 1971 · 1975", "1976 · 1985", "1988", "1992", "2004 · 2009"}; {"Johann Bernoulli (carta a Varignon)", "Lagrange, Mécanique analytique", "Coulomb, Théorie des machines simples", "Hertz", "Signorini · Fichera", "Argyris · Turner, Clough, Martin y Topp · Clough", "Wilson y Parsons · Chan y Tuba · Francavilla y Zienkiewicz", "Hughes, Taylor et al. · Hallquist, Goudreau y Benson (DYNA)", "Kikuchi y Oden", "Simo y Laursen", "Puso y Laursen · Popp, Gee y Wall"}; {"trabajos virtuales", "multiplicador = reacción", "rozamiento: adhiere o desliza", "dos cuerpos elásticos que se aprietan", "apoyo que solo empuja", "método de rigidez; «elemento finito»", "contacto nudo a nudo (conjunto activo)", "contacto-impacto; penalidad", "inecuación variacional", "Lagrange aumentado", "mortar: contacto integrado en la superficie"}; {"Σ F·δu = 0", "δΠ + λ·δg = 0", "|f| ≤ μ·N", "p = p₀·√(1 − x²/a²)", "g ≥ 0, p ≥ 0, p·g = 0", "K·u = F", "se abre si N < 0, se cierra si g < 0", "N = k·(penetración)", "a(u, v − u) ≥ L(v − u)", "λ ← λ + k·(penetración)", "∫ λ·g dΓ"})

## 3 · Estática (la escuela)
#: ΣF_x = 0 → f = F ; ΣF_z = 0 → N₁ + N₂ = W ; ΣM_G = 0 → (N₂ − N₁)·b/2 = f·h/2. Despejando:
N_1 = Simplify{W/2 - F*h/(2*b)} @@(esquina de atrás: se descarga al empujar)
N_2 = Simplify{W/2 + F*h/(2*b)} @@(esquina de adelante: se carga)
e_c = Simplify{F*h/(2*W)} @@(cuánto se corre la reacción hacia adelante)
F_v = Simplify{W*(b/2)/(h/2)} @@(vuelca: N₁ = 0, la reacción llega a la esquina: F·h/2 = W·b/2)
F_d = Simplify{mu*W} @@(desliza: el rozamiento llega a μ·N)
#: Pasa primero lo que tenga la F menor: desliza si μ < b/h = 4.

## 4 · Trabajos virtuales y el multiplicador
#: Equilibrio = el trabajo de las fuerzas es cero para **todo** desplazamiento posible δu. Si el apoyo impide un movimiento (g = 0), se suma la restricción con un multiplicador λ: δΠ + λ·δg = 0. **λ es la fuerza del apoyo.** Con el bloque (GDL de G: u, v, θ; esquina i en x_i = ∓b/2):
g_i = Simplify{v + theta*x_i} @@(separación vertical de la esquina i (giro pequeño))
s_t = Simplify{u + theta*h/2} @@(deslizamiento de la cara de abajo)

## 5 · Signorini: el apoyo que solo empuja
#: En cada punto de la cara: **g ≥ 0** (no se atraviesa), **p ≥ 0** (no tira), **p·g = 0** (o hay aire o hay presión). La gráfica p–g no es una recta: es una **L** (no lineal aunque el material sea lineal):
#dibujo("Ley de Signorini: p contra g", ud = mm, escala = auto, alto = 60)
#  linea(0, 0, 200, 0, "gris")
#  linea(0, 0, 0, 150, "gris")
#  linea(0, 0, 190, 0, "verde")
#  linea(0, 0, 0, 140, "verde")
#  texto(205, -10, "g", 2.6, "c")
#  texto(-12, 150, "p", 2.6, "c")
#  texto(110, 15, "aire: p = 0, g > 0", 2.2, "c")
#  texto(45, 100, "contacto: g = 0, p > 0", 2.2, "l")
#  hover([100, 0], [0, 80], "zona {#1:0} (1 = aire, 2 = contacto)", [1, 2], [0, 0])
#fin
#: **Presión bajo el bloque** (si el piso fuera un lecho de resortes, la presión es lineal, y donde saldría negativa hay aire): con e ≤ b/6 toca toda la cara; con e > b/6 se levanta la parte de atrás.
p_max = Simplify{W/(b*t)*(1 + 6*e/b)} @@(presión en la esquina de adelante, contacto total)
p_min = Simplify{W/(b*t)*(1 - 6*e/b)} @@(presión en la esquina de atrás; = 0 en e = b/6)

## 6 · Hertz (1882): la presión es una media elipse
#: Dos cuerpos elásticos que se aprietan (cilindro sobre plano, contacto en línea): ancho 2a con a ∝ √P y presión p = p₀·√(1 − x²/a²) (la hoja **224** lo deduce). Corte con a = 1:
#fplot(p_sobre_p0 = sqrt(1 - x^2), [-1 1])

## 7 · Coulomb (1785): adhiere o desliza
#: |f| ≤ μ·N. Mientras F < μ·N, f = F (adhiere); al llegar, f = μ·N y desliza. Con μ = 0.5 y N = W:
#fplot(adhiere = x, tope_mu_N = 98.1, [0 200])

## 8 · K·u = F es la estática de los nudos (1956)
#: Con el bloque rígido y el contacto **cerrado y adherido** en las 2 esquinas, las 3 restricciones C·q = 0 son g₁ = 0, g₂ = 0, s = 0. El sistema de Lagrange [K Cᵀ; C 0]·[q; −λ] = [P; 0] da directamente λ = (N₁, N₂, f):
b_n = 0.4 'ancho [m]
h_n = 0.1 'alto [m]
W_n = 196.2 'peso [N]
F_n = 392.4 'una F de prueba [N]
C_r = [0, 1, -b_n/2; 0, 1, b_n/2; 1, 0, h_n/2] 'restricciones (filas: g₁, g₂, s) sobre q = (u, v, θ)
P_v = [F_n; -W_n; 0] 'cargas en G
lam = -inv(transpose(C_r))*P_v 'λ = −C⁻ᵀ·P: N₁, N₂, f [N] (K = 0: cuerpo rígido; f sale negativa: opuesta a F)
#: Resultado: N₁ = 49.05, N₂ = 147.15 y f = 392.4 N, igual que las fórmulas de §3 con F = 392.4 N.

## 9 · Método 1 y 2: a mano y nudo a nudo (conjunto activo)
#: Conjunto activo: se supone qué nudos tocan y cuáles adhieren, se resuelve, se **abre** el nudo con N < 0, se pasa a **deslizar** si |f| > μN, y se repite. En el bloque: con F < 784.8 N (μ = 5) los dos tocan; en 784.8 N el de atrás llega a N₁ = 0 y se abre; con un solo nudo, el giro θ queda libre: **matriz singular = vuelca**. Con μ = 0.5, en 98.1 N la adherencia se suelta: no hay equilibrio en u: **desliza**.
#fplot(N1 = 98.1 - 0.125*x, N2 = 98.1 + 0.125*x, f_mu05 = 98.1, [0 800])

## 10 · Método 3: penalidad (N = k·penetración)
#: El piso es un resorte k en cada esquina. En el bloque **rígido** las fuerzas son estáticamente determinadas: salen **exactas** con cualquier k (98.1 y 784.8 N). Lo que falla es la penetración: con solo peso cada esquina se hunde N/k = W/(2k):
pen = Simplify{W/(2*k)} @@(penetración con solo peso)
#: x = log₁₀ k [N/m], y = log₁₀ de la penetración [mm]: baja una década por década de k (k = 10⁴ → 9.8 mm; 10⁸ → 0.001 mm):
#fplot(log10_pen_mm = 4.9917 - x, [4 10])
#: En la **viga peraltada** del 2f-b (4 Timoshenko B21, 5 nudos en la cara de abajo, solo peso) la estructura **sí se deforma** y el error entra en las **fuerzas**. Lagrange da 24.525 / 49.05 / 49.05 / 49.05 / 24.525 N; la penalidad:
#tabla("k [N/m]","N extremo [N]:2","N centro [N]:2","error [%]:3")({"1e8", "1e9", "1e10", "1e11", "1e12", "1e14"}; {38.30, 33.42, 26.88, 24.89, 24.56, 24.53}; {40.23, 45.28, 50.61, 49.68, 49.13, 49.05}; {28.088, 18.130, 6.394, 1.379, 0.159, 0.002})
#: x = log₁₀ k, y = log₁₀ error [%]. El error cae recién cuando k pasa la rigidez a corte de un elemento, κGA/L = 6.4·10⁹ N/m (por eso el motor usa 10¹²):
#hide
e_v = [6, 1.4768; 7, 1.4742; 8, 1.4485; 9, 1.2584; 10, 0.8058; 11, 0.1394; 12, -0.7985; 13, -1.7917; 14, -2.7910] 'error de la viga con penalidad (Python, calc/viga_penalidad.py)
#show
#fplot(viga = e_v, [6 14])

## 11 · Método 4: multiplicadores de Lagrange (exacto) y Lagrange aumentado
#: Lagrange impone g = 0 **exacto**: penetración 0 y λ = reacciones (98.1 N en cada esquina con solo peso; 24.525 / 49.05 … en la viga). El **aumentado** (Simo y Laursen, 1992) usa una k moderada y corrige en cada vuelta: λ ← λ + k·(penetración). En la viga con k = 10¹⁰:
#hide
e_a = [1, 0.8058; 2, 0.6095; 3, 0.4671; 4, 0.2945; 5, 0.1168; 6, -0.0618; 7, -0.2406; 8, -0.4194; 9, -0.5982; 10, -0.7770; 11, -0.9559; 12, -1.1347; 13, -1.3135; 14, -1.4923; 15, -1.6711; 16, -1.8499; 17, -2.0288; 18, -2.2076; 19, -2.3864; 20, -2.5652; 21, -2.7440; 22, -2.9229; 23, -3.1017; 24, -3.2805; 25, -3.4593; 26, -3.6381; 27, -3.8169; 28, -3.9958; 29, -4.1746; 30, -4.3534] 'error [%] por vuelta, log₁₀
#show
#fplot(aumentado = e_a, [1 30])
#: De 6.4 % en la vuelta 1 a 0.0027 % en la 20: el resultado de Lagrange sin una k enorme.

## 12 · El objeto en 3D y su corte en 2D
### Bloque extruido, color = presión de contacto [kPa] con F = 200 N: e = 0.051 m < b/6, toca toda la cara (trapecio)
#: Arrastra para girar y pasa el cursor por los nudos de la cara de abajo:
#hide
X_a = [-0.1, 0, -0.03; -0.1, 0, 0; -0.1, 0.1, -0.03; -0.1, 0.1, 0; -0.05, 0, -0.03; -0.05, 0, 0; -0.05, 0.1, -0.03; -0.05, 0.1, 0; -0.001, 0, -0.03; -0.001, 0, 0; -0.001, 0.1, -0.03; -0.001, 0.1, 0; 0, 0, -0.03; 0, 0, 0; 0, 0.1, -0.03; 0, 0.1, 0; 0.05, 0, -0.03; 0.05, 0, 0; 0.05, 0.1, -0.03; 0.05, 0.1, 0; 0.1, 0, -0.03; 0.1, 0, 0; 0.1, 0.1, -0.03; 0.1, 0.1, 0; 0.15, 0, -0.03; 0.15, 0, 0; 0.15, 0.1, -0.03; 0.15, 0.1, 0; 0.2, 0, -0.03; 0.2, 0, 0; 0.2, 0.1, -0.03; 0.2, 0.1, 0; 0.25, 0, -0.03; 0.25, 0, 0; 0.25, 0.1, -0.03; 0.25, 0.1, 0; 0.3, 0, -0.03; 0.3, 0, 0; 0.3, 0.1, -0.03; 0.3, 0.1, 0; 0.35, 0, -0.03; 0.35, 0, 0; 0.35, 0.1, -0.03; 0.35, 0.1, 0; 0.4, 0, -0.03; 0.4, 0, 0; 0.4, 0.1, -0.03; 0.4, 0.1, 0; 0.401, 0, -0.03; 0.401, 0, 0; 0.401, 0.1, -0.03; 0.401, 0.1, 0; 0.45, 0, -0.03; 0.45, 0, 0; 0.45, 0.1, -0.03; 0.45, 0.1, 0; 0.5, 0, -0.03; 0.5, 0, 0; 0.5, 0.1, -0.03; 0.5, 0.1, 0; 0, 0, 0; 0, 0, 0.1; 0, 0.1, 0; 0, 0.1, 0.1; 0.05, 0, 0; 0.05, 0, 0.1; 0.05, 0.1, 0; 0.05, 0.1, 0.1; 0.1, 0, 0; 0.1, 0, 0.1; 0.1, 0.1, 0; 0.1, 0.1, 0.1; 0.15, 0, 0; 0.15, 0, 0.1; 0.15, 0.1, 0; 0.15, 0.1, 0.1; 0.2, 0, 0; 0.2, 0, 0.1; 0.2, 0.1, 0; 0.2, 0.1, 0.1; 0.25, 0, 0; 0.25, 0, 0.1; 0.25, 0.1, 0; 0.25, 0.1, 0.1; 0.3, 0, 0; 0.3, 0, 0.1; 0.3, 0.1, 0; 0.3, 0.1, 0.1; 0.35, 0, 0; 0.35, 0, 0.1; 0.35, 0.1, 0; 0.35, 0.1, 0.1; 0.4, 0, 0; 0.4, 0, 0.1; 0.4, 0.1, 0; 0.4, 0.1, 0.1] 'nudos: x largo, y fondo, z alto [m]
S_a = [2, 6, 8, 4; 1, 5, 6, 2; 6, 10, 12, 8; 5, 9, 10, 6; 10, 14, 16, 12; 9, 13, 14, 10; 14, 18, 20, 16; 13, 17, 18, 14; 18, 22, 24, 20; 17, 21, 22, 18; 22, 26, 28, 24; 21, 25, 26, 22; 26, 30, 32, 28; 25, 29, 30, 26; 30, 34, 36, 32; 29, 33, 34, 30; 34, 38, 40, 36; 33, 37, 38, 34; 38, 42, 44, 40; 37, 41, 42, 38; 42, 46, 48, 44; 41, 45, 46, 42; 46, 50, 52, 48; 45, 49, 50, 46; 50, 54, 56, 52; 49, 53, 54, 50; 54, 58, 60, 56; 53, 57, 58, 54; 61, 65, 66, 62; 63, 67, 68, 64; 62, 66, 68, 64; 61, 65, 67, 63; 65, 69, 70, 66; 67, 71, 72, 68; 66, 70, 72, 68; 65, 69, 71, 67; 69, 73, 74, 70; 71, 75, 76, 72; 70, 74, 76, 72; 69, 73, 75, 71; 73, 77, 78, 74; 75, 79, 80, 76; 74, 78, 80, 76; 73, 77, 79, 75; 77, 81, 82, 78; 79, 83, 84, 80; 78, 82, 84, 80; 77, 81, 83, 79; 81, 85, 86, 82; 83, 87, 88, 84; 82, 86, 88, 84; 81, 85, 87, 83; 85, 89, 90, 86; 87, 91, 92, 88; 86, 90, 92, 88; 85, 89, 91, 87; 89, 93, 94, 90; 91, 95, 96, 92; 90, 94, 96, 92; 89, 93, 95, 91; 61, 63, 64, 62; 93, 95, 96, 94] 'caras
B_a = [1, 2] 'una arista (el visor pide barras)
p_a = [0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 1.155; 1.155; 1.155; 1.155; 2.0925; 2.0925; 2.0925; 2.0925; 3.03; 3.03; 3.03; 3.03; 3.9675; 3.9675; 3.9675; 3.9675; 4.905; 4.905; 4.905; 4.905; 5.8425; 5.8425; 5.8425; 5.8425; 6.78; 6.78; 6.78; 6.78; 7.7175; 7.7175; 7.7175; 7.7175; 8.655; 8.655; 8.655; 8.655; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 1.155; 1.155; 1.155; 1.155; 2.0925; 2.0925; 2.0925; 2.0925; 3.03; 3.03; 3.03; 3.03; 3.9675; 3.9675; 3.9675; 3.9675; 4.905; 4.905; 4.905; 4.905; 5.8425; 5.8425; 5.8425; 5.8425; 6.78; 6.78; 6.78; 6.78; 7.7175; 7.7175; 7.7175; 7.7175; 8.655; 8.655; 8.655; 8.655] 'presión de contacto por nudo [kPa]
q_a = [0, 0]
#show
#modelo3d(X_a, S_a, B_a, p_a, q_a)
### Bloque extruido, color = presión de contacto [kPa] con F = 392.4 N: e = 0.1 m > b/6, se levanta la parte de atrás (Signorini)
#: Arrastra para girar y pasa el cursor por los nudos de la cara de abajo:
#hide
X_b = [-0.1, 0, -0.03; -0.1, 0, 0; -0.1, 0.1, -0.03; -0.1, 0.1, 0; -0.05, 0, -0.03; -0.05, 0, 0; -0.05, 0.1, -0.03; -0.05, 0.1, 0; -0.001, 0, -0.03; -0.001, 0, 0; -0.001, 0.1, -0.03; -0.001, 0.1, 0; 0, 0, -0.03; 0, 0, 0; 0, 0.1, -0.03; 0, 0.1, 0; 0.05, 0, -0.03; 0.05, 0, 0; 0.05, 0.1, -0.03; 0.05, 0.1, 0; 0.1, 0, -0.03; 0.1, 0, 0; 0.1, 0.1, -0.03; 0.1, 0.1, 0; 0.15, 0, -0.03; 0.15, 0, 0; 0.15, 0.1, -0.03; 0.15, 0.1, 0; 0.2, 0, -0.03; 0.2, 0, 0; 0.2, 0.1, -0.03; 0.2, 0.1, 0; 0.25, 0, -0.03; 0.25, 0, 0; 0.25, 0.1, -0.03; 0.25, 0.1, 0; 0.3, 0, -0.03; 0.3, 0, 0; 0.3, 0.1, -0.03; 0.3, 0.1, 0; 0.35, 0, -0.03; 0.35, 0, 0; 0.35, 0.1, -0.03; 0.35, 0.1, 0; 0.4, 0, -0.03; 0.4, 0, 0; 0.4, 0.1, -0.03; 0.4, 0.1, 0; 0.401, 0, -0.03; 0.401, 0, 0; 0.401, 0.1, -0.03; 0.401, 0.1, 0; 0.45, 0, -0.03; 0.45, 0, 0; 0.45, 0.1, -0.03; 0.45, 0.1, 0; 0.5, 0, -0.03; 0.5, 0, 0; 0.5, 0.1, -0.03; 0.5, 0.1, 0; 0, 0, 0; 0, 0, 0.1; 0, 0.1, 0; 0, 0.1, 0.1; 0.05, 0, 0; 0.05, 0, 0.1; 0.05, 0.1, 0; 0.05, 0.1, 0.1; 0.1, 0, 0; 0.1, 0, 0.1; 0.1, 0.1, 0; 0.1, 0.1, 0.1; 0.15, 0, 0; 0.15, 0, 0.1; 0.15, 0.1, 0; 0.15, 0.1, 0.1; 0.2, 0, 0; 0.2, 0, 0.1; 0.2, 0.1, 0; 0.2, 0.1, 0.1; 0.25, 0, 0; 0.25, 0, 0.1; 0.25, 0.1, 0; 0.25, 0.1, 0.1; 0.3, 0, 0; 0.3, 0, 0.1; 0.3, 0.1, 0; 0.3, 0.1, 0.1; 0.35, 0, 0; 0.35, 0, 0.1; 0.35, 0.1, 0; 0.35, 0.1, 0.1; 0.4, 0, 0; 0.4, 0, 0.1; 0.4, 0.1, 0; 0.4, 0.1, 0.1] 'nudos: x largo, y fondo, z alto [m]
S_b = [2, 6, 8, 4; 1, 5, 6, 2; 6, 10, 12, 8; 5, 9, 10, 6; 10, 14, 16, 12; 9, 13, 14, 10; 14, 18, 20, 16; 13, 17, 18, 14; 18, 22, 24, 20; 17, 21, 22, 18; 22, 26, 28, 24; 21, 25, 26, 22; 26, 30, 32, 28; 25, 29, 30, 26; 30, 34, 36, 32; 29, 33, 34, 30; 34, 38, 40, 36; 33, 37, 38, 34; 38, 42, 44, 40; 37, 41, 42, 38; 42, 46, 48, 44; 41, 45, 46, 42; 46, 50, 52, 48; 45, 49, 50, 46; 50, 54, 56, 52; 49, 53, 54, 50; 54, 58, 60, 56; 53, 57, 58, 54; 61, 65, 66, 62; 63, 67, 68, 64; 62, 66, 68, 64; 61, 65, 67, 63; 65, 69, 70, 66; 67, 71, 72, 68; 66, 70, 72, 68; 65, 69, 71, 67; 69, 73, 74, 70; 71, 75, 76, 72; 70, 74, 76, 72; 69, 73, 75, 71; 73, 77, 78, 74; 75, 79, 80, 76; 74, 78, 80, 76; 73, 77, 79, 75; 77, 81, 82, 78; 79, 83, 84, 80; 78, 82, 84, 80; 77, 81, 83, 79; 81, 85, 86, 82; 83, 87, 88, 84; 82, 86, 88, 84; 81, 85, 87, 83; 85, 89, 90, 86; 87, 91, 92, 88; 86, 90, 92, 88; 85, 89, 91, 87; 89, 93, 94, 90; 91, 95, 96, 92; 90, 94, 96, 92; 89, 93, 95, 91; 61, 63, 64, 62; 93, 95, 96, 94] 'caras
B_b = [1, 2] 'una arista (el visor pide barras)
p_b = [0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 2.18; 2.18; 2.18; 2.18; 4.36; 4.36; 4.36; 4.36; 6.54; 6.54; 6.54; 6.54; 8.72; 8.72; 8.72; 8.72; 10.9; 10.9; 10.9; 10.9; 13.08; 13.08; 13.08; 13.08; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 2.18; 2.18; 2.18; 2.18; 4.36; 4.36; 4.36; 4.36; 6.54; 6.54; 6.54; 6.54; 8.72; 8.72; 8.72; 8.72; 10.9; 10.9; 10.9; 10.9; 13.08; 13.08; 13.08; 13.08] 'presión de contacto por nudo [kPa]
q_b = [0, 0]
#show
#modelo3d(X_b, S_b, B_b, p_b, q_b)
### Corte longitudinal (plano x–z), color = hundimiento del bloque en el lecho de resortes [mm] (k = 10⁸ N/m³), F = 392.4 N
#: El bloque es rígido: se hunde y gira como un todo, v(x) = −p(x)/k donde toca. Atrás (x < 0.1 m) v sale positivo: se levanta, hay aire y p = 0 (Signorini):
#map(-0.436000*(x - 0.1) + 0*y, [0 0.4], [0 0.1])

## 13 · Los cuatro métodos, el mismo resultado
#tabla("método","desliza μ 0.5 [N]:1","vuelca μ 5 [N]:1","penetración con peso")({"a mano (estática)", "nudo a nudo (conjunto activo)", "penalidad k = 10⁸ N/m", "Lagrange"}; {98.1, 98.1, 98.1, 98.1}; {784.8, 784.8, 784.8, 784.8}; {"—", "0 (restricción)", "0.98 μm = W/(2k)", "0 exacto"})
#: **Para recordar:** el contacto es estática con una condición más: el piso solo empuja. Nudo a nudo se busca qué toca; la penalidad lo aproxima con un resorte (y penetra); Lagrange lo impone exacto (y su λ es la reacción). El bloque lo confirma: 98.1 N desliza, 784.8 N vuelca.
#: **Fuentes (verificadas, ver branding/serie_abaqus/referencias/REFERENCIAS.md):** Lagrange (1788) Méchanique analitique · Coulomb (1785) Mém. math. phys. t. X, p. 161 · Hertz (1882) J. reine angew. Math. 92:156–171, doi 10.1515/crll.1882.92.156 · Signorini (1959) Rend. Mat. Appl. (5) 18:95–139 · Fichera (1964) Mem. Accad. Naz. Lincei (8) 7:91–140 · Turner, Clough, Martin, Topp (1956) J. Aeronaut. Sci. 23(9):805–823, doi 10.2514/8.3664 · Clough (1960) Proc. 2nd ASCE Conf. Electronic Computation, 345–378 · Wilson, Parsons (1970) IJNME 2(3):387–395, doi 10.1002/nme.1620020307 · Chan, Tuba (1971) Int. J. Mech. Sci. 13(7):615–625 y 627–639 · Francavilla, Zienkiewicz (1975) IJNME 9(4):913–924, doi 10.1002/nme.1620090410 · Hughes et al. (1976) CMAME 8(3):249–276, doi 10.1016/0045-7825(76)90018-9 · Hallquist, Goudreau, Benson (1985) CMAME 51:107–137, doi 10.1016/0045-7825(85)90030-1 · Kikuchi, Oden (1988) SIAM, doi 10.1137/1.9781611970845 · Simo, Laursen (1992) Comput. Struct. 42(1):97–116, doi 10.1016/0045-7949(92)90540-G · Puso, Laursen (2004) CMAME 193:601–629, doi 10.1016/j.cma.2003.10.010 · Popp, Gee, Wall (2009) IJNME 79(11):1354–1391, doi 10.1002/nme.2614.
