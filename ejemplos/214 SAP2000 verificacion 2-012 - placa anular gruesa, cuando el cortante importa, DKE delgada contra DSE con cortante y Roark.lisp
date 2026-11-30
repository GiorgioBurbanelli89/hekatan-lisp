# SAP2000 · Verificación 2-012 · Placa anular gruesa: cuándo importa el cortante (DKE delgada contra DSE con cortante y Roark)
#numerico
#: Problema del manual de verificación de SAP2000 24 (Analysis › Shells › **Example 2-012**, p. 1-4), tomado de **Roark y Young (1975), p. 376**. Un anillo de radio interior 1.4 in, exterior 2 in y **espesor 0.5 in**, apoyado en el borde interior, con una carga lineal de 800 lb/in en el círculo de radio 1.8 in. El ancho del anillo (0.6 in) es apenas 1.2 veces su espesor: **placa gruesa**, donde la deformación por cortante ya no es despreciable.
#: **¿Qué sé?** Geometría, material y carga (manual p. 1-2), y que Roark separa la flecha del borde exterior en flexión (−0.00521 in) y cortante (−0.000125 in). **¿Qué quiero?** La flecha del borde exterior. **¿Qué exijo?** Que la placa **delgada** (DKE, sin cortante) dé solo la parte de flexión; que la placa **con cortante** (DSE) dé flexión + cortante; y que el DSE con el cortante 1000 veces más rígido vuelva a la de flexión, como los tres modelos de SAP2000. **¿Qué sale?** La tabla de 3 filas. **¿Para qué?** Para saber cuándo hay que pasar de Shell-Thin a Shell-Thick.

## 1 · Datos (manual, p. 2)
E = 18000000 'módulo de elasticidad [lb/in²]
ν = 0.3 'coeficiente de Poisson
G = E/(2*(1 + ν)) 'módulo de corte [lb/in²] (manual: 6 923 077)
h = 0.5 'espesor [in]
r_i = 1.4 'radio interior, apoyado [in]
r_e = 2 'radio exterior, libre [in]
r_c = 1.8 'radio de la carga lineal [in]
q = 800 'carga lineal [lb/in]

## 2 · El objeto: el anillo, el apoyo y la carga
#dibujo("Placa anular en planta: apoyada en r = 1.4 in (rojo), libre en r = 2 in, carga lineal de 800 lb/in en r = 1.8 in (azul); pasa el cursor", ud = in, escala = auto, alto = 80)
#  circulo(0, 0, 2, "gruesa")
#  circulo(0, 0, 1.4, "gruesa rojo")
#  circulo(0, 0, 1.8, "azul")
#  linea(0, 0, 1.4, 0, "fina")
#  linea(0, 0, 1.273, 1.273, "fina")
#  linea(0, 0, -1.556, -1.257, "fina")
#  texto(0.7, -0.12, "r = 1.4", 2.4, "c")
#  texto(0.55, 0.75, "r = 1.8", 2.4, "c")
#  texto(-0.6, -0.85, "r = 2.0", 2.4, "c")
#  texto(0, 2.2, "espesor h = 0.5 in", 2.4, "c")
#  hover([1.4, 1.8, 2], [0, 0, 0], "r = {#1:2} in", [1.4, 1.8, 2], [0, 0, 0])
#fin
#dibujo("Corte radial: apoyo en r = 1.4 in, carga en r = 1.8 in, borde libre en r = 2 in (la flecha w se mide aquí)", ud = in, escala = auto, cotas = in, alto = 55)
#  rect(1.4, -0.25, 0.6, 0.5, "concreto")
#  poligono(1.4, -0.25, 1.33, -0.4, 1.47, -0.4, "rojo")
#  carga(1.8, 0.55, 1.8, 0.55, 0.3, 0.3, "q = 800 lb/in", "azul", n = 1)
#  flecha(1.8, 0.6, 1.8, 0.27, "gruesa azul")
#  flecha(2.08, 0.2, 2.08, -0.2, "rojo")
#  texto(2.1, -0.32, "w", 2.6, "c")
#  cota(1.4, -0.55, 2, -0.55, 0, "0.6 in")
#  cota(1.2, -0.25, 1.2, 0.25, 0, "h = 0.5 in")
#fin

