# Contacto de Hertz - un rodillo apretado contra un plano: ancho de contacto a, presión máxima p₀, la elipse de presiones y lo mismo en Hekatan CAE
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** Un rodillo (cilindro) apoyado en un plano toca en **una línea**. Si lo aprieto con una fuerza P, el material se aplasta un poco y la línea se vuelve una **franja de ancho 2a**. Fuera de la franja los dos cuerpos no se tocan; dentro, se empujan con una presión p(x).
#: **¿Qué quiero?** Saber **cuánto mide a** y **cuál es la presión máxima p₀**, que es la que daña rodamientos, ruedas de grúa, rodillos de apoyo de puentes y engranajes.
#: **¿Qué exijo?** Tres cosas: (1) **equilibrio**: la suma de p(x) es P; (2) **compatibilidad**: dentro de la franja las dos superficies quedan pegadas (el hueco se cierra justo); (3) **solo compresión**: p ≥ 0 en la franja y hueco ≥ 0 fuera.
#: **¿Qué sale?** La solución de Hertz (1882): p(x) es **media elipse**, a crece con √P y p₀ también con √P (no con P). **¿Para qué?** Para comprobar a mano lo que hace el contacto de **Hekatan CAE∗* con elementos finitos (sección 5).

## 1 · El objeto
#: Rodillo de radio R, largo unitario (1 mm), apretado con P por milímetro de largo contra un plano rígido. **El dibujo no está a escala**: la franja de contacto real es 30 veces más chica que el radio. Pasa el cursor por la franja:
#dibujo("Rodillo de radio R apretado con P contra un plano rígido: franja de contacto de ancho 2a", ud = mm, escala = 1:0.6, alto = 90)
#  achurado(-60, -10, 120, 10, "acero denso")
#  circulo(0, 30, 30, "gruesa")
#  circulo(0, 30, 0.8, "relleno")
#  linea(0, 30, 21, 51, "fina")
#  texto(14, 44, "R", 2.6, "c")
#  flecha(0, 78, 0, 61, "rojo")
#  texto(5, 74, "P", 2.6, "c")
#  linea(-8, 0, 8, 0, "gruesa rojo")
#  polilinea([-8, -7, -5.6, -4, -2, 0, 2, 4, 5.6, 7, 8], [0, -3.9, -5.7, -6.9, -7.7, -8, -7.7, -6.9, -5.7, -3.9, 0], "rojo")
#  cota(-8, -14, 8, -14, 0, "2a")
#  texto(22, -5, "p(x): media elipse", 2.4, "c")
#  texto(-40, 14, "plano rígido", 2.4, "c")
#  hover([0], [-8], "p₀ = presión máxima, en el centro de la franja · (x = {#1:1}, y = {#2:1})", [0], [-8])
#  hover([8], [0], "borde de la franja (x = a): la presión llega a cero con tangente vertical · (x = {#1:1}, y = {#2:1})", [8], [0])
#  hover([-8], [0], "borde de la franja (x = −a) · (x = {#1:1}, y = {#2:1})", [-8], [0])
#  hover([0], [30], "centro del rodillo · (x = {#1:1}, y = {#2:1})", [0], [30])
#fin

## 2 · En símbolos: de la forma del rodillo a la fórmula de Hertz

### 2a · El hueco antes de apretar
#: Cerca del punto de contacto el borde del rodillo está a una altura h(x) = R − √(R² − x²) sobre el plano. Su segunda derivada es la **curvatura** del hueco:
h_2 = Simplify{Diff{Diff{R - sqrt(R^2 - x^2) @ x} @ x}} 'h″(x): curvatura del hueco entre el rodillo y el plano
#: En x = 0 vale R²/R³ = **1/R∗*. Como a ≪ R, dentro de la franja basta la parábola (Taylor de segundo orden): **h(x) ≈ x²/(2R)**. Comprobamos que la parábola tiene la misma curvatura:
h_p = Simplify{Diff{Diff{x^2/(2*R) @ x} @ x}} 'curvatura de la parábola x²/(2R): debe dar 1/R
#: **Dos rodillos** (o un rodillo sobre una pista curva): los dos huecos se suman, así que 1/R∗ = 1/R₁ + 1/R₂ (una pista cóncava resta). **Dos materiales**: el aplastamiento se reparte según la rigidez, 1/E∗ = (1 − ν₁²)/E₁ + (1 − ν₂²)/E₂. Un plano rígido es E₂ → ∞.

