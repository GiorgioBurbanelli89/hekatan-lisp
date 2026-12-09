# Contacto con dos membranas: una caja sobre el suelo - solo equilibrio estático: peso, fuerza que empuja, desliza o vuelca, Signorini, Coulomb y conjunto activo, a mano igual que Abaqus
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** El ejemplo de física de siempre: una **caja sobre una superficie**. Sobre la caja actúan su peso W, una fuerza F que la empuja y, en la cara de abajo, lo que el suelo le devuelve: fuerza **normal** N (solo empuja) y **rozamiento** t (como mucho μ·N). Cada cuerpo como membrana Q4 ya lo sé armar: D, N, J, B y K (hojas **204**, **207**, **223**, **236**); el conjunto activo con resortes que se despegan, en la hoja **225**.
#: **¿Qué quiero?** Las fuerzas de contacto de la caja en cada estado y la fuerza F con que **desliza** o **vuelca**. Solo **equilibrio estático**, sobre la geometría **original** (nada deformado).
#: **¿Qué exijo?** ΣF_x = 0, ΣF_z = 0 y ΣM = 0 en la caja. En cada nudo de contacto: g ≥ 0, p ≥ 0, p·g = 0 (o hay aire o hay presión) y |t| ≤ μ·p (adhiere o desliza).
#: **¿Qué sale?** Desliza en F = μW = **98.1 N** (μ = 0.5) y vuelca en F = W·b/h = **784.8 N** (μ alto); con F a 30°: **87.9 N** y **273.8 N**. Los mismos números del estudio de la serie Barra (línea y área CPS4 en Abaqus).

## 1 · El objeto: el suelo y la caja
#: **Membrana 1 = suelo:** 1.2 m × 0.1 m, cara de abajo empotrada. **Membrana 2 = caja:** el bloque de la serie, b = 0.4 m × h = 0.1 m, fondo t = 0.1 m, ρ = 5000 kg/m³ → m = 20 kg, **W = 196.2 N** en el centro de masa G. Está apoyada en el centro del suelo. z = altura (la gravedad apunta a −z). La fuerza F actúa en G con ángulo α sobre la horizontal. Pasa el cursor por los nudos:
#dibujo("La caja sobre el suelo (plano x–z): suelo empotrado abajo, caja con su peso W y la fuerza F en el centro de masa G", ud = mm, escala = auto, cotas = mm, alto = 120)
#  achurado(-40, -30, 1280, 30, "concreto")
#  rect(0, 0, 1200, 100, "gruesa")
#  achurado(0, 0, 1200, 100, "concreto")
#  rect(400, 100, 400, 100, "gruesa")
#  achurado(400, 100, 400, 100, "acero")
#  flecha(600, 150, 600, 60, "rojo")
#  texto(625, 80, "W = 196.2 N", 2.4, "c")
#  flecha(380, 150, 598, 150, "azul")
#  texto(330, 165, "F (α)", 2.4, "c")
#  circulo(600, 150, 6, "rojo")
#  texto(600, 170, "G", 2.4, "c")
#  cota(400, 230, 800, 230, 0, "b = 400")
#  cota(840, 100, 840, 200, 0, "h = 100")
#  cota(0, -60, 1200, -60, 0, "suelo 1200 × 100")
#  hover([400, 800, 800, 400, 0, 400, 800, 1200], [100, 100, 200, 200, 100, 100, 100, 100], "nudo {#1:0} (x = {#2:0} mm)", [9, 10, 11, 12, 5, 6, 7, 8], [400, 800, 800, 400, 0, 400, 800, 1200])
#fin
#: Nudos del suelo: 1-4 abajo (x = 0, 400, 800, 1200; fijos) y 5-8 arriba. Nudos de la caja: 9 (400, 100), 10 (800, 100), 11 (800, 200), 12 (400, 200). **Pares de contacto:** 9 sobre 6 (esquina izquierda) y 10 sobre 7 (esquina derecha): esclavo = caja, maestro = suelo, normal n = +z.
#: **La malla de las dos membranas** (3 Q4 del suelo + 1 Q4 de la caja), nudos numerados; en rojo los nudos de contacto de la caja (9 y 10) sobre los del suelo (6 y 7). Pasa el cursor:
#dibujo("Malla: 12 nudos, 4 Q4; pares de contacto 9-6 y 10-7", ud = mm, escala = auto, alto = 110)
#  rect(0, 0, 400, 100, "gruesa")
#  rect(400, 0, 400, 100, "gruesa")
#  rect(800, 0, 400, 100, "gruesa")
#  rect(400, 100, 400, 100, "gruesa")
#  texto(-25, -15, "1", 2.4, "c")
#  texto(400, -15, "2", 2.4, "c")
#  texto(800, -15, "3", 2.4, "c")
#  texto(1225, -15, "4", 2.4, "c")
#  texto(-25, 115, "5", 2.4, "c")
#  texto(425, 80, "6", 2.4, "c")
#  texto(825, 80, "7", 2.4, "c")
#  texto(1225, 115, "8", 2.4, "c")
#  texto(375, 120, "9", 2.4, "c")
#  texto(825, 120, "10", 2.4, "c")
#  texto(825, 215, "11", 2.4, "c")
#  texto(375, 215, "12", 2.4, "c")
#  circulo(400, 100, 12, "rojo")
#  circulo(800, 100, 12, "rojo")
#  texto(200, 50, "Q4 suelo 1", 2.2, "c")
#  texto(600, 50, "Q4 suelo 2", 2.2, "c")
#  texto(1000, 50, "Q4 suelo 3", 2.2, "c")
#  texto(600, 150, "Q4 caja", 2.2, "c")
#  hover([400, 800], [100, 100], "nudo {#1:0} de la caja sobre el nudo {#2:0} del suelo: par de contacto", [9, 10], [6, 7])
#fin

