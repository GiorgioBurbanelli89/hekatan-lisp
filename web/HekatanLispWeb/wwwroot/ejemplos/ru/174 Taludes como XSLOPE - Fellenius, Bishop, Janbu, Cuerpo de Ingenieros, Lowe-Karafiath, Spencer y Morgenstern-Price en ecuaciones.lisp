# Откосы как в XSLOPE: семь методов предельного равновесия, каждый в своём уравнении
#numerico

#: **Что такое XSLOPE.** Открытая программа для расчёта устойчивости откосов (Norm Jones, BYU; Jones & Williams 2026, SoftwareX 36, 103018). В ней семь методов **предельного равновесия** по отсекам и метод **конечных элементов** (редукция прочности). Этот лист объясняет, что означает каждый из них математически, с уравнениями из документации (docs/lem), и рассчитывает все методы на **одном и том же откосе и одной и той же круглоцилиндрической поверхности скольжения**, чтобы увидеть, в чём они схожи и чем отличаются. Код XSLOPE не запускался: формулы взяты из его документации.
#: **Общая идея.** Масса над поверхностью скольжения разрезается на вертикальные отсеки. В основании каждого отсека грунт сопротивляется по Мору-Кулону, но лишь долей 1/F своей прочности: c_{m} = c/F и tan φ_{m} = tan φ/F. **F — коэффициент запаса устойчивости**: число, на которое нужно разделить прочность, чтобы масса оказалась точно в предельном равновесии.
#: **Почему методов так много.** У каждого отсека неизвестных (нормальная и касательная силы в основании и силы на боковых гранях) больше, чем уравнений равновесия. Каждый метод **принимает допущение** о межотсечных силах, чтобы задачу можно было решить. Именно это допущение и то, какие условия равновесия выполняются, отличает один метод от другого.

## 1 · Расчётный откос

#: Однородный откос высотой 10 м с заложением 2:1 (горизонталь:вертикаль), подошва в точке (0; 0), бровка на высоте 10 м. Сухой c-φ грунт (u = 0). Это то же отношение c/(γ·H) = 0.05, что и в примере 1 Griffiths и Lane (1999) — одном из случаев, на которых проверяется XSLOPE.
H = 10 'altura del talud [m]
gamma = 20 'peso específico del suelo [kN/m3]
c = 10 'cohesión efectiva [kPa]
phi = 20 'ángulo de rozamiento efectivo [grados]
t_p = tan(phi·pi/180) 'tan φ
n_s = 2 'pendiente del talud: metros en horizontal por cada metro en vertical
#: Поверхность грунта: горизонтальна на отметке 0 перед подошвой, поднимается с уклоном 1/n_{s} до бровки и далее горизонтальна на отметке H:
z_t(x) = min(max(x/n_s, 0), H)
#: **Пробная окружность** (не критическая; нужна для сравнения методов на одной и той же поверхности скольжения). Проходит через подошву и выходит у бровки:
x_c = 8 'centro del círculo, x [m]
z_c = 22 'centro del círculo, z [m]
R = sqrt(x_c^2 + z_c^2) 'radio: el círculo pasa por el pie (0; 0) [m]
z_o(x) = z_c - sqrt(R^2 - (x - x_c)^2)
x_a = 0 'entrada por el pie [m]
x_b = x_c + sqrt(R^2 - (z_c - H)^2) 'salida en la coronación [m]
#hide
z_a0 = z_o(x_a)
P_x = zeros(3, 1)
P_z = zeros(3, 1)
for k = 1:1
  P_x(1) = x_a
  P_z(1) = z_a0
  P_x(2) = x_b
  P_z(2) = H
  P_x(3) = x_c
  P_z(3) = z_c
end
a_e = -90 - atan((x_c - x_a)/(z_c - z_a0))*180/pi
a_s = -90 + atan((x_b - x_c)/(z_c - H))*180/pi
x_cr = n_s*H
x_fin = max(x_b, x_cr) + 0.5*H
x_ini = -0.6*H
G_x = zeros(4, 1)
G_z = zeros(4, 1)
for k = 1:1
  G_x(1) = x_ini
  G_x(3) = x_cr
  G_x(4) = x_fin
  G_z(3) = H
  G_z(4) = H
end
A_x = zeros(41, 1)
A_z = zeros(41, 1)
for k = 1:41
  a_k = (a_e + (a_s - a_e)*(k - 1)/40)*pi/180
  A_x(k) = x_c + R*cos(a_k)
  A_z(k) = z_c + R*sin(a_k)
end
z_fondo = min(A_z) - 0.25*H
x_R = (x_c + x_b)/2 + 0.05*H
z_R = (z_c + H)/2
x_ms = x_cr/2 + 0.1*H
z_ms = H/2 - 0.12*H
x_su = x_cr + 0.25*H
z_su = 0.55*H
x_ct = x_ini + 0.25*H
#show
#dibujo("Откос, пробная окружность и её центр O (меняется с H, n_s, x_c, z_c)", ud = m, escala = auto, cotas = m, alto = 120)
#  poligono(x_ini, z_fondo, x_ini, 0, 0, 0, x_cr, H, x_fin, H, x_fin, z_fondo, "fina gris")
#  polilinea(G_x, G_z, "gruesa")
#  polilinea(A_x, A_z, "gruesa rojo")
#  circulo(x_c, z_c, 0.03*H, "rojo")
#  texto(x_c + 0.06*H, z_c, "O ({x_c:1}; {z_c:1})", 2.6, "i")
#  linea(x_c, z_c, x_a, z_a0, "fina trazos rojo")
#  linea(x_c, z_c, x_b, H, "fina trazos rojo")
#  texto(x_R, z_R, "R = {R:2} м", 2.6, "i")
#  texto(x_ms, z_ms, "{n_s:0}:1", 2.8, "c")
#  texto(x_su, z_su, "c = {c:0} кПа, φ = {phi:0}°, γ = {gamma:0} кН/м³", 2.5, "i")
#  cota(x_ct, 0, x_ct, H, 0, "H = {H:1} м")
#  cota(0, z_fondo + 0.1*H, x_cr, z_fondo + 0.1*H, 0, "{x_cr:1} м")
#  hover(P_x, P_z, "({#1:2}; {#2:2}) м", P_x, P_z)
#fin

