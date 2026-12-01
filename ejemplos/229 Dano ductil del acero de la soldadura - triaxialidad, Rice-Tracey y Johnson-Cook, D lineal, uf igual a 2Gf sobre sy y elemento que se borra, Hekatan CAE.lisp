# Daño dúctil del acero (el de la soldadura) - triaxialidad η, ε_D(η) de Rice-Tracey y Johnson-Cook, D lineal con el desplazamiento, u_f = 2G_f/σ_y y un elemento que se daña y se borra, contra Hekatan CAE
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** El acero no se rompe por llegar a una tensión: se rompe porque, al fluir, dentro se forman **huecos** que crecen y se unen. Cuánto puede fluir antes de que eso pase depende de **qué tan «estirado en todas direcciones»** está: la **triaxialidad** η = σ_m/q (tensión media sobre von Mises).
#: **¿Qué quiero?** La ley que usa Hekatan CAE (igual que Abaqus) para el metal de aporte de la soldadura: cuándo **empieza** el daño, cómo **crece** y cuándo el elemento **se borra** (la grieta).
#: **¿Qué exijo?** (1) Inicio: la deformación plástica acumulada, medida con la «regla» ε_D(η), llega a 1. (2) Evolución: la energía que se gasta después del inicio es G_f por unidad de área (no por volumen, para no depender de la malla, como en la hoja 227).
#: **¿Qué sale?** ω = ∫dε̄ₚ/ε_D(η) ≥ 1 → empieza; D = u_pl/u_f con u_pl = L·Δε̄ₚ → crece; σ = (1 − D)·σ̄ → ablanda; D = 1 → se borra.

## 1 · El objeto: un elemento de la garganta del cordón
#: El cordón de filete de la hoja 218 mallado con hexaedros; seguimos **un** elemento de la garganta, de lado L = 1 mm, estirado en tracción simple. Pasa el cursor:
#dibujo("Cordón de filete: el elemento de la garganta (rojo) se daña y se borra; la grieta sigue la garganta", ud = mm, escala = 1:0.6, alto = 70)
#  achurado(-30, -10, 70, 10, "acero")
#  achurado(-5, 0, 10, 40, "acero")
#  poligono(5, 0, 25, 0, 5, 20, "gruesa")
#  linea(5, 0, 15, 10, "trazos")
#  rect(8.5, 4, 4, 4, "gruesa rojo")
#  linea(5, 5, 10, 0, "fina")
#  linea(5, 10, 15, 0, "fina")
#  linea(5, 15, 20, 0, "fina")
#  flecha(0, 46, 0, 60, "rojo")
#  texto(6, 56, "P", 2.6, "c")
#  texto(30, 14, "garganta", 2.4, "c")
#  hover([10.5], [6], "elemento seguido: L = 1 mm, tracción simple (η = 1/3); se borra cuando D = 1 · (x = {#1:1}, y = {#2:1} mm)", [10.5], [6])
#  hover([15], [10], "cara del cordón: la grieta llega aquí borrando elementos de la garganta · (x = {#1:1}, y = {#2:1} mm)", [15], [10])
#fin

## 2 · En símbolos

### 2a · La triaxialidad η = σ_m/q de los estados típicos
#: Tracción simple (σ, 0, 0): σ_m = σ/3, q = σ:
h_1 = Simplify{(s/3)/s} 'η de la tracción simple
#: Tracción biaxial igual (σ, σ, 0): σ_m = 2σ/3 y q = σ (el desviador es (σ/3, σ/3, −2σ/3)):
h_2 = Simplify{(2*s/3)^2/(3/2*(2*(s/3)^2 + (2*s/3)^2))} 'η² de la tracción biaxial igual: 4/9, o sea η = 2/3
#: Corte puro: σ_m = 0 → η = 0. Compresión simple: η = −1/3. En una entalla o en la raíz del cordón η pasa de 1/3: es donde el acero aguanta **menos** deformación.

