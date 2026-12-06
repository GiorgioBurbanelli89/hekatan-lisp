# Plasticidad J2 en un punto - el retorno radial paso a paso: prueba elástica, función de fluencia, Δγ con endurecimiento lineal y el cilindro de von Mises, contra Hekatan CAE
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** El acero es elástico hasta que la tensión equivalente de von Mises q llega a la fluencia σ_y; después **fluye** sin cambiar de volumen y, con endurecimiento, σ_y sube un poco con la deformación plástica acumulada ε̄ₚ.
#: **¿Qué quiero?** Dado el estiramiento ε de un punto de Gauss al final de un paso de carga, saber su **tensión σ** y cuánto **fluyó** (Δγ). Es lo que el programa hace millones de veces en cada vuelta de Newton.
#: **¿Qué exijo?** Que al final del paso el punto quede **sobre** la superficie de fluencia (f = 0) si fluyó, o **dentro** (f < 0) si no; y que el flujo sea perpendicular a la superficie (regla de flujo asociada).
#: **¿Qué sale?** El **retorno radial** (Wilkins 1964, Simo y Hughes 1998): (1) supongo que todo es elástico; (2) si me salgo del cilindro, vuelvo **en línea recta hacia el eje** hasta tocarlo. En J2 con endurecimiento lineal se hace **sin iterar**: una sola fórmula para Δγ.

## 1 · El objeto: un punto de una pieza de acero estirado y cortado
#: Un cubito de acero que se alarga ε_xx = 0.002 y se distorsiona γ_xy = 0.002, sin poder ensancharse en y ni en z (está dentro de una pieza más grande). Pasa el cursor por las caras:
#dibujo("Cubito de acero: alargamiento ε_xx y distorsión γ_xy impuestos (en y y z no se mueve)", ud = mm, escala = auto, alto = 60)
#  rect(0, 0, 40, 40, "trazos")
#  poligono(0, 0, 44, 0, 48, 40, 4, 40, "gruesa")
#  achurado([0, 44, 48, 4], [0, 0, 40, 40], "acero")
#  flecha(48, 20, 66, 20, "rojo")
#  flecha(-4, 20, -22, 20, "rojo")
#  flecha(10, 44, 38, 44, "azul")
#  flecha(34, -4, 6, -4, "azul")
#  texto(72, 26, "σ_xx", 2.4, "c")
#  texto(24, 50, "τ_xy", 2.4, "c")
#  hover([46], [20], "cara +x: se alarga ε_xx = 0.002 · (x = {#1:0}, y = {#2:0})", [46], [20])
#  hover([26], [40], "cara +y: se corre γ_xy·h (distorsión 0.002) · (x = {#1:0}, y = {#2:0})", [26], [40])
#fin

## 2 · En símbolos

### 2a · La prueba elástica
#: Primero supongo que el paso es **todo elástico**: σ_pr = λ·tr(ε)·I + 2G·ε (ley de Hooke). La parte que cambia de volumen es la presión p = tr(σ)/3 y lo que distorsiona es el **desviador** s = σ − p·I. La tensión de von Mises mide solo la distorsión:
#: q = √(3/2 · s:s)   ·   f = q − σ_y(ε̄ₚ)   ·   si f ≤ 0 → elástico, listo.
#: Para un estado de tracción simple (σ, 0, 0) el desviador es (2σ/3, −σ/3, −σ/3) y q² = (3/2)·s:s debe dar σ²:
q_1 = Simplify{3/2*((2*s/3)^2 + 2*(s/3)^2)} 'q² de la tracción simple: debe dar σ²
#: Y para un corte puro τ (s_xy = τ cuenta dos veces en s:s): q² = 3τ², o sea q = √3·τ; por eso el acero fluye en corte a σ_y/√3:
q_2 = Simplify{3/2*(2*t^2)} 'q² del corte puro: 3τ²

### 2b · El retorno: una sola incógnita, Δγ
#: Si f_pr > 0 el punto quedó **afuera**. Fluye Δγ en la dirección normal n = (3/2)·s/q (la regla de flujo); la deformación plástica le quita al desviador 2G·Δγ·n. Como n es paralelo a s, **solo cambia el largo** de s, no su dirección: q_nuevo = q_pr − 3G·Δγ. La fluencia también sube: σ_y = σ_y0 + H·(ε̄ₚ + Δγ). Exijo f = 0 al final:
#: q_pr − 3G·Δγ − σ_y0 − H·Δγ = 0   →   **Δγ = f_pr/(3G + H)**
r_f = Simplify{q - 3*G*(q - y)/(3*G + H) - (y + H*(q - y)/(3*G + H))} 'f al final con Δγ = (q − σ_y)/(3G + H): debe dar 0
#: Y la tensión final: la presión no cambia y el desviador se **achica** con el factor β = 1 − 3G·Δγ/q_pr:
b_f = Simplify{1 - 3*G*((q - y)/(3*G + H))/q} 'β: cuánto se encoge el desviador de prueba
#: **Lo que dice:** si H = 0 (plástico perfecto) β = σ_y/q_pr: el desviador se escala justo hasta el radio del cilindro. Con H > 0 el radio también crece un poco.

