# Funciones de forma simbólicas: se deducen una vez y después solo se reemplazan números
#: **Idea.** El cálculo simbólico no sirve solo «para fórmulas bonitas». Si las funciones de forma, la matriz B y la rigidez k se deducen **con letras** y se simplifican, sale una **fórmula lista del resultado**. Para cualquier caso nuevo (otro E, A, L, P) no se vuelve a integrar ni a resolver nada: los números solo se **reemplazan** en la fórmula.
#: **Por qué le importa al ingeniero.** Un programa numérico común, en cada elemento y en cada caso, vuelve a calcular la integral con puntos de Gauss y a resolver el sistema. El camino simbólico hace ese trabajo **una sola vez**; después el cálculo es una línea de reemplazo que se puede revisar a mano.

## 1 · El objeto: una barra de un elemento cuadrático
#dibujo("Barra de longitud L = 2 m, empotrada a la izquierda, con fuerza axial P en el extremo derecho; un elemento de tres nudos: 1 (x = 0), 2 (x = L/2), 3 (x = L)", ud = m, escala = auto, cotas = m, alto = 130)
#  achurado(-0.3, -0.5, 0.3, 1.0, "suelo")
#  linea(0, -0.5, 0, 0.5, "gruesa")
#  rect(0, -0.12, 2, 0.24, "gruesa")
#  circulo(0, 0, 0.06)
#  circulo(1, 0, 0.06)
#  circulo(2, 0, 0.06)
#  texto(0.1, 0.3, "1", 3, "c")
#  texto(1, 0.3, "2", 3, "c")
#  texto(2, 0.3, "3", 3, "c")
#  flecha(2.05, 0, 2.7, 0, "gruesa rojo")
#  texto(2.45, 0.25, "P", 3, "c")
#  cota(0, -0.8, 2, -0.8, -0.2, "L = 2.00 m")
#fin
#: El nudo 1 está fijo (u₁ = 0) y la fuerza P actúa en el nudo 3. Dentro del elemento, el desplazamiento u(x) sale de los tres valores de los nudos a través de las **funciones de forma**.

## 2 · Funciones de forma (Lagrange): las deduce el motor
#: Usamos la coordenada natural ξ de −1 a +1 (nudos en ξ = −1, 0, +1). La función de forma del nudo i vale 1 en su nudo y 0 en los demás:
N_1 = Expand{(xi - 0)*(xi - 1)/((-1 - 0)*(-1 - 1))} @@(nudo 1, ξ = −1)
N_2 = Expand{(xi + 1)*(xi - 1)/((0 + 1)*(0 - 1))} @@(nudo 2, ξ = 0)
N_3 = Expand{(xi + 1)*(xi - 0)/((1 + 1)*(1 - 0))} @@(nudo 3, ξ = +1)
sumN = Simplify{xi*(xi - 1)/2 + (1 - xi^2) + xi*(xi + 1)/2} @@(suman 1: el movimiento rígido se transmite exacto)

## 3 · La matriz B y la rigidez: también con letras
#: La deformación es ε = du/dx. Como x = (1 + ξ)·L/2, entonces d/dx = (2/L)·d/dξ. Las derivadas de las funciones de forma respecto a ξ son ξ − ½, −2ξ, ξ + ½:
B = Simplify{[xi - 1/2, -2*xi, xi + 1/2]*(2/L)} @@(B = dN/dx, escrita como columna 3×1)
#: B está escrita como columna, así que la rigidez es k = ∫ B·E·A·Bᵀ dx. Al pasar a ξ, dx = (L/2)·dξ. El motor saca la integral **exacta**, sin puntos de Gauss:
k = Simplify{Integral{E*A*(L/2)*B*transpose(B) @ xi = -1 : 1}} @@(k = EA/(3L)·[7 −8 1; −8 16 −8; 1 −8 7])
#: Es una **fórmula**, no un montón de números: se ve que la rigidez crece con EA y baja con L.

## 4 · La solución también con letras
#: El nudo 1 está fijo, así que se tachan la primera fila y la primera columna. Queda un sistema 2×2 para u₂ y u₃:
K_r = Simplify{E*A/(3*L)*[16, -8; -8, 7]} @@(rigidez sin el nudo fijo)
u_r = Simplify{inv(E*A/(3*L)*[16, -8; -8, 7])*[0; P]} @@([u₂; u₃] = [PL/(2EA); PL/(EA)])
#: Sale **u₃ = P·L/(E·A)**, la respuesta exacta de resistencia de materiales. El elemento cuadrático la da exacta, y lo vemos **con letras**, no porque coincidan unos números.

## 5 · Números: solo reemplazar
#: Ahora una barra concreta: acero E = 200 GPa, área A = 10 cm², longitud L = 2 m, fuerza P = 50 kN. No se integra ni se resuelve nada: se **reemplaza** en las fórmulas del punto 4:
E = 200000000'kN/m^2' @@(módulo de elasticidad: 200 GPa)
A = 0.001'm^2' @@(área: 10 cm²)
L = 2'm' @@(longitud)
P = 50'kN' @@(fuerza axial)
u_3 = P*L/(E*A) @@(desplazamiento del extremo: PL/(EA))
u_3 ='mm @@(lo mismo en milímetros)
u_2 = P*L/(2*E*A) @@(desplazamiento del centro: PL/(2EA))
u_2 ='mm @@(lo mismo en milímetros)
sigma = P/A @@(esfuerzo en la barra)
sigma ='MPa @@(lo mismo en megapascales)
#: **Comprobación a mano.** u₃ = 50·2/(2·10⁸·0,001) = 100/200 000 = 0,0005 m = **0,5 mm**; σ = 50/0,001 = 50 000 kN/m² = **50 MPa**.
#: Otro caso (por ejemplo L = 4 m o P = 80 kN) es otra vez un solo reemplazo en la misma fórmula. Un programa numérico volvería a armar k, a integrar con Gauss y a resolver el sistema.

## 6 · Gráficas: funciones de forma (2D) y el resultado como superficie (3D)
#: Las tres funciones de forma del elemento: cada una vale 1 en su nudo y 0 en los otros dos:
#fplot(N1 = xi*(xi - 1)/2, N2 = 1 - xi^2, N3 = xi*(xi + 1)/2, [-1 1])
#: La fórmula u₃ = P·L/(E·A) da de una vez toda la **superficie** de resultados: en un eje la longitud L (1…6 m), en el otro la fuerza P (0…100 kN), y la altura es el desplazamiento del extremo en mm (EA = 200 000 kN). Cada punto es un reemplazo, sin calcular de nuevo:
#surf(y*x/200000*1000, [1 6], [0 100])

## 7 · Resumen
#: La deducción simbólica no es «un juguete para fórmulas». Da la **fórmula cerrada del resultado**: k = EA/(3L)·[…], u₃ = PL/(EA). Después, cualquier cálculo numérico es un reemplazo que se ve y se puede revisar a mano, no una caja negra con puntos de Gauss. El mismo camino sirve para vigas, placas y cáscaras: se deduce una vez y después van los números.
