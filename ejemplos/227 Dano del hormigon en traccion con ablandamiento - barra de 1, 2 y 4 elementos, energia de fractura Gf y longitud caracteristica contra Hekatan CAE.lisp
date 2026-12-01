# Daño del hormigón en tracción con ablandamiento - barra de 1, 2 y 4 elementos, σ = (1 − d)·E·ε, energía de fractura G_f y por qué la malla cambia el resultado (y cómo se arregla con la longitud característica), contra Hekatan CAE
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** El hormigón a tracción es elástico hasta f_t ≈ 3 MPa; después **no se rompe de golpe**: se abre una grieta y la tensión baja poco a poco (**ablandamiento**) hasta cero. Abrir esa grieta cuesta una energía por unidad de área, la **energía de fractura G_f** (≈ 0.1 N/mm), que es una propiedad del material.
#: **¿Qué quiero?** Escribir esa ley para un programa de elementos finitos, con una variable de **daño d** (0 = sano, 1 = roto): σ = (1 − d)·E·ε, y saber si el resultado depende de la malla.
#: **¿Qué exijo?** Que la energía que se gasta en romper la barra sea **G_f × área**, tenga la barra 1, 2 o 4 elementos.
#: **¿Qué sale?** Si la ley se escribe en deformaciones «a secas», **la malla manda** (más elementos = rotura más frágil, energía que tiende a cero). Se arregla escalando la rama de ablandamiento con el tamaño del elemento, la **longitud característica l_ch** (Bažant y Oh 1983, «crack band»).

## 1 · El objeto: una barra de hormigón estirada
#: Barra de 100 mm de largo y sección 120 × 120 mm, empotrada a la izquierda; a la derecha le impongo un alargamiento u. La divido en n elementos iguales; uno solo (el primero, un 0.1 % más angosto) se agrieta y los demás **se descargan**. Pasa el cursor:
#dibujo("Barra de hormigón con 4 elementos: el primero se agrieta (rojo), los otros se descargan", ud = mm, escala = 1:0.8, cotas = mm, alto = 60)
#  achurado([-12, 0, 0, -12], [-20, -20, 140, 140], "empotre")
#  rect(0, 0, 100, 120, "gruesa")
#  achurado(0, 0, 25, 120, "concreto")
#  achurado(25, 0, 75, 120, "concreto")
#  linea(25, 0, 25, 120, "fina")
#  linea(50, 0, 50, 120, "fina")
#  linea(75, 0, 75, 120, "fina")
#  polilinea([12, 10, 14, 11, 13, 12], [0, 25, 50, 75, 100, 120], "gruesa rojo")
#  flecha(102, 60, 130, 60, "rojo")
#  texto(124, 70, "u", 2.6, "c")
#  cota(0, -30, 25, -30, 0, "l_ch = L/n")
#  cota(0, -45, 100, -45, 0, "L = 100")
#  hover([12, 37, 62, 87], [60, 60, 60, 60], "elemento {#1:0}: {#2:0} (1 = se agrieta, 0 = se descarga elástico)", [1, 2, 3, 4], [1, 0, 0, 0])
#fin

## 2 · En símbolos

### 2a · La ley de un punto: elástico, pico y ablandamiento lineal
#: Hasta ε₀ = f_t/E es elástico. Después la tensión baja en línea recta hasta cero en ε_u: σ = f_t·(ε_u − ε)/(ε_u − ε₀). El daño es lo que le falta a la rigidez: d = 1 − σ/(E·ε):
d_e = Simplify{1 - f*(u_e - x)/((u_e - f/E)*E*x)} 'daño d(ε) en la rama de ablandamiento (x = ε, u_e = ε_u, f = f_t)
#: En el pico (x = f/E) da 0 y en x = ε_u da 1. **Energía por volumen** que absorbe el punto hasta romperse = área bajo la curva = f_t·ε_u/2:
g_v = Simplify{Area{E*x @ x = 0 : f/E} + Area{f*(u_e - x)/(u_e - f/E) @ x = f/E : u_e}} 'energía por unidad de volumen hasta d = 1
#: Toda esa energía se gasta en el elemento agrietado, que tiene un volumen A·l_ch. Exijo que sea G_f·A: **g·l_ch = G_f**, y despejo dónde termina el ablandamiento:
#: **ε_u = 2·G_f/(f_t·l_ch)**: con elementos más chicos el ablandamiento tiene que ser **más largo** (en deformación), para que la energía no cambie.

