# Envolvente biaxial del hormigón - los ensayos de Kupfer contra Drucker-Prager y el criterio de Lubliner que usa Hekatan CAE: por qué apretado en dos direcciones resiste más
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** Un cilindro de hormigón aplastado en una sola dirección rompe en f_c. Pero en una losa, un muro o un nudo el hormigón está apretado (o estirado) en **dos** direcciones a la vez.
#: **¿Qué quiero?** La **envolvente de falla**: para cada combinación (σ₁, σ₂), ¿rompe o no? Y saber si el criterio que usa Hekatan CAE la reproduce.
#: **¿Qué exijo?** Que el criterio pase por los ensayos: los de **Kupfer, Hilsdorf y Rüsch (1969)** en placas de 200 × 200 × 50 mm cargadas con «cepillos» (para no confinar con el rozamiento), resumidos por **Kupfer y Gerstle (1973)** en una fórmula.
#: **¿Qué sale?** Apretado igual en dos direcciones resiste **≈ 1.16 f_c**; con σ₁/σ₂ ≈ 0.5, **≈ 1.25–1.28 f_c**; y una pequeña tracción en una dirección **baja mucho** la resistencia en la otra.

## 1 · El objeto: la placa de Kupfer cargada en dos direcciones
#: Placa de hormigón con compresión σ₂ (vertical) y σ₁ = α·σ₂ (horizontal), sin nada en la tercera dirección (tensión plana). Pasa el cursor por las flechas:
#dibujo("Placa de hormigón con carga biaxial: σ₂ vertical y σ₁ = α·σ₂ horizontal (cepillos de acero)", ud = mm, escala = auto, cotas = mm, alto = 70)
#  rect(0, 0, 200, 200, "gruesa")
#  achurado(0, 0, 200, 200, "concreto")
#  flecha(100, 290, 100, 210, "rojo")
#  flecha(100, -90, 100, -10, "rojo")
#  flecha(-90, 100, -10, 100, "azul")
#  flecha(290, 100, 210, 100, "azul")
#  texto(118, 270, "σ₂", 2.6, "c")
#  texto(-70, 118, "σ₁ = α·σ₂", 2.4, "c")
#  linea(20, 200, 20, 230, "fina")
#  linea(60, 200, 60, 230, "fina")
#  linea(140, 200, 140, 230, "fina")
#  linea(180, 200, 180, 230, "fina")
#  cota(0, -120, 200, -120, 0, "200 mm")
#  hover([100], [250], "σ₂: compresión principal (la mayor)", [100], [250])
#  hover([-50], [100], "σ₁ = α·σ₂ con α de 0 (uniaxial) a 1 (biaxial igual)", [-50], [100])
#  hover([60], [215], "cepillos: barritas de acero que cargan sin rozamiento lateral", [60], [215])
#fin

## 2 · En símbolos

### 2a · Kupfer y Gerstle (1973): la fórmula de los ensayos
#: En compresión-compresión, con α = σ₁/σ₂: (σ₁/f_c + σ₂/f_c)² + σ₂/f_c + 3.65·σ₁/f_c = 0. Reemplazando σ₁ = α·σ₂ y dividiendo por σ₂ ≠ 0 queda σ₂/f_c = −(1 + 3.65α)/(1 + α)²:
k_c = Simplify{((1 + a)*s)^2 + s + 3.65*a*s} 'la ecuación de Kupfer con σ₁ = α·σ₂ (s = σ₂/f_c)
k_s = Simplify{((1 + a)*(-(1 + 3.65*a)/(1 + a)^2))^2 + (-(1 + 3.65*a)/(1 + a)^2) + 3.65*a*(-(1 + 3.65*a)/(1 + a)^2)} 'comprobación: con s = −(1 + 3.65α)/(1 + α)² debe dar 0
#: Para α = 1 sale σ₂ = −4.65/4 = −**1.1625·f_c**. El máximo está cerca de α = 0.5: −2.825/2.25 = −**1.2556·f_c**.

