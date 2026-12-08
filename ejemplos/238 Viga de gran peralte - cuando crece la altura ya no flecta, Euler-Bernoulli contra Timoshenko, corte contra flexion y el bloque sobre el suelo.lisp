# Viga de gran peralte: cuando crece la altura «ya no flecta» - Euler-Bernoulli contra Timoshenko, corte contra flexión y el bloque sobre el suelo
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** Una viga se deforma por dos cosas: la **flexión** (las secciones giran, una fibra se estira y la otra se acorta) y el **corte** (las secciones se deslizan unas sobre otras, como un mazo de cartas). Euler-Bernoulli solo cuenta la flexión; Timoshenko suma el corte.
#: **¿Qué quiero?** Ver con letras **cuánto pesa cada parte** según la altura h y el largo L, y por qué una viga muy alta «ya no flecta»: se comporta como un **bloque**.
#: **¿Qué exijo?** Misma viga, misma carga, mismo material; κ = 5/6 (sección rectangular) y G = E/(2(1 + ν)).
#: **¿Qué sale?** La razón δ_s/δ_b (corte entre flexión) = c·(h/L)², una sola fórmula para cualquier viga rectangular. **¿Para qué?** Es el punto de partida del caso «bloque sobre el suelo» de la serie Barra (línea vertical contra horizontal).

## 1 · El objeto: un voladizo de largo L, altura h y fondo t, con la carga P en la punta
#: Pasa el cursor por la viga: arriba la deformada de **flexión** (la curva de Euler-Bernoulli), abajo la de **corte** (las secciones bajan sin girar, una recta).
#dibujo("Voladizo L × h con la carga P en la punta: deformada por flexión (curva) y por corte (recta)", ud = mm, escala = auto, cotas = mm, alto = 90)
#  achurado(-40, -80, 40, 260, "concreto")
#  linea(0, -80, 0, 180, "gruesa")
#  rect(0, 0, 400, 100, "gruesa")
#  achurado(0, 0, 400, 100, "acero")
#  polilinea([0, 100, 200, 300, 400], [50, 44.8, 31.3, 12, -10], "rojo")
#  polilinea([0, 400], [50, 20], "azul")
#  flecha(400, 170, 400, 102, "rojo")
#  texto(425, 160, "P", 2.6, "c")
#  texto(250, 75, "flexión (curva)", 2.2, "c")
#  texto(250, 22, "corte (recta)", 2.2, "c")
#  cota(0, -60, 400, -60, 0, "L = 400")
#  cota(450, 0, 450, 100, 0, "h = 100")
#  hover([400, 400], [-10, 20], "punta: {#1:0} mm · desplazamiento dibujado {#2:0} (exagerado)", [400, 400], [-10, 20])
#fin

## 2 · En símbolos: la flecha de flexión y la de corte
#: Inercia I = t·h³/12, área A = t·h. **Euler-Bernoulli** (voladizo con P en la punta):
d_flex = Simplify{P*L^3/(3*E*(t*h^3/12))} @@(δ_b = PL³/(3EI) = 4PL³/(E·t·h³))
#: **Corte** (Timoshenko): la sección baja γ·L con γ = V/(κGA), κ = 5/6 y G = E/(2(1 + ν)):
d_corte = Simplify{P*L/((5/6)*(E/(2*(1 + nu)))*t*h)} @@(δ_s = PL/(κGA) = 12(1 + ν)PL/(5E·t·h))
#: **Timoshenko** = las dos juntas: δ = δ_b + δ_s.
d_tim = Simplify{P*L^3/(3*E*(t*h^3/12)) + P*L/((5/6)*(E/(2*(1 + nu)))*t*h)} @@(δ = δ_b + δ_s)
#: **La razón**: se van P, E y t; solo queda la **forma** h/L y ν:
r_vol = Simplify{(P*L/((5/6)*(E/(2*(1 + nu)))*t*h))/(P*L^3/(3*E*(t*h^3/12)))} @@(δ_s/δ_b = 3(1 + ν)/5·(h/L)²  (voladizo))
#: **Viga simplemente apoyada** con P al centro: δ_b = PL³/(48EI), δ_s = PL/(4κGA):
r_sim = Simplify{(P*L/(4*(5/6)*(E/(2*(1 + nu)))*t*h))/(P*L^3/(48*E*(t*h^3/12)))} @@(δ_s/δ_b = 12(1 + ν)/5·(h/L)²  (simplemente apoyada))
#: **Lo que dice la fórmula:** la flexión cae como **1/h³** y el corte solo como **1/h**. Al subir h, la flexión se apaga mucho más rápido: lo que queda es corte. Por eso una viga muy alta «ya no flecta»: casi no gira, solo se desliza un poco como un bloque.