## 2 · Отсеки

#: Масса разрезается на n отсеков одинаковой ширины b. Основание каждого отсека — **хорда** окружности между двумя его границами:
n = 20 'número de dovelas
b = (x_b - x_a)/n 'ancho de cada dovela [m]
#: Для каждого отсека i: α_{i} = наклон основания, Δℓ_{i} = b/cos α_{i} = длина основания, W_{i} = γ·(площадь) = вес, x_{i} = абсцисса центра, y_{i} = отметка центра основания.
#hide
W = zeros(n, 1)
al = zeros(n, 1)
dl = zeros(n, 1)
xm = zeros(n, 1)
yb = zeros(n, 1)
X_j = zeros(n + 1, 1)
for i = 1:n + 1
  X_j(i) = x_a + (i - 1)*b
end
for i = 1:n
  x1 = X_j(i)
  x2 = X_j(i + 1)
  z1 = z_o(x1)
  z2 = z_o(x2)
  al(i) = atan((z2 - z1)/b)
  dl(i) = b/cos(al(i))
  h1 = z_t(x1) - z1
  h2 = z_t(x2) - z2
  hm = z_t((x1 + x2)/2) - (z1 + z2)/2
  W(i) = gamma*b*(h1 + 4*hm + h2)/6
  xm(i) = (x1 + x2)/2
  yb(i) = (z1 + z2)/2
end
cc = c*ones(n, 1)
tp = t_p*ones(n, 1)
uu = zeros(n, 1)
#show
W_T = sum(W) 'peso total de la masa que desliza [kN/m]
a_min = min(al)·180/pi 'base más tendida (cerca del pie, negativa: sube hacia el pie) [grados]
a_max = max(al)·180/pi 'base más empinada (bajo la coronación) [grados]
#: Пример отсека для рисунков сил (главы 3, 4 и 6) — отсек номер k_{d}:
k_d = 15 'dovela de ejemplo
#hide
X_z = zeros(3*(n + 1), 1)
Z_z = zeros(3*(n + 1), 1)
Zo_j = zeros(n + 1, 1)
for j = 1:n + 1
  X_z(3*j - 2) = X_j(j)
  X_z(3*j - 1) = X_j(j)
  X_z(3*j) = X_j(j)
  Z_z(3*j - 2) = z_o(X_j(j))
  Z_z(3*j - 1) = z_t(X_j(j))
  Z_z(3*j) = z_o(X_j(j))
  Zo_j(j) = z_o(X_j(j))
end
a_g = zeros(n, 1)
for i = 1:n
  a_g(i) = al(i)*180/pi
end
x_L = X_j(k_d)
x_D = X_j(k_d + 1)
z_bL = z_o(x_L)
z_bD = z_o(x_D)
z_tL = z_t(x_L)
z_tD = z_t(x_D)
x_md = (x_L + x_D)/2
z_md = (z_bL + z_bD)/2
h_d = (z_tL - z_bL + z_tD - z_bD)/2
W_d = W(k_d)
a_d = al(k_d)
a_dg = a_d*180/pi
l_d = dl(k_d)
L_f = 0.45*h_d
x_W0 = x_md
z_W0 = z_md + 0.8*h_d
z_W1 = z_W0 - L_f
x_N0 = x_md + L_f*sin(a_d)
z_N0 = z_md - L_f*cos(a_d)
x_S0 = x_L + 0.1*b + 0.12*h_d*sin(a_d)
z_S0 = z_bL + 0.1*(z_bD - z_bL) - 0.12*h_d*cos(a_d)
x_S1 = x_L + 0.9*b + 0.12*h_d*sin(a_d)
z_S1 = z_bL + 0.9*(z_bD - z_bL) - 0.12*h_d*cos(a_d)
x_hz = x_L + 0.8*b
z_cb = max(z_tL, z_tD) + 0.12*h_d
x_tx = x_D + 0.25*b
z_tW = z_W0 - L_f/2
x_tN = x_N0 + 0.15*b
z_tN = z_N0
x_tS = x_S1 + 0.15*b
z_tS = z_S1 - 0.1*h_d
z_tA = z_md - 0.95*h_d
z_tX = z_md + 0.95*h_d
#show
#dibujo("Отсеки; синим — отсек k_d с рисунков сил", ud = m, escala = auto, alto = 75)
#  polilinea(G_x, G_z, "gruesa")
#  polilinea(X_z, Z_z, "media rojo")
#  poligono(x_L, z_bL, x_D, z_bD, x_D, z_tD, x_L, z_tL, "gruesa azul")
#  cota(x_L, z_cb, x_D, z_cb, 0, "b = {b:2} м")
#  texto(x_md, z_cb + 0.5*h_d, "k_d = {k_d:0} из {n:0}", 2.5, "c")
#  hover(xm, yb, "отсек: W = {#1:1} кН/м, α = {#2:1}°, Δℓ = {#3:2} м", W, a_g, dl)
#fin

## 3 · Fellenius (обыкновенный метод отсеков, OMS)

