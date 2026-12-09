# Formulación fuerte y débil, deducida paso a paso desde el paper ITW (1990) - de div σ + f = 0 a K = ∫BᵀDB t dA, la barra, la membrana Q4 y el giro de taladro (drilling)

## 0 · De dónde se parte
#: **¿Qué sé?** El paper de **Ibrahimbegovic, Taylor y Wilson (1990)**, «A robust quadrilateral membrane finite element with drilling degrees of freedom», IJNME 30:445-457, sección 2 (págs. 446-448), escribe el problema en **4 ecuaciones** y luego como **2 energías** (M y D). Nunca lo deducimos: aquí se hace paso a paso.
#: **Dos palabras que se usan todo el rato:** **forma fuerte** = el equilibrio EXACTO en cada punto (una ecuación diferencial). **Forma débil** = el MISMO equilibrio pero en promedio: trabajo interno = trabajo externo para cualquier desplazamiento imaginario δu. Si aprendiste elementos finitos con el **Rectangular Slab FEA** de Calcpad, la K = ∫BᵀDB dA, las funciones de forma y los puntos de Gauss que usaste salen de la forma débil: eso es lo que se ve aquí.
#: **¿Qué quiero?** Entender **qué dice cada ecuación**, cómo se pasa de la forma **fuerte** (ecuación diferencial, vale en cada punto) a la forma **débil** (integral, vale «en promedio» contra cualquier desplazamiento virtual), y por qué de la débil sale directamente la **matriz de rigidez K**.
#: **¿Qué exijo?** Elástico lineal, pequeñas deformaciones, tensión plana (membrana), material isótropo. Las ecuaciones con número (1)…(39) son del paper; lo que no está en el paper (barra 1D, teorema de la divergencia, energía potencial) viene de libros estándar (Hughes 1987, Zienkiewicz-Taylor) y se marca así.
#: **¿Qué sale?** La cadena **fuerte → × δu → ∫ → por partes → débil → elementos finitos → K**, primero en una **barra** (EA·u″ + q = 0 → K = EA/L·[1, −1; −1, 1]) y luego en la **membrana Q4** (K = ∫BᵀDB t dA, comprobada a 4 decimales contra el script `ibrahimbegovic_membrane.py`), y qué agrega el ITW: el giro independiente ψ y el término γ·(skew∇u − ψ)².

## 1 · El objeto: una membrana delgada (placa cargada en su plano) y una barra
#: La membrana es una **placa delgada** de espesor t que solo trabaja **en su plano** (como un muro o una viga de gran peralte). Cada nudo tiene u, v y, en el ITW, un **giro de taladro ψ** (alrededor del eje perpendicular a la placa). Pasa el cursor por las esquinas:
#dibujo("Membrana Q4 de 1.2 × 1.2 m, t = 0.1 m: empotrada a la izquierda, carga P = 100 kN vertical a la derecha; en cada nudo u, v y el giro de taladro ψ", ud = m, escala = auto, cotas = m, alto = 110)
#  empotramiento(0, 0, 0, 1.2, 1)
#  poligono([0, 1.2, 1.2, 0], [0, 0, 1.2, 1.2], "relleno")
#  rect(0, 0, 1.2, 1.2, "gruesa")
#  flecha(1.2, 1.55, 1.2, 1.22, "rojo")
#  flecha(1.2, 0.33, 1.2, 0.02, "rojo")
#  texto(1.32, 1.45, "P/2", 2.4, "i")
#  texto(1.32, 0.25, "P/2", 2.4, "i")
#  flecha(0.6, 0.6, 0.85, 0.6, "azul")
#  flecha(0.6, 0.6, 0.6, 0.85, "azul")
#  texto(0.9, 0.55, "u", 2.4, "i")
#  texto(0.55, 0.92, "v", 2.4, "i")
#  arco(1.2, 0, 0.1, 0, 270)
#  arco(1.2, 1.2, 0.1, 0, 270)
#  arco(0, 1.2, 0.1, 0, 270)
#  arco(0, 0, 0.1, 0, 270)
#  texto(1.38, -0.08, "ψ₂", 2.4, "i")
#  texto(1.38, 1.12, "ψ₃", 2.4, "i")
#  texto(0.05, -0.12, "1", 2.2, "i")
#  texto(1.12, -0.12, "2", 2.2, "i")
#  texto(1.12, 1.3, "3", 2.2, "i")
#  texto(0.05, 1.3, "4", 2.2, "i")
#  cota(0, -0.3, 1.2, -0.3, 0, "a = 1.2")
#  cota(1.65, 0, 1.65, 1.2, 0, "b = 1.2")
#  hover([0, 1.2, 1.2, 0], [0, 0, 1.2, 1.2], "nudo en ({#1:1}, {#2:1}) m · GDL: u, v, ψ", [0, 1.2, 1.2, 0], [0, 0, 1.2, 1.2])
#fin
#: La **barra** es el mismo problema en 1D: un trozo dx con la fuerza axial N a la izquierda, N + dN a la derecha y la carga q·dx repartida:
#dibujo("Trozo dx de la barra: N, N + dN y la carga q·dx", ud = m, escala = auto, cotas = m, alto = 70)
#  empotramiento(0, -0.15, 0, 0.15, 1)
#  rect(0, -0.05, 2, 0.1, "gruesa")
#  rect(0.9, -0.05, 0.25, 0.1, "rojo")
#  flecha(0.9, 0, 0.65, 0, "azul")
#  flecha(1.15, 0, 1.45, 0, "azul")
#  texto(0.62, 0.1, "N", 2.4, "c")
#  texto(1.5, 0.1, "N + dN", 2.4, "c")
#  carga(0, 0.05, 2, 0.05, 0.12, 0.12, "q", "verde", n = 9, sentido = 1)
#  cota(0.9, -0.2, 1.15, -0.2, 0, "dx")
#  cota(0, -0.35, 2, -0.35, 0, "L = 2")
#  hover([0.9, 1.15], [0, 0], "cara en x = {#1:2} m", [0.9, 1.15], [0, 0])
#fin

## 2 · La forma FUERTE del ITW: ecuaciones (1) a (4), una por una
#: El paper (pág. 446) dice: para todo punto x de la región Ω,
#: **(1) div σ + f = 0** (equilibrio de fuerzas) · **(2) skew σ = 0** (simetría de la tensión) · **(3) ψ = skew ∇u** (definición del giro) · **(4) symm σ = C·symm ∇u** (constitutiva).
#: Con la descomposición (5)-(7): σ = symm σ + skew σ, symm σ = ½(σ + σᵀ), skew σ = ½(σ − σᵀ). Es lo mismo que partir cualquier número en «par + impar».