### 2b · Lo que exige el contacto
#: Si el rodillo baja δ (como cuerpo rígido), el hueco nuevo es h(x) − δ. Dentro de la franja el material tiene que **hundirse** u(x) para que el hueco sea exactamente cero:
#: **u(x) = δ − x²/(2R)**  para |x| ≤ a.
#: **¿Qué presión da ese hundimiento?** Para un semiplano elástico, la presión de media elipse p(x) = p₀·√(1 − x²/a²) hunde la superficie con una **parábola**: u(x) = constante − p₀·x²/(a·E∗) dentro de la franja (K. L. Johnson, *Contact Mechanics*, 1985, cap. 2 y 4). Es la única forma de presión que da una parábola y que llega a cero en los bordes sin tracción. Igualando el término en x² de las dos parábolas:
p_c = Simplify{a*E/(2*R)} 'p₀ que exige la compatibilidad: p₀/(a·E∗) = 1/(2R)
#: **Equilibrio:** la fuerza es el área de la media elipse de semiejes a y p₀, o sea π·a·p₀/2. Reemplazando la p₀ de la compatibilidad:
P_c = Simplify{pi*a*(a*E/(2*R))/2} 'P = π·a·p₀/2 con p₀ = a·E∗/(2R)
#: De P = π·a²·E∗/(4R) se despeja a. **Comprobamos** el despeje: metiendo a = √(4PR/(π·E∗)) en la fórmula de P debe volver P:
P_v = Simplify{pi*(sqrt(4*P*R/(pi*E)))^2*E/(4*R)} 'P con a = √(4PR/(π·E∗)): debe dar P
#: **Resultado (cilindro):**  a = √(4·P·R/(π·E∗))   ·   p₀ = 2P/(π·a) = √(P·E∗/(π·R)).
p_v = Simplify{(2*P/(pi*sqrt(4*P*R/(pi*E))))^2} 'p₀² con a = √(4PR/(π·E∗)): debe dar P·E∗/(π·R)
#: **La presión crece con √P:** duplicar la carga sube p₀ solo un 41 %, porque la franja también se ensancha.

### 2c · Esfera sobre plano (contacto en un círculo)
#: Mismo razonamiento en 3D: el hueco es r²/(2R), la presión es media **elipsoide** p₀·√(1 − r²/a²) y su volumen es (2/3)·π·a²·p₀. La compatibilidad da p₀ = 2·a·E∗/(π·R). Equilibrio:
P_e = Simplify{2*pi*a^2*(2*a*E/(pi*R))/3} 'P = (2/3)·π·a²·p₀ con p₀ = 2·a·E∗/(π·R)
#: De P = 4·a³·E∗/(3R) sale **a = ∛(3PR/(4E∗))** y **p₀ = 3P/(2·π·a²)**. En la esfera a crece con ∛P.

### 2d · Por qué la falla empieza DEBAJO de la superficie
#: Bajo el centro de la franja (eje z hacia adentro) las tensiones del cilindro son (McEwen 1949, en Johnson cap. 4): σ_z = −p₀·a/√(a² + z²) y σ_x = −(p₀/a)·((a² + 2z²)/√(a² + z²) − 2z). El cortante máximo τ = (σ_x − σ_z)/2 tiene su pico a **z = 0.786·a** y vale **0.300·p₀**: ahí nace la fatiga de rodadura (el «pitting»).
#: Restando, τ/p₀ = z − z²/√(1 + z²) (con a = 1). Su derivada:
t_z = Simplify{Diff{z - z^2/sqrt(1 + z^2) @ z}} 'dτ/dz con a = 1
#: Ordenando queda dτ/dz = 1 − z·(z² + 2)/(1 + z²)^(3/2). Lo evaluamos en z = 0.786 (debe dar casi cero) y el valor de τ ahí:
z_pk = 0.786 'profundidad del pico, en unidades de a
d_pk = 1 - z_pk*(z_pk^2 + 2)/(1 + z_pk^2)^1.5 'dτ/dz en z = 0.786a: casi cero, es el máximo
t_pk = z_pk - z_pk^2/sqrt(1 + z_pk^2) 'τ/p₀ en el pico: 0.300