### 2b · La barra con n elementos
#: Al bajar la tensión de la barra a σ, el elemento agrietado (largo h = l_ch) está en la rama de ablandamiento, ε = ε_u − σ(ε_u − ε₀)/f_t, y los otros n − 1 (largo L − h) se descargan elásticos, ε = σ/E. El alargamiento total es la suma:
u_r = Simplify{s*(L - h)/E + h*(2*G/(f*h) - s*(2*G/(f*h) - f/E)/f)} 'u(σ) CON regularización: ε_u = 2G_f/(f_t·h)
#: **¡No queda h!** u = σ·L/E + (2G_f/f_t)·(1 − σ/f_t): la curva fuerza–alargamiento es **la misma con 1, 2 o 4 elementos**. Sin regularizar (ε_u fijo, calibrado para un elemento de 100 mm):
u_s = Simplify{s*(L - h)/E + h*(w - s*(w - f/E)/f)} 'u(σ) SIN regularización: ε_u = w fijo
#: Aquí h **sí** queda: la barra termina de romperse en u = h·ε_u, que es 4 veces menor con 4 elementos. Si h → 0 la energía tiende a cero: un absurdo físico. Y si la rama baja demasiado rápido, du/dσ cambia de signo (**snap-back**: la barra tendría que acortarse para seguir rompiéndose).

## 3 · Con números: f_t = 3 MPa, E = 30 000 MPa, G_f = 0.1 N/mm
E_c = 30000 'módulo del hormigón [MPa]
ft_c = 3 'resistencia a tracción f_t [MPa]
Gf_c = 0.1 'energía de fractura G_f [N/mm]
L_b = 100 'largo de la barra [mm]
e0_c = ft_c/E_c 'deformación en el pico ε₀
eu_1 = 2*Gf_c/(ft_c*L_b) 'ε_u para un elemento de 100 mm (la ley «de referencia»)
eu_4 = 2*Gf_c/(ft_c*25) 'ε_u regularizado para elementos de 25 mm (4 elementos)
#: **Con regularización**, a u = 0.03 mm (cualquier n):
s_r = (2*Gf_c/ft_c - 0.03)/(2*Gf_c/ft_c^2 - L_b/E_c) 'tensión de la barra en u = 0.03 mm, regularizada [MPa]
u_f = 2*Gf_c/ft_c 'alargamiento en que se rompe del todo (σ = 0), regularizado [mm]
#: **Sin regularización** (ε_u = 6.667·10⁻⁴ para todos):
s_2 = (50*eu_1 - 0.03)/(50*(eu_1 - e0_c)/ft_c - 50/E_c) 'σ en u = 0.03 mm con 2 elementos [MPa]
s_4 = (25*eu_1 - 0.015)/(25*(eu_1 - e0_c)/ft_c - 75/E_c) 'σ en u = 0.015 mm con 4 elementos [MPa]
W_1 = Gf_c*120*120 'energía para romper la barra = G_f·A [N·mm]
W_4 = 0.5*ft_c*eu_1*25*120*120 'energía sin regularizar con 4 elementos: la grieta gasta 4 veces menos [N·mm]
#: **Resultado:** regularizada, la barra pierde la mitad de su resistencia en u ≈ 0.03 mm y se rompe en **0.0667 mm** con 1, 2 o 4 elementos, gastando **1440 N·mm** = G_f·A. Sin regularizar se rompe en 0.0667, **0.0333** y **0.0167** mm y gasta 1440, ≈ 720 y ≈ 360 N·mm.

## 4 · Gráficas

### 4a · σ contra u según el tamaño del elemento (3D)
#: El objeto es la barra del dibujo 1. x = alargamiento u (mm), y = tamaño del elemento agrietado h (mm, de 25 a 100), z = tensión (MPa). Superficie 1 = **sin regularizar**: se hunde cuando h baja (rotura más frágil). Superficie 2 = **regularizada**: es la misma curva para todo h (una «loma» recta a lo largo de y). Gira y pasa el cursor:
#surf(sin_regularizar = max(0, min(300*x, (0.00066667*y - x)/(y*0.00056667/3 - (100 - y)/30000))), regularizada = max(0, min(300*x, (0.066667 - x)/0.018889)), [0 0.07], [25 100])

