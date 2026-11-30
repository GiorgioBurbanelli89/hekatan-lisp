# SAP2000 · Verificación 2-005 · Placa rectangular con carga uniforme y carga puntual: DKE de Wilson contra SAP2000 Thin y Timoshenko
#numerico
#: Problema del manual de verificación de SAP2000 24 (Analysis › Shells › **Example 2-005**, p. 1-11), de **MacNeal y Harder (1985)**. Una placa de 2 in de ancho y 2 in o 10 in de largo, **apoyada** o **empotrada** en los 4 bordes, con carga **uniforme** o **puntual en el centro**. Se modela un cuarto de placa (simetría) con mallas de 4 × 4 y 16 × 16: 8 modelos (A…H) × 2 cargas = **16 flechas del centro**.
#: **¿Qué sé?** Geometría, material, cargas y mallas (manual p. 1-2). **¿Qué quiero?** La flecha del centro en los 16 casos. **¿Qué exijo?** Que el DKE de Wilson (= Shell-Thin de SAP2000) dé los **mismos números que SAP2000**, y que al refinar se acerque a Timoshenko. **¿Qué sale?** La tabla de 16 filas. **¿Para qué?** Para saber cuánto se equivoca una malla gruesa y por qué la carga puntual necesita más elementos que la uniforme.

## 1 · Datos (manual, p. 1)
E = 17472000 'módulo de elasticidad [lb/in²]
ν = 0.3 'coeficiente de Poisson
h = 0.0001 'espesor [in]
q = 0.0001 'carga uniforme [lb/in²]
P = 0.0004 'carga puntual en el centro de la placa entera [lb] (al cuarto de placa va P/4)
a = 2 'ancho de la placa [in] (lado corto)

## 2 · El objeto: la placa, el cuarto que se modela, los apoyos y las cargas
#dibujo("Placa de 2 × 2 in (o 2 × 10 in) apoyada o empotrada en los 4 bordes; se modela el cuarto sombreado; P en el centro (pasa el cursor)", ud = in, escala = auto, cotas = in, alto = 75)
#  rect(0, 0, 2, 2, "media")
#  achurado([1, 2, 2, 1], [1, 1, 2, 2], "terreno")
#  linea(0, 0, 2, 0, "gruesa")
#  linea(2, 0, 2, 2, "gruesa")
#  linea(2, 2, 0, 2, "gruesa")
#  linea(0, 2, 0, 0, "gruesa")
#  linea(1, 0, 1, 2, "fina")
#  linea(0, 1, 2, 1, "fina")
#  circulo(1, 1, 0.05, "rojo")
#  flecha(0.75, 1.35, 0.97, 1.03, "gruesa rojo")
#  texto(0.62, 1.45, "P", 3, "c")
#  texto(1.5, 1.5, "cuarto modelado", 2.4, "c")
#  texto(1.5, 0.5, "q uniforme", 2.4, "c")
#  texto(1.0, 2.15, "borde apoyado o empotrado", 2.4, "c")
#  cota(0, -0.25, 2, -0.25, 0, "a = 2 in")
#  cota(2.25, 0, 2.25, 2, 0, "b = 2 in o 10 in")
#  hover([1, 1.5], [1, 1.5], "x = {#1:2} in, y = {#2:2} in", [1, 1.5], [1, 1.5])
#fin