## 3 · Con números: rodillo de poliuretano duro sobre una placa de acero
E_rod = 1000 'módulo del rodillo [MPa]
nu_rod = 0.3 'Poisson del rodillo
R_rod = 50 'radio del rodillo [mm]
P_lin = 50 'carga por milímetro de largo [N/mm]
E_con = E_rod/(1 - nu_rod^2) 'módulo de contacto E∗ (la placa de acero se toma rígida) [MPa]
a_H = sqrt(4*P_lin*R_rod/(pi*E_con)) 'semiancho de la franja de contacto a [mm]
p_H = 2*P_lin/(pi*a_H) 'presión máxima p₀ [MPa]
p_m = P_lin/(2*a_H) 'presión media P/(2a) [MPa]
r_pm = p_H/p_m 'p₀ / presión media: siempre 4/π = 1.27 en el cilindro
d_t = 0.786*a_H 'profundidad del cortante máximo [mm]
t_H = 0.300*p_H 'cortante máximo debajo de la superficie [MPa]
#: **Resultado:** la franja mide 2a = **3.40 mm** para un rodillo de 100 mm de diámetro, y la presión máxima es **18.70 MPa**, 27 % más que el promedio. El cortante máximo, **5.61 MPa**, está 1.34 mm por debajo de la superficie.
#: **Esfera** del mismo material y radio, con P = 100 N sobre el plano:
a_E = (3*100*R_rod/(4*E_con))^(1/3) 'radio del círculo de contacto de la esfera [mm]
p_E = 3*100/(2*pi*a_E^2) 'presión máxima en la esfera [MPa]

## 4 · Gráficas: primero la 3D, después el corte 2D

### 4a · La presión sobre la franja del rodillo (3D)
#: El objeto: la franja de contacto vista desde abajo, x = ancho (mm), y = largo del rodillo (mm), z = presión (MPa). Es un **túnel de sección elíptica** a lo largo del rodillo. Gira y pasa el cursor:
#surf(18.7027*sqrt(max(0, 1 - x^2/1.7019^2)), [-2.5 2.5], [0 10])
#: **La esfera** (3D): la presión es una **cúpula** (media elipsoide) sobre el círculo de contacto de radio a = 1.506 mm:
#surf(21.0649*sqrt(max(0, 1 - (x^2 + y^2)/1.5055^2)), [-2 2], [-2 2])