### 2b · Drucker-Prager: un cono en el espacio de tensiones
#: El criterio más simple que «sabe» que la presión ayuda: √J₂ = A − B·I₁ (I₁ = σ₁ + σ₂ + σ₃, J₂ = el de von Mises/3). Se ajustan A y B con dos ensayos: uniaxial (I₁ = −f_c, √J₂ = f_c/√3) y biaxial igual (I₁ = −2f_b, √J₂ = f_b/√3):
A_B = Simplify{inv([1, -f; 1, -2*g])*[f/sqrt(3); g/sqrt(3)]} 'A y B de Drucker-Prager con f = f_c y g = f_b (biaxial)
#: Con α: I₁ = −(1 + α)·s, √J₂ = s·√(1 − α + α²)/√3, y la resistencia es s = A/(√(1 − α + α²)/√3 + B·(1 + α)).

### 2c · Lubliner (el CDP de Abaqus, el que usa Hekatan CAE)
#: F = [q − 3α_L·p + β·⟨σ_max⟩ − γ·⟨−σ_max⟩]/(1 − α_L) − f_c, con p = −I₁/3, q = von Mises y α_L = (f_b/f_c − 1)/(2f_b/f_c − 1). En compresión-compresión con tensión plana σ_max = σ₃ = 0 y **los términos β y γ desaparecen**: F = (q − 3α_L·p)/(1 − α_L) − f_c es **lineal en q y p**, o sea **un Drucker-Prager**. Despejando s:
s_L = Simplify{(1 - l)/(sqrt(1 - a + a^2) - l*(1 + a))} 'σ₂/f_c de Lubliner en compresión-compresión (l = α_L)
#: En **tracción-compresión** (σ₁ > 0) aparece β·σ₁ con β = (f_c/f_t)·(1 − α_L) − (1 + α_L) ≈ 7.67 para f_c/f_t = 10: una tracción chiquita **resta mucho**.

## 3 · Con números: f_c = 30 MPa, f_t = 3 MPa, f_b/f_c = 1.16
fb_r = 1.16 'f_b/f_c: biaxial igual / uniaxial (valor por defecto de Abaqus y de CAE)
aL_n = (fb_r - 1)/(2*fb_r - 1) 'α_L de Lubliner
bL_n = 10*(1 - aL_n) - (1 + aL_n) 'β de Lubliner con f_c/f_t = 10
AB_n = inv([1, -1; 1, -2*fb_r])*[1/sqrt(3); fb_r/sqrt(3)] 'A/f_c y B de Drucker-Prager
k_05 = (1 + 3.65*0.5)/(1 + 0.5)^2 'Kupfer en α = 0.5 (×f_c)
k_10 = (1 + 3.65)/4 'Kupfer en α = 1 (×f_c)
L_05 = (1 - aL_n)/(sqrt(0.75) - aL_n*1.5) 'Lubliner (= Drucker-Prager) en α = 0.5 (×f_c)
L_10 = (1 - aL_n)/(1 - 2*aL_n) 'Lubliner en α = 1 (×f_c): 1.16 por construcción
t_05 = (1 - aL_n)/(sqrt(0.05^2 + 0.05 + 1) - aL_n*(1 - 0.05) + bL_n*0.05) 'Lubliner con σ₁ = +0.05·|σ₂| (tracción): |σ₂|/f_c
#: **Resultado:** con α = 0.5 Kupfer da **1.2556·f_c** y Lubliner **1.2844·f_c** (+2.3 %); en α = 1 los dos dan **≈ 1.16** (Lubliner por construcción). Con solo 5 % de tracción en la otra dirección, la compresión que aguanta baja a **0.68·f_c**.

## 4 · Gráficas

### 4a · La función de falla de Lubliner como superficie (3D)
#: El objeto de la gráfica es el estado de la placa del dibujo 1 como un punto (σ₁, σ₂) en unidades de f_c (x = σ₁, y = σ₂, de −1.5 a 0.3). Superficie 1 = la «carga equivalente» de Lubliner F/f_c + 1; superficie 2 = el plano 1. **Donde se cortan está la envolvente**: debajo del plano no rompe. Fíjate en la arista de las esquinas de tracción (el término β·⟨σ_max⟩). Gira y pasa el cursor:
#surf(Lubliner = (sqrt(x^2 - x*y + y^2) + 0.121212*(x + y) + 7.666667*max(0, max(x, y)))/0.878788, falla = 1, [-1.5 0.3], [-1.5 0.3])

