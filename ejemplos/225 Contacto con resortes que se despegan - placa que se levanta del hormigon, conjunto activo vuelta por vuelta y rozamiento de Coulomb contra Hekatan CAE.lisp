# Contacto con resortes que se despegan - la placa que se levanta del hormigón, el conjunto activo vuelta por vuelta y el rozamiento de Coulomb (pega o desliza), contra Hekatan CAE
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** Una placa de acero apoyada en hormigón solo puede **empujar** (compresión): si una parte quiere subir, se **despega** y ahí la fuerza es cero. Un resorte normal de K·u = F tira y empuja igual; el de contacto no.
#: **¿Qué quiero?** Saber qué resortes quedan **apretados** y cuáles **abiertos**, y con cuánta fuerza. Después, lo mismo hacia el costado: si la placa **pega** o **desliza** por rozamiento.
#: **¿Qué exijo?** Las tres condiciones del contacto en cada nudo (Karush-Kuhn-Tucker): hueco g ≥ 0, presión λ ≥ 0 y **g·λ = 0** (o está abierto sin fuerza, o está cerrado con fuerza; nunca las dos). Para el rozamiento: |t| ≤ μ·p.
#: **¿Qué sale?** Un algoritmo de **adivinar y corregir** (el conjunto activo): supongo cuáles tocan, resuelvo K·u = F como siempre, reviso las tres condiciones y corrijo. **¿Para qué?** Es lo que hace Hekatan CAE con la placa base y con el contacto de la hoja 224.

## 1 · El objeto: una placa sobre tres apoyos de hormigón
#: Placa muy rígida de 600 mm sobre 3 apoyos (resortes de rigidez k) en x = 0, b = 300 y 2b = 600 mm. La carga P está **cerca del borde izquierdo**, a e = 50 mm. Pasa el cursor por los apoyos:
#dibujo("Placa rígida sobre 3 resortes de contacto (solo compresión) con la carga P excéntrica", ud = mm, escala = auto, cotas = mm, alto = 70)
#  achurado(-60, -120, 720, 40, "concreto")
#  rect(0, 0, 600, 25, "gruesa")
#  achurado(0, 0, 600, 25, "acero")
#  polilinea([0, 12, -12, 12, -12, 0], [-80, -66, -52, -38, -24, 0], "azul")
#  polilinea([300, 312, 288, 312, 288, 300], [-80, -66, -52, -38, -24, 0], "azul")
#  polilinea([600, 612, 588, 612, 588, 600], [-80, -66, -52, -38, -24, 0], "azul")
#  flecha(50, 110, 50, 27, "rojo")
#  texto(72, 100, "P", 2.6, "c")
#  cota(0, 150, 50, 150, 0, "e = 50")
#  cota(0, -150, 300, -150, 0, "b = 300")
#  cota(300, -150, 600, -150, 0, "b = 300")
#  hover([0, 300, 600], [-40, -40, -40], "resorte {#1:0}: fuerza final = {#2:4}·P (Hekatan CAE)", [1, 2, 3], [0.8333, 0.1667, 0])
#fin

## 2 · En símbolos: dos incógnitas, el hundimiento w₀ y el giro θ
#: Como la placa es rígida, el hundimiento en x es w(x) = w₀ + θ·x (positivo hacia abajo). Cada resorte apretado empuja con k·w(xᵢ). Equilibrio de fuerzas y de momentos respecto de x = 0 con **los tres resortes activos**:
#: k·Σ(w₀ + θxᵢ) = P   y   k·Σ xᵢ(w₀ + θxᵢ) = P·e   →   la matriz de rigidez es k·[n, Σx; Σx, Σx²].
K_3 = k*[3, 3*b; 3*b, 5*b^2] 'rigidez con los 3 resortes activos (x = 0, b, 2b)
u_3 = Simplify{inv(k*[3, 3*b; 3*b, 5*b^2])*[P; P*e]} 'w₀ y θ con los 3 activos
f_3 = Simplify{k*[1, 0; 1, b; 1, 2*b]*inv(k*[3, 3*b; 3*b, 5*b^2])*[P; P*e]} 'fuerza en cada resorte, los 3 activos
#: **Lo que dice la fórmula:** f₃ = P/3 + P(e − b)/(2b). Es **negativa** (tira) si e < b/3: con la carga en el tercio de la izquierda el resorte de la derecha tendría que **jalar** la placa hacia abajo, y el hormigón no puede. Ahí falla el supuesto.
#: **Vuelta 2:** se saca el resorte 3 del conjunto activo y se resuelve de nuevo con 2 resortes (x = 0 y b):
f_2 = Simplify{k*[1, 0; 1, b]*inv(k*[2, b; b, b^2])*[P; P*e]} 'fuerza en los resortes 1 y 2 con el 3 abierto
#: El hundimiento en x = 2b sale de w₀ = f₁/k y θ = (f₂ − f₁)/(k·b), o sea w(2b) = (f₁ + 2(f₂ − f₁))/k:
w_2 = Simplify{(P*(b - e)/b + 2*(P*e/b - P*(b - e)/b))/k} 'hundimiento en x = 2b con el 3 abierto (negativo = sube)
#: f₁ = P(b − e)/b y f₂ = P·e/b: **la palanca** de toda la vida. Y w(2b) = −P(b − 3e)/(k·b): si e < b/3 es negativo, o sea el borde **sube**, el hueco es positivo y la fuerza es cero. Las tres condiciones se cumplen: **fin**.