## 3 · ¿Desde qué altura manda el corte?
#: Con ν = 0.3 la razón es c·(h/L)² con c = 0.78 (voladizo) o c = 3.12 (apoyada). El corte iguala a la flexión cuando c·(h/L)² = 1:
nu_n = 0.3 'coeficiente de Poisson del acero
c_vol = 3*(1 + nu_n)/5 'coeficiente del voladizo
c_sim = 12*(1 + nu_n)/5 'coeficiente de la viga apoyada
x_vol = sqrt(1/c_vol) 'h/L en que corte = flexión (voladizo)
x_sim = sqrt(1/c_sim) 'h/L en que corte = flexión (apoyada)
q_vol = c_vol*0.25^2 'razón en h/L = 1/4 (voladizo)
q_sim = c_sim*0.25^2 'razón en h/L = 1/4 (apoyada)
#: **Lectura honesta:** en h/L = 1/4 (el límite de «viga de gran peralte» del ACI 318, luz ≤ 4h) el corte ya suma **5 %** (voladizo) o **20 %** (apoyada): no se puede despreciar. Que el corte **pese más** que la flexión pide h/L ≈ 0.57 (apoyada) o 1.13 (voladizo). Y desde h/L ≈ 1/4 la hipótesis de secciones planas tampoco vale (las tensiones dejan de ser lineales): para esas piezas se usa la **membrana** (elementos de área, hoja 223) en vez de la línea.

## 4 · Con números: el bloque de la serie Barra
#: El bloque del caso 2f-b: largo L = 0.4 m, altura h = 0.1 m, fondo t = 0.1 m, acero E = 200 GPa, ν = 0.3, ρ = 5000 kg/m³ → m = 20 kg y W = 196.2 N. Es justo **h/L = 1/4**. Como voladizo con P = W en la punta:
L_v = 0.4 'largo [m]
h_v = 0.1 'altura [m]
t_v = 0.1 'fondo [m]
E_v = 2e11 'módulo de elasticidad [Pa]
P_v = 5000*L_v*h_v*t_v*9.81 'peso del bloque usado como carga [N]
I_v = t_v*h_v^3/12 'inercia [m⁴]
G_v = E_v/(2*(1 + nu_n)) 'módulo de corte [Pa]
kGA = 5/6*G_v*t_v*h_v 'rigidez a corte κGA [N]
db_v = P_v*L_v^3/(3*E_v*I_v)*1e6 'flecha por flexión [μm]
ds_v = P_v*L_v/kGA*1e6 'flecha por corte [μm]
dt_v = db_v + ds_v 'flecha de Timoshenko [μm]
rz_v = ds_v/db_v 'razón corte/flexión: debe dar 0.78·(1/4)² = 0.04875
#: **2.5 micras**: el bloque prácticamente no flecta. Y el corte ya es el 4.6 % del total.
#: **Lo que esto explicó en la prueba de contacto** (caso 2, 4 elementos de línea de Le = 0.1 m): cada elemento tiene rigidez a corte κGA/Le y a flexión 12EI/Le³:
kc_e = kGA/0.1 'rigidez a corte de un elemento [N/m]
kb_e = 12*E_v*I_v/0.1^3 'rigidez a flexión de un elemento [N/m]
#: κGA/Le = 6.4·10⁹ N/m ≈ la penalidad de contacto k_n = 10¹⁰: el contacto se «hundía» y repartía el peso 26.9/45.9/50.6 N en vez de 24.5/49.05 N. Con k_n = 10¹² ≫ κGA/Le salió igual que Abaqus. **Regla:** en una viga peraltada, la penalidad del contacto se mide contra la rigidez a **corte**, no contra la de flexión.