### 2a · Ecuación (1): equilibrio de un trozo dx·dy (de dónde sale la divergencia)
#: En la dirección x, sobre el trozo actúan σ_xx en las caras izquierda/derecha y σ_yx abajo/arriba. Sumando fuerzas y dividiendo por dx·dy (lo mismo que N′ + q = 0 en la barra):
#: **∂σ_xx/∂x + ∂σ_yx/∂y + f_x = 0** y **∂σ_xy/∂x + ∂σ_yy/∂y + f_y = 0**. Eso es **div σ + f = 0**: «lo que cambia la tensión de una cara a la otra lo paga la carga».
#: **Prueba simbólica** con un campo de tensiones de una viga (σ_xx = −M·y/I con M = P·x, σ_xy = cortante parabólico, sin carga de volumen):
sxx = -P*x*y/I_z @@(σ_xx = −P·x·y/I)
sxy = -P*(b^2/4 - y^2)/(2*I_z) @@(σ_xy = −P(b²/4 − y²)/(2I))
eqx = Simplify{Diff{-P*x*y/I_z @ x} + Diff{-P*(b^2/4 - y^2)/(2*I_z) @ y}} @@(∂σ_xx/∂x + ∂σ_yx/∂y: debe dar 0)
#: Da **0**: ese campo de la teoría de vigas cumple el equilibrio (1) punto a punto (con f = 0).

### 2b · Ecuación (2): skew σ = 0, el equilibrio de MOMENTOS
#: Tomando momentos del trozo dx·dy respecto de su centro: σ_xy·dy·dx − σ_yx·dx·dy = 0 → **σ_xy = σ_yx**. Eso dice skew σ = ½(σ − σᵀ) = 0. Con letras:
sk_s = Simplify{(sxy_g - syx_g)/2} @@(skew σ = ½(σ_xy − σ_yx): el equilibrio de momentos lo anula)
#: **Por qué importa:** en la forma débil aparece σ : ∇δu. Si σ es simétrica, solo «ve» la parte simétrica de ∇δu. Con una tensión simétrica (s₁, s₂, s₃) y un gradiente cualquiera [g₁₁, g₁₂; g₂₁, g₂₂]:
dobpunto = Expand{s1*g11 + s3*g12 + s3*g21 + s2*g22} @@(σ : ∇δu)
dobsym = Expand{s1*g11 + s3*2*(g12 + g21)/2 + s2*g22} @@(σ : symm ∇δu: es lo mismo)
dif_ds = Simplify{dobpunto - dobsym} @@(debe dar 0: la parte antisimétrica (el giro) no hace trabajo)

### 2c · Ecuación (3): el giro ψ = skew ∇u
#: ∇u = [∂u/∂x, ∂u/∂y; ∂v/∂x, ∂v/∂y]. Su parte simétrica son las **deformaciones** (ε_x, ε_y, γ_xy/2) y su parte antisimétrica es el **giro rígido** del entorno del punto: ψ = ½(∂v/∂x − ∂u/∂y).
#: **Prueba:** un giro de cuerpo rígido ω: u = −ω·y, v = ω·x. Debe dar deformación 0 y giro ω:
ex_r = Simplify{Diff{-omega*y @ x}} @@(ε_x = ∂u/∂x)
ey_r = Simplify{Diff{omega*x @ y}} @@(ε_y = ∂v/∂y)
gxy_r = Simplify{Diff{-omega*y @ y} + Diff{omega*x @ x}} @@(γ_xy = ∂u/∂y + ∂v/∂x)
psi_r = Simplify{(Diff{omega*x @ x} - Diff{-omega*y @ y})/2} @@(ψ = ½(∂v/∂x − ∂u/∂y) = ω)
#: Las tres deformaciones dan **0** y el giro da **ω**: la parte simétrica mide lo que estira y distorsiona, la antisimétrica lo que **gira sin deformar**. El ITW vuelve **independiente** ese giro (ψ es una incógnita más en cada nudo) y luego le exige, con una penalidad, que coincida con skew∇u.

### 2d · Ecuación (4): la constitutiva symm σ = C·symm ∇u (tensión plana, ecs. 8-10)
#: C_ijkl = λ·δ_ij·δ_kl + μ·(δ_ik·δ_jl + δ_il·δ_jk), con **λ = νE/(1 − ν²)** (ec. 9, ya es la λ de tensión plana) y **μ = E/(2(1 + ν))** (ec. 10). En notación de Voigt (ε_x, ε_y, γ_xy) los términos de la matriz D son:
D11 = Simplify{nu*E/(1 - nu^2) + 2*E/(2*(1 + nu))} @@(λ + 2μ = E/(1 − ν²))
D12 = Simplify{nu*E/(1 - nu^2)} @@(λ = νE/(1 − ν²))
D33 = Simplify{E/(2*(1 + nu))} @@(μ = G)
#: Es la matriz de tensión plana de cualquier libro: D = E/(1 − ν²)·[1, ν, 0; ν, 1, 0; 0, 0, (1 − ν)/2].
#: **Resumen de la forma fuerte:** 4 ecuaciones diferenciales que deben cumplirse **en cada punto**, más las condiciones de borde (el paper las omite «por brevedad»; libro estándar): **Dirichlet** u = ū en Γ_u (desplazamiento impuesto, el empotramiento) y **Neumann** σ·n = t̄ en Γ_t (tracción impuesta, la carga P).

