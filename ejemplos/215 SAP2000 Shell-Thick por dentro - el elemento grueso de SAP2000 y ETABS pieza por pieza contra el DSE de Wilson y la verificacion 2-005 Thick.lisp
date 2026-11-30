# SAP2000 · Shell-Thick por dentro: el elemento grueso de SAP2000 y ETABS, pieza por pieza contra el DSE de Wilson, y la verificación 2-005 Thick
#numerico
#: En la hoja 213 el Shell-**Thin** de SAP2000 resultó ser el DKE de Wilson (16 de 16 flechas). Pero el Shell-**Thick** no es el DSE de Wilson (hojas 159 y 214): en el modelo D con carga puntual el DSE da 8.49 in y SAP2000 Thick 5.86 in. Esta hoja escribe el elemento grueso de SAP2000 y ETABS y lo prueba en el mismo problema 2-005 (manual de verificación de SAP2000, Analysis › Shells › **Example 2-005**, tablas «Thick Plate Option», p. 5-6).
#: **¿Qué sé?** El DSE de Wilson (cap. 8: giros de lado, cortante de lado ec. 8.7, condensación) y una formulación del Shell-Thick **identificada y verificada contra la matriz de rigidez de ETABS 19 / SAP2000** en unos 140 elementos (cuadrados, rectángulos de 0.5 a 10 de largo, trapecios y cuadriláteros irregulares, ν de 0 a 0.45, t de 0.001 a 2): diferencia 10⁻¹² %. **¿Qué quiero?** Ver en qué se diferencia del DSE y qué flechas da en 2-005. **¿Qué exijo?** Los números de la columna Thick del manual, sin ajustar nada. **¿Qué sale?** Las 4 piezas del elemento y la tabla de 16 flechas Thick: manual, SAP2000 24 corrido, exacta, este elemento y el DSE. **¿Para qué?** Para saber qué calcula SAP2000 cuando se elige Shell-Thick y por qué se equivoca más con elementos alargados.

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