## 3 · Con números: acero con σ_y0 = 250 MPa y H = 2000 MPa
E_a = 200000 'módulo de Young [MPa]
nu_a = 0.3 'coeficiente de Poisson
sy_a = 250 'fluencia inicial [MPa]
H_a = 2000 'módulo de endurecimiento isótropo lineal [MPa]
G_a = E_a/(2*(1 + nu_a)) 'módulo de corte G [MPa]
lm_a = E_a*nu_a/((1 + nu_a)*(1 - 2*nu_a)) 'constante de Lamé λ [MPa]
ep_a = [0.002; 0; 0; 0.002; 0; 0] 'deformación total (xx, yy, zz, γxy, γyz, γzx)
#: **(1) Prueba elástica** (Hooke en notación de Voigt; los cortes llevan G·γ):
D_a = [lm_a + 2*G_a, lm_a, lm_a, 0, 0, 0; lm_a, lm_a + 2*G_a, lm_a, 0, 0, 0; lm_a, lm_a, lm_a + 2*G_a, 0, 0, 0; 0, 0, 0, G_a, 0, 0; 0, 0, 0, 0, G_a, 0; 0, 0, 0, 0, 0, G_a] 'matriz elástica D [MPa]
s_pr = D_a*ep_a 'tensión de prueba σ_pr [MPa]
p_pr = (s_pr(1) + s_pr(2) + s_pr(3))/3 'presión media de prueba [MPa]
d_pr = s_pr - p_pr*[1; 1; 1; 0; 0; 0] 'desviador de prueba s [MPa]
q_pr = sqrt(1.5*(d_pr(1)^2 + d_pr(2)^2 + d_pr(3)^2 + 2*(d_pr(4)^2 + d_pr(5)^2 + d_pr(6)^2))) 'von Mises de prueba [MPa]
f_pr = q_pr - sy_a 'función de fluencia de prueba: positiva → fluye [MPa]
#: **(2) Retorno:**
dg_a = f_pr/(3*G_a + H_a) 'incremento de deformación plástica equivalente Δγ
bt_a = 1 - 3*G_a*dg_a/q_pr 'factor β del desviador
s_fi = p_pr*[1; 1; 1; 0; 0; 0] + bt_a*d_pr 'tensión final σ [MPa]
q_fi = q_pr - 3*G_a*dg_a 'von Mises final [MPa]
y_fi = sy_a + H_a*dg_a 'fluencia endurecida σ_y(ε̄ₚ) [MPa]: debe ser igual a q final
e_px = 1.5*dg_a*d_pr(1)/q_pr 'deformación plástica ε_p,xx
g_pxy = 2*1.5*dg_a*d_pr(4)/q_pr 'deformación plástica γ_p,xy (ingenieril: el doble)
#: **Resultado:** σ_xx baja de 538.46 a **460.00 MPa** y τ_xy de 153.85 a **95.00 MPa**; la presión (333.33) no cambia; q final = σ_y = **251.35 MPa**. Fluyó Δγ = **6.7465·10⁻⁴**.

### 3a · Las tensiones principales (para el dibujo 3D)
#: Como no hay corte en yz ni zx, σ_zz ya es principal; las otras dos salen del círculo de Mohr del plano xy:
c_pr = (s_pr(1) + s_pr(2))/2 'centro del círculo de Mohr de prueba [MPa]
R_pr = sqrt(((s_pr(1) - s_pr(2))/2)^2 + s_pr(4)^2) 'radio de Mohr de prueba [MPa]
c_fi = (s_fi(1) + s_fi(2))/2 'centro de Mohr final [MPa]
R_fi = sqrt(((s_fi(1) - s_fi(2))/2)^2 + s_fi(4)^2) 'radio de Mohr final [MPa]
#: Prueba: (σ₁, σ₂, σ₃) = (602.19, 167.04, 230.77). Final: (499.35, 230.65, 270.00). Las dos tienen la misma presión, 333.33: el retorno **no se mueve a lo largo del eje** del cilindro, solo hacia él.