## 3 · Símbolos: la flecha de flexión (Kirchhoff, placa circular)
#: Sin carga repartida, la placa axisimétrica cumple D·∇²∇²w = 0 con ∇²w = w'' + w'/r (Timoshenko y Woinowsky-Krieger 1959, cap. 3). Su solución general es **w = C₁ + C₂·r² + C₃·ln r + C₄·r²·ln r**. Se comprueba aplicando ∇² dos veces a cada término:
L_1 = Simplify{Partial{Partial{r^2*ln(r) @ r} @ r} + Partial{r^2*ln(r) @ r}/r}
L_2 = Simplify{Partial{Partial{4*ln(r) + 4 @ r} @ r} + Partial{4*ln(r) + 4 @ r}/r}
L_3 = Simplify{Partial{Partial{ln(r) @ r} @ r} + Partial{ln(r) @ r}/r}
#: ∇²(r²·ln r) = 4·ln r + 4 y ∇² de eso = 0; ∇²(ln r) = 0 ya a la primera. Momento y cortante radiales: **M_r = −D·(w'' + ν·w'/r)** y **Q_r = −D·(∇²w)'**.
D_p = E*h^3/(12*(1 - ν^2)) 'rigidez a flexión [lb·in]
#: (Filas de la base en r: w = [1, r², ln r, r²·ln r], w' = [0, 2r, 1/r, 2r·ln r + r], M_r/D = −(w'' + ν·w'/r), Q_r/D = [0, 0, 0, −4/r].)
#: Dos tramos (1: 1.4 ≤ r ≤ 1.8, constantes C₁…C₄; 2: 1.8 ≤ r ≤ 2, constantes C₅…C₈) y **8 condiciones**: en r = 1.4, w = 0 y M_r = 0 (apoyo simple); en r = 2, M_r = 0 y Q_r = 0 (borde libre); en r = 1.8, w, w' y M_r continuos y el cortante salta la carga: Q_r = −q justo antes de la carga (después vale 0).
#hide
x_v = [r_i, r_c, r_e]
B_w = zeros(3, 4)
B_d = zeros(3, 4)
B_M = zeros(3, 4)
B_Q = zeros(3, 4)
for k = 1:3
  x = x_v(k)
  B_w(k, 1) = 1
  B_w(k, 2) = x^2
  B_w(k, 3) = ln(x)
  B_w(k, 4) = x^2*ln(x)
  B_d(k, 2) = 2*x
  B_d(k, 3) = 1/x
  B_d(k, 4) = 2*x*ln(x) + x
  B_M(k, 2) = -2 - ν*2
  B_M(k, 3) = 1/x^2 - ν/x^2
  B_M(k, 4) = -(2*ln(x) + 3) - ν*(2*ln(x) + 1)
  B_Q(k, 4) = -4/x
end
A_s = zeros(8, 8)
B_s = zeros(8, 1)
for c = 1:4
  A_s(1, c) = B_w(1, c)
  A_s(2, c) = B_M(1, c)
  A_s(3, c + 4) = B_M(3, c)
  A_s(4, c + 4) = B_Q(3, c)
  A_s(5, c) = B_w(2, c)
  A_s(5, c + 4) = -B_w(2, c)
  A_s(6, c) = B_d(2, c)
  A_s(6, c + 4) = -B_d(2, c)
  A_s(7, c) = B_M(2, c)
  A_s(7, c + 4) = -B_M(2, c)
  A_s(8, c) = B_Q(2, c)
