# SAP2000 · Verificación 2-001 · Patch test de placa a flexión con el DKE y el DSE de Wilson (elementos irregulares)
#numerico
#: Problema del manual de verificación de SAP2000 24 (Analysis › Shells › **Example 2-001**, p. 1-7), tomado de **MacNeal y Harder (1985)**. La misma placa de 0.24 × 0.12 in con **5 cuadriláteros irregulares** de la hoja 179, pero ahora **a flexión**: en las 4 esquinas se imponen w, Rx y Ry de una superficie cuadrática. Una superficie cuadrática tiene **curvatura constante**, y por eso el momento debe ser **el mismo en los 5 elementos**, por deformados que estén.
#: **¿Qué sé?** La geometría, el material y los desplazamientos impuestos (manual, p. 1-3). **¿Qué quiero?** Mxx, Myy y Mxy en cada elemento. **¿Qué exijo?** Que el elemento de placa de Wilson (DKE = Shell-Thin, DSE = placa con cortante) dé el valor exacto en los 5. **¿Qué sale?** La tabla contra SAP2000 y contra la solución exacta. **¿Para qué?** Si un elemento no pasa este examen, no converge a la solución correcta al refinar la malla: es la condición mínima para confiar en él.

## 1 · Datos (manual de SAP2000, Example 2-001, p. 1)
E = 1000000 'módulo de elasticidad [lb/in²]
ν = 0.25 'coeficiente de Poisson
h = 0.001 'espesor de la placa [in]
#: Desplazamientos impuestos (p. 2): **w = (x² + x·y + y²)/2000**, Rx = ∂w/∂y = (x + 2y)/2000, Ry = −∂w/∂x = −(2x + y)/2000. Los nudos 1, 2, 7 y 8 (esquinas) tienen w, Rx, Ry impuestos; los nudos 3 a 6 (interiores) quedan libres.

## 2 · El objeto: la placa, sus 5 elementos y las esquinas con giro impuesto
#dibujo("Placa de 0.24 × 0.12 in, 5 cuadriláteros irregulares; en rojo las 4 esquinas con w, Rx y Ry impuestos (pasa el cursor)", ud = in, escala = auto, alto = 70)
#  poligono(0, 0, 0.04, 0.02, 0.08, 0.08, 0, 0.12, "media")
#  poligono(0, 0, 0.24, 0, 0.18, 0.03, 0.04, 0.02, "media")
#  poligono(0.04, 0.02, 0.18, 0.03, 0.16, 0.08, 0.08, 0.08, "media")
#  poligono(0, 0.12, 0.08, 0.08, 0.16, 0.08, 0.24, 0.12, "media")
#  poligono(0.18, 0.03, 0.24, 0, 0.24, 0.12, 0.16, 0.08, "media")
#  texto(0.035, 0.06, "1", 2.6, "c")
#  texto(0.12, 0.012, "2", 2.6, "c")
#  texto(0.115, 0.053, "3", 2.6, "c")
#  texto(0.12, 0.1, "4", 2.6, "c")
#  texto(0.205, 0.06, "5", 2.6, "c")
#  circulo(0, 0, 0.006, "rojo")
#  circulo(0, 0.12, 0.006, "rojo")
#  circulo(0.24, 0, 0.006, "rojo")
#  circulo(0.24, 0.12, 0.006, "rojo")
#  cota(0, -0.025, 0.24, -0.025, 0, "0.24 in")
#  cota(0.265, 0, 0.265, 0.12, 0, "0.12 in")
#  hover([0, 0, 0.04, 0.08, 0.18, 0.16, 0.24, 0.24], [0, 0.12, 0.02, 0.08, 0.03, 0.08, 0, 0.12], "nudo: x = {#1:2} in, y = {#2:2} in", [0, 0, 0.04, 0.08, 0.18, 0.16, 0.24, 0.24], [0, 0.12, 0.02, 0.08, 0.03, 0.08, 0, 0.12])
#fin