### 2b · El inicio: ε_D(η)
#: **Rice y Tracey (1969):** un hueco esférico en un material que fluye crece como exp(1.5·η). Si se rompe cuando el hueco llega a un tamaño fijo, la deformación de inicio es ε_D = ε_D0·exp(−c·(η − 1/3)), con ε_D0 la de tracción simple y c = 1.5. **Johnson y Cook (1985)** escribieron ε_D = D₁ + D₂·exp(D₃·η) (más términos de velocidad y temperatura): Rice-Tracey es Johnson-Cook con D₁ = 0, D₂ = ε_D0·e^(c/3) y D₃ = −c. Comprobación con los exponentes (los dos tienen el mismo factor ε_D0):
j_c = Simplify{(c/3 - c*h) - (-c*(h - 1/3))} 'exponente de Johnson-Cook menos el de Rice-Tracey: debe dar 0
#: **Bao y Wierzbicki (2004)**, con 11 ensayos de aluminio 2024-T351, mostraron que la curva real **no es monótona**: tiene un **valle** cerca del corte (η ≈ 0, falla por corte de los huecos aplastados), sube un poco hacia η ≈ 0.4 y vuelve a bajar en tracción alta; en compresión (η < −1/3) no hay fractura. Los coeficientes de su ajuste: verificar en el artículo (Int. J. Mech. Sci. 46, 2004). Hekatan CAE acepta cualquier tabla ε_D(η), como Abaqus; la soldadura usa Rice-Tracey calibrada.
#: El indicador de inicio acumula el uso de la «regla»: ω = Σ Δε̄ₚ/ε_D(η). Con η constante es solo **ω = ε̄ₚ/ε_D(η)**.

### 2c · La evolución: D lineal con el desplazamiento plástico
#: Después del inicio el daño se concentra en una banda del ancho del elemento, así que se mide un **desplazamiento** u_pl = L·(ε̄ₚ − ε̄ₚ,inicio) y D = u_pl/u_f. La tensión es σ = (1 − D)·σ̄ (σ̄ = la del acero sin daño). Con σ̄ = σ_y constante, la energía gastada después del inicio es el área del triángulo:
G_d = Simplify{Area{y*(1 - u/w) @ u = 0 : w}} 'energía por unidad de área después del inicio (y = σ_y, w = u_f)
#: G_f = σ_y·u_f/2, o sea **u_f = 2G_f/σ_y**: dar u_f o dar G_f es lo mismo (Abaqus: «DISPLACEMENT, LINEAR» o «ENERGY, LINEAR»).
#: **Borrado:** cuando D llega a 1 en todos los puntos de integración del elemento, el elemento se **quita** de la malla (deja de aportar rigidez y fuerza): así avanza la grieta.

## 3 · Con números: el aporte E70T-4 de la soldadura
E_w = 185500 'módulo del metal de aporte [MPa]
sy_w = 354 'fluencia del aporte (aquí plástico perfecto) [MPa]
eD0 = 0.06 'ε_D en tracción simple (calibrado con el ensayo de soldadura C1-1)
c_RT = 1.5 'exponente de Rice-Tracey
uf_w = 0.05 'desplazamiento de rotura después del inicio [mm]
L_e = 1 'tamaño del elemento [mm]
eD_t = eD0*exp(-c_RT*(1/3 - 1/3)) 'ε_D en tracción simple (η = 1/3)
eD_c = eD0*exp(-c_RT*(0 - 1/3)) 'ε_D en corte puro (η = 0): aguanta más
eD_b = eD0*exp(-c_RT*(2/3 - 1/3)) 'ε_D en tracción biaxial (η = 2/3): aguanta menos
Gf_w = sy_w*uf_w/2 'energía de fractura equivalente G_f [N/mm]
ep_r = eD_t + uf_w/L_e 'ε̄ₚ en que el elemento se borra (D = 1)
D_8 = (0.08 - eD_t)*L_e/uf_w 'daño cuando ε̄ₚ = 0.08
s_8 = (1 - D_8)*sy_w 'tensión cuando ε̄ₚ = 0.08 [MPa]
ep_h = eD_t + uf_w/0.5 'ε̄ₚ de borrado con elementos de 0.5 mm: más deformación, el mismo u_f
#: **Resultado:** en tracción simple el daño empieza en ε̄ₚ = **0.06** y el elemento se borra en **0.11**; a ε̄ₚ = 0.08 queda D = **0.40** y σ = **212.4 MPa**. En corte haría falta 0.099 para empezar; en tracción biaxial, solo 0.036. Con elementos de 0.5 mm el borrado llega a ε̄ₚ = 0.16 (la grieta abre **el mismo** u_f = 0.05 mm).