## 2 · Equilibrio de la caja con letras (como en física)
#: Incógnitas: N₁ (esquina izquierda), N₂ (esquina derecha) y el rozamiento total t (en la cara de abajo, opuesto a F). Con c = cos α y s = sen α:
#: ΣF_x = 0 → t = F·c ; ΣF_z = 0 → N₁ + N₂ = W − F·s ; ΣM_G = 0 → (N₂ − N₁)·b/2 = t·h/2.
N_1 = Simplify{(W - F*s_a)/2 - F*c_a*h/(2*b)} @@(normal en la esquina izquierda (la de atrás))
N_2 = Simplify{(W - F*s_a)/2 + F*c_a*h/(2*b)} @@(normal en la esquina derecha (la de adelante))
e_c = Simplify{F*c_a*h/(2*(W - F*s_a))} @@(excentricidad de la resultante desde el centro: e = (N₂ − N₁)/(N₁ + N₂)·b/2)
#: **Desliza** cuando el rozamiento llega a su tope, t = μ(N₁ + N₂):
F_d = Despejar{F*c_a = mu*(W - F*s_a) @ F} @@(F de deslizamiento = μW/(cos α + μ sen α))
#: **Vuelca** cuando la esquina de atrás se descarga, N₁ = 0 (toda la reacción pasa a la esquina de adelante, e = b/2):
F_v = Despejar{(W - F*s_a)*b = F*c_a*h @ F} @@(F de vuelco = W·b/(h cos α + b sen α))
#: **Lo que dicen las fórmulas:** con α = 0 desliza en μW y vuelca en W·b/h. Pasa primero lo que tenga la F menor: desliza si μ < b/h = 4. Al empujar, N₁ baja y N₂ sube: la presión se corre hacia adelante.

## 3 · Con números (a mano)
W_n = 196.2 'peso [N]
b_n = 0.4 'ancho de la caja [m]
h_n = 0.1 'alto de la caja [m]
c_3 = cos(pi/6) 'cos 30°
s_3 = sin(pi/6) 'sen 30°
Fd_0 = 0.5*W_n 'desliza, μ = 0.5, α = 0 [N]
Fv_0 = W_n*b_n/h_n 'vuelca, μ alto, α = 0 [N]
Fd_3 = 0.5*W_n/(c_3 + 0.5*s_3) 'desliza, μ = 0.5, α = 30° [N]
Fv_3 = W_n*b_n/(h_n*c_3 + b_n*s_3) 'vuelca, μ alto, α = 30° [N]
N1_0 = W_n/2 'solo peso: cada esquina [N]
N1_d = W_n/2 - Fd_0*h_n/(2*b_n) 'esquina de atrás al deslizar [N]
N2_d = W_n/2 + Fd_0*h_n/(2*b_n) 'esquina de adelante al deslizar [N]
e_d = Fd_0*h_n/(2*W_n) 'excentricidad al deslizar [m] (0.025 = la del estudio)