## 4 · Gráficas

### 4a · El cilindro de von Mises en el espacio de tensiones principales (3D)
#: El objeto de la gráfica es el **estado de tensión del cubito**, como un punto (σ₁, σ₂, σ₃). Todos los puntos con q = σ_y forman un **cilindro** alrededor del eje σ₁ = σ₂ = σ₃ (la presión pura no hace fluir el acero), de radio √(2/3)·σ_y = 205.23 MPa. Lo armamos con 24 generatrices y 5 anillos: cada nudo es p·(1, 1, 1) + r·(cos φ·e₁ + sin φ·e₂), con e₁ = (1, −1, 0)/√2 y e₂ = (1, 1, −2)/√6 perpendiculares al eje. **Por qué un bucle:** son 120 nudos con la misma fórmula, solo cambian φ y p.
r_c = sqrt(2/3)*y_fi 'radio del cilindro de von Mises en el espacio de tensiones principales [MPa]
n_c = 24 'generatrices del cilindro
n_r = 5 'anillos a lo largo del eje
#hide
X_c = zeros(n_c*n_r + 5, 3)
p_media = zeros(n_c*n_r + 5, 1)
for j_c = 1:n_r
  for i_c = 1:n_c
    f_c = 2*pi*(i_c - 1)/n_c
    m_c = 600*(j_c - 1)/(n_r - 1)
    k_c = (j_c - 1)*n_c + i_c
    X_c(k_c, 1) = m_c + r_c*(cos(f_c)/sqrt(2) + sin(f_c)/sqrt(6))
    X_c(k_c, 2) = m_c + r_c*(-cos(f_c)/sqrt(2) + sin(f_c)/sqrt(6))
    X_c(k_c, 3) = m_c - 2*r_c*sin(f_c)/sqrt(6)
    p_media(k_c) = m_c
  end
end
S_c = [1, 2, 26, 25; 2, 3, 27, 26; 3, 4, 28, 27; 4, 5, 29, 28; 5, 6, 30, 29; 6, 7, 31, 30; 7, 8, 32, 31; 8, 9, 33, 32; 9, 10, 34, 33; 10, 11, 35, 34; 11, 12, 36, 35; 12, 13, 37, 36; 13, 14, 38, 37; 14, 15, 39, 38; 15, 16, 40, 39; 16, 17, 41, 40; 17, 18, 42, 41; 18, 19, 43, 42; 19, 20, 44, 43; 20, 21, 45, 44; 21, 22, 46, 45; 22, 23, 47, 46; 23, 24, 48, 47; 24, 1, 25, 48; 25, 26, 50, 49; 26, 27, 51, 50; 27, 28, 52, 51; 28, 29, 53, 52; 29, 30, 54, 53; 30, 31, 55, 54; 31, 32, 56, 55; 32, 33, 57, 56; 33, 34, 58, 57; 34, 35, 59, 58; 35, 36, 60, 59; 36, 37, 61, 60; 37, 38, 62, 61; 38, 39, 63, 62; 39, 40, 64, 63; 40, 41, 65, 64; 41, 42, 66, 65; 42, 43, 67, 66; 43, 44, 68, 67; 44, 45, 69, 68; 45, 46, 70, 69; 46, 47, 71, 70; 47, 48, 72, 71; 48, 25, 49, 72; 49, 50, 74, 73; 50, 51, 75, 74; 51, 52, 76, 75; 52, 53, 77, 76; 53, 54, 78, 77; 54, 55, 79, 78; 55, 56, 80, 79; 56, 57, 81, 80; 57, 58, 82, 81; 58, 59, 83, 82; 59, 60, 84, 83; 60, 61, 85, 84; 61, 62, 86, 85; 62, 63, 87, 86; 63, 64, 88, 87; 64, 65, 89, 88; 65, 66, 90, 89; 66, 67, 91, 90; 67, 68, 92, 91; 68, 69, 93, 92; 69, 70, 94, 93; 70, 71, 95, 94; 71, 72, 96, 95; 72, 49, 73, 96; 73, 74, 98, 97; 74, 75, 99, 98; 75, 76, 100, 99; 76, 77, 101, 100; 77, 78, 102, 101; 78, 79, 103, 102; 79, 80, 104, 103; 80, 81, 105, 104; 81, 82, 106, 105; 82, 83, 107, 106; 83, 84, 108, 107; 84, 85, 109, 108; 85, 86, 110, 109; 86, 87, 111, 110; 87, 88, 112, 111; 88, 89, 113, 112; 89, 90, 114, 113; 90, 91, 115, 114; 91, 92, 116, 115; 92, 93, 117, 116; 93, 94, 118, 117; 94, 95, 119, 118; 95, 96, 120, 119; 96, 73, 97, 120] 'caras del cilindro: anillo j, generatriz i → [a, b, b + 24, a + 24]
k_0 = n_c*n_r
X_c(k_0 + 1, :) = [0, 0, 0]
X_c(k_0 + 2, :) = [600, 600, 600]
X_c(k_0 + 3, :) = [p_pr, p_pr, p_pr]
X_c(k_0 + 4, :) = [c_pr + R_pr, c_pr - R_pr, s_pr(3)]
X_c(k_0 + 5, :) = [c_fi + R_fi, c_fi - R_fi, s_fi(3)]
B_c = [k_0 + 1, k_0 + 2; k_0 + 3, k_0 + 4; k_0 + 4, k_0 + 5]
q_barra = [0, 0; 0, q_pr; q_pr, q_fi]
#show
#: Cilindro coloreado por la presión media p (la que no importa en J2); barras: el **eje** hidrostático, la recta del eje al **punto de prueba** (q = 407.04, afuera) y el **retorno** del punto de prueba al **punto final** (q = 251.35, sobre la superficie). Gira, acerca con la rueda y pasa el cursor por las barras:
#modelo3d(X_c, S_c, B_c, p_media, q_barra)