## 2½ · Antes de seguir: ¿qué es δ? (la canica en el tazón)
#: Una **canica en el fondo de un tazón**. La muevo **un poquito**: eso es **δ**, «un poquito de cambio». Su **altura** (su energía) casi no cambia, porque en el fondo la pendiente es **cero**. En la ladera, en cambio, la altura **sí** cambia: ahí la canica **no** está en equilibrio. Pasa el cursor por el tazón:
#dibujo("La canica en el tazón: en el fondo, moverla un poquito (δ) casi no cambia su altura (energía)", ud = m, escala = auto, alto = 80)
#  polilinea([-1.5, -1.4, -1.3, -1.2, -1.1, -1, -0.9, -0.8, -0.7, -0.6, -0.5, -0.4, -0.3, -0.2, -0.1, 0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, 1.1, 1.2, 1.3, 1.4, 1.5], [2.25, 1.96, 1.69, 1.44, 1.21, 1, 0.81, 0.64, 0.49, 0.36, 0.25, 0.16, 0.09, 0.04, 0.01, 0, 0.01, 0.04, 0.09, 0.16, 0.25, 0.36, 0.49, 0.64, 0.81, 1, 1.21, 1.44, 1.69, 1.96, 2.25], "gruesa")
#  circulo(0, 0.12, 0.12)
#  circulo(1.1, 1.33, 0.12)
#  flecha(0, -0.25, 0.35, -0.25, "rojo")
#  texto(0.2, -0.5, "δ", 2.6, "c")
#  texto(0, 0.55, "fondo: pendiente 0", 2.0, "c")
#  texto(1.1, 1.75, "ladera: la altura cambia", 2.0, "c")
#  hover([-1.5, -1.4, -1.3, -1.2, -1.1, -1, -0.9, -0.8, -0.7, -0.6, -0.5, -0.4, -0.3, -0.2, -0.1, 0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, 1.1, 1.2, 1.3, 1.4, 1.5], [2.25, 1.96, 1.69, 1.44, 1.21, 1, 0.81, 0.64, 0.49, 0.36, 0.25, 0.16, 0.09, 0.04, 0.01, 0, 0.01, 0.04, 0.09, 0.16, 0.25, 0.36, 0.49, 0.64, 0.81, 1, 1.21, 1.44, 1.69, 1.96, 2.25], "posición {#1:2} · altura (energía) {#2:3}", [-1.5, -1.4, -1.3, -1.2, -1.1, -1, -0.9, -0.8, -0.7, -0.6, -0.5, -0.4, -0.3, -0.2, -0.1, 0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, 1.1, 1.2, 1.3, 1.4, 1.5], [2.25, 1.96, 1.69, 1.44, 1.21, 1, 0.81, 0.64, 0.49, 0.36, 0.25, 0.16, 0.09, 0.04, 0.01, 0, 0.01, 0.04, 0.09, 0.16, 0.25, 0.36, 0.49, 0.64, 0.81, 1, 1.21, 1.44, 1.69, 1.96, 2.25])
#fin
#: Así el **equilibrio** se puede decir de otra manera: **si muevo un poquito la deformada, la energía no cambia**. Ese movimiento pequeño e **imaginario**, que **respeta los apoyos** (vale 0 donde la pieza está fija), es **δu** (le llaman desplazamiento virtual). Una fórmula que a cada deformada u(x) le da **un número**, su energía Π(u), se llama **funcional**. *(A escribir el problema así le llaman formulación variacional.)*
#: Comprobación con el motor: altura h(x) = x², su pendiente en el fondo:
h_p = Diff{x^2 @ x} @@(pendiente de la altura)
#: En x = 0 vale 0 (fondo: moverla un poquito no cambia la altura); en x = 1 vale 2 (ladera: sí cambia).

## 3 · De la forma fuerte a la débil, en la BARRA (1D), sin saltos
#: **Forma fuerte de la barra** (libro estándar): equilibrio N′ + q = 0, cinemática ε = u′, constitutiva N = EA·ε → **EA·u″ + q = 0** en 0 < x < L, con **u(0) = 0** (Dirichlet) y **EA·u′(L) = P** (Neumann). Pide **u″**: la solución tiene que tener segunda derivada (clase C¹ por lo menos).
#: **Paso 1 · multiplicar por un desplazamiento virtual δu(x)** (función de prueba, cualquiera, con δu = 0 donde u está impuesto: δu(0) = 0). **Paso 2 · integrar** sobre la barra: ∫₀ᴸ (EA·u″ + q)·δu dx = 0. Si esto vale para **toda** δu, el paréntesis tiene que ser 0 en cada punto: no se perdió nada.
#: **Paso 3 · integrar por partes** el término con u″: ∫EA·u″·δu dx = [EA·u′·δu]₀ᴸ − ∫EA·u′·δu′ dx. La derivada **pasa de u a δu**. Comprobación simbólica con u = x²(L − x) y δu = x²:
ip_izq = Simplify{Integral{EA*Diff{Diff{x^2*(L - x) @ x} @ x}*x^2 @ x = 0 : L}} @@(∫EA·u″·δu dx)
ip_bor = Simplify{EA*(2*L*L - 3*L^2)*L^2} @@([EA·u′·δu] en x = L (en x = 0 vale 0))
ip_der = Simplify{Integral{EA*(2*L*x - 3*x^2)*2*x @ x = 0 : L}} @@(∫EA·u′·δu′ dx)
ip_chk = Simplify{ip_izq - (ip_bor - ip_der)} @@(debe dar 0: la integración por partes es exacta)
#: **Paso 4 · el término de borde.** [EA·u′·δu]₀ᴸ = EA·u′(L)·δu(L) − EA·u′(0)·δu(0). En x = 0, δu(0) = 0 (el apoyo no se mueve virtualmente) → la **reacción no trabaja**. En x = L, EA·u′(L) = P (Neumann) → queda **P·δu(L)**. La condición de Neumann **entra sola** en la ecuación: por eso se llama **natural**; la de Dirichlet hay que imponerla en el espacio de funciones: **esencial**.
#: **Forma débil de la barra:** hallar u con u(0) = 0 tal que **∫₀ᴸ EA·u′·δu′ dx = ∫₀ᴸ q·δu dx + P·δu(L)** para toda δu con δu(0) = 0. **Trabajo virtual interno = trabajo virtual externo.**
#: **Paso 5 · por qué ahora sirven rectas por tramos.** Ahora solo aparece u′ (no u″), y dentro de una integral: basta que la curva u **no se corte** (puede tener quiebres). Una función **lineal por tramos** (continua, con quiebres) sirve: su u″ sería un «pico» infinito en cada quiebre (la forma fuerte no la acepta), pero su u′ es un escalón, que se integra sin problema. **Ese es todo el truco de los elementos finitos.**
#: **Paso 6 · energía potencial.** La débil es la condición de **mínimo** de Π(u) = ½∫EA·u′² dx − ∫q·u dx − P·u(L): δΠ = ∫EA·u′·δu′ − ∫q·δu − P·δu(L) = 0. Prueba con la familia u = c·x (una sola incógnita c):
Pi_c = Simplify{Integral{EA*c^2/2 - q*c*x @ x = 0 : L} - P*c*L} @@(Π(c) con u = c·x)
dPi = Simplify{Diff{EA*c^2*L/2 - q*c*L^2/2 - P*c*L @ c}} @@(dΠ/dc = 0)
c_min = Simplify{(q*L/2 + P)/EA} @@(el c que anula dΠ/dc)
#: Si en la forma débil tomamos el desplazamiento imaginario de la **misma forma** que u (δu = x) sale la misma c: ∫EA·c·1 dx = ∫q·x dx + P·L → c = (qL/2 + P)/EA. **Minimizar la energía da exactamente la misma ecuación** que la forma débil. *(A lo primero le llaman método de Ritz y a lo segundo método de Galerkin.)*