#: **Допущение:** межотсечных сил **нет** (они взаимно уничтожаются). **Выполняемое равновесие:** только моментов всей массы относительно центра окружности. **Неизвестные:** только F; находится напрямую, без итераций.
#: Без сил на гранях нормальная сила в основании получается из равновесия отсека в направлении, перпендикулярном основанию: N_{i} = W_{i}·cos α_{i}. Удерживающий момент (касательная сила в основании × R) делится на сдвигающий момент (вес × плечо, W·R·sin α):
#: F = Σ [c·Δℓ + (W·cos α − u·Δℓ·cos²α)·tan φ] / Σ W·sin α    (XSLOPE использует форму с u·Δℓ·cos²α, «предпочтительную»: она позволяет избежать отрицательных нормальных сил при большом количестве воды)
F_OMS = sum(cc.*dl + (W.*cos(al) - uu.*dl.*cos(al).^2).*tp)/sum(W.*sin(al)) 'Fellenius
#hide
N_Fd = W_d*cos(a_d)
S_Fd = (c*l_d + N_Fd*t_p)/F_OMS
#show
#dibujo("Fellenius на отсеке k_d: сил на гранях нет; N = W·cos α", ud = m, escala = auto, alto = 150, lado = derecha)
#  poligono(x_L, z_bL, x_D, z_bD, x_D, z_tD, x_L, z_tL, "gruesa")
#  linea(x_L, z_bL, x_hz, z_bL, "fina trazos")
#  flecha(x_W0, z_W0, x_W0, z_W1, "rojo")
#  flecha(x_N0, z_N0, x_md, z_md, "azul")
#  flecha(x_S0, z_S0, x_S1, z_S1, "verde")
#  texto(x_md, z_tX, "W = {W_d:1} кН/м", 2.5, "c")
#  texto(x_tx, z_tA, "α = {a_dg:1}°, Δℓ = {l_d:2} м", 2.5, "i")
#  texto(x_tN, z_tN, "N = W·cos α = {N_Fd:1} кН/м", 2.5, "i")
#  texto(x_tS, z_tS, "S = (c·Δℓ + N·tan φ)/F = {S_Fd:1} кН/м", 2.5, "i")
#fin
#: **Что это значит:** поскольку метод игнорирует межотсечные силы, нормальная сила в крутых отсеках получается «неверной», и результат обычно **консервативен** (занижен). XSLOPE включает его как историческую и учебную справку, а не для проектирования.

## 4 · Упрощённый метод Bishop

#: **Допущение:** межотсечные силы **горизонтальны** (касательных усилий между гранями нет). **Выполняемое равновесие:** моментов относительно центра и **вертикальных** сил каждого отсека. Горизонтальное равновесие не выполняется. **Только для круглоцилиндрических поверхностей.**
#: Из вертикального равновесия отсека при мобилизованной касательной силе S = [c·Δℓ + N'·tan φ]/F получается эффективная нормальная сила:
#: N' = [W − u·Δℓ·cos α − (c·Δℓ/F)·sin α] / m_{α},   m_{α} = cos α + sin α·tan φ/F
#: Подставляя её в уравнение моментов:
#: F = Σ [(c·Δℓ·cos α + (W − u·Δℓ·cos α)·tan φ) / m_{α}] / Σ W·sin α
#: F входит в обе части уравнения (внутри m_{α}): решение ищется итерациями, начиная с F = 1, пока значение не перестанет меняться.
#hide
F_B = 1
for k = 1:100
  m_a = cos(al) + sin(al).*tp/F_B
  F_B = sum((cc.*dl.*cos(al) + (W - uu.*dl.*cos(al)).*tp)./m_a)/sum(W.*sin(al))
end
#show
F_Bishop = F_B 'Bishop simplificado
#hide
m_ad = cos(a_d) + sin(a_d)*t_p/F_B
N_Bd = (W_d - c*l_d*sin(a_d)/F_B)/m_ad
S_Bd = (c*l_d + N_Bd*t_p)/F_B
z_EL = z_bL + 0.45*(z_tL - z_bL)
z_ED = z_bD + 0.45*(z_tD - z_bD)
x_EL = x_L - L_f
x_ED = x_D + L_f
#show
#dibujo("Bishop на отсеке k_d: Eᵢ и Eᵢ₊₁ горизонтальны", ud = m, escala = auto, alto = 150, lado = derecha)
#  poligono(x_L, z_bL, x_D, z_bD, x_D, z_tD, x_L, z_tL, "gruesa")
#  linea(x_L, z_bL, x_hz, z_bL, "fina trazos")
#  flecha(x_W0, z_W0, x_W0, z_W1, "rojo")
#  flecha(x_N0, z_N0, x_md, z_md, "azul")
#  flecha(x_S0, z_S0, x_S1, z_S1, "verde")
#  texto(x_md, z_tX, "W = {W_d:1} кН/м", 2.5, "c")
#  texto(x_tx, z_tA, "α = {a_dg:1}°, Δℓ = {l_d:2} м", 2.5, "i")
#  flecha(x_EL, z_EL, x_L, z_EL, "naranja")
#  flecha(x_ED, z_ED, x_D, z_ED, "naranja")
#  texto(x_EL, z_EL - 0.1*h_d, "Eᵢ", 2.8, "i")
#  texto(x_ED, z_ED - 0.1*h_d, "Eᵢ₊₁", 2.8, "d")
#  texto(x_tN, z_tN, "N' = {N_Bd:1} кН/м (m_α = {m_ad:3})", 2.5, "i")
#  texto(x_tS, z_tS, "S = {S_Bd:1} кН/м при F = {F_Bishop:3}", 2.5, "i")
#fin
#: **Что это значит:** для круглоцилиндрических поверхностей результат почти совпадает с полными методами (Spencer), поэтому метод применяется в повседневной практике. XSLOPE использует его как эталонное «моментное» значение для круглых поверхностей.

## 5 · Упрощённый метод Janbu

