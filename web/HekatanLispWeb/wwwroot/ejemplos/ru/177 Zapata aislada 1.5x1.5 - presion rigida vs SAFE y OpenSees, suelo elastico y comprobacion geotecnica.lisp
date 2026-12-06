# Отдельный фундамент 1.50 × 1.50 м: жёсткое контактное давление, плита на пружинах и основание по МКЭ (2D-мембрана, объёмная 3D-модель) в сравнении с SAFE и OpenSees, геотехническая проверка
#numerico

## 1 · Исходные данные
#dibujo("Фундамент и колонна: фасад (y = 0) и план", ud = m, escala = auto, cotas = m, alto = 120, lado = derecha)
#  linea(-1.3, 0, 1.3, 0, "media gris")
#  achurado(-B/2, -D_f, B, t, "concreto")
#  rect(-B/2, -D_f, B, t, "gruesa")
#  achurado(-c_col/2, t - D_f, c_col, D_f - t + 0.6, "concreto")
#  rect(-c_col/2, t - D_f, c_col, D_f - t + 0.6, "gruesa")
#  flecha(0, 1.45, 0, 0.62, "gruesa rojo")
#  texto(-0.25, 1.3, "P = {P:0} кН", 2.6, "d")
#  flechamomento(0, 0.95, 0.38, 150, 30, "rojo")
#  texto(0.45, 0.95, "M_y = {M_y:0} кН·м", 2.6, "i")
#  carga(B/2, -D_f, -B/2, -D_f, 0.5*q_xp/q_max, 0.5*q_xm/q_max, "давление грунта при y = 0: {q_xm:1} → {q_xp:1} кПа", "azul")
#  cota(-B/2, -D_f - 1.0, B/2, -D_f - 1.0, 0, "B = {B:2} м")
#  cota(-B/2 - 0.2, -D_f, -B/2 - 0.2, t - D_f, 0, "t = {t:2} м")
#  cota(B/2 + 0.2, -D_f, B/2 + 0.2, 0, 0, "D_f = {D_f:1} м")
#  rect(2.9 - B/2, -0.55 - B/2, B, B, "gruesa")
#  rect(2.9 - c_col/2, -0.55 - c_col/2, c_col, c_col, "gruesa denso gris")
#  flecha(2.9, -0.55, 3.9, -0.55, "fina")
#  texto(3.95, -0.55, "x", 2.6, "i")
#  flecha(2.9, -0.55, 2.9, 0.45, "fina")
#  texto(2.95, 0.45, "y", 2.6, "i")
#  circulo(2.9 + B/2, -0.55 - B/2, 0.05, "rojo denso")
#  texto(2.9 + B/2 + 0.08, -0.55 - B/2 - 0.12, "q_max = {q_max:1} кПа", 2.4, "i")
#  circulo(2.9 - B/2, -0.55 + B/2, 0.05, "azul denso")
#  texto(2.9 - B/2 - 0.08, -0.55 + B/2 + 0.12, "q_min = {q_min:1} кПа", 2.4, "d")
#  texto(2.9, -0.55 - B/2 - 0.3, "план · M_x = {M_x:0} кН·м, M_y = {M_y:0} кН·м", 2.4, "c")
#  hover([2.9 + B/2, 2.9 - B/2, 2.9 + B/2, 2.9 - B/2, 2.9], [-0.55 - B/2, -0.55 + B/2, -0.55 + B/2, -0.55 - B/2, -0.55], "q = {#1:2} кПа (жёсткий)", [q_max, q_min, P/A + (M_y - M_x)*B/2/I, P/A - (M_y - M_x)*B/2/I, P/A])
#fin

B = 1.5 'сторона [m]
t = 0.6 'толщина [m]
D_f = 1.5 'глубина заложения [m]
P = 400 'осевая нагрузка [kN]
M_x = 40 'момент относительно x [kN·m]
M_y = 20 'момент относительно y [kN·m]
k_s = 20000 'коэффициент постели [kN/m3]
gamma = 18 'удельный вес грунта [kN/m3]
phi = 30 'угол внутреннего трения [градусы]
E_s = 20000 'модуль грунта [kPa]
nu_s = 0.3 'коэффициент Пуассона грунта
FS = 3 'коэффициент запаса

## 2 · Жёсткий фундамент: линейное давление

#sust
A = B^2
I = B^4/12
e_x = M_y/P
e_y = M_x/P
#equ
q(x, y) = P/A + M_y·x/I - M_x·y/I
#sust
q_max = q(B/2, -B/2)
q_min = q(-B/2, B/2)
#equ
c_col = 0.4 'сторона колонны [m]
q_xp = q(B/2, 0) 'давление при x = +B/2, y = 0 [kPa]
q_xm = q(-B/2, 0) 'давление при x = −B/2, y = 0 [kPa]
#sust
#contourf(q(x, y), [-B/2 B/2], [-B/2 B/2])
#: Правило правой руки: M_x > 0 сжимает сторону −y, M_y > 0 — сторону +x. e_x, e_y ≤ B/6 = 0.25 м: вся подошва сжата.

## 3 · Hekatan LISP методом конечных элементов: плита MITC4 на основании Винклера

#: Та же модель, что в SAFE и OpenSees, собранная здесь шаг за шагом: плита Миндлина из 4 узлов со сдвигом MITC4 (элемент ShellMITC4 из OpenSees), 3 степени свободы в узле [w, θ_x, θ_y], сетка 10 × 10, пружины основания k_s·A_trib в каждом узле.