## 3 · Símbolos: las 4 piezas del Shell-Thick, cada una contra el DSE de Wilson
#: Los dos elementos parten de lo mismo: placa de Reissner-Mindlin, w bilineal en los 4 nudos, curvaturas **ψxx = θy,x · ψyy = −θx,y · ψxy = θy,y − θx,x** (Wilson ec. 8.10) y cortantes de **lado** (ec. 8.7). GDL por nudo [w, θx, θy] = [Uz, Rx, Ry] de SAP2000. Cambian 4 cosas.
#: **Pieza 1 · El campo de giros.** DSE: 4 funciones bilineales + 4 jerárquicas de lado N₅…N₈ con **un** giro, el normal al lado (16 GDL). Shell-Thick: las mismas 4 + 4 de lado + una **burbuja** N₉, y cada una con **dos** componentes (θx, θy): 9 × 2 = 18 GDL de giro + 4 de w = **22 GDL**, de los que se condensan los 10 internos. La de lado (en el lado 1, s = −1) y la burbuja:
N_5 = Simplify{(1 - r^2)*(1 - s)/2}
N_9 = Simplify{(1 - r^2)*(1 - s^2)}
#: El 2/3 de la ec. 8.7 es la media de N₅ a lo largo de su lado (vale 1 en el medio y 0 en las esquinas): un giro de lado θ_k aporta al cortante del lado su media,
I_5 = Simplify{θ_k*Integral{(1 - r^2)/2 @ r = -1 : 1}}
#: **Pieza 2 · El cortante.** Los dos usan los 4 cortantes de lado de Wilson (8.7), ahora con las 2 componentes del giro de lado: γ_k = (w_j − w_i)/L − (sin α/2)·(θx_i + θx_j) + (cos α/2)·(θy_i + θy_j) − (2/3)·sin α·θx_k + (2/3)·cos α·θy_k. El DSE pasa a los nudos (ec. 8.8-8.9) y luego interpola bilineal. El Shell-Thick los interpola en **covariantes**, como el MITC4 de Dvorkin y Bathe (1984): γ_ξ entre el lado de abajo (γ_b) y el de arriba (γ_t), γ_η entre el izquierdo (γ_L) y el derecho (γ_R):
γ_ξ = Simplify{(g_b*(1 - s) + g_t*(1 + s))/2}
γ_η = Simplify{(g_L*(1 - r) + g_R*(1 + r))/2}
#: O sea γ_ξ = A + b·η y γ_η = C + d·ξ, con b = (γ_t − γ_b)/2 y d = (γ_R − γ_L)/2. El MITC4 usa b y d por separado; el Shell-Thick usa **la media de los dos en ambos**: m = (b + d)/2, γ_ξ = A + m·η, γ_η = C + m·ξ (parte lineal **simetrizada**). Después [γxz; γyz] = J⁻¹·[γ_ξ; γ_η].
#: **Pieza 3 · La penalización de la divergencia.** Al simetrizar el cortante aparece un mecanismo: el giro «de remolino» θ = (x − x_c, y − y_c) con w = 0 no curva la placa y no tiene cortante simetrizado. Sus curvaturas (θx = x, θy = y):
ψ_xy = Partial{y_f @ y_f} - Partial{x_f @ x_f}
ψ_xx = Partial{y_f @ x_f}
#: pero su **divergencia** no es cero:
d_v = Partial{x_f @ x_f} + Partial{y_f @ y_f}
#: El Shell-Thick suma 1000·(D₁₁ + D₂₂ + D₃₃)·∫ (θx,x + θy,y)² dA, que le da energía a ese modo. Con D₁₁ = D₂₂ = D y D₃₃ = D·(1 − ν)/2:
c_s = Simplify{1000*D_f*(1 + 1 + (1 - n_f)/2)}
#: El DSE no tiene esta pieza. Consecuencia medida en ETABS 19: no se va con el espesor, y en t/L = 0.001 el Shell-Thick sale **0.74 % más rígido** que el Shell-Thin (cociente 0.99257, igual en ETABS): no hay que exigir «Mindlin ≥ Kirchhoff».
#: **Pieza 4 · Integración, B-barra y condensación.** DSE: 2 × 2 puntos de Gauss. Shell-Thick: **8 puntos**, 4 en (±√(7/9), ±√(7/9)) con peso 9/49 y 4 en (0, ±√(7/15)), (±√(7/15), 0) con peso 40/49 (exacta hasta grado 5). Los dos restan a las columnas internas su media de curvatura (B-barra, Wilson ec. 8.17, para pasar el patch test) y condensan: K = K₁₁ − K₁₂·K₂₂⁻¹·K₂₁. Comprobación de la regla (las integrales exactas en el cuadrado son 4, 4/3, 4/5 y 4/9):
a_7 = sqrt(7/9) 'coordenada de las 4 esquinas de la regla
b_7 = sqrt(7/15) 'coordenada de los 4 puntos medios
S_0 = 4*9/49 + 4*40/49 '∫ 1 dA = 4
S_2 = 4*9/49*a_7^2 + 2*40/49*b_7^2 '∫ ξ² dA = 4/3
S_4 = 4*9/49*a_7^4 + 2*40/49*b_7^4 '∫ ξ⁴ dA = 4/5
S_22 = 4*9/49*a_7^4 '∫ ξ²·η² dA = 4/9
#: **Resumen.** DSE de Wilson: 16 GDL, giro de lado normal, cortante a los nudos, 2 × 2 puntos, sin penalización. Shell-Thick de SAP2000/ETABS: 22 GDL (lado con 2 componentes + burbuja), cortante covariante simetrizado, 8 puntos, penalización 1000·(D₁₁ + D₂₂ + D₃₃) de la divergencia. Fuentes: Wilson (2005) cap. 8 (ec. 8.7, 8.10, 8.15, 8.17, 8.19); Dvorkin y Bathe (1984) para el cortante covariante; la simetrización, las 2 componentes, la burbuja, la penalización y la regla de 8 puntos son las que reproducen la K de ETABS/SAP2000 a 10⁻¹² %.

## 4 · Las matrices del material
D_p = E*h^3/(12*(1 - ν^2)) 'rigidez a flexión D = 1.6·10⁻⁶ [lb·in]
D_b = D_p*[1, ν, 0; ν, 1, 0; 0, 0, (1 - ν)/2] 'matriz momento-curvatura (8.15) [lb·in]
D_s = 5*E*h/(12*(1 + ν))*[1, 0; 0, 1] 'matriz cortante-distorsión (8.15) [lb/in]
c_p = 1000*(D_b(1, 1) + D_b(2, 2) + D_b(3, 3)) 'coeficiente de la penalización de la divergencia [lb·in]
g_p = 1/sqrt(3) 'puntos de Gauss 2 × 2 del DSE