## 4 · Lo mismo con elementos finitos: cada membrana como siempre
#: **Tensión plana**, ν = 0 (como en Abaqus del video 3, para que la cuenta a mano salga exacta), fondo t = 0.1 m. Suelo de hormigón E = 30 GPa en 3 Q4 de 0.4 × 0.1; caja de acero E = 200 GPa en 1 Q4. Las funciones de una línea son las de la hoja 223:
Dg = 3e10*0.1*[1, 0, 0; 0, 1, 0; 0, 0, 0.5] 'D del suelo por el espesor [N/m]
Dc = 2e11*0.1*[1, 0, 0; 0, 1, 0; 0, 0, 0.5] 'D de la caja por el espesor [N/m]
X_e = [0, 0; 0.4, 0; 0.4, 0.1; 0, 0.1] 'un Q4 de 0.4 × 0.1 (todos iguales, solo trasladados)
ex = transpose([1; 0])
ez = transpose([0; 1])
Su = [1, 0, 0, 0, 0, 0, 0, 0; 0, 0, 1, 0, 0, 0, 0, 0; 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 0, 1, 0] 'coloca las u
Sw = [0, 1, 0, 0, 0, 0, 0, 0; 0, 0, 0, 1, 0, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0; 0, 0, 0, 0, 0, 0, 0, 1] 'coloca las w
dN_q(xi, eta) = 0.25*[-(1 - eta), (1 - eta), (1 + eta), -(1 + eta); -(1 - xi), -(1 + xi), (1 + xi), (1 - xi)]
J_q(xi, eta, X) = dN_q(xi, eta)*X
B_q(xi, eta, X) = [ex*inv(J_q(xi, eta, X))*dN_q(xi, eta)*Su; ez*inv(J_q(xi, eta, X))*dN_q(xi, eta)*Sw; ez*inv(J_q(xi, eta, X))*dN_q(xi, eta)*Su + ex*inv(J_q(xi, eta, X))*dN_q(xi, eta)*Sw]
k_q(xi, eta, X, D) = det(J_q(xi, eta, X))*transpose(B_q(xi, eta, X))*D*B_q(xi, eta, X)
g = 1/sqrt(3)
K_g = k_q(-g, -g, X_e, Dg) + k_q(g, -g, X_e, Dg) + k_q(g, g, X_e, Dg) + k_q(-g, g, X_e, Dg) 'K de 8 × 8 de un Q4 del suelo [N/m]
K_c = k_q(-g, -g, X_e, Dc) + k_q(g, -g, X_e, Dc) + k_q(g, g, X_e, Dc) + k_q(-g, g, X_e, Dc) 'K de 8 × 8 de la caja [N/m]
### 4b · El caso MÍNIMO: un Q4 (caja) sobre otro Q4 (suelo), solo el peso
#: Antes del suelo largo, lo más simple: **un Q4 de suelo** (0.4 × 0.1, nudos 1-2 empotrados abajo, 3-4 arriba) y **encima un Q4 de caja** igual (nudos 5-6 abajo, 7-8 arriba). 8 nudos, **12 grados libres** (nudos 3-8) y **2 pares**: 5 sobre 4 y 6 sobre 3. Carga = solo la gravedad: f_z,i = −∫ρ·g·N_i·t dA = −ρ·g·a·b·t/4 en cada nudo (∫∫N_i dξdη = 1 y det J = ab/4).
#dibujo("Caso mínimo: un Q4 sobre otro (plano x–z), pares 5-4 y 6-3", ud = mm, escala = auto, cotas = mm, alto = 110)
#  achurado(-30, -30, 460, 30, "concreto")
#  rect(0, 0, 400, 100, "gruesa")
#  achurado(0, 0, 400, 100, "concreto")
#  rect(0, 100, 400, 100, "gruesa")
#  achurado(0, 100, 400, 100, "acero")
#  circulo(0, 100, 12, "rojo")
#  circulo(400, 100, 12, "rojo")
#  cota(0, -60, 400, -60, 0, "b = 400")
#  cota(440, 0, 440, 100, 0, "100")
#  cota(440, 100, 440, 200, 0, "100")
#  hover([0, 400, 400, 0, 0, 400, 400, 0], [0, 0, 100, 100, 100, 100, 200, 200], "nudo {#1:0} · f_z = {#2:2} N", [1, 2, 3, 4, 5, 6, 7, 8], [0, 0, -19.62, -19.62, -49.05, -49.05, -49.05, -49.05])
#fin
fs_m = -2000*9.81*0.4*0.1*0.1/4 'peso del Q4 de suelo en cada nudo [N]
fc_m = -5000*9.81*0.4*0.1*0.1/4 'peso del Q4 de caja en cada nudo [N]
#hide
Cs_m = [0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0; 0, 0, 0, 0, 0, 0, 1, 0; 0, 0, 0, 0, 0, 0, 0, 1; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0]
Cc_m = [0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 1, 0, 0, 0, 0, 0, 0, 0; 0, 1, 0, 0, 0, 0, 0, 0; 0, 0, 1, 0, 0, 0, 0, 0; 0, 0, 0, 1, 0, 0, 0, 0; 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0; 0, 0, 0, 0, 0, 0, 1, 0; 0, 0, 0, 0, 0, 0, 0, 1]
#show
K_m = Cs_m*K_g*transpose(Cs_m) + Cc_m*K_c*transpose(Cc_m) 'K de 12 × 12 (nudos 3-8): suelo y caja todavía no se conocen
f_m = [0; fs_m; 0; fs_m; 0; fc_m; 0; fc_m; 0; fc_m; 0; fc_m] 'gravedad en los 12 libres [N]
G_m = [0, 0, 0, -1, 0, 1, 0, 0, 0, 0, 0, 0; 0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0; 0, 0, -1, 0, 1, 0, 0, 0, 0, 0, 0, 0; -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0] 'w₅ − w₄, w₆ − w₃, u₅ − u₄, u₆ − u₃
A_m = [K_m, -1*transpose(G_m); -1*G_m, 0*G_m*transpose(G_m)] 'Lagrange 16 × 16
#hide
q_1q = inv(A_m)*[f_m; 0; 0; 0; 0]
#show
L_m = q_1q(13:16, 1) 'vuelta 1: N₁, N₂, t₁, t₂ [N]
p_1q = (L_m(1) + L_m(2))/(0.4*0.1)/1000 'presión pareja bajo la caja [kPa]
#: **N₁ = N₂ = 98.1 N > 0** y **t₁ = t₂ = 0** (mismo ancho y ν = 0: nada quiere correrse) → nada cambia, **converge en 1 vuelta**. ΣF = ΣM = 0. La base devuelve 196.2 + 78.48 = 274.68 N. Pegada o con contacto da lo mismo: todo comprime.