#: **Символы: функции формы и якобиан.** Элемент со сторонами 2a × 2b, естественные координаты ξ, η ∈ [−1, 1]. Функция формы узла 1 и отображение x(ξ), y(η):
N_1 = Simplify{(1-xi)*(1-eta)/4}
x_s = Simplify{a*(-(1-xi)*(1-eta)/4 + (1+xi)*(1-eta)/4 + (1+xi)*(1+eta)/4 - (1-xi)*(1+eta)/4)}
y_s = Simplify{b*(-(1-xi)*(1-eta)/4 - (1+xi)*(1-eta)/4 + (1+xi)*(1+eta)/4 + (1-xi)*(1+eta)/4)}
J_11 = Partial{a*xi @ xi}
J_22 = Partial{b*eta @ eta}
J_12 = Partial{a*xi @ eta}
J_det = Simplify{a*b - 0*0}
#: det J = a·b переводит dξ·dη в dx·dy. Производные по x и y: ∂N/∂x = (1/a)·∂N/∂ξ, ∂N/∂y = (1/b)·∂N/∂η:
N_1_x = Simplify{Partial{(1-xi)*(1-eta)/4 @ xi}/a}
N_1_y = Simplify{Partial{(1-xi)*(1-eta)/4 @ eta}/b}
#: **Символы: жёсткости плиты и сдвиг MITC4.** Изгиб D = E·t³/(12(1 − ν²)); сдвиг C_s = (5/6)·G·t. Деформация γ_xz берётся не в точках Гаусса (это приводит к запиранию тонкой плиты), а в серединах сторон A = (0, −1), B = (0, 1) и интерполируется по η:
D_flex = Simplify{E*h^3/(12*(1-nu^2))}
C_shear = Simplify{5/6*E/(2*(1+nu))*h}
g_xz = Simplify{(1-eta)/2*g_A + (1+eta)/2*g_B}
#: Замкнутая форма двух членов матрицы элемента (проинтегрированных вручную по 2a × 2b):
K_ww = Simplify{C*(b/(3*a) + a/(3*b))}
K_tt = Simplify{D*b/(3*a) + D*(1-nu)*a/(6*b) + C*a*b/3}

#: **Числа: матрица элемента 12 × 12** с 2 × 2 точками Гаусса:
E_c = 24.87e6 'модуль бетона [kPa]
nu_c = 0.2 'коэффициент Пуассона бетона
n_x = 10 'элементов на сторону
h_e = B/n_x 'сторона элемента [m]
a_e = h_e/2 'половина стороны [m]
D_0 = E_c·t^3/(12·(1 - nu_c^2)) 'изгибная жёсткость [kN·m]
C_s = 5/6·E_c/(2·(1 + nu_c))·t 'сдвиговая жёсткость [kN/m]
D_b = D_0·[1, nu_c, 0; nu_c, 1, 0; 0, 0, (1 - nu_c)/2]
N_n(r, s) = [(1 - r)·(1 - s)/4, (1 + r)·(1 - s)/4, (1 + r)·(1 + s)/4, (1 - r)·(1 + s)/4]
d_x(r, s) = [-(1 - s)/4, (1 - s)/4, (1 + s)/4, -(1 + s)/4]/a_e
d_y(r, s) = [-(1 - r)/4, -(1 + r)/4, (1 + r)/4, (1 - r)/4]/a_e
#hide
S_w = zeros(4, 12)
S_x = zeros(4, 12)
S_y = zeros(4, 12)
for k = 1:4
  S_w(k, 3·k - 2) = 1
  S_x(k, 3·k - 1) = 1
  S_y(k, 3·k) = 1
end
#show
B_b(r, s) = [transpose(d_x(r, s))·S_y; -transpose(d_y(r, s))·S_x; transpose(d_y(r, s))·S_y - transpose(d_x(r, s))·S_x]
B_xz(r, s) = transpose(d_x(r, s))·S_w + transpose(N_n(r, s))·S_y
B_yz(r, s) = transpose(d_y(r, s))·S_w - transpose(N_n(r, s))·S_x
G_xz(r, s) = (1 - s)/2·B_xz(0, -1) + (1 + s)/2·B_xz(0, 1)
G_yz(r, s) = (1 - r)/2·B_yz(-1, 0) + (1 + r)/2·B_yz(1, 0)
g_p = 1/sqrt(3) 'координата Гаусса
r_g = [-g_p, g_p, g_p, -g_p]
s_g = [-g_p, -g_p, g_p, g_p]
j_d = a_e^2 'det J [m2]
#hide
K_e = zeros(12, 12)
for p = 1:4
  B_1 = B_b(r_g(p), s_g(p))
  g_1 = G_xz(r_g(p), s_g(p))
  g_2 = G_yz(r_g(p), s_g(p))
  K_e = K_e + j_d·(transpose(B_1)·D_b·B_1 + C_s·(transpose(g_1)·g_1 + transpose(g_2)·g_2))
end
#show
#: Проверка по замкнутым формам (должны давать 0):
dK_ww = round(K_e(1, 1) - C_s·2/3, 6)
dK_tt = round(K_e(3, 3) - (D_0/3 + D_0·(1 - nu_c)/6 + C_s·a_e^2/3), 6)

#: **Сетка, пружины, нагрузка, сборка и решение.** Узлы по строкам, начиная с (−B/2, −B/2); пружина k_s·A_trib (угол h²/4, край h²/2, внутри h²); P, M_x, M_y в центральном узле:
n_n = n_x + 1
n_j = n_n^2
n_g = 3·n_j
#hide
e_j = zeros(n_x^2, 4)
for j = 1:n_x
  for i = 1:n_x
    nd = (j - 1)·n_n + i
    e_j((j - 1)·n_x + i, 1) = nd
    e_j((j - 1)·n_x + i, 2) = nd + 1
    e_j((j - 1)·n_x + i, 3) = nd + n_n + 1
    e_j((j - 1)·n_x + i, 4) = nd + n_n
  end
end
A_n = zeros(n_j, 1)
for e = 1:n_x^2
  for c = 1:4
    A_n(e_j(e, c)) = A_n(e_j(e, c)) + h_e^2/4
  end
end
K = zeros(n_g, n_g)
for e = 1:n_x^2
  g = [3·e_j(e, 1) - 2, 3·e_j(e, 1) - 1, 3·e_j(e, 1), 3·e_j(e, 2) - 2, 3·e_j(e, 2) - 1, 3·e_j(e, 2), 3·e_j(e, 3) - 2, 3·e_j(e, 3) - 1, 3·e_j(e, 3), 3·e_j(e, 4) - 2, 3·e_j(e, 4) - 1, 3·e_j(e, 4)]
  K(g, g) = K(g, g) + K_e
end
for nd = 1:n_j
  K(3·nd - 2, 3·nd - 2) = K(3·nd - 2, 3·nd - 2) + k_s·A_n(nd)