end
B_s(8) = -q/D_p
#show
C_v = lsolve(A_s, B_s)
w_b = B_w(3, 1)*C_v(5) + B_w(3, 2)*C_v(6) + B_w(3, 3)*C_v(7) + B_w(3, 4)*C_v(8) 'flecha de flexión del borde exterior [in] (Roark: −0.00521)
#: **La parte de cortante.** El anillo es isostático: Q_r sale del equilibrio, Q_r·r = −q·r_c entre el apoyo y la carga, y 0 fuera. La distorsión es γ = Q_r/(κ·G·h) con κ = 5/6 (el mismo de D₄₄ = 5·E·h/(12·(1 + ν)) de Wilson, ec. 8.15), y w_s = ∫ γ dr:
w_ss = Simplify{q_s*r_s/(k_s*G_s*h_s)*Integral{1/r @ r = a_s : r_s}}
w_s = -6/5*q*r_c*ln(r_c/r_i)/(G*h) 'flecha de cortante del borde exterior [in] (Roark: −0.000125)
w_t = w_b + w_s 'flecha total, flexión + cortante [in] (Roark: −0.00534)
#: La flexión es el 97.6 % y el cortante el 2.4 %: en una placa delgada el cortante sería del orden de (h/L)² y no se vería.

## 4 · Los elementos finitos: una cuña de la malla 6 × 96 de SAP2000
#: SAP2000 usa 6 elementos en el radio y 96 en la vuelta (Δθ = 3.75°). Como todo es axisimétrico, basta **una cuña de 6 elementos** con condiciones de simetría en sus dos bordes radiales: allí la pendiente en la dirección de la vuelta es nula, o sea el **vector giro (θx, θy) no tiene componente radial**: θx·cos φ + θy·sin φ = 0 (φ = ángulo del borde). Se impone con un resorte de penalización k_p = 10⁶·max K_ii en esa dirección (comprobado con el juez en Python: la cuña da lo mismo que la malla entera de 96 × 6; con 10⁸ o más se pierden cifras).
#: Carga: el manual la pone en barras ficticias sin rigidez a lo largo de r = 1.8; cada cuerda de largo 2·r_c·sin(Δθ/2) lleva q·cuerda, mitad a cada nudo.
n_r = 6 'elementos en el radio
d_φ = 2*π/96 'ángulo de la cuña [rad]
D_b = D_p*[1, ν, 0; ν, 1, 0; 0, 0, (1 - ν)/2] 'matriz momento-curvatura (8.15) [lb·in]
D_s = 5*E*h/(12*(1 + ν))*[1, 0; 0, 1] 'matriz cortante-distorsión (8.15) [lb/in]
g_p = 1/sqrt(3) 'coordenada de los puntos de Gauss
#hide
r_g = [-g_p, g_p, g_p, -g_p]
s_g = [-g_p, -g_p, g_p, g_p]
n_n = n_r + 1
XY = zeros(2*n_n, 2)
for i = 1:n_n
  r = r_i + (r_e - r_i)*(i - 1)/n_r
  XY(i, 1) = r
  XY(i + n_n, 1) = r*cos(d_φ)
  XY(i + n_n, 2) = r*sin(d_φ)