### 4c · El suelo largo (3 Q4) para empujar
#: **Grados libres** (16): u, w de los nudos 5-8 (arriba del suelo) y 9-12 (caja). Los nudos 1-4 están empotrados. Las matrices de 0 y 1 colocan cada elemento:
#hide
C_1 = [0, 0, 0, 0, 0, 0, 1, 0; 0, 0, 0, 0, 0, 0, 0, 1; 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0] 'suelo, elemento 1 (nudos 1, 2, 6, 5)
C_2 = [0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 1, 0; 0, 0, 0, 0, 0, 0, 0, 1; 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0] 'suelo, elemento 2 (nudos 2, 3, 7, 6)
C_3 = [0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 1, 0; 0, 0, 0, 0, 0, 0, 0, 1; 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0] 'suelo, elemento 3 (nudos 3, 4, 8, 7)
C_c = [0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0; 1, 0, 0, 0, 0, 0, 0, 0; 0, 1, 0, 0, 0, 0, 0, 0; 0, 0, 1, 0, 0, 0, 0, 0; 0, 0, 0, 1, 0, 0, 0, 0; 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0; 0, 0, 0, 0, 0, 0, 1, 0; 0, 0, 0, 0, 0, 0, 0, 1] 'caja (nudos 9, 10, 11, 12)
#show
K_ff = C_1*K_g*transpose(C_1) + C_2*K_g*transpose(C_2) + C_3*K_g*transpose(C_3) + C_c*K_c*transpose(C_c) 'rigidez de los 16 libres: el suelo y la caja todavía NO se conocen (la caja flota)
#: **Cargas en la caja** (Q4 con carga pareja: ¼ a cada nudo; la resultante pasa por G): peso −W/4 en cada w, y F·c/4, F·s/4 en cada u, w:
e_u = [0; 0; 0; 0; 0; 0; 0; 0; 0.25; 0; 0.25; 0; 0.25; 0; 0.25; 0] 'reparte una fuerza en x entre los 4 nudos de la caja
e_w = [0; 0; 0; 0; 0; 0; 0; 0; 0; 0.25; 0; 0.25; 0; 0.25; 0; 0.25] 'reparte una fuerza en z entre los 4 nudos de la caja

## 5 · Lo único nuevo: el contacto en los nudos de la cara de abajo de la caja
#: En cada par (esclavo s de la caja, maestro m del suelo): separación normal **g = (x_s − x_m)·n = w_s − w_m** (aquí g₀ = 0: apoyada) y deslizamiento relativo u_s − u_m. Condiciones: **g ≥ 0, p ≥ 0, p·g = 0** (Signorini) y **|t| ≤ μ·p** (Coulomb: si |t| < μp **adhiere**, si |t| = μp **desliza**).
#: **Es NO LINEAL aunque los dos materiales sean lineales** (no linealidad de frontera): qué nudos tocan y cuáles deslizan depende de la solución, y las condiciones son desigualdades. Solo es lineal si se sabe de antemano qué nudos están pegados (tie) o **dentro de una vuelta** del conjunto activo con los pares fijos.
#: Con los dos pares **activos y adheridos**, las 4 filas de G (normal 1, normal 2, tangente 1, tangente 2) y el sistema aumentado de Lagrange [K, −Gᵀ; −G, 0]·[u; λ] = [f; 0], con λ = fuerzas que el suelo hace sobre la caja (N₁, N₂, t₁, t₂):
G_c = [0, 0, 0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0; 0, 0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0] 'w₉ − w₆, w₁₀ − w₇, u₉ − u₆, u₁₀ − u₇
mG = -1*G_c
mGt = -1*transpose(G_c)
Z_4 = 0*G_c*transpose(G_c)
A_ug = [K_ff, mGt; mG, Z_4] 'sistema aumentado de 20 × 20
#hide
M_u = [eye(16); 0*G_c] 'coloca f en las 16 primeras filas
A_i = inv(A_ug)
#show
#: **Penalidad** sería lo mismo con resortes k_p·n·nᵀ (y k_t en la tangente) en vez de λ: deja una pequeña penetración; la hoja 238 dice que k_p debe ser ≫ la rigidez a corte del cuerpo.

## 6 · Los estados, uno por uno (conjunto activo: suponer · resolver · revisar)

### 6a · Solo peso
#hide
q_0 = A_i*M_u*(-W_n*e_w)
#show
L_0 = q_0(17:20, 1) 'N₁, N₂, t₁, t₂ [N]
#: N₁ = N₂ = 98.1 N = W/2. Revisión: p ≥ 0 en los dos pares ✓. El rozamiento total es 0; por nudo queda un par interno t₁ = −t₂ = 2.7 N (el suelo se curva un poco bajo la caja y la adherencia lo frena): se anula, |t| ≪ μN ✓.
#: **Equilibrio de la caja:**
Sx_0 = L_0(3) + L_0(4) 'ΣF_x = 0
Sz_0 = L_0(1) + L_0(2) - W_n 'ΣF_z = 0
SM_0 = -0.2*L_0(1) + 0.2*L_0(2) + 0.05*(L_0(3) + L_0(4)) 'ΣM respecto de G = 0
#: **Equilibrio del suelo:** recibe N₁ y N₂ hacia abajo; su base empotrada devuelve 196.2 N hacia arriba (más su propio peso, que no carga la caja).

### 6b · F horizontal, μ = 0.5: desliza en F = μW
#hide
q_d = A_i*M_u*(Fd_0*e_u - W_n*e_w)
#show
L_d = q_d(17:20, 1) 'N₁, N₂, t₁, t₂ [N]
Sx_d = Fd_0 + L_d(3) + L_d(4) 'ΣF_x = 0
Sz_d = L_d(1) + L_d(2) - W_n 'ΣF_z = 0
SM_d = -0.2*L_d(1) + 0.2*L_d(2) + 0.05*(L_d(3) + L_d(4)) 'ΣM_G = 0
mu_d = -(L_d(3) + L_d(4))/(L_d(1) + L_d(2)) '|t|/N: llega a μ = 0.5 → desliza
#: N₁ = 85.84 y N₂ = 110.36 N (= a mano), |t| = 98.1 = μ·N: es el **límite**. Con F mayor, |t| > μN: el par pasa a «desliza» y ya no hay equilibrio estático (la caja acelera).