## 4 · De la débil al elemento finito de barra: K = EA/L·[1, −1; −1, 1]
#: Un elemento de largo L con 2 nudos. Aproximación lineal **u = N₁·u₁ + N₂·u₂** con N₁ = 1 − x/L, N₂ = x/L, y para el desplazamiento imaginario usamos las **mismas funciones de forma**: δu = N₁·δu₁ + N₂·δu₂ (por eso K sale simétrica; a esto le llaman Galerkin). Entonces u′ = B·[u₁; u₂] con B = [−1/L, 1/L].
#: Se reemplaza en ∫EA·u′·δu′ dx: queda δuᵀ·(∫Bᵀ·EA·B dx)·u. Cada casilla k_ij = ∫EA·B_i·B_j dx:
k11b = Simplify{Integral{EA*(-1/L)*(-1/L) @ x = 0 : L}} @@(k₁₁ = ∫EA·(−1/L)² dx)
k12b = Simplify{Integral{EA*(-1/L)*(1/L) @ x = 0 : L}} @@(k₁₂ = ∫EA·(−1/L)(1/L) dx)
K_barra = [k11b, k12b; k12b, k11b] @@(K = EA/L·[1, −1; −1, 1])
#: Y el lado derecho ∫q·δu dx da las **cargas nodales** f_i = ∫q·N_i dx:
f1b = Simplify{Integral{q*(1 - x/L) @ x = 0 : L}} @@(f₁ = qL/2)
f2b = Simplify{Integral{q*x/L @ x = 0 : L}} @@(f₂ = qL/2)
#: Como δu₂ es arbitrario, la ecuación del nudo 2 (con u₁ = 0) es k₁₁·u₂ = f₂ + P:
u2b = Simplify{(q*L/2 + P)*L/EA} @@(u₂ = (qL/2 + P)·L/EA)
u_ex = Simplify{(q*L^2/2 + P*L)/EA} @@(exacto: u(L) = qL²/(2EA) + PL/EA)
e_nudo = Simplify{u2b - u_ex} @@(error en el nudo: 0)
#: En el nudo da **exacto**; dentro del elemento la recta no sigue a la parábola exacta (gráfica 7a). La matriz K no es un invento: es la forma débil ∫EA·u′·δu′ dx con u y δu escritos con N.

## 5 · La misma cadena en la MEMBRANA (2D): teorema de la divergencia y K = ∫BᵀDB t dA
#: **Pasos 1-2** (libro estándar): ∫_Ω (div σ + f)·δu t dA = 0 para todo δu con δu = 0 en Γ_u.
#: **Paso 3**, el «por partes» en 2D es el **teorema de la divergencia**: ∫_Ω div σ·δu dA = ∮_Γ (σ·n)·δu ds − ∫_Ω σ : ∇δu dA.
#: **Paso 4**: en Γ_u, δu = 0 (las reacciones no trabajan); en Γ_t, σ·n = t̄. Y por (2) (σ simétrica, sección 2b) σ : ∇δu = σ : symm∇δu = δεᵀ·σ. Queda la **forma débil (principio de los trabajos virtuales)**:
#: **∫_Ω δεᵀ·D·ε t dA = ∫_Ω δuᵀ·f t dA + ∫_Γt δuᵀ·t̄ t ds**. Es la ecuación (15) del ITW **sin** el término γ.
#: **Paso 5**: u = N·uₑ, ε = B·uₑ → δuₑᵀ·(∫BᵀDB t dA)·uₑ = δuₑᵀ·fₑ → **K = ∫BᵀDB t dA**: idéntica a la barra, con D en vez de EA.
#: **Q4 rectangular a × b**, x = a(1 + r)/2, y = b(1 + s)/2, N_i = ¼(1 + r_i r)(1 + s_i s), dA = (ab/4) dr ds, con D_c = E/(1 − ν²) y G_m = E/(2(1 + ν)). Las 10 casillas distintas, cada una ∫∫ B_iᵀ D B_j t (ab/4) dr ds:
k1 = Simplify{t*Integral{Integral{(Dc*((1 - s)/(2*a))^2 + Gm*((1 - r)/(2*b))^2)*a*b/4 @ r = -1 : 1} @ s = -1 : 1}} @@(k₁ = K(u₁,u₁))
k2 = Simplify{t*Integral{Integral{(Dc*nu + Gm)*((1 - s)/(2*a))*((1 - r)/(2*b))*a*b/4 @ r = -1 : 1} @ s = -1 : 1}} @@(k₂ = K(u₁,v₁))
k3 = Simplify{t*Integral{Integral{(-Dc*((1 - s)/(2*a))^2 + Gm*((1 - r)/(2*b))*((1 + r)/(2*b)))*a*b/4 @ r = -1 : 1} @ s = -1 : 1}} @@(k₃ = K(u₁,u₂))
k4 = Simplify{t*Integral{Integral{(Dc*nu*((1 - s)/(2*a))*((1 + r)/(2*b)) - Gm*((1 - r)/(2*b))*((1 - s)/(2*a)))*a*b/4 @ r = -1 : 1} @ s = -1 : 1}} @@(k₄ = K(u₁,v₂))
k5 = Simplify{t*Integral{Integral{(-Dc*((1 - s)/(2*a))*((1 + s)/(2*a)) - Gm*((1 - r)/(2*b))*((1 + r)/(2*b)))*a*b/4 @ r = -1 : 1} @ s = -1 : 1}} @@(k₅ = K(u₁,u₃))
k6 = Simplify{t*Integral{Integral{(Dc*((1 - s)/(2*a))*((1 + s)/(2*a)) - Gm*((1 - r)/(2*b))^2)*a*b/4 @ r = -1 : 1} @ s = -1 : 1}} @@(k₆ = K(u₁,u₄))
k7 = Simplify{t*Integral{Integral{(Dc*((1 - r)/(2*b))^2 + Gm*((1 - s)/(2*a))^2)*a*b/4 @ r = -1 : 1} @ s = -1 : 1}} @@(k₇ = K(v₁,v₁))
k8 = Simplify{t*Integral{Integral{(Dc*((1 - r)/(2*b))*((1 + r)/(2*b)) - Gm*((1 - s)/(2*a))^2)*a*b/4 @ r = -1 : 1} @ s = -1 : 1}} @@(k₈ = K(v₁,v₂))
k9 = Simplify{t*Integral{Integral{(-Dc*((1 - r)/(2*b))*((1 + r)/(2*b)) - Gm*((1 - s)/(2*a))*((1 + s)/(2*a)))*a*b/4 @ r = -1 : 1} @ s = -1 : 1}} @@(k₉ = K(v₁,v₃))
k10 = Simplify{t*Integral{Integral{(-Dc*((1 - r)/(2*b))^2 + Gm*((1 - s)/(2*a))*((1 + s)/(2*a)))*a*b/4 @ r = -1 : 1} @ s = -1 : 1}} @@(k₁₀ = K(v₁,v₄))
#: Con esas 10 casillas (y sus signos por simetría del rectángulo) se arma la K de 8 × 8, orden (u₁, v₁, u₂, v₂, u₃, v₃, u₄, v₄):
K_q4 = [k1, k2, k3, k4, k5, -k2, k6, -k4; k2, k7, -k4, k8, -k2, k9, k4, k10; k3, -k4, k1, -k2, k6, k4, k5, k2; k4, k8, -k2, k7, -k4, k10, k2, k9; k5, -k2, k6, -k4, k1, k2, k3, k4; -k2, k9, k4, k10, k2, k7, -k4, k8; k6, k4, k5, k2, k3, -k4, k1, -k2; -k4, k10, k2, k9, k4, k8, -k2, k7]