## 3 · Símbolos: la respuesta exacta (Timoshenko y Woinowsky-Krieger 1959, ec. 3 p. 5 y ecs. 101-102 p. 81)
#: Curvaturas = segundas derivadas de w:
w_xx = Simplify{Partial{Partial{(x^2 + x*y + y^2)/2000 @ x} @ x}}
w_yy = Simplify{Partial{Partial{(x^2 + x*y + y^2)/2000 @ y} @ y}}
w_xy = Simplify{Partial{Partial{(x^2 + x*y + y^2)/2000 @ x} @ y}}
#: Las tres son **constantes**: no dependen de x ni de y. Momentos (manual p. 6, con el signo de Timoshenko): Mx = D·(w,xx + ν·w,yy), My = D·(w,yy + ν·w,xx), Mxy = D·(1 − ν)·w,xy, con D = E·h³/(12·(1 − ν²)). En símbolos, con w,xx = w,yy = k y w,xy = k/2:
M_xs = Simplify{E_s*h_s^3/(12*(1 - n_s^2))*(k_s + n_s*k_s)}
M_xys = Simplify{E_s*h_s^3/(12*(1 - n_s^2))*(1 - n_s)*k_s/2}
#: Mx = My = D·k·(1 + ν) y Mxy = D·k·(1 − ν)/2. Con los números (k = 10⁻³ 1/in):
D_p = E*h^3/(12*(1 - ν^2)) 'rigidez a flexión D = 1/11250 [lb·in]
M_x = D_p*0.001*(1 + ν)*10^8 'Mx exacto, en 10⁻⁸ lb·in/in
M_y = M_x 'My exacto, en 10⁻⁸ lb·in/in
M_xy = D_p*0.001*(1 - ν)/2*10^8 'Mxy exacto, en 10⁻⁸ lb·in/in
#: Es decir **Mx = My = 1.1111·10⁻⁷** y **Mxy = 3.3333·10⁻⁸** lb·in/in (manual, p. 7).

## 4 · La malla: 8 nudos y 5 cuadriláteros (numeración de SAP2000)
XY = [0, 0; 0, 0.12; 0.04, 0.02; 0.08, 0.08; 0.18, 0.03; 0.16, 0.08; 0.24, 0; 0.24, 0.12] 'x, y de los nudos 1 a 8 [in]
C = [1, 3, 4, 2; 1, 7, 5, 3; 3, 5, 6, 4; 2, 4, 6, 8; 5, 7, 8, 6] 'nudos de las áreas 1 a 5, antihorario
#: **Grados de libertad.** Wilson (cap. 8, p. 8-3) usa por nudo [w, θx, θy] con θx = ∂w/∂y y θy = −∂w/∂x: es justo [Uz, Rx, Ry] de SAP2000, sin cambio. (Trampa conocida: el DKQ de Batoz usa [w, βx, βy] con βx = −θy y βy = +θx; si se ensambla directo en [Uz, Rx, Ry] sin girar, sale una placa falsa.)

## 5 · Los dos elementos de Wilson (cap. 8, 2005): DKE y DSE
#: **DKE** (§8.8, ec. 8.21, p. 8-10): giros bilineales + giro normal de lado Δθ = 3/(2L)·(w_j − w_i) − 3/4·(θn_i + θn_j) (Kirchhoff en cada lado). K = Σ bᵀ·D_b·b·det J en 2 × 2 puntos (hoja 158).
#: **DSE** (§8.2-8.6, ecs. 8.6-8.19): los mismos giros, cortante de lado γ = (w_j − w_i)/L − (θn_i + θn_j)/2 − (2/3)·Δθ, corrección del patch test (8.17), K de 16 × 16 y condensación de los 4 Δθ (hoja 159). Los cortantes de nudo se sacan con la inversa correcta de (8.8), no con la (8.9) impresa (errata, hoja 160); aquí da igual, porque una w cuadrática tiene cortante nulo.
D_b = D_p*[1, ν, 0; ν, 1, 0; 0, 0, (1 - ν)/2] 'matriz momento-curvatura (8.15) [lb·in]
D_s = 5*E*h/(12*(1 + ν))*[1, 0; 0, 1] 'matriz cortante-distorsión (8.15) [lb/in]
g_p = 1/sqrt(3) 'coordenada de los puntos de Gauss 2 × 2
#hide
r_g = [-g_p, g_p, g_p, -g_p]
s_g = [-g_p, -g_p, g_p, g_p]
K_d = zeros(24, 24)
K_s = zeros(24, 24)
B_cd = zeros(15, 12)
B_cs = zeros(15, 12)
X_e = zeros(4, 2)
L_l = zeros(4, 1)
s_l = zeros(4, 1)
c_l = zeros(4, 1)
B_16 = zeros(12, 16)
S_16 = zeros(8, 16)
d_J = zeros(4, 1)
for e = 1:5
  for a = 1:4
    X_e(a, 1) = XY(C(e, a), 1)
    X_e(a, 2) = XY(C(e, a), 2)
  end
  R_t = zeros(4, 12)
  G_l = zeros(4, 16)
  for m = 1:4
    j = m + 1
    if j > 4
      j = 1
    end
    d_x = X_e(j, 1) - X_e(m, 1)
    d_y = X_e(j, 2) - X_e(m, 2)
    L_l(m) = sqrt(d_x^2 + d_y^2)
    s_l(m) = d_y/L_l(m)
    c_l(m) = d_x/L_l(m)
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
  for p = 1:5
    if p < 5
      r = r_g(p)
      s = s_g(p)
    else
      r = 0
      s = 0
    end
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
    if p < 5
      K_e = K_e + transpose(b_12)*D_b*b_12*det(J_p)
      B_16(3*p - 2:3*p, :) = b_16
      S_16(2*p - 1:2*p, :) = b_s
      d_J(p) = det(J_p)
    else
      B_cd(3*e - 2:3*e, :) = b_12
      b_c16 = b_16
    end
  end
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
    K_16 = K_16 + (transpose(b_k)*D_b*b_k + transpose(b_s)*D_s*b_s)*d_J(p)
  end
  R_c = -inv(K_16(13:16, 13:16))*K_16(13:16, 1:12)
  K_c = K_16(1:12, 1:12) + K_16(1:12, 13:16)*R_c
  B_cs(3*e - 2:3*e, :) = b_c16(:, 1:12) + (b_c16(:, 13:16) - b_m)*R_c
  g = [3*C(e, 1) - 2:3*C(e, 1), 3*C(e, 2) - 2:3*C(e, 2), 3*C(e, 3) - 2:3*C(e, 3), 3*C(e, 4) - 2:3*C(e, 4)]
  K_d(g, g) = K_d(g, g) + K_e
  K_s(g, g) = K_s(g, g) + K_c