## 3 · Símbolos: la respuesta de Timoshenko (y por qué se escribe w = α·q·a⁴/D)
#: Rigidez de la placa (Timoshenko y Woinowsky-Krieger 1959, ec. 3, p. 5):
D_s = Simplify{E_s*h_s^3/(12*(1 - n_s^2))}
D_p = E*h^3/(12*(1 - ν^2)) 'rigidez a flexión D = 1.6·10⁻⁶ [lb·in] (manual p. 8)
#: **Análisis dimensional.** La flecha depende de q (o P), a, b y D; la única combinación con unidades de longitud es w = α·q·a⁴/D (o α·P·a²/D), con α que solo depende de b/a y del apoyo. Por eso las tablas de Timoshenko dan α.
#: **Placa apoyada (solución de Lévy, una serie).** Con α_m = m·π·b/(2a), m = 1, 3, 5…:
#: carga uniforme: α = 5/384 − (4/π⁵)·Σ (−1)^{(m−1)/2}/m⁵ · (α_m·tanh α_m + 2)/(2·cosh α_m)
#: carga puntual en el centro (ec. 147, p. 143): α = 1/(2π³)·Σ (1/m³)·(tanh α_m − α_m/cosh² α_m)
#: (Para α_m > 40, tanh α_m = 1 y 1/cosh α_m = 0 a la precisión de la máquina: se usan así para no desbordar cosh².)
#hide
al_q = zeros(2, 1)
al_P = zeros(2, 1)
r_b = [1, 5]
for k = 1:2
  s_q = 0
  s_P = 0
  for i = 1:60
    m = 2*i - 1
    a_m = m*π*r_b(k)/2
    if a_m < 40
      s_q = s_q + (-1)^(i - 1)/m^5*(a_m*tanh(a_m) + 2)/(2*cosh(a_m))
      s_P = s_P + (tanh(a_m) - a_m/cosh(a_m)^2)/m^3
    else
      s_P = s_P + 1/m^3
    end
  end
  al_q(k) = 5/384 - 4/π^5*s_q
  al_P(k) = s_P/(2*π^3)
end
#show
α_q1 = al_q(1) 'α, apoyada, uniforme, b/a = 1 (tabla 8, p. 120: 0.00406)
α_q5 = al_q(2) 'α, apoyada, uniforme, b/a = 5 (tabla 8: 0.01297)
α_P1 = al_P(1) 'α, apoyada, puntual, b/a = 1 (tabla 23, p. 143: 0.01160)
α_P5 = al_P(2) 'α, apoyada, puntual, b/a = 5 (tabla 23: 0.01695)
#: La serie reproduce las tablas; en el caso puntual con b/a = 5 da 0.01696 (el manual usa 0.01695, una cifra de tabla redondeada: 16.95 frente a 16.96 in, 0.06 %). **Placa empotrada:** no hay serie simple; el manual toma α de las tablas 35 (p. 202: 0.00126 y 0.00260) y 37 (p. 206: 0.00560 y 0.00725).
#hide
w_ind = zeros(16, 1)
for i = 1:1
  w_ind(1) = α_q1*q*a^4/D_p
  w_ind(2) = α_P1*P*a^2/D_p
  w_ind(3) = 0.00126*q*a^4/D_p
  w_ind(4) = 0.00560*P*a^2/D_p
  w_ind(5) = α_q5*q*a^4/D_p
  w_ind(6) = α_P5*P*a^2/D_p
  w_ind(7) = 0.00260*q*a^4/D_p
  w_ind(8) = 0.00725*P*a^2/D_p
end
for i = 9:16
  w_ind(i) = w_ind(i - 8)
end
#show
w_A = w_ind(1) 'flecha exacta, apoyada 2 × 2, uniforme [in] (manual: 4.06)
w_C = w_ind(6) 'flecha exacta, apoyada 2 × 10, puntual [in] (manual: 16.95)

## 4 · El elemento: DKE de Wilson (cap. 8, §8.8, ec. 8.21, p. 8-10) = Shell-Thin de SAP2000
#: Giros bilineales + giro normal de lado Δθ = 3/(2L)·(w_j − w_i) − 3/4·(θn_i + θn_j); K = Σ bᵀ·D_b·b·det J con Gauss 2 × 2 (hoja 158, donde se comprueba que es la misma matriz que el DKQ de Batoz a 10⁻¹⁶). GDL [w, θx, θy] = [Uz, Rx, Ry] de SAP2000.
D_b = D_p*[1, ν, 0; ν, 1, 0; 0, 0, (1 - ν)/2] 'matriz momento-curvatura (8.15) [lb·in]
g_p = 1/sqrt(3) 'coordenada de los puntos de Gauss