## 6 · Lo propio del ITW: el giro independiente ψ y la penalidad γ
#: **Por qué hace falta:** en una cáscara cada nudo tiene 6 GDL. La membrana clásica no tiene rigidez al giro alrededor de la normal (ψ, «drilling»): esa fila de K sería 0 y la matriz global singular. El ITW agrega ψ como **campo independiente** y le exige ψ = skew∇u (ec. 3) en forma débil.
#: **Problema (M)**, ec. (11), pág. 447 (con τ = skew σ como incógnita extra que «amarra» el giro):
#: Π_γ(v, ω, skew τ) = ½∫symm∇v·C·symm∇v dΩ + ∫skew τᵀ·(skew∇v − ω) dΩ − ½γ⁻¹∫|skew τ|² dΩ − ∫v·f dΩ.
#: **Derivar respecto a cada incógnita e igualar a cero, una por una** (eso devuelve las ecuaciones de equilibrio; a esto le llaman ecuaciones de Euler-Lagrange). En cada punto, con w = skew∇u (escalar en 2D), la parte del integrando que tiene ψ y τ es g = τ·(w − ψ) − τ²/(2γ):
el_tau = Simplify{Diff{tau*(w - psi) - tau^2/(2*gam) @ tau}} @@(∂g/∂τ = (w − ψ) − τ/γ = 0 → τ = γ(skew∇u − ψ), ec. 13)
el_psi = Simplify{Diff{tau*(w - psi) - tau^2/(2*gam) @ psi}} @@(∂g/∂ψ = −τ = 0 → skew σ = 0, ec. 2)
#: **Variación en ψ → τ = 0**: la tensión es **simétrica** (ec. 2). **Variación en τ → τ/γ = skew∇u − ψ**; con τ = 0 queda **ψ = skew∇u** (ec. 3). **Variación en u** (por partes, como en la barra, sección 5) → ∫∇δu : (C·symm∇u + τ) = ∫δu·f → **div σ + f = 0** (ec. 1) con **symm σ = C·symm∇u** (ec. 4). Derivando la energía respecto a cada incógnita vuelven solas las 4 ecuaciones fuertes (eso dice el paper: «preserves (1) to (4) as the Euler-Lagrange equations»).
#: **Problema (D)**, ec. (14): se sustituye τ = γ(skew∇u − ψ) y queda la **penalidad**: Π̃_γ = ½∫symm∇v·C·symm∇v + ½γ∫|skew∇v − ω|² − ∫v·f. Su derivada respecto a ψ:
el_D = Simplify{Diff{gam*(w - psi)^2/2 @ psi}} @@(∂/∂ψ[½γ(w − ψ)²] = −γ(w − ψ) = 0 → ψ = skew∇u)
#: Y derivando respecto a todo sale la **ec. (15)**: 0 = ∫symm∇v·C·symm∇u dΩ + γ∫(skew∇v − ω)ᵀ·(skew∇u − ψ) dΩ − ∫v·f dΩ. Es la forma débil de la sección 5 **más** un término de trabajo virtual del «desacuerdo» entre giro y desplazamiento.
#: **¿Qué hace γ?** En el problema **continuo**, cualquier γ > 0 da la misma solución (arriba: τ = 0 y ψ = skew∇u salen para todo γ). γ solo importa en el **discreto**: **γ → 0** el giro ψ queda suelto → modo de energía nula (K singular); **γ → ∞** la restricción es demasiado dura para los polinomios del elemento (bloqueo). Se recomienda **γ = μ** (el módulo de corte; lo propusieron Hughes y Brezzi); el paper (pág. 448, Tabla V) mide que el resultado casi no cambia entre γ/μ = 10⁻³ y 10³.

### 6a · El giro en los lados (ec. 19): de dónde sale el l/8
#: El ITW escribe u = ΣN_i·u_i + Σ NS_k·(l_JK/8)·(ψ_K − ψ_J)·n_JK + NB₉·Δu₉. El término del medio viene de mirar el desplazamiento **normal** al lado J-K como una cúbica de Hermite cuya pendiente en cada extremo es el giro (libro estándar; a esta interpolación le llaman de Allman, 1984). Con u_n = 0 en los extremos y pendientes θ_J, θ_K, el valor al centro del lado es:
H2m = Simplify{(l/2)*(1 - (l/2)/l)^2} @@(H₂(l/2) = l/8)
H4m = Simplify{-((l/2)^2/l)*(1 - (l/2)/l)} @@(H₄(l/2) = −l/8)
#: u_n(centro) = (l/8)·θ_J − (l/8)·θ_K, y como la pendiente normal es θ = −ψ (giro antihorario con normal exterior), queda **(l/8)·(ψ_K − ψ_J)**: el coeficiente del paper. El último término (burbuja (1 − r²)(1 − s²), ec. 24) es jerárquico y **se condensa estáticamente** dentro del elemento (pág. 449).
#: **Comprobación numérica (Python, `verifica_K.py`, ITW escrito literal, 1.2 × 1.2, E = 24855050, ν = 0.2, t = 0.1):** K[ψ₁, ψ₁] = **207125.42**; con γ = μ hay **3** modos de energía nula (2 traslaciones + el giro rígido con ψ = ω, K·d = 2·10⁻¹⁰); con γ = 0 hay **4** (el modo espurio de ψ que la penalidad mata). La K completa de 12 × 12 en el motor está en la **hoja 169**.