### 6c · F horizontal, μ alto (5): vuelca en F = W·b/h
#hide
q_v = A_i*M_u*(Fv_0*e_u - W_n*e_w)
#show
L_v = q_v(17:20, 1) 'N₁, N₂, t₁, t₂ [N]
Sx_v = Fv_0 + L_v(3) + L_v(4) 'ΣF_x = 0
Sz_v = L_v(1) + L_v(2) - W_n 'ΣF_z = 0
SM_v = -0.2*L_v(1) + 0.2*L_v(2) + 0.05*(L_v(3) + L_v(4)) 'ΣM_G = 0
mu_v = -(L_v(3) + L_v(4))/(L_v(1) + L_v(2)) '|t|/N = 4 < 5: adhiere
#: **N₁ = 0:** la esquina de atrás se descarga y toda la reacción (196.2 N) está en la esquina de adelante. Con F un poco mayor (800 N):
#hide
q_x = A_i*M_u*(800*e_u - W_n*e_w)
#show
L_x = q_x(17:20, 1) 'N₁ < 0: el par 1 tendría que TIRAR → se suelta (g > 0, despega)
#: Al soltar el par 1 la caja queda sujeta en un solo nudo: K del sistema es singular (puede girar sobre la esquina) → **no hay equilibrio: vuelca**. A mano: ΣM respecto de la esquina = W·b/2 − F·h/2 < 0.

### 6d · F a 30°: desliza en 87.9 N (μ = 0.5) y vuelca en 273.8 N (μ alto)
#hide
q_3 = A_i*M_u*(Fd_3*c_3*e_u + (Fd_3*s_3 - W_n)*e_w)
#show
L_3 = q_3(17:20, 1) 'N₁, N₂, t₁, t₂ con F = 87.9 N [N]
mu_3 = -(L_3(3) + L_3(4))/(L_3(1) + L_3(2)) 'llega a 0.5 → desliza
#hide
q_4 = A_i*M_u*(Fv_3*c_3*e_u + (Fv_3*s_3 - W_n)*e_w)
#show
L_4 = q_4(17:20, 1) 'con F = 273.8 N: N₁ = 0 → vuelca
Sz_4 = L_4(1) + L_4(2) - W_n + Fv_3*s_3 'ΣF_z = 0 (F tira hacia arriba)

### 6f · El algoritmo del conjunto activo, vuelta por vuelta y nudo por nudo (F = 98.1 N, μ = 0.5)
#: **Vuelta 1** (suponer: los 2 pares cerrados y adheridos) = la solución de 6b. **Revisar** cada nudo: N ≥ 0 ✓ en los dos, pero el rozamiento de cada nudo contra su tope μN:
r_1 = -L_d(3)/L_d(1) '|t₁|/N₁ del nudo 9: pasa de μ = 0.5 → el nudo 9 DESLIZA
r_2 = -L_d(4)/L_d(2) '|t₂|/N₂ del nudo 10: menor que μ → adhiere
#: **Actualizar:** la fila de la tangente 1 deja de ser «u₉ − u₆ = 0» y pasa a ser **t₁ − μ·s·N₁ = 0** (s = −1, el sentido de t₁): fila 19 de la matriz = [0 … 0.5 (col. 17) … 1 (col. 19) … 0]. **Vuelta 2:**
#hide
e_19 = [0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 1; 0]
r_19 = transpose([0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0.5; 0; 1; 0])
A_2 = (eye(20) - e_19*transpose(e_19))*A_ug + e_19*r_19
q_d2 = inv(A_2)*M_u*(Fd_0*e_u - W_n*e_w)
#show
L_d2 = q_d2(17:20, 1) 'N₁, N₂, t₁, t₂ en la vuelta 2 [N]
r_12 = -L_d2(3)/L_d2(1) '|t₁|/N₁ = μ: desliza justo en el tope
r_22 = -L_d2(4)/L_d2(2) '|t₂|/N₂ = 0.5 ≤ μ: adhiere (justo en el límite)
#: **Revisar otra vez:** nada cambia → **convergió en 2 vueltas**. N₁ y N₂ son los mismos (los da la estática); lo que cambia es el reparto del rozamiento: t₁ = −42.92, t₂ = −55.18 N (suma 98.1). Es lo mismo que hacen Calcpad, Hekatan Lab, Hekatan Py y Hekatan Code con un bucle «mientras haya cambios».