end
n_c = (n_x/2)·n_n + n_x/2 + 1
F = zeros(n_g, 1)
F(3·n_c - 2) = -P
F(3·n_c - 1) = M_x
F(3·n_c) = M_y
U_f = clsolve(K, F)
p_f = zeros(n_j, 1)
R_f = 0
for nd = 1:n_j
  p_f(nd) = -k_s·U_f(3·nd - 2)
  R_f = R_f + p_f(nd)·A_n(nd)
end
P_m = zeros(n_n, n_n)
for j = 1:n_n
  for i = 1:n_n
    P_m(i, j) = p_f((j - 1)·n_n + i)
  end
end
#show
R_f 'сумма реакций грунта = P [kN]
p_fem(x, y) = spline(1 + (x + B/2)/h_e, 1 + (y + B/2)/h_e, P_m)
#contourf(p_fem(x, y), [-B/2 B/2], [-B/2 B/2])
#: **3D:** то же давление грунта в виде поверхности (на пружинах Винклера осадка w = p/k_s имеет ту же форму). Тяните для вращения, наведите курсор, чтобы увидеть значение:
#surf(p_fem(x, y), [-B/2 B/2], [-B/2 B/2])

## 4 · Проверка: Hekatan LISP vs SAFE 20 vs OpenSees

#: Одна и та же сетка узел в узел, offsets = 0. Угловые узлы: 121 (+,+), 111 (−,+), 11 (+,−), 1 (−,−); центральный узел 61.
#equ
t_rig = [q(B/2, -B/2), q(-B/2, -B/2), q(B/2, B/2), q(-B/2, B/2), q(0, 0)] 'формула жёсткого фундамента [kPa]
t_hek = [p_f(11), p_f(1), p_f(n_j), p_f(n_j - n_x), p_f(n_c)] 'Hekatan LISP MITC4 [kPa]
t_safe = [281.947055, 212.251649, 142.556242, 72.860836, 178.821362] 'SAFE 20 [kPa]
t_ops = [281.960118, 212.260957, 142.561796, 72.862635, 178.811271] 'OpenSees ShellMITC4 [kPa]
#tabla("Точка (x; y) [м]","Жёсткая формула [кПа]:2","Hekatan LISP [кПа]:6","OpenSees [кПа]:6","SAFE 20 [кПа]:6")({"(0.75; −0.75)","(−0.75; −0.75)","(0.75; 0.75)","(−0.75; 0.75)","(0; 0)"}; t_rig; t_hek; t_ops; t_safe)
d_ops = max(abs(t_hek - t_ops)) 'макс |Hekatan − OpenSees| [kPa]
d_safe = max(abs(t_hek - t_safe)) 'макс |Hekatan − SAFE| [kPa]
#: Hekatan LISP и OpenSees решают один и тот же элемент (MITC4) с теми же пружинами: результаты совпадают во всех приведённых цифрах. Толстая плита SAFE — несколько иной элемент: 0.005 %. Отличие в 1–2.5 % от жёсткой формулы — это изгиб реального фундамента толщиной 0.60 м.

## 5 · Основание по МКЭ (1): 2D-мембрана, плоская деформация

#: Теперь сетка строится для самого ОСНОВАНИЯ (а не пружин): вертикальный разрез через фундамент при y = 0, основание шириной 4.5 м и глубиной 3 м из четырёхугольников 0.25 м, сверху бетонный фундамент толщиной 0.60 м (6 × 2 четырёхугольника). Плоская деформация: полоса 1 м, нагрузка P/B и M_y/B на погонный метр. Низ закреплён, боковые стороны на катках. Та же сетка в OpenSees (quad PlaneStrain).
#: **Символы: матрица D плоской деформации** (σ = D·ε, ε_z = 0) и деформация четырёхугольника из 4 узлов, ε = B·u, где ε_x = ∂u/∂x, ε_y = ∂v/∂y, γ_xy = ∂u/∂y + ∂v/∂x:
d_11 = Simplify{E*(1-nu)/((1+nu)*(1-2*nu))}
d_12 = Simplify{E*nu/((1+nu)*(1-2*nu))}
d_33 = Simplify{E/(2*(1+nu))}
#: **Символы: четырёхугольник шаг за шагом.** Те же билинейные функции формы и тот же якобиан J = diag(a, b), что и у плиты (раздел 3). Производные N_1 по x и y (столбцы B для узла 1):
N_q1x = Simplify{Partial{(1-xi)*(1-eta)/4 @ xi}/a}
N_q1y = Simplify{Partial{(1-xi)*(1-eta)/4 @ eta}/b}
#: K(u_1, u_1) = ∫∫ (d_11·N_1,x² + d_33·N_1,y²)·det J dξ dη, проинтегрировано в символах:
K_uu = Simplify{Area{Area{(D_11*((eta-1)/(4*a))^2 + D_33*((xi-1)/(4*b))^2)*a*b @ xi = -1 : 1} @ eta = -1 : 1}}
#: Матрица элемента K_e = ∫ Bᵀ·D·B·det J dξ dη, 2 × 2 точки Гаусса (полное интегрирование, как у quad в OpenSees).
h_s = 0.25 'сторона элемента грунта [m]
W_s = 4.5 'ширина грунта [m]
H_s = 3 'глубина грунта [m]
#hide
n_sx = W_s/h_s
n_sy = H_s/h_s
D_s2 = E_s/((1 + nu_s)·(1 - 2·nu_s))·[1 - nu_s, nu_s, 0; nu_s, 1 - nu_s, 0; 0, 0, (1 - 2·nu_s)/2]
D_c2 = E_c/((1 + nu_c)·(1 - 2·nu_c))·[1 - nu_c, nu_c, 0; nu_c, 1 - nu_c, 0; 0, 0, (1 - 2·nu_c)/2]
S_u = zeros(4, 8)
S_v = zeros(4, 8)
for k = 1:4
  S_u(k, 2·k - 1) = 1
  S_v(k, 2·k) = 1