### 4b · Corte 2D: el plano desviador (mirando a lo largo del eje del cilindro)
#: Mirando el cilindro de punta se ve un **círculo** de radio √(2/3)·σ_y = 205.23 MPa. Las coordenadas del punto en ese plano son X = (σ₁ − σ₂)/√2 e Y = (σ₁ + σ₂ − 2σ₃)/√6. Prueba: (307.69, 125.62), a 332.35 del centro; final: (190.00, 77.57), a 205.23. **El retorno es radial**: los dos puntos y el centro están en una recta (125.62/307.69 = 77.57/190.00 = 0.408):
#hide
r_pt = [0, 0; 307.69, 125.62] 'centro del plano desviador y punto de prueba
r_fp = [190, 77.57; 190, 77.57] 'punto final sobre el círculo
#show
#fplot(arriba = sqrt(max(0, 205.23^2 - x^2)), abajo = -sqrt(max(0, 205.23^2 - x^2)), retorno = r_pt, final = r_fp, [-350 350])
#: **Curva 1D** (tracción simple con el mismo acero): elástica con E hasta 250 MPa y después con la pendiente tangente E·H/(E + H) = 1980 MPa (el endurecimiento se «ve» más blando porque parte del estiramiento sigue siendo elástico):
E_t = E_a*H_a/(E_a + H_a) 'módulo tangente elastoplástico en tracción simple [MPa]
#fplot(sigma = min(200000*x, 250 + 1980.198*(x - 0.00125)), [0 0.01])

## 5 · Lo mismo en Hekatan CAE
#: Hekatan CAE hace este retorno en cada punto de Gauss de sus hexaedros (plasticidad J2 con endurecimiento por tabla, verificada contra Abaqus en un elemento). Le paso la misma deformación (ε_xx = 0.002, γ_xy = 0.002), el mismo acero y la tabla σ_y = 250 + 2000·ε̄ₚ:
#tabla("magnitud","a mano:4","Hekatan CAE:4")({"σ_xx [MPa]", "σ_yy = σ_zz [MPa]", "τ_xy [MPa]", "Δγ = ε̄ₚ (×10⁴)", "q final [MPa]"}; {460.0015, 269.9993, 95.0011, 6.7465, 251.3493}; {460.0015, 269.9993, 95.0011, 6.7465, 251.3493})
#: Además CAE devuelve la **tangente consistente** (la que hace que Newton converja cuadrático): C = K·I⊗I + 2G·β·I_dev − 6G²·(1/(3G + H) − Δγ/q_pr)·n̂⊗n̂, con n̂ = s/|s|. Igual a 4 decimales: la hoja y el programa hacen **la misma cuenta**.
#: **Para recordar:** prueba elástica → ¿f > 0? → Δγ = f/(3G + H) → encoger el desviador. La presión nunca cambia en J2.
#: **Fuentes:** J. C. Simo y T. J. R. Hughes, *Computational Inelasticity*, Springer, 1998 (cap. 3, retorno radial). M. L. Wilkins, 1964. E. A. de Souza Neto, D. Perić y D. R. J. Owen, *Computational Methods for Plasticity*, Wiley, 2008 (cap. 7).