### 6g · Sin contacto (caja PEGADA) contra con contacto: F = 1000 N horizontal, μ = 5
#: **(a) Sin contacto** = los nudos de la caja unidos al suelo (tie): problema **lineal**, una sola K·u = F (la vuelta 1, sin revisar nada):
#hide
q_t = A_i*M_u*(1000*e_u - W_n*e_w)
#show
L_t = q_t(17:20, 1) 'N₁, N₂, t₁, t₂ con la caja pegada [N]
#: N₁ = −26.9 N: la esquina de atrás tiene **TRACCIÓN** (el suelo «tira» de la caja). Es imposible en una caja que solo está apoyada, y el modelo pegado **nunca vuelca**.
#: **(b) Con contacto** (no lineal): la vuelta 1 da lo mismo, pero el conjunto activo ve N₁ menor que 0 → **suelta el par 1** (g mayor que 0, p = 0). Queda un solo nudo apoyado: la caja gira sobre la esquina de adelante → **vuelca**. En el límite (F = 784.8 N) N₁ = 0 y los 196.2 N están en la esquina de adelante.
#tabla("","sin contacto (pegada)","con contacto")({"tipo de problema", "N₁ esquina de atrás [N]", "N₂ esquina de adelante [N]", "¿vuelca?"}; {"lineal: 1 solución", "−26.9 (tracción)", "223.1", "nunca"}; {"no lineal: conjunto activo", "0 (se separa)", "196.2 en el límite", "sí, F mayor que 784.8 N"})
#: **Qué debe revisar el ingeniero.** *Sin contacto (unido):* equilibrio global (reacciones = cargas), desplazamientos y esfuerzos, convergencia de malla; vale superponer casos de carga; revisar que la interfaz **no tenga tracción** si en la realidad solo apoya.
#: *Con contacto:* estado de cada nudo (abierto/cerrado, adhiere/desliza); presión p ≥ 0 (nunca tracción); penetración ≈ 0 (tolerancia de penalidad); fricción |t| ≤ μp; equilibrio incluyendo las fuerzas de contacto y la posición de la resultante (e ≤ b/2 → no vuelca; F ≤ μN → no desliza); convergencia de las vueltas y pasos de carga; malla más fina y nudos coincidentes en la zona de contacto, elección maestro/esclavo; **cada combinación de carga se corre aparte (NO se superpone)**; restringir los modos de cuerpo rígido (contacto inicial cerrado o estabilización).

### 6e · A mano contra Abaqus (estudio de la serie: línea y área CPS4)
#tabla("estado","a mano [N]:1","Abaqus línea (1b) [N]:1","Abaqus área CPS4 [N]:1")({"desliza, F horizontal, μ 0.5", "vuelca, F horizontal, μ 5", "desliza, F a 30°, μ 0.5", "vuelca, F a 30°, μ 5"}; {98.1, 784.8, 87.9, 273.8}; {98.1, 784.8, 88.0, 273.8}; {98.1, 784.6, 87.9, 273.8})
#: (El área CPS4 tiene 41 nudos de contacto: con solo peso la presión es casi pareja, W/(b·t) = 4.9 kPa; aquí con 2 nudos cada uno lleva W/2. El 784.6 del área es con control por desplazamiento: con control de carga el contacto discreto se traba antes, ver el estudio.)

## 7 · Diagramas de cuerpo libre (geometría original, sin deformar)
#: **(1) Solo peso.** N₁ = N₂ = 98.1 N. Pasa el cursor por las esquinas:
#dibujo("Caja: solo peso", ud = mm, escala = auto, alto = 70)
#  achurado(250, 60, 700, 40, "concreto")
#  rect(400, 100, 400, 100, "gruesa")
#  flecha(600, 150, 600, 50, "rojo")
#  texto(640, 75, "W = 196.2", 2.2, "c")
#  flecha(400, 20, 400, 98, "verde")
#  flecha(800, 20, 800, 98, "verde")
#  texto(400, 5, "N₁ = 98.1", 2.2, "c")
#  texto(800, 5, "N₂ = 98.1", 2.2, "c")
#  hover([400, 800], [100, 100], "esquina {#1:0}: toca (g = 0), N = {#2:1} N, t = 0", [1, 2], [98.1, 98.1])
#fin
#: **(2) F horizontal = 98.1 N, μ = 0.5: al borde del deslizamiento.** N₁ = 85.8, N₂ = 110.4, t = 98.1 = μN:
#dibujo("Caja: F horizontal en el límite de deslizamiento", ud = mm, escala = auto, alto = 70)
#  achurado(250, 60, 700, 40, "concreto")
#  rect(400, 100, 400, 100, "gruesa")
#  flecha(600, 150, 600, 50, "rojo")
#  flecha(450, 150, 598, 150, "azul")
#  texto(470, 165, "F = 98.1", 2.2, "c")
#  flecha(400, 34, 400, 98, "verde")
#  flecha(800, 10, 800, 98, "verde")
#  flecha(700, 92, 520, 92, "naranja")
#  texto(610, 80, "t = 98.1 = μN", 2.2, "c")
#  texto(400, 20, "N₁ = 85.8", 2.2, "c")
#  texto(800, -5, "N₂ = 110.4", 2.2, "c")
#  hover([400, 800], [100, 100], "esquina {#1:0}: toca, N = {#2:1} N · |t| = μN: desliza", [1, 2], [85.8, 110.4])
#fin
#: **(3) F horizontal = 784.8 N, μ = 5: al borde del vuelco.** N₁ = 0 (la esquina de atrás despega, g > 0 en cuanto F crece), N₂ = 196.2 N, t = 784.8 N (= 4·N < 5·N: adhiere):
#dibujo("Caja: F horizontal en el límite de vuelco", ud = mm, escala = auto, alto = 70)
#  achurado(250, 60, 700, 40, "concreto")
#  rect(400, 100, 400, 100, "gruesa")
#  flecha(600, 150, 600, 50, "rojo")
#  flecha(300, 150, 598, 150, "azul")
#  texto(360, 165, "F = 784.8", 2.2, "c")
#  flecha(800, -40, 800, 98, "verde")
#  flecha(790, 92, 560, 92, "naranja")
#  texto(680, 80, "t = 784.8", 2.2, "c")
#  texto(400, 80, "N₁ = 0 (despega)", 2.2, "c")
#  texto(800, -55, "N₂ = 196.2", 2.2, "c")
#  hover([400, 800], [100, 100], "esquina {#1:0}: N = {#2:1} N", [1, 2], [0, 196.2])
#fin
#: **(4) F a 30°.** Con 87.9 N (μ 0.5) desliza; con 273.8 N (μ alto) N₁ = 0 y vuelca:
#dibujo("Caja: F a 30° en el límite de vuelco (273.8 N)", ud = mm, escala = auto, alto = 70)
#  achurado(250, 60, 700, 40, "concreto")
#  rect(400, 100, 400, 100, "gruesa")
#  flecha(600, 150, 600, 50, "rojo")
#  flecha(470, 75, 598, 148, "azul")
#  texto(450, 60, "F = 273.8 a 30°", 2.2, "c")
#  flecha(800, 40, 800, 98, "verde")
#  flecha(790, 92, 600, 92, "naranja")
#  texto(400, 80, "N₁ = 0", 2.2, "c")
#  texto(800, 25, "N₂ = 59.3", 2.2, "c")
#  hover([400, 800], [100, 100], "esquina {#1:0}: N = {#2:1} N", [1, 2], [0, 59.3])
#fin