## 5 · La exacta (Timoshenko y Woinowsky-Krieger 1959; hoja 213)
#: Placa apoyada: serie de Lévy (tabla 8 y ec. 147); empotrada: tablas 35 y 37. Para una placa de h = 0.0001 in el cortante no cambia la exacta: es la misma para Thin y Thick (el manual usa la misma columna «Independent»).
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
w_ind = zeros(16, 1)
for i = 1:1
  w_ind(1) = al_q(1)*q*a^4/D_p
  w_ind(2) = al_P(1)*P*a^2/D_p
  w_ind(3) = 0.00126*q*a^4/D_p
  w_ind(4) = 0.00560*P*a^2/D_p
  w_ind(5) = al_q(2)*q*a^4/D_p
  w_ind(6) = al_P(2)*P*a^2/D_p
  w_ind(7) = 0.00260*q*a^4/D_p
  w_ind(8) = 0.00725*P*a^2/D_p
end
for i = 9:16
  w_ind(i) = w_ind(i - 8)
end
#show
w_Dx = w_ind(8) 'flecha exacta, empotrada 2 × 10, puntual [in] (manual: 7.25)

## 6 · Los 8 modelos (A…H) con el Shell-Thick y con el DSE
#: Malla regular de n × n rectángulos en el cuarto 0 ≤ x ≤ 1, 0 ≤ y ≤ b/2. **Apoyo simple «blando»** (solo w = 0, como SAP2000; hoja 213), empotrado w = θx = θy = 0, simetría θy = 0 en x = 1 y θx = 0 en y = b/2, **pero no en los 2 nudos de esquina donde el borde apoyado toca el eje de simetría** (x = 1, y = 0 y x = 0, y = b/2): así está el archivo del manual («Example 2-005a…h», tabla de restricciones; en la malla 4 × 4 el nudo 5 solo tiene U3 y el 21 no tiene R1). Carga uniforme por área tributaria y P/4 en el nudo del centro. Todos los elementos de un modelo son iguales: la K del elemento se calcula una vez, con las 4 piezas de la sección 3 (Shell-Thick) y con el DSE de la hoja 214.
b_v = [2, 2, 10, 10, 2, 2, 10, 10] 'largo b de la placa entera en los modelos A…H [in]
n_v = [4, 4, 4, 4, 16, 16, 16, 16] 'elementos por lado del cuarto en A…H
f_v = [0, 1, 0, 1, 0, 1, 0, 1] 'borde: 0 = apoyado, 1 = empotrado
#hide
r_8 = [-a_7, a_7, a_7, -a_7, 0, b_7, 0, -b_7]
s_8 = [-a_7, -a_7, a_7, a_7, -b_7, 0, b_7, 0]
w_8 = [9/49, 9/49, 9/49, 9/49, 40/49, 40/49, 40/49, 40/49]
c_x = [2, 5, 8, 11, 13, 15, 17, 19, 21]
c_y = [3, 6, 9, 12, 14, 16, 18, 20, 22]
r_g = [-g_p, g_p, g_p, -g_p]
s_g = [-g_p, -g_p, g_p, g_p]
w_q = zeros(8, 2)
w_P = zeros(8, 2)
L_l = zeros(4, 1)
s_l = zeros(4, 1)
c_l = zeros(4, 1)
for o = 1:8
  n_m = n_v(o)
  d_x = 1/n_m
  d_y = b_v(o)/2/n_m
  X_e = [0, 0; d_x, 0; d_x, d_y; 0, d_y]
  B_l = zeros(4, 22)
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
    B_l(m, 3*j - 2) = B_l(m, 3*j - 2) + 1/L_l(m)
    B_l(m, 3*m - 2) = B_l(m, 3*m - 2) - 1/L_l(m)
    B_l(m, 3*m - 1) = B_l(m, 3*m - 1) - s_l(m)/2
    B_l(m, 3*j - 1) = B_l(m, 3*j - 1) - s_l(m)/2
    B_l(m, 3*m) = B_l(m, 3*m) + c_l(m)/2
    B_l(m, 3*j) = B_l(m, 3*j) + c_l(m)/2
    B_l(m, 11 + 2*m) = -2/3*s_l(m)
    B_l(m, 12 + 2*m) = 2/3*c_l(m)
    G_l(m, 3*j - 2) = G_l(m, 3*j - 2) + 1/L_l(m)
    G_l(m, 3*m - 2) = G_l(m, 3*m - 2) - 1/L_l(m)
    G_l(m, 3*m - 1) = G_l(m, 3*m - 1) - s_l(m)/2
    G_l(m, 3*j - 1) = G_l(m, 3*j - 1) - s_l(m)/2
    G_l(m, 3*m) = G_l(m, 3*m) + c_l(m)/2
    G_l(m, 3*j) = G_l(m, 3*j) + c_l(m)/2
    G_l(m, 12 + m) = -2/3
  end
  g_b = B_l(1, :)*L_l(1)/2
  g_t = -B_l(3, :)*L_l(3)/2
  g_R = B_l(2, :)*L_l(2)/2
  g_L = -B_l(4, :)*L_l(4)/2
  A_0 = (g_b + g_t)/2
  C_0 = (g_L + g_R)/2
  m_m = ((g_t - g_b)/2 + (g_R - g_L)/2)/2
  B_c = zeros(24, 22)
  S_c = zeros(16, 22)
  V_c = zeros(16, 22)
  w_J = zeros(8, 1)
  for p = 1:8
    r = r_8(p)
    s = s_8(p)
    d_N = 0.25*[-(1 - s), 1 - s, 1 + s, -(1 + s); -(1 - r), -(1 + r), 1 + r, 1 - r]
    d_M = [-r*(1 - s), 0.5*(1 - s^2), -r*(1 + s), -0.5*(1 - s^2); -0.5*(1 - r^2), -(1 + r)*s, 0.5*(1 - r^2), -(1 - r)*s]
    J_p = d_N*X_e
    J_i = inv(J_p)
    d_Nx = J_i*d_N
    d_Mx = J_i*d_M
    g_9 = J_i*[-2*r*(1 - s^2); -2*s*(1 - r^2)]
    b_k = zeros(3, 22)
    v_d = zeros(2, 22)
    for f = 1:9
      if f < 5
        f_x = d_Nx(1, f)
        f_y = d_Nx(2, f)
      end
      if f > 4
        if f < 9
          f_x = d_Mx(1, f - 4)
          f_y = d_Mx(2, f - 4)
        end
      end
      if f == 9
        f_x = g_9(1)
        f_y = g_9(2)
      end
      b_k(1, c_y(f)) = f_x
      b_k(2, c_x(f)) = -f_y
      b_k(3, c_x(f)) = -f_x
      b_k(3, c_y(f)) = f_y
      v_d(1, c_x(f)) = f_x
      v_d(1, c_y(f)) = f_y
    end
    B_c(3*p - 2:3*p, :) = b_k
    S_c(2*p - 1:2*p, :) = J_i*[A_0 + m_m*s; C_0 + m_m*r]
    V_c(2*p - 1:2*p, :) = v_d
    w_J(p) = w_8(p)*det(J_p)
  end
  b_m = zeros(3, 10)
  for p = 1:8
    b_m = b_m + B_c(3*p - 2:3*p, 13:22)*w_J(p)/sum(w_J)
  end
  K_22 = zeros(22, 22)
  for p = 1:8
    b_k = B_c(3*p - 2:3*p, :)
    b_k(:, 13:22) = b_k(:, 13:22) - b_m
    b_s = S_c(2*p - 1:2*p, :)
    v_d = V_c(2*p - 1:2*p, :)
    K_22 = K_22 + (transpose(b_k)*D_b*b_k + transpose(b_s)*D_s*b_s + c_p*transpose(v_d)*v_d)*w_J(p)
  end
  K_c = K_22(1:12, 1:12) - K_22(1:12, 13:22)*inv(K_22(13:22, 13:22))*K_22(13:22, 1:12)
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
  B_16 = zeros(12, 16)
  S_16 = zeros(8, 16)
  d_J = zeros(4, 1)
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
    B_16(3*p - 2:3*p, :) = [g_y(1, :); -g_x(2, :); g_y(2, :) - g_x(1, :)]
    S_16(2*p - 1:2*p, :) = b_s
    d_J(p) = det(J_p)
  end
  b_d = zeros(3, 4)
  for p = 1:4
    b_d = b_d + B_16(3*p - 2:3*p, 13:16)*d_J(p)/sum(d_J)
  end
  K_16 = zeros(16, 16)
  for p = 1:4
    b_k = B_16(3*p - 2:3*p, :)
    b_k(:, 13:16) = b_k(:, 13:16) - b_d
    b_s = S_16(2*p - 1:2*p, :)
    K_16 = K_16 + (transpose(b_k)*D_b*b_k + transpose(b_s)*D_s*b_s)*d_J(p)
  end
  K_d = K_16(1:12, 1:12) - K_16(1:12, 13:16)*inv(K_16(13:16, 13:16))*K_16(13:16, 1:12)
  n_n = n_m + 1
  n_j = n_n^2
  for t_p = 1:2
    K_t = K_c
    if t_p == 2
      K_t = K_d
    end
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
    k_m = 0
    for i = 1:12
      if K_t(i, i) > k_m
        k_m = K_t(i, i)
      end
    end
    k_r = 10^12*k_m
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
          if j > 1
            K(3*k, 3*k) = K(3*k, 3*k) + k_r
          end
        end
        if j == n_n
          if i > 1
            K(3*k - 1, 3*k - 1) = K(3*k - 1, 3*k - 1) + k_r
          end
        end
      end
    end
    U_q = lsolve(K, F_q)
    U_P = lsolve(K, F_P)
    w_q(o, t_p) = U_q(3*n_j - 2)
    w_P(o, t_p) = U_P(3*n_j - 2)
    if o == 4
      if t_p == 1
        w_D = zeros(n_j, 1)
        x_D = zeros(n_j, 1)
        y_D = zeros(n_j, 1)
        for k = 1:n_j
          w_D(k) = U_P(3*k - 2)
          x_D(k) = d_x*(k - 1 - n_n*floor((k - 1)/n_n))
          y_D(k) = d_y*floor((k - 1)/n_n)
        end
        e_D = zeros(n_m^2, 4)
        for j = 1:n_m
          for i = 1:n_m
            k = (j - 1)*n_n + i
            e_D((j - 1)*n_m + i, 1) = k
            e_D((j - 1)*n_m + i, 2) = k + 1
            e_D((j - 1)*n_m + i, 3) = k + n_n + 1
            e_D((j - 1)*n_m + i, 4) = k + n_n
          end
        end
      end
    end
  end