## 7 · Recién ahora los números
#: **Membrana** con los datos del script `ibrahimbegovic_membrane.py` (hormigón): a = b = 1.2 m, t = 0.1 m, E = 24855050 kPa, ν = 0.2.
a = 1.2 'ancho del elemento [m]
b = 1.2 'alto del elemento [m]
t = 0.1 'espesor de la membrana [m]
E = 24855050 'módulo de elasticidad [kPa]
nu = 0.2 'coeficiente de Poisson
Dc = E/(1 - nu^2) 'E/(1 − ν²) [kPa]
Gm = E/(2*(1 + nu)) 'μ = G [kPa]
k1n = k1 'K(u₁,u₁) [kN/m]
k2n = k2 'K(u₁,v₁) [kN/m]
k3n = k3 'K(u₁,u₂) [kN/m]
k4n = k4 'K(u₁,v₂) [kN/m]
k5n = k5 'K(u₁,u₃) [kN/m]
k6n = k6 'K(u₁,u₄) [kN/m]
#: **Contra el script** (`ibrahimbegovic_membrane.py`, bloque u-v sin la penalidad γ): fila 1 = 1208231.59722222, 388360.15625, −690418.05555556, −129453.38541667, −604115.79861111, −388360.15625, 86302.25694444, 129453.38541667.
e_k1 = k1n - 1208231.59722222 'diferencia con el script: 0 a 4 decimales
e_k2 = k2n - 388360.15625 'diferencia con el script: 0 a 4 decimales
e_k3 = k3n + 690418.05555556 'diferencia con el script: 0 a 4 decimales
e_k4 = k4n + 129453.38541667 'diferencia con el script: 0 a 4 decimales
e_k5 = k5n + 604115.79861111 'diferencia con el script: 0 a 4 decimales
e_k6 = k6n - 86302.25694444 'diferencia con el script: 0 a 4 decimales
#: **Voladizo de un elemento:** nudos 1 y 4 empotrados (u = v = 0), P = 100 kN hacia abajo repartida en los nudos 2 y 3. Quedan libres (u₂, v₂, u₃, v₃): filas y columnas 3 a 6 de K.
K_r = [k1, -k2, k6, k4; -k2, k7, -k4, k10; k6, -k4, k1, k2; k4, k10, k2, k7] 'K reducida [kN/m]
F_r = [0; -50; 0; -50] 'cargas nodales [kN]
u_r = inv(K_r)*F_r 'u₂, v₂, u₃, v₃ [m]
v_mm = u_r(2)*1000 'flecha de la punta [mm]
U_def = -50*u_r(2) - 50*u_r(4) 'trabajo externo = 2·energía interna [kN·m]
#: **Lectura honesta:** la teoría de vigas de Timoshenko da 0.277 mm para este voladizo corto; el Q4 de un solo elemento da **0.179 mm**: es **demasiado rígido** (el Q4 no puede curvarse: «corte parásito»). Por eso el ITW enriquece u con el giro de los lados (ec. 19): la curvatura entra por los giros ψ de los nudos.
#: **Barra:** L = 2 m, EA = 1000 kN, q = 10 kN/m, P = 0 → u(L) = qL²/(2EA):
uL_n = 10*2^2/(2*1000)*1000 'desplazamiento de la punta [mm]

## 8 · Gráficas

### 8a · Barra: solución exacta (parábola) contra elementos lineales por tramos (2D)
#: La forma fuerte pide u″ y solo la parábola la cumple. La forma débil acepta rectas por tramos (la curva no se corta, solo tiene quiebres): con 1, 2 y 4 elementos los **nudos caen exactos** sobre la parábola y entre nudos la recta es la mejor de su familia. Pasa el cursor:
#hide
fe1 = [0, 0; 2, 20] '1 elemento
fe2 = [0, 0; 1, 15; 2, 20] '2 elementos
fe4 = [0, 0; 0.5, 8.75; 1, 15; 1.5, 18.75; 2, 20] '4 elementos
#show
#fplot(exacta = 5*x*(4 - x), unElemento = fe1, dosElementos = fe2, cuatroElementos = fe4, [0 2])
#: x [m], u [mm].

### 8b · La fuerza axial N = EA·u′: por qué sirven rectas por tramos (2D)
#: La exacta es una recta N = q(L − x). Con elementos lineales N es **constante por tramos** (escalones): u′ salta en cada nudo. La forma fuerte no podría derivar ese escalón (u″ = «pico»); la débil solo integra u′·δu′ y no tiene problema.
#hide
N1e = [0, 10; 2, 10] '1 elemento
N2e = [0, 15; 1, 15; 1, 5; 2, 5] '2 elementos
N4e = [0, 17.5; 0.5, 17.5; 0.5, 12.5; 1, 12.5; 1, 7.5; 1.5, 7.5; 1.5, 2.5; 2, 2.5] '4 elementos
#show
#fplot(exacta = 10*(2 - x), unElemento = N1e, dosElementos = N2e, cuatroElementos = N4e, [0 2])
#: x [m], N [kN]. En el centro de cada elemento el escalón **toca** la recta exacta (punto óptimo, superconvergencia).