## 5 · Condiciones de borde del cuarto de placa
#: Cuarto de placa 0 ≤ x ≤ a/2, 0 ≤ y ≤ b/2. Bordes x = 0 e y = 0 = bordes reales; x = a/2 e y = b/2 = ejes de simetría.
#: **Apoyo simple «blando»:** solo w = 0 (el giro queda libre). **Empotrado:** w = θx = θy = 0. **Simetría:** en x = a/2 la pendiente ∂w/∂x = 0 (θy = 0); en y = b/2, ∂w/∂y = 0 (θx = 0), como en el manual (p. 1: Rx restringido en 22, 23, 24; Ry en 10, 15, 20; los dos en 25).
#: **Medido (juez en Python):** con apoyo «duro» (w = 0 y además el giro a lo largo del borde) el modelo C puntual da 18.10 in; con apoyo «blando» da 18.12 in = SAP2000. SAP2000 usa el apoyo blando.

## 6 · Los 8 modelos (A…H) con las 2 cargas
#: Malla regular de n × n rectángulos en el cuarto; carga uniforme repartida a los nudos (área tributaria) y P/4 en el nudo del centro.
b_v = [2, 2, 10, 10, 2, 2, 10, 10] 'largo b de la placa entera en los modelos A…H [in]
n_v = [4, 4, 4, 4, 16, 16, 16, 16] 'elementos por lado del cuarto en A…H
f_v = [0, 1, 0, 1, 0, 1, 0, 1] 'borde: 0 = apoyado, 1 = empotrado
#hide
r_g = [-g_p, g_p, g_p, -g_p]
s_g = [-g_p, -g_p, g_p, g_p]
w_q = zeros(8, 1)
w_P = zeros(8, 1)
L_l = zeros(4, 1)
s_l = zeros(4, 1)
c_l = zeros(4, 1)
for o = 1:8
  n_m = n_v(o)
  d_x = 1/n_m
  d_y = b_v(o)/2/n_m
  X_e = [0, 0; d_x, 0; d_x, d_y; 0, d_y]
  R_t = zeros(4, 12)
  for m = 1:4
    j = m + 1
    if j > 4
      j = 1
    end
    l_x = X_e(j, 1) - X_e(m, 1)
    l_y = X_e(j, 2) - X_e(m, 2)
    L_l(m) = sqrt(l_x^2 + l_y^2)
    s_l(m) = l_y/L_l(m)
    c_l(m) = l_x/L_l(m)
    R_t(m, 3*j - 2) = R_t(m, 3*j - 2) + 1.5/L_l(m)
    R_t(m, 3*m - 2) = R_t(m, 3*m - 2) - 1.5/L_l(m)
    R_t(m, 3*m - 1) = R_t(m, 3*m - 1) - 0.75*s_l(m)
    R_t(m, 3*j - 1) = R_t(m, 3*j - 1) - 0.75*s_l(m)
    R_t(m, 3*m) = R_t(m, 3*m) + 0.75*c_l(m)
    R_t(m, 3*j) = R_t(m, 3*j) + 0.75*c_l(m)
  end
  K_t = zeros(12, 12)
  for p = 1:4
    r = r_g(p)
    s = s_g(p)
    d_N = 0.25*[-(1 - s), 1 - s, 1 + s, -(1 + s); -(1 - r), -(1 + r), 1 + r, 1 - r]
    d_M = [-r*(1 - s), 0.5*(1 - s^2), -r*(1 + s), -0.5*(1 - s^2); -0.5*(1 - r^2), -(1 + r)*s, 0.5*(1 - r^2), -(1 - r)*s]
    J_p = d_N*X_e
    J_i = inv(J_p)
    d_Nx = J_i*d_N
    d_Mx = J_i*d_M
    g_x = zeros(2, 16)
    g_y = zeros(2, 16)
    for k = 1:4
      g_x(:, 3*k - 1) = d_Nx(:, k)
      g_y(:, 3*k) = d_Nx(:, k)
      g_x(:, 12 + k) = s_l(k)*d_Mx(:, k)
      g_y(:, 12 + k) = -c_l(k)*d_Mx(:, k)
    end
    b_16 = [g_y(1, :); -g_x(2, :); g_y(2, :) - g_x(1, :)]
    b_12 = b_16(:, 1:12) + b_16(:, 13:16)*R_t
    K_t = K_t + transpose(b_12)*D_b*b_12*det(J_p)
  end
  n_n = n_m + 1
  n_j = n_n^2
  K = zeros(3*n_j, 3*n_j)
  F_q = zeros(3*n_j, 1)
  F_P = zeros(3*n_j, 1)
  for j = 1:n_m
    for i = 1:n_m
      k = (j - 1)*n_n + i
      g = [3*k - 2:3*k, 3*k + 1:3*k + 3, 3*(k + n_n) + 1:3*(k + n_n) + 3, 3*(k + n_n) - 2:3*(k + n_n)]
      K(g, g) = K(g, g) + K_t
      F_q(3*k - 2) = F_q(3*k - 2) + q*d_x*d_y/4
      F_q(3*k + 1) = F_q(3*k + 1) + q*d_x*d_y/4
      F_q(3*(k + n_n) + 1) = F_q(3*(k + n_n) + 1) + q*d_x*d_y/4
      F_q(3*(k + n_n) - 2) = F_q(3*(k + n_n) - 2) + q*d_x*d_y/4
    end
  end
  F_P(3*n_j - 2) = P/4
  k_r = 10^12*K_t(1, 1)
  for j = 1:n_n
    for i = 1:n_n
      k = (j - 1)*n_n + i
      if i == 1
        K(3*k - 2, 3*k - 2) = K(3*k - 2, 3*k - 2) + k_r
        if f_v(o) == 1
          K(3*k - 1, 3*k - 1) = K(3*k - 1, 3*k - 1) + k_r
          K(3*k, 3*k) = K(3*k, 3*k) + k_r
        end
      end
      if j == 1
        K(3*k - 2, 3*k - 2) = K(3*k - 2, 3*k - 2) + k_r
        if f_v(o) == 1
          K(3*k - 1, 3*k - 1) = K(3*k - 1, 3*k - 1) + k_r
          K(3*k, 3*k) = K(3*k, 3*k) + k_r
        end
      end
      if i == n_n
        K(3*k, 3*k) = K(3*k, 3*k) + k_r
      end
      if j == n_n
        K(3*k - 1, 3*k - 1) = K(3*k - 1, 3*k - 1) + k_r
      end
    end
  end
  U_q = clsolve(K, F_q)
  U_P = clsolve(K, F_P)
  w_q(o) = U_q(3*n_j - 2)
  w_P(o) = U_P(3*n_j - 2)
  if o == 5
    w_E = zeros(n_j, 1)
    x_E = zeros(n_j, 1)
    y_E = zeros(n_j, 1)
    for k = 1:n_j
      w_E(k) = U_q(3*k - 2)
      x_E(k) = d_x*(k - 1 - n_n*floor((k - 1)/n_n))
      y_E(k) = d_y*floor((k - 1)/n_n)
    end
    e_E = zeros(n_m^2, 4)
    for j = 1:n_m
      for i = 1:n_m
        k = (j - 1)*n_n + i
        e_E((j - 1)*n_m + i, 1) = k
        e_E((j - 1)*n_m + i, 2) = k + 1
        e_E((j - 1)*n_m + i, 3) = k + n_n + 1
        e_E((j - 1)*n_m + i, 4) = k + n_n
      end
    end
  end