#: **Допущение:** касательных усилий между отсеками нет (как в методе Bishop). **Выполняемое равновесие:** **горизонтальных** сил всей массы и вертикальных сил каждого отсека. Моменты **не** учитываются. Подходит для круглых и некруглых поверхностей скольжения.
#: Нормальная сила получается так же, как в методе Bishop: N = [W − (c·Δℓ − u·Δℓ·tan φ)·sin α/F] / m_{α}. Из горизонтального равновесия (Σ S·cos α = Σ N·sin α):
#: F_{0} = Σ [c·Δℓ + (N − u·Δℓ)·tan φ]·cos α / Σ N·sin α
#hide
F_J = 1
for k = 1:200
  m_a = cos(al) + sin(al).*tp/F_J
  NN = (W - (cc.*dl - uu.*dl.*tp).*sin(al)/F_J)./m_a
  F_J = sum((cc.*dl + (NN - uu.*dl).*tp).*cos(al))/sum(NN.*sin(al))
end
#show
F_0 = F_J 'Janbu sin corregir
#: Поскольку моменты не учитываются, у Janbu получается заниженное значение. Оно исправляется эмпирическим коэффициентом f_{0}, зависящим от глубины поверхности скольжения: d = максимальная стрела дуги относительно хорды, L = длина хорды:
#: f_{0} = 1 + b_{1}·[d/L − 1.4·(d/L)²],   b_{1} = 0.67 (только c), 0.5 (c-φ), 0.31 (только φ). XSLOPE ограничивает d/L ≤ 1/2.8, где полином достигает максимума.
L_c = sqrt((x_b - x_a)^2 + (z_o(x_b) - z_o(x_a))^2) 'largo de la cuerda entre la entrada y la salida [m]
d_c = R - abs((x_b - x_a)·(z_o(x_a) - z_c) - (x_a - x_c)·(z_o(x_b) - z_o(x_a)))/L_c 'flecha del arco [m]
r_dL = min(d_c/L_c, 1/2.8) 'd/L
b_1 = 0.5 'suelo c-φ
f_0 = 1 + b_1·(r_dL - 1.4·r_dL^2) 'factor de corrección de Janbu
F_Janbu = f_0·F_0 'Janbu corregido
#hide
x_m1 = (x_a + x_b)/2
z_m1 = (z_a0 + H)/2
r_m1 = sqrt((x_m1 - x_c)^2 + (z_m1 - z_c)^2)
x_d1 = x_c + R*(x_m1 - x_c)/r_m1
z_d1 = z_c + R*(z_m1 - z_c)/r_m1
x_L1 = x_m1 - 0.15*H
z_L1 = z_m1 + 0.08*H
x_t5 = x_ini
z_t5 = H + 0.15*H
#show
#dibujo("Janbu: ΣF_x = 0 для всей массы; f₀ определяется стрелой d и хордой L", ud = m, escala = auto, alto = 75)
#  polilinea(G_x, G_z, "gruesa")
#  polilinea(A_x, A_z, "gruesa rojo")
#  linea(x_a, z_a0, x_b, H, "media trazos azul")
#  linea(x_m1, z_m1, x_d1, z_d1, "gruesa azul")
#  texto(x_L1, z_L1, "L = {L_c:2} м", 2.6, "c")
#  texto(x_d1 + 0.04*H, z_d1 - 0.06*H, "d = {d_c:2} м", 2.6, "i")
#  texto(x_t5, z_t5, "f₀ = 1 + b₁·[d/L − 1.4·(d/L)²] = {f_0:4}", 2.6, "i")
#fin
#: **Что это значит:** быстрая оценка, особенно для некруглых поверхностей скольжения; XSLOPE рекомендует подтверждать её методом Spencer.

## 6 · Развёртка сил (то, что используют остальные четыре метода)

#: Следующие методы действительно вводят силы на гранях: равнодействующую Z на каждой границе j, наклонённую под углом θ_{j}. Если θ_{j} известен, у каждого отсека две неизвестные — N' (эффективная нормальная сила в основании) и Z_{i+1} (сила, передаваемая следующему отсеку) — и два уравнения (Σ F_{x} = 0 и Σ F_{y} = 0). В матричной форме A·x = b:
#: [tan φ_{m}·cos α − sin α,  −cos θ_{i+1};  tan φ_{m}·sin α + cos α,  −sin θ_{i+1}] · [N'; Z_{i+1}] = [−c_{m}·Δℓ·cos α + u·Δℓ·sin α − Z_{i}·cos θ_{i};  −c_{m}·Δℓ·sin α − u·Δℓ·cos α + W − Z_{i}·sin θ_{i}]
#: Начинают у подошвы с Z_{1} = 0 и идут отсек за отсеком до конца. За последним отсеком грунта нет: «лишняя» сила Z_{n+1}(F) должна быть **равна нулю**. Это **невязка сил**: верный F — тот, при котором Z_{n+1}(F) = 0.
#: **Невязка моментов** всей массы относительно начала координат (межотсечные силы между соседними отсеками взаимно уничтожаются, остаются только вес, нормальная и касательная силы в основании):
#: R_{m} = Σ [−W·x + (N' + u·Δℓ)·(x·cos α + y·sin α) + S·(x·sin α − y·cos α)],   S = (c·Δℓ + N'·tan φ)/F
#hide
function R = barrido(F, TH, W, al, dl, cc, tp, uu, n)
  Z = 0
  R = zeros(n + 1, 1)
  for i = 1:n
    cm = cc(i)/F
    tm = tp(i)/F
    a11 = tm*cos(al(i)) - sin(al(i))
    a12 = -cos(TH(i + 1))
    a21 = tm*sin(al(i)) + cos(al(i))
    a22 = -sin(TH(i + 1))
    b1 = -cm*dl(i)*cos(al(i)) + uu(i)*dl(i)*sin(al(i)) - Z*cos(TH(i))
    b2 = -cm*dl(i)*sin(al(i)) - uu(i)*dl(i)*cos(al(i)) + W(i) - Z*sin(TH(i))
    de = a11*a22 - a12*a21
    R(i + 1) = (b1*a22 - a12*b2)/de
    Z = (a11*b2 - a21*b1)/de
  end
  R(1) = Z