## 7b · El objeto en 3D y el corte en 2D

### 7b-1 · El suelo y la caja en 3D, color = presión de contacto en el límite de vuelco (3D)
#: Las dos membranas extruidas con su fondo de 0.1 m. Con F = 784.8 N (μ alto) la presión bajo la caja es un triángulo: 0 en la esquina de atrás (despega) y 2W/(b·t) = 9.81 kPa en la de adelante. Arrastra para girar y pasa el cursor:
#hide
X_m = [0, 0, 0; 0, 0, 0.1; 0, 0.1, 0; 0, 0.1, 0.1; 0.1, 0, 0; 0.1, 0, 0.1; 0.1, 0.1, 0; 0.1, 0.1, 0.1; 0.2, 0, 0; 0.2, 0, 0.1; 0.2, 0.1, 0; 0.2, 0.1, 0.1; 0.3, 0, 0; 0.3, 0, 0.1; 0.3, 0.1, 0; 0.3, 0.1, 0.1; 0.4, 0, 0; 0.4, 0, 0.1; 0.4, 0.1, 0; 0.4, 0.1, 0.1; 0.5, 0, 0; 0.5, 0, 0.1; 0.5, 0.1, 0; 0.5, 0.1, 0.1; 0.6, 0, 0; 0.6, 0, 0.1; 0.6, 0.1, 0; 0.6, 0.1, 0.1; 0.7, 0, 0; 0.7, 0, 0.1; 0.7, 0.1, 0; 0.7, 0.1, 0.1; 0.8, 0, 0; 0.8, 0, 0.1; 0.8, 0.1, 0; 0.8, 0.1, 0.1; 0.9, 0, 0; 0.9, 0, 0.1; 0.9, 0.1, 0; 0.9, 0.1, 0.1; 1, 0, 0; 1, 0, 0.1; 1, 0.1, 0; 1, 0.1, 0.1; 1.1, 0, 0; 1.1, 0, 0.1; 1.1, 0.1, 0; 1.1, 0.1, 0.1; 1.2, 0, 0; 1.2, 0, 0.1; 1.2, 0.1, 0; 1.2, 0.1, 0.1; 0.4, 0, 0.1; 0.4, 0, 0.2; 0.4, 0.1, 0.1; 0.4, 0.1, 0.2; 0.5, 0, 0.1; 0.5, 0, 0.2; 0.5, 0.1, 0.1; 0.5, 0.1, 0.2; 0.6, 0, 0.1; 0.6, 0, 0.2; 0.6, 0.1, 0.1; 0.6, 0.1, 0.2; 0.7, 0, 0.1; 0.7, 0, 0.2; 0.7, 0.1, 0.1; 0.7, 0.1, 0.2; 0.8, 0, 0.1; 0.8, 0, 0.2; 0.8, 0.1, 0.1; 0.8, 0.1, 0.2] 'nudos del suelo (1-52) y de la caja (53-72): x, y = fondo, z = altura [m]
S_m = [1, 5, 6, 2; 5, 9, 10, 6; 9, 13, 14, 10; 13, 17, 18, 14; 17, 21, 22, 18; 21, 25, 26, 22; 25, 29, 30, 26; 29, 33, 34, 30; 33, 37, 38, 34; 37, 41, 42, 38; 41, 45, 46, 42; 45, 49, 50, 46; 3, 7, 8, 4; 7, 11, 12, 8; 11, 15, 16, 12; 15, 19, 20, 16; 19, 23, 24, 20; 23, 27, 28, 24; 27, 31, 32, 28; 31, 35, 36, 32; 35, 39, 40, 36; 39, 43, 44, 40; 43, 47, 48, 44; 47, 51, 52, 48; 1, 5, 7, 3; 5, 9, 11, 7; 9, 13, 15, 11; 13, 17, 19, 15; 17, 21, 23, 19; 21, 25, 27, 23; 25, 29, 31, 27; 29, 33, 35, 31; 33, 37, 39, 35; 37, 41, 43, 39; 41, 45, 47, 43; 45, 49, 51, 47; 2, 6, 8, 4; 6, 10, 12, 8; 10, 14, 16, 12; 14, 18, 20, 16; 18, 22, 24, 20; 22, 26, 28, 24; 26, 30, 32, 28; 30, 34, 36, 32; 34, 38, 40, 36; 38, 42, 44, 40; 42, 46, 48, 44; 46, 50, 52, 48; 1, 3, 4, 2; 49, 51, 52, 50; 53, 57, 58, 54; 57, 61, 62, 58; 61, 65, 66, 62; 65, 69, 70, 66; 55, 59, 60, 56; 59, 63, 64, 60; 63, 67, 68, 64; 67, 71, 72, 68; 53, 57, 59, 55; 57, 61, 63, 59; 61, 65, 67, 63; 65, 69, 71, 67; 54, 58, 60, 56; 58, 62, 64, 60; 62, 66, 68, 64; 66, 70, 72, 68; 53, 55, 56, 54; 69, 71, 72, 70] 'caras exteriores
B_m = [1, 2] 'una arista (el visor pide barras)
p_m = [0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; -0; 0; -0; 0; 2.4525; 0; 2.4525; 0; 4.905; 0; 4.905; 0; 7.3575; 0; 7.3575; 0; 9.81; 0; 9.81; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 2.4525; 0; 2.4525; 0; 4.905; 0; 4.905; 0; 7.3575; 0; 7.3575; 0; 9.81; 0; 9.81; 0] 'presión de contacto en cada nudo en el límite de vuelco [kPa]
q_m = [0, 0]
#show
#modelo3d(X_m, S_m, B_m, p_m, q_m)

