# Placa de ACERO sobre pedestal de CONCRETO - presion de contacto, despegue y placa delgada, 2D por elementos finitos (Q4 con modos incompatibles), caso 04b contra Abaqus
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** Una columna de acero baja por una placa de acero apoyada en un pedestal de concreto. El concreto solo **empuja** (compresión): si una zona de la placa quiere subir, se **despega** y ahí la fuerza es cero. El pedestal está empotrado en su base.
#: **¿Qué quiero?** La presión que la placa le pasa al concreto, **dónde** se concentra, **cuánto largo** toca y cómo cambia si la carga está descentrada (e) o si la placa es delgada (t = 10 mm contra 25 mm).
#: **¿Qué exijo?** En cada nudo de la cara de contacto: hueco g ≥ 0, fuerza N ≥ 0 y g·N = 0 (o está abierto sin fuerza, o está cerrado con fuerza). Y el equilibrio de siempre, K·u = F.
#: **¿Qué sale?** Por cada nudo que toca aparece **una fuerza desconocida** N; se resuelve K·u = F con esas fuerzas, se mira si alguna sale negativa (tira) o si algún hueco se cierra, se corrige y se repite. **Presión = fuerza / área**: p = N / (b·Δx).

## 1 · Datos (N, m, Pa)
E_a = 200000000000 'módulo del acero [Pa]
ν_a = 0.3 'Poisson del acero
f_c = 28 'resistencia del concreto [MPa]
E_c = 4700*sqrt(f_c)*1000000 'módulo del concreto, 4700·√f'c [Pa]
ν_c = 0.2 'Poisson del concreto
bp = 0.4 'ancho fuera del plano (tensión plana) [m]
dx = 0.025 'lado de cada Q4 [m]
N_0 = 200000 'carga de la columna, compresión [N]
d_c = 0.2 'ancho de la columna sobre la placa [m]
x_c = 0.3 'eje de la columna [m]
#: Casos [espesor de la placa t, excentricidad e = M/N], ambos en m. El pedestal mide 0.6 × 0.4 m; la placa 0.4 m de largo (x de 0.1 a 0.5), centrada:
casos = [0.025, 0; 0.025, 0.1; 0.010, 0.1]

## 2 · El objeto
#: Pedestal de concreto 600 × 400 mm **empotrado** en la base, placa de acero de 400 mm (t = 25 mm) y la columna de 200 mm que le entrega N y el momento M = N·e. Pasa el cursor:
#dibujo("Placa de acero sobre pedestal de concreto: corte (plano x–y), ancho fuera del plano b = 400 mm", ud = mm, escala = auto, cotas = mm, alto = 190)
#  achurado(0, 0, 600, 400, "concreto")
#  rect(0, 0, 600, 400, "gruesa")
#  empotramiento(-40, 0, 640, 0, -1)
#  rect(100, 400, 400, 25, "gruesa")
#  achurado(100, 400, 400, 25, "acero")
#  rect(200, 425, 200, 150, "gruesa")
#  achurado(200, 425, 200, 150, "acero")
#  flecha(300, 800, 300, 580, "rojo")
#  texto(340, 770, "N", 2.6, "c")
#  flechamomento(300, 500, 55, 200, 340, "azul")
#  texto(470, 500, "M = N·e", 2.2, "c")
#  cota(100, 640, 500, 640, 0, "B = 400")
#  cota(-50, 0, -50, 400, 0, "400")
#  cota(0, -60, 600, -60, 0, "600")
#  texto(560, 412, "t = 25", 2.0, "c")
#  hover([300, 300, 300], [200, 412, 500], "{#1:0}", [1, 2, 3])
#fin
#: **Qué hay en el modelo:** pedestal 24 × 16 Q4 de 25 mm; placa 16 × 2 Q4 (espesor t/2 cada fila); los 17 nudos de la cara de abajo de la placa **coinciden** con 17 nudos de arriba del pedestal (17 pares). Los Q4 llevan 4 **modos incompatibles** (como CPS4I de Abaqus) para que flexionen bien. La columna es una presión lineal en 200 mm: q(x) = N/d + 12·M·(x − x_c)/d³.

## 3 · En símbolos: lo que dice la fórmula de la placa rígida
#: Si la placa fuera rígida y apoyara en toda su cara (largo B, ancho b), la presión sería una recta: q = P/(b·B) ± 6·M/(b·B²). Con M = P·e:
q_max = Simplify{P/(b*B) + 6*P*e/(b*B^2)} 'borde cargado
q_min = Simplify{P/(b*B) - 6*P*e/(b*B^2)} 'borde descargado
#: q_min = 0 cuando e = B/6 (el **tercio central**). Más allá la placa se despega y la presión es un **triángulo** de largo L: la resultante P pasa por el tercio del triángulo, así que L/3 = B/2 − e:
L_c = Simplify{3*(B/2 - e)} 'largo en contacto
q_tri = Simplify{2*P/(b*3*(B/2 - e))} 'presión máxima del triángulo, 2P/(b·L)
#: AISC Design Guide 1 (bloque rectangular): ancho efectivo B − 2e con presión uniforme:
q_aisc = Simplify{P/(b*(B - 2*e))} 'presión del bloque
#: Con los datos (B = 0.4, b = 0.4, P = 200 kN) y las tres excentricidades:
F_0 = zeros(3, 4)
#hide
for c = 1:3
  e_c = casos(c, 2)
  F_0(c, 1) = e_c
  if e_c <= 0.4/6
    F_0(c, 2) = N_0/(bp*0.4) + 6*N_0*e_c/(bp*0.4^2)
    F_0(c, 3) = 0.4
  else
    F_0(c, 3) = 3*(0.4/2 - e_c)
    F_0(c, 2) = 2*N_0/(bp*F_0(c, 3))
  end
  F_0(c, 4) = N_0/(bp*(0.4 - 2*e_c))