end
function r = residuo(t, F, TH, W, al, dl, cc, tp, uu, xm, yb, n)
  B = barrido(F, TH, W, al, dl, cc, tp, uu, n)
  if t == 1
    r = B(1)
  else
    r = 0
    for i = 1:n
      Np = B(i + 1)
      S = (cc(i)*dl(i) + Np*tp(i))/F
      r = r - W(i)*xm(i) + (Np + uu(i)*dl(i))*(xm(i)*cos(al(i)) + yb(i)*sin(al(i))) + S*(xm(i)*sin(al(i)) - yb(i)*cos(al(i)))
    end
  end
end
function Fr = raiz(t, TH, Fref, WT, W, al, dl, cc, tp, uu, xm, yb, n)
  lim = 20*WT*(1 + 30*(t - 1))
  r0 = residuo(t, Fref, TH, W, al, dl, cc, tp, uu, xm, yb, n)
  Fl = -1
  Fu = -1
  pu = Fref
  ru = r0
  pd = Fref
  rd = r0
  for k = 1:60
    if Fl < 0
      q = Fref + 0.05*k
      rq = residuo(t, q, TH, W, al, dl, cc, tp, uu, xm, yb, n)
      if ru*rq <= 0
        if abs(ru) + abs(rq) < lim
          Fl = pu
          Fu = q
          rl = ru
          rh = rq
        end
      end
      pu = q
      ru = rq
    end
    if Fl < 0
      q = Fref - 0.05*k
      if q > 0.2
        rq = residuo(t, q, TH, W, al, dl, cc, tp, uu, xm, yb, n)
        if rd*rq <= 0
          if abs(rd) + abs(rq) < lim
            Fl = q
            Fu = pd
            rl = rq
            rh = rd
          end
        end
        pd = q
        rd = rq
      end
    end
  end
  Fr = -1
  if Fl > 0
    for k = 1:40
      if abs(rh) > 0
        Fq = Fu - rh*(Fu - Fl)/(rh - rl)
        rq = residuo(t, Fq, TH, W, al, dl, cc, tp, uu, xm, yb, n)
        if rq*rh < 0
          Fl = Fu
          rl = rh
        else
          rl = rl/2
        end
        Fu = Fq
        rh = rq
        if abs(rq) < 1e-10*WT
          rh = 0
        end
      end
    end
    Fr = Fu
  end
end
function S = lamsol(fx, Fref, WT, W, al, dl, cc, tp, uu, xm, yb, n)
  la = -1
  lb = -1
  dmin = 1e9
  lp = 0
  TH = fx
  for jj = 1:n + 1
    TH(jj) = atan(lp*fx(jj))
  end
  Ff = raiz(1, TH, Fref, WT, W, al, dl, cc, tp, uu, xm, yb, n)
  Fm = raiz(2, TH, Fref, WT, W, al, dl, cc, tp, uu, xm, yb, n)
  gp = Ff - Fm
  mp = Fm
  for s = 1:12
    if la < 0
    lq = 0.1*s
    for jj = 1:n + 1
      TH(jj) = atan(lq*fx(jj))
    end
    Ff = raiz(1, TH, Fref, WT, W, al, dl, cc, tp, uu, xm, yb, n)
    Fm = raiz(2, TH, Fref, WT, W, al, dl, cc, tp, uu, xm, yb, n)
    gq = Ff - Fm
    if mp > 0.4
      if Fm > 0.4
        if gp*gq <= 0
          if abs(Ff - Fref) < dmin
            dmin = abs(Ff - Fref)
            la = lp
            lb = lq
            ga = gp
            gb = gq
          end
        end
      end
    end
    lp = lq
    gp = gq
    mp = Fm
    end
  end
  for k = 1:25
    if abs(gb) > 1e-12
      lq = lb - gb*(lb - la)/(gb - ga)
      for jj = 1:n + 1
        TH(jj) = atan(lq*fx(jj))
      end
      Ff = raiz(1, TH, Fref, WT, W, al, dl, cc, tp, uu, xm, yb, n)
      Fm = raiz(2, TH, Fref, WT, W, al, dl, cc, tp, uu, xm, yb, n)
      gq = Ff - Fm
      if gq*gb < 0
        la = lb
        ga = gb
      else
        ga = ga/2
      end
      lb = lq
      gb = gq
      if abs(gq) < 1e-10
        gb = 0
      end
    end
  end
  S = zeros(4, 1)
  S(1) = lb
  S(2) = Ff
  S(3) = Fm
end
#show
#dibujo("Развёртка на отсеке k_d: неизвестные N' и Zᵢ₊₁ (с θ по Spencer)", ud = m, escala = auto, alto = 150, lado = derecha)
#  poligono(x_L, z_bL, x_D, z_bD, x_D, z_tD, x_L, z_tL, "gruesa")
#  linea(x_L, z_bL, x_hz, z_bL, "fina trazos")
#  flecha(x_W0, z_W0, x_W0, z_W1, "rojo")
#  flecha(x_N0, z_N0, x_md, z_md, "azul")
#  flecha(x_S0, z_S0, x_S1, z_S1, "verde")
#  texto(x_md, z_tX, "W = {W_d:1} кН/м", 2.5, "c")
#  texto(x_tx, z_tA, "α = {a_dg:1}°, Δℓ = {l_d:2} м", 2.5, "i")
#  flecha(x_ZL, z_ZL0, x_L, z_ZL, "morado")
#  flecha(x_ZD, z_ZD0, x_D, z_ZD, "morado")
#  texto(x_ZL, z_ZL0 - 0.08*h_d, "Zᵢ (известна)", 2.5, "i")
#  texto(x_ZD, z_ZD0 + 0.1*h_d, "Zᵢ₊₁ (неизвестна)", 2.5, "d")
#  texto(x_md, z_tX + 0.12*h_d, "Z₁ = 0 → … → Zₙ₊₁(F) = 0", 2.5, "i")
#fin
#: F каждого метода ищется так, как требует XSLOPE: берётся корень, **ближайший к моментному значению** (Bishop). От F_{Bishop} идут вверх и вниз с шагом 0.05 до первой смены знака невязки (отбрасывая полюса, где определитель A обращается в нуль и невязка скачет) и уточняют методом ложного положения (regula falsi): несколько проходов вместо сотен.