### 4b · Corte 2D: Hertz contra Hekatan CAE
#: Primero el objeto del modelo de elementos finitos: medio rodillo (por simetría), malla de hexaedros que se afina hacia la franja (0.05 mm), apoyado en el plano rígido con **contacto duro sin rozamiento**:
#dibujo("Modelo de Hekatan CAE: medio rodillo con malla fina en la franja, simetría en x = 0 y presión arriba", ud = mm, escala = 1:0.4, alto = 90)
#  achurado(-5, -4, 40, 4, "acero denso")
#  polilinea([0, 5, 10, 15, 20, 25], [0, 0.25, 1.0, 2.3, 4.2, 6.7], "gruesa")
#  linea(25, 6.7, 25, 50, "gruesa")
#  linea(0, 50, 25, 50, "gruesa")
#  linea(0, 0, 0, 50, "trazos")
#  linea(0, 2, 6, 2.36, "fina")
#  linea(0, 4, 8, 4.6, "fina")
#  linea(2, 0.04, 2, 50, "fina")
#  linea(4, 0.16, 4, 50, "fina")
#  linea(7, 0.49, 7, 50, "fina")
#  linea(12, 1.45, 12, 50, "fina")
#  linea(18, 3.3, 18, 50, "fina")
#  carga(0, 51, 25, 51, 3, 3, "P/2", "rojo", n = 8)
#  texto(-3, 25, "simetría", 2.4, "c")
#  cota(0, -7, 25, -7, 0, "25 mm")
#  cota(28, 6.7, 28, 50, 0, "≈ 50 mm")
#  hover([0], [0], "nudo del centro: el primero que toca · (x = {#1:1} mm, z = {#2:1} mm)", [0], [0])
#  hover([1.7], [0.03], "borde de la franja: a ≈ 1.70 mm (34 elementos de 0.05 mm dentro) · (x = {#1:1} mm, z = {#2:2} mm)", [1.7], [0.03])
#fin
#: **2D:** presión p(x) de Hertz (curva) y la de Hekatan CAE (puntos: la fuerza de contacto de cada nudo dividida por su ancho tributario). Pasa el cursor:
#hide
p_CAE = [0, 18.7197; 0.1, 18.6873; 0.2, 18.5899; 0.3, 18.4264; 0.4, 18.1949; 0.5, 17.8929; 0.6, 17.5167; 0.7, 17.0613; 0.8, 16.5202; 0.9, 15.8846; 1.0, 15.1425; 1.1, 14.2774; 1.2, 13.265; 1.3, 12.0683; 1.4, 10.6249; 1.5, 8.8147; 1.6, 6.3404; 1.7, 1.0167; 1.8, 0] 'x [mm], presión de contacto de Hekatan CAE [MPa]
#show
#fplot(Hertz = 18.7027*sqrt(max(0, 1 - x^2/1.7019^2)), CAE = p_CAE, [0 2.2])
#: **Debajo de la superficie** (2D): σ_z, σ_x y el cortante τ (en unidades de p₀) contra la profundidad z/a. El pico de τ en z = 0.786a es el lugar de la fatiga:
#fplot(sigma_z = -1/sqrt(1 + x^2), sigma_x = -((1 + 2*x^2)/sqrt(1 + x^2) - 2*x), tau = x - x^2/sqrt(1 + x^2), [0 3])

## 5 · Lo mismo en Hekatan CAE
#: **Modelo:** medio rodillo en deformación plana (hexaedros de 8 nudos con 2×2×2 puntos de Gauss, una capa de 1 mm con u_y = 0), 3 870 elementos, malla de 0.05 mm en la franja; el plano es rígido; **contacto duro sin rozamiento** por multiplicadores de Lagrange con **conjunto activo** (el mismo algoritmo de la hoja 225): arranca tocando solo el nudo del centro y en 9 vueltas queda 1 → 72 → 64 → 52 → 44 → 39 → 37 → 36 → 35 → 35 nudos en contacto.
#tabla("magnitud","Hertz a mano:4","Hekatan CAE:4","diferencia %:2")({"p₀ [MPa]", "a [mm]", "suma de fuerzas P/2 [N]"}; {18.7027, 1.7019, 25}; {18.7197, 1.7005, 25}; {0.09, -0.08, 0})
#: **Lo que se lee:** la presión de Hekatan CAE cae sobre la media elipse de Hertz en toda la franja (0.1 % en el centro); el último nudo en contacto está en x = 1.70 mm y el primero abierto en 1.75 mm, justo donde Hertz pone a = 1.7019. La pequeña diferencia es que el modelo es un cuerpo de 25 × 50 mm y Hertz supone un semiplano infinito. El a de CAE sale de ajustar la elipse a las presiones de los nudos en contacto.
#: **Para recordar:** p₀ = √(P·E∗/(π·R)), a = √(4PR/(π·E∗)); la presión crece con la raíz de la carga y el peligro está a 0.79·a bajo la superficie.
#: **Fuentes:** H. Hertz, *Über die Berührung fester elastischer Körper*, 1882. K. L. Johnson, *Contact Mechanics*, Cambridge, 1985 (cap. 4: Hertz; tensiones bajo el cilindro de McEwen, 1949).