end
w_fe = zeros(3, 1)
w_rad = zeros(n_n, 3)
L_l = zeros(4, 1)
s_l = zeros(4, 1)
c_l = zeros(4, 1)
B_16 = zeros(12, 16)
S_16 = zeros(8, 16)
d_J = zeros(4, 1)
X_e = zeros(4, 2)
f_s = [0, 1, 1000]
for o = 1:3
  K = zeros(6*n_n, 6*n_n)
  for e = 1:n_r
    c_n = [e, e + 1, e + 1 + n_n, e + n_n]
    for a = 1:4
      X_e(a, 1) = XY(c_n(a), 1)
      X_e(a, 2) = XY(c_n(a), 2)
    end
    R_t = zeros(4, 12)
    G_l = zeros(4, 16)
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
      G_l(m, 3*j - 2) = G_l(m, 3*j - 2) + 1/L_l(m)
      G_l(m, 3*m - 2) = G_l(m, 3*m - 2) - 1/L_l(m)
      G_l(m, 3*m - 1) = G_l(m, 3*m - 1) - s_l(m)/2
      G_l(m, 3*j - 1) = G_l(m, 3*j - 1) - s_l(m)/2
      G_l(m, 3*m) = G_l(m, 3*m) + c_l(m)/2
      G_l(m, 3*j) = G_l(m, 3*j) + c_l(m)/2
      G_l(m, 12 + m) = -2/3
    end
    G_n = zeros(8, 16)
    for i = 1:4
      k = i - 1
      if k < 1
        k = 4
      end
      d_t = c_l(i)*s_l(k) - c_l(k)*s_l(i)
      I_t = [s_l(k), -s_l(i); -c_l(k), c_l(i)]/d_t
      G_n(2*i - 1:2*i, :) = I_t*[G_l(i, :); G_l(k, :)]
    end
    K_e = zeros(12, 12)
    for p = 1:4
      r = r_g(p)
      s = s_g(p)
      N_b = 0.25*[(1 - r)*(1 - s), (1 + r)*(1 - s), (1 + r)*(1 + s), (1 - r)*(1 + s)]
      d_N = 0.25*[-(1 - s), 1 - s, 1 + s, -(1 + s); -(1 - r), -(1 + r), 1 + r, 1 - r]
      d_M = [-r*(1 - s), 0.5*(1 - s^2), -r*(1 + s), -0.5*(1 - s^2); -0.5*(1 - r^2), -(1 + r)*s, 0.5*(1 - r^2), -(1 - r)*s]
      J_p = d_N*X_e
      J_i = inv(J_p)
      d_Nx = J_i*d_N
      d_Mx = J_i*d_M
      g_x = zeros(2, 16)
      g_y = zeros(2, 16)
      b_s = zeros(2, 16)
      for k = 1:4
        g_x(:, 3*k - 1) = d_Nx(:, k)
        g_y(:, 3*k) = d_Nx(:, k)
        g_x(:, 12 + k) = s_l(k)*d_Mx(:, k)
        g_y(:, 12 + k) = -c_l(k)*d_Mx(:, k)
        b_s = b_s + N_b(k)*G_n(2*k - 1:2*k, :)
      end
      b_16 = [g_y(1, :); -g_x(2, :); g_y(2, :) - g_x(1, :)]
      b_12 = b_16(:, 1:12) + b_16(:, 13:16)*R_t
      K_e = K_e + transpose(b_12)*D_b*b_12*det(J_p)
      B_16(3*p - 2:3*p, :) = b_16
      S_16(2*p - 1:2*p, :) = b_s
      d_J(p) = det(J_p)
    end
    if o > 1
      A_e = sum(d_J)
      b_m = zeros(3, 4)
      for p = 1:4
        b_m = b_m + B_16(3*p - 2:3*p, 13:16)*d_J(p)/A_e
      end
      K_16 = zeros(16, 16)
      for p = 1:4
        b_k = B_16(3*p - 2:3*p, :)
        b_k(:, 13:16) = b_k(:, 13:16) - b_m
        b_s = S_16(2*p - 1:2*p, :)
        K_16 = K_16 + (transpose(b_k)*D_b*b_k + transpose(b_s)*(f_s(o)*D_s)*b_s)*d_J(p)
      end
      K_e = K_16(1:12, 1:12) - K_16(1:12, 13:16)*inv(K_16(13:16, 13:16))*K_16(13:16, 1:12)
    end
    g = [3*c_n(1) - 2:3*c_n(1), 3*c_n(2) - 2:3*c_n(2), 3*c_n(3) - 2:3*c_n(3), 3*c_n(4) - 2:3*c_n(4)]
    K(g, g) = K(g, g) + K_e
  end
  k_m = 0
  for i = 1:6*n_n
    if K(i, i) > k_m
      k_m = K(i, i)
    end
  end
  k_p = 10^6*k_m
  for i = 1:n_n
    K(3*i - 1, 3*i - 1) = K(3*i - 1, 3*i - 1) + k_p
    k = i + n_n
    K(3*k - 1, 3*k - 1) = K(3*k - 1, 3*k - 1) + k_p*cos(d_φ)^2
    K(3*k - 1, 3*k) = K(3*k - 1, 3*k) + k_p*cos(d_φ)*sin(d_φ)
    K(3*k, 3*k - 1) = K(3*k, 3*k - 1) + k_p*cos(d_φ)*sin(d_φ)
    K(3*k, 3*k) = K(3*k, 3*k) + k_p*sin(d_φ)^2
  end
  F = zeros(6*n_n, 1)
  i_c = round((r_c - r_i)/(r_e - r_i)*n_r) + 1
  F(3*i_c - 2) = -q*r_c*sin(d_φ/2)
  F(3*(i_c + n_n) - 2) = -q*r_c*sin(d_φ/2)
  f_i = zeros(6*n_n - 2, 1)
  for i = 2:3*n_n
    f_i(i - 1) = i
  end
  for i = 3*n_n + 2:6*n_n
    f_i(i - 2) = i
  end
  u_f = clsolve(K(f_i, f_i), F(f_i))
  U = zeros(6*n_n, 1)
  for i = 1:6*n_n - 2
    U(f_i(i)) = u_f(i)
  end
  w_fe(o) = U(3*n_n - 2)
  for i = 1:n_n
    w_rad(i, o) = U(3*i - 2)
  end