end
#show
#: Columnas: e [m], q_max de la fórmula [Pa], L de la fórmula [m], q del bloque AISC [Pa] (una fila por caso):
F_0

## 4 · El elemento: Q4 con modos incompatibles
#: Q4 rectangular w × h. Desplazamientos: las 4 esquinas (8 grados) más 2 modos (1 − ξ²) y (1 − η²) en u y v (4 grados internos α). Deformación ε = B_u·u + B_α·α, con B = [B_u B_α] (3 × 12). Rigidez: K_e = b·w·h/4 · ΣBᵀ·D·B (Gauss 2 × 2: el integrando es de grado 2, da exacta); el α se **condensa**: K = K_uu − K_uα·K_αα⁻¹·K_αu.
#: **Por qué los modos:** el Q4 simple se traba al flexionar (placa delgada: dos filas de elementos); con los modos curva bien.
Dq(E, nu) = E/(1 - nu^2)*[1, nu, 0; nu, 1, 0; 0, 0, (1 - nu)/2]
Bt(ξ, η, w, h) = [-(1 - η)/(2*w), 0, (1 - η)/(2*w), 0, (1 + η)/(2*w), 0, -(1 + η)/(2*w), 0, -4*ξ/w, 0, 0, 0; 0, -(1 - ξ)/(2*h), 0, -(1 + ξ)/(2*h), 0, (1 + ξ)/(2*h), 0, (1 - ξ)/(2*h), 0, 0, 0, -4*η/h; -(1 - ξ)/(2*h), -(1 - η)/(2*w), -(1 + ξ)/(2*h), (1 - η)/(2*w), (1 + ξ)/(2*h), (1 + η)/(2*w), (1 - ξ)/(2*h), -(1 + η)/(2*w), 0, -4*ξ/w, -4*η/h, 0]
Kg(ξ, η, w, h, Dm) = transpose(Bt(ξ, η, w, h))*Dm*Bt(ξ, η, w, h)
g = 1/sqrt(3)
Kf(w, h, Dm) = bp*w*h/4*(Kg(-g, -g, w, h, Dm) + Kg(g, -g, w, h, Dm) + Kg(g, g, w, h, Dm) + Kg(-g, g, w, h, Dm))
#hide
K12 = Kf(0.025, 0.025, Dq(E_c, ν_c))
K_p = submatrix(K12, 1, 8, 1, 8) - submatrix(K12, 1, 8, 9, 12)*inv(submatrix(K12, 9, 12, 9, 12))*submatrix(K12, 9, 12, 1, 8)
R_p = inv(submatrix(K12, 9, 12, 9, 12))*submatrix(K12, 9, 12, 1, 8)
T_p = zeros(12, 8)
for k = 1:8
  T_p(k, k) = 1
end
for k = 1:4
  for m = 1:8
    T_p(8 + k, m) = -R_p(k, m)
  end
end
K12 = Kf(0.025, 0.0125, Dq(E_a, ν_a))
K_1 = submatrix(K12, 1, 8, 1, 8) - submatrix(K12, 1, 8, 9, 12)*inv(submatrix(K12, 9, 12, 9, 12))*submatrix(K12, 9, 12, 1, 8)
R_1 = inv(submatrix(K12, 9, 12, 9, 12))*submatrix(K12, 9, 12, 1, 8)
T_1 = zeros(12, 8)
for k = 1:8
  T_1(k, k) = 1
end
for k = 1:4
  for m = 1:8
    T_1(8 + k, m) = -R_1(k, m)
  end
end
K12 = Kf(0.025, 0.005, Dq(E_a, ν_a))
K_2 = submatrix(K12, 1, 8, 1, 8) - submatrix(K12, 1, 8, 9, 12)*inv(submatrix(K12, 9, 12, 9, 12))*submatrix(K12, 9, 12, 1, 8)
R_2 = inv(submatrix(K12, 9, 12, 9, 12))*submatrix(K12, 9, 12, 1, 8)
T_2 = zeros(12, 8)
for k = 1:8
  T_2(k, k) = 1
end
for k = 1:4
  for m = 1:8
    T_2(8 + k, m) = -R_2(k, m)
  end
end
#show
#: Rigidez condensada del Q4 de concreto (25 × 25 mm) [N/m]; el de acero es la misma idea con E y ν del acero y altura t/2:
K_p

## 5 · Armado: 476 nudos, 952 grados de libertad
#: K = Σ Lᵀ·K_e·L: cada elemento suma su K_e en los grados de sus 4 nudos (nudo n → grados 2n − 1 y 2n). Se arma **una vez** el pedestal (384 elementos); en cada caso se le suman los 32 elementos de la placa (t = 25 o 10 mm). Por qué un bucle: son 416 sumas iguales en lugares distintos.
#hide
K_ped = zeros(952, 952)
for j = 0:15
  for i = 0:23
    a = 25*j + i + 1
    d = [2*a - 1, 2*a, 2*a + 1, 2*a + 2, 2*a + 51, 2*a + 52, 2*a + 49, 2*a + 50]
    K_ped(d, d) = K_ped(d, d) + K_p
  end