## 4 · Gráficas

### 4a · σ según ε̄ₚ y η (3D)
#: El objeto es el elemento de la garganta del dibujo 1. x = deformación plástica acumulada ε̄ₚ (0 a 0.2), y = triaxialidad η (0 a 1), z = tensión que le queda (MPa). La meseta es σ_y; el **borde** donde empieza a caer es ε_D(η) (se acerca al origen cuando η crece) y la rampa termina en ε_D + u_f/L. Gira y pasa el cursor:
#surf(354*(1 - max(0, min(1, (x - 0.06*exp(-1.5*(y - 1/3)))/0.05))), [0 0.2], [0 1])

### 4b · Cortes 2D
#: **La regla de inicio** ε_D(η) (Rice-Tracey, c = 1.5) de η = −1/3 a 1:
#fplot(epsilon_D = 0.06*exp(-1.5*(x - 1/3)), [-0.3333 1])
#: **Corte en η = 1/3** (tracción simple): σ contra ε̄ₚ, a mano (línea) y Hekatan CAE (puntos). Pasa el cursor:
#hide
c_dd = [0.02, 354; 0.06, 353.9292; 0.07, 283.1292; 0.08, 212.3292; 0.09, 141.5292; 0.1, 70.7292; 0.105, 35.3292; 0.11, 0] 'ε̄ₚ, σ [MPa] de Hekatan CAE (1 punto de Gauss, tracción simple)
#show
#fplot(mano = 354*(1 - max(0, min(1, (x - 0.06)/0.05))), CAE = c_dd, [0 0.13])

## 5 · Lo mismo en Hekatan CAE
#: Hekatan CAE tiene el daño dúctil de Abaqus/Standard (inicio por ε_D(η) tabulado, evolución lineal en desplazamiento o en energía, borrado con D = 1), verificado contra Abaqus 2017 corriendo en cubos y cajas de un elemento. Le paso un punto de Gauss en tracción simple (los lados libres), E = 185 500, σ_y = 354 plástico perfecto, la tabla de Rice-Tracey y u_f = 0.05 mm con L = 1 mm, en 12 000 pasos:
#tabla("magnitud","a mano:4","Hekatan CAE:4")({"ε̄ₚ de inicio (ω = 1)", "D con ε̄ₚ = 0.08", "σ con ε̄ₚ = 0.08 [MPa]", "ε̄ₚ de borrado (D = 1)", "ε_D(η = 0), corte", "ε_D(η = 2/3)"}; {0.06, 0.4, 212.4, 0.11, 0.0989, 0.0364}; {0.06, 0.4002, 212.3292, 0.11, 0.0989, 0.0364})
#: (la diferencia de 2·10⁻⁴ en D es el paso en que ω cruza 1: Abaqus, y CAE con él, cuentan ese paso entero como posterior al inicio). Con «ENERGY, LINEAR» y G_f = 8.85 N/mm CAE da **exactamente la misma curva**: u_f = 2G_f/σ_y = 0.05 mm.
#: **En la soldadura** (cordón en sólidos, nivel e de la hoja 218) es esta misma cuenta en cada punto de Gauss del cordón; la grieta es la fila de elementos de la garganta que llegan a D = 1 y se borran.
#: **Para recordar:** η decide **cuándo** empieza (ε_D(η)), u_f (o G_f) decide **cuánto tarda** en romperse, y L hace que no dependa de la malla.
#: **Fuentes:** J. R. Rice y D. M. Tracey, J. Mech. Phys. Solids 17, 1969. G. R. Johnson y W. H. Cook, Eng. Fract. Mech. 21, 1985. Y. Bao y T. Wierzbicki, Int. J. Mech. Sci. 46, 2004. Abaqus Analysis User's Guide, «Damage initiation for ductile metals» y «Damage evolution and element removal».