end
#show
w_DP = w_P(4, 1) 'flecha del centro, modelo D (empotrada 2 × 10, malla 4 × 4), puntual, Shell-Thick [in] (SAP2000 Thick: 5.86)
w_DPd = w_P(4, 2) 'la misma con el DSE de Wilson [in] (exacta: 7.25)

## 7 · Gráficas: el modelo D Thick con carga puntual
#: El cuarto de placa del modelo D: 1 × 5 in, malla 4 × 4 de elementos de 0.25 × 1.25 in (**razón de aspecto 5**), empotrado en x = 0 e y = 0, P/4 en la esquina del centro (arriba a la derecha):
#dibujo("Modelo D: cuarto de placa 1 × 5 in, 16 elementos de 0.25 × 1.25 in, bordes empotrados (rojo), simetría (punteado), P/4 en el centro (pasa el cursor)", ud = in, escala = auto, cotas = in, alto = 90)
#  rect(0, 0, 1, 5, "media")
#  linea(0.25, 0, 0.25, 5, "fina")
#  linea(0.5, 0, 0.5, 5, "fina")
#  linea(0.75, 0, 0.75, 5, "fina")
#  linea(0, 1.25, 1, 1.25, "fina")
#  linea(0, 2.5, 1, 2.5, "fina")
#  linea(0, 3.75, 1, 3.75, "fina")
#  linea(0, 0, 0, 5, "gruesa rojo")
#  linea(0, 0, 1, 0, "gruesa rojo")
#  linea(1, 0, 1, 5, "trazos")
#  linea(0, 5, 1, 5, "trazos")
#  circulo(1, 5, 0.05, "rojo")
#  flecha(0.6, 5.5, 0.97, 5.05, "gruesa rojo")
#  texto(0.45, 5.6, "P/4", 3, "c")
#  texto(-0.3, 2.5, "empotrado", 2.4, "c")
#  texto(1.35, 2.5, "simetría", 2.4, "c")
#  cota(0, -0.3, 1, -0.3, 0, "1 in")
#  cota(1.7, 0, 1.7, 5, 0, "b/2 = 5 in")
#  hover([0.125, 1], [0.625, 5], "x = {#1:3} in, y = {#2:3} in", [0.125, 1], [0.625, 5])
#fin
#: **Gráfica 2D · mapa de la flecha** w (in) del Shell-Thick, interpolada en cada elemento con sus bordes; el cursor da el valor. Máximo en el centro (5.86 in), cero en los bordes empotrados. Con elementos de 1.25 in de largo la flecha **oscila** a lo largo de y (−0.83 in en y = 2.5): la malla es demasiado gruesa para una carga puntual (el DKE y el DSE también oscilan, −0.30 y −0.29 in); la exacta decae sin cambiar de signo apreciable:
#campo(x_D, y_D, e_D, w_D)
#: **Gráfica 2D · la flecha a lo largo del eje de simetría x = 1 in** (y de 0 a 5 in), nudos del Shell-Thick: se ve la oscilación de la malla gruesa (−0.83 in en y = 2.5) antes de subir a 5.86 in en el centro. Pasa el cursor:
#fplot(cero = 0*x, puntos = [0 0; 1.25 0.1922; 2.5 -0.8273; 3.75 1.8696; 5 5.8647], [0 5])
#: **Gráfica 3D · el cuarto de placa deformado** (altura = w/5, en in; arrastra para girar, pasa el cursor):
#hide
X_3 = zeros(25, 3)
for k = 1:25
  X_3(k, 1) = x_D(k)
  X_3(k, 2) = y_D(k)
  X_3(k, 3) = w_D(k)/5