end
#show

## 6 · Contacto: una fuerza desconocida por nudo que toca
#: Los 17 pares (nudo de abajo de la placa, nudo de arriba del pedestal) tienen la misma posición. Si el par toca, **g = v_placa − v_pedestal = 0** y aparece la fuerza N: la placa recibe +N hacia arriba y el pedestal −N. Con C (una fila por par) y las fuerzas N juntas:
#: K·u = F + Cᵀ·N,   C·u = 0 (pares que tocan),   N = 0 (pares abiertos)   →   [K −Cᵀ; C 0]·[u; N] = [F; 0]
#: Base empotrada (grados de los nudos 1 a 25 fuera) y, sin rozamiento, u_x = 0 en el nudo de arriba al centro (eje de la columna) para que no flote en x. Quedan 901 grados libres. **Probar y corregir:** empiezan todos tocando; si un N sale negativo (tira) el par se abre; si un hueco abierto sale negativo (penetra) se cierra. Si un estado se repite, se cambia de a **un** nudo (el más violado). Tolerancias: N ≥ −1 mN, g ≥ −10⁻¹³ m.
#hide
s_c = 1000000000
ap = zeros(17, 1)
ac = zeros(17, 1)
for p = 1:17
  ap(p) = 425 + p
  ac(p) = 404 + p
end
lib = zeros(901, 1)
for k = 1:901
  if k + 50 < 935
    lib(k) = k + 50
  else
    lib(k) = k + 51
  end
end
C_m = zeros(17, 901)
for p = 1:17
  C_m(p, 2*ap(p) - 50) = 1
  C_m(p, 2*ac(p) - 50) = -1
end
N_r = zeros(3, 17)
e_r = zeros(3, 17)
v_r = zeros(3, 1)
U_r = zeros(952, 3)
R_r = zeros(3, 1)
S_n = zeros(476, 3)
P_m = zeros(3, 17)
SN_r = zeros(3, 1)
xR_r = zeros(3, 1)
Lc_r = zeros(3, 1)
x0_r = zeros(3, 1)
x_p = zeros(17, 1)
for p = 1:17
  x_p(p) = 0.1 + 0.025*(p - 1)