## 5 · Gráficas

### 5a · La razón corte/flexión contra h/L (2D)
#: x = h/L. La recta horizontal es «corte = flexión»; la vertical, el límite ACI h/L = 1/4. Pasa el cursor:
#hide
aci = [0.25, 0; 0.25, 4] 'línea vertical h/L = 1/4
uno = [0, 1; 1.2, 1] 'línea corte = flexión
aci1 = [0.25, 0; 0.25, 1] 'línea h/L = 1/4 hasta φ = 1
#show
#fplot(voladizo = 0.78*x^2, apoyada = 3.12*x^2, ACI = aci, igual = uno, [0 1.2])
#: **Lectura:** crece con el **cuadrado** de h/L. La apoyada llega antes a 1 (h/L = 0.57) porque su luz de corte es L/2.

### 5b · Parte de la flecha que es corte, φ = δ_s/(δ_b + δ_s) (2D)
#fplot(voladizo = 0.78*x^2/(1 + 0.78*x^2), apoyada = 3.12*x^2/(1 + 3.12*x^2), ACI = aci1, [0 2])
#: Para h/L ≥ 1 casi toda la flecha es corte: el «voladizo» ya es un **bloque** que se desliza, no una viga que se curva.

### 5c · La flecha del bloque al subir la altura (L = 0.4 m, P = 196.2 N), en micras (2D)
#: x = h [m]. Euler-Bernoulli cae como 1/h³; Timoshenko se queda arriba por el corte (1/h):
#fplot(EulerBernoulli = 0.0025113/x^3, Timoshenko = 0.0025113/x^3 + 0.012243/x, soloCorte = 0.012243/x, [0.1 0.8])