end
#show
d_r(r, s) = [-(1 - s)/4, (1 - s)/4, (1 + s)/4, -(1 + s)/4]
d_s(r, s) = [-(1 - r)/4, -(1 + r)/4, (1 + r)/4, (1 - r)/4]
B_q(r, s, a, b) = [transpose(d_r(r, s))·S_u/a; transpose(d_s(r, s))·S_v/b; transpose(d_s(r, s))·S_u/b + transpose(d_r(r, s))·S_v/a]
#hide
K_s2 = zeros(8, 8)
K_c2 = zeros(8, 8)
for p = 1:4
  B_1 = B_q(r_g(p), s_g(p), h_s/2, h_s/2)
  K_s2 = K_s2 + h_s^2/4·transpose(B_1)·D_s2·B_1
  B_2 = B_q(r_g(p), s_g(p), h_s/2, t/4)
  K_c2 = K_c2 + h_s·t/8·transpose(B_2)·D_c2·B_2
end
n_2 = n_sx + 1
n_ss = n_2·(n_sy + 1)
n_t2 = n_ss + 14
F_n = zeros(3, 7)
for m = 1:7
  F_n(1, m) = n_sy·n_2 + (n_sx/2 - 3) + m
  F_n(2, m) = n_ss + m
  F_n(3, m) = n_ss + 7 + m
end
K_2 = zeros(2·n_t2, 2·n_t2)
for j = 1:n_sy
  for i = 1:n_sx
    nd = (j - 1)·n_2 + i
    c_4 = [nd, nd + 1, nd + 1 + n_2, nd + n_2]
    g = [2·c_4(1) - 1, 2·c_4(1), 2·c_4(2) - 1, 2·c_4(2), 2·c_4(3) - 1, 2·c_4(3), 2·c_4(4) - 1, 2·c_4(4)]
    K_2(g, g) = K_2(g, g) + K_s2
  end
end
for k = 1:2
  for m = 1:6
    c_4 = [F_n(k, m), F_n(k, m + 1), F_n(k + 1, m + 1), F_n(k + 1, m)]
    g = [2·c_4(1) - 1, 2·c_4(1), 2·c_4(2) - 1, 2·c_4(2), 2·c_4(3) - 1, 2·c_4(3), 2·c_4(4) - 1, 2·c_4(4)]
    K_2(g, g) = K_2(g, g) + K_c2
  end
end
for i = 1:n_2
  K_2(2·i - 1, 2·i - 1) = K_2(2·i - 1, 2·i - 1) + 1e20
  K_2(2·i, 2·i) = K_2(2·i, 2·i) + 1e20
end
for j = 2:n_sy + 1
  K_2(2·((j - 1)·n_2 + 1) - 1, 2·((j - 1)·n_2 + 1) - 1) = K_2(2·((j - 1)·n_2 + 1) - 1, 2·((j - 1)·n_2 + 1) - 1) + 1e20
  K_2(2·(j·n_2) - 1, 2·(j·n_2) - 1) = K_2(2·(j·n_2) - 1, 2·(j·n_2) - 1) + 1e20
end
F_2 = zeros(2·n_t2, 1)
F_2(2·F_n(3, 3)) = -P/B/4 + M_y/B/0.5
F_2(2·F_n(3, 4)) = -P/B/2
F_2(2·F_n(3, 5)) = -P/B/4 - M_y/B/0.5
U_2 = clsolve(K_2, F_2)
f_2 = zeros(n_t2, 1)
for i = 1:n_sx
  nd = (n_sy - 1)·n_2 + i
  c_4 = [nd, nd + 1, nd + 1 + n_2, nd + n_2]
  u_e = [U_2(2·c_4(1) - 1), U_2(2·c_4(1)), U_2(2·c_4(2) - 1), U_2(2·c_4(2)), U_2(2·c_4(3) - 1), U_2(2·c_4(3)), U_2(2·c_4(4) - 1), U_2(2·c_4(4))]
  f_e = K_s2·u_e
  f_2(c_4(3)) = f_2(c_4(3)) + f_e(6)
  f_2(c_4(4)) = f_2(c_4(4)) + f_e(8)
end
q_2 = zeros(7, 1)
x_2 = zeros(7, 1)
l_t = [h_s/2, h_s, h_s, h_s, h_s, h_s, h_s/2]
for m = 1:7
  x_2(m) = -B/2 + (m - 1)·h_s
  q_2(m) = -f_2(F_n(1, m))/l_t(m)