end
for c = 1:3
  M_c = N_0*casos(c, 2)
  K = 1*K_ped
  for j = 0:1
    for i = 0:15
      a = 425 + 17*j + i + 1
      d = [2*a - 1, 2*a, 2*a + 1, 2*a + 2, 2*a + 35, 2*a + 36, 2*a + 33, 2*a + 34]
      if c < 3
        K(d, d) = K(d, d) + K_1
      else
        K(d, d) = K(d, d) + K_2
      end
    end
  end
  f = zeros(952, 1)
  for i = 4:11
    x_1 = 0.1 + 0.025*i
    x_2 = x_1 + 0.025
    q_1 = N_0/d_c + 12*M_c*(x_1 - x_c)/d_c^3
    q_2 = N_0/d_c + 12*M_c*(x_2 - x_c)/d_c^3
    f(2*(460 + i)) = f(2*(460 + i)) - 0.025*(2*q_1 + q_2)/6
    f(2*(461 + i)) = f(2*(461 + i)) - 0.025*(q_1 + 2*q_2)/6
  end
  f_l = f(lib)
  A = zeros(918, 918)
  A(1:901, 1:901) = K(lib, lib)
  A(1:901, 902:918) = -s_c*transpose(C_m)
  est = ones(17, 1)
  hist = zeros(40, 1)
  uno = 0
  listo = 0
  for it = 1:30
    if listo == 0
      v_r(c) = it
      cod = 0
      for p = 1:17
        cod = cod + est(p)*2^(p - 1)
      end
      hist(it) = cod
      for p = 1:17
        for k = 1:918
          A(901 + p, k) = 0
        end
        if est(p) == 1
          A(901 + p, 1:901) = s_c*C_m(p, :)
        else
          A(901 + p, 901 + p) = 1
        end
      end
      r = zeros(918, 1)
      r(1:901) = f_l
      x = lsolve(A, r)
      nuevo = est
      viol = zeros(17, 1)
      for p = 1:17
        N_p = s_c*x(901 + p)
        g_p = x(2*ap(p) - 50) - x(2*ac(p) - 50)
        if est(p) == 1
          if N_p < -0.001
            nuevo(p) = 0
            viol(p) = -N_p/N_0
          end
        else
          if g_p < -0.0000000000001
            nuevo(p) = 1
            viol(p) = -g_p*1000000
          end
        end
      end
      if sum(abs(nuevo - est)) == 0
        listo = 1
        for p = 1:17
          N_r(c, p) = s_c*x(901 + p)
          e_r(c, p) = est(p)
        end
        for k = 1:901
          U_r(lib(k), c) = x(k)
        end
      else
        cn = 0
        for p = 1:17
          cn = cn + nuevo(p)*2^(p - 1)
        end
        for k = 1:it
          if hist(k) == cn
            uno = 1
          end
        end
        if uno == 1
          pv = 1
          for p = 1:17
            if viol(p) > viol(pv)
              pv = p
            end
          end
          est(pv) = nuevo(pv)
        else
          est = nuevo
        end
      end
    end
  end
  u_c = U_r(:, c)
  r_f = K*u_c - f
  for k = 1:25
    R_r(c) = R_r(c) + r_f(2*k)
  end
  s_N = 0
  s_Nx = 0
  for p = 1:17
    if p == 1
      A_t = bp*dx/2
    else
      if p == 17
        A_t = bp*dx/2
      else
        A_t = bp*dx
      end
    end
    P_m(c, p) = N_r(c, p)/A_t
    s_N = s_N + N_r(c, p)
    s_Nx = s_Nx + N_r(c, p)*x_p(p)
  end
  SN_r(c) = s_N
  xR_r(c) = s_Nx/s_N
  i_0 = 0
  i_1 = 0
  for p = 1:17
    if e_r(c, p) == 1
      if N_r(c, p) > 0.001
        if i_0 == 0
          i_0 = p
        end
        i_1 = p
      end
    end
  end
  if i_0 == i_1
    Lc_r(c) = 0
    x0_r(c) = x_p(i_0)
  else
    if i_0 == 1
      x_a = x_p(1)
    else
      if P_m(c, i_0 + 1) == P_m(c, i_0)
        z_a = x_p(i_0 - 1)
      else
        z_a = x_p(i_0) - P_m(c, i_0)*(x_p(i_0 + 1) - x_p(i_0))/(P_m(c, i_0 + 1) - P_m(c, i_0))
      end
      x_a = min(max(z_a, x_p(i_0 - 1)), x_p(i_0))
    end
    if i_1 == 17
      x_b = x_p(17)
    else
      if P_m(c, i_1 - 1) == P_m(c, i_1)
        z_b = x_p(i_1 + 1)
      else
        z_b = x_p(i_1) - P_m(c, i_1)*(x_p(i_1 - 1) - x_p(i_1))/(P_m(c, i_1 - 1) - P_m(c, i_1))
      end
      x_b = min(max(z_b, x_p(i_1)), x_p(i_1 + 1))
    end
    Lc_r(c) = x_b - x_a
    x0_r(c) = x_a
  end
  cnt = zeros(476, 1)
  for j = 0:15
    for i = 0:23
      a = 25*j + i + 1
      d = [2*a - 1, 2*a, 2*a + 1, 2*a + 2, 2*a + 51, 2*a + 52, 2*a + 49, 2*a + 50]
      u_e = u_c(d)
      s_t = Dq(E_c, ν_c)*Bt(-1, -1, 0.025, 0.025)*T_p*u_e
      S_n(a, c) = S_n(a, c) + s_t(2)/1000000
      s_t = Dq(E_c, ν_c)*Bt(1, -1, 0.025, 0.025)*T_p*u_e
      S_n(a + 1, c) = S_n(a + 1, c) + s_t(2)/1000000
      s_t = Dq(E_c, ν_c)*Bt(1, 1, 0.025, 0.025)*T_p*u_e
      S_n(a + 26, c) = S_n(a + 26, c) + s_t(2)/1000000
      s_t = Dq(E_c, ν_c)*Bt(-1, 1, 0.025, 0.025)*T_p*u_e
      S_n(a + 25, c) = S_n(a + 25, c) + s_t(2)/1000000
      cnt(a) = cnt(a) + 1
      cnt(a + 1) = cnt(a + 1) + 1
      cnt(a + 26) = cnt(a + 26) + 1
      cnt(a + 25) = cnt(a + 25) + 1
    end
  end
  h_e = casos(c, 1)/2
  for j = 0:1
    for i = 0:15
      a = 425 + 17*j + i + 1
      d = [2*a - 1, 2*a, 2*a + 1, 2*a + 2, 2*a + 35, 2*a + 36, 2*a + 33, 2*a + 34]
      u_e = u_c(d)
      if c < 3
        T_a = T_1
      else
        T_a = T_2
      end
      s_t = Dq(E_a, ν_a)*Bt(-1, -1, 0.025, h_e)*T_a*u_e
      S_n(a, c) = S_n(a, c) + s_t(2)/1000000
      s_t = Dq(E_a, ν_a)*Bt(1, -1, 0.025, h_e)*T_a*u_e
      S_n(a + 1, c) = S_n(a + 1, c) + s_t(2)/1000000
      s_t = Dq(E_a, ν_a)*Bt(1, 1, 0.025, h_e)*T_a*u_e
      S_n(a + 18, c) = S_n(a + 18, c) + s_t(2)/1000000
      s_t = Dq(E_a, ν_a)*Bt(-1, 1, 0.025, h_e)*T_a*u_e
      S_n(a + 17, c) = S_n(a + 17, c) + s_t(2)/1000000
      cnt(a) = cnt(a) + 1
      cnt(a + 1) = cnt(a + 1) + 1
      cnt(a + 18) = cnt(a + 18) + 1
      cnt(a + 17) = cnt(a + 17) + 1
    end
  end
  for k = 1:476
    S_n(k, c) = S_n(k, c)/cnt(k)
  end
  A = 0
  K = 0
end
K_ped = 0
#show

## 7 · Resultados
#: Por caso: vueltas del «probar y corregir», ΣN (debe ser la carga 200 kN), la reacción de la base (igual), la posición de la resultante x_R (debe quedar a e de la columna), el **largo en contacto** L_c y la presión máxima p = N/(b·Δx). Un nudo cerrado con N < 1 mN no cuenta; si queda **un solo nudo**, L_c = 0 (apoyo puntual: la placa pivota).
#hide
p_max = zeros(3, 1)
v_i = zeros(17, 1)
v_x = zeros(17, 1)
v_y0 = zeros(17, 1)
for p = 1:17
  v_i(p) = p
  v_x(p) = 1000*x_p(p)
  v_y0(p) = 400