end
#show
w_DKE = w_fe(1) 'flecha del borde exterior, DKE (placa delgada) [in]
w_DSE = w_fe(2) 'flecha del borde exterior, DSE (con cortante) [in]
w_DSE1000 = w_fe(3) 'flecha del borde exterior, DSE con D₄₄ = D₅₅ × 1000 [in]

## 5 · Gráficas: el anillo entero (la cuña girada 96 veces)
#: **Gráfica 2D · mapa de la flecha** w del DSE (en milésimas de in) sobre la malla 6 × 96 de SAP2000, interpolada en cada elemento y con sus bordes; el cursor da el valor. Es un problema axisimétrico: los colores son anillos.
#hide
n_t = 96
X_a = zeros(n_n*n_t, 1)
Y_a = zeros(n_n*n_t, 1)
W_a = zeros(n_n*n_t, 1)
X_3 = zeros(n_n*n_t, 3)
E_a = zeros(n_r*n_t, 4)
for j = 1:n_t
  φ = (j - 1)*d_φ
  for i = 1:n_n
    k = (j - 1)*n_n + i
    r = r_i + (r_e - r_i)*(i - 1)/n_r
    X_a(k) = r*cos(φ)
    Y_a(k) = r*sin(φ)
    W_a(k) = 1000*w_rad(i, 2)
    X_3(k, 1) = X_a(k)
    X_3(k, 2) = Y_a(k)
    X_3(k, 3) = 40*w_rad(i, 2)
  end
  j_2 = j + 1
  if j_2 > n_t
    j_2 = 1
  end
  for i = 1:n_r
    E_a((j - 1)*n_r + i, 1) = (j - 1)*n_n + i
    E_a((j - 1)*n_r + i, 2) = (j - 1)*n_n + i + 1
    E_a((j - 1)*n_r + i, 3) = (j_2 - 1)*n_n + i + 1
    E_a((j - 1)*n_r + i, 4) = (j_2 - 1)*n_n + i
  end
end
e_f = zeros(0, 2)
v_f = zeros(0, 2)
#show
#campo(X_a, Y_a, E_a, W_a)
#: **Gráfica 3D · el anillo deformado** (DSE; altura = 40·w, color = w en milésimas de in): un cono invertido que gira alrededor del apoyo interior. Arrastra para girar, pasa el cursor:
#modelo3d(X_3, E_a, e_f, W_a, v_f)
#: **La flecha a lo largo del radio**, nudo a nudo (r = 1.4 … 2.0 in), en milésimas de in: delgada (DKE), con cortante (DSE) y con cortante × 1000:
#hide
r_v = zeros(n_n, 1)
w_1 = zeros(n_n, 1)
w_2 = zeros(n_n, 1)
w_3 = zeros(n_n, 1)
for i = 1:n_n
  r_v(i) = r_i + (r_e - r_i)*(i - 1)/n_r
  w_1(i) = 1000*w_rad(i, 1)
  w_2(i) = 1000*w_rad(i, 2)
  w_3(i) = 1000*w_rad(i, 3)