### 8c · El objeto en 3D: la barra extruida, color = u(x) exacto (3D)
#: Barra de 2 m con sección 0.1 × 0.1 m, empotrada en x = 0. Color = u(x) = q·x(2L − x)/(2EA) en mm (0 en el apoyo, 20 en la punta). Arrastra para girar y pasa el cursor:
#hide
X_b = [0, -0.05, -0.05; 0.2, -0.05, -0.05; 0.2, -0.05, 0.05; 0, -0.05, 0.05; 0.4, -0.05, -0.05; 0.4, -0.05, 0.05; 0.6, -0.05, -0.05; 0.6, -0.05, 0.05; 0.8, -0.05, -0.05; 0.8, -0.05, 0.05; 1, -0.05, -0.05; 1, -0.05, 0.05; 1.2, -0.05, -0.05; 1.2, -0.05, 0.05; 1.4, -0.05, -0.05; 1.4, -0.05, 0.05; 1.6, -0.05, -0.05; 1.6, -0.05, 0.05; 1.8, -0.05, -0.05; 1.8, -0.05, 0.05; 2, -0.05, -0.05; 2, -0.05, 0.05; 0, 0.05, -0.05; 0.2, 0.05, -0.05; 0.2, 0.05, 0.05; 0, 0.05, 0.05; 0.4, 0.05, -0.05; 0.4, 0.05, 0.05; 0.6, 0.05, -0.05; 0.6, 0.05, 0.05; 0.8, 0.05, -0.05; 0.8, 0.05, 0.05; 1, 0.05, -0.05; 1, 0.05, 0.05; 1.2, 0.05, -0.05; 1.2, 0.05, 0.05; 1.4, 0.05, -0.05; 1.4, 0.05, 0.05; 1.6, 0.05, -0.05; 1.6, 0.05, 0.05; 1.8, 0.05, -0.05; 1.8, 0.05, 0.05; 2, 0.05, -0.05; 2, 0.05, 0.05] 'nudos (x, y = espesor, z = altura) [m]
S_b = [1, 2, 3, 4; 2, 5, 6, 3; 5, 7, 8, 6; 7, 9, 10, 8; 9, 11, 12, 10; 11, 13, 14, 12; 13, 15, 16, 14; 15, 17, 18, 16; 17, 19, 20, 18; 19, 21, 22, 20; 23, 24, 25, 26; 24, 27, 28, 25; 27, 29, 30, 28; 29, 31, 32, 30; 31, 33, 34, 32; 33, 35, 36, 34; 35, 37, 38, 36; 37, 39, 40, 38; 39, 41, 42, 40; 41, 43, 44, 42; 1, 2, 24, 23; 4, 3, 25, 26; 2, 5, 27, 24; 3, 6, 28, 25; 5, 7, 29, 27; 6, 8, 30, 28; 7, 9, 31, 29; 8, 10, 32, 30; 9, 11, 33, 31; 10, 12, 34, 32; 11, 13, 35, 33; 12, 14, 36, 34; 13, 15, 37, 35; 14, 16, 38, 36; 15, 17, 39, 37; 16, 18, 40, 38; 17, 19, 41, 39; 18, 20, 42, 40; 19, 21, 43, 41; 20, 22, 44, 42; 1, 4, 26, 23; 21, 22, 44, 43] 'caras exteriores (Q4)
B_b = [1, 2] 'una arista (el visor pide barras)
w_b = [0; 3.8; 3.8; 0; 7.2; 7.2; 10.2; 10.2; 12.8; 12.8; 15; 15; 16.8; 16.8; 18.2; 18.2; 19.2; 19.2; 19.8; 19.8; 20; 20; 0; 3.8; 3.8; 0; 7.2; 7.2; 10.2; 10.2; 12.8; 12.8; 15; 15; 16.8; 16.8; 18.2; 18.2; 19.2; 19.2; 19.8; 19.8; 20; 20] 'u(x) exacto [mm]
q_b = [0, 0]
#show
#modelo3d(X_b, S_b, B_b, w_b, q_b)

### 8d · El objeto en 3D: la membrana como placa delgada, color = |u| del Q4 (3D)
#: La membrana 1.2 × 1.2 m de 0.1 m de espesor (plano x-z, espesor en y), empotrada en x = 0. Color = |u| = √(u² + v²) interpolado con las N del Q4 desde los 4 nudos resueltos (mm). Arrastra y pasa el cursor:
#hide
X_m = [0, -0.05, 0; 0.2, -0.05, 0; 0.2, -0.05, 0.2; 0, -0.05, 0.2; 0.2, -0.05, 0.4; 0, -0.05, 0.4; 0.2, -0.05, 0.6; 0, -0.05, 0.6; 0.2, -0.05, 0.8; 0, -0.05, 0.8; 0.2, -0.05, 1; 0, -0.05, 1; 0.2, -0.05, 1.2; 0, -0.05, 1.2; 0.4, -0.05, 0; 0.4, -0.05, 0.2; 0.4, -0.05, 0.4; 0.4, -0.05, 0.6; 0.4, -0.05, 0.8; 0.4, -0.05, 1; 0.4, -0.05, 1.2; 0.6, -0.05, 0; 0.6, -0.05, 0.2; 0.6, -0.05, 0.4; 0.6, -0.05, 0.6; 0.6, -0.05, 0.8; 0.6, -0.05, 1; 0.6, -0.05, 1.2; 0.8, -0.05, 0; 0.8, -0.05, 0.2; 0.8, -0.05, 0.4; 0.8, -0.05, 0.6; 0.8, -0.05, 0.8; 0.8, -0.05, 1; 0.8, -0.05, 1.2; 1, -0.05, 0; 1, -0.05, 0.2; 1, -0.05, 0.4; 1, -0.05, 0.6; 1, -0.05, 0.8; 1, -0.05, 1; 1, -0.05, 1.2; 1.2, -0.05, 0; 1.2, -0.05, 0.2; 1.2, -0.05, 0.4; 1.2, -0.05, 0.6; 1.2, -0.05, 0.8; 1.2, -0.05, 1; 1.2, -0.05, 1.2; 0, 0.05, 0; 0.2, 0.05, 0; 0.2, 0.05, 0.2; 0, 0.05, 0.2; 0.2, 0.05, 0.4; 0, 0.05, 0.4; 0.2, 0.05, 0.6; 0, 0.05, 0.6; 0.2, 0.05, 0.8; 0, 0.05, 0.8; 0.2, 0.05, 1; 0, 0.05, 1; 0.2, 0.05, 1.2; 0, 0.05, 1.2; 0.4, 0.05, 0; 0.4, 0.05, 0.2; 0.4, 0.05, 0.4; 0.4, 0.05, 0.6; 0.4, 0.05, 0.8; 0.4, 0.05, 1; 0.4, 0.05, 1.2; 0.6, 0.05, 0; 0.6, 0.05, 0.2; 0.6, 0.05, 0.4; 0.6, 0.05, 0.6; 0.6, 0.05, 0.8; 0.6, 0.05, 1; 0.6, 0.05, 1.2; 0.8, 0.05, 0; 0.8, 0.05, 0.2; 0.8, 0.05, 0.4; 0.8, 0.05, 0.6; 0.8, 0.05, 0.8; 0.8, 0.05, 1; 0.8, 0.05, 1.2; 1, 0.05, 0; 1, 0.05, 0.2; 1, 0.05, 0.4; 1, 0.05, 0.6; 1, 0.05, 0.8; 1, 0.05, 1; 1, 0.05, 1.2; 1.2, 0.05, 0; 1.2, 0.05, 0.2; 1.2, 0.05, 0.4; 1.2, 0.05, 0.6; 1.2, 0.05, 0.8; 1.2, 0.05, 1; 1.2, 0.05, 1.2] 'nudos (x, y = espesor, z = altura) [m]
S_m = [1, 2, 3, 4; 4, 3, 5, 6; 6, 5, 7, 8; 8, 7, 9, 10; 10, 9, 11, 12; 12, 11, 13, 14; 2, 15, 16, 3; 3, 16, 17, 5; 5, 17, 18, 7; 7, 18, 19, 9; 9, 19, 20, 11; 11, 20, 21, 13; 15, 22, 23, 16; 16, 23, 24, 17; 17, 24, 25, 18; 18, 25, 26, 19; 19, 26, 27, 20; 20, 27, 28, 21; 22, 29, 30, 23; 23, 30, 31, 24; 24, 31, 32, 25; 25, 32, 33, 26; 26, 33, 34, 27; 27, 34, 35, 28; 29, 36, 37, 30; 30, 37, 38, 31; 31, 38, 39, 32; 32, 39, 40, 33; 33, 40, 41, 34; 34, 41, 42, 35; 36, 43, 44, 37; 37, 44, 45, 38; 38, 45, 46, 39; 39, 46, 47, 40; 40, 47, 48, 41; 41, 48, 49, 42; 50, 51, 52, 53; 53, 52, 54, 55; 55, 54, 56, 57; 57, 56, 58, 59; 59, 58, 60, 61; 61, 60, 62, 63; 51, 64, 65, 52; 52, 65, 66, 54; 54, 66, 67, 56; 56, 67, 68, 58; 58, 68, 69, 60; 60, 69, 70, 62; 64, 71, 72, 65; 65, 72, 73, 66; 66, 73, 74, 67; 67, 74, 75, 68; 68, 75, 76, 69; 69, 76, 77, 70; 71, 78, 79, 72; 72, 79, 80, 73; 73, 80, 81, 74; 74, 81, 82, 75; 75, 82, 83, 76; 76, 83, 84, 77; 78, 85, 86, 79; 79, 86, 87, 80; 80, 87, 88, 81; 81, 88, 89, 82; 82, 89, 90, 83; 83, 90, 91, 84; 85, 92, 93, 86; 86, 93, 94, 87; 87, 94, 95, 88; 88, 95, 96, 89; 89, 96, 97, 90; 90, 97, 98, 91; 1, 2, 51, 50; 14, 13, 62, 63; 2, 15, 64, 51; 13, 21, 70, 62; 15, 22, 71, 64; 21, 28, 77, 70; 22, 29, 78, 71; 28, 35, 84, 77; 29, 36, 85, 78; 35, 42, 91, 84; 36, 43, 92, 85; 42, 49, 98, 91; 1, 4, 53, 50; 43, 44, 93, 92; 4, 6, 55, 53; 44, 45, 94, 93; 6, 8, 57, 55; 45, 46, 95, 94; 8, 10, 59, 57; 46, 47, 96, 95; 10, 12, 61, 59; 47, 48, 97, 96; 12, 14, 63, 61; 48, 49, 98, 97] 'caras exteriores (Q4)
B_m = [1, 2] 'una arista (el visor pide barras)
w_m = [0; 0.0329; 0.0313; 0; 0.0302; 0; 0.0299; 0; 0.0302; 0; 0.0313; 0; 0.0329; 0; 0.0658; 0.0625; 0.0605; 0.0598; 0.0605; 0.0625; 0.0658; 0.0988; 0.0938; 0.0907; 0.0897; 0.0907; 0.0938; 0.0988; 0.1317; 0.1251; 0.121; 0.1196; 0.121; 0.1251; 0.1317; 0.1646; 0.1564; 0.1512; 0.1494; 0.1512; 0.1564; 0.1646; 0.1975; 0.1876; 0.1814; 0.1793; 0.1814; 0.1876; 0.1975; 0; 0.0329; 0.0313; 0; 0.0302; 0; 0.0299; 0; 0.0302; 0; 0.0313; 0; 0.0329; 0; 0.0658; 0.0625; 0.0605; 0.0598; 0.0605; 0.0625; 0.0658; 0.0988; 0.0938; 0.0907; 0.0897; 0.0907; 0.0938; 0.0988; 0.1317; 0.1251; 0.121; 0.1196; 0.121; 0.1251; 0.1317; 0.1646; 0.1564; 0.1512; 0.1494; 0.1512; 0.1564; 0.1646; 0.1975; 0.1876; 0.1814; 0.1793; 0.1814; 0.1876; 0.1975] '|u| en cada nudo [mm]
q_m = [0, 0]
#show
#modelo3d(X_m, S_m, B_m, w_m, q_m)