end
for c = 1:3
  for p = 1:17
    p_max(c) = max(p_max(c), P_m(c, p)/1000000)
  end
end
#show
### Caso 1 · t = 25 mm, e = 0 (solo N)
vueltas_1 = v_r(1) 'vueltas del probar y corregir
SN_1 = SN_r(1)/1000 'ΣN [kN]
Ry_1 = R_r(1)/1000 'reacción vertical de la base [kN]
e_x_1 = (xR_r(1) - x_c)*1000 'x_R − x_c [mm] (= e)
Lc_1 = Lc_r(1)*1000 'largo en contacto [mm]
pmax_1 = p_max(1) 'presión máxima [MPa]
### Caso 2 · t = 25 mm, e = 100 mm (despegue)
vueltas_2 = v_r(2) 'vueltas del probar y corregir
SN_2 = SN_r(2)/1000 'ΣN [kN]
Ry_2 = R_r(2)/1000 'reacción vertical de la base [kN]
e_x_2 = (xR_r(2) - x_c)*1000 'x_R − x_c [mm] (= e)
Lc_2 = Lc_r(2)*1000 'largo en contacto [mm]
pmax_2 = p_max(2) 'presión máxima [MPa]
### Caso 3 · t = 10 mm, e = 100 mm (placa delgada)
vueltas_3 = v_r(3) 'vueltas del probar y corregir
SN_3 = SN_r(3)/1000 'ΣN [kN]
Ry_3 = R_r(3)/1000 'reacción vertical de la base [kN]
e_x_3 = (xR_r(3) - x_c)*1000 'x_R − x_c [mm] (= e)
Lc_3 = Lc_r(3)*1000 'largo en contacto [mm]
pmax_3 = p_max(3) 'presión máxima [MPa]
#: Fórmulas a mano para comparar (tabla del punto 3): L de la fórmula [mm] y presión máxima de la fórmula [MPa] por caso; el bloque AISC da la presión media sobre B − 2e:
L_f = [F_0(1, 3); F_0(2, 3); F_0(3, 3)]*1000
q_f = [F_0(1, 2); F_0(2, 2); F_0(3, 2)]/1000000
q_a = [F_0(1, 4); F_0(2, 4); F_0(3, 4)]/1000000

## 8 · Gráficas
### 8a · Corte: presión de contacto (rojo) contra la fórmula (azul)
#: El mismo corte del dibujo del punto 2, ahora con la presión que sale del cálculo, dibujada **hacia abajo** desde la cara de contacto (100 mm de alto = la mayor presión del caso). Pasa el cursor por los 17 nudos: N y p. La línea azul es la fórmula de la placa rígida (trapecio o triángulo):
#hide
kp = zeros(3, 1)
v_N1 = zeros(17, 1)
v_p1 = zeros(17, 1)
v_y1 = zeros(17, 1)
kp(1) = 100/max(p_max(1), F_0(1, 2)/1000000)
for p = 1:17
  v_N1(p) = N_r(1, p)/1000
  v_p1(p) = P_m(1, p)/1000000
  v_y1(p) = 400 - kp(1)*v_p1(p)
end
v_N2 = zeros(17, 1)
v_p2 = zeros(17, 1)
v_y2 = zeros(17, 1)
kp(2) = 100/max(p_max(2), F_0(2, 2)/1000000)
for p = 1:17
  v_N2(p) = N_r(2, p)/1000
  v_p2(p) = P_m(2, p)/1000000
  v_y2(p) = 400 - kp(2)*v_p2(p)
end
v_N3 = zeros(17, 1)
v_p3 = zeros(17, 1)
v_y3 = zeros(17, 1)
kp(3) = 100/max(p_max(3), F_0(3, 2)/1000000)
for p = 1:17
  v_N3(p) = N_r(3, p)/1000
  v_p3(p) = P_m(3, p)/1000000
  v_y3(p) = 400 - kp(3)*v_p3(p)
end
FX = zeros(4, 3)
FY = zeros(4, 3)
for c = 1:3
  if F_0(c, 3) > 0.399
    FX(1, c) = 100
    FX(2, c) = 500
    FX(3, c) = 500
    FX(4, c) = 100
    FY(1, c) = 400 - kp(c)*(N_0/(bp*0.4) - 6*N_0*casos(c, 2)/(bp*0.4^2))/1000000
    FY(2, c) = 400 - kp(c)*F_0(c, 2)/1000000
    FY(3, c) = 400
    FY(4, c) = 400
  else
    FX(1, c) = 500 - 1000*F_0(c, 3)
    FX(2, c) = 500
    FX(3, c) = 500
    FX(4, c) = 500 - 1000*F_0(c, 3)
    FY(1, c) = 400
    FY(2, c) = 400 - kp(c)*F_0(c, 2)/1000000
    FY(3, c) = 400
    FY(4, c) = 400
  end
end
ax_1 = zeros(4, 1)
ay_1 = zeros(4, 1)
ax_2 = zeros(4, 1)
ay_2 = zeros(4, 1)
ax_3 = zeros(4, 1)
ay_3 = zeros(4, 1)
for k = 1:4
  ax_1(k) = FX(k, 1)
  ay_1(k) = FY(k, 1)
  ax_2(k) = FX(k, 2)
  ay_2(k) = FY(k, 2)
  ax_3(k) = FX(k, 3)
  ay_3(k) = FY(k, 3)