## 3 · Con números: el conjunto activo vuelta por vuelta
Q_n = 100 'carga [kN]
a_n = 50 'excentricidad [mm]
L_n = 300 'separación de los apoyos [mm]
r_n = 100 'rigidez de cada apoyo [kN/mm]
#: **Vuelta 1** (supongo los 3 apretados):
F_1 = r_n*[1, 0; 1, L_n; 1, 2*L_n]*inv(r_n*[3, 3*L_n; 3*L_n, 5*L_n^2])*[Q_n; Q_n*a_n] 'fuerzas [kN]: la tercera es negativa → se abre
#: **Vuelta 2** (abro el 3):
F_2 = r_n*[1, 0; 1, L_n]*inv(r_n*[2, L_n; L_n, L_n^2])*[Q_n; Q_n*a_n] 'fuerzas en los resortes 1 y 2 [kN]
u_2 = inv(r_n*[2, L_n; L_n, L_n^2])*[Q_n; Q_n*a_n] 'w₀ [mm] y θ [rad]
w_3 = u_2(1) + 2*L_n*u_2(2) 'hundimiento del borde derecho [mm]: negativo = se levanta
#: Revisión: f₁ = 83.33 ≥ 0, f₂ = 16.67 ≥ 0 y el borde derecho **sube 0.5 mm** (hueco ≥ 0, fuerza 0). Nada cambia: el conjunto activo convergió en **2 vueltas**.

## 4 · Gráficas

### 4a · La fuerza de cada apoyo según dónde está la carga (2D)
#: El objeto es la misma placa del dibujo 1; ahora la carga P recorre la placa de e = 0 a e = 300 mm (la mitad izquierda; la otra es simétrica). Líneas = «todos activos» (lo que daría K·u = F sin revisar); puntos = conjunto activo. Pasa el cursor:
#hide
r_1 = [0, 1; 50, 0.8333; 100, 0.6667; 150, 0.5833; 200, 0.5; 250, 0.4167; 300, 0.3333] 'e [mm], f₁/P con el conjunto activo
r_3 = [0, 0; 50, 0; 100, 0; 150, 0.0833; 200, 0.1667; 250, 0.25; 300, 0.3333] 'e [mm], f₃/P con el conjunto activo
#show
#fplot(f1_todos = 1/3 - (x - 300)/600, f3_todos = 1/3 + (x - 300)/600, f1_real = r_1, f3_real = r_3, [0 300])
#: **Lo que se lee:** a la derecha de e = b/3 = 100 mm (el **tercio central**) los tres apoyos trabajan y las líneas son la respuesta. A la izquierda la recta de f₃ cruza el cero: «todos activos» pide tracción y el conjunto activo la corta en cero y le pasa la carga a los otros dos. Es la misma regla del tercio central de las zapatas.

## 5 · Rozamiento de Coulomb: pega o desliza

### 5a · El objeto
#: Un bloque apretado contra el hormigón con N = 10 kN; lo empujo de costado imponiendo un corrimiento u. El contacto tiene una rigidez tangencial k_t (la pequeña deformación antes de deslizar) y un coeficiente μ = 0.5:
#dibujo("Bloque apretado con N y empujado de costado: el rozamiento t se opone", ud = mm, escala = auto, alto = 55)
#  achurado(-80, -30, 160, 30, "concreto")
#  rect(-25, 0, 50, 40, "gruesa")
#  achurado(-25, 0, 50, 40, "acero")
#  flecha(0, 90, 0, 42, "rojo")
#  texto(8, 80, "N", 2.6, "c")
#  flecha(-80, 20, -27, 20, "rojo")
#  texto(-60, 28, "u", 2.6, "c")
#  flecha(20, -4, -20, -4, "azul")
#  texto(0, -12, "t ≤ μ·N", 2.4, "c")
#  hover([0], [0], "contacto: pega si |t| < μ·N = 5 kN, desliza si llega a 5 kN · (x = {#1:0}, y = {#2:0})", [0], [0])
#fin