## 7 · Инженерный корпус США (Corps of Engineers #2)

#: **Допущение:** сила на каждой границе **параллельна поверхности грунта** в верхней точке этой границы: θ_{j} = уклон поверхности грунта в x_{j}. **Выполняемое равновесие:** только сил (горизонтальных и вертикальных для каждого отсека). Моменты **не** учитываются.
#: Z_{n+1}(F) = 0 решается развёрткой сил из раздела 6.
#hide
TH = zeros(n + 1, 1)
for j = 1:n + 1
  TH(j) = atan((z_t(X_j(j) + 0.001) - z_t(X_j(j) - 0.001))/0.002)
end
F_C = raiz(1, TH, F_B, W_T, W, al, dl, cc, tp, uu, xm, yb, n)
#show
F_Corps = F_C 'Cuerpo de Ingenieros #2
#hide
T_C_x = zeros(3*(n + 1), 1)
T_C_z = zeros(3*(n + 1), 1)
T_C_g = zeros(n + 1, 1)
for j = 1:n + 1
  z0 = z_o(X_j(j))
  T_C_x(3*j - 2) = X_j(j)
  T_C_z(3*j - 2) = z0
  T_C_x(3*j - 1) = X_j(j) + 0.3*H*cos(TH(j))
  T_C_z(3*j - 1) = z0 + 0.3*H*sin(TH(j))
  T_C_x(3*j) = X_j(j)
  T_C_z(3*j) = z0
  T_C_g(j) = TH(j)*180/pi
end
#show
#dibujo("Corps #2: Z параллельна поверхности грунта на каждой границе", ud = m, escala = auto, alto = 80)
#  polilinea(G_x, G_z, "gruesa")
#  polilinea(X_z, Z_z, "fina gris")
#  polilinea(T_C_x, T_C_z, "media morado")
#  texto(x_ini, H, "F = {F_Corps:4}", 2.6, "i")
#  hover(X_j, Zo_j, "θ = {#1:1}°", T_C_g)
#fin
#: **Что это значит:** XSLOPE предупреждает, что это допущение систематически даёт **самый высокий** F (менее консервативный) из всех: от нескольких % до ~15 % выше, чем по Spencer. Результат приводится для сравнения; для проектирования — Spencer.

## 8 · Lowe и Karafiath

#: **Допущение:** сила на каждой границе наклонена под **средним** углом между уклоном поверхности грунта и уклоном поверхности скольжения на этой границе: θ_{j} = [уклон поверхности грунта + уклон окружности]/2. **Выполняемое равновесие:** только сил.
#hide
for j = 1:n + 1
  xj = X_j(j)
  g_t = atan((z_t(xj + 0.001) - z_t(xj - 0.001))/0.002)
  g_o = atan((xj - x_c)/sqrt(R^2 - (xj - x_c)^2))
  TH(j) = (g_t + g_o)/2
end
F_L = raiz(1, TH, F_B, W_T, W, al, dl, cc, tp, uu, xm, yb, n)
#show
F_LoweK = F_L 'Lowe y Karafiath
#hide
T_L_x = zeros(3*(n + 1), 1)
T_L_z = zeros(3*(n + 1), 1)
T_L_g = zeros(n + 1, 1)
for j = 1:n + 1
  z0 = z_o(X_j(j))
  T_L_x(3*j - 2) = X_j(j)
  T_L_z(3*j - 2) = z0
  T_L_x(3*j - 1) = X_j(j) + 0.3*H*cos(TH(j))
  T_L_z(3*j - 1) = z0 + 0.3*H*sin(TH(j))
  T_L_x(3*j) = X_j(j)
  T_L_z(3*j) = z0
  T_L_g(j) = TH(j)*180/pi
end
#show
#dibujo("Lowe-Karafiath: θ = среднее значение для поверхности грунта и окружности", ud = m, escala = auto, alto = 80)
#  polilinea(G_x, G_z, "gruesa")
#  polilinea(X_z, Z_z, "fina gris")
#  polilinea(T_L_x, T_L_z, "media morado")
#  texto(x_ini, H, "F = {F_LoweK:4}", 2.6, "i")
#  hover(X_j, Zo_j, "θ = {#1:1}°", T_L_g)
#fin
#: **Что это значит:** согласно руководству EM 1110-2-1902, результат обычно отличается менее чем на ~10 % от полных методов. Осторожно с некруглыми поверхностями: поскольку θ следует за основанием, почти вертикальное основание у подошвы искусственно занижает F.

## 9 · Spencer