### 4b · Cortes 2D en h = 100, 50 y 25 mm, con Hekatan CAE
#: Líneas = a mano. Puntos = Hekatan CAE (barra de hexaedros con el hormigón dañable de CAE, alargamiento impuesto en 1600 pasos). Sin regularizar las tres curvas se separan:
#hide
c_s2 = [0, 0; 0.005, 1.4992; 0.01, 2.9964; 0.015, 2.3551; 0.02, 1.7138; 0.025, 1.0725; 0.03, 0.4312; 0.035, 0.003] 'u [mm], σ [MPa] de CAE sin regularizar, 2 elementos
c_s4 = [0, 0; 0.005, 1.4996; 0.01, 2.9936; 0.015, 0.7572; 0.02, 0.003] 'u [mm], σ [MPa] de CAE sin regularizar, 4 elementos
#show
#fplot(n1 = max(0, min(300*x, (0.066667 - x)/0.018889)), n2 = max(0, min(300*x, (0.033333 - x)/0.0077778)), n4 = max(0, min(300*x, (0.016667 - x)/0.0022222)), CAE_n2 = c_s2, CAE_n4 = c_s4, [0 0.07])
#: **Regularizada** (l_ch = tamaño de cada elemento): las tres mallas dan la misma curva; puntos = Hekatan CAE con 4 elementos:
#hide
c_r4 = [0, 0; 0.005, 1.4996; 0.01, 2.9965; 0.015, 2.7324; 0.02, 2.4682; 0.025, 2.204; 0.03, 1.9398; 0.035, 1.6756; 0.04, 1.4114; 0.045, 1.1472; 0.05, 0.883; 0.055, 0.6188; 0.06, 0.3546; 0.065, 0.0904; 0.07, 0.003] 'u [mm], σ [MPa] de CAE regularizada, 4 elementos
#show
#fplot(mano = max(0, min(300*x, (0.066667 - x)/0.018889)), CAE_n4 = c_r4, [0 0.07])

## 5 · Lo mismo en Hekatan CAE
#: **Modelo:** barra de 100 × 120 × 120 mm con n = 1, 2 y 4 hexaedros (8 puntos de Gauss), ν = 0, alargamiento impuesto a la derecha. Material: el hormigón con daño de Hekatan CAE, ley a tracción (0, 0) → (ε₀, 3 MPa) → (6.667·10⁻⁴, ≈ 0) definida para l_ref = 100 mm; con **regularización** cada elemento escala su rama por l_ref/l_ch (l_ch = la menor distancia entre sus nudos = L/n); **sin regularización**, l_ref = l_ch.
#tabla("caso","u de rotura a mano [mm]:4","u de rotura CAE [mm]:4","energía a mano [N·mm]:0","energía CAE [N·mm]:0","σ(u = 0.03) a mano:4","σ(u = 0.03) CAE:4")({"regularizada, n = 1", "regularizada, n = 2", "regularizada, n = 4", "sin regularizar, n = 2", "sin regularizar, n = 4"}; {0.0667, 0.0667, 0.0667, 0.0333, 0.0167}; {0.0662, 0.0661, 0.0661, 0.0331, 0.0166}; {1440, 1440, 1440, 720, 360}; {1440, 1440, 1440, 722, 363}; {1.9412, 1.9412, 1.9412, 0.4286, 0}; {1.9403, 1.9396, 1.9398, 0.4312, 0.003})
#: (u de rotura de CAE = cuando σ cae al 1 % de f_t; la diferencia de 0.05 % en σ es el 0.1 % de sección menos del primer elemento, que hace falta para que se agriete uno solo.)
#: **Lo que se lee:** con l_ch la curva y la energía **no dependen de la malla**; sin l_ch, cada vez que se refina la malla la barra se rompe antes y gasta menos energía. Por eso Hekatan CAE regulariza siempre el hormigón con la longitud característica de cada elemento.
#: **Fuentes:** Z. P. Bažant y B. H. Oh, *Crack band theory for fracture of concrete*, Matériaux et Constructions 16, 1983. A. Hillerborg, M. Modéer y P.-E. Petersson, 1976 (modelo de la grieta ficticia). CEB-FIP Model Code 2010 (valores de G_f).