end
#show
K_d77 = K_d(7, 7) 'DKE: rigidez a w del nudo interior 3 [lb/in]
K_s77 = K_s(7, 7) 'DSE: rigidez a w del nudo interior 3 [lb/in]

## 6 · Desplazamientos impuestos y solución
#: Grados libres: w, θx, θy de los nudos 3 a 6 (GDL 7 a 18). Impuestos: los de las esquinas 1, 2, 7, 8. Se resuelve K_ff·u_f = −K_fp·u_p:
#hide
f_i = [7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18]
p_i = [1, 2, 3, 4, 5, 6, 19, 20, 21, 22, 23, 24]
n_p = [1, 2, 7, 8]
u_p = zeros(12, 1)
for q = 1:4
  x = XY(n_p(q), 1)
  y = XY(n_p(q), 2)
  u_p(3*q - 2) = (x^2 + x*y + y^2)/2000
  u_p(3*q - 1) = (x + 2*y)/2000
  u_p(3*q) = -(2*x + y)/2000
end
#show
u_d = clsolve(K_d(f_i, f_i), -K_d(f_i, p_i)*u_p)
u_s = clsolve(K_s(f_i, f_i), -K_s(f_i, p_i)*u_p)
#: Lo que da la superficie exacta en los nudos interiores:
#hide
u_x = zeros(12, 1)
for q = 1:4
  x = XY(q + 2, 1)
  y = XY(q + 2, 2)
  u_x(3*q - 2) = (x^2 + x*y + y^2)/2000
  u_x(3*q - 1) = (x + 2*y)/2000
  u_x(3*q) = -(2*x + y)/2000
end
#show
e_d = norm(u_d - u_x) 'DKE: diferencia con la exacta en los nudos interiores [in]: ≈ 0
e_s = norm(u_s - u_x) 'DSE: diferencia con la exacta [in]: ≈ 0

## 7 · Momentos en el centro de cada elemento
#: M = D_b·b·u_e (Wilson, ec. 8.10: ψxx = θy,x = −w,xx). Wilson mide la curvatura con el signo contrario al de Timoshenko; para comparar con el manual se cambia el signo: M = −D_b·b·u_e. Valores en 10⁻⁸ lb·in/in:
#hide
U_d = zeros(24, 1)
U_s = zeros(24, 1)
for i = 1:12
  U_d(f_i(i)) = u_d(i)
  U_s(f_i(i)) = u_s(i)
  U_d(p_i(i)) = u_p(i)
  U_s(p_i(i)) = u_p(i)