### 4b · Corte 2D: la envolvente en el plano σ₁–σ₂, Kupfer contra Lubliner
#: Primer cuadrante de compresión (los dos ejes negativos). Puntos de α = 0 a 1 y su simétrico; en compresión-compresión Drucker-Prager ajustado a f_c y 1.16·f_c **es la misma curva** que Lubliner. Pasa el cursor:
#hide
K_up = [0, -1; -0.1128, -1.1281; -0.2403, -1.2014; -0.3719, -1.2396; -0.502, -1.2551; -0.6278, -1.2556; -0.7477, -1.2461; -0.8611, -1.2301; -0.9679, -1.2099; -1.0683, -1.187; -1.1625, -1.1625; -1.187, -1.0683; -1.2099, -0.9679; -1.2301, -0.8611; -1.2461, -0.7477; -1.2556, -0.6278; -1.2551, -0.502; -1.2396, -0.3719; -1.2014, -0.2403; -1.1281, -0.1128; -1, 0] 'σ₁/f_c, σ₂/f_c de Kupfer y Gerstle
L_ub = [0, -1; -0.1071, -1.0709; -0.2279, -1.1397; -0.3605, -1.2018; -0.5007, -1.2517; -0.6422, -1.2844; -0.7779, -1.2965; -0.901, -1.2871; -1.0067, -1.2584; -1.093, -1.2144; -1.16, -1.16; -1.2144, -1.093; -1.2584, -1.0067; -1.2871, -0.901; -1.2965, -0.7779; -1.2844, -0.6422; -1.2517, -0.5007; -1.2018, -0.3605; -1.1397, -0.2279; -1.0709, -0.1071; -1, 0] 'σ₁/f_c, σ₂/f_c de Lubliner (= Drucker-Prager) — Hekatan CAE
#show
#fplot(Kupfer = K_up, Lubliner_CAE = L_ub, [-1.4 0])
#: **Corte en α (2D):** la resistencia |σ₂|/f_c contra la relación α = σ₁/σ₂:
#fplot(Kupfer = (1 + 3.65*x)/(1 + x)^2, Lubliner = 0.878788/(sqrt(1 - x + x^2) - 0.121212*(1 + x)), [0 1])
#: **Lo que se lee:** Lubliner sigue a Kupfer con un error máximo de unos **+4 %** cerca de α = 0.6 (1.2965 contra 1.2461); los dos dicen que el hormigón apretado en dos direcciones aguanta un 16 % a 30 % más. Para afinarlo, Abaqus y CAE permiten cambiar f_b/f_c y K_c.

## 5 · Lo mismo en Hekatan CAE
#: Hekatan CAE usa la función de fluencia de Lubliner del «Concrete Damaged Plasticity» (verificada contra Abaqus en un elemento), con la arista suavizada que usa Abaqus. Busco con ella, sin tocar nada, la tensión σ₂ en la que F = 0 para cada α (f_c = 30, f_t = 3, f_b/f_c = 1.16, K_c = 0.667):
#tabla("caso","Kupfer (ensayo):4","a mano (Lubliner):4","Hekatan CAE:4")({"α = 0 (uniaxial)", "α = 0.25", "α = 0.5", "α = 0.75", "α = 1 (biaxial)", "tracción + 5 %: |σ₂|/f_c", "tracción sola σ₁ [MPa]"}; {1, 1.224, 1.2556, 1.2204, 1.1625, 0, 0}; {1, 1.1719, 1.2844, 1.275, 1.16, 0.6791, 3}; {1, 1.1719, 1.2844, 1.275, 1.16, 0.6799, 3.0005})
#: (en tracción la arista suavizada de CAE y Abaqus cambia el cuarto decimal: 0.6799 contra 0.6791 de la fórmula con ⟨σ_max⟩ exacto; Kupfer no da esos dos casos en la fórmula de compresión.)
#: **Para recordar:** en compresión biaxial el criterio de Lubliner **es** un Drucker-Prager que pasa por f_c y 1.16·f_c; la tracción la maneja aparte el término β.
#: **Fuentes:** H. Kupfer, H. K. Hilsdorf y H. Rüsch, *Behavior of concrete under biaxial stresses*, ACI Journal 66, 1969. H. Kupfer y K. Gerstle, *Behavior of concrete under biaxial stresses*, J. Eng. Mech. Div. ASCE 99, 1973. J. Lubliner, J. Oliver, S. Oller y E. Oñate, *A plastic-damage model for concrete*, Int. J. Solids Struct. 25, 1989. D. C. Drucker y W. Prager, 1952.