end
#show
#tabla("r [in]:2","DKE w [10⁻³ in]:4","DSE w [10⁻³ in]:4","DSE ×1000 w [10⁻³ in]:4")(r_v; w_1; w_2; w_3)
#: Y las curvas exactas de esta hoja (x = r en in, w en 10⁻³ in; con las C₁…C₈ de la sección 3 y el cortante w_s(r) = −1.2·q·r_c·ln(r/1.4)/(G·h) hasta r = 1.8): flexión (Kirchhoff) y flexión + cortante (Mindlin); los puntos son los nudos del DSE. Pasa el cursor:
#fplot(flexion = 1000*((0.00737022 - 0.00349121*x^2 - 0.00499209*ln(x) + 0.0017472*x^2*ln(x))*(1 - sign(x - 1.8))/2 + (0.00503671 - 0.00071703*x^2 - 0.01065302*ln(x))*(1 + sign(x - 1.8))/2), flexion_mas_cortante = 1000*((0.00737022 - 0.00349121*x^2 - 0.00499209*ln(x) + 0.0017472*x^2*ln(x))*(1 - sign(x - 1.8))/2 + (0.00503671 - 0.00071703*x^2 - 0.01065302*ln(x))*(1 + sign(x - 1.8))/2 - 0.0004992*ln((x + (1.8 - x)*(1 + sign(x - 1.8))/2)/1.4)), puntos = [1.4 0; 1.5 -0.9499; 1.6 -1.8786; 1.7 -2.7868; 1.8 -3.6748; 1.9 -4.5164; 2.0 -5.3427], [1.4 2])

## 6 · Comparación con el manual de SAP2000 (p. 3)
#hide
w_sap = zeros(3, 1)
w_ind = zeros(3, 1)
w_hk = zeros(3, 1)
w_ro = zeros(3, 1)
for i = 1:1
  w_sap(1) = -0.00522
  w_sap(2) = -0.00534
  w_sap(3) = -0.00521
  w_ro(1) = -0.00521
  w_ro(2) = -0.00534
  w_ro(3) = -0.00521
  w_ind(1) = w_b
  w_ind(2) = w_t
  w_ind(3) = w_b
  w_hk(1) = w_fe(1)
  w_hk(2) = w_fe(2)
  w_hk(3) = w_fe(3)
end
#show
#tabla("Modelo","SAP2000 [in]:5","Roark (manual) [in]:5","Independiente (esta hoja) [in]:7","Hekatan [in]:7")({"A Thin · DKE","A Thick · DSE","B Thick × 1000 · DSE × 1000"}; w_sap; w_ro; w_ind; w_hk)
#: **Lectura.** La placa delgada (DKE = Shell-Thin) da −0.0052171 in: la flexión exacta es −0.0052155 (+0.03 %) y SAP2000 imprime −0.00522. La placa con cortante (DSE) da −0.0053427: la exacta flexión + cortante es −0.0053410 (+0.03 %) y SAP2000 Thick imprime −0.00534. Con el cortante × 1000 el DSE vuelve a la flexión (−0.0052175); SAP2000 imprime −0.00521 (su Thick es otro elemento, hoja 159; la diferencia es de 1 en la tercera cifra).
#: **Regla práctica.** El cortante agrega 0.000125 in, un 2.4 %, cuando el ancho libre es del orden del espesor (aquí 0.6/0.5). En losas de edificio (L/h ≈ 30) el cortante es del orden de (h/L)², décimas de por ciento: por eso allí se usa Shell-Thin.