end
Mx_d = zeros(5, 1)
My_d = zeros(5, 1)
Mxy_d = zeros(5, 1)
Mx_s = zeros(5, 1)
My_s = zeros(5, 1)
Mxy_s = zeros(5, 1)
u_e = zeros(12, 1)
v_e = zeros(12, 1)
for e = 1:5
  for a = 1:4
    for c = 1:3
      u_e(3*a - 3 + c) = U_d(3*C(e, a) - 3 + c)
      v_e(3*a - 3 + c) = U_s(3*C(e, a) - 3 + c)
    end
  end
  m_d = -D_b*B_cd(3*e - 2:3*e, :)*u_e*10^8
  m_s = -D_b*B_cs(3*e - 2:3*e, :)*v_e*10^8
  Mx_d(e) = m_d(1)
  My_d(e) = m_d(2)
  Mxy_d(e) = m_d(3)
  Mx_s(e) = m_s(1)
  My_s(e) = m_s(2)
  Mxy_s(e) = m_s(3)
end
#show
#tabla("Área (SAP2000)","DKE Mxx:4","DKE Myy:4","DKE Mxy:4","DSE Mxx:4","DSE Myy:4","DSE Mxy:4")({"1","2","3","4","5"}; Mx_d; My_d; Mxy_d; Mx_s; My_s; Mxy_s)
#: Los **cinco elementos dan el mismo momento**, con los dos elementos de Wilson: **pasan el patch test de flexión**.

## 8 · El mismo resultado en gráficas
#: **Gráfica 2D · la malla.** Los 5 cuadriláteros y, en rojo, las 4 esquinas con desplazamiento impuesto:
#hide
x_j = zeros(8, 1)
y_j = zeros(8, 1)
w_j = zeros(8, 1)
X_m = zeros(8, 3)
for n = 1:8
  x_j(n) = XY(n, 1)
  y_j(n) = XY(n, 2)
  w_j(n) = 10^6*U_d(3*n - 2)
  X_m(n, 1) = XY(n, 1)
  X_m(n, 2) = XY(n, 2)
  X_m(n, 3) = 1000*U_d(3*n - 2)
end
a_j = [1, 2, 7, 8]
e_f = zeros(0, 2)
v_f = zeros(0, 2)
#show
#malla(x_j, y_j, C, a_j)
#: **Gráfica 2D · mapa de la flecha w** (en 10⁻⁶ in) que dan los elementos finitos, interpolada dentro de cada elemento y con sus bordes; el cursor da el valor:
#campo(x_j, y_j, C, w_j)
#: Y la **superficie exacta** w = (x² + x·y + y²)/2000 en el mismo rectángulo (en 10⁻⁶ in = 10⁶·w): las isolíneas son **elipses** con centro en el origen, porque la forma cuadrática x² + x·y + y² es definida positiva.
#map(500*(x^2 + x*y + y^2), [0 0.24], [0 0.12])
#: **Gráfica 3D · la placa deformada** (DKE; altura = 1000·w), pintada con w en 10⁻⁶ in; arrastra para girar, pasa el cursor:
#modelo3d(X_m, C, e_f, w_j, v_f)
#: **Gráfica 3D · la superficie exacta** w(x, y) en 10⁻⁶ in: un paraboloide elíptico; su curvatura es la misma en todos los puntos.
#surf(500*(x^2 + x*y + y^2), [0 0.24], [0 0.12])

## 9 · Comparación con el manual de SAP2000 (p. 4)
#hide
M_hd = zeros(3, 1)
M_hs = zeros(3, 1)
M_sap = zeros(3, 1)
M_ind = zeros(3, 1)
for i = 1:1
  M_hd(1) = Mx_d(3)
  M_hd(2) = My_d(3)
  M_hd(3) = Mxy_d(3)
  M_hs(1) = Mx_s(3)
  M_hs(2) = My_s(3)
  M_hs(3) = Mxy_s(3)
  M_sap(1) = 11.11
  M_sap(2) = 11.11
  M_sap(3) = 3.333
  M_ind(1) = M_x
  M_ind(2) = M_y
  M_ind(3) = M_xy
end
#show
#tabla("Componente [10⁻⁸ lb·in/in]","SAP2000 Thin y Thick (manual):4","Independiente (exacta):4","Hekatan DKE (Thin):4","Hekatan DSE (con cortante):4")({"Mxx","Myy","Mxy"}; M_sap; M_ind; M_hd; M_hs)
#: El manual imprime 1.111E-07 y 3.333E-08 (4 cifras); la exacta, el DKE y el DSE dan **11.1111 y 3.3333** (·10⁻⁸) en los 5 elementos. La parte de membrana del mismo ejemplo (σxx = σyy = 1333.33, σxy = 400 lb/in²) es el patch test de la hoja 179.
#: **Conclusión.** El DKE de Wilson (= DKQ de Batoz = Shell-Thin de SAP2000) y su DSE pasan el patch test de flexión con elementos irregulares: la curvatura constante se reproduce exacta, igual que en SAP2000.