end
#show
w_2 = [-1000·U_2(2·F_n(3, 4)), -1000·U_2(2·F_n(1, 1)), -1000·U_2(2·F_n(1, 7)), -1000·U_2(2·((H_s - 1.5)/h_s·n_2 + n_sx/2 + 1)), -1000·U_2(2·(n_sy·n_2 + n_sx/2 + 7))] 'осадки [mm]: центр сверху фундамента, края −x и +x фундамента, грунт на глубине 1.5 m, поверхность при x = 1.5 m
w2_ops = [11.209830, 10.342998, 12.017109, 4.703981, 3.607047] 'OpenSees quad PlaneStrain, те же узлы [mm]
q2_ops = [381.707985, 129.868413, 113.408390, 113.706140, 122.403693, 152.641280, 487.569516] 'контактное давление OpenSees [kPa]
q2_rig = [q(-0.75, 0), q(-0.5, 0), q(-0.25, 0), q(0, 0), q(0.25, 0), q(0.5, 0), q(0.75, 0)] 'формула жёсткого фундамента при y = 0 [kPa]
#tabla("x [м]:2","Жёсткая формула [кПа]:2","Hekatan LISP, 2D-основание [кПа]:6","OpenSees [кПа]:6")(x_2; q2_rig; q_2; q2_ops)
#dibujo("Модель 2D: основание 4.5 × 3 м, фундамент и контактное давление (красный: МКЭ основания, синий: жёсткая формула)", ud = m, escala = auto, cotas = m, alto = 120)
#  rect(-W_s/2, -H_s, W_s, H_s, "fina gris tenue")
#  achurado(-B/2, 0, B, t, "concreto")
#  rect(-B/2, 0, B, t, "gruesa")
#  linea(-W_s/2 - 0.1, -H_s, W_s/2 + 0.1, -H_s, "muygruesa")
#  texto(0, -H_s - 0.25, "закрепление", 2.4, "c")
#  texto(-W_s/2 - 0.05, -H_s/2, "каток", 2.4, "d")
#  texto(W_s/2 + 0.05, -H_s/2, "каток", 2.4, "i")
#  flecha(0, 1.6, 0, 0.62, "gruesa rojo")
#  texto(0.08, 1.4, "P/B = {P/B:1} кН/м, M_y/B = {M_y/B:1} кН·м/м", 2.4, "i")
#  polilinea(x_2, -0.004*q_2, "gruesa rojo")
#  polilinea(x_2, -0.004*q2_rig, "media azul")
#  linea(-B/2, 0, -B/2, -0.004*q_2(1), "fina rojo")
#  linea(B/2, 0, B/2, -0.004*q_2(7), "fina rojo")
#  texto(B/2 + 0.08, -0.004*q_2(7), "{q_2(7):0} кПа", 2.4, "i")
#  texto(-B/2 - 0.08, -0.004*q_2(1), "{q_2(1):0} кПа", 2.4, "d")
#  hover(x_2, -0.004*q_2, "x = {#1:2} м · q = {#2:1} кПа (МКЭ основания)", x_2, q_2)
#  hover(x_2, -0.004*q2_rig, "x = {#1:2} м · q = {#2:1} кПа (жёсткий)", x_2, q2_rig)
#fin
dw_2 = max(abs(w_2 - w2_ops)) 'макс |Hekatan − OpenSees| по осадке [mm]
dq_2 = max(abs(q_2 - q2_ops)) 'макс |Hekatan − OpenSees| по контактному давлению [kPa]
dK_q = round(K_s2(1, 1) - (D_s2(1, 1) + D_s2(3, 3))/3, 6) 'K(u1,u1): численная − символьная замкнутая форма (a = b), должно быть 0
#: Контактное давление — это сила, которую каждый узел фундамента передаёт основанию (внутреннее усилие вышележащих элементов основания), делённая на его грузовую длину; сумма даёт ровно P/B. В сплошном основании жёсткий фундамент **концентрирует давление по краям** (382 и 488 кПа против 114 кПа посередине): пружины (Винклер) этого показать не могут, а сетка основания — могут.
#: **Луковица давлений** (то, что описывает Буссинеск, здесь по МКЭ): вертикальное напряжение σ_y в основании, σ = D·B·u в центре каждого четырёхугольника, осреднённое по узлам. Сжатие положительно [кПа]; значение видно при наведении курсора:
#hide
S_2 = zeros(n_ss, 1)
c_2 = zeros(n_ss, 1)
B_0 = B_q(0, 0, h_s/2, h_s/2)
for j = 1:n_sy
  for i = 1:n_sx
    nd = (j - 1)·n_2 + i
    c_4 = [nd, nd + 1, nd + 1 + n_2, nd + n_2]
    u_e = [U_2(2·c_4(1) - 1), U_2(2·c_4(1)), U_2(2·c_4(2) - 1), U_2(2·c_4(2)), U_2(2·c_4(3) - 1), U_2(2·c_4(3)), U_2(2·c_4(4) - 1), U_2(2·c_4(4))]
    s_e = D_s2·B_0·u_e
    for m = 1:4
      S_2(c_4(m)) = S_2(c_4(m)) - s_e(2)
      c_2(c_4(m)) = c_2(c_4(m)) + 1
    end
  end
end
G_2 = zeros(n_2, n_sy + 1)
for j = 1:n_sy + 1
  for i = 1:n_2
    G_2(i, j) = S_2((j - 1)·n_2 + i)/c_2((j - 1)·n_2 + i)
  end
end
#show
s_y2(x, y) = spline(1 + (x + W_s/2)/h_s, 1 + (y + H_s)/h_s, G_2)
#contourf(s_y2(x, y), [-W_s/2 W_s/2], [-H_s 0])

## 6 · Основание по МКЭ (2): объёмная 3D-модель

#: Фундамент целиком на блоке 3D-грунта 6 × 4.5 × 3 м из восьмиузловых гексаэдров по 0.75 м (6 × 6 × 4); фундамент — 2 × 2 бетонных гексаэдра 0.75 × 0.75 × 0.60. Низ закреплён, боковые стороны на катках; P, M_x, M_y приложены сверху фундамента. Та же сетка в OpenSees (stdBrick).
#: **Символы: функция формы гексаэдра** (естественные координаты ξ, η, ζ) и матрица D твёрдого тела (λ, G):
N_b1 = Simplify{(1-xi)*(1-eta)*(1-zeta)/8}
l_am = Simplify{E*nu/((1+nu)*(1-2*nu))}
G_s = Simplify{E/(2*(1+nu))}
#: **Отображение и якобиан.** Гексаэдр со сторонами 2a × 2b × 2c_z: x = Σ N_i·x_i по 8 углам (±a, ±b, ±c_z):
x_b = Simplify{a*(-(1-xi)*(1-eta)*(1-zeta) + (1+xi)*(1-eta)*(1-zeta) + (1+xi)*(1+eta)*(1-zeta) - (1-xi)*(1+eta)*(1-zeta) - (1-xi)*(1-eta)*(1+zeta) + (1+xi)*(1-eta)*(1+zeta) + (1+xi)*(1+eta)*(1+zeta) - (1-xi)*(1+eta)*(1+zeta))/8}
J_b11 = Partial{a*xi @ xi}
J_b22 = Partial{b*eta @ eta}
J_b33 = Partial{c_z*zeta @ zeta}
J_b12 = Partial{a*xi @ eta}
detJ_b = Simplify{a*b*c_z}
#: J = diag(a, b, c_z), det J = a·b·c_z. Производные N_1 по x, y, z (∂/∂x = (1/a)·∂/∂ξ …):
N_b1x = Simplify{Partial{(1-xi)*(1-eta)*(1-zeta)/8 @ xi}/a}
N_b1y = Simplify{Partial{(1-xi)*(1-eta)*(1-zeta)/8 @ eta}/b}
N_b1z = Simplify{Partial{(1-xi)*(1-eta)*(1-zeta)/8 @ zeta}/c_z}
#: D твёрдого тела: d_11 = λ + 2G на диагонали нормальных деформаций, λ вне диагонали, G для сдвигов:
d_b11 = Simplify{E*nu/((1+nu)*(1-2*nu)) + E/(1+nu)}
#: K(u_1, u_1) = ∫∫∫ ((λ + 2G)·N_1,x² + G·N_1,y² + G·N_1,z²)·det J dξ dη dζ, проинтегрировано в символах:
K_bu = Simplify{Area{Area{Area{(D_11*((1-eta)*(1-zeta)/(8*a))^2 + G*((1-xi)*(1-zeta)/(8*b))^2 + G*((1-xi)*(1-eta)/(8*c_z))^2)*a*b*c_z @ xi = -1 : 1} @ eta = -1 : 1} @ zeta = -1 : 1}}
h_3 = 0.75 'сторона гексаэдра [m]
W_3 = 4.5 'ширина блока грунта [m]
H_3 = 3 'глубина блока грунта [m]
#hide
D_s3 = zeros(6, 6)
D_c3 = zeros(6, 6)
for i = 1:3
  for j = 1:3
    D_s3(i, j) = E_s·nu_s/((1 + nu_s)·(1 - 2·nu_s))
    D_c3(i, j) = E_c·nu_c/((1 + nu_c)·(1 - 2·nu_c))
  end
  D_s3(i, i) = D_s3(i, i) + E_s/(1 + nu_s)
  D_c3(i, i) = D_c3(i, i) + E_c/(1 + nu_c)
  D_s3(i + 3, i + 3) = E_s/(2·(1 + nu_s))
  D_c3(i + 3, i + 3) = E_c/(2·(1 + nu_c))