### 8e · Corte 2D: la tensión σ_x en la membrana, Q4 de un elemento (2D)
#: σ_x = D_c·∂u/∂x con u = Σ N_i·u_i: es **lineal en y y constante en x** (MPa). x = posición [m], y = altura [m]; pasa el cursor:
#map(0*x + 1.7857*(1.6667*y - 1), [0 1.2], [0 1.2])
#: Y la teoría de vigas para el mismo voladizo, σ_x = M(x)·(y − b/2)/I con M = P·(a − x) (MPa):
#map(6.9444*(1.2 - x)*(y - 0.6), [0 1.2], [0 1.2])
#: El Q4 de un elemento da en el empotramiento **1.79 MPa** cuando la viga da **5.0 MPa**: no ve que el momento crece hacia el apoyo. Es el mismo «demasiado rígido» de la flecha. La forma débil no se equivoca: la **familia** de funciones (bilineal) es pobre. Se arregla con más elementos o enriqueciendo u (giro en los lados del ITW, modos incompatibles).

## 9 · Para recordar
#: **Forma fuerte** = la ecuación diferencial en cada punto (div σ + f = 0, σ simétrica, ε y ψ desde ∇u, σ = C·ε) + bordes. Pide derivadas segundas.
#: **Forma débil** = × δu, ∫, por partes (teorema de la divergencia): la derivada pasa a δu, el borde de Neumann entra solo (natural), el de Dirichlet se impone (esencial). Solo pide derivadas primeras → basta que la curva no se corte (rectas por tramos) → elementos finitos.
#: **Es el principio de los trabajos virtuales** y la condición de mínimo de la **energía potencial**. Al meter u = N·uₑ sale **K = ∫BᵀDB dV**: K = EA/L·[1, −1; −1, 1] en la barra, ∫BᵀDB t dA en el Q4 (igual al script a 4 decimales).
#: **ITW** = la misma forma débil + un campo de giro ψ independiente + **½γ∫(skew∇u − ψ)²**. Derivando respecto a cada incógnita vuelven las 4 ecuaciones fuertes (τ = 0 → σ simétrica; ψ = skew∇u; div σ + f = 0; σ = C·ε). γ = μ estabiliza sin cambiar la solución continua.
#: **Fuentes:** A. Ibrahimbegovic, R. L. Taylor, E. L. Wilson, *A robust quadrilateral membrane finite element with drilling degrees of freedom*, IJNME 30 (1990) 445-457, **págs. 446-449, ecs. (1)-(19), (24)**; T. J. R. Hughes, F. Brezzi, *On drilling degrees of freedom*, CMAME 72 (1989) 105-121; D. J. Allman, *A compatible triangular element including vertex rotations*, Comput. Struct. 19 (1984); T. J. R. Hughes, *The Finite Element Method*, 1987, cap. 1-2 (forma fuerte/débil de la barra, teorema de la divergencia); O. C. Zienkiewicz, R. L. Taylor, *The Finite Element Method*, vol. 1.