end
#show
w_qA = w_q(1) 'flecha del centro, modelo A (apoyada 2 × 2, malla 4 × 4), carga uniforme [in]
w_PA = w_P(1) 'flecha del centro, modelo A, carga puntual [in]

## 7 · Gráficas: la flecha del modelo E (apoyada 2 × 2, malla 16 × 16, carga uniforme)
#: **Gráfica 2D · mapa de la flecha** w (in) en el cuarto de placa, interpolada dentro de cada uno de los 256 elementos, con sus bordes; el cursor da el valor. Máximo en el centro (esquina de arriba a la derecha), cero en los bordes apoyados x = 0 e y = 0:
#campo(x_E, y_E, e_E, w_E)
#: **Gráfica 3D · el cuarto de placa deformado** (altura = w/20, en in; arrastra para girar, pasa el cursor):
#hide
X_3 = zeros(289, 3)
for k = 1:289
  X_3(k, 1) = x_E(k)
  X_3(k, 2) = y_E(k)
  X_3(k, 3) = w_E(k)/20
end
e_f = zeros(0, 2)
v_f = zeros(0, 2)
#show
#modelo3d(X_3, e_E, e_f, w_E, v_f)
#: **Gráfica 2D · la exacta de Navier** w(x, y) en la placa entera (solo el primer término de la serie doble: da 4.16 in en el centro, 2.4 % por encima de la serie completa, 4.06 in): w ≈ 16·q·a⁴/(π⁶·D)·sin(π·x/2)·sin(π·y/2)/4, en in:
#map(16*0.0001*16/(π^6*0.0000016)*sin(π*x/2)*sin(π*y/2)/4, [0 2], [0 2])