end
s_x = [-1, 1, 1, -1, -1, 1, 1, -1]
s_y = [-1, -1, 1, 1, -1, -1, 1, 1]
s_z = [-1, -1, -1, -1, 1, 1, 1, 1]
T_u = zeros(8, 24)
T_v = zeros(8, 24)
T_w = zeros(8, 24)
for k = 1:8
  T_u(k, 3·k - 2) = 1
  T_v(k, 3·k - 1) = 1
  T_w(k, 3·k) = 1
end
K_s3 = zeros(24, 24)
K_c3 = zeros(24, 24)
for p = 1:8
  r = s_x(p)/sqrt(3)
  s = s_y(p)/sqrt(3)
  z = s_z(p)/sqrt(3)
  a_x = zeros(8, 1)
  a_y = zeros(8, 1)
  a_z = zeros(8, 1)
  for k = 1:8
    a_x(k) = s_x(k)·(1 + s_y(k)·s)·(1 + s_z(k)·z)/8
    a_y(k) = s_y(k)·(1 + s_x(k)·r)·(1 + s_z(k)·z)/8
    a_z(k) = s_z(k)·(1 + s_x(k)·r)·(1 + s_y(k)·s)/8
  end
  B_s = [transpose(a_x)·T_u/(h_3/2); transpose(a_y)·T_v/(h_3/2); transpose(a_z)·T_w/(h_3/2); transpose(a_y)·T_u/(h_3/2) + transpose(a_x)·T_v/(h_3/2); transpose(a_z)·T_v/(h_3/2) + transpose(a_y)·T_w/(h_3/2); transpose(a_z)·T_u/(h_3/2) + transpose(a_x)·T_w/(h_3/2)]
  B_c = [transpose(a_x)·T_u/(h_3/2); transpose(a_y)·T_v/(h_3/2); transpose(a_z)·T_w/(t/2); transpose(a_y)·T_u/(h_3/2) + transpose(a_x)·T_v/(h_3/2); transpose(a_z)·T_v/(t/2) + transpose(a_y)·T_w/(h_3/2); transpose(a_z)·T_u/(t/2) + transpose(a_x)·T_w/(h_3/2)]
  K_s3 = K_s3 + (h_3/2)^3·transpose(B_s)·D_s3·B_s
  K_c3 = K_c3 + (h_3/2)^2·(t/2)·transpose(B_c)·D_c3·B_c
end
n_3 = W_3/h_3 + 1
n_z = H_3/h_3 + 1
p_2 = n_3^2
i_0 = (W_3/2 - B/2)/h_3
e_3 = n_3 - 1
e_z = n_z - 1
n_s3 = p_2·n_z
n_t3 = n_s3 + 9
K_3 = zeros(3·n_t3, 3·n_t3)
for k = 1:e_z
  for j = 1:e_3
    for i = 1:e_3
      nd = (k - 1)·p_2 + (j - 1)·n_3 + i
      c_8 = [nd, nd + 1, nd + n_3 + 1, nd + n_3, nd + p_2, nd + p_2 + 1, nd + p_2 + n_3 + 1, nd + p_2 + n_3]
      g = zeros(24, 1)
      for m = 1:8
        g(3·m - 2) = 3·c_8(m) - 2
        g(3·m - 1) = 3·c_8(m) - 1
        g(3·m) = 3·c_8(m)
      end
      K_3(g, g) = K_3(g, g) + K_s3
    end
  end
end
T_n = zeros(3, 3)
for j = 1:3
  for i = 1:3
    T_n(i, j) = n_s3 + (j - 1)·3 + i
  end
end
for j = 1:2
  for i = 1:2
    nd = e_z·p_2 + (j + i_0 - 1)·n_3 + i + i_0
    c_8 = [nd, nd + 1, nd + n_3 + 1, nd + n_3, T_n(i, j), T_n(i + 1, j), T_n(i + 1, j + 1), T_n(i, j + 1)]
    g = zeros(24, 1)
    for m = 1:8
      g(3·m - 2) = 3·c_8(m) - 2
      g(3·m - 1) = 3·c_8(m) - 1
      g(3·m) = 3·c_8(m)
    end
    K_3(g, g) = K_3(g, g) + K_c3
  end
end
for k = 1:n_z
  for j = 1:n_3
    for i = 1:n_3
      nd = (k - 1)·p_2 + (j - 1)·n_3 + i
      if k == 1
        K_3(3·nd - 2, 3·nd - 2) = K_3(3·nd - 2, 3·nd - 2) + 1e20
        K_3(3·nd - 1, 3·nd - 1) = K_3(3·nd - 1, 3·nd - 1) + 1e20
        K_3(3·nd, 3·nd) = K_3(3·nd, 3·nd) + 1e20
      else
        if i == 1
          K_3(3·nd - 2, 3·nd - 2) = K_3(3·nd - 2, 3·nd - 2) + 1e20
        end
        if i == n_3
          K_3(3·nd - 2, 3·nd - 2) = K_3(3·nd - 2, 3·nd - 2) + 1e20
        end
        if j == 1
          K_3(3·nd - 1, 3·nd - 1) = K_3(3·nd - 1, 3·nd - 1) + 1e20
        end
        if j == n_3
          K_3(3·nd - 1, 3·nd - 1) = K_3(3·nd - 1, 3·nd - 1) + 1e20
        end
      end
    end
  end