#: **Допущение:** все межотсечные силы **параллельны**: одинаковый наклон θ на всех границах, tan θ = λ. **Выполняемое равновесие:** **полное** (горизонтальные и вертикальные силы и моменты). **Неизвестные:** F и λ.
#: Для каждого λ существует два коэффициента запаса: F_{f}(λ), замыкающий баланс сил (Z_{n+1} = 0), и F_{m}(λ), замыкающий баланс моментов (R_{m} = 0). Решение — это λ, при котором **они совпадают**: F_{f}(λ) = F_{m}(λ). XSLOPE решает задачу методом Ньютона в 2D; здесь λ перебирается от 0 с шагом 0.1 до первого пересечения двух кривых и уточняется методом ложного положения (результат тот же).
#hide
S_p = lamsol(ones(n + 1, 1), F_B, W_T, W, al, dl, cc, tp, uu, xm, yb, n)
l_q = S_p(1)
F_f = S_p(2)
F_m = S_p(3)
#show
lambda_S = l_q 'λ de Spencer = tan θ
theta_S = atan(l_q)·180/pi 'inclinación de las fuerzas entre dovelas [grados]
#hide
t_hS = atan(lambda_S)
z_ZL = z_bL + 0.45*(z_tL - z_bL)
z_ZD = z_bD + 0.45*(z_tD - z_bD)
x_ZL = x_L - L_f*cos(t_hS)
z_ZL0 = z_ZL - L_f*sin(t_hS)
x_ZD = x_D + L_f*cos(t_hS)
z_ZD0 = z_ZD + L_f*sin(t_hS)
#show
F_Spencer = (F_f + F_m)/2 'Spencer
#hide
for j = 1:n + 1
  TH(j) = atan(l_q)
end
#show
#hide
T_S_x = zeros(3*(n + 1), 1)
T_S_z = zeros(3*(n + 1), 1)
T_S_g = zeros(n + 1, 1)
for j = 1:n + 1
  z0 = z_o(X_j(j))
  T_S_x(3*j - 2) = X_j(j)
  T_S_z(3*j - 2) = z0
  T_S_x(3*j - 1) = X_j(j) + 0.3*H*cos(TH(j))
  T_S_z(3*j - 1) = z0 + 0.3*H*sin(TH(j))
  T_S_x(3*j) = X_j(j)
  T_S_z(3*j) = z0
  T_S_g(j) = TH(j)*180/pi
end
#show
#dibujo("Spencer: все Z параллельны, θ постоянна", ud = m, escala = auto, alto = 80)
#  polilinea(G_x, G_z, "gruesa")
#  polilinea(X_z, Z_z, "fina gris")
#  polilinea(T_S_x, T_S_z, "media morado")
#  texto(x_ini, H, "θ = {theta_S:1}° на всех границах, F = {F_Spencer:4}", 2.6, "i")
#  hover(X_j, Zo_j, "θ = {#1:1}°", T_S_g)
#fin
dF_S = F_f - F_m 'comprobación: F de fuerzas − F de momentos (debe ser ≈ 0)
#: **Что это значит:** это «строгий» метод, который XSLOPE рекомендует для проектирования: он не предполагает направление межотсечных сил, а **вычисляет** его.

## 10 · Morgenstern-Price

#: **Допущение:** наклон межотсечных сил **изменяется** вдоль поверхности скольжения по выбранной функции f(x): tan θ_{j} = λ·f(x_{j}). По умолчанию XSLOPE использует **полуволну синуса**, равную 0 на обоих концах (за подошвой и за бровкой касательные усилия не передаются):
#: f(x) = sin[π·(x − x_{L})/(x_{R} − x_{L})]
#: **Выполняемое равновесие:** полное, как в методе Spencer. **Неизвестные:** F и λ, с теми же двумя условиями F_{f}(λ) = F_{m}(λ). При f(x) = 1 получается **в точности метод Spencer** (так XSLOPE и проверяется, с точностью 10⁻¹⁰).
#hide
f_x = zeros(n + 1, 1)
for j = 1:n + 1
  f_x(j) = sin(pi*(X_j(j) - x_a)/(x_b - x_a))
end
S_p = lamsol(f_x, F_B, W_T, W, al, dl, cc, tp, uu, xm, yb, n)
l_q = S_p(1)
F_f = S_p(2)
F_m = S_p(3)
#show
lambda_MP = l_q 'λ de Morgenstern-Price (con media onda de seno)
F_MP = (F_f + F_m)/2 'Morgenstern-Price
#hide
TH = zeros(n + 1, 1)
F_xz = zeros(n + 1, 1)
for j = 1:n + 1
  TH(j) = atan(l_q*f_x(j))
  F_xz(j) = z_fondo + 0.3*H*f_x(j)
end
#show
#hide
T_M_x = zeros(3*(n + 1), 1)
T_M_z = zeros(3*(n + 1), 1)
T_M_g = zeros(n + 1, 1)
for j = 1:n + 1
  z0 = z_o(X_j(j))
  T_M_x(3*j - 2) = X_j(j)
  T_M_z(3*j - 2) = z0
  T_M_x(3*j - 1) = X_j(j) + 0.3*H*cos(TH(j))
  T_M_z(3*j - 1) = z0 + 0.3*H*sin(TH(j))
  T_M_x(3*j) = X_j(j)
  T_M_z(3*j) = z0
  T_M_g(j) = TH(j)*180/pi
end
#show
#dibujo("Morgenstern-Price: tan θ = λ·f(x) (внизу — кривая f(x))", ud = m, escala = auto, alto = 80)
#  polilinea(G_x, G_z, "gruesa")
#  polilinea(X_z, Z_z, "fina gris")
#  polilinea(T_M_x, T_M_z, "media morado")
#  polilinea(X_j, F_xz, "media azul")
#  linea(x_a, z_fondo, x_b, z_fondo, "fina")
#  texto(x_b, z_fondo + 0.1*H, "f(x)", 2.6, "i")
#  texto(x_ini, H, "λ = {lambda_MP:3}, F = {F_MP:4}", 2.6, "i")
#  hover(X_j, Zo_j, "θ = {#1:1}°", T_M_g)
#fin
dF_MP = F_f - F_m 'comprobación: F de fuerzas − F de momentos (debe ser ≈ 0)
#: **Что это значит:** самый общий метод. F почти не зависит от выбранной f(x); λ — зависит.

## 11 · Все семь методов вместе