end
#show
#: **Caso 1** · e = 0: la presión se acumula al centro; la placa se arquea y los bordes casi no tocan:
#dibujo("Caso 1: presión de contacto (rojo, hacia abajo) y fórmula de la placa rígida (azul)", ud = mm, escala = auto, cotas = mm, alto = 140)
#  achurado(0, 250, 600, 150, "concreto")
#  rect(0, 250, 600, 150, "gruesa")
#  texto(520, 270, "pedestal (cortado)", 2.0, "c")
#  rect(100, 400, 400, 25, "gruesa")
#  achurado(100, 400, 400, 25, "acero")
#  rect(200, 425, 200, 90, "gruesa")
#  achurado(200, 425, 200, 90, "acero")
#  flecha(300, 640, 300, 520, "rojo")
#  poligono(v_x, v_y1, "rojo")
#  polilinea(ax_1, ay_1, "azul")
#  hover(v_x, v_y0, "nudo {#1:0} · x = {#2:0} mm · N = {#3:3} kN · p = {#4:3} MPa", v_i, v_x, v_N1, v_p1)
#  cota(100, 545, 500, 545, 0, "B = 400")
#fin
#: **Caso 2** · e = 100 mm: se despega del lado izquierdo; el contacto es mucho más corto que el de la fórmula:
#dibujo("Caso 2: presión de contacto (rojo, hacia abajo) y fórmula de la placa rígida (azul)", ud = mm, escala = auto, cotas = mm, alto = 140)
#  achurado(0, 250, 600, 150, "concreto")
#  rect(0, 250, 600, 150, "gruesa")
#  texto(520, 270, "pedestal (cortado)", 2.0, "c")
#  rect(100, 400, 400, 25, "gruesa")
#  achurado(100, 400, 400, 25, "acero")
#  rect(200, 425, 200, 90, "gruesa")
#  achurado(200, 425, 200, 90, "acero")
#  flecha(300, 640, 300, 520, "rojo")
#  poligono(v_x, v_y2, "rojo")
#  polilinea(ax_2, ay_2, "azul")
#  hover(v_x, v_y0, "nudo {#1:0} · x = {#2:0} mm · N = {#3:3} kN · p = {#4:3} MPa", v_i, v_x, v_N2, v_p2)
#  cota(100, 545, 500, 545, 0, "B = 400")
#fin
#: **Caso 3** · placa delgada: casi toda la fuerza baja por un solo nudo; la placa pivota:
#dibujo("Caso 3: presión de contacto (rojo, hacia abajo) y fórmula de la placa rígida (azul)", ud = mm, escala = auto, cotas = mm, alto = 140)
#  achurado(0, 250, 600, 150, "concreto")
#  rect(0, 250, 600, 150, "gruesa")
#  texto(520, 270, "pedestal (cortado)", 2.0, "c")
#  rect(100, 400, 400, 10, "gruesa")
#  achurado(100, 400, 400, 10, "acero")
#  rect(200, 410, 200, 90, "gruesa")
#  achurado(200, 410, 200, 90, "acero")
#  flecha(300, 625, 300, 505, "rojo")
#  poligono(v_x, v_y3, "rojo")
#  polilinea(ax_3, ay_3, "azul")
#  hover(v_x, v_y0, "nudo {#1:0} · x = {#2:0} mm · N = {#3:3} kN · p = {#4:3} MPa", v_i, v_x, v_N3, v_p3)
#  cota(100, 530, 500, 530, 0, "B = 400")
#fin

### 8b · Mapa de σ_y [MPa] sobre la malla (acercado a la placa y al tope del pedestal)
#: Tensión vertical σ_y (compresión negativa) promediada en los nudos; el pedestal solo se muestra de y = 300 a 400 mm. Los 17 nudos de la placa y del pedestal en la interfaz están **separados** (dos materiales): se ve el salto y dónde la presión toca. Pasa el cursor:
#hide
C_n = zeros(416, 4)
for j = 0:15
  for i = 0:23
    a = 25*j + i + 1
    C_n(24*j + i + 1, 1) = a
    C_n(24*j + i + 1, 2) = a + 1
    C_n(24*j + i + 1, 3) = a + 26
    C_n(24*j + i + 1, 4) = a + 25
  end
end
for j = 0:1
  for i = 0:15
    a = 425 + 17*j + i + 1
    C_n(384 + 16*j + i + 1, 1) = a
    C_n(384 + 16*j + i + 1, 2) = a + 1
    C_n(384 + 16*j + i + 1, 3) = a + 18
    C_n(384 + 16*j + i + 1, 4) = a + 17
  end
end
C_z = C_n(289:416, :) - 300
#show
#: **Caso 1**:
#hide
c_v = 1
t_v = casos(c_v, 1)
x_n = zeros(476, 1)
z_n = zeros(476, 1)
for j = 0:16
  for i = 0:24
    x_n(25*j + i + 1) = 0.025*i
    z_n(25*j + i + 1) = 0.025*j
  end
end
for j = 0:2
  for i = 0:16
    x_n(425 + 17*j + i + 1) = 0.1 + 0.025*i
    z_n(425 + 17*j + i + 1) = 0.4 + j*t_v/2
  end