### 7b-2 · Corte longitudinal 2D de la caja: σ_z con la presión triangular (2D)
#: Corte por el plano x–z de la caja (x de 0.4 a 0.8 m, z de 0.1 a 0.2 m). Con la presión triangular, σ_z ≈ −p(x): 0 atrás y −9.81 kPa adelante. Pasa el cursor:
#map(-9.81*(x - 0.4)/0.4 + 0*y, [0.4 0.8], [0.1 0.2])

## 8 · Gráficas

### 8a · Las normales de las dos esquinas al empujar (F horizontal) (2D)
#: x = F [N]. Líneas = a mano; puntos = elementos finitos con Lagrange (sección 6). N₁ llega a 0 en 784.8 N (vuelca); la línea vertical es el deslizamiento con μ = 0.5:
#hide
pN1 = [0, 98.1; 98.1, 85.8375; 784.8, 0] 'N₁ de los Q4 [N]
pN2 = [0, 98.1; 98.1, 110.3625; 784.8, 196.2] 'N₂ de los Q4 [N]
lmu = [98.1, 0; 98.1, 200] 'desliza con μ = 0.5
#show
#fplot(N1 = 98.1 - 0.125*x, N2 = 98.1 + 0.125*x, FEM_N1 = pN1, FEM_N2 = pN2, desliza = lmu, [0 800])
#: **Lectura:** al empujar, la presión se corre hacia adelante: N₁ baja y N₂ sube por igual (la suma sigue siendo W). Con μ = 0.5 la caja desliza mucho antes (98.1 N) de que N₁ llegue a 0.

### 8b · ¿Desliza o vuelca? F límite contra el ángulo α (2D)
#: x = α [°]. Desliza con μ = 0.5 y con μ = 5; vuelca (no depende de μ). Lo que ocurre es la curva **más baja**:
#hide
pD = [0, 98.1; 30, 87.9] 'desliza, μ 0.5 (a mano = Abaqus)
pV = [0, 784.8; 30, 273.8] 'vuelca (a mano = Abaqus)
#show
#fplot(desliza_mu05 = 98.1/(cos(x*pi/180) + 0.5*sin(x*pi/180)), desliza_mu5 = 981/(cos(x*pi/180) + 5*sin(x*pi/180)), vuelca = 78.48/(0.1*cos(x*pi/180) + 0.4*sin(x*pi/180)), puntos_d = pD, puntos_v = pV, [0 80])
#: **Lectura:** con μ = 0.5 siempre desliza primero. Con μ = 5 la curva de vuelco queda por debajo: vuelca, y empujar hacia arriba (α > 0) baja mucho la F de vuelco porque descarga la caja.

## 9 · Para recordar
#: Contacto = **cada membrana como siempre** (D, N, J, B, K) **+ condiciones en los nudos que se tocan**: g ≥ 0, p ≥ 0, p·g = 0 y |t| ≤ μp. Es **no lineal** aunque los materiales sean lineales; se resuelve con el conjunto activo (en cada vuelta un K·u = F lineal con Lagrange o penalidad) y se revisa p y t. El equilibrio de la caja con la física de siempre da los mismos números: desliza en μW/(cos α + μ sen α), vuelca en W·b/(h cos α + b sen α): 98.1 / 784.8 N y 87.9 / 273.8 N, igual que Abaqus.
#: **Fuentes:** P. Wriggers, *Computational Contact Mechanics*, Springer, 2006 (cap. 5 y 6); T. A. Laursen, *Computational Contact and Impact Mechanics*, Springer, 2002; F. P. Beer y E. R. Johnston, *Mecánica vectorial para ingenieros: Estática* (rozamiento y vuelco). Estudio de la serie: registros/2026-12-08_contacto_linea_caso1_caso2.md.