F_OMS = F_OMS 'Fellenius (solo momentos, sin fuerzas entre dovelas)
F_Bishop = F_Bishop 'Bishop (momentos + vertical, fuerzas horizontales)
F_Janbu = F_Janbu 'Janbu corregido (solo fuerzas, sin cortante entre dovelas)
F_Corps = F_Corps 'Cuerpo de Ingenieros #2 (solo fuerzas, θ = terreno)
F_LoweK = F_LoweK 'Lowe-Karafiath (solo fuerzas, θ = promedio terreno y base)
F_Spencer = F_Spencer 'Spencer (todo, θ constante)
F_MP = F_MP 'Morgenstern-Price (todo, θ = λ·f(x))
#hide
F_v = zeros(7, 1)
B_x = zeros(7, 1)
B_h = zeros(7, 1)
B_c = zeros(7, 1)
B_t = zeros(7, 1)
B_y = zeros(7, 1)
for k = 1:1
  F_v(1) = F_OMS
  F_v(2) = F_Bishop
  F_v(3) = F_Janbu
  F_v(4) = F_Corps
  F_v(5) = F_LoweK
  F_v(6) = F_Spencer
  F_v(7) = F_MP
end
F_0b = floor(10*min(F_v) - 1)/10
for j = 1:7
  B_x(j) = 1.5*(j - 1)
  B_h(j) = 20*(F_v(j) - F_0b)
  B_c(j) = B_x(j) + 0.5
  B_t(j) = B_h(j) + 0.25
  B_y(j) = -0.5 - 0.6*(j - 2*floor(j/2))
end
#show
#dibujo("Семь значений F", alto = 110)
#  rect(B_x, 0, 1, B_h, "media azul")
#  linea(-0.5, 0, 10.5, 0, "media")
#  texto(-0.6, 0, "{F_0b:2}", 2.5, "d")
#  texto(B_c, B_t, {"{F_OMS:3}", "{F_Bishop:3}", "{F_Janbu:3}", "{F_Corps:3}", "{F_LoweK:3}", "{F_Spencer:3}", "{F_MP:3}"}, 2.4, "c")
#  texto(B_c, B_y, {"OMS", "Bishop", "Janbu", "Corps", "L-K", "Spencer", "M-P"}, 2.4, "c")
#  hover(B_c, B_h, "F = {#1:4}", F_v)
#fin
#: **Как читать.** Два полных метода (Spencer и Morgenstern-Price) и Bishop на круглоцилиндрической поверхности дают почти одинаковые значения: они удовлетворяют условию моментов, которое весит больше всего. Fellenius даёт меньшее значение, потому что игнорирует межотсечные силы. Методы только по силам зависят от принятого θ: Corps #2 даёт более высокое значение, как и предупреждает XSLOPE.
#: Это пробная окружность; для **коэффициента запаса откоса** нужно найти критическую окружность (с минимальным F), что XSLOPE выполняет автоматическим поиском.

## 12 · Другой алгоритм XSLOPE: конечные элементы с редукцией прочности (SSR)

#: Отсеки не используются. Откос моделируется конечными элементами (по умолчанию XSLOPE применяет 6-узловые треугольники), и прочность грунта **уменьшается** в F раз до тех пор, пока откос не перестанет удерживаться в равновесии:
#: c_{r} = c/F,   tan φ_{r} = tan φ/F
#hide
c_r1 = c/F_Spencer
p_r1 = atan(t_p/F_Spencer)*180/pi
k_1 = 14
k_2 = 30
x_f1 = A_x(k_1) + 0.15*H
z_f1 = A_z(k_1) + 0.25*H
x_f2 = A_x(k_2) + 0.15*H
z_f2 = A_z(k_2) + 0.25*H
x_f1b = A_x(k_1) - 0.05*H
z_f1b = A_z(k_1) + 0.13*H
x_f2b = A_x(k_2) - 0.05*H
z_f2b = A_z(k_2) + 0.13*H
#show
#dibujo("SSR: без отсеков; в зоне разрушения c и tan φ уже поделены на F", ud = m, escala = auto, alto = 75)
#  poligono(x_ini, z_fondo, x_ini, 0, 0, 0, x_cr, H, x_fin, H, x_fin, z_fondo, "fina gris")
#  polilinea(G_x, G_z, "gruesa")
#  polilinea(A_x, A_z, "muygruesa naranja")
#  flecha(x_f1, z_f1, x_f1b, z_f1b, "rojo")
#  flecha(x_f2, z_f2, x_f2b, z_f2b, "rojo")
#  texto(x_su, z_su + 0.15*H, "при F = {F_Spencer:3}", 2.6, "i")
#  texto(x_su, z_su, "c_r = c/F = {c_r1:2} кПа", 2.6, "i")
#  texto(x_su, z_su - 0.15*H, "φ_r = atan(tan φ/F) = {p_r1:1}°", 2.6, "i")
#fin
#: **Пластичность:** Мор-Кулон, с **явным вязкопластическим методом** Smith и Griffiths: упругая жёсткость K факторизуется **один раз**; на каждом шаге превышение над поверхностью текучести превращается в вязкопластическую деформацию ε^{vp} += Δt·∂Q/∂σ·⟨f⟩, при Δt = 4·(1 + ν)/(3·E), и возвращается как нагрузка. **Неассоциированный** закон течения с дилатансией ψ = 0.
#: **Когда наступает разрушение:** XSLOPE использует гибридный критерий: (1) отсутствие сходимости (перемещения и силы в узлах с допуском 10⁻³) и (2) рост перемещения по сравнению с упругим, u/u_{упр} ≥ 1.5. Значение F при разрушении ищется **бисекцией** между 1 и 2 (с расширением интервала при необходимости) с допуском 0.01.
#: **Что это значит:** не нужно ничего предполагать ни о форме поверхности скольжения, ни о межотсечных силах: разрушение **возникает** само, как зона концентрации сдвиговой деформации. Hekatan Geotechnic делает то же самое методом Ньютона-Рафсона вместо вязкопластического метода (лист 164).