end
S_c = zeros(476, 1)
for k = 1:476
  S_c(k) = S_n(k, c_v)
end
zx_1 = x_n(301:476)
zz_1 = z_n(301:476)
σ_y1 = S_c(301:476)
xf_1 = x_n
zf_1 = z_n
σ_tot1 = S_c
#show
#campo(zx_1, zz_1, C_z, σ_y1)
#: **Caso 2**:
#hide
c_v = 2
t_v = casos(c_v, 1)
x_n = zeros(476, 1)
z_n = zeros(476, 1)
for j = 0:16
  for i = 0:24
    x_n(25*j + i + 1) = 0.025*i
    z_n(25*j + i + 1) = 0.025*j
  end
end
for j = 0:2
  for i = 0:16
    x_n(425 + 17*j + i + 1) = 0.1 + 0.025*i
    z_n(425 + 17*j + i + 1) = 0.4 + j*t_v/2
  end
end
S_c = zeros(476, 1)
for k = 1:476
  S_c(k) = S_n(k, c_v)
end
zx_2 = x_n(301:476)
zz_2 = z_n(301:476)
σ_y2 = S_c(301:476)
xf_2 = x_n
zf_2 = z_n
σ_tot2 = S_c
#show
#campo(zx_2, zz_2, C_z, σ_y2)
#: **Caso 3**:
#hide
c_v = 3
t_v = casos(c_v, 1)
x_n = zeros(476, 1)
z_n = zeros(476, 1)
for j = 0:16
  for i = 0:24
    x_n(25*j + i + 1) = 0.025*i
    z_n(25*j + i + 1) = 0.025*j
  end
end
for j = 0:2
  for i = 0:16
    x_n(425 + 17*j + i + 1) = 0.1 + 0.025*i
    z_n(425 + 17*j + i + 1) = 0.4 + j*t_v/2
  end
end
S_c = zeros(476, 1)
for k = 1:476
  S_c(k) = S_n(k, c_v)
end
zx_3 = x_n(301:476)
zz_3 = z_n(301:476)
σ_y3 = S_c(301:476)
xf_3 = x_n
zf_3 = z_n
σ_tot3 = S_c
#show
#campo(zx_3, zz_3, C_z, σ_y3)
#: Caso 2 con el pedestal entero (la zona tensionada es una cuña pequeña bajo el borde cargado):
#hide
c_v = 2
t_v = casos(c_v, 1)
x_n = zeros(476, 1)
z_n = zeros(476, 1)
for j = 0:16
  for i = 0:24
    x_n(25*j + i + 1) = 0.025*i
    z_n(25*j + i + 1) = 0.025*j
  end
end
for j = 0:2
  for i = 0:16
    x_n(425 + 17*j + i + 1) = 0.1 + 0.025*i
    z_n(425 + 17*j + i + 1) = 0.4 + j*t_v/2
  end
end
S_c = zeros(476, 1)
for k = 1:476
  S_c(k) = S_n(k, c_v)
end
zx_2 = x_n(301:476)
zz_2 = z_n(301:476)
σ_y2 = S_c(301:476)
xf_2 = x_n
zf_2 = z_n
σ_tot2 = S_c
#show
#campo(xf_2, zf_2, C_n, σ_tot2)

### 8c · El objeto en 3D: placa y pedestal extruidos (b = 400 mm), color = σ_y [MPa]
#: Es el mismo corte extruido el ancho b. Deformada a escala (factor k_def: el mayor desplazamiento se dibuja como 15 mm). Arrastra para girar y pasa el cursor:
#hide
B_0 = [1, 2]
v_0 = zeros(1, 2)
#show
#hide
S_3 = zeros(948, 4)
nq = 0
for j = 0:15
  for i = 0:23
    a = 25*j + i + 1
    nq = nq + 1
    S_3(nq, 1) = a
    S_3(nq, 2) = a + 1
    S_3(nq, 3) = a + 26
    S_3(nq, 4) = a + 25
    nq = nq + 1
    S_3(nq, 1) = a + 476
    S_3(nq, 2) = a + 477
    S_3(nq, 3) = a + 502
    S_3(nq, 4) = a + 501
  end
end
for j = 0:1
  for i = 0:15
    a = 425 + 17*j + i + 1
    nq = nq + 1
    S_3(nq, 1) = a
    S_3(nq, 2) = a + 1
    S_3(nq, 3) = a + 18
    S_3(nq, 4) = a + 17
    nq = nq + 1
    S_3(nq, 1) = a + 476
    S_3(nq, 2) = a + 477
    S_3(nq, 3) = a + 494
    S_3(nq, 4) = a + 493
  end
end
for j = 0:15
  a = 25*j + 1
  nq = nq + 1
  S_3(nq, 1) = a
  S_3(nq, 2) = a + 25
  S_3(nq, 3) = a + 501
  S_3(nq, 4) = a + 476
  a = 25*j + 25
  nq = nq + 1
  S_3(nq, 1) = a
  S_3(nq, 2) = a + 25
  S_3(nq, 3) = a + 501
  S_3(nq, 4) = a + 476
end
for i = 0:23
  a = i + 1
  nq = nq + 1
  S_3(nq, 1) = a
  S_3(nq, 2) = a + 1
  S_3(nq, 3) = a + 477
  S_3(nq, 4) = a + 476
  a = 400 + i + 1
  nq = nq + 1
  S_3(nq, 1) = a
  S_3(nq, 2) = a + 1
  S_3(nq, 3) = a + 477
  S_3(nq, 4) = a + 476