end
F_3 = zeros(3·n_t3, 1)
F_3(3·T_n(2, 2)) = -P
F_3(3·T_n(3, 2)) = -M_y/1.5
F_3(3·T_n(1, 2)) = M_y/1.5
F_3(3·T_n(2, 1)) = -M_x/1.5
F_3(3·T_n(2, 3)) = M_x/1.5
U_3 = clsolve(K_3, F_3)
f_3 = zeros(n_t3, 1)
for j = 1:e_3
  for i = 1:e_3
    nd = (e_z - 1)·p_2 + (j - 1)·n_3 + i
    c_8 = [nd, nd + 1, nd + n_3 + 1, nd + n_3, nd + p_2, nd + p_2 + 1, nd + p_2 + n_3 + 1, nd + p_2 + n_3]
    u_e = zeros(24, 1)
    for m = 1:8
      u_e(3·m - 2) = U_3(3·c_8(m) - 2)
      u_e(3·m - 1) = U_3(3·c_8(m) - 1)
      u_e(3·m) = U_3(3·c_8(m))
    end
    f_e = K_s3·u_e
    for m = 5:8
      f_3(c_8(m)) = f_3(c_8(m)) + f_e(3·m)
    end
  end
end
q_3 = zeros(9, 1)
l_3 = [h_3/2, h_3, h_3/2]
for j = 1:3
  for i = 1:3
    nd = e_z·p_2 + (j + i_0 - 1)·n_3 + i + i_0
    q_3((j - 1)·3 + i) = -f_3(nd)/(l_3(i)·l_3(j))
  end
end
#show
w_3 = [-1000·U_3(3·T_n(2, 2)), -1000·U_3(3·(e_z·p_2 + i_0·n_3 + i_0 + 3)), -1000·U_3(3·(e_z·p_2 + (i_0 + 2)·n_3 + i_0 + 1)), -1000·U_3(3·((H_3 - 1.5)/h_3·p_2 + (n_3 - 1)/2·n_3 + (n_3 + 1)/2)), -1000·U_3(3·(e_z·p_2 + (n_3 - 1)/2·n_3 + (n_3 + 1)/2 + 2))] 'осадки [mm]: центр сверху фундамента, углы (0.75; −0.75) и (−0.75; 0.75), грунт на глубине 1.5 m, поверхность при x = 1.5 m
w3_ops = [5.769229, 6.985553, 4.435608, 2.191077, 1.704312] 'OpenSees stdBrick, те же узлы [mm]
q3_ops = [365.618869, 188.051611, 428.177492, 139.667323, 65.180715, 171.923515, 240.501624, 123.539227, 303.060246] 'контактное давление OpenSees [kPa]
#tabla("Узел (x; y) [м]","Hekatan LISP, 3D-основание [кПа]:6","OpenSees [кПа]:6")({"(−0.75; −0.75)","(0; −0.75)","(0.75; −0.75)","(−0.75; 0)","(0; 0)","(0.75; 0)","(−0.75; 0.75)","(0; 0.75)","(0.75; 0.75)"}; q_3; q3_ops)
dw_3 = max(abs(w_3 - w3_ops)) 'макс |Hekatan − OpenSees| по осадке [mm]
dq_3 = max(abs(q_3 - q3_ops)) 'макс |Hekatan − OpenSees| по контактному давлению [kPa]
dK_b = round(K_s3(1, 1) - (D_s3(1, 1) + 2·D_s3(4, 4))·2·(h_3/2)/9, 6) 'K(u1,u1): численная − символьная замкнутая форма (куб a = b = c_z), должно быть 0
#: То же в 3D: углы нагружены сильнее (428 кПа в углу +x, −y, куда давят M_x и M_y), центр — слабее (65 кПа). Гексаэдры 0.75 м крупные (2 × 2 под фундаментом): это проверка метода по OpenSees, а не расчётная сетка.
#hide
S_3 = zeros(n_s3, 1)
c_3 = zeros(n_s3, 1)
a_x = zeros(8, 1)
a_y = zeros(8, 1)
a_z = zeros(8, 1)
for k = 1:8
  a_x(k) = s_x(k)/8
  a_y(k) = s_y(k)/8
  a_z(k) = s_z(k)/8
end
B_0 = [transpose(a_x)·T_u/(h_3/2); transpose(a_y)·T_v/(h_3/2); transpose(a_z)·T_w/(h_3/2); transpose(a_y)·T_u/(h_3/2) + transpose(a_x)·T_v/(h_3/2); transpose(a_z)·T_v/(h_3/2) + transpose(a_y)·T_w/(h_3/2); transpose(a_z)·T_u/(h_3/2) + transpose(a_x)·T_w/(h_3/2)]
for k = 1:e_z
  for j = 1:e_3
    for i = 1:e_3
      nd = (k - 1)·p_2 + (j - 1)·n_3 + i
      c_8 = [nd, nd + 1, nd + n_3 + 1, nd + n_3, nd + p_2, nd + p_2 + 1, nd + p_2 + n_3 + 1, nd + p_2 + n_3]
      u_e = zeros(24, 1)
      for m = 1:8
        u_e(3·m - 2) = U_3(3·c_8(m) - 2)
        u_e(3·m - 1) = U_3(3·c_8(m) - 1)
        u_e(3·m) = U_3(3·c_8(m))
      end
      s_e = D_s3·B_0·u_e
      for m = 1:8
        S_3(c_8(m)) = S_3(c_8(m)) - s_e(3)
        c_3(c_8(m)) = c_3(c_8(m)) + 1
      end
    end
  end