### 5d · El objeto en 3D: la viga con su espesor, color = flecha (Timoshenko) (3D)
#: El voladizo L = 0.4 m, h = 0.1 m, fondo 0.1 m (el bloque de la serie) con P = W = 196.2 N en la punta. Color = flecha w(x) = P·x²(3L − x)/(6EI) + P·x/(κGA) en micras: 0 en el empotramiento, 2.63 μm en la punta. Arrastra para girar y pasa el cursor:
#hide
X_3 = [0, 0, -0.05; 0, 0, 0; 0, 0, 0.05; 0, 0.1, -0.05; 0, 0.1, 0; 0, 0.1, 0.05; 0.05, 0, -0.05; 0.05, 0, 0; 0.05, 0, 0.05; 0.05, 0.1, -0.05; 0.05, 0.1, 0; 0.05, 0.1, 0.05; 0.1, 0, -0.05; 0.1, 0, 0; 0.1, 0, 0.05; 0.1, 0.1, -0.05; 0.1, 0.1, 0; 0.1, 0.1, 0.05; 0.15, 0, -0.05; 0.15, 0, 0; 0.15, 0, 0.05; 0.15, 0.1, -0.05; 0.15, 0.1, 0; 0.15, 0.1, 0.05; 0.2, 0, -0.05; 0.2, 0, 0; 0.2, 0, 0.05; 0.2, 0.1, -0.05; 0.2, 0.1, 0; 0.2, 0.1, 0.05; 0.25, 0, -0.05; 0.25, 0, 0; 0.25, 0, 0.05; 0.25, 0.1, -0.05; 0.25, 0.1, 0; 0.25, 0.1, 0.05; 0.3, 0, -0.05; 0.3, 0, 0; 0.3, 0, 0.05; 0.3, 0.1, -0.05; 0.3, 0.1, 0; 0.3, 0.1, 0.05; 0.35, 0, -0.05; 0.35, 0, 0; 0.35, 0, 0.05; 0.35, 0.1, -0.05; 0.35, 0.1, 0; 0.35, 0.1, 0.05; 0.4, 0, -0.05; 0.4, 0, 0; 0.4, 0, 0.05; 0.4, 0.1, -0.05; 0.4, 0.1, 0; 0.4, 0.1, 0.05] 'nudos de la viga (x, y = fondo, z = altura) [m]
S_3 = [1, 7, 8, 2; 2, 8, 9, 3; 7, 13, 14, 8; 8, 14, 15, 9; 13, 19, 20, 14; 14, 20, 21, 15; 19, 25, 26, 20; 20, 26, 27, 21; 25, 31, 32, 26; 26, 32, 33, 27; 31, 37, 38, 32; 32, 38, 39, 33; 37, 43, 44, 38; 38, 44, 45, 39; 43, 49, 50, 44; 44, 50, 51, 45; 4, 10, 11, 5; 5, 11, 12, 6; 10, 16, 17, 11; 11, 17, 18, 12; 16, 22, 23, 17; 17, 23, 24, 18; 22, 28, 29, 23; 23, 29, 30, 24; 28, 34, 35, 29; 29, 35, 36, 30; 34, 40, 41, 35; 35, 41, 42, 36; 40, 46, 47, 41; 41, 47, 48, 42; 46, 52, 53, 47; 47, 53, 54, 48; 1, 7, 10, 4; 7, 13, 16, 10; 13, 19, 22, 16; 19, 25, 28, 22; 25, 31, 34, 28; 31, 37, 40, 34; 37, 43, 46, 40; 43, 49, 52, 46; 3, 9, 12, 6; 9, 15, 18, 12; 15, 21, 24, 18; 21, 27, 30, 24; 27, 33, 36, 30; 33, 39, 42, 36; 39, 45, 48, 42; 45, 51, 54, 48; 1, 4, 5, 2; 2, 5, 6, 3; 49, 52, 53, 50; 50, 53, 54, 51] 'caras exteriores (Q4)
B_3 = [1, 2] 'una arista (el visor pide barras)
w_3 = [0; 0; 0; 0; 0; 0; 0.0717; 0.0717; 0.0717; 0.0717; 0.0717; 0.0717; 0.2464; 0.2464; 0.2464; 0.2464; 0.2464; 0.2464; 0.5094; 0.5094; 0.5094; 0.5094; 0.5094; 0.5094; 0.846; 0.846; 0.846; 0.846; 0.846; 0.846; 1.2415; 1.2415; 1.2415; 1.2415; 1.2415; 1.2415; 1.681; 1.681; 1.681; 1.681; 1.681; 1.681; 2.1501; 2.1501; 2.1501; 2.1501; 2.1501; 2.1501; 2.6338; 2.6338; 2.6338; 2.6338; 2.6338; 2.6338] 'flecha de Timoshenko en cada nudo [μm]
q_3 = [0, 0]
#show
#modelo3d(X_3, S_3, B_3, w_3, q_3)

### 5e · Corte longitudinal 2D: tensión de flexión σ_x en la viga (2D)
#: Corte por el plano x–z (y = mitad del fondo). σ_x = M(x)·z/I con M = −P(L − x): tracción arriba, compresión abajo, máxima en el empotramiento (0.47 MPa). x = posición [m], y = altura z desde el eje [m]; pasa el cursor:
#map(23.544*(0.4 - x)*y, [0 0.4], [-0.05 0.05])
#: (Con el corte el reparto real no es lineal en una viga peraltada: por eso la hoja 223 usa membranas.)

## 6 · Para recordar
#: δ_s/δ_b = c·(h/L)², con c = 3(1 + ν)/5 en voladizo y 12(1 + ν)/5 en viga apoyada. A medida que **h crece**, la flexión (1/h³) desaparece y queda el corte (1/h): la viga se vuelve **bloque**. En h/L = 1/4 el corte ya suma 5-20 % y las secciones dejan de ser planas → elementos de **área** (membrana) o, al menos, Timoshenko. El siguiente paso de la serie: ese bloque apoyado en el suelo con contacto (hoja 239: contacto entre dos membranas).
#: **Fuentes:** S. P. Timoshenko y J. M. Gere, *Mechanics of Materials*; G. R. Cowper, *The shear coefficient in Timoshenko's beam theory*, J. Appl. Mech. 33 (1966) 335-340; ACI 318-19 §9.9 (vigas de gran altura).