end
for j = 0:1
  a = 425 + 17*j + 1
  nq = nq + 1
  S_3(nq, 1) = a
  S_3(nq, 2) = a + 17
  S_3(nq, 3) = a + 493
  S_3(nq, 4) = a + 476
  a = 425 + 17*j + 17
  nq = nq + 1
  S_3(nq, 1) = a
  S_3(nq, 2) = a + 17
  S_3(nq, 3) = a + 493
  S_3(nq, 4) = a + 476
end
for i = 0:15
  a = 425 + i + 1
  nq = nq + 1
  S_3(nq, 1) = a
  S_3(nq, 2) = a + 1
  S_3(nq, 3) = a + 477
  S_3(nq, 4) = a + 476
  a = 459 + i + 1
  nq = nq + 1
  S_3(nq, 1) = a
  S_3(nq, 2) = a + 1
  S_3(nq, 3) = a + 477
  S_3(nq, 4) = a + 476
end
#show
#: **Caso 2** (t = 25 mm, e = 100 mm):
#hide
c_v = 2
t_v = casos(c_v, 1)
x_n = zeros(476, 1)
z_n = zeros(476, 1)
for j = 0:16
  for i = 0:24
    x_n(25*j + i + 1) = 0.025*i
    z_n(25*j + i + 1) = 0.025*j
  end
end
for j = 0:2
  for i = 0:16
    x_n(425 + 17*j + i + 1) = 0.1 + 0.025*i
    z_n(425 + 17*j + i + 1) = 0.4 + j*t_v/2
  end
end
S_c = zeros(476, 1)
for k = 1:476
  S_c(k) = S_n(k, c_v)
end
zx_2 = x_n(301:476)
zz_2 = z_n(301:476)
σ_y2 = S_c(301:476)
xf_2 = x_n
zf_2 = z_n
σ_tot2 = S_c
#show
#hide
c_v = 2
t_v = casos(c_v, 1)
X_3 = zeros(952, 3)
U_3 = zeros(952, 3)
sg_3 = zeros(952, 1)
for k = 1:476
  X_3(k, 1) = x_n(k)
  X_3(k, 3) = z_n(k)
  X_3(k + 476, 1) = x_n(k)
  X_3(k + 476, 2) = bp
  X_3(k + 476, 3) = z_n(k)
  U_3(k, 1) = U_r(2*k - 1, c_v)
  U_3(k, 3) = U_r(2*k, c_v)
  U_3(k + 476, 1) = U_r(2*k - 1, c_v)
  U_3(k + 476, 3) = U_r(2*k, c_v)
  sg_3(k) = S_n(k, c_v)
  sg_3(k + 476) = S_n(k, c_v)
end
u_max = 0
for k = 1:952
  u_max = max(u_max, abs(U_r(k, c_v)))
end
k_def = 0.015/u_max
X3_2 = X_3
U3_2 = U_3
sg3_2 = sg_3
kd_2 = k_def
#show
kd_2 'factor de escala de la deformada (1 = tamaño real)
#modelo3d(X3_2, S_3, B_0, sg3_2, v_0, U3_2, kd_2)
#: **Caso 3** (placa delgada t = 10 mm):
#hide
c_v = 3
t_v = casos(c_v, 1)
x_n = zeros(476, 1)
z_n = zeros(476, 1)
for j = 0:16
  for i = 0:24
    x_n(25*j + i + 1) = 0.025*i
    z_n(25*j + i + 1) = 0.025*j
  end
end
for j = 0:2
  for i = 0:16
    x_n(425 + 17*j + i + 1) = 0.1 + 0.025*i
    z_n(425 + 17*j + i + 1) = 0.4 + j*t_v/2
  end
end
S_c = zeros(476, 1)
for k = 1:476
  S_c(k) = S_n(k, c_v)
end
zx_3 = x_n(301:476)
zz_3 = z_n(301:476)
σ_y3 = S_c(301:476)
xf_3 = x_n
zf_3 = z_n
σ_tot3 = S_c
#show
#hide
c_v = 3
t_v = casos(c_v, 1)
X_3 = zeros(952, 3)
U_3 = zeros(952, 3)
sg_3 = zeros(952, 1)
for k = 1:476
  X_3(k, 1) = x_n(k)
  X_3(k, 3) = z_n(k)
  X_3(k + 476, 1) = x_n(k)
  X_3(k + 476, 2) = bp
  X_3(k + 476, 3) = z_n(k)
  U_3(k, 1) = U_r(2*k - 1, c_v)
  U_3(k, 3) = U_r(2*k, c_v)
  U_3(k + 476, 1) = U_r(2*k - 1, c_v)
  U_3(k + 476, 3) = U_r(2*k, c_v)
  sg_3(k) = S_n(k, c_v)
  sg_3(k + 476) = S_n(k, c_v)
end
u_max = 0
for k = 1:952
  u_max = max(u_max, abs(U_r(k, c_v)))
end
k_def = 0.015/u_max
X3_3 = X_3
U3_3 = U_3
sg3_3 = sg_3
kd_3 = k_def
#show
kd_3 'factor de escala de la deformada (1 = tamaño real)
#modelo3d(X3_3, S_3, B_0, sg3_3, v_0, U3_3, kd_3)