end
#show
#: **3D: основание как объёмное тело**, разрезанное по y = 0, чтобы заглянуть внутрь: цвет = осадка u_z [мм] (вертикальное перемещение, вниз положительное: как оседает грунт под фундаментом; НАПРЯЖЕНИЕ контакта показано на картах и в таблицах контактного давления), деформированная форма ×30, колонна как стержень, бетонный фундамент серым (это другой элемент: напряжение грунта он не несёт). Цветовые полосы и изолинии как на картах. Тяните для вращения, колесо для приближения, курсор для чтения значений:
#hide
n_f3 = e_3·e_3 + 2·(e_3/2)·e_z + 2·e_3·e_z + 8
X_3 = zeros(n_t3 + 1, 3)
u_z = zeros(n_t3 + 1, 1)
U_m = zeros(n_t3 + 1, 3)
for k = 1:n_z
  for j = 1:n_3
    for i = 1:n_3
      nd = (k - 1)·p_2 + (j - 1)·n_3 + i
      X_3(nd, 1) = -W_3/2 + (i - 1)·h_3
      X_3(nd, 2) = -W_3/2 + (j - 1)·h_3
      X_3(nd, 3) = -H_3 + (k - 1)·h_3
      u_z(nd) = -1000·U_3(3·nd)
    end
  end
end
for j = 1:3
  for i = 1:3
    X_3(T_n(i, j), 1) = -B/2 + (i - 1)·h_3
    X_3(T_n(i, j), 2) = -B/2 + (j - 1)·h_3
    X_3(T_n(i, j), 3) = t
    u_z(T_n(i, j)) = -1e30
  end
end
X_3(n_t3 + 1, 3) = t + 1
for nd = 1:n_t3
  U_m(nd, 1) = U_3(3·nd - 2)
  U_m(nd, 2) = U_3(3·nd - 1)
  U_m(nd, 3) = U_3(3·nd)
end
e_q = zeros(n_f3, 4)
f_n = 0
for k = 1:e_z
  for j = e_3/2 + 1:e_3
    for i = 1:e_3
      nd = (k - 1)·p_2 + (j - 1)·n_3 + i
      if k == 1
        f_n = f_n + 1
        e_q(f_n, 1) = nd
        e_q(f_n, 2) = nd + 1
        e_q(f_n, 3) = nd + n_3 + 1
        e_q(f_n, 4) = nd + n_3
      end
      if k == e_z
        f_n = f_n + 1
        e_q(f_n, 1) = nd + p_2
        e_q(f_n, 2) = nd + p_2 + 1
        e_q(f_n, 3) = nd + p_2 + n_3 + 1
        e_q(f_n, 4) = nd + p_2 + n_3
      end
      if i == 1
        f_n = f_n + 1
        e_q(f_n, 1) = nd
        e_q(f_n, 2) = nd + n_3
        e_q(f_n, 3) = nd + n_3 + p_2
        e_q(f_n, 4) = nd + p_2
      end
      if i == e_3
        f_n = f_n + 1
        e_q(f_n, 1) = nd + 1
        e_q(f_n, 2) = nd + n_3 + 1
        e_q(f_n, 3) = nd + n_3 + 1 + p_2
        e_q(f_n, 4) = nd + 1 + p_2
      end
      if j == e_3/2 + 1
        f_n = f_n + 1
        e_q(f_n, 1) = nd
        e_q(f_n, 2) = nd + 1
        e_q(f_n, 3) = nd + 1 + p_2
        e_q(f_n, 4) = nd + p_2
      end
      if j == e_3
        f_n = f_n + 1
        e_q(f_n, 1) = nd + n_3
        e_q(f_n, 2) = nd + n_3 + 1
        e_q(f_n, 3) = nd + n_3 + 1 + p_2
        e_q(f_n, 4) = nd + n_3 + p_2
      end
    end
  end
end
for i = 1:2
  nd = e_z·p_2 + (i_0 + 1)·n_3 + i + i_0
  f_n = f_n + 1
  e_q(f_n, 1) = T_n(i, 2)
  e_q(f_n, 2) = T_n(i + 1, 2)
  e_q(f_n, 3) = T_n(i + 1, 3)
  e_q(f_n, 4) = T_n(i, 3)
  f_n = f_n + 1
  e_q(f_n, 1) = nd
  e_q(f_n, 2) = nd + 1
  e_q(f_n, 3) = T_n(i + 1, 2)
  e_q(f_n, 4) = T_n(i, 2)
  f_n = f_n + 1
  e_q(f_n, 1) = nd + n_3
  e_q(f_n, 2) = nd + n_3 + 1
  e_q(f_n, 3) = T_n(i + 1, 3)
  e_q(f_n, 4) = T_n(i, 3)
end
nd = e_z·p_2 + (i_0 + 1)·n_3 + i_0 + 1
f_n = f_n + 1
e_q(f_n, 1) = nd
e_q(f_n, 2) = nd + n_3
e_q(f_n, 3) = T_n(1, 3)
e_q(f_n, 4) = T_n(1, 2)
f_n = f_n + 1
e_q(f_n, 1) = nd + 2
e_q(f_n, 2) = nd + n_3 + 2
e_q(f_n, 3) = T_n(3, 3)
e_q(f_n, 4) = T_n(3, 2)
e_c = [T_n(2, 2), n_t3 + 1]
v_c = [0, 0]
#show
#modelo3d(X_3, e_q, e_c, u_z, v_c, U_m, 30)

## 7 · Геотехническая проверка

#sust
phi_r = phi·pi/180
N_q = exp(pi·tan(phi_r))·tan(pi/4 + phi_r/2)^2
N_g = 2·(N_q + 1)·tan(phi_r)
B_p = B - 2·e_y
L_p = B - 2·e_x
s_q = 1 + B_p/L_p·tan(phi_r)
s_g = 1 - 0.4·B_p/L_p
q_u = gamma·D_f·N_q·s_q + 0.5·gamma·B_p·N_g·s_g
q_adm = q_u/FS
U = q_max/q_adm
s = 1000·(P/A)·B·(1 - nu_s^2)/E_s·0.82
#: Эффективная площадь Мейерхофа B'·L' (B' — меньшая сторона), N_γ по Весичу, коэффициенты формы де Беера, песок c = 0. U < 1: грунт выдерживает q_max. Осадка s [мм]: упругая, жёсткий квадратный фундамент, коэффициент влияния 0.82 (Боулс).