end
e_f = zeros(0, 2)
v_f = zeros(0, 2)
#show
#modelo3d(X_3, e_D, e_f, w_D, v_f)

## 8 · Comparación con el manual de SAP2000 (Thick Plate Option, p. 5-6)
#hide
w_hk = zeros(16, 1)
w_ds = zeros(16, 1)
w_sap = zeros(16, 1)
w_s24 = zeros(16, 1)
w_t24 = [4.03161, 11.60977, 1.24698, 5.37821, 12.86618, 16.26857, 2.59394, 5.86468, 4.0626, 11.60677, 1.26748, 5.61049, 12.96554, 16.91685, 2.60442, 7.11477]
w_tab = [4.03, 11.61, 1.25, 5.38, 12.87, 16.27, 2.59, 5.86, 4.06, 11.61, 1.27, 5.61, 12.97, 16.92, 2.60, 7.11]
for i = 1:16
  w_sap(i) = w_tab(i)
  w_s24(i) = w_t24(i)
end
for o = 1:8
  w_hk(2*o - 1) = w_q(o, 1)
  w_hk(2*o) = w_P(o, 1)
  w_ds(2*o - 1) = w_q(o, 2)
  w_ds(2*o) = w_P(o, 2)
end
e_hs = zeros(16, 1)
for i = 1:16
  e_hs(i) = round(100000*(w_hk(i) - w_s24(i))/w_s24(i))/1000