## 8 · Comparación con el manual de SAP2000 (Thin Plate Option, p. 3-4)
#hide
w_hk = zeros(16, 1)
w_sap = zeros(16, 1)
w_tab = [4.06, 11.94, 1.32, 5.90, 12.86, 18.12, 2.60, 7.79, 4.06, 11.63, 1.27, 5.64, 12.96, 17.15, 2.60, 7.41]
for i = 1:16
  w_sap(i) = w_tab(i)
end
for o = 1:8
  w_hk(2*o - 1) = w_q(o)
  w_hk(2*o) = w_P(o)
end
e_hs = zeros(16, 1)
e_hi = zeros(16, 1)
for i = 1:16
  e_hs(i) = 100*(round(100*w_hk(i))/100 - w_sap(i))/w_sap(i)
  e_hi(i) = 100*(w_hk(i) - w_ind(i))/w_ind(i)
end
#show
#tabla("Modelo · carga","SAP2000 Thin [in]:2","Independiente [in]:4","Hekatan DKE [in]:4","Hekatan redondeado − SAP [%]:2","Hekatan − indep. [%]:2")({"A apoy 2×2 4×4 · q","A · P","B empot 2×2 4×4 · q","B · P","C apoy 2×10 4×4 · q","C · P","D empot 2×10 4×4 · q","D · P","E apoy 2×2 16×16 · q","E · P","F empot 2×2 16×16 · q","F · P","G apoy 2×10 16×16 · q","G · P","H empot 2×10 16×16 · q","H · P"}; w_sap; w_ind; w_hk; e_hs; e_hi)
#: **Lectura.** Las 16 flechas del DKE de Wilson, **redondeadas a 2 decimales como imprime el manual, son las de SAP2000** (columna de diferencia = 0.00 %): el Shell-Thin de SAP2000 es este elemento. Frente a Timoshenko, la malla 4 × 4 se pasa hasta un 7 % con carga puntual (la carga concentrada tiene un gradiente fuerte) y la 16 × 16 queda en 0-2 %.
#: **Opción Thick (p. 5-6).** El Shell-Thick de SAP2000 NO es el DSE de Wilson (hoja 159): con la misma malla el DSE da, por ejemplo, D puntual 8.49 in frente a 5.86 in de SAP2000 Thick (y 7.25 exacta). El manual explica el 5.86 (−19 %) por la torsión del elemento grueso con razón de aspecto 5:1. Ese elemento queda para otro video.