### 5b · El algoritmo (retorno de Coulomb), en símbolos
#: Igual que la plasticidad de la hoja 226: (1) **prueba elástica** t_pr = k_t·(u − u_s), con u_s el deslizamiento acumulado; (2) **función de deslizamiento** Φ = |t_pr| − μ·p; (3) si Φ ≤ 0 **pega**: t = t_pr; si Φ > 0 **desliza**: t = μ·p·signo(t_pr) y el deslizamiento crece Δu_s = Φ/k_t.
d_s = Simplify{(c_t*(u - s) - mu*p)/c_t} 'deslizamiento nuevo cuando Φ > 0: Δu_s = Φ/k_t
t_r = Simplify{c_t*(u - (s + (c_t*(u - s) - mu*p)/c_t))} 'fuerza después del retorno: debe dar μ·p
#: Con números (k_t = 20 kN/mm, N = 10 kN): pega hasta u = μN/k_t; al volver atrás pega de nuevo desde el deslizamiento que quedó.
rt_n = 20 'rigidez tangencial [kN/mm]
cr_n = 0.5 'coeficiente de rozamiento
W_n = 10 'fuerza normal [kN]
u_d = cr_n*W_n/rt_n 'corrimiento en que empieza a deslizar [mm]
s_5 = 0.5 - cr_n*W_n/rt_n 'deslizamiento que queda tras llevarlo a u = 0.5 mm [mm]
t_v = rt_n*(0.3 - s_5) 'fuerza al volver a u = 0.3 mm: pega otra vez [kN]

### 5c · El cono de Coulomb (3D)
#: En el espacio (t₁, t₂, p) los estados posibles son el **interior del cono** |t| ≤ μ·p. Superficie 1 = el cono, p = |t|/μ; superficie 2 = el plano p = N = 10 kN. Su intersección es el círculo |t| = 5 kN: si el punto (t, N) llega al círculo, desliza. La cruz es el estado con u = 0.5 mm (t = 5, p = 10):
#surf(cono = sqrt(x^2 + y^2)/0.5, plano_N = 10, [-6 6], [-6 6], punto = [5 0 10])

### 5d · Carga y descarga (2D): Coulomb a mano contra Hekatan CAE
#: Ida: u de 0 a 0.5 mm; vuelta: de 0.5 a 0 mm. Línea = la regla a mano; puntos = Hekatan CAE (los de la vuelta pegan desde u_s = 0.25 mm):
#hide
c_ida = [0, 0; 0.1, 2; 0.25, 5; 0.4, 5; 0.5, 5] 'u [mm], t [kN] de Hekatan CAE a la ida
c_vta = [0.5, 5; 0.4, 3; 0.3, 1; 0.2, -1; 0, -5] 'u [mm], t [kN] de Hekatan CAE a la vuelta
#show
#fplot(mano_ida = min(20*x, 5), mano_vuelta = 20*(x - 0.25), CAE_ida = c_ida, CAE_vuelta = c_vta, [0 0.5])

## 6 · Lo mismo en Hekatan CAE
#: **Placa:** 3 elementos de cáscara MITC4 muy rígidos (E = 2·10⁸ MPa, 50 mm) apoyados en 6 resortes «solo compresión» (zeroLength ENT, k/2 por nudo), P = 100 kN en x = 50 mm, Newton completo: **3 vueltas** (la primera con los tres apretados, la segunda abre el 3, la tercera confirma).
#tabla("magnitud","a mano:4","Hekatan CAE:4")({"f₁ / P", "f₂ / P", "f₃ / P", "borde derecho [mm]"}; {0.8333, 0.1667, 0, -0.5}; {0.83333, 0.16667, 0, -0.50045})
#: (la placa de CAE no es infinitamente rígida: el borde sube 0.50045 en vez de 0.5, la flexión de la placa).
#: **Coulomb:** contacto nudo a nudo con penalización (K_n = 1000 kN/mm, k_t = 20 kN/mm, μ = 0.5) y retorno de Coulomb, verificado contra Abaqus en una prueba de un nudo. Pega con t = k_t·u hasta **5.0000 kN** en u = 0.25 mm, desliza a 5.0000 kN, y al volver a u = 0.3 mm vuelve a pegar con **1.0000 kN** (= 20·(0.3 − 0.25)). Igual que a mano en todos los puntos.
#: **Para recordar:** contacto = K·u = F + adivinar quién toca + revisar g ≥ 0, λ ≥ 0, g·λ = 0. Rozamiento = la misma idea que la plasticidad: prueba elástica, función límite y retorno.
#: **Fuentes:** P. Wriggers, *Computational Contact Mechanics*, Springer, 2006 (conjunto activo y retorno de Coulomb). J. C. Simo y T. J. R. Hughes, *Computational Inelasticity*, 1998 (algoritmos de retorno).