end
#show
#tabla("Modelo · carga","Manual Thick [in]:2","SAP2000 24 corrido [in]:4","Exacta [in]:4","Hekatan Shell-Thick [in]:4","DSE de Wilson [in]:4","Hekatan − SAP2000 24 [%]:3")({"A apoy 2×2 4×4 · q","A · P","B empot 2×2 4×4 · q","B · P","C apoy 2×10 4×4 · q","C · P","D empot 2×10 4×4 · q","D · P","E apoy 2×2 16×16 · q","E · P","F empot 2×2 16×16 · q","F · P","G apoy 2×10 16×16 · q","G · P","H empot 2×10 16×16 · q","H · P"}; w_sap; w_s24; w_ind; w_hk; w_ds; e_hs)
#: **Lectura.** Con las 4 piezas de la sección 3, sin ajustar nada, el elemento da **las 16 flechas Thick de SAP2000 24** (corrido con los mismos archivos del manual) a 4 decimales, y redondeadas son las 16 del manual. Entre ellas la que el DSE no podía: **D puntual 5.8647 in** (DSE 8.49; exacta 7.25). Es la torsión del elemento alargado (aspecto 5) la que lo hace demasiado rígido, como dice el manual (p. 7); con 16 × 16 (H) baja a 7.11.
#: **Lección: un giro de más en dos nudos de esquina.** Si en los nudos donde el borde apoyado toca el eje de simetría se fija también el giro de simetría (lo «lógico»), el Shell-Thick da A puntual 11.6019, C uniforme 12.8854, **C puntual 15.7991 en vez de 16.2686 (−2.9 %)** y G puntual 16.9101: cuatro flechas que ya no son las de SAP2000. En la placa gruesa (Mindlin) el giro en el borde apoyado es libre y esos dos nudos cuentan; en Thin (DKE) no cambia nada. Antes de comparar con un programa, copiar sus condiciones de borde nudo por nudo.
#: **El DSE de Wilson** da en malla gruesa hasta un 45 % más que SAP2000 Thick (D puntual: 8.49 frente a 5.86): sus 16 GDL no tienen la penalización ni el cortante simetrizado; con 16 × 16 los dos convergen a la exacta.
